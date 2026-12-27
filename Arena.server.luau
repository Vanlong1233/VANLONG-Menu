-- Isolated test fixture, never runs on live servers.
if not game:GetService("RunService"):IsStudio() then return end
local players=game:GetService("Players")
local function new(k,p,props)
 local o=Instance.new(k)
 for key,v in pairs(props) do o[key]=v end
 o.Parent=p
 return o
end
local arena=new("Folder",workspace,{Name="VLTraining"})
local remote=new("RemoteEvent",game:GetService("ReplicatedStorage"),{Name="VLTrainingAction"})
local teal=Color3.fromRGB(54,221,175)
local orange=Color3.fromRGB(255,116,72)
local function block(parent,name,pos,size,color)
 return new("Part",parent,{Name=name,Anchored=true,CanCollide=false,CanTouch=false,Position=pos,Size=size,Color=color,Material=Enum.Material.SmoothPlastic})
end
local function actor(name,pos,enemy)
 local m=new("Model",arena,{Name=name})
 local c=enemy and orange or teal
 local r=block(m,"HumanoidRootPart",pos,Vector3.new(3,3,2),c)
 m.PrimaryPart=r
 local head=block(m,"Head",pos+Vector3.yAxis*2.6,Vector3.new(2,2,2),Color3.fromRGB(253,214,172))
 for _,s in ipairs({-1,1}) do
  block(m,"Boot",pos+Vector3.new(s*.8,-2.25,0),Vector3.new(1.1,1.5,1.4),Color3.fromRGB(32,46,71))
  block(m,"Arm",pos+Vector3.new(s*2,0,0),Vector3.new(.8,2.7,1.3),c)
  block(m,"Eye",head.Position+Vector3.new(s*.44,0,1),Vector3.new(.28,.35,.1),Color3.new())
 end
 block(m,"Cap",head.Position+Vector3.yAxis,Vector3.new(2.6,.5,2.6),c)
 local h=new("Humanoid",m,{RequiresNeck=false,BreakJointsOnDeath=false,MaxHealth=100,Health=100})
 if enemy then m:SetAttribute("Reach",8) m:AddTag("FarmableEnemy") else m:AddTag("VLQuestNPC") end
 return m
end
local npc=actor("Thầy hướng dẫn",Vector3.new(0,3,-32),false)
npc:SetAttribute("QuestEnemy","Vệ binh")
local guide=actor("Đội trưởng",Vector3.new(100,3,12),false)
guide:SetAttribute("QuestEnemy","Hải tặc")
local function spawnEnemy(pos,kind)
 local m=actor(kind or "Vệ binh",pos,true)
 m.Humanoid.Died:Once(function()
  task.delay(.3,function() m:Destroy() end)
  task.delay(6,function() if arena.Parent then spawnEnemy(pos,kind) end end)
 end)
end
for _,v in ipairs({Vector3.new(-90,3,-100),Vector3.new(90,3,-100),Vector3.new(0,3,-185)}) do spawnEnemy(v) end

for _,x in ipairs({60,120,180}) do spawnEnemy(Vector3.new(x,3,106),"Hải tặc") end
-- Session telemetry is separate from spendable inventory.
local function counted(p,fruit)
 local key=fruit and "VLSessionFruit" or "VLSessionChest"
 p:SetAttribute(key,(p:GetAttribute(key) or 0)+1)
 p:SetAttribute("VLSessionTotal",(p:GetAttribute("VLSessionTotal") or 0)+1)
end
local speedState={}
local function speed(p,n)
 if type(n)~="number" or not (n==0 or (n>=4 and n<=80)) then return end
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not h then return end
 local state=speedState[p]
 if not state or state.h~=h then state={h=h,original=h.WalkSpeed} end
 if n==0 then h.WalkSpeed=state.original speedState[p]=nil
 else speedState[p]=state h.WalkSpeed=n end
end
players.PlayerRemoving:Connect(function(p) speedState[p]=nil end)

local respawnSeconds=10
local active={}
local claim
local function drop(name,pos)
 local fruit=name=="DevilFruit"
 local m=new("Model",arena,{Name=name})
 local size=fruit and Vector3.new(2.5,2.5,2.5) or Vector3.new(4,2.6,3)
 local r=block(m,"Pickup",pos,size,fruit and Color3.fromRGB(182,75,238) or Color3.fromRGB(121,65,36))
 m.PrimaryPart=r
 if fruit then
  r.Shape=Enum.PartType.Ball
  local leaf=block(m,"Leaf",pos+Vector3.new(.46,1.36,0),Vector3.new(1.55,.4,.69),teal)
  leaf.Shape=Enum.PartType.Ball
  leaf.Orientation=Vector3.new(0,0,25)
 else
  local gold=Color3.fromRGB(255,183,46)
  for _,z in ipairs({-.87,.87}) do
   block(m,"Band",pos+Vector3.new(0,z,0),Vector3.new(4.12,.21,3.12),gold)
  end
  block(m,"Lock",pos,Vector3.new(.65,.85,3.22),gold)
 end
 active[m]={kind=name,pos=pos}
 m:AddTag(name)
 local prompt=new("ProximityPrompt",r,{ActionText="Nhặt",ObjectText=fruit and "Trái hồi máu" or "Rương vàng",MaxActivationDistance=6,RequiresLineOfSight=false})
 prompt.Triggered:Connect(function(p) claim(p,m) end)
 m.Destroying:Once(function()
  active[m]=nil
  task.delay(respawnSeconds,function() if arena.Parent then drop(name,pos) end end)
 end)
