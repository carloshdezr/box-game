// Con Playwright instalado, ejecutar node render.cjs
const {chromium}=require('playwright')
const path=require('node:path')
const {pathToFileURL}=require('node:url')
async function render(){
 const browser=await chromium.launch({channel:'chrome'})
 try{
  for(const [device,width,height] of [['pc',1440,810],['celular',844,390]]){
   const page=await browser.newPage({viewport:{width,height},hasTouch:device==='celular'})
   page.on('pageerror',e=>{throw e})
   for(const name of ['lobby','tienda','equipo','clasificacion','torneos','pelea','vs','resultado']){
    await page.goto(pathToFileURL(path.join(__dirname,'index.html')).href+'#'+name)
    await page.waitForSelector('body.'+name,{timeout:3000})
    await page.evaluate(async()=>{await document.fonts.ready;await Promise.all([...document.images].map(i=>i.decode()))})
    const clipped=await page.evaluate(()=>[...document.querySelectorAll('button,h1,nav')].filter(el=>{
     const b=el.getBoundingClientRect()
     return b.right>innerWidth+1||b.left< -1||b.bottom>innerHeight+1||b.top< -1
    }).map(el=>el.innerText))
    if(clipped.length)console.warn(device,name,clipped)
    await page.screenshot({path:path.join(__dirname,name+'_'+device+'.png')})
   }
   await page.close()
  }
 }finally{await browser.close()}
}
render().catch(e=>{console.error(e);process.exitCode=1})
