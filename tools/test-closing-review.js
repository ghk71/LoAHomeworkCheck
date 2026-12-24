// Isolated UI: no network access, real account data or Discord calls.
const fs=require('node:fs'),path=require('node:path'),os=require('node:os');
const assert=require('node:assert/strict');
const {chromium}=require('playwright');
(async()=>{
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const page=await browser.newPage({viewport:{width:1440,height:900}}),errors=[];
    page.setDefaultTimeout(4000);
    page.on('pageerror',e=>errors.push(e.message));
    await page.route('**/*',route=>{
      const url=route.request().url();
      if(url==='http://localhost/index.html')return route.fulfill({contentType:'text/html',body:fs.readFileSync('index.html','utf8')});
      if(url.includes('supabase.min.js'))return route.fulfill({contentType:'text/javascript',body:'window.supabase={createClient:()=>({})}'});
      return route.fulfill({body:''});
    });
    await page.goto('http://localhost/index.html');
    const el=s=>page.locator(s),click=s=>el(s).click(),byName=name=>page.getByRole('button',{name,exact:true});
    await page.evaluate(()=>{
      const weekly=(id,name,extra={})=>({id,name,activate_day:2,reset_type:'weekly',reset_day:3,...extra});
      state.mode='weekly';state.selectedAccount='a';state.hideCompleted=true;state.showInactive=false;
      state.accounts=[{id:'a',name:'원정대 A'},{id:'b',name:'원정대 B'},{id:'h',name:'숨김'}];
      state.hiddenAccounts=new Set(['h']);
      state.chars=['첫째','둘째','셋째','넷째','다섯째','다른 계정','숨김'].map((name,i)=>({id:'c'+i,name,account_id:i<5?'a':i===5?'b':'h'}));
      state.tasks={};
      for(const c of state.chars){
        const id=c.id;
        state.tasks[id]=[weekly('box'+id,'길드 상점',{clone_group_id:'guild',is_paused:id==='c2'})];
        if(['c1','c2'].includes(id))state.tasks[id].push(weekly('shop'+id,'혈석 교환',{clone_group_id:'shop'}));
      }
      state.tasks.c0.push(weekly('regular','주간 반복',{activate_day:null}),weekly('daily','일일',{reset_type:'daily'}),
        weekly('parent','동료 원정대'),weekly('one','연구',{parent_id:'parent',activate_day:null}),
        weekly('two','강화',{parent_id:'parent',activate_day:null,count_max:3}),
        weekly('future','미개최',{parent_id:'parent',reset_type:'daily',activate_day:null,active_dates:['2026-11-25']}));
      state.expTasks={a:[weekly('a1','주간 상점')],b:[weekly('b1','주간 상점')],h:[weekly('h1','주간 상점')]};
      window.at=stamp=>{localStorage.setItem('la_test_now',String(Date.parse('2026-11-'+stamp+':00+09:00')));render();};
      document.getElementById('setup').style.display='none';document.getElementById('app').classList.add('active');
      window.at('10T05:59');
    });
    assert.equal(await el('.closing-panel').count(),0);
    await click('#task-view-options');await click('#closing-preview');
    await click('#task-view-options');
    assert.equal(await el('.closing-table').count(),2);
    await byName('첫째 길드 상점 완료').click();
    await page.evaluate(()=>{state.closingPreview=false;window.at('10T06:00');});
    assert.ok(await byName('첫째 길드 상점 완료 해제').isVisible());
    assert.equal(await el('#task-boxc0').count(),0);
    assert.equal(await el('#task-regular').count(),1);
    assert.equal(await el('.closing-table').first().locator('.missing').count(),8);
    assert.equal(await el('.closing-head .tag').textContent(),'1/8 완료');
    await el('.closing-panel').screenshot({path:path.join(os.tmpdir(),'loa-closing.png')});
    await byName('길드 상점 일괄 완료').click();
    assert.deepEqual(await page.evaluate(()=>state.chars.map(c=>isDone(state.tasks[c.id][0]))),[true,true,false,true,true,false,false]);
    assert.ok(await page.evaluate(()=>state.tasks.c0[0].last_completed_at.includes('20:59')));
    await byName('혈석 교환 일괄 완료').click();
    await byName('동료 원정대 일괄 완료').click();
    assert.deepEqual(await page.evaluate(()=>state.tasks.c0.slice(-3).map(t=>[isDone(t),t.count_current||0])),[[true,0],[true,3],[false,0]]);
    await byName('주간 상점 일괄 완료').click();
    assert.equal(await el('.closing-head').getAttribute('aria-expanded'),'false');
    await click('.closing-head');await click('.closing-more');
    await click('#task-one .check');
    await click('#modal-closing-item .modal-head button');
    assert.equal(await el('.closing-head .tag').textContent(),'7/8 완료');
    await page.evaluate(()=>{state.selectedAccount=ALL_ACCOUNTS_ID;state.hideCompleteCharsAll=true;render();});
    await byName('주간 상점 일괄 완료').click();
    assert.deepEqual(await page.evaluate(()=>['a','b','h'].map(id=>isDone(state.expTasks[id][0]))),[true,true,false]);
    await page.setViewportSize({width:390,height:844});
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
    await el('.closing-panel').screenshot({path:path.join(os.tmpdir(),'loa-closing-mobile.png')});
    await page.evaluate(()=>window.at('11T06:00'));
    assert.equal(await el('.closing-panel').count(),0);
    await page.evaluate(()=>{
      state.tasks.c0.push({id:'sun',name:'일요일',reset_type:'weekly',reset_day:0,activate_day:0});
      window.at('15T06:00');
    });
    assert.equal(await el('.closing-head .tag').textContent(),'0/1 완료');
    await byName('일요일 일괄 완료').click();
    await page.evaluate(()=>window.at('17T06:00'));
    assert.ok(await byName('첫째 길드 상점 완료').isVisible());
    await page.evaluate(()=>{
      const now=appNow();localStorage.removeItem('la_test_now');appNow=()=>now;
      window.sent=[];window.fail=true;
      sb={rpc:async(name,args)=>{window.sent.push([name,args]);return {error:window.fail?'mock failure':null};}};
    });
    await byName('길드 상점 일괄 완료').click();
    assert.ok(await byName('첫째 길드 상점 완료').isVisible());
    await page.evaluate(()=>window.fail=false);
    await byName('길드 상점 일괄 완료').click();
    assert.ok(await byName('첫째 길드 상점 완료 해제').isVisible());
    const calls=await page.evaluate(()=>window.sent);
    assert.equal(calls.length,2);
    assert.equal(calls[1][0],'apply_task_pause_atomic');
    assert.equal(calls[1][1].p_is_expedition,false);
    assert.deepEqual(calls[1][1].p_changes.map(c=>c.id),['boxc0','boxc1','boxc3','boxc4','boxc5']);
    await page.evaluate(()=>{
      window.at('17T08:00');
      state.tasks.c0.push({id:'outer',name:'상위',reset_type:'weekly'},
        {id:'inner',name:'하위',reset_type:'weekly',activate_day:2,parent_id:'outer'},
        {id:'quota',name:'누적',reset_type:'weekly',activate_day:2,count_max:9,count_daily_limit:3},
        {id:'rest',name:'휴식',reset_type:'weekly',activate_day:2,rest_enabled:true,rest_daily_limit:1,rest_current:40,rest_consume:40},
        {id:'hot',name:'핫타임',reset_type:'daily',active_dates:['2026-11-20']});
      render();
    });
    assert.equal(await el('#task-outer').count(),0);
    await byName('상위 › 하위 일괄 완료').click();
    assert.ok(await page.evaluate(()=>isDone(state.tasks.c0.find(t=>t.id==='outer'))));
    await byName('누적 일괄 완료').click();
    await byName('누적 일괄 완료').click();
    assert.equal(await page.evaluate(()=>state.tasks.c0.find(t=>t.id==='quota').count_current),3);
    await byName('휴식 일괄 완료').click();
    assert.equal(await page.evaluate(()=>state.tasks.c0.find(t=>t.id==='rest').rest_current),0);
    await byName('첫째 휴식 완료 해제').click();
    assert.equal(await page.evaluate(()=>state.tasks.c0.find(t=>t.id==='rest').rest_current),40);
    await page.evaluate(()=>{window.at('18T06:00');setActionMode('edit');});
    assert.equal(await el('.closing-panel').count(),0);
    assert.equal(await el('#task-boxc0 .action-edit').count(),1);
    await page.evaluate(()=>{finishActionMode();state.showInactive=true;setMode('daily');});
    assert.ok(await el('#task-hot .check').isDisabled());
    assert.match(await el('#task-hot .task-meta').innerText(),/2026-11-20/);
    assert.deepEqual(errors,[]);
    console.log('PASS: preview, mixed registrations, day rollover, children, bulk, failure, mobile');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
