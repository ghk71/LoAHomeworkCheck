// Only explicitly shared application data can leave the browser.
const prefs=(()=>{
  const keys=new Set([
    'la_hidden_accs','la_daily_hidden_chars','la_onetime_hidden_chars','la_expanded_account_tasks',
    'la_collapsed_guardian','la_redesign_collapsed_notes','la_redesign_collapsed_raid',
    'la_redesign_hide_done','la_redesign_show_inactive','la_redesign_selected_account','la_homework_pair','la_homework_wheel',
    'la_global_memo','la_global_memo_open','la_lostark_update_excluded','la_task_audit_v1',
    'la_ov_collapsed','la_ov_incomplete_only','la_ov_temp_filter','la_ov_sel_chars',
    'la_pg_sel_chars','la_raid_group_order','la_raid_groups','la_raid_open_groups','la_raid_open_presets',
    'la_raid_show_hidden_list','la_notice_comments_collapsed','la_unplaced_panel_collapsed',
    'la_sch_filter','la_sch_highlight','la_day_groups_perm','la_icon_repo','la_growth_phases','la_growth_content_phases'
  ]);
  const shared=key=>keys.has(key)||/^la_day_groups_\d{4}-\d\d-\d\d$/.test(key);
  const values=new Map(),confirmed=new Map(),versions=new Map(),pending=new Map();
  let client,ready=false;
  function getItem(key){
    return values.get(key)??null;
  }
  function json(key,fallback){
    try{return JSON.parse(getItem(key)??'null')??fallback;}catch{return fallback;}
  }
  async function load(sb){
    ready=false;values.clear();confirmed.clear();versions.clear();
    client=sb;
    const legacy=[];
    for(let i=0;i<localStorage.length;i++){
      const key=localStorage.key(i);
      if(shared(key))legacy.push({key,value:localStorage.getItem(key)});
    }
    legacy.forEach(row=>values.set(row.key,row.value));
    try{
      if(legacy.length&&!isTestMode()){
        const {error}=await sb.from('tracker_preferences').upsert(legacy,{onConflict:'key',ignoreDuplicates:true});
        if(error)throw error;
      }
      const rows=[];
      for(;;){
        const query=sb.from('tracker_preferences').select('key,value,revision',{count:'exact'}).order('key');
        const {data,error,count}=await query.range(rows.length,rows.length+499);
        if(error)throw error;
        rows.push(...data);
        if(!data.length||rows.length>=count)break;
      }
      for(const {key,value,revision} of rows){
        if(!shared(key))continue;
        values.set(key,value);confirmed.set(key,value);versions.set(key,revision);
      }
      if(!isTestMode())for(const {key,value} of legacy){
        if(confirmed.get(key)===value&&value===localStorage.getItem(key))localStorage.removeItem(key);
      }
      ready=true;
    }catch(error){
      console.error('[settings]',error);
      toast('공유 설정 연결 실패: 20261230_tracker_preferences.sql 적용 및 연결을 확인해주세요',8000);
    }
  }
  function setItem(key,value){
    if(!shared(key))throw new Error('공유 설정 키 오류: '+key);
    const previous=getItem(key);
    if(previous===value)return pending.get(key)||Promise.resolve(true);
    values.set(key,value);
    if(isTestMode()||!client)return Promise.resolve(true);
    if(!ready){values.set(key,previous);toast('공유 설정을 저장하지 못했습니다. SQL 적용 후 새로고침해주세요.');return Promise.resolve(false);}
    // Serialize only writes to the same key. Unrelated controls never block each other.
    const write=async()=>{
      try{
        const {data,error}=await client.rpc('save_tracker_preference',{
          p_key:key,p_value:value,p_revision:versions.get(key)||0
        });
        if(error)throw error;
        versions.set(key,data);
        confirmed.set(key,value);
        return true;
      }catch(error){
        if(getItem(key)===value)values.set(key,confirmed.get(key)??null);
        toast('설정 저장 실패: '+error.message,6500);
        return false;
      }
    };
    const job=(pending.get(key)||Promise.resolve()).then(write);
    pending.set(key,job);
    job.finally(()=>{if(pending.get(key)===job)pending.delete(key);});
    return job;
  }
  window.addEventListener('beforeunload',e=>{
    if(pending.size){e.preventDefault();e.returnValue='';}
  });
  return {load,getItem,json,setItem,removeItem:key=>setItem(key,null)};
})();

