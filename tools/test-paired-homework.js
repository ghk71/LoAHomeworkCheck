// Local fixture only. Exercise the same task controls in both columns.
const assert=require('node:assert/strict');
const path=require('node:path');
const {chromium}=require('playwright');
(async()=>{
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const page=await browser.newPage({viewport:{width:1512,height:960}});
    const errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    page.setDefaultTimeout(4000);
    await page.route('**/*',r=>{
      const {pathname}=new URL(r.request().url());
      if(pathname==='/index.html'||pathname==='/shared-settings.js')return r.fulfill({path:pathname.slice(1)});
      return r.fulfill({contentType:'text/javascript',body:pathname.endsWith('supabase.min.js')?'window.supabase={createClient:()=>({})}':''});
    });
    await page.goto('http://localhost/index.html');
    await page.evaluate(()=>{
      localStorage.setItem('la_test_now',String(Date.parse('2026-11-10T10:00:00+09:00')));
      state.accounts=['본계정','부계정','세 번째','숨김'].map((name,i)=>({name,id:'a'+i}));
      state.hiddenAccounts.add('a3');state.selectedAccount='a0';state.hideCompleted=false;
      const task=(id,name,reset_type='daily')=>({id,name,reset_type,reset_day:3});
      for(const [i,a] of state.accounts.entries()){
        state.expTasks[a.id]=[task('exp'+i,'원정대 의뢰'),task('shop'+i,'주간 상점','weekly')];
        for(let j=0;j<7;j++){
          const id='c'+i+j;
          state.chars.push({id,name:['서리','달빛','별빛','하늘'][i]+(j+1),account_id:a.id,class_name:'바드',item_level:1780,combat_power:9700});
          state.tasks[id]=[task('d'+id,'가디언 토벌'),task('e'+id,'혼돈의 균열'),task('w'+id,'주간 의뢰','weekly'),
            {...task('m'+id,'길드 상점','weekly'),activate_day:2}];
          state.raidTasks[id]=[{id:'r'+id,character_id:id,name:'세르카',preset_id:'preset'}];
        }
      }
      sb={rpc:async(name,args)=>{window.lastOrder=args;return {error:null};},from(table){
        const rows={raid_presets:[{id:'preset',name:'세르카',difficulty:'하드'}],raid_parties:[{id:'party',preset_id:'preset'}],
          raid_party_members:[{id:'member',party_id:'party',character_id:'c10'}]}[table]||[];
        return {select(){return this;},order(){return this;},eq(){return this;},in(k,ids){
          if(k==='character_id')window.raidOwners=ids;return this;
        },range(){return {data:rows};}};
      }};
      document.getElementById('setup').style.display='none';
      document.getElementById('app').classList.add('active');render();
    });
    const el=s=>page.locator(s),panels=el('.pair-column'),left=panels.first(),right=panels.last();
    const capture=async name=>{
      if(process.env.GROWTH_PREVIEW)await page.screenshot({path:path.join(process.env.GROWTH_PREVIEW,'pair-'+name+'.png')});
    };
    await el('.pair-button').click();
    await right.locator('#task-dc10 .check').click();
    assert.equal(await panels.count(),2);
    assert.equal(await el('.pair-heading select').last().locator('option').count(),3);
    assert.equal(await el('#task-dc00 .check.on').count(),0);
    assert.equal(await el('#task-dc10 .check.on').count(),1);
    await el('#task-exp0 .check').click();
    assert.equal(await el('#task-exp1 .check.on').count(),0);
    assert.ok(await page.evaluate(()=>raidOwners.includes('c00')&&raidOwners.includes('c10')));
    assert.ok(await page.evaluate(()=>state.raidTasks.c10[0].has_party_link));
    await capture('daily');
    await left.locator('.grid').evaluate(e=>e.scrollTop=150);
    await el('#task-ec10 .check').click();
    await page.waitForFunction(()=>document.querySelector('.pair-column .grid').scrollTop>100);
    await el('[data-mode=weekly]').click();
    await right.getByRole('button',{name:'길드 상점 일괄 완료'}).click();
    assert.equal(await right.locator('.closing-head .tag').innerText(),'7/7 완료');
    assert.equal(await left.locator('.closing-head .tag').innerText(),'0/7 완료');
    assert.equal(await left.locator('.closing-head').getAttribute('aria-expanded'),'true');
    await right.locator('.closing-head').click();
    await capture('weekly');
    // Leave less than a single wheel tick in each scroll container.
    await page.evaluate(()=>{
      document.body.style.paddingBottom='500px';
      document.querySelectorAll('.pair-column:first-child .char-card .card-main').forEach(e=>e.style.minHeight='1100px');
    });
    for(const direction of [-1,1]){
      const pos=await page.evaluate(dir=>{
        const grid=document.querySelector('.pair-column .grid');
        const cards=grid.querySelectorAll('.char-card .card-body');
        const card=dir>0?cards[cards.length-1]:cards[0];
        window.scrollTo(0,dir>0?0:120);
        grid.scrollTop=dir>0?grid.scrollHeight-grid.clientHeight-15:15;
        card.scrollTop=dir>0?card.scrollHeight-card.clientHeight-5:5;
        const b=card.getBoundingClientRect(),g=grid.getBoundingClientRect();
        const before=[card.scrollTop,grid.scrollTop,scrollY];
        window.wheelDelta=()=>[card.scrollTop,grid.scrollTop,scrollY].map((v,i)=>(v-before[i])*dir);
        window.wheelFrames=[];
        window.sampleWheel=()=>{
          window.wheelFrames.push(window.wheelDelta().reduce((sum,n)=>sum+n,0));
          if(window.wheelFrames.length<100&&window.wheelFrames.at(-1)<60)requestAnimationFrame(window.sampleWheel);
        };
        requestAnimationFrame(window.sampleWheel);
        return {x:b.left+60,y:(Math.max(b.top,g.top)+Math.min(b.bottom,g.bottom))/2};
      },direction);
      await page.mouse.move(pos.x,pos.y);
      if(direction>0)await page.waitForTimeout(340);
      await page.mouse.wheel(0,direction*100);
      await page.waitForFunction(()=>window.wheelDelta()[2]===40&&!homeworkWheel);
      assert.deepEqual(await page.evaluate(()=>window.wheelDelta()),[5,15,40]);
      assert.ok(await page.evaluate(()=>new Set(window.wheelFrames).size>=4));
      await page.mouse.wheel(0,direction*20);
      await page.waitForFunction(()=>window.wheelDelta()[2]===60&&!homeworkWheel);
    }
    await page.evaluate(()=>{
      localStorage.setItem('la_url','https://example.supabase.co');
      localStorage.setItem('la_key','test');
      window.scrollTo(0,0);
      openSettings();
    });
    const slider=async(id,value)=>el('#wheel-'+id).evaluate((input,value)=>{
      input.value=value;input.dispatchEvent(new Event('input'));
    },value);
    await slider('speed',50);
    await slider('smooth',0);
    await slider('dwell',500);
    assert.equal(await el('#wheel-dwell-value').innerText(),'0.5초');
    assert.equal(await el('#wheel-speed-value').innerText(),'0.5배');
    assert.equal(await el('#wheel-smooth-value').innerText(),'끄기');
    await el('#wheel-preview').hover();
    await page.mouse.wheel(0,100);
    await page.waitForFunction(()=>document.getElementById('wheel-preview').scrollTop===30&&!homeworkWheel);
    await el('#modal-settings .modal-foot').getByText('취소').click();
    assert.deepEqual(await page.evaluate(()=>wheelSettings),{speed:100,smooth:50,dwell:300});
    await page.evaluate(()=>openSettings());
    await slider('speed',150);
    await slider('smooth',0);
    await slider('dwell',0);
    await el('#settings-save').click();
    assert.deepEqual(await page.evaluate(()=>prefs.json(WHEEL_KEY)),{speed:150,smooth:0,dwell:0});
    assert.equal(await el('.pair-column').count(),2);
    assert.equal(await page.evaluate(()=>{
      const card=document.querySelector('.pair-column .char-card .card-body');
      card.scrollTop=0;
      card.dispatchEvent(new WheelEvent('wheel',{bubbles:true,cancelable:true,deltaY:100}));
      return card.scrollTop;
    }),90);
    await page.evaluate(()=>openSettings());
    await slider('dwell',300);
    await el('#settings-save').click();
    assert.equal(await page.evaluate(()=>prefs.json(WHEEL_KEY).dwell),300);
    const positions=await page.evaluate(()=>{
      const grid=document.querySelector('.pair-column .grid');
      const [first,next]=grid.querySelectorAll('.char-card .card-body');
      grid.scrollTop=200;first.scrollTop=next.scrollTop=0;
      const sample=[];
      let now=1000;
      const clock=performance.now;
      performance.now=()=>now;
      function tick(card,delta,ms){
        now+=ms;
        card.dispatchEvent(new WheelEvent('wheel',{bubbles:true,cancelable:true,deltaY:delta}));
        sample.push([grid.scrollTop,first.scrollTop,next.scrollTop]);
      }
      try{
        first.dispatchEvent(new PointerEvent('pointerover',{bubbles:true}));
        tick(first,100,20);
        next.dispatchEvent(new PointerEvent('pointerover',{bubbles:true}));
        tick(next,100,160);
        tick(next,100,170);
        tick(next,100,350);
        tick(next,-100,10);
        tick(next,100,10);
      }finally{performance.now=clock;}
      return sample;
    });
    assert.deepEqual(positions,[[290,0,0],[380,0,0],[470,0,0],[470,0,90],[470,0,0],[470,0,90]]);
    await page.evaluate(()=>openSettings());
    await el('.wheel-options button').click();
    await capture('scroll-settings');
    await el('#settings-save').click();
    assert.deepEqual(await page.evaluate(()=>wheelSettings),{speed:100,smooth:50,dwell:300});
    await page.evaluate(()=>{
      localStorage.removeItem('la_url');localStorage.removeItem('la_key');
      document.body.style.paddingBottom='';
      window.scrollTo(0,0);
      document.querySelector('.pair-column .grid').scrollTop=0;
      render();
    });
    await right.getByLabel('레이드 체크').first().click();
    assert.equal(await left.getByLabel('레이드 체크').first().getAttribute('aria-pressed'),'false');
    await right.locator('.growth-link').first().click();
    assert.equal(await el('.growth-identity b').innerText(),'달빛1');
    await el('.growth-jump button').first().click();
    await page.waitForFunction(()=>document.querySelector('.pair-column .grid').scrollTop>100);
    await right.locator('.pair-heading select').selectOption('a2');
    await right.locator('#task-dc20').waitFor();
    assert.deepEqual(await page.evaluate(()=>prefs.json(PAIR_KEY)),{active:true,ids:['a0','a2']});
    await el('.pair-button').click();
    assert.equal(await panels.count(),0);
    await el('.pair-button').click();
    await right.locator('#task-dc20').waitFor();
    await left.locator('.pair-heading select').selectOption('a2');
    await left.locator('#task-dc20').waitFor();
    assert.deepEqual(await page.evaluate(()=>state.pairIds),['a2','a0']);
    await right.locator('.char-head').first().dragTo(right.locator('.char-head').nth(1));
    assert.deepEqual(await page.evaluate(()=>window.lastOrder.p_ids.slice(0,2)),['c01','c00']);
    assert.equal(await left.locator('.char-name-text').first().innerText(),'별빛1');
    for(const width of [1280,1024,768]){
      await page.setViewportSize({width,height:800});
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
      assert.ok(await el('.pair-column .grid').evaluateAll(els=>els.every(e=>e.scrollWidth<=e.clientWidth+1)));
    }
    await page.setViewportSize({width:390,height:844});
    await el('.pair-link').last().click();
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
    await capture('mobile');
    await page.evaluate(()=>openSettings());
    await capture('scroll-mobile');
    assert.ok(await el('#modal-settings .modal-body').evaluate(e=>e.scrollWidth<=e.clientWidth+1));
    await page.keyboard.press('Escape');
    await page.evaluate(()=>toggleHideAccount(null,'a2'));
    assert.equal(await panels.count(),0);
    assert.equal(await el('#task-dc20').count(),0);
    assert.deepEqual(errors,[]);
    console.log('PASS: paired daily, account, closing, raid, growth, scroll, swap, preferences, hidden accounts and mobile');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
