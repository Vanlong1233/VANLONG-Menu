-- Install VanLongLive.rbxmx inside ServerScriptService.
-- Only the experience owner or users explicitly listed here can access the menu.
local admins={} -- [123456789] = true

local players=game:GetService("Players")
local storage=game:GetService("ReplicatedStorage")
local tags=game:GetService("CollectionService")
local function allowed(p)
 return (game.CreatorType==Enum.CreatorType.User and game.CreatorId==p.UserId) or admins[p.UserId]==true
end
assert(not storage:FindFirstChild("VLLiveAction"),"Install only one VanLongLive")
local remote=Instance.new("RemoteEvent")
remote.Name="VLLiveAction"

remote.Parent=storage
local function attach(p)
 if not allowed(p) then return end
 local gui=p:WaitForChild("PlayerGui",30)
 if not gui or gui:FindFirstChild("VLLiveClient") then return end
 local container=Instance.new("ScreenGui")
 container.Name="VLLiveClient"
 container.ResetOnSpawn=false
 local client=script:WaitForChild("VanLong",10)
 if not client then warn("Missing VanLong LocalScript") return end
 client:Clone().Parent=container
 container.Parent=gui
end
players.PlayerAdded:Connect(attach)
for _,p in ipairs(players:GetPlayers()) do task.spawn(attach,p) end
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
-- Index only server-authorized objects. Quest metadata can be supplied on a nested prompt.
local function register(o)
 if not (o:IsA("BasePart") or o:IsA("Model")) or not o:IsDescendantOf(workspace) then return end
 if not o:HasTag("VLManaged") and not script:FindFirstChild("GameAction") then return end
 local function readOffer()
  local prompt=o:FindFirstChildWhichIsA("ProximityPrompt",true)
  local offer=o:GetAttribute("QuestEnemy") or (prompt and prompt:GetAttribute("QuestEnemy"))
  if type(offer)=="string" and offer~="" then
   o:SetAttribute("QuestEnemy",offer)
   o:AddTag("VLQuestNPC")
   return true
  end
 end
 if readOffer() then return end
 if o:IsA("Model") and o:FindFirstChildOfClass("Humanoid") then
  if not players:GetPlayerFromCharacter(o) and not o:HasTag("VLQuestNPC") then o:AddTag("FarmableEnemy") end
  return
 end
 local kind=o:GetAttribute("LootType")
 local name=o.Name:lower()
 if kind=="LootChest" or name:find("chest",1,true) or name:find("rương",1,true) then o:AddTag("LootChest")
 elseif kind=="DevilFruit" or name:find("fruit",1,true) or name:find("trái",1,true) then o:AddTag("DevilFruit") end
end
local function index(o)
 if o:HasTag("VLManaged") or o:HasTag("VLQuestNPC") then register(o) return end
 if script:FindFirstChild("GameAction") and o.Parent and
  (o.Parent.Name=="Enemies" or o.Parent.Name=="Loot" or o.Parent.Name=="QuestNPCs") then register(o) end
end
for _,tag in ipairs({"VLManaged","VLQuestNPC"}) do
 tags:GetInstanceAddedSignal(tag):Connect(register)
 for _,o in ipairs(tags:GetTagged(tag)) do register(o) end
end
local function scanFolders()
 for _,name in ipairs({"Enemies","Loot","QuestNPCs"}) do
  local folder=workspace:FindFirstChild(name)
  if folder then for _,obj in ipairs(folder:GetChildren()) do index(obj) end end
 end
end
scanFolders()
script.ChildAdded:Connect(function(child) if child.Name=="GameAction" then scanFolders() end end)
workspace.DescendantAdded:Connect(function(o)
 if o:IsA("ProximityPrompt") or o:IsA("Humanoid") then
  local owner=o:FindFirstAncestorOfClass("Model")
  if owner then task.defer(index,owner) end
 elseif o:IsA("Model") or o:IsA("BasePart") then task.defer(index,o) end
end)
local last,working={},{}
players.PlayerRemoving:Connect(function(p) last[p]=nil working[p]=nil end)
local function add(p,k,n)
 p:SetAttribute(k,(p:GetAttribute(k) or 0)+n)
end
local function tell(p,message)
 if p.Parent==players then remote:FireClient(p,message) end
