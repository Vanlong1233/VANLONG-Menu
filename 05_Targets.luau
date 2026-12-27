local function available(o,mode)
 if not o:IsDescendantOf(workspace) or not anchor(o) then return false end
 if mode=="Farm" then
  return o:IsA("Model") and living(o)~=nil and not players:GetPlayerFromCharacter(o)
 end
 return true
end
local function enemies()
 local list={}
 for _,o in ipairs(tags:GetTagged("FarmableEnemy")) do
  if available(o,"Farm") then table.insert(list,o) end
 end
 if #list==0 then
  local folder=workspace:FindFirstChild(C.Folder)
  if folder then
   for _,o in ipairs(folder:GetChildren()) do
    if available(o,"Farm") then table.insert(list,o) end
   end
  end
 end
 return list
end
local function nearest(mode,current)
 local best,dist=nil,math.huge
 local function consider(o)
  if not available(o,mode) then return end
  local d=(anchor(o).Position-body.Position).Magnitude
  if o==current then d=-1 end
  if d<dist then best,dist=o,d end
 end
 if mode=="Farm" then
  for _,o in ipairs(enemies()) do if o.Name==selected then consider(o) end end
 else
  for tag in pairs(chosen) do for _,o in ipairs(tags:GetTagged(tag)) do consider(o) end end
 end
 return best
end
local target,tween,goal,offset
local motion={}
local function cancel()
 if tween then tween:Cancel() tween:Destroy() tween=nil end
end
local function release()
 cancel()
 restore(motion)
 target,goal,offset=nil,nil,nil
 clip("Farm",false) clip("Loot",false)
end
for _,mode in ipairs({"Farm","Loot"}) do
 actions[mode]=function(v)
  if v then
   if mode=="Farm" and not selected or mode=="Loot" and not next(chosen) then
    notify("Chọn mục tiêu trước") return false
   end
   local other=mode=="Farm" and "Loot" or "Farm"
   if on[other] then set(other,false) end
  end
  release()
  status[mode].Text=v and "Đang tìm…" or "Đã tắt"
 end
end
local function approach(mode,p)
 local pos=p.Position+offset
 local distance=(body.Position-pos).Magnitude
 local facing=CFrame.lookAt(pos,Vector3.new(p.Position.X,pos.Y,p.Position.Z))
 if distance>.4 then
  if not goal or (goal-pos).Magnitude>.4 or not tween or tween.PlaybackState~=Enum.PlaybackState.Playing then
   cancel()
   goal=pos
   tween=tweens:Create(body,TweenInfo.new(distance/C.Rate,Enum.EasingStyle.Linear),{CFrame=facing})
   tween:Play()
  end
  return "Đang đến "..target.Name
 end
 cancel()
 if mode=="Farm" then return attackTarget(target) end
 return collectLoot(target)
end
local function auto(mode)
 local info=status[mode]
 if not body or not hum or hum.Health<=0 then release() info.Text="Chờ hồi sinh" return end
 local found=nearest(mode,target)
 if not found then
  if target then release() end
  info.Text=mode=="Farm" and "Waiting for enemy to spawn" or "Waiting for loot to spawn"
  return
 end
 if found~=target then
  release()
  target=found
  clip(mode,true)
  save(motion,hum,"AutoRotate",false)
  save(motion,body,"Anchored",true)
  local delta=body.Position-anchor(target).Position
  local flat=Vector3.new(delta.X,0,delta.Z)
  local dir=flat.Magnitude>.01 and flat.Unit or Vector3.new(0,0,1)
  offset=mode=="Farm" and Vector3.new(0,C.Above,0)+dir*.5 or dir*C.Stop+Vector3.new(0,2,0)
 end
 info.Text=approach(mode,anchor(found))
end
local function sync()
 local model=me.Character
 local h=living(model)
 local part=h and model:FindFirstChild("HumanoidRootPart")
 if model==char and hum==h and part==body then return end
 release() restore(collisions) restore(walk) restore(jump)
 char,hum,body=model,h,part
 if on.Speed then actions.Speed(true) end
 if on.Jump then actions.Jump(true) end
 refresh()
end
