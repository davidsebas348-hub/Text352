repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local RADIUS = 10 -- distancia del círculo

-- Obtener pecho
local function getChest()
	local char = LocalPlayer.Character
	if not char then return nil end
	
	return char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("HumanoidRootPart")
end

-- Obtener traps
local function getTraps()
	local traps = {}
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj.Name == "TrapModel" and obj:IsA("Model") then
			table.insert(traps, obj)
		end
	end
	return traps
end

-- Preparar PrimaryPart
local function setupTrap(trap)
	if trap.PrimaryPart then return true end
	
	local hitbox = trap:FindFirstChild("HitBox")
	if hitbox and hitbox:IsA("BasePart") then
		trap.PrimaryPart = hitbox
		return true
	end
	
	return false
end

-- Movimiento circular alineado al pecho
RunService.Heartbeat:Connect(function()

	local chest = getChest()
	if not chest then return end

	local traps = getTraps()
	local count = #traps
	if count == 0 then return end

	local chestPos = chest.Position

	for i, trap in ipairs(traps) do
		if setupTrap(trap) then

			-- repartir en círculo
			local angle = (i / count) * math.pi * 2

			local offsetX = math.cos(angle) * RADIUS
			local offsetZ = math.sin(angle) * RADIUS

			-- MISMA ALTURA DEL PECHO (Y fija)
			local newPosition = Vector3.new(
				chestPos.X + offsetX,
				chestPos.Y,
				chestPos.Z + offsetZ
			)

			trap:SetPrimaryPartCFrame(CFrame.new(newPosition))
		end
	end
end)
