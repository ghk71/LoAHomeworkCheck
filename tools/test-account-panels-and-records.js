// Local PostgreSQL + isolated Edge. No production requests.
const fs=require('node:fs'),path=require('node:path'),os=require('node:os');
const assert=require('node:assert/strict');
const {PGlite}=require('@electric-sql/pglite');
const {chromium}=require('playwright');
const migration=fs.readFileSync('supabase/migrations/20261223_account_progress_records.sql','utf8');
assert.ok(fs.readFileSync('schema.sql','utf8').replaceAll('\r','').includes(migration.trim().replaceAll('\r','')));
(async()=>{
  const db=new PGlite();
  try{
    await db.exec('create role anon;create role authenticated;create table accounts(id uuid primary key);');
    await db.exec(migration);await db.exec(migration);
    const account=(await db.query('insert into accounts values(gen_random_uuid()) returning id')).rows[0].id;
    const {rows:[row]}=await db.query("insert into account_progress_records(account_id,name,kind) values($1,'A','dispatch') returning *",[account]);
    assert.equal(row.goal,100);
    for(const stage of [-1,101])await assert.rejects(()=>db.query('update account_progress_records set stage=$1',[stage]));
    await db.query('update account_progress_records set stage=78,revision=1 where revision=0');
    assert.equal((await db.query('update account_progress_records set stage=2 where revision=0 returning id')).rows.length,0);
    await db.query('delete from accounts where id=$1',[account]);
    assert.equal((await db.query('select * from account_progress_records')).rows.length,0);
    const catalogSql=fs.readFileSync('supabase/migrations/20261225_guardian_catalog.sql','utf8');
    assert.ok(fs.readFileSync('schema.sql','utf8').replaceAll('\r','').includes(catalogSql.trim().replaceAll('\r','')));
    await db.exec('create table characters(id uuid primary key default gen_random_uuid(),guardian_frontier jsonb not null default \'{}\')');
    const seed={main:2,rows:[{name:'가디언 1'},{name:'기존 이름',best:7},{name:'다른 이름'}]};
    const {rows:[{id}]}=await db.query('insert into characters(guardian_frontier) values ($1) returning id',[JSON.stringify(seed)]);
    await db.exec(`insert into characters(guardian_frontier) select '{"rows":[{"name":"첫째"},{},{"name":"셋째"}]}'::jsonb from generate_series(1,2)`);
    await db.exec(catalogSql);
    const catalog=async()=>(await db.query('select slots,revision from guardian_catalog')).rows[0];
    const {slots}=await catalog();
    assert.deepEqual(slots.map(s=>s.name),['첫째','기존 이름','셋째']);
    slots[1]={name:'공통 이름',icon_url:'images/homework/guardian_frontier.png'};
    const rpc=(rev,original,progress)=>db.query('select save_guardian_catalog_atomic($1,$2,$3,$4,$5)',
      [rev,JSON.stringify(slots),id,JSON.stringify(original),progress?JSON.stringify(progress):null]);
    await rpc(0,seed,null);
    await db.exec(catalogSql);
    assert.deepEqual(await catalog(),{slots,revision:1});
    await assert.rejects(()=>rpc(1,{},{}),/progress changed/);
    await assert.rejects(()=>rpc(0,seed,{}),/catalog changed/);
    assert.equal((await catalog()).revision,1);
    await rpc(1,seed,{main:1,rows:[{stage:2}]});
    assert.equal((await db.query('select guardian_frontier from characters where id=$1',[id])).rows[0].guardian_frontier.main,1);
  }finally{await db.close();}
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const page=await browser.newPage({viewport:{width:1440,height:900}}),errors=[];
    page.on('pageerror',e=>errors.push(e.message));page.on('dialog',d=>d.accept());
    page.setDefaultTimeout(4500);
    await page.route('**/*',r=>{
      const url=r.request().url();
      if(url==='http://localhost/index.html')return r.fulfill({contentType:'text/html',body:fs.readFileSync('index.html','utf8')});
      if(url.includes('/images/index.json'))return r.fulfill({json:{homework:['guardian_frontier.png']}});
      if(url.endsWith('/images/homework/guardian_frontier.png'))return r.fulfill({path:'images/homework/guardian_frontier.png'});
      if(url.includes('supabase.min.js'))return r.fulfill({contentType:'text/javascript',body:'window.supabase={createClient:()=>({})}'});
      return r.fulfill({body:''});
    });
    const el=s=>page.locator(s),click=s=>el(s).click(),tab=m=>click('[data-mode="'+m+'"]');
    await page.goto('http://localhost/index.html');
    await page.evaluate(()=>{
      localStorage.setItem('la_test_now',String(Date.parse('2026-11-05T10:00:00+09:00')));
      state.accounts=[{id:'a',name:'본계정'},{id:'b',name:'부계정'},{id:'c',name:'숨김'}];
      state.hiddenAccounts=new Set(['c']);state.selectedAccount='a';
      state.chars=['첫 캐릭터','두 번째','세 번째','네 번째'].map((name,i)=>({name,id:'c'+i,account_id:'a',class_name:'가디언나이트',item_level:1790,combat_power:6376,show_custom_notes:false}));
      state.tasks={c0:[{id:'t',name:'가디언 토벌',reset_type:'daily'}]};
      state.expTasks={a:[{id:'d',name:'카오스게이트',reset_type:'daily',active_days:[4,6,0,1]},{id:'d2',name:'필드보스',reset_type:'daily',active_days:[2,5,0]},{id:'d3',name:'매일 교환',reset_type:'daily'},{id:'w',name:'주간 상점',reset_type:'weekly'},{id:'ch',name:'하위 교환',parent_id:'w',reset_type:'daily'},{id:'m',name:'월간 상점',reset_type:'monthly'}],b:[]};
      state.showInactive=false;state.hideCompleted=false;
      document.getElementById('setup').style.display='none';document.getElementById('app').classList.add('active');render();
    });
    assert.deepEqual(await el('.mode-tab').allTextContents(),['일일 숙제','주간/월간 숙제','기록','일회용 숙제']);
    assert.equal(await el('.account-card .task-group').count(),2);
    assert.ok(await el('.account-card').evaluate(e=>e.offsetWidth===e.parentElement.clientWidth&&e.nextElementSibling.offsetTop>=e.offsetTop+e.offsetHeight));
    await click('#task-d .check');assert.equal(await el('.account-head .tag').textContent(),'1/2');
    await page.evaluate(()=>{state.showInactive=true;state.hideCompleted=true;render();});
    assert.equal(await el('#task-d').count(),0);assert.equal(await el('#task-d2').count(),1);
    assert.equal(await el('.account-head .tag').textContent(),'1/2');
    await page.evaluate(()=>{state.hideCompleted=false;render();});
    await page.screenshot({path:path.join(os.tmpdir(),'loa-account-panel.png')});
    await click('.account-head button');assert.equal(await el('#task-reset').inputValue(),'daily');
    assert.deepEqual(await page.evaluate(()=>state.createTarget),{scope:'account',id:'a'});
    await page.keyboard.press('Escape');
    const dailyToggle='[data-scroll-key="daily:c0"] .char-head .char-visibility';
    assert.equal(await el(dailyToggle).textContent(),'캐릭터 숨기기');
    assert.equal(await el('.card-section .char-visibility').count(),0);
    await click(dailyToggle);
    assert.equal(await el('[data-scroll-key="daily:c0"]').count(),0);
    assert.equal(await el('.account-card').count(),1);
    assert.equal(await el('.char-card').count(),3);
    await tab('weekly');assert.equal(await el('.char-card').count(),4);
    assert.equal(await el('.char-visibility').count(),0);
    assert.equal(await el('#task-ch').count(),1);assert.equal(await el('#task-d').count(),0);
    assert.equal(await el('.account-card .task-group').count(),2);
    await click('.account-head button');assert.equal(await el('#task-reset').inputValue(),'weekly');await page.keyboard.press('Escape');
    await tab('onetime');assert.equal(await el('#one-time-input-character-c0').count(),1);
    await el('.one-time-head-actions .char-visibility').nth(1).click();
    assert.equal(await el('#one-time-input-character-c1').count(),0);
    assert.deepEqual(await page.evaluate(()=>['la_daily_hidden_chars','la_onetime_hidden_chars'].map(k=>JSON.parse(localStorage.getItem(k)))),[['c0'],['c1']]);
    await tab('daily');await click('#daily-reveal');
    assert.equal(await el(dailyToggle).textContent(),'캐릭터 표시');
    await click(dailyToggle);
    assert.equal(await el('#task-t').count(),1);
    assert.equal(await el('.char-card').count(),4);
    await page.evaluate(()=>{state.selectedAccount=ALL_ACCOUNTS_ID;state.hideCompleteCharsAll=true;render();});
    assert.equal(await el('.account-card').count(),2);assert.equal(await el('.char-card').count(),1);
    await page.evaluate(()=>{
      state.selectedAccount='a';window.store=[];window.writes=0;
      sb={from:table=>{
        if(table!=='account_progress_records')throw Error(table);
        let vals,op,filters={};
        return {select(){return this;},order(){return this;},range(){return {data:structuredClone(window.store)};},
          insert(v){vals=v;op='insert';return this;},update(v){vals=v;op='update';return this;},delete(){op='delete';return this;},
          eq(k,v){filters[k]=v;return this;},maybeSingle(){
            window.writes++;
            if(window.fail)return {error:{message:'mock failure'}};
            if(op==='insert'){window.store.push(structuredClone(vals));return {data:vals};}
            const i=window.store.findIndex(r=>r.id===filters.id&&r.revision===filters.revision);
            if(i<0)return {data:null};
            if(op==='delete')return {data:window.store.splice(i,1)[0]};
            return {data:structuredClone(Object.assign(window.store[i],vals))};
          }};
      }};
    });
    await tab('records');
    const add=async(kind,name,stage)=>{
      await click('.record-section .section-label button');await el('#record-kind').selectOption(kind);
      await el('#record-name').fill(name);await el('#record-stage').fill(String(stage));await click('#record-save');
    };
    await add('dispatch','테스트 파견',35);assert.equal(await page.evaluate(()=>window.writes),0);
    await page.evaluate(()=>{localStorage.removeItem('la_test_now');return loadProgressRecords();});
    await add('dispatch','첫 번째 파견',99);await add('dispatch','두 번째 파견',43);await add('frontier','가디언 프론티어',17);
    await el('.dispatch [aria-label="한 단계 올리기"]').first().click();
    assert.equal(await el('.finished').count(),1);
    await click('.frontier > .mini-btn');await click('.record-history summary');
    assert.ok((await el('.record-history').textContent()).includes('17 / 100'));
    assert.deepEqual(await page.evaluate(()=>window.store.map(r=>r.stage)),[100,43,0]);
    for(const width of [1440,390]){
      await page.setViewportSize({width,height:900});
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1));
      await page.screenshot({path:path.join(os.tmpdir(),'loa-records-'+width+'.png')});
    }
    await tab('daily');await tab('records');assert.equal(await el('.record-tile').count(),3);
    await click('.frontier .record-line .mini-btn');await el('#record-stage').fill('12');
    await page.evaluate(()=>window.fail=true);await click('#record-save');
    assert.equal(await el('#record-stage').inputValue(),'12');assert.ok(await el('#modal-record').isVisible());
    await page.evaluate(()=>window.fail=false);await click('#record-save');
    assert.equal(await page.evaluate(()=>window.store[2].stage),12);
    await page.evaluate(()=>{window.store[2].revision++;window.store[2].stage=15;});
    await click('.frontier [aria-label="한 단계 올리기"]');
    assert.equal(await el('.frontier .record-stage strong').textContent(),'15');
    await click('.frontier .record-line .mini-btn');await click('#record-delete');
    assert.equal(await el('.record-tile').count(),2);
    await page.evaluate(()=>{loadRaidMetaForCurrent=async()=>{};});
    await el('#account-tabs .pill').nth(1).click();
    assert.equal(await el('.record-tile').count(),0);
    await add('dispatch','부계정 파견',8);
    assert.equal(await page.evaluate(()=>window.store.at(-1).account_id),'b');
    await el('#account-tabs .pill').last().click();
    assert.equal(await el('.record-section').count(),2);
    assert.equal(await el('.record-tile').count(),3);
    await page.evaluate(()=>{state.hideCompleteCharsAll=false;state.expTasks.a.push({id:'long',name:'아주 긴 계정별 횟수 숙제입니다'.repeat(4),reset_type:'daily',count_max:12});});
    await tab('daily');
    assert.ok(await el('.account-tiles').first().evaluate(e=>e.scrollWidth<=e.clientWidth+1));
    assert.ok(await el('.daily-head').evaluateAll(heads=>heads.length>0&&heads.every(h=>h.scrollWidth<=h.clientWidth+1)));
    await page.screenshot({path:path.join(os.tmpdir(),'loa-daily-hide-mobile.png')});
    await click(dailyToggle);
    await page.setViewportSize({width:1440,height:900});
    await page.evaluate(()=>{
      localStorage.setItem('la_test_now',String(Date.parse('2026-11-05T10:00:00+09:00')));
      state.selectedAccount='a';state.showInactive=false;
      const roots=['아르케 의뢰','주간 상점','영지 숙제','동료 원정대','길드 기부'];
      const children=['동료 강화','토벌 보상','탐사 보상','동료 연구','무구 강화','동료 파견'];
      state.expTasks.a=[
        ...roots.map((name,i)=>({id:'r'+i,name,sort_order:i,reset_type:i===1?'weekly':'daily'})),
        ...children.map((name,i)=>({id:'s'+i,name,sort_order:i,parent_id:'r3',reset_type:'daily'}))
      ];
      window.orders=[];
      sb.rpc=(rpc,args)=>{window.orders.push([rpc,args]);return window.fail?{error:'save failed'}:{};};
      render();
    });
    const tile=id=>el('[data-task-id="'+id+'"]');
    const order=()=>el('.account-tiles > .task-group').evaluateAll(cards=>cards.map(c=>c.dataset.taskId));
    assert.ok(await el('#children-r3').isHidden());
    await el('.account-card').screenshot({path:path.join(os.tmpdir(),'loa-account-folded.png')});
    await click('#task-r3 button.parent-lock');
    assert.ok(await el('#task-s5').isVisible());
    assert.ok((await tile('r0').boundingBox()).height<70);
    await el('.account-card').screenshot({path:path.join(os.tmpdir(),'loa-account-expanded.png')});
    await tile('s0').dragTo(tile('s2'));
    assert.deepEqual(await el('#children-r3 > .task-row').evaluateAll(rows=>rows.map(r=>r.dataset.taskId)),['s1','s2','s0','s3','s4','s5']);
    await click('#task-r3 button.parent-lock');
    const lanes=await el('.account-lane').evaluateAll(els=>els.map(e=>e.getBoundingClientRect().width));
    assert.equal(lanes.length,2);assert.equal(lanes[0],lanes[1]);
    await tile('r0').dragTo(tile('r3'));
    assert.deepEqual(await order(),['r0','r2','r4','r3']);
    await tile('r0').dragTo(tile('r2'),{sourcePosition:{x:5,y:6}});
    assert.deepEqual(await order(),['r2','r0','r4','r3']);
    assert.deepEqual(await page.evaluate(()=>window.orders),[]);
    await page.evaluate(()=>localStorage.removeItem('la_test_now'));
    await tile('r4').dragTo(tile('r2'));
    assert.deepEqual(await order(),['r4','r2','r0','r3']);
    assert.deepEqual(await page.evaluate(()=>window.orders),[['reorder_sort_order_atomic',{p_entity:'expedition_tasks',p_ids:['r4','r1','r2','r3','r0']}]]);
    await page.setViewportSize({width:800,height:900});
    await tile('r4').dragTo(tile('r0'));
    assert.deepEqual(await order(),['r2','r0','r4','r3']);
    await page.setViewportSize({width:390,height:900});
    await tile('r2').dragTo(tile('r0'),{targetPosition:{x:15,y:41}});
    assert.deepEqual(await order(),['r0','r2','r4','r3']);
    await page.evaluate(()=>window.fail=true);
    await tile('r4').dragTo(tile('r0'));
    assert.equal(await page.evaluate(()=>window.orders.length),4);
    assert.deepEqual(await order(),['r0','r2','r4','r3']);
    assert.equal(await el('[data-insert]').count(),0);
    await page.evaluate(()=>{
      window.fail=false;
      state.expTasks.a.push({id:'paused',name:'중지',sort_order:5,reset_type:'weekly',is_paused:true},
        {id:'month',name:'월간',sort_order:6,reset_type:'monthly'});
    });
    await tab('weekly');
    await tile('month').dragTo(tile('r1'));
    assert.deepEqual(await order(),['month','r1']);
    assert.deepEqual(await page.evaluate(()=>window.orders.at(-1)[1].p_ids),['r0','month','r2','r3','r4','paused','r1']);
    await page.evaluate(()=>{
      localStorage.setItem('la_test_now',String(Date.parse('2026-11-11T05:59:59+09:00')));
      render();
    });
    const guardian=el('.guardian-block').first();
    await guardian.getByText('설정').click();
    assert.equal(await el('.guardian-form').count(),3);
    assert.ok(await el('#modal-guardian .modal').evaluate(e=>e.scrollWidth<=e.clientWidth+1));
    await el('.guardian-form [type=radio]').nth(1).check();
    await el('.guardian-form [name=stage]').nth(1).fill('7');
    await el('.guardian-form [name=reward]').nth(1).fill('5');
    await el('.guardian-form [name=stage]').first().fill('3');
    await el('.guardian-form .guardian-choice input').nth(1).fill('공통 가디언');
    await el('.guardian-icon').nth(1).click();
    await click('.pick-folder');await click('.pick-img-wrap');
    await el('#modal-guardian .modal').screenshot({path:path.join(os.tmpdir(),'loa-guardian-editor.png')});
    await el('#modal-guardian [type=submit]').click();
    const other=el('.guardian-block').nth(1);
    assert.ok(await other.getByLabel('공통 가디언 메인 지정').count());
    assert.equal(await other.locator('.guardian-step .mini-btn').textContent(),'0단계');
    assert.equal(await other.locator('.guardian-week img').count(),0);
    assert.equal(await other.locator('.guardian-label img').count(),1);
    assert.equal(await page.evaluate(()=>guardianData({}).rows[1].name),'공통 가디언');
    assert.ok(await guardian.locator('.guardian-week img').evaluate(async img=>{await img.decode();return img.naturalWidth>0;}));
    await guardian.getByLabel('이번 주 한 단계 올리기').click();
    assert.equal(await guardian.locator('.guardian-step .mini-btn').textContent(),'8단계');
    await guardian.getByLabel('가디언 1 메인 지정').click();
    assert.equal(await guardian.locator('.guardian-step .mini-btn').textContent(),'3단계');
    await guardian.getByLabel('공통 가디언 메인 지정').click();
    await page.setViewportSize({width:1440,height:900});
    await page.evaluate(()=>scrollTo(0,0));
    assert.equal((await guardian.locator('.guardian-step .btn').first().boundingBox()).width,21);
    await guardian.screenshot({path:path.join(os.tmpdir(),'loa-guardian.png')});
    const rollover=await page.evaluate(()=>{
      localStorage.setItem('la_test_now',String(Date.parse('2026-11-11T06:00:00+09:00')));
      render();return guardianData(state.chars[0]);
    });
    assert.equal(rollover.main,1);assert.deepEqual(rollover.rows.map(r=>r.stage),[0,0,0]);
    assert.deepEqual(rollover.rows[1],{name:'공통 가디언',icon_url:'images/homework/guardian_frontier.png',stage:0,best:8,reward:5});
    const writes=await page.evaluate(async()=>{
      localStorage.removeItem('la_test_now');
      const ch=state.chars[0],calls=[];
      let current=ch.guardian_frontier;
      sb.from=table=>({
        update(payload){this.payload=payload;return this;},
        eq(key,value){this[key]=value;return this;},
        select(){return this;},
        maybeSingle(){
          calls.push([table,this.id,JSON.stringify(current)===this.guardian_frontier]);
          if(!calls.at(-1)[2])return {data:null};
          current=this.payload.guardian_frontier;return {data:{id:this.id}};
        }
      });
      await changeGuardian(ch.id,1);
      const previous=ch.guardian_frontier;
      current={...current,main:2};
      await changeGuardian(ch.id,1);
      return {calls,protected:previous===ch.guardian_frontier};
    });
    assert.deepEqual(writes,{calls:[['characters','c0',true],['characters','c0',false]],protected:true});
    await page.reload();
    assert.deepEqual(await page.evaluate(()=>[[...state.hiddenDailyChars],[...state.hiddenOneTimeChars]]),[['c0'],['c1']]);
    assert.deepEqual(errors,[]);
    console.log('PASS: account tiles, cycles, nested tasks, filters, hide/restore, season history, test isolation, retry, concurrent edit, delete, SQL constraints');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
