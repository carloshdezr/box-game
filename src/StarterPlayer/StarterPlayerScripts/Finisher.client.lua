-- Remate anime del KO (2026-12-09). El servidor marca el ring (RemateInicio, RemateEstilo, RemateDir, RemateGanador)
-- cuando un golpe deja al rival en KO. Este script solo DIBUJA la escena; no toca la pelea ni el control.
-- Quien pelea en ese ring ve todo: cámara lenta, acercamiento, líneas de velocidad, destello, onda y sonido.
-- Los que miran cerca ven la onda, el destello y oyen el sonido (su cámara no se mueve).
-- Dura Config/Fight → Finisher.Seconds (máx. 2 s). Estilo según Config/Cosmetics → Finishers.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = ReplicatedStorage:WaitForChild("Config")
local Fight = require(Config:WaitForChild("Fight"))
local Cosmetics = require(Config:WaitForChild("Cosmetics"))
local Combat = require(Config:WaitForChild("Combat"))
local Rig = require(ReplicatedStorage:WaitForChild("BoxerRig"))
local FX = require(ReplicatedStorage:WaitForChild("BoxerFX"))
local AnimeFX = require(ReplicatedStorage:WaitForChild("AnimeFX"))
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local F = Fight.Finisher
local PresentationAudio = require(ReplicatedStorage.PresentationAudio)

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "Remate", false, true, 40
gui.Parent = player:WaitForChild("PlayerGui")
local flash = Instance.new("Frame")
flash.Size, flash.BorderSizePixel, flash.BackgroundTransparency = UDim2.fromScale(1, 1), 0, 1
flash.Parent = gui
local linesFrame = Instance.new("Frame")
linesFrame.Size, linesFrame.BackgroundTransparency = UDim2.fromScale(1, 1), 1
linesFrame.Parent = gui
local LINE_COUNT = 34
local lines = {}
for i = 1, LINE_COUNT do
	local line = Instance.new("Frame")
	line.AnchorPoint, line.BorderSizePixel, line.Visible = Vector2.new(0.5, 0.5), 0, false
	line.Parent = linesFrame
	lines[i] = { frame = line, angle = 0, radius = 0, speed = 0 }
end

local function sound(id, volume, pitch, parent)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.PlaybackSpeed = id, volume, pitch
	s.RollOffMaxDistance = 140
	s.Parent = parent or workspace
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	task.delay(6, function() if s.Parent then s:Destroy() end end)
end

local function shockwave(position, dir, color)
	-- Aro vertical que se abre de frente al golpe y otro plano en el piso.
	for _, flat in ipairs({ false, true }) do
		local ring = Instance.new("Part")
		ring.Name = "OndaRemate"
		ring.Anchored, ring.CanCollide, ring.CanQuery, ring.CanTouch, ring.CastShadow = true, false, false, false, false
		ring.Material, ring.Color, ring.Transparency = Enum.Material.Neon, color, 0.15
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(0.2, 1, 1)
		-- El eje del cilindro (X) apunta en la dirección del golpe, o hacia arriba para el aro del piso.
		local axis = flat and Vector3.yAxis or dir
		local at = flat and (position - Vector3.new(0, 2.6, 0)) or position
		local up = math.abs(axis:Dot(Vector3.yAxis)) > 0.9 and Vector3.zAxis or Vector3.yAxis
		ring.CFrame = CFrame.fromMatrix(at, axis, up)
		ring.Parent = workspace
		local size = flat and 22 or 13
		TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = Vector3.new(0.05, size, size), Transparency = 1 }):Play()
		task.delay(0.7, function() ring:Destroy() end)
	end
	local light = Instance.new("Part")
	light.Anchored, light.CanCollide, light.CanQuery, light.CanTouch, light.Transparency = true, false, false, false, 1
	light.Size, light.CFrame, light.Parent = Vector3.one, CFrame.new(position), workspace
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness, glow.Parent = color, 26, 6, light
	TweenService:Create(glow, TweenInfo.new(0.6), { Brightness = 0 }):Play()
	task.delay(0.7, function() light:Destroy() end)
