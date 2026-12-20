-- Vista previa temporal de recuadros (rbxasset local, sin subir). ESTILO = "placa" | "corte".
local pg=game.Players.LocalPlayer.PlayerGui
local base="rbxasset://textures/claude_vista/"
local tones={Naranja=Color3.fromRGB(255,140,40),Azul=Color3.fromRGB(60,130,255),Verde=Color3.fromRGB(60,200,100),Rojo=Color3.fromRGB(240,60,70),
 Morado=Color3.fromRGB(160,90,255),Oro=Color3.fromRGB(255,200,70),Acero=Color3.fromRGB(150,165,190)}
local function toneOf(o)
 local name=o:GetAttribute("PielNombre") or ""
 for k,v in pairs(tones) do if name:find(k) then return v end end
 local st=o:FindFirstChildOfClass("UIStroke") if st then return st.Color end
 return tones.Oro
end
local function shown(o) while o and o~=pg do if o:IsA("GuiObject") and not o.Visible then return false end if o:IsA("LayerCollector") and not o.Enabled then return false end o=o.Parent end return o==pg end
local n=0
local targets={}
for _,o in ipairs(pg:GetDescendants()) do
 if (o:IsA("Frame") or o:IsA("TextButton") or o:IsA("ImageButton")) and shown(o) and o.AbsoluteSize.X>=60 and o.AbsoluteSize.Y>=28
  and not o:FindFirstChild("MarcoNuevo") and o.Name~="Lienzo" and not o:FindFirstAncestor("Piel") then
  local skin=o:FindFirstChild("Piel")
  local corner=o:FindFirstChildOfClass("UICorner")
  local marco=skin and skin:FindFirstChild("Marco")
  local hiddenSkin=skin and marco and (not marco.Visible or marco.ImageTransparency>0.9)
  if (skin and not hiddenSkin) or (corner and o.BackgroundTransparency<0.6) then table.insert(targets,o) end
 end
end
for _,o in ipairs(targets) do
 local tone=toneOf(o)
 local skin=o:FindFirstChild("Piel")
 if skin then for _,p in ipairs(skin:GetChildren()) do if p:IsA("GuiObject") then p.Visible=false end end end
 local bt=o.BackgroundTransparency
 o.BackgroundTransparency=1
 local st=o:FindFirstChildOfClass("UIStroke") if st then st.Enabled=false end
 local sg=o:FindFirstAncestorWhichIsA("ScreenGui")
 local minZ=o.ZIndex
 if sg and sg.ZIndexBehavior==Enum.ZIndexBehavior.Global then
  for _,d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") and not d:FindFirstAncestor("Piel") then d.ZIndex+=1 end end
 else
  local low
  for _,c in ipairs(o:GetChildren()) do if c:IsA("GuiObject") then low=math.min(low or c.ZIndex,c.ZIndex) end end
  minZ=(low or 1)-1
 end
 local h=o.AbsoluteSize.Y
 local scale=math.clamp(h/150,0.35,1)
 local holder=Instance.new("Frame") holder.Name="MarcoNuevo" holder.BackgroundTransparency=1 holder.Size=UDim2.fromScale(1,1) holder.ZIndex=minZ
 local ownText=(o:IsA("TextButton") or o:IsA("TextLabel")) and o.Text~=""
 if ownText then
  -- el texto propio del botón quedaría debajo del marco: el marco va detrás, como hermano con la misma forma
  holder.Position,holder.Size,holder.AnchorPoint,holder.Rotation,holder.ZIndex=o.Position,o.Size,o.AnchorPoint,o.Rotation,o.ZIndex-1
  minZ=o.ZIndex-1
  local tag=Instance.new("ObjectValue") tag.Name="MarcoNuevo" tag.Parent=o
  holder.Parent=o.Parent
 else holder.Parent=o end
 local fill=Instance.new("ImageLabel") fill.BackgroundTransparency=1 fill.Size=UDim2.fromScale(1,1) fill.ScaleType=Enum.ScaleType.Slice
 fill.SliceCenter=Rect.new(30,30,66,66) fill.SliceScale=scale fill.ZIndex=minZ fill.Image=base..ESTILO.."_relleno.png" fill.Parent=holder
 local g=Instance.new("UIGradient") g.Rotation=90
 local dark=Color3.fromRGB(12,16,28)
 local isButton=o:IsA("GuiButton") and (o:GetAttribute("PielNombre") or ""):find("^Boton")
 if ESTILO=="placa" then
  g.Color=ColorSequence.new(isButton and tone:Lerp(Color3.new(1,1,1),.15) or Color3.fromRGB(38,48,72), isButton and tone:Lerp(dark,.55) or Color3.fromRGB(10,13,24))
 else
  g.Color=ColorSequence.new(isButton and tone or tone:Lerp(dark,.72), isButton and tone:Lerp(dark,.6) or dark)
 end
 g.Parent=fill
 fill.ImageTransparency=math.min(bt,0.08)
 local border=Instance.new("ImageLabel") border.BackgroundTransparency=1 border.Size=UDim2.fromScale(1,1) border.ScaleType=Enum.ScaleType.Slice
 border.SliceCenter=Rect.new(30,30,66,66) border.SliceScale=scale border.ZIndex=minZ border.Image=base..ESTILO.."_borde.png" border.Parent=holder
 if ESTILO=="corte" then border.ImageColor3=isButton and tone:Lerp(Color3.new(1,1,1),.45) or tone end
 -- barritas //
 if o.AbsoluteSize.X>=150 and h>=36 then
  local mh=math.clamp(h*0.28,8,22)
  for i=0,1 do
   local s=Instance.new("Frame") s.BorderSizePixel=0 s.Rotation=24 s.ZIndex=minZ
   s.Size=UDim2.fromOffset(mh*0.32,mh)
   s.BackgroundColor3=ESTILO=="placa" and Color3.fromRGB(255,205,72) or tone:Lerp(Color3.new(1,1,1),.25)
   if ESTILO=="placa" then s.Position=UDim2.new(1,-mh*(1.5-i*0.62)-6*scale,0,mh*0.42) else s.AnchorPoint=Vector2.new(0,1) s.Position=UDim2.new(0,mh*(0.9+i*0.62)+8*scale,1,-mh*0.36) end
   s.Parent=holder
  end
 end
 n+=1
end
return "marcos "..n
