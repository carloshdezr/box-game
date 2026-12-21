local RunService=game:GetService("RunService")
local Provider=game:GetService("KeyframeSequenceProvider")
local Config=require(script.Parent.Config.Boxer)
local CombatConfig=require(script.Parent.Config.Combat)
local Readability=CombatConfig.Readability
local Timing=require(script.Parent.Config.Feel).PunchTiming
local Sequences=require(script.Parent.BoxerKeyframes)
local Animations={}
local Motion=require(script.Parent.BoxingMotion)
local adaptiveNames=table.clone(Motion.Names)
if Config.Jogging then adaptiveNames[Config.Jogging.Clip]=true end
local assets={}
local warned=false
local function asset(name,character,level,checkpoint)
 local adaptive=adaptiveNames[name]
 local id=Config.AnimationId(name,level)
 -- Los IDs compartidos usan una sola instancia. Solo los clips temporales dependen de las medidas exactas.
 local shape=id==0 and Motion.Key(character)
 local cacheKey=id>0 and id or name..shape
 if not adaptive and assets[cacheKey] then return assets[cacheKey] end
 local animation=Instance.new("Animation")
 if id and id>0 then
  animation.AnimationId="rbxassetid://"..id
 elseif RunService:IsStudio() then
  local sequence=Sequences.Build(name,character,checkpoint)
  animation.AnimationId=Provider:RegisterKeyframeSequence(sequence)
  sequence:Destroy()
 else
  animation:Destroy()
  if not warned then warned=true warn("BoxerAnimations: faltan IDs publicados; ver docs/SUBIR_ANIMACIONES.md") end
  return nil
 end
 animation.Name=name
 if not adaptive and (id>0 or Motion.Key(character)==shape) then assets[cacheKey]=animation end
 return animation
