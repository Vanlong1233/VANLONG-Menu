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
local function spawnEnemy(pos)
 local m=actor("Vệ binh",pos,true)
 m.Humanoid.Died:Once(function()
  task.delay(.3,function() m:Destroy() end)
  task.delay(6,function() if arena.Parent then spawnEnemy(pos) end end)
 end)
end
for _,v in ipairs({Vector3.new(-90,3,-100),Vector3.new(90,3,-100),Vector3.new(0,3,-185)}) do spawnEnemy(v) end
local function drop(name,pos)
 local p=block(arena,name,pos,Vector3.new(3,3,3),name=="LootChest" and Color3.fromRGB(255,190,37) or teal)
 if name=="DevilFruit" then p.Shape=Enum.PartType.Ball end
 p:AddTag(name)
end
drop("LootChest",Vector3.new(36,2,26))
drop("DevilFruit",Vector3.new(-45,2,26))
local last={}
players.PlayerRemoving:Connect(function(p) last[p]=nil end)
local function add(p,key,n)
 p:SetAttribute(key,(p:GetAttribute(key) or 0)+n)
end
remote.OnServerEvent:Connect(function(p,action,t)
 local model=p.Character
 local root=model and model:FindFirstChild("HumanoidRootPart")
 local human=model and model:FindFirstChildOfClass("Humanoid")
 if not root or not human or human.Health<=0 or typeof(t)~="Instance" or t.Parent~=arena then return end
 if time()-(last[p] or -1)<.21 then return end
 last[p]=time()
 local d=(root.Position-t:GetPivot().Position).Magnitude
 local q=p:GetAttribute("VLProgress")
 if action=="Quest" and t==npc and d<=7 then
  if q==nil then p:SetAttribute("VLProgress",0)
  elseif q>=3 then add(p,"VLCoins",100) add(p,"VLQuests",1) p:SetAttribute("VLProgress",nil) end
 elseif action=="Hit" and t:HasTag("FarmableEnemy") and d<=22 and t.Humanoid.Health>0 then
  t.Humanoid:TakeDamage(20)
  if t.Humanoid.Health<=0 then
   add(p,"VLKills",1)
   if q and q<3 then add(p,"VLProgress",1) end
  end
 elseif action=="Loot" and d<=6 and (t:HasTag("LootChest") or t:HasTag("DevilFruit")) then
  local pos,name=t.Position,t.Name
  t:Destroy() add(p,"VLLoot",1)
  task.delay(10,function() if arena.Parent then drop(name,pos) end end)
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
