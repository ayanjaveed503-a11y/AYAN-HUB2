--// LIFE TOGETHER - CLEAN REMOVAL + ADJUSTED MAP WALL (MADE BY AYANUU 👑)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

--// 1. Unique Objects to Remove ("SF90" included; "Tarmac" excluded so tarmac isn't destroyed)
local targetsToRemove = {
	"SF90",
	"CityTree2",
	"CityTree1",
	"StepsUGCGiver",
	"ItemGiver",
	"StepsCatalogGiver",
	"StepsAvatarShop",
	"Steps_Ornament_Adam",
	"Magic Carpet",
	"CarpetStand",
	"StepsOrnamente03",
	"Model",
	"adSignSurround3",
	"lilith_npc",
	"Bench",
	"StepsFreeUGCStand",
	"Board",
	"StepsVideoAd",
	"Fountain",
	"Staircase",
	"StepsPalaceDoor",
	"Wall",
	"Arch_01",
	"Window_01",
	"Upper_Detail",
	"Outer_Wall",
	"Roof_02",
	"Windows_07",
	"Detail_02",
	"Roof_01",
	"Eave",
	"Window_03",
	"Window_02",
	"Step_Windows_08",
	"Outer_Wall_Cream",
	"Window_04",
	"Clipbrush",
	"Railing",
	"Pillar_01",
	"Pillar_02",
	"Stair",
	"Pillar_02_Small",
	"EventZone",
	"ElectricalPole",
	"Detail",
	"Column",
	"Roof_03",
	"Post_LP",
	"Sand",
	"Metal_Rim",
	"Roof_04",
	"Door_01",
	"Steps_Hat_Top",
	"Detail_Roll_01",
	"Post_03",
	"Detail_Roll_02",
	"Steps_Upper_Window",
	"Clock_01",
	"Center_Detail",
	"Windows_06",
	"Bottom_Detail",
	"exterior_SideDecor",
	"stepsLogo3D",
	"Post",
	"Arch_02",
	"Bush_04",
	"Bush_03",
	"Bush_02",
	"Bush_01",
	"Bushes",
	"Banner04_Blue",
	"Bush_Cube",
}

local targetSet = {}
for _, name in ipairs(targetsToRemove) do
	targetSet[name] = true
end

local function destroyIfMatched(inst)
	if not inst or not inst.Parent then return end
	if targetSet[inst.Name] then
		pcall(function()
			inst:Destroy()
		end)
	end
end

-- Existing workspace objects cleanup
for _, desc in ipairs(Workspace:GetDescendants()) do
	destroyIfMatched(desc)
end

-- Future spawned objects cleanup
Workspace.DescendantAdded:Connect(function(desc)
	if targetSet[desc.Name] then
		task.defer(function()
			destroyIfMatched(desc)
		end)
	end
end)

--// 2. Adjusted Full Map Ground Wall
local existingFloor = Workspace:FindFirstChild("AYANUU_LIGHT_BLACK_MAP_WALL")
if existingFloor then
	existingFloor:Destroy()
end

local groundPart = Instance.new("Part")
groundPart.Name = "AYANUU_LIGHT_BLACK_MAP_WALL"
groundPart.Anchored = true
groundPart.CanCollide = true
groundPart.Locked = true
groundPart.Transparency = 0.3
groundPart.Material = Enum.Material.SmoothPlastic
groundPart.Color = Color3.fromRGB(0, 0, 0)
groundPart.Size = Vector3.new(2400, 8, 2400)

local spawnY = -6
local char = LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if hrp then
	spawnY = hrp.Position.Y - 9
end

groundPart.Position = Vector3.new(0, spawnY, 0)
groundPart.Parent = Workspace