// Shared by the homework and party generation update dialogs. No API token is sent to Supabase.
const characterSync=(()=>{
  let pending=null, timer, lastSeen;
  function schedule(delay){
    clearTimeout(timer);
    timer=setTimeout(()=>{if(!document.hidden)refresh();},delay);
  }
  function editing(){
    return state.drag||document.querySelector('.overlay.open')||
      document.activeElement?.matches('input,textarea,select,[contenteditable=true]')||
      document.getElementById('api-update-run-btn').disabled;
  }
  async function refreshStats(){
    if(editing())return false;
    const rows=[];
    do{
      const {data,error,count}=await sb.from('characters').select('id,name,item_level,combat_power',{count:'exact'})
        .order('id').range(rows.length,rows.length+499);
      if(error||!data)return false;
      rows.push(...data);
      if(!data.length||rows.length>=count)break;
    }while(true);
    if(editing()||isTestMode())return false;
    const byId=new Map(rows.map(row=>[row.id,row]));
    let changed=false;
    for(const ch of state.chars){
      const row=byId.get(ch.id);
      if(!row||row.name!==ch.name||(ch.item_level===row.item_level&&ch.combat_power===row.combat_power))continue;
      ch.item_level=row.item_level;ch.combat_power=row.combat_power;changed=true;
    }
    if(changed){
      if(typeof buildDefaultCandidates==='function')buildDefaultCandidates();
      render();
    }
    return true;
  }
  async function refresh(){
    const chip=document.getElementById('sync-chip'),panel=document.getElementById('sync-result');
    if(!chip||!panel||!sb)return;
    if(pending)return pending;
    pending=(async()=>{
      try{
        const {data,error}=await sb.from('character_sync_status')
          .select('started_at,finished_at,running,report').eq('id',true).maybeSingle();
        if(error||!data)throw error;
        const time=value=>new Date(value).toLocaleString('ko-KR',{timeZone:'Asia/Seoul',month:'2-digit',day:'2-digit',hour:'2-digit',minute:'2-digit',hourCycle:'h23'});
        const r=data.report,finished=data.finished_at&&time(data.finished_at);
        const busy=data.running&&Date.now()-Date.parse(data.started_at)<300000;
        const status=busy?'진행 중':data.running?'실행 중단':!r?'대기 중':r.error?'실패':r.ok+'/'+r.total+' 성공';
        chip.textContent='자동 '+(finished&&!data.running?finished.slice(-5)+' · ':'')+status;
        chip.classList.toggle('warn',!busy&&(data.running||!!r?.error||r?.failures?.length>0));
        const title=document.createElement('strong');
        title.textContent='자동 갱신 · '+(data.running?time(data.started_at):finished||'3시간마다')+' · '+status;
        chip.title=title.textContent;
        panel.replaceChildren(title);
        if(r){
          const line=document.createElement('span');
          line.textContent=(data.running?'직전 결과 · '+finished+' · ':'')+(r.error||('변경 '+r.changed+'명 · 실패 '+r.failures.length+'명'));
          panel.append(line);
          if(r.failures?.length){
            const list=document.createElement('div');
            list.className='api-log';
            for(const issue of r.failures){
              const row=document.createElement('div');
              row.className='api-log-row fail';
              row.textContent=issue.name+' · '+issue.reason;
              list.append(row);
            }
            panel.append(list);
          }
        }
        chip.hidden=false;panel.hidden=false;
        const cycle=3*60*60*1000;
        schedule(busy?20000:cycle-Date.now()%cycle+90000);
        if(lastSeen!==undefined&&lastSeen!==data.finished_at&&!isTestMode()){
          if(!await refreshStats()){schedule(20000);return;}
        }
        lastSeen=data.finished_at;
      }catch{
        chip.hidden=true;
        panel.hidden=false;panel.textContent='자동 갱신 기록을 불러올 수 없습니다. 서버 설정을 확인하세요.';
        schedule(900000);
      }
    })();
    try{await pending;}finally{pending=null;}
  }
  async function saveExclusions(notify=true){
    const next=apiExcludedFromDom();
    // Keep exclusions for characters not present in the current dialog.
    const visible=new Set([...document.querySelectorAll('#api-update-exclude-list [data-api-exclude]')].map(el=>el.dataset.apiExclude));
    for(const id of state.apiUpdateExcluded)if(!visible.has(id))next.add(id);
    const saved=await prefs.setItem('la_lostark_update_excluded',JSON.stringify([...next]));
    if(!saved)return false;
    state.apiUpdateExcluded=next;
    if(notify)toast(isTestMode()?'테스트 모드에서만 변경했습니다':'자동·수동 업데이트 제외 설정 저장 완료');
    return true;
  }
  document.addEventListener('visibilitychange',()=>{
    if(!document.hidden&&document.getElementById('sync-chip')&&typeof sb!=='undefined'&&sb)refresh();
  });
  return {refresh,saveExclusions};
})();
