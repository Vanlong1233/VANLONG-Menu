-- 01_Config.luau
local C={
 Key=Enum.KeyCode.RightShift, Speed={4,80,36}, JumpPower={10,150,65}, JumpHeight={2,35,12},
 Above=15, Side=11, Stop=3, Rate=155, ScanRadius=1500, Interval=.25, Folder="Enemies", Loot={"LootChest","DevilFruit"},
 Outline=Color3.fromRGB(255,165,92), Health=Color3.fromRGB(70,235,167),
 Names=true, HP=true, Distance=true, Opposing=false,
 Brightness=2.4, Ambient=Color3.fromRGB(150,150,165), Exposure=.2,
 LootTimeout=4, RetryDelay=6, Decor="VLDecor", Batch=180
}

local function channel()
 local storage=game:GetService("ReplicatedStorage")
 return storage:FindFirstChild("VLLiveAction") or storage:FindFirstChild("VLTrainingAction")
end
local function interact(kind,t,name)
 local remote=channel()
 if not remote then return "Cần cài VanLongLive trên máy chủ" end
 remote:FireServer(kind,t,name)
 if kind=="Hit" then return "Tấn công • "..math.ceil(t.Humanoid.Health).." HP" end
 return kind=="Loot" and "Chờ máy chủ" or "Đang gặp NPC"
end
local function attackTarget(t) return interact("Hit",t) end
local function collectLoot(t) return interact("Loot",t) end

-- 02_Core.luau
local players=game:GetService("Players")
local me=players.LocalPlayer
assert(me,"VANLONG requires a LocalScript")
local gui=me:WaitForChild("PlayerGui")
local tags=game:GetService("CollectionService")
local lighting=game:GetService("Lighting")
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local tweens=game:GetService("TweenService")
local old=gui:FindFirstChild("VanLongMenu")
if old then
 local stop=old:FindFirstChild("Shutdown")
 if stop then stop:Fire() task.wait() end
 old:Destroy()
end
local function make(kind,parent,props)
 local o=Instance.new(kind)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent
 return o
