// No live Supabase calls. Use an isolated DB and intercept every browser request.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {PGlite}=require('@electric-sql/pglite');
(async()=>{
  const sql=fs.readFileSync('supabase/migrations/20261230_tracker_preferences.sql','utf8').trim();
  assert.ok(fs.readFileSync('schema.sql','utf8').replaceAll('\r','').includes(sql.replaceAll('\r','')));
  const db=new PGlite(),browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    await db.exec('create role anon; create role authenticated;');
    await db.exec(sql);await db.exec(sql);
    const errors=[],writes=[];
    async function newPage(){
      const page=await browser.newPage();
      page.setDefaultTimeout(4000);
      page.on('pageerror',e=>errors.push(e.message));
      await page.route('**/*',r=>{
        const url=new URL(r.request().url()),path=url.pathname;
        if(path==='/shared-settings.js'&&!url.searchParams.has('v')){
          const stale=fs.readFileSync('shared-settings.js','utf8').replace(",'la_homework_wheel'",'');
          return r.fulfill({contentType:'text/javascript',body:stale});
        }
        if(['/DB.html','/index.html','/shared-settings.js'].includes(path))return r.fulfill({path:'.'+path,contentType:path.endsWith('.js')?'text/javascript':'text/html'});
        return r.fulfill({contentType:'text/javascript',body:'window.supabase={createClient:()=>window.mock}'});
      });
      await page.exposeFunction('queryPrefs',async(method,p)=>{
        if(method==='select')return (await db.query('select * from tracker_preferences order by key')).rows;
        writes.push(method);
        if(method==='import'){
          for(const r of p)await db.query('insert into tracker_preferences(key,value) values($1,$2) on conflict do nothing',[r.key,r.value]);
          return {};
        }
        try{
          const result=await db.query('select save_tracker_preference($1,$2,$3) as revision',[p.p_key,p.p_value,p.p_revision]);
          return {data:result.rows[0].revision};
        }catch(e){return {error:{message:e.message}};}
      });
      await page.goto('http://localhost/index.html');
      await page.evaluate(()=>{
        window.client={
          from:()=>({upsert:rows=>queryPrefs('import',rows),select(){return this;},order(){return this;},
            async range(start,end){
              const rows=await queryPrefs('select');
              return {data:rows.slice(start,end+1),count:rows.length};
            }}),
          rpc:queryPrefs
        };
      });
      return page;
    }
    const a=await newPage(),b=await newPage();
    assert.equal(await a.evaluate(async()=>{
      localStorage.la_daily_hidden_chars='["c"]';localStorage.la_key='private';
      await prefs.load(client);
      return localStorage.getItem('la_daily_hidden_chars');
    }),null);
    assert.equal((await db.query('select * from tracker_preferences')).rows.length,1);
    assert.deepEqual(await b.evaluate(async()=>{await prefs.load(client);return prefs.json('la_daily_hidden_chars',[]);}),['c']);
    await a.evaluate(()=>prefs.setItem('la_growth_content_phases',JSON.stringify({'레이드':['트라이','숙련']})));
    assert.deepEqual(await b.evaluate(async()=>{await prefs.load(client);return growthPhases('레이드');}),['트라이','숙련']);
    assert.deepEqual(await a.evaluate(()=>Promise.all(['1','2'].map(v=>prefs.setItem('la_global_memo',v)))),[true,true]);
    assert.equal(await b.evaluate(()=>prefs.setItem('la_global_memo','stale')),false);
    await a.evaluate(async()=>{
      localStorage.la_url='http://localhost';
      openSettings();
      setWheelControls({speed:75,smooth:80});
      const write=prefs.setItem;
      prefs.setItem=()=>{throw new Error('공유 설정 키 오류: la_homework_wheel');};
      try{await saveSettings();}finally{prefs.setItem=write;}
    });
    assert.ok(await a.locator('#settings-save').isEnabled());
    assert.ok(await a.locator('#modal-settings').isVisible());
    await a.locator('#settings-save').click();
    await a.locator('#modal-settings').waitFor({state:'hidden'});
    assert.deepEqual(await b.evaluate(async()=>{await prefs.load(client);return prefs.json(WHEEL_KEY);}),{speed:75,smooth:80,dwell:300});
    const before=writes.length;
    const done=await b.evaluate(async()=>{
      localStorage.la_test_now=String(Date.now());await prefs.load(client);
      await prefs.setItem('la_global_memo','test');
      state.accounts=[{id:'a',name:'계정'}];state.selectedAccount='a';state.chars=[{id:'c',account_id:'a',name:'캐릭터'}];
      state.oneTimeTasks.character.c=[{id:'one',name:'할 일',is_completed:false}];setMode('growth');
      await completeOneTimeTask('one','character','c');
      localStorage.la_test_now=String(Date.now()+14*86400000);renderGrowth();
      const visible=document.querySelectorAll('.one-time-row').length;
      document.querySelector('.one-time-section-actions input').click();
      const stored=document.querySelectorAll('.one-time-row.completed').length;
      await completeOneTimeTask('one','character','c');
      return [visible,stored,document.querySelectorAll('.one-time-row:not(.completed)').length];
    });
    assert.deepEqual(done,[0,1,1]);assert.equal(writes.length,before);
    for(const mode of ['weekly','growth']){
      await b.goto('http://localhost/index.html?mode='+mode);
      assert.equal(await b.evaluate(()=>state.mode),mode);
    }
    await a.addInitScript(()=>{
      localStorage.la_url='http://localhost';localStorage.la_key='test';
      const rows={accounts:[{id:'a',name:'본계정',growth_items:[{id:'legacy',name:'이전'}]}],
        characters:[{id:'c',account_id:'a',name:'캐릭터',guardian_frontier:{main:1}}],tracker_preferences:[{key:'la_daily_hidden_chars',value:'["c"]'}],
        tasks:Array.from({length:1001},(_,i)=>({id:'t'+i,name:'숙제'+i,reset_type:'daily',character_id:'c'})),
        expedition_tasks:[],raid_tasks:[{id:'r',character_id:'c',name:'레이드',temp_week_start_date:'2020-01-01'}],one_time_tasks:[{id:'o',name:'일회용',owner_type:'character',owner_id:'missing'}]};
      rows.raid_presets=[];
      rows.tasks[1].name=rows.tasks[0].name;
      rows.tasks[0].clone_group_id=rows.tasks[1].clone_group_id='clone-alpha';
      rows.tasks[3].parent_id='t3';rows.tasks[4].is_paused=true;rows.tasks[5].parent_id='t4';
      window.mock={from:table=>({
        select(){return this;},order(){return this;},in(){return this;},
        range:start=>({data:rows[table].slice(start,start+200),count:rows[table].length})
      })};
    });
    await a.goto('http://localhost/DB.html');
    await a.waitForSelector('#types button');
    const count=()=>a.evaluate(()=>filtered.length);
    assert.equal(await count(),1005);
    assert.equal(await a.locator('#cards .task-open').count(),1005);
    assert.equal(await a.locator('.task-row.child').count(),1);
    await a.click('#accounts button:nth-child(2)');
    assert.equal(await count(),1004);
    await a.click('.clone');
    assert.equal(await count(),2);
    await a.click('#clear');
    await a.fill('#q','숙제1000');assert.equal(await count(),1);
    await a.click('.task-open');assert.match(await a.innerText('pre'),/t1000/);await a.keyboard.press('Escape');
    await a.click('#table-mode');
    await a.click('#list button');assert.match(await a.innerText('pre'),/t1000/);await a.keyboard.press('Escape');
    await a.fill('#q','');
    await a.click('#next');assert.equal(await a.innerText('#pages'),'2 / 13');
    await a.click('#card-mode');
    for(const [flag,n] of [['숨김',1001],['구조 오류',2],['중복 의심',2],['일시중지',2],['기존 공용',1],['다른 주차',1]]){
      await a.selectOption('#flag',flag);assert.equal(await count(),n,flag);
    }
    await a.setViewportSize({width:390,height:844});
    await a.click('#clear');
    for(const file of ['index','overview','party_generation','raid','DB']){
      const html=fs.readFileSync(file+'.html','utf8');
      assert.match(html.match(/<nav class="page-nav">[\s\S]*?<\/nav>/)[0],/href="DB.html"/);
    }
    const tab=await a.locator('.page-nav a.active').boundingBox();
    assert.ok(tab.x>=0&&tab.x+tab.width<=390);
    assert.ok(await a.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    if(process.env.GROWTH_PREVIEW){
      await a.evaluate(()=>{
        const names=['달빛','하늘','불꽃','아침별'],classes=['건슬링어','기상술사','버서커','바드'];
        const chars=names.map((name,i)=>({name,id:'c'+i,class_name:classes[i],item_level:1800-i*5,combat_power:8500-i*250,account_id:'a'}));
        const tasks=chars.flatMap(ch=>['혼돈의 균열','가디언 토벌','주간 체크','주간 상점','길드 기부','주간 교환'].map((name,i)=>({
          name,character_id:ch.id,id:ch.id+i,reset_type:i<2?'daily':'weekly',parent_id:i===3||i===4?ch.id+'2':null,
          is_completed:i===1,rest_enabled:i===0,rest_current:40,rest_max:200
        })));
        accounts=[{id:'a',name:'본계정'},{id:'b',name:'부계정',parent_account_id:'a'}];
        records=inspect({accounts,characters:chars,tasks,raid_presets:[],tracker_preferences:[{key:'la_daily_hidden_chars',value:'["c2"]'}],
          expedition_tasks:['원정대 숙제','길드 기부','월드 보스'].map((name,i)=>({name,id:'a'+i,account_id:'a',reset_type:i===2?'weekly':'daily'})),
          raid_tasks:chars.map(ch=>({id:'r'+ch.id,character_id:ch.id,name:'지평의 성당',difficulty:'3단계'})),one_time_tasks:[]});
        clearFilters();
      });
      for(const width of [390,1480]){
        await a.setViewportSize({width,height:870});
        await a.screenshot({path:process.env.GROWTH_PREVIEW+'/growth-db'+width+'.png'});
      }
    }
    assert.deepEqual(errors,[]);
    console.log('PASS: preferences migration, two clients, stale writes, test isolation, one-time undo, 1005 rows, orphan/cycle/duplicate/hidden/paused and mobile');
  }finally{await browser.close();await db.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
