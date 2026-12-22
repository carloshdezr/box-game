-- Audio modular local, con límite de voces y caída por distancia para impactos/UI.
local Config=require(script.Parent.Config.Presentation).Audio
local Musica=require(script.Parent.Config.Musica)
local Debris=game:GetService("Debris")
local Audio={}
local active=0
function Audio.Play(name,position,multiplier)
 local spec=Config[name]
 if not spec or active>=Config.MaxVoices then return end
 local gain=1
 if position and workspace.CurrentCamera then
  gain=math.clamp(1-(workspace.CurrentCamera.CFrame.Position-position).Magnitude/Config.Range,0,1)
 end
 if gain<=0 then return end
 local folder=Instance.new("Folder") folder.Name="AudioPresentacion" folder.Parent=game:GetService("SoundService")
 local player=Instance.new("AudioPlayer") player.Name=name player.Asset="rbxassetid://"..spec[1]
 -- AudioPlayer no pasa por los SoundGroup: aplica aquí el % de EFECTOS con la misma curva, y nunca arriba de 1.
 local fx=((game.Players.LocalPlayer:GetAttribute("MezclaFX") or Musica.EfectosPorDefecto)/100)^Musica.Curva
 player.Volume=math.min(1,spec[2]*gain*(multiplier or 1))*fx player.PlaybackSpeed=spec[3]
 if spec[5] then player.PlaybackRegion=NumberRange.new(spec[4],spec[5]) end
 player.Parent=folder
 local output=Instance.new("AudioDeviceOutput") output.Parent=folder
 local wire=Instance.new("Wire") wire.SourceInstance=player wire.TargetInstance=output wire.Parent=folder
 active+=1 folder.Destroying:Once(function() active-=1 end)
 player.Ended:Once(function() folder:Destroy() end)
 Debris:AddItem(folder,Config.Lifetime)
 player:Play()
end
function Audio.Impact(class,position)
 if class=="Bloqueado" then return end
 local layers=Config.ImpactLayers[class]
 if layers then Audio.Play("Bass",position,layers.Bass) Audio.Play("Snap",position,layers.Snap) end
end
return Audio
