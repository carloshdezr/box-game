const {chromium}=require('playwright')
const path=require('node:path')
const {pathToFileURL}=require('node:url')
async function run(){
 const browser=await chromium.launch({channel:'chrome'})
 try{
  const url=pathToFileURL(path.join(__dirname,'index.html')).href
  for (const [mode,width,height] of [['pc',1440,810],['celular',844,390]]){
   const page=await browser.newPage({viewport:{width,height},hasTouch:mode==='celular'})
   await page.goto(url+'?foto')
   for(let i=0;i<3;i++){
    await page.evaluate(i=>show(i),i)
    await page.evaluate(async()=>{await document.fonts.ready;await Promise.all([...document.images].map(img=>img.decode()))})
    await page.screenshot({path:path.join(__dirname,mode+(i+1)+'.png')})
   }
   const cut=Math.round(height*.225)
   await page.setViewportSize({width,height:3*(cut+44)})
   await page.setContent('<body style="margin:0;background:#10131f;color:#ffdc97;font:900 19px Arial">'+['ALAS','SEGMENTOS','DOBLE LÍNEA'].map((s,i)=>'<div style="line-height:44px;padding-left:3vw">0'+(i+1)+'　/　'+s+'</div><div style="overflow:hidden;height:'+cut+'px"><img src="'+mode+(i+1)+'.png"></div>').join(''))
   await page.evaluate(()=>Promise.all([...document.images].map(img=>img.decode())))
   await page.screenshot({path:path.join(__dirname,mode+'.png')})
   await page.close()
  }
 }finally{await browser.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1})