end

-- Candidatos: personajes de jugadores y NPC de pelea.
local function fighters()
	local list = CollectionService:GetTagged("BoxerNPC")
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(list, p.Character) end
	end
	return list
end

local function nearest(position, filter)
	local best, bestDistance = nil, 40
	for _, model in ipairs(fighters()) do
		local root = model:FindFirstChild("HumanoidRootPart")
		if root and filter(model) then
			local d = (root.Position - position).Magnitude
			if d < bestDistance then best, bestDistance = model, d end
		end
	end
	return best
end

local playing = false
local function play(ring)
	local started = ring:GetAttribute("RemateInicio")
	if not started or playing or workspace:GetServerTimeNow() - started > 0.6 then return end
	local center = ring:GetPivot().Position
	local loser = nearest(center, function(m) return m:GetAttribute("KO") == true end)
	local winnerName = ring:GetAttribute("RemateGanador")
	local winner = nearest(center, function(m) return m.Name == winnerName and m ~= loser end)
	if not loser or not winner then return end
	local loserRoot, winnerRoot = loser:FindFirstChild("HumanoidRootPart"), winner:FindFirstChild("HumanoidRootPart")
	if not loserRoot or not winnerRoot then return end
	local style = Cosmetics.FinisherById[ring:GetAttribute("RemateEstilo") or ""] or Cosmetics.FinisherById[Cosmetics.DefaultFinisher]
	local dir = ring:GetAttribute("RemateDir") or winnerRoot.CFrame.LookVector
	local mine = player.Character == loser or player.Character == winner
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not mine and (not myRoot or (myRoot.Position - center).Magnitude > 90) then return end

	-- Onda, destello y sonido para todos los que están cerca.
	local impactPoint = loserRoot.Position + Vector3.new(0, 0.8, 0) - dir * 0.6
	shockwave(impactPoint, dir, style.Color)
	local sounds = Combat.Sounds
	PresentationAudio.Play("Cheer", loserRoot.Position)
	PresentationAudio.Play("Bass", loserRoot.Position, 1.4)
	sound(sounds.ImpactoContra[1], 1, 0.75 * style.Pitch, loserRoot)
	sound(sounds.ImpactoPesado[1], 1, 0.45 * style.Pitch, loserRoot)
	task.delay(F.SlowSeconds, function()
		sound(sounds.Whoosh, 0.7, 0.6 * style.Pitch, loserRoot)
		sound(sounds.Heavy, 0.8, 0.55 * style.Pitch, loserRoot)
	end)
	AnimeFX.KO(loserRoot.Position + Vector3.new(0, 1.2, 0), mine) -- onda y chispas en el mundo; impact frame si es tu pelea
	if not mine then return end

	playing = true
	local t0 = os.clock()
	FX.Screen("KO") -- destello y gris fuerte durante la cámara lenta (Config/Feel.lua → Screen.KO)
	-- El jugador que perdió sale volando en su propio cliente (al NPC lo lanza el servidor).
	if player.Character == loser then
		task.delay(F.SlowSeconds, function()
			if loserRoot.Parent then
				Rig.Launch(loser, dir * F.LaunchSpeed + Vector3.new(0, F.LaunchUp, 0), F.LaunchSeconds)
			end
		end)
	end
	-- Cámara lenta: las animaciones de los dos peleadores van lentas durante SlowSeconds.
	local slowed = {}
	for _, model in ipairs({ winner, loser }) do
		local animator = model:FindFirstChildOfClass("Humanoid") and model:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				slowed[track] = track.Speed
				track:AdjustSpeed(track.Speed * F.SlowSpeed)
			end
		end
	end
	task.delay(F.SlowSeconds, function()
		for track, speed in pairs(slowed) do
			if track.IsPlaying then track:AdjustSpeed(speed) end
		end
	end)
	-- Destello del color del estilo.
	flash.BackgroundColor3, flash.BackgroundTransparency = style.Color, 0.05
	TweenService:Create(flash, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
	task.delay(F.SlowSeconds, function()
		flash.BackgroundTransparency = 0.55
		TweenService:Create(flash, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
	end)
	-- Líneas de velocidad.
	for _, l in ipairs(lines) do
		l.frame.BackgroundColor3, l.frame.Visible = style.Lines, true
		l.angle, l.radius, l.speed = math.random() * math.pi * 2, 0.3 + math.random() * 0.4, 0.6 + math.random() * 1.4
	end
	local startFov = camera.FieldOfView
	local side = dir:Cross(Vector3.yAxis)
	if side.Magnitude < 0.01 then side = Vector3.xAxis end
	side = side.Unit
	RunService:BindToRenderStep("Remate", Enum.RenderPriority.Camera.Value + 10, function()
		local t = os.clock() - t0
		if t >= F.Seconds or not loserRoot.Parent or not winnerRoot.Parent then
			RunService:UnbindFromRenderStep("Remate")
			for _, l in ipairs(lines) do l.frame.Visible = false end
			camera.FieldOfView = startFov
			playing = false
			return
		end
		-- Mezcla con la cámara normal: entra en 0.15 s y vuelve en los últimos 0.35 s.
		local w = math.min(1, t / 0.15, (F.Seconds - t) / 0.35)
		w = w * w * (3 - 2 * w)
		local normal = camera.CFrame
		local slow = math.clamp(t / F.SlowSeconds, 0, 1)
		local mid = (winnerRoot.Position + loserRoot.Position) / 2 + Vector3.new(0, 1.2, 0)
		local orbit = math.rad(-35 + 30 * slow)
		local offset = (side * math.cos(orbit) - dir * math.sin(orbit)) * F.CameraDistance + Vector3.new(0, 1.4 - 0.6 * slow, 0)
		local focus = t < F.SlowSeconds and mid or loserRoot.Position + Vector3.new(0, 0.8, 0)
		local dramatic = CFrame.lookAt(mid + offset, focus)
		camera.CFrame = normal:Lerp(dramatic, w)
		camera.FieldOfView = startFov + (48 - startFov) * w * (t < F.SlowSeconds and 1 or 0.7)
		-- Líneas: salen del centro hacia afuera, más intensas en la cámara lenta.
		local view = camera.ViewportSize
		local cx, cy, diag = view.X / 2, view.Y / 2, view.Magnitude / 2
		local fade = math.clamp(1 - (t - F.SlowSeconds) / 0.5, 0, 1)
		for _, l in ipairs(lines) do
			l.radius += l.speed * 0.02
			if l.radius > 1.1 then l.radius, l.angle = 0.3 + math.random() * 0.2, math.random() * math.pi * 2 end
			local r = l.radius * diag
			l.frame.Size = UDim2.fromOffset(diag * (0.25 + 0.2 * l.speed / 2), 2 + l.speed * 2)
			l.frame.Position = UDim2.fromOffset(cx + math.cos(l.angle) * r, cy + math.sin(l.angle) * r)
			l.frame.Rotation = math.deg(l.angle)
			l.frame.BackgroundTransparency = 1 - (0.25 + 0.5 * math.random()) * fade * w
		end
	end)
end

local function watch(ring)
	if not ring:IsA("Model") or not ring.Name:match("^Ring%d*$") then return end
	ring:GetAttributeChangedSignal("RemateInicio"):Connect(function() play(ring) end)
end
for _, child in ipairs(workspace:GetDescendants()) do
	if child:IsA("Model") and child.Name:match("^Ring%d*$") then watch(child) end
end
workspace.DescendantAdded:Connect(function(child)
	if child:IsA("Model") and child.Name:match("^Ring%d*$") then watch(child) end
end)
