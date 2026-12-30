import { createClient, type SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";

type Character = { id:string; name:string; item_level:number|null; combat_power:number|null };
type Failure = { name:string; reason:string };
type Client = SupabaseClient;
class SyncError extends Error {}
const sleep = (ms:number) => new Promise(resolve => setTimeout(resolve, ms));

function apiNumber(value:unknown) {
  const text = String(value ?? "").trim().replaceAll(",", "");
  return /^\d+(\.\d+)?$/.test(text) ? Number(text) : NaN;
}

async function targets(sb:Client) {
  const pref = await sb.from("tracker_preferences").select("value")
    .eq("key","la_lostark_update_excluded").maybeSingle();
  if (pref.error) throw new SyncError("제외 목록 조회 실패");
  const ids = JSON.parse(pref.data?.value ?? "[]");
  if (!Array.isArray(ids) || ids.some(id => typeof id !== "string")) throw new SyncError("제외 목록 형식 오류");
  const excluded = new Set(ids);
  const rows:Character[] = [];
  for (;;) {
    const page = await sb.from("characters").select("id,name,item_level,combat_power",{count:"exact"})
      .order("id").range(rows.length,rows.length+499);
    if (page.error || !page.data) throw new SyncError("캐릭터 조회 실패");
    rows.push(...page.data);
    if (!page.data.length || rows.length >= (page.count ?? Infinity)) break;
  }
  return rows.filter(ch => !excluded.has(ch.id));
}

async function updateProfile(sb:Client, ch:Character, token:string) {
  const name = ch.name.trim();
  if (!name) throw new SyncError("캐릭터 이름 누락");
  const url = "https://developer-lostark.game.onstove.com/armories/characters/"+encodeURIComponent(name)+"?filters=profiles";
  const res = await fetch(url,{
    headers:{accept:"application/json", authorization:"bearer "+token},
    signal:AbortSignal.timeout(8000), redirect:"error"
  });
  if (res.status===429) {
    const reset = Number(res.headers.get("X-RateLimit-Reset"))*1000;
    return { retryAt:reset>Date.now() ? reset+1000 : Date.now()+61000 };
  }
  if (res.status===401 || res.status===403) return { stop:"로스트아크 API 키 확인 필요" };
  if (res.status===503) return { stop:"로스트아크 API 점검 또는 일시 중단" };
  if (res.status===404 || res.status===204) throw new SyncError("캐릭터 없음");
  if (!res.ok) throw new SyncError("API 오류 "+res.status);
  const profile = (await res.json())?.ArmoryProfile;
  if (!profile || profile.CharacterName?.trim()!==name) throw new SyncError("프로필 없음 또는 이름 불일치");
  const item_level = apiNumber(profile.ItemAvgLevel), combat_power = apiNumber(profile.CombatPower);
  if (!Number.isFinite(item_level) || item_level<=0 || !Number.isFinite(combat_power)) {
    throw new SyncError("아이템 레벨 또는 전투력 값 오류");
  }
  if (ch.item_level===item_level && ch.combat_power===combat_power) return { changed:false };

  // Never overwrite an edit made while the external API was being queried.
  let query = sb.from("characters").update({item_level,combat_power}).eq("id",ch.id).eq("name",ch.name);
  for (const key of ["item_level","combat_power"] as const) {
    query = ch[key]===null ? query.is(key,null) : query.eq(key,ch[key]);
  }
  const saved = await query.select("id").maybeSingle();
  if (saved.error) throw new SyncError("DB 저장 실패");
  if (!saved.data) throw new SyncError("조회 중 캐릭터 변경 또는 삭제");
  return { changed:true };
}

async function synchronize(sb:Client, token:string, deadline:number, resumeId?:string) {
  const chars = await targets(sb);
  const start = chars.findIndex(ch=>ch.id===resumeId);
  if (start>0) chars.push(...chars.splice(0,start));
  const report = {total:chars.length, ok:0, changed:0, failures:[] as Failure[], resumeId:""};
  let pauseUntil=0, windowStart=Date.now(), requests=0;
  for (let i=0;i<chars.length;i++) {
    const ch=chars[i];
    let stop="";
    try {
      for (let attempt=0;attempt<2;attempt++) {
        // Leave room for manual calls and cap runtime on the free Edge plan.
        if (requests>=90) pauseUntil=Math.max(pauseUntil,windowStart+61000);
        if (Math.max(Date.now(),pauseUntil)+10000>deadline) {
          stop="실행 시간 제한 · 다음 주기 우선 처리";
          report.resumeId=ch.id;
          break;
        }
        if (pauseUntil>Date.now()) await sleep(pauseUntil-Date.now());
        if (Date.now()-windowStart>=60000) { windowStart=Date.now();requests=0; }
        requests++;
        const result=await updateProfile(sb,ch,token);
        if (result.stop) { stop=result.stop;break; }
        if (result.retryAt) {
          pauseUntil=result.retryAt;
          if (attempt) { stop="API 요청 제한";report.resumeId=ch.id; }
          continue;
        }
        if (result.changed) report.changed++;
        report.ok++;
        break;
      }
    } catch (error) {
      const reason=error instanceof SyntaxError ? "API 응답 형식 오류" :
        error instanceof SyncError ? error.message : "API 통신 실패 또는 시간 초과";
      report.failures.push({name:ch.name,reason});
    }
    if (stop) {
      for (const row of chars.slice(i)) report.failures.push({name:row.name,reason:stop});
      break;
    }
  }
  return report;
}

Deno.serve(async req=>{
  if (req.method!=="POST") return new Response(null,{status:405});
  const secret=Deno.env.get("CHARACTER_SYNC_SECRET")?.trim();
  const supplied=req.headers.get("x-character-sync-secret")?.trim();
  if (!secret) return Response.json({error:"SYNC_SECRET_NOT_CONFIGURED"},{status:500});
  if (!supplied) return Response.json({error:"SYNC_HEADER_MISSING"},{status:401});
  if (supplied!==secret) return Response.json({error:"SYNC_SECRET_MISMATCH"},{status:401});
  const url=Deno.env.get("SUPABASE_URL"), key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !key) return Response.json({error:"Supabase 설정 누락"},{status:500});
  const sb=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});
  const now=Date.now(), run_id=crypto.randomUUID();
  // Atomic claim; a killed worker cannot permanently block subsequent schedules.
  const claim=await sb.from("character_sync_status")
    .update({running:true,started_at:new Date(now).toISOString(),run_id})
    .eq("id",true).or("running.eq.false,started_at.lt."+new Date(now-300000).toISOString())
    .select("report").maybeSingle();
  if (claim.error) return Response.json({error:"상태 저장 실패"},{status:500});
  if (!claim.data) return Response.json({skipped:"already-running"});
  let report;
  try {
    const token=(Deno.env.get("LOSTARK_API_KEY")||"").trim().replace(/^bearer\s+/i,"").trim();
    if (!token) throw new SyncError("LOSTARK_API_KEY 미설정");
    report=await synchronize(sb,token,now+125000,claim.data.report?.resumeId);
  } catch (error) {
    report={error:error instanceof SyncError ? error.message : "캐릭터 또는 제외 목록 조회 실패"};
  }
  const done=await sb.from("character_sync_status")
    .update({running:false,finished_at:new Date().toISOString(),report})
    .eq("id",true).eq("run_id",run_id).select("id").maybeSingle();
  if (!done.data || done.error) return Response.json({error:"실행 결과 저장 실패"},{status:500});
  return Response.json(report,{status:"error" in report ? 500 : 200});
});
