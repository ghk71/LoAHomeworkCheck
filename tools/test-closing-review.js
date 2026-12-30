// Isolated UI: no network access, or real account data.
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
    await page.route(url=>url.pathname==='/shared-settings.js',r=>r.fulfill({path:'shared-settings.js',contentType:'text/javascript'}));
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
    assert.equal(await el('.closing-table').count(),1);
    assert.equal(await el('.closing-card').count(),1);
    await byName('첫째 길드 상점 완료').click();
    await page.evaluate(()=>{state.closingPreview=false;window.at('10T06:00');});
    assert.ok(await byName('첫째 길드 상점 완료 해제').isVisible());
    assert.equal(await el('#task-boxc0').count(),0);
    assert.equal(await el('#task-regular').count(),1);
    assert.equal(await el('.closing-table tr:not(.closing-child) .missing').count(),8);
    assert.equal(await el('.closing-child').count(),2);
    assert.equal(await el('.closing-head .tag').textContent(),'1/8 완료');
    assert.equal(await el('.closing-table tbody').count(),3);
    assert.equal(await el('.closing-table tbody:has(.closing-child) tr').count(),3);
    assert.equal(await el('.closing-complete').count(),0);
    assert.ok((await el('.closing-panel').boundingBox()).width<1000);
    assert.ok(await el('.closing-table thead th').last().evaluate(e=>parseFloat(getComputedStyle(e).fontSize)>=15));
    const capture=async name=>{
      if(process.env.GROWTH_PREVIEW)await el('.closing-panel').screenshot({path:path.join(process.env.GROWTH_PREVIEW,name+'.png')});
    };
    await el('.closing-panel').screenshot({path:path.join(os.tmpdir(),'loa-closing.png')});
    await byName('길드 상점 일괄 완료').click();
    assert.deepEqual(await el('.closing-complete').allTextContents(),['넷째','다섯째']);
    await capture('closing-groups');
    assert.deepEqual(await page.evaluate(()=>state.chars.map(c=>isDone(state.tasks[c.id][0]))),[true,true,false,true,true,false,false]);
    assert.ok(await page.evaluate(()=>state.tasks.c0[0].last_completed_at.includes('20:59')));
    await byName('혈석 교환 일괄 완료').click();
    await byName('동료 원정대 일괄 완료').click();
    assert.equal(await el('.closing-complete').count(),5);
    assert.deepEqual(await page.evaluate(()=>state.tasks.c0.slice(-3).map(t=>[isDone(t),t.count_current||0])),[[true,0],[true,3],[false,0]]);
    await byName('주간 상점 일괄 완료').click();
    assert.equal(await el('.closing-head').getAttribute('aria-expanded'),'false');
    await click('.closing-head');await el('.closing-more').first().click();
    await click('#task-one .check');
    await click('#modal-closing-item .modal-head button');
    assert.equal(await el('.closing-head .tag').textContent(),'7/8 완료');
    assert.equal(await el('.closing-complete').count(),4);
    assert.deepEqual(await page.evaluate(()=>['a','b','h'].map(id=>isDone(state.expTasks[id][0]))),[true,false,false]);
    await page.setViewportSize({width:390,height:844});
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
    await el('.closing-panel').screenshot({path:path.join(os.tmpdir(),'loa-closing-mobile.png')});
    await capture('closing-compact-mobile');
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
    assert.deepEqual(calls[1][1].p_changes.map(c=>c.id),['boxc0','boxc1','boxc3','boxc4']);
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
    await page.evaluate(()=>{
      state.selectedAccount='a';state.mode='weekly';
      const root=(id,name)=>({id,name,reset_type:'weekly',activate_day:2});
      const child=(id,name,parent_id)=>({id,name,parent_id,reset_type:'weekly'});
      state.expTasks.a=[root('week','주간 체크'),root('alone','동료 원정대 체크'),root('store','주간 상점 체크'),
        root('event','이벤트 체크'),root('companions','동료 원정대 체크'),
        ...['연구','강화','토벌','파견'].map((name,i)=>child('w'+i,name,'week')),
        child('s1','혈석 상점','store'),child('s2','길드 상점','store'),
        ...['이벤트 상점','핫타임','보상 수령','교환','주간 미션','출석'].map((name,i)=>child('e'+i,name,'event')),
        child('co1','파견','companions'),child('co2','동료 강화','companions'),
        {...child('paused','일시중지','companions'),is_paused:true}];
      state.expTasks.b=[root('bweek','주간 체크'),child('bw0','연구','bweek')];
      state.tasks={c0:[root('r0','주간 체크'),child('a0','연구','r0'),child('a1','강화','r0')],
        c1:[root('r1','주간 체크'),child('a2','강화','r1')],c2:[root('r2','주간 체크')]};
      state.closingPreview=true;window.at('18T06:00');
    });
    await page.setViewportSize({width:1440,height:900});
    const cards=el('.closing-card');
    assert.deepEqual(await cards.evaluateAll(nodes=>nodes.map(n=>n.querySelectorAll('.closing-sub').length)),[4,0,2,6,2]);
    assert.equal((await cards.first().boundingBox()).y,(await cards.last().boundingBox()).y);
    await cards.first().locator('.closing-sub .check').first().click();
    assert.equal(await cards.first().locator('.closing-more').innerText(),'1/4');
    assert.equal(await el('.closing-head .tag').textContent(),'0/8 완료');
    assert.equal(await el('.closing-expand').getAttribute('aria-expanded'),'true');
    await click('.closing-expand');
    await page.evaluate(()=>render());
    assert.equal(await el('.closing-child').count(),0);
    await click('.closing-expand');
    assert.equal(await el('.closing-child').count(),2);
    assert.equal(await el('.closing-child').first().locator('.missing').count(),2);
    await byName('강화 일괄 완료').click();
    assert.deepEqual(await page.evaluate(()=>[isDone(state.tasks.c0[0]),isDone(state.tasks.c1[0]),isDone(state.tasks.c2[0])]),[false,true,false]);
    await el('#toast').evaluate(e=>e.style.visibility='hidden');
    await el('.closing-panel').screenshot({path:path.join(os.tmpdir(),'loa-closing-cards.png')});
    await capture('closing-compact');
    await cards.last().locator('.closing-title .check').click();
    assert.equal(await cards.last().locator('.closing-sub.finished').count(),2);
    assert.equal(await cards.nth(1).locator('.check.on').count(),0);
    await cards.last().locator('.closing-sub .check').first().click();
    assert.equal(await cards.last().locator('.closing-more').innerText(),'1/2');
    await cards.first().locator('.closing-title .check').first().click();
    assert.deepEqual(await page.evaluate(()=>[isDone(state.expTasks.a[0]),isDone(state.expTasks.b[0])]),[true,false]);
    await page.setViewportSize({width:390,height:844});
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
    assert.ok(await el('.closing-cards').evaluate(e=>e.scrollWidth>e.clientWidth));
    await cards.last().scrollIntoViewIfNeeded();
    await cards.last().locator('.closing-sub .check').first().click();
    await page.waitForFunction(()=>document.querySelector('.closing-cards').scrollLeft>0);
    await el('.closing-panel').screenshot({path:path.join(os.tmpdir(),'loa-closing-cards-mobile.png')});
    assert.deepEqual(errors,[]);
    console.log('PASS: preview, mixed registrations, day rollover, children, bulk, failure, mobile');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
