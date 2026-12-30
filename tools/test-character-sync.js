// Local only: execute the worker with mock HTTP, SQL in PGlite, and both dialogs in Edge.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {stripTypeScriptTypes}=require('node:module');
const {PGlite}=require('@electric-sql/pglite');
const {chromium}=require('playwright');
const read=file=>fs.readFileSync(file,'utf8').replaceAll('\r','');
async function checkSql(){
  const db=new PGlite();
  try{
    await db.exec('create role anon;create role authenticated;create role service_role bypassrls;');
    await db.exec(read('supabase/migrations/20261230_tracker_preferences.sql'));
    const migration=read('supabase/migrations/20270101_character_sync.sql');
    assert.ok(read('schema.sql').includes(migration.trim()));
    await db.exec(migration);await db.exec(migration);
    await db.exec("set role service_role; update character_sync_status set running=true;set role anon;");
    assert.deepEqual((await db.query('select running from character_sync_status')).rows,[{running:true}]);
    await assert.rejects(db.exec('update character_sync_status set running=false'));
    await db.exec(`reset role; create schema vault;create schema cron;create schema net;
      create table vault.decrypted_secrets(name text,decrypted_secret text);
      insert into vault.decrypted_secrets values('project_url','https://example.supabase.co'),('character_sync_secret',repeat('s',32));
      create function cron.schedule(text,text,text) returns text language sql as 'select $2';
      create function net.http_post(url text,headers jsonb,body jsonb,timeout_milliseconds int)
        returns bigint language sql as $$ select 123::bigint where url='https://example.supabase.co/functions/v1/auto-update-characters'
        and headers->>'x-character-sync-secret'=repeat('s',32) $$;`);
    const cron=read('supabase/functions/auto-update-characters/cron.sql').replace(/^create extension.*$/gm,'');
    await db.exec(cron);await db.exec(cron);
    assert.match(cron,/'0 \*\/3 \* \* \*'/);
    assert.equal((await db.query('select private.request_character_sync() id')).rows[0].id,123);
    await db.exec("update vault.decrypted_secrets set decrypted_secret=E' \\t'||decrypted_secret||E'\\r\\n' where name='character_sync_secret'");
    assert.equal((await db.query('select private.request_character_sync() id')).rows[0].id,123);
  }finally{await db.close();}
}

async function worker(){
  let handle,excluded='["5"]',calls=[],writes=[],status={running:false},limited=false;
  const chars=Array.from({length:6},(_,i)=>({name:'캐릭'+i,id:String(i),item_level:1800,combat_power:9000}));
  const sb={from(table){
    const filters={};
    return {
      select(){return this;},order(){return this;},update(changes){this.changes=changes;return this;},
      eq(k,v){filters[k]=v;return this;},or(){this.claim=true;return this;},
      range(start){return {data:chars.slice(start,start+2),count:chars.length};},
      maybeSingle(){
        if(table==='tracker_preferences')return {data:{value:excluded}};
        if(table==='character_sync_status'){
          if(this.claim&&status.running)return {data:null};
          Object.assign(status,this.changes);
          return {data:status};
        }
        assert.equal(table,'characters');
        assert.deepEqual(filters,chars[filters.id]);
        if(filters.id==='4')return {data:null};
        writes.push([filters.id,this.changes]);return {data:{id:filters.id}};
      }
    };
  }};
  const mock=async(url,options)=>{
    assert.equal(options.headers.authorization,'bearer token');
    const i=Number(new URL(url).pathname.slice(-1));calls.push(i);
    if(limited)return new Response(null,{status:429,headers:{'X-RateLimit-Reset':String(Date.now()/1000+300)}});
    if(i===2)return new Response(null,{status:404});
    return Response.json({ArmoryProfile:{CharacterName:'캐릭'+i,ItemAvgLevel:'1,800',CombatPower:[0,4].includes(i)?'9,100.55':i===3?'':'9,000'}});
  };
  const env={CHARACTER_SYNC_SECRET:'secret',SUPABASE_URL:'local',SUPABASE_SERVICE_ROLE_KEY:'mock',LOSTARK_API_KEY:'Bearer token'};
  const code=stripTypeScriptTypes(read('supabase/functions/auto-update-characters/index.ts').replace(/^import .*$/m,''));
  new Function('Deno','createClient','fetch',code)({env:{get:k=>env[k]},serve:f=>handle=f},()=>sb,mock);
  const invoke=(secret='secret')=>handle(new Request('http://localhost',{method:'POST',headers:{'x-character-sync-secret':secret}}));
  const checkAuth=async(response,statusCode,error)=>{
    assert.equal(response.status,statusCode);
    assert.deepEqual(await response.json(),{error});
  };
  await checkAuth(await invoke('wrong'),401,'SYNC_SECRET_MISMATCH');
  await checkAuth(await handle(new Request('http://localhost',{method:'POST'})),401,'SYNC_HEADER_MISSING');
  env.CHARACTER_SYNC_SECRET=' ';
  await checkAuth(await invoke(),500,'SYNC_SECRET_NOT_CONFIGURED');
  assert.deepEqual(status,{running:false});
  assert.deepEqual(calls,[]);
  env.CHARACTER_SYNC_SECRET=' secret\r\n';
  const first=invoke();
  assert.equal((await (await invoke()).json()).skipped,'already-running');
  const result=await (await first).json();
  assert.deepEqual(calls,[0,1,2,3,4]);
  assert.deepEqual(writes,[['0',{item_level:1800,combat_power:9100.55}]]);
  assert.deepEqual([result.ok,result.changed,result.total],[2,1,5]);
  assert.deepEqual(result.failures.map(f=>f.name),['캐릭2','캐릭3','캐릭4']);
  assert.equal(status.running,false);
  assert.deepEqual(status.report,result);
  limited=true;
  const retry=await (await invoke()).json();
  assert.equal(retry.resumeId,'0');assert.equal(retry.failures.length,5);
  excluded='broken';
  assert.equal((await invoke()).status,500);
  assert.equal(status.running,false);
  return result;
}

