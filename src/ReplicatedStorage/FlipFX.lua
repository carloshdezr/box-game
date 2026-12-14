-- Partículas flipbook dibujadas por código (tools/vfx/flipbooks.py, v2 2026-12-14). Solo cliente.
-- Hojas 4x4 que se reproducen una vez (OneShot) durante la vida de la partícula. Sin LightEmission: bordes duros y
-- color sólido, nada lechoso. Las usan AnimeFX (golpes) y CosmeticFX (guantes, auras y entradas).
--   FlipFX.Emit(hoja, pos, o): una partícula. o = { size, life, color, rot (grados), vel, acc, orient, z, fade, sizeEnd }
--     orient: "camera" (de frente), "up" (de frente pero siempre derecha: llamas) o "flat" (acostada en el piso).
--   FlipFX.Emit2(base, pos, o): las dos capas alineadas de aura/rayo/destello: «base_borde» con o.color (orilla de
--     color y contorno oscuro) y encima «base_cuerpo» en blanco/gris.
local ContentProvider = game:GetService("ContentProvider")
local Feel = require(script.Parent.Config.Feel)
local T = Feel.Anime.Flipbook.Textures

local FlipFX = {}
local WHITE = Color3.new(1, 1, 1)
local SOLID = NumberSequence.new(0)
local FADE = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0), NumberSequenceKeypoint.new(1, 1) })
local ORIENT = {
	camera = Enum.ParticleOrientation.FacingCamera,
	up = Enum.ParticleOrientation.FacingCameraWorldUp,
	flat = Enum.ParticleOrientation.VelocityPerpendicular,
}

local anchor, emitters
local function emitter(sheet, orient)
	if not anchor or not anchor.Parent then
		anchor = Instance.new("Part")
		anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = "FlipFX", true, false, false, false
		anchor.CastShadow, anchor.Transparency, anchor.Size = false, 1, Vector3.new(0.1, 0.1, 0.1)
		anchor.Parent = workspace
		emitters = {}
	end
	local key = sheet .. ":" .. orient
	local e = emitters[key]
	if not e then
		local at = Instance.new("Attachment")
		at.Name = key
		at.Parent = anchor
		e = Instance.new("ParticleEmitter")
		e.Texture = T[sheet] or ""
		e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
		e.Rate, e.Enabled, e.LockedToPart = 0, false, false
		e.LightEmission, e.LightInfluence, e.Brightness = 0, 0, 1
		e.Orientation = ORIENT[orient]
		e.EmissionDirection, e.SpreadAngle = Enum.NormalId.Top, Vector2.zero
		e.Drag, e.RotSpeed = 0, NumberRange.new(0)
		e.Parent = at
		emitters[key] = e
	end
	return e
end

-- Attachment con su +Y apuntando a dir (la partícula sale por Top con Speed).
local function aim(pos, dir)
	if dir.Y > 0.999 then return CFrame.new(pos) end
	if dir.Y < -0.999 then return CFrame.new(pos) * CFrame.Angles(math.pi, 0, 0) end
	return CFrame.lookAt(pos, pos + dir) * CFrame.Angles(-math.pi / 2, 0, 0)
end

function FlipFX.Emit(sheet, pos, o)
	local orient = o.orient or "camera"
	local e = emitter(sheet, orient)
	local vel = o.vel or Vector3.zero
	local speed = vel.Magnitude
	local dir = speed > 1e-4 and vel.Unit or Vector3.yAxis
	if orient == "flat" then dir, speed = Vector3.yAxis, 0.001 end -- acostada: velocidad mínima hacia arriba
	e.Parent.WorldCFrame = aim(pos, dir)
	e.Speed = NumberRange.new(speed)
	e.Acceleration = o.acc or Vector3.zero
	e.Size = o.sizeEnd and NumberSequence.new(o.size, o.sizeEnd) or NumberSequence.new(o.size)
	e.Lifetime = NumberRange.new(o.life)
	e.Color = ColorSequence.new(o.color or WHITE)
	e.Rotation = NumberRange.new(o.rot or 0)
	e.ZOffset = (o.z or 0) + Feel.Anime.Flipbook.ZOffset
	e.Transparency = o.fade and FADE or SOLID
	e:Emit(1)
end

local body = {}
function FlipFX.Emit2(base, pos, o)
	FlipFX.Emit(base .. "_borde", pos, o)
	table.clear(body) -- tabla nueva por llamada: si no, el giro o la velocidad de la llamada anterior se queda en el cuerpo
	for k, v in pairs(o) do body[k] = v end
	body.color, body.z = o.bodyColor or WHITE, (o.z or 0) + 0.03 -- el cuerpo blanco va encima y deja ver la orilla
	FlipFX.Emit(base .. "_cuerpo", pos, body)
end

-- Precarga de las hojas al empezar (si no, el primer golpe sale sin dibujo).
task.spawn(function()
	local list = {}
	for _, id in pairs(T) do
		local decal = Instance.new("Decal")
		decal.Texture = id
		table.insert(list, decal)
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, list)
end)

return FlipFX
