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
