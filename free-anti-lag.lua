local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local gui = Instance.new("ScreenGui")
gui.Name = "HubDeathPato"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function criar(classe, texto, y, pai)
	local o = Instance.new(classe)
	o.Size = UDim2.fromOffset(200, 34)
	o.Position = UDim2.fromOffset(10, y)
	o.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	o.TextColor3 = Color3.new(1, 1, 1)
	o.Font = Enum.Font.GothamBold
	o.TextSize = 16
	o.Text = texto
	o.Parent = pai
	return o
end

criar("TextLabel", "Henry on top", 20, gui).TextSize = 20
local abrir = criar("TextButton", "Death e Pato", 58, gui)

local painel = Instance.new("Frame")
painel.Size = UDim2.fromOffset(220, 88)
painel.Position = UDim2.fromOffset(0, 96)
painel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
painel.Parent = gui

local anti = criar("TextButton", "Free anti lag: OFF", 6, painel)
local fps = criar("TextLabel", "FPS: --", 46, painel)

abrir.Activated:Connect(function()
	painel.Visible = not painel.Visible
end)

local quadros, tempo = 0, 0
RunService.RenderStepped:Connect(function(dt)
	quadros += 1
	tempo += dt
	if tempo >= 1 then
		fps.Text = "FPS: " .. math.floor(quadros / tempo)
		quadros, tempo = 0, 0
	end
end)

local originais, conexoes = {}, {}

local function mudar(obj, prop, valor)
	originais[obj] = originais[obj] or {}
	if originais[obj][prop] == nil then
		originais[obj][prop] = obj[prop]
	end
	obj[prop] = valor
end

local function otimizar(obj)
	if obj:IsA("Terrain") then
		mudar(obj, "WaterWaveSize", 0)
		mudar(obj, "WaterWaveSpeed", 0)
		mudar(obj, "WaterReflectance", 0)
	elseif obj:IsA("BasePart") then
		mudar(obj, "Material", Enum.Material.SmoothPlastic)
		mudar(obj, "Reflectance", 0)
		mudar(obj, "CastShadow", false)
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail")
		or obj:IsA("Beam") or obj:IsA("Smoke")
		or obj:IsA("Fire") or obj:IsA("Sparkles")
		or obj:IsA("PostEffect") or obj:IsA("Clouds") then
		mudar(obj, "Enabled", false)
	elseif obj:IsA("Explosion") then
		mudar(obj, "Visible", false)
	elseif obj:IsA("Atmosphere") then
		mudar(obj, "Density", 0)
		mudar(obj, "Haze", 0)
		mudar(obj, "Glare", 0)
	elseif obj:IsA("Decal") then
		mudar(obj, "Transparency", 1)
	end
end

local ativo, ocupado = false, false
anti.Activated:Connect(function()
	if ocupado then return end
	ocupado = true
	ativo = not ativo
	anti.Text = "Aguarde..."

	if ativo then
		mudar(Lighting, "GlobalShadows", false)
		mudar(Lighting, "FogEnd", 100000)
		for _, raiz in ipairs({workspace, Lighting}) do
			table.insert(conexoes, raiz.DescendantAdded:Connect(otimizar))
			for i, obj in ipairs(raiz:GetDescendants()) do
				otimizar(obj)
				if i % 500 == 0 then task.wait() end
			end
		end
	else
		for _, c in ipairs(conexoes) do c:Disconnect() end
		for obj, props in pairs(originais) do
			for prop, valor in pairs(props) do
				obj[prop] = valor
			end
		end
		table.clear(conexoes)
		table.clear(originais)
	end

	anti.Text = ativo and "Free anti lag: ON" or "Free anti lag: OFF"
	ocupado = false
end)