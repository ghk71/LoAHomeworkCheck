// Local Edge fixtures; never connect to Supabase.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
(async()=>{
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const page=await browser.newPage({viewport:{width:1240,height:740}}),errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    page.setDefaultTimeout(3500);
    await page.route('**/*',route=>{
      const path=new URL(route.request().url()).pathname;
      if(/^\/images\/(raid|classes)\/\w+\.png$/.test(path))return route.fulfill({path:'.'+path,contentType:'image/png'});
      if(path==='/raid.html')return route.fulfill({contentType:'text/html',body:fs.readFileSync('raid.html','utf8').replace(/^  init\(\);$/m,'  if(!location.search.includes("fixture"))init();')});
      return route.fulfill({contentType:'text/javascript',body:path.endsWith('supabase.min.js')?'window.supabase={createClient:()=>window.mock}':''});
    });
    await page.route('**/shared-settings.js',r=>r.fulfill({path:'shared-settings.js',contentType:'text/javascript'}));
    await page.goto('http://localhost/raid.html?fixture');
    await page.evaluate(()=>{
      const week=getWeekKey(0);
      weekOffset=1;
      const account=(id,name,parent_account_id)=>({id,name,parent_account_id});
      accounts=[account('a','본계정'),account('b','다른 계정'),account('sub','별도 부계정','a'),{...account('hidden','숨김'),hide_from_filters:true}];
      allChars=Array.from({length:11},(_,i)=>({id:'c'+i,name:'캐릭터'+i,account_id:['sub','b','hidden'][i-8]||'a',class_name:'가디언나이트'}));
      raids=[{id:'solo',name:'벨가르딘',difficulty:'동료 노말'},{id:'hard',name:'세르카',difficulty:'하드'},{id:'master',name:'지평의 성당',difficulty:'마스터'}];
      raids.forEach((p,i)=>p.icon_url='images/raid/'+['Belga','Serka','Seongdang'][i]+'.png');
      allChars.forEach(ch=>ch.icon_url='images/classes/hollyknight.png');
      const task=(i,preset_id)=>({id:i+preset_id,character_id:'c'+i,preset_id});
      const tasks=allChars.map((ch,i)=>task(i,'hard'));
      tasks.push(task(1,'solo'),task(1,'master'),task(3,'solo'),task(6,'solo'),task(7,'solo'),{...task(0,'solo'),temp_week_start_date:getWeekKey(1)});
      Object.assign(tasks[1],{last_completed_at:new Date(weekScheduleWindow(0).wsMs-1).toISOString(),is_completed:true});
      Object.assign(tasks[7],{last_completed_at:appNowIso(),is_completed:true});
      parties=[0,2,4,5,6].map(i=>({id:'p'+i,preset_id:'hard',party_size:4,members:[{character_id:'c'+i,slot_index:0,party_id:'p'+i}]}));
      Object.assign(parties[3],{is_temporary:true,temp_week_start_date:week});
      Object.assign(parties[4],{is_temporary:true,temp_week_start_date:getWeekKey(1)});
      schedules=[2,4].map(i=>({id:'s'+i,party_id:'p'+i,is_fixed:true}));
      const override=(i,cid)=>({schedule_id:'s'+i,week_start_date:week,slot_overrides:{0:cid},temp_changes:{removed:{['c'+i]:{task_id:i+'hard'}}}});
      const changes=[override(2,'c3'),override(4,'c2')];
      changes.forEach(o=>overrides[overrideKey(o.schedule_id,week)]=o);
      for(const task of tasks)(raidTasksAll[task.character_id]??=[]).push(task);
      const tables={accounts,characters:allChars,raid_presets:raids,raid_tasks:tasks,raid_parties:parties,raid_party_members:parties.flatMap(p=>p.members),raid_schedules:schedules,raid_schedule_overrides:changes};
      window.writes=[];
      sb={from:table=>({
        select(){return this;},order(){return this;},eq(key,value){if(key==='id')this.id=value;return this;},
        range(){return Promise.resolve({data:structuredClone(tables[table])});},
        update(patch){this.patch=patch;return this;},
        single(){
          if(window.fail)return {error:{message:'error'}};
          window.writes.push([this.id,this.patch.is_completed]);
          Object.assign(tasks.find(t=>t.id===this.id),this.patch);
          return {data:{id:this.id}};
        }
      })};
    });
    await page.click('#tab-personal');
    const ids=()=>page.locator('.personal-task').evaluateAll(nodes=>nodes.map(n=>n.dataset.task));
    assert.deepEqual(await ids(),['1solo','1hard','1master','3solo','4hard','6solo','6hard','7solo','7hard']);
    assert.equal(await page.locator('.personal-account').count(),3);
    assert.equal(await page.locator('[data-task="4hard"] .personal-label').textContent(),'임시해제');
    assert.equal(await page.locator('.personal-title .personal-count').textContent(),'1/9');
    const task=page.locator('[data-task="1hard"]');
    await task.click();
    assert.equal(await task.getAttribute('aria-pressed'),'true');
    await task.click();
    await page.evaluate(()=>window.fail=true);
    await task.click();
    assert.equal(await task.getAttribute('aria-pressed'),'false');
    await page.evaluate(()=>window.fail=false);
    await page.evaluate(()=>document.querySelectorAll('.toast').forEach(t=>t.remove()));
    await page.locator('.personal-kind').last().click();
    assert.deepEqual(await ids(),['1solo','3solo','6solo','7solo']);
    await page.locator('.personal-only input').check();
    await page.click('[data-task="1solo"]');
    assert.deepEqual(await ids(),['3solo','6solo','7solo']);
    await page.locator('.personal-kind').first().click();
    await page.locator('.personal-only input').uncheck();
    if(process.env.PERSONAL_PREVIEW)await page.screenshot({path:'personal-review.png'});
    await page.locator('.personal-account').nth(1).click();
    assert.deepEqual(await ids(),['8hard']);
    await page.setViewportSize({width:390,height:780});
    await page.locator('.personal-account').first().click();
    assert.ok(await page.evaluate(()=>['.personal-list','.personal-bar','.personal-card'].every(s=>{const el=document.querySelector(s);return el.scrollWidth<=el.clientWidth;})));
    assert.ok(await page.evaluate(()=>[...document.querySelectorAll('.personal-card')].every((el,i,all)=>!i||el.getBoundingClientRect().top>=all[i-1].getBoundingClientRect().bottom)));
    if(process.env.PERSONAL_PREVIEW)await page.screenshot({path:'personal-mobile.png'});
    await page.evaluate(()=>{localStorage.la_test_now=Date.now();switchTab('personal');});
    await task.click();
    assert.equal(await task.getAttribute('aria-pressed'),'true');
    assert.deepEqual(await page.evaluate(()=>window.writes),[['1hard',true],['1hard',false],['1solo',true]]);
    await page.evaluate(()=>{localStorage.la_test_now=weekScheduleWindow(0).weMs;refreshPersonalWeek();});
    assert.equal(await task.getAttribute('aria-pressed'),'false');
    await page.evaluate(async()=>{localStorage.removeItem('la_test_now');await openPersonalRaids();});
    assert.equal(await task.getAttribute('aria-pressed'),'false');
    assert.equal(await page.locator('[data-task="1solo"]').getAttribute('aria-pressed'),'true');
    await page.addInitScript(()=>{
      localStorage.la_url='http://localhost';localStorage.la_key='test';
      window.dbCalls=[];
      window.mock={
        rpc:async name=>{window.dbCalls.push(name);return {};},
        from:table=>{
          window.dbCalls.push(table);
          return {select(){return this;},eq(){return this;},order(){return this;},
            async range(){return {data:[],count:0};},insert(row){this.row=row;return this;},
            async single(){return {data:{...this.row,id:'comment',created_at:new Date().toISOString()}};}
          };
        }
      };
    });
    await page.goto('http://localhost/raid.html');
    await page.locator('#view-schedule').waitFor({state:'visible'});
    await page.evaluate(async()=>{
      document.getElementById('notice-comment-content').value='이번 주 일정 확인';
      await submitNoticeComment();
    });
    assert.equal(await page.locator('.notice-comment-content').textContent(),'이번 주 일정 확인');
    assert.ok(await page.evaluate(()=>window.dbCalls.includes('cleanup_raid_week_rollover_atomic')));
    for(const query of ['s=retired&u=example','viewer=retired']){
      await page.goto('http://localhost/raid.html?'+query);
      assert.match(await page.locator('body').innerText(),/사용이 종료된 링크/);
      assert.equal(await page.evaluate(()=>!!sb),false);
      assert.deepEqual(await page.evaluate(()=>window.dbCalls),[]);
    }
    assert.deepEqual(errors,[]);
    console.log('PASS: personal tabs, weekly completion, unplaced, temporary removal and reassignment, account filters, save/undo/error, test mode and retired links, mobile layout');
  }finally{await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
