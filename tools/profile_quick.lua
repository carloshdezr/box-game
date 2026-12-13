-- Ejecutar en Client por MCP. Muestra de 5 s + snapshot del MicroProfiler.
-- La escena de carga debe estar ya preparada; no modifica datos ni configuración visual.
local MP=require("@rbx/LibMP")
MP.Control:SetFrameLimit(128)
MP.Control:EnableProfiler(true)
MP.Control:EnableCapture(true)
local samples={}
local connection=game:GetService("RunService").RenderStepped:Connect(function(dt) table.insert(samples,dt) end)
task.wait(5)
connection:Disconnect()
local snapshot=MP.Control:CaptureToBufferSync()
local session=MP.Session.OpenFromBuffer(snapshot)
local g=session:FetchGlobalDesc()
local a,b=session:GetFrameIdMin(),session:GetFrameIdMax()
local it=session:CreateLogIterator()
it:Configure({SkipEvents=true,EmitThreadFrameEnd=true})
it:RewindTo(a,b)
local state=it:GetState()
local totals={}
local count=0
local function add(thread,timer,ticks,gpu)
 if ticks<=0 then return end
 local key=thread..":"..timer
 local row=totals[key]
 if not row then
  local td=session:FetchTimerDesc(timer) local th=session:FetchThreadDesc(thread)
  row={ms=0,scope=td and td.TimerName or ("Timer "..timer),thread=th and th.ThreadName or ("Thread "..thread)} totals[key]=row
 end
 row.ms+=ticks*(gpu and g.TickToMsGpu or g.TickToMsCpu)
end
while it:Step() do
 if state:IsExit() and not state:ThreadStackWasOverflowed() and not state:ThreadStackIsUnderflowed() then
  local el=it:GetCurrentThreadStackElement(state:ThreadStackDepth())
  add(state:ThreadId(),state:TimerId(),state:Timestamp()-el:EnterTimestampFrameLocal(),state:IsGpuThread())
 elseif state:IsThreadFrameEnd() then
  for depth=0,state:ThreadStackDepth()-1 do
   local el=it:GetCurrentThreadStackElement(depth)
   if el then add(state:ThreadId(),el:EnterTimerId(),state:Timestamp()-el:EnterTimestampFrameLocal(),state:IsGpuThread()) end
  end
 end
 count+=1 if count%20000==0 then task.wait() end
end
it:Dispose()
local rows={}
for _,row in totals do if row.scope~="Sleep" then row.msPerFrame=row.ms/(b-a+1) table.insert(rows,row) end end
table.sort(rows,function(x,y)return x.ms>y.ms end)
while #rows>25 do table.remove(rows) end
local first,last=session:FetchFrameDesc(a),session:FetchFrameDesc(b)
local sum=0 for _,dt in samples do sum+=dt end table.sort(samples)
local report={fps=#samples/sum,p95ms=samples[math.ceil(#samples*.95)]*1000,samples=#samples,scopes=rows,
 first={id=a,absolute=first.FrameAbsoluteId},last={id=b,absolute=last.FrameAbsoluteId}}
session:Dispose()
MP.Control:EnableProfiler(false)
return report -- scopes inclusivos: NO sumarlos para deducir duración del frame.
