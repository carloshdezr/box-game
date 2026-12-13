local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local C=require(RS.Config.Travel)
local Kit=require(RS.UIKit)
local player=Players.LocalPlayer
local remote=RS.Remotes:WaitForChild("Viajar")
local gui=Instance.new("ScreenGui") gui.Name="Viajes" gui.ResetOnSpawn=false gui.DisplayOrder=50 gui.Parent=player:WaitForChild("PlayerGui")
local bar=Instance.new("ScrollingFrame") bar.Size=UDim2.new(0,204,.46,0) bar.Position=UDim2.new(0,12,.32,46) bar.AnchorPoint=Vector2.zero bar.BackgroundTransparency=.04 bar.BorderSizePixel=0 bar.ScrollBarThickness=2 bar.AutomaticCanvasSize=Enum.AutomaticSize.Y bar.CanvasSize=UDim2.new() bar.Parent=gui
Kit.Panel(bar,{Thickness=1})
local pad=Instance.new("UIPadding") pad.PaddingTop=UDim.new(0,8) pad.PaddingBottom=UDim.new(0,8) pad.PaddingLeft=UDim.new(0,8) pad.PaddingRight=UDim.new(0,8) pad.Parent=bar
local layout=Instance.new("UIListLayout") layout.FillDirection=Enum.FillDirection.Vertical layout.SortOrder=Enum.SortOrder.LayoutOrder layout.Padding=UDim.new(0,6) layout.Parent=bar
local fade=Instance.new("Frame") fade.Size=UDim2.fromScale(1,1) fade.BackgroundColor3=Color3.fromRGB(9,13,20) fade.BackgroundTransparency=1 fade.Visible=false fade.ZIndex=10 fade.Active=true fade.Parent=gui
local notice=Instance.new("TextLabel") notice.BackgroundTransparency=1 notice.Size=UDim2.fromScale(.9,.15) notice.Position=UDim2.fromScale(.05,.4) notice.TextScaled=true notice.TextColor3=Color3.new(1,1,1) notice.ZIndex=11 notice.Parent=fade
local busy=false
local function travel(destination)
 if busy then return end busy=true fade.Visible=true notice.Text=""
 Tween:Create(fade,TweenInfo.new(C.FadeSeconds),{BackgroundTransparency=0}):Play() task.wait(C.FadeSeconds)
 local ok,result,message=pcall(function() return remote:InvokeServer(destination) end)
 if not ok or not result then notice.Text=message or "No se pudo viajar" task.wait(.8) end
 Tween:Create(fade,TweenInfo.new(C.FadeSeconds),{BackgroundTransparency=1}):Play() task.wait(C.FadeSeconds)
 fade.Visible=false busy=false
end
local expanded=false
local toggle=Instance.new("TextButton") toggle.Name="MenuViaje" toggle.Size=UDim2.fromOffset(140,44) toggle.Position=UDim2.new(0,12,.32,0) toggle.Text="VIAJAR" toggle.TextSize=17 toggle.Parent=gui Kit.Button(toggle,Kit.Colors.Gold)
local buttons={}
for index,name in {"Gym","Lobby","Rings","Fuerza","Velocidad","Stamina","Defensa"} do
 local b=Instance.new("TextButton") b.Name=name b.LayoutOrder=index b.Size=UDim2.fromOffset(184,44) b.Text=name b.TextSize=16 b.Parent=bar
 Kit.Button(b,Kit.Colors.ButtonDark)
 local icon=Kit.Image(b,"Stat"..name,UDim2.fromOffset(30,30),{Position=UDim2.fromOffset(7,7)})
 if icon then b.Text="     "..name end
 b.Activated:Connect(function() expanded=false bar.Visible=false travel(name) end) buttons[name]=b
end
-- ¿Hay alguna ventana abierta (tienda, inventario, ruleta, creador)? Las ventanas llevan la etiqueta «Ventana».
local Tags=game:GetService("CollectionService")
local function shown(o)
 while o and not o:IsA("PlayerGui") do
  if o:IsA("GuiObject") and not o.Visible then return false end
  if o:IsA("LayerCollector") and not o.Enabled then return false end
  o=o.Parent
 end
 return o~=nil
end
local function windowOpen()
 for _,w in Tags:GetTagged("Ventana") do if w:IsDescendantOf(player.PlayerGui) and shown(w) then return true end end
 return false
end
local function update()
 local gym=player:GetAttribute("Area")=="Gym"
 for name,b in buttons do b.Visible=(name=="Gym" and not gym) or (name~="Gym" and gym) end
 toggle.Visible=not player:GetAttribute("EnPelea") and not player:GetAttribute("TrainingStation") and not windowOpen()
 toggle.Text=gym and "DESTINOS" or "GYM"
 bar.Visible=toggle.Visible and expanded and gym
end
for _,name in {"Area","EnPelea","TrainingStation"} do player:GetAttributeChangedSignal(name):Connect(update) end
toggle.Activated:Connect(function() if player:GetAttribute("Area")=="Gym" then expanded=not expanded update() else travel("Gym") end end)
update()
-- Revisa las ventanas varias veces por segundo (abren y cierran desde scripts distintos).
local lastOpen=false
task.spawn(function() while true do task.wait(.12) local open=windowOpen() if open~=lastOpen then lastOpen=open if open then expanded=false end update() end end end)
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt) if prompt.Name=="ViajePortal" then travel(prompt:GetAttribute("Destino")) end end)