async function dialogs(report){
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    for(const file of ['index','party_generation']){
      const page=await browser.newPage({viewport:{width:390,height:860}});
      const errors=[];
      page.on('pageerror',e=>errors.push(e.message));
      page.setDefaultTimeout(4000);
      await page.route('**/*',r=>{
        const path=new URL(r.request().url()).pathname;
        if(path==='/'+file+'.html'||path==='/shared-settings.js')return r.fulfill({path:'.'+path,contentType:path.endsWith('.js')?'text/javascript':'text/html'});
        return r.fulfill({contentType:'text/javascript',body:'window.supabase={createClient:()=>({})}'});
      });
      await page.goto('http://localhost/'+file+'.html');
      await page.evaluate(async report=>{
        state.accounts=[{id:'a',name:'본계정'}];
        state.chars=[{id:'c',name:'캐릭터',account_id:'a',combat_power:9000,item_level:1800}];
        state.selectedAccount='a';window.writes=[];
        window.last='2026-12-29T00:00:00Z';
        sb={
          from:table=>({select(){return this;},eq(){return this;},order(){return this;},
            maybeSingle:()=>({data:{finished_at:window.last,report}}),
            range:()=>table==='characters'?{data:[{...state.chars[0],combat_power:9999}],count:1}:{data:[],count:0}}),
          rpc:async(name,p)=>{window.writes.push(p);return {data:1};}
        };
        await prefs.load(sb);
        document.getElementById('setup').style.display='none';
        document.getElementById('app').classList.add('active');
        await characterSync.refresh();
      },report);
      assert.match(await page.locator('#sync-chip').textContent(),/09:00 · 2\/5 성공/);
      await page.locator('#sync-chip').click();
      assert.equal(await page.locator('#sync-result .fail').count(),3);
      assert.ok(await page.locator('#modal-character-api-update .modal').evaluate(e=>e.scrollWidth<=e.clientWidth+1));
      await page.locator('[data-api-exclude]').check();
      await page.getByText('제외 설정 저장',{exact:true}).click();
      assert.deepEqual(await page.evaluate(()=>window.writes),[{p_key:'la_lostark_update_excluded',p_value:'["c"]',p_revision:0}]);
      await page.evaluate(async()=>{
        window.last='2026-12-29T03:00:00Z';await characterSync.refresh();
      });
      assert.equal(await page.evaluate(()=>state.chars[0].combat_power),9000);
      await page.evaluate(async()=>{
        closeModal('modal-character-api-update');await characterSync.refresh();
      });
      assert.equal(await page.evaluate(()=>state.chars[0].combat_power),9999);
      assert.deepEqual(errors,[]);
      await page.close();
    }
  }finally{await browser.close();}
}
(async()=>{
  await checkSql();await dialogs(await worker());
  console.log('PASS: migration, permissions, cron request, exclusions, concurrency, API errors, quota, both dialogs and deferred refresh');
})().catch(error=>{console.error(error);process.exitCode=1;});
