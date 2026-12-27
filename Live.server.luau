-- Install VanLongLive.rbxmx inside ServerScriptService.
-- Only the experience owner or users explicitly listed here can access the menu.
local admins={} -- [123456789] = true
local questEnemy="" -- empty = use target selected at quest acceptance
local players=game:GetService("Players")
local storage=game:GetService("ReplicatedStorage")
local tags=game:GetService("CollectionService")
local function allowed(p)
 return (game.CreatorType==Enum.CreatorType.User and game.CreatorId==p.UserId) or admins[p.UserId]==true
end
assert(not storage:FindFirstChild("VLLiveAction"),"Install only one VanLongLive")
local remote=Instance.new("RemoteEvent")
remote.Name="VLLiveAction"
remote:SetAttribute("QuestEnemy",questEnemy)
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
   if not tags:HasTag(t,"VLQuestNPC") or not (distance<=7) then return end
  elseif action=="Loot" then
   fruit=tags:HasTag(t,"DevilFruit")
   if not (fruit or tags:HasTag(t,"LootChest")) or not (distance<=6) then return end
  else return end
 else t=nil end
 local adapter=script:FindFirstChild("GameAction")
 if adapter and adapter:IsA("BindableFunction") then
  local msg=adapter:Invoke(p,action,t,enemyName)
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
  add(p,"VLLoot",1)
  tell(p,fruit and "+1 trái" or "+1 rương")
 elseif action=="Quest" then
  if q==nil then
   local name=questEnemy~="" and questEnemy or enemyName
   for _,mob in ipairs(tags:GetTagged("FarmableEnemy")) do
    if mob:IsDescendantOf(workspace) and validEnemy(mob) and mob.Name==name and mob:HasTag("VLManaged") then
     p:SetAttribute("VLQuestEnemy",name) p:SetAttribute("VLProgress",0) return
    end
   end
   tell(p,"Chưa tìm thấy loại quái đã chọn")
  elseif q>=3 then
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
 if type(name)~="string" or #name>200 then name="" end
 if time()-(last[p] or -1)<.20 then return end
 last[p]=time() working[p]=true
 local ok,err=pcall(process,p,action,t,name)
 working[p]=nil
 if not ok then warn("VanLongLive",err) tell(p,"Lỗi tích hợp máy chủ") end
end)
