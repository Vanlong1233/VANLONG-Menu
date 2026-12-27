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
