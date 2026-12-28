// Playwright and PGlite only. All URLs are intercepted.
const assert=require('node:assert/strict'),fs=require('node:fs');
const {chromium}=require('playwright');
const {PGlite}=require('@electric-sql/pglite');
const read=file=>fs.readFileSync(file,'utf8').replaceAll('\r','');
(async()=>{
  const db=new PGlite(),browser=await chromium.launch({channel:'msedge',headless:true});
  const sql=read('supabase/migrations/20261231_info_notes.sql');
  const errors=[];
  try{
    for(const file of ['info','index','DB','overview','party_generation','raid']){
      const html=read(file+'.html');
      assert.doesNotMatch(html.match(/<nav class="page-nav">[^]*?<\/nav>/)[0],/href="info.html"/);
      if(file==='index'||file==='info')assert.match(html,/스펙업 · 스킬<\/(?:a|button)>\s*<a [^>]*href="info.html"[^>]*>정보<\/a>/);
    }
    assert.ok(read('schema.sql').includes(sql.trim()));
    await db.exec('create role anon;create role authenticated;');
    await db.exec(sql);await db.exec(sql);
    await db.exec('set role anon');
    const page=await browser.newPage({viewport:{width:1300,height:880}});
    page.setDefaultTimeout(5000);
    page.on('pageerror',e=>errors.push(e.message));
    page.on('dialog',dialog=>dialog.accept());
    await page.exposeFunction('queryNotes',async({op,payload,filters,start,end})=>{
      const values=payload?[payload.title,payload.category,payload.paragraphs,payload.images]:[];
      const where=Object.entries(filters).map(([key,value])=>key+'=$'+values.push(value)).join(' and ');
      const query={
        list:'select id,title,category,paragraphs,updated_at,revision from info_notes order by id limit '+(end-start+1)+' offset '+start,
        single:'select * from info_notes where '+where,
        insert:'insert into info_notes(title,category,paragraphs,images) values ($1,$2,$3,$4) returning id,revision,updated_at',
        update:'update info_notes set title=$1,category=$2,paragraphs=$3,images=$4 where '+where+' returning id,revision,updated_at',
        delete:'delete from info_notes where '+where+' returning id'
      }[op];
      const {rows}=await db.query(query,values);
      return {data:op==='list'?rows:rows[0]||null,count:rows.length};
    });
    await page.addInitScript(()=>{
      localStorage.la_url='http://localhost';localStorage.la_key='test';
      window.mock={from:table=>{
        if(table!=='info_notes')throw new Error(table);
        const args={filters:{}};
        return {
          select(fields){args.fields=fields;return this;},
          order(){return this;},
          eq(k,v){args.filters[k]=v;return this;},
          insert(p){args.op='insert';args.payload=p;return this;},
          update(p){args.op='update';args.payload=p;return this;},
          delete(){args.op='delete';return this;},
          range(start,end){
            if(args.fields.includes('images')||args.fields==='*')throw new Error('List fetched images');
            return queryNotes({...args,start,end,op:'list'});
          },
          single:()=>queryNotes({...args,op:'single'}),
          maybeSingle:()=>queryNotes(args)
        };
      }};
    });
    await page.route('**/*',r=>r.request().url().endsWith('info.html')?
      r.fulfill({contentType:'text/html',body:read('info.html')}):
      r.fulfill({contentType:'text/javascript',body:'window.supabase={createClient:()=>window.mock}'}));
    const loc=s=>page.locator(s);
    const paste=async()=>{
      await page.evaluate(async()=>{
        const canvas=document.createElement('canvas');canvas.width=400;canvas.height=70;
        const ctx=canvas.getContext('2d');ctx.fillStyle='#203e57';ctx.fillRect(0,0,400,70);
        ctx.font='bold 18px sans-serif';ctx.fillStyle='white';ctx.fillText('1관문     →     2관문     →     3관문',35,40);
        const file=new File([await new Promise(cb=>canvas.toBlob(cb))],'example.png',{type:'image/png'});
        const data=new DataTransfer();data.items.add(file);
        document.activeElement.dispatchEvent(new ClipboardEvent('paste',{clipboardData:data,bubbles:true,cancelable:true}));
      });
      await page.waitForFunction(()=>!busy);
    };
    await page.goto('http://localhost/info.html');
    assert.equal(await loc('.mode-tabs .active').textContent(),'정보');
    assert.equal(await loc('.mode-tabs a').nth(1).getAttribute('href'),'index.html?mode=weekly');
    assert.equal(await loc('.mode-tabs a').nth(2).getAttribute('href'),'index.html?mode=growth');
    await page.fill('#title','주간 레이드 메모');await page.fill('#tag','레이드');
    await page.fill('textarea','파티 배치 순서\n참고: https://example.com');
    await loc('textarea').evaluate(el=>el.setSelectionRange(9,9));
    await paste();assert.equal(await loc('textarea').count(),2);
    await page.click('#save');await page.waitForSelector('#edit');
    await page.reload();await page.waitForSelector('#body img');
    assert.ok(await loc('#body img').evaluate(img=>img.naturalWidth>0));
    assert.equal(await loc('#body a').getAttribute('href'),'https://example.com');
    await page.click('#body img');await page.waitForSelector('dialog[open]');await page.keyboard.press('Escape');
    await page.click('#add');await page.fill('#title','낙원 시즌 준비');
    await page.fill('textarea','<b>증명</b>');await page.click('#save');await page.waitForSelector('#edit');
    assert.equal(await loc('#body b').count(),0);
    await page.fill('#search','참고');assert.equal(await loc('.note').count(),1);
    await page.click('.note');await page.waitForSelector('#body img');await page.fill('#search','');
    if(process.env.GROWTH_PREVIEW){
      await page.screenshot({path:process.env.GROWTH_PREVIEW+'/growth-info.png'});
    }
    await page.setViewportSize({width:390,height:844});
    await page.click('#edit');await page.click('.remove');await page.waitForSelector('textarea');
    await loc('#files').setInputFiles({name:'bad.gif',mimeType:'image/gif',buffer:Buffer.from('invalid')});
    await page.waitForSelector('#status.error');
    assert.match(await loc('textarea').inputValue(),/참고/);
    assert.equal(await loc('figure').count(),0);
    await loc('#files').setInputFiles('images/homework/nakwon.png');
    await page.waitForSelector('figure img');await page.waitForFunction(()=>!busy);
    const selected=await loc('.note[aria-current=true]').boundingBox();
    assert.ok(selected.x>=0&&selected.x+selected.width<=390);
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
    if(process.env.GROWTH_PREVIEW)await page.screenshot({path:process.env.GROWTH_PREVIEW+'/growth-info-mobile.png',fullPage:true});
    await page.click('.remove');await page.click('#save');await page.waitForSelector('#edit');
    assert.equal((await db.query("select cardinality(images) as n from info_notes where category='레이드'")).rows[0].n,0);
    await page.click('#edit');await page.fill('#title','새 제목');
    await db.exec("update info_notes set title='기존 제목' where category='레이드'");
    await page.click('#save');await page.waitForSelector('#status.error');
    assert.equal(await loc('#title').inputValue(),'새 제목');
    await page.click('#cancel');await page.reload();await page.waitForSelector('#delete');
    await page.click('#delete');await page.waitForFunction(()=>!busy&&notes.length===1);
    await page.evaluate(()=>localStorage.la_test_now=String(Date.now()));await page.reload();
    await page.waitForSelector('#edit');await page.click('#delete');await page.waitForSelector('#title');
    assert.equal((await db.query('select * from info_notes')).rows.length,1);
    assert.deepEqual(errors,[]);
    console.log('PASS: SQL rerun, insert, paste, inline images, links, reopen, text escaping, search, file, remove, conflict, delete, test isolation, mobile');
  }finally{await browser.close();await db.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
