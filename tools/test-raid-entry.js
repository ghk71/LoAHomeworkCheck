// Run with PGlite and Playwright. No production connections.
const fs=require('node:fs'),assert=require('node:assert/strict');
const {PGlite}=require('@electric-sql/pglite');
const {chromium}=require('playwright');
const read=file=>fs.readFileSync(file,'utf8').replaceAll('\r','');
async function seed(){
  const db=new PGlite();
  const sql=read('supabase/migrations/20261226_raid_entry_requirements.sql');
  const schema=read('schema.sql');
  assert.ok(schema.includes(sql.trim()));
  try{
    await db.exec(`create role anon;create role authenticated;
      create table raid_presets(id uuid primary key default gen_random_uuid(),name text,difficulty text,entry_level numeric,short_name text,hidden boolean,clear_gold numeric,bound_gold numeric,bonus_gold numeric,sort_order int);
      create table raid_tasks(id uuid default gen_random_uuid(),preset_id uuid references raid_presets(id),name text,difficulty text,entry_level numeric,clear_gold numeric,bound_gold numeric,bonus_gold numeric,is_completed boolean);
      create table raid_parties(id uuid,preset_id uuid references raid_presets(id));
      create table raid_schedules(id uuid,party_id uuid);
      create table raid_schedule_overrides(schedule_id uuid,temp_changes jsonb);
      insert into raid_presets(name,difficulty,short_name,hidden) values ('지평의 성당','3단계','3성당',true),('세르카','노말',null,false),('벨가르딘','하드',null,false),('종막','노말',null,false);
      insert into raid_parties select gen_random_uuid(),id from raid_presets where difficulty='3단계';
      insert into raid_tasks(preset_id,is_completed) select preset_id,true from raid_parties;
      insert into raid_tasks(name,difficulty,is_completed) values ('지평의 성당','3단계',true);
      insert into raid_schedules select gen_random_uuid(),id from raid_parties;
      insert into raid_schedule_overrides select s.id,jsonb_build_object('removed',jsonb_build_object('c',jsonb_build_object('task_id',t.id))) from raid_schedules s,raid_tasks t where t.preset_id is null;`);
    await db.exec(schema.slice(schema.indexOf('create or replace function save_raid_preset_atomic('),schema.indexOf('create or replace function delete_raid_preset_atomic(')));
    const rows=async()=> (await db.query('select * from raid_presets order by name, sort_order')).rows;
    await db.exec(sql);const presets=await rows();
    await db.exec(sql);assert.deepEqual(await rows(),presets);
    assert.equal(presets.length,18);
    assert.equal(presets.filter(r=>r.difficulty.startsWith('동료 ')).length,9);
    const linked=(await db.query('select r.* from raid_presets r join raid_parties p on p.preset_id=r.id')).rows[0];
    assert.equal(linked.short_name,'3성당');assert.equal(linked.hidden,true);
    assert.equal(linked.difficulty,'마스터');assert.equal(+linked.min_combat_power,3900);
    assert.equal((await db.query("select * from raid_tasks where is_completed and difficulty='마스터' and clear_gold=50000 and bound_gold=50000 and bonus_gold=16000")).rows.length,2);
    for(const r of presets.filter(r=>r.min_combat_power>0)){
      assert.ok(+r.entry_level>=1700&&+r.clear_gold>=+r.bound_gold&&+r.bonus_gold>0);
    }
    const hard=presets.find(r=>r.name==='세르카'&&r.difficulty==='하드');
    assert.deepEqual([hard.clear_gold,hard.bound_gold,hard.bonus_gold].map(Number),[42000,31500,13440]);
    await db.query("select save_raid_entry_atomic($1,'지평의 성당','마스터','3성당',1740,3999,52000,51000,16000,0)",[linked.id]);
    assert.equal((await db.query('select min_combat_power from raid_presets where id=$1',[linked.id])).rows[0].min_combat_power,'3999');
    assert.equal((await db.query('select * from raid_tasks where clear_gold=52000')).rows.length,2);
    await db.exec("select save_raid_entry_atomic(null,'추가','하드',null,1700,3000,100,50,20,0)");
    const edit=read('supabase/migrations/20261228_edit_character_raid.sql');
    assert.ok(schema.includes(edit.trim()));
    await db.exec(`alter table raid_tasks add column character_id uuid,add column temp_week_start_date text,add column receive_gold boolean default false;
      alter table raid_parties add column is_temporary boolean default false,add column temp_task_changes jsonb default '{}';
      create table characters(id uuid primary key default gen_random_uuid(),combat_power numeric);
      insert into characters(combat_power) values(7000);
      update raid_tasks set character_id=(select id from characters) where preset_id is not null;
      create table raid_party_members(party_id uuid,character_id uuid);
      insert into raid_party_members select p.id,c.id from raid_parties p,characters c;
      create table party_generation_drafts(id uuid primary key,data jsonb,updated_at timestamptz default now());`);
    await db.exec(schema.slice(schema.indexOf('create or replace function raid_task_temp_reference_count('),schema.indexOf('create or replace function restore_raid_temp_changes(')));
    await db.exec(edit);await db.exec(edit);
    const {id,character_id:cid}=(await db.query('select * from raid_tasks where preset_id is not null')).rows[0];
    const change=async(from,to)=>(await db.query('select edit_character_raid_atomic($1,$2,$3,$4) as result',[id,cid,from.id,to.id])).rows[0].result;
    const draft=async()=>(await db.query('select data from party_generation_drafts')).rows[0].data;
    const next=presets.find(p=>p.name===linked.name&&p.difficulty==='하드');
    await db.query('insert into party_generation_drafts(id,data) values(gen_random_uuid(),$1)',[JSON.stringify({
      candidateMap:{[cid]:{기타:{checked:true}}},candidateChanges:{[cid]:{[linked.name]:false}},
      parties:[{preset_id:linked.id,slots:[cid,'other',null]}]
    })]);
    await assert.rejects(change(linked,presets.find(p=>+p.min_combat_power===8800)),/전투력/);
    const {task,detached}=await change(linked,next);
    assert.deepEqual([task.id,task.preset_id,task.is_completed,task.receive_gold,detached],[id,next.id,true,false,1]);
    assert.equal((await db.query('select * from raid_parties p join raid_schedules s on p.id=s.party_id')).rows.length,1);
    const saved=await draft();
    assert.deepEqual(saved.parties[0].slots,[null,'other',null]);
    assert.equal(saved.candidateMap[cid][linked.name].presetId,next.id);
    assert.ok(saved.candidateMap[cid].기타.checked);
    assert.deepEqual(saved.candidateChanges[cid],{});
    await assert.rejects(change(linked,next),/변경됐습니다/);
    await db.exec('delete from party_generation_drafts');
    await change(next,hard);
    const fresh=(await draft()).candidateMap[cid];
    assert.equal(fresh[linked.name].checked,false);
    assert.equal(fresh[hard.name].presetId,hard.id);
    return presets;
  }finally{await db.close();}
}
(async()=>{
  const presets=await seed();
  const browser=await chromium.launch({channel:'msedge',headless:true});
  try{
    const page=await browser.newPage(),errors=[];
    page.on('pageerror',e=>errors.push(e.message));
    await page.route('**/*',r=>{
      const url=new URL(r.request().url());
      if(url.origin==='http://localhost'&&url.pathname.endsWith('.html'))return r.fulfill({contentType:'text/html',body:read(url.pathname.slice(1)).replace(/^[ \t]*init\(\);$/m,'')});
      return r.fulfill({contentType:'text/javascript',body:url.pathname.endsWith('supabase.min.js')?'window.supabase={createClient:()=>({})}':''});
    });
    await page.route(url=>url.pathname==='/shared-settings.js',r=>r.fulfill({path:'shared-settings.js',contentType:'text/javascript'}));
    for(const file of ['index','overview','party_generation','raid']){
      await page.goto('http://localhost/'+file+'.html');
      const results=await page.evaluate(rows=>rows.filter(r=>+r.min_combat_power).map(p=>{
        const ch={combat_power:+p.min_combat_power,item_level:1};
        return [isCompanion(p),raidEntryIssue(ch,p),raidEntryIssue({...ch,combat_power:ch.combat_power+0.01,item_level:ch.item_level-0.01},p),
          raidEntryIssue({...ch,combat_power:ch.combat_power-0.01},p,true),raidEntryIssue({...ch,combat_power:null},p)];
      }),presets);
      assert.equal(results.length,17);
      for(const [solo,...result] of results)assert.deepEqual(result,[file==='party_generation'&&!solo?'전투력 부족':'','','전투력 부족','전투력 부족']);
      if(file==='index'){
        const result=await page.evaluate(async rows=>{
          const [old,next]=rows.filter(p=>p.name==='세르카'&&['하드','마스터'].includes(p.difficulty));
          const task={id:'t',character_id:'c',preset_id:old.id,has_party_link:true};
          state.chars=[{id:'c',name:'캐릭터',item_level:1,combat_power:9999}];
          state.raidTasks={c:[task]};state.presets={[old.id]:old};
          fetchAllPages=async()=>({data:rows});
          render=()=>{};window.confirm=()=>true;
          sb={rpc:async(name,args)=>({data:{task:{...task,preset_id:args.p_preset_id},previousName:old.name}})};
          await openAddRaidTask('c','t');
          const selected=document.querySelectorAll('#raid-preset-list .preset-item:disabled').length;
          const channel=new BroadcastChannel('la_raid_edit'),received=new Promise(resolve=>channel.onmessage=e=>resolve(e.data));
          await editRaidPreset(state.raidPicker,next);
          return [selected,task.preset_id===next.id,task.has_party_link,(await received).previousId===old.id];
        },presets);
        assert.deepEqual(result,[1,true,false,true]);
      }
      if(file==='party_generation'){
        const choices=await page.evaluate(rows=>{
          state.raids=rows.filter(r=>r.name==='세르카');
          return [1249,1250,2650,2650.01,4400,4400.01,6900,6900.01].map(combat_power=>highestEligiblePreset(state.raids,{item_level:1800,combat_power})?.difficulty||null);
        },presets);
        assert.deepEqual(choices,[null,'동료 노말','동료 하드','하드','동료 마스터','마스터','마스터','나이트메어']);
        await page.evaluate(()=>{
          saveLocalWorkbenchState=()=>{};
          state.accounts=[{id:'a',name:'본계정'}];
          const preset=state.raids.find(p=>p.difficulty==='나이트메어');
          state.chars=[6899.99,6900,6900.01,null].map((power,i)=>({id:'c'+i,account_id:'a',name:'후보'+i,item_level:1800,combat_power:power}));
          state.selectedChars=new Set(state.chars.map(c=>c.id));
          for(const c of state.chars)state.candidateMap[c.id]={세르카:{checked:true,manual:true,allowLowLevel:true,presetId:preset.id}};
          renderRight();
          addParty(preset.id);
          assignToSlot('c1',preset.id,state.partyDrafts[0].id,0);
        });
        assert.deepEqual(await page.locator('.pool-char-name').allTextContents(),['후보2']);
        assert.ok(!await page.evaluate(()=>state.partyDrafts[0].slots[0]));
        const chip=await page.evaluate(async rows=>{
          state.raids=rows;
          const solo=rows.find(p=>p.name==='벨가르딘'&&p.difficulty==='동료 노말');
          const party=state.partyDrafts[0];
          applyWorkbenchPayload({hiddenPresets:[solo.id,party.preset_id]});
          party.slots[0]='c2';
          const channel=new BroadcastChannel('la_raid_edit');channel.postMessage({
            url:getConfig()?.url,task:{id:'task',character_id:'c2',preset_id:solo.id},previousName:'세르카',previousId:party.preset_id
          });await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
          return [candidateChip(state.chars[2],{group:solo.name,preset:solo}),state.hiddenPresets.size,party.slots[0],state.candidateMap.c2.벨가르딘?.checked,state.candidateMap.c2.세르카.checked];
        },presets);
        assert.doesNotMatch(chip[0],/party-hidden|파티숨김/);
        assert.match(chip[0],/draggable="false"/);
        assert.deepEqual(chip.slice(1),[1,null,true,false]);
      }
      if(file==='raid'){
        await page.evaluate(rows=>{
          raids=rows;accounts=[{id:'a',name:'A'},{id:'b',parent_account_id:'a',name:'B'}];
          allChars=[{id:'1',name:'충족',account_id:'a',item_level:1790,combat_power:8800},{id:'2',name:'미달',account_id:'b',item_level:1800,combat_power:8799.99}];
          const p=rows.find(r=>r.name==='벨가르딘'&&r.difficulty==='나이트메어');
          openEditDifficulty(p.id);buildCharPickGrid(p);
        },presets);
        assert.equal(await page.locator('#diff-power').inputValue(),'8800');
        assert.deepEqual(await page.locator('#char-pick-grid .char-pick-name').allTextContents(),['충족']);
      }
    }
    assert.deepEqual(errors,[]);
    console.log('PASS: migration, rerun, linked and temporary tasks, RPC, 17 cutoffs across four pages, party priority and picker');
  }finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
