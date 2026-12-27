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
