const {chromium}=require('playwright')
const path=require('node:path')
const {pathToFileURL}=require('node:url')
;(async()=>{
 const browser=await chromium.launch({channel:'chrome'})
 try{
  for (const [mode,width,height] of [['pc',1440,810],['celular',844,390]]) {
   const page=await browser.newPage({viewport:{width,height},hasTouch:mode==='celular'})
   page.on('pageerror',err=>{throw err})
   for(const screen of ['lobby','tienda','pase','vs','pelea','clasificacion']){
    await page.goto(pathToFileURL(path.resolve(__dirname,'index.html')).href+'#'+screen)
    await page.waitForSelector('main.'+screen)
    await page.evaluate(async()=>{await document.fonts.ready;await Promise.all([...document.images].map(i=>i.decode()))})
    const clipped=await page.evaluate(()=>[...document.querySelectorAll('main h1,main h2,main strong,main a,main footer,main small,main .table div')].filter(el=>el.scrollWidth>el.clientWidth+2&&el.clientWidth>0||el.getBoundingClientRect().bottom>innerHeight).map(el=>el.innerText))
    if(clipped.length)throw Error([mode,screen,clipped])
    await page.screenshot({path:path.join(__dirname,screen+'_'+mode+'.jpg'),quality:92})
   }
   await page.close()
  }
 }finally{await browser.close()}
})()
