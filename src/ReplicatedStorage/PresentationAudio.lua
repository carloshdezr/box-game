-- Audio modular local, con límite de voces y caída por distancia para capas/público.
local Config=require(script.Parent.Config.Presentation).Audio
local Debris=game:GetService("Debris")
local Audio={}
local active, crowdAt=0,0
function Audio.Play(name,position,multiplier)
 local spec=Config[name]
 if not spec or active>=Config.MaxVoices then return end
 local gain=1
 if position and workspace.CurrentCamera then
  gain=math.clamp(1-(workspace.CurrentCamera.CFrame.Position-position).Magnitude/Config.Range,0,1)
 end
 if gain<=0 then return end
 if name=="Gasp" then
  if os.clock()<crowdAt then return end
  crowdAt=os.clock()+Config.CrowdCooldown
 end
 local folder=Instance.new("Folder") folder.Name="AudioPresentacion" folder.Parent=game:GetService("SoundService")
 local player=Instance.new("AudioPlayer") player.Asset="rbxassetid://"..spec[1]
 player.Volume=spec[2]*gain*(multiplier or 1) player.PlaybackSpeed=spec[3] player.Parent=folder
 local output=Instance.new("AudioDeviceOutput") output.Parent=folder
 local wire=Instance.new("Wire") wire.SourceInstance=player wire.TargetInstance=output wire.Parent=folder
 active+=1 folder.Destroying:Once(function() active-=1 end)
 player.Ended:Once(function() folder:Destroy() end)
 Debris:AddItem(folder,Config.Lifetime)
 player:Play()
end
function Audio.Impact(class,position)
 if class=="Bloqueado" then return end
 Audio.Play("Bass",position,class=="Ligero" and .4 or 1)
 Audio.Play("Snap",position)
 if class=="Pesado" or class=="Contra" then Audio.Play("Gasp",position) end
end
return Audio
