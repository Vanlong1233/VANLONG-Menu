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
local skipUntil=setmetatable({},{__mode="k"})
local attemptedAt
local function nearest(mode,current)
 local best,dist=nil,math.huge
 local function consider(o)
  if not available(o,mode) then return end
  if mode=="Loot" and (skipUntil[o] or 0)>time() then return end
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

local target,attachment,drive,turn,offset
local motion={}
local modes={"Farm","Loot","Quest"}
local function release()
 if attachment then
  drive:Destroy() turn:Destroy() attachment:Destroy()
  if body and body.Parent then body.AssemblyLinearVelocity=Vector3.zero end
 end
 restore(motion)
 target,attachment,drive,turn=nil,nil,nil,nil
 for _,k in ipairs(modes) do clip(k,false) end
end
for _,mode in ipairs(modes) do
 actions[mode]=function(v)
  if v then
   if mode=="Quest" then
    selected=questName(selected)
    if not selected then notify("Chọn loại quái cho nhiệm vụ") return false end
   end
   if mode=="Farm" and not selected or mode=="Loot" and not next(chosen) then
    notify("Chọn mục tiêu trước") return false
   end
   for _,k in ipairs(modes) do if mode~=k and on[k] then set(k,false) end end
  end
  release()
  status[mode].Text=v and "Đang tìm…" or "Đã tắt"
 end
end
local function fly(mode,found,kind)
 target=found
 if not attachment then
  clip(mode,true)
  save(motion,hum,"AutoRotate",false)
  attachment=make("Attachment",body,{Name="VLGuide"})
  drive=make("AlignPosition",body,{Name="VLDrive",Mode=Enum.PositionAlignmentMode.OneAttachment,Attachment0=attachment,ApplyAtCenterOfMass=true,MaxForce=body.AssemblyMass*1400,MaxVelocity=C.Rate,Responsiveness=26,Position=body.Position})
  turn=make("AlignOrientation",body,{Name="VLTurn",Mode=Enum.OrientationAlignmentMode.OneAttachment,Attachment0=attachment,MaxTorque=1e6,Responsiveness=18})
 end
 local delta=body.Position-anchor(found).Position
 local flat=Vector3.new(delta.X,0,delta.Z)
 local dir=flat.Magnitude>.01 and flat.Unit or Vector3.zAxis
 local height=math.max(C.Above,(found:GetAttribute("Reach") or 0)+5)
 offset=kind=="Farm" and Vector3.yAxis*height+dir*C.Side or dir*C.Stop+Vector3.yAxis*1.5
 turn.CFrame=CFrame.lookAt(Vector3.zero,-dir)
 drive.Position=anchor(found).Position+offset
end
bind(run.PreSimulation,function()
 if not drive or not target or not target.Parent then return end
 local p=anchor(target)
 if p then drive.Position=p.Position+offset end
end)
local function auto(mode)
 local info=status[mode]
 if not body or not hum or hum.Health<=0 then release() info.Text="Chờ hồi sinh" return end
 local q=me:GetAttribute("VLProgress")
 local kind=mode
 if mode=="Quest" then
  kind=(q==nil or q>=3) and "Quest" or "Farm"
  selected=questName(selected)
 end
 local found
 if kind=="Quest" then
  local best=math.huge
  for _,npc in ipairs(tags:GetTagged("VLQuestNPC")) do
   local part=anchor(npc)
   if part and npc:IsDescendantOf(workspace) then
    local d=(body.Position-part.Position).Magnitude
    if d<best then found=npc best=d end
   end
  end
 else found=nearest(kind,target) end
 if not found then
  if target then release() end
  info.Text=kind=="Farm" and "Waiting for enemy to spawn" or kind=="Quest" and "Chờ NPC" or "Chờ vật phẩm • "..(me:GetAttribute("VLLoot") or 0).." đã nhặt"
  return
 end
 if found~=target then
  attemptedAt=kind=="Loot" and (time()+(body.Position-anchor(found).Position).Magnitude/C.Rate) or nil
  fly(mode,found,kind)
 end
 if kind=="Loot" and attemptedAt and time()-attemptedAt>C.LootTimeout then
  skipUntil[found]=time()+C.RetryDelay
  release()
  notify("Chưa nhận được • sẽ thử lại")
  return
 end
 local msg="Đang bay"
 if (kind=="Loot" and (anchor(found).Position-body.Position).Magnitude<4.9) or (drive.Position-body.Position).Magnitude<1 then
  if kind=="Farm" then msg=attackTarget(found)
  elseif kind=="Loot" then msg=collectLoot(found)
  else msg=interact("Quest",found,selected) end
 end
 if mode=="Quest" then
  msg=(q==nil and "Nhận đơn" or q==3 and "Trả đơn" or q.."/3").." • "..(me:GetAttribute("VLCoins") or 0).." xu"
 elseif mode=="Loot" then
  msg=msg.." • "..(me:GetAttribute("VLLoot") or 0).." vật phẩm"
 elseif mode=="Farm" then
  msg=msg.." • "..(me:GetAttribute("VLKills") or 0).." hạ"
 end
 info.Text=msg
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
