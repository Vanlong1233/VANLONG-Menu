import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
process.chdir(fileURLToPath(new URL('.',import.meta.url)))
const parts=fs.readdirSync('.').filter(f=>/^[0-9][0-9]_.*[.]luau$/.test(f)).sort()
if(parts.length!==8) throw Error('Expected 8 parts')
const code=parts.map(f=>'-- '+f+'\n'+fs.readFileSync(f,'utf8').trimEnd()).join('\n\n')+'\n'
fs.writeFileSync('main.lua',code)
let id=0
function item(type,name,props='',children=''){
 return '<Item class="'+type+'" referent="RBX'+(++id)+'"><Properties><string name="Name">'+name+'</string>'+props+'</Properties>'+children+'</Item>'
}
const tag=t=>'<BinaryString name="Tags">'+Buffer.from(t).toString('base64')+'</BinaryString>'
function block(name,x,z,t='',spawn=false){
 const w=spawn?100:3
 return item(spawn?'SpawnLocation':'Part',name,(t?tag(t):'')+'<bool name="Anchored">true</bool><Vector3 name="size"><X>'+w+'</X><Y>'+(spawn?1:3)+'</Y><Z>'+w+'</Z></Vector3><CoordinateFrame name="CFrame"><X>'+x+'</X><Y>'+(spawn?0:2)+'</Y><Z>'+z+'</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>')
}
const scene=item('Workspace','Workspace','',block('Spawn',0,0,'',true)+block('Baseplate',0,-75,'',true).replace('SpawnLocation','Part').replaceAll('100<','600<'))
const server=item('ServerScriptService','ServerScriptService','',item('Script','VLArena','<ProtectedString name="Source"><![CDATA['+fs.readFileSync('Arena.server.luau','utf8')+']]></ProtectedString>'))
const script=item('LocalScript','VanLong','<bool name="Disabled">false</bool><ProtectedString name="Source"><![CDATA['+code+']]></ProtectedString>')
const xml=s=>'<roblox version="4"><External>null</External><External>nil</External>'+s+'</roblox>'
fs.writeFileSync('VanLong.rbxmx',xml(script))
fs.writeFileSync('VanLong.rbxlx',xml(scene+server+item('StarterPlayer','StarterPlayer','',item('StarterPlayerScripts','StarterPlayerScripts','',script))))

const live=item('Script','VanLongLive','<ProtectedString name="Source"><![CDATA['+fs.readFileSync('Live.server.luau','utf8')+']]></ProtectedString>',script)
fs.writeFileSync('VanLongLive.rbxmx',xml(live))
