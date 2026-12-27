-- VANLONG | LocalScript in StarterPlayerScripts
local player = game:GetService("Players").LocalPlayer
assert(player, "Run on the client")
local gui = player:WaitForChild("PlayerGui")
local input = game:GetService("UserInputService")
local run = game:GetService("RunService")
local light = game:GetService("Lighting")
local old = gui:FindFirstChild("VanLongMenu")
if old then old:Destroy() end

local rgb, px = Color3.fromRGB, UDim2.fromOffset
local ink, muted, base, card = rgb(239,245,255), rgb(163,179,202), rgb(16,21,35), rgb(32,41,61)
local colors = {rgb(102,238,195),rgb(177,154,255),rgb(255,184,112)}
local accent = colors[1]
local links = {}
local function listen(signal, fn)
    table.insert(links, signal:Connect(fn))
end
local function make(class,parent,props)
    local obj = Instance.new(class)
    for key,value in pairs(props) do obj[key]=value end
    obj.Parent=parent
    return obj
end
local function box(parent,x,y,w,h,color,kind)
    local obj=make(kind or "Frame",parent,{
        Size=px(w,h),Position=px(x,y),BorderSizePixel=0,
        BackgroundColor3=color or base,BackgroundTransparency=color and 0 or 1
    })
    if color then make("UICorner",obj,{CornerRadius=UDim.new(0,12)}) end
    return obj
end
local function label(parent,x,y,w,h,value,size,color,bg,fn)
    local obj=box(parent,x,y,w,h,bg,fn and "TextButton" or "TextLabel")
    obj.Text=value
    obj.TextSize=size
    obj.TextColor3=color
    obj.Font=Enum.Font.GothamMedium
    if fn then listen(obj.Activated,fn)
    else obj.TextXAlignment=Enum.TextXAlignment.Left end
    return obj
end
local root=make("ScreenGui",gui,{Name="VanLongMenu",ResetOnSpawn=false,DisplayOrder=20})
local view=make("Frame",root,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local panel=box(view,0,0,500,342,base)
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
local scale=make("UIScale",panel,{Scale=1})
local function fit()
    local size=view.AbsoluteSize
    scale.Scale=math.clamp(math.min((size.X-16)/500,(size.Y-16)/342),.1,1.15)
end
listen(view:GetPropertyChangedSignal("AbsoluteSize"),fit)
fit()
local function toggle() panel.Visible=not panel.Visible end
local open=label(view,12,12,60,44,"VL",18,base,accent,toggle)
open.Visible=false
listen(panel:GetPropertyChangedSignal("Visible"),function() open.Visible=not panel.Visible end)
local brand=label(panel,22,10,180,44,"VANLONG",22,accent)
label(panel,170,10,220,44,"MENU    /    1.0",13,muted)
label(panel,436,10,46,42,"−",26,ink,card,toggle)
listen(input.InputBegan,function(key,used)
    if not used and key.KeyCode==Enum.KeyCode.RightShift then toggle() end
end)
local pages,tabs={},{}
local active=1
local function selectPage(index)
    active=index
    for i,page in ipairs(pages) do
        page.Visible=i==index
        tabs[i].BackgroundColor3=i==index and accent or card
        tabs[i].TextColor3=i==index and base or ink
    end
end
for i,title in ipairs({"Tổng quan","Hình ảnh","Giao diện"}) do
    pages[i]=box(panel,18,120,464,206)
    tabs[i]=label(panel,18+(i-1)*157,64,150,44,title,16,ink,card,function() selectPage(i) end)
end
local function row(page,n,title)
    local r=box(pages[page],0,(n-1)*70,464,62,card)
    return r,label(r,15,0,310,62,title,16,ink)
end
local _,name=row(1,1,"")
name.Size=px(430,62)
name.TextTruncate=Enum.TextTruncate.AtEnd
name.Text=player.DisplayName.."   /   @"..player.Name
local _,stats=row(1,2,"Đang đo FPS…")
stats.Size=px(435,62)
local timer,clock=row(1,3,"")
local start,elapsed,frames=time(),0,0
label(timer,324,9,128,44,"Đặt lại",15,ink,base,function() start=time() end)
listen(run.RenderStepped,function(dt)
    frames+=1
    elapsed+=dt
    if elapsed>=.5 then
        stats.Text=string.format("%d FPS     •     %d người chơi",math.round(frames/elapsed),#game:GetService("Players"):GetPlayers())
        elapsed,frames=0,0
    end
    local t=math.floor(time()-start)
    clock.Text=string.format("Đồng hồ    %02d:%02d:%02d",t//3600,t//60%60,t%60)
end)
local original={}
local function change(obj,property,value)
    if not obj then return end
    original[obj]=original[obj] or {}
    if original[obj][property]==nil then original[obj][property]=obj[property] end
    obj[property]=value
end
local function restore()
    for obj,props in pairs(original) do
        if obj.Parent then for k,v in pairs(props) do obj[k]=v end end
    end
    table.clear(original)
end
local function step(n,title,get,update)
    local r,l=row(2,n,title)
    local function refresh() l.Text=title.."    "..get() end
    for i,d in ipairs({-1,1}) do
        label(r,320+(i-1)*70,8,62,46,d==-1 and "−" or "+",22,ink,base,function() update(d) refresh() end)
    end
    refresh()
    return refresh
end
local fov=step(1,"Góc nhìn",function()
    local cam=workspace.CurrentCamera
    return cam and math.round(cam.FieldOfView) or "…"
end,function(d)
    local cam=workspace.CurrentCamera
    if cam then change(cam,"FieldOfView",math.clamp(cam.FieldOfView+d*5,40,110)) end
end)
local hour=step(2,"Giờ trong game",function() return string.sub(light.TimeOfDay,1,5) end,function(d)
    change(light,"ClockTime",(light.ClockTime+d)%24)
end)
local reset=row(2,3,"Cài đặt hình ảnh")
label(reset,324,9,128,44,"Khôi phục",15,ink,base,function() restore() fov() hour() end)
local theme=row(3,1,"Màu chủ đạo")
for i,c in ipairs(colors) do
    label(theme,298+(i-1)*53,9,44,44,"",14,ink,c,function()
        accent=c
        brand.TextColor3=c
        open.BackgroundColor3=c
        selectPage(active)
    end)
end
local hide=row(3,2,"Thu nhỏ   /   Shift phải")
label(hide,324,9,128,44,"Thu nhỏ",15,ink,base,toggle)
local close=row(3,3,"Tắt đến lần vào game sau")
label(close,324,9,128,44,"Tắt menu",15,rgb(255,153,153),base,function() root:Destroy() end)
listen(root.Destroying,function()
    for _,link in ipairs(links) do link:Disconnect() end
    restore()
end)
selectPage(1)
return root
