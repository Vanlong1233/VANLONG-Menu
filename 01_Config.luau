local C={
 Key=Enum.KeyCode.RightShift, Speed={4,80,24}, JumpPower={10,150,65}, JumpHeight={2,35,12},
 Above=15, Side=11, Stop=3, Rate=115, Interval=.25, Folder="Enemies", Loot={"LootChest","DevilFruit"},
 Outline=Color3.fromRGB(255,165,92), Health=Color3.fromRGB(70,235,167),
 Names=true, HP=true, Distance=true, Opposing=false,
 Brightness=2.4, Ambient=Color3.fromRGB(150,150,165), Exposure=.2,
 LootTimeout=4, RetryDelay=6, Decor="VLDecor", Batch=180
}

local function channel()
 local storage=game:GetService("ReplicatedStorage")
 return storage:FindFirstChild("VLLiveAction") or storage:FindFirstChild("VLTrainingAction")
end
local function questName(name)
 local r=channel()
 if not r then return nil end
 if r.Name=="VLTrainingAction" then return "Vệ binh" end
 local fixed=r:GetAttribute("QuestEnemy")
 return game:GetService("Players").LocalPlayer:GetAttribute("VLQuestEnemy") or (fixed and fixed~="" and fixed) or name
end
local function interact(kind,t,name)
 local remote=channel()
 if not remote then return "Cần cài VanLongLive trên máy chủ" end
 remote:FireServer(kind,t,name)
 if kind=="Hit" then return "Đang đánh • "..math.ceil(t.Humanoid.Health).." HP" end
 return kind=="Loot" and "Chờ máy chủ" or "Đang gặp NPC"
end
local function attackTarget(t) return interact("Hit",t) end
local function collectLoot(t) return interact("Loot",t) end