end
local function validEnemy(o)
 return o:IsA("Model") and tags:HasTag(o,"FarmableEnemy") and not players:GetPlayerFromCharacter(o)
end
local function process(p,action,t,enemyName)
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root or not h or h.Health<=0 then return end
 local bag=action=="Open" or action=="Eat"
 local fruit=false
 if not bag then
  if typeof(t)~="Instance" or not t:IsDescendantOf(workspace) or t:IsDescendantOf(c) then return end
  local part=t:IsA("BasePart") and t or t:IsA("Model") and (t:FindFirstChild("HumanoidRootPart") or t.PrimaryPart or t:FindFirstChildWhichIsA("BasePart",true))
  if not part or not part:IsA("BasePart") then return end
  local distance=(part.Position-root.Position).Magnitude
  if action=="Hit" then
   if not validEnemy(t) or not (distance<=22) then return end
  elseif action=="Quest" then
   if t:GetAttribute("QuestEnemy")~=enemyName or not tags:HasTag(t,"VLQuestNPC") or not (distance<=7) then return end
  elseif action=="Loot" then
   fruit=tags:HasTag(t,"DevilFruit")
   if not (fruit or tags:HasTag(t,"LootChest")) or not (distance<=6) then return end
  else return end
 else t=nil end
 local adapter=script:FindFirstChild("GameAction")
 if adapter and adapter:IsA("BindableFunction") then
  local msg,granted=adapter:Invoke(p,action,t,enemyName)
  if action=="Loot" and granted==true then counted(p,fruit) end
  if typeof(msg)=="string" then tell(p,msg) end
  return
 end
 if bag then
  local key=action=="Open" and "VLLootChest" or "VLDevilFruit"
  if (p:GetAttribute(key) or 0)<1 then tell(p,"Không còn vật phẩm") return end
  if action=="Eat" and h.Health>=h.MaxHealth then tell(p,"Đã đầy máu") return end
  add(p,key,-1)
  if action=="Open" then add(p,"VLCoins",25) tell(p,"+25 xu")
  else h.Health=math.min(h.Health+30,h.MaxHealth) tell(p,"Đã dùng trái") end
  return
 end
 if not tags:HasTag(t,"VLManaged") then tell(p,"Chưa nối hệ thống game • "..action) return end
 local q=p:GetAttribute("VLProgress")
 if action=="Loot" then
  if t:FindFirstChildWhichIsA("Humanoid",true) or t:FindFirstAncestorOfClass("Tool") then return end
  local parent=t:FindFirstAncestorOfClass("Model")
  while parent do
   if parent:FindFirstChildOfClass("Humanoid") then return end
   parent=parent:FindFirstAncestorOfClass("Model")
  end
  t:Destroy()
  add(p,fruit and "VLDevilFruit" or "VLLootChest",1)
  counted(p,fruit)
  add(p,"VLLoot",1)
  tell(p,fruit and "+1 trái" or "+1 rương")
 elseif action=="Quest" then
  if q==nil then
   p:SetAttribute("VLQuestEnemy",enemyName)
   p:SetAttribute("VLQuestGiver",t.Name)
   p:SetAttribute("VLProgress",0)
  elseif q>=3 and p:GetAttribute("VLQuestEnemy")==enemyName then
   p:SetAttribute("VLProgress",nil) p:SetAttribute("VLQuestEnemy",nil)
   add(p,"VLCoins",100) add(p,"VLQuests",1) tell(p,"Hoàn thành • +100 xu")
  end
 elseif action=="Hit" then
  local enemy=t:FindFirstChildOfClass("Humanoid")
  if not enemy or enemy.Health<=0 then return end
  enemy:TakeDamage(20)
  if enemy.Health<=0 then
   add(p,"VLKills",1)
   if q and q<3 and p:GetAttribute("VLQuestEnemy")==t.Name then add(p,"VLProgress",1) end
  end
 end
end
remote.OnServerEvent:Connect(function(p,action,t,name)
 if not allowed(p) or working[p] or type(action)~="string" then return end
 if action=="SetSpeed" then speed(p,t) return end
 if type(name)~="string" or #name>200 then name="" end
 if time()-(last[p] or -1)<.20 then return end
 last[p]=time() working[p]=true
 local ok,err=pcall(process,p,action,t,name)
 working[p]=nil
 if not ok then warn("VanLongLive",err) tell(p,"Lỗi tích hợp máy chủ") end
end)
