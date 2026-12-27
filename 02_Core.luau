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
