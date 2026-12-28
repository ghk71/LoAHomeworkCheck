// Only explicitly shared application data can leave the browser.
const prefs=(()=>{
  const keys=new Set([
    'la_hidden_accs','la_daily_hidden_chars','la_onetime_hidden_chars','la_expanded_account_tasks',
    'la_collapsed_guardian','la_redesign_collapsed_notes','la_redesign_collapsed_raid',
    'la_redesign_hide_done','la_redesign_show_inactive','la_redesign_selected_account',
    'la_global_memo','la_global_memo_open','la_lostark_update_excluded','la_task_audit_v1',
    'la_ov_collapsed','la_ov_incomplete_only','la_ov_temp_filter','la_ov_sel_chars',
    'la_pg_sel_chars','la_raid_group_order','la_raid_groups','la_raid_open_groups','la_raid_open_presets',
    'la_raid_show_hidden_list','la_notice_comments_collapsed','la_unplaced_panel_collapsed',
    'la_sch_filter','la_sch_highlight','la_day_groups_perm','la_icon_repo','la_growth_phases','la_growth_content_phases'
  ]);
  const shared=key=>keys.has(key)||/^la_day_groups_\d{4}-\d\d-\d\d$/.test(key);
  const values=new Map(),confirmed=new Map(),versions=new Map(),pending=new Map();
  const viewerKeys=new Set(['la_sch_highlight','la_sch_filter_v']);
  let client,ready=false,viewer=false;
  function getItem(key){
    if(viewer&&viewerKeys.has(key))return sessionStorage.getItem('viewer:'+key);
    return values.get(key)??null;
  }
  function json(key,fallback){
    try{return JSON.parse(getItem(key)??'null')??fallback;}catch{return fallback;}
  }
  async function load(sb,readOnly=false){
    ready=false;values.clear();confirmed.clear();versions.clear();
    viewer=readOnly;
    client=sb;
    const legacy=[];
    if(!viewer){
      for(let i=0;i<localStorage.length;i++){
        const key=localStorage.key(i);
        if(shared(key))legacy.push({key,value:localStorage.getItem(key)});
      }
      legacy.forEach(row=>values.set(row.key,row.value));
    }
    try{
      if(legacy.length&&!isTestMode()){
        const {error}=await sb.from('tracker_preferences').upsert(legacy,{onConflict:'key',ignoreDuplicates:true});
        if(error)throw error;
      }
      const rows=[];
      for(;;){
        let query=sb.from('tracker_preferences').select('key,value,revision',{count:'exact'}).order('key');
        if(viewer)query=query.like('key','la_day_groups_%');
        const {data,error,count}=await query.range(rows.length,rows.length+499);
        if(error)throw error;
        rows.push(...data);
        if(!data.length||rows.length>=count)break;
      }
      for(const {key,value,revision} of rows){
        if(!shared(key))continue;
        values.set(key,value);confirmed.set(key,value);versions.set(key,revision);
      }
      if(!viewer&&!isTestMode())for(const {key,value} of legacy){
        if(confirmed.get(key)===value&&value===localStorage.getItem(key))localStorage.removeItem(key);
      }
      ready=true;
    }catch(error){
      console.error('[settings]',error);
      if(!viewer)toast('공유 설정 연결 실패: 20261230_tracker_preferences.sql 적용 및 연결을 확인해주세요',8000);
    }
  }
  function setItem(key,value){
    if(viewer){
      if(viewerKeys.has(key)){
        if(value==null)sessionStorage.removeItem('viewer:'+key);else sessionStorage.setItem('viewer:'+key,value);
      }
      return Promise.resolve(true);
    }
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