end
local last={}
players.PlayerRemoving:Connect(function(p) last[p]=nil end)
local function add(p,key,n)
 p:SetAttribute(key,(p:GetAttribute(key) or 0)+n)
end

local function feedback(p,msg)
 remote:FireClient(p,msg)
end
claim=function(p,t)
 local data=active[t]
 if not data or t.Parent~=arena or not t:HasTag(data.kind) then return end
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root or not h or h.Health<=0 or not ((root.Position-t:GetPivot().Position).Magnitude<=6) then return end
 active[t]=nil
 t:Destroy()
 add(p,"VL"..data.kind,1)
 counted(p,data.kind=="DevilFruit")
 add(p,"VLLoot",1)
 feedback(p,data.kind=="LootChest" and "+1 rương vàng" or "+1 trái hồi máu")
end
for _,pt in ipairs({Vector3.new(36,1.4,26),Vector3.new(-82,1.4,58)}) do drop("LootChest",pt) end
for _,pt in ipairs({Vector3.new(-45,1.4,26),Vector3.new(86,1.4,58)}) do drop("DevilFruit",pt) end
local function use(p,h,action)
 local chest=action=="Open"
 local key=chest and "VLLootChest" or "VLDevilFruit"
 if (p:GetAttribute(key) or 0)<1 then feedback(p,"Túi đã hết vật phẩm này") return end
 if not chest and h.Health>=h.MaxHealth then feedback(p,"Đã đầy máu • giữ lại trái") return end
 add(p,key,-1)
 if chest then add(p,"VLCoins",25) feedback(p,"Mở rương • +25 xu")
 else
  local hp=math.min(h.MaxHealth-h.Health,30)
  h.Health+=hp
  feedback(p,"Hồi "..math.round(hp).." HP")
 end
end
remote.OnServerEvent:Connect(function(p,action,t,enemyName)
 if action=="SetSpeed" then speed(p,t) return end
 local model=p.Character
 local root=model and model:FindFirstChild("HumanoidRootPart")
 local human=model and model:FindFirstChildOfClass("Humanoid")
 if not root or not human or human.Health<=0 then return end
 local group=(action=="Open" or action=="Eat") and "Bag" or "World"
 last[p]=last[p] or {}
 if time()-(last[p][group] or -1)<.21 then return end
 last[p][group]=time()
 if action=="Open" or action=="Eat" then use(p,human,action) return end
 if typeof(t)~="Instance" or t.Parent~=arena or not t:IsA("PVInstance") then return end
 if action=="Loot" then claim(p,t) return end
 local d=(root.Position-t:GetPivot().Position).Magnitude
 local q=p:GetAttribute("VLProgress")
 if action=="Quest" and (t==npc or t==guide) and t:GetAttribute("QuestEnemy")==enemyName and d<=7 then
  if q==nil then p:SetAttribute("VLQuestEnemy",enemyName) p:SetAttribute("VLQuestGiver",t.Name) p:SetAttribute("VLProgress",0)
  elseif q>=3 and p:GetAttribute("VLQuestEnemy")==enemyName then p:SetAttribute("VLQuestEnemy",nil) add(p,"VLCoins",100) add(p,"VLQuests",1) p:SetAttribute("VLProgress",nil) end
 elseif action=="Hit" and t:HasTag("FarmableEnemy") and d<=22 and t.Humanoid.Health>0 then
  t.Humanoid:TakeDamage(20)
  if t.Humanoid.Health<=0 then
   add(p,"VLKills",1)
   if q and q<3 and p:GetAttribute("VLQuestEnemy")==t.Name then add(p,"VLProgress",1) end
  end
 end
end)
while arena.Parent do
 task.wait(.5)
 for _,p in ipairs(players:GetPlayers()) do
  local m=p.Character
  local r=m and m:FindFirstChild("HumanoidRootPart")
  local h=m and m:FindFirstChildOfClass("Humanoid")
  if r and h and h.Health>0 then
   for _,mob in ipairs(arena:GetChildren()) do
    if mob:HasTag("FarmableEnemy") and mob.Humanoid.Health>0 and (r.Position-mob:GetPivot().Position).Magnitude<=mob:GetAttribute("Reach") then
     h:TakeDamage(10) add(p,"VLHits",1) break
    end
   end
  end
 end
end
