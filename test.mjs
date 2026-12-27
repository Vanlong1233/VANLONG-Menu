import {LuauState} from 'luau-web'
import fs from 'node:fs'
const s=await LuauState.createAsync()
const code=fs.readFileSync('main.lua','utf8')
const mock=`
local function noop() end
local function event()
 return {Connect=function(self,f) local old=self.fire self.fire=function(...) if old then old(...) end f(...) end return {Disconnect=noop} end}
end
local function obj(k)
 local o={GetAttribute=noop,AssemblyMass=4,ClassName=k,AbsoluteSize={X=720,Y=420},DescendantAdded=event(),Activated=event(),InputBegan=event(),FocusLost=event(),Event=event(),Destroying=event(),Destroy=noop,GetPropertyChangedSignal=event,FindFirstChild=noop,FindFirstChildOfClass=noop,FindFirstAncestorOfClass=noop,GetDescendants=function()return {}end}
 function o:IsA(c)return k==c end
 function o:IsDescendantOf(w)return self.Parent==w end
 return o
end
local function vec(x,y,z)
 local v={X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)}
 return setmetatable(v,{__unm=function()return vec(-x,-y,-z)end,__index=function(t,k) if k=="Unit" then return vec(x/v.Magnitude,y/v.Magnitude,z/v.Magnitude) end end,__sub=function(a,b)return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end,__add=function(a,b)return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end,__mul=function(a,b)return vec(a.X*b,a.Y*b,a.Z*b)end})
end
local function tuple(...)return {...}end
local Color3,UDim2,UDim,Vector2,Vector3={fromRGB=tuple,new=tuple},{fromOffset=tuple,fromScale=tuple},{new=tuple},{new=tuple},{new=vec}
Vector3.yAxis=vec(0,1,0) Vector3.zero=vec(0,0,0) Vector3.zAxis=vec(0,0,1)
local Enum={PositionAlignmentMode={},OrientationAlignmentMode={},ZIndexBehavior={},Font={},KeyCode={},TextTruncate={},UserInputType={},Material={},EasingStyle={},PlaybackState={}}
local CFrame,TweenInfo={lookAt=function(a,b)return a end},{new=tuple}
local time=function()return 1 end
local Instance={new=obj}
local workspace=obj("Workspace")
local function actor(x)
 local m,h,p=obj("Model"),obj("Humanoid"),obj("BasePart")
 m.Parent=workspace m.Name="Dummy" h.Health=100 h.MaxHealth=100 h.WalkSpeed=16 h.JumpPower=50 h.UseJumpPower=true h.AutoRotate=true p.Position=vec(x,0,0) p.CanCollide=true p.Anchored=false
 m.FindFirstChildOfClass=function()return h end m.FindFirstChild=function()return p end
 m.GetDescendants=function()return {p}end
 return m,h,p
end
local a,h,p=actor(0)
local e1,h1=actor(5)
local e2=actor(10)
local chest=obj("BasePart") chest.Parent=workspace chest.Position=vec(15,0,10) chest.Name="Chest"
local db={FarmableEnemy={e1,e2},LootChest={chest}}
local user={GetAttributeChangedSignal=event,GetAttribute=noop,Character=a,WaitForChild=function()return obj("PlayerGui")end}
local l=obj("Lighting") l.GlobalShadows=true l.FogEnd=500 l.Brightness=1 l.Ambient=1 l.OutdoorAmbient=1 l.ExposureCompensation=0
local services={ReplicatedStorage={FindFirstChild=noop,ChildAdded=event(),GetChildren=function()return {} end},Players={LocalPlayer=user,GetPlayers=function()return {user,{Character=e2,Name="Other"}}end,GetPlayerFromCharacter=noop},Lighting=l,UserInputService={InputBegan=event(),InputChanged=event(),InputEnded=event()},RunService={Heartbeat=event(),PreSimulation=event()},CollectionService={GetTagged=function(_,k)return db[k] or {} end,HasTag=noop},TweenService={Create=function(_,part,t,props)return {Cancel=noop,Destroy=noop,Play=function()part.Position=props.CFrame end}end}}
local game={GetService=function(_,k)return services[k]end}
`
const checks=`
set("Lag",true) set("Bright",true) set("Lag",false) assert(l.GlobalShadows and l.Brightness==2.4)
set("Bright",false) assert(l.Brightness==1)
set("Speed",true) set("Jump",true) assert(h.WalkSpeed==36 and h.JumpPower==65)
set("Farm",true) assert(not on.Farm)
selected="Dummy" set("Farm",true) tickMenu(1) assert(target==e1 and drive and not p.Anchored)
h1.Health=0 tickMenu(1) assert(target==e2)
set("Clip",true) chosen.LootChest=true set("Loot",true) tickMenu(1)
assert(not on.Farm and target==chest)
run.PreSimulation.fire() assert(not p.CanCollide)
chest.Parent=nil tickMenu(1) assert(not target and not p.Anchored and not p.CanCollide)
set("Clip",false) assert(p.CanCollide)
set("ESP",true) tickMenu(1) assert(next(markers)) set("ESP",false) assert(not next(markers))
h.Health=0 tickMenu(1) assert(h.WalkSpeed==16 and h.JumpPower==50)
local new,h2=actor(0) user.Character=new tickMenu(1) assert(h2.WalkSpeed==36)
for i=1,50 do set("Speed",false) set("Speed",true) end
cleanup() assert(h2.WalkSpeed==16 and h2.JumpPower==50)
return "PASS"
`
try{s.loadstring(code,'main',true);console.log(await s.loadstring(mock+code.trimEnd().slice(0,-11)+checks,'suite',true)())}catch(e){console.log(e.message);process.exitCode=1}


