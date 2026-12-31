// Use an isolated Postgres instance and block all external browser requests.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {PGlite}=require('@electric-sql/pglite');
const preview=process.env.GROWTH_PREVIEW;
const read=file=>fs.readFileSync(file,'utf8').replaceAll('\r','');
(async()=>{
  const db=new PGlite();
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const sql=read('supabase/migrations/20261229_growth_notes.sql');
    assert.ok(read('schema.sql').includes(sql.trim()));
    await db.exec(`create role anon;create role authenticated;
      create table accounts(id uuid primary key default gen_random_uuid(),name text);
      create table characters(id uuid primary key default gen_random_uuid(),account_id uuid,name text,skill_settings jsonb not null default '[]');
      insert into accounts(name) values('본계정'),('두 번째 계정');
      insert into characters(account_id,name) select id,'테스트' from accounts;
      update characters set skill_settings='[{"id":"old","name":"기본 세팅","code":"1234"}]';`);
    await db.exec(sql);await db.exec(sql);
    const accs=(await db.query('select * from accounts order by name desc')).rows;
    const chars=(await db.query('select * from characters')).rows;
    const char=chars.find(c=>c.account_id===accs[0].id);
    const writes=[];
    const save=async p=>{
      writes.push(p);
      await db.query('select save_growth_list_atomic($1,$2,$3,$4,$5)',[p.p_scope,p.p_owner_id,p.p_field,
        p.p_before==null?null:JSON.stringify(p.p_before),JSON.stringify(p.p_after)]);
    };
    const page=await browser.newPage({viewport:{width:1320,height:900}}),errors=[];
    page.setDefaultTimeout(4000);
    page.on('pageerror',err=>errors.push(err.message));page.on('dialog',d=>d.accept());
    await page.exposeFunction('localSave',save);
    await page.route('**/*',r=>{
      const path=new URL(r.request().url()).pathname;
      if(path==='/index.html')return r.fulfill({contentType:'text/html',body:read('index.html')});
      if(/^\/images\/(classes|homework)\/\w+\.png$/.test(path)&&fs.existsSync('.'+path))return r.fulfill({contentType:'image/png',path:'.'+path});
      return r.fulfill({contentType:'text/javascript',body:path.endsWith('supabase.min.js')?'window.supabase={createClient:()=>({})}':''});
    });
    await page.route(url=>url.pathname==='/shared-settings.js',r=>r.fulfill({path:'shared-settings.js',contentType:'text/javascript'}));
    await page.goto('http://localhost/index.html');
    await page.evaluate(({accs,char,chars})=>{
      state.accounts=accs;state.selectedAccount=accs[0].id;
      const classes=['건슬링어','기상술사','버서커','바드','도화가','브레이커','홀리나이트'];
      const images=['gun','kisang','berserker','bard','dohwaga','braker','hollyknight'];
      state.chars=classes.map((class_name,i)=>({...char,id:i?'temp'+i:char.id,name:['달빛','하늘','불꽃','아침별','이슬','태양','별빛'][i],class_name,icon_url:'images/classes/'+images[i]+'.png',combat_power:8200-i*300,skill_settings:i?[]:char.skill_settings}));
      state.chars.push(chars.find(c=>c.account_id!==char.account_id));
      document.getElementById('setup').style.display='none';document.getElementById('app').classList.add('active');
      loadRaidMetaForCurrent=async()=>{};
      sb={rpc:async(name,p)=>{if(name!=='save_growth_list_atomic')throw new Error(name);await window.localSave(p);return {error:null};}};
      Object.defineProperty(navigator,'clipboard',{value:{writeText:async text=>{window.copied=text;}}});
      updateClock();render();
    },{accs,char,chars});
    const loc=s=>page.locator(s);
    const shot=async name=>{
      if(!preview)return;
      await page.evaluate(async()=>{
        document.getElementById('toast').classList.add('hidden');
        await Promise.all([...document.querySelectorAll('.growth-page img')].map(img=>img.decode()));
      });
      await page.screenshot({path:preview+'/'+name+'.png',fullPage:true});
      await page.evaluate(()=>document.getElementById('toast').classList.remove('hidden'));
    };
    const settled=()=>page.waitForFunction(()=>!growthView.busy.size&&!growthEdit?.saving);
    const submit=async()=>{await page.click('#growth-save');await settled();await loc('#modal-growth').waitFor({state:'hidden'});};
    await page.click('[data-mode=growth]');
    assert.equal(await loc('.growth-line').count(),5);
    await page.waitForFunction(()=>[...document.querySelectorAll('.growth-line img')].filter(img=>img.naturalWidth).length===5);
    assert.equal(await loc('.weekly .growth-line').count(),2);
    assert.equal(await loc('.growth-note').count(),1);
    await page.click('.growth-copy');assert.equal(await page.evaluate(()=>window.copied),'1234');
    await loc('.growth-owner').nth(1).click();await shot('growth-empty');
    assert.equal(await loc('.growth-starters button').count(),3);
    await loc('.growth-owner').first().click();
    await loc('.growth-mark').first().click();await settled();
    assert.equal(await loc('.growth-mark').first().getAttribute('aria-pressed'),'true');
    await assert.rejects(save(writes[0]),/다른 창/);
    await loc('.growth-line .growth-tool').nth(1).click();
    await page.click('[data-period=weekly]');await submit();
    assert.equal(await loc('.weekly .growth-line').count(),3);
    await loc('.growth-add').first().click();await page.fill('#growth-name','추가 항목');await submit();
    await loc('.growth-line').filter({hasText:'추가 항목'}).locator('.growth-tool').click();
    await page.click('#growth-delete');await settled();assert.equal(await loc('.growth-line').count(),5);
    await loc('.notes .growth-add').click();
    await page.fill('#growth-name','증명 · 단일 보스');
    await page.click('.growth-stage button');
    const longCode='a+b/c='.repeat(1800);
    await page.fill('#growth-code',longCode);
    await page.fill('#growth-combo','Q → W → E → R\n스킬 재사용 대기 중에는 A → S → D');
    await submit();
    await loc('.growth-copy').last().click();assert.equal(await page.evaluate(()=>window.copied),longCode);
    await page.click('[title="콤보 복사"]');assert.match(await page.evaluate(()=>window.copied),/A → S → D/);
    await loc('[title="세팅 복제"]').last().click();await page.fill('#growth-name','증명 · 연계 세팅');
    await loc('.growth-stage button').nth(1).click();await page.fill('#growth-code','');
    await page.fill('#growth-combo','S → D → F → Q');await submit();
    await loc('.growth-filter').selectOption('낙원');
    assert.equal(await loc('.growth-note').count(),2);
    assert.deepEqual(await loc('.growth-content-name').allTextContents(),['낙원']);
    assert.deepEqual(await loc('.growth-phase').allTextContents(),['초반','중반']);
    const checkColumns=async()=>{
      const [first,second]=await loc('.growth-phase-column').evaluateAll(cols=>cols.map(c=>c.getBoundingClientRect()));
      assert.equal(first.top,second.top);
      assert.ok(first.right<=second.left);
    };
    await checkColumns();
    assert.deepEqual(await page.evaluate(()=>{
      const root=document.createElement('div');
      root.innerHTML=renderSkillGroups(['후반','초반','후반','이전 시즌'].map((phase,i)=>({row:{content:'낙원',phase,name:String(i)},i})));
      return [...root.querySelectorAll('.growth-phase-column')].map(c=>[...c.querySelectorAll('strong')].map(s=>s.textContent));
    }),[['1'],['0','2'],['3']]);
    await shot('growth-desktop');
    await page.setViewportSize({width:390,height:844});await shot('growth-mobile');
    await checkColumns();
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    await loc('[title="세팅 수정"]').last().click();await shot('growth-editor');
    await page.click('#growth-delete');await settled();
    const saved=(await db.query('select * from characters where id=$1',[char.id])).rows[0];
    assert.equal(saved.skill_settings.length,2);assert.equal(saved.skill_settings[1].code,longCode);
    assert.equal(saved.growth_items[1].period,'weekly');
    await page.click('.growth-actions .mini-btn');
    await page.click('#modal-phases .modal-foot button:first-child');
    await loc('#phase-items input').last().fill('최종');
    await loc('#phase-items button').nth(1).click();
    await loc('#phase-content').selectOption('레이드');
    assert.equal(await loc('#phase-items input').nth(1).inputValue(),'중반');
    await loc('#phase-items input').first().fill('트라이');
    await loc('#phase-items input').nth(1).fill('숙련');
    await loc('#phase-items button').last().click();
    await shot('growth-phases');
    await page.fill('#phase-new','신규 콘텐츠');
    await page.click('#modal-phases .phase-row button');
    while(await loc('#phase-items button').count())await loc('#phase-items button').first().click();
    await page.click('#phase-save');
    assert.deepEqual(await page.evaluate(()=>growthPhases()),['초반','후반','최종']);
    assert.deepEqual(await page.evaluate(()=>growthPhases('레이드')),['트라이','숙련']);
    assert.deepEqual(await page.evaluate(()=>growthPhases('신규 콘텐츠')),[]);
    await loc('.notes .growth-add').click();
    await page.fill('#growth-content','레이드');
    assert.deepEqual(await loc('.growth-stage button').allTextContents(),['트라이','숙련']);
    await page.click('.growth-stage button');
    assert.equal(await loc('#growth-phase').inputValue(),'트라이');
    await page.fill('#growth-content','신규 콘텐츠');
    assert.equal(await loc('#growth-phase').inputValue(),'');
    assert.equal(await loc('.growth-stage button').count(),0);
    await page.keyboard.press('Escape');
    assert.equal(await loc('.one-time-block').count(),2);
    await page.evaluate(()=>Object.assign(state.chars[0],{name:'캐릭터이름이긴경우테스트',item_level:1812.81,combat_power:13384}));
    for(const [i,mode] of ['daily','weekly'].entries()){
      await loc('.growth-jump button').nth(i).click();
      const link=loc('.growth-link').first();
      assert.equal(await link.innerText(),'스펙업 · 스킬');
      assert.ok(await link.evaluate(el=>el.offsetHeight>=30&&el.scrollWidth<=el.clientWidth));
      if(preview)await loc('.char-head').first().screenshot({path:preview+'/growth-link-'+mode+'.png'});
      await loc('.growth-link').nth(1).click();
      assert.equal(await loc('.growth-owner[aria-pressed=true] strong').innerText(),'하늘');
      await page.setViewportSize({width:1440,height:900});
    }
    await loc('.account-chip button').last().click();
    assert.equal(await loc('.growth-note').count(),1);
    const before=writes.length;
    const status=await page.evaluate(async()=>{
      const time=s=>{localStorage.la_test_now=Date.parse(s+'+09:00');renderGrowth();};
      time('2026-12-28T19:00:00');await toggleGrowthItem(0);await toggleGrowthItem(4);
      const result=[];
      for(const s of ['2026-12-29T05:59:59','2026-12-29T06:00:00','2026-12-30T05:59:59','2026-12-30T06:00:00']){
        time(s);result.push(growthSelected().items.filter(growthComplete).length);
      }
      localStorage.removeItem('la_test_now');renderGrowth();
      result.push(growthSelected().items.filter(growthComplete).length);
      return result;
    });
    assert.deepEqual(status,[2,1,1,0,0]);assert.equal(writes.length,before);
    assert.deepEqual(errors,[]);
    console.log('PASS: migration, optimistic concurrency, defaults, character/account isolation, custom reset, CRUD, legacy/long code, combo, phase copy, filters, mobile, sandbox and KST rollover');
  }finally{await browser.close();await db.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