end
-- Devuelve un controlador:
--  apply(mode, now, punch, elapsed, duration, modeSpeed): pose en bucle y golpe aprobado por el servidor.
--  dodge(name, elapsed): reproduce una vez el esquive de esa dirección.
--  hitstop(seconds): congela el golpe actual unas centésimas al conectar.
function Animations.Bind(character)
 local humanoid=character:FindFirstChildOfClass("Humanoid")
 local animator=humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
 animator.Parent=humanoid
 for _,track in ipairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) end
 local tracks={}
 local adaptiveAssets={}
 local level=Config.AnimationLevel(character)
 local shapeKey=RunService:IsStudio() and Motion.Key(character)
 local mode,lastPunch,activePunch,activeSpeed,frozenUntil,chargeHold,charged,chargedStart
 local closed=false
 -- Studio sintetiza los clips sin publicar. Acotar el trabajo por cuadro, incluida
 -- la corrección de cruces, para que la cámara y las tarjetas VS puedan dibujarse.
 local function prepare(initial)
  local deadline=os.clock()+.006
  local function checkpoint()
   if initial and RunService:IsStudio() and os.clock()>=deadline then
    RunService.Heartbeat:Wait()
    deadline=os.clock()+.006
   end
  end
  local order,seen={},{}
  local function enqueue(name)
   if not seen[name] and table.find(Sequences.Names,name) then
    seen[name]=true
    table.insert(order,name)
   end
  end
  local cosmetics=require(script.Parent.Config.Cosmetics)
  local player=game.Players:GetPlayerFromCharacter(character)
  local pose=cosmetics.Item("Pose",player and player:GetAttribute("PoseEquipada")) or cosmetics.Item("Pose","saludo")
  for _,name in {"Parado","Celebrar",cosmetics.EmoteOf(pose.Emote).Clip,"Caminar","Guardia","Jab","Recto","Pesado"} do enqueue(name) end
  for _,name in Sequences.Names do enqueue(name) end
  for _,name in order do
   if closed or not character.Parent then return end
   if not tracks[name] then
    local key=shapeKey
    local before=level
    local animation=asset(name,character,before,checkpoint)
    if closed or not character.Parent then
     if animation and adaptiveNames[name] then animation:Destroy() end
     return
    end
    if before~=level or (adaptiveNames[name] and key~=shapeKey) then
     if animation and adaptiveNames[name] then animation:Destroy() end
    elseif animation and tracks[name] then
     if adaptiveNames[name] then animation:Destroy() end
    elseif animation then
     if adaptiveNames[name] then adaptiveAssets[name]=animation end
     local ok,track=pcall(function() return animator:LoadAnimation(animation) end)
     if ok then
      track.Looped=not Config.OneShot[name] and not (Config.HoldLast and Config.HoldLast[name])
      track.Priority=Sequences.Priority(name)
      tracks[name]=track
      if mode==name then mode=nil end
     else warn("BoxerAnimations",name,track) end
    end
   end
   checkpoint()
  end
 end
 if RunService:IsStudio() then
  local worker=task.defer(prepare,true)
  character.Destroying:Once(function()
   if coroutine.status(worker)=="suspended" then task.cancel(worker) end
  end)
 else
  prepare()
 end
 local controller={}
 -- ¿Hay animación con ese nombre? (los clips de Mixamo opcionales: caminado y festejos)
 function controller.has(name) return name~=nil and tracks[name]~=nil end
 local slowUntil=0
 local slowSaved={}
 local activeOnce
 local slowSpeed=Readability.SlowAnimationSpeed
 -- Cámara lenta visual (solo en este cliente): segundos y velocidad opcionales.
 function controller.slow(now,seconds,speed) slowUntil=now+(seconds or Readability.SlowSeconds); slowSpeed=speed or Readability.SlowAnimationSpeed end
 function controller.apply(nextMode,now,punch,elapsed,duration,modeSpeed)
  for t,speed in pairs(slowSaved) do if t.IsPlaying then t:AdjustSpeed(speed) end end
  table.clear(slowSaved)
  local nextLevel=Config.AnimationLevel(character)
  local key=RunService:IsStudio() and Motion.Key(character)
  if nextLevel~=level or key~=shapeKey then
   shapeKey=key
   local prev=level
   level=nextLevel
   for name,track in pairs(tracks) do
    local id=Config.AnimationId(name,level)
    if id~=Config.AnimationId(name,prev) or (id==0 and adaptiveNames[name]) then
     if mode==name then mode=nil end
     if activePunch==track then activePunch,lastPunch,charged,frozenUntil=nil,nil,nil,nil end
     if activeOnce==track then activeOnce=nil end
     track:Stop(0)
     track:Destroy()
     tracks[name]=nil
     if adaptiveAssets[name] then adaptiveAssets[name]:Destroy() adaptiveAssets[name]=nil end
    end
   end
   prepare()
  end
  if nextMode~=mode then
   -- Entre la pose relajada y la guardia se mezcla más despacio (subir/bajar los guantes).
   local guardSwap=(mode=="Parado" and nextMode=="Guardia") or (mode=="Guardia" and nextMode=="Parado")
   local fade=guardSwap and (Config.GuardBlendSeconds or 0.4) or Config.AnimationFadeSeconds
   -- El KO se mezcla más lento para que se vea caer.
   if nextMode=="KO" then fade=0.45 end
   -- Entrar y salir del mareo (sin aire) más suave, de vuelta a la guardia.
   if nextMode=="Mareo" or mode=="Mareo" then fade=Config.DizzyBlendSeconds or 0.3 end
   -- Festejos: entran y salen más suave.
   if (nextMode and nextMode:sub(1,7)=="Festejo") or (mode and mode:sub(1,7)=="Festejo") then fade=Config.EmoteBlendSeconds or 0.25 end
   if tracks[mode] then tracks[mode]:Stop(fade) end
   mode=nextMode
   if tracks[mode] then tracks[mode]:Play(fade,1,1) end
  end
  -- Velocidad de la pose en bucle (por ejemplo, correr más rápido en la caminadora).
  local track=tracks[mode]
  if track and track.IsPlaying and Config.HoldLast and Config.HoldLast[mode] then
   -- Se queda en el último cuadro (por ejemplo, tendido tras el KO).
   if track.Length>0 and track.Speed>0 and track.TimePosition>=track.Length-0.06 then track:AdjustSpeed(0) end
  elseif track and track.IsPlaying and math.abs(track.Speed-(modeSpeed or 1))>0.02 then track:AdjustSpeed(modeSpeed or 1) end
  local base=Config.PunchSeconds[punch]
  duration=duration or base
  local started=now-elapsed
  local warning=character:GetAttribute("AvisoDuracion")
  local fraction=Config.ImpactFraction[punch]
  -- Posición del clip según el tiempo del golpe. El impacto del clip cae cuando dice el servidor (o el aviso del NPC);
  -- estilo UBG: la preparación se queda atrás y suelta de golpe, y el regreso sale rápido (Config/Feel.lua → PunchTiming).
  local function mapped()
   if not fraction then return elapsed*base/duration,base/duration end
   local hit=warning or duration*fraction
   local impactPos=base*fraction
   if elapsed<hit then
    local w=math.max(elapsed,0)/math.max(hit,.001)
    local k=Timing.WindupExponent
    return impactPos*w^k,impactPos*k*math.max(w,.05)^(k-1)/math.max(hit,.001)
   end
   local rest=math.max(.001,duration-hit)
   local r=math.clamp((elapsed-hit)/rest,0,1)
   local k=Timing.RecoverExponent
   local span=base*(1-fraction)
   return impactPos+span*(1-(1-r)^k),span*k*math.max(1-r,.05)^(k-1)/rest
  end
  if base and elapsed>=0 and elapsed<duration
   and (not lastPunch or math.abs(started-lastPunch)>0.0001) then
   lastPunch=started
   -- Pesado cargado: el golpe arranca desde el brazo echado atrás y llega al impacto a tiempo.
   local fromHold=(punch==CombatConfig.Heavy.Name) and chargeHold or nil
   chargeHold=nil
   if activePunch and activePunch~=tracks[punch] then activePunch:Stop(0.05) end
   activePunch=tracks[punch]
   charged=nil
   if activePunch and fromHold and fraction and not warning then
    -- El impacto llega cuando dice el servidor (GolpeImpactoEn): con carga, casi al instante.
    local impactAt=character:GetAttribute("GolpeImpactoEn")
    local impactElapsed=impactAt and math.max(0.05,impactAt-started) or duration*fraction
    charged={hold=fromHold,impactTime=base*fraction,impactElapsed=impactElapsed}
    chargedStart=started
    if not activePunch.IsPlaying then activePunch:Play(0.05,1,0) end
   end
   if activePunch and charged then
    local c=charged
    activeSpeed=(c.impactTime-c.hold)/math.max(0.01,c.impactElapsed)
    activePunch:AdjustSpeed(activeSpeed)
    activePunch.TimePosition=math.min(c.hold+elapsed*activeSpeed,base*0.95)
   elseif activePunch then
    local position
    position,activeSpeed=mapped()
    -- Desde la pose relajada los guantes suben un poco más suave al iniciar el golpe.
    local fromRest=(mode=="Parado" or mode=="Correr" or mode=="Caminar")
    activePunch:Play(fromRest and (Config.PunchFadeFromRestSeconds or 0.08) or (Config.PunchFadeSeconds or 0.04),1,activeSpeed)
    activePunch.TimePosition=math.min(position,base*0.95)
   end
  end
  if base and activePunch and activePunch==tracks[punch] and not charged and chargedStart~=started and activePunch.IsPlaying and elapsed>=0 and elapsed<duration and not frozenUntil and now>=slowUntil then
   local position,speed=mapped()
   activeSpeed=speed
   activePunch:AdjustSpeed(speed)
   activePunch.TimePosition=math.min(position,base*.99)
  end
  if charged and activePunch and activePunch.IsPlaying and not frozenUntil and elapsed>=charged.impactElapsed then
   -- Tras el impacto, la recuperación ocupa el resto del tiempo del golpe.
   activeSpeed=base and duration and (base*(1-(fraction or 0.6)))/math.max(0.05,duration-charged.impactElapsed) or 1
   activePunch:AdjustSpeed(activeSpeed)
   charged=nil
  end
  -- Al final del golpe se mezcla de vuelta a la pose base (relajada o guardia) en vez de saltar.
  if activePunch and activePunch.IsPlaying and not frozenUntil and base and duration and elapsed>=duration-(Config.PunchReturnSeconds or 0.14) then
   activePunch:Stop(Config.PunchReturnSeconds or 0.14)
   activePunch=nil
  end
  if frozenUntil and now>=frozenUntil then
   frozenUntil=nil
   if activePunch and activePunch.IsPlaying then activePunch:AdjustSpeed(activeSpeed or 1) end
  end
  if now<slowUntil then
   for _,t in pairs(tracks) do if t.IsPlaying then slowSaved[t]=t.Speed; t:AdjustSpeed(t.Speed*slowSpeed) end end
  end
 end
 -- Finta: el golpe se corta y vuelve a la guardia.
 function controller.cancelPunch(blend)
  if activePunch then activePunch:Stop(blend or 0.12) end
  activePunch,frozenUntil,charged=nil,nil,nil
 end
 -- Carga del pesado: el brazo se queda echado atrás (progreso 0 a 1); nil = se soltó sin golpe.
 function controller.charge(progress)
  local track=tracks[CombatConfig.Heavy.Name]
  if not track then return end
  if progress then
   if activePunch==track then return end
   local hold=(Config.PunchSeconds[CombatConfig.Heavy.Name] or 0.8)*(Config.ImpactFraction[CombatConfig.Heavy.Name] or 0.6)
    *CombatConfig.Heavy.Charge.WindupFraction*(0.35+0.65*math.sqrt(progress))
   if not track.IsPlaying then track:Play(0.12,1,0) end
   track:AdjustSpeed(0)
   track.TimePosition=hold
   chargeHold=hold
  elseif chargeHold then
   chargeHold=nil
   if activePunch~=track and track.IsPlaying then track:Stop(0.15) end
  end
 end
 function controller.hitstop(seconds,now)
  if activePunch and activePunch.IsPlaying then
   -- La confirmación de contacto se presenta con la pose de contacto, no con el brazo ya retirándose.
   local name=character:GetAttribute("Golpe")
   if CombatConfig.AudioSync.ContactPoseOnConfirm and Config.ImpactFraction[name] then
    activePunch.TimePosition=Config.PunchSeconds[name]*Config.ImpactFraction[name]
    if RunService:IsStudio() then character:SetAttribute("ContactoVisualEn",now) end
   end
   activePunch:AdjustSpeed(0)
   frozenUntil=now+seconds
  end
 end
 function controller.dodge(name,elapsed)
  local track=tracks[name]
  if not track or not Sequences.Dodges[name] then return end
  for other in pairs(Sequences.Dodges) do
   if other~=name and tracks[other] then tracks[other]:Stop(0.03) end
  end
  track:Play(0.03)
  track.TimePosition=math.clamp(elapsed,0,Config.AnimationSeconds[name]*0.9)
 end
 -- Animación de aparato una vez (repetición, salto, esfuerzo fallido), ajustada a la duración pedida.
 function controller.playOnce(name,elapsed,duration)
  local track=tracks[name]
  if not track then return end
  if activeOnce and activeOnce~=track then activeOnce:Stop(0.05) end
  activeOnce=track
  local base=Config.AnimationSeconds[name] or track.Length
  local speed=(duration and duration>0) and base/duration or 1
  track:Play(0.05,1,speed)
  track.TimePosition=math.clamp(elapsed*speed,0,base*0.95)
 end
 -- Reacción a un golpe recibido (ligero o fuerte), encima de lo que esté haciendo.
 function controller.react(name,freeze)
  local track=tracks[name]
  if not track then return end
  local speed=(Config.AnimationSeconds[name] and track.Length>0) and track.Length/Config.AnimationSeconds[name] or 1
  track:Play(0.05,1,speed)
  -- Pausa de impacto: la reacción arranca congelada un instante.
  if freeze and freeze>0 then
   track:AdjustSpeed(0)
   task.delay(freeze,function() if track.IsPlaying then track:AdjustSpeed(speed) end end)
  end
 end
 function controller.destroy()
  closed=true
  for _,track in pairs(tracks) do track:Stop(0) track:Destroy() end
  for _,animation in pairs(adaptiveAssets) do animation:Destroy() end
  animator:Destroy()
 end
 return controller
end
return Animations
