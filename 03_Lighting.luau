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
