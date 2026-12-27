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
