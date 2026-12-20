-- Vista previa temporal: aplica una combinación de fuentes a lo que se ve (no toca el código). COMBO arriba.
local pg=game.Players.LocalPlayer.PlayerGui
local function F(name,w,s) return Font.new("rbxasset://fonts/families/"..name..".json",w or Enum.FontWeight.Regular,s or Enum.FontStyle.Normal) end
local B,I,H=Enum.FontWeight.Bold,Enum.FontStyle.Italic,Enum.FontWeight.Heavy
local combos={
 A={title=F("Bangers"),num=F("LuckiestGuy")},
 B={title=F("Oswald",B),num=F("Montserrat",H,I)},
 C={title=F("Sarpanch",H),num=F("TitilliumWeb",H)},
}
local c=combos[COMBO]
local n=0
for _,o in ipairs(pg:GetDescendants()) do
 if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text~="" then
  local g=o:FindFirstAncestorWhichIsA("ScreenGui")
  if g and g.Name~="SalaSonidos" then
   if o:GetAttribute("FuenteOriginal")==nil then o:SetAttribute("FuenteOriginal",o.FontFace.Family.."|"..o.FontFace.Weight.Name.."|"..o.FontFace.Style.Name) end
   local t=o.ContentText
   local digits=select(2,t:gsub("%d",""))
   local isNum=digits>0 and digits>=#t:gsub("[%s/%%.,:+%-×xR$]","")*0.5
   if COMBO=="0" then
    local f,w,s=string.match(o:GetAttribute("FuenteOriginal"),"(.-)|(.-)|(.*)")
    o.FontFace=Font.new(f,Enum.FontWeight[w],Enum.FontStyle[s])
   elseif isNum then o.FontFace=c.num n+=1
   elseif #t<=24 then o.FontFace=c.title n+=1 end
  end
 end
end
return "cambiados "..n
