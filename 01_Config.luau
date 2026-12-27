local C={
 Key=Enum.KeyCode.RightShift, Speed={4,80,24}, JumpPower={10,150,65}, JumpHeight={2,35,12},
 Above=6, Stop=3, Rate=36, Interval=.25, Folder="Enemies", Loot={"LootChest","DevilFruit"},
 Outline=Color3.fromRGB(255,165,92), Health=Color3.fromRGB(70,235,167),
 Names=true, HP=true, Distance=true, Opposing=false,
 Brightness=2.4, Ambient=Color3.fromRGB(150,150,165), Exposure=.2,
 Decor="VLDecor", Batch=180
}
local function attackTarget(target)
 return "Chưa nối đòn đánh • tự đánh"
end
local function collectLoot(item)
 return "Hãy tương tác để nhặt"
end
