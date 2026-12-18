local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")

local TONE_SOUND_ID = "rbxassetid://71892142821283"

local BOMB_NAMES = { "bomb", "timebomb", "tnt", "fuse", "c4" }
local hiddenChars = {}
local triggeredBombs = {}

-- 1) رفع حد الفريمات وإضاءة نظيفة
pcall(function()
	if setfpscap then
		setfpscap(240)
	end
end)

local Lighting = game:GetService("Lighting")
pcall(function()
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 1e6
	Lighting.EnvironmentDiffuseScale = 0.25
	Lighting.EnvironmentSpecularScale = 0.35
	Lighting.Brightness = 2.2
end)

local function isBombName(name)
	local n = string.lower(name)
	for _, key in ipairs(BOMB_NAMES) do
		if string.find(n, key, 1, true) then
			return true
		end
	end
	return false
end

local function playTone()
	local s = Instance.new("Sound")
	s.SoundId = TONE_SOUND_ID
	s.Volume = 2.5
	s.PlaybackSpeed = 1.25
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
end

local function instantRemoveCharacter(char)
	if not char or hiddenChars[char] then return end
	hiddenChars[char] = true

	for _, d in ipairs(char:GetDescendants()) do
		pcall(function()
			if d:IsA("BasePart") then
				d.Transparency = 1
				d.LocalTransparencyModifier = 1
				d.CanCollide = false
			elseif d:IsA("Decal") or d:IsA("Texture") then
				d.Transparency = 1
			elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Highlight") or d:IsA("BillboardGui") then
				d:Destroy()
			end
		end)
	end
end

local function styleBombWhite(inst)
	if not inst or not isBombName(inst.Name) then return end
	if inst:IsA("BasePart") then
		inst.Color = Color3.fromRGB(255, 255, 255)
		inst.Material = Enum.Material.Neon
	end

	if not triggeredBombs[inst] then
		triggeredBombs[inst] = true
		inst.AncestryChanged:Connect(function(_, parent)
			if not parent then
				local ownerChar = inst:FindFirstAncestorOfClass("Model")
				if ownerChar and Players:GetPlayerFromCharacter(ownerChar) then
					playTone()
					instantRemoveCharacter(ownerChar)
				end
			end
		end)
	end
end

for _, v in ipairs(workspace:GetDescendants()) do
	pcall(styleBombWhite, v)
end

workspace.DescendantAdded:Connect(function(desc)
	pcall(styleBombWhite, desc)
	if desc:IsA("Explosion") then
		playTone()
		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - desc.Position).Magnitude <= (desc.BlastRadius + 14) then
				instantRemoveCharacter(char)
			end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	for char in pairs(hiddenChars) do
		if char.Parent then
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 1
					part.Transparency = 1
				end
			end
		else
			hiddenChars[char] = nil
		end
	end
end)