end
local root=make("ScreenGui",gui,{Name="VanLongMenu",ResetOnSpawn=false,DisplayOrder=22,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local shutdown=make("BindableEvent",root,{Name="Shutdown"})
local connections,on,actions,buttons={},{Opposing=C.Opposing},{},{}
local function bind(signal,f) table.insert(connections,signal:Connect(f)) end
local function save(cache,obj,k,v)
 local row=cache[obj] or {}
 cache[obj]=row
 if row[k]==nil then row[k]=obj[k] end
 if obj[k]~=v then obj[k]=v end
end
local function restore(cache)
 for obj,row in pairs(cache) do
  for k,v in pairs(row) do obj[k]=v end
 end
 table.clear(cache)
end
local function living(model)
 local h=model and model:FindFirstChildOfClass("Humanoid")
 return h and h.Health>0 and h or nil
end
local function anchor(o)
 if not o then return nil end
 if o:IsA("BasePart") then return o end
 if o:IsA("Model") then return o:FindFirstChild("HumanoidRootPart") or o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) end
end
local notify,refresh,set,status
local char,hum,body
local selected,chosen=nil,{}

-- 03_Lighting.luau
local low,bright={},{}
local effects={}
for name in string.gmatch("ParticleEmitter Trail Beam Smoke Fire Sparkles PointLight SpotLight SurfaceLight BloomEffect BlurEffect SunRaysEffect ColorCorrectionEffect DepthOfFieldEffect","%w+") do effects[name]=true end
local function protected(o)
 while o and o~=workspace and o~=lighting do
  if o:IsA("Tool") or o:IsA("LayerCollector") or o:FindFirstChildOfClass("Humanoid") or tags:HasTag(o,"FarmableEnemy") then return true end
  for _,tag in ipairs(C.Loot) do if tags:HasTag(o,tag) then return true end end
  o=o.Parent
 end
 return false
end
local function reduce(o)
 if not (o:IsDescendantOf(workspace) or o:IsDescendantOf(lighting)) then return end
 if effects[o.ClassName] then
  if not protected(o) then save(low,o,"Enabled",false) end
 elseif (tags:HasTag(o,C.Decor) or (o.Parent and tags:HasTag(o.Parent,C.Decor))) and not protected(o) then
  if o:IsA("BasePart") then
   save(low,o,"Material",Enum.Material.SmoothPlastic)
   save(low,o,"CastShadow",false)
  elseif o:IsA("Decal") then save(low,o,"Transparency",1) end
 end
end
local queue={}
local function enqueue(o) if on.Lag then table.insert(queue,o) end end
bind(workspace.DescendantAdded,enqueue)
bind(lighting.DescendantAdded,enqueue)
local function batch()
 for i=1,math.min(#queue,C.Batch) do reduce(table.remove(queue)) end
end
actions.Lag=function(v)
 if not v then table.clear(queue) restore(low) return end
 save(low,lighting,"GlobalShadows",false)
 save(low,lighting,"FogEnd",100000)
 for _,container in ipairs({workspace,lighting}) do
  for _,o in ipairs(container:GetDescendants()) do enqueue(o) end
 end
end
actions.Bright=function(v)
 if not v then restore(bright) return end
 for k,value in pairs({Brightness=C.Brightness,Ambient=C.Ambient,OutdoorAmbient=C.Ambient,ExposureCompensation=C.Exposure}) do
  save(bright,lighting,k,value)
 end
end

-- 04_Character.luau
local collisions,requests,walk,jump={},{},{},{}
local values={Speed=C.Speed[3],JumpHeight=C.JumpHeight[3],JumpPower=C.JumpPower[3]}
local function jumpKey() return hum and hum.UseJumpPower and "JumpPower" or "JumpHeight" end
local warned=false
local sentAt=-1
local pendingSpeed
actions.Speed=function(v)
 warned=false
 pendingSpeed=v and values.Speed or 0
 if not v then restore(walk) elseif hum then save(walk,hum,"WalkSpeed",values.Speed) end
end
local jumpMode
actions.Jump=function(v)
 restore(jump)
 jumpMode=jumpKey()
 if v and hum then save(jump,hum,jumpMode,values[jumpMode]) end
end
local function clip(owner,v)
 requests[owner]=v or nil
 if not next(requests) then restore(collisions) end
end
actions.Clip=function(v) clip("Manual",v) end
bind(run.PreSimulation,function()
 if char and hum and hum.Health>0 and next(requests) then
  for _,p in ipairs(char:GetDescendants()) do
   if p:IsA("BasePart") and not p:FindFirstAncestorOfClass("Tool") then save(collisions,p,"CanCollide",false) end
  end
 end
end)
local function checkSpeed()
 if pendingSpeed and time()-sentAt>=.2 then
  local link=channel()
  if link then link:FireServer("SetSpeed",pendingSpeed) sentAt=time() pendingSpeed=nil end
 end
 if hum and on.Speed and not warned and math.abs(hum.WalkSpeed-values.Speed)>.01 then
  warned=true
  notify("Game đã ghi đè WalkSpeed")
 end
 if on.Jump and jumpMode~=jumpKey() then actions.Jump(true) refresh() end
end

-- 05_Targets.luau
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
  if available(o,"Farm") and (not body or (anchor(o).Position-body.Position).Magnitude<=C.ScanRadius) then
   table.insert(list,o)
  end
 end
 return list
end
local function provider(name)
 local nearestNPC,best=nil,math.huge
 if not body then return nil end
 for _,npc in ipairs(tags:GetTagged("VLQuestNPC")) do
  local part=anchor(npc)
  if part and npc:IsDescendantOf(workspace) and npc:GetAttribute("QuestEnemy")==name then
   local d=(part.Position-body.Position).Magnitude
   if d<best then nearestNPC,best=npc,d end
  end
 end
 return nearestNPC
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
    local active=me:GetAttribute("VLQuestEnemy")
    if not selected then notify("Chọn loại quái trước") return false end
    if active and active~=selected then notify("Đang làm nhiệm vụ "..active) return false end
    if not provider(selected) then notify("Không có NPC giao nhiệm vụ "..selected) return false end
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
  local active=me:GetAttribute("VLQuestEnemy")
  if active and active~=selected then set(mode,false) notify("Nhiệm vụ khác • "..active) return end
 end
 local found
 if kind=="Quest" then found=provider(selected)
 else found=nearest(kind,target) end
 if not found then
  if target then release() end
  info.Text=kind=="Farm" and "Chờ quái hồi sinh" or kind=="Quest" and "Chờ NPC" or "Chờ vật phẩm • "..(me:GetAttribute("VLSessionTotal") or 0).." đã nhặt"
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
 local distance=(body.Position-anchor(found).Position).Magnitude
 if (kind=="Farm" and distance<=21.5 and body.Position.Y-anchor(found).Position.Y>=C.Above-2)
  or (kind=="Loot" and distance<=5.4) or (kind=="Quest" and distance<=6.3) then
  if kind=="Farm" then msg=attackTarget(found)
  elseif kind=="Loot" then msg=collectLoot(found)
  else msg=interact("Quest",found,selected) end
 end
 if mode=="Quest" then
  msg=(q==nil and "Nhận" or q>=3 and "Trả" or q.."/3").." • "..found.Name
 elseif mode=="Loot" then
  msg=msg.." • "..(me:GetAttribute("VLSessionTotal") or 0).." vật phẩm"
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

-- 06_Players.luau
local markers={}
local function removeMarker(p)
 local m=markers[p]
 if m then m.outline:Destroy() m.board:Destroy() markers[p]=nil end
end
local function marker(model,part)
 local outline=make("Highlight",model,{Adornee=model,FillTransparency=.9,OutlineColor=C.Outline,FillColor=C.Outline})
 local board=make("BillboardGui",root,{Adornee=part,AlwaysOnTop=true,Size=UDim2.fromOffset(215,40),StudsOffset=Vector3.new(0,3.5,0)})
 local text=make("TextLabel",board,{Size=UDim2.fromScale(1,.7),BackgroundTransparency=1,TextSize=14,TextColor3=Color3.new(1,1,1),TextStrokeTransparency=.15})
 local bg=make("Frame",board,{Visible=C.HP,Size=UDim2.fromOffset(104,5),Position=UDim2.fromOffset(55,31),BackgroundColor3=Color3.new(.12,.12,.15),BorderSizePixel=0})
 local bar=make("Frame",bg,{BackgroundColor3=C.Health,BorderSizePixel=0})
 return {outline=outline,board=board,text=text,bar=bar,model=model}
end
local function updatePlayers()
 local keep={}
 for _,p in ipairs(players:GetPlayers()) do
  local model=p.Character
  local h=living(model)
  local part=h and anchor(model)
  local ally=me.Team and p.Team==me.Team and not p.Neutral and not me.Neutral
  if p~=me and part and not (on.Opposing and ally) then
   keep[p]=true
   local m=markers[p]
   if m and (m.model~=model or m.board.Adornee~=part) then removeMarker(p) m=nil end
   m=m or marker(model,part)
   markers[p]=m
   local fields={}
   if C.Names then table.insert(fields,p.Name) end
   if C.Distance and body then table.insert(fields,math.round((part.Position-body.Position).Magnitude).." stud") end
   if C.HP then table.insert(fields,math.ceil(h.Health).." HP") end
   m.text.Text=table.concat(fields," • ")
   m.bar.Size=UDim2.fromScale(math.clamp(h.Health/math.max(h.MaxHealth,1),0,1),1)
  end
 end
 for p in pairs(markers) do if not keep[p] then removeMarker(p) end end
end
actions.ESP=function(v) if not v then for p in pairs(markers) do removeMarker(p) end end end

-- 07_Interface.luau
local px=UDim2.fromOffset
local rgb=Color3.fromRGB
local bg,card,ink,mint,muted=rgb(14,21,33),rgb(34,45,63),rgb(237,245,255),rgb(99,235,191),rgb(175,190,215)
local function widget(kind,parent,x,y,w,h,color,text)
 local o=make(kind,parent,{Size=px(w,h),Position=px(x,y),BackgroundColor3=color or bg,BackgroundTransparency=color and 0 or 1,BorderSizePixel=0})
 if color then make("UICorner",o,{CornerRadius=UDim.new(0,9)}) end
 if text then
  o.Font=Enum.Font.GothamMedium o.TextSize=14 o.TextColor3=ink o.Text=text
  o.TextTruncate=Enum.TextTruncate.AtEnd
 end
 return o
end
local function button(p,x,y,w,h,text,fn)
 local b=widget("TextButton",p,x,y,w,h,card,text)
 bind(b.Activated,fn)
 return b
end
local function paint(o,active)
 o.BackgroundColor3=active and mint or card
 o.TextColor3=active and bg or ink
end
local view=make("Frame",root,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local panel=widget("Frame",view,0,0,400,352,bg)
local scale=make("UIScale",panel,{Scale=1})
local title=widget("TextLabel",panel,12,5,265,42,nil,"VANLONG    /    UTILITIES     3.3")
title.TextColor3=mint title.Active=true
local function place(x,y)
 local size=view.AbsoluteSize
 panel.Position=px(math.clamp(x,0,math.max(0,size.X-400*scale.Scale)),math.clamp(y,0,math.max(0,size.Y-352*scale.Scale)))
end
local function resize()
 local s=view.AbsoluteSize
 scale.Scale=math.clamp(math.min((s.X-10)/400,(s.Y-10)/352),.1,1)
 place(14,(s.Y-352*scale.Scale)/2)
end
bind(view:GetPropertyChangedSignal("AbsoluteSize"),resize) resize()
local drag
local function draggable(o,fn)
 o.Active=true
 bind(o.InputBegan,function(e)
  if e.UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then
   drag={e,fn} fn(e.Position,true)
  end
 end)
end
bind(input.InputChanged,function(e)
 if drag and (drag[1]==e or (drag[1].UserInputType==Enum.UserInputType.MouseButton1 and e.UserInputType==Enum.UserInputType.MouseMovement)) then drag[2](e.Position,false) end
end)
bind(input.InputEnded,function(e) if drag and drag[1]==e then drag=nil end end)
local start,origin
draggable(title,function(pos,first)
 if first then start=pos origin=panel.Position end
 place(origin.X.Offset+pos.X-start.X,origin.Y.Offset+pos.Y-start.Y)
end)
local function toggle() panel.Visible=not panel.Visible end
local mini=button(view,10,12,54,44,"VL",toggle)
mini.Visible=false paint(mini,true)
bind(panel:GetPropertyChangedSignal("Visible"),function() mini.Visible=not panel.Visible end)
button(panel,296,6,44,37,"−",toggle)
button(panel,346,6,44,37,"×",function() shutdown:Fire() end)
bind(input.InputBegan,function(e,used) if not used and e.KeyCode==C.Key then toggle() end end)
local note=widget("TextLabel",panel,10,313,380,34,nil,"Kéo tiêu đề để di chuyển")
note.TextColor3=mint
local untilTime=0
notify=function(msg) note.Text=msg untilTime=time()+3 end
local pages,tabs={},{}
local popup=widget("Frame",panel,10,99,380,211,card)
popup.Visible=false
local function page(i)
 popup.Visible=false
 for n,p in ipairs(pages) do p.Visible=n==i paint(tabs[n],i==n) end
end
for i,name in ipairs({"Nhân vật","Tự động","Hiển thị","Loot phiên"}) do
 pages[i]=widget("Frame",panel,12,100,376,208)
 tabs[i]=button(panel,12+(i-1)*95,52,91,39,name,function() page(i) end)
end
popup.ZIndex=4
local updates={}
refresh=function()
 for key,b in pairs(buttons) do
  paint(b,on[key]) b.Text=b.Name..(on[key] and "   ON" or "   OFF")
 end
 for _,fn in ipairs(updates) do fn() end
end
set=function(key,v)
 local prev=on[key]
 on[key]=v
 if actions[key] and actions[key](v)==false then on[key]=prev refresh() return end
 notify(buttons[key].Name..(v and " • Đã bật" or " • Đã tắt"))
 refresh()
end
local function switch(i,key,text,x,y,w)
 local b=button(pages[i],x,y,w,43,text,function() set(key,not on[key]) end)
 b.Name=text buttons[key]=b
end
local function slider(key,titleText,y)
 switch(1,key,titleText,0,y,170)
 local field=widget("TextBox",pages[1],298,y,78,43,card,"")
 local track=widget("Frame",pages[1],180,y,108,43)
 local line=widget("Frame",track,0,18,108,7,card)
 local fill=widget("Frame",line,0,0,1,7,mint)
 local function prop() return key=="Speed" and "Speed" or jumpKey() end
 local function draw()
  local k=prop() local range=C[k]
  field.Text=tostring(values[k])
  fill.Size=UDim2.fromScale((values[k]-range[1])/(range[2]-range[1]),1)
 end
 local function apply(n)
  local k=prop() local r=C[k]
  if not n or n~=n or math.abs(n)==math.huge then notify("Giá trị không hợp lệ")
  else
   values[k]=math.clamp(math.round(n),r[1],r[2])
   if on[key] then actions[key](true) end
  end
  draw()
 end
 bind(field.FocusLost,function() apply(tonumber(field.Text)) end)
 draggable(track,function(pos)
  local r=C[prop()]
  apply(r[1]+(r[2]-r[1])*math.clamp((pos.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X),0,1))
 end)
 table.insert(updates,draw)
end
slider("Speed","Walk Speed",0) slider("Jump","High Jump",58)
switch(1,"Clip","Noclip",0,116,376)
widget("TextLabel",pages[1],0,164,376,40,nil,"Noclip có thể khiến bạn rơi xuyên sàn.")
switch(3,"Lag","Fix Lag",0,0,376) switch(3,"Bright","Full Bright",0,54,376)
switch(3,"ESP","Player ESP",0,108,376) switch(3,"Opposing","Chỉ hiện đối thủ",0,162,376)
status={}
local search=widget("TextBox",popup,9,7,285,39,bg,"")
search.PlaceholderText="Tìm theo tên…" search.ClearTextOnFocus=false
button(popup,300,7,72,39,"Xong",function()
 popup.Visible=false
 if on.Loot and not next(chosen) then set("Loot",false) end
end)
local list=widget("ScrollingFrame",popup,8,52,364,150)
list.ScrollBarThickness=5
local modeNow,options=nil,{}
local choices={}
local signature=""
local lastScan=0
local function rebuild(passive)

 local names,seen={},{}
 if modeNow=="Farm" then
  for _,o in ipairs(enemies()) do
   local d=body and math.round((body.Position-anchor(o).Position).Magnitude) or 0
   if not seen[o.Name] then seen[o.Name]={count=0,d=d} table.insert(names,o.Name) end
   local entry=seen[o.Name] entry.count+=1 entry.d=math.min(entry.d,d)
  end
 else names=table.clone(C.Loot) end
 if modeNow=="Farm" then table.sort(names,function(a,b) return seen[a].d<seen[b].d end) else table.sort(names) end
 local parts={modeNow or "",search.Text}
 for _,name in ipairs(names) do
  local entry=seen[name]
  table.insert(parts,name..(entry and (":"..entry.count..":"..entry.d..":"..tostring(provider(name)~=nil)) or ""))
 end
 local hash=table.concat(parts,"|")
 if passive==true and signature==hash then return end
 signature=hash
 local scroll=list.CanvasPosition
 for _,o in ipairs(options) do o:Destroy() end
 table.clear(options)
 for _,name in ipairs(names) do
  if string.find(string.lower(name),string.lower(search.Text),1,true) then
   local entry=seen[name]
   local caption=entry and (name.."  ×"..entry.count.."  •  "..entry.d.." stud"..(provider(name) and "  •  Quest" or "")) or (name=="LootChest" and "Rương • LootChest" or name=="DevilFruit" and "Trái • DevilFruit" or name)
   local b=widget("TextButton",list,0,#options*44,353,40,bg,caption)
   paint(b,modeNow=="Farm" and selected==name or modeNow=="Loot" and chosen[name])
   table.insert(options,b)
   b.Activated:Connect(function()
    if modeNow=="Farm" then
     if on.Quest and name~=selected then set("Quest",false) end
     selected=name popup.Visible=false
    else
     chosen[name]=not chosen[name] or nil
     paint(b,chosen[name])
     if on.Loot and not next(chosen) then release() end
    end
    refresh()
   end)
  end
 end
 list.CanvasSize=px(0,#options*44)
 list.CanvasPosition=passive==true and scroll or Vector2.new(0,0)
 if #options==0 and passive~=true then notify("Không tìm thấy mục tiêu") end
end
local function scanOpenMenu()
 if popup.Visible and panel.Visible and modeNow=="Farm" and time()-lastScan>=1 then lastScan=time() rebuild(true) end
end
bind(search:GetPropertyChangedSignal("Text"),rebuild)
for i,mode in ipairs({"Farm","Loot"}) do
 local y=(i-1)*74
 switch(2,mode,"Auto "..mode,0,y,149)
 choices[mode]=button(pages[2],157,y,219,43,"",function()
  modeNow=mode search.Text="" rebuild() popup.Visible=true
 end)
 status[mode]=widget("TextLabel",pages[2],0,y+43,376,28,nil,"Đã tắt")
 status[mode].TextColor3=muted
end
table.insert(updates,function()
 choices.Farm.Text=selected or "Chọn quái  +"
 local names={}
 for name in pairs(chosen) do table.insert(names,name) end
 table.sort(names)
 choices.Loot.Text=next(chosen) and table.concat(names,", ") or "Chọn vật phẩm  +"
end)
switch(2,"Quest","Auto Quest",0,153,165)
status.Quest=widget("TextLabel",pages[2],172,153,204,43,nil,"Đã tắt")

local purse=widget("TextLabel",pages[4],0,0,376,42,card,"")
purse.TextColor3=mint
local chestCount=widget("TextLabel",pages[4],0,55,176,46,nil,"")
local fruitCount=widget("TextLabel",pages[4],0,110,176,46,nil,"")
local function drawBag()
 local function count(k) return me:GetAttribute("VLSession"..k) or 0 end
 purse.Text="Đã nhặt trong phiên   •   "..count("Total")
 chestCount.Text="Rương   × "..count("Chest")
 fruitCount.Text="Trái   × "..count("Fruit")
end
widget("TextLabel",pages[4],175,55,200,46,nil,"LootChest").TextColor3=mint
widget("TextLabel",pages[4],175,110,200,46,nil,"DevilFruit").TextColor3=mint
widget("TextLabel",pages[4],0,162,376,41,nil,"Chỉ tính lượt máy chủ xác nhận trong phiên.").TextColor3=muted
local function attachFeedback(link)
 if (link.Name=="VLTrainingAction" or link.Name=="VLLiveAction") and link:IsA("RemoteEvent") then bind(link.OnClientEvent,notify) end
end
local storage=game:GetService("ReplicatedStorage")
bind(storage.ChildAdded,attachFeedback)
for _,link in ipairs(storage:GetChildren()) do attachFeedback(link) end
for _,k in ipairs({"VLSessionChest","VLSessionFruit","VLSessionTotal"}) do bind(me:GetAttributeChangedSignal(k),drawBag) end
drawBag()
page(1) refresh()

-- 08_Runtime.luau
local stopped=false
local function cleanup()
 if stopped then return end
 stopped=true
 if on.Speed or pendingSpeed then local link=channel() if link then link:FireServer("SetSpeed",0) end end
 for _,conn in ipairs(connections) do conn:Disconnect() end
 table.clear(connections)
 drag=nil
 release()
 restore(collisions) restore(walk) restore(jump)
 actions.ESP(false) actions.Bright(false) actions.Lag(false)
end
bind(shutdown.Event,function() cleanup() root:Destroy() end)
bind(root.Destroying,cleanup)
if typeof(script)=="Instance" and script:IsA("LocalScript") then
 bind(script.Destroying,function() cleanup() root:Destroy() end)
end
local elapsed=0
local function tickMenu(dt)
 if stopped then return end
 batch()
 elapsed+=dt
 if elapsed<C.Interval then return end
 elapsed=0
 if untilTime>0 and time()>untilTime then note.Text="" untilTime=0 end
 sync() checkSpeed() scanOpenMenu()
 if on.Farm then auto("Farm") elseif on.Quest then auto("Quest") elseif on.Loot then auto("Loot") end
 if on.ESP then updatePlayers() end
end
bind(run.Heartbeat,function(dt)
 local ok,err=pcall(tickMenu,dt)
 if not ok then
  warn("VANLONG: "..tostring(err))
  notify("Lỗi • xem Output")
  cleanup()
  root:Destroy()
 end
end)
sync()
return root
