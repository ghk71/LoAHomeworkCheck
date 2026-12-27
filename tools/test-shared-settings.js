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
        const path=new URL(r.request().url()).pathname;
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
          from:()=>({upsert:rows=>queryPrefs('import',rows),select(){return this;},order(){return this;},like(){this.viewer=true;return this;},
            async range(start,end){
              const rows=(await queryPrefs('select')).filter(row=>!this.viewer||row.key.startsWith('la_day_groups_'));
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
    assert.deepEqual(await a.evaluate(()=>Promise.all(['1','2'].map(v=>prefs.setItem('la_global_memo',v)))),[true,true]);
    assert.equal(await b.evaluate(()=>prefs.setItem('la_global_memo','stale')),false);
    const before=writes.length;
    assert.equal(await b.evaluate(async()=>{
      await prefs.load(client,true);await prefs.setItem('la_sch_filter_v','[]');
      return prefs.getItem('la_global_memo');
    }),null);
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
    await a.addInitScript(()=>{
      localStorage.la_url='http://localhost';localStorage.la_key='test';
      const rows={accounts:[{id:'a',name:'본계정',growth_items:[{id:'legacy',name:'이전'}]}],
        characters:[{id:'c',account_id:'a',name:'캐릭터',guardian_frontier:{main:1}}],tracker_preferences:[{key:'la_daily_hidden_chars',value:'["c"]'}],
        tasks:Array.from({length:1001},(_,i)=>({id:'t'+i,name:'숙제'+i,reset_type:'daily',character_id:'c'})),
        expedition_tasks:[],raid_tasks:[{id:'r',character_id:'c',name:'레이드',temp_week_start_date:'2020-01-01'}],one_time_tasks:[{id:'o',name:'일회용',owner_type:'character',owner_id:'missing'}]};
      rows.tasks[1].name=rows.tasks[0].name;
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
    await a.fill('#q','숙제1000');assert.equal(await count(),1);
    await a.click('#list button');assert.match(await a.innerText('pre'),/t1000/);await a.keyboard.press('Escape');
    await a.fill('#q','');
    for(const [flag,n] of [['숨김',1001],['구조 오류',2],['중복 의심',2],['일시중지',2],['기존 공용',1],['다른 주차',1]]){
      await a.selectOption('#flag',flag);assert.equal(await count(),n,flag);
    }
    await a.setViewportSize({width:390,height:844});
    assert.ok(await a.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    assert.deepEqual(errors,[]);
    console.log('PASS: preferences migration, two clients, stale writes, viewer/test isolation, one-time undo, 1005 rows, orphan/cycle/duplicate/hidden/paused and mobile');
  }finally{await browser.close();await db.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
