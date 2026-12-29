--[[
Rez Hub UI Library | Fluent Renewed
MIT License 

Copyright (c) 2024-present ActualMasterOogway

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]

local function aym(ayn, FN, jV)
local jW = "Rez/cache/night/" .. FN .. "/"
local dc = { root = jW, version = FN, icons = {} }
if jV.icons then
for _, ayo in ipairs(jV.icons.files) do
local VM = ayo[1]:match("^icons/([%w_%-]+)%.png$")
if VM then dc.icons[VM] = true end
end
end
local FO, FP, FQ, VN = {}, {}, {}, {}
local function ayp(ayq)
local jX = ""
for VO in ayq:gmatch("([^/]+)/") do
jX = jX == "" and VO or jX .. "/" .. VO
if not VN[jX] then
if not isfolder(jX) then makefolder(jX) end
VN[jX] = true
end
end
end
local function VP(qX, wp)
if wp:sub(-5) == ".webm" then return qX:sub(1,4) == "\026\069\223\163" end
if wp:sub(-4) == ".png" then return qX:sub(1,8) == "\137PNG\r\n\26\n" end
if wp:sub(-4) == ".jpg" then return qX:sub(1,3) == "\255\216\255" end
return wp:sub(-5) == ".webp" and qX:sub(1,4) == "RIFF" and qX:sub(9,12) == "WEBP"
end
local VQ, wq = {}, {}
local function VR(wr, FR, VS)
if type(wr) ~= "string" or #wr ~= FR.size then return false end
if type(crypt) == "table" and type(crypt.hash) == "function" then
local ayr, FS = pcall(crypt.hash, wr, "sha256")
if ayr and type(FS) == "string" and #FS == 64 then
return FS:lower() == FR.hash
end
end
if VS then return VS(wr, true) == FR.hash end
return true
end
local function ays(VT, ayt)
local VU = {}
for VV, VW in ipairs(VT.files) do
local FT = jW .. VW[1]
if not isfile(FT) then return false end
local ws = readfile(FT)
if type(ws) ~= "string" or #ws ~= VW[2] or not VP(ws,FT) then return false end
VU[VV] = ws
if VV % 32 == 0 then task.wait() end
end
return VR(table.concat(VU), VT, ayt)
end
local function ayu(ayv, mK, VX)
local FU = jW .. ayv .. ".ready"
if isfile(FU) and readfile(FU) == mK.hash then
local ayw, ayx = pcall(ays, mK, VX)
if ayw and ayx then return true end
end
local FV = game:HttpGet(ayn .. mK.file)
if not VR(FV, mK, VX) then return false end
local wt = 1
for ayy, VY in ipairs(mK.files) do
local qY, VZ = jW .. VY[1], VY[2]
local FW = FV:sub(wt, wt + VZ - 1)
if not VP(FW, qY) then return false end
ayp(qY)
writefile(qY, FW)
if not isfile(qY) or readfile(qY) ~= FW then return false end
wt += VZ
if ayy % 32 == 0 then task.wait() end
end
if wt ~= #FV + 1 then return false end
writefile(FU, mK.hash)
return true
end
function dc.fetch(ck, wu)
if not jV[ck] or type(isfile) ~= "function" or type(readfile) ~= "function"
or type(writefile) ~= "function" or type(makefolder) ~= "function" or type(isfolder) ~= "function"
or type(getcustomasset or getsynasset) ~= "function" then return false end
while FP[ck] do task.wait(.1) end
if VQ[ck] or (FO[ck] and not wu) then return true end
if FQ[ck] and not wu then return false end
FP[ck] = true
local ayz, ayA = pcall(ayu, ck, jV[ck], wu)
FP[ck] = nil
if ayz and ayA then
FO[ck], FQ[ck] = true, nil
if wu then VQ[ck] = true end
return true
end
FQ[ck], FO[ck] = true, nil
warn("[Rez Hub] Missing or damaged media pack: " .. ck)
return false
end
function dc.preload(Wa, Wb, ayB)
assert(type(Wa) == "function")
local qZ, wv, FX = 0, 0, {}
for ayC, ayD in pairs(jV) do
qZ += #ayD.files
table.insert(FX,ayC)
end
table.sort(FX)
for _,mL in ipairs(FX) do
if ayB() then return false,mL end
Wb(wv,qZ,mL)
if not dc.fetch(mL,Wa) then return false,mL end
wv += #jV[mL].files
Wb(wv,qZ,mL)
task.wait()
end
return wv == qZ and qZ > 0
end

function dc.asset(hV, FY)
if FY then wq[hV] = nil end
if wq[hV] then return wq[hV] end
local Wc = (FY and getsynasset) or getcustomasset or getsynasset
local ww = hV
if FY and hV:sub(-5) == ".webm" and Wc == getcustomasset then

local Wd = hV:match("/videos/(scene%-%d+%.webm)$")
if Wd then
ww = jW .. "videos/retry-" .. FN .. "-" .. Wd
local We = readfile(hV)
writefile(ww, We)
if readfile(ww) ~= We then return nil end
end
end
local wx = Wc(ww)
if type(wx) == "string" and wx ~= "" then wq[hV] = wx end
return wx
end
dc.usePreview = {}
function dc.preview(Wf)
local wy = jV["preview-" .. Wf]
if not wy or not dc.fetch("preview-" .. Wf) then return nil end
local FZ = tonumber(wy.files[1][1]:match("%-(%d+)%-%d+%.jpg$"))
if not FZ or math.ceil(FZ/15) ~= #wy.files then return nil end
local Wg = {}
for ayE, ayF in ipairs(wy.files) do
local Ga = dc.asset(jW .. ayF[1])
if not Ga or Ga == "" then return nil end
Wg[ayE] = Ga
end
return {pages=Wg, frames=FZ, clock=0, last=-1}
end
function dc.path(ayG)
return jW .. ayG
end
function dc.series(ayH, ayI, Wh)
for ayJ = 1, ayI do
if (Wh and Wh()) or not dc.fetch(ayH .. "-" .. ayJ) then return false end
task.wait()
end
return true
end
return dc
end

local aI = aym("https://raw.githubusercontent.com/rezhubz/Library/main/assets/night/v3/", "8996956048dc", {
["profile"]={file="ui/profile.bin",size=1519682,hash="53e99b85aed71c6797c5f1e612acee5ec65afe50ba86173b916f4bf40bdf6e7a",files={
{"profiles/nightfall_bw.png",421156},
{"profiles/nightfall.png",915399},
{"profiles/butterfly.png",47282},
{"profiles/halo.png",135845}
}},
["icons"]={file="ui/icons.bin",size=263081,hash="4e44d1062a2c0dddc694722217448e0e61f12d8f8570299f2b94c59fbc374cf9",files={
{"icons/activity.png",1764},
{"icons/alert-triangle.png",1881},
{"icons/arrow-up-down.png",1338},
{"icons/axe.png",1598},
{"icons/backpack.png",1891},
{"icons/battery-charging.png",1823},
{"icons/bell.png",1830},
{"icons/bone.png",1790},
{"icons/bot.png",1416},
{"icons/box.png",1871},
{"icons/bug.png",2613},
{"icons/camera.png",1891},
{"icons/campfire.png",2254},
{"icons/check-check.png",984},
{"icons/check-circle-2.png",2358},
{"icons/check.png",685},
{"icons/chevron-down.png",644},
{"icons/chevron-right.png",641},
{"icons/circle-check.png",2358},
{"icons/circle-help.png",2641},
{"icons/circle-x.png",2460},
{"icons/clock.png",2416},
{"icons/coins.png",2568},
{"icons/compass.png",2560},
{"icons/copy.png",1342},
{"icons/cpu.png",2306},
{"icons/crosshair.png",2374},
{"icons/crown.png",2078},
{"icons/disc-3.png",2796},
{"icons/disc.png",2472},
{"icons/discord.png",1679},
{"icons/download.png",1167},
{"icons/eye-off.png",2046},
{"icons/eye.png",2078},
{"icons/fast-forward.png",1512},
{"icons/feather.png",1992},
{"icons/file-text.png",1596},
{"icons/film.png",1297},
{"icons/fish.png",2799},
{"icons/flame-kindling.png",2041},
{"icons/flame.png",2046},
{"icons/flashlight.png",1391},
{"icons/folder.png",1122},
{"icons/footprints.png",2570},
{"icons/gamepad-2.png",2245},
{"icons/gauge.png",1852},
{"icons/gem.png",2382},
{"icons/ghost.png",1951},
{"icons/globe.png",2785},
{"icons/hammer.png",1651},
{"icons/heart-handshake.png",2419},
{"icons/heart-pulse.png",2406},
{"icons/heart.png",2021},
{"icons/home.png",1612},
{"icons/house.png",1612},
{"icons/image.png",1699},
{"icons/info.png",2303},
{"icons/key.png",2018},
{"icons/languages.png",1858},
{"icons/layers.png",2315},
{"icons/layout-grid.png",1672},
{"icons/link.png",1906},
{"icons/list.png",971},
{"icons/locate-fixed.png",2330},
{"icons/lock.png",1478},
{"icons/log-in.png",1198},
{"icons/magnet.png",2112},
{"icons/map-pin.png",2380},
{"icons/map.png",1371},
{"icons/maximize-2.png",1145},
{"icons/message-square.png",966},
{"icons/minimize-2.png",1161},
{"icons/minus.png",378},
{"icons/mountain.png",1976},
{"icons/music-2.png",1425},
{"icons/music.png",1743},
{"icons/package.png",2018},
{"icons/paintbrush.png",2123},
{"icons/palette.png",2689},
{"icons/pause.png",706},
{"icons/pickaxe.png",2239},
{"icons/play.png",1722},
{"icons/radar.png",3107},
{"icons/radio.png",2400},
{"icons/refresh-cw.png",2271},
{"icons/repeat.png",1635},
{"icons/roblox.png",1490},
{"icons/rotate-ccw.png",2139},
{"icons/scan-eye.png",2490},
{"icons/scroll-text.png",1666},
{"icons/scroll.png",1352},
{"icons/search.png",1895},
{"icons/send.png",2044},
{"icons/server.png",975},
{"icons/settings.png",2817},
{"icons/shield-alert.png",1952},
{"icons/shield-check.png",2092},
{"icons/shield-off.png",1769},
{"icons/shield.png",1695},
{"icons/shopping-cart.png",1914},
{"icons/shuffle.png",1978},
{"icons/skull.png",2221},
{"icons/sliders-horizontal.png",1469},
{"icons/snowflake.png",2444},
{"icons/sparkles.png",2731},
{"icons/sprout.png",1957},
{"icons/square.png",851},
{"icons/star.png",2134},
{"icons/status_active.png",3534},
{"icons/status_failed.png",3089},
{"icons/status_idle.png",2419},
{"icons/sun.png",2146},
{"icons/sword.png",1164},
{"icons/swords.png",1612},
{"icons/target.png",3130},
{"icons/tent.png",1626},
{"icons/trash-2.png",1504},
{"icons/trash.png",1504},
{"icons/tree-pine.png",1722},
{"icons/trees.png",2111},
{"icons/triangle-alert.png",1881},
{"icons/trophy.png",2119},
{"icons/type.png",879},
{"icons/upload.png",1171},
{"icons/user-round.png",1940},
{"icons/user.png",1708},
{"icons/users.png",2116},
{"icons/utensils.png",1522},
{"icons/verified.png",2713},
{"icons/volume-2.png",1948},
{"icons/volume-x.png",1703},
{"icons/warehouse.png",1646},
{"icons/waves.png",2321},
{"icons/waypoints.png",1889},
{"icons/wifi.png",1902},
{"icons/wrench.png",1882},
{"icons/x-circle.png",2460},
{"icons/x.png",842},
{"icons/zap.png",1573}
}},
["covers"]={file="ui/music-covers.bin",size=1346567,hash="5d8deb758fbb9b81b2aec6988bf9b3ce95e989316b1e9b8f6cba0cc9324c1a94",files={
{"music/covers/5cdd5f89.jpg",19404},
{"music/covers/13c1551e.jpg",19651},
{"music/covers/b5833503.jpg",16124},
{"music/covers/3ebbe419.jpg",15600},
{"music/covers/e0cab335.jpg",27700},
{"music/covers/94c86eb9.jpg",27700},
{"music/covers/4fd89470.jpg",16429},
{"music/covers/88e4ae41.jpg",13235},
{"music/covers/ae520ec9.jpg",23968},
{"music/covers/5ce528fa.jpg",20528},
{"music/covers/33f8e1fd.jpg",20528},
{"music/covers/f9ee9a2f.jpg",26009},
{"music/covers/f4784afd.jpg",17869},
{"music/covers/b4355ae1.jpg",26175},
{"music/covers/942deedb.jpg",24149},
{"music/covers/7593a1ce.jpg",12276},
{"music/covers/c11cd4ac.jpg",1175},
{"music/covers/66e166c8.jpg",23371},
{"music/covers/551e9e05.jpg",25691},
{"music/covers/53f7cec8.jpg",16665},
{"music/covers/aec17cba.jpg",18051},
{"music/covers/ae919775.jpg",11479},
{"music/covers/9124c3c3.jpg",41042},
{"music/covers/bc0de0d2.jpg",24949},
{"music/covers/64161a6b.jpg",14636},
{"music/covers/4ae22a77.jpg",23330},
{"music/covers/208d47fd.jpg",18619},
{"music/covers/d045c426.jpg",23462},
{"music/covers/4356c86b.jpg",13510},
{"music/covers/e8f8ad37.jpg",21127},
{"music/covers/f9bfd37f.jpg",32576},
{"music/covers/b2b27493.jpg",15570},
{"music/covers/cc7cad19.jpg",14302},
{"music/covers/b27186a7.jpg",23728},
{"music/covers/80f094dd.jpg",12452},
{"music/covers/d1795b90.jpg",21176},
{"music/covers/33a77d08.jpg",20792},
{"music/covers/dd275a4f.jpg",27408},
{"music/covers/f5522377.jpg",17080},
{"music/covers/faf12aaf.jpg",23454},
{"music/covers/91fe8a0e.jpg",25862},
{"music/covers/4611ac88.jpg",18424},
{"music/covers/e0f50088.jpg",19869},
{"music/covers/b24b7c7f.jpg",12651},
{"music/covers/14599ee9.jpg",27853},
{"music/covers/128327e0.jpg",15570},
{"music/covers/abe036c7.jpg",29451},
{"music/covers/679aa086.jpg",26847},
{"music/covers/c84100ba.jpg",18915},
{"music/covers/cac54f6c.jpg",20111},
{"music/covers/2d953a12.jpg",17403},
{"music/covers/67c8343d.jpg",26334},
{"music/covers/5284cdae.jpg",24615},
{"music/covers/afe1f233.jpg",22515},
{"music/covers/0d715564.jpg",16390},
{"music/covers/92fcd0e6.jpg",20475},
{"music/covers/0a21efa4.jpg",10186},
{"music/covers/ce1cc09f.jpg",25701},
{"music/covers/92bd5ffb.jpg",22975},
{"music/covers/d022f107.jpg",23936},
{"music/covers/194e0b3b.jpg",20628},
{"music/covers/976f18c4.jpg",13838},
{"music/covers/b9ded6b6.jpg",18691},
{"music/covers/adb231c4.jpg",20851},
{"music/covers/df3e0d75.jpg",18024},
{"music/covers/aa0a5176.jpg",15462}
}},
["items"]={file="ui/items-99-nights.bin",size=1580591,hash="68da4b9a3a692357575ae92beeba099f8cc4c9c52359dbef778916ee8e223548",files={
{"items/99nights/alien.png",29424},
{"items/99nights/alien_armor.png",10158},
{"items/99nights/alpha_wolf_corpse.png",13607},
{"items/99nights/alpha_wolf_pelt.png",10703},
{"items/99nights/ammo_crate.png",25103},
{"items/99nights/anvil_back.png",8156},
{"items/99nights/anvil_base.png",9564},
{"items/99nights/anvil_front.png",9433},
{"items/99nights/apple.png",6491},
{"items/99nights/arctic_fox_pelt.png",29928},
{"items/99nights/bandage.png",8805},
{"items/99nights/bear_corpse.png",11407},
{"items/99nights/bear_pelt.png",9320},
{"items/99nights/berry.png",17565},
{"items/99nights/biofuel.png",18155},
{"items/99nights/blowpipe.png",29675},
{"items/99nights/bolt.png",4932},
{"items/99nights/broken_fan.png",10085},
{"items/99nights/broken_microwave.png",19894},
{"items/99nights/bunny_foot.png",3597},
{"items/99nights/cake.png",16420},
{"items/99nights/carrot.png",6035},
{"items/99nights/chainsaw.png",7488},
{"items/99nights/chair.png",13472},
{"items/99nights/chili.png",8021},
{"items/99nights/coal.png",18885},
{"items/99nights/cooked_morsel.png",3885},
{"items/99nights/cooked_ribs.png",7964},
{"items/99nights/cooked_steak.png",5681},
{"items/99nights/corn.png",14684},
{"items/99nights/crossbow.png",11828},
{"items/99nights/crossbow_cultist.png",14821},
{"items/99nights/cultist.png",11455},
{"items/99nights/cultist_gem.png",6887},
{"items/99nights/cultist_king_antler.png",11976},
{"items/99nights/defense_blueprint.png",15705},
{"items/99nights/diamond.png",1107},
{"items/99nights/flame_thrower.png",4539},
{"items/99nights/forest_gem.png",6887},
{"items/99nights/fuel_canister.png",14594},
{"items/99nights/giant_sack.png",24665},
{"items/99nights/gold_shard.png",7513},
{"items/99nights/good_axe.png",7551},
{"items/99nights/good_sack.png",18891},
{"items/99nights/hearty_stew.png",13808},
{"items/99nights/hologram_emitter.png",24616},
{"items/99nights/ice_axe.png",7058},
{"items/99nights/ice_sword.png",7944},
{"items/99nights/infernal_crossbow.png",22213},
{"items/99nights/infernal_sack.png",22197},
{"items/99nights/infernal_sword.png",1304},
{"items/99nights/iron_armor.png",8790},
{"items/99nights/item_chest.png",13531},
{"items/99nights/item_chest2.png",14314},
{"items/99nights/item_chest3.png",15925},
{"items/99nights/item_chest4.png",20365},
{"items/99nights/item_chest6.png",19063},
{"items/99nights/katana.png",4913},
{"items/99nights/kunai.png",13814},
{"items/99nights/laser_cannon.png",4096},
{"items/99nights/laser_sword.png",3099},
{"items/99nights/leather_armor.png",6832},
{"items/99nights/log.png",13505},
{"items/99nights/mammoth_tusk.png",6646},
{"items/99nights/meat__sandwich.png",14544},
{"items/99nights/medkit.png",11781},
{"items/99nights/metal_chair.png",6436},
{"items/99nights/meteor_shard.png",7536},
{"items/99nights/morningstar.png",24393},
{"items/99nights/morsel.png",7881},
{"items/99nights/obsidiron_body.png",11129},
{"items/99nights/obsidiron_hammer.png",6371},
{"items/99nights/obsidiron_ingot.png",7795},
{"items/99nights/oil_barrel.png",13178},
{"items/99nights/old_axe.png",5943},
{"items/99nights/old_car_engine.png",23657},
{"items/99nights/old_flashlight.png",9255},
{"items/99nights/old_radio.png",19852},
{"items/99nights/old_sack.png",24376},
{"items/99nights/poison_spear.png",4458},
{"items/99nights/polar_bear_pelt.png",20898},
{"items/99nights/pumpkin.png",19868},
{"items/99nights/rabbit_foot.png",3597},
{"items/99nights/raw_morsel.png",7881},
{"items/99nights/raw_obsidiron_ore.png",10166},
{"items/99nights/ray_gun.png",12320},
{"items/99nights/raygun.png",12320},
{"items/99nights/revolver.png",12306},
{"items/99nights/revolver_ammo.png",14035},
{"items/99nights/ribs.png",10542},
{"items/99nights/rifle.png",3510},
{"items/99nights/rifle_ammo.png",13064},
{"items/99nights/riot_shield.png",20100},
{"items/99nights/sacrifice_totem.png",15805},
{"items/99nights/sapling.png",4433},
{"items/99nights/scalding_obsidiron_ingot.png",3157},
{"items/99nights/scorpion_shell.png",12959},
{"items/99nights/scythe.png",1913},
{"items/99nights/seed_box.png",17708},
{"items/99nights/sheet_metal.png",22694},
{"items/99nights/shotgun.png",27661},
{"items/99nights/shotgun_ammo.png",15656},
{"items/99nights/spear.png",4458},
{"items/99nights/steak.png",17693},
{"items/99nights/stew.png",13530},
{"items/99nights/strong_axe.png",6854},
{"items/99nights/strong_flashlight.png",12447},
{"items/99nights/stronghold_diamond_chest.png",21071},
{"items/99nights/tactical_shotgun.png",27661},
{"items/99nights/thorn_body.png",13123},
{"items/99nights/tyre.png",20823},
{"items/99nights/ufo_component.png",20102},
{"items/99nights/ufo_junk.png",18345},
{"items/99nights/volcanic_chest1.png",20297},
{"items/99nights/volcanic_chest2.png",21028},
{"items/99nights/washing_machine.png",29777},
{"items/99nights/washingmachine.png",29777},
{"items/99nights/wildfire.png",9914},
{"items/99nights/wolf_corpse.png",10821},
{"items/99nights/wolf_pelt.png",10703}
}},
["atlas"]={file="character/portrait.bin",size=645874,hash="9d53530632e81d340dd9f816298a448e7f71d6247d240e768a84d81d59d7eff0",files={
{"key_character/CharacterAtlas.png",645874}
}},
["frames60-1"]={file="character/key-01.bin",size=4846773,hash="cb67564fccbac3b04770a5d2ade5ad197964a4e2675646fd82377127c504ea11",files={
{"key_character/frames60/01.png",871381},
{"key_character/frames60/02.png",832696},
{"key_character/frames60/03.png",715607},
{"key_character/frames60/04.png",825040},
{"key_character/frames60/05.png",864200},
{"key_character/frames60/06.png",737849}
}},
["frames60-2"]={file="character/key-02.bin",size=4502567,hash="6bc5c949f7f388b23f26338961078f68799769cf5a00d20842b8b059b088ca9e",files={
{"key_character/frames60/07.png",622026},
{"key_character/frames60/08.png",766618},
{"key_character/frames60/09.png",833129},
{"key_character/frames60/10.png",801309},
{"key_character/frames60/11.png",651636},
{"key_character/frames60/12.png",827849}
}},
["frames60-3"]={file="character/key-03.bin",size=4665269,hash="1e99e9728439628a9481f5ab7a6746e124fed56c40fb4074248439024f396463",files={
{"key_character/frames60/13.png",879942},
{"key_character/frames60/14.png",726672},
{"key_character/frames60/15.png",691430},
{"key_character/frames60/16.png",749315},
{"key_character/frames60/17.png",798774},
{"key_character/frames60/18.png",819136}
}},
["frames60-4"]={file="character/key-04.bin",size=4573338,hash="b0a7d51ecfbcf5aaf04bcc820f15aac4b7cc365291aa5ded9f76d31c6084c5e7",files={
{"key_character/frames60/19.png",732720},
{"key_character/frames60/20.png",754699},
{"key_character/frames60/21.png",864510},
{"key_character/frames60/22.png",797812},
{"key_character/frames60/23.png",638952},
{"key_character/frames60/24.png",784645}
}},
["midnight60-1"]={file="character/menu-01.bin",size=6615338,hash="a2c232a03a178bf2609483948fadb7d37fcf13b2f9294a6204d2634e238e16af",files={
{"key_character/midnight60/01.png",1184868},
{"key_character/midnight60/02.png",1132155},
{"key_character/midnight60/03.png",987786},
{"key_character/midnight60/04.png",1127824},
{"key_character/midnight60/05.png",1167133},
{"key_character/midnight60/06.png",1015572}
}},
["midnight60-2"]={file="character/menu-02.bin",size=6144205,hash="b8001f656562ce7379b314ca4bab2a85df97b6cdb3a1df14b52361ef678394d4",files={
{"key_character/midnight60/07.png",863757},
{"key_character/midnight60/08.png",1041811},
{"key_character/midnight60/09.png",1137716},
{"key_character/midnight60/10.png",1093919},
{"key_character/midnight60/11.png",888418},
{"key_character/midnight60/12.png",1118584}
}},
["midnight60-3"]={file="character/menu-03.bin",size=6400258,hash="73538df4c93346d718338cc666a243490ae6363bbdc6c42270b946898cfb1241",files={
{"key_character/midnight60/13.png",1189016},
{"key_character/midnight60/14.png",1005798},
{"key_character/midnight60/15.png",965519},
{"key_character/midnight60/16.png",1034568},
{"key_character/midnight60/17.png",1093123},
{"key_character/midnight60/18.png",1112234}
}},
["midnight60-4"]={file="character/menu-04.bin",size=6285676,hash="9242aac549bd8bbf497c993942d24eac0c440056bc6352c30998622a39971609",files={
{"key_character/midnight60/19.png",1018331},
{"key_character/midnight60/20.png",1042835},
{"key_character/midnight60/21.png",1170421},
{"key_character/midnight60/22.png",1084937},
{"key_character/midnight60/23.png",888210},
{"key_character/midnight60/24.png",1080942}
}},
["video-1"]={file="banners/scene-01.webm",size=1543320,hash="0a4dcbcdc30e0a50e7ad1e776306001a1c609c28020648c9e140193071d40863",files={
{"videos/scene-1.webm",1543320}
}},
["preview-1"]={file="banners/preview-01.bin",size=1145621,hash="579ab62f1a5055c30947fb12c3cd5258f8770768de875104e9ad2df4b5835bdd",files={
{"videos/scene-1-144-01.jpg",117356},
{"videos/scene-1-144-02.jpg",117145},
{"videos/scene-1-144-03.jpg",117797},
{"videos/scene-1-144-04.jpg",117998},
{"videos/scene-1-144-05.jpg",119263},
{"videos/scene-1-144-06.jpg",119855},
{"videos/scene-1-144-07.jpg",118020},
{"videos/scene-1-144-08.jpg",119419},
{"videos/scene-1-144-09.jpg",120089},
{"videos/scene-1-144-10.jpg",78679}
}},
["video-2"]={file="banners/scene-02.webm",size=1048209,hash="623a4e539220215e51bb03240da7b1ca9c9e42c1396021e141f463b4051d341e",files={
{"videos/scene-2.webm",1048209}
}},
["preview-2"]={file="banners/preview-02.bin",size=876405,hash="15c12771b042d9d30ba576e50dc97b63fe271ba8cab02aa27e2436c05f5ba982",files={
{"videos/scene-2-96-01.jpg",139780},
{"videos/scene-2-96-02.jpg",131252},
{"videos/scene-2-96-03.jpg",136694},
{"videos/scene-2-96-04.jpg",140293},
{"videos/scene-2-96-05.jpg",131330},
{"videos/scene-2-96-06.jpg",135399},
{"videos/scene-2-96-07.jpg",61657}
}},
["video-3"]={file="banners/scene-03.webm",size=678412,hash="4f3bdf27f272ab3c8b2bc1fef4757a5f7afb91315271c174e29b6bf674726359",files={
{"videos/scene-3.webm",678412}
}},
["preview-3"]={file="banners/preview-03.bin",size=594841,hash="72e965dcf19f28071e02dfdbab68e73a3a1570b6b97600f0fdcf9cf90680e98d",files={
{"videos/scene-3-59-01.jpg",158610},
{"videos/scene-3-59-02.jpg",135801},
{"videos/scene-3-59-03.jpg",152491},
{"videos/scene-3-59-04.jpg",147939}
}},
["video-4"]={file="banners/scene-04.webm",size=1018909,hash="589062deffd9f65f52a772de6d823980933e2953500d714495af507d7d6a1945",files={
{"videos/scene-4.webm",1018909}
}},
["preview-4"]={file="banners/preview-04.bin",size=516819,hash="5617cf2f1b08b1e8e00f64ee9d85b27228ded6983e490569bbb3d3256e7cb09b",files={
{"videos/scene-4-96-01.jpg",80281},
{"videos/scene-4-96-02.jpg",80592},
{"videos/scene-4-96-03.jpg",79729},
{"videos/scene-4-96-04.jpg",80690},
{"videos/scene-4-96-05.jpg",81333},
{"videos/scene-4-96-06.jpg",79421},
{"videos/scene-4-96-07.jpg",34773}
}},
["posters"]={file="banners/posters.bin",size=129866,hash="b95a0ad4ec83a0f8e5dbf9a46646b8be60d74888c40c008c651e21d7816f5095",files={
{"videos/scene-1.jpg",31956},
{"videos/scene-2.jpg",40243},
{"videos/scene-3.jpg",37564},
{"videos/scene-4.jpg",20103}
}}
})
aI.fetch("icons")
local function ayK()













local ra = debug
if type(ra) ~= "table" or type(ra.traceback) ~= "function" then
local ayL, Wi = pcall(function()
return type(getrenv) == "function" and getrenv()
end)
ra = ayL and type(Wi) == "table" and Wi.debug
end
local Wj = type(ra) == "table" and ra.traceback
local function ai(Gb, ayM)
if type(Wj) == "function" then
return Wj(Gb, (ayM or 1) + 1)
end
return Gb == nil and "" or tostring(Gb)
end


local g
local ayN, ayO, ayP, Wk, Gc, Gd, Ge, cA, cl, Gf, Gg, ayQ, ayR, Wl, Gh, ayS, Gi, ayT, ayU, Wm, Wn = {




function()
local biy, ayV, dL = g(1)
return (function(...)
local function jY(rb)
local Gj = typeof(rb)
if Gj == 'function' and (clonefunc or clonefunction) then
return (clonefunc or clonefunction)(rb), true
elseif Gj == 'Instance' and (cloneref or clonereference) then
return (cloneref or clonereference)(rb), true
elseif Gj == 'table' then
local function wz(hW, ayW)
local mM, Gk, hX = ayW or {}, (typeof(hW))
if Gk == 'table' then
if mM[hW] then
hX = mM[hW]
else
hX = {}
mM[hW] = hX
for ayX, ayY in next, hW, nil do
hX[wz(ayX, mM)] = wz(ayY, mM)
end
(setrawmetatable or setmetatable)(hX, wz((getrawmetatable or getmetatable)(hW), mM))
end
elseif Gk == 'Instance' or Gk == 'function' then
hX = jY(hW)
else
hX = hW
end
return hX
end
return wz(rb), true
else
return rb, false
end
end
local biz, ayZ, aza, Wo, wA, hY = jY(game:GetService'MarketplaceService'), jY(game:GetService'TweenService'), jY(game:GetService'Workspace').CurrentCamera, jY(game:GetService'UserInputService'), jY(game:GetService'GuiService'), ayV
local rc, e, azb, Wp, Gl, Wq, eA, wB = hY.Components, dL(hY.Modules.Creator), dL(hY.Elements), dL(hY.Modules.Acrylic), dL(hY.Modules.Icons), dL(hY.Themes), dL(hY.Modules.Layout), dL(hY.Packages.Signal)
local Wr, Gm, dM = dL(rc.Notification), shared or _G or (getgenv and getgenv()) or getfenv(1), e.New
local mN = dM('ScreenGui', {Name = 'Fluent Renewed Base GUI'})
mN.Parent = (function()
local jZ, eB = pcall(function()
return (gethui or get_hidden_ui)()
end)
if jZ and eB then
return eB
end
jZ, eB = pcall(function()
local Ws = game:GetService'CoreGui'
Ws:GetFullName()
return Ws
end)
if jZ and eB then
return eB
end
jZ, eB = pcall(function()
return (game:IsLoaded() or game.Loaded:Wait() or true) and game:GetService'Players'.LocalPlayer:WaitForChild('PlayerGui', 10)
end)
if jZ and eB then
return eB
end
jZ, eB = pcall(function()
local Wt = game:GetService'StarterGui'
Wt:GetFullName()
return Wt
end)
if jZ and eB then
return eB
end
return error([[Seriously bad engine. Can't find a place to store the GUI. Robust code can't help this much incompetence.]], 0)
end)()
Gm.FluentRenewed = Gm.FluentRenewed or {}
Wr:Init(mN)
local h = {
Version = '1.0.5',
OpenFrames = {},
Options = {},
Themes = Wq.Names,
OnUnload = wB.new(),
PostUnload = wB.new(),
ThemeChanged = wB.new(),
LanguageChanged = e.Locale.Changed,
CreatedWindow = nil,
WindowFrame = nil,
UIContainer = mN.Parent,
Utilities = {Themes = Wq, Shared = Gm, Creator = e, Icons = Gl, Layout = eA},
IsMobile = eA.IsMobile,
Connections = e.Signals,
Unloaded = false,
Loaded = true,
Theme = 'Dark',
VerifiedTick = true,
IntroPlaying = false,
IntroFinished = wB.new(),
DialogOpen = false,
UseAcrylic = false,
Acrylic = false,
Transparency = true,
MinimizeKey = Enum.KeyCode.LeftControl,
GUI = mN
}

function h:SafeCallback(Gn, ...)
if typeof(Gn) ~= 'function' then
error(ai(`Library:SafeCallback expects type 'function' at Argument #1, got '{typeof(Gn)}'`, 2), 2)
end
task.spawn(function(...)
local azc, wC = pcall(Gn, ...)
if not azc then
local biA, Wu = wC:find':%d+: '
task.defer(error, ai(wC, 2))
h:Notify {
Title = e.Translate('InterfaceTitle'),
Content = e.Translate('CallbackError'),
SubContent = (typeof(Wu) == 'number' and {(wC:sub(Wu + 1))} or {wC})[1],
Duration = 5
}
end
end, ...)
end

function h.Utilities:Resize(azd, aze)
local azf, azg, Wv = azd / 1920, aze / 1080, aza.ViewportSize
return Wv.X * azf, Wv.Y * azg
end

function h.Utilities:Truncate(Ww, Wx, azh)
local wD = 10 ^ (typeof(Wx) == 'number' and math.max(Wx, 0) or 0)
if azh then
return math.round(Ww * wD) // 1 / wD
else
return Ww * wD // 1 / wD
end
end

function h.Utilities:Round(azi, azj)
return h.Utilities:Truncate(azi, azj, true)
end

function h.Utilities:GetIcon(mO)
if typeof(mO) ~= 'string' or mO == '' or mO == 'SetIcon' then
return nil
end
local Wy, azk = e.GetCustomIconAsset(mO)
if Wy then
return {Image = Wy, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = azk}
end
local wE = Gl[mO] or Gl[mO:lower()]
if typeof(wE) == 'table' and wE.Custom then
local azl, azm = e.GetCustomIconAsset(wE.Custom)
return {Image = azl or '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = azm}
end
return wE
end

function h.Utilities:Prettify(ka)
if typeof(ka) == 'EnumItem' then
return ({ka.Name:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(ka) == 'string' then
return ({ka:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(ka) == 'number' then
return h.Utilities:Round(ka, 2)
else
return tostring(ka)
end
end

function h.Utilities:Clone(azn)
return jY(azn)
end

function h.Utilities:IsMobile()
return eA.CheckIsMobile()
end

function h.Utilities:GetOS()
local rd = 'Unknown'
if wA:IsTenFootInterface() then
local Wz = Wo:GetStringForKeyCode(Enum.KeyCode.ButtonL2)
rd = Wz == 'ButtonLT' and 'Xbox' or (Wz == 'ButtonL2' and 'PlayStation' or 'Console')
elseif wA.IsWindows then
rd = 'Windows'
elseif version():find'^0.' == 1 then
rd = 'macOS'
elseif version():find'^2.' == 1 then
rd = Wo.VREnabled and 'MetaHorizon' or 'Mobile'
end
return rd
end
local bc = {}
bc.__index = bc
bc.__namecall = function(_, azo, ...)
return bc[azo](...)
end
for _, eC in next, azb do
bc[`Create{eC.__type}`] = function(Go, azp, azq)
eC.Container = Go.Container
eC.Type = Go.Type
eC.ScrollFrame = Go.ScrollFrame
eC.Library = h
return eC:New(azp, azq)
end
bc[`Add{eC.__type}`] = bc[`Create{eC.__type}`]
bc[eC.__type] = bc[`Create{eC.__type}`]
if eC.__type == 'Banner' then
bc.CreateImageCard = bc.CreateBanner
bc.AddImageCard = bc.CreateBanner
bc.ImageCard = bc.CreateBanner
bc.CreateBannerV4 = function(azr, azs)
return h:BuildBannerV4(azr, azs)
end
bc.AddBannerV4 = bc.CreateBannerV4
bc.BannerV4 = bc.CreateBannerV4
end
end
h.Elements = bc
do






local azt = game:GetService("Players")
local dN = game:GetService("RunService")
local WA = game:GetService("GuiService")
local WB = game:GetService("TextService")

local gm, dO, fo, gn = Color3.fromRGB, Vector2.new, UDim2.fromOffset, UDim2.fromScale
local hZ, mP, bw, ia, wF, WC = math.clamp, math.min, math.max, math.floor, math.round, math.abs
local kb, dd, kc, azu, Gp, azv = math.sin, math.cos, math.exp, math.deg, math.rad, math.atan2
local Gq, eD = gm(0,0,0), gm(255,255,255)
local wG, mQ, azw = gm(178,190,206), gm(234,241,250), gm(150,160,174)
local azx, re, mR, WD = gm(52,57,66), gm(150,205,255), gm(255,208,137), gm(255,149,57)
local Gr = Enum.Font.GothamBlack


local azy, azz, azA, azB = 3.6, .5, 1, 2.25
local ib, ic, Gs = .64, .068, .048
local azC, Gt = 1, .5

local fp, WE = nil, 0

local function mS(wH,azD,azE,azF) return if type(wH)=="number" and wH==wH then hZ(wH,azE,azF) else azD end
local function fq(azG) return hZ(azG,0,1) end
local function aT(rf) rf=fq(rf); return rf*rf*(3-2*rf) end
local function go(azH) return 1-(1-fq(azH))^4 end
local function WF(rg) rg=fq(rg); return if rg<.5 then 4*rg^3 else 1-(2-2*rg)^3/2 end
local function kd(azI) return (kb(azI*129.47+43.2)*43758.5453)%1 end

local function cB(azJ,azK,azL)
local Gu=Instance.new(azJ)
for azM,azN in azL do Gu[azM]=azN end
Gu.Parent=azK
return Gu
end
local function bx(azO,azP,azQ,WG)
return cB("Frame",azO,{
Name=azP, BorderSizePixel=0, BackgroundColor3=WG or Gq,
BackgroundTransparency=if WG then 0 else 1, ZIndex=azQ,
AnchorPoint=dO(.5,.5), Position=gn(.5,.5),
})
end
local WH=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.5,0), NumberSequenceKeypoint.new(1,1),
})
local WI=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.32,.88),
NumberSequenceKeypoint.new(.5,.12), NumberSequenceKeypoint.new(.68,.88),
NumberSequenceKeypoint.new(1,1),
})
local WJ=NumberSequence.new(1,0)
local azR=NumberSequence.new(.92,0)
local azS=ColorSequence.new({
ColorSequenceKeypoint.new(0,wG), ColorSequenceKeypoint.new(.32,wG),
ColorSequenceKeypoint.new(.5,eD), ColorSequenceKeypoint.new(.68,wG), ColorSequenceKeypoint.new(1,wG),
})
local function eE(azT,azU,azV,azW,WK)
local Gv=bx(azT,azU,azV,azW)
if WK then Gv.Rotation=WK end
cB("UIGradient",Gv,{Transparency=WH})
return Gv
end
local function Gw(azX,azY,azZ,aAa,aAb)
return cB("TextLabel",azX,{
Name=azY, Text="", Font=azZ, TextColor3=aAa, TextXAlignment=aAb,
BackgroundTransparency=1, BorderSizePixel=0, TextTruncate=Enum.TextTruncate.AtEnd, ZIndex=2,
})
end

local function bW(mT,aAc,aAd,aAe,aAf,WL)
if not mT then return end
mT.Visible=WL>.004
if mT.Visible then
mT.BackgroundTransparency=1-fq(WL)
mT.Position=UDim2.new(.5,aAc,.5,aAd)
mT.Size=fo(bw(1,aAe),bw(1,aAf))
end
end
local function Gx(Gy,aAg)
local WM=0
for aAh,WN in Gy.glyphs do
WM+=(if WN.label then WN.w else Gy.px*.5)+(if aAh>1 then Gy.px*aAg else 0)
end
return WM
end


local function WO(bX)
local rh=bX.camRef
if not rh then return end
pcall(function()
if bX.camAppliedCF and bX.camWrittenCF then
local wI=rh.CFrame
if (wI.Position-bX.camWrittenCF.Position).Magnitude<1e-3
and wI.LookVector:Dot(bX.camWrittenCF.LookVector)>.9999
and wI.RightVector:Dot(bX.camWrittenCF.RightVector)>.9999 then
rh.CFrame=wI*bX.camAppliedCF:Inverse()
end
end
if bX.camAppliedFov~=0 and bX.camWrittenFov and WC(rh.FieldOfView-bX.camWrittenFov)<1e-3 then
rh.FieldOfView-=bX.camAppliedFov
end
end)
bX.camAppliedCF=nil
bX.camWrittenCF=nil
bX.camAppliedFov=0
bX.camWrittenFov=nil
bX.camRef=nil
end
local function aAi(aJ)
if aJ.reduced or not aJ.cameraShake or aJ.shake<=0 or aJ.camBound then return end
local aAj,WP=pcall(function() return game:GetService("Workspace") end)
if not aAj or not WP or not dN.BindToRenderStep or type(CFrame)=="nil" then return end
local Gz,GA="RezHorizon_Pre_"..aJ.id,"RezHorizon_Post_"..aJ.id
local aAk=pcall(function()
local aAl=if Enum.RenderPriority and Enum.RenderPriority.First then Enum.RenderPriority.First.Value else 0
local aAm=if Enum.RenderPriority and Enum.RenderPriority.Camera then Enum.RenderPriority.Camera.Value else 200
dN:BindToRenderStep(Gz,aAl,function()
WO(aJ)
end)
dN:BindToRenderStep(GA,aAm+50,function()
if aJ.done or aJ.reduced or not aJ.camGoalCF then return end
local ke=WP.CurrentCamera
if not ke then return end
ke.CFrame=ke.CFrame*aJ.camGoalCF
aJ.camAppliedCF=aJ.camGoalCF
aJ.camWrittenCF=ke.CFrame
if aJ.camGoalFov~=0 then
ke.FieldOfView+=aJ.camGoalFov
aJ.camAppliedFov=aJ.camGoalFov
aJ.camWrittenFov=ke.FieldOfView
end
aJ.camRef=ke
end)
end)
if aAk then
aJ.camBound=true
aJ.camPre=Gz
aJ.camPost=GA
else
pcall(dN.UnbindFromRenderStep,dN,Gz)
pcall(dN.UnbindFromRenderStep,dN,GA)
end
end
local function WQ(kf)
WO(kf)
if kf.camBound then
kf.camBound=false
pcall(dN.UnbindFromRenderStep,dN,kf.camPre)
pcall(dN.UnbindFromRenderStep,dN,kf.camPost)
end
kf.camGoalCF=nil
kf.camGoalFov=0
end

local function aAn(ao)
local bY=bx(ao.stage,"SlashLayer",7)
bY.Size=gn(1,1)
bY.Visible=false
ao.slashLayer=bY
if ao.reduced then return end
ao.slashHeat=bx(bY,"SlashHeat",1,WD)
cB("UIGradient",ao.slashHeat,{Rotation=90,Transparency=WI})
ao.slashPlasma=bx(bY,"SlashPlasma",2,re)
cB("UIGradient",ao.slashPlasma,{Rotation=90,Transparency=WI})
ao.slashMolten=bx(bY,"SlashMolten",3,mR)
cB("UIGradient",ao.slashMolten,{Transparency=WJ})
ao.slashCore=bx(bY,"SlashCore",4,eD)
ao.shockTop=eE(bY,"ShockTop",5,re)
ao.shockBottom=eE(bY,"ShockBottom",5,re)
ao.tipPoint=eE(bY,"TipPoint",6,eD,-54)
ao.tipGlare=eE(bY,"TipGlare",6,eD,17)
ao.impactA=eE(bY,"ImpactCrossA",7,mR,-62)
ao.impactB=eE(bY,"ImpactCrossB",7,eD,22)
ao.impactH=eE(bY,"ImpactStar",7,eD,0)
ao.impactFlash=bx(bY,"ImpactFlash",9,eD)
ao.impactFlash.Size=UDim2.new(1.4,96,1.4,96)
ao.impactFlash.Visible=false
if ao.lite then return end
ao.detail=bx(bY,"Filings",8)
ao.detail.Size=gn(1,1)
ao.echoes={}
for ri=1,6 do
local WR=eE(ao.detail,"Wake"..ri,1,if ri%2==0 then re else mR)
WR.Rotation=(if ri%2==0 then 1 else -1)*(.35+ri*.34)
ao.echoes[ri]=WR
end
ao.sparks={}
for bL=1,36 do
local WS=kd(bL)
local aAo=if bL%2==0 then 1 else -1
local wJ=bL<=16
local GB=if wJ then .5+(WS-.5)*.14 else .06+WS*.88
local aAp=if bL%5==0 then eD elseif bL%4==0 then mQ elseif bL%3==0 then WD else mR
local GC=bx(ao.detail,"Spark"..bL,3,aAp)
if bL%3==0 then cB("UIGradient",GC,{Transparency=azR}) end
GC.Visible=false
local WT=GB*ic*2+(if GB>.5 then Gs else 0)
if wJ then WT=ic+kd(bL+19)*.025 end
ao.sparks[bL]={
ray=GC, origin=GB, born=WT,
life=.30+kd(bL+87)*.52,
dx=(if wJ then (kd(bL+188)-.22)*.95 else (kd(bL+188)-.15)*.72),
dy=aAo*(.04+kd(bL+157)^2*(if wJ then .46 else .30)),
len=.014+kd(bL+81)^2*.11+(if bL%4==0 then .085 else 0),
weight=if bL%5==0 then .0055 else .0028,
}
end
end

local function WU(af)
local WV=af.viewport.AbsoluteSize
local mU,mV=bw(WV.X,1),bw(WV.Y,1)

local WW=0
for aAq,aAr in af.glyphs do WW+=(aAr.w100 or 50)+(if aAq>1 then 15 else 0) end
local rj=ia(hZ(mP(mU*.088,mV*.17,mU*.84*100/bw(WW,1)),16,112))
af.w,af.h,af.px=mU,mV,rj
for _,mW in af.glyphs do
if mW.label then
mW.w=WB:GetTextSize(mW.char,rj,Gr,dO(1e4,1e4)).X
mW.label.TextSize=rj
mW.label.Size=fo(mW.w,ia(rj*1.3))
end
end
af.wordW=Gx(af,.15)
af.clipMax=ia(rj*1.6)

local WX=mV<300 or mU<420
local GD=if WX then 13 else hZ(ia(mV*.02),14,16)
local wK=GD+6
local wL=ia(hZ(mP(mU-32,bw(af.wordW*.8,220)),60,460))
local WY=ia(hZ(mV*.045,14,40))
local WZ=wK+10
af.lift=ia((WY+WZ)*.5)
af.cy=-af.lift
af.hudY=af.cy+af.clipMax*.5+WY
af.barW=wL
af.line=if WX then 1 else 2
af.hud.Size=fo(wL,WZ)
af.status.TextSize=GD
af.status.Size=fo(wL-60,wK)
af.status.Position=fo(0,0)
af.pct.TextSize=GD
af.pct.Size=fo(56,wK)
af.pct.Position=fo(wL-56,0)
af.track.Position=UDim2.new(.5,0,0,wK+8)


af.span=math.ceil(mU*1.36+96)
af.travel=mV*.5+af.lift+56
af.top.Size=UDim2.new(1.36,96,.78,af.cy+120)
af.bottom.Size=UDim2.new(1.36,96,.78,-af.cy+120)
end

local function GE(kg)
if kg.shaking then
kg.stage.Position=gn(.5,.5)
kg.stage.Rotation=0
kg.stageScale.Scale=1
kg.shaking=false
end
kg.camGoalCF=nil
kg.camGoalFov=0
end

local function aAs(bn,mX)
if bn.reduced or bn.shake<=0 or mX<.48 then GE(bn); return end
local kh=bn.shake*(if bn.lite then .55 else 1)
local cC=mX-(ib+ic)
if cC<0 then

local wM=aT((mX-.48)/(ib+ic-.48))
local Xa=wM*wM*2.4*kh
bn.stage.Position=UDim2.new(.5,wF(Xa*kb(148*mX)),.5,wF(Xa*dd(173*mX)))
bn.stage.Rotation=.28*wM*kh*kb(110*mX)
bn.stageScale.Scale=1+.012*wM*kh
bn.camGoalCF=nil
bn.camGoalFov=0
bn.shaking=true
return
end
if cC>.96 then GE(bn); return end

local cD=cC-.115
local id=kh*kc(-6.8*cC)
local ie=if cD<0 then 0 else kh*.68*kc(-7.8*cD)
local Xb=mP(bn.w*.026,28)
local aAt=Xb*(id*dd(68*cC)-ie*dd(88*cD))
local aAu=Xb*(id*.82*kb(89*cC-.7)+ie*.78*dd(64*cD))
local aAv=2.8*(id*dd(44*cC)-ie*.85*dd(54*cD))
local aAw=1+kh*(.048*kc(-11*cC)+(if cD<0 then 0 else .024*kc(-12*cD)))
bn.stage.Position=UDim2.new(.5,wF(aAt),.5,wF(aAu))
bn.stage.Rotation=aAv
bn.stageScale.Scale=aAw
bn.shaking=true
if bn.camBound then
local aAx=Gp(2.6*(id*dd(38*cC)-ie*.9*dd(48*cD)))
local aAy=Gp(1.4*(id*kb(54*cC-.5)+ie*.8*dd(42*cD)))
local aAz=Gp(1.1*(id*dd(62*cC+.4)-ie*.7*kb(51*cD)))
local aAA=.24*(id*dd(68*cC)-ie*dd(88*cD))
local aAB=.18*(id*kb(89*cC)+ie*dd(64*cD))
bn.camGoalCF=CFrame.new(aAA,aAB,0)*CFrame.Angles(aAy,aAz,aAx)
bn.camGoalFov=kh*(5.2*kc(-9.5*cC)+(if cD<0 then 0 else 2.6*kc(-10.5*cD)))
end
end

local function aAC(aq,aAD)
local gp=aAD-ib
local Xc=not aq.reduced and gp>=0 and gp<1.12
aq.slashLayer.Visible=Xc
if not Xc then return end
local de,GF,fr=aq.cy,aq.px,aq.span
local df=gp-ic

local Xd=fq((gp-hZ(df,0,Gs))/(2*ic))
local mY=fr*Xd
local GG=mY-fr*.5
local GH=(mY-fr)*.5
local fs=bw(2,GF*.065)
local mZ=if df<0 then 0 else (1-fq(df/.36))^3
local Xe=1-aT((gp-.20)/.36)
local Xf=mP(mY,fr*.74)
local wN=1-aT((gp-.18)/.24)
local wO=bw(aq.wordW,aq.w*.42)

bW(aq.slashHeat,GH,de,mY,GF*(.58+1.65*mZ),Xe*.92)
bW(aq.slashPlasma,GH,de,mY,fs*(4.2+8.8*mZ),wN*.95)
bW(aq.slashMolten,GG-Xf*.5,de,Xf,fs*(2.6+4.2*mZ),wN)
bW(aq.slashCore,GH,de,mY,fs*(1.1*Xe+3.1*mZ),1-aT((gp-.24)/.36))
bW(aq.tipPoint,GG,de,wO*(.28+.48*mZ),fs*.62,wN)
bW(aq.tipGlare,GG,de,wO*(.54+.22*mZ),fs*.36,wN)


local ig=if df<0 then 0 else (1-fq(df/.28))^2.5
bW(aq.impactA,0,de,wO*(.85+.55*(1-ig)),fs*(.55+.75*ig),ig)
bW(aq.impactB,0,de,wO*(.62+.42*(1-ig)),fs*(.40+.55*ig),ig*.92)
bW(aq.impactH,0,de,fr*(.55+.45*go(df/.12)),fs*(1.6+2.8*ig),ig*.95)
local Xg=if df>=0 and df<.095 then .28*(1-fq(df/.095))^2 else 0
aq.impactFlash.Visible=Xg>.004
if aq.impactFlash.Visible then aq.impactFlash.BackgroundTransparency=1-Xg end


local GI=if df<0 then 0 else go(df/.44)
local Xh=if df<0 then 0 else (1-aT(df/.44))*.88
local Xi=GF*.22+aq.travel*.92*GI
bW(aq.shockTop,0,de-Xi,fr,bw(1,fs*(.9-.6*GI)),Xh)
bW(aq.shockBottom,0,de+Xi,fr,bw(1,fs*(.9-.6*GI)),Xh)

if aq.lite or not aq.detail then return end
local ki=mP(aq.wordW*1.15,aq.w*.62)
for na,aAE in aq.echoes do
local rk=fq((gp-na*.012)/(.26+na*.034))
local aAF=4*rk*(1-rk)
local aAG=(Xd-.5)*fr-ki*(1-rk)*(.34+.08*na)
local aAH=de+(if na%2==0 then 1 else -1)*ki*.006*na*(.24+1.55*rk)
bW(aAE,aAG,aAH,fr*(.42+na*.06)*(1-rk),bw(1,ki*.0032),aAF*.95)
end
for _,ft in aq.sparks do
local eF=fq((gp-ft.born)/ft.life)
local nb=ft.ray
nb.Visible=eF>0 and eF<1
if nb.Visible then
local Xj=1-(1-eF)^2
local aAI=ft.dx*(1-eF)
local aAJ=ft.dy*(1-eF)+.11*eF
local aAK=(ft.origin-.5)*fr+ki*ft.dx*Xj
local aAL=de+ki*(ft.dy*Xj+.11*eF*eF)
nb.Rotation=azu(azv(aAJ,aAI))
nb.Position=UDim2.new(.5,aAK,.5,aAL)
nb.Size=fo(bw(2,ki*ft.len*(1-eF)^1.8),bw(1,ki*ft.weight*(1-.5*eF)))
nb.BackgroundTransparency=.04+.96*aT((eF-.10)/.90)
end
end
end

local function Xk(F,Xl)
local fu=Xl-F.start
local aD=if F.finaleAt then Xl-F.finaleAt else -1
local wP,gq=F.px,F.cy
local nc,wQ,rl,gr,GJ,wR,GK
if F.reduced then
nc,wQ,rl=1,0,.15
gr=aT((fu-.2)/.6)*(1-aT(aD/Gt))
GJ=0
wR=aT(aD/Gt)
F.seam.Visible=false
F.glow.Visible=false
F.edgeTop.Visible=false
F.edgeBottom.Visible=false
F.top.Position=UDim2.new(.5,0,.5,gq)
F.bottom.Position=UDim2.new(.5,0,.5,gq-1)
else

local aAM=go((fu-.6)/1)
nc=WF((fu-1.35)/1.1)
wQ=WF((aD-.10)/.58)
local rm=aT((aD-.44)/.20)
local Xm=go((aD-ib)/.14)
local Xn=go((aD-(ib+ic+Gs+.006))/.11)
local Xo=go((aD-.835)/1.18)
rl=.55-.40*go((fu-1.5)/1.6)-.08*aT((aD-.10)/.54)
local Xp=aT((fu-2.4)/.6)
local Xq=aT(aD/.30)
gr=Xp*(1-Xq)
GJ=8*(1-Xp)+6*Xq
wR=0


local aAN=aT((fu-.6)/.3)*(1-aT(nc/.6))
local aAO=rm*(1-aT((aD-.72)/.18))
local Xr=bw(aAN,aAO)
local GL=F.wordW*1.25
local Xs=if aD<.44 then GL*aAM
else GL*(1.15-.37*rm)+(F.span-GL*.78)*Xm
local aAP=2+2.6*rm*(1-aT((aD-.61)/.04))
bW(F.seam,0,gq,Xs,aAP,Xr)
bW(F.glow,0,gq,Xs*.9,wP*(.30+.85*rm),Xr*(.30+.58*rm))

local aAQ=F.clipMax*nc*(1-wQ)
local GM=Xn*12+Xo*F.travel
local Xt=F.wordW*(.05*Xn+.095*Xo)
local aAR=aT(nc/.2)*(1-aT((fu-2.4)/.9))
local aAS=aT((aD-.10)/.24)*(1-aT((aD-1.65)/.45))
local Xu=bw(aAR,aAS)*.95
local Xv=F.wordW*1.4+(F.span-F.wordW*1.4)*Xm
local Xw=bw(aAQ*.5,GM)
local Xx=if aD>=ib then bw(1,3.4*(1-aT((aD-.80)/.46))) else 1
local Xy=if aD>=ib+ic and aD<.92 then eD
elseif aD>=.92 and aD<1.26 then mR
else mQ
F.edgeTop.BackgroundColor3=Xy
F.edgeBottom.BackgroundColor3=Xy
bW(F.edgeTop,Xt,gq-Xw,Xv,Xx,Xu)
bW(F.edgeBottom,-Xt,gq+Xw,Xv,Xx,Xu)
F.top.Position=UDim2.new(.5,0,.5,gq-GM)
F.bottom.Position=UDim2.new(.5,0,.5,gq-1+GM)

local GN=if aD>=0 then aD/.50 else (fu-2.7)/1.4
if GN>=0 and GN<=1 then GK=(GN*1.4-.7)*Gx(F,rl) end
end

local Xz=F.clipMax*nc*(1-wQ)
F.clip.Visible=Xz>.5
F.clip.Size=UDim2.new(1,0,0,Xz)
F.clip.Position=UDim2.new(.5,0,.5,gq)
local rn=-Gx(F,rl)*.5
for aAT,ro in F.glyphs do
if aAT>1 then rn+=wP*rl end
local GO=ro.label
if GO then
local XA=if F.reduced then 1 else go((fu-1.55-ro.order*.07)/.9)
GO.Position=UDim2.new(.5,rn,.5,(1-XA)*wP*.6)
GO.TextTransparency=1-(if F.reduced then gr else XA)
ro.sheen.Offset=dO(if GK then (GK-rn)/ro.w-.5 else -2,0)
rn+=ro.w
else
rn+=wP*.5
end
end

F.hud.Visible=gr>.004
if F.hud.Visible then
F.hud.Position=UDim2.new(.5,0,.5,F.hudY+GJ)
F.status.TextTransparency=1-gr
F.pct.TextTransparency=1-gr
F.track.BackgroundTransparency=1-gr
F.fill.BackgroundTransparency=1-gr
F.tip.BackgroundTransparency=1-gr
F.track.Size=fo(F.barW*(if F.reduced then 1 else go((fu-2.4)/.9)),F.line)
end
F.top.BackgroundTransparency=wR
F.bottom.BackgroundTransparency=wR
aAs(F,aD)
aAC(F,aD)
end

local function gs(bZ,nd,aAU)
if bZ.done then return end
bZ.done=true
bZ.reason=nd
if fp==bZ then
fp=nil
h.IntroPlaying=false
end
WQ(bZ)
if bZ.timeout then pcall(task.cancel,bZ.timeout); bZ.timeout=nil end
for _,aAV in bZ.connections do aAV:Disconnect() end
table.clear(bZ.connections)
if bZ.gui and not aAU then bZ.gui:Destroy() end
local XB=bZ.callback
bZ.callback=nil
bZ.event:Fire(nd)
if h.IntroFinished then h.IntroFinished:Fire(nd) end
task.defer(function() bZ.event:Destroy() end)
if XB and nd~="Cancelled" and nd~="Replaced" then task.defer(XB,nd) end
end

local function aAW(N,aAX)
local XC=hZ(bw(aAX or 0,0),0,.05)
N.clock+=XC
local rp=N.clock
N.value+=(N.target-N.value)*(1-kc(-XC*(if N.reduced then 30 else 6)))
if WC(N.target-N.value)<.001 then N.value=N.target end
if N.ready and not N.finaleAt then
if N.skipped then
N.finaleAt=rp
elseif rp-N.start>=N.minimum and N.value>=N.target then
N.finaleAt=rp+(if N.result=="Timeout" then azA elseif N.reduced then 0 else azz)
end
end
local XD=if N.finaleAt then rp-N.finaleAt else -1
if N.sound and not N.soundPlayed and not N.reduced and XD>=ib then
N.soundPlayed=true
N.sound:Play()
end
if XD>=(if N.reduced then Gt else azB) then gs(N,N.result); return end

if N.status.Text~=N.message then N.status.Text=N.message end
local GP=mP(if N.result=="Completed" then 100 else 99,ia(N.value*100+.5))
if GP~=N.shown then N.shown=GP; N.pct.Text=GP.."%" end
N.fill.Size=gn(N.value,1)
N.tip.Visible=N.value>.02 and N.value<.999
Xk(N,rp)
end

local function wS(dP,GQ)
if dP.done or dP.ready then return end
if dP.timeout then pcall(task.cancel,dP.timeout); dP.timeout=nil end
dP.ready=true
dP.result=GQ
if GQ=="Completed" then
dP.target=1
dP.message=dP.readyText
elseif GQ=="Timeout" then
dP.message=dP.timeoutText
end
end
local function XE(ne,aAY,GR)
if ne.done or ne.ready then return end
ne.target=mS(aAY,ne.target,ne.target,1)
if type(GR)=="string" and GR~="" then ne.message=GR end
end
local function aAZ(wT)
if wT.done then return end
wT.skipped=true
if not wT.ready then wS(wT,"Skipped") end
end
local function XF()
local aBa,aBb=pcall(function() return WA.ReducedMotionEnabled end)
return aBa and aBb==true
end

local function aBc(p,dQ)
local XG=azt.LocalPlayer
local XH=dQ.Parent or h.UIContainer or (XG and XG:FindFirstChildOfClass("PlayerGui"))
if not XH then gs(p,"NoParent"); return end
local aBd=if type(dQ.Title)=="string" and dQ.Title:find("%S") then dQ.Title:upper() else "REZ HUB"

p.gui=cB("ScreenGui",nil,{
Name="RezHub_IntroGui", ResetOnSpawn=false, IgnoreGuiInset=true,
DisplayOrder=mS(dQ.DisplayOrder,999,0,100000), ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
})
pcall(function()
p.gui.ScreenInsets=Enum.ScreenInsets.None
p.gui.ClipToDeviceSafeArea=false
end)

local wU=bx(p.gui,"Viewport",1)
wU.Size=gn(1,1)
p.viewport=wU
local cE=bx(wU,"Stage",1)
cE.Size=gn(1,1)
cE.Active=true
cE.Visible=false
p.stage=cE
p.stageScale=cB("UIScale",cE,{Scale=1})

p.top=bx(cE,"Top",1,Gq)
p.top.AnchorPoint=dO(.5,1)
p.bottom=bx(cE,"Bottom",1,Gq)
p.bottom.AnchorPoint=dO(.5,0)
p.glow=bx(cE,"Glow",2,re)
cB("UICorner",p.glow,{CornerRadius=UDim.new(.5,0)})
cB("UIGradient",p.glow,{Rotation=90,Transparency=WH})
p.seam=eE(cE,"Horizon",4,eD)
p.edgeTop=eE(cE,"EdgeTop",4,mQ)
p.edgeBottom=eE(cE,"EdgeBottom",4,mQ)
p.clip=bx(cE,"Aperture",3)
p.clip.ClipsDescendants=true

p.glyphs={}
local XI=0
for wV in aBd:gmatch(utf8.charpattern) do
local gt={char=wV}
if wV:find("%S") then
gt.label=Gw(p.clip,"Glyph",Gr,eD,Enum.TextXAlignment.Center)
gt.label.Text=wV
gt.label.AnchorPoint=dO(0,.5)
gt.label.TextTruncate=Enum.TextTruncate.None
gt.sheen=cB("UIGradient",gt.label,{Color=azS,Offset=dO(-2,0)})
gt.w100=WB:GetTextSize(wV,100,Gr,dO(1e4,1e4)).X
gt.order=XI
XI+=1
end
table.insert(p.glyphs,gt)
end

p.hud=bx(cE,"Status",5)
p.hud.AnchorPoint=dO(.5,0)
p.status=Gw(p.hud,"Phase",Enum.Font.GothamMedium,azw,Enum.TextXAlignment.Left)
p.pct=Gw(p.hud,"Percent",Enum.Font.RobotoMono,mQ,Enum.TextXAlignment.Right)
p.track=bx(p.hud,"Track",1,azx)
p.track.AnchorPoint=dO(.5,0)
p.fill=bx(p.track,"Fill",2,mQ)
p.fill.AnchorPoint=dO(0,0)
p.fill.Position=fo(0,0)
p.fill.Size=gn(0,1)
p.tip=bx(p.fill,"Tip",3,mR)
p.tip.AnchorPoint=dO(1,0)
p.tip.Position=gn(1,0)
p.tip.Size=UDim2.new(0,12,1,0)
cB("UIGradient",p.tip,{Transparency=WJ})

aAn(p)
aAi(p)

if type(dQ.SoundId)=="string" and dQ.SoundId~="" then
p.sound=cB("Sound",p.gui,{SoundId=dQ.SoundId,Volume=mS(dQ.Volume,.32,0,1)})
end

table.insert(p.connections,wU:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not p.done then WU(p) end
end))
table.insert(p.connections,p.gui.Destroying:Connect(function() gs(p,"Cancelled",true) end))
table.insert(p.connections,p.gui.AncestryChanged:Connect(function(_,aBe)
if aBe==nil then gs(p,"Cancelled",true) end
end))
if not p.reduced then
pcall(function()
table.insert(p.connections,WA:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
if not p.done and XF() then
p.reduced=true
WQ(p)
GE(p)
p.slashLayer.Visible=false
end
end))
end)
end
p.gui.Parent=XH
if p.done then return end
p.start=0
p.clock=0
WU(p)
Xk(p,0)
cE.Visible=true

table.insert(p.connections,dN.Heartbeat:Connect(function(aBf)
if p.done then return end
if not p.gui.Parent then gs(p,"Cancelled",true); return end
local aBg,aBh=pcall(aAW,p,aBf)
if not aBg then
warn("[RezIntro] "..tostring(aBh))
gs(p,"Error")
end
end))
p.timeout=task.delay(mS(dQ.Timeout,25,1,300),function()
p.timeout=nil
wS(p,"Timeout")
end)
function p.check()
if p.done or p.ready or not p.manualDone then return end
if dQ.SkipChecks or game:IsLoaded() then
wS(p,"Completed")
elseif not p.waiting then
p.waiting=true
p.message=dQ.GameStatus or "Loading scene"
table.insert(p.connections,game.Loaded:Connect(function() wS(p,"Completed") end))
end
end
p.check()
end

function h:SetIntroProgress(aBi,aBj)
if fp then XE(fp,aBi,aBj) end
end
function h:CompleteIntro()
if fp and fp.check then fp.manualDone=true; fp.check() end
end
function h:PlayIntro(rq,XJ)
if type(rq)=="function" then XJ=rq; rq={} end
local eG=if type(rq)=="table" then rq else {}
local XK=XJ or eG.OnComplete
local XL=eG.ReducedMotion==true or XF()
local GS=Instance.new("BindableEvent")
WE+=1
local dg={
id=WE, event=GS, callback=if type(XK)=="function" then XK else nil,
connections={}, value=0, target=0, manualDone=eG.ManualReady~=true, reduced=XL,
lite=eG.Quality=="Lite", shake=mS(eG.ShakeIntensity,1,0,2),
cameraShake=eG.CameraShake~=false, camAppliedFov=0, camGoalFov=0,
message=eG.Status or "Loading", readyText=eG.ReadyText or "Ready",
timeoutText=eG.TimeoutText or "Timed out",
minimum=if XL then azC else bw(azy,mS(eG.MinDuration,0,0,30)),
}
local kj={Finished=GS.Event}
function kj:SetProgress(aBk,aBl) XE(dg,aBk,aBl) end
function kj:Complete()
if not dg.done and dg.check then dg.manualDone=true; dg.check() end
end
function kj:Wait()
if dg.done then return dg.reason end
return GS.Event:Wait()
end
function kj:Destroy() gs(dg,"Cancelled") end
function kj:Skip() aAZ(dg) end

local XM=fp
fp=dg
h.IntroPlaying=true
if XM then gs(XM,"Replaced") end
local aBm,aBn=pcall(aBc,dg,eG)
if not aBm then
warn("[RezIntro] "..tostring(aBn))
gs(dg,"Error")
end
kj.Gui=dg.gui
return kj
end
h.RunIntro=h.PlayIntro
end


local XN = (function()
local GT = {}
local ar, w = Color3.fromRGB, UDim2.fromOffset
local gu = UDim2.fromScale(1, 1)
local o = {
white = ar(246, 249, 255), text = ar(221, 226, 237), muted = ar(170, 181, 202),
panel = ar(26, 29, 37), surface = ar(37, 41, 53), border = ar(70, 79, 99),
discord = ar(83, 96, 222), mist = ar(152, 210, 255), night = ar(12, 20, 37),
moon = ar(109, 179, 255), sun = ar(255, 218, 145), music = ar(76, 225, 147),
live = ar(255, 127, 141), idle = ar(255, 193, 87), offline = ar(145, 154, 174),
monoBg = ar(10, 10, 10), monoSurface = ar(26, 26, 26), monoBorder = ar(92, 92, 92),
monoMuted = ar(176, 176, 176), monoWhite = ar(245, 245, 245)
}
local XO = {
'◈', '◇', '✦', '✧', '❖', '⌬', '⍟', '⌘', '⟁', '⟐',
'∆', '∇', 'Ω', 'Ψ', 'Ξ', 'Σ', 'Φ', 'Λ', 'Ж', 'Я',
'Д', 'Ф', 'Ш', 'Ϟ', '҂', '‡', '§', '¤', '¥', 'Ø',
'Æ', 'Ð', 'Þ', 'ß', '†', '∞', '≠', '≈', '≡', '⊕',
'⊗', '⊘', '☉', '☽', '☾', '★', '☆', '☥', '⚶', '⛨'
}
local function XP(XQ, aBo)
local XR = aBo or 10
local aBp = #XO
local XS = table.create(XR)
for GU = 1, XR do
local aBq = ((XQ * 7 + GU * 13 + (XQ * GU) % 19) % aBp) + 1
XS[GU] = XO[aBq]
end
return table.concat(XS)
end
local GV = 'rbxasset://fonts/families/GothamSSm.json'
local function fv(aBr, aBs) return e.GetActiveLocale() == 'en' and aBs or aBr end
local function bd(aBt, XT)
return dM('UICorner', {CornerRadius = XT and UDim.new(0, XT) or UDim.new(1, 0), Parent = aBt})
end
local function rr(aBu, aBv, aBw)
return dM('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = aBv, Transparency = aBw, Thickness = 1, Parent = aBu})
end
local function aE(aBx, aBy, aBz, aBA, XU, aBB)
return dM('Frame', {Name = aBy, BackgroundTransparency = XU and 0 or 1, BackgroundColor3 = XU or o.white,
Size = aBz, Position = aBA or w(0, 0), ZIndex = aBB or 1, Parent = aBx})
end
local function dh(aBC, aBD, aBE, XV, aBF, aBG)
return dM('TextLabel', {Name = aBD, Text = aBE, RichText = false, BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, XV + 6), TextXAlignment = Enum.TextXAlignment.Left,
TextSize = XV, TextColor3 = aBF, TextTruncate = Enum.TextTruncate.AtEnd,
FontFace = Font.new(GV, aBG or Enum.FontWeight.Medium), ZIndex = 3, Parent = aBC})
end
local function cF(aBH, aBI, aBJ, aBK, aBL)
return dM('ImageLabel', {Name = aBI, BackgroundTransparency = 1, Size = aBJ,
Position = aBK or w(0, 0), ScaleType = Enum.ScaleType.Crop, ZIndex = aBL or 1, Parent = aBH})
end
local function kk(GW, aBM, aBN)
h.Utilities.Icons:SetIcon(GW, aBM)
GW.ScaleType, GW.ImageColor3 = Enum.ScaleType.Fit, aBN
end
local function GX(aBO, aBP, aBQ, aBR)
local XW = dM('TextButton', {Name = aBP, AutoButtonColor = true, BackgroundColor3 = aBQ,
Text = aBR or '', TextSize = 14, TextColor3 = o.white, Selectable = true,
FontFace = Font.new(GV, Enum.FontWeight.SemiBold), Parent = aBO})
bd(XW, 8)
return XW
end
local function ih(aBS, XX, aBT, XY)
local XZ = {}
for Ya, aBU in ipairs(XX) do XZ[Ya] = ColorSequenceKeypoint.new((Ya - 1) / (#XX - 1), aBU) end
local Yb = dM('UIGradient', {Color = ColorSequence.new(XZ), Rotation = aBT or 0, Parent = aBS})
if XY then
local Yc = {}
for aBV, Yd in ipairs(XY) do Yc[aBV] = NumberSequenceKeypoint.new(Yd[1], Yd[2]) end
Yb.Transparency = NumberSequence.new(Yc)
end
return Yb
end
local function wW(aBW)
local Ye = getcustomasset or getsynasset
if typeof(Ye) ~= 'function' or typeof(isfile) ~= 'function' then return '' end
if not aI.fetch('profile') then return '' end
local Yf = aI.path('profiles/' .. aBW)
local aBX, GY = pcall(function() return isfile(Yf) and Ye(Yf) end)
if aBX and typeof(GY) == 'string' and GY ~= '' then return GY end
return ''
end
local function wX(aBY, aBZ)
return o.panel:Lerp(aBY, aBZ)
end
local function Yg(rs)
local GZ = rs.R * 0.21 + rs.G * 0.72 + rs.B * 0.07
return GZ < 0.7 and rs:Lerp(o.white, (0.7 - GZ) / (1 - GZ)) or rs
end
local function aCa(Yh, aCb)
Yh.AutomaticSize = Enum.AutomaticSize.Y
return dM('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, aCb), Parent = Yh})
end
local function Yi(aCc)
local Yj = math.floor(math.max(0, aCc) / 1000)
local Ha = math.floor(Yj / 60)
return (Ha >= 60 and (math.floor(Ha / 60) .. ':') or '') .. string.format('%02d:%02d', Ha % 60, Yj % 60)
end
local function aCd(aCe, be, aCf)
local aCg = {
[0] = {fv('Đang chơi', 'Playing'), 'gamepad-2', o.mist},
[1] = {fv('Đang phát trực tiếp', 'Streaming'), 'radio', o.live},
[2] = {fv('Đang nghe', 'Listening'), 'music-2', o.music},
[3] = {fv('Đang xem', 'Watching'), 'film', o.mist},
[5] = {fv('Đang thi đấu', 'Competing'), 'star', o.sun}
}
local wY = aCg[be.kind] or {fv('Hoạt động', 'Activity'), 'activity', o.mist}
local nf = wY[3]
local wZ = be.name
local di = be.details or ''
local fw = be.state or ''
if be.spotify then
wY[1] = fv('Đang nghe Spotify', 'Listening on Spotify')
wZ = di ~= '' and di or 'Spotify'
di, fw = fw:gsub('; ', ', '), be.album or ''
end
if be.partySize and be.partyMax and be.partyMax >= be.partySize and be.partyMax > 1 then
fw = fw .. (fw ~= '' and '   ' or '') .. string.format('%d/%d', be.partySize, be.partyMax)
end
if di == wZ then di = '' end
if di == '' then di, fw = fw, '' end
local kl, rt = be.startMs, be.endMs
local ru = kl and kl > 0
local ii = ru and rt and rt > kl
local Yk = fw ~= '' and fw ~= di
local rv = (Yk and 96 or di ~= '' and 80 or 72) + (ii and 12 or 0)
local gv = aE(aCe, 'DiscordActivityBox', UDim2.new(1, 0, 0, rv), nil, wX(nf, 0.065))
gv.LayoutOrder = aCf
bd(gv, 8)
rr(gv, nf, 0.85)
local ij = aE(gv, 'ActivityArtwork', w(48,48), w(12, math.floor((rv - 48 - (ii and 10 or 0))/2)), wX(nf, 0.13))
bd(ij, 8)
local Yl = be.kind == 0 and string.lower(wZ):match('^%s*roblox%s*$') ~= nil
local Hb = Yl and 30 or 24
local rw = cF(ij, 'ActivityIcon', w(Hb,Hb), w(0,0))
if Yl then
ij.BackgroundColor3 = ar(38, 82, 202)
kk(rw, 'roblox', o.white)
else
kk(rw, wY[2], nf)
end
if be.largeImageUrl and be.largeImageUrl ~= '' then
local rx = cF(ij, 'LargeImage', gu, nil, 2)
bd(rx, 8)

local function Ym()
rw.Visible = rx.Image == '' or not rx.IsLoaded
end
rx:GetPropertyChangedSignal('IsLoaded'):Connect(Ym)
e.ApplyImageSource(rx, be.largeImageUrl)
Ym()
end
if be.smallImageUrl then
local Yn = cF(ij, 'SmallImage', w(20,20), w(32,32), 3)
bd(Yn)
e.ApplyImageSource(Yn, be.smallImageUrl)
end
local km = aE(gv, 'ActivityText', UDim2.new(1,-84,1,0), w(72,0))
local Hc = dh(km, 'Kind', wY[1], 12, nf, Enum.FontWeight.SemiBold)
Hc.Position = w(0,8)
local Yo = dh(km, 'ActivityTitle', wZ, 14, o.white, Enum.FontWeight.Bold)
Yo.Position = w(0,di == '' and 32 or 26)
local Hd, He
if di ~= '' then Hd = dh(km,'Details',di,12,o.text) end
if Yk then He = dh(km,'State', fw,12,o.muted) end
local ry = dh(km,'Timestamp','',12,o.muted)
ry.Visible = ru == true
local Hf
if ii then
local Yp = aE(gv, 'Duration', UDim2.new(1,-24,0,3), UDim2.new(0,12,1,-10), o.border)
Hf = aE(Yp, 'Progress', UDim2.fromScale(0,1), nil, nf)
bd(Yp); bd(Hf)
end
local xa = false
local function Yq()
local Hg = gv.AbsoluteSize.X
local cG = Hg < 260
xa = not cG and Hg < (ii and 320 or 264)
local Hh = cG and 54 or di ~= '' and 26 or 32
local kn = cG and 32 or 48
gv.Size = UDim2.new(1,0,0,cG and (rv + 28) or rv)
ij.Size = w(kn,kn)
ij.Position = w(12,cG and 12 or math.floor((rv - 48 - (ii and 10 or 0))/2))
local xb = math.min(Hb, kn-10)
rw.Size = w(xb,xb)
rw.Position = w((kn-xb)/2,(kn-xb)/2)
local Yr = ij:FindFirstChild('SmallImage')
if Yr then Yr.Position = w(kn-16,kn-16) end
km.Position = w(cG and 12 or 72,0)
km.Size = UDim2.new(1,cG and -24 or -84,1,0)
local aCh = not ru and 0 or xa and 62 or ii and 114 or 76
Hc.Position = w(cG and 40 or 0,cG and not ru and 18 or 8)
Hc.Size = UDim2.new(1,cG and -40 or -aCh,0,18)
ry.TextXAlignment = cG and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
ry.Position = cG and w(40,26) or w(0,8)
ry.Size = UDim2.new(1,cG and -40 or 0,0,18)
if cG and Hg < 176 then xa = true end
Yo.Position = w(0,Hh)
if Hd then Hd.Position = w(0,Hh+20) end
if He then He.Position = w(0,Hh+38) end
end
gv:GetPropertyChangedSignal('AbsoluteSize'):Connect(Yq)
Yq()
if not ru then return end
return function(aCi)
local xc = math.max(0, aCi - kl)
if ii then
xc = math.min(xc, rt - kl)
Hf.Size = UDim2.fromScale(xc / (rt - kl), 1)
end
ry.Text = Yi(xc) .. ((ii and not xa) and (' / ' .. Yi(rt-kl)) or '')
end
end
function GT.owner(aCj, Hi, aCk, aCl)
local Hj = eA.IsMobile
local xd, rz, ik = Hj and 12 or 16, Hj and 88 or 112, Hj and 64 or 76
local Hk = aE(aCj, 'RezDiscordProfileWrap', UDim2.new(1,0,0,rz+128))
Hk.LayoutOrder = 1
local gw = aE(Hk, 'RezDiscordProfileCard', gu, nil, o.panel)
bd(gw, 12)
local aCm = rr(gw, o.border, 0.5)
local aCn = ih(gw, {o.panel, o.panel}, 90)
gw.BackgroundColor3 = Color3.new(1,1,1)
local xe = aE(gw, 'ProfileBannerWrap', UDim2.new(1,0,0,rz), nil, o.surface)
bd(xe, 12)
local Ys = cF(xe, 'ProfileBannerImage', gu)
bd(Ys,12)
local Yt = dM('ImageLabel',{Name = 'DiscordProfileEffect', Size = gu, BackgroundTransparency = 1,
ImageTransparency = 0.36, ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = xe})
bd(Yt,12)
local Yu = aE(xe, 'Scrim', UDim2.new(1,0,0,56), UDim2.new(0,0,1,-56), o.panel, 3)
ih(Yu, {o.white,o.white}, 90, {{0,1},{0.68,0.55},{1,0}})
local rA = aE(gw, 'ProfileAvatarRing', w(ik,ik), w(xd,rz - math.floor(ik*0.54)), o.panel, 5)
bd(rA)
local Yv = cF(rA, 'Avatar', UDim2.new(1,-8,1,-8), w(4,4))
bd(Yv)
local Yw = cF(rA, 'Decoration', UDim2.fromScale(1.18,1.18), UDim2.fromScale(-0.09,-0.09), 2)
Yw.ScaleType = Enum.ScaleType.Fit
local Hl = aE(rA, 'StatusRing', w(20,20), UDim2.new(1,-21,1,-21), o.panel, 4)
bd(Hl)
local Hm = aE(Hl, 'Status', w(12,12), w(4,4), o.offline)
bd(Hm)
local aCo = {online=o.music, idle=o.idle, dnd=o.live, offline=o.offline}
local ng = aE(gw, 'ProfileContentStack', UDim2.new(1,-2*xd,0,0), w(xd,rz+4),nil,3)
local Yx = aCa(ng, 8)
local rB = dM('Frame', {Name = 'ProfileHeaderRow', BackgroundTransparency = 1, Size = UDim2.new(1,0,0,36), LayoutOrder = 1, Parent = ng})
local dR = aE(rB, 'BadgesPill', w(0,26), w(0,0), o.night, 4)
dR.BackgroundTransparency = 0.14
dR.Visible = false
bd(dR,8)
local rC = ik + 12
local il = dh(rB, 'DisplayName', 'riz beo', 20, o.white, Enum.FontWeight.Bold)
il.Position = w(rC,0)
local aCp = ih(il, {o.white, o.white})
local fx = {}
local xf = 8
local function xg()
local Yy = rB.AbsoluteSize.X
local Yz = Yy < ik + 178
rC = Yz and 0 or ik + 12
local Hn = Yz and math.ceil(ik * .46) + 6 or 4
local xh = math.max(0,Yy-rC)
local aCq = #fx == 0 and 0 or (xh >= 240 and 106 or xh >= 160 and 66 or 46)
local YA = math.max(0,xh-aCq)
il.Position,il.Size = w(rC,Hn),w(YA,26)
local YB = math.min(YA, math.ceil(il.TextBounds.X)) + 8
local Ho = xh-YB
local im = math.min(#fx,xf)
if im < #fx or 12+im*20 > Ho then
im = math.clamp(math.floor((Ho-38)/20),0,im)
end
local Hp = #fx-im
local YC = 12+im*20+(Hp>0 and 26 or 0)
dR.Visible = #fx>0 and YC<=Ho
dR.Size = w(YC,26)
dR.Position = w(rC+YB,Hn)
rB.Size = UDim2.new(1,0,0,math.max(Hn+26,math.ceil(ik*.46)))
for YD=1,xf do
local YE=dR:FindFirstChild('Mark'..YD)
if YE then YE.Visible=YD<=im end
end
local xi=dR:FindFirstChild('More')
if xi then
xi.Visible=Hp>0
xi.Text,xi.Position='+'..Hp,w(8+20*im,4)
end
end
rB:GetPropertyChangedSignal('AbsoluteSize'):Connect(xg)
il:GetPropertyChangedSignal('TextBounds'):Connect(xg)
local function YF(aCr, aCs, aCt)
local ko = dh(ng,aCr,'',14,aCt)
ko.TextWrapped, ko.TextTruncate = true, Enum.TextTruncate.None
ko.LayoutOrder, ko.Size, ko.AutomaticSize = aCs,UDim2.new(1,0,0,0),Enum.AutomaticSize.Y
ko.Visible = false
return ko
end
local xj = YF('StatusBubble',2,o.mist)
local xk = YF('ProfileBioLabel',3,o.text)
xk.RichText = true
local nh = aE(ng,'ProfileActions',UDim2.new(1,0,0,44))
nh.LayoutOrder = 1000
local ni = GX(nh,'CopyId', o.surface)
local nj = GX(nh,'OpenDiscord', o.discord)
ni.Size, nj.Size = UDim2.new(0.4,-4,1,0), UDim2.new(0.6,-4,1,0)
nj.Position = UDim2.new(0.4,4,0,0)
local function Hq()
ni.Text = fv('Sao chép ID','Copy ID')
nj.Text = fv('Hồ sơ Discord','Discord profile')
end
Hq()
ni.Activated:Connect(function()
if e.CopyToClipboard(Hi) then
ni.Text = fv('Đã chép','Copied')
task.delay(1.6,function() if ni.Parent then Hq() end end)
else
h:Notify({Title='Discord ID', Content=Hi, Duration=4})
end
end)
nj.Activated:Connect(function() aCk('https://discord.com/users/' .. Hi, 'Discord') end)
local function YG()
Hk.Size = UDim2.new(1,0,0,rz+4+Yx.AbsoluteContentSize.Y+xd)
end
Yx:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(YG)
local function YH()
local xl = nh.AbsoluteSize.X < 264
nh.Size = UDim2.new(1,0,0,xl and 96 or 44)
ni.Size = xl and UDim2.new(1,0,0,44) or UDim2.new(0.4,-4,1,0)
nj.Size = xl and UDim2.new(1,0,0,44) or UDim2.new(0.6,-4,1,0)
nj.Position = xl and w(0,52) or UDim2.new(0.4,4,0,0)
end
nh:GetPropertyChangedSignal('AbsoluteSize'):Connect(YH)
xg()
YH()
YG()

local function rD(nk, aCu)
local rE = aCu or ''
if nk:GetAttribute('Source') == rE and (rE == '' or nk.IsLoaded) then return end
nk:SetAttribute('Source', rE)
nk.Visible = rE ~= ''
if nk.Visible then e.ApplyImageSource(nk, rE) end
end
local xm, Hr = {}, nil
local function YI()
local aCv = DateTime.now().UnixTimestampMillis
for _, aCw in ipairs(xm) do aCw(aCv) end
end
local function YJ()
for _, YK in ipairs(ng:GetChildren()) do
if YK.Name == 'DiscordActivityBox' then YK:Destroy() end
end
table.clear(xm)
Hr = nil
end
local function aCx(aCy)
return (aCy or ''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('%*%*(.-)%*%*','<b>%1</b>')
end
local function aCz(bM)
if not gw.Parent then return end
Hq()
if not bM then
YJ()
xj.Visible = false
Hm.BackgroundColor3 = o.offline
return
end
rD(Yv,bM.avatarUrl)
rD(Ys,bM.bannerUrl)
rD(Yw,bM.decorationUrl)
rD(Yt,bM.profileEffectUrl)
local Hs = bM.themeColors or {}
local xn = wX(Hs[1] or o.moon,0.135)
aCn.Color = ColorSequence.new(xn, wX(Hs[2] or o.panel,0.035))
rA.BackgroundColor3, Hl.BackgroundColor3, Yu.BackgroundColor3 = xn,xn,xn
aCm.Color = o.border:Lerp(Hs[1] or o.border,0.28)
Hm.BackgroundColor3 = aCo[bM.status] or o.offline
il.Text = bM.displayName
il.FontFace = aCl[bM.displayNameFontId] or Font.new(GV, Enum.FontWeight.Bold)
local YL = bM.displayNameColors or {}
local YM = YL[1] or bM.displayNameColor or o.white
aCp.Color = ColorSequence.new(Yg(YM),Yg(YL[2] or YM))
xj.Text = bM.customStatus or ''
xj.Visible = xj.Text ~= ''
xk.Text = aCx(bM.bio)
xk.Visible = xk.Text ~= ''
fx = bM.badges or {}
local Ht = math.min(#fx,xf)
for rF = 1,xf do
local nl = dR:FindFirstChild('Mark' .. rF)
if rF <= Ht then
nl = nl or cF(dR,'Mark' .. rF, w(16,16),w(8+(rF-1)*20,5))
nl.ScaleType = Enum.ScaleType.Fit
rD(nl,fx[rF].iconUrl)
elseif nl then nl:Destroy() end
end
local kp = dR:FindFirstChild('More')
if #fx > 0 then
kp = kp or dh(dR,'More','',12,o.text)
kp.Text, kp.Position, kp.Size = '+' .. (#fx-Ht),w(8+20*Ht,4),w(28,18)
elseif kp then kp:Destroy() end
xg()
local YN = (bM.activities and bM.activities[1]) or bM.playing
local YO = YN and {YN} or {}
local YP = e.GetActiveLocale() .. game:GetService('HttpService'):JSONEncode(YO)
if Hr ~= YP then
YJ()
Hr = YP
for aCA, aCB in ipairs(YO) do
local YQ = aCd(ng,aCB,4+aCA)
if YQ then xm[#xm+1] = YQ end
end
end
YI()
end
return gw,aCz,YI
end
function GT.player(Hu, aCC, fy)
fy = typeof(fy) == 'table' and fy or {}
local nm = game:GetService('Players').LocalPlayer
if not nm then return end
local bf = fy.ProfileMonochrome == true
local YR = fy.UnicodeMorphName == true
local nn = typeof(fy.Tier) == 'string' and fy.Tier or ''
local eH = nn:lower() == 'premium' or nn:lower() == 'vip'
if nn == '' then
pcall(function() eH = nm.HasRobloxSubscription == true end)
if not eH then pcall(function() eH = nm.MembershipType == Enum.MembershipType.Premium end) end
end
local gx = bf and o.monoWhite or (eH and o.sun or o.mist)
local no = bf and o.monoBg or o.night
local bg = aE(Hu.Container,'RezHomeWelcomeCard',UDim2.new(1,0,0,184),nil,no)
bg.LayoutOrder, bg.ClipsDescendants = 0,true
bd(bg,12)
local xo = cF(bg,'Nightfall',gu)
local YS = typeof(fy.ProfileBackground) == 'string' and fy.ProfileBackground ~= '' and fy.ProfileBackground or (bf and 'nightfall_bw.png' or 'nightfall.png')
local xp = wW(YS)
if xp == '' and YS ~= 'nightfall.png' then
xp = wW('nightfall.png')
end
xo.Image = xp
if bf then
xo.ImageColor3 = ar(185, 185, 185)
xo.ImageTransparency = xp ~= '' and 0.35 or 1
end
bd(xo,12)
local YT = aE(bg,'Dusk',gu,nil,no,2)
bd(YT,12)
ih(YT,{o.white,o.white},0,{{0,0.015},{0.34,0.09},{0.63,0.44},{1,0.78}})
local YU = aE(bg,'Horizon',gu,nil,no,3)
bd(YU,12)
ih(YU,{o.white,o.white},90,{{0,0.78},{0.55,0.9},{1,0.15}})
local aCD = rr(bg,Color3.new(1,1,1),0.08)
local Hv = bf and ar(64,64,64) or (eH and ar(114,89,57) or ar(48,72,105))
local aCE = dM('UIGradient',{Rotation=0,Color=ColorSequence.new({
ColorSequenceKeypoint.new(0,o.white),ColorSequenceKeypoint.new(0.045,gx),
ColorSequenceKeypoint.new(0.24,Hv),ColorSequenceKeypoint.new(0.88,Hv),
ColorSequenceKeypoint.new(1,Hv)
}),Parent=aCD})
local YV = {}
for xq = 1,4 do
local YW = xq % 2 == 1
local aCF = {w(12,0), UDim2.new(1,-1,0,12), UDim2.new(0,12,1,-1), w(0,12)}
local YX = aE(bg,'RimLight'..xq,YW and UDim2.new(1,-24,0,1) or UDim2.new(0,1,1,-24),aCF[xq],o.white,10)
local aCG = ih(YX,{gx,o.white,gx},YW and 0 or 90,{{0,1},{0.28,0.92},{0.5,0.06},{0.72,0.92},{1,1}})
YV[xq] = {YX,aCG}
end
local function aCH(aCI)
local YY, YZ = math.max(bg.AbsoluteSize.X-24,1), math.max(bg.AbsoluteSize.Y-24,1)
local rG = (YY+YZ)*2
local Za = ((aCI/8.5+0.18)%1)*rG
for Zb, Zc in ipairs(YV) do
local Hw = Zb%2==1 and YY or YZ
local Hx = (Za + rG*0.5) % rG - rG*0.5
if Hx < -Hw*0.5 then Hx += rG end
local Zd = Hx / Hw - 0.5
local Ze = math.abs(Zd) <= 0.9
Zc[1].Visible = Ze
if Ze then
local Zf = (Zb>2 and -1 or 1)*Zd
Zc[2].Offset = Vector2.new(Zf,Zf)
end
Za -= Hw
end
end
local np = aE(bg,'Portrait',w(164,164),UDim2.new(1,-4,1,4),nil,4)
np.AnchorPoint = Vector2.new(1,1)
local aCJ = string.format('rbxthumb://type=AvatarBust&id=%d&w=420&h=420',nm.UserId)
if eH and not bf then
local Zg = cF(np,'CelestialArc', UDim2.fromScale(1.32,1.32),UDim2.fromScale(-0.16,-0.19),1)
Zg.Image = wW('halo.png')
Zg.ImageTransparency = 0.07
end
local Zh = aE(np,'AvatarImages',gu,nil,nil,2)

for aCK, Zi in ipairs({-4,-2,2,4,0}) do
local Hy = Zi == 0
local rH = cF(Zh,Hy and 'WelcomeAvatar' or 'SoftEdge',gu,w(Zi,0),aCK)
rH.Image, rH.ScaleType = aCJ, Enum.ScaleType.Fit
rH.ImageTransparency = Hy and 0 or 0.83
if bf then rH.ImageColor3 = o.monoWhite end
ih(rH,{o.white,o.white},0,Hy and {{0,1},{0.15,0.69},{0.37,0},{1,0}}
or {{0,1},{0.15,0.08},{0.34,0.85},{0.44,1},{1,1}})
end
local Hz = cF(np,'HiddenAvatarIcon',w(48,48),UDim2.new(0.5,-24,0.5,-24),2)
kk(Hz,'user-round',bf and o.monoMuted or o.muted)
Hz.Visible = false
local rI = aE(bg,'WelcomeLeft',UDim2.new(0.60,0,1,0),w(16,16),nil,7)
local aCL = dh(rI,'Greeting','',12,gx,Enum.FontWeight.SemiBold)
local nq = dh(rI,'DisplayName','',24,bf and o.monoWhite or o.white,Enum.FontWeight.Bold)
local xr = dh(rI,'Username','',14,bf and o.monoMuted or o.text)
if eH and not bf then ih(nq,{o.white, o.sun, o.white},12) end
nq.Position, xr.Position = w(0,24),w(0,56)
local xs = aE(bg,'Privacy',UDim2.new(1,-32,0,44),UDim2.new(0,16,1,-56),nil,8)
local aCM = bf and o.monoSurface or (eH and ar(65,49,30) or ar(27,47,77))
local kq = aE(xs,'Membership',w(106,32),w(0,6),aCM)
bd(kq,8)
rr(kq,gx,0.63)
local xt = cF(kq,'Emblem',w(16,16),w(10,8))
kk(xt,eH and 'crown' or 'sparkles',gx)
local rJ = dh(kq,'Tier','',12,gx,Enum.FontWeight.Bold)
rJ.Position, rJ.Size = w(32,6),UDim2.new(1,-36,0,20)
local function Zj(aCN,aCO)
local rK = GX(xs,aCN,no)
rK.BackgroundTransparency = 0.26
rr(rK,bf and o.monoBorder or o.mist,bf and 0.45 or 0.78)
local Zk = cF(rK,'Icon',w(16,16),w(12,14),2)
kk(Zk,aCO,bf and o.monoWhite or o.text)
local HA = dh(rK,'Label','',12,bf and o.monoWhite or o.text)
HA.Position,HA.Size = w(34,0),UDim2.new(1,-38,1,0)
return rK,Zk,HA
end
local HB, aCP, aCQ = Zj('ToggleName','eye-off')
local HC, aCR, aCS = Zj('ToggleAvatar','user')
local kr, ks = false,false
local HD = 0
local function Zl()
if kr then
nq.Text = e.Translate('HiddenUser')
xr.Text = '@hidden'
elseif YR then
nq.Text = XP(HD, 10)
xr.Text = '@' .. XP(HD + 17, 7)
else
nq.Text = nm.DisplayName
xr.Text = '@' .. nm.Name
end
end
local function xu()
aCL.Text = e.Translate('WelcomeBack')
Zl()
Zh.Visible,Hz.Visible = not ks,ks
rJ.Text = nn ~= '' and nn ~= 'Free' and nn or e.Translate(eH and 'TierPremium' or 'TierFree')
aCQ.Text,aCS.Text = e.Translate('HideNameBtn'),e.Translate('HideAvatarBtn')
HB.BackgroundColor3 = kr and (bf and o.monoSurface or o.surface) or no
HC.BackgroundColor3 = ks and (bf and o.monoSurface or o.surface) or no
kk(aCP,kr and 'eye' or 'eye-off',kr and gx or (bf and o.monoWhite or o.text))
kk(aCR,ks and 'eye' or 'user',ks and gx or (bf and o.monoWhite or o.text))
end
HB.Activated:Connect(function() kr = not kr; xu() end)
HC.Activated:Connect(function() ks = not ks; xu() end)
e.AddSignal(h.LanguageChanged,xu)
xu()
local xv = false
local function Zm()
local fz = bg.AbsoluteSize.X
xv = fz < 240
local xw = fz < 368
local nr = fz < 280 and 12 or 16
local gy = fz < 240
local Zn = gy and 246 or xw and 202 or 184
local rL = math.min(math.floor(fz * (xw and 0.46 or 0.40)),Zn)
bg.Size = UDim2.new(1,0,0,Zn)
rI.Position = w(nr,16)
rI.Size = w(gy and fz - 2*nr or math.max(72,fz - nr - math.floor(rL*0.90)),94)
nq.TextSize = xw and 20 or 24
if gy then rL = math.min(rL, math.max(60,fz - 108),100) end
np.Size = w(rL,rL)
np.Position = UDim2.new(1,0,1,xw and -48 or 4)
xs.Position, xs.Size = UDim2.new(0,nr,1,-56),UDim2.new(1,-2*nr,0,44)
local rM = fz - 2*nr
local HE = (gy and rM < 160) or (not gy and rM < 270)
local HF = gy and -8 or math.clamp(rM - 104,76,108)
local HG = HE and (gy and math.max(44,math.floor((rM-8)/2)) or 44) or math.min(80,math.floor((rM-HF-16)*0.5))
kq.Size = w(gy and math.min(104,math.max(84,fz-88)) or HF,32)
kq.Position = w(0,gy and -68 or 6)
xt.Visible = kq.Size.X.Offset >= 100
rJ.Position = w(xt.Visible and 32 or 8,6)
rJ.Size = UDim2.new(1,xt.Visible and -36 or -12,0,20)
for aCT,xx in ipairs({HB,HC}) do
xx.Size = w(HG,44)
xx.Position = w(HF+8+(aCT-1)*(HG+8),0)
xx:FindFirstChild('Label').Visible = not HE
xx:FindFirstChild('Icon').Position = w(HE and math.floor((HG-16)/2) or 10,14)
end
end
bg:GetPropertyChangedSignal('AbsoluteSize'):Connect(Zm)
Zm()
local Zo = wW('butterfly.png')
local Zp = {}
if Zo ~= '' then
for ns,rN in ipairs({{0.53,0.21,25},{0.62,0.56,17},{0.93,0.20,19},{0.45,0.48,12},{0.92,0.81,28}}) do
local nt = cF(bg,'Butterfly' .. ns,w(rN[3],rN[3]*0.75),nil,ns==5 and 6 or 3)
nt.Image, nt.ImageColor3 = Zo, bf and (ns%2==1 and o.monoWhite or o.monoMuted) or (eH and ns%2==1 and o.sun or o.white)
nt.AnchorPoint = Vector2.new(0.5,0.5)
nt.ScaleType = Enum.ScaleType.Stretch
if ns==4 then nt.ImageTransparency = 0.3 end
Zp[ns] = {img=nt,x=rN[1],y=rN[2],size=rN[3]}
end
end
local HH = 0
local xy, Zq = 0, -1
local function HI(xz)
aCH(xz)
aCE.Rotation = (xz * 29 + 12) % 360
for gz,io in ipairs(Zp) do
local xA = (0.71+gz*0.083)*xz + gz*2.29
local aCU = 0.38+0.62*math.abs(math.sin(xz*(4.9+gz*0.29)+gz))
io.img.Size = w(io.size*aCU, io.size*0.75)
local Zr, Zs = io.x,io.y
if xv then
Zr = gz % 2 == 0 and 0.68 or 0.92
Zs = 0.32 + 0.083 * gz
end
io.img.Visible = not xv or (gz ~= 2 and gz ~= 5)
io.img.Position = UDim2.fromScale(Zr+math.cos(xA)*0.042,Zs+math.sin(1.43*xA)*(xv and 0.035 or 0.09)+math.sin(2.1*xA)*0.026)
io.img.Rotation = math.cos(xA)*19 + (gz%2==0 and 21 or -21)
end
end
HI(0)
local HJ = false
pcall(function()
local function Zt()
HJ = wA.ReducedMotionEnabled
if HJ then HI(0) end
end
e.AddSignal(wA:GetPropertyChangedSignal('ReducedMotionEnabled'), Zt)
Zt()
end)
local aCV = game:GetService('RunService')
e.AddSignal(aCV.PreRender,function(Zu)
if h.Unloaded or not bg.Parent or not aCC.Root.Visible or not Hu.ContainerFrame.Visible then return end
if YR and not kr then
HH += math.min(Zu, 0.1)
if HH >= 0.16 then
HH = 0
HD += 1
Zl()
end
end
if HJ then return end
if bg.AbsolutePosition.Y + bg.AbsoluteSize.Y < Hu.ContainerFrame.AbsolutePosition.Y then return end
xy += math.min(Zu,0.08)
if xy-Zq >= 1/90 then
Zq = xy
HI(xy)
end
end)
return bg
end
return GT
end)()


function h:Window(y)
if h.CreatedWindow ~= nil then
error(ai('You cannot create more than one window.', 2), 2)
end
y = typeof(y) == 'table' and y or {}

h.RezHubLocked = true
h.VerifiedTick = true
local Zv = typeof(y.Title) == 'string' and y.Title or ''
if Zv == '' or not Zv:lower():find('rez', 1, true) then
y.Title = 'Rez Hub'
end
local aCW = typeof(y.SubTitle) == 'string' and y.SubTitle or ''
if not aCW:lower():find('rezhub', 1, true) then
y.SubTitle = 'discord.gg/rezhub'
end
y.AutoSocialTabs = true
y.MinSize = (typeof(y.MinSize) == 'Vector2' and {(y.MinSize)} or {(Vector2.new(eA.IsMobile and 320 or 470, eA.IsMobile and 240 or 380))})[1]
local nu, nv = eA.ResolveWindowSize(y.Size, y.MinSize)
if y.Resize == true then
nu = UDim2.fromOffset(h.Utilities:Resize(nu.X.Offset, nu.Y.Offset))
nv = Vector2.new(h.Utilities:Resize(nv.X, nv.Y))
nu, nv = eA.ResolveWindowSize(nu, nv)
end
y.Size = nu
y.MinSize = nv
h.MinimizeKey = ((typeof(y.MinimizeKey) == 'string' or typeof(y.MinimizeKey) == 'EnumItem' and y.MinimizeKey.EnumType == Enum.KeyCode) and {(y.MinimizeKey)} or {(Enum.KeyCode.LeftControl)})[1]
h.UseAcrylic = false
h.Acrylic = false
local as = e.LoadSettings()
if typeof(as.MenuFontSize) == 'number' then
e.SetFontSize(as.MenuFontSize, true)
elseif typeof(y.FontSize) == 'number' then
e.SetFontSize(y.FontSize, true)
end
if typeof(as.MenuFontFamily) == 'string' and as.MenuFontFamily ~= '' then
e.SetFontFamily(as.MenuFontFamily, true)
elseif typeof(y.FontFamily) == 'string' and y.FontFamily ~= '' then
e.SetFontFamily(y.FontFamily, true)
end
local aCX = (typeof(y.Theme) == 'string' and {(y.Theme)} or {'Vynixu'})[1]
h.Theme = (typeof(as.Theme) == 'string' and table.find(h.Themes, as.Theme)) and as.Theme or aCX
local aCY = eA.IsMobile and math.min(y.TabWidth or eA.Window.DefaultTabWidth, 100) or (y.TabWidth or 160)
local s = dL(rc.Window) {
Config = y,
Parent = mN,
Size = y.Size,
MinSize = y.MinSize,
Title = y.Title,
SubTitle = y.SubTitle or 'discord.gg/rezhub',
TabWidth = aCY,
Mobile = y.Mobile or {
GetIcon = function(aCZ)
return h.Utilities:GetIcon(aCZ and 'phosphor-eye' or 'phosphor-eye-slash')
end,
Size = UDim2.fromOffset(30, 30)
}
}
if typeof(as.LanguageMode) == 'string' and as.LanguageMode ~= '' then
e.Locale.Mode = as.LanguageMode
elseif typeof(y.Language) == 'string' and y.Language ~= '' then
e.Locale.Mode = y.Language
end
if as.AutoTranslate ~= nil then
e.Locale.AutoTranslate = as.AutoTranslate ~= false
elseif y.AutoTranslate ~= nil then
e.Locale.AutoTranslate = y.AutoTranslate ~= false
end
if e.Locale.Mode == 'Auto' and e.Locale.DetectedLang == nil then
e.DetectCountryLocaleAsync()
end
e.UpdateLocale()
mN.Name = 'RezHub_' .. tostring(y.Title or 'RezHub'):gsub('[^%w_%-]', '_')
h.CreatedWindow = s
h:SetTheme(h.Theme, true)

if typeof(as.WindowTransparency) == 'number' then
s:SetWindowTransparency(as.WindowTransparency, true)
elseif typeof(y.Transparency) == 'number' then
s:SetWindowTransparency(y.Transparency, true)
end

if typeof(as.BackgroundScaleMode) == 'string' then
s:SetBackgroundScale(as.BackgroundScaleMode, true)
end
if typeof(as.BackgroundTransparency) == 'number' then
s:SetBackgroundTransparency(as.BackgroundTransparency, true)
end
if typeof(as.BackgroundOverlay) == 'number' then
s:SetBackgroundOverlay(as.BackgroundOverlay, true)
end

if as.BackgroundSource ~= nil then
if as.BackgroundSource ~= '' then
s:SetBackgroundImage(as.BackgroundSource, {
ScaleMode = as.BackgroundScaleMode or s.BackgroundState.ScaleMode,
Transparency = as.BackgroundTransparency or s.BackgroundState.ImageTransparency,
Overlay = as.BackgroundOverlay or s.BackgroundState.OverlayTransparency,
Silent = true,
SkipSave = true
})
end
elseif typeof(y.Background) == 'table' then
s:SetBackgroundImage(y.Background.Image or y.Background.Asset or '', {
ScaleMode = y.Background.ScaleMode,
Transparency = y.Background.Transparency,
Overlay = y.Background.Overlay,
Silent = true,
SkipSave = true
})
end

if y.AutoSettingsTab ~= false then
local HK = s.TabManager:New(e.Translate('SettingsTab'), 'settings', s.TabHolder, {
IsSystem = true,
LayoutOrder = 999999,
LocaleKey = 'SettingsTab'
})
s.SettingsTab = HK

local aDa = {
vi = 'Tiếng Việt',
en = 'English'
}
local aDb = {'Auto', 'vi', 'en'}
local aDc = (e.Locale.Mode == 'Auto' or e.Locale.Mode == '' or e.Locale.Mode == nil) and 'Auto' or e.GetActiveLocale()

local kt = HK:AddSection(e.Translate('SettingsInterfaceSection'))
local xB = kt:AddDropdown('FluentBuiltInLanguage', {
Title = e.Translate('SettingsLanguageTitle'),
Description = e.Translate('SettingsLanguageDesc'),
Values = aDb,
Multi = false,
Default = aDc,
Displayer = function(HL)
if HL == 'Auto' then
return e.Translate('SettingsAutoLangOption')
end
return aDa[HL] or tostring(HL)
end,
Callback = function(aDd)
local Zw = aDd or 'Auto'
if Zw ~= e.Locale.Mode then
h:SetLanguage(Zw)
end
end
})

local Zx = kt:AddToggle('FluentBuiltInAutoTranslate', {
Title = e.Translate('SettingsAutoTranslateTitle'),
Description = e.Translate('SettingsAutoTranslateDesc'),
Default = e.Locale.AutoTranslate,
Callback = function(Zy)
if Zy ~= e.Locale.AutoTranslate then
h:SetAutoTranslate(Zy)
end
end
})

local HM = false
local xC = kt:AddDropdown('FluentBuiltInTheme', {
Title = e.Translate('SettingsThemeTitle'),
Description = e.Translate('SettingsThemeDesc'),
Values = h.Themes,
Multi = false,
Default = h.Theme,
Callback = function(HN)
if not HM and HN and HN ~= h.Theme then
h:SetTheme(HN)
end
end
})
e.AddSignal(h.ThemeChanged, function(Zz)
if xC.Value ~= Zz then
HM = true
xC:SetValue(Zz)
HM = false
end
end)

local ZA = kt:AddSlider('FluentBuiltInWinTrans', {
Title = e.Translate('SettingsWinTransTitle'),
Description = e.Translate('SettingsWinTransDesc'),
Default = s.BackgroundState.MenuTransparency or 0,
Min = 0,
Max = 0.85,
Rounding = 2,
Callback = function(ZB)
if math.abs((tonumber(ZB) or 0) - (s.BackgroundState.MenuTransparency or 0)) > 0.001 then
s:SetWindowTransparency(ZB)
end
end
})

local ZC = kt:AddSlider('FluentBuiltInFontSize', {
Title = e.Translate('SettingsFontSizeTitle'),
Description = e.Translate('SettingsFontSizeDesc'),
Default = e.FontSize or 14,
Min = 14,
Max = 20,
Rounding = 0,
Callback = function(aDe)
local ZD = math.clamp(math.floor((tonumber(aDe) or 14) + 0.5), 14, 20)
if ZD ~= e.FontSize then
h:SetFontSize(ZD)
end
end
})

local ZE = kt:AddDropdown('FluentBuiltInFontFamily', {
Title = e.Translate('SettingsFontFamilyTitle'),
Description = e.Translate('SettingsFontFamilyDesc'),
Values = e.FontPresetOrder,
Multi = false,
Default = e.FontFamily or 'Default',
Displayer = function(ZF)
local ZG = e.FontPresets and e.FontPresets[ZF]
return (ZG and ZG.Label) or tostring(ZF)
end,
Callback = function(aDf)
local ZH = aDf or 'Default'
if ZH ~= e.FontFamily then
h:SetFontFamily(ZH)
end
end
})

local gA = HK:AddSection(e.Translate('SettingsBackgroundSection'))
local nw = s.BackgroundState.Source or ''
local ip = gA:AddInput('FluentBuiltInBgInput', {
Title = e.Translate('SettingsBgInputTitle'),
Description = e.Translate('SettingsBgInputDesc'),
Default = nw,
Placeholder = e.Translate('SettingsBgInputPlaceholder'),
Finished = false,
Callback = function(aDg)
nw = tostring(aDg or '')
end
})

local ZI = gA:AddButton({
Title = e.Translate('SettingsBgApplyTitle'),
Description = e.Translate('SettingsBgApplyDesc'),
Callback = function()
s:SetBackgroundImage(nw)
end
})

local ZJ = gA:AddButton({
Title = e.Translate('SettingsBgResetTitle'),
Description = e.Translate('SettingsBgResetDesc'),
Callback = function()
nw = ''
ip:SetValue('')
s:ResetBackground()
end
})

local ku = nil
local function ZK()
local ZL = e.ListSavedBackgrounds()
if #ZL == 0 then
return {'__none__'}
end
return ZL
end

local iq = gA:AddDropdown('FluentBuiltInBgSaved', {
Title = e.Translate('SettingsBgSavedTitle'),
Description = e.Translate('SettingsBgSavedDesc'),
Values = ZK(),
Multi = false,
AllowNull = true,
Default = (typeof(s.BackgroundState.Source) == 'string' and table.find(e.ListSavedBackgrounds(), s.BackgroundState.Source)) and s.BackgroundState.Source or nil,
Displayer = function(ZM)
if ZM == '__none__' then
return e.Translate('SettingsBgNoSaved')
end
return e.FormatSavedBackgroundName(ZM)
end,
Callback = function(kv)
if not kv or kv == '__none__' then
ku = nil
return
end
ku = kv
nw = kv
ip:SetValue(kv)
if kv ~= s.BackgroundState.Source then
s:SetBackgroundImage(kv)
end
end
})

local function HO()
local ZN = ZK()
if ku and not table.find(ZN, ku) then
ku = nil
rawset(iq, 'Value', nil)
end
iq:SetValues(ZN)
iq:Display()
end
s._bgListListeners = s._bgListListeners or {}
s._bgListListeners[#s._bgListListeners + 1] = HO

local ZO = gA:AddButton({
Title = e.Translate('SettingsBgDeleteTitle'),
Description = e.Translate('SettingsBgDeleteDesc'),
Callback = function()
local xD = ku
if not xD or xD == '__none__' then
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleteEmpty'),
Duration = 3
}
return
end
local aDh = e.DeleteSavedBackground(xD)
if aDh then
if s.BackgroundState.Source == xD then
nw = ''
ip:SetValue('')
s:ResetBackground()
end
ku = nil
rawset(iq, 'Value', nil)
HO()
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleted'),
Duration = 3
}
else
HO()
end
end
})

local xE = gA:AddDropdown('FluentBuiltInBgScale', {
Title = e.Translate('SettingsBgScaleTitle'),
Description = e.Translate('SettingsBgScaleDesc'),
Values = {'Crop', 'Fit', 'Tile', 'Stretch'},
Multi = false,
Default = s.BackgroundState.ScaleMode or 'Crop',
Displayer = function(aDi)
return e.Translate('SettingsScale' .. tostring(aDi))
end,
Callback = function(aDj)
local ZP = aDj or 'Crop'
if ZP ~= s.BackgroundState.ScaleMode then
s:SetBackgroundScale(ZP)
end
end
})

local ZQ = gA:AddSlider('FluentBuiltInBgTrans', {
Title = e.Translate('SettingsBgTransTitle'),
Description = e.Translate('SettingsBgTransDesc'),
Default = s.BackgroundState.ImageTransparency,
Min = 0,
Max = 0.9,
Rounding = 2,
Callback = function(ZR)
if math.abs((tonumber(ZR) or 0) - (s.BackgroundState.ImageTransparency or 0)) > 0.001 then
s:SetBackgroundTransparency(ZR)
end
end
})

local ZS = gA:AddSlider('FluentBuiltInBgOverlay', {
Title = e.Translate('SettingsBgOverlayTitle'),
Description = e.Translate('SettingsBgOverlayDesc'),
Default = s.BackgroundState.OverlayTransparency,
Min = 0.05,
Max = 1,
Rounding = 2,
Callback = function(ZT)
if math.abs((tonumber(ZT) or 0.55) - (s.BackgroundState.OverlayTransparency or 0.55)) > 0.001 then
s:SetBackgroundOverlay(ZT)
end
end
})

local function aDk()
kt:SetTitle(e.Translate('SettingsInterfaceSection'))
xB:SetTitle(e.Translate('SettingsLanguageTitle'))
xB:SetDesc(e.Translate('SettingsLanguageDesc'))
xB:BuildDropdownList()
xB:Display()
Zx:SetTitle(e.Translate('SettingsAutoTranslateTitle'))
Zx:SetDesc(e.Translate('SettingsAutoTranslateDesc'))
xC:SetTitle(e.Translate('SettingsThemeTitle'))
xC:SetDesc(e.Translate('SettingsThemeDesc'))
ZA:SetTitle(e.Translate('SettingsWinTransTitle'))
ZA:SetDesc(e.Translate('SettingsWinTransDesc'))
ZC:SetTitle(e.Translate('SettingsFontSizeTitle'))
ZC:SetDesc(e.Translate('SettingsFontSizeDesc'))
ZE:SetTitle(e.Translate('SettingsFontFamilyTitle'))
ZE:SetDesc(e.Translate('SettingsFontFamilyDesc'))
gA:SetTitle(e.Translate('SettingsBackgroundSection'))
ip:SetTitle(e.Translate('SettingsBgInputTitle'))
ip:SetDesc(e.Translate('SettingsBgInputDesc'))
if ip.Instance and ip.Instance.Frame then
local ZU = ip.Instance.Frame:FindFirstChildWhichIsA('TextBox', true)
if ZU then
ZU.PlaceholderText = e.Translate('SettingsBgInputPlaceholder')
end
end
ZI:SetTitle(e.Translate('SettingsBgApplyTitle'))
ZI:SetDesc(e.Translate('SettingsBgApplyDesc'))
ZJ:SetTitle(e.Translate('SettingsBgResetTitle'))
ZJ:SetDesc(e.Translate('SettingsBgResetDesc'))
iq:SetTitle(e.Translate('SettingsBgSavedTitle'))
iq:SetDesc(e.Translate('SettingsBgSavedDesc'))
iq:BuildDropdownList()
iq:Display()
ZO:SetTitle(e.Translate('SettingsBgDeleteTitle'))
ZO:SetDesc(e.Translate('SettingsBgDeleteDesc'))
xE:SetTitle(e.Translate('SettingsBgScaleTitle'))
xE:SetDesc(e.Translate('SettingsBgScaleDesc'))
xE:BuildDropdownList()
xE:Display()
ZQ:SetTitle(e.Translate('SettingsBgTransTitle'))
ZQ:SetDesc(e.Translate('SettingsBgTransDesc'))
ZS:SetTitle(e.Translate('SettingsBgOverlayTitle'))
ZS:SetDesc(e.Translate('SettingsBgOverlayDesc'))
end
e.AddSignal(h.LanguageChanged, aDk)
end

if true then
local dj = typeof(y.Social) == 'table' and y.Social or {}
local HP = tostring(dj.DiscordUserId or '')
local HQ = (HP == '1513624002239795295' or HP == '1542784329703227425')
and HP or '1513624002239795295'
local ZV = tostring(dj.TikTok or '')
local rO = ZV:lower():find('rezhub', 1, true)
and ZV:gsub('(@rezhub)_official', '%1.official') or 'https://www.tiktok.com/@rezhub.official'
if typeof(y.Profile) == 'table' then
if dj.ProfileImage == nil and y.Profile.Image ~= nil then
dj.ProfileImage = y.Profile.Image
end
if dj.ProfileBackground == nil and y.Profile.Background ~= nil then
dj.ProfileBackground = y.Profile.Background
end
if dj.ProfileMonochrome == nil and y.Profile.Monochrome ~= nil then
dj.ProfileMonochrome = y.Profile.Monochrome
end
if dj.UnicodeMorphName == nil and y.Profile.UnicodeMorphName ~= nil then
dj.UnicodeMorphName = y.Profile.UnicodeMorphName
end
end
local xF = 'rezhub'
local xG = 'https://discord.gg/rezhub'
local HR = eA.IsMobile

local xH = s.TabManager:New(e.Translate('HomeTab'), 'house', s.TabHolder, {
IsSystem = true,
LayoutOrder = -2,
LocaleKey = 'HomeTab'
})
local xI = s.TabManager:New(e.Translate('InfoTab'), 'shield-check', s.TabHolder, {
IsSystem = true,
LayoutOrder = -1,
LocaleKey = 'InfoTab'
})
local aDl = xH
s.HomeTab = xH
s.InfoTab = xI
s.DiscordTab = xH

local function ZW(ZX, aDm)
local aDn = e.OpenExternalUrl(ZX)
h:Notify {
Title = aDm or 'Rez Hub',
Content = aDn and (e.Translate('CopiedPrefix') .. ': ' .. ZX) or e.Translate('ClipboardUnsupported'),
Duration = 3
}
end





local function aDo()
local aDp, aDq = e.OpenDiscordInvite(xF)
h:Notify {
Title = 'Discord',
Content = aDp and (e.Translate('DiscordOpeningNotice') .. ': ' .. aDq) or e.Translate('ClipboardUnsupported'),
Duration = 4
}
end

local aDr = true
local ZY = xI:AddSection('Rez Hub Official')
local aDs = HR and 34 or 40


local aDt = {
[1] = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
[2] = Font.new('rbxasset://fonts/families/Merriweather.json', Enum.FontWeight.Bold),
[3] = Font.new('rbxasset://fonts/families/FredokaOne.json', Enum.FontWeight.Regular),
[4] = Font.new('rbxasset://fonts/families/Bangers.json', Enum.FontWeight.Regular),
[5] = Font.new('rbxasset://fonts/families/Michroma.json', Enum.FontWeight.Regular),
[6] = Font.new('rbxasset://fonts/families/PressStart2P.json', Enum.FontWeight.Regular),
[7] = Font.new('rbxasset://fonts/families/PermanentMarker.json', Enum.FontWeight.Regular),
[8] = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Bold)
}

local xJ, HS, aDu = XN.owner(ZY.Container, HQ, ZW, aDt)
local xK = ZY:AddButton({
Title = 'TikTok • @rezhub.official',
Description = rO,
Avatar = '',
AvatarSize = aDs,
AccentColor = Color3.fromRGB(238, 29, 82),
Fallback = '♪',
Verified = false,
Callback = function()
ZW(rO, 'TikTok')
end
})

XN.player(xH, s, dj)
if dj.WindowPortrait == true then
dL(rc.KeySystem).AttachPortrait(s, dj)
end
local nx = aDl:AddBanner({
Title = 'Rez Hub Community',
Description = xG,
BannerHeight = HR and 96 or 124,
Avatar = '',
AvatarFallbackIcon = 'discord',
AvatarSize = HR and 54 or 64,
AvatarCorner = 16,
Verified = aDr,
Stats = {
{Text = '... ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = '... ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
},
ButtonText = e.Translate('JoinDiscordBtn') .. '  (' .. xG .. ')',
ButtonColor = Color3.fromRGB(88, 101, 242),
Callback = aDo
})

local HT, ZZ

local function aaa(ir)
if not ir then
return
end
ZZ = ir
local aDv = ir.name or 'Rez Hub Community'
local aDw = (ir.description and ir.description ~= '') and ir.description or xG
local aDx = {
{Text = e.FormatNumber(ir.online or 0) .. ' ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = e.FormatNumber(ir.members or 0) .. ' ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
}
nx:SetTitle(aDv)
nx:SetDesc(aDw)
nx:SetStats(aDx)

end
e.AddSignal(h.LanguageChanged, function()
local aDy = e.Translate('JoinDiscordBtn') .. '  (' .. xG .. ')'
nx:SetButtonText(aDy)

HS(HT)
aaa(ZZ)
end)

task.spawn(function()
while h.IntroPlaying do
task.wait(0.25)
end
task.wait(0.15)
local aab = e.FetchLanyardUser(HQ)
if h.Unloaded or not xJ.Parent then return end
HT = aab
HS(aab)
task.wait(0.2)
local ny = e.FetchDiscordInviteStats(xF)
if ny then
aaa(ny)
if ny.iconUrl then
nx:SetAvatar(ny.iconUrl, 'dc_srv_icon_' .. xF)
end
if ny.bannerUrl then
nx:SetBanner(ny.bannerUrl, 'dc_srv_banner_' .. xF)
end
end
task.wait(0.2)
local fA = e.FetchSocialProfileMeta(rO)
if fA then
if fA.title and fA.title ~= '' then
xK:SetTitle('TikTok • ' .. fA.title)
end
xK:SetDesc((fA.summary and fA.summary ~= '') and fA.summary or rO)
if fA.image and fA.image ~= '' then
xK:SetAvatar(fA.image, 'tt_av_rezhub')
end
else
xK:SetDesc(rO)
end

local HU = 0
while not h.Unloaded and xJ.Parent do
task.wait(1)
HU += 1
if h.Unloaded or not xJ.Parent then break end
if xI.ContainerFrame and xI.ContainerFrame.Visible and s.Root.Visible then
aDu()
if HU >= 15 then
HU = 0
local aac = e.FetchLanyardUser(HQ)
if xJ.Parent and not h.Unloaded then
HT = aac
HS(aac)
end
end
end
end
end)
end

task.defer(function()
if s.TabManager and s.TabManager.SelectedItem == nil then
if s.TabManager.UserTabs[1] then
s:SelectTab(1)
elseif s.HomeTab then
s.TabManager:SelectItem(1, s.HomeTab)
elseif s.InfoTab then
s.TabManager:SelectItem(1, s.InfoTab)
elseif s.SettingsTab then
s.TabManager:SelectItem(1, s.SettingsTab)
end
end
end)

if y.Intro ~= false then
local dS = typeof(y.Intro) == 'table' and y.Intro or {}
s.Root.Visible = false
if s.AcrylicPaint and s.AcrylicPaint.SetPaused then
s.AcrylicPaint.SetPaused(true)
end
local aDz = (typeof(dS.Title) == 'string' and dS.Title:lower():find('rez', 1, true)) and dS.Title or 'REZ HUB'
h:PlayIntro({
Title = aDz,
SoundId = dS.SoundId,
Volume = dS.Volume,
SkipChecks = dS.SkipChecks,
ManualReady = dS.ManualReady,
MinDuration = dS.MinDuration,
ShakeIntensity = dS.ShakeIntensity,
CameraShake = dS.CameraShake,
Quality = dS.Quality,
ReducedMotion = dS.ReducedMotion
}, function()
if s.Root and s.Root.Parent and not s.Minimized then
s.Root.Visible = true
if s.AcrylicPaint and s.AcrylicPaint.SetPaused then
s.AcrylicPaint.SetPaused(false)
end
s:PlayEntranceAnim(0.88, 1.038, 0)
end
end)
end
return s
end

function h:GetLocale()
return e.GetActiveLocale()
end

function h:GetLanguageMode()
return e.Locale.Mode
end

function h:SetLanguage(HV)
e.Locale.Mode = (typeof(HV) == 'string' and HV ~= '') and HV or 'Auto'
e.SaveSettings({LanguageMode = e.Locale.Mode})
e.UpdateLocale()
end

function h:SetAutoTranslate(aDA)
local aad = aDA ~= false
e.SaveSettings({AutoTranslate = aad})
e.SetAutoTranslate(aad)
end

function h:Translate(aDB, aDC)
return e.Translate(aDB, aDC)
end

function h:RegisterTranslations(aDD, aDE)
e.RegisterTranslations(aDD, aDE)
end

function h:SetAssetBaseUrl(aae)
if typeof(aae) == 'string' then
e.AssetBaseUrl = aae
table.clear(e.CustomIconCache)
end
end

function h:SetStatus(biB, biC) end
h.SetActivity = h.SetStatus
function h:ClearStatus() end

function h:AddWindow(aDF)
return h:Window(aDF)
end

function h:CreateWindow(aDG)
return h:Window(aDG)
end

function h:CreateKaitun(aDH)
return dL(rc.Kaitun).New(h, aDH)
end
h.Kaitun = h.CreateKaitun
h.AddKaitun = h.CreateKaitun

function h:CreateKeyWindow(aDI)
return dL(rc.KeySystem).New(h, aDI)
end
h.KeyWindow = h.CreateKeyWindow
h.AddKeyWindow = h.CreateKeyWindow
h.CreateKeySystem = h.CreateKeyWindow

do


local function aaf(xL, aDJ)
if typeof(xL) ~= 'table' or typeof(isfile) ~= 'function' then return nil end
local aag = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not aag then return nil end
local xM = {}
local aDK = aDJ or (typeof(shared) == 'table' and shared.RezLastUpdateScene)
for _, aah in ipairs(xL) do
if aah ~= aDK then table.insert(xM, aah) end
end
local rP = #xM > 0 and xM[math.random(1,#xM)] or xL[1]
if not rP then return nil end
if typeof(shared) == 'table' then shared.RezLastUpdateScene = rP end
local aai = aI.path('videos/scene-' .. rP)
return {
Key = rP, Poster = aai .. '.jpg', Video = aai .. '.webm', Asset = aI.asset or aag,
Size = {width=768, height=432},
Next = function(aDL) return aaf(xL, aDL or rP) end
}
end

function h:BuildBannerV4(aaj, aak)
local ap = {}
for aDM, aDN in pairs(typeof(aak) == 'table' and aak or {}) do
ap[aDM] = aDN
end
local aal = tonumber(game and game.PlaceId) or 0
local aam = (typeof(ap.Fallback) == 'string' and ap.Fallback ~= '') and ap.Fallback
or (aal > 0 and ('rbxthumb://type=GameThumbnail&id=' .. tostring(aal) .. '&w=768&h=432') or '')
ap.BannerHeight = ap.BannerHeight or 'Auto'
ap.PopoutHeight = ap.PopoutHeight or 'Auto'
ap.PopoutMode = ap.PopoutMode or 'SceneSync'
ap.PopoutOverlapHeader = false
ap.PopoutFocusX = ap.PopoutFocusX or 0.5
ap.PopoutFocusY = ap.PopoutFocusY or 0
ap.Animated = ap.Animated ~= false

if ap.LoopGallery == nil then ap.LoopGallery = {'1', '2', '3', '4'} end
local xN = aaf(ap.LoopGallery)
if xN then
ap.LoopScene = xN
ap.Banner = xN.Poster
ap.BackgroundFallback = aam
ap.BannerCacheKey = 'rez_video_' .. xN.Key
ap.PopoutMode = 'Standalone'
return aaj:CreateBanner(ap)
end

ap.Banner = aam
ap.Animated = false
return aaj:CreateBanner(ap)
end
end

function h:SetTheme(xO, aan)
if table.find(h.Themes, xO) then
h.Theme = xO
if h.CreatedWindow then
e.UpdateTheme(nil, not aan)
if not aan then
e.SaveSettings({Theme = xO})
end
end
h.ThemeChanged:Fire(xO)
end
end

function h:GetFontSize()
return e.FontSize or 14
end

function h:SetFontSize(aDO, aDP)
return e.SetFontSize(aDO, aDP)
end

function h:GetFontFamily()
return e.FontFamily or 'Default'
end

function h:SetFontFamily(aDQ, aDR)
return e.SetFontFamily(aDQ, aDR)
end

function h:Destroy()
if h.CreatedWindow then
h.Unloaded = true
h.Loaded = false
h.OnUnload:Fire(tick())
if h.UseAcrylic then
h.CreatedWindow.AcrylicPaint.Model:Destroy()
end
e.Disconnect()
for _, HW in next, h.Connections do
local aDS = typeof(HW)
if aDS == 'RBXScriptConnection' and HW.Connected then
HW:Disconnect()
end
end
local aao, is, HX = TweenInfo.new(0.6666666666666666, Enum.EasingStyle.Quint), {}, false

local function kw(aDT, aDU)
local aap = aDT:IsA(aDU)
if aap then
HX = true
end
return aap
end
for _, iu in next, h.GUI:GetDescendants() do
table.clear(is)
if kw(iu, 'GuiObject') then
is.BackgroundTransparency = 1
end
if kw(iu, 'ScrollingFrame') then
is.ScrollBarImageTransparency = 1
end
if kw(iu, 'TextLabel') or kw(iu, 'TextBox') then
is.TextStrokeTransparency = 1
is.TextTransparency = 1
end
if kw(iu, 'UIStroke') then
is.Transparency = 1
end
if kw(iu, 'ImageLabel') or kw(iu, 'ImageButton') then
is.ImageTransparency = 1
end
if HX then
HX = false
ayZ:Create(iu, aao, is):Play()
end
end
task.delay(aao.Time, function()
h.GUI:Destroy()
h.PostUnload:Fire(tick())
end)
end
end

function h:ToggleAcrylic(HY)
if h.CreatedWindow then
if h.UseAcrylic then
h.Acrylic = HY
h.CreatedWindow.AcrylicPaint.Model.Transparency = HY and 0.98 or 1
if HY then
Wp.Enable()
else
Wp.Disable()
end
end
end
end

function h:ToggleTransparency(aDV)
if h.CreatedWindow then
h.CreatedWindow.AcrylicPaint.Frame.Background.BackgroundTransparency = aDV and 0.35 or 0
end
end

function h:Notify(aDW)
return Wr:New(aDW)
end
return h
end)()
end,




[3] = function()
g(3)
return (function(...)
return {
Close = 'x',
Min = 'minus',
Max = 'maximize-2',
Restore = 'minimize-2'
}
end)()
end,




[4] = function()
local biD, aDX, HZ = g(4)
return (function(...)
local Ia = aDX.Parent.Parent
local aDY, nz, aaq = HZ(Ia.Packages.Flipper), HZ(Ia.Modules.Creator), HZ(Ia.Modules.Layout)
local nA, biE = nz.New, aDY.Spring.new
return function(biF, aDZ, Ib)
local eI = {}
Ib = Ib or false
eI.Title = nA('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = aaq.IsMobile and 12 or 14,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
TextYAlignment = Enum.TextYAlignment.Center,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ThemeTag = {TextColor3 = 'Text'}
})
eI.HoverFrame = nA('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Hover'}
}, {nA('UICorner', {CornerRadius = UDim.new(0, 4)})})
eI.Frame = nA('TextButton', {
Size = UDim2.new(0, 0, 0, aaq.IsMobile and 28 or 32),
Parent = aDZ,
ThemeTag = {BackgroundColor3 = 'DialogButton'}
}, {
nA('UICorner', {CornerRadius = UDim.new(0, 4)}),
nA('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = 0.65,
ThemeTag = {Color = 'DialogButtonBorder'}
}),
eI.HoverFrame,
eI.Title
})
local biG, xP = nz.SpringMotor(1, eI.HoverFrame, 'BackgroundTransparency', Ib)
nz.AddSignal(eI.Frame.MouseEnter, function()
xP(0.97)
end)
nz.AddSignal(eI.Frame.MouseLeave, function()
xP(1)
end)
nz.AddSignal(eI.Frame.MouseButton1Down, function()
xP(1)
end)
nz.AddSignal(eI.Frame.MouseButton1Up, function()
xP(0.97)
end)
return eI
end
end)()
end,




[5] = function()
local biH, aEa, rQ = g(5)
return (function(...)
local rR = aEa.Parent.Parent
local rS, aEb, dk, aar = rQ(rR.Modules.Creator), rQ(rR.Components.Button), rQ(rR.Modules.Layout), rQ(rR.Packages.Signal)
local eJ, nB = rS.New, {Window = nil}

function nB:Init(aEc)
nB.Window = aEc
return nB
end

function nB:Create()
local aj, Ic = {Buttons = 0, Closing = aar.new(), Closed = aar.new()}, rQ(rR)
aj.TintFrame = eJ('TextButton', {
Text = '',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 1,
ZIndex = 20,
Parent = nB.Window.Root
}, {eJ('UICorner', {CornerRadius = UDim.new(0, 8)})})
local biI, aas = rS.SpringMotor(1, aj.TintFrame, 'BackgroundTransparency', true)
local aEd, aEe, aat = dk.IsMobile and 24 or 40, dk.IsMobile and 16 or 40, dk.IsMobile and 48 or 70
aj.ButtonHolder = eJ('Frame', {
Size = UDim2.new(1, -aEd, 1, -aEe),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1
}, {
eJ('UIListLayout', {
Padding = UDim.new(0, dk.IsMobile and 8 or 10),
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
aj.ButtonHolderFrame = eJ('Frame', {
Size = UDim2.new(1, 0, 0, aat),
Position = UDim2.new(0, 0, 1, -aat),
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
eJ('Frame', {Size = UDim2.new(1, 0, 0, 1), ThemeTag = {BackgroundColor3 = 'DialogHolderLine'}}),
aj.ButtonHolder
})
aj.Title = eJ('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = 'Dialog',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = dk.IsMobile and 16 or 22,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(dk.IsMobile and 28 or 40), 0, dk.IsMobile and 18 or 22),
Position = UDim2.fromOffset(dk.IsMobile and 14 or 20, dk.IsMobile and 12 or 25),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
aj.Scale = eJ('UIScale', {Scale = 1})
local biJ, aau = rS.SpringMotor(1.1, aj.Scale, 'Scale')
aj.Root = eJ('CanvasGroup', {
Size = UDim2.fromOffset(dk.IsMobile and 240 or 300, dk.IsMobile and 126 or 165),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
GroupTransparency = 1,
Parent = aj.TintFrame,
ThemeTag = {BackgroundColor3 = 'Dialog'}
}, {
eJ('UICorner', {CornerRadius = UDim.new(0, 8)}),
eJ('UIStroke', {Transparency = 0.5, ThemeTag = {Color = 'DialogBorder'}}),
aj.Scale,
aj.Title,
aj.ButtonHolderFrame
})
local biK, aav = rS.SpringMotor(1, aj.Root, 'GroupTransparency')

function aj:Open()
Ic.DialogOpen = true
aj.Scale.Scale = 1.1
aas(0.75)
aav(0)
aau(1)
end

function aj:Close()
aj.Closing:Fire()
Ic.DialogOpen = false
aas(1)
aav(1)
aau(1.1)
aj.Root.UIStroke:Destroy()
task.wait(0.15)
aj.TintFrame:Destroy()
aj.Closed:Fire()
end

function aj:Button(Id, Ie)
aj.Buttons = aj.Buttons + 1
Id = Id or 'Button'
Ie = Ie or function() end
local If = aEb('', aj.ButtonHolder, true)
If.Title.Text = Id
for _, aaw in next, aj.ButtonHolder:GetChildren() do
if aaw:IsA'TextButton' then
aaw.Size = UDim2.new(1 / aj.Buttons, -((aj.Buttons - 1) * (dk.IsMobile and 8 or 10) / aj.Buttons), 0, dk.IsMobile and 28 or 32)
end
end
rS.AddSignal(If.Frame.MouseButton1Click, function()
Ic:SafeCallback(Ie)
pcall(function()
aj:Close()
end)
end)
return If
end
return aj
end
return nB
end)()
end,




[6] = function()
local biL, aEf, Ig = g(6)
return (function(...)
local xQ = aEf.Parent.Parent
local aU, ca = Ig(xQ.Modules.Creator), Ig(xQ.Modules.Layout)
local dl = aU.New
return function(Ih, Ii, aEg, aEh, dT)
local R = {CreatedAt = tick()}
dT = typeof(dT) == 'table' and dT or {}
local aEi = dT.LabelRightReserve or ca.Card.DefaultLabelRightReserve
R.TitleLabel = (dl('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = Ih,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = ca.Card.TitleTextSize,
TextXAlignment = dT.TitleAlignment or Enum.TextXAlignment.Left,
TextYAlignment = dT.AutoTitleHeight and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextWrapped = dT.AutoTitleHeight == true,
AutomaticSize = dT.AutoTitleHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
Size = UDim2.new(1, 0, 0, ca.Card.TitleHeight),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
}))
R.DescLabel = (dl('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = Ii,
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = ca.Card.DescTextSize,
TextWrapped = true,
TextXAlignment = dT.DescriptionAlignment or Enum.TextXAlignment.Left,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, ca.Card.DescHeight),
ThemeTag = {TextColor3 = 'SubText'}
}))
local aax = typeof(dT.Icon) == 'string' and dT.Icon ~= '' and dT.Icon or nil
local aay = nil
local Ij = ca.Card.LeftInset
if aax then
local Ik = ca.IsMobile and 14 or 16
local Il = Ik + (ca.IsMobile and 8 or 10)
local Im = dl('ImageLabel', {
Name = 'ElementIconImage',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(Ik, Ik),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ImageColor3 = Color3.fromRGB(115, 192, 255),
ThemeTag = {ImageColor3 = 'Accent'}
}, {
dl('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(185, 228, 255), Color3.fromRGB(255, 255, 255))
})
})
pcall(function()
local In = Ig(xQ.Modules.Icons)
if In and In.SetIcon then
In:SetIcon(Im, aax)
end
end)
aay = dl('Frame', {
Name = 'ElementIconSlot',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, ca.Card.LeftInset, 0.5, 0),
Size = UDim2.fromOffset(Il, Il),
BackgroundColor3 = Color3.fromRGB(28, 64, 118),
BackgroundTransparency = 0.78
}, {
dl('UICorner', {CornerRadius = UDim.new(0, 6)}),
dl('UIStroke', {Transparency = 0.52, Thickness = 1, Color = Color3.fromRGB(92, 174, 255), ThemeTag = {Color = 'Accent'}}),
Im
})
R.IconImage = Im
Ij += Il + (ca.IsMobile and 8 or 10)
end
R.LabelHolder = (dl('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Ij, 0),
Size = UDim2.new(1, -(Ij + aEi), 0, 0)
}, {
dl('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}),
dl('UIPadding', {
PaddingBottom = UDim.new(0, ca.Card.BottomInset),
PaddingTop = UDim.new(0, ca.Card.TopInset)
}),
R.TitleLabel,
R.DescLabel
}))
R.IconHolder = aay
R.Border = (dl('UIStroke', {
Transparency = 0.3,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = Color3.fromRGB(0, 0, 0),
ThemeTag = {Color = 'ElementBorder'}
}))
R.Frame = (dl('TextButton', {
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 0.82,
BackgroundColor3 = Color3.fromRGB(130, 130, 130),
Parent = aEg,
AutomaticSize = Enum.AutomaticSize.Y,
Text = '',
LayoutOrder = 7,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'}
}, {
dl('UICorner', {CornerRadius = UDim.new(0, ca.Card.Radius)}),
R.Border,
R.LabelHolder
}))
if R.IconHolder then
R.IconHolder.Parent = R.Frame
end

local xR, xS = Ih, Ii

function R:SetTitle(aaz)
if xR == aaz and R.TitleLabel.Text ~= '' then return end
xR = aaz
local aaA = aU.TranslateRaw(xR)
if R.TitleLabel.Text ~= aaA then
R.TitleLabel.Text = aaA
end
end

function R:SetDesc(rT)
if rT == nil then
rT = ''
end
if xS == rT then return end
xS = rT
local aaB = rT ~= ''
if R.DescLabel.Visible ~= aaB then
R.DescLabel.Visible = aaB
end
local aaC = aU.TranslateRaw(xS)
if R.DescLabel.Text ~= aaC then
R.DescLabel.Text = aaC
end
end

function R:Destroy()
R.Frame:Destroy()
end
aU.BindFont(R.TitleLabel, ca.Card.TitleTextSize, {
maxCap = 22,
onResize = function(aEj)
R.TitleLabel.Size = UDim2.new(1, 0, 0, math.max(ca.Card.TitleHeight, aEj + 3))
end
})
aU.BindFont(R.DescLabel, ca.Card.DescTextSize, {maxCap = 20})
aU.BindLocale(R.TitleLabel, 'Text', function()
return aU.TranslateRaw(xR)
end)
aU.BindLocale(R.DescLabel, 'Text', function()
return aU.TranslateRaw(xS)
end)
R:SetTitle(Ih)
R:SetDesc(Ii)
if aEh then
local _, biM, xT = xQ.Themes, aU.SpringMotor(aU.GetThemeProperty'ElementTransparency', R.Frame, 'BackgroundTransparency', false, true)
aU.AddSignal(R.Frame.MouseEnter, function()
xT(aU.GetThemeProperty'ElementTransparency' - aU.GetThemeProperty'HoverChange')
end)
aU.AddSignal(R.Frame.MouseLeave, function()
xT(aU.GetThemeProperty'ElementTransparency')
end)
aU.AddSignal(R.Frame.MouseButton1Down, function()
xT(aU.GetThemeProperty'ElementTransparency' + aU.GetThemeProperty'HoverChange')
end)
aU.AddSignal(R.Frame.MouseButton1Up, function()
xT(aU.GetThemeProperty'ElementTransparency' - aU.GetThemeProperty'HoverChange')
end)
end
return setmetatable(R, {
__newindex = function(aEk, xU, Io)
if xU == 'Title' then
R:SetTitle(Io)
elseif xU == 'Description' or xU == 'Desc' then
R:SetDesc(Io)
end
return rawset(aEk, xU, Io)
end
})
end
end)()
end,




[7] = function()
local biN, aaD, kx = g(7)
return (function(...)
local nC = aaD.Parent.Parent
local Ip, aaE, aEl, xV = kx(nC.Packages.Flipper), kx(nC.Modules.Creator), kx(nC.Modules.Acrylic), kx(nC.Modules.Layout)
local xW, biO, dU, aEm, rU = Ip.Spring.new, Ip.Instant.new, aaE.New, game:GetService'SoundService', {}

function rU:Init(aEn)
local rV = xV.Notification
rU.Holder = dU('Frame', {
Position = UDim2.new(1, -rV.Margin, 1, -rV.Margin),
Size = UDim2.new(0, rV.Width, 1, -rV.Margin),
AnchorPoint = Vector2.new(1, 1),
BackgroundTransparency = 1,
Parent = aEn
}, {
dU('UIListLayout', {
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
Padding = UDim.new(0, rV.ListPadding)
})
})
end

function rU:New(aK)
local ab, by = {Closed = false}, xV.Notification
aK.Title = aK.Title or 'Title'
aK.Content = aK.Content or 'Content'
aK.SubContent = aK.SubContent or ''
aK.Duration = aK.Duration or nil
aK.Buttons = aK.Buttons or {}
aK.Sound = aK.Sound or {}
aK.Sound.Parent = aEm
aK.Sound.PlayOnRemove = true
ab.AcrylicPaint = aEl.AcrylicPaint()
ab.Title = dU('TextLabel', {
Position = UDim2.new(0, by.TitleX, 0, by.TitleY),
Text = aK.Title,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextSize = by.TitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.new(1, -(by.TitleX + by.CloseSize + 8), 0, by.TitleTextSize),
TextWrapped = true,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
ab.ContentLabel = dU('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = aK.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = by.ContentTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
AutomaticSize = Enum.AutomaticSize.Y,
Size = UDim2.new(1, 0, 0, by.ContentTextSize),
BackgroundTransparency = 1,
TextWrapped = true,
ThemeTag = {TextColor3 = 'Text'}
})
ab.SubContentLabel = dU('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = aK.SubContent,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = by.ContentTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
AutomaticSize = Enum.AutomaticSize.Y,
Size = UDim2.new(1, 0, 0, by.ContentTextSize),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextWrapped = true,
ThemeTag = {TextColor3 = 'SubText'}
})
ab.LabelHolder = dU('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(by.TitleX, by.ContentY),
Size = UDim2.new(1, -(by.TitleX * 2), 0, 0)
}, {
dU('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, xV.IsMobile and 2 or 3)
}),
ab.ContentLabel,
ab.SubContentLabel
})
local aaF = dU('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(by.CloseIconSize, by.CloseIconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() kx(nC.Modules.Icons):SetIcon(aaF, kx(aaD.Parent.Assets).Close) end)
ab.CloseButton = dU('TextButton', {
Text = '',
Position = UDim2.new(1, -by.TitleX, 0, xV.IsMobile and 8 or 13),
Size = UDim2.fromOffset(by.CloseSize, by.CloseSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1
}, {aaF})
ab.Root = dU('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromScale(1, 0)}, {ab.AcrylicPaint.Frame, ab.Title, ab.CloseButton, ab.LabelHolder})
if aK.Content == '' then
ab.ContentLabel.Visible = false
end
if aK.SubContent == '' then
ab.SubContentLabel.Visible = false
end
ab.Holder = dU('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), Parent = rU.Holder}, {ab.Root})
local Iq = Ip.GroupMotor.new {Scale = 1, Offset = 60}
Iq:onStep(function(aaG)
ab.Root.Position = UDim2.new(aaG.Scale, aaG.Offset, 0, 0)
end)
aaE.AddSignal(ab.CloseButton.MouseButton1Click, function()
ab:Close()
end)

function ab:Open()
local aEo = ab.LabelHolder.AbsoluteSize.Y
ab.Holder.Size = UDim2.new(1, 0, 0, by.BaseHeight + aEo)
if aK.Sound.SoundId then
ab.Sound = dU('Sound', aK.Sound)
if not ab.Sound.IsLoaded then
ab.Sound.Loaded:Wait()
end
ab.Sound:Destroy()
ab.Sound = nil
end
Iq:setGoal {Scale = xW(0, {frequency = 5}), Offset = xW(0, {frequency = 5})}
end

function ab:Close()
if not ab.Closed then
ab.Closed = true
task.spawn(function()
Iq:setGoal {Scale = xW(1, {frequency = 5}), Offset = xW(60, {frequency = 5})}
task.wait(0.4)
if kx(nC).UseAcrylic then
ab.AcrylicPaint.Model:Destroy()
end
ab.Holder:Destroy()
end)
end
end
ab:Open()
if aK.Duration then
task.delay(aK.Duration, function()
ab:Close()
end)
end
return ab
end
return rU
end)()
end,




[8] = function()
local biP, aEp, aaH = g(8)
return (function(...)
local nD, aaI = game:GetService'TweenService', aEp.Parent.Parent
local iv, gB = aaH(aaI.Modules.Creator), aaH(aaI.Modules.Layout)
local eK = iv.New
return function(nE, aEq, iw, Ir, aEr)
local xX = typeof(nE) == 'table' and tostring(nE.Title or nE.Name or '') or tostring(nE or '')
local Is = typeof(nE) == 'table' and nE.Icon or aEr
Ir = math.max(tonumber(Ir) or 0, 0)
local ky = gB.Sidebar
local rW, rX, Y = Ir * ky.SectionIndent, ky.SectionBaseHeight, {Collapsed = false, TargetHeight = 0}
Y.Layout = eK('UIListLayout', {Padding = UDim.new(0, ky.SectionPadding)})
Y.Container = eK('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, rX),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {eK('UIPadding', {PaddingLeft = UDim.new(0, ky.SectionPadding)}), Y.Layout})
local xY = eK('ImageLabel', {
Size = UDim2.fromOffset(gB.Card.IconSize, gB.Card.IconSize),
Position = UDim2.new(1, -gB.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Rotation = 0,
ThemeTag = {ImageColor3 = 'Text'}
})
if iw and iw.Utilities and iw.Utilities.Icons then
pcall(function() iw.Utilities.Icons:SetIcon(xY, 'chevron-down') end)
end
local It = gB.IsMobile and 9 or 12
local Iu = gB.IsMobile and 13 or 15
local aaJ = typeof(Is) == 'string' and Is ~= ''
local xZ = nil
if aaJ then
xZ = eK('ImageLabel', {
Name = 'SectionIcon',
Size = UDim2.fromOffset(Iu, Iu),
Position = UDim2.new(0, It, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(115, 192, 255),
ThemeTag = {ImageColor3 = 'Accent'}
}, {
eK('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(185, 228, 255), Color3.fromRGB(255, 255, 255))
})
})
if iw and iw.Utilities and iw.Utilities.Icons then
pcall(function() iw.Utilities.Icons:SetIcon(xZ, Is) end)
end
end
local aaK = aaJ and (It + Iu + (gB.IsMobile and 6 or 8)) or It
Y.TitleLabel = eK('TextLabel', {
RichText = true,
Text = iv.TranslateRaw(xX),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = ky.SectionTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(aaK + (gB.IsMobile and 24 or 30)), 1, 0),
Position = UDim2.fromOffset(aaK, 0),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
iv.BindFont(Y.TitleLabel, ky.SectionTextSize, {maxCap = 19, deltaScale = 0.65})
iv.BindLocale(Y.TitleLabel, 'Text', function()
return iv.TranslateRaw(xX)
end)

function Y:SetTitle(aEs)
xX = aEs
Y.TitleLabel.Text = iv.TranslateRaw(xX)
end
local Iv = {
eK('UICorner', {CornerRadius = UDim.new(0, gB.Card.Radius)}),
eK('UIStroke', {Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}}),
Y.TitleLabel,
xY
}
if xZ then
Iv[#Iv + 1] = xZ
end
local aaL = eK('TextButton', {
Size = UDim2.new(1, 0, 0, ky.SectionHeaderHeight),
BackgroundTransparency = 0.88,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, Iv)
Y.Root = eK('Frame', {
BackgroundTransparency = 1,
Size = UDim2.new(1, -rW, 0, rX),
Position = UDim2.fromOffset(rW, 0),
LayoutOrder = 7,
Parent = aEq,
ClipsDescendants = true
}, {aaL, Y.Container})

local function aEt()
Y.TargetHeight = Y.Layout.AbsoluteContentSize.Y
if not Y.Collapsed then
Y.Container.Size = UDim2.new(1, 0, 0, Y.TargetHeight)
Y.Root.Size = UDim2.new(1, -rW, 0, Y.TargetHeight + rX)
end
end
iv.AddSignal(Y.Layout:GetPropertyChangedSignal'AbsoluteContentSize', aEt)

function Y:Toggle()
Y.Collapsed = not Y.Collapsed
local nF = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
if Y.Collapsed then
nD:Create(xY, nF, {Rotation = -90}):Play()
nD:Create(Y.Container, nF, {Size = UDim2.new(1, 0, 0, 0)}):Play()
nD:Create(Y.Root, nF, {Size = UDim2.new(1, -rW, 0, rX)}):Play()
else
nD:Create(xY, nF, {Rotation = 0}):Play()
nD:Create(Y.Container, nF, {Size = UDim2.new(1, 0, 0, Y.TargetHeight)}):Play()
nD:Create(Y.Root, nF, {Size = UDim2.new(1, -rW, 0, Y.TargetHeight + rX)}):Play()
end
end

function Y:Expand()
if Y.Collapsed then
Y:Toggle()
end
end

function Y:Collapse()
if not Y.Collapsed then
Y:Toggle()
end
end
iv.AddSignal(aaL.MouseButton1Click, function()
Y:Toggle()
end)
return Y
end
end)()
end,




[9] = function()
local biQ, aEu, rY = g(9)
return (function(...)
local rZ = aEu.Parent.Parent
local aaM, at, bo, Iw = rY(rZ.Packages.Flipper), rY(rZ.Modules.Creator), rY(rZ.Modules.Layout), game:GetService'TweenService'
local aL, aaN, biR, m = at.New, aaM.Spring.new, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Window = nil,
Tabs = {},
UserTabs = {},
SelectedTab = 0,
SelectedItem = nil,
TabCount = 0,
SearchQuery = '',
SearchVisibility = {}
}

local function aEv(aaO)
if typeof(aaO) ~= 'string' then
return ''
end
return (aaO:lower():gsub('^%s+', ''):gsub('%s+$', ''))
end

local function aaP(kz)
return kz:IsA'UIListLayout' or kz:IsA'UIPadding' or kz:IsA'UIGridLayout' or kz:IsA'UITableLayout' or kz:IsA'UIPageLayout' or kz:IsA'UIAspectRatioConstraint' or kz:IsA'UISizeConstraint'
end

local function kA(Ix, aEw)
return typeof(Ix) == 'string' and Ix ~= '' and string.find(string.lower(Ix), aEw, 1, true) ~= nil
end

local function aaQ(kB, ya)
if kB:IsA'TextLabel' or kB:IsA'TextButton' or kB:IsA'TextBox' then
if kA(kB.Text, ya) then
return true
end
end
if kB:IsA'TextBox' and kA(kB.PlaceholderText, ya) then
return true
end
for _, nG in next, kB:GetDescendants() do
if nG:IsA'TextLabel' or nG:IsA'TextButton' or nG:IsA'TextBox' then
if kA(nG.Text, ya) then
return true
end
end
if nG:IsA'TextBox' and kA(nG.PlaceholderText, ya) then
return true
end
end
return false
end

local function yb(aaR, Iy)
if aaR[Iy] == nil then
aaR[Iy] = Iy.Visible
end
end

local function aaS(sa, aEx)
if typeof(sa) ~= 'string' or sa == '' then
return nil
end
return sa:find'^rbxasset[://|id://]' == nil and aEx.Utilities:GetIcon(sa) or {Image = sa, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero}
end

local function aaT(aEy)
return aL('ScrollingFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Parent = aEy.ContainerHolder,
Visible = false,
BottomImage = 'rbxassetid://6889812791',
MidImage = 'rbxassetid://6889812721',
TopImage = 'rbxassetid://6276641225',
ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
ScrollBarImageTransparency = 0.95,
ScrollBarThickness = 3,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0),
ScrollingDirection = Enum.ScrollingDirection.Y
}, {
aL('UIListLayout', {Padding = UDim.new(0, bo.Page.ItemGap), SortOrder = Enum.SortOrder.LayoutOrder}),
aL('UIPadding', {
PaddingRight = UDim.new(0, bo.Page.PaddingRight),
PaddingLeft = UDim.new(0, bo.Page.PaddingLeft),
PaddingTop = UDim.new(0, bo.Page.PaddingTop),
PaddingBottom = UDim.new(0, bo.Page.PaddingBottom)
})
})
end

local function aaU(Iz)
local aaV = Iz.UIListLayout
at.AddSignal(aaV:GetPropertyChangedSignal'AbsoluteContentSize', function()
local aaW = UDim2.fromOffset(0, aaV.AbsoluteContentSize.Y + 2)
if Iz.CanvasSize ~= aaW then
Iz.CanvasSize = aaW
end
end)
end

local function IA(ix, aaX, aaY, aEz, aaZ)
function ix:Section(aEA, aEB)
local aba = ix.Type == 'Section' and ((ix.SectionDepth or 0) + 1) or 0
local gC, kC = {Type = 'Section', SectionDepth = aba}, rY(rZ.Components.Section)(aEA, aEz, aaY, aba, aEB)
gC.Container = kC.Container
gC.ScrollFrame = aaZ
gC.Toggle = function()
kC:Toggle()
end
gC.Expand = function()
kC:Expand()
end
gC.Collapse = function()
kC:Collapse()
end
gC.SetTitle = function(_, aEC)
kC:SetTitle(aEC)
end
ix.Container = kC.Container
IA(gC, aaX, aaY, kC.Container, aaZ)
setmetatable(gC, aaX)
return gC
end
ix.CreateSection = ix.Section
ix.AddSection = ix.Section
end

local function abb()
for _, abc in next, m.Tabs do
abc.ContainerFrame.Visible = false
for _, aED in next, abc.SubTabs do
aED.ContainerFrame.Visible = false
end
end
end

local function nH(dm)
local sb, yc = dm.SubTabCount > 0 and (dm.Expanded or dm.SearchExpanded), 0
dm.Chevron.Visible = dm.SubTabCount > 0
dm.DropdownHitbox.Visible = dm.SubTabCount > 0
dm.Chevron.Rotation = sb and 0 or -90
local IB = 0
for _, yd in next, dm.SubTabs do
local IC = m.SearchQuery == '' or yd.SearchVisible ~= false
yd.Root.Visible = sb and IC
yd.Frame.Visible = sb and IC
if sb and IC then
IB += 1
yc += yd.Root.Size.Y.Offset
end
end
if IB > 1 then
yc += dm.SubTabLayout.Padding.Offset * (IB - 1)
end
dm.SubTabHolder.Visible = sb
dm.SubTabHolder.Size = UDim2.new(1, 0, 0, yc)
dm.Root.Size = UDim2.new(1, 0, 0, bo.Sidebar.TabHeight + yc)
end

local function sc(cb)
local nI, ye, yf, ID = cb.SubTabCount > 0 and (cb.Expanded or cb.SearchExpanded), TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), 0, 0
cb.Chevron.Visible = cb.SubTabCount > 0
cb.DropdownHitbox.Visible = cb.SubTabCount > 0
for _, yg in next, cb.SubTabs do
local IE = m.SearchQuery == '' or yg.SearchVisible ~= false
yg.Root.Visible = nI and IE
yg.Frame.Visible = nI and IE
if nI and IE then
ID += 1
yf += yg.Root.Size.Y.Offset
end
end
if ID > 1 then
yf += cb.SubTabLayout.Padding.Offset * (ID - 1)
end
if nI then
cb.SubTabHolder.Visible = true
end
Iw:Create(cb.Chevron, ye, {Rotation = nI and 0 or -90}):Play()
Iw:Create(cb.SubTabHolder, ye, {Size = UDim2.new(1, 0, 0, yf)}):Play()
Iw:Create(cb.Root, ye, {Size = UDim2.new(1, 0, 0, bo.Sidebar.TabHeight + yf)}):Play()
if not nI then
task.delay(ye.Time, function()
if not cb.Expanded and not cb.SearchExpanded then
cb.SubTabHolder.Visible = false
end
end)
end
end

local function aEE(IF, aEF, aEG)
if kA(IF.Name, aEF) or aEG then
return IF
end
for _, abd in next, IF.SubTabs do
if abd.SearchVisible then
return abd
end
end
return nil
end

local function abe(abf, aEH, yh, aEI, biS)
abf.Shadow = aL('Frame', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1,
Visible = false,
ZIndex = 1,
Parent = aEH
}, {aL('UICorner', {CornerRadius = aEI})})
yh.ZIndex = 2
for _, IG in next, yh:GetDescendants() do
if IG:IsA'GuiObject' then
IG.ZIndex = math.max(IG.ZIndex, 3)
end
end
abf.SetElevation = function(biT)
if yh.Position ~= UDim2.fromOffset(0, 0) then
yh.Position = UDim2.fromOffset(0, 0)
end
end
end

function m:Init(aEJ)
m.Window = aEJ
return m
end

function m:GetCurrentTabPos()
if not m.SelectedItem or not m.SelectedItem.Frame then
return 0
end
local aEK, aEL = m.Window.TabHolder.AbsolutePosition.Y, m.SelectedItem.Frame.AbsolutePosition.Y
return aEL - aEK
end

function m:RestoreSearch()
for yi, aEM in next, m.SearchVisibility do
if typeof(yi) == 'Instance' and yi.Parent and yi:IsA'GuiObject' then
yi.Visible = aEM
end
end
for _, yj in next, m.Tabs do
yj.SearchExpanded = false
yj.Root.Visible = true
for _, aEN in next, yj.SubTabs do
aEN.SearchVisible = nil
end
nH(yj)
end
table.clear(m.SearchVisibility)
end

function m:SelectItem(abg, bN)
local dV, dW = m.Window, m.Tabs[abg]
if not dW or not bN or not bN.Frame or bN.Frame.Visible == false then
return
end
if m.SelectedItem == bN and bN.ContainerFrame and bN.ContainerFrame.Visible then
return
end
local iy = m._prevTab
local gD = m._prevItem
m.SelectedTab = abg
m.SelectedItem = bN
m._prevTab = dW
m._prevItem = bN

if iy or gD then
if gD and gD ~= bN and gD ~= dW then
if gD.SetTransparency then gD.SetTransparency(0.99) end
if gD.SetElevation then gD.SetElevation(false) end
gD.Selected = false
end
if iy and iy ~= dW then
if iy.SetTransparency then iy.SetTransparency(0.97) end
if iy.SetElevation then iy.SetElevation(false) end
iy.Selected = false
end
else
for _, yk in next, m.Tabs do
yk.SetTransparency(0.97)
yk.SetElevation(false)
yk.Selected = false
for _, IH in next, yk.SubTabs do
IH.SetTransparency(0.99)
IH.SetElevation(false)
IH.Selected = false
end
end
end

if bN.Type == 'SubTab' then
dW.SetTransparency(0.84)
dW.SetElevation(false)
dW.Selected = true
bN.SetTransparency(0.72)
bN.SetElevation(true)
bN.Selected = true
dW.Expanded = true
nH(dW)
else
dW.SetTransparency(0.8)
dW.SetElevation(true)
dW.Selected = true
end
dV.TabDisplay.Text = bN.Name
m._animSeq = (m._animSeq or 0) + 1
dV.SelectorPosMotor:setGoal(aaN(m:GetCurrentTabPos(), {frequency = 9, dampingRatio = 1}))

if m._activeContainer and m._activeContainer ~= bN.ContainerFrame then
m._activeContainer.Visible = false
elseif not m._activeContainer then
abb()
end
bN.ContainerFrame.Visible = true
m._activeContainer = bN.ContainerFrame
if dV.ContainerAnim then
dV.ContainerAnim.Visible = false
end
if dV.ContainerHolder and dV.ContainerHolder.Parent ~= dV.ContainerCanvas then
dV.ContainerHolder.Parent = dV.ContainerCanvas
end
if dV.ContainerPosMotor then
dV.ContainerPosMotor:setGoal(aaM.Instant.new(6))
dV.ContainerPosMotor:setGoal(aaN(0, {frequency = 14, dampingRatio = 1}))
end
end

function m:SelectTab(II)
local IJ = m.UserTabs[II] or m.Tabs[II]
if IJ then
local abh = II
for aEO, aEP in next, m.Tabs do
if aEP == IJ then
abh = aEO
break
end
end
m:SelectItem(abh, IJ)
end
end

function m:ApplySearch(gE)
gE = aEv(gE)
m.SearchQuery = gE
if gE == '' then
m:RestoreSearch()
if m.SelectedItem and m.SelectedItem.Frame and m.SelectedItem.Frame.Visible then
m.Window.TabDisplay.Text = m.SelectedItem.Name
elseif m.UserTabs[1] or m.Tabs[1] then
m:SelectTab(1)
end
return
end
local IK, sd = false
for aEQ = 1, m.TabCount do
local dX, yl, ym = m.Tabs[aEQ], false, false
for _, se in next, dX.ContainerFrame:GetChildren() do
if se:IsA'GuiObject' and not aaP(se) then
local abi = aaQ(se, gE)
yb(m.SearchVisibility, se)
se.Visible = abi
yl = yl or abi
end
end
for _, sf in next, dX.SubTabs do
local IL = false
for _, sg in next, sf.ContainerFrame:GetChildren() do
if sg:IsA'GuiObject' and not aaP(sg) then
local abj = aaQ(sg, gE)
yb(m.SearchVisibility, sg)
sg.Visible = abj
IL = IL or abj
end
end
sf.SearchVisible = kA(sf.Name, gE) or IL
ym = ym or sf.SearchVisible
yb(m.SearchVisibility, sf.Root)
end
local abk = kA(dX.Name, gE) or yl or ym
yb(m.SearchVisibility, dX.Frame)
dX.Frame.Visible = abk
dX.Root.Visible = abk
dX.SearchExpanded = ym
nH(dX)
if not sd then
sd = aEE(dX, gE, yl)
end
if m.SelectedItem == dX and dX.Frame.Visible then
IK = true
else
for _, abl in next, dX.SubTabs do
if m.SelectedItem == abl and abl.Root.Visible then
IK = true
end
end
end
end
if not sd then
abb()
m.Window.TabDisplay.Text = at.Translate('NoResults')
return
end
if not IK then
for abm, IM in next, m.Tabs do
if sd == IM then
m:SelectItem(abm, IM)
return
end
for _, abn in next, IM.SubTabs do
if sd == abn then
m:SelectItem(abm, abn)
return
end
end
end
end
end

function m:New(aER, aES, aET, nJ)
local nK, iz, bE = rY(rZ), m.Window, bo.Sidebar
local yn, dn = nK.Elements, aaS(aES, nK)
nJ = typeof(nJ) == 'table' and nJ or {}
local IN = nJ.IsSystem == true
local IO = nJ.LocaleKey
m.TabCount = m.TabCount + 1
local nL = m.TabCount
local abo = aER
local abp = IO and at.Translate(IO) or at.TranslateRaw(abo)
local k = {
Selected = false,
Expanded = false,
SearchExpanded = false,
RawName = abo,
LocaleKey = IO,
Name = abp,
IsSystem = IN,
Type = 'Tab',
SubTabs = {},
SubTabCount = 0
}
if not IN then
m.UserTabs[#m.UserTabs + 1] = k
end
local aEU = nJ.LayoutOrder or (IN and 999999 or #m.UserTabs)
k.Root = aL('Frame', {
Size = UDim2.new(1, 0, 0, bE.TabHeight),
BackgroundTransparency = 1,
Parent = aET,
LayoutOrder = aEU,
ClipsDescendants = true
})
k.TitleLabel = aL('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = dn ~= nil and UDim2.new(0, bo.IsMobile and 26 or 38, 0.5, 0) or UDim2.new(0, bo.IsMobile and 8 or 14, 0.5, 0),
Text = abp,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bE.TabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bo.IsMobile and -36 or -54, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'Text'}
})
at.BindFont(k.TitleLabel, bE.TabTextSize, {maxCap = 17, deltaScale = 0.5})
at.BindLocale(k.TitleLabel, 'Text', function()
local IP = k.LocaleKey and at.Translate(k.LocaleKey) or at.TranslateRaw(k.RawName)
k.Name = IP
if m.SelectedItem == k and m.SearchQuery == '' and iz and iz.TabDisplay then
iz.TabDisplay.Text = IP
end
return IP
end)
k.Frame = aL('TextButton', {
Size = UDim2.new(1, 0, 0, bE.TabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.97,
Parent = k.Root,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
aL('UICorner', {CornerRadius = UDim.new(0, bE.TabCorner)}),
aL('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
k.TitleLabel,
aL('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bE.TabIconSize, bE.TabIconSize),
Position = UDim2.new(0, bo.IsMobile and 8 or 12, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = dn and dn.ImageRectOffset or Vector2.zero,
ImageRectSize = dn and dn.ImageRectSize or Vector2.zero,
Image = dn and dn.Image or nil,
ImageColor3 = (dn and dn.Colored) and Color3.new(1, 1, 1) or Color3.fromRGB(115, 192, 255),
ZIndex = 3,
ThemeTag = if dn and dn.Colored then nil else {ImageColor3 = 'Accent'}
}, (dn and dn.Colored) and {} or {
aL('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(190, 232, 255), Color3.fromRGB(255, 255, 255))
})
})
})
abe(k, k.Root, k.Frame, UDim.new(0, bE.TabCorner), 0.86)
local abq = bo.IsMobile and 12 or 14
k.Chevron = aL('ImageLabel', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -(bo.IsMobile and 8 or 12), 0.5, 0),
Size = UDim2.fromOffset(abq, abq),
BackgroundTransparency = 1,
Visible = false,
Rotation = -90,
ZIndex = 3,
Parent = k.Frame,
ThemeTag = {ImageColor3 = 'SubText'}
})
nK.Utilities.Icons:SetIcon(k.Chevron, 'chevron-down')
local abr = bo.IsMobile and 24 or 32
k.DropdownHitbox = aL('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.fromOffset(abr, abr),
BackgroundTransparency = 1,
Text = '',
Visible = false,
ZIndex = 4,
Parent = k.Frame
})
k.SubTabLayout = aL('UIListLayout', {Padding = UDim.new(0, bo.IsMobile and 2 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
k.SubTabHolder = aL('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, bE.TabHeight),
BackgroundTransparency = 1,
Visible = false,
Parent = k.Root,
ClipsDescendants = true
}, {aL('UIPadding', {PaddingLeft = UDim.new(0, bE.SubTabIndent)}), k.SubTabLayout})
at.AddSignal(k.SubTabLayout:GetPropertyChangedSignal'AbsoluteContentSize', function()
nH(k)
end)
k.ContainerFrame = aaT(iz)
aaU(k.ContainerFrame)
k.Motor, k.SetTransparency = at.SpringMotor(0.97, k.Frame, 'BackgroundTransparency')

function k:ToggleSubTabs()
if k.SubTabCount == 0 then
return
end
if k.Expanded and m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nL, k)
end
k.Expanded = not k.Expanded
sc(k)
end

function k:ExpandSubTabs()
if k.SubTabCount == 0 or k.Expanded then
return
end
k.Expanded = true
sc(k)
end

function k:CollapseSubTabs()
if not k.Expanded then
return
end
if m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nL, k)
end
k.Expanded = false
sc(k)
end
at.AddSignal(k.Frame.MouseEnter, function()
k.SetTransparency(k.Selected and 0.72 or 0.9)
end)
at.AddSignal(k.Frame.MouseLeave, function()
k.SetTransparency(k.Selected and 0.8 or 0.97)
end)
at.AddSignal(k.Frame.MouseButton1Down, function()
k.SetTransparency(0.66)
end)
at.AddSignal(k.Frame.MouseButton1Up, function()
if k.Selected and m.SelectedItem ~= k then
k.SetTransparency(0.86)
else
k.SetTransparency(k.Selected and 0.72 or 0.9)
end
end)
at.AddSignal(k.Frame.MouseButton1Click, function()
m:SelectItem(nL, k)
end)
at.AddSignal(k.DropdownHitbox.MouseButton1Click, function()
k:ToggleSubTabs()
end)
m.Tabs[nL] = k
k.Container = k.ContainerFrame
k.ScrollFrame = k.ContainerFrame
IA(k, yn, nK, k.ContainerFrame, k.ContainerFrame)

function k:SubTab(yo)
assert(typeof(yo) == 'table', 'SubTab - Missing config table')
assert(yo.Title, 'SubTab - Missing Title')
k.SubTabCount = k.SubTabCount + 1
local abs = yo.Title
local abt, iA, P = k.SubTabCount, aaS(yo.Icon, nK), {RawName = abs, Name = at.TranslateRaw(abs), Type = 'SubTab', ParentTab = k, SearchVisible = nil}
P.Root = aL('Frame', {
Size = UDim2.new(1, 0, 0, bE.SubTabHeight),
BackgroundTransparency = 1,
Parent = k.SubTabHolder,
Visible = false,
LayoutOrder = abt
})
P.TitleLabel = aL('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = iA ~= nil and UDim2.new(0, bo.IsMobile and 24 or 34, 0.5, 0) or UDim2.new(0, bo.IsMobile and 8 or 14, 0.5, 0),
Text = P.Name,
RichText = true,
TextColor3 = Color3.fromRGB(220, 220, 220),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = bE.SubTabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bo.IsMobile and -26 or -34, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'SubText'}
})
at.BindFont(P.TitleLabel, bE.SubTabTextSize, {maxCap = 15, deltaScale = 0.5})
at.BindLocale(P.TitleLabel, 'Text', function()
local IQ = at.TranslateRaw(P.RawName)
P.Name = IQ
if m.SelectedItem == P and m.SearchQuery == '' and iz and iz.TabDisplay then
iz.TabDisplay.Text = IQ
end
return IQ
end)
P.Frame = aL('TextButton', {
Size = UDim2.new(1, 0, 0, bE.SubTabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.99,
Parent = P.Root,
Visible = false,
ThemeTag = {BackgroundColor3 = 'Tab'},
Text = ''
}, {
aL('UICorner', {CornerRadius = UDim.new(0, bE.SubTabCorner)}),
aL('UIStroke', {Transparency = 0.55, ThemeTag = {Color = 'InElementBorder'}}),
P.TitleLabel,
aL('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bE.SubTabIconSize, bE.SubTabIconSize),
Position = UDim2.new(0, bo.IsMobile and 8 or 14, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = iA and iA.ImageRectOffset or Vector2.zero,
ImageRectSize = iA and iA.ImageRectSize or Vector2.zero,
Image = iA and iA.Image or nil,
Visible = iA ~= nil,
ZIndex = 3,
ThemeTag = {ImageColor3 = 'SubText'}
})
})
abe(P, P.Root, P.Frame, UDim.new(0, bE.SubTabCorner), 0.9)
P.ContainerFrame = aaT(iz)
aaU(P.ContainerFrame)
P.Motor, P.SetTransparency = at.SpringMotor(0.99, P.Frame, 'BackgroundTransparency')
at.AddSignal(P.Frame.MouseEnter, function()
P.SetTransparency(P.Selected and 0.72 or 0.9)
end)
at.AddSignal(P.Frame.MouseLeave, function()
P.SetTransparency(P.Selected and 0.8 or 0.99)
end)
at.AddSignal(P.Frame.MouseButton1Down, function()
P.SetTransparency(0.68)
end)
at.AddSignal(P.Frame.MouseButton1Up, function()
P.SetTransparency(P.Selected and 0.72 or 0.9)
end)
at.AddSignal(P.Frame.MouseButton1Click, function()
k.Expanded = true
sc(k)
m:SelectItem(nL, P)
end)

function P:Select()
k.Expanded = true
sc(k)
m:SelectItem(nL, P)
end
P.Container = P.ContainerFrame
P.ScrollFrame = P.ContainerFrame
IA(P, yn, nK, P.ContainerFrame, P.ContainerFrame)
setmetatable(P, yn)
k.SubTabs[abt] = P
nH(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return P
end
k.CreateSubTab = k.SubTab
k.AddSubTab = k.SubTab
setmetatable(k, yn)
nH(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return k
end
return m
end)()
end,




[10] = function()
local biU, aEV, IR = g(10)
return (function(...)
local aEW, IS = game:GetService'TextService', aEV.Parent.Parent
local biV, gF, sh = IR(IS.Packages.Flipper), IR(IS.Modules.Creator), IR(IS.Modules.Layout)
local nM = gF.New
return function(aEX, dY)
local ag, iB, IT = {}, sh.IsMobile and 6 or 10, sh.IsMobile and -3 or -5
dY = dY or false
ag.Input = nM('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = sh.Card.ControlTextSize,
TextWrapped = false,
MultiLine = false,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(4, 0),
ThemeTag = {TextColor3 = 'Text', PlaceholderColor3 = 'SubText'}
})
ag.Container = nM('Frame', {
BackgroundTransparency = 1,
ClipsDescendants = true,
Position = UDim2.new(0, iB, 0, 0),
Size = UDim2.new(1, -(iB * 2), 1, 0)
}, {ag.Input})
ag.Indicator = nM('Frame', {
Size = UDim2.new(1, -(iB * 2), 0, 2),
Position = UDim2.new(0, iB, 1, IT),
AnchorPoint = Vector2.new(0, 1),
BackgroundTransparency = dY and 1 or 0.4,
ThemeTag = {BackgroundColor3 = dY and 'InputIndicator' or 'DialogInputLine'}
})
ag.Frame = nM('Frame', {
Size = UDim2.new(0, 0, 0, sh.Card.ControlHeight),
BackgroundTransparency = dY and 0.8 or 0.08,
Parent = aEX,
ThemeTag = {BackgroundColor3 = dY and 'Input' or 'DialogInput'}
}, {
nM('UICorner', {CornerRadius = UDim.new(0, sh.Card.Radius)}),
nM('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = dY and 0.35 or 0.45,
ThemeTag = {Color = dY and 'InElementBorder' or 'DialogButtonBorder'}
}),
ag.Indicator,
ag.Container
})

local function si()
local nN, IU = 2, ag.Container.AbsoluteSize.X
if not ag.Input:IsFocused() or ag.Input.TextBounds.X <= IU - 2 * nN then
ag.Input.Position = UDim2.new(0, nN, 0, 0)
else
local abu = ag.Input.CursorPosition
if abu ~= -1 then
local aEY = string.sub(ag.Input.Text, 1, abu - 1)
local IV = aEW:GetTextSize(aEY, ag.Input.TextSize, ag.Input.Font, Vector2.new(math.huge, math.huge)).X
local abv = ag.Input.Position.X.Offset + IV
if abv < nN then
ag.Input.Position = UDim2.fromOffset(nN - IV, 0)
elseif abv > IU - nN - 1 then
ag.Input.Position = UDim2.fromOffset(IU - IV - nN - 1, 0)
end
end
end
end
task.spawn(si)
gF.AddSignal(ag.Input:GetPropertyChangedSignal'Text', si)
gF.AddSignal(ag.Input:GetPropertyChangedSignal'CursorPosition', si)
gF.AddSignal(ag.Input.Focused, function()
si()
ag.Indicator.Size = UDim2.new(1, -(iB * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, iB, 1, IT)
ag.Indicator.BackgroundTransparency = 0
gF.OverrideTag(ag.Frame, {BackgroundColor3 = dY and 'InputFocused' or 'DialogHolder'})
gF.OverrideTag(ag.Indicator, {BackgroundColor3 = 'Accent'})
end)
gF.AddSignal(ag.Input.FocusLost, function()
si()
ag.Indicator.Size = UDim2.new(1, -(iB * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, iB, 1, IT)
ag.Indicator.BackgroundTransparency = dY and 1 or 0.4
gF.OverrideTag(ag.Frame, {BackgroundColor3 = dY and 'Input' or 'DialogInput'})
gF.OverrideTag(ag.Indicator, {BackgroundColor3 = dY and 'InputIndicator' or 'DialogInputLine'})
end)
return ag
end
end)()
end,




[11] = function()
local biW, aEZ, IW = g(11)
return (function(...)
local IX = aEZ.Parent.Parent
local gG, IY = IW(IX.Modules.Creator), IW(IX.Modules.Layout)
local dZ, sj = gG.New, gG.AddSignal
return function(eL)
local bz, nO, bF = {}, IW(IX), IY.TitleBar

local function IZ(sk, aFa, aFb, aFc, aFd)
local ea = {Callback = aFd or function() end, OnDebounce = false}
local abw = dZ('ImageLabel', {
Image = typeof(sk) == 'table' and sk.Image or '',
Size = UDim2.fromOffset(bF.IconSize, bF.IconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Name = 'Icon',
ThemeTag = {ImageColor3 = 'Text'}
})
if typeof(sk) == 'string' and sk ~= '' then
pcall(function() nO.Utilities.Icons:SetIcon(abw, sk) end)
end
ea.Frame = dZ('TextButton', {
Size = UDim2.fromOffset(bF.ButtonSize, bF.ButtonSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 0.9,
Parent = aFb,
Position = aFa,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
dZ('UICorner', {CornerRadius = UDim.new(0, bF.ButtonCorner)}),
dZ('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
abw
})
local biX, yp = gG.SpringMotor(0.9, ea.Frame, 'BackgroundTransparency')
sj(ea.Frame.MouseEnter, function()
yp(0.82)
end)
sj(ea.Frame.MouseLeave, function()
yp(0.9, true)
end)
sj(ea.Frame.MouseButton1Down, function()
yp(0.72)
end)
sj(ea.Frame.MouseButton1Up, function()
yp(0.82)
end)
sj(ea.Frame.MouseButton1Click, function(...)
if not ea.OnDebounce then
ea.OnDebounce = true
task.delay(aFc, rawset, ea, 'OnDebounce', false)
ea.Callback(...)
end
end)
return ea
end
bz.Frame = dZ('Frame', {Size = UDim2.new(1, 0, 0, bF.Height), BackgroundTransparency = 1, Parent = eL.Parent}, {
dZ('Frame', {
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})
bz.TitleHolder = dZ('Frame', {
Size = UDim2.new(1, -bF.TitleRightReserve, 1, 0),
Parent = bz.Frame,
Position = UDim2.new(0, bF.TitleLeft, 0, 0),
ClipsDescendants = true,
BackgroundTransparency = 1
}, {
dZ('UIListLayout', {
Padding = UDim.new(0, IY.IsMobile and 5 or 6),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local abx = IY.IsMobile and 18 or 24
local aFe = eL.Logo ~= false
bz.Logo = dZ('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(abx, abx),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ResampleMode = Enum.ResamplerMode.Default,
Image = '',
Visible = false,
Parent = bz.TitleHolder
}, {dZ('UICorner', {CornerRadius = UDim.new(0, 5)})})
if aFe then
task.spawn(function()
local Ja, kD
if typeof(eL.Logo) == 'string' and eL.Logo ~= '' or typeof(eL.Logo) == 'number' then
Ja, kD = gG.ResolveImageAsset(tostring(eL.Logo), 'Rez/logo')
else
kD = gG.EnsureDefaultLogoAsset()
Ja = kD ~= nil and kD ~= ''
end
if Ja and typeof(kD) == 'string' and kD ~= '' and bz.Logo.Parent then
bz.Logo.Image = kD
bz.Logo.Visible = true
end
end)
end
bz.Title = dZ('TextLabel', {
RichText = true,
LayoutOrder = 1,
Text = eL.Title,
Parent = bz.TitleHolder,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bF.TitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bz.SubTitle = dZ('TextLabel', {
RichText = true,
LayoutOrder = 2,
Text = eL.SubTitle,
Parent = bz.TitleHolder,
TextTransparency = 0.18,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = bF.SubTitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bz.CloseButton = IZ(nO.Utilities:GetIcon'Close', UDim2.new(1, -bF.RightMargin, 0, bF.ButtonTop), bz.Frame, 0, function()
nO.CreatedWindow:Dialog {
Title = gG.Translate('CloseTitle'),
Content = gG.Translate('CloseConfirm'),
Buttons = {{Title = gG.Translate('Yes'), Callback = nO.Destroy}, {Title = gG.Translate('No')}}
}
end)
bz.MaxButton = IZ(nO.Utilities:GetIcon'Max', UDim2.new(1, -(bF.RightMargin + bF.ButtonPitch), 0, bF.ButtonTop), bz.Frame, 0, function()
eL.Window.Maximize(not eL.Window.Maximized)
end)
bz.MinButton = IZ(nO.Utilities:GetIcon'Min', UDim2.new(1, -(bF.RightMargin + bF.ButtonPitch * 2), 0, bF.ButtonTop), bz.Frame, 0, function()
eL.Window:Minimize()
end)
return bz
end
end)()
end,




[12] = function()
local biY, yq, dp = g(12)
return (function(...)
local nP = yq.Parent.Parent
local eb, j, aFf, iC, yr, aby, sl = dp(nP.Packages.Flipper), dp(nP.Modules.Creator), dp(nP.Modules.Acrylic), dp(nP.Modules.Layout), dp(nP.Packages.Signal), dp(yq.Parent.Assets), yq.Parent
local abz, V, aFg = dp(sl.Button), dp(nP), game:GetService'HttpService'
local sm, ys, aFh, sn, gH, i = V.Utilities:Clone(game:GetService'UserInputService'), V.Utilities:Clone(game:GetService'Players').LocalPlayer:GetMouse(), V.Utilities:Clone(game:GetService'Workspace').CurrentCamera, eb.Spring.new, eb.Instant.new, j.New
return function(bp)
assert(typeof(bp.Mobile) == 'table', "Config key 'Mobile' must be a table!")
assert(typeof(bp.Mobile.GetIcon) == 'function', "Mobile Config key 'GetIcon' must be a function!")
assert(typeof(bp.Mobile.Size) == 'UDim2', "Mobile Config key 'Size' must be a UDim2!")
local Jb, cH = game:GetService'Players', game:GetService'TweenService'
local aFi, aFj = game:GetService'RunService', game:GetService'Stats'
local z, bq, cI, gI = iC.IsMobile, iC.Window, iC.Sidebar, iC.TitleBar
local Jc, aFk = iC.ResolveWindowSize(bp.Size, bp.MinSize)
local abA = iC.GetViewportSize()
local br, c, Jd, abB, abC, so = Jb.LocalPlayer, {
Minimized = false,
OnMinimized = yr.new(),
PostMinimized = yr.new(),
Maximized = false,
OnMaximized = yr.new(),
PostMaximized = yr.new(),
Size = Jc,
MinSize = aFk,
CurrentPos = 0,
TabWidth = 0,
Position = UDim2.fromOffset(math.max(0, math.floor((abA.X - Jc.X.Offset) / 2)), math.max(0, math.floor((abA.Y - Jc.Y.Offset) / 2)))
}, false
local yt, abD = false
local abE = false
c.AcrylicPaint = aFf.AcrylicPaint()
c.TabWidth = z and math.min(bp.TabWidth or bq.DefaultTabWidth, 100) or (bp.TabWidth or bq.DefaultTabWidth)
local Je, aFl = math.floor(cI.TabHeight / 2), z and 12 or 18
local sp, yu, abF, aFm, cJ = cI.SearchHeight, cI.SearchGap, cI.PlayerCardHeight, cI.PlayerCardGap, (typeof(bp.Config) == 'table' and typeof(bp.Config.Profile) == 'table' and {(bp.Config.Profile)} or {{}})[1]
local aFn = typeof(bp.SubTitle) == 'string' and bp.SubTitle:match('discord%.gg/([%w%-_]+)')
local Jf = aFn or 'rezhub'
local biZ = (typeof(cJ.DiscordTitle) == 'string' and {(cJ.DiscordTitle)} or {'Discord Hub'})[1]
local Jg = (typeof(cJ.DiscordInvite) == 'string' and {(cJ.DiscordInvite)} or {'discord.gg/' .. Jf})[1]
local aFo = (typeof(cJ.DiscordInviteUrl) == 'string' and {(cJ.DiscordInviteUrl)} or {'https://discord.gg/' .. Jf})[1]
local nQ = aFo:match('discord%.gg/([%w%-_]+)') or Jg:match('discord%.gg/([%w%-_]+)') or Jf
local bja, bjb, bjc, bjd, aFp, Jh, abG = (typeof(cJ.OwnerLabel) == 'string' and {(cJ.OwnerLabel)} or {'Owner'})[1], (typeof(cJ.Owner) == 'string' and {(cJ.Owner)} or {'rez'})[1], (typeof(cJ.CoOwnerLabel) == 'string' and {(cJ.CoOwnerLabel)} or {'Discord'})[1], (typeof(cJ.CoOwner) == 'string' and {(cJ.CoOwner)} or {'discord.gg/' .. nQ})[1], sp + yu + Je, i('Frame', {
Size = UDim2.fromOffset(3, 0),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(z and 3 or 6, Je),
AnchorPoint = Vector2.new(0, 0.5),
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {i('UICorner', {CornerRadius = UDim.new(0, 2)})}), i('Frame', {
Size = UDim2.fromOffset(20, 20),
BackgroundTransparency = 1,
Position = UDim2.new(1, -20, 1, -20),
ZIndex = 15
})
c.TabHolder = i('ScrollingFrame', {
Size = UDim2.new(1, 0, 1, -(sp + yu)),
Position = UDim2.fromOffset(0, sp + yu),
BackgroundTransparency = 1,
ScrollBarImageTransparency = 0.9,
ScrollBarThickness = 2,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0),
ScrollingDirection = Enum.ScrollingDirection.Y
}, {i('UIListLayout', {Padding = UDim.new(0, cI.TabListPadding), SortOrder = Enum.SortOrder.LayoutOrder})})
local Ji = i('Frame', {
Size = UDim2.new(1, -(bq.SidebarInset * 2), 1, -(bq.SidebarInset * 2)),
Position = UDim2.fromOffset(bq.SidebarInset, bq.SidebarInset),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {c.TabHolder, Jh})
local nR, yv = bq.OuterMargin, bq.TopOffset
local yw, gJ = i('Frame', {
Size = UDim2.new(0, c.TabWidth + (nR * 2), 1, -(yv + nR)),
Position = UDim2.new(0, nR, 0, yv),
BackgroundTransparency = 0.16,
ClipsDescendants = true,
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, z and 8 or 12)}),
i('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'InElementBorder'}}),
Ji
}), dp(sl.Textbox)(Ji, true)
gJ.Frame.Size = UDim2.new(1, 0, 0, sp)
gJ.Frame.Position = UDim2.fromOffset(0, 0)
j.BindLocale(gJ.Input, 'PlaceholderText', 'FindSetting')
gJ.Input.Text = ''
gJ.Input.TextSize = z and 11 or 13
gJ.Container.Position = UDim2.fromOffset(z and 18 or 22, 0)
gJ.Container.Size = UDim2.new(1, z and -22 or -28, 1, 0)
local abH = z and 12 or 14
local abI = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 6 or 7, 0.5, 0),
Size = UDim2.fromOffset(abH, abH),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'SubText'}
})
V.Utilities.Icons:SetIcon(abI, 'search')
abI.Parent = gJ.Frame
c.SearchBox = gJ
c.PlayerCard = i('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, 0),
Size = UDim2.new(1, 0, 0, abF),
BackgroundTransparency = 0.22,
Parent = Ji,
ThemeTag = {BackgroundColor3 = 'Dialog'}
}, {
i('UIScale', {Scale = 1}),
i('UICorner', {CornerRadius = UDim.new(0, z and 8 or 12)}),
i('UIStroke', {Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}})
})
c.PlayerCardAccent = i('Frame', {
Size = UDim2.new(1, 0, 0, 2),
BackgroundTransparency = 0.35,
Parent = c.PlayerCard,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
local abJ = z and 24 or 36
c.PlayerAvatar = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 7 or 12, 0.5, 0),
Size = UDim2.fromOffset(abJ, abJ),
BackgroundTransparency = 0.08,
Parent = c.PlayerCard,
Image = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
c.PlayerDismissButton = i('TextButton', {
AnchorPoint = Vector2.new(1, 0),
Position = z and UDim2.fromOffset(33, 4) or UDim2.fromOffset(52, 7),
Size = UDim2.fromOffset(z and 12 or 16, z and 12 or 16),
AutoButtonColor = false,
BackgroundColor3 = Color3.fromRGB(24, 29, 36),
BackgroundTransparency = 0.12,
Text = '',
ZIndex = 3,
Parent = c.PlayerCard
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}}),
i('ImageLabel', {
Name = 'Icon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(z and 8 or 10, z and 8 or 10),
BackgroundTransparency = 1,
ZIndex = 4,
ThemeTag = {ImageColor3 = 'SubText'}
})
})
V.Utilities.Icons:SetIcon(c.PlayerDismissButton.Icon, 'x')
c.PlayerCardButton = i('TextButton', {
Size = UDim2.new(1, z and -26 or -40, 1, 0),
BackgroundTransparency = 1,
Text = '',
Parent = c.PlayerCard
})
c.PlayerVisibilityToggle = i('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, z and -6 or -10, 0.5, 0),
Size = UDim2.fromOffset(z and 18 or 24, z and 18 or 24),
BackgroundTransparency = 1,
Text = '',
Parent = c.PlayerCard
}, {
i('ImageLabel', {
Name = 'Icon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(z and 12 or 16, z and 12 or 16),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'SubText'}
})
})
V.Utilities.Icons:SetIcon(c.PlayerVisibilityToggle.Icon, 'eye')
c.PlayerDisplayName = i('TextLabel', {
AnchorPoint = Vector2.new(0, 0),
Position = z and UDim2.fromOffset(36, 6) or UDim2.fromOffset(58, 11),
Size = UDim2.new(1, z and -62 or -98, 0, z and 13 or 18),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = br and br.DisplayName or j.Translate('PlayerFallbackName'),
TextSize = z and 11 or 13,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ThemeTag = {TextColor3 = 'Text'}
}, {i('UITextSizeConstraint', {MaxTextSize = z and 11 or 13})})
c.PlayerDisplayName.Parent = c.PlayerCard
c.PlayerMeta = i('TextLabel', {
AnchorPoint = Vector2.new(0, 0),
Position = z and UDim2.fromOffset(36, 19) or UDim2.fromOffset(58, 29),
Size = UDim2.new(1, z and -62 or -98, 0, z and 12 or 16),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = br and (`@{br.Name}`) or j.Translate('UnavailableText'),
TextSize = z and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = z and 9 or 11})})
c.PlayerMeta.Parent = c.PlayerCard
local yx, yy, abK, bje, aFq, aFr = true, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), br and br.DisplayName or j.Translate('PlayerFallbackName'), br and (`@{br.Name}  \u{2022}  ID {br.UserId}`) or j.Translate('UnavailableText'), c.PlayerCard.UIStroke, c.PlayerCard.UIScale

local function Jj(Jk)
c.PlayerAvatar.Image = Jk
if c.ProfileAvatar then
c.ProfileAvatar.Image = Jk
end
if c.ProfileAvatarFallback then
c.ProfileAvatarFallback.ImageTransparency = Jk ~= '' and 1 or 0
end
end

local function abL(aFs)
return j.CopyToClipboard(aFs)
end

local function Jl()
local aFt, abM = j.OpenDiscordInvite(nQ)
V:Notify {
Title = 'Discord',
Content = aFt and (`{j.Translate('DiscordOpeningNotice')}: {abM}`) or (`{abM} ({j.Translate('ClipboardUnsupported')})`),
Duration = 4
}
end

local function Jm(aFu)
return tostring(aFu or ''):match'^%s*(.-)%s*$'
end

local function aFv()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function abN()
if typeof(identifyexecutor) == 'function' then
local aFw, abO = pcall(identifyexecutor)
if aFw and abO then
return tostring(abO)
end
end
return 'Unknown'
end

local function aFx(Jn, aFy, abP, aFz)
local abQ = aFv()
if typeof(abQ) ~= 'function' then
return false, 'HTTP requests are not supported by this executor.'
end
local aFA = {
embeds = {
{
title = `Script {Jn}: {abP}`,
color = Jn == 'Suggest' and 16766720 or 16740488,
fields = {
{name = 'Name Script', value = abP, inline = false},
{
name = Jn == 'Suggest' and 'Suggest' or 'Report Bug',
value = aFz,
inline = false
},
{name = 'Executor', value = abN(), inline = false}
},
footer = {text = 'Time: ' .. os.date'%c'}
}
}
}
local aFB, sq = pcall(abQ, {
Url = aFy,
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = aFg:JSONEncode(aFA)
})
if not aFB then
return false, tostring(sq)
end
if typeof(sq) == 'table' then
local yz = tonumber(sq.StatusCode or sq.Status)
if yz and (yz < 200 or yz >= 300) then
return false, sq.Body or `Request failed ({yz}).`
end
end
return true
end

local function abR()
local abS = sp + yu
if not yx then
abS += abF + aFm
end
c.PlayerCard.Visible = not yx
c.TabHolder.Size = UDim2.new(1, 0, 1, -abS)
end

local function abT()
if yx then
return
end
yx = true
abR()
end

local function sr(abU)
local Jo, Jp, Jq, Jr = 0.22, 0.35, 1, 0.35
if abU == 'hover' then
Jo = 0.14
Jp = 0.18
Jq = 1.02
Jr = 0.05
elseif abU == 'pressed' then
Jo = 0.08
Jp = 0
Jq = 0.985
Jr = 0
end
cH:Create(c.PlayerCard, yy, {BackgroundTransparency = Jo}):Play()
cH:Create(aFq, yy, {Transparency = Jp}):Play()
cH:Create(aFr, yy, {Scale = Jq}):Play()
cH:Create(c.PlayerCardAccent, yy, {BackgroundTransparency = Jr}):Play()
end
abR()
sr'default'
if br then
task.spawn(function()
local aFC, abV, aFD = pcall(function()
return Jb:GetUserThumbnailAsync(br.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aFC and abV then
Jj(abV)
if not aFD then
task.wait(0.25)
local aFE, abW = pcall(function()
return Jb:GetUserThumbnailAsync(br.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aFE and abW then
Jj(abW)
end
end
end
end)
end
c.TabDisplay = i('TextLabel', {
RichText = true,
Text = j.Translate('DefaultTab'),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
TextSize = cI.TabDisplayTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(bq.ContentInsetX * 2), 0, cI.TabDisplayHeight),
Position = UDim2.fromOffset(z and bq.ContentInsetX or 22, cI.TabDisplayY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
j.BindFont(c.TabDisplay, cI.TabDisplayTextSize, {maxCap = 28, deltaScale = 0.5})
c.TabMeta = i('TextLabel', {
RichText = true,
Text = j.Translate('WorkspaceMeta'),
TextTransparency = 0.1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = cI.TabMetaTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(bq.ContentInsetX * 2), 0, cI.TabMetaHeight),
Position = UDim2.fromOffset(z and bq.ContentInsetX or 22, cI.TabMetaY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = cI.TabMetaTextSize})})
j.BindLocale(c.TabMeta, 'Text', 'WorkspaceMeta')
c.ContainerHolder = i('Frame', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1})
c.ContainerAnim = i('CanvasGroup', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false})
c.ContainerCanvas = i('Frame', {
Size = UDim2.new(1, -(bq.ContentInsetX * 2), 1, -(bq.ContentInsetTop + bq.ContentInsetBottom)),
Position = UDim2.fromOffset(bq.ContentInsetX, bq.ContentInsetTop),
BackgroundTransparency = 1
}, {c.ContainerAnim, c.ContainerHolder})
c.PopoutOverlay = i('Frame', {
Name = 'PopoutOverlay',
Position = UDim2.fromOffset(bq.ContentInsetX, 2),
Size = UDim2.new(1, -(bq.ContentInsetX * 2), 1, -(2 + bq.ContentInsetBottom)),
BackgroundTransparency = 1,
ClipsDescendants = true,
Active = false,
Selectable = false,
ZIndex = 8
})
local yA = i('Frame', {
Size = UDim2.new(1, -(c.TabWidth + nR * 4), 1, -(yv + nR)),
Position = UDim2.fromOffset(c.TabWidth + nR * 3, yv),
BackgroundTransparency = 0.08,
ClipsDescendants = true,
ThemeTag = {BackgroundColor3 = 'Dialog'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, z and 8 or 12)}),
i('UIStroke', {Transparency = 0.26, ThemeTag = {Color = 'DialogBorder'}}),
c.TabMeta,
c.TabDisplay,
c.ContainerCanvas,
c.PopoutOverlay
})
c.Root = i('Frame', {
BackgroundTransparency = 1,
Size = c.Size,
Position = c.Position,
Parent = bp.Parent
}, {c.AcrylicPaint.Frame, yw, yA, abG})
local Js = i('UIGradient', {
Rotation = 25,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 230, 255)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(248, 252, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 230, 255))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.32, 1),
NumberSequenceKeypoint.new(0.44, 0.96),
NumberSequenceKeypoint.new(0.50, 0.915),
NumberSequenceKeypoint.new(0.56, 0.96),
NumberSequenceKeypoint.new(0.68, 1),
NumberSequenceKeypoint.new(1, 1)
}),
Offset = Vector2.new(-1.35, 0)
})
local ss = i('Frame', {
Name = 'SheenSweep',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 9
}, {Js})
local aFF = i('UIGradient', {
Rotation = 32,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 210, 245)),
ColorSequenceKeypoint.new(0.35, Color3.fromRGB(240, 248, 255)),
ColorSequenceKeypoint.new(0.7, Color3.fromRGB(145, 190, 235)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 210, 245))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.92),
NumberSequenceKeypoint.new(0.30, 0.92),
NumberSequenceKeypoint.new(0.50, 0.62),
NumberSequenceKeypoint.new(0.70, 0.92),
NumberSequenceKeypoint.new(1, 0.92)
})
})
c.SheenOverlay = i('Frame', {
Name = 'MenuLightSweepOverlay',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 9,
Active = false,
Selectable = false,
Parent = c.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Thickness = 1, Transparency = 0.45, Color = Color3.fromRGB(255, 255, 255)}, {aFF}),
ss
})
local Jt = false
task.spawn(function()
while not Jt and c.Root and c.Root.Parent do
task.wait(16)
if Jt or not c.Root or not c.Root.Parent then break end
if c.Root.Visible and not c.Minimized then
Js.Offset = Vector2.new(-1.35, 0)
ss.Visible = true
local aFG, abX = pcall(function()
return cH:Create(Js, TweenInfo.new(3.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Offset = Vector2.new(1.35, 0)})
end)
if aFG and abX then abX:Play() end
task.wait(3.7)
if ss and ss.Parent then
ss.Visible = false
end
end
end
end)
c.ToggleScreenGui = nil
c.ToggleButton = nil
c.ToggleGlow = nil
c.ToggleBorderFrame = nil
c.TitleBar = dp(yq.Parent.TitleBar) {Title = bp.Title, SubTitle = bp.SubTitle, Logo = bp.Config and bp.Config.Logo, Parent = c.Root, Window = c}
c.ProfileButton = i('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, gI.ProfileOffset, 0.5, 0),
Size = UDim2.fromOffset(gI.ProfileButtonSize, gI.ProfileButtonSize),
AutoButtonColor = false,
BackgroundTransparency = 0.1,
Parent = c.TitleBar.Frame,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Transparency = 0.32, ThemeTag = {Color = 'InElementBorder'}}),
i('ImageLabel', {
Name = 'FallbackIcon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(gI.ProfileFallbackSize, gI.ProfileFallbackSize),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
}),
i('ImageLabel', {
Name = 'Avatar',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(gI.ProfileAvatarSize, gI.ProfileAvatarSize),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
local aFH = z and 5 or 7
local abY = gI.ProfileOffset - gI.ProfileButtonSize - aFH
c.DiscordStatusButton = i('TextButton', {
Name = 'DiscordStatusPill',
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, abY, 0.5, 0),
Size = UDim2.fromOffset(0, z and 20 or 26),
AutomaticSize = Enum.AutomaticSize.X,
AutoButtonColor = false,
BackgroundTransparency = 0.14,
Parent = c.TitleBar.Frame,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Transparency = 0.36, ThemeTag = {Color = 'InElementBorder'}}),
i('UIPadding', {PaddingLeft = UDim.new(0, z and 6 or 9), PaddingRight = UDim.new(0, z and 6 or 9)}),
i('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, z and 4 or 6)
})
})
local aFI = i('ImageLabel', {
Name = 'DiscordIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(z and 12 or 14, z and 12 or 14),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(88, 101, 242),
ScaleType = Enum.ScaleType.Fit,
Parent = c.DiscordStatusButton
})
V.Utilities.Icons:SetIcon(aFI, 'discord')
i('Frame', {
Name = 'OnlineDot',
LayoutOrder = 2,
Size = UDim2.fromOffset(z and 5 or 6, z and 5 or 6),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = c.DiscordStatusButton
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
local st = i('TextLabel', {
Name = 'StatusText',
LayoutOrder = 3,
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromScale(0, 1),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = z and '...' or 'Discord',
TextSize = z and 9 or 10,
TextYAlignment = Enum.TextYAlignment.Center,
ThemeTag = {TextColor3 = 'Text'},
Parent = c.DiscordStatusButton
})
local function abZ()
if c.TitleBar and c.TitleBar.TitleHolder and c.DiscordStatusButton then
local aFJ = math.abs(abY) + math.ceil(c.DiscordStatusButton.AbsoluteSize.X) + (z and 14 or 22)
c.TitleBar.TitleHolder.Size = UDim2.new(1, -aFJ, 1, 0)
end
end
local function aca(yB)
if not st or not st.Parent then
return
end
if yB and yB.members then
local acb = j.FormatNumber(yB.online)
local acc = j.FormatNumber(yB.members)
if z or c.Size.X.Offset < 610 then
st.Text = `{acb} • {acc}`
else
st.Text = `{acb} {j.Translate('DiscordOnlineWord')} • {acc} {j.Translate('DiscordMembersWord')}`
end
else
st.Text = Jg
end
abZ()
end
j.AddSignal(c.DiscordStatusButton:GetPropertyChangedSignal'AbsoluteSize', abZ)
j.AddSignal(V.LanguageChanged, function()
aca(j.DiscordCache and j.DiscordCache[nQ])
end)
j.AddSignal(c.DiscordStatusButton.MouseEnter, function()
cH:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseLeave, function()
cH:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.14}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseButton1Click, Jl)
task.spawn(function()
local acd = true
while c.Root and c.Root.Parent do
local aFK = j.FetchDiscordInviteStats(nQ, not acd)
acd = false
aca(aFK)
task.wait(90)
end
end)
c.ProfileAvatar = c.ProfileButton.Avatar
c.ProfileAvatarFallback = c.ProfileButton.FallbackIcon
V.Utilities.Icons:SetIcon(c.ProfileAvatarFallback, 'user-round')
Jj(c.PlayerAvatar.Image)
if V.UseAcrylic then
c.AcrylicPaint.AddParent(c.Root)
end
local nS, kE = eb.GroupMotor.new {X = c.Size.X.Offset, Y = c.Size.Y.Offset}, eb.GroupMotor.new {X = c.Position.X.Offset, Y = c.Position.Y.Offset}
c.SelectorPosMotor = eb.SingleMotor.new(0)
c.SelectorSizeMotor = eb.SingleMotor.new(0)
c.ContainerBackMotor = eb.SingleMotor.new(0)
c.ContainerPosMotor = eb.SingleMotor.new(0)
nS:onStep(function(ace)
c.Root.Size = UDim2.new(0, ace.X, 0, ace.Y)
end)
kE:onStep(function(acf)
c.Root.Position = UDim2.new(0, acf.X, 0, acf.Y)
end)
local yC, Ju = 0, tick()
c.SelectorPosMotor:onStep(function(Jv)
Jh.Position = UDim2.new(0, z and 3 or 6, 0, Jv + aFp)
local acg = tick()
local aFL = math.max(acg - Ju, 0.004)
if yC ~= nil then
c.SelectorSizeMotor:setGoal(sn((math.abs(Jv - yC) / (aFL * 60)) + aFl, {frequency = 8, dampingRatio = 1}))
yC = Jv
end
Ju = acg
end)
c.SelectorSizeMotor:onStep(function(aFM)
Jh.Size = UDim2.new(0, 3, 0, aFM)
end)
c.ContainerBackMotor:onStep(function(aFN)
c.ContainerAnim.GroupTransparency = aFN
end)
c.ContainerPosMotor:onStep(function(aFO)
c.ContainerHolder.Position = UDim2.fromOffset(0, aFO)
end)
local cm = 0
function c:PlayEntranceAnim(aFP, aFQ, aFR)
if not c.Root or not c.Root.Parent then
return
end
local ach = aFP or 0.34
local aci = c.Root:FindFirstChild('_RezIntroScale')
if aci then
aci:Destroy()
end
local yD = i('UIScale', {
Name = '_RezIntroScale',
Scale = aFQ or 0.90,
Parent = c.Root
})
local Jw, Jx = c.Position.X.Offset, c.Position.Y.Offset
if c.Maximized then
Jw, Jx = 0, cm
end
local aFS = Jx + (aFR or (z and 14 or 22))
kE:setGoal {X = gH(Jw), Y = gH(aFS)}
kE:step(0)
kE:setGoal {
X = sn(Jw, {frequency = 7.5, dampingRatio = 0.9}),
Y = sn(Jx, {frequency = 7.5, dampingRatio = 0.9})
}
cH:Create(yD, TweenInfo.new(ach, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
task.delay(ach + 0.05, function()
if yD and yD.Parent then
yD:Destroy()
end
end)
end
if bp.Config and bp.Config.Intro == false then
c:PlayEntranceAnim(0.36, 0.90, z and 14 or 22)
end
local yE, yF
local Jy = c.Size
function c:SetPortraitMargin(aFT)
local fB = c.Root.Parent.AbsoluteSize
if fB.X <= 0 or fB.Y <= 0 then fB = iC.GetViewportSize() end
cm = math.clamp(aFT, 0, math.max(0,fB.Y - 192))
local aFU = math.max(1, fB.Y - cm - 8)
local su = math.min(Jy.X.Offset, fB.X)
local sv = math.min(Jy.Y.Offset, aFU)
local Jz = math.clamp(c.Position.X.Offset, 0, math.max(0,fB.X-su))
local JA = math.clamp(c.Position.Y.Offset, cm, math.max(cm,fB.Y-sv))
c.Position = UDim2.fromOffset(Jz,JA)
if c.Maximized then
yE, yF = su,sv
su,sv,Jz,JA = fB.X,fB.Y-cm,0,cm
end
c.Size = UDim2.fromOffset(su,sv)
nS:setGoal {X=gH(su),Y=gH(sv)}
kE:setGoal {X=gH(Jz),Y=gH(JA)}
end
c.Maximize = function(kF, aFV, acj)
c.OnMaximized:Fire(tick())
c.Maximized = kF
V.Utilities.Icons:SetIcon(c.TitleBar.MaxButton.Frame.Icon, kF and aby.Restore or aby.Max)
if kF then
yE = c.Size.X.Offset
yF = c.Size.Y.Offset
end
local ack = cm > 0 and c.Root.Parent.AbsoluteSize or aFh.ViewportSize
local acl, acm = kF and ack.X or yE, kF and (ack.Y-cm) or yF
nS:setGoal {
X = eb[acj and 'Instant' or 'Spring'].new(acl, {frequency = 6}),
Y = eb[acj and 'Instant' or 'Spring'].new(acm, {frequency = 6})
}
c.Size = UDim2.fromOffset(acl, acm)
if not aFV then
kE:setGoal {
X = sn(kF and 0 or c.Position.X.Offset, {frequency = 6}),
Y = sn(kF and cm or c.Position.Y.Offset, {frequency = 6})
}
end
c.PostMaximized:Fire(tick())
end
j.AddSignal(c.TitleBar.Frame.InputBegan, function(sw)
if sw.UserInputType == Enum.UserInputType.MouseButton1 or sw.UserInputType == Enum.UserInputType.Touch then
Jd = true
abC = sw.Position
so = c.Root.Position
if c.Maximized then
so = UDim2.fromOffset(ys.X - (ys.X * ((yE - 100) / c.Root.AbsoluteSize.X)), ys.Y - (ys.Y * (yF / c.Root.AbsoluteSize.Y)))
end
sw.Changed:Connect(function()
if sw.UserInputState == Enum.UserInputState.End then
Jd = false
end
end)
end
end)
j.AddSignal(c.TitleBar.Frame.InputChanged, function(JB)
if JB.UserInputType == Enum.UserInputType.MouseMovement or JB.UserInputType == Enum.UserInputType.Touch then
abB = JB
end
end)
j.AddSignal(abG.InputBegan, function(JC)
if JC.UserInputType == Enum.UserInputType.MouseButton1 or JC.UserInputType == Enum.UserInputType.Touch then
yt = true
abD = JC.Position
end
end)
j.AddSignal(sm.InputChanged, function(sx)
if sx == abB and Jd then
local JD = sx.Position - abC
c.Position = UDim2.fromOffset(so.X.Offset + JD.X, cm > 0 and math.clamp(so.Y.Offset + JD.Y, cm, math.max(cm, c.Root.Parent.AbsoluteSize.Y - 44)) or (so.Y.Offset + JD.Y))
kE:setGoal {X = gH(c.Position.X.Offset), Y = gH(c.Position.Y.Offset)}
if c.Maximized then
c.Maximize(false, true, true)
end
end
if (sx.UserInputType == Enum.UserInputType.MouseMovement or sx.UserInputType == Enum.UserInputType.Touch) and yt then
local aFW, acn, aco = sx.Position - abD, c.Size, iC.GetViewportSize()
local aFX, JE = z and math.max(c.MinSize.X, aco.X) or 2048, z and math.max(c.MinSize.Y, aco.Y) or 2048
local acp = Vector3.new(acn.X.Offset, acn.Y.Offset, 0) + Vector3.new(1, 1, 0) * aFW
if cm > 0 then JE = math.max(1,c.Root.Parent.AbsoluteSize.Y - cm) end
local yG = Vector2.new(math.clamp(acp.X, c.MinSize.X, aFX), math.clamp(acp.Y, math.min(JE, c.MinSize.Y), JE))
Jy = UDim2.fromOffset(yG.X, yG.Y)
nS:setGoal {X = eb.Instant.new(yG.X), Y = eb.Instant.new(yG.Y)}
end
end)
j.AddSignal(sm.InputEnded, function(aFY)
if yt == true or aFY.UserInputType == Enum.UserInputType.Touch then
yt = false
c.Size = UDim2.fromOffset(nS:getValue().X, nS:getValue().Y)
end
end)
j.AddSignal(c.TabHolder.UIListLayout:GetPropertyChangedSignal'AbsoluteContentSize', function()
if c.TabHolder.CanvasSize ~= UDim2.fromOffset(0, c.TabHolder.UIListLayout.AbsoluteContentSize.Y) then
c.TabHolder.CanvasSize = UDim2.fromOffset(0, c.TabHolder.UIListLayout.AbsoluteContentSize.Y)
end
end)

function c:Minimize()
c.Minimized = not c.Minimized
c.Root.Visible = not c.Minimized
if c.AcrylicPaint and c.AcrylicPaint.SetPaused then
c.AcrylicPaint.SetPaused(c.Minimized or not c.Root.Visible)
end
if c.Root.Visible then
c:PlayEntranceAnim(0.24, 0.94, z and 8 or 12)
end
if c.ToggleGlow then
c.ToggleGlow.Enabled = c.Minimized
end
c.OnMinimized:Fire(tick(), c.Root.Visible)
if not abE then
local aFZ = V.MinimizeKeybind and V.MinimizeKeybind.Value or typeof(V.MinimizeKey) == 'string' and V.MinimizeKey or V.MinimizeKey.Name
abE = true
V:Notify {
Title = j.Translate('InterfaceTitle'),
Content = string.format(j.Translate('MinimizeNotice'), tostring(V.Utilities:Prettify(aFZ))),
Duration = 6
}
end
c.PostMinimized:Fire(tick(), c.Root.Visible)
end
j.AddSignal(sm.InputBegan, function(yH)
if type(V.MinimizeKeybind) == 'table' and V.MinimizeKeybind.Type == 'Keybind' and not sm:GetFocusedTextBox() then
if yH.KeyCode.Name == V.MinimizeKeybind.Value or yH.KeyCode.Name == V.MinimizeKeybind.Value.Name then
c:Minimize()
end
elseif (yH.KeyCode == V.MinimizeKey or yH.KeyCode.Name == V.MinimizeKey) and not sm:GetFocusedTextBox() then
c:Minimize()
end
end)

function c:Destroy()
Jt = true
if c.AcrylicPaint and c.AcrylicPaint.SetBackground then
c.AcrylicPaint.SetBackground('')
end
if V.UseAcrylic then
c.AcrylicPaint.Model:Destroy()
end
if c.ToggleScreenGui then
c.ToggleScreenGui:Destroy()
end
c.Root:Destroy()
end
local JF = dp(sl.Dialog):Init(c)

function c:Dialog(yI)
local gK = JF:Create()
gK.Title.Text = yI.Title
local acq, acr = c.Size.X.Offset, c.Size.Y.Offset
local JG = math.min(z and 240 or 300, math.max(200, acq - 24))
local acs = math.max(JG, math.min(620, acq - (z and 28 or 120)))
local yJ = math.min(z and 126 or 165, math.max(108, acr - 20))
local act = math.max(yJ, acr - (z and 20 or 24))
local JH, aGa = z and 14 or 20, z and 38 or 60
local acu = i('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = yI.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = z and 12 or 14,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
AutomaticSize = Enum.AutomaticSize.Y,
TextWrapped = true,
Size = UDim2.new(1, -(JH * 2), 0, 0),
Position = UDim2.fromOffset(JH, aGa),
BackgroundTransparency = 1,
Parent = gK.Root,
ClipsDescendants = false,
ThemeTag = {TextColor3 = 'Text'}
})
i('UISizeConstraint', {MinSize = Vector2.new(JG, yJ), MaxSize = Vector2.new(acs, act), Parent = gK.Root})
local acv = math.clamp(acu.TextBounds.X + (JH * 2), JG, acs)
gK.Root.Size = UDim2.fromOffset(acv, yJ)
task.wait()
gK.Root.Size = UDim2.fromOffset(acv, math.clamp(acu.TextBounds.Y + (z and 104 or 150), yJ, act))
for _, acw in next, yI.Buttons do
gK:Button(acw.Title, acw.Callback)
end
gK:Open()
if yI.Yield then
gK.Closed:Wait()
end
return gK
end

function c:OpenFeedbackDialog(cK)
local acx, acy = c.Size.X.Offset, c.Size.Y.Offset
local aF = z or acx < 610 or acy < 465
local acz = math.max(260, acx - (aF and 24 or 210))
local acA = math.max(220, acy - (aF and 20 or 165))
local acB = math.min(aF and 280 or 400, acz)
local acC = math.min(aF and 230 or 300, acA)
local aB, aGb, acD, JI, JJ = JF:Create(), math.clamp(acz, acB, 460), math.clamp(acA, acC, 340), false, true
local gL, aGc, aGd = aF and 12 or 18, aF and 10 or 16, aF and 15 or 18
local aGe, aGf, aGg = aF and 34 or 48, aF and 16 or 18, aF and 11 or 12
local aGh, aGi = aF and 54 or 76, aF and 28 or 34
local acE, JK, acF = aF and 88 or 120, aF and 46 or 58, aF and 32 or 40
local aGj = aF and math.max(60, acD - JK - acE - 8) or 110
aB.Title.Text = cK.Title
aB.Root.Size = UDim2.fromOffset(aGb, acD)
aB.Root.BackgroundTransparency = 0.08
aB.Root.UIStroke.Color = cK.StrokeColor
aB.Root.UIStroke.Transparency = 0.2
aB.Root.ClipsDescendants = true
aB.Title.Position = UDim2.fromOffset(gL, aGc)
aB.Title.Size = UDim2.new(1, -(gL * 2), 0, aF and 20 or 24)
aB.Title.TextSize = aGd
i('UISizeConstraint', {MinSize = Vector2.new(acB, acC), MaxSize = Vector2.new(460, 340), Parent = aB.Root})
i('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(10, 13, 19),
BackgroundTransparency = 0.06,
ZIndex = 0,
Parent = aB.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIGradient', {
Color = ColorSequence.new {
ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 19, 28)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 17, 23))
},
Rotation = 18
})
})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(gL, aGe),
Size = UDim2.new(1, -(gL * 2), 0, aGf),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = cK.Description,
TextSize = aGg,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(209, 213, 222),
Parent = aB.Root
})
local iD = dp(sl.Textbox)(aB.Root, false)
iD.Frame.Size = UDim2.new(1, -(gL * 2), 0, aGi)
iD.Frame.Position = UDim2.fromOffset(gL, aGh)
iD.Input.PlaceholderText = j.Translate('ScriptNamePlaceholder')
iD.Input.ClearTextOnFocus = false
iD.Input.Text = bp.Title or ''
iD.Input.Size = UDim2.new(1, -8, 1, 0)
iD.Input.Position = UDim2.fromOffset(4, 0)
local aGk = i('Frame', {
Size = UDim2.new(1, -(gL * 2), 0, aGj),
Position = UDim2.fromOffset(gL, acE),
BackgroundTransparency = 0.08,
Parent = aB.Root,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Transparency = 0.45, ThemeTag = {Color = 'DialogButtonBorder'}})
})
local acG = i('TextBox', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(aF and 8 or 12, aF and 8 or 10),
Size = UDim2.new(1, aF and -16 or -24, 1, aF and -16 or -20),
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = '',
PlaceholderText = cK.PlaceholderText,
TextSize = aF and 11 or 13,
ClearTextOnFocus = false,
MultiLine = true,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ThemeTag = {TextColor3 = 'Text', PlaceholderColor3 = 'SubText'},
Parent = aGk
})
aB.ButtonHolderFrame.BackgroundTransparency = 1
aB.ButtonHolderFrame.Frame.BackgroundColor3 = cK.StrokeColor
aB.ButtonHolderFrame.Frame.BackgroundTransparency = 0.9
aB.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, JK)
aB.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -JK)
aB.ButtonHolder.Size = UDim2.new(1, -(gL * 2), 0, acF)
aB.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local ec, eM = abz('', aB.ButtonHolder, true), abz('', aB.ButtonHolder, true)
ec.Title.Text = j.Translate('Send')
eM.Title.Text = j.Translate('Cancel')
for _, yK in next, {ec, eM} do
yK.Frame.Size = UDim2.new(0.5, -5, 0, acF)
yK.Frame.UICorner.CornerRadius = UDim.new(0, aF and 8 or 10)
yK.Frame.UIStroke.Transparency = 0.28
yK.Title.TextSize = aF and 11 or 12
end
ec.Frame.BackgroundTransparency = 0
ec.Frame.BackgroundColor3 = cK.ButtonColor
ec.Frame.UIStroke.Color = cK.StrokeColor
ec.Title.TextColor3 = cK.ButtonTextColor
ec.HoverFrame.BackgroundTransparency = 1
eM.Frame.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
eM.Frame.BackgroundTransparency = 0.14
eM.Frame.UIStroke.Color = Color3.fromRGB(145, 153, 166)
eM.Title.TextColor3 = Color3.fromRGB(215, 220, 230)
eM.HoverFrame.BackgroundTransparency = 1

local function acH(nT)
JI = nT
ec.Title.Text = nT and j.Translate('Sending') or j.Translate('Send')
ec.Frame.Active = not nT
eM.Frame.Active = not nT
ec.Frame.AutoButtonColor = false
eM.Frame.AutoButtonColor = false
ec.Frame.BackgroundTransparency = nT and 0.12 or 0
eM.Frame.BackgroundTransparency = nT and 0.3 or 0.14
end
j.AddSignal(ec.Frame.MouseButton1Click, function()
if JI then
return
end
local acI, acJ = Jm(iD.Input.Text), Jm(acG.Text)
if acI == '' or acJ == '' then
V:Notify {
Title = cK.TypeName,
Content = j.Translate('FillBothFields'),
Duration = 4
}
return
end
acH(true)
task.spawn(function()
local acK, aGl = aFx(cK.TypeName, cK.WebhookUrl, acI, acJ)
task.defer(function()
if JJ then
acH(false)
end
V:Notify {
Title = cK.TypeName,
Content = acK and string.format(j.Translate('SentSuccess'), cK.TypeName) or (aGl or string.format(j.Translate('SentFailed'), string.lower(cK.TypeName))),
Duration = 4
}
if acK and JJ then
acG.Text = ''
end
end)
end)
end)
j.AddSignal(eM.Frame.MouseButton1Click, function()
if JI then
return
end
JJ = false
aB:Close()
end)
aB:Open()
end
j.AddSignal(c.PlayerVisibilityToggle.MouseButton1Click, function()
abT()
end)
j.AddSignal(c.PlayerDismissButton.MouseButton1Click, function()
abT()
end)
j.AddSignal(c.PlayerCardButton.MouseEnter, function()
sr'hover'
end)
j.AddSignal(c.PlayerCardButton.MouseLeave, function()
sr'default'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Down, function()
sr'pressed'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Up, function()
sr'hover'
end)

local function acL()
local aGm = (c.Root and c.Root.AbsoluteSize.X > 0) and c.Root.AbsoluteSize.X or c.Size.X.Offset
local aGn = (c.Root and c.Root.AbsoluteSize.Y > 0) and c.Root.AbsoluteSize.Y or c.Size.Y.Offset
local JL, JM = math.floor(aGm), math.floor(aGn)
local C = z or JL < 560 or JM < 410
local acM = math.clamp(JL - (C and 20 or 160), math.min(280, math.max(240, JL - 12)), 500)
local JN = math.clamp(JM - (C and 18 or 140), math.min(276, math.max(240, JM - 12)), 380)
local gM = C and 10 or 16
local acN = C and 34 or 48
local acO = C and 48 or 64
local JO = C and 40 or 52
local acP = C and 28 or 34
local yL = C and 5 or 8
local acQ = C and 26 or 32
local JP = acN + acO + yL
local aGo = math.max(96, JN - JO - JP - yL)
local sy = C and 5 or 6
local JQ = math.clamp(math.floor((aGo - acQ - yL - (sy * 2)) / 3), 28, 48)
local acR = (JQ * 3) + (sy * 2)
local aGp = JP + acR + yL

local au = JF:Create()
au.Title.Text = j.Translate('ProfileDetails')
au.Root.Size = UDim2.fromOffset(acM, JN)
au.Root.BackgroundTransparency = 0.06
au.Root.UIStroke.Color = Color3.fromRGB(70, 78, 92)
au.Root.UIStroke.Transparency = 0.35
au.Root.ClipsDescendants = true
au.Title.Position = UDim2.fromOffset(gM, C and 10 or 14)
au.Title.Size = UDim2.new(1, -(gM * 2), 0, C and 20 or 24)
au.Title.TextSize = C and 14 or 16
i('UISizeConstraint', {MinSize = Vector2.new(math.min(280, acM), math.min(250, JN)), MaxSize = Vector2.new(520, 400), Parent = au.Root})
i('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(16, 18, 24),
BackgroundTransparency = 0.06,
ZIndex = 0,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)})
})


local yM = i('Frame', {
Size = UDim2.new(1, -(gM * 2), 0, acO),
Position = UDim2.fromOffset(gM, acN),
BackgroundColor3 = Color3.fromRGB(24, 27, 35),
BackgroundTransparency = 0.15,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Color = Color3.fromRGB(58, 66, 80), Transparency = 0.45, Thickness = 1})
})
local JR = C and 36 or 44
local acS = i('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(JR, JR),
Position = UDim2.new(0, C and 8 or 12, 0.5, 0),
BackgroundColor3 = Color3.fromRGB(32, 36, 46),
Parent = yM
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(82, 92, 110), Transparency = 0.35, Thickness = 1})
})
i('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
Parent = acS
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 0, 1, 0),
Size = UDim2.fromOffset(C and 9 or 11, C and 9 or 11),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = acS
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(24, 27, 35), Thickness = 2})
})

local yN = (C and 8 or 12) + JR + (C and 10 or 12)
local JS = br and ('@' .. br.Name) or j.Translate('UnavailableText')
local yO = br and tostring(br.UserId) or '0'
local aGq = br and tonumber(br.AccountAge) or 0
local aGr = abN()

i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yN, C and 8 or 11),
Size = UDim2.new(1, -(yN + (C and 76 or 106)), 0, C and 18 or 22),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = abK,
TextSize = C and 13 or 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(244, 246, 250),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yM
})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yN, C and 27 or 34),
Size = UDim2.new(1, -(yN + (C and 76 or 106)), 0, C and 14 or 16),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = `{JS}  •  ID {yO}`,
TextSize = C and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(152, 160, 174),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yM
})

local bjf = i('Frame', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, C and -8 or -12, 0.5, 0),
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, C and 22 or 24),
BackgroundColor3 = Color3.fromRGB(34, 39, 50),
Parent = yM
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(72, 82, 98), Transparency = 0.4, Thickness = 1}),
i('UIPadding', {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}),
i('TextLabel', {
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromScale(0, 1),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aGr,
TextSize = C and 10 or 11,
TextColor3 = Color3.fromRGB(215, 222, 234)
})
})


local aGs = i('Frame', {
Position = UDim2.fromOffset(gM, JP),
Size = UDim2.new(1, -(gM * 2), 0, acR),
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = au.Root
}, {
i('UIGridLayout', {
CellSize = UDim2.new(0.5, -(math.ceil(sy / 2) + 1), 0, JQ),
CellPadding = UDim2.fromOffset(sy, sy),
FillDirectionMaxCells = 2,
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local function nU(aGt, aGu, aGv, aGw, aGx, acT)
local iE = i('TextButton', {
LayoutOrder = aGt,
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(22, 25, 33),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = aGs
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Color = Color3.fromRGB(52, 59, 72), Transparency = 0.48, Thickness = 1})
})
local sz = JQ <= 32
local aGy = i('ImageLabel', {
Position = UDim2.fromOffset(C and 8 or 10, sz and 4 or (C and 5 or 7)),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(145, 155, 172),
Parent = iE
})
V.Utilities.Icons:SetIcon(aGy, aGu)
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 26, sz and 3 or (C and 4 or 6)),
Size = UDim2.new(1, -(C and 30 or 34), 0, 14),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aGv,
TextSize = C and 9 or 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 150, 165),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iE
})
local aGz = i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 8 or 10, sz and 14 or (C and 17 or 21)),
Size = UDim2.new(1, -(C and 16 or 20), 0, sz and 15 or (C and 16 or 19)),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aGw,
TextSize = sz and 11 or (C and 11 or 13),
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = aGx or Color3.fromRGB(238, 242, 248),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iE
})
if acT then
j.AddSignal(iE.MouseEnter, function()
cH:Create(iE, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(30, 34, 45)}):Play()
end)
j.AddSignal(iE.MouseLeave, function()
cH:Create(iE, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(22, 25, 33)}):Play()
end)
j.AddSignal(iE.MouseButton1Click, acT)
end
return aGz
end

local function acU()
local aGA, acV = pcall(function()
return aFj.Network.ServerStatsItem['Data Ping']:GetValue()
end)
if aGA and typeof(acV) == 'number' then
return math.max(0, math.floor(acV + 0.5))
end
return nil
end

nU(1, 'user', j.Translate('StatDisplayName'), abK)
nU(2, 'at-sign', j.Translate('StatUsername'), JS, nil, function()
if abL(br and br.Name or '') then
V:Notify {Title = j.Translate('StatUsername'), Content = `{j.Translate('CopiedPrefix')}: {JS}`, Duration = 2.5}
end
end)
nU(3, 'hash', j.Translate('StatUserId'), yO, nil, function()
if abL(yO) then
V:Notify {Title = j.Translate('StatUserId'), Content = `{j.Translate('CopiedPrefix')}: {yO}`, Duration = 2.5}
end
end)
nU(4, 'calendar', j.Translate('StatAccountAge'), `{j.FormatNumber(aGq)} {j.Translate('StatDaysSuffix')}`)

local acW = acU()
local acX = nU(5, 'gauge', j.Translate('StatFps'), '-- FPS', Color3.fromRGB(87, 214, 141))
local acY = nU(6, 'wifi', j.Translate('StatPing'), acW and (`{acW} ms`) or '-- ms', Color3.fromRGB(115, 200, 255))


local JT, yP = 0, 0
local JU = aFi.RenderStepped:Connect(function(aGB)
if not au.Root or not au.Root.Parent then
return
end
JT += 1
yP += aGB
if yP >= 0.35 then
local JV = math.max(1, math.floor((JT / yP) + 0.5))
JT, yP = 0, 0
acX.Text = `{JV} FPS`
acX.TextColor3 = JV >= 55 and Color3.fromRGB(87, 214, 141) or (JV >= 30 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
local yQ = acU()
if yQ then
acY.Text = `{yQ} ms`
acY.TextColor3 = yQ <= 95 and Color3.fromRGB(87, 214, 141) or (yQ <= 180 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
end
end
end)
au.Closing:Connect(function()
if JU then
JU:Disconnect()
JU = nil
end
end)


local aGC = j.DiscordCache and j.DiscordCache[nQ]
local function acZ(yR)
if yR and yR.members then
return `{j.FormatNumber(yR.online)} {j.Translate('DiscordOnlineWord')}  •  {j.FormatNumber(yR.members)} {j.Translate('DiscordMembersWord')}`
end
return `...`
end

local iF = i('TextButton', {
Position = UDim2.fromOffset(gM, aGp),
Size = UDim2.new(1, -(gM * 2), 0, acQ),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(24, 28, 38),
BackgroundTransparency = 0.1,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Color = Color3.fromRGB(64, 74, 96), Transparency = 0.4, Thickness = 1})
})
i('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 10 or 12, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = iF
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 28, 0),
Size = UDim2.new(0.45, -(C and 24 or 28), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = Jg,
TextSize = C and 10 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 162, 255),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iF
})
local ada = i('TextLabel', {
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, C and -10 or -12, 0, 0),
Size = UDim2.new(0.55, -(C and 12 or 16), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = acZ(aGC),
TextSize = C and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextColor3 = Color3.fromRGB(184, 194, 210),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iF
})
j.AddSignal(iF.MouseEnter, function()
cH:Create(iF, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(32, 37, 52)}):Play()
end)
j.AddSignal(iF.MouseLeave, function()
cH:Create(iF, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(24, 28, 38)}):Play()
end)
j.AddSignal(iF.MouseButton1Click, Jl)
task.spawn(function()
local adb = j.FetchDiscordInviteStats(nQ)
if adb and ada.Parent then
ada.Text = acZ(adb)
end
end)


au.ButtonHolderFrame.BackgroundTransparency = 1
au.ButtonHolderFrame.Frame.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
au.ButtonHolderFrame.Frame.BackgroundTransparency = 0.5
au.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, JO)
au.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -JO)
au.ButtonHolder.Size = UDim2.new(1, -(gM * 2), 0, acP)
au.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local kG, kH = au:Button(j.Translate('JoinDiscordBtn'), function()
Jl()
end), au:Button(j.Translate('Close'), function() end)
for _, kI in next, {kG, kH} do
kI.Frame.Size = UDim2.new(0.5, -5, 0, acP)
kI.Frame.UICorner.CornerRadius = UDim.new(0, 8)
kI.Frame.UIStroke.Transparency = 0.45
kI.Title.TextSize = C and 11 or 12
kI.Title.TextXAlignment = Enum.TextXAlignment.Left
kI.Title.Size = UDim2.new(1, -(C and 34 or 38), 1, 0)
kI.Title.Position = UDim2.fromOffset(C and 28 or 32, 0)
end
kG.Frame.BackgroundTransparency = 0
kG.Frame.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
kG.Frame.UIStroke.Color = Color3.fromRGB(122, 134, 255)
kG.Title.TextColor3 = Color3.fromRGB(255, 255, 255)
kG.HoverFrame.BackgroundTransparency = 1
kH.Frame.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
kH.Frame.BackgroundTransparency = 0.12
kH.Frame.UIStroke.Color = Color3.fromRGB(72, 80, 96)
kH.Title.TextColor3 = Color3.fromRGB(215, 220, 232)
kH.HoverFrame.BackgroundTransparency = 1

local aGD = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(255, 255, 255),
Parent = kG.Frame
})
V.Utilities.Icons:SetIcon(aGD, 'link')
local aGE = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(180, 188, 204),
Parent = kH.Frame
})
V.Utilities.Icons:SetIcon(aGE, 'x')
au:Open()
end
j.AddSignal(c.ProfileButton.MouseEnter, function()
cH:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.ProfileButton.MouseLeave, function()
cH:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.1}):Play()
end)
j.AddSignal(c.ProfileButton.MouseButton1Click, acL)
j.AddSignal(c.PlayerCardButton.MouseButton1Click, acL)
c.SidebarContainer = yw
c.ContentPanel = yA
c.BackgroundState = {
Image = '',
Media = nil,
Source = '',
ScaleMode = 'Crop',
ImageTransparency = 0,
OverlayTransparency = 0.78,
MenuTransparency = 0
}

local function nV()
local iG = c.BackgroundState
local aGF = {
Crop = Enum.ScaleType.Crop,
Fit = Enum.ScaleType.Fit,
Tile = Enum.ScaleType.Tile,
Stretch = Enum.ScaleType.Stretch
}
local aGG = aGF[iG.ScaleMode] or Enum.ScaleType.Crop
local gN = math.clamp(tonumber(iG.MenuTransparency) or 0, 0, 0.9)
if iG.Image ~= '' then
local aGH = math.clamp(iG.ImageTransparency + gN * (1 - iG.ImageTransparency), 0, 1)
c.AcrylicPaint.SetBackground(iG.Media or iG.Image, aGG, aGH)
c.AcrylicPaint.CustomBackground.ResampleMode = Enum.ResamplerMode.Default
c.AcrylicPaint.CustomBackground.ImageColor3 = Color3.fromRGB(255, 255, 255)
local yS = math.clamp(iG.OverlayTransparency, 0.05, 1)
local aGI = math.clamp(yS + gN * (1 - yS), 0.05, 1)
c.AcrylicPaint.Frame.BackgroundTransparency = 1
c.AcrylicPaint.SetOverlayAlpha(aGI)
local adc = math.clamp(0.20 + yS * 0.80, 0.2, 1)
local add = math.clamp(0.16 + yS * 0.84, 0.16, 1)
yw.BackgroundTransparency = math.clamp(adc + gN * (1 - adc), 0.16, 1)
yA.BackgroundTransparency = math.clamp(add + gN * (1 - add), 0.08, 1)
else
c.AcrylicPaint.Frame.BackgroundTransparency = math.clamp(0.9 + gN * 0.1, 0.9, 1)
c.AcrylicPaint.SetBackground('', Enum.ScaleType.Crop, 0)
if gN > 0 then
c.AcrylicPaint.SetOverlayAlpha(math.clamp(0.45 + gN * 0.53, 0.45, 0.98))
else
c.AcrylicPaint.SetOverlayAlpha(nil)
end
yw.BackgroundTransparency = math.clamp(0.16 + gN * 0.84, 0.16, 0.97)
yA.BackgroundTransparency = math.clamp(0.08 + gN * 0.92, 0.08, 0.97)
end
if c.AcrylicPaint.SetPaused then
local aGJ = c.Root and not c.Root.Visible or false
c.AcrylicPaint.SetPaused(c.Minimized == true or aGJ or V.IntroPlaying == true)
end
end

function c:SetWindowTransparency(ade, aGK)
if typeof(ade) == 'number' then
c.BackgroundState.MenuTransparency = math.clamp(ade, 0, 0.85)
nV()
if not aGK then
j.SaveSettings({WindowTransparency = c.BackgroundState.MenuTransparency})
end
end
end

function c:SetTransparency(aGL, aGM)
c:SetWindowTransparency(aGL, aGM)
end

function c:SetBackgroundScale(JW, aGN)
if typeof(JW) == 'string' then
c.BackgroundState.ScaleMode = JW
nV()
if not aGN then
j.SaveSettings({BackgroundScaleMode = JW})
end
end
end

function c:SetBackgroundTransparency(adf, aGO)
if typeof(adf) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(adf, 0, 1)
nV()
if not aGO then
j.SaveSettings({BackgroundTransparency = c.BackgroundState.ImageTransparency})
end
end
end

function c:SetBackgroundOverlay(adg, aGP)
if typeof(adg) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(adg, 0.05, 1)
nV()
if not aGP then
j.SaveSettings({BackgroundOverlay = c.BackgroundState.OverlayTransparency})
end
end
end

local yT = 0

function c:ResetBackground(aGQ, aGR)
yT += 1
c.BackgroundState.Source = ''
c.BackgroundState.Image = ''
c.BackgroundState.Media = nil
nV()
if not aGR then
j.SaveSettings({BackgroundSource = ''})
end
if not aGQ then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgCleared'),
Duration = 3
}
end
end

c.AcrylicPaint.OnVideoTooLong = function()
c:ResetBackground(true)
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgVideoTooLong'),
Duration = 4
}
end

function c:SetBackgroundImage(aGS, cn)
cn = typeof(cn) == 'table' and cn or {}
if cn.ScaleMode then
c.BackgroundState.ScaleMode = cn.ScaleMode
end
if typeof(cn.Transparency) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(cn.Transparency, 0, 1)
end
if typeof(cn.Overlay) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(cn.Overlay, 0.05, 1)
end
local nW = Jm(aGS)
if nW == '' then
c:ResetBackground(cn.Silent, cn.SkipSave)
return
end
yT += 1
local aGT = yT
c.BackgroundState.Source = nW
local aGU = nW:match('^https?://') ~= nil
if aGU and not cn.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgDownloading'),
Duration = 2
}
end
task.spawn(function()
local aGV, nX = j.ResolveMediaAsset(nW, 'rezhub_bg')
if aGT ~= yT then
return
end
if aGV and typeof(nX) == 'table' then
c.BackgroundState.Media = nX
c.BackgroundState.Image = (nX.uri and nX.uri ~= '' and nX.uri) or nW
nV()
if c._bgListListeners then
for _, aGW in next, c._bgListListeners do
task.spawn(aGW)
end
end
if not cn.SkipSave then
j.SaveSettings({
BackgroundSource = nW,
BackgroundScaleMode = c.BackgroundState.ScaleMode,
BackgroundTransparency = c.BackgroundState.ImageTransparency,
BackgroundOverlay = c.BackgroundState.OverlayTransparency
})
end
if not cn.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgApplied'),
Duration = 3
}
end
elseif not cn.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = nX or j.Translate('SettingsBgInvalid'),
Duration = 4
}
end
end)
end

local nY, aGX, JX = dp(sl.Tab):Init(c), 0.15, 0
c.TabManager = nY
j.AddSignal(c.SearchBox.Input:GetPropertyChangedSignal'Text', function()
JX += 1
local aGY = JX
task.delay(aGX, function()
if aGY ~= JX then
return
end
nY:ApplySearch(c.SearchBox.Input.Text)
end)
end)

function c:Tab(JY)
return nY:New(JY.Title, JY.Icon, c.TabHolder, JY)
end

function c:AddTab(aGZ)
return c:Tab(aGZ)
end

function c:CreateTab(aHa)
return c:Tab(aHa)
end

function c:SelectTab(aHb)
nY:SelectTab(aHb)
end
j.AddSignal(c.TabHolder:GetPropertyChangedSignal'CanvasPosition', function()
yC = nY:GetCurrentTabPos() + Je
Ju = 0
c.SelectorPosMotor:setGoal(gH(nY:GetCurrentTabPos()))
end)
return c
end
end)()
end,




[13] = function()
local bjg, adh, JZ = g(13)
return (function(...)
local adi = adh.Parent
local E, nZ = JZ(adi.Modules.Creator), JZ(adi.Modules.Layout)
local t = E.New
local oa = game:GetService('TweenService')
local kJ = {}
for _, aHc in next, adh:GetChildren() do
kJ[#kJ + 1] = JZ(aHc)
end

local sA = {}
sA.__index = sA
sA.__type = 'Banner'

local function aHd(Q)
local aHe = game:GetService('RunService')
local yU, cL, kK = Q.library, Q.window, Q.scrollFrame
local yV, aHf, O, S = Q.cardFrame, Q.headerWrap, Q.bannerImg, Q.popoutImg
local B, ed = Q.popoutState, Q.recomputePopout


local adj = t('UIGradient', {
Rotation = 22,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 225, 255)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 210, 255))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.36, 0.96),
NumberSequenceKeypoint.new(0.5, 0.88),
NumberSequenceKeypoint.new(0.64, 0.96),
NumberSequenceKeypoint.new(1, 1)
}),
Offset = Vector2.new(-1.1, 0)
})
local adk = t('Frame', {
Name = 'BannerAmbientShimmer',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
Visible = Q.animated and not Q.loopScene,
Active = false,
Selectable = false,
ZIndex = 3,
Parent = O
}, {adj})

local x = nil
local co
local adl
local iH
local kL, fC, ob = 0, 0, false
local dq = false
local cc = typeof(Q.bannerAtlas) == 'table' and Q.bannerAtlas or nil
local eN = cc and typeof(cc.Pages) == 'table' and cc.Pages or nil
local yW = 0
local gO = nil
local fD, cM = false, 0
local sB, oc, od = true, false, 0
local sC, oe = 1, 0
local eO = typeof(O) == 'Instance' and typeof(S) == 'Instance'
local iI, gP = nil, nil
local yX, of = 0, 0
local sD, sE = -1, -1
local adm, adn, ado, bjh = -99999, -99999, -1, nil
local sF = {}

local function aHg(Ka)
if not eO or not Ka then return nil end
local Kb = Ka:FindFirstChild('_RezStageFeather')
if not Kb then
Kb = t('UIGradient', {
Name = '_RezStageFeather',
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.055, 0),
NumberSequenceKeypoint.new(0.945, 0),
NumberSequenceKeypoint.new(1, 1)
}),
Enabled = false,
Parent = Ka
})
end
return Kb
end

local function Kc()
if typeof(iI) == 'table' then
for _, Kd in ipairs(iI) do
if Kd.label and Kd.label.Parent then Kd.label:Destroy() end
end
end
if typeof(gP) == 'table' then
for _, Ke in ipairs(gP) do
if Ke.label and Ke.label.Parent then Ke.label:Destroy() end
end
end
iI, gP = nil, nil
B.BodyPool = nil
B.PopoutPool = nil
yX, of = 0, 0
sD, sE = -1, -1
sF = {}
if eO then
O.ImageTransparency = 0
S.ImageTransparency = 0
end
end

local function adp(yY)
if not yY or not yY.label then return false end
if yY.uri == '' then return false end
if not eO then return true end
local aHh, aHi = pcall(function() return yY.label.IsLoaded end)
return aHh and aHi == true
end

local function adq(aHj, aHk, Kf, aHl)
if not eO or typeof(Kf) ~= 'table' or #Kf == 0 then
return nil
end
local adr = {}
for yZ, aHm in ipairs(Kf) do
local Kg = tostring(aHm or '')
local ads = t('ImageLabel', {
Name = aHk .. tostring(yZ),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = Kg,


ImageTransparency = (yZ <= 3 and Kg ~= '') and 0.999 or 1,
ScaleType = Enum.ScaleType.Stretch,
Active = false,
Selectable = false,
Visible = true,
ZIndex = aHl,
Parent = aHj
})
local Kh = aHg(ads)
if Kh and B.StageMaskGrad then
Kh.Enabled = B.StageMaskGrad.Enabled
end
adr[yZ] = {label = ads, grad = Kh, page = yZ, uri = Kg, warmFrames = 0, preloaded = false}
end
return adr
end

local function aHn(iJ)
if not eO or not iJ or iJ.uri == '' or sF[iJ.uri] then
return
end
sF[iJ.uri] = true
task.spawn(function()
local aHo, Ki = pcall(function() return game:GetService('ContentProvider') end)
if aHo and Ki and iJ.label and iJ.label.Parent then
pcall(Ki.PreloadAsync, Ki, {iJ.label})
iJ.preloaded = true
end
end)
end

local function adt(za)
if not eO or typeof(za) ~= 'table' or #za == 0 then
return
end
local zb = {}
for _, og in ipairs(za) do
if og.uri ~= '' and og.label and og.label.Parent and not sF[og.uri] then
sF[og.uri] = true
zb[#zb + 1] = og.label
end
end
if #zb == 0 then return end
task.spawn(function()
local aHp, Kj = pcall(function() return game:GetService('ContentProvider') end)
if aHp and Kj then
pcall(Kj.PreloadAsync, Kj, zb)
for _, aHq in ipairs(za) do
aHq.preloaded = true
end
end
end)
end

local function adu(kM, aHr, oh, Kk, Kl, zc, dr, aHs, adv)
if not kM or #kM == 0 or not aHr then return dr end
local adw = #kM
local cd = kM[oh]
if not cd then return dr end


if not adv and oh == dr and dr > 0 then
cd.label.ImageRectOffset = Kk
cd.label.ImageRectSize = Kl
cd.label.ImageTransparency = zc
return dr
end


local Km = {}
local aHt = math.min(3, math.max(0, adw - 1))
for aHu = 1, aHt do
local Kn = ((oh - 1 + aHu) % adw) + 1
Km[Kn] = true
local fE = kM[Kn]
if fE and fE.label then
if fE.label.Size ~= UDim2.fromScale(1, 1) then
fE.label.Size = UDim2.fromScale(1, 1)
end
if Kn ~= dr then
fE.label.ZIndex = 1
fE.label.ImageTransparency = (fE.uri ~= '') and 0.999 or 1
end
if adp(fE) then
fE.warmFrames = (fE.warmFrames or 0) + 1
end
end
end

local adx = adp(cd)
local aHv = adx and ((oh == dr) or cd.preloaded or (cd.warmFrames or 0) >= 2 or dr == 0)

if aHv then
local Ko = dr
dr = oh
for ady, cp in ipairs(kM) do
if cp == cd then
cp.label.Size = UDim2.fromScale(1, 1)
cp.label.ImageRectOffset = Kk
cp.label.ImageRectSize = Kl
cp.label.ImageTransparency = zc
cp.label.ZIndex = 3
elseif (not adv) and aHs and ady == Ko and Ko > 0 and Ko ~= oh then
cp.label.Size = UDim2.fromScale(1, 1)
cp.label.ImageTransparency = zc
cp.label.ZIndex = 2
elseif Km[ady] and cp.uri ~= '' then
cp.label.Size = UDim2.fromScale(1, 1)
cp.label.ImageTransparency = 0.999
cp.label.ZIndex = 1
else
cp.label.ImageTransparency = 1
cp.label.ZIndex = 1
end
end
else

if cd.uri ~= '' then
cd.label.Size = UDim2.fromScale(1, 1)
cd.label.ImageTransparency = 0.999
cd.label.ZIndex = 1
if adx then
cd.warmFrames = (cd.warmFrames or 0) + 1
else
aHn(cd)
end
end
for adz, iK in ipairs(kM) do
if adz == dr and dr > 0 then
iK.label.Size = UDim2.fromScale(1, 1)
iK.label.ImageRectOffset = Kk
iK.label.ImageRectSize = Kl
iK.label.ImageTransparency = zc
iK.label.ZIndex = 3
elseif iK ~= cd and not Km[adz] then
iK.label.ImageTransparency = 1
iK.label.ZIndex = 1
end
end
end
return dr
end

local function aHw(Kp, Kq)
Kc()
if not eO then return end
local adA = typeof(Kp) == 'table' and #Kp > 0
local adB = typeof(Kq) == 'table' and #Kq > 1
if not adA and not adB then return end
if adA then
iI = adq(O, 'BodyPoolSlot_', Kp, 1)
B.BodyPool = iI
adt(iI)
end
if adB then
gP = adq(S, 'PopoutPoolSlot_', Kq, 1)
B.PopoutPool = gP
adt(gP)
end
end

local function adC()
if not x then
O.ClipsDescendants = true
x = t('VideoFrame', {
Name = 'BannerVideo',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Looped = true,
Playing = false,
Volume = 0,
Visible = false,
ZIndex = 2,
Parent = O
})
if Q.loopScene then

co = t('ImageLabel', {
Name = 'VideoPoster', Parent = O, Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1, ZIndex = 3, ScaleType = O.ScaleType,
Image = O.Image, Visible = false
})
end
iH = function()

if Q.loopScene or not x or not O then return end
local iL = O.AbsoluteSize
if iL.X <= 4 or iL.Y <= 4 then return end
local ee = B.Metrics
if ee and ee.mode == 'SceneSync' and ee.bgVisW > 0 and ee.bgVisH > 0 then
x.AnchorPoint = Vector2.zero
x.Size = UDim2.fromOffset(iL.X * ee.bgW / ee.bgVisW, iL.Y * ee.bgH / ee.bgVisH)
x.Position = UDim2.fromOffset(-iL.X * ee.bgRectX / ee.bgVisW, -iL.Y * ee.bgRectY / ee.bgVisH)
return
end
x.AnchorPoint = Vector2.new(0.5, 0.5)
x.Position = UDim2.fromScale(0.5, 0.5)
local oi = x.Resolution
local adD = (oi and oi.X > 4) and oi.X or 768
local adE = (oi and oi.Y > 4) and oi.Y or 464
local adF = math.max(iL.X / adD, iL.Y / adE)
x.Size = UDim2.fromOffset(math.ceil(adD * adF) + 2, math.ceil(adE * adF) + 2)
end
x:GetPropertyChangedSignal('Resolution'):Connect(iH)
O:GetPropertyChangedSignal('AbsoluteSize'):Connect(iH)
pcall(function()
if x.Loaded then
x.Loaded:Connect(iH)
end
end)
x:GetPropertyChangedSignal('TimeLength'):Connect(function()
if not Q.loopScene and x and typeof(x.TimeLength) == 'number' and x.TimeLength > 30.5 then
x.Playing = false
x.Visible = false
x.Video = ''
end
end)
iH()
end
return x
end

local function sG(aHx)
if Q.ambientImg and typeof(Q.ambientImg) == 'Instance' then
Q.ambientImg.Image = tostring(aHx or '')
end
end


local aV = Q.loopScene
local Kr, sH, sI, Ks
local cN, cO
local function aHy()
cN = nil
if cO then cO.Visible=false; cO.Image='' end
end
local function Kt(aHz, Ku)
if not aI.preview or fD or Ku ~= cM then return end
local aHA, Kv = pcall(aI.preview, aHz.Key)
if not aHA or not Kv or fD or Ku ~= cM then return end
local adG = game:GetService('ContentProvider')
pcall(adG.PreloadAsync, adG, Kv.pages)
if fD or Ku ~= cM or not O.Parent then return end
if not cO then
cO = t('ImageLabel', {
Name='BannerFrames', Parent=O, Size=UDim2.fromScale(1,1), Visible=false,
ZIndex=3, BackgroundTransparency=1, ImageRectSize=Vector2.new(320,180)
})
end
cN = Kv
end
local function aHB(aHC)
if not cN then return end
if not Q.animated then cO.Visible=false; return end
cN.clock = (cN.clock + math.min(aHC,0.1)) % (cN.frames/12)
local sJ = math.floor(cN.clock*12) % cN.frames
if not cO.Visible then cO.Visible=true end
if sJ == cN.last then return end
local adH = math.floor(sJ/15)+1
if cO.Image ~= cN.pages[adH] then cO.Image = cN.pages[adH] end
cO.ImageRectOffset=Vector2.new((sJ%3)*320,math.floor((sJ%15)/3)*180)
cN.last = sJ
end
local function adI(iM, Kw, adJ)
local function oj()
return not fD and Kw == cM and O.Parent ~= nil
end
if not oj() then return end
if not adJ and aI.fetch('posters') and oj() then
local aHD, zd = pcall(iM.Asset, iM.Poster)
if aHD and type(zd) == 'string' and zd ~= '' then
local adK = game:GetService('ContentProvider')
pcall(adK.PreloadAsync, adK, {zd})
if oj() then O.Image = zd end
end
end
if not oj() or not Q.animated then return end
if (aI.usePreview and aI.usePreview[iM.Key]) or not aI.fetch('video-' .. iM.Key) then
Kt(iM,Kw)
return
end
if not oj() then return end
local aHE, Kx = pcall(iM.Asset, iM.Video, adJ)
if not oj() then return end
if not aHE or type(Kx) ~= 'string' or Kx == '' then Kt(iM,Kw); return end

pcall(function()
local Ky = adC()
Ky.Visible, Ky.Playing = false, false
if co then co.Image = O.Image end
Ky.Video = Kx
end)
end

local function Kz(aHF, ok)
if aV then
cM += 1
kL, fC, ob, dq = 0, 0, false, false
if co then co.Visible = false end
if x then
x.Playing, x.Visible = false, false
x.Video = ''
end
if O.Image == '' then O.Image = Q.backgroundFallback or '' end
O.Visible = true
S.Visible = false
aHy()
Ks = false
sI = aV
if ed then ed() end
return
end
cM = cM + 1
local aHG = cM
gO = nil
sC, oe = 1, 0
kL, fC, ob, dq = 0, 0, false, false
yW = 0
sD, sE = -1, -1
if x then
x.Playing = false
x.Visible = false
x.Video = ''
end
local ze = tostring(aHF or '')
if ze == '' then
local adL = (typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '') and Q.backgroundFallback or ''
E.ApplyImageSource(O, adL, adL ~= '' and ((ok or 'rezhub_banner') .. '_fb') or ok, nil, function()
sG(O.Image)
if ed then ed() end
end)
return
end
local ol = ze:lower()
if ol:match('%.gif[%?#]?') or ol:match('%.gif$') or ol:match('%.mp4[%?#]?') or ol:match('%.mp4$') or ol:match('%.webm[%?#]?') or ol:match('%.webm$') then
if typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '' then
E.ApplyImageSource(O, Q.backgroundFallback, (ok or 'rezhub_banner') .. '_fb', nil, function()
sG(O.Image)
if ed then ed() end
end)
end
task.spawn(function()
local aHH, fF = E.ResolveMediaAsset(ze, ok or 'rezhub_banner')
if fD or aHG ~= cM or not aHH or typeof(fF) ~= 'table' or not O.Parent then
return
end
if fF.kind == 'video' then
local KA = adC()
KA.Video = fF.uri
KA.Visible = false
KA.Playing = false
if typeof(Q.backgroundFallback) ~= 'string' or Q.backgroundFallback == '' then
O.Image = ''
end
O.Visible = true
elseif fF.kind == 'atlas' then
gO = fF
O.Image = fF.uri
sG(fF.uri)
O.ScaleType = Enum.ScaleType.Stretch
O.ImageRectOffset = Vector2.zero
O.ImageRectSize = Vector2.new(fF.cellW or 1, fF.cellH or 1)
O.Visible = true
else
E.ApplyImageSource(O, fF.uri, ok, nil, function()
sG(O.Image)
if ed then ed() end
end)
end
end)
else
E.ApplyImageSource(O, ze, ok, nil, function()
sG(O.Image)
if ed then ed() end
end)
end
end

local sK = {}
local sL = {}
local KB, KC = 1, 0
local aHI = tonumber(Q.frameFps) or 12
local function adM(KD, adN, adO)
if typeof(KD) ~= 'table' or #KD == 0 then
return
end
task.spawn(function()
local adP = game:GetService('ContentProvider')
local zf = {}
for adQ, aHJ in ipairs(KD) do
local eP = tostring(aHJ or '')
local om = nil
if eP:match('^rbxassetid://') or eP:match('^rbxthumb://') or eP:match('^rbxasset://') then
om = eP
elseif #eP > 160 and not eP:match('^https?://') and not eP:find('/') and not eP:find('\\') then
local aHK = string.format('Rez/img_cache/%s_f%d.webp', adO, adQ)
om = E.EnsureEmbeddedAsset(aHK, eP)
elseif eP ~= '' then
local aHL, KE = E.ResolveMediaAsset(eP, adO .. '_f' .. adQ)
if aHL and typeof(KE) == 'table' and KE.uri ~= '' then
om = KE.uri
end
end
if om and om ~= '' then
zf[#zf + 1] = om
end
end
local aHM = pcall(adP.PreloadAsync, adP, zf)
if aHM and not fD then
for _, aHN in ipairs(zf) do adN[#adN + 1] = aHN end
end
end)
end
adM(Q.bannerFrames, sK, tostring(Q.bannerCacheKey or 'banner_seq'))
adM(Q.popoutFrames, sL, tostring(Q.bannerCacheKey or 'banner_seq') .. '_pop')

local gQ = 0
local on = 1
local kN = 0
local adR = 3.2
local gR = 0
local iN = 0
local KF = 0
local oo = false
local adS = 0
local zg = 0

local function adT(adU)
if typeof(adU) == 'table' then
cc = adU
eN = typeof(cc.Pages) == 'table' and cc.Pages or nil
end
od = od + 1
local aHO = od
local KG = B.AtlasPages
local op = {}
for _, aHP in ipairs(typeof(KG) == 'table' and KG or {}) do op[#op + 1] = aHP end
for _, aHQ in ipairs(eN or {}) do op[#op + 1] = aHQ end
oc = false
zg, on, kN, gQ = 0, 1, 0, 0
sD, sE = -1, -1
if #op == 0 then
Kc()
sB = true
return
end
aHw(eN, KG)
if not eO then
sB = false
task.spawn(function()
local adV = game:GetService('ContentProvider')
local KH = false
local adW = pcall(adV.PreloadAsync, adV, op, function(_, aHR)
if aHR ~= Enum.AssetFetchStatus.Success then KH = true end
end)
if fD or aHO ~= od then return end
sB, oc = adW and not KH, not adW or KH
if oc then warn('[Rez Hub] Banner atlas could not be preloaded; keeping the video/fallback.') end
end)
return
end
sB = true
end
adT()

if aV and cL and cL.PostMinimized then
Kr = cL.PostMinimized:Connect(function(_, adX)
if fD then return end
sH = adX and 0 or nil
if not adX and x then x.Playing = false end
end)
end
local function aHS(aHT)
if sH then
sH += math.min(aHT, 1/15)
if sH < .18 then return end
sH = nil
local kO = aV.Next(aV.Key)
if kO and kO.Key ~= aV.Key then
aV = kO
B.BannerMeta = kO.Size
B.BannerRaw = kO.Poster
Kz(kO.Poster, 'rez_video_' .. kO.Key)
end
end
if sI then
local aHU = sI
sI = nil
task.defer(adI, aHU, cM)
end
end
local function adY(aHV)
if (yU and (yU.Unloaded or yU.IntroPlaying))
or not yV.Parent or not S.Parent then
if aV then S.Visible = false end
if x then x.Playing = false end
oo = false
return
end
if cL and (cL.Minimized or not cL.Root or not cL.Root.Visible) then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
oo = false
return
end
local aHW = (not kK) or kK.Visible
if not aHW or not yV.Visible then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
oo = false
return
end

local gS = yV.AbsolutePosition
local aHX = yV.AbsoluteSize
local KI = aHX.X
if KI <= 4 then
if aV then S.Visible=false end
return
end

local adZ = B.ComputedBannerHeight or B.BannerHeight or aHf.AbsoluteSize.Y
local zh = B.ComputedPopoutHeight or B.PopoutHeight or 0
local aea = 0
local aeb = false
if kK then
local KJ = kK.AbsolutePosition.Y
local aHY = KJ + kK.AbsoluteSize.Y
aea = math.max(0, KJ - gS.Y)
if (gS.Y + adZ + 20) < KJ or (gS.Y - zh) > aHY then
aeb = true
end
end
if aeb then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
oo = false
return
end

if (not oo) or math.abs(KI - adS) > 0.25 then
if aV then B.ForceRecompute = true end
adS = KI
oo = true
ed()
if iH then iH() end
end
local zi = B.MetricsDirty == true

if not sB and not oc then
S.Visible = false
if x then x.Playing = false end
return
end

local gT = math.max(0, tonumber(aHV) or 0)

if not aV and not B.UseOverlaySync and S.Image ~= '' then S.Visible = true end
if x and not Q.animated then

fC, ob, dq = 0, false, false
if x.Playing then x.Playing = false end
if x.Visible then x.Visible = false end
if co and co.Visible then co.Visible = false end
elseif x and x.Video ~= '' then
if B.Metrics ~= adl then
adl = B.Metrics
iH()
end
if not x.Playing then x.Playing = true end
local aHZ, aIa = pcall(function() return x.IsLoaded end)
local aec = math.max(0, tonumber(x.TimePosition) or 0)
if math.abs(aec - kL) > 0.0001 then
ob, fC = true, 0
else
fC = fC + gT
end
kL = aec

dq = aHZ and aIa == true and ob and fC < 0.5
if co then
if co.Visible == dq then co.Visible = not dq end
if not x.Visible then x.Visible = true end
if aV and not Ks and not ob and fC > 3 and aI.asset then
Ks = true
x.Playing, x.Video = false, ''
kL, fC = 0, 0
task.spawn(adI, aV, cM, true)
elseif fC > 8 then
x.Playing, x.Visible = false, false
x.Video = ''
co.Visible = false
if aV and aI.usePreview then
aI.usePreview[aV.Key] = true
task.defer(Kt,aV,cM)
end
end
else
x.Visible = dq
end
else
dq = false
end
if Q.animated then
gQ = dq and kL or gQ + gT
end
if aV then
aHS(gT)
aHB(gT)
if S.Visible then S.Visible = false end
return
end
if eN and #eN > 0 and not dq and not oc then
local sM = math.max(1, tonumber(cc.Columns or cc.Cols) or 1)
local aIb = math.max(1, tonumber(cc.Rows) or 1)
local sN = math.max(1, tonumber(cc.FramesPerPage) or sM * aIb)
local aIc = math.max(1, tonumber(cc.TotalFrames) or #eN * sN)
local oq = math.floor(gQ * math.max(1, tonumber(cc.Fps) or 24)) % aIc
local bs = B.Metrics
if not eO or not iI then
local zj = math.min(#eN, math.floor(oq / sN) + 1)
local aed = oq % sN
local zk, zl = tonumber(cc.SceneWidth) or 512, tonumber(cc.SceneHeight) or 309
local aee, aef, aeg, aeh = 0, 0, zk, zl
if bs and bs.mode == 'SceneSync' then
aee, aef = bs.bgRectX * zk / bs.bgW, bs.bgRectY * zl / bs.bgH
aeg, aeh = bs.bgVisW * zk / bs.bgW, bs.bgVisH * zl / bs.bgH
end
local aId = Vector2.new((aed % sM) * zk + aee, math.floor(aed / sM) * zl + aef)
local aIe = Vector2.new(aeg, aeh)
if zj ~= yW or O.Image ~= eN[zj] then
yW = zj
O.Image = eN[zj]
end
O.ScaleType = Enum.ScaleType.Stretch
O.ImageRectOffset = aId
O.ImageRectSize = aIe
elseif oq ~= sD or zi then
sD = oq
local aei = math.min(#eN, math.floor(oq / sN) + 1)
local aej = oq % sN
local zm, zn = tonumber(cc.SceneWidth) or 512, tonumber(cc.SceneHeight) or 309
local aek, ael, aem, aen = 0, 0, zm, zn
if bs and bs.mode == 'SceneSync' then
aek, ael = bs.bgRectX * zm / bs.bgW, bs.bgRectY * zn / bs.bgH
aem, aen = bs.bgVisW * zm / bs.bgW, bs.bgVisH * zn / bs.bgH
end
local aIf = Vector2.new((aej % sM) * zm + aek, math.floor(aej / sM) * zn + ael)
local aIg = Vector2.new(aem, aen)
local aIh = adu(iI, eN, aei, aIf, aIg, 0, yX, true, zi)
yX = aIh
O.ImageTransparency = (yX > 0) and 1 or 0
yW = aei
end
elseif not dq and (#sK > 1 or #sL > 1) then
KC = KC + gT
KB = math.floor(KC * math.max(1, aHI))
if #sK > 1 then
O.Image = sK[(KB % #sK) + 1]
end
if #sL > 1 then
S.Image = sL[(KB % #sL) + 1]
end
elseif not dq and gO then
oe = oe + gT
local aeo = math.max(1, gO.count or 1)
for _ = 1, aeo do
local aep = math.max(0.01, tonumber((gO.delays or {})[sC]) or 0.08)
if oe < aep then break end
oe = oe - aep
sC = (sC % aeo) + 1
end
local aeq = sC - 1
local aer = math.max(1, gO.cols or 1)
O.ImageRectOffset = Vector2.new((aeq % aer) * gO.cellW, math.floor(aeq / aer) * gO.cellH)
end

if oc then
S.Visible = false
return
end

local kP = 0
if B.UseOverlaySync then
local aes = cL.PopoutOverlay
if not aes or S.Image == '' then
if S.Visible then S.Visible = false end
return
end
local bji = aes.AbsolutePosition
local aIi = (cL.ContainerAnim and cL.ContainerAnim.Visible) and cL.ContainerAnim.GroupTransparency or 0
local aIj = math.clamp(aea / math.max(24, adZ * 0.55), 0, 1)
kP = 1 - ((1 - aIi) * (1 - aIj))
if kP >= 0.98 then
S.Visible = false
return
end
S.Visible = true
S.ImageTransparency = kP
end

local kQ = typeof(B.AtlasPages) == 'table' and #B.AtlasPages > 0 and B.AtlasPages or nil
local eQ = math.max(1, tonumber(B.AtlasCols) or 1)
local kR = math.max(1, tonumber(B.AtlasRows) or 1)
local KK = kQ ~= nil
local aIk = KK or ((eQ * kR) > 1)
local aet = Q.animated and (aIk or (not gO and not (x and x.Visible)))
local aeu = KK or B.PureAtlas == true
adk.Visible = aet and not aeu and not (x and x.Visible)
if not aet then
if B.UseOverlaySync then
local aev = cL.PopoutOverlay.AbsolutePosition
S.Position = UDim2.fromOffset(math.floor(gS.X - aev.X + 0.5), math.floor(gS.Y - aev.Y - zh + 0.5))
end
return
end

if adk.Visible then
adj.Offset = Vector2.new(-1.1 + ((gQ * 0.16) % 2.2), 0)
end

local aew = true
local ot = -1

if KK then
local KL = math.max(1, tonumber(B.FramesPerPage) or (eQ * kR))
local aIl = math.max(1, tonumber(B.TotalFrames) or (#kQ * KL))
local aex = gQ
if dq then aex = kL end
on = (math.floor(aex * math.max(1, tonumber(B.WaveFps) or 8.0)) % aIl) + 1
ot = on - 1
aew = (ot ~= sE) or (math.abs(kP - ado) > 0.005) or zi
sE = ot
ado = kP
local KM = math.min(#kQ, math.floor(ot / KL) + 1)
local aey = ot % KL
B.AtlasCol = aey % eQ
B.AtlasRow = math.floor(aey / eQ)
if not eO or not gP then
if KM ~= zg then
zg = KM
local zo = kQ[KM]
if typeof(zo) == 'string' and zo ~= '' and S.Image ~= zo then
S.Image = zo
end
end
end
elseif (eQ * kR) > 1 then
local aez = B.WaveFrames or {1, 2, 3, 4, 3, 2}
local aeA = B.BlinkFrames or {5, 6, 5}
local KN = 1 / math.max(1, tonumber(B.WaveFps) or 7.0)
kN = kN + gT
if kN >= KN then
local aeB = math.floor(kN / KN)
kN = kN - aeB * KN
on = ((on - 1 + aeB) % #aez) + 1
end

local KO = aez[on] or 1
if gR == 0 then
iN = iN + gT
if iN >= adR then
iN = 0
gR = 1
KF = (math.random() < 0.24) and 1 or 0
end
else
iN = iN + gT
if iN >= 0.055 then
iN = 0
gR = gR + 1
if gR > #aeA then
if KF > 0 then
KF = 0
gR = 1
else
gR = 0
adR = 3.2 + math.random() * 2.6
end
end
end
if gR > 0 then
KO = aeA[gR] or KO
end
end

local aeC = math.max(0, KO - 1)
B.AtlasCol = aeC % eQ
B.AtlasRow = math.floor(aeC / eQ)
end

local W = B.Metrics
if not W then
return
end

if aeu then
local aIm = tonumber(B.StageX) or 0
if B.UseOverlaySync then
local aeD = cL.PopoutOverlay.AbsolutePosition
local KP = math.floor(gS.X - aeD.X + aIm + 0.5)
local KQ = math.floor(gS.Y - aeD.Y - zh + 0.5)
if KP ~= adm or KQ ~= adn then
adm, adn = KP, KQ
S.Position = UDim2.fromOffset(KP, KQ)
end
end
if eO and gP and kQ then
if aew then
local aIn = math.max(1, tonumber(B.FramesPerPage) or (eQ * kR))
local aIo = math.max(0, ot)
local aeE = math.min(#kQ, math.floor(aIo / aIn) + 1)
local aeF = (B.AtlasCol or 0) * (W.fgCellW or 0)
local aeG = (B.AtlasRow or 0) * (W.fgCellH or 0)
local aIp = (W.mode == 'SceneSync')
and Vector2.new(aeF + (W.fgRectX or 0), aeG + (W.fgRectY or 0))
or (((eQ * kR) > 1 and (W.fgCellW or 0) > 0) and Vector2.new(aeF, aeG) or Vector2.zero)
of = adu(gP, kQ, aeE, aIp, S.ImageRectSize, kP, of, false, zi)
S.ImageTransparency = (of > 0) and 1 or kP
zg = of > 0 and of or aeE
end
else
local aeH = (B.AtlasCol or 0) * (W.fgCellW or 0)
local aeI = (B.AtlasRow or 0) * (W.fgCellH or 0)
if W.mode == 'SceneSync' then
S.ImageRectOffset = Vector2.new(aeH + (W.fgRectX or 0), aeI + (W.fgRectY or 0))
elseif (eQ * kR) > 1 and (W.fgCellW or 0) > 0 then
S.ImageRectOffset = Vector2.new(aeH, aeI)
end
end
B.MetricsDirty = false
if S.Rotation ~= 0 then
S.Rotation = 0
end
return
end
B.MetricsDirty = false


local zp = math.sin(gQ * 1.15)
local aeJ = math.sin(gQ * 1.65)
if W.mode == 'SceneSync' then
local KR = B.InpaintedBackground == true
local aeK = KR and 0.009 or 0.003
local aeL = KR and 0.0045 or 0.0012
local aIq = math.min(W.minBgPanX, W.maxBgPanX, W.bgW * aeK)
local aIr = math.min(W.minBgPanY, W.maxBgPanY, W.bgH * aeK)
O.ImageRectOffset = Vector2.new(W.bgRectX + zp * aIq, W.bgRectY + math.cos(gQ * 0.85) * aIr)

local aIs = (B.AtlasCol or 0) * W.fgCellW
local aIt = (B.AtlasRow or 0) * W.fgCellH
local aIu = math.min(W.fgRectX, math.max(0, W.fgCellW - W.fgVisW - W.fgRectX), W.fgCellW * aeL)
local aIv = math.min(W.fgRectY, math.max(0, W.fgCellH - W.fgVisH - W.fgRectY), W.fgCellH * aeL)
local aIw = KR and -1 or 1
S.ImageRectOffset = Vector2.new(
aIs + W.fgRectX + aIw * zp * aIu,
aIt + W.fgRectY + aeJ * aIv
)
elseif (eQ * kR) > 1 and W.fgCellW > 0 then
S.ImageRectOffset = Vector2.new((B.AtlasCol or 0) * W.fgCellW, (B.AtlasRow or 0) * W.fgCellH)
end

if B.UseOverlaySync then
local aeM = cL.PopoutOverlay.AbsolutePosition
local aIx = tonumber(B.StageX) or 0
local aIy = zp * 1.15
local aIz = aeJ * 1.45
S.Position = UDim2.fromOffset(
math.floor(gS.X - aeM.X + aIx + aIy + 0.5),
math.floor(gS.Y - aeM.Y - zh + aIz + 0.5)
)
end
S.Rotation = zp * 0.25
end

local KS = aHe.RenderStepped:Connect(adY)
local KT
if aV and kK then
KT = kK:GetPropertyChangedSignal('Visible'):Connect(function()
if not fD then adY(0) end
end)
end
local function aeN()
fD = true
if aV then
sI = nil
if Kr then Kr:Disconnect() end
if KT then KT:Disconnect() end
end
cM, od = cM + 1, od + 1
if KS then KS:Disconnect(); KS = nil end
Kc()
if cO then cO:Destroy(); cO=nil; cN=nil end
if co then co:Destroy(); co = nil end
if x then
x.Playing = false
x:Destroy()
x = nil
end
end
E.AddSignal(yU.OnUnload, aeN)

return {
ApplyBannerSource = Kz,
SetAtlasPages = adT,
SetAnimated = function(aIA)
Q.animated = aIA == true
B.Animated = Q.animated
if aV and Q.animated and not cN and (not x or x.Video == '') then
Kz(aV.Poster, 'rez_video_' .. aV.Key)
end
ed()
end,
Destroy = aeN
}
end

function sA:New(zq, aIB)
local ef = self.Library
local zr = ef and ef.CreatedWindow
local KU = self.ScrollFrame
local ou = typeof(zq) == 'string' and zq or nil
local n = typeof(zq) == 'table' and zq or aIB
assert(typeof(n) == 'table', 'Banner - Missing config table')
n.Title = n.Title or ''
local aIC = n.Description ~= nil and n.Description or (n.Content or '')
local bG = nZ.IsMobile
local cq = tonumber(n.AvatarSize) or (bG and 54 or 64)
local aeO = n.AvatarCorner == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(n.AvatarCorner) or 16)

local fG = n.Banner ~= nil and n.Banner or n.Image
local Z = typeof(n.PopoutAtlas) == 'table' and n.PopoutAtlas or nil
local KV = (Z and Z.Image) or (not n.LoopScene and n.Animated ~= false and E.FindCompanionAtlasPath(n.PopoutImage or fG or '')) or nil
local kS = (Z and Z.Image) or n.PopoutImage or KV or (n.Popout == true and (E.FindCompanionCutoutPath(fG or '') or fG) or nil)
local gU = (typeof(kS) == 'string' and kS ~= '') or n.Popout == true

local aeP = (n.BannerHeight == 'Auto') or (gU and n.BannerHeight == nil)
local KW = tonumber(n.BannerHeight) or (gU and (bG and 140 or 206) or (bG and 96 or 124))
local ds = math.max(0, KW)
local eR = (ds > 0 or aeP) and not n.HideBanner
local iO = n.Avatar ~= nil or n.AvatarFallback ~= nil or n.AvatarFallbackIcon ~= nil

local aID = gU and (n.PopoutHeight == nil or n.PopoutHeight == 'Auto')
local ov = gU and (tonumber(n.PopoutHeight) or (bG and 26 or 42)) or 0



local aeQ = 0
if self.Container then
for _, aIE in ipairs(self.Container:GetChildren()) do
if aIE:IsA('GuiObject') then
aeQ += 1
end
end
end
local iP = gU
and (n.PopoutOverlapHeader ~= false)
and not (Z and Z.HeaderOnly == true)
and (self.Container == KU)
and (aeQ == 0)
and (zr ~= nil and zr.PopoutOverlay ~= nil)

if n.LoopScene then
iP = false
end
local kT = (gU and not iP) and ov or 0

local iQ = t('Frame', {
Name = ou or 'BannerCardRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})

local fH = t('TextButton', {
Name = 'BannerCard',
Position = UDim2.fromOffset(0, kT),
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 0.86,
AutoButtonColor = false,
Text = '',
ClipsDescendants = true,
ZIndex = 2,
Parent = iQ,
ThemeTag = {BackgroundColor3 = 'Element'}
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}),
t('UICorner', {CornerRadius = UDim.new(0, 12)}),
t('UIStroke', {Transparency = 0.42, ThemeTag = {Color = 'InElementBorder'}})
})

local function KX()
if iQ.Parent and fH.Parent then
iQ.Size = UDim2.new(1, 0, 0, fH.AbsoluteSize.Y + kT)
end
end
E.AddSignal(fH:GetPropertyChangedSignal('AbsoluteSize'), KX)
task.defer(KX)

local iR = t('Frame', {
Name = 'BannerHeader',
Size = UDim2.new(1, 0, 0, eR and ds or (iO and (cq + 12) or 0)),
BackgroundColor3 = Color3.fromRGB(16, 20, 32),
BackgroundTransparency = 0,
ClipsDescendants = true,
Visible = eR or iO,
LayoutOrder = 1,
ZIndex = 2,
Parent = fH
})

local aeR = t('ImageLabel', {
Name = 'BannerAmbientBackdrop',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ImageColor3 = Color3.fromRGB(108, 122, 152),
ImageTransparency = 0.28,
ScaleType = Enum.ScaleType.Crop,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 1,
Parent = iR
})

local aeS = t('UIGradient', {
Name = '_RezStageFeather',
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.055, 0),
NumberSequenceKeypoint.new(0.945, 0),
NumberSequenceKeypoint.new(1, 1)
}),
Enabled = false
})

local sO = t('ImageLabel', {
Name = 'BannerImage',
Size = UDim2.new(1, 0, 0, ds),
BackgroundColor3 = Color3.fromRGB(22, 26, 40),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = eR,
ZIndex = 2,
Parent = iR
}, {aeS})


t('Frame', {
Name = 'BannerBottomScrim',
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, 42),
BackgroundColor3 = Color3.fromRGB(14, 18, 28),
BackgroundTransparency = 0,
Active = false,
Selectable = false,
Visible = eR,
ZIndex = 3,
Parent = iR
}, {
t('UIGradient', {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(1, 0.45)
})
})
})

local aeT = t('UIGradient', {
Name = '_RezStageFeather',
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.055, 0),
NumberSequenceKeypoint.new(0.945, 0),
NumberSequenceKeypoint.new(1, 1)
}),
Enabled = false
})

local eS = t('ImageLabel', {
Name = 'PopoutCharacterLayer',
Position = UDim2.fromOffset(0, 0),
Size = UDim2.new(1, 0, 0, ds + ov),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 8,
Parent = iP and zr.PopoutOverlay or iQ
}, {aeT})

local gV
local KY = Z ~= nil or (typeof(KV) == 'string' and KV ~= '')
local aeU = (n.Animated ~= nil) and (n.Animated == true) or (gU or KY)
local ae = {
AutoBannerHeight = aeP,
AutoPopoutHeight = aID,
FixedBannerHeight = n.FixedBannerHeight == true,
IsLoopScene = n.LoopScene ~= nil,
BannerMeta = n.LoopScene and n.LoopScene.Size,
BannerAspect = n.BannerAspect,
PopoutRatio = n.PopoutRatio,
PopoutHeight = ov,
BannerHeight = ds,
BannerRaw = fG or '',
BackgroundFallback = n.BackgroundFallback,
PopoutRaw = kS or '',
PopoutMode = n.PopoutMode or ((fG and fG ~= '' and kS ~= fG) and 'SceneSync' or 'Standalone'),
Side = n.PopoutSide or 'Right',
FocusX = n.PopoutFocusX or 0.5,
FocusY = n.PopoutFocusY or 0.0,
UseOverlaySync = iP,
Animated = aeU,
InpaintedBackground = n.InpaintedBackground == true,
ScrollFrame = KU,
HeaderWrap = iR,
AmbientImage = aeR,
StageMaskGrad = aeS,
PopMaskGrad = aeT,
StageX = 0,
AtlasCols = Z and (tonumber(Z.Columns or Z.Cols) or 2) or (KY and 2 or 1),
AtlasRows = Z and (tonumber(Z.Rows) or 3) or (KY and 3 or 1),
AtlasCol = 0,
AtlasRow = 0,
AtlasSceneWidth = Z and tonumber(Z.SceneWidth) or nil,
AtlasSceneHeight = Z and tonumber(Z.SceneHeight) or nil,
AtlasHeaderOnly = Z and Z.HeaderOnly == true or false,
AtlasPages = Z and typeof(Z.Pages) == 'table' and Z.Pages or nil,
FramesPerPage = Z and tonumber(Z.FramesPerPage) or nil,
TotalFrames = Z and tonumber(Z.TotalFrames) or nil,
PureAtlas = (Z and Z.PureAtlas == true) or (Z and typeof(Z.Pages) == 'table' and #Z.Pages > 0) or false,
WaveFrames = Z and Z.WaveFrames or nil,
BlinkFrames = Z and Z.BlinkFrames or nil,
WaveFps = Z and (tonumber(Z.Fps or Z.WaveFps)) or nil,
OnMetricsUpdated = function(aIF, aIG, aIH)
ds = aIF
ov = aIG
if n.LoopScene or (not iP and gU) then
kT = n.LoopScene and math.max(0, ov - (aIH or 0)) or ov
fH.Position = UDim2.fromOffset(0, kT)
KX()
end
if gV and eR then
gV.Position = UDim2.fromOffset(14, kT + math.max(8, ds - math.floor(cq / 2)))
end
end
}
local kU = E.BindSmartPopoutLayout(fH, sO, eS, ae)
local ow = aHd({
library = ef,
window = zr,
scrollFrame = KU,
cardFrame = fH,
headerWrap = iR,
bannerImg = sO,
popoutImg = eS,
ambientImg = aeR,
popoutState = ae,
recomputePopout = kU,
animated = aeU,
loopScene = n.LoopScene,
bannerAtlas = n.BannerAtlas,
bannerFrames = n.BannerFrames,
popoutFrames = n.PopoutFrames,
bannerCacheKey = n.BannerCacheKey or ou or 'rez_banner',
backgroundFallback = n.BackgroundFallback,
frameFps = n.FrameFps
})

local aII = eR and math.max(8, ds - math.floor(cq / 2)) or 10
gV = t('Frame', {
Name = 'BannerAvatarWrap',
Position = UDim2.fromOffset(14, (eR and kT or 0) + aII),
Size = UDim2.fromOffset(cq, cq),
BackgroundColor3 = n.AccentColor or Color3.fromRGB(88, 101, 242),
Visible = iO,
ZIndex = 7,
Parent = iQ
}, {
t('UICorner', {CornerRadius = aeO}),
t('UIStroke', {Thickness = 3, ThemeTag = {Color = 'Element'}})
})

local KZ = t('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(n.AvatarFallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = math.max(14, math.floor(cq * 0.38)),
Visible = typeof(n.AvatarFallback) == 'string' and n.AvatarFallback ~= '',
ZIndex = 7,
Parent = gV
})
if n.AvatarFallbackIcon then
local aeV = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(cq * 0.54), math.floor(cq * 0.54)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ZIndex = 7,
Parent = gV
})
ef.Utilities.Icons:SetIcon(aeV, n.AvatarFallbackIcon)
KZ = aeV
end

local La = t('ImageLabel', {
Name = 'BannerAvatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 8,
Parent = gV
}, {t('UICorner', {CornerRadius = aeO})})

local aeW = math.floor(cq * 1.28 + 0.5)
local Lb = t('ImageLabel', {
Name = 'BannerDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(aeW, aeW),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 9,
Parent = gV
})

local sP = t('Frame', {
Name = 'BannerBody',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 2,
ZIndex = 4,
Parent = fH
}, {
t('UIPadding', {
PaddingTop = UDim.new(0, 8),
PaddingBottom = UDim.new(0, 12),
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 14)
}),
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10)})
})

local aeX = t('UIPadding', {
PaddingLeft = UDim.new(0, iO and (cq + 12) or 0)
})
local Lc = t('UISizeConstraint', {
MinSize = Vector2.new(0, (iO and eR) and (math.ceil(cq / 2) + 2) or 0)
})
local zs, zt = n.Title, aIC
local ox = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zs),
TextSize = bG and 15 or 17,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = 1,
ThemeTag = {TextColor3 = 'Text'}
}), bG and 15 or 17, {minCap = 12, maxCap = 24})
E.BindLocale(ox, 'Text', function()
return E.TranslateRaw(zs)
end)
if n.Verified then
E.SetVerifiedBadge(ox, true, bG and 14 or 16)
end

local sQ = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zt),
TextSize = bG and 12 or 13,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
Visible = zt ~= '',
LayoutOrder = 2,
ThemeTag = {TextColor3 = 'SubText'}
}), bG and 12 or 13, {minCap = 10, maxCap = 20})
E.BindLocale(sQ, 'Text', function()
return E.TranslateRaw(zt)
end)

t('Frame', {
Name = 'BannerTitleBlock',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
Parent = sP
}, {
aeX,
Lc,
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}),
ox,
sQ
})

local Ld = E.CreateStatusBarsController(sP, 2)
if typeof(n.Bars) == 'table' then
Ld:SetBars(n.Bars)
end

local sR = t('Frame', {
Name = 'BannerStatsRow',
Size = UDim2.new(1, 0, 0, 32),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 3,
Parent = sP
}, {
t('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 8)
})
})

local zu = t('Frame', {
Name = 'BannerActionsRow',
Size = UDim2.new(1, 0, 0, bG and 52 or 56),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 4,
ZIndex = 5,
Parent = sP
})

local iS = t('TextButton', {
Name = 'BannerCTA',
Size = UDim2.new(1, 0, 0, bG and 34 or 38),
BackgroundColor3 = n.ButtonColor or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
AutoButtonColor = false,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = n.ButtonText and E.TranslateRaw(n.ButtonText) or '',
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bG and 12 or 13,
Visible = typeof(n.ButtonText) == 'string' and n.ButtonText ~= '',
LayoutOrder = 5,
ZIndex = 4,
Parent = sP
}, {t('UICorner', {CornerRadius = UDim.new(0, 8)})})

if fG and fG ~= '' then
ow.ApplyBannerSource(fG, n.BannerCacheKey)
end
if kS and kS ~= '' then
E.ApplyImageSource(eS, kS, n.PopoutCacheKey, nil, function()
if not iP then
eS.Visible = true
end
kU()
end)
task.defer(kU)
end
if n.Avatar and n.Avatar ~= '' then
E.ApplyImageSource(La, n.Avatar, n.AvatarCacheKey, KZ)
end
if n.Decoration and n.Decoration ~= '' then
E.ApplyImageSource(Lb, n.Decoration, n.DecorationCacheKey)
end

local aM = {
Type = 'Banner',
Instance = iQ,
Frame = fH,
Root = iQ,
BannerImage = sO,
PopoutImage = eS,
AvatarImage = La,
DecorationImage = Lb,
TitleLabel = ox,
DescLabel = sQ,
StatsRow = sR,
BarsController = Ld,
Button = iS
}

function aM:SetAnimated(aIJ)
ow.SetAnimated(aIJ)
end

function aM:SetPopoutAtlas(aIK, bt)
bt = typeof(bt) == 'table' and bt or {}
ae.AtlasCols = tonumber(bt.Columns or bt.Cols) or 2
ae.AtlasRows = tonumber(bt.Rows) or 3
ae.WaveFrames = bt.WaveFrames
ae.BlinkFrames = bt.BlinkFrames
ae.WaveFps = bt.Fps or bt.WaveFps
ae.AtlasPages = bt.Pages
ae.FramesPerPage = tonumber(bt.FramesPerPage)
ae.TotalFrames = tonumber(bt.TotalFrames)
ae.AtlasSceneWidth = tonumber(bt.SceneWidth)
ae.AtlasSceneHeight = tonumber(bt.SceneHeight)
ae.AtlasHeaderOnly = bt.HeaderOnly == true
ae.PureAtlas = bt.PureAtlas == true or (typeof(bt.Pages) == 'table' and #bt.Pages > 0)
ae.Animated = true
ow.SetAtlasPages()
aM:SetPopoutImage(aIK, bt.CacheKey)
end

function aM:SetTitle(aIL)
zs = aIL or ''
ox.Text = E.TranslateRaw(zs)
end

function aM:SetDesc(aeY)
local Le = aeY == nil and '' or tostring(aeY)
zt = Le
sQ.Visible = Le ~= ''
sQ.Text = E.TranslateRaw(Le)
end
aM.SetContent = aM.SetDesc

function aM:SetVerified(aIM)
E.SetVerifiedBadge(ox, aIM, bG and 14 or 16)
end

function aM:SetBars(aIN)
Ld:SetBars(aIN)
end

function aM:SetPopoutImage(aeZ, aIO)
ae.PopoutRaw = tostring(aeZ or '')
E.ApplyImageSource(eS, aeZ, aIO or n.PopoutCacheKey, nil, function()
if not iP then
eS.Visible = true
end
kU()
end)
kU()
end

function aM:SetBanner(afa, aIP)
ae.BannerRaw = tostring(afa or '')
if not eR then
eR = true
ds = KW > 0 and KW or (bG and 96 or 124)
ae.BannerHeight = ds
sO.Size = UDim2.new(1, 0, 0, ds)
sO.Visible = true
iR.Visible = true
iR.Size = UDim2.new(1, 0, 0, ds)
gV.Position = UDim2.fromOffset(14, kT + math.max(8, ds - math.floor(cq / 2)))
if iO then
Lc.MinSize = Vector2.new(0, math.ceil(cq / 2) + 2)
end
end
ow.ApplyBannerSource(afa, aIP or n.BannerCacheKey)
kU()
end

function aM:SetAvatar(Lf, aIQ)
if not iO and Lf and Lf ~= '' then
iO = true
gV.Visible = true
iR.Visible = true
aeX.PaddingLeft = UDim.new(0, cq + 12)
if eR then
Lc.MinSize = Vector2.new(0, math.ceil(cq / 2) + 2)
end
end
E.ApplyImageSource(La, Lf, aIQ or n.AvatarCacheKey, KZ)
end

function aM:SetDecoration(aIR, aIS)
E.ApplyImageSource(Lb, aIR, aIS or n.DecorationCacheKey)
end

function aM:SetButtonText(afb)
local afc = afb == nil and '' or tostring(afb)
iS.Visible = afc ~= ''
iS.Text = E.TranslateRaw(afc)
end

function aM:SetStats(zv)
for _, afd in next, sR:GetChildren() do
if afd:IsA('Frame') then
afd:Destroy()
end
end
if typeof(zv) ~= 'table' or #zv == 0 then
sR.Visible = false
return
end
sR.Visible = true
local Lg = #zv
local aIT = math.ceil(8 * (Lg - 1) / Lg)
for aIU, oy in next, zv do
local aIV = typeof(oy) == 'table' and tostring(oy.Text or '') or tostring(oy)
local aIW = (typeof(oy) == 'table' and typeof(oy.Color) == 'Color3') and oy.Color or Color3.fromRGB(35, 165, 90)
local aIX = t('Frame', {
Size = UDim2.new(1 / Lg, -aIT, 1, 0),
BackgroundTransparency = 0.85,
LayoutOrder = aIU,
Parent = sR,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = aIW
}, {t('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
E.BindFont(t('TextLabel', {
Position = UDim2.fromOffset(24, 0),
Size = UDim2.new(1, -30, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(aIV),
TextSize = bG and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = aIX,
ThemeTag = {TextColor3 = 'Text'}
}), bG and 11 or 12, {minCap = 9, maxCap = 18})
end
end

local afe = 0
function aM:SetActions(zw)
for _, aff in next, zu:GetChildren() do
if aff:IsA('GuiObject') then
aff:Destroy()
end
end
if typeof(zw) ~= 'table' or #zw == 0 then
zu.Visible = false
return
end
zu.Visible = true
local zx = #zw
local afg = 8
for Lh, eg in ipairs(zw) do
local afh = 1 / zx
local aIY = -math.floor((afg * (zx - 1)) / zx)
local aIZ = (Lh - 1) * afh
local aJa = (Lh - 1) * (afg / zx)
local kV = t('TextButton', {
Name = 'BannerAction_' .. tostring(eg.Key or eg.LocaleKey or Lh),
Position = UDim2.new(aIZ, math.floor(aJa + 0.5), 0, 0),
Size = UDim2.new(afh, aIY, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
ZIndex = 5,
Parent = zu
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})
local aJb = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 8),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kV
})
if ef and ef.Utilities and ef.Utilities.Icons and eg.Icon then
pcall(function() ef.Utilities.Icons:SetIcon(aJb, eg.Icon) end)
end
local aJc = eg.LocaleKey and E.Translate(eg.LocaleKey) or E.TranslateRaw(tostring(eg.Title or eg.Label or ''))
local aJd = E.BindFont(t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -6),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = aJc,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = bG and 10 or 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kV
}), bG and 10 or 11, {minCap = 9, maxCap = 15})
if eg.LocaleKey then
E.BindLocale(aJd, 'Text', eg.LocaleKey)
end
E.AddSignal(kV.MouseEnter, function()
oa:Create(kV, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kV.MouseLeave, function()
oa:Create(kV, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kV.MouseButton1Click, function()
afe = tick()
if typeof(eg.Callback) == 'function' then
ef:SafeCallback(eg.Callback)
end
end)
end
end

function aM:MountAtlas(aJe, afi, aJf)
local bA = typeof(afi) == 'table' and afi or {}
gU = true
ae.AtlasCols = tonumber(bA.Columns or bA.Cols) or 2
ae.AtlasRows = tonumber(bA.Rows) or 12
ae.WaveFrames = bA.WaveFrames
ae.BlinkFrames = bA.BlinkFrames
ae.WaveFps = bA.Fps or bA.WaveFps or 24
ae.AtlasPages = bA.Pages
ae.FramesPerPage = tonumber(bA.FramesPerPage)
ae.TotalFrames = tonumber(bA.TotalFrames)
ae.AtlasSceneWidth = tonumber(bA.SceneWidth) or 512
ae.AtlasSceneHeight = tonumber(bA.SceneHeight) or 309
ae.AtlasHeaderOnly = bA.HeaderOnly == true
ae.PureAtlas = (bA.PureAtlas == true) or (typeof(bA.Pages) == 'table' and #bA.Pages > 0)
ae.PopoutRaw = tostring(aJf or (typeof(bA.Pages) == 'table' and bA.Pages[1]) or '')
ae.PopoutMode = 'SceneSync'
ae.Animated = true
if not iP then
eS.Visible = true
end
ow.SetAtlasPages(aJe)
kU()
if ae.PopoutRaw ~= '' then
aM:SetPopoutImage(ae.PopoutRaw, bA.CacheKey)
end
end

if typeof(n.Stats) == 'table' then
aM:SetStats(n.Stats)
end
if typeof(n.Actions) == 'table' then
aM:SetActions(n.Actions)
end

local afj = 0
local function afk()
if typeof(n.Callback) == 'function' then
ef:SafeCallback(n.Callback)
end
end
E.AddSignal(iS.MouseEnter, function()
oa:Create(iS, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play()
end)
E.AddSignal(iS.MouseLeave, function()
oa:Create(iS, TweenInfo.new(0.15), {BackgroundTransparency = 0.08}):Play()
end)
E.AddSignal(iS.MouseButton1Click, function()
afj = tick()
afk()
end)
if typeof(n.Callback) == 'function' and n.Clickable ~= false then
E.AddSignal(fH.MouseButton1Click, function()
if (tick() - afj > 0.1) and (tick() - afe > 0.1) then
afk()
end
end)
end

function aM:Destroy()
ow.Destroy()
if eS and eS.Parent then
eS:Destroy()
end
iQ:Destroy()
if ou then
ef.Options[ou] = nil
end
end

if ou then
ef.Options[ou] = aM
end
return aM
end




local Li = {}
Li.__type = 'ServerCard'

function Li:New(Lj, aJg)
local sS, cr
if typeof(Lj) == 'table' then
cr = Lj
else
sS = Lj
cr = aJg
end
cr = cr or {}
local kW = self.Library

local afl = nZ and nZ.IsMobile
local aJh = (nZ and nZ.Card and nZ.Card.Radius) or 10

local Lk = t('Frame', {
Name = 'RezServerCardHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = self.Container
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder})
})

local Ll = t('Frame', {
Name = 'RezServerCard',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {
BackgroundColor3 = 'Element',
BackgroundTransparency = 'ElementTransparency'
},
Parent = Lk
}, {
t('UICorner', {CornerRadius = UDim.new(0, aJh)}),
t('UIStroke', {
ThemeTag = {Color = 'ElementBorder', Transparency = 'ElementBorderTransparency'},
Thickness = 1
}),
t('UIPadding', {
PaddingTop = UDim.new(0, 14),
PaddingBottom = UDim.new(0, 12),
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 14)
}),
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12)})
})

local afm = t('Frame', {
LayoutOrder = 1,
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
Parent = Ll
})

local zy = 42
local aJi = t('Frame', {
Size = UDim2.fromOffset(zy, zy),
Position = UDim2.fromOffset(0, 1),
BackgroundColor3 = Color3.fromRGB(24, 28, 38),
ClipsDescendants = true,
Parent = afm
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(70, 78, 96), Transparency = 0.5, Thickness = 1})
})

local aJj = (typeof(cr.Icon) == 'string' and cr.Icon ~= '') and cr.Icon
or string.format('rbxthumb://type=GameIcon&id=%d&w=150&h=150', tonumber(game and game.GameId) or 0)
local aJk = t('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = aJj,
ScaleType = Enum.ScaleType.Crop,
Parent = aJi
})

local afn = t('Frame', {
Position = UDim2.fromOffset(zy + 12, 2),
Size = UDim2.new(1, -(zy + 12), 1, -2),
BackgroundTransparency = 1,
Parent = afm
})

local afo = t('TextLabel', {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
Text = tostring(cr.Title or 'Server'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
TextSize = afl and 14 or 15,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'Text'},
Parent = afn
})

local afp = t('TextLabel', {
Position = UDim2.fromOffset(0, 21),
Size = UDim2.new(1, 0, 0, 16),
BackgroundTransparency = 1,
Text = tostring(cr.Subtitle or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular),
TextSize = 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'SubText'},
Parent = afn
})

local aJl = t('Frame', {
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, afl and 54 or 58),
BackgroundTransparency = 1,
Parent = Ll
})

local afq = cr.Buttons or {
{Key = 'Rejoin', LocaleKey = 'ServerRejoin', Label = E.Translate('ServerRejoin'), Icon = 'refresh-cw', Callback = cr.OnRejoin},
{Key = 'Hop', LocaleKey = 'ServerHop', Label = E.Translate('ServerHop'), Icon = 'shuffle', Callback = cr.OnHop},
{Key = 'Lowest', LocaleKey = 'ServerLowest', Label = E.Translate('ServerLowest'), Icon = 'users', Callback = cr.OnLowest},
{Key = 'JobId', LocaleKey = 'ServerJobId', Label = E.Translate('ServerJobId'), Icon = 'copy', Callback = cr.OnCopyJobId},
}
local zz = math.max(1, #afq)
local afr = 8

local Lm = {}
for zA, gW in ipairs(afq) do
local afs = 1 / zz
local aJm = -math.floor((afr * (zz - 1)) / zz)
local aJn = (zA - 1) * afs
local aJo = (zA - 1) * (afr / zz)
local kX = t('TextButton', {
Name = 'Action_' .. tostring(gW.Key or zA),
Position = UDim2.new(aJn, math.floor(aJo + 0.5), 0, 0),
Size = UDim2.new(afs, aJm, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
Parent = aJl
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})

local aJp = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 9),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kX
})
if kW and kW.Utilities and kW.Utilities.Icons and gW.Icon then
pcall(function() kW.Utilities.Icons:SetIcon(aJp, gW.Icon) end)
end

local aft = t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -7),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = tostring(gW.Label or gW.Key or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kX
})
if gW.LocaleKey then
E.BindLocale(aft, 'Text', gW.LocaleKey)
end
Lm[zA] = aft

E.AddSignal(kX.MouseEnter, function()
oa:Create(kX, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kX.MouseLeave, function()
oa:Create(kX, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kX.MouseButton1Click, function()
if typeof(gW.Callback) == 'function' then
kW:SafeCallback(gW.Callback)
end
end)
end

local afu = t('TextLabel', {
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 15),
BackgroundTransparency = 1,
Text = tostring(cr.Footer or ''),
FontFace = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Regular),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
TextTransparency = 0.2,
ThemeTag = {TextColor3 = 'SubText'},
Parent = Ll
})

local afv = {
Instance = Lk,
Type = 'ServerCard',
SetTitle = function(_, aJq) afo.Text = tostring(aJq or '') end,
SetSubtitle = function(_, aJr) afp.Text = tostring(aJr or '') end,
SetFooter = function(_, aJs) afu.Text = tostring(aJs or '') end,
SetIcon = function(_, aJt) aJk.Image = tostring(aJt or '') end,
SetButtonLabel = function(_, afw, aJu)
if Lm[afw] then
Lm[afw].Text = tostring(aJu or '')
end
end,
SetStatus = function(_, afx, afy, afz)
if afx ~= nil then afo.Text = tostring(afx) end
if afy ~= nil then afp.Text = tostring(afy) end
if afz ~= nil then afu.Text = tostring(afz) end
end,
Destroy = function()
Lk:Destroy()
if sS then
kW.Options[sS] = nil
end
end
}
if sS then
kW.Options[sS] = afv
end
return afv
end

kJ[#kJ + 1] = sA
kJ[#kJ + 1] = Li
return kJ
end)()
end,




[14] = function()
local bjj, aJv, Ln = g(14)
return (function(...)
local Lo = aJv.Parent.Parent
local eT, bO = Ln(Lo.Modules.Creator), Ln(Lo.Modules.Layout)
local aN, aJw, sT = eT.New, Lo.Components, {}
sT.__index = sT
sT.__type = 'Button'

function sT:New(zB, aJx)
local Lp = typeof(zB) == 'string' and zB or nil
local I = typeof(zB) == 'table' and zB or aJx
assert(typeof(I) == 'table' and I.Title, 'Button - Missing Title')
I.Callback = I.Callback or function() end
local ac = Ln(aJw.Element)(I.Title, I.Description, self.Container, true, {Icon = I.Icon})
local afA = nil
if I.RightIcon ~= false then
afA = (aN('ImageLabel', {
Size = UDim2.fromOffset(bO.Card.IconSize, bO.Card.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bO.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 1,
Parent = ac.Frame,
ThemeTag = {ImageColor3 = 'Text'}
}))
self.Library.Utilities.Icons:SetIcon(afA, typeof(I.RightIcon) == 'string' and I.RightIcon or 'chevron-right')
end

if I.Verified then
eT.SetVerifiedBadge(ac.TitleLabel, true, bO.IsMobile and 13 or 15)
end
function ac:SetVerified(aJy)
eT.SetVerifiedBadge(ac.TitleLabel, aJy, bO.IsMobile and 13 or 15)
end

local sU = I.Avatar ~= nil and I.Avatar or I.Image
local aJz = sU ~= nil or I.Decoration ~= nil or I.Fallback ~= nil or I.FallbackIcon ~= nil or I.PlatformIcon ~= nil or I.Status ~= nil or I.StatusColor ~= nil or I.ShowAvatar == true
local kY = tonumber(I.AvatarSize) or (bO.IsMobile and 34 or 40)
local afB = I.AvatarCorner == 'Circle' and UDim.new(1, 0) or (typeof(I.AvatarCorner) == 'number' and UDim.new(0, I.AvatarCorner) or UDim.new(1, 0))
local gX, zC, afC, afD, fI, oz, afE

local function oA()
if gX then
return
end
local Lq = bO.Card.LeftInset
local afF = kY + 12
ac.LabelHolder.Position = UDim2.fromOffset(Lq + afF, 0)
ac.LabelHolder.Size = UDim2.new(1, -(Lq + afF + bO.Card.DefaultLabelRightReserve), 0, 0)
aN('UISizeConstraint', {
MinSize = Vector2.new(0, kY + (bO.IsMobile and 14 or 18)),
Parent = ac.Frame
})
gX = aN('Frame', {
Name = 'AvatarWrap',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, Lq, 0.5, 0),
Size = UDim2.fromOffset(kY, kY),
BackgroundColor3 = I.AccentColor or I.Color or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
ZIndex = 2,
Parent = ac.Frame
}, {
aN('UICorner', {CornerRadius = afB}),
aN('UIStroke', {Thickness = 1.4, Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}})
})
if I.FallbackIcon then
zC = aN('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(kY * 0.56), math.floor(kY * 0.56)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 2,
Parent = gX
})
self.Library.Utilities.Icons:SetIcon(zC, I.FallbackIcon)
else
zC = aN('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(I.Fallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bO.IsMobile and 13 or 15,
ZIndex = 2,
Parent = gX
})
end
afC = aN('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 3,
Parent = gX
}, {aN('UICorner', {CornerRadius = afB})})
local afG = math.floor(kY * 1.28 + 0.5)
afD = aN('ImageLabel', {
Name = 'AvatarDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(afG, afG),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 5,
Parent = gX
})
if I.PlatformIcon then
local zD = bO.IsMobile and 13 or 15
afE = aN('Frame', {
Name = 'PlatformBadge',
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, -2, 1, 2),
Size = UDim2.fromOffset(zD, zD),
BackgroundColor3 = Color3.fromRGB(18, 20, 28),
ZIndex = 6,
Parent = gX
}, {
aN('UICorner', {CornerRadius = UDim.new(1, 0)}),
aN('UIStroke', {Thickness = 1.5, ThemeTag = {Color = 'Element'}})
})
local aJA = aN('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(zD - 4, zD - 4),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 7,
Parent = afE
})
self.Library.Utilities.Icons:SetIcon(aJA, I.PlatformIcon)
end
end

function ac:SetAvatar(aJB, aJC)
oA()
eT.ApplyImageSource(afC, aJB, aJC or I.AvatarCacheKey, zC)
end

function ac:SetDecoration(aJD, aJE)
oA()
eT.ApplyImageSource(afD, aJD, aJE or I.DecorationCacheKey)
end

function ac:SetStatusColor(zE)
oA()
if not fI then
fI = aN('Frame', {
Name = 'StatusDot',
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 1, 1, 1),
Size = UDim2.fromOffset(bO.IsMobile and 10 or 11, bO.IsMobile and 10 or 11),
BackgroundColor3 = typeof(zE) == 'Color3' and zE or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = gX
}, {
aN('UICorner', {CornerRadius = UDim.new(1, 0)}),
aN('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
if typeof(zE) == 'Color3' then
fI.BackgroundTransparency = 0
fI.BackgroundColor3 = zE
fI.Visible = true
if oz then
oz.Visible = false
end
else
fI.Visible = false
end
end

function ac:SetStatus(Lr)
if typeof(Lr) == 'Color3' then
ac:SetStatusColor(Lr)
return
end
oA()
local afH, afI = eT.ResolveStatusInfo(Lr)
if not afH then
if fI then
fI.Visible = false
end
return
end
ac:SetStatusColor(afH)
if afI then
local afJ = eT.GetCustomIconAsset(afI)
if afJ then
if not oz then
local afK = bO.IsMobile and 12 or 13
oz = aN('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(afK, afK),
BackgroundTransparency = 1,
ZIndex = 7,
Parent = fI
})
end
oz.Image = afJ
oz.Visible = true
fI.BackgroundTransparency = 1
end
end
end

function ac:SetAccentColor(afL)
oA()
if typeof(afL) == 'Color3' then
gX.BackgroundColor3 = afL
end
end

if aJz then
oA()
if sU and sU ~= '' then
ac:SetAvatar(sU)
end
if I.Decoration and I.Decoration ~= '' then
ac:SetDecoration(I.Decoration)
end
if typeof(I.StatusColor) == 'Color3' then
ac:SetStatusColor(I.StatusColor)
elseif I.Status ~= nil then
ac:SetStatus(I.Status)
end
end

if I.PopoutImage or I.Popout == true then
local zF = tonumber(I.PopoutHeight) or (bO.IsMobile and 18 or 24)
local zG = aN('Frame', {
Name = 'ButtonPopoutWrap',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
ac.Frame.Parent = zG
ac.Frame.Position = UDim2.fromOffset(0, zF)
local afM = aN('ImageLabel', {
Name = 'PopoutCharacter',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = zG
})
eT.AddSignal(ac.Frame:GetPropertyChangedSignal('AbsoluteSize'), function()
zG.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zF)
end)
task.defer(function()
zG.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zF)
end)
local Ls = I.PopoutImage or sU or ''
local afN = eT.BindSmartPopoutLayout(ac.Frame, nil, afM, {
PopoutHeight = zF,
PopoutRaw = Ls,
PopoutMode = 'Standalone',
Side = I.PopoutSide or 'Right'
})
if Ls ~= '' then
eT.ApplyImageSource(afM, Ls, I.PopoutCacheKey, nil, afN)
task.defer(afN)
end
end

function ac:Lock(bjk)
if self.Locked then
return
end
self.Locked = true
if self.DescLabel then
self.DescLabel.Visible = false
end
if not self.LockOverlay then
local afO = bO.IsMobile and 16 or 20
self.LockOverlay = aN('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = ac.Frame
}, {aN('UICorner', {CornerRadius = UDim.new(0, bO.Card.Radius)})})
self.LockIcon = aN('ImageLabel', {
Size = UDim2.fromOffset(afO, afO),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = self.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
self.Library.Utilities.Icons:SetIcon(self.LockIcon, 'lock')
end
self.LockOverlay.Visible = true
end

function ac:Unlock()
if not self.Locked then
return
end
self.Locked = false
if self.LockOverlay then
self.LockOverlay.Visible = false
end
if I.Description and self.DescLabel then
self.DescLabel.Visible = true
end
end
eT.AddSignal(ac.Frame.MouseButton1Click, function()
if ac.Locked then
return
end
if typeof(I.Callback) == 'function' then
self.Library:SafeCallback(I.Callback, I.Value)
end
end)
if Lp then
self.Library.Options[Lp] = ac
local aJF = ac.Destroy
function ac:Destroy()
aJF(self)
self.Library.Options[Lp] = nil
end
end
ac.Instance = ac
return ac
end
return sT
end)()
end,




[15] = function()
local bjl, aJG, sV = g(15)
return (function(...)
local aJH = game:GetService'Players'
local afP = game:GetService'UserInputService'
local aJI = aJH.LocalPlayer
local zH, Lt = aJI:GetMouse(), aJG.Parent.Parent
local dt, zI = sV(Lt.Modules.Creator), sV(Lt.Modules.Layout)
local ad, Lu, sW = dt.New, Lt.Components, {}
sW.__index = sW
sW.__type = 'Colorpicker'

function sW:New(afQ, bh)
local oB = self.Library
assert(bh.Title, 'Colorpicker - Missing Title')
assert(bh.Default, 'AddColorPicker: Missing default value.')
local A = {
Value = bh.Default or bh.Value,
Transparency = bh.Transparency or 0,
UpdateOnChange = bh.UpdateOnChange or bh.UpdateWhileSliding or false,
Type = 'Colorpicker',
Title = type(bh.Title) == 'string' and bh.Title or dt.Translate('ColorpickerTitle'),
Callback = bh.Callback or function(bjm) end
}

function A:SetHSVFromRGB(aJJ)
local aJK, aJL, aJM = Color3.toHSV(aJJ)
A.Hue = aJK
A.Sat = aJL
A.Vib = aJM
end
A:SetHSVFromRGB(A.Value)
local kZ = sV(Lu.Element)(bh.Title, bh.Description, self.Container, true, {LabelRightReserve = zI.Card.SwatchLabelRightReserve})
A.SetTitle = kZ.SetTitle
A.SetDesc = kZ.SetDesc
local Lv = (ad('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = A.Value, Parent = kZ.Frame}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local afR = zI.IsMobile and 20 or 26
ad('ImageLabel', {
Size = UDim2.fromOffset(afR, afR),
Position = UDim2.new(1, -zI.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
Parent = kZ.Frame,
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40)
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), Lv})

local function aJN()
local cP, av = sV(Lu.Dialog):Create(), zI.IsMobile
cP.Title.Text = A.Title
cP.Root.Size = UDim2.fromOffset(av and 316 or 430, av and 244 or 330)
local du, eh, ei, iT, aJO, aJP, aJQ, aJR = A.Hue, A.Sat, A.Vib, A.Transparency, A.Hue, A.Sat, A.Vib, A.Transparency
local dv = av and 36 or 55
local aJS, aJT = av and 126 or 180, av and 114 or 160
local Lw = av and 12 or 20
local afS, Lx, afT = av and 156 or 220, av and 61 or 88, av and 18 or 24
local afU, afV = av and 138 or 190, av and 10 or 12
local aJU, aJV = av and 146 or 210, av and 162 or 230
local aJW, afW = av and 66 or 90, av and 22 or 32
local iU = av and 28 or 40
local sX = av and (bh.Transparency and 180 or 166) or (bh.Transparency and 260 or 240)
local sY = av and (bh.Transparency and 252 or 238) or (bh.Transparency and 360 or 340)

local function sZ()
local oC = sV(Lu.Textbox)()
oC.Frame.Parent = cP.Root
oC.Frame.Size = UDim2.new(0, aJW, 0, afW)
if av then
oC.Input.TextSize = 11
oC.Container.Position = UDim2.new(0, 6, 0, 0)
oC.Container.Size = UDim2.new(1, -12, 1, 0)
end
return oC
end

local function ta(aJX, aJY)
return (ad('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aJX,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = av and 11 or 13,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, 0, 0, afW),
Position = aJY,
BackgroundTransparency = 1,
Parent = cP.Root,
ThemeTag = {TextColor3 = 'Text'}
}))
end

local function oD()
local Ly = Color3.fromHSV(du, eh, ei)
return {
R = math.floor(Ly.R * 255),
G = math.floor(Ly.G * 255),
B = math.floor(Ly.B * 255)
}
end
local afX = (ad('ImageLabel', {
Size = UDim2.new(0, av and 14 or 18, 0, av and 14 or 18),
ScaleType = Enum.ScaleType.Fit,
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Image = 'http://www.roblox.com/asset/?id=4805639000'
}))
local oE, aJZ = (ad('ImageLabel', {
Size = UDim2.fromOffset(aJS, aJT),
Position = UDim2.fromOffset(Lw, dv),
Image = 'rbxassetid://4155801252',
BackgroundColor3 = A.Value,
BackgroundTransparency = 0,
Parent = cP.Root
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), afX})), (ad('Frame', {
BackgroundColor3 = A.Value,
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = A.Transparency
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local bjn, Lz = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Lw + Lx + (av and 4 or 4), afS),
Size = UDim2.fromOffset(Lx, afT),
Parent = cP.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
aJZ
})), (ad('Frame', {BackgroundColor3 = A.Value, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local bjo, LA = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Lw, afS),
Size = UDim2.fromOffset(Lx, afT),
Parent = cP.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
Lz
})), {}
for afY = 0, 1, 0.1 do
LA[#LA + 1] = ColorSequenceKeypoint.new(afY, Color3.fromHSV(afY, 1, 1))
end
local aKa, afZ = (ad('UIGradient', {Color = ColorSequence.new(LA), Rotation = 90})), (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
local aKb, LB, zJ = (ad('Frame', {
Size = UDim2.fromOffset(av and 12 or 14, av and 12 or 14),
BorderSizePixel = 0,
Parent = afZ,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})})), (ad('Frame', {Size = UDim2.fromOffset(afV, afU), Position = UDim2.fromOffset(aJU, dv), Parent = cP.Root}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), aKa, afZ})), sZ()
zJ.Frame.Position = UDim2.fromOffset(sX, dv)
ta('Hex', UDim2.fromOffset(sY, dv))
local tb = sZ()
tb.Frame.Position = UDim2.fromOffset(sX, dv + iU)
ta('Red', UDim2.fromOffset(sY, dv + iU))
local tc = sZ()
tc.Frame.Position = UDim2.fromOffset(sX, dv + (iU * 2))
ta('Green', UDim2.fromOffset(sY, dv + (iU * 2)))
local td = sZ()
td.Frame.Position = UDim2.fromOffset(sX, dv + (iU * 3))
ta('Blue', UDim2.fromOffset(sY, dv + (iU * 3)))
local te
if bh.Transparency then
te = sZ()
te.Frame.Position = UDim2.fromOffset(sX, dv + (iU * 4))
ta('Alpha', UDim2.fromOffset(sY, dv + (iU * 4)))
end
local zK, aga, LC
if bh.Transparency then
local agb = (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
aga = (ad('Frame', {
Size = UDim2.fromOffset(av and 12 or 14, av and 12 or 14),
BorderSizePixel = 0,
Parent = agb,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})}))
LC = (ad('Frame', {Size = UDim2.fromScale(1, 1)}, {
ad('UIGradient', {
Transparency = NumberSequence.new {NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)},
Rotation = 270
}),
ad('UICorner', {CornerRadius = UDim.new(1, 0)})
}))
zK = (ad('Frame', {
Size = UDim2.fromOffset(afV, afU),
Position = UDim2.fromOffset(aJV, dv),
Parent = cP.Root,
BackgroundTransparency = 1
}, {
ad('UICorner', {CornerRadius = UDim.new(1, 0)}),
ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
Parent = cP.Root
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)})}),
LC,
agb
}))
end

local function gY()
oE.BackgroundColor3 = Color3.fromHSV(du, 1, 1)
aKb.Position = UDim2.new(0, -1, du, -6)
afX.Position = UDim2.new(eh, 0, 1 - ei, 0)
Lz.BackgroundColor3 = Color3.fromHSV(du, eh, ei)
zJ.Input.Text = `#{Color3.fromHSV(du, eh, ei):ToHex()}`
tb.Input.Text = oD()['R']
tc.Input.Text = oD()['G']
td.Input.Text = oD()['B']
if bh.Transparency then
LC.BackgroundColor3 = Color3.fromHSV(du, eh, ei)
Lz.BackgroundTransparency = iT
aga.Position = UDim2.new(0, -1, 1 - iT, -6)
te.Input.Text = `{oB.Utilities:Round((1 - iT) * 100, 0)}%`
end
if A.UpdateOnChange then
A:SetValue({du, eh, ei}, iT)
end
end
dt.AddSignal(zJ.Input.FocusLost, function(aKc)
if aKc then
local aKd, agc = pcall(Color3.fromHex, zJ.Input.Text)
if aKd and typeof(agc) == 'Color3' then
du, eh, ei = Color3.toHSV(agc)
end
end
gY()
end)
dt.AddSignal(tb.Input.FocusLost, function(aKe)
if aKe then
local agd = oD()
local aKf, age = pcall(Color3.fromRGB, tb.Input.Text, agd['G'], agd['B'])
if aKf and typeof(age) == 'Color3' then
if tonumber(tb.Input.Text) <= 255 then
du, eh, ei = Color3.toHSV(age)
end
end
end
gY()
end)
dt.AddSignal(tc.Input.FocusLost, function(aKg)
if aKg then
local agf = oD()
local aKh, agg = pcall(Color3.fromRGB, agf['R'], tc.Input.Text, agf['B'])
if aKh and typeof(agg) == 'Color3' then
if tonumber(tc.Input.Text) <= 255 then
du, eh, ei = Color3.toHSV(agg)
end
end
end
gY()
end)
dt.AddSignal(td.Input.FocusLost, function(aKi)
if aKi then
local agh = oD()
local aKj, agi = pcall(Color3.fromRGB, agh['R'], agh['G'], td.Input.Text)
if aKj and typeof(agi) == 'Color3' then
if tonumber(td.Input.Text) <= 255 then
du, eh, ei = Color3.toHSV(agi)
end
end
end
gY()
end)
if bh.Transparency then
dt.AddSignal(te.Input.FocusLost, function(aKk)
if aKk then
pcall(function()
local LD = tonumber(te.Input.Text)
iT = LD >= 0 and LD <= 100 and 1 - LD * 0.01 or iT
end)
end
gY()
end)
end

local function aKl(aKm, aKn)
local tf = oE.AbsolutePosition.X
local LE = tf + oE.AbsoluteSize.X
local tg = oE.AbsolutePosition.Y
local LF = tg + oE.AbsoluteSize.Y
if LE <= tf or LF <= tg then return end
local aKo = math.clamp(aKm or zH.X, tf, LE)
local aKp = math.clamp(aKn or zH.Y, tg, LF)
eh = (aKo - tf) / (LE - tf)
ei = 1 - ((aKp - tg) / (LF - tg))
gY()
end

local function aKq(bjp, aKr)
local th = LB.AbsolutePosition.Y
local LG = th + LB.AbsoluteSize.Y
if LG <= th then return end
local aKs = math.clamp(aKr or zH.Y, th, LG)
du = ((aKs - th) / (LG - th))
gY()
end

local function aKt(bjq, aKu)
local ti = zK.AbsolutePosition.Y
local LH = ti + zK.AbsoluteSize.Y
if LH <= ti then return end
local aKv = math.clamp(aKu or zH.Y, ti, LH)
iT = 1 - ((aKv - ti) / (LH - ti))
gY()
end

local iV, tj = nil, nil
local function agj(LI, LJ)
if iV == 'sv' then
aKl(LI, LJ)
elseif iV == 'hue' then
aKq(LI, LJ)
elseif iV == 'alpha' then
aKt(LI, LJ)
end
end
local function LK(aKw, tk)
if tk.UserInputType == Enum.UserInputType.MouseButton1 or tk.UserInputType == Enum.UserInputType.Touch then
iV = aKw
tj = tk
agj(tk.Position.X, tk.Position.Y)
end
end
dt.AddSignal(oE.InputBegan, function(aKx) LK('sv', aKx) end)
dt.AddSignal(LB.InputBegan, function(aKy) LK('hue', aKy) end)
if bh.Transparency then
dt.AddSignal(zK.InputBegan, function(aKz) LK('alpha', aKz) end)
end
local LL = afP.InputChanged:Connect(function(tl)
if iV and (tl == tj or tl.UserInputType == Enum.UserInputType.MouseMovement or tl.UserInputType == Enum.UserInputType.Touch) then
agj(tl.Position.X, tl.Position.Y)
end
end)
local LM = afP.InputEnded:Connect(function(LN)
if iV and (LN == tj or LN.UserInputType == Enum.UserInputType.MouseButton1 or LN.UserInputType == Enum.UserInputType.Touch) then
iV = nil
tj = nil
end
end)
cP.Closing:Connect(function()
iV = nil
tj = nil
if LL then LL:Disconnect(); LL = nil end
if LM then LM:Disconnect(); LM = nil end
end)
gY()
cP:Button(dt.Translate('Done'), function()
A:SetValue({du, eh, ei}, iT)
end)
cP:Button(dt.Translate('Cancel'), function()
A:SetValue({aJO, aJP, aJQ}, aJR)
end)
cP:Open()
end

function A:Display()
rawset(A, 'Value', Color3.fromHSV(A.Hue, A.Sat, A.Vib))
Lv.BackgroundColor3 = A.Value
Lv.BackgroundTransparency = A.Transparency
if typeof(A.Callback) == 'function' then
oB:SafeCallback(A.Callback, A.Value)
end
if typeof(A.Changed) == 'function' then
oB:SafeCallback(A.Changed, A.Value)
end
end

function A:SetValue(LO, aKA)
local aKB = Color3.fromHSV(LO[1], LO[2], LO[3])
rawset(A, 'Transparency', aKA or 0)
A:SetHSVFromRGB(aKB)
A:Display()
end

function A:SetValueRGB(aKC, aKD)
rawset(A, 'Transparency', aKD or 0)
A:SetHSVFromRGB(aKC)
A:Display()
end

function A:OnChanged(agk)
A.Changed = agk
oB:SafeCallback(agk, A.Value, A.Value)
end

function A:Destroy()
kZ:Destroy()
oB.Options[afQ] = nil
end
dt.AddSignal(kZ.Frame.MouseButton1Click, function()
aJN()
end)
A:Display()
oB.Options[afQ] = A
A.Instance = kZ
return setmetatable(A, {
__newindex = function(aKE, LP, tm)
local agl = typeof(tm)
if LP == 'Value' then
if agl == 'table' then
task.spawn(A.SetValue, A, tm, A.Transparency)
else
task.spawn(A.SetValueRGB, A, tm, A.Transparency)
end
elseif LP == 'Transparency' and agl == 'number' then
task.spawn(A.SetValueRGB, A, A.Value, tm)
else
rawset(aKE, LP, tm)
end
end
})
end
return sW
end)()
end,




[16] = function()
local bjr, aKF, tn = g(16)
return (function(...)
local aKG, zL, LQ, zM = game:GetService'UserInputService', game:GetService'Players'.LocalPlayer:GetMouse(), game:GetService'Workspace'.CurrentCamera, aKF.Parent.Parent
local aW, agm, bP = tn(zM.Modules.Creator), tn(zM.Packages.Flipper), tn(zM.Modules.Layout)
local aa, agn, to = aW.New, zM.Components, {}
to.__index = to
to.__type = 'Dropdown'

local function aKH(iW)
if type(iW) == 'table' then
return iW.Value ~= nil and iW.Value or (iW.Id ~= nil and iW.Id or (iW.Label or tostring(iW)))
end
return iW
end

local function LR(aKI)
local zN = tostring(aKI or ''):lower()
if zN == 'image' or zN == 'visual' or zN == 'card' or zN == 'media' then
return 'Image'
end
return 'Basic'
end

local function aKJ(eU)
if type(eU) == 'table' then
return (eU.Image or eU.image or eU.Url or eU.url or eU.Local or eU.localPath or eU.Model or eU.Icon) ~= nil
end
return type(eU) == 'string' and eU ~= ''
end

function to:New(ago, L)
local bQ = self.Library
local zO = (type(L.Images) == 'table' and next(L.Images) ~= nil)
or typeof(L.ImageResolver) == 'function'
if not zO and type(L.Values) == 'table' then
for _, agp in next, L.Values do
if type(agp) == 'table' and aKJ(agp) then
zO = true
break
end
end
end
local agq = L.Mode ~= nil and LR(L.Mode)
or (L.VisualMode ~= nil and LR(L.VisualMode))
or (zO and 'Image' or 'Basic')
local LS = L.AllowModeSwitch
if LS == nil then
LS = (agq == 'Image' or zO)
end

local d, iX = {
Values = (function()
local LT = {}
for _, aKK in next, L.Values or {} do
LT[#LT + 1] = aKK
end
return LT
end)(),
Value = L.Default or L.Value,
Multi = L.Multi or false,
AutoDeselect = L.AutoDeselect or false,
Searchable = L.Searchable or false,
FocusSearch = L.FocusSearch ~= nil and L.FocusSearch or true,
SearchPlaceholder = L.SearchPlaceholder or aW.Translate('SearchPlaceholder'),
Mode = agq,
AllowModeSwitch = LS == true,
FallbackIcon = L.FallbackIcon,
Images = type(L.Images) == 'table' and L.Images or {},
SubTexts = type(L.SubTexts) == 'table' and L.SubTexts or {},
Models = type(L.Models) == 'table' and L.Models or {},
ImageResolver = typeof(L.ImageResolver) == 'function' and L.ImageResolver or nil,
ResolvedCache = {},
Displayer = typeof(L.Displayer) == 'function' and L.Displayer or function(iY)
if type(iY) == 'table' then
local LU = iY.Label or iY.Title or iY.Name or iY.Value
return typeof(LU) ~= 'number' and tostring(bQ.Utilities:Prettify(LU)) or LU
end
return typeof(iY) ~= 'number' and tostring(bQ.Utilities:Prettify(iY)) or iY
end,
CustomDisplayer = (typeof(L.Displayer) == 'function' and L.Displayer and true) or false,
Buttons = {},
Opened = false,
Type = 'Dropdown',
Callback = L.Callback or function() end,
Changed = L.Changed or function() end
}, tn(agn.Element)(L.Title, L.Description, self.Container, false, {LabelRightReserve = bP.Card.ControlLabelRightReserve, Icon = L.Icon})
d.SetTitle = iX.SetTitle
d.SetDesc = iX.SetDesc
local gZ, aX = bP.Dropdown, bP.Card

local function agr(eV, ha, bi, aKL, aKM)
if ha then
ha.Visible = false
ha:ClearAllChildren()
end
local fJ = nil
local zP = nil
local zQ = aKM
if type(bi) == 'table' then
local zR = bi.Local or bi.localPath or bi.Path or bi.path
local LV = bi.Url or bi.url or bi.Image or bi.image or bi.Asset or bi.asset
if type(zR) == 'string' and zR ~= '' and typeof(isfile) == 'function' and isfile(zR) then
fJ = zR
elseif type(LV) == 'string' and LV ~= '' then
fJ = LV
end
zP = bi.Model or bi.model
if type(bi.Icon) == 'string' and bi.Icon ~= '' then
zQ = bi.Icon
end
elseif type(bi) == 'string' and bi ~= '' then
fJ = bi
elseif typeof(bi) == 'Instance' then
zP = bi
end
if fJ and fJ:sub(1, 7) == 'lucide:' then
eV.ImageTransparency = 0
pcall(function() bQ.Utilities.Icons:SetIcon(eV, fJ:sub(8)) end)
return true
elseif fJ and fJ ~= '' then
eV.ImageTransparency = 0
if aW.ApplyImageSource then
aW.ApplyImageSource(eV, fJ, aKL)
else
eV.Image = fJ
eV.Visible = true
end
return true
elseif typeof(zP) == 'Instance' and ha then
local aKN = pcall(function()
local oF = zP:Clone()
oF.Parent = ha
local tp, oG
if oF:IsA('Model') then
tp, oG = oF:GetBoundingBox()
elseif oF:IsA('BasePart') then
tp, oG = oF.CFrame, oF.Size
end
if tp and oG then
local LW = math.max(oG.X, oG.Y, oG.Z, 1) * 1.45
local LX = Instance.new('Camera')
LX.CFrame = CFrame.lookAt(tp.Position + Vector3.new(LW * 0.72, LW * 0.48, LW * 0.72), tp.Position)
LX.Parent = ha
ha.CurrentCamera = LX
ha.Visible = true
end
end)
if aKN and ha.Visible then
eV.Visible = false
return true
end
end
if type(zQ) == 'string' and zQ ~= '' then
eV.ImageTransparency = 0.25
pcall(function() bQ.Utilities.Icons:SetIcon(eV, zQ) end)
return true
end
eV.Image = ''
eV.Visible = false
return false
end

local function ags(dw, aKO)
if typeof(aKO) == 'Instance' then
return true
end
if type(dw) == 'string' then
return dw ~= '' and dw:sub(1, 7) ~= 'lucide:'
end
if type(dw) == 'table' then
return (dw.Image or dw.image or dw.Url or dw.url or dw.Local or dw.localPath or dw.Model or dw.Asset or dw.asset) ~= nil
end
return false
end

local function agt(bj)
local tq = aKH(bj)
local agu = tostring(tq)
local tr = d.ResolvedCache[agu]
if tr ~= nil and tr.hasVisual then
return tr
end
local hb = d.Images[tq]
if hb == nil and type(bj) == 'table' then
hb = bj.Image or bj.image or bj.Url or bj.url or bj.Local or bj.localPath or bj.Model or (bj.Icon and ('lucide:' .. tostring(bj.Icon)) or nil)
end
local iZ = (tr and tr.subText) or d.SubTexts[tq]
if iZ == nil and type(bj) == 'table' then
iZ = bj.SubText or bj.Subtitle or bj.Artist or bj.Desc
end
local ts = d.Models[tq] or (type(bj) == 'table' and bj.Model or nil)
if not ags(hb, ts) and d.ImageResolver then
local aKP, bR, LY = pcall(d.ImageResolver, bj)
if aKP then
if type(bR) == 'table' then
hb = bR
if bR.Model or bR.model then
ts = bR.Model or bR.model
end
if bR.SubText or bR.Subtitle or bR.Artist then
iZ = iZ or bR.SubText or bR.Subtitle or bR.Artist
end
elseif type(bR) == 'string' and bR ~= '' then
hb = bR
elseif typeof(bR) == 'Instance' then
ts = bR
end
if type(LY) == 'string' and LY ~= '' then
iZ = iZ or LY
end
end
end
local agv = {
key = tq,
spec = hb,
model = ts,
subText = type(iZ) == 'string' and iZ or nil,
fallbackIcon = (type(hb) == 'table' and hb.Icon) or (type(bj) == 'table' and bj.Icon) or d.FallbackIcon,
hasVisual = ags(hb, ts)
}
d.ResolvedCache[agu] = agv
return agv
end

local LZ = math.max(16, aX.ControlHeight - 10)
local Ma = aa('ImageLabel', {
Name = 'SelectedThumb',
Size = UDim2.fromOffset(LZ, LZ),
Position = UDim2.new(0, 6, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.85,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
ScaleType = Enum.ScaleType.Crop,
Visible = false,
Image = ''
}, {aa('UICorner', {CornerRadius = UDim.new(0, 5)})})
local zS, aKQ = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = 'Value',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = aX.ControlTextSize,
TextWrapped = false,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(bP.IsMobile and 22 or 30), 0, aX.TitleHeight),
Position = UDim2.new(0, bP.IsMobile and 6 or 8, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'Text'}
}), (function()
local agw = aa('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(aX.IconSize, aX.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -gZ.ChevronInset, 0.5, 0),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
pcall(function() bQ.Utilities.Icons:SetIcon(agw, 'chevron-down') end)
return agw
end)()
local la, aKR, aKS = aa('TextButton', {
Size = UDim2.fromOffset(aX.ControlMaxWidth, aX.ControlHeight),
Position = UDim2.new(1, -aX.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = iX.Frame,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, aX.ControlCornerRadius)}),
aa('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
aKQ,
Ma,
zS
}), aX.ControlMaxWidth, aX.ControlMinWidth

local function agx()
local aKT = iX.Frame.AbsoluteSize.X - (aX.TrailingInset + 8)
local aKU = math.max(aKS, math.min(aKR, aKT))
la.Size = UDim2.fromOffset(aKU, aX.ControlHeight)
end
local Mb = aa('UIListLayout', {Padding = UDim.new(0, bP.IsMobile and 3 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
local tt = d.Searchable or d.AllowModeSwitch
local lb = gZ.SearchHeight
local agy = lb + 10
local zT = aa('ScrollingFrame', {
Size = UDim2.new(1, -10, 1, tt and -(agy + 4) or -10),
Position = UDim2.fromOffset(5, tt and agy or 5),
BackgroundTransparency = 1,
BottomImage = 'rbxassetid://6889812791',
MidImage = 'rbxassetid://6889812721',
TopImage = 'rbxassetid://6276641225',
ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
ScrollBarImageTransparency = 0.85,
ScrollBarThickness = 4,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0)
}, {Mb})
local oH = aa('Frame', {
Size = UDim2.fromScale(1, 0.6),
ThemeTag = {BackgroundColor3 = 'DropdownHolder'}
}, {
zT,
aa('UICorner', {CornerRadius = UDim.new(0, 10)}),
aa('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.25, ThemeTag = {Color = 'DropdownBorder'}})
})
local agz = aa('Frame', {
Name = 'DropdownToolbar',
Size = UDim2.new(1, -10, 0, lb),
Position = UDim2.fromOffset(5, 5),
BackgroundTransparency = 1,
Visible = tt,
Parent = oH
})
local ja = tn(agn.Textbox)(agz, true)
ja.Frame.Visible = d.Searchable
ja.Frame.AnchorPoint = Vector2.new(0, 0.5)
ja.Frame.Position = UDim2.new(0, 0, 0.5, 0)
ja.Frame.Size = UDim2.new(1, d.AllowModeSwitch and -(lb + 6) or 0, 1, 0)
ja.Input.PlaceholderText = d.SearchPlaceholder
aW.BindLocale(ja.Input, 'PlaceholderText', function()
return L.SearchPlaceholder and aW.TranslateRaw(L.SearchPlaceholder) or aW.Translate('SearchPlaceholder')
end)
ja.Input.Text = ''

local zU = aa('ImageLabel', {
Size = UDim2.fromOffset(14, 14),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
local zV = aa('TextLabel', {
Visible = not d.Searchable,
BackgroundTransparency = 1,
Size = UDim2.new(1, -24, 1, 0),
Position = UDim2.fromOffset(22, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Left,
Text = '',
ThemeTag = {TextColor3 = 'SubText'}
})
local aKV = aa('TextButton', {
Name = 'ModeSwitchButton',
Size = d.Searchable and UDim2.fromOffset(lb, lb) or UDim2.new(1, 0, 1, 0),
Position = d.Searchable and UDim2.new(1, 0, 0.5, 0) or UDim2.fromScale(0, 0.5),
AnchorPoint = Vector2.new(d.Searchable and 1 or 0, 0.5),
BackgroundTransparency = 0.9,
Text = '',
Visible = d.AllowModeSwitch,
Parent = agz,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 7)}),
aa('UIStroke', {Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, ThemeTag = {Color = 'InElementBorder'}}),
zU,
zV
})
local function agA()
if not d.AllowModeSwitch then
return
end
local aKW = d.Mode == 'Image' and 'list' or 'layout-grid'
pcall(function() bQ.Utilities.Icons:SetIcon(zU, aKW) end)
if d.Searchable then
zU.Position = UDim2.fromScale(0.5, 0.5)
zV.Visible = false
else
zU.Position = UDim2.new(0, 13, 0.5, 0)
zV.Visible = true
zV.Text = d.Mode == 'Image' and 'View: Image  (Switch to Basic)' or 'View: Basic  (Switch to Image)'
end
end
agA()

local aKX = gZ.OptionHeight
local lc = ja.Input
local hc = aa('Frame', {
BackgroundTransparency = 1,
Size = UDim2.fromOffset(gZ.MinMenuWidth, math.min(gZ.MaxMenuHeight, 320)),
Parent = self.Library.GUI,
Visible = false
}, {oH, aa('UISizeConstraint', {MinSize = Vector2.new(gZ.MinMenuWidth, 0)})})
bQ.OpenFrames[#bQ.OpenFrames + 1] = hc

local function zW()
local zX = LQ.ViewportSize
local agB = 0
if zX.Y - la.AbsolutePosition.Y < hc.AbsoluteSize.Y - 5 then
agB = hc.AbsoluteSize.Y - 5 - (zX.Y - la.AbsolutePosition.Y) + (bP.IsMobile and 16 or 40)
end
local aKY = math.clamp(la.AbsolutePosition.X - 1, 6, math.max(6, zX.X - hc.AbsoluteSize.X - 6))
local aKZ = math.clamp(la.AbsolutePosition.Y - 5 - agB, 6, math.max(6, zX.Y - hc.AbsoluteSize.Y - 6))
hc.Position = UDim2.fromOffset(aKY, aKZ)
end
local hd = 0

local function agC()
local aLa = tt and (lb + 10) or 0
local aLb = tt and (lb + 6) or 0
local aLc = math.min(gZ.MaxMenuHeight + (d.Mode == 'Image' and 80 or 0), math.max(140, LQ.ViewportSize.Y - 24))
hc.Size = UDim2.fromOffset(hd, math.min(aLc - aLa, Mb.AbsoluteContentSize.Y + 12 + aLb))
end

local function aLd()
zT.CanvasSize = UDim2.fromOffset(0, Mb.AbsoluteContentSize.Y)
end

local function aLe()
d:BuildDropdownList()
end
zW()
agC()
agx()
aW.AddSignal(la:GetPropertyChangedSignal'AbsolutePosition', zW)
aW.AddSignal(iX.Frame:GetPropertyChangedSignal'AbsoluteSize', function()
agx()
zW()
end)
aW.AddSignal(lc:GetPropertyChangedSignal'Text', aLe)
aW.AddSignal(aKV.MouseButton1Click, function()
d:SetMode(d.Mode == 'Image' and 'Basic' or 'Image')
end)
local agD = self.ScrollFrame

function d:Open()
d.Opened = true
agD.ScrollingEnabled = false
hc.Visible = true
oH:TweenSize(UDim2.fromScale(1, 1), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
if d.Searchable then
lc.Text = ''
if d.FocusSearch then
lc:CaptureFocus()
end
end
end

function d:Close()
d.Opened = false
agD.ScrollingEnabled = true
oH.Size = UDim2.fromScale(1, 0.6)
hc.Visible = false
if d.Searchable then
lc.Text = ''
lc:ReleaseFocus()
end
end
aW.AddSignal(la.MouseButton1Click, function()
if d.Locked then
return
end
d:Open()
end)
aW.AddSignal(aKG.InputBegan, function(agE)
if agE.UserInputType == Enum.UserInputType.MouseButton1 or agE.UserInputType == Enum.UserInputType.Touch then
if not d.Opened then
return
end
local zY, agF = oH.AbsolutePosition, oH.AbsoluteSize
if zL.X < zY.X or zL.X > zY.X + agF.X or zL.Y < (zY.Y - 20 - 1) or zL.Y > zY.Y + agF.Y then
d:Close()
end
end
end)

function d:Display()
local aLf, jb = d.Values, ''
local tu = nil
if d.Multi and type(d.Value) == 'table' then
for _, Mc in next, aLf do
if d.Value[Mc] then
if not tu then
tu = Mc
end
jb = `{jb}{d.Displayer(Mc)}, `
end
end
jb = jb:sub(1, #jb - 2)
else
tu = d.Value
jb = d.Value and d.Displayer(d.Value) or ''
end
zS.Text = (jb == '' and '--' or jb)
local zZ = d.Mode == 'Image' and tu ~= nil
if zZ then
local Aa = agt(tu)
local aLg = agr(Ma, nil, Aa.spec or Aa.model, 'dd_btn_' .. tostring(Aa.key), Aa.fallbackIcon)
zZ = aLg == true
end
Ma.Visible = zZ
local agG = zZ and (LZ + 12) or (bP.IsMobile and 6 or 8)
local aLh = bP.IsMobile and 20 or 26
zS.Position = UDim2.new(0, agG, 0.5, 0)
zS.Size = UDim2.new(1, -(agG + aLh), 0, aX.TitleHeight)
end

function d:GetActiveValues()
if d.Multi and type(d.Value) == 'table' then
local Md = {}
for aLi in next, d.Value do
Md[#Md + 1] = aLi
end
return Md
else
return d.Value and 1 or 0
end
end

function d:BuildDropdownList()
local agH, tv = d.Values, {}
for _, agI in next, zT:GetChildren() do
if not agI:IsA'UIListLayout' then
agI:Destroy()
end
end
local bS = (d.Mode == 'Image')
local Ab = bS and (bP.IsMobile and 44 or 46) or aKX
local Ac = Ab - 12
local agJ = 0
local agK = 0
for _, he in next, agH do
agJ += 1
if agJ % 200 == 0 then
task.wait()
end
local agL = d.Displayer(he)
local cQ = bS and agt(he) or nil
if d.Searchable and lc.Text ~= '' then
local agM = string.lower(lc.Text)
local aLj = string.lower(tostring(agL)):find(agM, 1, true)
local aLk = cQ and cQ.subText and string.lower(cQ.subText):find(agM, 1, true)
if not aLj and not aLk then
continue
end
end
agK += 1
local Ad, bB = {}
local cR = aa('TextButton', {
LayoutOrder = agK,
Size = UDim2.new(1, -4, 0, Ab),
BackgroundTransparency = bS and 0.94 or 1,
ZIndex = 23,
Text = '',
ThemeTag = {BackgroundColor3 = 'DropdownOption'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, bS and 9 or 6)})
})
local agN = bS and aa('UIStroke', {
Thickness = 1,
Transparency = 0.72,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'},
Parent = cR
}) or nil
local agO = aa('Frame', {
Size = UDim2.fromOffset(4, bS and 18 or (bP.IsMobile and 10 or 14)),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(bS and 2 or -1, math.floor(Ab / 2)),
AnchorPoint = Vector2.new(0, 0.5),
Parent = cR,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {aa('UICorner', {CornerRadius = UDim.new(0, 2)})})

local Me, agP, agQ
if bS then
Me = aa('Frame', {
Name = 'ThumbBox',
Size = UDim2.fromOffset(Ac, Ac),
Position = UDim2.new(0, 10, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.78,
BackgroundColor3 = Color3.fromRGB(20, 24, 34),
ClipsDescendants = true,
Parent = cR
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 8)}),
aa('UIStroke', {Thickness = 1, Transparency = 0.7, ThemeTag = {Color = 'InElementBorder'}})
})
agP = aa('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Image = '',
Parent = Me
}, {aa('UICorner', {CornerRadius = UDim.new(0, 8)})})
agQ = aa('ViewportFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Visible = false,
Parent = Me
})
agr(agP, agQ, cQ and (cQ.spec or cQ.model), cQ and ('dd_opt_' .. tostring(cQ.key)) or nil, cQ and cQ.fallbackIcon)
end

local ld = bS and (18 + Ac) or (bP.IsMobile and 8 or 10)
local Ae = aX.TrailingInset + aX.IconSize + 10
local Mf = bS and cQ and type(cQ.subText) == 'string' and cQ.subText ~= ''
local agR = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', bS and Enum.FontWeight.Medium or Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(220, 220, 220),
TextSize = aX.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = Mf and UDim2.new(1, -(ld + Ae), 0, 17) or UDim2.new(1, -(ld + Ae), 1, 0),
Position = Mf and UDim2.fromOffset(ld, 6) or UDim2.fromOffset(ld, 0),
Name = 'ButtonLabel',
Text = tostring(agL),
Parent = cR,
ThemeTag = {TextColor3 = 'Text'}
})
local Mg
if Mf then
Mg = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(160, 170, 185),
TextSize = math.max(10, aX.ControlTextSize - 2),
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, -(ld + Ae), 0, 14),
Position = UDim2.fromOffset(ld, Ab - 20),
Name = 'ButtonSubLabel',
Text = cQ.subText,
Parent = cR,
ThemeTag = {TextColor3 = 'SubText'}
})
end
local aLl = (function()
local agS = aa('ImageLabel', {
Size = UDim2.fromOffset(aX.IconSize, aX.IconSize),
Position = UDim2.new(1, -aX.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Image = '',
ImageTransparency = 1,
Name = 'ButtonCheck',
Parent = cR,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bQ.Utilities.Icons:SetIcon(agS, 'check') end)
return agS
end)()

aW.BindFont(agR, aX.ControlTextSize, {maxCap = 20})
if d.Multi and type(d.Value) == 'table' then
bB = d.Value[he]
else
bB = d.Value == he
end
local Mh = bS and 0.94 or 1
local agT = bS and 0.87 or 0.89
local Mi = bS and 0.82 or 0.89
local _, tw = aW.SpringMotor(Mh, cR, 'BackgroundTransparency')
local _, aLm = aW.SpringMotor(1, agO, 'BackgroundTransparency')
local _, aLn = aW.SpringMotor(1, aLl, 'ImageTransparency')
local agU = agm.SingleMotor.new(bP.IsMobile and 4 or 6)
agU:onStep(function(aLo)
agO.Size = UDim2.new(0, 4, 0, aLo)
end)
aW.AddSignal(cR.MouseEnter, function()
tw(bB and 0.80 or agT)
end)
aW.AddSignal(cR.MouseLeave, function()
tw(bB and Mi or Mh)
end)
aW.AddSignal(cR.MouseButton1Down, function()
tw(0.76)
end)
aW.AddSignal(cR.MouseButton1Up, function()
tw(bB and Mi or agT)
end)

function Ad:UpdateButton()
if d.Multi and type(d.Value) == 'table' then
bB = d.Value[he]
else
bB = d.Value == he
end
tw(bB and Mi or Mh)
if agN then
agN.Transparency = bB and 0.35 or 0.72
end
agU:setGoal(agm.Spring.new(bB and (bS and 20 or (bP.IsMobile and 10 or 14)) or (bP.IsMobile and 4 or 6), {frequency = 6}))
aLm(bB and 0 or 1)
aLn(bB and 0 or 1)
end

aW.AddSignal(cR.MouseButton1Click, function()
local Mj = not bB
if d:GetActiveValues() == 1 and not Mj and not L.AllowNull then
return
end
if d.Multi then
bB = Mj
if he == 'Select All' and bB then
table.clear(d.Value)
d.Value['Select All'] = true
for _, aLp in next, tv do
aLp:UpdateButton()
end
else
if bB and d.Value['Select All'] then
d.Value['Select All'] = nil
for _, aLq in next, tv do
aLq:UpdateButton()
end
end
d.Value[he] = bB and true or nil
end
if typeof(d.Callback) == 'function' then
bQ:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bQ:SafeCallback(d.Changed, d.Value)
end
Ad:UpdateButton()
d:Display()
else
bB = Mj
d:SetValue(bB and he or nil)
end
end)
cR.Parent = zT
Ad:UpdateButton()
tv[cR] = Ad
local aLr = Mg and Mg.TextBounds.X or 0
local agV = math.max(agR.TextBounds.X, aLr) + ld + Ae + 10
if agV > hd then
hd = agV
end
end
d._optionButtons = tv
d._builtValuesRef = agH
d:Display()
hd = math.max(gZ.MinMenuWidth, bS and math.max(hd, 230) or 0)
for agW in next, tv do
local agX = agW:FindFirstChild('ButtonLabel')
local agY = agW:FindFirstChild('ButtonSubLabel')
local aLs = math.max(agX and agX.TextBounds.X or 0, agY and agY.TextBounds.X or 0)
local agZ = aLs + (bS and (Ac + 64) or 46)
if agZ > hd then
hd = agZ
end
end
hd = math.min(math.max(hd, gZ.MinMenuWidth), math.max(260, LQ.ViewportSize.X - 24))
aLd()
agC()
zW()
end

function d:SetMode(aLt)
local aha = LR(aLt)
if d.Mode == aha then
return
end
d.Mode = aha
agA()
d:BuildDropdownList()
d:Display()
end

function d:GetMode()
return d.Mode
end

function d:SetImages(ahb, aLu)
d.Images = type(ahb) == 'table' and ahb or {}
if aLu ~= false then
table.clear(d.ResolvedCache)
end
d:BuildDropdownList()
d:Display()
end

function d:SetImage(ahc, aLv)
d.Images[ahc] = aLv
d.ResolvedCache[tostring(ahc)] = nil
d:BuildDropdownList()
d:Display()
end

function d:SetSubTexts(ahd)
d.SubTexts = type(ahd) == 'table' and ahd or {}
table.clear(d.ResolvedCache)
d:BuildDropdownList()
end

function d:ClearImageCache()
table.clear(d.ResolvedCache)
d:BuildDropdownList()
d:Display()
end

function d:RefreshVisuals()
for aLw, ahe in pairs(d.ResolvedCache) do
if type(ahe) == 'table' and not ahe.hasVisual then
d.ResolvedCache[aLw] = nil
end
end
d:BuildDropdownList()
d:Display()
end

function d:SetValues(ahf)
if ahf then
rawset(d, 'Values', ahf)
end
d:BuildDropdownList()
d:Display()
end

function d:OnChanged(ahg)
d.Changed = ahg
bQ:SafeCallback(ahg, d.Value, d.Value)
end

function d:SetValue(tx)
if d.Multi then
local ahh = {}
if type(tx) == 'table' then
for ahi in next, tx do
if table.find(d.Values, ahi) then
ahh[ahi] = true
end
end
end
rawset(d, 'Value', ahh)
else
if not tx then
rawset(d, 'Value', nil)
elseif table.find(d.Values, tx) then
rawset(d, 'Value', tx)
end
end
if d._optionButtons and d._builtValuesRef == d.Values then
for _, aLx in next, d._optionButtons do
aLx:UpdateButton()
end
else
d:BuildDropdownList()
end
d:Display()
if typeof(d.Callback) == 'function' then
bQ:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bQ:SafeCallback(d.Changed, d.Value)
end
end

function d:Destroy()
iX:Destroy()
bQ.Options[ago] = nil
end

d:BuildDropdownList()
d:Display()
local hf = {}
if type(L.Default) == 'table' then
for _, aLy in next, L.Default do
local ahj = table.find(d.Values, aLy)
if ahj then
hf[#hf + 1] = ahj
end
end
table.clear(L.Default)
elseif type(L.Default) == 'number' and d.Values[L.Default] ~= nil then
hf[#hf + 1] = L.Default
else
local ahk = table.find(d.Values, L.Default)
if ahk then
hf[#hf + 1] = ahk
end
end
if next(hf) then
for aLz = 1, #hf do
local ahl = hf[aLz]
if L.Multi then
if type(d.Value) ~= 'table' then
d.Value = {}
end
d.Value[d.Values[ahl]] = true
else
d.Value = d.Values[ahl]
break
end
end
d:BuildDropdownList()
d:Display()
end

function d:Lock(bjs)
if d.Locked then
return
end
d.Locked = true
d:Close()
if not d.LockOverlay then
local ahm = bP.IsMobile and 16 or 20
d.LockOverlay = aa('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = iX.Frame
}, {aa('UICorner', {CornerRadius = UDim.new(0, bP.Card.Radius)})})
d.LockIcon = aa('ImageLabel', {
Size = UDim2.fromOffset(ahm, ahm),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = d.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bQ.Utilities.Icons:SetIcon(d.LockIcon, 'lock') end)
end
d.LockOverlay.Visible = true
end

function d:Unlock()
if not d.Locked then
return
end
d.Locked = false
if d.LockOverlay then
d.LockOverlay.Visible = false
end
end
bQ.Options[ago] = d
d.Instance = iX
return setmetatable(d, {
__newindex = function(aLA, Af, Mk)
if Af == 'Value' then
task.spawn(d.SetValue, d, Mk)
elseif Af == 'Values' or Af == 'List' then
task.spawn(d.SetValues, d, Mk)
end
rawset(aLA, Af, Mk)
end
})
end
return to
end)()
end,




[17] = function()
local bjt, aLB, Ag = g(17)
return (function(...)
local Ml = aLB.Parent.Parent
local ahn, fK = Ag(Ml.Modules.Creator), Ag(Ml.Modules.Layout)
local aho, ahp, ty = ahn.AddSignal, Ml.Components, {}
ty.__index = ty
ty.__type = 'Input'

function ty:New(ahq, bH)
local oI = self.Library
assert(bH.Title, 'Input - Missing Title')
bH.Callback = bH.Callback or function() end
local X, jc = {
Value = bH.Default or bH.Value or '',
Numeric = bH.Numeric or false,
Finished = bH.Finished or false,
Callback = bH.Callback or function(bju) end,
ClearOnFocusLost = bH.ClearOnFocusLost or false,
Type = 'Input'
}, Ag(ahp.Element)(bH.Title, bH.Description, self.Container, false, {LabelRightReserve = fK.Card.ControlLabelRightReserve, Icon = bH.Icon})
X.SetTitle = jc.SetTitle
X.SetDesc = jc.SetDesc
local le = Ag(ahp.Textbox)(jc.Frame, true)
le.Frame.Position = UDim2.new(1, -fK.Card.TrailingInset, 0.5, 0)
le.Frame.AnchorPoint = Vector2.new(1, 0.5)
le.Frame.Size = UDim2.fromOffset(fK.Card.ControlMaxWidth, fK.Card.ControlHeight)
le.Input.Text = bH.Default or ''
le.Input.PlaceholderText = bH.Placeholder or ''
local jd, aLC, aLD = le.Input, fK.Card.ControlMaxWidth, fK.Card.ControlMinWidth

local function ahr()
local aLE = jc.Frame.AbsoluteSize.X - (fK.Card.TrailingInset + 8)
local aLF = math.max(aLD, math.min(aLC, aLE))
le.Frame.Size = UDim2.fromOffset(aLF, fK.Card.ControlHeight)
end
ahn.AddSignal(jc.Frame:GetPropertyChangedSignal'AbsoluteSize', ahr)
task.defer(ahr)

function X:SetValue(je)
if bH.MaxLength and #je > bH.MaxLength then
je = je:sub(1, bH.MaxLength)
end
if X.Numeric then
if (not tonumber(je)) and je:len() > 0 then
je = X.Value
end
end
rawset(X, 'Value', je)
jd.Text = je
if typeof(X.Callback) == 'function' then
oI:SafeCallback(X.Callback, X.Value)
end
if typeof(X.Changed) == 'function' then
oI:SafeCallback(X.Changed, X.Value)
end
end
if X.Finished then
aho(jd.FocusLost, function(aLG, bjv)
if not aLG then
return
end
X:SetValue(jd.Text)
if bH.ClearOnFocusLost then
jd.Text = ''
end
end)
else
aho(jd:GetPropertyChangedSignal'Text', function()
X:SetValue(jd.Text)
end)
end

function X:OnChanged(ahs)
X.Changed = ahs
oI:SafeCallback(ahs, X.Value, X.Value)
end

function X:Destroy()
jc:Destroy()
oI.Options[ahq] = nil
end

function X:Lock(bjw)
if X.Locked then
return
end
X.Locked = true
if not X.LockOverlay then
local aht = fK.IsMobile and 16 or 20
X.LockOverlay = New('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = jc.Frame
}, {New('UICorner', {CornerRadius = UDim.new(0, fK.Card.Radius)})})
X.LockIcon = New('ImageLabel', {
Size = UDim2.fromOffset(aht, aht),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = X.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
oI.Utilities.Icons:SetIcon(X.LockIcon, 'lock')
end
X.LockOverlay.Visible = true
jd.TextEditable = false
end

function X:Unlock()
if not X.Locked then
return
end
X.Locked = false
if X.LockOverlay then
X.LockOverlay.Visible = false
end
jd.TextEditable = true
end
oI.Options[ahq] = X
X.Instance = jc
return setmetatable(X, {
__newindex = function(aLH, ahu, ahv)
if ahu == 'Value' then
task.spawn(X.SetValue, X, ahv)
end
rawset(aLH, ahu, ahv)
end
})
end
return ty
end)()
end,




[18] = function()
local bjx, aLI, Mm = g(18)
return (function(...)
local jf, Mn = game:GetService'UserInputService', aLI.Parent.Parent
local Mo, lf = Mm(Mn.Modules.Creator), Mm(Mn.Modules.Layout)
local tz, aLJ, tA = Mo.New, Mn.Components, {}
tA.__index = tA
tA.__type = 'Keybind'

function tA:New(ahw, jg)
local dx, G, Mp, tB = self.Library, {
Value = jg.Default or jg.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = jg.Mode or 'Toggle',
Type = 'Keybind',
Callback = jg.Callback or function(bjy) end,
ChangedCallback = jg.ChangedCallback or function(bjz) end
}, false, Mm(aLJ.Element)(jg.Title or 'Keybind', jg.Description, self.Container, true, {LabelRightReserve = lf.Card.ControlLabelRightReserve, Icon = jg.Icon})
G.SetTitle = tB.SetTitle
G.SetDesc = tB.SetDesc
local Ah = tz('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = dx.Utilities:Prettify(G.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = lf.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, lf.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local ahx = lf.IsMobile and 6 or 8
local aLK = (tz('TextButton', {
Size = UDim2.fromOffset(0, lf.Card.ControlHeight),
Position = UDim2.new(1, -lf.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = tB.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
tz('UICorner', {CornerRadius = UDim.new(0, lf.Card.ControlCornerRadius)}),
tz('UIPadding', {PaddingLeft = UDim.new(0, ahx), PaddingRight = UDim.new(0, ahx)}),
tz('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
Ah
}))

function G:GetState()
if jf:GetFocusedTextBox() and G.Mode ~= 'Always' then
return false
end
if G.Mode == 'Always' then
return true
elseif G.Mode == 'Hold' then
if G.Value == 'None' then
return false
end
local Ai = G.Value
if Ai == 'LeftMousebutton' or Ai == 'RightMousebutton' then
return Ai == 'LeftMousebutton' and jf:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or Ai == 'RightMousebutton' and jf:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return jf:IsKeyDown(Enum.KeyCode[G.Value])
end
else
return G.Toggled
end
end

function G:SetValue(tC, Mq)
tC = tC or G.Value
Mq = Mq or G.Mode
rawset(G, 'Value', tC)
G.Mode = Mq
Ah.Text = dx.Utilities:Prettify(G.Value)
if typeof(G.ChangedCallback) == 'function' then
dx:SafeCallback(G.ChangedCallback, tC)
end
if typeof(G.Changed) == 'function' then
dx:SafeCallback(G.Changed, tC)
end
end

function G:OnClick(aLL)
G.Clicked = aLL
end

function G:OnChanged(ahy)
G.Changed = ahy
dx:SafeCallback(ahy, G.Value, G.Value)
end

function G:DoClick()
if typeof(G.Callback) == 'function' then
dx:SafeCallback(G.Callback, G.Toggled)
end
if typeof(G.Clicked) == 'function' then
dx:SafeCallback(G.Clicked, G.Toggled)
end
end

function G:Destroy()
tB:Destroy()
dx.Options[ahw] = nil
end
Mo.AddSignal(aLK.InputBegan, function(ahz)
if ahz.UserInputType == Enum.UserInputType.MouseButton1 or ahz.UserInputType == Enum.UserInputType.Touch then
Mp = true
Ah.Text = '...'
wait(0.2)
jf.InputBegan:Once(function(Aj)
local lg
if Aj.UserInputType == Enum.UserInputType.Keyboard then
lg = Aj.KeyCode.Name
elseif Aj.UserInputType == Enum.UserInputType.MouseButton1 then
lg = 'LeftMousebutton'
elseif Aj.UserInputType == Enum.UserInputType.MouseButton2 then
lg = 'RightMousebutton'
end
jf.InputEnded:Once(function(lh)
if (lh.KeyCode.Name == lg or lg == 'LeftMousebutton' and lh.UserInputType == Enum.UserInputType.MouseButton1 or lg == 'RightMousebutton' and lh.UserInputType == Enum.UserInputType.MouseButton2) and not dx.Unloaded then
Mp = false
G.Value = lg
Ah.Text = dx.Utilities:Prettify(G.Value)
dx:SafeCallback(G.ChangedCallback, lh.KeyCode or lh.UserInputType)
dx:SafeCallback(G.Changed, lh.KeyCode or lh.UserInputType)
end
end)
end)
end
end)
Mo.AddSignal(jf.InputBegan, function(tD)
if not Mp and not jf:GetFocusedTextBox() then
if G.Mode == 'Toggle' then
local oJ = G.Value
if oJ == 'LeftMousebutton' or oJ == 'RightMousebutton' then
if oJ == 'LeftMousebutton' and tD.UserInputType == Enum.UserInputType.MouseButton1 or oJ == 'RightMousebutton' and tD.UserInputType == Enum.UserInputType.MouseButton2 then
G.Toggled = not G.Toggled
G:DoClick()
end
elseif tD.UserInputType == Enum.UserInputType.Keyboard then
if tD.KeyCode.Name == oJ or tD.KeyCode == oJ then
G.Toggled = not G.Toggled
G:DoClick()
end
end
end
end
end)
G:SetValue(G.Value)
dx.Options[ahw] = G
G.Instance = tB
return setmetatable(G, {
__newindex = function(aLM, ahA, ahB)
if ahA == 'Value' then
task.spawn(G.SetValue, G, ahB)
end
rawset(aLM, ahA, ahB)
end
})
end
return tA
end)()
end,




[19] = function()
local bjA, aLN, Mr = g(19)
return (function(...)
local Ms = aLN.Parent.Parent
local fL, tE, aLO, tF = Mr(Ms.Modules.Creator), Mr(Ms.Modules.Layout), Ms.Components, {}
local ej = fL.New
tF.__index = tF
tF.__type = 'Paragraph'

function tF:New(Ak, aLP)
local tG = self.Library
local tH = typeof(Ak) == 'string' and Ak or nil
local T = typeof(Ak) == 'table' and Ak or aLP
assert(typeof(T) == 'table' and T.Title, 'Paragraph - Missing Title')
T.Content = T.Content ~= nil and T.Content or (T.Description or '')

local fM = tE.IsMobile
local oK = T.Avatar ~= nil and T.Avatar or T.Image
local Mt = oK ~= nil or T.Fallback ~= nil or T.Status ~= nil or T.ShowAvatar == true
local tI = tonumber(T.AvatarSize or T.ImageSize) or (fM and 38 or 46)
local ahC = T.AvatarCorner or T.ImageCorner
local ahD = ahC == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(ahC) or 10)
local Al = tostring(T.ImageSide or 'Left'):lower()

local oL = T.PopoutImage or (T.Popout == true and (fL.FindCompanionCutoutPath(oK or '') or oK) or nil)
local Mu = (typeof(oL) == 'string' and oL ~= '') or T.Popout == true
local Mv = Mu and (tonumber(T.PopoutHeight) or (fM and 18 or 26)) or 0

local Am = fM and tE.Card.LeftInset or 16
if Mt and Al == 'right' then
Am += tI + 12
elseif Mu and tostring(T.PopoutSide or 'Right'):lower() == 'right' then
Am += (fM and 64 or 86)
end

local ah = {
Value = T.Content,
Callback = T.Callback or function(bjB) end,
Type = 'Paragraph'
}

local aG = Mr(aLO.Element)(T.Title, ah.Value, self.Container, false, {
AutoTitleHeight = true,
LabelRightReserve = Am,
TitleAlignment = T.TitleAlignment == 'Middle' and 'Center' or T.TitleAlignment,
DescriptionAlignment = T.ContentAlignment == 'Middle' and 'Center' or T.ContentAlignment,
Icon = (not Mt) and T.Icon or nil
})
aG.Frame.BackgroundTransparency = 0.88
aG.Border.Transparency = 0.48

local oM = aG.Frame
local Mw = nil
if Mu then
oM = ej('Frame', {
Name = tH or 'ParagraphPopoutRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
aG.Frame.Parent = oM
aG.Frame.Position = UDim2.fromOffset(0, Mv)
Mw = ej('ImageLabel', {
Name = 'ParagraphPopoutImg',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = oM
})
local function ahE()
if oM.Parent and aG.Frame.Parent then
oM.Size = UDim2.new(1, 0, 0, aG.Frame.AbsoluteSize.Y + Mv)
end
end
fL.AddSignal(aG.Frame:GetPropertyChangedSignal('AbsoluteSize'), ahE)
task.defer(ahE)
local ahF = fL.BindSmartPopoutLayout(aG.Frame, nil, Mw, {
PopoutHeight = Mv,
PopoutRaw = oL or '',
PopoutMode = 'Standalone',
Side = T.PopoutSide or 'Right'
})
if oL and oL ~= '' then
fL.ApplyImageSource(Mw, oL, T.PopoutCacheKey, nil, ahF)
task.defer(ahF)
end
end

if T.Verified then
fL.SetVerifiedBadge(aG.TitleLabel, true, fM and 13 or 15)
end

local tJ, ahG, ahH, An
local function Mx()
if tJ then
return
end
local Ao = tE.Card.LeftInset
if Al ~= 'right' then
local ahI = tI + 12
aG.LabelHolder.Position = UDim2.fromOffset(Ao + ahI, 0)
aG.LabelHolder.Size = UDim2.new(1, -(Ao + ahI + Am), 0, 0)
end
ej('UISizeConstraint', {
MinSize = Vector2.new(0, tI + (fM and 14 or 20)),
Parent = aG.Frame
})
tJ = ej('Frame', {
Name = 'ParagraphImageWrap',
AnchorPoint = Al == 'right' and Vector2.new(1, 0) or Vector2.new(0, 0),
Position = Al == 'right' and UDim2.new(1, -Ao, 0, tE.Card.TopInset) or UDim2.fromOffset(Ao, tE.Card.TopInset),
Size = UDim2.fromOffset(tI, tI),
BackgroundColor3 = T.AccentColor or Color3.fromRGB(36, 42, 56),
BackgroundTransparency = 0.15,
ZIndex = 3,
Parent = aG.Frame
}, {
ej('UICorner', {CornerRadius = ahD}),
ej('UIStroke', {Thickness = 1.2, Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}})
})
ahH = ej('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(T.Fallback or ''),
TextColor3 = Color3.new(1, 1, 1),
TextSize = fM and 13 or 15,
ZIndex = 3,
Parent = tJ
})
ahG = ej('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 4,
Parent = tJ
}, {ej('UICorner', {CornerRadius = ahD})})
end

function ah:SetImage(aLQ, aLR)
Mx()
fL.ApplyImageSource(ahG, aLQ, aLR or T.AvatarCacheKey, ahH)
end
ah.SetAvatar = ah.SetImage

function ah:SetStatus(aLS)
Mx()
local Ap = fL.ResolveStatusInfo(aLS)
if not An then
local ahJ = fM and 10 or 12
An = ej('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 2, 1, 2),
Size = UDim2.fromOffset(ahJ, ahJ),
BackgroundColor3 = Ap or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = tJ
}, {
ej('UICorner', {CornerRadius = UDim.new(1, 0)}),
ej('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
An.Visible = Ap ~= nil
if Ap then
An.BackgroundColor3 = Ap
end
end

function ah:SetVerified(aLT)
fL.SetVerifiedBadge(aG.TitleLabel, aLT, fM and 13 or 15)
end

if Mt then
Mx()
if oK and oK ~= '' then
ah:SetImage(oK)
end
if T.Status ~= nil then
ah:SetStatus(T.Status)
end
end

aG.LabelHolder.UIListLayout.Padding = UDim.new(0, fM and 3 or 4)
aG.TitleLabel.LayoutOrder = 1
aG.DescLabel.LayoutOrder = 2
local My = fL.CreateStatusBarsController(aG.LabelHolder, 3)
if typeof(T.Bars) == 'table' then
My:SetBars(T.Bars)
end

function ah:SetBars(aLU)
My:SetBars(aLU)
end

function ah:SetTitle(aLV)
aG:SetTitle(aLV)
end

function ah:OnChanged(ahK)
ah.Changed = ahK
tG:SafeCallback(ahK, ah.Value, ah.Value)
end

function ah:SetContent(tK)
tK = tK == nil and '' or tostring(tK)
rawset(ah, 'Value', tK)
aG:SetDesc(tK)
aG.Frame.BackgroundTransparency = 0.88
aG.Border.Transparency = 0.48
if typeof(ah.Callback) == 'function' then
tG:SafeCallback(ah.Callback, ah.Value)
end
if typeof(ah.Changed) == 'function' then
tG:SafeCallback(ah.Changed, ah.Value)
end
end

function ah:SetValue(aLW)
ah:SetContent(aLW)
end

function ah:Destroy()
oM:Destroy()
if tH then
tG.Options[tH] = nil
end
end

ah:SetValue(ah.Value)
if tH then
tG.Options[tH] = ah
end
ah.Instance = aG
ah.BarsController = My
return setmetatable(ah, {
__newindex = function(aLX, ahL, ahM)
if ahL == 'Value' then
task.spawn(ah.SetValue, ah, ahM)
end
rawset(aLX, ahL, ahM)
end
})
end
return tF
end)()
end,




[20] = function()
local bjC, aLY, Mz = g(20)
return (function(...)
local ahN, MA = game:GetService'UserInputService', aLY.Parent.Parent
local li, dy = Mz(MA.Modules.Creator), Mz(MA.Modules.Layout)
local dz, aLZ, tL = li.New, MA.Components, {}
tL.__index = tL
tL.__type = 'Slider'

function tL:New(ahO, cS)
local lj = self.Library
assert(cS.Max, 'Slider - Missing maximum value.')
local J, Aq, jh = {
Value = nil,
Min = typeof(cS.Min) == 'number' and cS.Min or 0,
Max = cS.Max,
Rounding = typeof(cS.Rounding) == 'number' and cS.Rounding or 0,
Callback = typeof(cS.Callback) == 'function' and cS.Callback or function(bjD, bjE) end,
Changed = cS.Changed or function() end,
Type = 'Slider'
}, false, Mz(aLZ.Element)(cS.Title or 'Slider', cS.Description, self.Container, false, {LabelRightReserve = dy.IsMobile and 136 or 212, Icon = cS.Icon})
J.SetTitle = jh.SetTitle
J.SetDesc = jh.SetDesc
local Ar = dy.IsMobile and 18 or 14
local MB = math.floor(Ar / 2)
local MC = dz('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, -MB, 0.5, 0),
Size = UDim2.fromOffset(Ar, Ar),
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {dz('UICorner', {CornerRadius = UDim.new(1, 0)})})
local MD, ahP, As = dz('Frame', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(MB, 0),
Size = UDim2.new(1, -Ar, 1, 0)
}, {MC}), dz('Frame', {Size = UDim2.new(0, 0, 1, 0), ThemeTag = {BackgroundColor3 = 'Accent'}}, {dz('UICorner', {CornerRadius = UDim.new(1, 0)})}), dz('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = 'Value',
ClearTextOnFocus = true,
TextSize = dy.IsMobile and 10 or 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Right,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Size = UDim2.new(0, dy.IsMobile and 44 or 100, 0, dy.Card.TitleHeight),
Position = UDim2.new(0, dy.IsMobile and -10 or -6, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
ZIndex = 7,
ThemeTag = {TextColor3 = 'SubText'}
})
local ME = dz('TextButton', {
Name = 'TouchHitbox',
Text = '',
AutoButtonColor = false,
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, dy.IsMobile and 28 or 18, 0, dy.IsMobile and 44 or 28),
ZIndex = 6
})
dz('Frame', {
Size = UDim2.new(1, 0, 0, dy.IsMobile and 6 or 4),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -dy.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 0.4,
Parent = jh.Frame,
ThemeTag = {BackgroundColor3 = 'SliderRail'}
}, {
dz('UICorner', {CornerRadius = UDim.new(1, 0)}),
dz('UISizeConstraint', {MaxSize = Vector2.new(dy.IsMobile and 88 or 150, math.huge)}),
As,
ahP,
MD,
ME
})
local tM, MF = nil, {}
local function aMa()
for At in next, MF do
if At and At.Parent then
At.ScrollingEnabled = true
end
MF[At] = nil
end
end
local function MG()
if Aq then
Aq = false
tM = nil
aMa()
end
end
local function ahQ(aMb)
local ahR = MD.AbsoluteSize.X
if ahR <= 0 then
return
end
local aMc = math.clamp((aMb - MD.AbsolutePosition.X) / ahR, 0, 1)
J:SetValue(J.Min + ((J.Max - J.Min) * aMc))
end
local function ahS(tN)
if J.Locked then
return
end
if tN.UserInputType == Enum.UserInputType.MouseButton1 or tN.UserInputType == Enum.UserInputType.Touch then
Aq = true
tM = tN
if tN.UserInputType == Enum.UserInputType.Touch then
local lk = jh.Frame and jh.Frame.Parent
while lk do
if lk:IsA('ScrollingFrame') and lk.ScrollingEnabled then
MF[lk] = true
lk.ScrollingEnabled = false
end
lk = lk.Parent
end
end
ahQ(tN.Position.X)
end
end
li.AddSignal(ME.InputBegan, ahS)
li.AddSignal(MC.InputBegan, ahS)
li.AddSignal(ME.InputEnded, function(MH)
if MH == tM or MH.UserInputType == Enum.UserInputType.MouseButton1 or MH.UserInputType == Enum.UserInputType.Touch then
MG()
end
end)
li.AddSignal(ahN.InputEnded, function(MI)
if MI == tM or MI.UserInputType == Enum.UserInputType.MouseButton1 or MI.UserInputType == Enum.UserInputType.Touch then
MG()
end
end)

function J:OnChanged(ahT)
J.Changed = ahT
lj:SafeCallback(ahT, J.Value, J.Value)
end

function J:SetValue(ahU)
local ahV = self.Value or ahU
rawset(self, 'Value', lj.Utilities:Round(math.clamp(ahU, J.Min, J.Max), J.Rounding))
MC.Position = UDim2.new((self.Value - J.Min) / (J.Max - J.Min), -MB, 0.5, 0)
ahP.Size = UDim2.fromScale((self.Value - J.Min) / (J.Max - J.Min), 1)
As.Text = tostring(self.Value)
if typeof(J.Callback) == 'function' then
lj:SafeCallback(J.Callback, self.Value, ahV)
end
if typeof(J.Changed) == 'function' then
lj:SafeCallback(J.Changed, self.Value, ahV)
end
end
li.AddSignal(ahN.InputChanged, function(Au)
if Aq and (Au == tM or Au.UserInputType == Enum.UserInputType.MouseMovement or Au.UserInputType == Enum.UserInputType.Touch) then
ahQ(Au.Position.X)
end
end)
li.AddSignal(As.FocusLost, function()
J:SetValue(tonumber(As.Text) or J.Value)
end)

function J:Destroy()
MG()
jh:Destroy()
lj.Options[ahO] = nil
end

function J:Lock(bjF)
if J.Locked then
return
end
J.Locked = true
if not J.LockOverlay then
local ahW = dy.IsMobile and 16 or 20
J.LockOverlay = dz('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = jh.Frame
}, {dz('UICorner', {CornerRadius = UDim.new(0, dy.Card.Radius)})})
J.LockIcon = dz('ImageLabel', {
Size = UDim2.fromOffset(ahW, ahW),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = J.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
lj.Utilities.Icons:SetIcon(J.LockIcon, 'lock')
end
J.LockOverlay.Visible = true
end

function J:Unlock()
if not J.Locked then
return
end
J.Locked = false
if J.LockOverlay then
J.LockOverlay.Visible = false
end
end
J:SetValue(typeof(cS.Default) == 'number' and cS.Default or J.Min)
lj.Options[ahO] = J
J.Instance = jh
return setmetatable(J, {
__newindex = function(aMd, ahX, ahY)
if ahX == 'Value' then
task.spawn(J.SetValue, J, ahY)
end
rawset(aMd, ahX, ahY)
end
})
end
return tL
end)()
end,




[21] = function()
local bjG, aMe, MJ = g(21)
return (function(...)
local Av, ji, MK = game:GetService'TweenService', game:GetService'UserInputService', aMe.Parent.Parent
local ll, bu = MJ(MK.Modules.Creator), MJ(MK.Modules.Layout)
local bT, aMf, tO = ll.New, MK.Components, {}
tO.__index = tO
tO.__type = 'Toggle'

function tO:New(ahZ, lm)
local ce = self.Library
assert(lm.Title, 'Toggle - Missing Title')
local D, hg = {
Value = lm.Default or lm.Value or false,
Callback = lm.Callback or function(bjH) end,
Type = 'Toggle',
ParticleToken = 0
}, MJ(aMf.Element)(lm.Title, lm.Description, self.Container, true, {LabelRightReserve = bu.Card.ToggleLabelRightReserve, Icon = lm.Icon})
D.SetTitle = hg.SetTitle
D.SetDesc = hg.SetDesc
local aMg, aia = bu.IsMobile and 30 or 36, bu.IsMobile and 16 or 18
local aib, aMh = bu.IsMobile and 12 or 14, bu.IsMobile and 16 or 19
local Aw, aic, aid = (bT('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(aib, aib),
Position = UDim2.new(0, 2, 0.5, 0),
BackgroundTransparency = 0.35,
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'ToggleSlider'}
}, {bT('UICorner', {CornerRadius = UDim.new(1, 0)})})), bT('UIStroke', {Transparency = 0.5, ThemeTag = {Color = 'ToggleSlider'}}), (bT('Frame', {
Size = UDim2.new(1, -(bu.Card.ParticleInset * 2), 1, -(bu.Card.ParticleInset * 2)),
Position = UDim2.fromOffset(bu.Card.ParticleInset, bu.Card.ParticleInset),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 0,
Parent = hg.Frame
}, {bT('UICorner', {CornerRadius = UDim.new(0, bu.Card.Radius - 2)})}))
local aie, Ax = (bT('Frame', {
Size = UDim2.fromOffset(aMg, aia),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bu.Card.TrailingInset, 0.5, 0),
Parent = hg.Frame,
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {bT('UICorner', {CornerRadius = UDim.new(0, math.floor(aia / 2))}), aic, Aw})), {}

local function aMi(aMj, aMk)
for _, aMl in next, Ax do
Av:Create(aMl, TweenInfo.new(aMk, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = aMj}):Play()
end
end

local function aMm(hh, aif)
task.spawn(function()
while D.ParticleToken == aif and D.Value and hh.Parent do
local aig = aid.AbsoluteSize
local aih, aii = math.max(18, math.floor(aig.X) - 10), math.max(18, math.floor(aig.Y) - 10)
local aij = math.random(8, aih)
local aMn, aik = math.clamp(aij + math.random(18, 34), 8, aih), math.random(8, aii)
local aMo, aMp, ML = math.clamp(aik + math.random(-6, 6), 8, aii), math.random(45, 68) / 100, math.random(18, 30) / 10
hh.Visible = true
hh.Position = UDim2.fromOffset(aij, aik)
hh.BackgroundTransparency = 1
Av:Create(hh, TweenInfo.new(ML, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(aMn, aMo), BackgroundTransparency = aMp}):Play()
task.wait(ML * 0.6)
if D.ParticleToken ~= aif or not D.Value or not hh.Parent then
break
end
Av:Create(hh, TweenInfo.new(ML * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
task.wait(math.random(10, 24) / 100)
end
if hh.Parent then
hh.BackgroundTransparency = 1
end
end)
end
for aMq = 1, 6 do
local ail = math.random(1, 2) + (aMq % 3 == 0 and 1 or 0)
local aMr = (bT('Frame', {
Size = UDim2.fromOffset(ail, ail),
Position = UDim2.fromOffset(math.random(8, 36), math.random(8, 24)),
BackgroundColor3 = Color3.fromRGB(234, 247, 255),
BackgroundTransparency = 1,
Visible = true,
Parent = aid,
ZIndex = 0
}, {bT('UICorner', {CornerRadius = UDim.new(1, 0)})}))
Ax[#Ax + 1] = aMr
end

local function aMs(aMt)
D.ParticleToken += 1
local aMu = D.ParticleToken
if not aMt then
aMi(1, 0.15)
return
end
for _, aMv in next, Ax do
aMm(aMv, aMu)
end
end

function D:OnChanged(aim)
D.Changed = aim
ce:SafeCallback(aim, D.Value, D.Value)
end

function D:SetValue(MM)
MM = not not MM
rawset(D, 'Value', MM)
ll.OverrideTag(aic, {Color = D.Value and 'Accent' or 'ToggleSlider'})
ll.OverrideTag(Aw, {BackgroundColor3 = D.Value and 'ToggleToggled' or 'ToggleSlider'})
Aw:TweenPosition(UDim2.new(0, D.Value and aMh or 2, 0.5, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quint, 0.25, true)
Av:Create(aie, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = D.Value and 0.08 or 1}):Play()
Aw.BackgroundTransparency = D.Value and 0 or 0.35
aMs(D.Value)
if typeof(D.Callback) == 'function' then
ce:SafeCallback(D.Callback, D.Value)
end
if typeof(D.Changed) == 'function' then
ce:SafeCallback(D.Changed, D.Value)
end
end

function D:Destroy()
D.ParticleToken += 1
hg:Destroy()
ce.Options[ahZ] = nil
end

function D:Lock(bjI)
if D.Locked then
return
end
D.Locked = true
if not D.LockOverlay then
local ain = bu.IsMobile and 16 or 20
D.LockOverlay = bT('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = hg.Frame
}, {bT('UICorner', {CornerRadius = UDim.new(0, bu.Card.Radius)})})
D.LockIcon = bT('ImageLabel', {
Size = UDim2.fromOffset(ain, ain),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = D.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
ce.Utilities.Icons:SetIcon(D.LockIcon, 'lock')
end
D.LockOverlay.Visible = true
end

function D:Unlock()
if not D.Locked then
return
end
D.Locked = false
if D.LockOverlay then
D.LockOverlay.Visible = false
end
end
ll.AddSignal(hg.Frame.MouseButton1Click, function()
if D.Locked then
return
end
D:SetValue(not D.Value)
end)
D.Keybind = setmetatable({}, {
__call = function(bjJ, aio, aip, tP)
local bk, MN = {
Value = tP.Default or tP.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = tP.Mode or 'Toggle',
Type = 'Keybind',
Callback = tP.Callback or function(bjK) end,
ChangedCallback = tP.ChangedCallback or function(bjL) end,
Instance = nil
}, false
local MO = bT('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = ce.Utilities:Prettify(bk.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bu.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, bu.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local aiq = bu.IsMobile and 6 or 8
local jj = bT('TextButton', {
Size = UDim2.fromOffset(0, bu.Card.ControlHeight),
Position = UDim2.new(1, -bu.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = hg.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
bT('UICorner', {CornerRadius = UDim.new(0, bu.Card.ControlCornerRadius)}),
bT('UIPadding', {PaddingLeft = UDim.new(0, aiq), PaddingRight = UDim.new(0, aiq)}),
bT('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
MO
})
bk.Instance = setmetatable({CreatedAt = tick()}, {
__index = function(air, MP)
if rawget(air, MP) then
return rawget(air, MP)
else
return jj[MP]
end
end
})

local function aMw()
aie.Position = UDim2.new(1, jj.Position.X.Offset - jj.AbsoluteSize.X - bu.Card.ControlGap, 0.5, 0)
end

function bk:GetState()
if ji:GetFocusedTextBox() and self.Mode ~= 'Always' then
return false
end
if self.Mode == 'Always' then
return true
elseif self.Mode == 'Hold' then
if self.Value == 'None' then
return false
end
local Ay = self.Value
if Ay == 'LeftMousebutton' or Ay == 'RightMousebutton' then
return Ay == 'LeftMousebutton' and ji:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or Ay == 'RightMousebutton' and ji:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return ji:IsKeyDown(Enum.KeyCode[self.Value])
end
else
return self.Toggled
end
end

function bk:SetValue(MQ, MR)
MQ = MQ or self.Value
MR = MR or self.Mode
self.Value = MQ
self.Mode = MR
MO.Text = ce.Utilities:Prettify(self.Value)
end

function bk:OnClick(aMx)
self.Clicked = aMx
end

function bk:OnChanged(ais)
self.Changed = ais
ce:SafeCallback(ais, self.Value, self.Value)
end

function bk:DoClick()
D:SetValue(not D.Value)
if typeof(self.Callback) == 'function' then
ce:SafeCallback(self.Callback, self.Value)
end
if typeof(self.Clicked) == 'function' then
ce:SafeCallback(self.Clicked, self.Value)
end
end

function bk:Destroy()
jj.Size = UDim2.new()
jj.Position = UDim2.new()
jj:Destroy()
ce.Options[aip] = nil
end
ll.AddSignal(jj.InputBegan, function(ait)
if ait.UserInputType == Enum.UserInputType.MouseButton1 or ait.UserInputType == Enum.UserInputType.Touch then
MN = true
MO.Text = '...'
wait(0.2)
ji.InputBegan:Once(function(Az)
local ln
if Az.UserInputType == Enum.UserInputType.Keyboard then
ln = Az.KeyCode.Name
elseif Az.UserInputType == Enum.UserInputType.MouseButton1 then
ln = 'LeftMousebutton'
elseif Az.UserInputType == Enum.UserInputType.MouseButton2 then
ln = 'RightMousebutton'
end
ji.InputEnded:Once(function(lo)
if (lo.KeyCode.Name == ln or ln == 'LeftMousebutton' and lo.UserInputType == Enum.UserInputType.MouseButton1 or ln == 'RightMousebutton' and lo.UserInputType == Enum.UserInputType.MouseButton2) and not ce.Unloaded then
MN = false
bk:SetValue(ln)
ce:SafeCallback(aio.ChangedCallback, lo.KeyCode or lo.UserInputType)
ce:SafeCallback(aio.Changed, lo.KeyCode or lo.UserInputType)
end
end)
end)
end
end)
ll.AddSignal(ji.InputBegan, function(tQ)
if not MN and not ji:GetFocusedTextBox() then
if bk.Mode == 'Toggle' then
local oN = bk.Value
if oN == 'LeftMousebutton' or oN == 'RightMousebutton' then
if oN == 'LeftMousebutton' and tQ.UserInputType == Enum.UserInputType.MouseButton1 or oN == 'RightMousebutton' and tQ.UserInputType == Enum.UserInputType.MouseButton2 then
bk.Toggled = not bk.Toggled
bk:DoClick()
end
elseif tQ.UserInputType == Enum.UserInputType.Keyboard then
if tQ.KeyCode.Name == oN or tQ.KeyCode == oN then
bk.Toggled = not bk.Toggled
bk:DoClick()
end
end
end
end
end)
ll.AddSignal(jj:GetPropertyChangedSignal'AbsoluteSize', aMw)
ce.Options[aip] = bk
D.Keybind = bk
return setmetatable(D.Keybind, {
__newindex = function(aMy, aiu, aiv)
if aiu == 'Value' then
task.spawn(bk.SetValue, bk, aiv)
end
rawset(aMy, aiu, aiv)
end
})
end
})
D:SetValue(D.Value)
ce.Options[ahZ] = D
D.Instance = hg
return setmetatable(D, {
__newindex = function(aMz, aiw, aix)
if aiw == 'Value' then
task.spawn(D.SetValue, D, aix)
end
rawset(aMz, aiw, aix)
end
})
end
return tO
end)()
end,




[23] = function()
local bjM, MS, MT = g(23)
return (function(...)
local AA = {
AcrylicBlur = MT(MS.AcrylicBlur),
CreateAcrylic = MT(MS.CreateAcrylic),
AcrylicPaint = MT(MS.AcrylicPaint)
}

function AA.init()
if getgenv().AcrylicController then
return
end
local tR = Instance.new'DepthOfFieldEffect'
tR.FarIntensity = 0
tR.InFocusRadius = 0.1
tR.NearIntensity = 1
local MU = {}
getgenv().AcrylicController = {ActiveModels = {}}
getgenv().AcrylicController.Enable = function()
for _, aMA in next, MU do
aMA.Enabled = false
end
tR.Parent = game:GetService'Lighting'
end
getgenv().AcrylicController.Disable = function()
for _, aiy in next, MU do
aiy.Enabled = aiy.enabled
end
tR.Parent = nil
end
getgenv().AcrylicController.Update = function()
local MV = 0
for _, aMB in next, getgenv().AcrylicController.ActiveModels do
if aMB then
MV = MV + 1
end
end
if MV > 0 then
getgenv().AcrylicController.Enable()
else
getgenv().AcrylicController.Disable()
end
end

local function aMC()
local function aiz(MW)
if MW:IsA'DepthOfFieldEffect' then
MU[MW] = {enabled = MW.Enabled}
end
end
for _, aMD in next, game:GetService'Lighting':GetChildren() do
aiz(aMD)
end
if game:GetService'Workspace'.CurrentCamera then
for _, aME in next, game:GetService'Workspace'.CurrentCamera:GetChildren() do
aiz(aME)
end
end
end
aMC()
getgenv().AcrylicController.Enable()
AA.Enable = getgenv().AcrylicController.Enable
AA.Disable = getgenv().AcrylicController.Disable
end
return AA
end)()
end,




[24] = function()
local bjN, MX, MY = g(24)
return (function(...)
local aMF = MX.Parent.Parent.Parent
local AB, aMG, MZ, aMH = MY(aMF.Modules.Creator), MY(MX.Parent.CreateAcrylic), unpack(MY(MX.Parent.Utils))
local aiA = Instance.new('Folder', game:GetService'Workspace'.CurrentCamera)

local function aMI(tS)
local lp = {}
tS = tS or 0.001
local oO, oP = {topLeft = Vector2.new(), topRight = Vector2.new(), bottomRight = Vector2.new()}, aMG()
local aiB = oP:FindFirstChildWhichIsA'SpecialMesh'
oP.Parent = aiA

local function aMJ(aiC, Na)
oO.topLeft = Na
oO.topRight = Na + Vector2.new(aiC.X, 0)
oO.bottomRight = Na + aiC
end

local function tT()
local aiD = game:GetService'Workspace'.CurrentCamera
local Nb, aMK, aML, aMM = (aiD and {(aiD.CFrame)} or {(CFrame.identity)})[1], oO.topLeft, oO.topRight, oO.bottomRight
local aiE, aiF, aiG = MZ(aMK, tS), MZ(aML, tS), MZ(aMM, tS)
local aMN, aMO = (aiF - aiE).Magnitude, (aiF - aiG).Magnitude
oP.CFrame = CFrame.fromMatrix((aiE + aiG) / 2, Nb.XVector, Nb.YVector, Nb.ZVector)
if aiB then
aiB.Scale = Vector3.new(aMN, aMO, 0)
end
end

local function aMP(aiH)
local AC = aMH()
local aMQ, aMR = aiH.AbsoluteSize - Vector2.new(AC, AC), aiH.AbsolutePosition + Vector2.new(AC / 2, AC / 2)
aMJ(aMQ, aMR)
task.spawn(tT)
end

local function aMS()
local AD = game:GetService'Workspace'.CurrentCamera
if not AD then
return
end
lp[#lp + 1] = AD:GetPropertyChangedSignal'CFrame':Connect(tT)
lp[#lp + 1] = AD:GetPropertyChangedSignal'ViewportSize':Connect(tT)
lp[#lp + 1] = AD:GetPropertyChangedSignal'FieldOfView':Connect(tT)
task.spawn(tT)
end
oP.Destroying:Connect(function()
for _, aMT in lp do
pcall(function()
aMT:Disconnect()
end)
end
local Nc = getgenv().AcrylicController
if Nc then
Nc.ActiveModels[oP] = nil
Nc.Update()
end
end)
aMS()
return aMP, oP
end
return function(aMU)
local oQ, aiI, AE = {}, aMI(aMU)
local tU = AB.New('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
AB.AddSignal(tU:GetPropertyChangedSignal'AbsolutePosition', function()
aiI(tU)
end)
AB.AddSignal(tU:GetPropertyChangedSignal'AbsoluteSize', function()
aiI(tU)
end)
oQ.AddParent = function(aiJ)
AB.AddSignal(aiJ:GetPropertyChangedSignal'Visible', function()
oQ.SetVisibility(aiJ.Visible)
end)
end
oQ.SetVisibility = function(Nd)
AE.Transparency = Nd and 0.98 or 1
AE.Parent = Nd and aiA or nil
local Ne = getgenv().AcrylicController
if Ne then
Ne.ActiveModels[AE] = Nd or nil
Ne.Update()
end
end
oQ.Frame = tU
oQ.Model = AE
return oQ
end
end)()
end,




[25] = function()
local bjO, aiK, Nf = g(25)
return (function(...)
local aiL = aiK.Parent.Parent.Parent
local AF, aMV = Nf(aiL.Modules.Creator), Nf(aiK.Parent.AcrylicBlur)
local aY = AF.New
local aMW = game:GetService('RunService')
return function(bjP)
local l = {}
l.CustomBackground = aY('ImageLabel', {
Name = 'CustomBackground',
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Image = '',
ImageColor3 = Color3.fromRGB(255, 255, 255),
ImageTransparency = 0,
ScaleType = Enum.ScaleType.Crop,
ResampleMode = Enum.ResamplerMode.Default,
Visible = false,
ZIndex = 1
}, {aY('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.CustomVideo = aY('VideoFrame', {
Name = 'CustomVideo',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Looped = true,
Playing = false,
Volume = 0,
Visible = true
})
l.VideoCanvas = aY('CanvasGroup', {
Name = 'VideoCanvas',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
GroupTransparency = 0,
Visible = false,
ZIndex = 1
}, {
aY('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.CustomVideo
})
l.BackgroundClip = aY('Frame', {
Name = 'BackgroundClip',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 1
}, {
aY('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.CustomBackground,
l.VideoCanvas
})
l.GradientFrame = aY('Frame', {
Name = 'GradientFrame',
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.4,
Size = UDim2.fromScale(1, 1),
ZIndex = 2
}, {
aY('UICorner', {CornerRadius = UDim.new(0, 8)}),
aY('UIGradient', {Rotation = 90, ThemeTag = {Color = 'AcrylicGradient'}})
})
l.FineNoiseLabel = aY('ImageLabel', {
Image = 'rbxassetid://9968344105',
ImageTransparency = 0.98,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.new(0, 128, 0, 128),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = 2
}, {aY('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.NoiseLabel = aY('ImageLabel', {
Image = 'rbxassetid://9968344227',
ImageTransparency = 0.9,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.new(0, 128, 0, 128),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = 2,
ThemeTag = {ImageTransparency = 'AcrylicNoise'}
}, {aY('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.Frame = aY('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 0.9,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BorderSizePixel = 0
}, {
aY('ImageLabel', {
Image = 'rbxassetid://8992230677',
ScaleType = 'Slice',
SliceCenter = Rect.new(Vector2.new(99, 99), Vector2.new(99, 99)),
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.new(1, 120, 1, 116),
Position = UDim2.new(0.5, 0, 0.5, 0),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(0, 0, 0),
ImageTransparency = 0.7,
ZIndex = 0
}),
aY('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.BackgroundClip,
aY('Frame', {
BackgroundTransparency = 0.45,
Size = UDim2.fromScale(1, 1),
Name = 'Background',
ZIndex = 2,
ThemeTag = {BackgroundColor3 = 'AcrylicMain'}
}, {aY('UICorner', {CornerRadius = UDim.new(0, 8)})}),
l.GradientFrame,
l.FineNoiseLabel,
l.NoiseLabel,
aY('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3}, {
aY('UICorner', {CornerRadius = UDim.new(0, 8)}),
aY('UIStroke', {Transparency = 0.5, Thickness = 1, ThemeTag = {Color = 'AcrylicBorder'}})
})
})

local hi = 'none'
local hj = Enum.ScaleType.Crop
local dA = nil
local AG = false
local jk = nil
local tV = 1
local oR = 0
local AH = nil

local function aMX()
if jk then
jk:Disconnect()
jk = nil
end
tV = 1
oR = 0
end

local function AI()
if hi ~= 'video' or not l.BackgroundClip or not l.BackgroundClip.Parent then
return
end
local aiM = l.BackgroundClip.AbsoluteSize
local aiN, aiO = math.max(1, aiM.X), math.max(1, aiM.Y)
if hj == Enum.ScaleType.Stretch or hj == Enum.ScaleType.Tile then
l.CustomVideo.Size = UDim2.fromScale(1, 1)
return
end
local oS = l.CustomVideo.Resolution
local Ng = (oS and oS.X > 0) and oS.X or 16
local Nh = (oS and oS.Y > 0) and oS.Y or 9
local aiP = (hj == Enum.ScaleType.Fit) and math.min(aiN / Ng, aiO / Nh) or math.max(aiN / Ng, aiO / Nh)
l.CustomVideo.Size = UDim2.fromOffset(math.ceil(Ng * aiP + 1), math.ceil(Nh * aiP + 1))
end

local function aiQ()
if hi ~= 'atlas' or typeof(dA) ~= 'table' or not l.BackgroundClip.Parent then
return
end
local Ni, Nj = dA.cellW or 1, dA.cellH or 1
local aiR = l.BackgroundClip.AbsoluteSize
local aiS, aiT = math.max(1, aiR.X), math.max(1, aiR.Y)
if hj == Enum.ScaleType.Stretch or hj == Enum.ScaleType.Tile then
l.CustomBackground.Size = UDim2.fromScale(1, 1)
else
local aiU = (hj == Enum.ScaleType.Fit) and math.min(aiS / Ni, aiT / Nj) or math.max(aiS / Ni, aiT / Nj)
l.CustomBackground.Size = UDim2.fromOffset(math.ceil(Ni * aiU + 1), math.ceil(Nj * aiU + 1))
end
l.CustomBackground.ScaleType = Enum.ScaleType.Stretch
end

AF.AddSignal(l.BackgroundClip:GetPropertyChangedSignal('AbsoluteSize'), function()
AI()
aiQ()
end)
AF.AddSignal(l.CustomVideo:GetPropertyChangedSignal('Resolution'), AI)
pcall(function()
if l.CustomVideo.Loaded then
AF.AddSignal(l.CustomVideo.Loaded, function()
AI()
syncPlaybackState()
end)
end
end)

local function Nk()
if hi == 'video' then
l.CustomVideo.Playing = not AG
elseif hi == 'atlas' and typeof(dA) == 'table' then
if AG then
if jk then
jk:Disconnect()
jk = nil
end
elseif not jk then
local aiV = math.max(1, dA.cols or 1)
local aiW = dA.cellW or 1
local aiX = dA.cellH or 1
local aMY = math.max(1, dA.count or 1)
local aMZ = dA.delays or {}
l.CustomBackground.ImageRectSize = Vector2.new(aiW, aiX)
jk = aMW.Heartbeat:Connect(function(aNa)
if AG or hi ~= 'atlas' or not l.CustomBackground.Parent then
return
end
oR = oR + math.min(aNa, 0.05)
local aiY = tonumber(aMZ[tV]) or 0.08
if oR >= aiY then
oR = oR - aiY
tV = (tV % aMY) + 1
local aiZ = tV - 1
local aNb = aiZ % aiV
local aNc = math.floor(aiZ / aiV)
l.CustomBackground.ImageRectOffset = Vector2.new(aNb * aiW, aNc * aiX)
end
end)
end
end
end

function l.SetPaused(aNd)
AG = aNd == true
Nk()
end

function l.SetBackground(oT, aja, ajb)
if aja then
hj = aja
end
local Nl = typeof(ajb) == 'number' and math.clamp(ajb, 0, 1) or l.CustomBackground.ImageTransparency
local lq = typeof(oT) == 'table' and oT or {kind = (typeof(oT) == 'string' and oT ~= '') and 'image' or 'none', uri = typeof(oT) == 'string' and oT or ''}
local oU = lq.uri or ''
local Nm = (oU ~= '' and lq.kind) or 'none'

if AH then
AH:Disconnect()
AH = nil
end
aMX()

if Nm == 'video' then
hi = 'video'
dA = lq
l.CustomBackground.Visible = false
l.CustomBackground.Image = ''
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.VideoCanvas.GroupTransparency = Nl
l.VideoCanvas.Visible = true
if l.CustomVideo.Video ~= oU then
l.CustomVideo.Video = oU
end
AI()
AH = l.CustomVideo:GetPropertyChangedSignal('TimeLength'):Connect(function()
local ajc = l.CustomVideo.TimeLength
if typeof(ajc) == 'number' and ajc > 30.5 then
l.SetBackground('', Enum.ScaleType.Crop, 0)
if typeof(l.OnVideoTooLong) == 'function' then
task.defer(l.OnVideoTooLong)
end
end
end)
Nk()
elseif Nm == 'atlas' then
hi = 'atlas'
dA = lq
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Image = oU
l.CustomBackground.ImageTransparency = Nl
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.new(lq.cellW or 1, lq.cellH or 1)
l.CustomBackground.Visible = true
aiQ()
Nk()
elseif Nm == 'image' and oU ~= '' then
hi = 'image'
dA = lq
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.ScaleType = hj
if hj == Enum.ScaleType.Tile then
l.CustomBackground.TileSize = UDim2.fromOffset(128, 128)
end
l.CustomBackground.ImageTransparency = Nl
l.CustomBackground.Image = oU
l.CustomBackground.Visible = true
else
hi = 'none'
dA = nil
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.Image = ''
l.CustomBackground.Visible = false
end
end

function l.SetOverlayAlpha(ajd)
if typeof(ajd) == 'number' then
local Nn = math.clamp(ajd, 0.05, 1)
l.Frame.Background.BackgroundTransparency = Nn
l.GradientFrame.BackgroundTransparency = math.clamp(Nn + 0.12, 0.25, 1)
local aje = Nn < 0.90
if l.NoiseLabel then
l.NoiseLabel.Visible = aje
end
if l.FineNoiseLabel then
l.FineNoiseLabel.Visible = aje
end
else
l.Frame.Background.BackgroundTransparency = 0.45
l.GradientFrame.BackgroundTransparency = 0.4
if l.NoiseLabel then
l.NoiseLabel.Visible = true
end
if l.FineNoiseLabel then
l.FineNoiseLabel.Visible = true
end
end
end
local tW
if Nf(aiL).UseAcrylic then
tW = aMV()
tW.Frame.Parent = l.Frame
l.Model = tW.Model
l.AddParent = tW.AddParent
l.SetVisibility = tW.SetVisibility
end
return l
end
end)()
end,




[26] = function()
local bjQ, aNe, aNf = g(26)
return (function(...)
local aNg = aNe.Parent.Parent.Parent
local ajf = aNf(aNg.Modules.Creator)

local function aNh()
local aNi = ajf.New('Part', {
Name = 'Body',
Color = Color3.new(0, 0, 0),
Material = Enum.Material.Glass,
Size = Vector3.new(1, 1, 0),
Anchored = true,
CanCollide = false,
Locked = true,
CastShadow = false,
Transparency = 0.98
}, {
ajf.New('SpecialMesh', {MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -1E-6)})
})
return aNi
end
return aNh
end)()
end,




[27] = function()
g(27)
return (function(...)
local function aNj(aNk, ajg, aNl, ajh, aNm)
return (aNk - ajg) * (aNm - ajh) / (aNl - ajg) + ajh
end

local function aNn(aji, aNo)
local ajj = game:GetService'Workspace'.CurrentCamera:ScreenPointToRay(aji.X, aji.Y)
return ajj.Origin + ajj.Direction * aNo
end

local function aNp()
local aNq = game:GetService'Workspace'.CurrentCamera.ViewportSize.Y
return aNj(aNq, 0, 2560, 8, 56)
end
return {aNn, aNp}
end)()
end,




[28] = function()
local bjR, aNr, hk = g(28)
return (function(...)
local hl = aNr.Parent.Parent
local aNs, aNt, am, AJ, aNu = game:GetService'LocalizationService', game:GetService'Players', game:GetService'HttpService', game:GetService'TweenService', game:GetService'RunService'
local ajk, AK, bjS, No, tX = hk(hl.Themes), hk(hl.Packages.Flipper), hk(hl.Packages.Ripple), hk(hl.Packages.Signal), hk(hl.Modules.Media)
local b = {
Registry = setmetatable({}, {__mode = 'k'}),
Signals = {},
TransparencyMotors = {},
MotorOwners = setmetatable({}, {__mode = 'k'}),
MotorProperties = setmetatable({}, {__mode = 'k'}),
ThemeSeq = 0,
SettingsPath = 'Rez/ui_settings.json',
TranslateCachePath = 'Rez/translate_cache.json',
Config = {},
SettingsSaveScheduled = false,
CacheSaveScheduled = false,
DefaultLogoBase64 = 'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAUJklEQVR42u1be3TU1Z3/3tfv95uZTB6ThLwmEwIYQhIIMgGhFqMB0VSOaJfUreupVs/RLmfZXe3uqugacNvj4xzrYdueCrZltUprorb1gVhBiEIDaDAGkhAMwYFMQjJhQh7z+D3uvftHZqYDPngIFrp7z7knk9/8fje/+7nfx+f7CMD/j0tq4GnTpqkAgM7Xgp9ZqLq6mvr9fntNTY2Vl5dndHR04IyMDBn/vqurS06fPh3Ffy5evFgAALS3t0sAwLHbRHl5OdqyZQvOy8uT27d/SidNCgsAgLKyMlFeXi63bNmCdb2LDAzMkm+99d/m6tWraUdHBxkeHlYyMjIiGRkZcnh4WDQ2NvJTXpEAgAAAeUEgnj9/vsvtdrsAIBMA1LN4VAWAFABwfA6wKPbin7eeDQDSAYDFnteSn5dS4oaGBnKhRIqe8pLSNE2+aNGiBUuWLFnV2dkZ6erqshhTwOFwMIyx5JxbpmmAlAAIEWCMACIEgwQNpMRSgsQYOCHEZEwRmBBKCRYIESKlIJgQk1EiCWNSoRQAMAMMlDGmj42MwPh46Bhjys5Dh3oG/X5fM0JoIP6CK1euVI8dO2Z9jlScPxVYt24d27hxo3rnnXc2fPe7363dsWMHtLd3QG+vH0KhEEgpgBAKlFLAmAAhBBBCgBBKWhQBYxQIpUAIAYwxYIQBYQQYY2CMASEEGGNACQGMCWCCgRAClDCQUoBpGWDo0VBUj+72+/3bXn/99ff379//gdfrNadMmaJ2dXXJtra2UPzgzhsARUVFWklJCXnnnXcKNm3a9FRtbe3ScDisH+g8SPft3weHDx+G48ePgxQSpMRACAaEJjaGEEpsmJCTwYlfiwOAMT7pvviklIKqqpIpFNvtNux0poCiMOjv7x/x+XwvrVu3bt2BAwf2btu2jV599dUcISTPqwTU1dWRo0ePKoWFhaSxsRG98cYbz19zTc1NJ06MmpFIhIXDERgKDMHA4AAMHBuAwcFBCIVCIIRIbCh5g3FgaJI0UEoTwFBKE98xxoBSCowxYIwCpVQyxgRTqLTZbNRm0+Dw4Z5wd3dP/apVD/wUAPS6ujpbY2NjNMkAn5V6fMa4dHR0yN7eXqu9vd0EAHTPPfe8OXXqtPLy8vIZhmHwsdExYIwhu90O6enpkJ6eDqmpqeB0OsFutwNjLKEO8U3GJSAORrKkAEBCKuJgTEwGhBCEEMIYEywESNOyeE5Ojjpjxowl8+dfsfTQoaMfbNu2JeL1LkwLhVJoYWEaDQaD+tkcOPmCm9CaNWsAAOjll1+uPvnkE9s0Tc12u92VdrsdnRge4WNjYygajSLOeWIDiqIkTh8AQAgBpmlCJBKBsbExGB0dhfHxcTAMA4QQgBACTdNA07QEcHFVSAZsQjUIYoxgKaWklPJZs2blz51btby//1jfjh3vfjx37nRobTUiAIGvJgFJoiQdDgcOh8P63XffHXr00UdfHh8fb1VVdXZmpmsSRhgZhsENw5SmaSLTNFE0GgVd18GyrMQ0TAMM3QDDMMA0TYhGozA2NgbBYBAGBwdheHgYLMuClJQUcDqdgDEGKeVJYFAatxEYmMIQIRjrus49Ho+jtHRG7cBAoPXdd7e2rFz593TPnj38FNeLv8xIfh4AiZsDgQDv7+8XTU1NcNttt2kbN27c99prf2xITU+LaKpa4nA4UyklWNd1pOu6mADEAF03pGGcDIQQApJ8O3AugHMBodA4DA0NwcDAABodHQVN08DpdCaffMLbxD1FTKVwJKILj6eQTJ8+fVl395H2jz76MDpr1qywz+ezYgCcljCdKcFAgUCAXH31dFZZ+U2+4de//vOOHbu2RvXIUcmlCIdDWQBSI5RiKSSSkiPOBZJSxqZAQnDEhYWEmLg+YSIQopQgSgkSQsDQ0JD89NNPOecCioo8SFEUAECAScxj0LhhTbhTZJqmKCsro0VFhVf+4hfPvpmbmx1OTU1FgUAgWaLlGRuFMxlSSoQxllJOrOvxeKYsWLBgdnZ29lWmaV2XkpKKdF136Xo0c+KkTcm5ZZimaQghJUIgpAQshMRCCAsAgBDi0jQbUELBMAyYXDxZXnXVVYJRRoTkCU+hKEpixj0HY8xyuVz0xRdf/NkPfnD3vQsWLHA1NzcHkzzC+QUgGYiYtU/+A3nZ2W5HampKGsbILqU0hZAhh0OEhFBMRVG4oih8fHxcsSxsVxQwLYsQAN2TlTXpMkrpbKczZa6m2eYUFxdDTU0NZ4wRKWWcIySMbfwzQkg6nU7p9/vRY4/9uDIYDB4EANi8ebN+1jzgHHiEBABcX18PAIBXr17Na2trlUhkM29qAusc13TU1NQscDic/1FWNmPxokWLJSEExU47IQGqqiZ+x5jw3Nxs8sorr7y1fPnyWxoaGvTvfOc7xoUG4EzXR0mi+GXUVZ6iXprX6/3XG2648cdLllwLlmUhTdOQpmkJKYhPhBA4HA557FifsWLFipt6eno+8ng8x5uamr70EPAFBkDGpkiyyCLp+qkTEEIgpURer5fNnz/f3tLS8vjWrX+6z+/vw3a7Xca5QfzeuFdBCEE0GuUej0etra2tPXz48PCtt9562gO+0ACcM2gtLS2maZpjUkqyc+fOtXv3frDVbtcwpZQnbzw+Y4AgxhiUl5fPAwBrxYoV5umknMBFPPr7+0XMBTsGBgZGvN6qurS0NBRTk88EVAghpKoK0nU9a9OmTa+eOHEicDoAMFzkY82aNSI7Ozulubn5oM/n68IYI8uyhBAiQaeT4g1kGIbMzc1Vr7zyystjQiEvaQAAACmKIgCgw7L4q5xzkFKKZBvwFxAAOOdcVVXkdDrdACAfeeQReskDsHz58mEAMAHEoJQSCCGn4yeQmpoaPqMs6yUAgNi/fz8GAMQYQ6eG28nGUAiZ8AgJmvo3AABUVFQIAJCEkMsYYydtXggBnHOI24T4tcHBwSwAgPLy8kvfBtx9990cAFyE0NrYZnH81P8iBbGbEZDx8XEIBoN9AKDecsst/Ms8wUUPQF1dHcYYiyVLlpRmZ2dNHh8flwghHBf9eEYJYwRSSqEoKhocHBxubm5+s76+3ozFK/KSBeD+++/HUkqttrZ2VWZmJui6LoQQJ5GgJDcoGWNycHBwVzAY9K9evRpOlw+40ADgL0q7VVcDPV226t5777VVVVWZd9xxZ31l5ewbdF3nCCGSrO/JRpAxKk3TRPv27dsGALB9+3Z8NoWR8z68Xi+JRCKoo6NDxMBAsRgdHziQowIM8FMoMKqvr0fl5eXo/fffp08//XSkru7v/vnmm2++T1FUyzRNwhj+DA2WUoJlWTIlJYV0dnaG169f/66UEiGE+LnkBM9HBIjiVHZoaIgjhGDWrFl2t9utFacWsyNDR/Tx8XHrvffek8lMDgCgqamJNjY2Wnv27LE9+OCD/7hw4VVr09LSsa7rmDGG4rWDeIIkKcMs7HY7fvvtzRuee+65jaOjo2TXrl3mXyMcxgCAvF6v2tLSYgGAFasXYgAYPUUnHTEptAAgAmDPueKK2XO/+c0rZ7kLCm7PLyiYxhgVCGGkaRpSVRVODYVjNQY5adIk2Ldv38j3vndb5eLFi/u7urrk6ULhC6IC1dXVePv27by8vNz6px+s+DfVpt08FDiOGFOiluARVVEsSqiNEMKAIAsAMUKwqqqaJaUoychITy8ocIOmaWCappBSYk3TksiOOCkC5JyDw+GwgsFh9vvf//7+np6eI4sXLybr168/t8rQV60sJQFBclw5VUtqr3390KGerKGh42C32xNpLUoZoFiViDEGqqYBJQQAIVAYsxRFwbEJlBJgCgNN00BV1djzE2rgcDh4SkoKeeGFjU//8If/8sN169bRe+65xzrTeuFXkQDsdrvVWEJTxk4D9fb2RgEAh8PhtIamhn3FUwpvuXrRotc2v/02C4dDWNPsyORWTIcnNm9aJhKSS0VRsMI0BICoEHFygwBigU4yuxXcEoqmAkFAfv3ss3948OFVj995550pfX19obMpln4VI4hSU1MpAIBlWQl3Mzo6agEAdjqduLKyMu2FjRvbampqIsuWLftWW1ubiEZ1iidKR5hSigkhmFKMMCaYEIIYVU6qDE1ICAFCaDwIkpQxkenKJMHjx1FDw0s/emR1/b9fX329vf1gu3j55ZfDZ2uwznkQQiQhRDocDh6Xghh7k11dXVG/3z96ffX17rvuuuu3ra2t2++79z4qhOB6NHpSQCNlvFjCgXOesOwIIeCcg2VxKaXkhBDudDqRqiikpaXlwE+fXnvroz/60X/V1dUhf9AfopTqpxrjr9MLoM/Lwc+bNi/VVmBLbWpqUtva2l7RNHvlU0/9RGiaijVNS1SI45ZdU+1gs9kSKW9VVcHhsIHNbgOMMfT19R1rbt7duHbtUz8GgIHbb79de+6556JfcLjydOqAzrf7O6U8TbxeL3a5XMrWrVtD11xzzYLf/ObFd0KhkPbMM89gzjmKFzjiLk5VbAlDRwgBXdelaRkHAeTu1tbWnk2bNrf09R1pr6urO5aRkWGtX7+exxKtX8T5vxQIcgEIkDw1r9fT02M88sgjyoYNG3yMKezb376pJicnx/roo1bCOQfGFKCEAqEs1nkykeczTUP29/eL3t7eTatX/+eTe/e27Jo3r+rwAw88EHjiiSfMlpYWfgap9q8tKfql4tbU1MTXrl2rPvzwQ61ut7ts0aKaGQ6Hwzp0qAdjjEFRtIk2mqRuErvdjgoLC2HuvKrLZ86cVfX225uf6enpGa+qqkreeHLt7/PqgPKiyQpv3rxZrlixAtfX17+1cOHCRTNnzixIS0vnR4/2YsFFwvAlU12MMTItwywsLPTk5uYXLFmy+A/r1q1jb7zxBgIAmDZtGgsGg7KsrIzZ7XY6MjJifdX+gAua8588eTLv7Owcp5Q2FxUV3VVY6MGapqKjR3qREOIkkhOfUgIRQlpTpxbPmTQpx3jooVVNN954Ywrv4tAd7Darq6txOBxGBQUF3OfziYsZAOjo6JANDQ3koYceOuZwODMuu6zkSkIwtztS8InhExNNEDGOT/BfGq4AACmqyouLJy+y2Rx9v/vdxq6Z3pmar98X9fl8PBAInPXm/2qFkcbGRrl06VL7Cy/85r3p00tK3O7CCoyQ5XJl4FAoBBjHIjyCJlrrEALGGJIgkcvlgqIiz7JjxwY6Pvrz3s7SyvnqwIBPP9d3+atVhpxOJ5s6dar9V7/65Z/mzbviWzm5OTkShFBVFYXD44AQJHWVEaAKBVVREOdcut1uWVFRUbW3veWtkhLPYGpqKu3t7bUuKQBKSkpkMBjJSEtzjx08uM9XUVF+o02z4VAojGLVn0SgpCgKsImuMaCUIsMwZH5+fnpubt61jz/+2P/09fWNXXIS4HA46PHj0igsdKNdu7YctdnsuHhK8VWGYXDTNDGaEPtED0ByDZBSikzTtEpLS7PmzZtf/uqrr/xx6dKlaU6nE/r7+61LAoBAIIBCoQFDVTlMmVKevnnz6+8WFRXlFBQUeA3DsDjn2LIssNls8S6Qk1ro2ERuzKqoKC+dPLmodO3atXsrKyvV7u7u4UsCgDhDc7lcJBSy2Pe//w/hn//8Zy2lpTOW5OTk5ITDYRGN6igcCoEz1QnJcUNSbxCmlJqzZ8+uSElx8l/+8tnfrl27VgkEAri/v19+3UzwnJhjMBjkJ04Mhq677jphWdbY/v0dfre7YKnNZqd61IBoREeBoUCijxAATkqHAQBRFMWqqKiostkcvocfXtUxZ84c+yeffGIBgPB6vay/vx++jljgK42mpiY5efJkZdeuP3e7XK4jubl5NwOAiESiKBINo76+PkhPT4fs7OwECHGVME0T2e12kp+fe1MwcHz3a6+/9smy6mW2Ll+XiPUYiEuiQcLn81krV64kGzZsaHG5Mm3pGRkLJQgkBOecc+z3+8HhcIDb7U7uCpnoF7Qs4SkslFXey2ta9378yVH/0fBUz1SHwCI6Pj5uXTIdInv27OFSSlxXt/ydzMzMTrtduyElxalyzi3OOTp06BDSdR08Hk+iJ5kQAgpjyLIsOWVKsXN6ScnC3770uw88+Z5P7Wl26+jRo+ZFrwLJxnHNmjWyuro6fefOHYeDwdHdaWmpZSkpKfmxnmTe3d2N/X4/FBcXQ0Z6BkghgVACjDEUjYR56YzS1Pz8vLlPPP3k+traWj0SiUAgEEDTpk1jxcXFOKYWF3WPEHI4HMLlmiHb2na2t7R8+FJubt4YgJirqqqNUgx9/j7rYFc35OXlIY/HA1ICCMEBE4Qj0Sifd8UVmdOnTy9ZtWrVh3Mr5mopaopNxard6XKGfD6fvFgBSMT3gUBADAz0GPX19RgA5KZNb26zLOtNVVUmEYJLMzJcJBQaRx98uIefOHFCeoo8kJWVCQASxarH1uzZs8s0u5b9zLPPvHrNgmuEv9sf+rDjw+jFrAKourqaJEd1Me8Ad9xxB25oaDjW2dnZkJqa9rphmLqUMpNSltXd3Y0//rgVcc5RUVGRyMrK4rGqsTHn8jnlNlUd/un6n+2as7DUeejQkUhRUZE6MjIiAUBedCrweSGtz+cTTU1NIlY8xc8//3x/V9eBze3t7c9lZWW2MoaHg8Fh565dzWnNzc1kZGQEZ2dnY5vNRu12O/Z6q64dPTE6unPb+11F3/iGLkZHRTAYtL6OVtkLMurr6/Hu3bvZkSNHZEdHhwEAkJGRkTZz5swpAwMDhQihacXFxTNnzJiROW/ePOwucFce+dTHH3vy8Zq2trbDsZS8hEt8YAAg1dXV9Prrrz/dP3jm5efnl8h6ib/uZumvPbaoq6vDAABlZWUy1iEChBCR3FDxf3Hgv7HDPn/jfwFDNjxI9MPUNgAAAABJRU5ErkJggg==',
Locale = {
Mode = 'Auto',
AutoTranslate = true,
Custom = {},
AutoCache = {},
Pending = {},
Cooldown = {},
Queue = {},
ActiveRequests = 0,
FlushScheduled = false,
RefreshScheduled = false,
Bindings = setmetatable({}, {__mode = 'k'}),
Changed = No.new()
},
FontSize = 14,
FontDelta = 0,
FontBindings = setmetatable({}, {__mode = 'k'}),
FontObjects = setmetatable({}, {__mode = 'k'}),
FontFamily = 'Default',
FontPresets = {
Default = {Label = 'Default (Gotham)', Enum = Enum.Font.Gotham},
Minecraft = {Label = 'Minecraft (Pixel)', Enum = Enum.Font.Arcade},
Cute = {Label = 'Cute (Fredoka)', Enum = Enum.Font.FredokaOne},
Cartoon = {Label = 'Cartoon', Enum = Enum.Font.Cartoon},
Builder = {Label = 'Builder Sans', Enum = Enum.Font.BuilderSans},
Code = {Label = 'Code (Mono)', Enum = Enum.Font.Code},
Fantasy = {Label = 'Fantasy', Enum = Enum.Font.Fantasy},
SciFi = {Label = 'Sci-Fi', Enum = Enum.Font.SciFi},
Marker = {Label = 'Marker', Enum = Enum.Font.PermanentMarker},
Serif = {Label = 'Serif (Merriweather)', Enum = Enum.Font.Merriweather}
},
FontPresetOrder = {'Default', 'Minecraft', 'Cute', 'Cartoon', 'Builder', 'Code', 'Fantasy', 'SciFi', 'Marker', 'Serif'},
FontChanged = No.new(),
DiscordCache = {},
Translations = {
en = {
CloseTitle = 'Close',
CloseConfirm = 'Are you sure you want to unload the interface?',
Yes = 'Yes',
No = 'No',
WorkspaceMeta = 'WORKSPACE',
FindSetting = 'Find a setting',
NoResults = 'No results',
DefaultTab = 'Tab',
SearchPlaceholder = 'Search...',
InterfaceTitle = 'Interface',
CallbackError = 'Callback error',
MinimizeNotice = 'Press %s to toggle the interface.',
PlayerFallbackName = 'Player',
UnavailableText = 'Unavailable',
ProfileDetails = 'Profile Details',
CommunityProfile = 'Community Profile',
CopyDiscordLink = 'Copy Discord Link',
Close = 'Close',
ClipboardUnsupported = 'Clipboard is not supported by this executor.',
CopiedPrefix = 'Copied',
StatDisplayName = 'Display Name',
StatUsername = 'Username',
StatUserId = 'User ID',
StatAccountAge = 'Account Age',
StatDaysSuffix = 'days',
StatFps = 'FPS',
StatPing = 'Ping',
StatExecutor = 'Executor',
DiscordOnlineWord = 'Online',
DiscordMembersWord = 'Members',
DiscordPlayingWord = 'Playing',
JoinDiscordBtn = 'Join & Copy Discord',
DiscordOpeningNotice = 'Opening Discord & copied invite link',
Send = 'Send',
Sending = 'Sending...',
Cancel = 'Cancel',
ScriptNamePlaceholder = 'Script name',
FillBothFields = 'Please fill in both the script name and content.',
SentSuccess = '%s sent successfully.',
SentFailed = 'Failed to send %s.',
ColorpickerTitle = 'Colorpicker',
Done = 'Done',
HomeTab = 'Home',
InfoTab = 'Info',
DiscordTab = 'Discord',
SocialLoading = 'Loading info...',
SocialOpenCopy = 'Open / Copy',
SocialCopyId = 'Copy ID',
SocialZaloDesc = 'Official Rez Hub Zalo community group',
SettingsTab = 'Settings',
SettingsInterfaceSection = 'Interface & Language',
SettingsLanguageTitle = 'Language',
SettingsLanguageDesc = 'Auto-detects country via IP (VN = Vietnamese, others = English)',
SettingsAutoLangOption = 'Auto (Country)',
SettingsAutoTranslateTitle = 'Auto-Translate to English',
SettingsAutoTranslateDesc = 'Automatically translates your Vietnamese UI labels into English',
SettingsThemeTitle = 'Theme',
SettingsThemeDesc = 'Change the interface color theme',
SettingsBackgroundSection = 'Custom Background',
SettingsBgInputTitle = 'Background Media',
SettingsBgInputDesc = 'Asset ID, PNG/JPG/WebP/GIF/MP4 (<=30s) URL, or workspace file path',
SettingsBgInputPlaceholder = '123456789, https://...png/.gif/.mp4',
SettingsBgApplyTitle = 'Apply Background',
SettingsBgApplyDesc = 'Load and fit image, GIF or WEBM (<=30s) sharply to window size',
SettingsBgResetTitle = 'Reset Background',
SettingsBgResetDesc = 'Restore default theme background',
SettingsBgScaleTitle = 'Image Scale Mode',
SettingsBgScaleDesc = 'Crop keeps media sharp with no tearing or stretching',
SettingsScaleCrop = 'Crop (Sharp & Fit)',
SettingsScaleFit = 'Fit (Inside Frame)',
SettingsScaleTile = 'Tile (Repeat)',
SettingsScaleStretch = 'Stretch (Fill)',
SettingsBgTransTitle = 'Background Transparency',
SettingsBgTransDesc = 'Adjust visibility of custom background media',
SettingsBgOverlayTitle = 'Panel Overlay Opacity',
SettingsBgOverlayDesc = 'Balance wallpaper clarity and text readability',
SettingsWinTransTitle = 'Menu Transparency',
SettingsWinTransDesc = 'Make the entire menu window see-through',
SettingsFontSizeTitle = 'Menu Font Size',
SettingsFontSizeDesc = 'Adjust menu text size (14 - 20)',
SettingsFontFamilyTitle = 'Menu Font',
SettingsFontFamilyDesc = 'Choose interface font style (Minecraft, Cute, etc.)',
SettingsBgSavedTitle = 'Saved Backgrounds',
SettingsBgSavedDesc = 'Select a previously downloaded background image/GIF/video',
SettingsBgNoSaved = 'No saved backgrounds',
SettingsBgDeleteTitle = 'Delete Selected Background',
SettingsBgDeleteDesc = 'Delete the selected cached background file from workspace',
SettingsBgDeleted = 'Deleted background file.',
SettingsBgDeleteEmpty = 'Select a saved background file first.',
SettingsBgApplied = 'Custom background applied.',
SettingsBgCleared = 'Custom background cleared.',
SettingsBgInvalid = 'Invalid media (supports PNG/JPG/WebP/GIF/MP4 <=30s) or failed to load URL.',
SettingsBgVideoTooLong = 'Video exceeds 30-second limit! Please choose a clip <= 30s.',
SettingsBgMp4Unsupported = 'Roblox VideoFrame only supports .webm (<=30s) or animated .gif — .mp4 is not supported! Please convert .mp4 to .webm or .gif.',
SettingsBgDownloading = 'Loading custom background...',
SocialRobloxDesc = 'Official Roblox account • Click to copy username',
WelcomeBack = 'WELCOME BACK',
TierFree = 'Free',
TierPremium = 'Premium',
HideNameBtn = 'Name',
HideAvatarBtn = 'Avatar',
HiddenUser = 'Hidden User',
ServerRejoin = 'Rejoin',
ServerLobby = 'Lobby',
ServerHop = 'Hop',
ServerLowest = 'Lowest',
ServerJobId = 'Job ID',
ServerPlayersWord = 'players',
ServerByCreator = 'by',
KeyWindowTitle = 'Rez Hub • Key System',
KeyWindowSubTitle = 'Verify your access key to continue',
KeyInputLabel = 'Access Key',
KeyInputPlaceholder = 'Enter or paste your key...',
KeyVerifyBtn = 'Verify Key',
KeyVerifyingBtn = 'Verifying...',
KeyGetLinkBtn = 'Copy Key Link',
KeyDiscordBtn = 'Discord',
KeyCopiedBtn = 'Copied!',
KeyPasteBtn = 'Paste',
KeyStatusIdle = 'Ready • Enter your key or copy the link below.',
KeyStatusEmpty = 'Please enter a key before verifying.',
KeyStatusChecking = 'Checking key, please wait...',
KeyStatusValid = 'Key verified! Opening Rez Hub...',
KeyStatusInvalid = 'Invalid key — Copy the link below to get a new key.',
KeyStatusCopied = 'Copied link to clipboard. Paste it into your browser.',
KeyStatusClipboardErr = 'Clipboard unavailable — open link manually: %s',
KeyStatusSavedLoaded = 'Loaded saved key • Press Verify to continue.',
KeyGuideTitle = 'How to get a key',
KeyGuideStep1 = 'Click "Copy Key Link" and open it in your browser.',
KeyGuideStep2 = 'Complete verification to receive your key code.',
KeyGuideStep3 = 'Paste the key above and click "Verify Key".'
},
vi = {
CloseTitle = 'Đóng giao diện',
CloseConfirm = 'Bạn có chắc muốn tắt giao diện này không?',
Yes = 'Có',
No = 'Không',
WorkspaceMeta = 'KHÔNG GIAN',
FindSetting = 'Tìm cài đặt',
NoResults = 'Không có kết quả',
DefaultTab = 'Tab',
SearchPlaceholder = 'Tìm kiếm...',
InterfaceTitle = 'Giao diện',
CallbackError = 'Lỗi callback',
MinimizeNotice = 'Nhấn %s để ẩn/hiện giao diện.',
PlayerFallbackName = 'Người chơi',
UnavailableText = 'Không khả dụng',
ProfileDetails = 'Thông tin tài khoản',
CommunityProfile = 'Hồ sơ cộng đồng',
CopyDiscordLink = 'Sao chép link Discord',
Close = 'Đóng',
ClipboardUnsupported = 'Executor không hỗ trợ sao chép.',
CopiedPrefix = 'Đã sao chép',
StatDisplayName = 'Tên hiển thị',
StatUsername = 'Tên tài khoản',
StatUserId = 'User ID',
StatAccountAge = 'Tuổi tài khoản',
StatDaysSuffix = 'ngày',
StatFps = 'FPS',
StatPing = 'Ping',
StatExecutor = 'Executor',
DiscordOnlineWord = 'Online',
DiscordMembersWord = 'Thành viên',
DiscordPlayingWord = 'Đang chơi',
JoinDiscordBtn = 'Vào Discord & Copy',
DiscordOpeningNotice = 'Đang mở Discord & đã sao chép link',
Send = 'Gửi',
Sending = 'Đang gửi...',
Cancel = 'Hủy',
ScriptNamePlaceholder = 'Tên script',
FillBothFields = 'Vui lòng nhập đầy đủ tên script và nội dung.',
SentSuccess = 'Đã gửi %s thành công.',
SentFailed = 'Gửi %s thất bại.',
ColorpickerTitle = 'Bảng chọn màu',
Done = 'Xong',
HomeTab = 'Trang Chủ',
InfoTab = 'Thông Tin',
DiscordTab = 'Discord',
SocialLoading = 'Đang tải thông tin...',
SocialOpenCopy = 'Mở / Copy',
SocialCopyId = 'Copy ID',
SocialZaloDesc = 'Nhóm Zalo cộng đồng chính thức của Rez Hub',
SettingsTab = 'Cài Đặt',
SettingsInterfaceSection = 'Giao diện & Ngôn ngữ',
SettingsLanguageTitle = 'Ngôn ngữ',
SettingsLanguageDesc = 'Tự động nhận diện quốc gia qua IP',
SettingsAutoLangOption = 'Tự động (Quốc gia)',
SettingsAutoTranslateTitle = 'Tự dịch sang English',
SettingsAutoTranslateDesc = 'Giữ nguyên Tiếng Việt gốc, tự động dịch sang English khi bật tiếng Anh',
SettingsThemeTitle = 'Chủ đề',
SettingsThemeDesc = 'Đổi bảng màu giao diện',
SettingsBackgroundSection = 'Hình nền tùy chỉnh',
SettingsBgInputTitle = 'Hình nền / GIF / Video',
SettingsBgInputDesc = 'Nhập Asset ID, link ảnh/GIF/MP4 (tối đa 30s) hoặc đường dẫn file',
SettingsBgInputPlaceholder = '123456789, https://...png/.gif/.mp4',
SettingsBgApplyTitle = 'Áp dụng hình nền',
SettingsBgApplyDesc = 'Tải và căn chỉnh ảnh, GIF hoặc WEBM (<=30s) nét theo khung',
SettingsBgResetTitle = 'Xóa hình nền',
SettingsBgResetDesc = 'Khôi phục nền mặc định của theme',
SettingsBgScaleTitle = 'Chế độ giãn nền',
SettingsBgScaleDesc = 'Crop giữ ảnh/video luôn nét, không bị xé hay méo hình',
SettingsScaleCrop = 'Crop (Khít & Nét)',
SettingsScaleFit = 'Fit (Vừa khung)',
SettingsScaleTile = 'Tile (Lặp gạch)',
SettingsScaleStretch = 'Stretch (Kéo giãn)',
SettingsBgTransTitle = 'Độ mờ hình nền',
SettingsBgTransDesc = 'Chỉnh độ trong suốt của hình nền tùy chỉnh',
SettingsBgOverlayTitle = 'Độ che phủ khung',
SettingsBgOverlayDesc = 'Cân bằng giữa độ rõ nền và chữ hiển thị',
SettingsWinTransTitle = 'Độ trong suốt Menu',
SettingsWinTransDesc = 'Chỉnh độ trong suốt xuyên thấu cho toàn bộ khung menu',
SettingsFontSizeTitle = 'Cỡ chữ Menu',
SettingsFontSizeDesc = 'Chỉnh kích thước chữ trong menu (giới hạn 14 - 20)',
SettingsFontFamilyTitle = 'Phông chữ Menu',
SettingsFontFamilyDesc = 'Đổi kiểu phông chữ giao diện (Minecraft, Cute,...)',
SettingsBgSavedTitle = 'Hình nền đã tải',
SettingsBgSavedDesc = 'Chọn lại ảnh/GIF/video nền đã lưu trong thư mục',
SettingsBgNoSaved = 'Chưa có file nền nào',
SettingsBgDeleteTitle = 'Xóa file nền đã chọn',
SettingsBgDeleteDesc = 'Xóa file hình nền đang chọn khỏi thư mục tải về',
SettingsBgDeleted = 'Đã xóa file hình nền.',
SettingsBgDeleteEmpty = 'Hãy chọn một file hình nền đã tải trước.',
SettingsBgApplied = 'Đã áp dụng hình nền tùy chỉnh.',
SettingsBgCleared = 'Đã xóa hình nền tùy chỉnh.',
SettingsBgInvalid = 'Nguồn không hợp lệ (hỗ trợ PNG/JPG/WebP/GIF/MP4 <=30s) hoặc không tải được URL.',
SettingsBgVideoTooLong = 'Video vượt quá giới hạn 30 giây! Vui lòng chọn video từ 30s trở xuống.',
SettingsBgMp4Unsupported = 'Roblox VideoFrame chỉ hỗ trợ video .webm (<=30s) hoặc ảnh động .gif — không hỗ trợ .mp4! Hãy đổi .mp4 sang .webm hoặc .gif rồi dán lại.',
SettingsBgDownloading = 'Đang tải hình nền...',
SocialRobloxDesc = 'Tài khoản Roblox chính thức • Bấm để sao chép',
WelcomeBack = 'CHÀO MỪNG TRỞ LẠI',
TierFree = 'Miễn phí',
TierPremium = 'Premium',
HideNameBtn = 'Tên',
HideAvatarBtn = 'Ảnh',
HiddenUser = 'Người dùng ẩn',
ServerRejoin = 'Vào lại',
ServerLobby = 'Về Sảnh',
ServerHop = 'Đổi SV',
ServerLowest = 'Ít người',
ServerJobId = 'Job ID',
ServerPlayersWord = 'người chơi',
ServerByCreator = 'bởi',
KeyWindowTitle = 'Rez Hub • Key System',
KeyWindowSubTitle = 'Xác thực key để mở menu',
KeyInputLabel = 'Mã Key',
KeyInputPlaceholder = 'Nhập hoặc dán key của bạn...',
KeyVerifyBtn = 'Xác nhận Key',
KeyVerifyingBtn = 'Đang kiểm tra...',
KeyGetLinkBtn = 'Copy Link Lấy Key',
KeyDiscordBtn = 'Discord',
KeyCopiedBtn = 'Đã sao chép!',
KeyPasteBtn = 'Dán',
KeyStatusIdle = 'Sẵn sàng • Nhập key hoặc bấm lấy link bên dưới.',
KeyStatusEmpty = 'Vui lòng nhập mã key trước khi xác nhận.',
KeyStatusChecking = 'Đang kiểm tra key, vui lòng chờ...',
KeyStatusValid = 'Xác thực thành công! Đang mở Rez Hub...',
KeyStatusInvalid = 'Key không hợp lệ — Bấm "Copy Link Lấy Key" để lấy key mới.',
KeyStatusCopied = 'Đã sao chép link. Dán vào trình duyệt để lấy key.',
KeyStatusClipboardErr = 'Executor không hỗ trợ copy — Link: %s',
KeyStatusSavedLoaded = 'Đã nạp key đã lưu • Đang sẵn sàng xác thực.',
KeyGuideTitle = 'Hướng dẫn lấy Key',
KeyGuideStep1 = 'Bấm "Copy Link Lấy Key" rồi dán vào trình duyệt.',
KeyGuideStep2 = 'Hoàn thành các bước xác minh để nhận mã key.',
KeyGuideStep3 = 'Dán mã key vào ô trên rồi bấm "Xác nhận Key".'
}
},
CommonLabels = {
['thông báo'] = {en = 'Notice'},
['báo lỗi'] = {en = 'Bug Report'},
['tab chính'] = {en = 'Main'},
['tự động'] = {en = 'Auto'},
['vật phẩm'] = {en = 'Items'},
['người chơi'] = {en = 'Player'},
['dịch chuyển'] = {en = 'Teleport'},
['âm nhạc'] = {en = 'Music'},
['máy chủ'] = {en = 'Server'},
['cài đặt'] = {en = 'Settings'},
['thông tin'] = {en = 'Info'},
['trang chủ'] = {en = 'Home'},
['khác'] = {en = 'Misc'},
['cửa hàng'] = {en = 'Shop'},
['cày cuốc'] = {en = 'Farm'},
['tự động cày'] = {en = 'Auto Farm'},
['chiến đấu'] = {en = 'Combat'},
['hiển thị'] = {en = 'Visuals'},
['chỉ số'] = {en = 'Stats'},
['thế giới'] = {en = 'World'},
['trạng thái'] = {en = 'Status'},
['ghi công'] = {en = 'Credits'}
},
DefaultProperties = {
ScreenGui = {ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling},
Frame = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
BorderSizePixel = 0
},
ScrollingFrame = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
ScrollBarImageColor3 = Color3.new(0, 0, 0)
},
TextLabel = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
Font = Enum.Font.SourceSans,
Text = '',
TextColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1,
TextSize = 14,
RichText = true
},
TextButton = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
AutoButtonColor = false,
Font = Enum.Font.SourceSans,
Text = '',
TextColor3 = Color3.new(0, 0, 0),
TextSize = 14,
RichText = true
},
TextBox = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
ClearTextOnFocus = false,
Font = Enum.Font.SourceSans,
Text = '',
TextColor3 = Color3.new(0, 0, 0),
TextSize = 14,
RichText = true
},
ImageLabel = {
BackgroundTransparency = 1,
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
BorderSizePixel = 0
},
ImageButton = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
AutoButtonColor = false
},
CanvasGroup = {
BackgroundColor3 = Color3.new(1, 1, 1),
BorderColor3 = Color3.new(0, 0, 0),
BorderSizePixel = 0
}
},
Theme = {Updating = false, Updated = No.new(), AnimationId = 0, ActiveTweens = {}}
}

local function aNv(aNw, Np)
if typeof(Np) == 'table' and Np.ThemeTag then
b.AddThemeObject(aNw, Np.ThemeTag)
end
end

function b.AddSignal(aNx, aNy)
b.Signals[#b.Signals + 1] = aNx:Connect(aNy)
end

function b.Disconnect()
for aNz = #b.Signals, 1, -1 do
local ajl = table.remove(b.Signals, aNz)
if ajl then
ajl:Disconnect()
end
end
end

function b.GetThemeProperty(Nq)
local Nr = ajk[hk(hl).Theme]
if Nr and Nr[Nq] ~= nil then
return Nr[Nq]
end
return ajk['Dark'][Nq]
end

local function ajm(ajn)
if typeof(ajn) ~= 'Instance' then
return false
end
local hm = ajn
while hm do
if hm:IsA('GuiObject') then
if not hm.Visible then
return false
end
elseif hm:IsA('ScreenGui') or hm:IsA('SurfaceGui') or hm:IsA('BillboardGui') then
return hm.Enabled
end
hm = hm.Parent
end
return true
end

local function aNA(tY, lr, aNB, aNC)
local tZ = tY.Color
if typeof(tZ) ~= 'ColorSequence' or typeof(lr) ~= 'ColorSequence' or #tZ.Keypoints < 2 or #lr.Keypoints < 2 then
tY.Color = lr
return
end
local aND, aNE = tZ.Keypoints[1].Value, tZ.Keypoints[#tZ.Keypoints].Value
local aNF, aNG = lr.Keypoints[1].Value, lr.Keypoints[#lr.Keypoints].Value
local ajo = 0
local ua
ua = aNu.RenderStepped:Connect(function(aNH)
if b.Theme.AnimationId ~= aNC or not tY.Parent then
if ua then
ua:Disconnect()
end
return
end
ajo += aNH
local ajp = math.clamp(ajo / aNB, 0, 1)
local ajq = AJ:GetValue(ajp, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
tY.Color = ColorSequence.new(aND:Lerp(aNF, ajq), aNE:Lerp(aNG, ajq))
if ajp >= 1 then
tY.Color = lr
if ua then
ua:Disconnect()
end
end
end)
end

function b.UpdateTheme(AL, Ns)
if typeof(AL) == 'Instance' and b.Registry[AL] then
for aNI, aNJ in next, b.Registry[AL].Properties do
local ajr = b.GetThemeProperty(aNJ)
if ajr ~= nil then
AL[aNI] = ajr
end
end
return
end
b.Theme.AnimationId = (b.Theme.AnimationId or 0) + 1
local aNK = b.Theme.AnimationId
for ajs = #b.Theme.ActiveTweens, 1, -1 do
local ajt = b.Theme.ActiveTweens[ajs]
b.Theme.ActiveTweens[ajs] = nil
pcall(ajt.Cancel, ajt)
end

local aju = b.GetThemeProperty'ElementTransparency'
for ajv = #b.TransparencyMotors, 1, -1 do
local oV = b.TransparencyMotors[ajv]
local AM = b.MotorOwners and b.MotorOwners[oV]
if AM ~= nil and not AM.Parent then
table.remove(b.TransparencyMotors, ajv)
pcall(oV.stop, oV)
elseif not Ns or (AM ~= nil and not ajm(AM)) then
oV:setGoal(AK.Instant.new(aju))
oV:step(0)
else
oV:setGoal(AK.Spring.new(aju, {frequency = 14, dampingRatio = 1}))
end
end

local ajw = 0.16
local aNL = Ns and TweenInfo.new(ajw, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or nil

for AN, Nt in next, b.Registry do
if AN and AN.Parent then
local ls = Nt.Object
local aNM = Ns == true and ajm(ls)
if not aNM then
for aNN, aNO in next, Nt.Properties do
local ajx = b.GetThemeProperty(aNO)
if ajx ~= nil then
pcall(function()
ls[aNN] = ajx
end)
end
end
else
local ajy = b.MotorProperties and b.MotorProperties[ls]
local ajz = {}
local ajA = false
for Nu, aNP in next, Nt.Properties do
local ub = b.GetThemeProperty(aNP)
if ub ~= nil then
if ajy and ajy[Nu] then

else
local Nv = typeof(ub)
if Nv == 'Color3' or Nv == 'number' then
ajz[Nu] = ub
ajA = true
elseif Nv == 'ColorSequence' and ls:IsA('UIGradient') then
aNA(ls, ub, ajw, aNK)
else
pcall(function()
ls[Nu] = ub
end)
end
end
end
end
if ajA then
local aNQ, Nw = pcall(AJ.Create, AJ, ls, aNL, ajz)
if aNQ and Nw then
b.Theme.ActiveTweens[#b.Theme.ActiveTweens + 1] = Nw
Nw:Play()
end
end
end
else
b.Registry[AN] = nil
if b.MotorProperties then
b.MotorProperties[AN] = nil
end
end
end
b.Theme.Updating = false
b.Theme.Updated:Fire()
end

function b.AddThemeObject(AO, aNR)
b.ThemeSeq += 1
local aNS = {Object = AO, Properties = aNR, Idx = b.ThemeSeq}
b.Registry[AO] = aNS
b.UpdateTheme(AO)
return AO
end

function b.OverrideTag(AP, ajB)
if not b.Registry[AP] then
return b.AddThemeObject(AP, ajB)
end
b.Registry[AP].Properties = ajB
b.UpdateTheme(AP)
end

local function ajC(uc, ajD, AQ)
if typeof(uc) ~= 'Instance' or uc:GetAttribute('IgnoreFontFamily') then
return
end
local AR = ajD and ajD.face
if not AR then
return
end
if not AQ or AQ == 'Default' or not b.FontPresets[AQ] then
pcall(function()
uc.FontFace = AR
end)
return
end
local ajE = Font.fromEnum(b.FontPresets[AQ].Enum)
local aNT = pcall(function()
uc.FontFace = Font.new(ajE.Family, AR.Weight, AR.Style)
end)
if not aNT then
pcall(function()
uc.FontFace = ajE
end)
end
end

local function aNU(eW)
if typeof(eW) ~= 'Instance' or eW:GetAttribute('IgnoreFontFamily') then
return
end
if not (eW:IsA('TextLabel') or eW:IsA('TextButton') or eW:IsA('TextBox')) then
return
end
if not b.FontObjects[eW] then
local aNV, ajF = pcall(function()
return eW.FontFace
end)
if aNV and ajF then
b.FontObjects[eW] = {face = ajF}
end
end
if b.FontFamily ~= 'Default' and b.FontObjects[eW] then
ajC(eW, b.FontObjects[eW], b.FontFamily)
end
end

function b.New(ud, ue, aNW)
local lt = Instance.new(ud)
for ajG, aNX in next, b.DefaultProperties[ud] or {} do

if ajG ~= 'Font' or not (ue and (ue.Font ~= nil or ue.FontFace ~= nil)) then
lt[ajG] = aNX
end
end
for Nx, ajH in next, ue or {} do
if Nx == 'IgnoreFontFamily' then
lt:SetAttribute('IgnoreFontFamily', ajH and true or nil)
elseif Nx ~= 'ThemeTag' then
lt[Nx] = ajH
end
end
for _, aNY in next, aNW or {} do
aNY.Parent = lt
end
aNv(lt, ue)
if ud == 'TextLabel' or ud == 'TextButton' or ud == 'TextBox' then
aNU(lt)
end
return lt
end

local function ajI(aNZ, oW)
local aOa = (b.FontDelta or 0) * (oW.deltaScale or 1)
local ajJ = math.clamp(math.floor(oW.base + aOa + 0.5), oW.minCap or 9, oW.maxCap or 26)
pcall(function()
aNZ.TextSize = ajJ
end)
if oW.onResize then
pcall(oW.onResize, ajJ)
end
end

function b.BindFont(uf, aOb, lu)
if typeof(uf) ~= 'Instance' then
return uf
end
lu = typeof(lu) == 'table' and lu or {}
local ajK = {
base = tonumber(aOb) or 13,
minCap = lu.minCap,
maxCap = lu.maxCap,
deltaScale = lu.deltaScale,
onResize = lu.onResize
}
b.FontBindings[uf] = ajK
ajI(uf, ajK)
return uf
end

function b.SetFontSize(aOc, aOd)
local ug = math.clamp(math.floor((tonumber(aOc) or 14) + 0.5), 14, 20)
b.FontSize = ug
b.FontDelta = ug - 14
for ajL, aOe in next, b.FontBindings do
if typeof(ajL) == 'Instance' then
ajI(ajL, aOe)
end
end
b.FontChanged:Fire(ug, b.FontFamily)
if not aOd then
b.SaveSettings({MenuFontSize = ug})
end
return ug
end

function b.SetFontFamily(Ny, aOf)
local uh = (typeof(Ny) == 'string' and b.FontPresets[Ny]) and Ny or 'Default'
b.FontFamily = uh
for ajM, aOg in next, b.FontObjects do
if typeof(ajM) == 'Instance' then
ajC(ajM, aOg, uh)
end
end
b.FontChanged:Fire(b.FontSize, uh)
if not aOf then
b.SaveSettings({MenuFontFamily = uh})
end
return uh
end

function b.SpringMotor(aOh, ui, Nz, NA, NB)
NA = NA or false
NB = NB or false
local oX = AK.SingleMotor.new(aOh)
oX:onStep(function(aOi)
ui[Nz] = aOi
end)
if NB then
b.TransparencyMotors[#b.TransparencyMotors + 1] = oX
b.MotorOwners[oX] = ui
end
if typeof(ui) == 'Instance' then
local AS = b.MotorProperties[ui]
if not AS then
AS = {}
b.MotorProperties[ui] = AS
end
AS[Nz] = oX
end

local function aOj(aOk, NC)
NC = NC or false
if not NA then
if not NC then
if Nz == 'BackgroundTransparency' and hk(hl).DialogOpen then
return
end
end
end
oX:setGoal(AK.Spring.new(aOk, {frequency = 8}))
end
return oX, aOj
end

function b.NormalizeLocale(ajN)
if typeof(ajN) ~= 'string' then
return 'vi'
end
local ND = ajN:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
if ND == '' or ND == 'auto' then
return b.Locale.DetectedLang or 'vi'
end
local ajO = ND:match('^([a-z]+)')
if ajO == 'vi' or ajO == 'vn' then
return 'vi'
end
return 'en'
end

function b.DetectCountryLocaleAsync()
if b.Locale.DetectedLang ~= nil or b.Locale.Detecting then
return
end
b.Locale.Detecting = true
task.spawn(function()
local jl
local NE = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local function NF(NG)
if typeof(NG) ~= 'string' or NG == '' then
return nil
end
local aOl, AT = pcall(am.JSONDecode, am, NG)
if aOl and typeof(AT) == 'table' and typeof(AT.country) == 'string' and AT.country ~= '' then
return AT.country:upper()
end
return nil
end
if typeof(NE) == 'function' then
local aOm, ajP = pcall(NE, {
Url = 'https://api.country.is',
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = '{}'
})
if aOm and typeof(ajP) == 'table' then
jl = NF(ajP.Body)
end
if not jl then
local aOn, ajQ = pcall(NE, {
Url = 'https://api.country.is',
Method = 'GET'
})
if aOn and typeof(ajQ) == 'table' then
jl = NF(ajQ.Body)
end
end
end
if not jl then
local aOo, aOp = pcall(function()
return game:HttpGet('https://api.country.is')
end)
if aOo then
jl = NF(aOp)
end
end
if not jl then
local aOq, NH = pcall(function()
return aNs:GetCountryRegionForPlayerAsync(aNt.LocalPlayer)
end)
if aOq and typeof(NH) == 'string' and NH ~= '' then
jl = NH:upper()
end
end
b.Locale.DetectedCountry = jl or 'VN'
local ajR = (b.Locale.DetectedCountry == 'VN') and 'vi' or 'en'
local aOr = b.Locale.DetectedLang ~= ajR
b.Locale.DetectedLang = ajR
b.Locale.Detecting = false
if aOr and (b.Locale.Mode == 'Auto' or b.Locale.Mode == '' or b.Locale.Mode == nil) then
b.UpdateLocale()
end
end)
end

function b.DetectRobloxLocale()
if b.Locale.DetectedLang == nil then
b.DetectCountryLocaleAsync()
return 'vi'
end
return b.Locale.DetectedLang
end

function b.GetActiveLocale()
if b.Locale.Mode == 'Auto' or b.Locale.Mode == '' or b.Locale.Mode == nil then
return b.DetectRobloxLocale()
end
return b.NormalizeLocale(b.Locale.Mode)
end

function b.Translate(lv, aOs)
local ajS = b.GetActiveLocale()
local NI = b.Locale.Custom[ajS]
if NI and NI[lv] ~= nil then
return NI[lv]
end
local NJ = b.Translations[ajS]
if NJ and NJ[lv] ~= nil then
return NJ[lv]
end
local NK = b.Translations.en
if NK and NK[lv] ~= nil then
return NK[lv]
end
return aOs or lv
end

local function bI(aOt)
return tostring(aOt or ''):match('^%s*(.-)%s*$')
end

local function ajT()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function uj()
return getcustomasset or getsynasset
end

local function NL(ajU)
local NM = 5381
for aOu = 1, #ajU do
NM = ((NM * 33) + string.byte(ajU, aOu)) % 2147483647
end
return tostring(NM)
end

local aOv = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local ajV = {}
for ajW = 1, 64 do
ajV[string.byte(aOv, ajW)] = ajW - 1
end

function b.Base64Decode(AU)
if typeof(AU) ~= 'string' or AU == '' then
return ''
end
local lw, jm, oY = {}, 0, 0
for aOw = 1, #AU do
local ajX = string.byte(AU, aOw)
local ajY = ajV[ajX]
if ajY ~= nil then
jm = jm * 64 + ajY
oY = oY + 1
if oY == 4 then
lw[#lw + 1] = string.char(jm // 65536, (jm // 256) % 256, jm % 256)
jm, oY = 0, 0
end
elseif ajX == 61 then
if oY == 3 then
local ajZ = jm * 64
lw[#lw + 1] = string.char(ajZ // 65536, (ajZ // 256) % 256)
elseif oY == 2 then
local aOx = jm * 4096
lw[#lw + 1] = string.char(aOx // 65536)
end
break
end
end
return table.concat(lw)
end

local function ek(aka, akb)
local akc = ajT()
if typeof(akc) == 'function' then
local akd = {Url = aka, Method = 'GET'}
if typeof(akb) == 'table' then
akd.Headers = akb
end
local aOy, oZ = pcall(akc, akd)
if aOy and typeof(oZ) == 'table' and typeof(oZ.Body) == 'string' and oZ.Body ~= '' then
local NN = tonumber(oZ.StatusCode or oZ.Status)
if not NN or (NN >= 200 and NN < 300) then
return oZ.Body
end
end
end
local aOz, NO = pcall(function()
return game:HttpGet(aka)
end)
if aOz and typeof(NO) == 'string' and NO ~= '' then
return NO
end
return nil
end

function b.OpenExternalUrl(ake)
local aOA = b.CopyToClipboard(ake)
local akf = openurl or browseurl or open_url
if typeof(akf) == 'function' then
pcall(akf, ake)
end
return aOA
end

local function akg(NP)
if typeof(NP) ~= 'string' or NP == '' then
return ''
end
local aOB = NP
:gsub('&amp;', '&')
:gsub('&quot;', '"')
:gsub('&apos;', "'")
:gsub('&#39;', "'")
:gsub('&lt;', '<')
:gsub('&gt;', '>')
:gsub('&#x([%da-fA-F]+);', function(aOC)
local akh = tonumber(aOC, 16)
return akh and utf8.char(akh) or ''
end)
:gsub('&#(%d+);', function(aOD)
local aki = tonumber(aOD, 10)
return aki and utf8.char(aki) or ''
end)
return bI(aOB)
end

function b.CopyToClipboard(aOE)
local akj = setclipboard or toclipboard or set_clipboard or copystring or (Clipboard and Clipboard.set) or (clipboard and clipboard.set) or (Clipboard and Clipboard.copy) or (clipboard and clipboard.copy)
if typeof(akj) == 'function' then
return pcall(akj, aOE)
end
return false
end

function b.FormatNumber(aOF)
local aOG = math.floor(tonumber(aOF) or 0)
local NQ = tostring(aOG)
while true do
local aOH, aOI = NQ:gsub('^(%-?%d+)(%d%d%d)', '%1,%2')
NQ = aOH
if aOI == 0 then
break
end
end
return NQ
end

function b.OpenDiscordInvite(aOJ)
local akk = bI(aOJ)
local NR = akk:match('discord%.gg/([%w%-_]+)') or akk:match('^([%w%-_]+)$') or 'rezhub'
local akl = 'https://discord.gg/' .. NR
local akm = ajT()
if typeof(akm) == 'function' then
task.spawn(function()
pcall(akm, {
Url = 'http://127.0.0.1:6463/rpc?v=1',
Method = 'POST',
Headers = {
['Content-Type'] = 'application/json',
['Origin'] = 'https://discord.com'
},
Body = am:JSONEncode({
cmd = 'INVITE_BROWSER',
args = {code = NR},
nonce = am:GenerateGUID(false)
})
})
end)
end
local aOK = b.CopyToClipboard(akl)
return aOK, akl, NR
end

local function NS(aOL)
if typeof(isfolder) ~= 'function' or typeof(makefolder) ~= 'function' then
return
end
local uk = ''
for akn in tostring(aOL):gmatch('[^/\\]+') do
uk = uk == '' and akn or (uk .. '/' .. akn)
if not isfolder(uk) then
pcall(makefolder, uk)
end
end
end

function b.FetchDiscordInviteStats(aOM, aON)
local ako = bI(aOM)
local AV = ako:match('discord%.gg/([%w%-_]+)') or ako:match('^([%w%-_]+)$') or 'rezhub'
local AW = b.DiscordCache[AV]
if AW and not aON and (tick() - (AW.fetchedAt or 0)) < 90 then
return AW
end
local aOO = 'https://discord.com/api/v10/invites/' .. AV .. '?with_counts=true'
local akp = ek(aOO)
if akp then
local aOP, lx = pcall(am.JSONDecode, am, akp)
if aOP and typeof(lx) == 'table' and (lx.approximate_member_count or lx.approximate_presence_count) then
local bU = typeof(lx.guild) == 'table' and lx.guild or {}
local ly = tostring(bU.id or '')
local aOQ = (ly ~= '' and typeof(bU.icon) == 'string' and bU.icon ~= '')
and string.format('https://cdn.discordapp.com/icons/%s/%s.png?size=256', ly, bU.icon) or nil
local akq = (typeof(bU.banner) == 'string' and bU.banner ~= '' and bU.banner) or nil
local akr = (typeof(bU.splash) == 'string' and bU.splash ~= '' and bU.splash) or nil
local NT = nil
if ly ~= '' and akq then
NT = string.format('https://cdn.discordapp.com/banners/%s/%s.png?size=1024', ly, akq)
elseif ly ~= '' and akr then
NT = string.format('https://cdn.discordapp.com/splashes/%s/%s.png?size=1024', ly, akr)
end
local aks = {
code = AV,
guildId = ly,
members = tonumber(lx.approximate_member_count) or 0,
online = tonumber(lx.approximate_presence_count) or 0,
name = (typeof(bU.name) == 'string' and bU.name ~= '' and bU.name) or 'Rez Hub',
description = typeof(bU.description) == 'string' and bU.description or '',
boosts = tonumber(bU.premium_subscription_count) or 0,
tier = tonumber(bU.premium_tier) or 0,
iconUrl = aOQ,
bannerUrl = NT,
fetchedAt = tick()
}
b.DiscordCache[AV] = aks
return aks
end
end
return AW
end

local function akt(aOR, aOS)
local lz = bI(aOS)
if lz == '' then return nil end
local aku = lz:match('^spotify:([a-zA-Z0-9]+)$')
if aku then return 'https://i.scdn.co/image/' .. aku end
local akv = lz:match('^mp:(attachments/.+)$')
if akv then return 'https://media.discordapp.net/' .. akv end
local akw = lz:match('^mp:external/(.+)$')
if akw then
return 'https://media.discordapp.net/external/' .. akw
end
if lz:match('^https?://') then
return lz
end
local akx = bI(aOR)
if akx ~= '' then
return string.format('https://cdn.discordapp.com/app-assets/%s/%s.png?size=256', akx, lz)
end
return nil
end

local function aOT(aOU)
local pa = tostring(aOU or '')
if pa == '' then return '' end
local lA = {}
local pb = 1
while pb <= #pa do
local hn, AX = utf8.codepoint(pa, pb), utf8.offset(pa, 2, pb)
if hn then

if hn >= 0x1D400 and hn <= 0x1D7FF then
local NU = (hn - 0x1D400) % 52
local aky = NU < 26 and (65 + NU) or (97 + NU - 26)
if hn >= 0x1D670 and hn <= 0x1D6A3 then
local NV = hn - 0x1D670
aky = NV < 26 and (65 + NV) or (97 + NV - 26)
end
lA[#lA + 1] = string.char(aky)
elseif hn < 128 then
lA[#lA + 1] = string.char(hn)
else
local aOV = pa:sub(pb, (AX or (#pa + 1)) - 1)
lA[#lA + 1] = aOV
end
end
if not AX or AX <= pb then break end
pb = AX
end
return table.concat(lA)
end

function b.FetchLanyardUser(aOW)
local jn = tostring(aOW or ''):match('%d+')
if not jn or jn == '' then
return nil
end
local aOX = ek('https://api.lanyard.rest/v1/users/' .. jn)
local aOY, AY = pcall(am.JSONDecode, am, aOX or '')
local ho = aOY and typeof(AY) == 'table' and AY.success and typeof(AY.data) == 'table' and AY.data or {}
local aO = typeof(ho.discord_user) == 'table' and ho.discord_user or {}
local AZ
if typeof(aO.avatar) == 'string' and aO.avatar ~= '' then
local aOZ = 'png'
AZ = string.format('https://cdn.discordapp.com/avatars/%s/%s.%s?size=256', jn, aO.avatar, aOZ)
else
AZ = 'https://cdn.discordapp.com/embed/avatars/0.png'
end
local NW = typeof(aO.avatar_decoration_data) == 'table' and aO.avatar_decoration_data or nil
local pc = NW and typeof(NW.asset) == 'string' and NW.asset or nil
local akz = pc and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', pc) or nil

local NX, ul, NY = '', {}, nil
local function el(akA)
return typeof(akA) == 'string' and akA:match('^%s*(.-)%s*$') or ''
end
local function lB(akB) return typeof(akB) == 'table' and akB or {} end
local function akC(eX, akD)
local NZ = el(eX.name)
local Oa = tonumber(eX.type) or 0
if Oa == 4 then
NX = el(eX.state)
return
end
if NZ == '' then return end
local Ob = NZ:lower() == 'spotify' and (Oa == 2 or akD ~= nil)
if Ob and ho.listening_to_spotify == false then return end
local akE, akF = lB(eX.assets), lB(eX.timestamps)
local akG = lB(lB(eX.party).size)
local hp = {
name = NZ, kind = Oa, spotify = Ob,
details = el(eX.details), state = el(eX.state),
startMs = tonumber(akF.start) or tonumber(eX.created_at),
endMs = tonumber(akF['end']),
largeImageUrl = akt(eX.application_id, akE.large_image),
smallImageUrl = akt(eX.application_id, akE.small_image),
partySize = tonumber(akG[1]), partyMax = tonumber(akG[2])
}
if Ob then
if NY then return end
NY = #ul + 1
local lC = lB(akD)
local akH = lB(lC.timestamps)
if el(lC.song) ~= '' then hp.details = el(lC.song) end
if el(lC.artist) ~= '' then hp.state = el(lC.artist) end
hp.album = el(lC.album)
local akI = el(lC.album_art_url)
if akI:match('^https://i%.scdn%.co/') then hp.largeImageUrl = akI end
hp.startMs = tonumber(akH.start) or hp.startMs
hp.endMs = tonumber(akH['end']) or hp.endMs
end
ul[#ul + 1] = hp
end
for _, Oc in ipairs(lB(ho.activities)) do
if typeof(Oc) == 'table' then
akC(Oc, el(Oc.name):lower() == 'spotify' and ho.spotify or nil)
end
end
if not NY and typeof(ho.spotify) == 'table' and el(ho.spotify.song) ~= '' then
akC({type = 2, name = 'Spotify'}, ho.spotify)
end
local um = ul[1]
local aPa = um and (um.name .. (um.details ~= '' and ' - ' .. um.details or '')) or NX

local lD = typeof(aO.display_name_styles) == 'table' and aO.display_name_styles or nil
local Ba = {}
local aPb = lD and tonumber(lD.font_id) or nil
local aPc = lD and tonumber(lD.effect_id) or nil
if lD and typeof(lD.colors) == 'table' then
for _, aPd in ipairs(lD.colors) do
local Bb = tonumber(aPd)
if Bb then
Ba[#Ba + 1] = Color3.fromRGB(math.floor(Bb / 65536) % 256, math.floor(Bb / 256) % 256, Bb % 256)
end
end
end
local aPe = Ba[1]

local lE = typeof(aO.primary_guild) == 'table' and aO.primary_guild or (typeof(aO.clan) == 'table' and aO.clan or nil)
local aPf = (lE and typeof(lE.tag) == 'string') and aOT(lE.tag) or ''
local akJ = lE and tostring(lE.identity_guild_id or '') or ''
local akK = lE and tostring(lE.badge or '') or ''
local aPg = (akJ ~= '' and akK ~= '')
and string.format('https://cdn.discordapp.com/clan-badges/%s/%s.png?size=64', akJ, akK) or nil

local akL, akM, akN, Od = nil, '', '', {}
local akO = nil
local lF = nil
local akP = nil
pcall(function()
local akQ = ek('https://dcdn.dstn.to/profile/' .. jn)
if akQ then
local aPh, lG = pcall(am.JSONDecode, am, akQ)
if aPh and typeof(lG) == 'table' then
local fN = typeof(lG.user) == 'table' and lG.user or {}
if not next(aO) then
aO = fN
if typeof(aO.avatar) == 'string' and aO.avatar ~= '' then
AZ = string.format('https://cdn.discordapp.com/avatars/%s/%s.png?size=256', jn, aO.avatar)
end
local akR = typeof(aO.avatar_decoration_data) == 'table' and aO.avatar_decoration_data or {}
pc = typeof(akR.asset) == 'string' and akR.asset or nil
akz = pc and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', pc) or nil
end
local cT = typeof(lG.user_profile) == 'table' and lG.user_profile or {}
local Oe = typeof(cT.theme_colors) == 'table' and cT.theme_colors or (typeof(fN.theme_colors) == 'table' and fN.theme_colors or nil)
if Oe and #Oe > 0 then
lF = {}
for _, aPi in ipairs(Oe) do
local Bc = tonumber(aPi)
if Bc then
lF[#lF + 1] = Color3.fromRGB(math.floor(Bc / 65536) % 256, math.floor(Bc / 256) % 256, Bc % 256)
end
end
if #lF == 0 then
lF = nil
end
elseif tonumber(cT.accent_color or fN.accent_color) then
local Of = tonumber(cT.accent_color or fN.accent_color)
local akS = Color3.fromRGB(math.floor(Of / 65536) % 256, math.floor(Of / 256) % 256, Of % 256)
lF = {akS, akS:Lerp(Color3.fromRGB(18, 20, 28), 0.72)}
end
local akT = nil
if akT then
for _, Bd in ipairs(akT) do
if typeof(Bd) == 'table' and tonumber(Bd.type) == 3 and Bd.sku_id then
local Og = tostring(Bd.sku_id)
local aPj = ek('https://discord.com/api/v9/store/published-listings/skus/' .. Og)
local aPk, pd = pcall(am.JSONDecode, am, aPj or '')
local lH = aPk and typeof(pd) == 'table' and typeof(pd.sku) == 'table'
and typeof(pd.sku.tenant_metadata) == 'table' and typeof(pd.sku.tenant_metadata.collectibles) == 'table'
and pd.sku.tenant_metadata.collectibles.item or nil
if typeof(lH) == 'table' and typeof(lH.layers) == 'table' then
local Be = {}
for _, lI in ipairs(lH.layers) do
if typeof(lI) == 'table' and lI.id then
local akU = tostring(lI.id)
Be[#Be + 1] = {
id = akU,
type = tostring(lI.type or 'staple'),
order = tostring(lI.order or 'front'),
anchor = tostring(lI.anchor or 'top'),
responsive = lI.responsive == true,
url = string.format('https://cdn.discordapp.com/media/v1/collectibles-shop/%s/%s/static?format=png', Og, akU)
}
end
end
if #Be > 0 then
akP = {
skuId = Og,
name = tostring(pd.sku.name or ''),
innerWidth = tonumber(lH.inner_width) or 1200,
overflowTop = tonumber(lH.overflow_top) or 0,
overflowBottom = tonumber(lH.overflow_bottom) or 0,
overflowHorizontal = tonumber(lH.overflow_horizontal) or 0,
layers = Be
}
break
end
end
end
end
end
local Oh = typeof(cT.profile_effect) == 'table' and cT.profile_effect or nil
if Oh and Oh.id then
local aPl = ek('https://discord.com/api/v9/user-profile-effects')
local aPm, Oi = pcall(am.JSONDecode, am, aPl or '')
if aPm and typeof(Oi) == 'table' and typeof(Oi.profile_effect_configs) == 'table' then
for _, Bf in ipairs(Oi.profile_effect_configs) do
if tostring(Bf.id) == tostring(Oh.id) and typeof(Bf.config) == 'table' then
akO = typeof(Bf.config.staticFrameSrc) == 'string' and Bf.config.staticFrameSrc or nil
break
end
end
end
end
local akV = (typeof(cT.banner) == 'string' and cT.banner ~= '' and cT.banner)
or (typeof(fN.banner) == 'string' and fN.banner ~= '' and fN.banner) or nil
if akV then
local aPn = 'png'
akL = string.format('https://cdn.discordapp.com/banners/%s/%s.%s?size=1024', jn, akV, aPn)
end
akM = typeof(cT.pronouns) == 'string' and cT.pronouns or ''
akN = (typeof(cT.bio) == 'string' and cT.bio ~= '' and cT.bio)
or (typeof(fN.bio) == 'string' and fN.bio or '')
if typeof(lG.badges) == 'table' then
for _, pe in ipairs(lG.badges) do
if typeof(pe) == 'table' and typeof(pe.icon) == 'string' and pe.icon ~= '' then
Od[#Od + 1] = {
id = tostring(pe.id or ''),
iconUrl = string.format('https://cdn.discordapp.com/badge-icons/%s.png', pe.icon),
description = tostring(pe.description or '')
}
end
end
end
end
end
end)

if not next(aO) then return nil end
return {
id = jn,
username = aO.username or 'rz_pr',
displayName = aO.display_name or aO.global_name or aO.username or 'riz beo',
displayNameColor = aPe,
displayNameColors = Ba,
displayNameFontId = aPb,
displayNameEffectId = aPc,
pronouns = akM,
status = ho.discord_status or 'offline',
avatarUrl = AZ,
bannerUrl = akL,
themeColors = lF,
profileFrame = akP,
profileEffectUrl = akO,
decorationAsset = pc,
decorationUrl = akz,
clanTag = aPf,
clanBadgeUrl = aPg,
badges = Od,
bio = akN,
customStatus = NX,
activities = ul,
playing = um,
activity = aPa
}
end

function b.FetchSocialProfileMeta(aPo)
local aPp = {
['User-Agent'] = 'facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)',
['Accept-Language'] = 'vi-VN,vi;q=0.9,en;q=0.8'
}
local Bg = ek(aPo, aPp)
if not Bg then
return nil
end
local function Oj(akW)
local akX = Bg:match('<meta[^>]+property=["\']' .. akW .. '["\'][^>]+content=["\']([^"\']*)["\']')
or Bg:match('<meta[^>]+content=["\']([^"\']*)["\'][^>]+property=["\']' .. akW .. '["\']')
return akX and akg(akX) or nil
end
local aPq = Oj('og:title') or akg(Bg:match('<title>([^<]+)</title>') or '')
local pf = Oj('og:description') or ''
local aPr = Oj('og:image') or ''
local Ok = pf
if pf ~= '' then
local akY = pf:match('([%d%.,]+%s*người theo dõi[^%.]*)') or pf:match('([%d%.,]+%s*followers?[^%.]*)')
local akZ = pf:match('(@[%w_%.]+%s+[^%-]+)')
if akY then
Ok = bI(akY)
elseif akZ then
Ok = bI(akZ)
end
end
return {
title = aPq,
description = pf,
summary = Ok,
image = aPr
}
end

function b.LoadRemoteImageToLabel(Bh, un, aPs, aPt)
if typeof(Bh) ~= 'Instance' or typeof(un) ~= 'string' or un == '' then
return false
end
local ala = uj()
if typeof(ala) ~= 'function' or typeof(writefile) ~= 'function' then
return false
end
local jo = ek(un, {['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'})
if not jo then
return false
end
local uo = nil
if #jo >= 8 then
if string.sub(jo, 1, 8) == '\137PNG\r\n\26\n' then
uo = 'png'
elseif string.sub(jo, 1, 3) == '\255\216\255' then
uo = 'jpg'
elseif string.sub(jo, 1, 4) == 'RIFF' and string.sub(jo, 9, 12) == 'WEBP' then
uo = 'webp'
end
end
if not uo then
return false
end
local alb = aPt or 'Rez/social_cache'
NS(alb)
local aPu = tostring(aPs or NL(un)):gsub('[^%w_%-]', '_')
local Ol = `{alb}/{aPu}.{uo}`
local aPv = pcall(writefile, Ol, jo)
if not aPv then
return false
end
local Om = b.InspectImageBytes(jo)
if Om then
b.ImageMetaCache[un] = Om
b.ImageMetaCache[Ol] = Om
end
local aPw, On = pcall(ala, Ol)
if aPw and typeof(On) == 'string' and On ~= '' and Bh.Parent then
Bh.Image = On
Bh.Visible = true
return true
end
return false
end

function b.ApplyImageSource(dB, aPx, aPy, fO, jp)
if typeof(dB) ~= 'Instance' then
return false
end
local alc = (tonumber(dB:GetAttribute('_imgReqId')) or 0) + 1
dB:SetAttribute('_imgReqId', alc)
local bC = bI(aPx)
if bC == '' then
dB.Image = ''
dB.Visible = false
if typeof(fO) == 'Instance' then
fO.Visible = true
end
return false
end

if bC:match('^rbxassetid://') or bC:match('^rbxthumb://') or bC:match('^rbxasset://') then
dB.Image = bC
dB.Visible = true
if typeof(fO) == 'Instance' then
fO.Visible = false
end
if typeof(jp) == 'function' then
task.defer(jp)
end
return true
end
if bC:match('^%d+$') then
bC = 'rbxassetid://' .. bC
else
local ald = bC:match('[?&]id=(%d+)') or bC:match('roblox%.com/library/(%d+)') or bC:match('create%.roblox%.com/store/asset/(%d+)')
if ald then
bC = 'rbxassetid://' .. ald
end
end
if bC:match('^rbxassetid://') then
dB.Image = bC
dB.Visible = true
if typeof(fO) == 'Instance' then
fO.Visible = false
end
if typeof(jp) == 'function' then
task.defer(jp)
end
return true
end
if bC:match('^https?://') then
task.spawn(function()
local ale = b.LoadRemoteImageToLabel(dB, bC, aPy or ('img_' .. NL(bC)), 'Rez/img_cache')
if tonumber(dB:GetAttribute('_imgReqId')) ~= alc then
return
end
if ale and typeof(fO) == 'Instance' then
fO.Visible = false
end
if ale and typeof(jp) == 'function' then
task.defer(jp)
end
end)
return true
end
local alf = uj()
if typeof(alf) == 'function' and typeof(isfile) == 'function' and isfile(bC) then
local aPz, Oo = pcall(alf, bC)
if aPz and typeof(Oo) == 'string' and Oo ~= '' then
dB.Image = Oo
dB.Visible = true
if typeof(fO) == 'Instance' then
fO.Visible = false
end
if typeof(jp) == 'function' then
task.defer(jp)
end
return true
end
end
return false
end

local function alg(aPA)
local fP = aPA:lower()
if fP:find('_tmp%.') or fP:find('_atlas%.bmp$') or fP:find('_atlas%.json$') then
return false
end
return fP:match('%.png$') ~= nil or fP:match('%.jpe?g$') ~= nil or fP:match('%.webp$') ~= nil
or fP:match('%.bmp$') ~= nil or fP:match('%.gif$') ~= nil or fP:match('%.mp4$') ~= nil
or fP:match('%.webm$') ~= nil
end

function b.ListSavedBackgrounds()
local up, alh = {}, {}
if typeof(listfiles) ~= 'function' then
return up
end
local function ali(Op, aPB)
if typeof(Op) ~= 'string' or Op == '' then
return
end
local lJ = Op:gsub('\\', '/'):gsub('^%./', '')
local aPC = lJ:match('([^/]+)$') or lJ
if aPB and not aPC:lower():match('^rezhub_bg_') then
return
end
if alg(lJ) and not alh[lJ:lower()] then
if typeof(isfile) ~= 'function' or isfile(lJ) then
alh[lJ:lower()] = true
up[#up + 1] = lJ
end
end
end
if typeof(isfolder) == 'function' and isfolder('Rez/bg_cache') then
local aPD, alj = pcall(listfiles, 'Rez/bg_cache')
if aPD and typeof(alj) == 'table' then
for _, aPE in next, alj do
ali(aPE, false)
end
end
end
local aPF, alk = pcall(listfiles, '')
if aPF and typeof(alk) == 'table' then
for _, aPG in next, alk do
ali(aPG, true)
end
end
table.sort(up, function(aPH, aPI)
return aPH:lower() < aPI:lower()
end)
return up
end

function b.FormatSavedBackgroundName(Oq)
if typeof(Oq) ~= 'string' then
return ''
end
return (Oq:gsub('\\', '/'):match('([^/]+)$')) or Oq
end

function b.DeleteSavedBackground(Or)
if typeof(Or) ~= 'string' or Or == '' or typeof(delfile) ~= 'function' then
return false
end
local pg = Or:gsub('\\', '/'):gsub('^%./', '')
local all = pg:lower()
local aPJ = all:sub(1, 13) == 'rez/bg_cache/' or all:match('^rezhub_bg_') ~= nil
if not aPJ or not alg(pg) then
return false
end
if typeof(isfile) == 'function' and not isfile(pg) then
return false
end
local alm = pcall(delfile, pg)
if alm then
local aln = pg:gsub('%.[^%./\\]+$', '')
for _, alo in next, {aln .. '_atlas.bmp', aln .. '_atlas.json'} do
if typeof(isfile) == 'function' and isfile(alo) then
pcall(delfile, alo)
end
end
end
return alm == true and (typeof(isfile) ~= 'function' or not isfile(pg))
end

local function alp(hq)
if not hq then
return false
end
return hq:match('%.mov[%?#]?') ~= nil or hq:match('%.mov$') ~= nil
or hq:match('%.m4v[%?#]?') ~= nil or hq:match('%.m4v$') ~= nil
or hq:match('%.mkv[%?#]?') ~= nil or hq:match('%.mkv$') ~= nil
or hq:match('%.avi[%?#]?') ~= nil or hq:match('%.avi$') ~= nil
end

local function alq(dC, eY)
if typeof(dC) == 'string' and #dC >= 8 then
local alr = string.sub(dC, 1, 6)
if alr == 'GIF87a' or alr == 'GIF89a' then
return 'gif'
end
if string.sub(dC, 5, 8) == 'ftyp' then
return 'mp4'
end
if string.sub(dC, 1, 4) == '\26\69\223\163' then
return 'webm'
end
if string.sub(dC, 1, 4) == 'RIFF' and string.sub(dC, 9, 12) == 'AVI ' then
return nil
end
if string.sub(dC, 1, 8) == '\137PNG\r\n\26\n' then
return 'png'
end
if string.sub(dC, 1, 3) == '\255\216\255' then
return 'jpg'
end
if string.sub(dC, 1, 4) == 'RIFF' and string.sub(dC, 9, 12) == 'WEBP' then
return 'webp'
end
if string.sub(dC, 1, 2) == 'BM' then
return 'bmp'
end
local als = string.sub(dC, 1, 64):lower()
if als:match('^%s*<!doctype') or als:match('^%s*<html') then
return nil
end
end
if alp(eY) then
return nil
end
if eY then
if eY:match('%.gif[%?#]?') or eY:match('%.gif$') then return 'gif' end
if eY:match('%.mp4[%?#]?') or eY:match('%.mp4$') then return 'mp4' end
if eY:match('%.webm[%?#]?') or eY:match('%.webm$') then return 'webm' end
return (eY:match('%.jpe?g') and 'jpg') or (eY:match('%.webp') and 'webp') or (eY:match('%.bmp') and 'bmp') or 'png'
end
return 'png'
end

local function alt(Os, Ot, eZ, Ou)
if Os == 'mp4' then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eZ) and eZ:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eZ)
end
return false, b.Translate('SettingsBgMp4Unsupported')
elseif Os == 'webm' then
local Ov = Ot and tX.InspectMp4Duration(Ot) or nil
if Ov and Ov > (tX.MaxVideoSeconds + 0.5) then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eZ) and eZ:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eZ)
end
return false, b.Translate('SettingsBgVideoTooLong')
end
local aPK, Ow = pcall(Ou, eZ)
if aPK and typeof(Ow) == 'string' and Ow ~= '' then
return true, {kind = 'video', uri = Ow, duration = Ov, path = eZ}
end
return false, b.Translate('SettingsBgInvalid')
elseif Os == 'gif' then
local aPL = eZ:gsub('%.[^%./\\]+$', '')
local ph = tX.DecodeGifToAtlas(Ot, aPL)
local alu = ph and (ph.imagePath or ph.bmpPath) or nil
if not ph or not alu then
return false, b.Translate('SettingsBgInvalid')
end
local aPM, Ox = pcall(Ou, alu)
if aPM and typeof(Ox) == 'string' and Ox ~= '' then
ph.uri = Ox
return true, ph
end
return false, b.Translate('SettingsBgInvalid')
else
local aPN, Oy = pcall(Ou, eZ)
if aPN and typeof(Oy) == 'string' and Oy ~= '' then
return true, {kind = 'image', uri = Oy, path = eZ}
end
return false, b.Translate('SettingsBgInvalid')
end
end

function b.ResolveMediaAsset(aPO, aPP)
local bv = bI(aPO)
if bv == '' then
return true, {kind = 'none', uri = ''}
end
if bv:lower():match('^video:') then
return false, b.Translate('SettingsBgInvalid')
end
if bv:match('^%d+$') then
return true, {kind = 'image', uri = 'rbxassetid://' .. bv}
end
if bv:match('^rbxassetid://') or bv:match('^rbxthumb://') or bv:match('^rbxasset://') then
return true, {kind = 'image', uri = bv}
end
local alv = bv:match('[?&]id=(%d+)') or bv:match('roblox%.com/library/(%d+)') or bv:match('create%.roblox%.com/store/asset/(%d+)')
if alv then
return true, {kind = 'image', uri = 'rbxassetid://' .. alv}
end
local Bi = uj()
if bv:match('^https?://') then
if typeof(Bi) ~= 'function' or typeof(writefile) ~= 'function' then
return false, b.Translate('SettingsBgInvalid')
end
if alp(bv:lower()) then
return false, b.Translate('SettingsBgInvalid')
end
local uq = ek(bv)
if not uq then
return false, b.Translate('SettingsBgInvalid')
end
local ur = alq(uq, bv:lower())
if not ur then
return false, b.Translate('SettingsBgInvalid')
end
if ur == 'mp4' then
return false, b.Translate('SettingsBgMp4Unsupported')
elseif ur == 'webm' then
local alw = tX.InspectMp4Duration(uq)
if alw and alw > (tX.MaxVideoSeconds + 0.5) then
return false, b.Translate('SettingsBgVideoTooLong')
end
end
NS('Rez/bg_cache')
local alx = `Rez/bg_cache/{aPP or 'rezhub_bg'}_{NL(bv)}.{ur}`
local aPQ = pcall(writefile, alx, uq)
if not aPQ then
return false, b.Translate('SettingsBgInvalid')
end
return alt(ur, uq, alx, Bi)
end
if typeof(Bi) == 'function' and typeof(isfile) == 'function' and isfile(bv) then
local aly = typeof(readfile) == 'function' and select(2, pcall(readfile, bv)) or nil
local alz = typeof(aly) == 'string' and aly or nil
local alA = alq(alz, bv:lower())
if not alA then
return false, b.Translate('SettingsBgInvalid')
end
return alt(alA, alz, bv, Bi)
end
return false, b.Translate('SettingsBgInvalid')
end

function b.ResolveImageAsset(aPR, aPS)
local aPT, Oz = b.ResolveMediaAsset(aPR, aPS)
if aPT and typeof(Oz) == 'table' then
return true, Oz.uri or ''
end
return false, Oz
end

function b.EnsureEmbeddedAsset(pi, Bj)
local OA = uj()
if typeof(OA) ~= 'function' or typeof(pi) ~= 'string' or pi == '' then
return nil
end
if typeof(isfile) == 'function' and isfile(pi) then
local aPU, OB = pcall(OA, pi)
if aPU and typeof(OB) == 'string' and OB ~= '' then
return OB
end
end
if typeof(writefile) == 'function' and typeof(Bj) == 'string' and Bj ~= '' and not Bj:match('^__REZ_') then
if typeof(isfolder) == 'function' and typeof(makefolder) == 'function' and not isfolder('Rez') then
pcall(makefolder, 'Rez')
end
local alB = b.Base64Decode(Bj)
if alB ~= '' then
pcall(writefile, pi, alB)
local aPV, OC = pcall(OA, pi)
if aPV and typeof(OC) == 'string' and OC ~= '' then
return OC
end
end
end
return nil
end

function b.EnsureDefaultLogoAsset()
return b.EnsureEmbeddedAsset('Rez/rez_logo.png', b.DefaultLogoBase64)
end

function b.RefreshLocaleBindings()
local aPW = b.GetActiveLocale()
for aPX, aPY in next, b.Locale.Bindings do
for aPZ, OD in next, aPY do
local aQa = typeof(OD) == 'function' and OD(aPW) or b.Translate(OD)
pcall(function()
aPX[aPZ] = aQa
end)
end
end
end

local function aQb()
if b.Locale.RefreshScheduled then
return
end
b.Locale.RefreshScheduled = true
task.delay(0.12, function()
b.Locale.RefreshScheduled = false
b.RefreshLocaleBindings()
end)
end

local function alC()
if typeof(isfolder) == 'function' and typeof(makefolder) == 'function' and not isfolder('Rez') then
pcall(makefolder, 'Rez')
end
end

function b.LoadSettings()
if b.SettingsLoaded then
return b.Config
end
b.SettingsLoaded = true
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(b.SettingsPath) then
local aQc, OE = pcall(readfile, b.SettingsPath)
if aQc and typeof(OE) == 'string' and OE ~= '' then
local aQd, alD = pcall(am.JSONDecode, am, OE)
if aQd and typeof(alD) == 'table' then
for aQe, aQf in next, alD do
b.Config[aQe] = aQf
end
end
end
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(b.TranslateCachePath) then
local aQg, OF = pcall(readfile, b.TranslateCachePath)
if aQg and typeof(OF) == 'string' and OF ~= '' then
local aQh, alE = pcall(am.JSONDecode, am, OF)
if aQh and typeof(alE) == 'table' then
for Bk, alF in next, alE do
if typeof(Bk) == 'string' and typeof(alF) == 'table' then
b.Locale.AutoCache[Bk] = b.Locale.AutoCache[Bk] or {}
for alG, OG in next, alF do
if typeof(alG) == 'string' and typeof(OG) == 'string' and OG ~= '' then
b.Locale.AutoCache[Bk][alG] = OG
end
end
end
end
end
end
end
return b.Config
end

function b.SaveSettings(alH)
if typeof(alH) == 'table' then
for aQi, aQj in next, alH do
b.Config[aQi] = aQj
end
end
if typeof(writefile) ~= 'function' or b.SettingsSaveScheduled then
return
end
b.SettingsSaveScheduled = true
task.delay(0.15, function()
b.SettingsSaveScheduled = false
alC()
local aQk, alI = pcall(am.JSONEncode, am, b.Config)
if aQk and typeof(alI) == 'string' then
pcall(writefile, b.SettingsPath, alI)
end
end)
end

local function aQl()
if typeof(writefile) ~= 'function' or b.CacheSaveScheduled then
return
end
b.CacheSaveScheduled = true
task.delay(1.0, function()
b.CacheSaveScheduled = false
alC()
local aQm, alJ = pcall(am.JSONEncode, am, b.Locale.AutoCache)
if aQm and typeof(alJ) == 'string' then
pcall(writefile, b.TranslateCachePath, alJ)
end
end)
end

local function aQn(pj)
if #pj < 2 or #pj > 500 then
return false
end
local Bl = pj:lower()
if Bl:match('^https?://') or Bl:match('discord%.gg/') or Bl:match('^rbx') or Bl:match('^[%d%s%p]+$') then
return false
end
if pj:match('<[^>]+>') or pj:find('\n', 1, true) then
return false
end
if not pj:match('[%a\128-\255]') then
return false
end
return true
end

local function aQo(OH)
local us = {}
local Bm = 1
while true do
local OI = string.find(OH, '\n', Bm, true)
if OI then
us[#us + 1] = bI(string.sub(OH, Bm, OI - 1))
Bm = OI + 1
else
us[#us + 1] = bI(string.sub(OH, Bm))
break
end
end
return us
end

local function aQp(aQq, aQr, aQs)
local aQt = 'https://api.mymemory.translated.net/get?q=' .. am:UrlEncode(aQq) .. '&langpair=' .. aQr .. '|' .. aQs
local alK = ek(aQt)
if not alK then
return nil
end
local aQu, Bn = pcall(am.JSONDecode, am, alK)
if aQu and typeof(Bn) == 'table' and tonumber(Bn.responseStatus) == 200 and typeof(Bn.responseData) == 'table' then
local Bo = Bn.responseData.translatedText
if typeof(Bo) == 'string' and Bo ~= '' and not Bo:upper():find('MYMEMORY WARNING') then
return bI(Bo)
end
end
return nil
end

local function aQv(aQw, aQx)
local aQy = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=vi&tl=' .. aQx .. '&dt=t&q=' .. am:UrlEncode(aQw)
local alL = ek(aQy)
if not alL then
return nil
end
local aQz, OJ = pcall(am.JSONDecode, am, alL)
if aQz and typeof(OJ) == 'table' and typeof(OJ[1]) == 'table' then
local OK = {}
for _, OL in ipairs(OJ[1]) do
if typeof(OL) == 'table' and typeof(OL[1]) == 'string' then
OK[#OK + 1] = OL[1]
end
end
local alM = table.concat(OK)
if alM ~= '' then
return bI(alM)
end
end
return nil
end

local function OM(alN, aQA, alO)
local ON = aQv(alN, alO)
if not ON then
ON = aQp(alN, aQA, alO)
end
return ON
end

local function aQB()
if b.Locale.FlushScheduled or #b.Locale.Queue == 0 or b.Locale.ActiveRequests > 0 then
return
end
b.Locale.FlushScheduled = true
task.delay(0.08, function()
b.Locale.FlushScheduled = false
if #b.Locale.Queue == 0 then
return
end
b.Locale.ActiveRequests += 1
task.spawn(function()
while #b.Locale.Queue > 0 do
local bD = table.remove(b.Locale.Queue, 1)
local jq = {bD}
local alP = #bD.text
for alQ = #b.Locale.Queue, 1, -1 do
local ut = b.Locale.Queue[alQ]
if ut.src == bD.src and ut.lang == bD.lang and (alP + #ut.text + 1) <= 320 and #jq < 10 then
table.remove(b.Locale.Queue, alQ)
jq[#jq + 1] = ut
alP += #ut.text + 1
end
end
local Bp = false
if #jq > 1 then
local alR = {}
for aQC, aQD in ipairs(jq) do
alR[aQC] = aQD.text
end
local alS = OM(table.concat(alR, '\n'), bD.src, bD.lang)
local pk = alS and aQo(alS)
if pk and #pk == #jq then
b.Locale.AutoCache[bD.lang] = b.Locale.AutoCache[bD.lang] or {}
for Bq, Br in ipairs(jq) do
b.Locale.AutoCache[bD.lang][Br.text] = pk[Bq] ~= '' and pk[Bq] or Br.text
b.Locale.Pending[Br.key] = nil
if pk[Bq] ~= '' and pk[Bq] ~= Br.text then
Bp = true
end
end
else
for _, fQ in ipairs(jq) do
local OO = OM(fQ.text, fQ.src, fQ.lang)
if OO then
b.Locale.AutoCache[fQ.lang] = b.Locale.AutoCache[fQ.lang] or {}
b.Locale.AutoCache[fQ.lang][fQ.text] = OO
if OO ~= fQ.text then
Bp = true
end
else
b.Locale.Cooldown[fQ.key] = tick() + 30
end
b.Locale.Pending[fQ.key] = nil
task.wait(0.15)
end
end
else
local OP = OM(bD.text, bD.src, bD.lang)
if OP then
b.Locale.AutoCache[bD.lang] = b.Locale.AutoCache[bD.lang] or {}
b.Locale.AutoCache[bD.lang][bD.text] = OP
if OP ~= bD.text then
Bp = true
end
else
b.Locale.Cooldown[bD.key] = tick() + 30
end
b.Locale.Pending[bD.key] = nil
end
if Bp then
aQb()
aQl()
end
if #b.Locale.Queue > 0 then
task.wait(0.18)
end
end
b.Locale.ActiveRequests -= 1
end)
end)
end

function b.TranslateRaw(cf)
if typeof(cf) ~= 'string' or cf == '' then
return cf
end
local lK = b.GetActiveLocale()
local OQ = b.Locale.Custom[lK]
if OQ and OQ[cf] ~= nil then
return OQ[cf]
end

if lK == 'vi' then
return cf
end
if not b.Locale.AutoTranslate then
return cf
end
local aQE = bI(cf):lower()
local OR = b.CommonLabels and b.CommonLabels[aQE]
if OR and OR[lK] ~= nil then
return OR[lK]
end
local OS = b.Locale.AutoCache[lK]
if OS and OS[cf] ~= nil then
return OS[cf]
end
if aQn(cf) then
local aQF = cf:match('[\128-\255]') ~= nil
if not aQF then
return cf
end
local Bs = lK .. '\0' .. cf
local alT = b.Locale.Cooldown[Bs]
if not b.Locale.Pending[Bs] and (not alT or tick() >= alT) then
b.Locale.Pending[Bs] = true
b.Locale.Queue[#b.Locale.Queue + 1] = {src = 'vi', lang = lK, text = cf, key = Bs}
aQB()
end
end
return cf
end

function b.BindLocale(lL, alU, Bt)
if typeof(lL) ~= 'Instance' and typeof(lL) ~= 'table' then
return lL
end
local Bu = b.Locale.Bindings[lL]
if not Bu then
Bu = {}
b.Locale.Bindings[lL] = Bu
end
Bu[alU] = Bt
local aQG = typeof(Bt) == 'function' and Bt(b.GetActiveLocale()) or b.Translate(Bt)
pcall(function()
lL[alU] = aQG
end)
return lL
end

function b.UpdateLocale()
local aQH = b.GetActiveLocale()
b.RefreshLocaleBindings()
b.Locale.Changed:Fire(aQH)
end

function b.SetAutoTranslate(aQI)
b.Locale.AutoTranslate = aQI ~= false
b.UpdateLocale()
end

function b.RegisterTranslations(alV, alW)
if typeof(alV) ~= 'string' or typeof(alW) ~= 'table' then
return
end
local alX = alV:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
local OT = alX:match('^([a-z]+)') or alX
b.Locale.Custom[OT] = b.Locale.Custom[OT] or {}
for alY, alZ in next, alW do
if typeof(alY) == 'string' and typeof(alZ) == 'string' then
b.Locale.Custom[OT][alY] = alZ
end
end
b.UpdateLocale()
end



b.VerifiedTick = true
b.AssetBaseUrl = ''
b.ImageMetaCache = {}
b.CustomIconCache = {}
b.IconNames = aI.icons
b.CustomIconAliases = {
['discord'] = {key = 'discord', colored = false},
['discord-logo'] = {key = 'discord', colored = false},
['roblox'] = {key = 'roblox', colored = false},
['roblox-logo'] = {key = 'roblox', colored = false},
['verified'] = {key = 'verified', colored = true},
['verified-badge'] = {key = 'verified', colored = true},
['official'] = {key = 'verified', colored = true},
['status-active'] = {key = 'status_active', colored = true},
['status-online'] = {key = 'status_active', colored = true},
['status-ok'] = {key = 'status_active', colored = true},
['status-failed'] = {key = 'status_failed', colored = true},
['status-error'] = {key = 'status_failed', colored = true},
['status-idle'] = {key = 'status_idle', colored = true},
['status-warn'] = {key = 'status_idle', colored = true},
['close'] = {key = 'x', colored = false},
['min'] = {key = 'minus', colored = false},
['max'] = {key = 'maximize-2', colored = false},
['restore'] = {key = 'minimize-2', colored = false},
['activity'] = {key = 'activity', colored = false},
['alert-triangle'] = {key = 'alert-triangle', colored = false},
['arrow-up-down'] = {key = 'arrow-up-down', colored = false},
['axe'] = {key = 'axe', colored = false},
['backpack'] = {key = 'backpack', colored = false},
['battery-charging'] = {key = 'battery-charging', colored = false},
['bell'] = {key = 'bell', colored = false},
['bone'] = {key = 'bone', colored = false},
['bot'] = {key = 'bot', colored = false},
['box'] = {key = 'box', colored = false},
['bug'] = {key = 'bug', colored = false},
['camera'] = {key = 'camera', colored = false},
['campfire'] = {key = 'campfire', colored = false},
['check-check'] = {key = 'check-check', colored = false},
['check-circle-2'] = {key = 'check-circle-2', colored = false},
['check'] = {key = 'check', colored = false},
['chevron-down'] = {key = 'chevron-down', colored = false},
['chevron-right'] = {key = 'chevron-right', colored = false},
['circle-check'] = {key = 'circle-check', colored = false},
['circle-help'] = {key = 'circle-help', colored = false},
['circle-x'] = {key = 'circle-x', colored = false},
['clock'] = {key = 'clock', colored = false},
['coins'] = {key = 'coins', colored = false},
['compass'] = {key = 'compass', colored = false},
['copy'] = {key = 'copy', colored = false},
['cpu'] = {key = 'cpu', colored = false},
['crosshair'] = {key = 'crosshair', colored = false},
['crown'] = {key = 'crown', colored = false},
['disc-3'] = {key = 'disc-3', colored = false},
['disc'] = {key = 'disc', colored = false},
['download'] = {key = 'download', colored = false},
['eye-off'] = {key = 'eye-off', colored = false},
['eye'] = {key = 'eye', colored = false},
['fast-forward'] = {key = 'fast-forward', colored = false},
['feather'] = {key = 'feather', colored = false},
['file-text'] = {key = 'file-text', colored = false},
['film'] = {key = 'film', colored = false},
['fish'] = {key = 'fish', colored = false},
['flame-kindling'] = {key = 'flame-kindling', colored = false},
['flame'] = {key = 'flame', colored = false},
['flashlight'] = {key = 'flashlight', colored = false},
['folder'] = {key = 'folder', colored = false},
['footprints'] = {key = 'footprints', colored = false},
['gamepad-2'] = {key = 'gamepad-2', colored = false},
['gauge'] = {key = 'gauge', colored = false},
['gem'] = {key = 'gem', colored = false},
['ghost'] = {key = 'ghost', colored = false},
['globe'] = {key = 'globe', colored = false},
['hammer'] = {key = 'hammer', colored = false},
['heart-handshake'] = {key = 'heart-handshake', colored = false},
['heart-pulse'] = {key = 'heart-pulse', colored = false},
['heart'] = {key = 'heart', colored = false},
['home'] = {key = 'home', colored = false},
['house'] = {key = 'house', colored = false},
['image'] = {key = 'image', colored = false},
['info'] = {key = 'info', colored = false},
['key'] = {key = 'key', colored = false},
['languages'] = {key = 'languages', colored = false},
['layers'] = {key = 'layers', colored = false},
['layout-grid'] = {key = 'layout-grid', colored = false},
['link'] = {key = 'link', colored = false},
['list'] = {key = 'list', colored = false},
['locate-fixed'] = {key = 'locate-fixed', colored = false},
['lock'] = {key = 'lock', colored = false},
['log-in'] = {key = 'log-in', colored = false},
['magnet'] = {key = 'magnet', colored = false},
['map-pin'] = {key = 'map-pin', colored = false},
['map'] = {key = 'map', colored = false},
['maximize-2'] = {key = 'maximize-2', colored = false},
['message-square'] = {key = 'message-square', colored = false},
['minimize-2'] = {key = 'minimize-2', colored = false},
['minus'] = {key = 'minus', colored = false},
['mountain'] = {key = 'mountain', colored = false},
['music-2'] = {key = 'music-2', colored = false},
['music'] = {key = 'music', colored = false},
['package'] = {key = 'package', colored = false},
['paintbrush'] = {key = 'paintbrush', colored = false},
['palette'] = {key = 'palette', colored = false},
['pause'] = {key = 'pause', colored = false},
['pickaxe'] = {key = 'pickaxe', colored = false},
['play'] = {key = 'play', colored = false},
['radar'] = {key = 'radar', colored = false},
['radio'] = {key = 'radio', colored = false},
['refresh-cw'] = {key = 'refresh-cw', colored = false},
['repeat'] = {key = 'repeat', colored = false},
['rotate-ccw'] = {key = 'rotate-ccw', colored = false},
['scan-eye'] = {key = 'scan-eye', colored = false},
['scroll-text'] = {key = 'scroll-text', colored = false},
['scroll'] = {key = 'scroll', colored = false},
['search'] = {key = 'search', colored = false},
['send'] = {key = 'send', colored = false},
['server'] = {key = 'server', colored = false},
['settings'] = {key = 'settings', colored = false},
['shield-alert'] = {key = 'shield-alert', colored = false},
['shield-check'] = {key = 'shield-check', colored = false},
['shield-off'] = {key = 'shield-off', colored = false},
['shield'] = {key = 'shield', colored = false},
['shopping-cart'] = {key = 'shopping-cart', colored = false},
['shuffle'] = {key = 'shuffle', colored = false},
['skull'] = {key = 'skull', colored = false},
['sliders-horizontal'] = {key = 'sliders-horizontal', colored = false},
['snowflake'] = {key = 'snowflake', colored = false},
['sparkles'] = {key = 'sparkles', colored = false},
['sprout'] = {key = 'sprout', colored = false},
['square'] = {key = 'square', colored = false},
['star'] = {key = 'star', colored = false},
['sun'] = {key = 'sun', colored = false},
['sword'] = {key = 'sword', colored = false},
['swords'] = {key = 'swords', colored = false},
['target'] = {key = 'target', colored = false},
['tent'] = {key = 'tent', colored = false},
['trash-2'] = {key = 'trash-2', colored = false},
['trash'] = {key = 'trash', colored = false},
['tree-pine'] = {key = 'tree-pine', colored = false},
['trees'] = {key = 'trees', colored = false},
['triangle-alert'] = {key = 'triangle-alert', colored = false},
['trophy'] = {key = 'trophy', colored = false},
['type'] = {key = 'type', colored = false},
['upload'] = {key = 'upload', colored = false},
['user-round'] = {key = 'user-round', colored = false},
['user'] = {key = 'user', colored = false},
['users'] = {key = 'users', colored = false},
['utensils'] = {key = 'utensils', colored = false},
['volume-2'] = {key = 'volume-2', colored = false},
['volume-x'] = {key = 'volume-x', colored = false},
['warehouse'] = {key = 'warehouse', colored = false},
['waves'] = {key = 'waves', colored = false},
['waypoints'] = {key = 'waypoints', colored = false},
['wifi'] = {key = 'wifi', colored = false},
['wrench'] = {key = 'wrench', colored = false},
['x-circle'] = {key = 'x-circle', colored = false},
['x'] = {key = 'x', colored = false},
['zap'] = {key = 'zap', colored = false},
['close'] = {key = 'x', colored = false},
['min'] = {key = 'minus', colored = false},
['max'] = {key = 'maximize-2', colored = false},
['restore'] = {key = 'minimize-2', colored = false},
}

function b.GetCustomIconAsset(aQJ)
local OU = tostring(aQJ or '')
local OV = OU:lower()
local Bv = b.CustomIconAliases[OV]
local jr = Bv and Bv.key or (b.IconNames[OU] and OU or (b.IconNames[OV] and OV or nil))
local Bw = Bv and Bv.colored == true or false
if not jr then
return nil, false
end
if b.CustomIconCache[jr] then
return b.CustomIconCache[jr], Bw
end
local Bx = uj()
if typeof(Bx) == 'function' and typeof(isfile) == 'function' then
local ama = aI.path('icons/' .. jr .. '.png')
if isfile(ama) then
local aQK, By = pcall(Bx, ama)
if aQK and typeof(By) == 'string' and By ~= '' then
b.CustomIconCache[jr] = By
return By, Bw
end
end
end
if typeof(b.AssetBaseUrl) == 'string' and b.AssetBaseUrl ~= '' and typeof(writefile) == 'function' and typeof(Bx) == 'function' then
local aQL = b.AssetBaseUrl:gsub('/+$', '') .. '/icons/' .. jr .. '.png'
local Bz = ek(aQL)
if Bz and #Bz >= 8 and string.sub(Bz, 1, 8) == '\137PNG\r\n\26\n' then
NS(aI.path('custom-icons'))
local amb = aI.path('custom-icons/' .. jr .. '.png')
if pcall(writefile, amb, Bz) then
local aQM, BA = pcall(Bx, amb)
if aQM and typeof(BA) == 'string' and BA ~= '' then
b.CustomIconCache[jr] = BA
return BA, Bw
end
end
end
end
return nil, Bw
end

function b.NormalizeRobloxAsset(aQN)
local hr = bI(aQN)
if hr == '' then
return nil
end
if hr:match('^rbxassetid://%d+$') or hr:match('^rbxthumb://') or hr:match('^rbxasset://') then
return hr
end
local OW = hr:match('^%d+$') or hr:match('rbxassetid://(%d+)') or hr:match('[?&]id=(%d+)') or hr:match('/asset/%?id=(%d+)')
if OW and OW ~= '0' then
return 'rbxassetid://' .. OW
end
return nil
end

function b.ResolveRobloxItemVisual(pl)
if typeof(pl) ~= 'Instance' then
return nil
end
local js = b.NormalizeRobloxAsset
local aQO = {'Icon', 'Image', 'TextureId', 'TextureID', 'Thumbnail', 'AssetId', 'IconId'}
for _, aQP in ipairs(aQO) do
local aQQ, amc = pcall(pl.GetAttribute, pl, aQP)
if aQQ and amc ~= nil then
local amd = js(amc)
if amd then
return amd
end
end
end
local function ame(cs)
if cs:IsA('Tool') then
return js(cs.TextureId)
elseif cs:IsA('Decal') or cs:IsA('Texture') then
return js(cs.Texture)
elseif cs:IsA('ImageLabel') or cs:IsA('ImageButton') then
return js(cs.Image)
elseif cs:IsA('SurfaceAppearance') then
return js(cs.ColorMap)
elseif cs:IsA('SpecialMesh') then
return js(cs.TextureId) or js(cs.MeshId)
elseif cs:IsA('MeshPart') then
return js(cs.TextureID)
end
return nil
end
local amf = ame(pl)
if amf then
return amf
end
local aQR, OX = pcall(pl.GetDescendants, pl)
if aQR and type(OX) == 'table' then
local aQS = math.min(#OX, 48)
for aQT = 1, aQS do
local amg = ame(OX[aQT])
if amg then
return amg
end
end
end
return nil
end

function b.ResolveRobloxHeadshot(aQU, amh)
local BB = tonumber(aQU)
if not BB or BB <= 0 then
return
end
task.spawn(function()
local aQV = game:GetService('Players')
local aQW, OY, aQX = pcall(function()
return aQV:GetUserThumbnailAsync(BB, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)
if aQW and typeof(OY) == 'string' and OY ~= '' then
amh(OY)
if aQX then
return
end
end
local ami = ek(string.format('https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false', BB))
if ami then
local aQY, BC = pcall(am.JSONDecode, am, ami)
local OZ = aQY and typeof(BC) == 'table' and typeof(BC.data) == 'table' and BC.data[1] and BC.data[1].imageUrl
if typeof(OZ) == 'string' and OZ ~= '' then
amh(OZ)
end
end
end)
end

function b.ResolveStatusInfo(uu)
if typeof(uu) == 'Color3' then
return uu, nil
end
local ct = tostring(uu or ''):lower()
if uu == true or ct == 'active' or ct == 'online' or ct == 'ok' or ct == 'success' or ct == 'running' then
return Color3.fromRGB(35, 165, 90), 'status-active'
elseif uu == false or ct == 'failed' or ct == 'error' or ct == 'fail' or ct == 'dnd' then
return Color3.fromRGB(242, 63, 67), 'status-failed'
elseif ct == 'idle' or ct == 'warn' or ct == 'warning' or ct == 'waiting' then
return Color3.fromRGB(240, 178, 50), 'status-idle'
elseif ct == 'offline' or ct == 'none' then
return Color3.fromRGB(128, 132, 142), nil
end
return nil, nil
end

function b.SetVerifiedBadge(em, aQZ, aRa)
if typeof(em) ~= 'Instance' then
return nil
end
local en = em:FindFirstChild('_RezVerifiedBadge')
if not aQZ then
if en then
en.Visible = false
end
return en
end
local hs = tonumber(aRa) or 15
if not en then
local amj = b.GetCustomIconAsset('verified')
if amj then
en = b.New('ImageLabel', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(hs, hs),
BackgroundTransparency = 1,
Image = amj,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = em.ZIndex + 2,
Parent = em
})
else
en = b.New('Frame', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(hs, hs),
BackgroundColor3 = Color3.fromRGB(29, 155, 240),
ZIndex = em.ZIndex + 2,
Parent = em
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
b.New('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = '✓',
TextSize = math.max(9, hs - 4),
TextColor3 = Color3.new(1, 1, 1),
ZIndex = em.ZIndex + 3
})
})
end
local function Pa()
if not en or not en.Parent or not en.Visible then
return
end
local Pb = em.TextBounds
local Pc = em.AbsoluteSize
local aRb = math.min(math.ceil(Pb.X) + 5, math.max(0, math.floor(Pc.X) - hs))
local aRc = math.max(hs, math.min(math.ceil(Pb.Y > 0 and Pb.Y or em.TextSize), math.ceil(Pc.Y > 0 and Pc.Y or hs)))
local aRd = math.max(0, math.floor((aRc - hs) / 2))
en.Position = UDim2.fromOffset(aRb, aRd)
end
b.AddSignal(em:GetPropertyChangedSignal('TextBounds'), Pa)
b.AddSignal(em:GetPropertyChangedSignal('AbsoluteSize'), Pa)
task.defer(Pa)
else
en.Visible = true
end
return en
end

function b.InspectImageBytes(aZ)
if typeof(aZ) ~= 'string' or #aZ < 24 then
return nil
end
if string.sub(aZ, 1, 8) == '\137PNG\r\n\26\n' then
local amk, aRe, aRf, aRg, aRh, aRi, aRj, aml, _, amm = string.byte(aZ, 17, 26)
if amk and aml then
local amn = ((amk * 256 + aRe) * 256 + aRf) * 256 + aRg
local amo = ((aRh * 256 + aRi) * 256 + aRj) * 256 + aml
local aRk = (amm == 4 or amm == 6) or (string.find(aZ, 'tRNS', 1, true) ~= nil)
if amn > 0 and amo > 0 then
return {width = amn, height = amo, hasAlpha = aRk, format = 'png'}
end
end
elseif string.sub(aZ, 1, 4) == 'RIFF' and string.sub(aZ, 9, 12) == 'WEBP' and #aZ >= 30 then
local Pd = string.sub(aZ, 13, 16)
if Pd == 'VP8X' then
local aRl = string.byte(aZ, 21) or 0
local amp, aRm, aRn, aRo, aRp, amq = string.byte(aZ, 25, 30)
if amp and amq then
local aRq = 1 + amp + aRm * 256 + aRn * 65536
local aRr = 1 + aRo + aRp * 256 + amq * 65536
local aRs = (math.floor(aRl / 16) % 2) == 1
return {width = aRq, height = aRr, hasAlpha = aRs, format = 'webp'}
end
elseif Pd == 'VP8L' and #aZ >= 25 then
local amr, aRt, aRu, ams = string.byte(aZ, 22, 25)
if amr and ams then
local Pe = amr + aRt * 256 + aRu * 65536 + ams * 16777216
local aRv = (Pe % 16384) + 1
local aRw = (math.floor(Pe / 16384) % 16384) + 1
local aRx = (math.floor(Pe / 268435456) % 2) == 1
return {width = aRv, height = aRw, hasAlpha = aRx, format = 'webp'}
end
elseif Pd == 'VP8 ' and #aZ >= 30 then
local amt, aRy, aRz, amu = string.byte(aZ, 27, 30)
if amt and amu then
local aRA = (amt + aRy * 256) % 16384
local aRB = (aRz + amu * 256) % 16384
return {width = aRA, height = aRB, hasAlpha = false, format = 'webp'}
end
end
elseif string.sub(aZ, 1, 2) == '\255\216' then
local eo = 3
local amv = #aZ
while eo + 8 <= amv do
if string.byte(aZ, eo) ~= 255 then
eo += 1
else
local jt = string.byte(aZ, eo + 1)
while jt == 255 and eo + 2 <= amv do
eo += 1
jt = string.byte(aZ, eo + 1)
end
if not jt or jt == 217 or jt == 218 then
break
end
if jt == 192 or jt == 193 or jt == 194 then
local amw, aRC, aRD, amx = string.byte(aZ, eo + 5, eo + 8)
if amw and amx then
local amy = amw * 256 + aRC
local amz = aRD * 256 + amx
if amz > 0 and amy > 0 then
return {width = amz, height = amy, hasAlpha = false, format = 'jpg'}
end
end
break
end
local amA, amB = string.byte(aZ, eo + 2, eo + 3)
if not amA or not amB then
break
end
local amC = amA * 256 + amB
if amC < 2 then
break
end
eo += 2 + amC
end
end
end
return nil
end

function b.InspectImageSourceMeta(aRE)
local pm = bI(aRE)
if pm == '' then
return nil
end
if b.ImageMetaCache[pm] then
return b.ImageMetaCache[pm]
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(pm) then
local aRF, amD = pcall(readfile, pm)
if aRF and typeof(amD) == 'string' then
local Pf = b.InspectImageBytes(amD)
if Pf then
b.ImageMetaCache[pm] = Pf
return Pf
end
end
end
return nil
end

function b.FindCompanionCutoutPath(aRG)
local amE = bI(aRG)
if amE == '' or typeof(isfile) ~= 'function' then
return nil
end
local pn = amE:gsub('%.[^%./\\]+$', '')
for _, amF in ipairs({
pn .. '_cutout.webp',
pn .. '_cutout.png',
'Rez/img_cache/' .. (pn:match('([^/\\]+)$') or pn) .. '_cutout.webp',
'Rez/img_cache/' .. (pn:match('([^/\\]+)$') or pn) .. '_cutout.png'
}) do
if isfile(amF) then
return amF
end
end
return nil
end

function b.FindCompanionAtlasPath(aRH)
local amG = bI(aRH)
if amG == '' or typeof(isfile) ~= 'function' then
return nil
end
local BD = amG:gsub('%.[^%./\\]+$', ''):gsub('_cutout$', '')
local amH = BD:match('([^/\\]+)$') or BD
for _, amI in ipairs({
BD .. '_anim_atlas.webp',
BD .. '_anim_atlas.png',
'Rez/img_cache/' .. amH .. '_anim_atlas.webp',
'Rez/img_cache/' .. amH .. '_anim_atlas.png'
}) do
if isfile(amI) then
return amI
end
end
return nil
end




function b.BindSmartPopoutLayout(uv, aA, aP, q)
local BE = hk(hl.Modules.Layout).IsMobile
local fa = typeof(aA) == 'Instance' and typeof(aP) == 'Instance'
local po = false
local amJ, amK = -1, -1
local function Pg(aRI, aRJ, aRK, uw, Ph, aRL)
if q.AmbientImage and typeof(q.AmbientImage) == 'Instance' then
if Ph and Ph ~= '' then
q.AmbientImage.Image = Ph
end
local amL = tonumber(aRL) or (uw and 48 or 0)
q.AmbientImage.Visible = amL > 1
q.AmbientImage.ImageTransparency = math.clamp(1 - (amL / 48) * 0.72, 0.28, 1)
end
if q.StageMaskGrad and typeof(q.StageMaskGrad) == 'Instance' then
q.StageMaskGrad.Enabled = uw
end
if q.PopMaskGrad and typeof(q.PopMaskGrad) == 'Instance' then
q.PopMaskGrad.Enabled = uw
end
if typeof(q.BodyPool) == 'table' then
for _, Pi in ipairs(q.BodyPool) do
if Pi.grad and typeof(Pi.grad) == 'Instance' then
Pi.grad.Enabled = uw
end
end
end
if typeof(q.PopoutPool) == 'table' then
for _, Pj in ipairs(q.PopoutPool) do
if Pj.grad and typeof(Pj.grad) == 'Instance' then
Pj.grad.Enabled = uw
end
end
end
if fa and aA and aA.Parent then
aA.Position = UDim2.fromOffset(aRJ, 0)
aA.Size = UDim2.fromOffset(aRI, aRK)
end
end

local function Pk()
if po or not uv or not uv.Parent or not aP or not aP.Parent then
return
end
local bl = uv.AbsoluteSize.X
if bl <= 4 then
return
end
local Pl = (q.ScrollFrame and q.ScrollFrame.AbsoluteSize and q.ScrollFrame.AbsoluteSize.Y > 100)
and q.ScrollFrame.AbsoluteSize.Y or 420
if fa and math.abs(bl - amJ) < 0.25 and math.abs(Pl - amK) < 0.25 and q.ForceRecompute ~= true then
return
end
po = true
q.ForceRecompute = nil
amJ, amK = bl, Pl

if q.IsLoopScene then
local amM = q.BannerMeta
local Pm = math.floor(bl * amM.height / amM.width + .5)
q.ComputedBannerHeight, q.ComputedPopoutHeight = Pm, 0
aA.Size = UDim2.fromScale(1,1)
aA.ScaleType = Enum.ScaleType.Fit
if q.HeaderWrap then q.HeaderWrap.Size = UDim2.new(1,0,0,Pm) end
if q.OnMetricsUpdated then q.OnMetricsUpdated(Pm,0,0) end
po = false
return
end
local pp = q.PopoutMeta or b.InspectImageSourceMeta(q.PopoutRaw or '')
local aw = q.BannerMeta or b.InspectImageSourceMeta(q.BannerRaw or '')
if not aw and q.BackgroundFallback then aw = b.InspectImageSourceMeta(q.BackgroundFallback) end
local amN = math.max(1, tonumber(q.AtlasCols) or 1)
local amO = math.max(1, tonumber(q.AtlasRows) or 1)

local ju = (pp and pp.width) and (pp.width / amN) or nil
local fb = (pp and pp.height) and (pp.height / amO) or nil
local pq = tonumber(q.AtlasSceneWidth) or ju or (aw and aw.width)
local ux = tonumber(q.AtlasSceneHeight) or fb or (aw and aw.height)

local aQ = tonumber(q.BannerHeight) or 0
local ht = tonumber(q.PopoutHeight) or 0

if q.AutoBannerHeight then
local amP = tonumber(q.BannerAspect) or 0.405
if pq and ux and pq > 0 then
local aRM = ux / pq
amP = math.clamp(aRM * 0.68, 0.34, 0.44)
end
local aRN = BE and 182 or math.clamp(math.floor(Pl * 0.44 + 0.5), 210, 340)
local aRO = math.max(1, math.floor(bl * amP + 0.5))
aQ = math.clamp(aRO, BE and 136 or 182, aRN)
q.ComputedBannerHeight = aQ
elseif aQ > 0 and q.FixedBannerHeight ~= true then
local amQ = aQ
aQ = math.clamp(math.floor(bl * 0.22 + 0.5), amQ, math.min(math.floor(amQ * 1.85), 228))
q.ComputedBannerHeight = aQ
elseif aQ <= 0 then
aQ = uv.AbsoluteSize.Y
end

if aA and aA.Parent then
if q.HeaderWrap and q.HeaderWrap.Parent then
q.HeaderWrap.Size = UDim2.new(1, 0, 0, aQ)
elseif aA.Parent:IsA('Frame') and aA.Parent.Name == 'BannerHeader' then
aA.Parent.Size = UDim2.new(1, 0, 0, aQ)
end
end

local amR = (q.PopoutRaw and q.PopoutRaw ~= '') or (q.AtlasPages ~= nil)
if amR and (q.AutoPopoutHeight or ht <= 0) then
ht = math.clamp(math.floor(aQ * 0.145 + 0.5), BE and 22 or 26, BE and 32 or 40)
end
q.ComputedPopoutHeight = ht

if q.OnMetricsUpdated then
q.OnMetricsUpdated(aQ, ht)
end

local jv = aQ + ht
local aRP = (q.Animated and (not fa or not q.PureAtlas)) and 0.036 or 0


if aA and q.BannerRaw and q.BannerRaw ~= '' and q.PopoutMode ~= 'Standalone' and pq and ux and pq > 0 and ux > 0 then
local fc, ep = pq, ux
local aRQ = fc / ep
local aRR = aRQ * 1.15
local hu = fa and math.min(bl, math.floor(jv * aRR + 0.5)) or bl
local BF = math.floor((bl - hu) * 0.5 + 0.5)
local aRS = fa and ((bl - hu) > 6) or false
q.StageX = BF

local uy = math.max(hu / fc, jv / ep) * (1 + aRP)
local uz = hu / uy
local amS = jv / uy
local aRT = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aRU = math.clamp(tonumber(q.FocusY) or 0.0, 0, 1)
local Pn = math.clamp((fc - uz) * aRT, 0, math.max(0, fc - uz))
local BG = math.clamp((ep - amS) * aRU, 0, math.max(0, ep - amS))

local aRV = tonumber(q.AtlasCol) or 0
local aRW = tonumber(q.AtlasRow) or 0
local aRX = aRV * fc
local aRY = aRW * (fb or ep)
local BH = q.AtlasHeaderOnly and ht or jv
local amT = math.min(BH / uy, math.max(0, (fb or ep) - BG))

aP.AnchorPoint = Vector2.new(0, 0)
if not q.UseOverlaySync then
aP.Position = UDim2.fromOffset(BF, 0)
end
aP.Size = q.UseOverlaySync and UDim2.fromOffset(hu, BH)
or (fa and UDim2.fromOffset(hu, BH) or UDim2.new(1, 0, 0, BH))
aP.ScaleType = Enum.ScaleType.Stretch
aP.ImageRectOffset = Vector2.new(aRX + Pn, aRY + BG)
aP.ImageRectSize = Vector2.new(uz, amT)

local BI = (aw and aw.width) and (aw.width / fc) or 1
local BJ = (aw and aw.height) and (aw.height / ep) or 1
local BK = uz * BI
local BL = (aQ / uy) * BJ
local uA = Pn * BI
local uB = (BG + (ht / uy)) * BJ
aA.ScaleType = Enum.ScaleType.Stretch
aA.ImageRectOffset = Vector2.new(uA, uB)
aA.ImageRectSize = Vector2.new(BK, BL)
Pg(hu, BF, aQ, aRS, fa and aA.Image or nil, bl - hu)


if fa then
local bjT = math.max(1, tonumber(q.BodyAtlasCols) or 2)
local uC = nil
if typeof(q.PopoutPool) == 'table' then
for _, Po in ipairs(q.PopoutPool) do
if Po.label and Po.label.ImageTransparency < 0.99 then
uC = Po
break
end
end
end
if uC and uC.label then
uC.label.ImageRectOffset = aP.ImageRectOffset
uC.label.ImageRectSize = aP.ImageRectSize
end
if typeof(q.BodyPool) == 'table' then
for _, jw in ipairs(q.BodyPool) do
if jw.label and jw.label.ImageTransparency < 0.99 then
if jw.label.ZIndex >= 3 then
local amU = jw.label.ImageRectOffset
local aRZ = math.floor(amU.X / fc) * fc
local aSa = math.floor(amU.Y / ep) * ep
jw.label.ImageRectOffset = Vector2.new(aRZ + (uA / BI), aSa + (uB / BJ))
jw.label.ImageRectSize = Vector2.new(BK / BI, BL / BJ)
else
jw.label.ImageTransparency = 1
jw.label.ZIndex = 1
end
end
end
end
end
q.MetricsDirty = true

q.Metrics = {
mode = 'SceneSync',
cardW = bl, stageW = hu, stageX = BF, cardH = aQ, popTop = ht, totalH = jv,
fgCellW = ju or fc, fgCellH = fb or ep,
fgRectX = Pn, fgRectY = BG, fgVisW = uz, fgVisH = amT,
bgW = aw and aw.width or fc, bgH = aw and aw.height or ep,
bgRectX = uA, bgRectY = uB, bgVisW = BK, bgVisH = BL,
maxBgPanX = math.max(0, (aw and aw.width or fc) - BK - uA),
minBgPanX = math.max(0, uA),
maxBgPanY = math.max(0, (aw and aw.height or ep) - BL - uB),
minBgPanY = math.max(0, uB)
}
po = false
return
end


if not amR and aw and aw.width and aw.width > 0 and aw.height and aw.height > 0 then
local uD, uE = aw.width, aw.height
local aSb = math.max(2.1, (uD / uE) * 1.32)
local lM = fa and math.min(bl, math.floor(aQ * aSb + 0.5)) or bl
local amV = math.floor((bl - lM) * 0.5 + 0.5)
local aSc = fa and ((bl - lM) > 6) or false
q.StageX = amV

local amW = math.max(lM / uD, aQ / uE)
local Pp = lM / amW
local Pq = aQ / amW
local aSd = math.clamp(tonumber(q.FocusY) or 0.18, 0, 1)
local aSe = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aSf = math.clamp((uD - Pp) * aSe, 0, math.max(0, uD - Pp))
local aSg = math.clamp((uE - Pq) * aSd, 0, math.max(0, uE - Pq))

aA.ScaleType = Enum.ScaleType.Stretch
aA.ImageRectOffset = Vector2.new(aSf, aSg)
aA.ImageRectSize = Vector2.new(Pp, Pq)
Pg(lM, amV, aQ, aSc, fa and aA.Image or nil, bl - lM)
q.Metrics = { mode = 'StaticStage', cardW = bl, stageW = lM, cardH = aQ, bgW = uD, bgH = uE }
po = false
return
end

Pg(bl, 0, aQ, false, nil, 0)
if aA and aA.Parent and not (q.BodyPool ~= nil) then
aA.ScaleType = Enum.ScaleType.Crop
aA.ImageRectOffset = Vector2.zero
aA.ImageRectSize = Vector2.zero
end
q.StageX = 0


if ju and fb and (amN > 1 or amO > 1) then
local aSh = tonumber(q.AtlasCol) or 0
local aSi = tonumber(q.AtlasRow) or 0
aP.ImageRectOffset = Vector2.new(aSh * ju, aSi * fb)
aP.ImageRectSize = Vector2.new(ju, fb)
else
aP.ImageRectOffset = Vector2.zero
aP.ImageRectSize = Vector2.zero
end
local aSj = (ju and fb and fb > 0) and (ju / fb) or 0.88
local aSk = math.clamp(math.floor(jv * aSj + 0.5), 48, math.floor(bl * 0.65))
local amX = tostring(q.Side or 'Right'):lower()
aP.ScaleType = Enum.ScaleType.Fit
aP.Size = UDim2.fromOffset(aSk, jv)
if not q.UseOverlaySync then
if amX == 'left' then
aP.AnchorPoint = Vector2.new(0, 0)
aP.Position = UDim2.fromOffset(6, 0)
elseif amX == 'center' then
aP.AnchorPoint = Vector2.new(0.5, 0)
aP.Position = UDim2.new(0.5, 0, 0, 0)
else
aP.AnchorPoint = Vector2.new(1, 0)
aP.Position = UDim2.new(1, -6, 0, 0)
end
end
q.Metrics = {
mode = 'Standalone',
cardW = bl, cardH = aQ, popTop = ht, totalH = jv,
fgCellW = ju or 0, fgCellH = fb or 0
}
po = false
end
b.AddSignal(uv:GetPropertyChangedSignal('AbsoluteSize'), Pk)
task.defer(Pk)
return Pk
end

function b.CreateStatusBarsController(aSl, aSm)
local jx = hk(hl.Modules.Layout).IsMobile
local BM = b.New('Frame', {
Name = 'StatusBarsHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = aSm or 3,
Parent = aSl
}, {
b.New('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, jx and 5 or 7)
})
})
local lN = {}
local amY = {Frame = BM, Rows = lN}

function amY:SetBars(BN)
if typeof(BN) ~= 'table' or #BN == 0 then
BM.Visible = false
return
end
BM.Visible = true
local amZ = #BN
for uF = 1, amZ do
local eq = BN[uF]
local dD = lN[uF]
if not dD then
local Pr = b.New('Frame', {
Name = 'BarRow_' .. uF,
Size = UDim2.new(1, 0, 0, jx and 22 or 25),
BackgroundTransparency = 1,
LayoutOrder = uF,
Parent = BM
})
local Ps = b.New('Frame', {
Size = UDim2.new(1, 0, 0, jx and 13 or 14),
BackgroundTransparency = 1,
Parent = Pr
})
local aSn = b.New('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = Color3.fromRGB(77, 144, 190),
Parent = Ps
}, {b.New('UICorner', {CornerRadius = UDim.new(1, 0)})})
local ana = b.BindFont(b.New('TextLabel', {
Position = UDim2.fromOffset(11, 0),
Size = UDim2.new(0.58, -11, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = '',
TextSize = jx and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = Ps,
ThemeTag = {TextColor3 = 'Text'}
}), jx and 10 or 11, {minCap = 9, maxCap = 16})
local aSo = b.BindFont(b.New('TextLabel', {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.fromScale(1, 0),
Size = UDim2.new(0.42, 0, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = '',
TextSize = jx and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = Ps,
ThemeTag = {TextColor3 = 'SubText'}
}), jx and 10 or 11, {minCap = 9, maxCap = 16})
local aSp = jx and 6 or 7
local aSq = b.New('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, aSp),
BackgroundColor3 = Color3.fromRGB(22, 25, 32),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = Pr
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
b.New('UIStroke', {Transparency = 0.55, Thickness = 1, ThemeTag = {Color = 'InElementBorder'}})
})
local anb = b.New('UIGradient', {
Rotation = 0,
Color = ColorSequence.new(Color3.fromRGB(77, 144, 190), Color3.fromRGB(115, 185, 235))
})
local aSr = b.New('Frame', {
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
Parent = aSq
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
anb
})
dD = {Frame = Pr, Dot = aSn, Label = ana, ValueLabel = aSo, Fill = aSr, Grad = anb, RawLabel = ''}
b.BindLocale(ana, 'Text', function()
return b.TranslateRaw(dD.RawLabel)
end)
lN[uF] = dD
end
dD.Frame.Visible = true
local anc = tonumber(eq.Value) or 0
local ane = math.max(0.0001, tonumber(eq.Max) or 100)
local anf = eq.Percent ~= nil and math.clamp(tonumber(eq.Percent) or 0, 0, 1) or math.clamp(anc / ane, 0, 1)
local Pt = typeof(eq.Color) == 'Color3' and eq.Color or Color3.fromRGB(77, 144, 190)
local aSs = typeof(eq.Gradient) == 'Color3' and eq.Gradient or Pt:Lerp(Color3.new(1, 1, 1), 0.22)
dD.RawLabel = tostring(eq.Label or eq.Title or '')
dD.Label.Text = b.TranslateRaw(dD.RawLabel)
if eq.ValueText ~= nil then
dD.ValueLabel.Text = b.TranslateRaw(tostring(eq.ValueText))
else
dD.ValueLabel.Text = string.format('%d / %d (%d%%)', math.floor(anc + 0.5), math.floor(ane + 0.5), math.floor(anf * 100 + 0.5))
end
dD.Dot.BackgroundColor3 = Pt
dD.Grad.Color = ColorSequence.new(Pt, aSs)
AJ:Create(dD.Fill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Size = UDim2.fromScale(anf, 1)
}):Play()
end
for Pu = amZ + 1, #lN do
if lN[Pu] and lN[Pu].Frame then
lN[Pu].Frame.Visible = false
end
end
end
return amY
end

return b
end)()
end,




[29] = function()
local bjU, aSt, aSu = g(29)
return (function(...)
local Pv
local function aSv()
if not Pv then
pcall(function() Pv = aSu(aSt.Parent.Creator) end)
end
return Pv
end
return {
SetIcon = function(uG, fd, pr)
if typeof(fd) ~= 'Instance' or typeof(pr) ~= 'string' or pr == '' then
return nil
end
local hv = aSv()
if hv and hv.GetCustomIconAsset then
local BO, Pw = hv.GetCustomIconAsset(pr)
if not BO then
local Px = uG[pr] or uG[pr:lower()]
if typeof(Px) == 'table' and Px.Custom then
BO, Pw = hv.GetCustomIconAsset(Px.Custom)
else
local ang, Py = math.huge, nil
local anh = pr:lower()
for uH in next, uG do
if uH ~= 'SetIcon' and typeof(uG[uH]) == 'table' then
local ani = uH:lower()
local BP, BQ, jy = #ani, #anh, {}
for anj = 0, BP do jy[anj] = {[0] = anj} end
for ank = 0, BQ do jy[0][ank] = ank end
for ps = 1, BP do
for pt = 1, BQ do
local aSw = (ani:sub(ps, ps) == anh:sub(pt, pt)) and 0 or 1
jy[ps][pt] = math.min(jy[ps - 1][pt] + 1, jy[ps][pt - 1] + 1, jy[ps - 1][pt - 1] + aSw)
end
end
if jy[BP][BQ] < ang then
ang = jy[BP][BQ]
Py = uG[uH].Custom or uH
end
end
end
if Py then
BO, Pw = hv.GetCustomIconAsset(Py)
end
end
end
fd.ImageRectOffset = Vector2.zero
fd.ImageRectSize = Vector2.zero
fd.Image = BO or ''
if Pw then
if hv.Registry and hv.Registry[fd] and hv.Registry[fd].Properties then
hv.Registry[fd].Properties.ImageColor3 = nil
end
fd.ImageColor3 = Color3.new(1, 1, 1)
end
return nil
end
fd.ImageRectOffset = Vector2.zero
fd.ImageRectSize = Vector2.zero
fd.Image = ''
return nil
end,
['Close'] = {Custom = 'x', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['Min'] = {Custom = 'minus', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['Max'] = {Custom = 'maximize-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['Restore'] = {Custom = 'minimize-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['activity'] = {Custom = 'activity', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['alert-triangle'] = {Custom = 'alert-triangle', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['arrow-up-down'] = {Custom = 'arrow-up-down', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['axe'] = {Custom = 'axe', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['backpack'] = {Custom = 'backpack', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['battery-charging'] = {Custom = 'battery-charging', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['bell'] = {Custom = 'bell', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['bone'] = {Custom = 'bone', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['bot'] = {Custom = 'bot', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['box'] = {Custom = 'box', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['bug'] = {Custom = 'bug', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['camera'] = {Custom = 'camera', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['campfire'] = {Custom = 'campfire', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['check-check'] = {Custom = 'check-check', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['check-circle-2'] = {Custom = 'check-circle-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['check'] = {Custom = 'check', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['chevron-down'] = {Custom = 'chevron-down', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['chevron-right'] = {Custom = 'chevron-right', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['circle-check'] = {Custom = 'circle-check', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['circle-help'] = {Custom = 'circle-help', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['circle-x'] = {Custom = 'circle-x', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['clock'] = {Custom = 'clock', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['coins'] = {Custom = 'coins', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['compass'] = {Custom = 'compass', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['copy'] = {Custom = 'copy', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['cpu'] = {Custom = 'cpu', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['crosshair'] = {Custom = 'crosshair', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['crown'] = {Custom = 'crown', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['disc-3'] = {Custom = 'disc-3', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['disc'] = {Custom = 'disc', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['discord'] = {Custom = 'discord', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['download'] = {Custom = 'download', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['eye-off'] = {Custom = 'eye-off', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['eye'] = {Custom = 'eye', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['fast-forward'] = {Custom = 'fast-forward', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['feather'] = {Custom = 'feather', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['file-text'] = {Custom = 'file-text', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['film'] = {Custom = 'film', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['fish'] = {Custom = 'fish', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['flame-kindling'] = {Custom = 'flame-kindling', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['flame'] = {Custom = 'flame', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['flashlight'] = {Custom = 'flashlight', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['folder'] = {Custom = 'folder', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['footprints'] = {Custom = 'footprints', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['gamepad-2'] = {Custom = 'gamepad-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['gauge'] = {Custom = 'gauge', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['gem'] = {Custom = 'gem', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['ghost'] = {Custom = 'ghost', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['globe'] = {Custom = 'globe', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['hammer'] = {Custom = 'hammer', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['heart-handshake'] = {Custom = 'heart-handshake', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['heart-pulse'] = {Custom = 'heart-pulse', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['heart'] = {Custom = 'heart', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['home'] = {Custom = 'home', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['house'] = {Custom = 'house', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['image'] = {Custom = 'image', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['info'] = {Custom = 'info', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['key'] = {Custom = 'key', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['languages'] = {Custom = 'languages', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['layers'] = {Custom = 'layers', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['layout-grid'] = {Custom = 'layout-grid', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['link'] = {Custom = 'link', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['list'] = {Custom = 'list', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['locate-fixed'] = {Custom = 'locate-fixed', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['lock'] = {Custom = 'lock', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['log-in'] = {Custom = 'log-in', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['magnet'] = {Custom = 'magnet', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['map-pin'] = {Custom = 'map-pin', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['map'] = {Custom = 'map', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['maximize-2'] = {Custom = 'maximize-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['message-square'] = {Custom = 'message-square', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['minimize-2'] = {Custom = 'minimize-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['minus'] = {Custom = 'minus', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['mountain'] = {Custom = 'mountain', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['music-2'] = {Custom = 'music-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['music'] = {Custom = 'music', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['package'] = {Custom = 'package', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['paintbrush'] = {Custom = 'paintbrush', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['palette'] = {Custom = 'palette', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['pause'] = {Custom = 'pause', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['pickaxe'] = {Custom = 'pickaxe', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['play'] = {Custom = 'play', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['radar'] = {Custom = 'radar', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['radio'] = {Custom = 'radio', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['refresh-cw'] = {Custom = 'refresh-cw', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['repeat'] = {Custom = 'repeat', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['roblox'] = {Custom = 'roblox', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['rotate-ccw'] = {Custom = 'rotate-ccw', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['scan-eye'] = {Custom = 'scan-eye', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['scroll-text'] = {Custom = 'scroll-text', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['scroll'] = {Custom = 'scroll', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['search'] = {Custom = 'search', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['send'] = {Custom = 'send', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['server'] = {Custom = 'server', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['settings'] = {Custom = 'settings', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['shield-alert'] = {Custom = 'shield-alert', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['shield-check'] = {Custom = 'shield-check', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['shield-off'] = {Custom = 'shield-off', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['shield'] = {Custom = 'shield', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['shopping-cart'] = {Custom = 'shopping-cart', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['shuffle'] = {Custom = 'shuffle', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['skull'] = {Custom = 'skull', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['sliders-horizontal'] = {Custom = 'sliders-horizontal', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['snowflake'] = {Custom = 'snowflake', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['sparkles'] = {Custom = 'sparkles', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['sprout'] = {Custom = 'sprout', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['square'] = {Custom = 'square', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['star'] = {Custom = 'star', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['status_active'] = {Custom = 'status_active', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['status_failed'] = {Custom = 'status_failed', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['status_idle'] = {Custom = 'status_idle', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['sun'] = {Custom = 'sun', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['sword'] = {Custom = 'sword', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['swords'] = {Custom = 'swords', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['target'] = {Custom = 'target', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['tent'] = {Custom = 'tent', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['trash-2'] = {Custom = 'trash-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['trash'] = {Custom = 'trash', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['tree-pine'] = {Custom = 'tree-pine', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['trees'] = {Custom = 'trees', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['triangle-alert'] = {Custom = 'triangle-alert', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['trophy'] = {Custom = 'trophy', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['type'] = {Custom = 'type', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['upload'] = {Custom = 'upload', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['user-round'] = {Custom = 'user-round', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['user'] = {Custom = 'user', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['users'] = {Custom = 'users', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['utensils'] = {Custom = 'utensils', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['verified'] = {Custom = 'verified', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['volume-2'] = {Custom = 'volume-2', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['volume-x'] = {Custom = 'volume-x', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['warehouse'] = {Custom = 'warehouse', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['waves'] = {Custom = 'waves', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['waypoints'] = {Custom = 'waypoints', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['wifi'] = {Custom = 'wifi', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['wrench'] = {Custom = 'wrench', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['x-circle'] = {Custom = 'x-circle', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['x'] = {Custom = 'x', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
['zap'] = {Custom = 'zap', Image = '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero},
}
end)()
end,




[30] = function()
g(30)
return (function(...)
local anl = game:GetService'UserInputService'
local aSx = game:GetService'Workspace'

local function Pz()
local uI = aSx.CurrentCamera
if uI and uI.ViewportSize and uI.ViewportSize.X > 0 and uI.ViewportSize.Y > 0 then
return uI.ViewportSize
end
return Vector2.new(1920, 1080)
end

local function anm()
local aSy = Pz()
return (anl.TouchEnabled and not anl.KeyboardEnabled) or aSy.Y < 520
end

local cu = anm()

local function aSz(uJ, ann)
local er = Pz()
local ano = typeof(ann) == 'Vector2' and ann or Vector2.new(cu and 320 or 470, cu and 240 or 380)
local uK, uL
if typeof(uJ) == 'UDim2' then
uK = (uJ.X.Scale * er.X) + uJ.X.Offset
uL = (uJ.Y.Scale * er.Y) + uJ.Y.Offset
else
uK = cu and math.clamp(er.X * 0.78, 320, 620) or 470
uL = cu and math.clamp(er.Y * 0.88, 260, 420) or 380
end
if uK <= 0 then
uK = cu and math.clamp(er.X * 0.78, 320, 620) or 470
end
if uL <= 0 then
uL = cu and math.clamp(er.Y * 0.88, 260, 420) or 380
end
local aSA = math.max(260, er.X - 16)
local aSB = math.max(200, er.Y - 16)
local BR = math.min(ano.X, aSA)
local BS = math.min(ano.Y, aSB)
if cu then
BR = math.min(BR, math.max(260, math.floor(er.X * 0.65)))
BS = math.min(BS, math.max(200, math.floor(er.Y * 0.65)))
end
local aSC = math.clamp(math.floor(uK + 0.5), BR, er.X)
local aSD = math.clamp(math.floor(uL + 0.5), BS, er.Y)
return UDim2.fromOffset(aSC, aSD), Vector2.new(BR, BS)
end

return {
IsMobile = cu,
CheckIsMobile = anm,
GetViewportSize = Pz,
ResolveWindowSize = aSz,
Window = cu and {
SidebarInset = 6,
ContentInsetX = 10,
ContentInsetTop = 34,
ContentInsetBottom = 8,
OuterMargin = 6,
TopOffset = 38,
DefaultTabWidth = 98
} or {
SidebarInset = 14,
ContentInsetX = 24,
ContentInsetTop = 62,
ContentInsetBottom = 18,
OuterMargin = 12,
TopOffset = 54,
DefaultTabWidth = 160
},
Page = cu and {
ItemGap = 3,
PaddingLeft = 2,
PaddingRight = 8,
PaddingTop = 2,
PaddingBottom = 4
} or {
ItemGap = 5,
PaddingLeft = 2,
PaddingRight = 18,
PaddingTop = 2,
PaddingBottom = 2
},
Card = cu and {
Radius = 6,
LeftInset = 10,
TopInset = 6,
BottomInset = 6,
TrailingInset = 10,
ParticleInset = 2,
ControlGap = 8,
DefaultLabelRightReserve = 26,
ToggleLabelRightReserve = 50,
ControlLabelRightReserve = 122,
SwatchLabelRightReserve = 36,
TitleTextSize = 11,
DescTextSize = 10,
TitleHeight = 12,
DescHeight = 12,
ControlHeight = 24,
ControlTextSize = 11,
ControlMaxWidth = 112,
ControlMinWidth = 44,
ControlCornerRadius = 4,
IconSize = 14
} or {
Radius = 8,
LeftInset = 16,
TopInset = 12,
BottomInset = 14,
TrailingInset = 16,
ParticleInset = 3,
ControlGap = 12,
DefaultLabelRightReserve = 42,
ToggleLabelRightReserve = 76,
ControlLabelRightReserve = 176,
SwatchLabelRightReserve = 56,
TitleTextSize = 13,
DescTextSize = 11,
TitleHeight = 14,
DescHeight = 14,
ControlHeight = 30,
ControlTextSize = 13,
ControlMaxWidth = 160,
ControlMinWidth = 48,
ControlCornerRadius = 5,
IconSize = 16
},
Dropdown = cu and {
ChevronInset = 8,
OptionHeight = 24,
SearchHeight = 26,
MaxMenuHeight = 220,
MinMenuWidth = 120
} or {
ChevronInset = 12,
OptionHeight = 32,
SearchHeight = 32,
MaxMenuHeight = 392,
MinMenuWidth = 170
},
TitleBar = cu and {
Height = 32,
ButtonSize = 22,
ButtonCorner = 6,
IconSize = 12,
ButtonPitch = 26,
ButtonTop = 5,
RightMargin = 8,
TitleLeft = 10,
TitleRightReserve = 120,
TitleTextSize = 11,
SubTitleTextSize = 9,
ProfileButtonSize = 22,
ProfileAvatarSize = 18,
ProfileFallbackSize = 12,
ProfileOffset = -86
} or {
Height = 44,
ButtonSize = 28,
ButtonCorner = 8,
IconSize = 14,
ButtonPitch = 34,
ButtonTop = 8,
RightMargin = 12,
TitleLeft = 18,
TitleRightReserve = 168,
TitleTextSize = 12,
SubTitleTextSize = 10,
ProfileButtonSize = 28,
ProfileAvatarSize = 24,
ProfileFallbackSize = 14,
ProfileOffset = -114
},
Sidebar = cu and {
SearchHeight = 26,
SearchGap = 4,
PlayerCardHeight = 38,
PlayerCardGap = 4,
TabListPadding = 2,
TabHeight = 26,
TabCorner = 6,
TabIconSize = 14,
TabTextSize = 11,
SubTabHeight = 22,
SubTabCorner = 6,
SubTabIconSize = 12,
SubTabTextSize = 10,
SubTabIndent = 10,
SectionHeaderHeight = 24,
SectionBaseHeight = 28,
SectionIndent = 8,
SectionPadding = 3,
SectionTextSize = 11,
TabDisplayHeight = 20,
TabDisplayTextSize = 15,
TabDisplayY = 11,
TabMetaHeight = 10,
TabMetaTextSize = 8,
TabMetaY = 2
} or {
SearchHeight = 36,
SearchGap = 10,
PlayerCardHeight = 58,
PlayerCardGap = 12,
TabListPadding = 4,
TabHeight = 38,
TabCorner = 9,
TabIconSize = 18,
TabTextSize = 12,
SubTabHeight = 30,
SubTabCorner = 8,
SubTabIconSize = 14,
SubTabTextSize = 11,
SubTabIndent = 16,
SectionHeaderHeight = 30,
SectionBaseHeight = 36,
SectionIndent = 12,
SectionPadding = 6,
SectionTextSize = 12,
TabDisplayHeight = 34,
TabDisplayTextSize = 24,
TabDisplayY = 24,
TabMetaHeight = 14,
TabMetaTextSize = 10,
TabMetaY = 12
},
Notification = cu and {
Width = 220,
Margin = 12,
ListPadding = 10,
TitleX = 10,
TitleY = 10,
TitleTextSize = 11,
ContentY = 26,
ContentTextSize = 12,
CloseSize = 16,
CloseIconSize = 12,
BaseHeight = 38
} or {
Width = 310,
Margin = 30,
ListPadding = 20,
TitleX = 14,
TitleY = 17,
TitleTextSize = 13,
ContentY = 40,
ContentTextSize = 14,
CloseSize = 20,
CloseIconSize = 16,
BaseHeight = 58
}
}
end)()
end,




[31] = function()
local bjV, aSE, aSF = g(31)
return (function(...)
local PA = {
Names = {
'Vynixu',
'Dark',
'Darker',
'Light',
'Quiet Light',
'Aqua',
'Tomorrow Night Blue',
'Abyss',
'Amethyst',
'Amethyst Dark',
'Rose',
'Yaru',
'United Ubuntu',
'Elementary',
'Yaru Dark',
'United GNOME',
'Arc Dark',
'Ambiance',
'Adapta Nokto',
'Monokai',
'Monokai Classic',
'Monokai Vibrant',
'Monokai Dimmed',
'Typewriter',
'Dark Typewriter',
'Kimbie Dark',
'Solarized Dark',
'Solarized Light',
'DuoTone Dark Sea',
'DuoTone Dark Sky',
'DuoTone Dark Space',
'DuoTone Dark Forest',
'DuoTone Dark Earth',
'VSC Dark+',
'VSC Dark Modern',
'VSC Dark High Contrast',
'VSC Light+',
'VSC Light Modern',
'VSC Light High Contrast',
'VSC Red',
'VS Dark',
'VS Light',
'GitHub Dark',
'GitHub Dark Dimmed',
'GitHub Dark Default',
'GitHub Dark High Contrast',
'GitHub Dark Colorblind',
'GitHub Light',
'GitHub Light Default',
'GitHub Light High Contrast',
'GitHub Light Colorblind',
'Viow Arabian',
'Viow Arabian Mix',
'Viow Darker',
'Viow Flat',
'Viow Light',
'Viow Mars',
'Viow Neon'
}
}
for _, anp in next, PA.Names do
local PB = aSF(aSE[anp])
PB.Name = anp
PA[PB.Name] = PB
end
return PA
end)()
end,




[32] = function()
g(32)
return (function(...)
return {
Accent = Color3.fromRGB(102, 136, 204),
AcrylicMain = Color3.fromRGB(0, 12, 24),
AcrylicBorder = Color3.fromRGB(43, 43, 74),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(0, 12, 24), Color3.fromRGB(0, 12, 24)),
AcrylicNoise = 1,
TitleBarLine = Color3.fromRGB(43, 43, 74),
Tab = Color3.fromRGB(128, 162, 194),
Element = Color3.fromRGB(24, 31, 47),
ElementBorder = Color3.fromRGB(43, 43, 74),
InElementBorder = Color3.fromRGB(0, 99, 165),
ElementTransparency = 0,
ToggleSlider = Color3.fromRGB(0, 99, 165),
ToggleToggled = Color3.fromRGB(24, 31, 47),
SliderRail = Color3.fromRGB(0, 99, 165),
DropdownFrame = Color3.fromRGB(24, 31, 47),
DropdownHolder = Color3.fromRGB(24, 31, 47),
DropdownBorder = Color3.fromRGB(43, 43, 74),
DropdownOption = Color3.fromRGB(102, 136, 204),
Keybind = Color3.fromRGB(24, 31, 47),
Input = Color3.fromRGB(24, 31, 47),
InputFocused = Color3.fromRGB(24, 31, 47),
InputIndicator = Color3.fromRGB(64, 99, 133),
Dialog = Color3.fromRGB(38, 38, 65),
DialogHolder = Color3.fromRGB(6, 6, 33),
DialogHolderLine = Color3.fromRGB(43, 43, 74),
DialogButton = Color3.fromRGB(24, 31, 47),
DialogButtonBorder = Color3.fromRGB(43, 43, 74),
DialogBorder = Color3.fromRGB(43, 43, 74),
DialogInput = Color3.fromRGB(24, 31, 47),
DialogInputLine = Color3.fromRGB(0, 99, 165),
Text = Color3.fromRGB(102, 136, 204),
SubText = Color3.fromRGB(64, 99, 133),
Hover = Color3.fromRGB(8, 40, 107),
HoverChange = 0.1
}
end)()
end,




[33] = function()
g(33)
return (function(...)
return {
Accent = Color3.fromHex'#ec6a3f',
AcrylicMain = Color3.fromHex'#31312e',
AcrylicBorder = Color3.fromHex'#403f3a',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#31312e', Color3.fromHex'#31312e'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#403f3a',
Tab = Color3.fromHex'#dddddd',
Element = Color3.fromHex'#373633',
ElementBorder = Color3.fromHex'#403f3a',
InElementBorder = Color3.fromHex'#ec6a3f',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#ec6a3f',
ToggleToggled = Color3.fromHex'#31312e',
SliderRail = Color3.fromHex'#ec6a3f',
DropdownFrame = Color3.fromHex'#373633',
DropdownHolder = Color3.fromHex'#373633',
DropdownBorder = Color3.fromHex'#403f3a',
DropdownOption = Color3.fromHex'#dddddd',
Keybind = Color3.fromHex'#373633',
Input = Color3.fromHex'#373633',
InputFocused = Color3.fromHex'#373633',
InputIndicator = Color3.fromHex'#747c84',
Dialog = Color3.fromHex'#3c3b37',
DialogHolder = Color3.fromHex'#31312e',
DialogHolderLine = Color3.fromHex'#403f3a',
DialogButton = Color3.fromHex'#373633',
DialogButtonBorder = Color3.fromHex'#403f3a',
DialogBorder = Color3.fromHex'#403f3a',
DialogInput = Color3.fromHex'#373633',
DialogInputLine = Color3.fromHex'#ec6a3f',
Text = Color3.fromHex'#dddddd',
SubText = Color3.fromHex'#747c84',
Hover = Color3.fromHex'#403f3a',
HoverChange = 0.1
}
end)()
end,




[34] = function()
g(34)
return (function(...)
return {
Accent = Color3.fromHex'#00BCD4',
AcrylicMain = Color3.fromHex'#29353b',
AcrylicBorder = Color3.fromHex'#222D32',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#29353b', Color3.fromHex'#29353b'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#222D32',
Tab = Color3.fromHex'#EEFFFF',
Element = Color3.fromHex'#243035',
ElementBorder = Color3.fromHex'#222D32',
InElementBorder = Color3.fromHex'#00BCD4',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#00BCD4',
ToggleToggled = Color3.fromHex'#29353b',
SliderRail = Color3.fromHex'#00BCD4',
DropdownFrame = Color3.fromHex'#243035',
DropdownHolder = Color3.fromHex'#243035',
DropdownBorder = Color3.fromHex'#222D32',
DropdownOption = Color3.fromHex'#EEFFFF',
Keybind = Color3.fromHex'#243035',
Input = Color3.fromHex'#243035',
InputFocused = Color3.fromHex'#243035',
InputIndicator = Color3.fromHex'#546E7A',
Dialog = Color3.fromHex'#222D32',
DialogHolder = Color3.fromHex'#29353b',
DialogHolderLine = Color3.fromHex'#222D32',
DialogButton = Color3.fromHex'#243035',
DialogButtonBorder = Color3.fromHex'#222D32',
DialogBorder = Color3.fromHex'#222D32',
DialogInput = Color3.fromHex'#243035',
DialogInputLine = Color3.fromHex'#00BCD4',
Text = Color3.fromHex'#EEFFFF',
SubText = Color3.fromHex'#546E7A',
Hover = Color3.fromHex'#2D3B42',
HoverChange = 0.1
}
end)()
end,




[35] = function()
g(35)
return (function(...)
return {
Accent = Color3.fromHex'#b133ff',
AcrylicMain = Color3.fromHex'#120024',
AcrylicBorder = Color3.fromHex'#4d057b',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#120024', Color3.fromHex'#120024'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#4d057b',
Tab = Color3.fromHex'#e9d9f2',
Element = Color3.fromHex'#25013c',
ElementBorder = Color3.fromHex'#4d057b',
InElementBorder = Color3.fromHex'#b133ff',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#7d16bf',
ToggleToggled = Color3.fromHex'#120024',
SliderRail = Color3.fromHex'#7d16bf',
DropdownFrame = Color3.fromHex'#25013c',
DropdownHolder = Color3.fromHex'#25013c',
DropdownBorder = Color3.fromHex'#4d057b',
DropdownOption = Color3.fromHex'#e9d9f2',
Keybind = Color3.fromHex'#25013c',
Input = Color3.fromHex'#180030',
InputFocused = Color3.fromHex'#180030',
InputIndicator = Color3.fromHex'#9e85ad',
Dialog = Color3.fromHex'#25013c',
DialogHolder = Color3.fromHex'#120024',
DialogHolderLine = Color3.fromHex'#4d057b',
DialogButton = Color3.fromHex'#25013c',
DialogButtonBorder = Color3.fromHex'#4d057b',
DialogBorder = Color3.fromHex'#4d057b',
DialogInput = Color3.fromHex'#180030',
DialogInputLine = Color3.fromHex'#b133ff',
Text = Color3.fromHex'#e9d9f2',
SubText = Color3.fromHex'#9e85ad',
Hover = Color3.fromHex'#4d057b',
HoverChange = 0.1
}
end)()
end,




[36] = function()
g(36)
return (function(...)
return {
Accent = Color3.fromRGB(97, 62, 167),
AcrylicMain = Color3.fromRGB(20, 20, 20),
AcrylicBorder = Color3.fromRGB(110, 90, 130),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(85, 57, 139), Color3.fromRGB(40, 25, 65)),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromRGB(95, 75, 110),
Tab = Color3.fromRGB(160, 140, 180),
Element = Color3.fromRGB(140, 120, 160),
ElementBorder = Color3.fromRGB(60, 50, 70),
InElementBorder = Color3.fromRGB(100, 90, 110),
ElementTransparency = 0.87,
ToggleSlider = Color3.fromRGB(140, 120, 160),
ToggleToggled = Color3.fromRGB(0, 0, 0),
SliderRail = Color3.fromRGB(140, 120, 160),
DropdownFrame = Color3.fromRGB(170, 160, 200),
DropdownHolder = Color3.fromRGB(60, 45, 80),
DropdownBorder = Color3.fromRGB(50, 40, 65),
DropdownOption = Color3.fromRGB(140, 120, 160),
Keybind = Color3.fromRGB(140, 120, 160),
Input = Color3.fromRGB(140, 120, 160),
InputFocused = Color3.fromRGB(20, 10, 30),
InputIndicator = Color3.fromRGB(170, 150, 190),
Dialog = Color3.fromRGB(60, 45, 80),
DialogHolder = Color3.fromRGB(45, 30, 65),
DialogHolderLine = Color3.fromRGB(40, 25, 60),
DialogButton = Color3.fromRGB(60, 45, 80),
DialogButtonBorder = Color3.fromRGB(95, 80, 110),
DialogBorder = Color3.fromRGB(85, 70, 100),
DialogInput = Color3.fromRGB(70, 55, 85),
DialogInputLine = Color3.fromRGB(175, 160, 190),
Text = Color3.fromRGB(240, 240, 240),
SubText = Color3.fromRGB(170, 170, 170),
Hover = Color3.fromRGB(140, 120, 160),
HoverChange = 0.04
}
end)()
end,




[37] = function()
g(37)
return (function(...)
return {
Accent = Color3.fromRGB(60, 165, 165),
AcrylicMain = Color3.fromRGB(20, 20, 20),
AcrylicBorder = Color3.fromRGB(50, 100, 100),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(60, 140, 140), Color3.fromRGB(40, 80, 80)),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromRGB(60, 120, 120),
Tab = Color3.fromRGB(140, 180, 180),
Element = Color3.fromRGB(110, 160, 160),
ElementBorder = Color3.fromRGB(40, 70, 70),
InElementBorder = Color3.fromRGB(80, 110, 110),
ElementTransparency = 0.84,
ToggleSlider = Color3.fromRGB(110, 160, 160),
ToggleToggled = Color3.fromRGB(0, 0, 0),
SliderRail = Color3.fromRGB(110, 160, 160),
DropdownFrame = Color3.fromRGB(160, 200, 200),
DropdownHolder = Color3.fromRGB(40, 80, 80),
DropdownBorder = Color3.fromRGB(40, 65, 65),
DropdownOption = Color3.fromRGB(110, 160, 160),
Keybind = Color3.fromRGB(110, 160, 160),
Input = Color3.fromRGB(110, 160, 160),
InputFocused = Color3.fromRGB(20, 10, 30),
InputIndicator = Color3.fromRGB(130, 170, 170),
Dialog = Color3.fromRGB(40, 80, 80),
DialogHolder = Color3.fromRGB(30, 60, 60),
DialogHolderLine = Color3.fromRGB(25, 50, 50),
DialogButton = Color3.fromRGB(40, 80, 80),
DialogButtonBorder = Color3.fromRGB(80, 110, 110),
DialogBorder = Color3.fromRGB(50, 100, 100),
DialogInput = Color3.fromRGB(45, 90, 90),
DialogInputLine = Color3.fromRGB(130, 170, 170),
Text = Color3.fromRGB(240, 240, 240),
SubText = Color3.fromRGB(170, 170, 170),
Hover = Color3.fromRGB(110, 160, 160),
HoverChange = 0.04
}
end)()
end,




[38] = function()
g(38)
return (function(...)
return {
Accent = Color3.fromHex'#5294e2',
AcrylicMain = Color3.fromHex'#383c4a',
AcrylicBorder = Color3.fromHex'#404f7d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#383c4a', Color3.fromHex'#383c4a'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#404f7d',
Tab = Color3.fromHex'#a2a2a2',
Element = Color3.fromHex'#4b5162',
ElementBorder = Color3.fromHex'#404f7d',
InElementBorder = Color3.fromHex'#5294e2',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#5294e2',
ToggleToggled = Color3.fromHex'#383c4a',
SliderRail = Color3.fromHex'#5294e2',
DropdownFrame = Color3.fromHex'#4b5162',
DropdownHolder = Color3.fromHex'#4b5162',
DropdownBorder = Color3.fromHex'#404f7d',
DropdownOption = Color3.fromHex'#a2a2a2',
Keybind = Color3.fromHex'#4b5162',
Input = Color3.fromHex'#4b5162',
InputFocused = Color3.fromHex'#4b5162',
InputIndicator = Color3.fromHex'#7285b7',
Dialog = Color3.fromHex'#434858',
DialogHolder = Color3.fromHex'#383c4a',
DialogHolderLine = Color3.fromHex'#404f7d',
DialogButton = Color3.fromHex'#4b5162',
DialogButtonBorder = Color3.fromHex'#404f7d',
DialogBorder = Color3.fromHex'#404f7d',
DialogInput = Color3.fromHex'#4b5162',
DialogInputLine = Color3.fromHex'#5294e2',
Text = Color3.fromHex'#a2a2a2',
SubText = Color3.fromHex'#7285b7',
Hover = Color3.fromHex'#4b5162',
HoverChange = 0.1
}
end)()
end,




[39] = function()
g(39)
return (function(...)
return {
Accent = Color3.fromRGB(109, 180, 120),
AcrylicMain = Color3.fromRGB(38, 38, 38),
AcrylicBorder = Color3.fromRGB(85, 85, 85),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(38, 38, 38), Color3.fromRGB(38, 38, 38)),
AcrylicNoise = 1,
TitleBarLine = Color3.fromRGB(189, 189, 189),
Tab = Color3.fromRGB(109, 180, 120),
Element = Color3.fromRGB(42, 42, 42),
ElementBorder = Color3.fromRGB(51, 51, 51),
InElementBorder = Color3.fromRGB(51, 51, 51),
ElementTransparency = 0,
ToggleSlider = Color3.fromRGB(103, 169, 113),
ToggleToggled = Color3.fromRGB(255, 255, 255),
SliderRail = Color3.fromRGB(51, 51, 51),
DropdownFrame = Color3.fromRGB(68, 68, 68),
DropdownHolder = Color3.fromRGB(68, 68, 68),
DropdownBorder = Color3.fromRGB(38, 38, 38),
DropdownOption = Color3.fromRGB(153, 200, 255),
Keybind = Color3.fromRGB(54, 54, 54),
Input = Color3.fromRGB(27, 27, 27),
InputFocused = Color3.fromRGB(51, 51, 51),
InputIndicator = Color3.fromRGB(197, 184, 161),
Dialog = Color3.fromRGB(38, 38, 38),
DialogHolder = Color3.fromRGB(58, 52, 46),
DialogHolderLine = Color3.fromRGB(40, 40, 40),
DialogButton = Color3.fromRGB(42, 42, 42),
DialogButtonBorder = Color3.fromRGB(51, 51, 51),
DialogBorder = Color3.fromRGB(189, 189, 189),
DialogInput = Color3.fromRGB(27, 27, 27),
DialogInputLine = Color3.fromRGB(197, 184, 161),
Text = Color3.fromRGB(197, 184, 161),
SubText = Color3.fromRGB(158, 158, 158),
Hover = Color3.fromRGB(149, 149, 149),
HoverChange = 0.04
}
end)()
end,




[40] = function()
g(40)
return (function(...)
return {
Accent = Color3.fromRGB(82, 201, 255),
AcrylicMain = Color3.fromRGB(21, 25, 31),
AcrylicBorder = Color3.fromRGB(56, 66, 82),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(18, 22, 27), Color3.fromRGB(24, 29, 36)),
AcrylicNoise = 0.93,
TitleBarLine = Color3.fromRGB(44, 51, 62),
Tab = Color3.fromRGB(44, 53, 67),
Element = Color3.fromRGB(50, 60, 75),
ElementBorder = Color3.fromRGB(25, 30, 38),
InElementBorder = Color3.fromRGB(72, 84, 103),
ElementTransparency = 0.76,
ElementBorderTransparency = 0.25,
ToggleSlider = Color3.fromRGB(84, 96, 114),
ToggleToggled = Color3.fromRGB(0, 0, 0),
SliderRail = Color3.fromRGB(76, 88, 106),
DropdownFrame = Color3.fromRGB(67, 79, 98),
DropdownHolder = Color3.fromRGB(20, 24, 30),
DropdownBorder = Color3.fromRGB(27, 32, 40),
DropdownOption = Color3.fromRGB(61, 72, 88),
Keybind = Color3.fromRGB(58, 69, 86),
Input = Color3.fromRGB(54, 63, 78),
InputFocused = Color3.fromRGB(15, 18, 24),
InputIndicator = Color3.fromRGB(99, 112, 132),
Dialog = Color3.fromRGB(18, 22, 28),
DialogHolder = Color3.fromRGB(24, 29, 36),
DialogHolderLine = Color3.fromRGB(31, 37, 46),
DialogButton = Color3.fromRGB(28, 34, 42),
DialogButtonBorder = Color3.fromRGB(73, 87, 108),
DialogBorder = Color3.fromRGB(55, 66, 82),
DialogInput = Color3.fromRGB(33, 39, 49),
DialogInputLine = Color3.fromRGB(96, 110, 131),
Text = Color3.fromRGB(241, 245, 249),
SubText = Color3.fromRGB(154, 166, 183),
Hover = Color3.fromRGB(76, 90, 111),
HoverChange = 0.05
}
end)()
end,




[41] = function()
g(41)
return (function(...)
return {
Accent = Color3.fromRGB(92, 174, 255),
AcrylicMain = Color3.fromRGB(30, 30, 30),
AcrylicBorder = Color3.fromRGB(60, 60, 60),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(25, 25, 25), Color3.fromRGB(15, 15, 15)),
AcrylicNoise = 0.94,
TitleBarLine = Color3.fromRGB(65, 65, 65),
Tab = Color3.fromRGB(100, 100, 100),
Element = Color3.fromRGB(70, 70, 70),
ElementBorder = Color3.fromRGB(25, 25, 25),
InElementBorder = Color3.fromRGB(55, 55, 55),
ElementTransparency = 0.82,
DropdownFrame = Color3.fromRGB(120, 120, 120),
DropdownHolder = Color3.fromRGB(35, 35, 35),
DropdownBorder = Color3.fromRGB(25, 25, 25),
Dialog = Color3.fromRGB(35, 35, 35),
DialogHolder = Color3.fromRGB(25, 25, 25),
DialogHolderLine = Color3.fromRGB(20, 20, 20),
DialogButton = Color3.fromRGB(35, 35, 35),
DialogButtonBorder = Color3.fromRGB(55, 55, 55),
DialogBorder = Color3.fromRGB(50, 50, 50),
DialogInput = Color3.fromRGB(45, 45, 45),
DialogInputLine = Color3.fromRGB(120, 120, 120)
}
end)()
end,




[42] = function()
g(42)
return (function(...)
return {
Accent = Color3.fromHex'#fecb52',
AcrylicMain = Color3.fromHex'#2c2826',
AcrylicBorder = Color3.fromHex'#48413d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#2c2826', Color3.fromHex'#2c2826'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#48413d',
Tab = Color3.fromHex'#bd987f',
Element = Color3.fromHex'#35302D',
ElementBorder = Color3.fromHex'#48413d',
InElementBorder = Color3.fromHex'#fecb52',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#fecb52',
ToggleToggled = Color3.fromHex'#2c2826',
SliderRail = Color3.fromHex'#fecb52',
DropdownFrame = Color3.fromHex'#35302D',
DropdownHolder = Color3.fromHex'#35302D',
DropdownBorder = Color3.fromHex'#48413d',
DropdownOption = Color3.fromHex'#bd987f',
Keybind = Color3.fromHex'#35302D',
Input = Color3.fromHex'#35302D',
InputFocused = Color3.fromHex'#35302D',
InputIndicator = Color3.fromHex'#564b43',
Dialog = Color3.fromHex'#35302D',
DialogHolder = Color3.fromHex'#2c2826',
DialogHolderLine = Color3.fromHex'#48413d',
DialogButton = Color3.fromHex'#35302D',
DialogButtonBorder = Color3.fromHex'#48413d',
DialogBorder = Color3.fromHex'#48413d',
DialogInput = Color3.fromHex'#35302D',
DialogInputLine = Color3.fromHex'#fecb52',
Text = Color3.fromHex'#bd987f',
SubText = Color3.fromHex'#564b43',
Hover = Color3.fromHex'#4D4642',
HoverChange = 0.1
}
end)()
end,




[43] = function()
g(43)
return (function(...)
return {
Accent = Color3.fromHex'#e7f98b',
AcrylicMain = Color3.fromHex'#2a2d2a',
AcrylicBorder = Color3.fromHex'#424842',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#2a2d2a', Color3.fromHex'#2a2d2a'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#424842',
Tab = Color3.fromHex'#a9bca9',
Element = Color3.fromHex'#313531',
ElementBorder = Color3.fromHex'#424842',
InElementBorder = Color3.fromHex'#e7f98b',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#e7f98b',
ToggleToggled = Color3.fromHex'#2a2d2a',
SliderRail = Color3.fromHex'#e7f98b',
DropdownFrame = Color3.fromHex'#313531',
DropdownHolder = Color3.fromHex'#313531',
DropdownBorder = Color3.fromHex'#424842',
DropdownOption = Color3.fromHex'#a9bca9',
Keybind = Color3.fromHex'#313531',
Input = Color3.fromHex'#313531',
InputFocused = Color3.fromHex'#313531',
InputIndicator = Color3.fromHex'#585f58',
Dialog = Color3.fromHex'#313531',
DialogHolder = Color3.fromHex'#2a2d2a',
DialogHolderLine = Color3.fromHex'#424842',
DialogButton = Color3.fromHex'#313531',
DialogButtonBorder = Color3.fromHex'#424842',
DialogBorder = Color3.fromHex'#424842',
DialogInput = Color3.fromHex'#313531',
DialogInputLine = Color3.fromHex'#e7f98b',
Text = Color3.fromHex'#a9bca9',
SubText = Color3.fromHex'#585f58',
Hover = Color3.fromHex'#474D47',
HoverChange = 0.1
}
end)()
end,




[44] = function()
g(44)
return (function(...)
return {
Accent = Color3.fromHex'#34FEBB',
AcrylicMain = Color3.fromHex'#1D262F',
AcrylicBorder = Color3.fromHex'#303F4F',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1D262F', Color3.fromHex'#1D262F'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#303F4F',
Tab = Color3.fromHex'#88b4e7',
Element = Color3.fromHex'#232D38',
ElementBorder = Color3.fromHex'#303F4F',
InElementBorder = Color3.fromHex'#34FEBB',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#34FEBB',
ToggleToggled = Color3.fromHex'#1D262F',
SliderRail = Color3.fromHex'#34FEBB',
DropdownFrame = Color3.fromHex'#232D38',
DropdownHolder = Color3.fromHex'#232D38',
DropdownBorder = Color3.fromHex'#303F4F',
DropdownOption = Color3.fromHex'#88b4e7',
Keybind = Color3.fromHex'#232D38',
Input = Color3.fromHex'#232D38',
InputFocused = Color3.fromHex'#232D38',
InputIndicator = Color3.fromHex'#444c55',
Dialog = Color3.fromHex'#232D38',
DialogHolder = Color3.fromHex'#1D262F',
DialogHolderLine = Color3.fromHex'#303F4F',
DialogButton = Color3.fromHex'#232D38',
DialogButtonBorder = Color3.fromHex'#303F4F',
DialogBorder = Color3.fromHex'#303F4F',
DialogInput = Color3.fromHex'#232D38',
DialogInputLine = Color3.fromHex'#34FEBB',
Text = Color3.fromHex'#88b4e7',
SubText = Color3.fromHex'#444c55',
Hover = Color3.fromHex'#354454',
HoverChange = 0.1
}
end)()
end,




[45] = function()
g(45)
return (function(...)
return {
Accent = Color3.fromHex'#fec38f',
AcrylicMain = Color3.fromHex'#2c2734',
AcrylicBorder = Color3.fromHex'#443d51',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#2c2734', Color3.fromHex'#2c2734'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#443d51',
Tab = Color3.fromHex'#cab2fa',
Element = Color3.fromHex'#342E3D',
ElementBorder = Color3.fromHex'#443d51',
InElementBorder = Color3.fromHex'#fec38f',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#fec38f',
ToggleToggled = Color3.fromHex'#2c2734',
SliderRail = Color3.fromHex'#fec38f',
DropdownFrame = Color3.fromHex'#342E3D',
DropdownHolder = Color3.fromHex'#342E3D',
DropdownBorder = Color3.fromHex'#443d51',
DropdownOption = Color3.fromHex'#cab2fa',
Keybind = Color3.fromHex'#342E3D',
Input = Color3.fromHex'#342E3D',
InputFocused = Color3.fromHex'#342E3D',
InputIndicator = Color3.fromHex'#544d60',
Dialog = Color3.fromHex'#342E3D',
DialogHolder = Color3.fromHex'#2c2734',
DialogHolderLine = Color3.fromHex'#443d51',
DialogButton = Color3.fromHex'#342E3D',
DialogButtonBorder = Color3.fromHex'#443d51',
DialogBorder = Color3.fromHex'#443d51',
DialogInput = Color3.fromHex'#342E3D',
DialogInputLine = Color3.fromHex'#fec38f',
Text = Color3.fromHex'#cab2fa',
SubText = Color3.fromHex'#544d60',
Hover = Color3.fromHex'#494256',
HoverChange = 0.1
}
end)()
end,




[46] = function()
g(46)
return (function(...)
return {
Accent = Color3.fromHex'#fe7734',
AcrylicMain = Color3.fromHex'#24242e',
AcrylicBorder = Color3.fromHex'#3a3a4a',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#24242e', Color3.fromHex'#24242e'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#3a3a4a',
Tab = Color3.fromHex'#8686cb',
Element = Color3.fromHex'#2B2B36',
ElementBorder = Color3.fromHex'#3a3a4a',
InElementBorder = Color3.fromHex'#fe7734',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#fe7734',
ToggleToggled = Color3.fromHex'#24242e',
SliderRail = Color3.fromHex'#fe7734',
DropdownFrame = Color3.fromHex'#2B2B36',
DropdownHolder = Color3.fromHex'#2B2B36',
DropdownBorder = Color3.fromHex'#3a3a4a',
DropdownOption = Color3.fromHex'#8686cb',
Keybind = Color3.fromHex'#2B2B36',
Input = Color3.fromHex'#2B2B36',
InputFocused = Color3.fromHex'#2B2B36',
InputIndicator = Color3.fromHex'#49495a',
Dialog = Color3.fromHex'#2B2B36',
DialogHolder = Color3.fromHex'#24242e',
DialogHolderLine = Color3.fromHex'#3a3a4a',
DialogButton = Color3.fromHex'#2B2B36',
DialogButtonBorder = Color3.fromHex'#3a3a4a',
DialogBorder = Color3.fromHex'#3a3a4a',
DialogInput = Color3.fromHex'#2B2B36',
DialogInputLine = Color3.fromHex'#fe7734',
Text = Color3.fromHex'#8686cb',
SubText = Color3.fromHex'#49495a',
Hover = Color3.fromHex'#3F3F4F',
HoverChange = 0.1
}
end)()
end,




[47] = function()
g(47)
return (function(...)
return {
Accent = Color3.fromHex'#cb5226',
AcrylicMain = Color3.fromHex'#eff0f1',
AcrylicBorder = Color3.fromHex'#e9d18d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#eff0f1', Color3.fromHex'#eff0f1'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#e9d18d',
Tab = Color3.fromHex'#5e5e5e',
Element = Color3.fromHex'#fdf6e3',
ElementBorder = Color3.fromHex'#e9d18d',
InElementBorder = Color3.fromHex'#cb5226',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#cb5226',
ToggleToggled = Color3.fromHex'#fdf6e3',
SliderRail = Color3.fromHex'#cb5226',
DropdownFrame = Color3.fromHex'#fbefce',
DropdownHolder = Color3.fromHex'#fbefce',
DropdownBorder = Color3.fromHex'#e9d18d',
DropdownOption = Color3.fromHex'#5e5e5e',
Keybind = Color3.fromHex'#fdf6e3',
Input = Color3.fromHex'#fdf6e3',
InputFocused = Color3.fromHex'#fdf6e3',
InputIndicator = Color3.fromHex'#93a1a1',
Dialog = Color3.fromHex'#fbefce',
DialogHolder = Color3.fromHex'#fbefce',
DialogHolderLine = Color3.fromHex'#e9d18d',
DialogButton = Color3.fromHex'#fbefce',
DialogButtonBorder = Color3.fromHex'#e9d18d',
DialogBorder = Color3.fromHex'#e9d18d',
DialogInput = Color3.fromHex'#fdf6e3',
DialogInputLine = Color3.fromHex'#cb5226',
Text = Color3.fromHex'#5e5e5e',
SubText = Color3.fromHex'#93a1a1',
Hover = Color3.fromHex'#d6d6d6',
HoverChange = 0.1
}
end)()
end,




[48] = function()
g(48)
return (function(...)
return {
Accent = Color3.fromHex'#1f6feb',
AcrylicMain = Color3.fromHex'#010409',
AcrylicBorder = Color3.fromHex'#30363d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#010409', Color3.fromHex'#010409'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#30363d',
Tab = Color3.fromHex'#c9d1d9',
Element = Color3.fromHex'#161b22',
ElementBorder = Color3.fromHex'#30363d',
InElementBorder = Color3.fromHex'#1f6feb',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#1f6feb',
ToggleToggled = Color3.fromHex'#0d1117',
SliderRail = Color3.fromHex'#1f6feb',
DropdownFrame = Color3.fromHex'#161b22',
DropdownHolder = Color3.fromHex'#161b22',
DropdownBorder = Color3.fromHex'#30363d',
DropdownOption = Color3.fromHex'#c9d1d9',
Keybind = Color3.fromHex'#0d1117',
Input = Color3.fromHex'#0d1117',
InputFocused = Color3.fromHex'#0d1117',
InputIndicator = Color3.fromHex'#6e7681',
Dialog = Color3.fromHex'#161b22',
DialogHolder = Color3.fromHex'#161b22',
DialogHolderLine = Color3.fromHex'#30363d',
DialogButton = Color3.fromHex'#0d1117',
DialogButtonBorder = Color3.fromHex'#30363d',
DialogBorder = Color3.fromHex'#30363d',
DialogInput = Color3.fromHex'#0d1117',
DialogInputLine = Color3.fromHex'#1f6feb',
Text = Color3.fromHex'#c9d1d9',
SubText = Color3.fromHex'#8b949e',
Hover = Color3.fromHex'#6e7681',
HoverChange = 0.1
}
end)()
end,




[49] = function()
g(49)
return (function(...)
return {
Accent = Color3.fromHex'#1f6feb',
AcrylicMain = Color3.fromHex'#010409',
AcrylicBorder = Color3.fromHex'#30363d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#010409', Color3.fromHex'#010409'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#30363d',
Tab = Color3.fromHex'#e6edf3',
Element = Color3.fromHex'#161b22',
ElementBorder = Color3.fromHex'#30363d',
InElementBorder = Color3.fromHex'#1f6feb',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#1f6feb',
ToggleToggled = Color3.fromHex'#0d1117',
SliderRail = Color3.fromHex'#1f6feb',
DropdownFrame = Color3.fromHex'#161b22',
DropdownHolder = Color3.fromHex'#161b22',
DropdownBorder = Color3.fromHex'#30363d',
DropdownOption = Color3.fromHex'#e6edf3',
Keybind = Color3.fromHex'#0d1117',
Input = Color3.fromHex'#0d1117',
InputFocused = Color3.fromHex'#0d1117',
InputIndicator = Color3.fromHex'#6e7681',
Dialog = Color3.fromHex'#161b22',
DialogHolder = Color3.fromHex'#161b22',
DialogHolderLine = Color3.fromHex'#30363d',
DialogButton = Color3.fromHex'#0d1117',
DialogButtonBorder = Color3.fromHex'#30363d',
DialogBorder = Color3.fromHex'#30363d',
DialogInput = Color3.fromHex'#0d1117',
DialogInputLine = Color3.fromHex'#1f6feb',
Text = Color3.fromHex'#e6edf3',
SubText = Color3.fromHex'#7d8590',
Hover = Color3.fromHex'#6e7681',
HoverChange = 0.1
}
end)()
end,




[50] = function()
g(50)
return (function(...)
return {
Accent = Color3.fromHex'#316dca',
AcrylicMain = Color3.fromHex'#1c2128',
AcrylicBorder = Color3.fromHex'#444c56',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1c2128', Color3.fromHex'#1c2128'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#444c56',
Tab = Color3.fromHex'#adbac7',
Element = Color3.fromHex'#2d333b',
ElementBorder = Color3.fromHex'#444c56',
InElementBorder = Color3.fromHex'#316dca',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#316dca',
ToggleToggled = Color3.fromHex'#22272e',
SliderRail = Color3.fromHex'#316dca',
DropdownFrame = Color3.fromHex'#2d333b',
DropdownHolder = Color3.fromHex'#2d333b',
DropdownBorder = Color3.fromHex'#444c56',
DropdownOption = Color3.fromHex'#adbac7',
Keybind = Color3.fromHex'#22272e',
Input = Color3.fromHex'#22272e',
InputFocused = Color3.fromHex'#22272e',
InputIndicator = Color3.fromHex'#636e7b',
Dialog = Color3.fromHex'#2d333b',
DialogHolder = Color3.fromHex'#2d333b',
DialogHolderLine = Color3.fromHex'#444c56',
DialogButton = Color3.fromHex'#22272e',
DialogButtonBorder = Color3.fromHex'#444c56',
DialogBorder = Color3.fromHex'#444c56',
DialogInput = Color3.fromHex'#22272e',
DialogInputLine = Color3.fromHex'#316dca',
Text = Color3.fromHex'#adbac7',
SubText = Color3.fromHex'#768390',
Hover = Color3.fromHex'#636e7b',
HoverChange = 0.1
}
end)()
end,




[51] = function()
g(51)
return (function(...)
return {
Accent = Color3.fromHex'#409eff',
AcrylicMain = Color3.fromHex'#010409',
AcrylicBorder = Color3.fromHex'#7a828e',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#010409', Color3.fromHex'#010409'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#7a828e',
Tab = Color3.fromHex'#f0f3f6',
Element = Color3.fromHex'#272b33',
ElementBorder = Color3.fromHex'#7a828e',
InElementBorder = Color3.fromHex'#409eff',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#409eff',
ToggleToggled = Color3.fromHex'#0a0c10',
SliderRail = Color3.fromHex'#409eff',
DropdownFrame = Color3.fromHex'#272b33',
DropdownHolder = Color3.fromHex'#272b33',
DropdownBorder = Color3.fromHex'#7a828e',
DropdownOption = Color3.fromHex'#f0f3f6',
Keybind = Color3.fromHex'#0a0c10',
Input = Color3.fromHex'#0a0c10',
InputFocused = Color3.fromHex'#0a0c10',
InputIndicator = Color3.fromHex'#9ea7b3',
Dialog = Color3.fromHex'#272b33',
DialogHolder = Color3.fromHex'#272b33',
DialogHolderLine = Color3.fromHex'#7a828e',
DialogButton = Color3.fromHex'#0a0c10',
DialogButtonBorder = Color3.fromHex'#7a828e',
DialogBorder = Color3.fromHex'#7a828e',
DialogInput = Color3.fromHex'#0a0c10',
DialogInputLine = Color3.fromHex'#409eff',
Text = Color3.fromHex'#f0f3f6',
SubText = Color3.fromHex'#f0f3f6',
Hover = Color3.fromHex'#9ea7b3',
HoverChange = 0.1
}
end)()
end,




[52] = function()
g(52)
return (function(...)
return {
Accent = Color3.fromHex'#005cc5',
AcrylicMain = Color3.fromHex'#1f2428',
AcrylicBorder = Color3.fromHex'#1b1f23',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1f2428', Color3.fromHex'#1f2428'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#1b1f23',
Tab = Color3.fromHex'#e1e4e8',
Element = Color3.fromHex'#2f363d',
ElementBorder = Color3.fromHex'#1b1f23',
InElementBorder = Color3.fromHex'#005cc5',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#005cc5',
ToggleToggled = Color3.fromHex'#2f363d',
SliderRail = Color3.fromHex'#005cc5',
DropdownFrame = Color3.fromHex'#2f363d',
DropdownHolder = Color3.fromHex'#2f363d',
DropdownBorder = Color3.fromHex'#1b1f23',
DropdownOption = Color3.fromHex'#e1e4e8',
Keybind = Color3.fromHex'#2f363d',
Input = Color3.fromHex'#2f363d',
InputFocused = Color3.fromHex'#2f363d',
InputIndicator = Color3.fromHex'#959da5',
Dialog = Color3.fromHex'#2f363d',
DialogHolder = Color3.fromHex'#2f363d',
DialogHolderLine = Color3.fromHex'#444d56',
DialogButton = Color3.fromHex'#2f363d',
DialogButtonBorder = Color3.fromHex'#1b1f23',
DialogBorder = Color3.fromHex'#1b1f23',
DialogInput = Color3.fromHex'#2f363d',
DialogInputLine = Color3.fromHex'#005cc5',
Text = Color3.fromHex'#d1d5da',
SubText = Color3.fromHex'#959da5',
Hover = Color3.fromHex'#282e34',
HoverChange = 0.1
}
end)()
end,




[53] = function()
g(53)
return (function(...)
return {
Accent = Color3.fromHex'#0969da',
AcrylicMain = Color3.fromHex'#f6f8fa',
AcrylicBorder = Color3.fromHex'#d0d7de',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#f6f8fa', Color3.fromHex'#f6f8fa'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#d0d7de',
Tab = Color3.fromHex'#24292f',
Element = Color3.fromHex'#ffffff',
ElementBorder = Color3.fromHex'#d0d7de',
InElementBorder = Color3.fromHex'#0969da',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#0969da',
ToggleToggled = Color3.fromHex'#ffffff',
SliderRail = Color3.fromHex'#0969da',
DropdownFrame = Color3.fromHex'#ffffff',
DropdownHolder = Color3.fromHex'#ffffff',
DropdownBorder = Color3.fromHex'#d0d7de',
DropdownOption = Color3.fromHex'#24292f',
Keybind = Color3.fromHex'#ffffff',
Input = Color3.fromHex'#ffffff',
InputFocused = Color3.fromHex'#ffffff',
InputIndicator = Color3.fromHex'#6e7781',
Dialog = Color3.fromHex'#ffffff',
DialogHolder = Color3.fromHex'#ffffff',
DialogHolderLine = Color3.fromHex'#d0d7de',
DialogButton = Color3.fromHex'#ffffff',
DialogButtonBorder = Color3.fromHex'#20252c',
DialogBorder = Color3.fromHex'#d0d7de',
DialogInput = Color3.fromHex'#ffffff',
DialogInputLine = Color3.fromHex'#0969da',
Text = Color3.fromHex'#24292f',
SubText = Color3.fromHex'#57606a',
Hover = Color3.fromHex'#eaeef2',
HoverChange = 0.1
}
end)()
end,




[54] = function()
g(54)
return (function(...)
return {
Accent = Color3.fromHex'#0969da',
AcrylicMain = Color3.fromHex'#f6f8fa',
AcrylicBorder = Color3.fromHex'#d0d7de',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#f6f8fa', Color3.fromHex'#f6f8fa'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#d0d7de',
Tab = Color3.fromHex'#1f2328',
Element = Color3.fromHex'#ffffff',
ElementBorder = Color3.fromHex'#d0d7de',
InElementBorder = Color3.fromHex'#0969da',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#0969da',
ToggleToggled = Color3.fromHex'#ffffff',
SliderRail = Color3.fromHex'#0969da',
DropdownFrame = Color3.fromHex'#ffffff',
DropdownHolder = Color3.fromHex'#ffffff',
DropdownBorder = Color3.fromHex'#d0d7de',
DropdownOption = Color3.fromHex'#1f2328',
Keybind = Color3.fromHex'#ffffff',
Input = Color3.fromHex'#ffffff',
InputFocused = Color3.fromHex'#ffffff',
InputIndicator = Color3.fromHex'#6e7781',
Dialog = Color3.fromHex'#ffffff',
DialogHolder = Color3.fromHex'#ffffff',
DialogHolderLine = Color3.fromHex'#d0d7de',
DialogButton = Color3.fromHex'#ffffff',
DialogButtonBorder = Color3.fromHex'#20252c',
DialogBorder = Color3.fromHex'#d0d7de',
DialogInput = Color3.fromHex'#ffffff',
DialogInputLine = Color3.fromHex'#0969da',
Text = Color3.fromHex'#1f2328',
SubText = Color3.fromHex'#656d76',
Hover = Color3.fromHex'#eaeef2',
HoverChange = 0.1
}
end)()
end,




[55] = function()
g(55)
return (function(...)
return {
Accent = Color3.fromHex'#0349b4',
AcrylicMain = Color3.fromHex'#ffffff',
AcrylicBorder = Color3.fromHex'#20252c',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#ffffff', Color3.fromHex'#ffffff'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#20252c',
Tab = Color3.fromHex'#0e1116',
Element = Color3.fromHex'#ffffff',
ElementBorder = Color3.fromHex'#20252c',
InElementBorder = Color3.fromHex'#0349b4',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#0349b4',
ToggleToggled = Color3.fromHex'#ffffff',
SliderRail = Color3.fromHex'#0349b4',
DropdownFrame = Color3.fromHex'#ffffff',
DropdownHolder = Color3.fromHex'#ffffff',
DropdownBorder = Color3.fromHex'#20252c',
DropdownOption = Color3.fromHex'#0e1116',
Keybind = Color3.fromHex'#ffffff',
Input = Color3.fromHex'#ffffff',
InputFocused = Color3.fromHex'#ffffff',
InputIndicator = Color3.fromHex'#66707b',
Dialog = Color3.fromHex'#ffffff',
DialogHolder = Color3.fromHex'#ffffff',
DialogHolderLine = Color3.fromHex'#20252c',
DialogButton = Color3.fromHex'#ffffff',
DialogButtonBorder = Color3.fromHex'#20252c',
DialogBorder = Color3.fromHex'#20252c',
DialogInput = Color3.fromHex'#ffffff',
DialogInputLine = Color3.fromHex'#0349b4',
Text = Color3.fromHex'#0e1116',
SubText = Color3.fromHex'#66707b',
Hover = Color3.fromHex'#e7ecf0',
HoverChange = 0.1
}
end)()
end,




[56] = function()
g(56)
return (function(...)
return {
Accent = Color3.fromHex'2188ff',
AcrylicMain = Color3.fromHex'f6f8fa',
AcrylicBorder = Color3.fromHex'e1e4e8',
AcrylicGradient = ColorSequence.new(Color3.fromHex'f6f8fa', Color3.fromHex'f6f8fa'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'e1e4e8',
Tab = Color3.fromHex'2f363d',
Element = Color3.fromHex'fafbfc',
ElementBorder = Color3.fromHex'e1e4e8',
InElementBorder = Color3.fromHex'2188ff',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'2188ff',
ToggleToggled = Color3.fromHex'fafbfc',
SliderRail = Color3.fromHex'2188ff',
DropdownFrame = Color3.fromHex'fafbfc',
DropdownHolder = Color3.fromHex'fafbfc',
DropdownBorder = Color3.fromHex'e1e4e8',
DropdownOption = Color3.fromHex'2f363d',
Keybind = Color3.fromHex'fafbfc',
Input = Color3.fromHex'fafbfc',
InputFocused = Color3.fromHex'fafbfc',
InputIndicator = Color3.fromHex'959da5',
Dialog = Color3.fromHex'fafbfc',
DialogHolder = Color3.fromHex'fafbfc',
DialogHolderLine = Color3.fromHex'e1e4e8',
DialogButton = Color3.fromHex'#fafbfc',
DialogButtonBorder = Color3.fromHex'#20252c',
DialogBorder = Color3.fromHex'e1e4e8',
DialogInput = Color3.fromHex'fafbfc',
DialogInputLine = Color3.fromHex'2188ff',
Text = Color3.fromHex'24292e',
SubText = Color3.fromHex'6a737d',
Hover = Color3.fromHex'ebf0f4',
HoverChange = 0.1
}
end)()
end,




[57] = function()
g(57)
return (function(...)
return {
Accent = Color3.fromHex'#a57a4c',
AcrylicMain = Color3.fromHex'#221a0f',
AcrylicBorder = Color3.fromHex'#5e452b',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#221a0f', Color3.fromHex'#221a0f'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#51412c',
Tab = Color3.fromHex'#d3af86',
Element = Color3.fromHex'#51412c',
ElementBorder = Color3.fromHex'#5e452b',
InElementBorder = Color3.fromHex'#a57a4c',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#a57a4c',
ToggleToggled = Color3.fromHex'#51412c',
SliderRail = Color3.fromHex'#a57a4c',
DropdownFrame = Color3.fromHex'#51412c',
DropdownHolder = Color3.fromHex'#51412c',
DropdownBorder = Color3.fromHex'#5e452b',
DropdownOption = Color3.fromHex'#d3af86',
Keybind = Color3.fromHex'#51412c',
Input = Color3.fromHex'#51412c',
InputFocused = Color3.fromHex'#51412c',
InputIndicator = Color3.fromHex'#a57a4c',
Dialog = Color3.fromHex'#362712',
DialogHolder = Color3.fromHex'#221a14',
DialogHolderLine = Color3.fromHex'#5e452b',
DialogButton = Color3.fromHex'#6e583b',
DialogButtonBorder = Color3.fromHex'#5e452b',
DialogBorder = Color3.fromHex'#5e452b',
DialogInput = Color3.fromHex'#51412c',
DialogInputLine = Color3.fromHex'#a57a4c',
Text = Color3.fromHex'#d3af86',
SubText = Color3.fromHex'#a57a4c',
Hover = Color3.fromHex'#7c5021',
HoverChange = 0.1
}
end)()
end,




[58] = function()
g(58)
return (function(...)
return {
Accent = Color3.fromRGB(0, 103, 192),
AcrylicMain = Color3.fromRGB(200, 200, 200),
AcrylicBorder = Color3.fromRGB(120, 120, 120),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
AcrylicNoise = 0.96,
TitleBarLine = Color3.fromRGB(160, 160, 160),
Tab = Color3.fromRGB(90, 90, 90),
Element = Color3.fromRGB(255, 255, 255),
ElementBorder = Color3.fromRGB(180, 180, 180),
InElementBorder = Color3.fromRGB(150, 150, 150),
ElementTransparency = 0.65,
ToggleSlider = Color3.fromRGB(40, 40, 40),
ToggleToggled = Color3.fromRGB(255, 255, 255),
SliderRail = Color3.fromRGB(40, 40, 40),
DropdownFrame = Color3.fromRGB(200, 200, 200),
DropdownHolder = Color3.fromRGB(240, 240, 240),
DropdownBorder = Color3.fromRGB(200, 200, 200),
DropdownOption = Color3.fromRGB(150, 150, 150),
Keybind = Color3.fromRGB(120, 120, 120),
Input = Color3.fromRGB(200, 200, 200),
InputFocused = Color3.fromRGB(100, 100, 100),
InputIndicator = Color3.fromRGB(80, 80, 80),
Dialog = Color3.fromRGB(255, 255, 255),
DialogHolder = Color3.fromRGB(240, 240, 240),
DialogHolderLine = Color3.fromRGB(228, 228, 228),
DialogButton = Color3.fromRGB(255, 255, 255),
DialogButtonBorder = Color3.fromRGB(190, 190, 190),
DialogBorder = Color3.fromRGB(140, 140, 140),
DialogInput = Color3.fromRGB(250, 250, 250),
DialogInputLine = Color3.fromRGB(160, 160, 160),
Text = Color3.fromRGB(41, 41, 41),
SubText = Color3.fromRGB(40, 40, 40),
Hover = Color3.fromRGB(50, 50, 50),
HoverChange = 0.16
}
end)()
end,




[59] = function()
g(59)
return (function(...)
return {
Accent = Color3.fromHex'#75715E',
AcrylicMain = Color3.fromHex'#272822',
AcrylicBorder = Color3.fromHex'#1e1f1c',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#272822', Color3.fromHex'#272822'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#1e1f1c',
Tab = Color3.fromHex'#f8f8f2',
Element = Color3.fromHex'#414339',
ElementBorder = Color3.fromHex'#75715E',
InElementBorder = Color3.fromHex'#75715E',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#75715E',
ToggleToggled = Color3.fromHex'#272822',
SliderRail = Color3.fromHex'#75715E',
DropdownFrame = Color3.fromHex'#414339',
DropdownHolder = Color3.fromHex'#1e1f1c',
DropdownBorder = Color3.fromHex'#75715E',
DropdownOption = Color3.fromHex'#f8f8f2',
Keybind = Color3.fromHex'#414339',
Input = Color3.fromHex'#414339',
InputFocused = Color3.fromHex'#414339',
InputIndicator = Color3.fromHex'#90908a',
Dialog = Color3.fromHex'#1e1f1c',
DialogHolder = Color3.fromHex'#1e1f1c',
DialogHolderLine = Color3.fromHex'#414339',
DialogButton = Color3.fromHex'#414339',
DialogButtonBorder = Color3.fromHex'#75715E',
DialogBorder = Color3.fromHex'#75715E',
DialogInput = Color3.fromHex'#414339',
DialogInputLine = Color3.fromHex'#75715E',
Text = Color3.fromHex'#f8f8f2',
SubText = Color3.fromHex'#88846f',
Hover = Color3.fromHex'#3e3d32',
HoverChange = 0.1
}
end)()
end,




[60] = function()
g(60)
return (function(...)
return {
Accent = Color3.fromHex'#3655b5',
AcrylicMain = Color3.fromHex'#1e1e1e',
AcrylicBorder = Color3.fromHex'#303030',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1e1e1e', Color3.fromHex'#1e1e1e'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#303030',
Tab = Color3.fromHex'#d8d8d8',
Element = Color3.fromHex'#525252',
ElementBorder = Color3.fromHex'#505050',
InElementBorder = Color3.fromHex'#3655b5',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#3655b5',
ToggleToggled = Color3.fromHex'#525252',
SliderRail = Color3.fromHex'#3655b5',
DropdownFrame = Color3.fromHex'#525252',
DropdownHolder = Color3.fromHex'#525252',
DropdownBorder = Color3.fromHex'#505050',
DropdownOption = Color3.fromHex'#c5c8c6',
Keybind = Color3.fromHex'#525252',
Input = Color3.fromHex'#525252',
InputFocused = Color3.fromHex'#525252',
InputIndicator = Color3.fromHex'#949494',
Dialog = Color3.fromHex'#272727',
DialogHolder = Color3.fromHex'#272727',
DialogHolderLine = Color3.fromHex'#505050',
DialogButton = Color3.fromHex'#565656',
DialogButtonBorder = Color3.fromHex'#505050',
DialogBorder = Color3.fromHex'#505050',
DialogInput = Color3.fromHex'#525252',
DialogInputLine = Color3.fromHex'#3655b5',
Text = Color3.fromHex'#c5c8c6',
SubText = Color3.fromHex'#9A9B99',
Hover = Color3.fromHex'#444444',
HoverChange = 0.1
}
end)()
end,




[61] = function()
g(61)
return (function(...)
return {
Accent = Color3.fromHex'#528bff',
AcrylicMain = Color3.fromHex'#16171D',
AcrylicBorder = Color3.fromHex'#181A1F',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#16171D', Color3.fromHex'#16171D'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#181A1F',
Tab = Color3.fromHex'#f8f8f0',
Element = Color3.fromHex'#1d1f23',
ElementBorder = Color3.fromHex'#181A11',
InElementBorder = Color3.fromHex'#528bff',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#528bff',
ToggleToggled = Color3.fromHex'#16171D',
SliderRail = Color3.fromHex'#528bff',
DropdownFrame = Color3.fromHex'#1d1f23',
DropdownHolder = Color3.fromHex'#21252B',
DropdownBorder = Color3.fromHex'#181A11',
DropdownOption = Color3.fromHex'#d7dae0',
Keybind = Color3.fromHex'#1d1f23',
Input = Color3.fromHex'#1d1f23',
InputFocused = Color3.fromHex'#1d1f23',
InputIndicator = Color3.fromHex'#495162',
Dialog = Color3.fromHex'#21252B',
DialogHolder = Color3.fromHex'#21252B',
DialogHolderLine = Color3.fromHex'#181A1F',
DialogButton = Color3.fromHex'#1d1f23',
DialogButtonBorder = Color3.fromHex'#181A11',
DialogBorder = Color3.fromHex'#181A1F',
DialogInput = Color3.fromHex'#1d1f23',
DialogInputLine = Color3.fromHex'#528bff',
Text = Color3.fromHex'#f8f8f0',
SubText = Color3.fromHex'#5c6370',
Hover = Color3.fromHex'#292d35',
HoverChange = 0.1
}
end)()
end,




[62] = function()
g(62)
return (function(...)
return {
Accent = Color3.fromHex'#F92672',
AcrylicMain = Color3.fromHex'#272822',
AcrylicBorder = Color3.fromHex'#414339',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#272822', Color3.fromHex'#1e1f1c'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#414339',
Tab = Color3.fromHex'#f8f8f2',
Element = Color3.fromHex'#414339',
ElementBorder = Color3.fromHex'#75715E',
InElementBorder = Color3.fromHex'#F92672',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#F92672',
ToggleToggled = Color3.fromHex'#414339',
SliderRail = Color3.fromHex'#75715E',
DropdownFrame = Color3.fromHex'#414339',
DropdownHolder = Color3.fromHex'#1e1f1c',
DropdownBorder = Color3.fromHex'#75715E',
DropdownOption = Color3.fromHex'#f8f8f2',
Keybind = Color3.fromHex'#414339',
Input = Color3.fromHex'#414339',
InputFocused = Color3.fromHex'#414339',
InputIndicator = Color3.fromHex'#90908a',
Dialog = Color3.fromHex'#1e1f1c',
DialogHolder = Color3.fromHex'#1e1f1c',
DialogHolderLine = Color3.fromHex'#414339',
DialogButton = Color3.fromHex'#414339',
DialogButtonBorder = Color3.fromHex'#75715E',
DialogBorder = Color3.fromHex'#75715E',
DialogInput = Color3.fromHex'#414339',
DialogInputLine = Color3.fromHex'#F92672',
Text = Color3.fromHex'#f8f8f2',
SubText = Color3.fromHex'#88846f',
Hover = Color3.fromHex'#3e3d32',
HoverChange = 0.1
}
end)()
end,




[63] = function()
g(63)
return (function(...)
return {
Accent = Color3.fromHex'#9769dc',
AcrylicMain = Color3.fromHex'#F5F5F5',
AcrylicBorder = Color3.fromHex'#c4b7d7',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#F5F5F5', Color3.fromHex'#F5F5F5'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#c4b7d7',
Tab = Color3.fromHex'#705697',
Element = Color3.fromHex'#F2F2F2',
ElementBorder = Color3.fromHex'#adafb7',
InElementBorder = Color3.fromHex'#9769dc',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#705697',
ToggleToggled = Color3.fromHex'#F5F5F5',
SliderRail = Color3.fromHex'#705697',
DropdownFrame = Color3.fromHex'#F5F5F5',
DropdownHolder = Color3.fromHex'#F5F5F5',
DropdownBorder = Color3.fromHex'#adafb7',
DropdownOption = Color3.fromHex'#333333',
Keybind = Color3.fromHex'#F5F5F5',
Input = Color3.fromHex'#F5F5F5',
InputFocused = Color3.fromHex'#F5F5F5',
InputIndicator = Color3.fromHex'#AAAAAA',
Dialog = Color3.fromHex'#F2F8FC',
DialogHolder = Color3.fromHex'#F2F8FC',
DialogHolderLine = Color3.fromHex'#705697',
DialogButton = Color3.fromHex'#F5F5F5',
DialogButtonBorder = Color3.fromHex'#adafb7',
DialogBorder = Color3.fromHex'#705697',
DialogInput = Color3.fromHex'#F5F5F5',
DialogInputLine = Color3.fromHex'#9769dc',
Text = Color3.fromHex'#333333',
SubText = Color3.fromHex'#6D705B',
Hover = Color3.fromHex'#e0e0e0',
HoverChange = 0.1
}
end)()
end,




[64] = function()
g(64)
return (function(...)
return {
Accent = Color3.fromRGB(180, 55, 90),
AcrylicMain = Color3.fromRGB(40, 40, 40),
AcrylicBorder = Color3.fromRGB(130, 90, 110),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(190, 60, 135), Color3.fromRGB(165, 50, 70)),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromRGB(140, 85, 105),
Tab = Color3.fromRGB(180, 140, 160),
Element = Color3.fromRGB(200, 120, 170),
ElementBorder = Color3.fromRGB(110, 70, 85),
InElementBorder = Color3.fromRGB(120, 90, 90),
ElementTransparency = 0.86,
ToggleSlider = Color3.fromRGB(200, 120, 170),
ToggleToggled = Color3.fromRGB(0, 0, 0),
SliderRail = Color3.fromRGB(200, 120, 170),
DropdownFrame = Color3.fromRGB(200, 160, 180),
DropdownHolder = Color3.fromRGB(120, 50, 75),
DropdownBorder = Color3.fromRGB(90, 40, 55),
DropdownOption = Color3.fromRGB(200, 120, 170),
Keybind = Color3.fromRGB(200, 120, 170),
Input = Color3.fromRGB(200, 120, 170),
InputFocused = Color3.fromRGB(20, 10, 30),
InputIndicator = Color3.fromRGB(170, 150, 190),
Dialog = Color3.fromRGB(120, 50, 75),
DialogHolder = Color3.fromRGB(95, 40, 60),
DialogHolderLine = Color3.fromRGB(90, 35, 55),
DialogButton = Color3.fromRGB(120, 50, 75),
DialogButtonBorder = Color3.fromRGB(155, 90, 115),
DialogBorder = Color3.fromRGB(100, 70, 90),
DialogInput = Color3.fromRGB(135, 55, 80),
DialogInputLine = Color3.fromRGB(190, 160, 180),
Text = Color3.fromRGB(240, 240, 240),
SubText = Color3.fromRGB(170, 170, 170),
Hover = Color3.fromRGB(200, 120, 170),
HoverChange = 0.04
}
end)()
end,




[65] = function()
g(65)
return (function(...)
return {
Accent = Color3.fromHex'#2AA198',
AcrylicMain = Color3.fromHex'#002B36',
AcrylicBorder = Color3.fromHex'#073642',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#002B36', Color3.fromHex'#002B36'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#2AA198',
Tab = Color3.fromHex'#839496',
Element = Color3.fromHex'#003847',
ElementBorder = Color3.fromHex'#2AA198',
InElementBorder = Color3.fromHex'#2AA198',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#2AA198',
ToggleToggled = Color3.fromHex'#002B36',
SliderRail = Color3.fromHex'#2AA198',
DropdownFrame = Color3.fromHex'#00212B',
DropdownHolder = Color3.fromHex'#00212B',
DropdownBorder = Color3.fromHex'#2AA198',
DropdownOption = Color3.fromHex'#839496',
Keybind = Color3.fromHex'#003847',
Input = Color3.fromHex'#003847',
InputFocused = Color3.fromHex'#003847',
InputIndicator = Color3.fromHex'#93A1A1',
Dialog = Color3.fromHex'#00212B',
DialogHolder = Color3.fromHex'#002B36',
DialogHolderLine = Color3.fromHex'#073642',
DialogButton = Color3.fromHex'#003847',
DialogButtonBorder = Color3.fromHex'#2AA198',
DialogBorder = Color3.fromHex'#2AA198',
DialogInput = Color3.fromHex'#003847',
DialogInputLine = Color3.fromHex'#2AA198',
Text = Color3.fromHex'#839496',
SubText = Color3.fromHex'#586E75',
Hover = Color3.fromHex'#004454',
HoverChange = 0.1
}
end)()
end,




[66] = function()
g(66)
return (function(...)
return {
Accent = Color3.fromHex'#b58900',
AcrylicMain = Color3.fromHex'#FDF6E3',
AcrylicBorder = Color3.fromHex'#DDD6C1',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#FDF6E3', Color3.fromHex'#FDF6E3'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#DDD6C1',
Tab = Color3.fromHex'#657B83',
Element = Color3.fromHex'#EEE8D5',
ElementBorder = Color3.fromHex'#D3AF86',
InElementBorder = Color3.fromHex'#b49471',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#b58900',
ToggleToggled = Color3.fromHex'#FDF6E3',
SliderRail = Color3.fromHex'#b58900',
DropdownFrame = Color3.fromHex'#EEE8D5',
DropdownHolder = Color3.fromHex'#EEE8D5',
DropdownBorder = Color3.fromHex'#D3AF86',
DropdownOption = Color3.fromHex'#657B83',
Keybind = Color3.fromHex'#DDD6C1',
Input = Color3.fromHex'#DDD6C1',
InputFocused = Color3.fromHex'#DDD6C1',
InputIndicator = Color3.fromHex'#586E75',
Dialog = Color3.fromHex'#EEE8D5',
DialogHolder = Color3.fromHex'#EEE8D5',
DialogHolderLine = Color3.fromHex'#DDD6C1',
DialogButton = Color3.fromHex'#AC9D57',
DialogButtonBorder = Color3.fromHex'#D3AF86',
DialogBorder = Color3.fromHex'#DDD6C1',
DialogInput = Color3.fromHex'#DDD6C1',
DialogInputLine = Color3.fromHex'#b58900',
Text = Color3.fromHex'#657B83',
SubText = Color3.fromHex'#93A1A1',
Hover = Color3.fromHex'#DFCA88',
HoverChange = 0.1
}
end)()
end,




[67] = function()
g(67)
return (function(...)
return {
Accent = Color3.fromHex'#bbdaff',
AcrylicMain = Color3.fromHex'#002451',
AcrylicBorder = Color3.fromHex'#404f7d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#002451', Color3.fromHex'#002451'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#404f7d',
Tab = Color3.fromHex'#ffffff',
Element = Color3.fromHex'#001733',
ElementBorder = Color3.fromHex'#404f7d',
InElementBorder = Color3.fromHex'#bbdaff',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#bbdaff',
ToggleToggled = Color3.fromHex'#001733',
SliderRail = Color3.fromHex'#bbdaff',
DropdownFrame = Color3.fromHex'#001733',
DropdownHolder = Color3.fromHex'#001733',
DropdownBorder = Color3.fromHex'#404f7d',
DropdownOption = Color3.fromHex'#ffffff',
Keybind = Color3.fromHex'#001733',
Input = Color3.fromHex'#001733',
InputFocused = Color3.fromHex'#001733',
InputIndicator = Color3.fromHex'#404f7d',
Dialog = Color3.fromHex'#001c40',
DialogHolder = Color3.fromHex'#001c40',
DialogHolderLine = Color3.fromHex'#404f7d',
DialogButton = Color3.fromHex'#001733',
DialogButtonBorder = Color3.fromHex'#404f7d',
DialogBorder = Color3.fromHex'#ffffff',
DialogInput = Color3.fromHex'#001733',
DialogInputLine = Color3.fromHex'#bbdaff',
Text = Color3.fromHex'#ffffff',
SubText = Color3.fromHex'#7285B7',
Hover = Color3.fromHex'#ffffff',
HoverChange = 0.1
}
end)()
end,




[68] = function()
g(68)
return (function(...)
return {
Accent = Color3.fromRGB(97, 161, 107),
AcrylicMain = Color3.fromRGB(252, 245, 228),
AcrylicBorder = Color3.fromRGB(189, 189, 189),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(252, 245, 228), Color3.fromRGB(228, 220, 200)),
AcrylicNoise = 1,
TitleBarLine = Color3.fromRGB(189, 189, 189),
Tab = Color3.fromRGB(109, 180, 120),
Element = Color3.fromRGB(255, 255, 255),
ElementBorder = Color3.fromRGB(200, 200, 200),
InElementBorder = Color3.fromRGB(191, 191, 193),
ElementTransparency = 1,
ToggleSlider = Color3.fromRGB(97, 161, 107),
ToggleToggled = Color3.fromRGB(255, 255, 255),
SliderRail = Color3.fromRGB(230, 230, 230),
DropdownFrame = Color3.fromRGB(217, 218, 220),
DropdownHolder = Color3.fromRGB(226, 220, 205),
DropdownBorder = Color3.fromRGB(185, 182, 172),
DropdownOption = Color3.fromRGB(27, 129, 229),
Keybind = Color3.fromRGB(233, 227, 211),
Input = Color3.fromRGB(255, 255, 255),
InputFocused = Color3.fromRGB(20, 10, 30),
InputIndicator = Color3.fromRGB(170, 150, 190),
Dialog = Color3.fromRGB(252, 245, 228),
DialogHolder = Color3.fromRGB(228, 220, 200),
DialogHolderLine = Color3.fromRGB(189, 189, 189),
DialogButton = Color3.fromRGB(242, 243, 245),
DialogButtonBorder = Color3.fromRGB(213, 213, 215),
DialogBorder = Color3.fromRGB(189, 189, 189),
DialogInput = Color3.fromRGB(252, 245, 228),
DialogInputLine = Color3.fromRGB(190, 160, 180),
Text = Color3.fromRGB(104, 104, 104),
SubText = Color3.fromRGB(170, 170, 170),
Hover = Color3.fromRGB(149, 149, 149),
HoverChange = 0.04
}
end)()
end,




[69] = function()
g(69)
return (function(...)
return {
Accent = Color3.fromHex'#48b258',
AcrylicMain = Color3.fromHex'#1e1e1e',
AcrylicBorder = Color3.fromHex'#444444',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1e1e1e', Color3.fromHex'#1e1e1e'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#444444',
Tab = Color3.fromHex'#dddddd',
Element = Color3.fromHex'#242424',
ElementBorder = Color3.fromHex'#404040',
InElementBorder = Color3.fromHex'#48b258',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#48b258',
ToggleToggled = Color3.fromHex'#1e1e1e',
SliderRail = Color3.fromHex'#48b258',
DropdownFrame = Color3.fromHex'#242424',
DropdownHolder = Color3.fromHex'#242424',
DropdownBorder = Color3.fromHex'#404040',
DropdownOption = Color3.fromHex'#dddddd',
Keybind = Color3.fromHex'#242424',
Input = Color3.fromHex'#242424',
InputFocused = Color3.fromHex'#242424',
InputIndicator = Color3.fromHex'#808080',
Dialog = Color3.fromHex'#242424',
DialogHolder = Color3.fromHex'#1e1e1e',
DialogHolderLine = Color3.fromHex'#404040',
DialogButton = Color3.fromHex'#242424',
DialogButtonBorder = Color3.fromHex'#404040',
DialogBorder = Color3.fromHex'#444444',
DialogInput = Color3.fromHex'#242424',
DialogInputLine = Color3.fromHex'#48b258',
Text = Color3.fromHex'#dddddd',
SubText = Color3.fromHex'#808080',
Hover = Color3.fromHex'#2A2D2E',
HoverChange = 0.05
}
end)()
end,




[70] = function()
g(70)
return (function(...)
return {
Accent = Color3.fromHex'#48b258',
AcrylicMain = Color3.fromHex'#1e1e1e',
AcrylicBorder = Color3.fromHex'#444444',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1e1e1e', Color3.fromHex'#1e1e1e'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#444444',
Tab = Color3.fromHex'#dddddd',
Element = Color3.fromHex'#242424',
ElementBorder = Color3.fromHex'#404040',
InElementBorder = Color3.fromHex'#48b258',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#48b258',
ToggleToggled = Color3.fromHex'#1e1e1e',
SliderRail = Color3.fromHex'#48b258',
DropdownFrame = Color3.fromHex'#242424',
DropdownHolder = Color3.fromHex'#242424',
DropdownBorder = Color3.fromHex'#404040',
DropdownOption = Color3.fromHex'#dddddd',
Keybind = Color3.fromHex'#242424',
Input = Color3.fromHex'#242424',
InputFocused = Color3.fromHex'#242424',
InputIndicator = Color3.fromHex'#808080',
Dialog = Color3.fromHex'#242424',
DialogHolder = Color3.fromHex'#1e1e1e',
DialogHolderLine = Color3.fromHex'#404040',
DialogButton = Color3.fromHex'#242424',
DialogButtonBorder = Color3.fromHex'#404040',
DialogBorder = Color3.fromHex'#444444',
DialogInput = Color3.fromHex'#242424',
DialogInputLine = Color3.fromHex'#48b258',
Text = Color3.fromHex'#dddddd',
SubText = Color3.fromHex'#808080',
Hover = Color3.fromHex'#2A2D2E',
HoverChange = 0.05
}
end)()
end,




[71] = function()
g(71)
return (function(...)
return {
Accent = Color3.fromHex'#007ACC',
AcrylicMain = Color3.fromHex'#1E1E1E',
AcrylicBorder = Color3.fromHex'#303031',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1E1E1E', Color3.fromHex'#1E1E1E'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#303031',
Tab = Color3.fromHex'#ffffff',
Element = Color3.fromHex'#222222',
ElementBorder = Color3.fromHex'#6B6B6B',
InElementBorder = Color3.fromHex'#007ACC',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#007ACC',
ToggleToggled = Color3.fromHex'#222222',
SliderRail = Color3.fromHex'#404040',
DropdownFrame = Color3.fromHex'#252526',
DropdownHolder = Color3.fromHex'#252526',
DropdownBorder = Color3.fromHex'#454545',
DropdownOption = Color3.fromHex'#CCCCCC',
Keybind = Color3.fromHex'#222222',
Input = Color3.fromHex'#222222',
InputFocused = Color3.fromHex'#222222',
InputIndicator = Color3.fromHex'#A6A6A6',
Dialog = Color3.fromHex'#252526',
DialogHolder = Color3.fromHex'#252526',
DialogHolderLine = Color3.fromHex'#454545',
DialogButton = Color3.fromHex'#222222',
DialogButtonBorder = Color3.fromHex'#454545',
DialogBorder = Color3.fromHex'#454545',
DialogInput = Color3.fromHex'#222222',
DialogInputLine = Color3.fromHex'#007ACC',
Text = Color3.fromHex'#D4D4D4',
SubText = Color3.fromHex'#BBBBBB',
Hover = Color3.fromHex'#383B3D',
HoverChange = 0.1
}
end)()
end,




[72] = function()
g(72)
return (function(...)
return {
Accent = Color3.fromHex'#007ACC',
AcrylicMain = Color3.fromHex'#FFFFFF',
AcrylicBorder = Color3.fromHex'#919191',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#FFFFFF', Color3.fromHex'#FFFFFF'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#D4D4D4',
Tab = Color3.fromHex'#333333',
Element = Color3.fromHex'#F3F3F3',
ElementBorder = Color3.fromHex'#CECECE',
InElementBorder = Color3.fromHex'#007ACC',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#007ACC',
ToggleToggled = Color3.fromHex'#FFFFFF',
SliderRail = Color3.fromHex'#007ACC',
DropdownFrame = Color3.fromHex'#FFFFFF',
DropdownHolder = Color3.fromHex'#FFFFFF',
DropdownBorder = Color3.fromHex'#CECECE',
DropdownOption = Color3.fromHex'#000000',
Keybind = Color3.fromHex'#FFFFFF',
Input = Color3.fromHex'#FFFFFF',
InputFocused = Color3.fromHex'#FFFFFF',
InputIndicator = Color3.fromHex'#767676',
Dialog = Color3.fromHex'#F3F3F3',
DialogHolder = Color3.fromHex'#FFFFFF',
DialogHolderLine = Color3.fromHex'#D4D4D4',
DialogButton = Color3.fromHex'#F3F3F3',
DialogButtonBorder = Color3.fromHex'#CECECE',
DialogBorder = Color3.fromHex'#D4D4D4',
DialogInput = Color3.fromHex'#FFFFFF',
DialogInputLine = Color3.fromHex'#007ACC',
Text = Color3.fromHex'#000000',
SubText = Color3.fromHex'#6F6F6F',
Hover = Color3.fromHex'#E8E8E8',
HoverChange = 0.1
}
end)()
end,




[73] = function()
g(73)
return (function(...)
return {
Accent = Color3.fromHex'#569cd6',
AcrylicMain = Color3.fromHex'#000000',
AcrylicBorder = Color3.fromHex'#FFFFFF',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#000000', Color3.fromHex'#000000'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#FFFFFF',
Tab = Color3.fromHex'#FFFFFF',
Element = Color3.fromHex'#000000',
ElementBorder = Color3.fromHex'#FFFFFF',
InElementBorder = Color3.fromHex'#569cd6',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#569cd6',
ToggleToggled = Color3.fromHex'#000000',
SliderRail = Color3.fromHex'#569cd6',
DropdownFrame = Color3.fromHex'#000000',
DropdownHolder = Color3.fromHex'#000000',
DropdownBorder = Color3.fromHex'#FFFFFF',
DropdownOption = Color3.fromHex'#FFFFFF',
Keybind = Color3.fromHex'#000000',
Input = Color3.fromHex'#000000',
InputFocused = Color3.fromHex'#000000',
InputIndicator = Color3.fromHex'#7c7c7c',
Dialog = Color3.fromHex'#000000',
DialogHolder = Color3.fromHex'#000000',
DialogHolderLine = Color3.fromHex'#FFFFFF',
DialogButton = Color3.fromHex'#000000',
DialogButtonBorder = Color3.fromHex'#FFFFFF',
DialogBorder = Color3.fromHex'#FFFFFF',
DialogInput = Color3.fromHex'#000000',
DialogInputLine = Color3.fromHex'#569cd6',
Text = Color3.fromHex'#FFFFFF',
SubText = Color3.fromHex'#9D9D9D',
Hover = Color3.fromHex'#383a49',
HoverChange = 0.1
}
end)()
end,




[74] = function()
g(74)
return (function(...)
return {
Accent = Color3.fromHex'#0078D4',
AcrylicMain = Color3.fromHex'#181818',
AcrylicBorder = Color3.fromHex'#2B2B2B',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#181818', Color3.fromHex'#181818'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#2B2B2B',
Tab = Color3.fromHex'#FFFFFF',
Element = Color3.fromHex'#313131',
ElementBorder = Color3.fromHex'#3C3C3C',
InElementBorder = Color3.fromHex'#0078D4',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#0078D4',
ToggleToggled = Color3.fromHex'#313131',
SliderRail = Color3.fromHex'#0078D4',
DropdownFrame = Color3.fromHex'#313131',
DropdownHolder = Color3.fromHex'#313131',
DropdownBorder = Color3.fromHex'#3C3C3C',
DropdownOption = Color3.fromHex'#CCCCCC',
Keybind = Color3.fromHex'#313131',
Input = Color3.fromHex'#313131',
InputFocused = Color3.fromHex'#313131',
InputIndicator = Color3.fromHex'#989898',
Dialog = Color3.fromHex'#202020',
DialogHolder = Color3.fromHex'#1F1F1F',
DialogHolderLine = Color3.fromHex'#2B2B2B',
DialogButton = Color3.fromHex'#313131',
DialogButtonBorder = Color3.fromHex'#3C3C3C',
DialogBorder = Color3.fromHex'#2B2B2B',
DialogInput = Color3.fromHex'#313131',
DialogInputLine = Color3.fromHex'#0078D4',
Text = Color3.fromHex'#CCCCCC',
SubText = Color3.fromHex'#9D9D9D',
Hover = Color3.fromHex'#3C3C3C',
HoverChange = 0.1
}
end)()
end,




[75] = function()
g(75)
return (function(...)
return {
Accent = Color3.fromHex'#DCDCAA',
AcrylicMain = Color3.fromHex'#1E1E1E',
AcrylicBorder = Color3.fromHex'#444444',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#1E1E1E', Color3.fromHex'#1E1E1E'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#444444',
Tab = Color3.fromHex'#CCCCCC',
Element = Color3.fromHex'#2D2D2D',
ElementBorder = Color3.fromHex'#404040',
InElementBorder = Color3.fromHex'#DCDCAA',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#4EC9B0',
ToggleToggled = Color3.fromHex'#1E1E1E',
SliderRail = Color3.fromHex'#4EC9B0',
DropdownFrame = Color3.fromHex'#2D2D2D',
DropdownHolder = Color3.fromHex'#252526',
DropdownBorder = Color3.fromHex'#404040',
DropdownOption = Color3.fromHex'#9CDCFE',
Keybind = Color3.fromHex'#2D2D2D',
Input = Color3.fromHex'#3C3C3C',
InputFocused = Color3.fromHex'#3C3C3C',
InputIndicator = Color3.fromHex'#808080',
Dialog = Color3.fromHex'#252526',
DialogHolder = Color3.fromHex'#1E1E1E',
DialogHolderLine = Color3.fromHex'#404040',
DialogButton = Color3.fromHex'#2D2D2D',
DialogButtonBorder = Color3.fromHex'#404040',
DialogBorder = Color3.fromHex'#444444',
DialogInput = Color3.fromHex'#3C3C3C',
DialogInputLine = Color3.fromHex'#DCDCAA',
Text = Color3.fromHex'#D4D4D4',
SubText = Color3.fromHex'#808080',
Hover = Color3.fromHex'#2A2D2E',
HoverChange = 0.05
}
end)()
end,




[76] = function()
g(76)
return (function(...)
return {
Accent = Color3.fromHex'#5e2cbc',
AcrylicMain = Color3.fromHex'#ffffff',
AcrylicBorder = Color3.fromHex'#292929',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#ffffff', Color3.fromHex'#ffffff'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#292929',
Tab = Color3.fromHex'#000000',
Element = Color3.fromHex'#ffffff',
ElementBorder = Color3.fromHex'#515151',
InElementBorder = Color3.fromHex'#5e2cbc',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#0F4A85',
ToggleToggled = Color3.fromHex'#ffffff',
SliderRail = Color3.fromHex'#0F4A85',
DropdownFrame = Color3.fromHex'#ffffff',
DropdownHolder = Color3.fromHex'#ffffff',
DropdownBorder = Color3.fromHex'#515151',
DropdownOption = Color3.fromHex'#001080',
Keybind = Color3.fromHex'#ffffff',
Input = Color3.fromHex'#ffffff',
InputFocused = Color3.fromHex'#ffffff',
InputIndicator = Color3.fromHex'#515151',
Dialog = Color3.fromHex'#ffffff',
DialogHolder = Color3.fromHex'#ffffff',
DialogHolderLine = Color3.fromHex'#515151',
DialogButton = Color3.fromHex'#ffffff',
DialogButtonBorder = Color3.fromHex'#515151',
DialogBorder = Color3.fromHex'#292929',
DialogInput = Color3.fromHex'#ffffff',
DialogInputLine = Color3.fromHex'#5e2cbc',
Text = Color3.fromHex'#292929',
SubText = Color3.fromHex'#515151',
Hover = Color3.fromHex'#dddddd',
HoverChange = 0.1
}
end)()
end,




[77] = function()
g(77)
return (function(...)
return {
Accent = Color3.fromHex'#005FB8',
AcrylicMain = Color3.fromHex'#F8F8F8',
AcrylicBorder = Color3.fromHex'#E5E5E5',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#F8F8F8', Color3.fromHex'#F8F8F8'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#E5E5E5',
Tab = Color3.fromHex'#1F1F1F',
Element = Color3.fromHex'#E5E5E5',
ElementBorder = Color3.fromHex'#CECECE',
InElementBorder = Color3.fromHex'#005FB8',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#005FB8',
ToggleToggled = Color3.fromHex'#FFFFFF',
SliderRail = Color3.fromHex'#005FB8',
DropdownFrame = Color3.fromHex'#FFFFFF',
DropdownHolder = Color3.fromHex'#FFFFFF',
DropdownBorder = Color3.fromHex'#CECECE',
DropdownOption = Color3.fromHex'#3B3B3B',
Keybind = Color3.fromHex'#FFFFFF',
Input = Color3.fromHex'#FFFFFF',
InputFocused = Color3.fromHex'#FFFFFF',
InputIndicator = Color3.fromHex'#767676',
Dialog = Color3.fromHex'#F8F8F8',
DialogHolder = Color3.fromHex'#FFFFFF',
DialogHolderLine = Color3.fromHex'#E5E5E5',
DialogButton = Color3.fromHex'#E5E5E5',
DialogButtonBorder = Color3.fromHex'#CECECE',
DialogBorder = Color3.fromHex'#E5E5E5',
DialogInput = Color3.fromHex'#FFFFFF',
DialogInputLine = Color3.fromHex'#005FB8',
Text = Color3.fromHex'#3B3B3B',
SubText = Color3.fromHex'#616161',
Hover = Color3.fromHex'#F2F2F2',
HoverChange = 0.1
}
end)()
end,




[78] = function()
g(78)
return (function(...)
return {
Accent = Color3.fromHex'#795E26',
AcrylicMain = Color3.fromHex'#FFFFFF',
AcrylicBorder = Color3.fromHex'#D4D4D4',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#FFFFFF', Color3.fromHex'#FFFFFF'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#D4D4D4',
Tab = Color3.fromHex'#000000',
Element = Color3.fromHex'#F3F3F3',
ElementBorder = Color3.fromHex'#CECECE',
InElementBorder = Color3.fromHex'#795E26',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#795E26',
ToggleToggled = Color3.fromHex'#FFFFFF',
SliderRail = Color3.fromHex'#795E26',
DropdownFrame = Color3.fromHex'#FFFFFF',
DropdownHolder = Color3.fromHex'#FFFFFF',
DropdownBorder = Color3.fromHex'#CECECE',
DropdownOption = Color3.fromHex'#001080',
Keybind = Color3.fromHex'#FFFFFF',
Input = Color3.fromHex'#FFFFFF',
InputFocused = Color3.fromHex'#FFFFFF',
InputIndicator = Color3.fromHex'#767676',
Dialog = Color3.fromHex'#F3F3F3',
DialogHolder = Color3.fromHex'#FFFFFF',
DialogHolderLine = Color3.fromHex'#D4D4D4',
DialogButton = Color3.fromHex'#F3F3F3',
DialogButtonBorder = Color3.fromHex'#CECECE',
DialogBorder = Color3.fromHex'#D4D4D4',
DialogInput = Color3.fromHex'#FFFFFF',
DialogInputLine = Color3.fromHex'#795E26',
Text = Color3.fromHex'#000000',
SubText = Color3.fromHex'#6F6F6F',
Hover = Color3.fromHex'#E8E8E8',
HoverChange = 0.1
}
end)()
end,




[79] = function()
g(79)
return (function(...)
return {
Accent = Color3.fromHex'#cc3333',
AcrylicMain = Color3.fromHex'#580000',
AcrylicBorder = Color3.fromHex'#ff6666',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#580000', Color3.fromHex'#580000'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#772222',
Tab = Color3.fromHex'#F8F8F8',
Element = Color3.fromHex'#580000',
ElementBorder = Color3.fromHex'#ff6666',
InElementBorder = Color3.fromHex'#cc0000',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#cc3333',
ToggleToggled = Color3.fromHex'#300000',
SliderRail = Color3.fromHex'#cc3333',
DropdownFrame = Color3.fromHex'#580000',
DropdownHolder = Color3.fromHex'#580000',
DropdownBorder = Color3.fromHex'#220000',
DropdownOption = Color3.fromHex'#F8F8F8',
Keybind = Color3.fromHex'#580000',
Input = Color3.fromHex'#580000',
InputFocused = Color3.fromHex'#580000',
InputIndicator = Color3.fromHex'#c10000',
Dialog = Color3.fromHex'#300000',
DialogHolder = Color3.fromHex'#300000',
DialogHolderLine = Color3.fromHex'#ff0000',
DialogButton = Color3.fromHex'#833333',
DialogButtonBorder = Color3.fromHex'#662222',
DialogBorder = Color3.fromHex'#220000',
DialogInput = Color3.fromHex'#580000',
DialogInputLine = Color3.fromHex'#cc3333',
Text = Color3.fromHex'#F8F8F8',
SubText = Color3.fromHex'#e7c0c0',
Hover = Color3.fromHex'#800000',
HoverChange = 0.1
}
end)()
end,




[80] = function()
g(80)
return (function(...)
return {
Accent = Color3.fromHex'#7b36e2',
AcrylicMain = Color3.fromHex'#110e1a',
AcrylicBorder = Color3.fromHex'#444444',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#110e1a', Color3.fromHex'#110e1a'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#444444',
Tab = Color3.fromHex'#CCCCCC',
Element = Color3.fromHex'#2D2D2D',
ElementBorder = Color3.fromHex'#404040',
InElementBorder = Color3.fromHex'#7b36e2',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#7b36e2',
ToggleToggled = Color3.fromHex'#110e1a',
SliderRail = Color3.fromHex'#7b36e2',
DropdownFrame = Color3.fromHex'#2D2D2D',
DropdownHolder = Color3.fromHex'#252526',
DropdownBorder = Color3.fromHex'#404040',
DropdownOption = Color3.fromHex'#a497b5',
Keybind = Color3.fromHex'#2D2D2D',
Input = Color3.fromHex'#3C3C3C',
InputFocused = Color3.fromHex'#3C3C3C',
InputIndicator = Color3.fromHex'#808080',
Dialog = Color3.fromHex'#2a1c3e',
DialogHolder = Color3.fromHex'#150E33',
DialogHolderLine = Color3.fromHex'#100422',
DialogButton = Color3.fromHex'#2D2D2D',
DialogButtonBorder = Color3.fromHex'#404040',
DialogBorder = Color3.fromHex'#444444',
DialogInput = Color3.fromHex'#3C3C3C',
DialogInputLine = Color3.fromHex'#7b36e2',
Text = Color3.fromHex'#a497b5',
SubText = Color3.fromHex'#60576f',
Hover = Color3.fromHex'#2A2D2E',
HoverChange = 0.05
}
end)()
end,




[81] = function()
g(81)
return (function(...)
return {
Accent = Color3.fromHex'#7b36e2',
AcrylicMain = Color3.fromHex'#110e1a',
AcrylicBorder = Color3.fromHex'#444444',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#110e1a', Color3.fromHex'#110e1a'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#444444',
Tab = Color3.fromHex'#CCCCCC',
Element = Color3.fromHex'#2D2D2D',
ElementBorder = Color3.fromHex'#404040',
InElementBorder = Color3.fromHex'#7b36e2',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#7b36e2',
ToggleToggled = Color3.fromHex'#110e1a',
SliderRail = Color3.fromHex'#7b36e2',
DropdownFrame = Color3.fromHex'#2D2D2D',
DropdownHolder = Color3.fromHex'#252526',
DropdownBorder = Color3.fromHex'#404040',
DropdownOption = Color3.fromHex'#a497b5',
Keybind = Color3.fromHex'#2D2D2D',
Input = Color3.fromHex'#3C3C3C',
InputFocused = Color3.fromHex'#3C3C3C',
InputIndicator = Color3.fromHex'#808080',
Dialog = Color3.fromHex'#2a1c3e',
DialogHolder = Color3.fromHex'#110e1a',
DialogHolderLine = Color3.fromHex'#100422',
DialogButton = Color3.fromHex'#2D2D2D',
DialogButtonBorder = Color3.fromHex'#404040',
DialogBorder = Color3.fromHex'#444444',
DialogInput = Color3.fromHex'#3C3C3C',
DialogInputLine = Color3.fromHex'#7b36e2',
Text = Color3.fromHex'#a497b5',
SubText = Color3.fromHex'#60576f',
Hover = Color3.fromHex'#2A2D2E',
HoverChange = 0.05
}
end)()
end,




[82] = function()
g(82)
return (function(...)
return {
Accent = Color3.fromHex'#165fb3',
AcrylicMain = Color3.fromHex'#21252b',
AcrylicBorder = Color3.fromHex'#383838',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#21252b', Color3.fromHex'#21252b'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#383838',
Tab = Color3.fromHex'#d3d0c8',
Element = Color3.fromHex'#2d333c',
ElementBorder = Color3.fromHex'#383838',
InElementBorder = Color3.fromHex'#165fb3',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#165fb3',
ToggleToggled = Color3.fromHex'#21252b',
SliderRail = Color3.fromHex'#165fb3',
DropdownFrame = Color3.fromHex'#2d333c',
DropdownHolder = Color3.fromHex'#1e2228',
DropdownBorder = Color3.fromHex'#383838',
DropdownOption = Color3.fromHex'#d3d0c8',
Keybind = Color3.fromHex'#2d333c',
Input = Color3.fromHex'#2d333c',
InputFocused = Color3.fromHex'#2d333c',
InputIndicator = Color3.fromHex'#747369',
Dialog = Color3.fromHex'#21252b',
DialogHolder = Color3.fromHex'#1E2228',
DialogHolderLine = Color3.fromHex'#383838',
DialogButton = Color3.fromHex'#2d333c',
DialogButtonBorder = Color3.fromHex'#383838',
DialogBorder = Color3.fromHex'#383838',
DialogInput = Color3.fromHex'#2d333c',
DialogInputLine = Color3.fromHex'#165fb3',
Text = Color3.fromHex'#d3d0c8',
SubText = Color3.fromHex'#747369',
Hover = Color3.fromHex'#383838',
HoverChange = 0.05
}
end)()
end,




[83] = function()
g(83)
return (function(...)
return {
Accent = Color3.fromHex'#165fb3',
AcrylicMain = Color3.fromHex'#191c28',
AcrylicBorder = Color3.fromHex'#191c28',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#191c28', Color3.fromHex'#191c28'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#191c28',
Tab = Color3.fromHex'#d3d0c8',
Element = Color3.fromHex'#191c28',
ElementBorder = Color3.fromHex'#191c28',
InElementBorder = Color3.fromHex'#165fb3',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#165fb3',
ToggleToggled = Color3.fromHex'#191c28',
SliderRail = Color3.fromHex'#165fb3',
DropdownFrame = Color3.fromHex'#191c28',
DropdownHolder = Color3.fromHex'#191c28',
DropdownBorder = Color3.fromHex'#191c28',
DropdownOption = Color3.fromHex'#d3d0c8',
Keybind = Color3.fromHex'#191c28',
Input = Color3.fromHex'#191c28',
InputFocused = Color3.fromHex'#191c28',
InputIndicator = Color3.fromHex'#747369',
Dialog = Color3.fromHex'#191c28',
DialogHolder = Color3.fromHex'#191c28',
DialogHolderLine = Color3.fromHex'#191c28',
DialogButton = Color3.fromHex'#191c28',
DialogButtonBorder = Color3.fromHex'#191c28',
DialogBorder = Color3.fromHex'#191c28',
DialogInput = Color3.fromHex'#191c28',
DialogInputLine = Color3.fromHex'#165fb3',
Text = Color3.fromHex'#d3d0c8',
SubText = Color3.fromHex'#747369',
Hover = Color3.fromHex'#464870',
HoverChange = 0.05
}
end)()
end,




[84] = function()
g(84)
return (function(...)
return {
Accent = Color3.fromHex'#0f96ff',
AcrylicMain = Color3.fromHex'#ffffff',
AcrylicBorder = Color3.fromHex'#d4d4d4',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#ffffff', Color3.fromHex'#ffffff'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#d4d4d4',
Tab = Color3.fromHex'#8e8e8e',
Element = Color3.fromHex'#f3f3f3',
ElementBorder = Color3.fromHex'#cecece',
InElementBorder = Color3.fromHex'#0f96ff',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#0f96ff',
ToggleToggled = Color3.fromHex'#ffffff',
SliderRail = Color3.fromHex'#0f96ff',
DropdownFrame = Color3.fromHex'#ffffff',
DropdownHolder = Color3.fromHex'#ffffff',
DropdownBorder = Color3.fromHex'#cecece',
DropdownOption = Color3.fromHex'#57606c',
Keybind = Color3.fromHex'#ffffff',
Input = Color3.fromHex'#ffffff',
InputFocused = Color3.fromHex'#ffffff',
InputIndicator = Color3.fromHex'#767676',
Dialog = Color3.fromHex'#f3f3f3',
DialogHolder = Color3.fromHex'#ffffff',
DialogHolderLine = Color3.fromHex'#d4d4d4',
DialogButton = Color3.fromHex'#f3f3f3',
DialogButtonBorder = Color3.fromHex'#cecece',
DialogBorder = Color3.fromHex'#d4d4d4',
DialogInput = Color3.fromHex'#ffffff',
DialogInputLine = Color3.fromHex'#0f96ff',
Text = Color3.fromHex'#57606c',
SubText = Color3.fromHex'#6f6f6f',
Hover = Color3.fromHex'#e8e8e8',
HoverChange = 0.1
}
end)()
end,




[85] = function()
g(85)
return (function(...)
return {
Accent = Color3.fromHex'#e32b00',
AcrylicMain = Color3.fromHex'#130c0f',
AcrylicBorder = Color3.fromHex'#28191d',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#130c0f', Color3.fromHex'#130c0f'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#28191d',
Tab = Color3.fromHex'#d3d0c8',
Element = Color3.fromHex'#321f27',
ElementBorder = Color3.fromHex'#5a0d29',
InElementBorder = Color3.fromHex'#e32b00',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#e32b00',
ToggleToggled = Color3.fromHex'#130c0f',
SliderRail = Color3.fromHex'#e32b00',
DropdownFrame = Color3.fromHex'#321f27',
DropdownHolder = Color3.fromHex'#271e22',
DropdownBorder = Color3.fromHex'#5a0d29',
DropdownOption = Color3.fromHex'#d3d0c8',
Keybind = Color3.fromHex'#321f27',
Input = Color3.fromHex'#321f27',
InputFocused = Color3.fromHex'#321f27',
InputIndicator = Color3.fromHex'#747369',
Dialog = Color3.fromHex'#462531',
DialogHolder = Color3.fromHex'#3a1223',
DialogHolderLine = Color3.fromHex'#5c1b33',
DialogButton = Color3.fromHex'#321f27',
DialogButtonBorder = Color3.fromHex'#5a0d29',
DialogBorder = Color3.fromHex'#ff4f15',
DialogInput = Color3.fromHex'#321f27',
DialogInputLine = Color3.fromHex'#e32b00',
Text = Color3.fromHex'#d3d0c8',
SubText = Color3.fromHex'#747369',
Hover = Color3.fromHex'#5c1b33',
HoverChange = 0.05
}
end)()
end,




[86] = function()
g(86)
return (function(...)
return {
Accent = Color3.fromHex'#1591ff',
AcrylicMain = Color3.fromHex'#202432',
AcrylicBorder = Color3.fromHex'#191c28',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#202432', Color3.fromHex'#202432'),
AcrylicNoise = 0.92,
TitleBarLine = Color3.fromHex'#191c28',
Tab = Color3.fromHex'#d3d0c8',
Element = Color3.fromHex'#202432',
ElementBorder = Color3.fromHex'#0d2c5a',
InElementBorder = Color3.fromHex'#1591ff',
ElementTransparency = 0.85,
ToggleSlider = Color3.fromHex'#1591ff',
ToggleToggled = Color3.fromHex'#202432',
SliderRail = Color3.fromHex'#1591ff',
DropdownFrame = Color3.fromHex'#202432',
DropdownHolder = Color3.fromHex'#1e2228',
DropdownBorder = Color3.fromHex'#0d2c5a',
DropdownOption = Color3.fromHex'#d3d0c8',
Keybind = Color3.fromHex'#202432',
Input = Color3.fromHex'#202432',
InputFocused = Color3.fromHex'#202432',
InputIndicator = Color3.fromHex'#747369',
Dialog = Color3.fromHex'#252f46',
DialogHolder = Color3.fromHex'#1c1f2b',
DialogHolderLine = Color3.fromHex'#1b375c',
DialogButton = Color3.fromHex'#202432',
DialogButtonBorder = Color3.fromHex'#0d2c5a',
DialogBorder = Color3.fromHex'#1591ff',
DialogInput = Color3.fromHex'#202432',
DialogInputLine = Color3.fromHex'#1591ff',
Text = Color3.fromHex'#d3d0c8',
SubText = Color3.fromHex'#747369',
Hover = Color3.fromHex'#1b375c',
HoverChange = 0.05
}
end)()
end,




[87] = function()
g(87)
return (function(...)
return {
Accent = Color3.fromRGB(90, 235, 45),
AcrylicMain = Color3.fromRGB(30, 30, 30),
AcrylicBorder = Color3.fromRGB(60, 60, 60),
AcrylicGradient = ColorSequence.new(Color3.fromRGB(25, 25, 25), Color3.fromRGB(15, 15, 15)),
AcrylicNoise = 0.94,
TitleBarLine = Color3.fromRGB(65, 65, 65),
Tab = Color3.fromRGB(100, 100, 100),
Element = Color3.fromRGB(70, 70, 70),
ElementBorder = Color3.fromRGB(25, 25, 25),
InElementBorder = Color3.fromRGB(55, 55, 55),
ElementTransparency = 0.82,
DropdownFrame = Color3.fromRGB(120, 120, 120),
DropdownHolder = Color3.fromRGB(35, 35, 35),
DropdownBorder = Color3.fromRGB(25, 25, 25),
Dialog = Color3.fromRGB(35, 35, 35),
DialogHolder = Color3.fromRGB(25, 25, 25),
DialogHolderLine = Color3.fromRGB(20, 20, 20),
DialogButton = Color3.fromRGB(35, 35, 35),
DialogButtonBorder = Color3.fromRGB(55, 55, 55),
DialogBorder = Color3.fromRGB(50, 50, 50),
DialogInput = Color3.fromRGB(45, 45, 45),
DialogInputLine = Color3.fromRGB(120, 120, 120)
}
end)()
end,




[88] = function()
g(88)
return (function(...)
return {
Accent = Color3.fromHex'#e95420',
AcrylicMain = Color3.fromHex'#383838',
AcrylicBorder = Color3.fromHex'#444444',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#383838', Color3.fromHex'#383838'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#444444',
Tab = Color3.fromHex'#FFFFFF',
Element = Color3.fromHex'#484848',
ElementBorder = Color3.fromHex'#404040',
InElementBorder = Color3.fromHex'#e95420',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#e95420',
ToggleToggled = Color3.fromHex'#2f2f2f',
SliderRail = Color3.fromHex'#e95420',
DropdownFrame = Color3.fromHex'#484848',
DropdownHolder = Color3.fromHex'#484848',
DropdownBorder = Color3.fromHex'#404040',
DropdownOption = Color3.fromHex'#FFFFFF',
Keybind = Color3.fromHex'#484848',
Input = Color3.fromHex'#484848',
InputFocused = Color3.fromHex'#484848',
InputIndicator = Color3.fromHex'#636e7b',
Dialog = Color3.fromHex'#434343',
DialogHolder = Color3.fromHex'#2f2f2f',
DialogHolderLine = Color3.fromHex'#404040',
DialogButton = Color3.fromHex'#484848',
DialogButtonBorder = Color3.fromHex'#404040',
DialogBorder = Color3.fromHex'#444444',
DialogInput = Color3.fromHex'#484848',
DialogInputLine = Color3.fromHex'#e95420',
Text = Color3.fromHex'#FFFFFF',
SubText = Color3.fromHex'#808080',
Hover = Color3.fromHex'#575757',
HoverChange = 0.1
}
end)()
end,




[89] = function()
g(89)
return (function(...)
return {
Accent = Color3.fromHex'#e95420',
AcrylicMain = Color3.fromHex'#edeef0',
AcrylicBorder = Color3.fromHex'#D4D4D4',
AcrylicGradient = ColorSequence.new(Color3.fromHex'#edeef0', Color3.fromHex'#edeef0'),
AcrylicNoise = 1,
TitleBarLine = Color3.fromHex'#D4D4D4',
Tab = Color3.fromHex'#111111',
Element = Color3.fromHex'#FFFFFF',
ElementBorder = Color3.fromHex'#CECECE',
InElementBorder = Color3.fromHex'#e95420',
ElementTransparency = 0,
ToggleSlider = Color3.fromHex'#e95420',
ToggleToggled = Color3.fromHex'#FFFFFF',
SliderRail = Color3.fromHex'#e95420',
DropdownFrame = Color3.fromHex'#FFFFFF',
DropdownHolder = Color3.fromHex'#FFFFFF',
DropdownBorder = Color3.fromHex'#CECECE',
DropdownOption = Color3.fromHex'#111111',
Keybind = Color3.fromHex'#FFFFFF',
Input = Color3.fromHex'#FFFFFF',
InputFocused = Color3.fromHex'#FFFFFF',
InputIndicator = Color3.fromHex'#767676',
Dialog = Color3.fromHex'#f6f6f6',
DialogHolder = Color3.fromHex'#FFFFFF',
DialogHolderLine = Color3.fromHex'#D4D4D4',
DialogButton = Color3.fromHex'#f6f6f6',
DialogButtonBorder = Color3.fromHex'#CECECE',
DialogBorder = Color3.fromHex'#D4D4D4',
DialogInput = Color3.fromHex'#FFFFFF',
DialogInputLine = Color3.fromHex'#e95420',
Text = Color3.fromHex'#111111',
SubText = Color3.fromHex'#6F6F6F',
Hover = Color3.fromHex'#E8E8E8',
HoverChange = 0.1
}
end)()
end,




[91] = function()
local bjW, aSG, aSH = g(91)
return (function(...)
return aSH(aSG.Parent._Index['reselim_flipper@2.0.0']['flipper'])
end)()
end,




[92] = function()
local bjX, aSI, aSJ = g(92)
return (function(...)
return aSJ(aSI.Parent._Index['littensy_ripple@0.9.3']['ripple'])
end)()
end,




[93] = function()
local bjY, aSK, aSL = g(93)
return (function(...)
return aSL(aSK.Parent._Index['lucasmzreal_fastsignal@10.4.0']['fastsignal'])
end)()
end,




[96] = function()
g(96)
return (function(...)
local PC, BT, jz, aSM = 'Non-promise value passed into %s at index %s', 'Please pass a list of promises to %s', 'Please pass a handler function to %s!', {__mode = 'k'}

local function dE(PD)
if type(PD) == 'function' then
return true
end
if type(PD) == 'table' then
local anq = getmetatable(PD)
if anq and type(rawget(anq, '__call')) == 'function' then
return true
end
end
return false
end

local function anr(ans, aSN)
local ant = {}
for _, anu in ipairs(aSN) do
ant[anu] = anu
end
return setmetatable(ant, {
__index = function(bjZ, aSO)
error(string.format('%s is not in %s!', aSO, ans), 2)
end,
__newindex = function()
error(string.format('Creating new members in %s is not allowed!', ans), 2)
end
})
end
local aC
do
aC = {
Kind = anr('Promise.Error.Kind', {'ExecutionError', 'AlreadyCancelled', 'NotResolvedInTime', 'TimedOut'})
}
aC.__index = aC

function aC.new(pu, aSP)
pu = pu or {}
return setmetatable({
error = tostring(pu.error) or '[This error has no error text.]',
trace = pu.trace,
context = pu.context,
kind = pu.kind,
parent = aSP,
createdTick = os.clock(),
createdTrace = ai()
}, aC)
end

function aC.is(PE)
if type(PE) == 'table' then
local anv = getmetatable(PE)
if type(anv) == 'table' then
return rawget(PE, 'error') ~= nil and type(rawget(anv, 'extend')) == 'function'
end
end
return false
end

function aC.isKind(anw, anx)
assert(anx ~= nil, 'Argument #2 to Promise.Error.isKind must not be nil')
return aC.is(anw) and anw.kind == anx
end

function aC:extend(uM)
uM = uM or {}
uM.kind = uM.kind or self.kind
return aC.new(uM, self)
end

function aC:getErrorChain()
local pv = {self}
while pv[#pv].parent do
table.insert(pv, pv[#pv].parent)
end
return pv
end

function aC:__tostring()
local any = {string.format('-- Promise.Error(%s) --', self.kind or '?')}
for _, PF in ipairs(self:getErrorChain()) do
table.insert(any, table.concat({PF.trace or PF.error, PF.context}, '\n'))
end
return table.concat(any, '\n')
end
end

local function fR(...)
return select('#', ...), {...}
end

local function aSQ(aSR, ...)
return aSR, select('#', ...), {...}
end

local function aSS(anz)
assert(anz ~= nil, 'traceback is nil')
return function(BU)
if type(BU) == 'table' then
return BU
end
return aC.new {
error = BU,
kind = aC.Kind.ExecutionError,
trace = ai(tostring(BU), 2),
context = 'Promise created at:\n\n' .. anz
}
end
end

local function PG(aST, aSU, ...)
return aSQ(xpcall(aSU, aSS(aST), ...))
end

local function anA(aSV, aSW, aSX, aSY)
return function(...)
local aSZ, aTa, anB = PG(aSV, aSW, ...)
if aSZ then
aSX(unpack(anB, 1, aTa))
else
aSY(anB[1])
end
end
end

local function aTb(aTc)
return next(aTc) == nil
end
local f = {
Error = aC,
Status = anr('Promise.Status', {'Started', 'Resolved', 'Rejected', 'Cancelled'}),
_getTime = os.clock,
_timeEvent = game:GetService'RunService'.Heartbeat,
_unhandledRejectionCallbacks = {}
}
f.prototype = {}
f.__index = f.prototype

function f._new(aTd, aTe, pw)
if pw ~= nil and not f.is(pw) then
error('Argument #2 to Promise.new must be a promise or nil', 2)
end
local fe = {
_thread = nil,
_source = aTd,
_status = f.Status.Started,
_values = nil,
_valuesLength = -1,
_unhandledRejection = true,
_queuedResolve = {},
_queuedReject = {},
_queuedFinally = {},
_cancellationHook = nil,
_parent = pw,
_consumers = setmetatable({}, aSM)
}
if pw and pw._status == f.Status.Started then
pw._consumers[fe] = true
end
setmetatable(fe, f)

local function aTf(...)
fe:_resolve(...)
end

local function anC(...)
fe:_reject(...)
end

local function aTg(PH)
if PH then
if fe._status == f.Status.Cancelled then
PH()
else
fe._cancellationHook = PH
end
end
return fe._status == f.Status.Cancelled
end
fe._thread = coroutine.create(function()
local aTh, _, aTi = PG(fe._source, aTe, aTf, anC, aTg)
if not aTh then
anC(aTi[1])
end
end)
task.spawn(fe._thread)
return fe
end

function f.new(aTj)
return f._new(ai(nil, 2), aTj)
end

function f:__tostring()
return string.format('Promise(%s)', self._status)
end

function f.defer(aTk)
local anD, anE = (ai(nil, 2))
anE = f._new(anD, function(aTl, anF, aTm)
local anG
anG = f._timeEvent:Connect(function()
anG:Disconnect()
local aTn, _, aTo = PG(anD, aTk, aTl, anF, aTm)
if not aTn then
anF(aTo[1])
end
end)
end)
return anE
end
f.async = f.defer

function f.resolve(...)
local aTp, aTq = fR(...)
return f._new(ai(nil, 2), function(aTr)
aTr(unpack(aTq, 1, aTp))
end)
end

function f.reject(...)
local aTs, aTt = fR(...)
return f._new(ai(nil, 2), function(bka, aTu)
aTu(unpack(aTt, 1, aTs))
end)
end

function f._try(aTv, aTw, ...)
local aTx, aTy = fR(...)
return f._new(aTv, function(aTz)
aTz(aTw(unpack(aTy, 1, aTx)))
end)
end

function f.try(aTA, ...)
return f._try(ai(nil, 2), aTA, ...)
end

function f._all(aTB, px, uN)
if type(px) ~= 'table' then
error(string.format(BT, 'Promise.all'), 3)
end
for aTC, aTD in pairs(px) do
if not f.is(aTD) then
error(string.format(PC, 'Promise.all', tostring(aTC)), 3)
end
end
if #px == 0 or uN == 0 then
return f.resolve {}
end
return f._new(aTB, function(aTE, aTF, aTG)
local PI, anH, BV, PJ, BW = {}, {}, 0, 0, false

local function BX()
for _, aTH in ipairs(anH) do
aTH:cancel()
end
end

local function aTI(aTJ, ...)
if BW then
return
end
BV = BV + 1
if uN == nil then
PI[aTJ] = ...
else
PI[BV] = ...
end
if BV >= (uN or #px) then
BW = true
aTE(PI)
BX()
end
end
aTG(BX)
for anI, aTK in ipairs(px) do
anH[anI] = aTK:andThen(function(...)
aTI(anI, ...)
end, function(...)
PJ = PJ + 1
if uN == nil or #px - PJ < uN then
BX()
BW = true
aTF(...)
end
end)
end
if BW then
BX()
end
end)
end

function f.all(aTL)
return f._all(ai(nil, 2), aTL)
end

function f.fold(anJ, anK, aTM)
assert(type(anJ) == 'table', 'Bad argument #1 to Promise.fold: must be a table')
assert(dE(anK), 'Bad argument #2 to Promise.fold: must be a function')
local PK = f.resolve(aTM)
return f.each(anJ, function(aTN, aTO)
PK = PK:andThen(function(aTP)
return anK(aTP, aTN, aTO)
end)
end):andThen(function()
return PK
end)
end

function f.some(aTQ, anL)
assert(type(anL) == 'number', 'Bad argument #2 to Promise.some: must be a number')
return f._all(ai(nil, 2), aTQ, anL)
end

function f.any(aTR)
return f._all(ai(nil, 2), aTR, 1):andThen(function(aTS)
return aTS[1]
end)
end

function f.allSettled(uO)
if type(uO) ~= 'table' then
error(string.format(BT, 'Promise.allSettled'), 2)
end
for aTT, aTU in pairs(uO) do
if not f.is(aTU) then
error(string.format(PC, 'Promise.allSettled', tostring(aTT)), 2)
end
end
if #uO == 0 then
return f.resolve {}
end
return f._new(ai(nil, 2), function(aTV, bkb, aTW)
local anM, anN, PL = {}, {}, 0

local function aTX(aTY, ...)
PL = PL + 1
anM[aTY] = ...
if PL >= #uO then
aTV(anM)
end
end
aTW(function()
for _, aTZ in ipairs(anN) do
aTZ:cancel()
end
end)
for anO, aUa in ipairs(uO) do
anN[anO] = aUa:finally(function(...)
aTX(anO, ...)
end)
end
end)
end

function f.race(PM)
assert(type(PM) == 'table', string.format(BT, 'Promise.race'))
for aUb, aUc in pairs(PM) do
assert(f.is(aUc), string.format(PC, 'Promise.race', tostring(aUb)))
end
return f._new(ai(nil, 2), function(aUd, anP, aUe)
local anQ, anR = {}, false

local function anS()
for _, aUf in ipairs(anQ) do
aUf:cancel()
end
end

local function PN(aUg)
return function(...)
anS()
anR = true
return aUg(...)
end
end
if aUe(PN(anP)) then
return
end
for aUh, aUi in ipairs(PM) do
anQ[aUh] = aUi:andThen(PN(aUd), PN(anP))
end
if anR then
anS()
end
end)
end

function f.each(anT, anU)
assert(type(anT) == 'table', string.format(BT, 'Promise.each'))
assert(dE(anU), string.format(jz, 'Promise.each'))
return f._new(ai(nil, 2), function(aUj, BY, aUk)
local anV, PO, anW = {}, {}, false

local function uP()
for _, aUl in ipairs(PO) do
aUl:cancel()
end
end
aUk(function()
anW = true
uP()
end)
local PP = {}
for PQ, lO in ipairs(anT) do
if f.is(lO) then
if lO:getStatus() == f.Status.Cancelled then
uP()
return BY(aC.new {
error = 'Promise is cancelled',
kind = aC.Kind.AlreadyCancelled,
                                    context = string.format([[The Promise that was part of the array at index %d passed into Promise.each was already cancelled when Promise.each began.

That Promise was created at:

%s]], PQ, lO._source)
})
elseif lO:getStatus() == f.Status.Rejected then
uP()
return BY(select(2, lO:await()))
end
local anX = lO:andThen(function(...)
return ...
end)
table.insert(PO, anX)
PP[PQ] = anX
else
PP[PQ] = lO
end
end
for anY, uQ in ipairs(PP) do
if f.is(uQ) then
local anZ
anZ, uQ = uQ:await()
if not anZ then
uP()
return BY(uQ)
end
end
if anW then
return
end
local aoa = f.resolve(anU(uQ, anY))
table.insert(PO, aoa)
local aUm, aob = aoa:await()
if not aUm then
uP()
return BY(aob)
end
anV[anY] = aob
end
aUj(anV)
end)
end

function f.is(PR)
if type(PR) ~= 'table' then
return false
end
local uR = getmetatable(PR)
if uR == f then
return true
elseif uR == nil then
return dE(PR.andThen)
elseif type(uR) == 'table' and type(rawget(uR, '__index')) == 'table' and dE(rawget(rawget(uR, '__index'), 'andThen')) then
return true
end
return false
end

function f.promisify(aUn)
return function(...)
return f._try(ai(nil, 2), aUn, ...)
end
end
do
local cU, py

function f.delay(uS)
assert(type(uS) == 'number', 'Bad argument #1 to Promise.delay, must be a number.')
if not (uS >= 1.6666666666666665E-2) or uS == math.huge then
uS = 1.6666666666666665E-2
end
return f._new(ai(nil, 2), function(aUo, bkc, aUp)
local aoc = f._getTime()
local PS = aoc + uS
local ff = {resolve = aUo, startTime = aoc, endTime = PS}
if py == nil then
cU = ff
py = f._timeEvent:Connect(function()
local aUq = f._getTime()
while cU ~= nil and cU.endTime < aUq do
local PT = cU
cU = PT.next
if cU == nil then
py:Disconnect()
py = nil
else
cU.previous = nil
end
PT.resolve(f._getTime() - PT.startTime)
end
end)
else
if cU.endTime < PS then
local uT = cU
local lP = uT.next
while lP ~= nil and lP.endTime < PS do
uT = lP
lP = uT.next
end
uT.next = ff
ff.previous = uT
if lP ~= nil then
ff.next = lP
lP.previous = ff
end
else
ff.next = cU
cU.previous = ff
cU = ff
end
end
aUp(function()
local pz = ff.next
if cU == ff then
if pz == nil then
py:Disconnect()
py = nil
else
pz.previous = nil
end
cU = pz
else
local aod = ff.previous
aod.next = pz
if pz ~= nil then
pz.previous = aod
end
end
end)
end)
end
end

function f.prototype:timeout(aoe, aof)
local aUr = ai(nil, 2)
return f.race {
f.delay(aoe):andThen(function()
return f.reject(aof == nil and aC.new {
kind = aC.Kind.TimedOut,
error = 'Timed out',
context = string.format('Timeout of %d seconds exceeded.\n:timeout() called at:\n\n%s', aoe, aUr)
} or aof)
end),
self
}
end

function f.prototype:getStatus()
return self._status
end

function f.prototype:_andThen(PU, aog, aoh)
self._unhandledRejection = false
if self._status == f.Status.Cancelled then
local aoi = f.new(function() end)
aoi:cancel()
return aoi
end
return f._new(PU, function(PV, PW, aUs)
local BZ = PV
if aog then
BZ = anA(PU, aog, PV, PW)
end
local Ca = PW
if aoh then
Ca = anA(PU, aoh, PV, PW)
end
if self._status == f.Status.Started then
table.insert(self._queuedResolve, BZ)
table.insert(self._queuedReject, Ca)
aUs(function()
if self._status == f.Status.Started then
table.remove(self._queuedResolve, table.find(self._queuedResolve, BZ))
table.remove(self._queuedReject, table.find(self._queuedReject, Ca))
end
end)
elseif self._status == f.Status.Resolved then
BZ(unpack(self._values, 1, self._valuesLength))
elseif self._status == f.Status.Rejected then
Ca(unpack(self._values, 1, self._valuesLength))
end
end, self)
end

function f.prototype:andThen(PX, PY)
assert(PX == nil or dE(PX), string.format(jz, 'Promise:andThen'))
assert(PY == nil or dE(PY), string.format(jz, 'Promise:andThen'))
return self:_andThen(ai(nil, 2), PX, PY)
end

function f.prototype:catch(PZ)
assert(PZ == nil or dE(PZ), string.format(jz, 'Promise:catch'))
return self:_andThen(ai(nil, 2), nil, PZ)
end

function f.prototype:tap(aoj)
assert(dE(aoj), string.format(jz, 'Promise:tap'))
return self:_andThen(ai(nil, 2), function(...)
local aok = aoj(...)
if f.is(aok) then
local aUt, aUu = fR(...)
return aok:andThen(function()
return unpack(aUu, 1, aUt)
end)
end
return ...
end)
end

function f.prototype:andThenCall(aol, ...)
assert(dE(aol), string.format(jz, 'Promise:andThenCall'))
local aUv, aUw = fR(...)
return self:_andThen(ai(nil, 2), function()
return aol(unpack(aUw, 1, aUv))
end)
end

function f.prototype:andThenReturn(...)
local aUx, aUy = fR(...)
return self:_andThen(ai(nil, 2), function()
return unpack(aUy, 1, aUx)
end)
end

function f.prototype:cancel()
if self._status ~= f.Status.Started then
return
end
self._status = f.Status.Cancelled
if self._cancellationHook then
self._cancellationHook()
end
coroutine.close(self._thread)
if self._parent then
self._parent:_consumerCancelled(self)
end
for aUz in pairs(self._consumers) do
aUz:cancel()
end
self:_finalize()
end

function f.prototype:_consumerCancelled(aUA)
if self._status ~= f.Status.Started then
return
end
self._consumers[aUA] = nil
if next(self._consumers) == nil then
self:cancel()
end
end

function f.prototype:_finally(aUB, aom)
self._unhandledRejection = false
local aUC = f._new(aUB, function(Qa, aUD, aUE)
local Qb
aUE(function()
self:_consumerCancelled(self)
if Qb then
Qb:cancel()
end
end)
local Qc = Qa
if aom then
Qc = function(...)
local Qd = aom(...)
if f.is(Qd) then
Qb = Qd
Qd:finally(function(aUF)
if aUF ~= f.Status.Rejected then
Qa(self)
end
end):catch(function(...)
aUD(...)
end)
else
Qa(self)
end
end
end
if self._status == f.Status.Started then
table.insert(self._queuedFinally, Qc)
else
Qc(self._status)
end
end)
return aUC
end

function f.prototype:finally(Qe)
assert(Qe == nil or dE(Qe), string.format(jz, 'Promise:finally'))
return self:_finally(ai(nil, 2), Qe)
end

function f.prototype:finallyCall(aon, ...)
assert(dE(aon), string.format(jz, 'Promise:finallyCall'))
local aUG, aUH = fR(...)
return self:_finally(ai(nil, 2), function()
return aon(unpack(aUH, 1, aUG))
end)
end

function f.prototype:finallyReturn(...)
local aUI, aUJ = fR(...)
return self:_finally(ai(nil, 2), function()
return unpack(aUJ, 1, aUI)
end)
end

function f.prototype:awaitStatus()
self._unhandledRejection = false
if self._status == f.Status.Started then
local aUK = coroutine.running()
self:finally(function()
task.spawn(aUK)
end):catch(function() end)
coroutine.yield()
end
if self._status == f.Status.Resolved then
return self._status, unpack(self._values, 1, self._valuesLength)
elseif self._status == f.Status.Rejected then
return self._status, unpack(self._values, 1, self._valuesLength)
end
return self._status
end

local function aUL(aUM, ...)
return aUM == f.Status.Resolved, ...
end

function f.prototype:await()
return aUL(self:awaitStatus())
end

local function aUN(aUO, ...)
if aUO ~= f.Status.Resolved then
error((...) == nil and 'Expected Promise rejected with no value.' or (...), 3)
end
return ...
end

function f.prototype:expect()
return aUN(self:awaitStatus())
end
f.prototype.awaitValue = f.prototype.expect

function f.prototype:_unwrap()
if self._status == f.Status.Started then
error('Promise has not resolved or rejected.', 2)
end
local aUP = self._status == f.Status.Resolved
return aUP, unpack(self._values, 1, self._valuesLength)
end

function f.prototype:_resolve(...)
if self._status ~= f.Status.Started then
if f.is((...)) then
(...):_consumerCancelled(self)
end
return
end
if f.is((...)) then
if select('#', ...) > 1 then
                        local aUQ = string.format([[When returning a Promise from andThen, extra arguments are discarded! See:

%s]], self._source)
warn(aUQ)
end
local Cb = ...
local Cc = Cb:andThen(function(...)
self:_resolve(...)
end, function(...)
local Qf = Cb._values[1]
if Cb._error then
Qf = aC.new {
error = Cb._error,
kind = aC.Kind.ExecutionError,
context = [=[[No stack trace available as this Promise originated from an older version of the Promise library (< v2)]]=]
}
end
if aC.isKind(Qf, aC.Kind.ExecutionError) then
return self:_reject(Qf:extend {
error = 'This Promise was chained to a Promise that errored.',
trace = '',
                                context = string.format([[The Promise at:

%s
...Rejected because it was chained to the following Promise, which encountered an error:
]], self._source)
})
end
self:_reject(...)
end)
if Cc._status == f.Status.Cancelled then
self:cancel()
elseif Cc._status == f.Status.Started then
self._parent = Cc
Cc._consumers[self] = true
end
return
end
self._status = f.Status.Resolved
self._valuesLength, self._values = fR(...)
for _, aUR in ipairs(self._queuedResolve) do
coroutine.wrap(aUR)(...)
end
self:_finalize()
end

function f.prototype:_reject(...)
if self._status ~= f.Status.Started then
return
end
self._status = f.Status.Rejected
self._valuesLength, self._values = fR(...)
if not aTb(self._queuedReject) then
for _, aUS in ipairs(self._queuedReject) do
coroutine.wrap(aUS)(...)
end
else
local aUT = tostring((...))
coroutine.wrap(function()
f._timeEvent:Wait()
if not self._unhandledRejection then
return
end
local aUU = string.format('Unhandled Promise rejection:\n\n%s\n\n%s', aUT, self._source)
for _, aUV in ipairs(f._unhandledRejectionCallbacks) do
task.spawn(aUV, self, unpack(self._values, 1, self._valuesLength))
end
if f.TEST then
return
end
warn(aUU)
end)()
end
self:_finalize()
end

function f.prototype:_finalize()
for _, aUW in ipairs(self._queuedFinally) do
coroutine.wrap(aUW)(self._status)
end
self._queuedFinally = nil
self._queuedReject = nil
self._queuedResolve = nil
if not f.TEST then
self._parent = nil
self._consumers = nil
end
task.defer(coroutine.close, self._thread)
end

function f.prototype:now(aoo)
local aop = ai(nil, 2)
if self._status == f.Status.Resolved then
return self:_andThen(aop, function(...)
return ...
end)
else
return f.reject(aoo == nil and aC.new {
kind = aC.Kind.NotResolvedInTime,
error = 'This Promise was not resolved in time for :now()',
context = ':now() was called at:\n\n' .. aop
} or aoo)
end
end

function f.retry(Qg, Qh, ...)
assert(dE(Qg), 'Parameter #1 to Promise.retry must be a function')
assert(type(Qh) == 'number', 'Parameter #2 to Promise.retry must be a number')
local aUX, aUY = {...}, select('#', ...)
return f.resolve(Qg(...)):catch(function(...)
if Qh > 0 then
return f.retry(Qg, Qh - 1, unpack(aUX, 1, aUY))
else
return f.reject(...)
end
end)
end

function f.retryWithDelay(Qi, Qj, Qk, ...)
assert(dE(Qi), 'Parameter #1 to Promise.retry must be a function')
assert(type(Qj) == 'number', 'Parameter #2 (times) to Promise.retry must be a number')
assert(type(Qk) == 'number', 'Parameter #3 (seconds) to Promise.retry must be a number')
local aUZ, aVa = {...}, select('#', ...)
return f.resolve(Qi(...)):catch(function(...)
if Qj > 0 then
f.delay(Qk):await()
return f.retryWithDelay(Qi, Qj - 1, Qk, unpack(aUZ, 1, aVa))
else
return f.reject(...)
end
end)
end

function f.fromEvent(aVb, Ql)
Ql = Ql or function()
return true
end
return f._new(ai(nil, 2), function(aVc, bkd, aVd)
local aoq, uU = false

local function Qm()
uU:Disconnect()
uU = nil
end
uU = aVb:Connect(function(...)
local aor = Ql(...)
if aor == true then
aVc(...)
if uU then
Qm()
else
aoq = true
end
elseif type(aor) ~= 'boolean' then
error'Promise.fromEvent predicate should always return a boolean'
end
end)
if aoq and uU then
return Qm()
end
aVd(Qm)
end)
end

function f.onUnhandledRejection(aos)
table.insert(f._unhandledRejectionCallbacks, aos)
return function()
local aot = table.find(f._unhandledRejectionCallbacks, aos)
if aot then
table.remove(f._unhandledRejectionCallbacks, aot)
end
end
end
return f
end)()
end,




[97] = function()
local bke, aVe, aVf = g(97)
return (function(...)
return function()
local a = aVf(aVe.Parent)
a.TEST = true
local aou = Instance.new'BindableEvent'
a._timeEvent = aou.Event
local cv
do
local Qn = 0
a._getTime = function()
return Qn
end

function cv(Cd)
Cd = Cd or (1.6666666666666665E-2)
Qn = Qn + Cd
aou:Fire(Cd)
end
end

local function lQ(...)
local aVg = select('#', ...)
return aVg, {...}
end
describe('Promise.Status', function()
it('should error if indexing nil value', function()
expect(function()
local _ = a.Status.wrong
end).to.throw()
end)
end)
describe('Unhandled rejection signal', function()
it('should call unhandled rejection callbacks', function()
local aVh, Qo = a.new(function(bkf, aVi)
aVi(1, 2)
end), 0

local function aVj(aVk, aVl, aVm)
Qo += 1
expect(aVk).to.equal(aVh)
expect(aVl).to.equal(1)
expect(aVm).to.equal(2)
end
local aVn = a.onUnhandledRejection(aVj)
cv()
expect(Qo).to.equal(1)
aVn()
a.new(function(bkg, aVo)
aVo(3, 4)
end)
cv()
expect(Qo).to.equal(1)
end)
end)
describe('Promise.new', function()
it('should instantiate with a callback', function()
local aVp = a.new(function() end)
expect(aVp).to.be.ok()
end)
it('should invoke the given callback with resolve and reject', function()
local Qp, aov, aow = 0
local aox = a.new(function(aVq, aVr)
Qp = Qp + 1
aov = aVq
aow = aVr
end)
expect(aox).to.be.ok()
expect(Qp).to.equal(1)
expect(aov).to.be.a'function'
expect(aow).to.be.a'function'
expect(aox:getStatus()).to.equal(a.Status.Started)
end)
it('should resolve promises on resolve()', function()
local Qq = 0
local aoy = a.new(function(aVs)
Qq = Qq + 1
aVs()
end)
expect(aoy).to.be.ok()
expect(Qq).to.equal(1)
expect(aoy:getStatus()).to.equal(a.Status.Resolved)
end)
it('should reject promises on reject()', function()
local Qr = 0
local aoz = a.new(function(bkh, aVt)
Qr = Qr + 1
aVt()
end)
expect(aoz).to.be.ok()
expect(Qr).to.equal(1)
expect(aoz:getStatus()).to.equal(a.Status.Rejected)
end)
it('should reject on error in callback', function()
local Qs = 0
local uV = a.new(function()
Qs = Qs + 1
error'hahah'
end)
expect(uV).to.be.ok()
expect(Qs).to.equal(1)
expect(uV:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(uV._values[1]):find'hahah').to.be.ok()
expect(tostring(uV._values[1]):find'init.spec').to.be.ok()
expect(tostring(uV._values[1]):find'runExecutor').to.be.ok()
end)
it('should work with C functions', function()
expect(function()
a.new(tick):andThen(tick)
end).to.never.throw()
end)
it('should have a nice tostring', function()
expect(tostring(a.resolve()):gmatch'Promise(Resolved)').to.be.ok()
end)
it('should allow yielding', function()
local aoA = Instance.new'BindableEvent'
local Qt = a.new(function(aVu)
aoA.Event:Wait()
aVu(5)
end)
expect(Qt:getStatus()).to.equal(a.Status.Started)
aoA:Fire()
expect(Qt:getStatus()).to.equal(a.Status.Resolved)
expect(Qt._values[1]).to.equal(5)
end)
it('should preserve stack traces of resolve-chained promises', function()
local function aVv(aVw)
error(aVw)
end
local aoB = a.new(function(aVx)
aVx(a.new(function()
aVv'sample text'
end))
end)
expect(aoB:getStatus()).to.equal(a.Status.Rejected)
local uW = tostring(aoB._values[1])
expect(uW:find'sample text').to.be.ok()
expect(uW:find'nestedCall').to.be.ok()
expect(uW:find'runExecutor').to.be.ok()
expect(uW:find'runPlanNode').to.be.ok()
expect(uW:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
end)
it('should report errors from Promises with _error (< v2)', function()
local aoC = a.reject()
aoC._error = 'Sample error'
local aoD = a.resolve():andThenReturn(aoC)
expect(aoD:getStatus()).to.equal(a.Status.Rejected)
local Qu = tostring(aoD._values[1])
expect(Qu:find'Sample error').to.be.ok()
expect(Qu:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
expect(Qu:find'%[No stack trace available').to.be.ok()
end)
it('should allow callable tables', function()
local aVy, aoE = a.new(setmetatable({}, {
__call = function(bki, aVz)
aVz(1)
end
})), false
aVy:andThen(setmetatable({}, {
__call = function(bkj, aVA)
expect(aVA).to.equal(1)
aoE = true
end
}))
expect(aoE).to.equal(true)
end)
itSKIP('should close the thread after resolve', function()
local Qv = 0
a.new(function(aVB)
Qv += 1
aVB()
a.delay(1):await()
Qv += 1
end)
task.wait(1)
expect(Qv).to.equal(1)
end)
end)
describe('Promise.defer', function()
it('should execute after the time event', function()
local uX = 0
local aoF = a.defer(function(aoG, aVC, aVD, aVE)
expect(type(aoG)).to.equal'function'
expect(type(aVC)).to.equal'function'
expect(type(aVD)).to.equal'function'
expect(type(aVE)).to.equal'nil'
uX = uX + 1
aoG'foo'
end)
expect(uX).to.equal(0)
expect(aoF:getStatus()).to.equal(a.Status.Started)
cv()
expect(uX).to.equal(1)
expect(aoF:getStatus()).to.equal(a.Status.Resolved)
cv()
expect(uX).to.equal(1)
end)
end)
describe('Promise.delay', function()
it('should schedule promise resolution', function()
local Qw = a.delay(1)
expect(Qw:getStatus()).to.equal(a.Status.Started)
cv()
expect(Qw:getStatus()).to.equal(a.Status.Started)
cv(1)
expect(Qw:getStatus()).to.equal(a.Status.Resolved)
end)
it('should allow for delays to be cancelled', function()
local Ce = a.delay(2)
a.delay(1):andThen(function()
Ce:cancel()
end)
expect(Ce:getStatus()).to.equal(a.Status.Started)
cv()
expect(Ce:getStatus()).to.equal(a.Status.Started)
cv(1)
expect(Ce:getStatus()).to.equal(a.Status.Cancelled)
cv(1)
end)
end)
describe('Promise.resolve', function()
it('should immediately resolve with a value', function()
local Cf = a.resolve(5, 6)
expect(Cf).to.be.ok()
expect(Cf:getStatus()).to.equal(a.Status.Resolved)
expect(Cf._values[1]).to.equal(5)
expect(Cf._values[2]).to.equal(6)
end)
it('should chain onto passed promises', function()
local Qx = a.resolve(a.new(function(bkk, aVF)
aVF(7)
end))
expect(Qx).to.be.ok()
expect(Qx:getStatus()).to.equal(a.Status.Rejected)
expect(Qx._values[1]).to.equal(7)
end)
end)
describe('Promise.reject', function()
it('should immediately reject with a value', function()
local Cg = a.reject(6, 7)
expect(Cg).to.be.ok()
expect(Cg:getStatus()).to.equal(a.Status.Rejected)
expect(Cg._values[1]).to.equal(6)
expect(Cg._values[2]).to.equal(7)
end)
it('should pass a promise as-is as an error', function()
local aoH = a.new(function(aVG)
aVG(6)
end)
local Qy = a.reject(aoH)
expect(Qy).to.be.ok()
expect(Qy:getStatus()).to.equal(a.Status.Rejected)
expect(Qy._values[1]).to.equal(aoH)
end)
end)
describe('Promise:andThen', function()
it('should allow yielding', function()
local aoI = Instance.new'BindableEvent'
local Qz = a.resolve():andThen(function()
aoI.Event:Wait()
return 5
end)
expect(Qz:getStatus()).to.equal(a.Status.Started)
aoI:Fire()
expect(Qz:getStatus()).to.equal(a.Status.Resolved)
expect(Qz._values[1]).to.equal(5)
end)
it('should run andThens on a new thread', function()
local aVH, aoJ = (Instance.new'BindableEvent')
local QA = a.new(function(aVI)
aoJ = aVI
end)
local aVJ, aoK = QA:andThen(function()
aVH.Event:Wait()
return 5
end), QA:andThen(function()
return 'foo'
end)
expect(QA:getStatus()).to.equal(a.Status.Started)
aoJ()
expect(aoK:getStatus()).to.equal(a.Status.Resolved)
expect(aoK._values[1]).to.equal'foo'
expect(aVJ:getStatus()).to.equal(a.Status.Started)
end)
it('should chain onto resolved promises', function()
local QB, QC, uY, aoL, aoM = 0, 0, (a.resolve(5))
local Ch = uY:andThen(function(...)
aoM, aoL = lQ(...)
QB = QB + 1
end, function()
QC = QC + 1
end)
expect(QC).to.equal(0)
expect(QB).to.equal(1)
expect(aoM).to.equal(1)
expect(aoL[1]).to.equal(5)
expect(uY).to.be.ok()
expect(uY:getStatus()).to.equal(a.Status.Resolved)
expect(uY._values[1]).to.equal(5)
expect(Ch).to.be.ok()
expect(Ch).never.to.equal(uY)
expect(Ch:getStatus()).to.equal(a.Status.Resolved)
expect(#Ch._values).to.equal(0)
end)
it('should chain onto rejected promises', function()
local QD, QE, uZ, aoN, aoO = 0, 0, (a.reject(5))
local Ci = uZ:andThen(function(...)
QE = QE + 1
end, function(...)
aoO, aoN = lQ(...)
QD = QD + 1
end)
expect(QE).to.equal(0)
expect(QD).to.equal(1)
expect(aoO).to.equal(1)
expect(aoN[1]).to.equal(5)
expect(uZ).to.be.ok()
expect(uZ:getStatus()).to.equal(a.Status.Rejected)
expect(uZ._values[1]).to.equal(5)
expect(Ci).to.be.ok()
expect(Ci).never.to.equal(uZ)
expect(Ci:getStatus()).to.equal(a.Status.Resolved)
expect(#Ci._values).to.equal(0)
end)
it('should reject on error in callback', function()
local QF = 0
local va = a.resolve(1):andThen(function()
QF = QF + 1
error'hahah'
end)
expect(va).to.be.ok()
expect(QF).to.equal(1)
expect(va:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(va._values[1]):find'hahah').to.be.ok()
expect(tostring(va._values[1]):find'init.spec').to.be.ok()
expect(tostring(va._values[1]):find'runExecutor').to.be.ok()
end)
it('should chain onto asynchronously resolved promises', function()
local Cj, Ck, aoP, aoQ, aoR = 0, 0
local vb = a.new(function(aVK)
aoR = aVK
end)
local Cl = vb:andThen(function(...)
aoP = {...}
aoQ = select('#', ...)
Cj = Cj + 1
end, function()
Ck = Ck + 1
end)
expect(Cj).to.equal(0)
expect(Ck).to.equal(0)
aoR(6)
expect(Ck).to.equal(0)
expect(Cj).to.equal(1)
expect(aoQ).to.equal(1)
expect(aoP[1]).to.equal(6)
expect(vb).to.be.ok()
expect(vb:getStatus()).to.equal(a.Status.Resolved)
expect(vb._values[1]).to.equal(6)
expect(Cl).to.be.ok()
expect(Cl).never.to.equal(vb)
expect(Cl:getStatus()).to.equal(a.Status.Resolved)
expect(#Cl._values).to.equal(0)
end)
it('should chain onto asynchronously rejected promises', function()
local Cm, Cn, aoS, aoT, aoU = 0, 0
local vc = a.new(function(bkl, aVL)
aoU = aVL
end)
local Co = vc:andThen(function()
Cn = Cn + 1
end, function(...)
aoS = {...}
aoT = select('#', ...)
Cm = Cm + 1
end)
expect(Cm).to.equal(0)
expect(Cn).to.equal(0)
aoU(6)
expect(Cn).to.equal(0)
expect(Cm).to.equal(1)
expect(aoT).to.equal(1)
expect(aoS[1]).to.equal(6)
expect(vc).to.be.ok()
expect(vc:getStatus()).to.equal(a.Status.Rejected)
expect(vc._values[1]).to.equal(6)
expect(Co).to.be.ok()
expect(Co).never.to.equal(vc)
expect(Co:getStatus()).to.equal(a.Status.Resolved)
expect(#Co._values).to.equal(0)
end)
it('should propagate errors through multiple levels', function()
local aoV, aoW, aoX
a.new(function(bkm, aVM)
aVM(1, 2, 3)
end):andThen(function() end):catch(function(aVN, aVO, aVP)
aoV, aoW, aoX = aVN, aVO, aVP
end)
expect(aoV).to.equal(1)
expect(aoW).to.equal(2)
expect(aoX).to.equal(3)
end)
it([[should not call queued callbacks from a cancelled sub-promise]], function()
local QG, aoY = 0
local aoZ = a.new(function(aVQ)
aoY = aVQ
end)
aoZ:andThen(function()
QG += 1
end)
aoZ:andThen(function()
QG += 1
end):cancel()
aoY'foo'
expect(QG).to.equal(1)
end)
end)
describe('Promise:cancel', function()
it([[should mark promises as cancelled and not resolve or reject them]], function()
local QH, QI = 0, 0
local QJ = a.new(function() end):andThen(function()
QH = QH + 1
end):finally(function()
QI = QI + 1
end)
QJ:cancel()
QJ:cancel()
expect(QH).to.equal(0)
expect(QI).to.equal(1)
expect(QJ:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should call the cancellation hook once', function()
local QK = 0
local apa = a.new(function(bkn, bko, aVR)
aVR(function()
QK = QK + 1
end)
end)
apa:cancel()
apa:cancel()
expect(QK).to.equal(1)
end)
it('should propagate cancellations', function()
local vd = a.new(function() end)
local Cp, Cq = vd:andThen(), vd:andThen()
expect(vd:getStatus()).to.equal(a.Status.Started)
expect(Cp:getStatus()).to.equal(a.Status.Started)
expect(Cq:getStatus()).to.equal(a.Status.Started)
Cp:cancel()
expect(vd:getStatus()).to.equal(a.Status.Started)
expect(Cp:getStatus()).to.equal(a.Status.Cancelled)
expect(Cq:getStatus()).to.equal(a.Status.Started)
Cq:cancel()
expect(vd:getStatus()).to.equal(a.Status.Cancelled)
expect(Cp:getStatus()).to.equal(a.Status.Cancelled)
expect(Cq:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should affect downstream promises', function()
local apb = a.new(function() end)
local aVS = apb:andThen()
apb:cancel()
expect(aVS:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should track consumers', function()
local aVT, apc = a.new(function() end), a.resolve()
local QL = apc:andThen(function()
return aVT
end)
local Cr = a.new(function(aVU)
aVU(QL)
end)
local apd = Cr:andThen(function() end)
expect(QL._parent).to.never.equal(apc)
expect(Cr._parent).to.never.equal(QL)
expect(Cr._consumers[apd]).to.be.ok()
expect(apd._parent).to.equal(Cr)
end)
it('should cancel resolved pending promises', function()
local ape = a.new(function() end)
local apf = a.new(function(aVV)
aVV(ape)
end):finally(function() end)
apf:cancel()
expect(ape._status).to.equal(a.Status.Cancelled)
expect(apf._status).to.equal(a.Status.Cancelled)
end)
it('should close the promise thread', function()
local QM = 0
local aVW = a.new(function()
QM += 1
a.delay(1):await()
QM += 1
end)
aVW:cancel()
cv(2)
expect(QM).to.equal(1)
end)
end)
describe('Promise:finally', function()
it('should be called upon resolve, reject, or cancel', function()
local QN = 0

local function ve()
QN = QN + 1
end
a.new(function(aVX, bkp)
aVX()
end):finally(ve)
a.resolve():andThen(function() end):finally(ve):finally(ve)
a.reject():finally(ve)
local aVY = a.new(function() end):finally(ve)
aVY:cancel()
expect(QN).to.equal(5)
end)
it('should not forward return values', function()
local apg
a.resolve(2):finally(function()
return 1
end):andThen(function(aVZ)
apg = aVZ
end)
expect(apg).to.equal(2)
end)
it('should not consume rejections', function()
local aph, api = false, false
a.reject(5):finally(function()
return 42
end):andThen(function()
api = true
end):catch(function(aWa)
aph = true
expect(aWa).to.equal(5)
end)
expect(aph).to.equal(true)
expect(api).to.equal(false)
end)
it('should wait for returned promises', function()
local apj
local QO = a.reject'foo':finally(function()
return a.new(function(aWb)
apj = aWb
end)
end)
expect(QO:getStatus()).to.equal(a.Status.Started)
apj()
expect(QO:getStatus()).to.equal(a.Status.Rejected)
local _, aWc = QO:_unwrap()
expect(aWc).to.equal'foo'
end)
it("should reject with a returned rejected promise's value", function()
local apk
local QP = a.reject'foo':finally(function()
return a.new(function(bkq, aWd)
apk = aWd
end)
end)
expect(QP:getStatus()).to.equal(a.Status.Started)
apk'bar'
expect(QP:getStatus()).to.equal(a.Status.Rejected)
local _, aWe = QP:_unwrap()
expect(aWe).to.equal'bar'
end)
it('should reject when handler errors', function()
local apl = {}
local aWf = a.reject'bar':finally(function()
error(apl)
end)
local aWg, aWh = aWf:_unwrap()
expect(aWg).to.equal(false)
expect(aWh).to.equal(apl)
end)
it('should not prevent cancellation', function()
local QQ, apm = a.new(function() end), false
QQ:finally(function()
apm = true
end)
local aWi = QQ:andThen(function() end)
aWi:cancel()
expect(QQ:getStatus()).to.equal(a.Status.Cancelled)
expect(apm).to.equal(true)
end)
it('should propagate cancellation downwards', function()
local apn, aWj, QR = false, false, a.new(function() end)
local aWk = QR:finally(function()
apn = true
end)
QR:cancel()
expect(QR:getStatus()).to.equal(a.Status.Cancelled)
expect(aWk:getStatus()).to.equal(a.Status.Cancelled)
expect(apn).to.equal(true)
expect(aWj).to.equal(false)
end)
it('should propagate cancellation upwards', function()
local apo, aWl, app = false, false, a.new(function() end)
local apq = app:finally(function()
apo = true
end)
apq:cancel()
expect(app:getStatus()).to.equal(a.Status.Cancelled)
expect(apq:getStatus()).to.equal(a.Status.Cancelled)
expect(apo).to.equal(true)
expect(aWl).to.equal(false)
end)
it('should cancel returned promise if cancelled', function()
local apr = a.new(function() end)
local aWm = a.resolve():finally(function()
return apr
end)
aWm:cancel()
expect(apr:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.all', function()
it('should error if given something other than a table', function()
expect(function()
a.all(1)
end).to.throw()
end)
it([[should resolve instantly with an empty table if given no promises]], function()
local aps = a.all {}
local aWn, apt = aps:_unwrap()
expect(aWn).to.equal(true)
expect(aps:getStatus()).to.equal(a.Status.Resolved)
expect(apt).to.be.a'table'
expect(next(apt)).to.equal(nil)
end)
it('should error if given non-promise values', function()
expect(function()
a.all {{}, {}, {}}
end).to.throw()
end)
it([[should wait for all promises to be resolved and return their values]], function()
local apu, apv, apw = {}, lQ(1, 'A string', nil, false)
local QS = {}
for QT = 1, apv do
QS[QT] = a.new(function(aWo)
apu[QT] = {aWo, apw[QT]}
end)
end
local apx = a.all(QS)
for _, apy in ipairs(apu) do
expect(apx:getStatus()).to.equal(a.Status.Started)
apy[1](apy[2])
end
local apz, aWp = lQ(apx:_unwrap())
local aWq, QU = unpack(aWp, 1, apz)
expect(apz).to.equal(2)
expect(aWq).to.equal(true)
expect(QU).to.be.a'table'
expect(#QU).to.equal(#QS)
for apA = 1, apv do
expect(QU[apA]).to.equal(apw[apA])
end
end)
it('should reject if any individual promise rejected', function()
local apB, apC
local aWr, apD = a.new(function(bkr, aWs)
apB = aWs
end), a.new(function(aWt)
apC = aWt
end)
local apE = a.all {aWr, apD}
expect(apE:getStatus()).to.equal(a.Status.Started)
apB('baz', 'qux')
apC('foo', 'bar')
local apF, aWu = lQ(apE:_unwrap())
local aWv, aWw, aWx = unpack(aWu, 1, apF)
expect(apF).to.equal(3)
expect(aWv).to.equal(false)
expect(aWw).to.equal'baz'
expect(aWx).to.equal'qux'
expect(apD:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should not resolve if resolved after rejecting', function()
local apG, apH
local aWy, aWz = a.new(function(bks, aWA)
apG = aWA
end), a.new(function(aWB)
apH = aWB
end)
local apI = a.all {aWy, aWz}
expect(apI:getStatus()).to.equal(a.Status.Started)
apG('baz', 'qux')
apH('foo', 'bar')
local apJ, aWC = lQ(apI:_unwrap())
local aWD, aWE, aWF = unpack(aWC, 1, apJ)
expect(apJ).to.equal(3)
expect(aWD).to.equal(false)
expect(aWE).to.equal'baz'
expect(aWF).to.equal'qux'
end)
it('should only reject once', function()
local apK, apL
local aWG, aWH = a.new(function(bkt, aWI)
apK = aWI
end), a.new(function(bku, aWJ)
apL = aWJ
end)
local QV = a.all {aWG, aWH}
expect(QV:getStatus()).to.equal(a.Status.Started)
apK('foo', 'bar')
expect(QV:getStatus()).to.equal(a.Status.Rejected)
apL('baz', 'qux')
local apM, aWK = lQ(QV:_unwrap())
local aWL, aWM, aWN = unpack(aWK, 1, apM)
expect(apM).to.equal(3)
expect(aWL).to.equal(false)
expect(aWM).to.equal'foo'
expect(aWN).to.equal'bar'
end)
it('should error if a non-array table is passed in', function()
local aWO, aWP = pcall(function()
a.all(a.new(function() end))
end)
expect(aWO).to.be.ok()
expect(aWP:find'Non%-promise').to.be.ok()
end)
it('should cancel pending promises if one rejects', function()
local apN = a.new(function() end)
expect(a.all {a.resolve(), a.reject(), apN}:getStatus()).to.equal(a.Status.Rejected)
expect(apN:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should cancel promises if it is cancelled', function()
local apO = a.new(function() end)
apO:andThen(function() end)
local Cs = {a.new(function() end), a.new(function() end), apO}
a.all(Cs):cancel()
expect(Cs[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cs[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cs[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.fold', function()
it([[should return the initial value in a promise when the list is empty]], function()
local apP = {}
local QW = a.fold({}, function()
error'should not be called'
end, apP)
expect(a.is(QW)).to.equal(true)
expect(QW:getStatus()).to.equal(a.Status.Resolved)
expect(QW:expect()).to.equal(apP)
end)
it('should accept promises in the list', function()
local apQ
local QX = a.fold({
a.new(function(aWQ)
apQ = aWQ
end),
2,
3
}, function(aWR, aWS)
return aWR + aWS
end, 0)
apQ(1)
expect(a.is(QX)).to.equal(true)
expect(QX:getStatus()).to.equal(a.Status.Resolved)
expect(QX:expect()).to.equal(6)
end)
it([[should always return a promise even if the list or reducer don't use them]], function()
local Ct = a.fold({1, 2, 3}, function(apR, apS, aWT)
if aWT == 2 then
return a.delay(1):andThenReturn(apR + apS)
else
return apR + apS
end
end, 0)
expect(a.is(Ct)).to.equal(true)
expect(Ct:getStatus()).to.equal(a.Status.Started)
cv(2)
expect(Ct:getStatus()).to.equal(a.Status.Resolved)
expect(Ct:expect()).to.equal(6)
end)
it('should return the first rejected promise', function()
local apT = 'foo'
local apU = a.fold({1, 2, 3}, function(aWU, aWV, aWW)
if aWW == 2 then
return a.reject(apT)
else
return aWU + aWV
end
end, 0)
expect(a.is(apU)).to.equal(true)
local aWX, aWY = apU:awaitStatus()
expect(aWX).to.equal(a.Status.Rejected)
expect(aWY).to.equal(apT)
end)
it('should return the first canceled promise', function()
local QY
local QZ = a.fold({1, 2, 3}, function(apV, apW, apX)
if apX == 1 then
return apV + apW
elseif apX == 2 then
QY = a.delay(1):andThenReturn(apV + apW)
return QY
else
error'this should not run if the promise is cancelled'
end
end, 0)
expect(a.is(QZ)).to.equal(true)
expect(QZ:getStatus()).to.equal(a.Status.Started)
QY:cancel()
expect(QZ:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.race', function()
it('should resolve with the first settled value', function()
local aWZ = a.race {a.resolve(1), a.resolve(2)}:andThen(function(aXa)
expect(aXa).to.equal(1)
end)
expect(aWZ:getStatus()).to.equal(a.Status.Resolved)
end)
it('should cancel other promises', function()
local apY = a.new(function() end)
apY:andThen(function() end)
local Cu = {
apY,
a.new(function() end),
a.new(function(aXb)
aXb(2)
end)
}
local apZ = a.race(Cu)
expect(apZ:getStatus()).to.equal(a.Status.Resolved)
expect(apZ._values[1]).to.equal(2)
expect(Cu[1]:getStatus()).to.equal(a.Status.Started)
expect(Cu[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cu[3]:getStatus()).to.equal(a.Status.Resolved)
local aqa = a.new(function() end)
expect(a.race {a.reject(), a.resolve(), aqa}:getStatus()).to.equal(a.Status.Rejected)
expect(aqa:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should error if a non-array table is passed in', function()
local aXc, aXd = pcall(function()
a.race(a.new(function() end))
end)
expect(aXc).to.be.ok()
expect(aXd:find'Non%-promise').to.be.ok()
end)
it('should cancel promises if it is cancelled', function()
local aqb = a.new(function() end)
aqb:andThen(function() end)
local Cv = {a.new(function() end), a.new(function() end), aqb}
a.race(Cv):cancel()
expect(Cv[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cv[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cv[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.promisify', function()
it('should wrap functions', function()
local function aXe(aXf)
return aXf + 1
end
local aXg = a.promisify(aXe)
local aqc = aXg(1)
local aXh, aXi = aqc:_unwrap()
expect(aXh).to.equal(true)
expect(aqc:getStatus()).to.equal(a.Status.Resolved)
expect(aXi).to.equal(2)
end)
it('should catch errors after a yield', function()
local aqd = Instance.new'BindableEvent'
local aXj = a.promisify(function()
aqd.Event:Wait()
error'errortext'
end)
local Ra = aXj()
expect(Ra:getStatus()).to.equal(a.Status.Started)
aqd:Fire()
expect(Ra:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(Ra._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise.tap', function()
it('should thread through values', function()
local aqe, aqf
a.resolve(1):andThen(function(aXk)
return aXk + 1
end):tap(function(aqg)
aqe = aqg
return aqg + 1
end):andThen(function(aXl)
aqf = aXl
end)
expect(aqe).to.equal(2)
expect(aqf).to.equal(2)
end)
it('should chain onto promises', function()
local aqh, Rb
local aqi = a.resolve(1):tap(function()
return a.new(function(aXm)
aqh = aXm
end)
end):andThen(function(aXn)
Rb = aXn
end)
expect(aqi:getStatus()).to.equal(a.Status.Started)
expect(Rb).to.never.be.ok()
aqh(1)
expect(aqi:getStatus()).to.equal(a.Status.Resolved)
expect(Rb).to.equal(1)
end)
end)
describe('Promise.try', function()
it('should catch synchronous errors', function()
local aqj
a.try(function()
error'errortext'
end):catch(function(aXo)
aqj = tostring(aXo)
end)
expect(aqj:find'errortext').to.be.ok()
end)
it('should reject with error objects', function()
local aqk = {}
local aXp, aXq = a.try(function()
error(aqk)
end):_unwrap()
expect(aXp).to.equal(false)
expect(aXq).to.equal(aqk)
end)
it('should catch asynchronous errors', function()
local aql = Instance.new'BindableEvent'
local Rc = a.try(function()
aql.Event:Wait()
error'errortext'
end)
expect(Rc:getStatus()).to.equal(a.Status.Started)
aql:Fire()
expect(Rc:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(Rc._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise:andThenReturn', function()
it('should return the given values', function()
local aqm, aqn
a.resolve():andThenReturn(1, 2):andThen(function(aXr, aXs)
aqm = aXr
aqn = aXs
end)
expect(aqm).to.equal(1)
expect(aqn).to.equal(2)
end)
end)
describe('Promise:andThenCall', function()
it('should call the given function with arguments', function()
local aqo, aqp
a.resolve():andThenCall(function(aXt, aXu)
aqo = aXt
aqp = aXu
end, 3, 4)
expect(aqo).to.equal(3)
expect(aqp).to.equal(4)
end)
end)
describe('Promise.some', function()
it('should resolve once the goal is reached', function()
local Rd = a.some({a.resolve(1), a.reject(), a.resolve(2)}, 2)
expect(Rd:getStatus()).to.equal(a.Status.Resolved)
expect(Rd._values[1][1]).to.equal(1)
expect(Rd._values[1][2]).to.equal(2)
end)
it("should error if the goal can't be reached", function()
expect(a.some({a.resolve(), a.reject()}, 2):getStatus()).to.equal(a.Status.Rejected)
local aqq
local Re = a.some({
a.resolve(),
a.new(function(bkv, aXv)
aqq = aXv
end)
}, 2)
expect(Re:getStatus()).to.equal(a.Status.Started)
aqq'foo'
expect(Re:getStatus()).to.equal(a.Status.Rejected)
expect(Re._values[1]).to.equal'foo'
end)
it('should cancel pending Promises once the goal is reached', function()
local Rf, aqr = (a.new(function() end))
local Rg = a.new(function(aXw)
aqr = aXw
end)
local aqs = a.some({Rf, Rg, a.resolve()}, 2)
expect(aqs:getStatus()).to.equal(a.Status.Started)
expect(Rf:getStatus()).to.equal(a.Status.Started)
expect(Rg:getStatus()).to.equal(a.Status.Started)
aqr()
expect(aqs:getStatus()).to.equal(a.Status.Resolved)
expect(Rf:getStatus()).to.equal(a.Status.Cancelled)
expect(Rg:getStatus()).to.equal(a.Status.Resolved)
end)
it('should error if passed a non-number', function()
expect(function()
a.some({}, 'non-number')
end).to.throw()
end)
it('should return an empty array if amount is 0', function()
local aqt = a.some({a.resolve(2)}, 0)
expect(aqt:getStatus()).to.equal(a.Status.Resolved)
expect(#aqt._values[1]).to.equal(0)
end)
it('should not return extra values', function()
local Cw = a.some({a.resolve(1), a.resolve(2), a.resolve(3), a.resolve(4)}, 2)
expect(Cw:getStatus()).to.equal(a.Status.Resolved)
expect(#Cw._values[1]).to.equal(2)
expect(Cw._values[1][1]).to.equal(1)
expect(Cw._values[1][2]).to.equal(2)
end)
it('should cancel promises if it is cancelled', function()
local aqu = a.new(function() end)
aqu:andThen(function() end)
local Cx = {a.new(function() end), a.new(function() end), aqu}
a.some(Cx, 3):cancel()
expect(Cx[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cx[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cx[3]:getStatus()).to.equal(a.Status.Started)
end)
describe('Promise.any', function()
it('should return the value directly', function()
local aqv = a.any {a.reject(), a.reject(), a.resolve(1)}
expect(aqv:getStatus()).to.equal(a.Status.Resolved)
expect(aqv._values[1]).to.equal(1)
end)
it('should error if all are rejected', function()
expect(a.any {a.reject(), a.reject(), a.reject()}:getStatus()).to.equal(a.Status.Rejected)
end)
end)
end)
describe('Promise.allSettled', function()
it('should resolve with an array of PromiseStatuses', function()
local aqw
local pA = a.allSettled {
a.resolve(),
a.reject(),
a.resolve(),
a.new(function(bkw, aXx)
aqw = aXx
end)
}
expect(pA:getStatus()).to.equal(a.Status.Started)
aqw()
expect(pA:getStatus()).to.equal(a.Status.Resolved)
expect(pA._values[1][1]).to.equal(a.Status.Resolved)
expect(pA._values[1][2]).to.equal(a.Status.Rejected)
expect(pA._values[1][3]).to.equal(a.Status.Resolved)
expect(pA._values[1][4]).to.equal(a.Status.Rejected)
end)
it('should cancel promises if it is cancelled', function()
local aqx = a.new(function() end)
aqx:andThen(function() end)
local Cy = {a.new(function() end), a.new(function() end), aqx}
a.allSettled(Cy):cancel()
expect(Cy[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cy[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cy[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise:await', function()
it('should return the correct values', function()
local aXy = a.resolve(5, 6, nil, 7)
local aXz, aXA, aXB, aXC, aXD = aXy:await()
expect(aXz).to.equal(true)
expect(aXA).to.equal(5)
expect(aXB).to.equal(6)
expect(aXC).to.equal(nil)
expect(aXD).to.equal(7)
end)
it('should work if yielding is needed', function()
local aqy = false
task.spawn(function()
local _, aXE = a.delay(1):await()
expect(type(aXE)).to.equal'number'
aqy = true
end)
cv(2)
expect(aqy).to.equal(true)
end)
end)
describe('Promise:expect', function()
it('should throw the correct values', function()
local aqz = {}
local aXF = a.reject(aqz)
local aXG, aXH = pcall(function()
aXF:expect()
end)
expect(aXG).to.equal(false)
expect(aXH).to.equal(aqz)
end)
end)
describe('Promise:now', function()
it('should resolve if the Promise is resolved', function()
local aXI, aXJ = a.resolve'foo':now():_unwrap()
expect(aXI).to.equal(true)
expect(aXJ).to.equal'foo'
end)
it('should reject if the Promise is not resolved', function()
local aXK, aXL = a.new(function() end):now():_unwrap()
expect(aXK).to.equal(false)
expect(a.Error.isKind(aXL, 'NotResolvedInTime')).to.equal(true)
end)
it('should reject with a custom rejection value', function()
local aXM, aXN = a.new(function() end):now'foo':_unwrap()
expect(aXM).to.equal(false)
expect(aXN).to.equal'foo'
end)
end)
describe('Promise.each', function()
it('should iterate', function()
local aXO, jA = a.each({'foo', 'bar', 'baz', 'qux'}, function(...)
return {...}
end):_unwrap()
expect(aXO).to.equal(true)
expect(jA[1][1]).to.equal'foo'
expect(jA[1][2]).to.equal(1)
expect(jA[2][1]).to.equal'bar'
expect(jA[2][2]).to.equal(2)
expect(jA[3][1]).to.equal'baz'
expect(jA[3][2]).to.equal(3)
expect(jA[4][1]).to.equal'qux'
expect(jA[4][2]).to.equal(4)
end)
it('should iterate serially', function()
local pB, fS = {}, {}
local lR = a.each({'foo', 'bar', 'baz'}, function(aXP, aqA)
fS[aqA] = (fS[aqA] or 0) + 1
return a.new(function(aXQ)
table.insert(pB, function()
aXQ(aXP:upper())
end)
end)
end)
expect(lR:getStatus()).to.equal(a.Status.Started)
expect(#pB).to.equal(1)
expect(fS[1]).to.equal(1)
expect(fS[2]).to.never.be.ok()
table.remove(pB, 1)()
expect(lR:getStatus()).to.equal(a.Status.Started)
expect(#pB).to.equal(1)
expect(fS[1]).to.equal(1)
expect(fS[2]).to.equal(1)
expect(fS[3]).to.never.be.ok()
table.remove(pB, 1)()
expect(lR:getStatus()).to.equal(a.Status.Started)
expect(fS[1]).to.equal(1)
expect(fS[2]).to.equal(1)
expect(fS[3]).to.equal(1)
table.remove(pB, 1)()
expect(lR:getStatus()).to.equal(a.Status.Resolved)
expect(type(lR._values[1])).to.equal'table'
expect(type(lR._values[2])).to.equal'nil'
local Rh = lR._values[1]
expect(Rh[1]).to.equal'FOO'
expect(Rh[2]).to.equal'BAR'
expect(Rh[3]).to.equal'BAZ'
end)
it([[should reject with the value if the predicate promise rejects]], function()
local aqB = a.each({1, 2, 3}, function()
return a.reject'foobar'
end)
expect(aqB:getStatus()).to.equal(a.Status.Rejected)
expect(aqB._values[1]).to.equal'foobar'
end)
it([[should allow Promises to be in the list and wait when it gets to them]], function()
local aqC
local aXR = a.new(function(aXS)
aqC = aXS
end)
local Ri = a.each({aXR}, function(aXT)
return aXT * 2
end)
expect(Ri:getStatus()).to.equal(a.Status.Started)
aqC(2)
expect(Ri:getStatus()).to.equal(a.Status.Resolved)
expect(Ri._values[1][1]).to.equal(4)
end)
it([[should reject with the value if a Promise from the list rejects]], function()
local aqD = false
local aqE = a.each({1, 2, a.reject'foobar'}, function(bkx)
aqD = true
return 'never'
end)
expect(aqE:getStatus()).to.equal(a.Status.Rejected)
expect(aqE._values[1]).to.equal'foobar'
expect(aqD).to.equal(false)
end)
it([[should reject immediately if there's a cancelled Promise in the list initially]], function()
local aqF = a.new(function() end)
aqF:cancel()
local aqG = false
local aqH = a.each({1, 2, aqF}, function()
aqG = true
end)
expect(aqH:getStatus()).to.equal(a.Status.Rejected)
expect(aqG).to.equal(false)
expect(aqH._values[1].kind).to.equal(a.Error.Kind.AlreadyCancelled)
end)
it('should stop iteration if Promise.each is cancelled', function()
local pC = {}
local Rj = a.each({'foo', 'bar', 'baz'}, function(bky, aqI)
pC[aqI] = (pC[aqI] or 0) + 1
return a.new(function() end)
end)
expect(Rj:getStatus()).to.equal(a.Status.Started)
expect(pC[1]).to.equal(1)
expect(pC[2]).to.never.be.ok()
Rj:cancel()
expect(Rj:getStatus()).to.equal(a.Status.Cancelled)
expect(pC[1]).to.equal(1)
expect(pC[2]).to.never.be.ok()
end)
it([[should cancel the Promise returned from the predicate if Promise.each is cancelled]], function()
local Rk
local aXU = a.each({'foo', 'bar', 'baz'}, function(bkz, bkA)
Rk = a.new(function() end)
return Rk
end)
aXU:cancel()
expect(Rk:getStatus()).to.equal(a.Status.Cancelled)
end)
it([[should cancel Promises in the list if Promise.each is cancelled]], function()
local aqJ = a.new(function() end)
local aXV = a.each({aqJ}, function() end)
aXV:cancel()
expect(aqJ:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.retry', function()
it('should retry N times', function()
local Rl = 0
local aqK = a.retry(function(aXW)
expect(aXW).to.equal'foo'
Rl = Rl + 1
if Rl == 5 then
return a.resolve'ok'
end
return a.reject'fail'
end, 5, 'foo')
expect(aqK:getStatus()).to.equal(a.Status.Resolved)
expect(aqK._values[1]).to.equal'ok'
end)
it('should reject if threshold is exceeded', function()
local aqL = a.retry(function()
return a.reject'fail'
end, 5)
expect(aqL:getStatus()).to.equal(a.Status.Rejected)
expect(aqL._values[1]).to.equal'fail'
end)
end)
describe('Promise.retryWithDelay', function()
it('should retry after a delay', function()
local pD = 0
local aqM = a.retryWithDelay(function(aXX)
expect(aXX).to.equal'foo'
pD = pD + 1
if pD == 3 then
return a.resolve'ok'
end
return a.reject'fail'
end, 3, 10, 'foo')
expect(pD).to.equal(1)
cv(11)
expect(pD).to.equal(2)
cv(11)
expect(pD).to.equal(3)
expect(aqM:getStatus()).to.equal(a.Status.Resolved)
expect(aqM._values[1]).to.equal'ok'
end)
end)
describe('Promise.fromEvent', function()
it('should convert a Promise into an event', function()
local aqN = Instance.new'BindableEvent'
local Rm = a.fromEvent(aqN.Event)
expect(Rm:getStatus()).to.equal(a.Status.Started)
aqN:Fire'foo'
expect(Rm:getStatus()).to.equal(a.Status.Resolved)
expect(Rm._values[1]).to.equal'foo'
end)
it('should convert a Promise into an event with the predicate', function()
local Rn = Instance.new'BindableEvent'
local Cz = a.fromEvent(Rn.Event, function(aXY)
return aXY == 'foo'
end)
expect(Cz:getStatus()).to.equal(a.Status.Started)
Rn:Fire'bar'
expect(Cz:getStatus()).to.equal(a.Status.Started)
Rn:Fire'foo'
expect(Cz:getStatus()).to.equal(a.Status.Resolved)
expect(Cz._values[1]).to.equal'foo'
end)
end)
describe('Promise.is', function()
it('should work with current version', function()
local aXZ = a.resolve(1)
expect(a.is(aXZ)).to.equal(true)
end)
it('should work with any object with an andThen', function()
local aYa = {
andThen = function()
return 1
end
}
expect(a.is(aYa)).to.equal(true)
end)
it('should work with older promises', function()
local vf = {}
vf.prototype = {}
vf.__index = vf.prototype

function vf.prototype:andThen() end
local aYb = setmetatable({}, vf)
expect(a.is(aYb)).to.equal(true)
end)
end)
end
end)()
end,




[99] = function()
local bkB, aYc, aYd = g(99)
return (function(...)
return aYd(aYc.Parent.Parent['evaera_promise@4.0.0']['promise'])
end)()
end,




[100] = function()
local bkC, lS, lT = g(100)
return (function(...)
lT(lS.types)
return {
createMotion = lT(lS.createMotion),
config = lT(lS.config),
immediate = lT(lS.solvers.immediate),
linear = lT(lS.solvers.linear),
spring = lT(lS.solvers.spring),
tween = lT(lS.solvers.tween)
}
end)()
end,




[101] = function()
g(101)
return (function(...)
local aYe = {
spring = {
default = {tension = 170, friction = 26},
gentle = {tension = 120, friction = 14},
wobbly = {tension = 180, friction = 12},
stiff = {tension = 210, friction = 20},
slow = {tension = 280, friction = 60},
molasses = {tension = 280, friction = 120}
},
linear = {default = {speed = 1}},
tween = {
default = {
time = 1,
style = Enum.EasingStyle.Quad,
direction = Enum.EasingDirection.Out,
repeatCount = 0,
reverses = false,
delayTime = 0
}
}
}
return aYe
end)()
end,




[102] = function()
local bkD, jB, jC = g(102)
return (function(...)
local aYf, bkE, aYg, aYh, aYi, aYj, pE, aYk, aYl = game:GetService'RunService', jC(jB.Parent.types), jC(jB.Parent.solvers.immediate), jC(jB.Parent.solvers.linear), jC(jB.Parent.solvers.spring), jC(jB.Parent.solvers.tween), jC(jB.Parent.utils.intermediate), jC(jB.Parent.utils.assign), jC(jB.Parent.utils.merge)
local aYm = {heartbeat = aYf.Heartbeat, start = false}

local function aYn(aqO, aYo)
local aqP, aqQ, cV, CA, CB, CC, vg, CD, vh, Ro = aYl(aYm, aYo or {}), typeof(aqO), {}, {}, {}, {}, 1, false
for aYp, aYq in pE.to(aqO) do
cV[aYp] = {value = aYq, complete = true}
end

local function CE()
if vh then
vh:Disconnect()
vh = nil
end
end

local function aYr(aYs)
if vh then
return CE
end
vh = aqP.heartbeat:Connect(function(aYt)
aYs:step(aYt)
end)
return CE
end

local function aYu()
local aqR = {}
for aYv, aYw in cV do
aqR[aYv] = aYw.value
end
return pE.from(aqR, aqQ)
end

local function aYx()
local aqS = {}
for aYy, aYz in cV do
aqS[aYy] = aYz.velocity or 0
end
return pE.from(aqS, aqQ)
end

local function aYA(bkF, aYB)
local aYC = pE.to(aYB)
for aYD, aqT in cV do
local aqU = aYC[aYD]
if aqU then
aqT.value = aqU
aqT.complete = false
end
end
end

local function aYE(bkG, aYF)
for aYG, aqV in cV do
local aqW = aYF[aYG]
if aqW then
aqV.complete = false
aYk(aqV, aqW)
end
end
end

local function aYH(bkH, Rp)
if type(Rp) == 'number' then
for _, Rq in cV do
if not Rq.velocity then
continue
end
Rq.complete = false
Rq.velocity += Rp
end
return
end
local aYI = pE.to(Rp)
for aYJ, aYK in aYI do
local CF = cV[aYJ]
if not CF or not CF.velocity then
continue
end
CF.complete = false
CF.velocity += aYK
end
end

local function aYL(bkI, aYM)
local aYN = pE.to(aYM)
for aYO, aYP in aYN do
local CG = cV[aYO]
if not CG or not CG.velocity then
continue
end
CG.complete = false
CG.velocity = aYP
end
end

local function aYQ(bkJ, CH)
if type(CH) == 'function' then
for aqX, vi in cV do
if vi.destructor then
vi.destructor()
vi.destructor = nil
end
vi.complete = false
if CH(aqX, vi, 0) ~= false then
CA[aqX] = CH
end
end
return
end
for Rr, aqY in CH do
local pF = cV[Rr]
if not pF then
continue
end
if pF.destructor then
pF.destructor()
pF.destructor = nil
end
pF.complete = false
if aqY(Rr, pF, 0) ~= false then
CA[Rr] = aqY
end
end
end

local function aYR(aYS, aYT)
aYS:to(aYg(aYT))
end

local function aYU(aYV, aYW, aYX)
aYV:to(aYh(aYW, aYX))
end

local function aYY(aYZ, aZa, aZb)
aYZ:to(aYi(aZa, aZb))
end

local function aZc(aZd, aZe, aZf)
aZd:to(aYj(aZe, aZf))
end

local function aZg(aqZ, ara)
for arb, aZh in CA do
local Rs = cV[arb]
if Rs and not Rs.complete then
aZh(arb, Rs, ara)
end
end
local pG, Rt = aqZ:get(), aqZ:isComplete()
if not Rt or not CD or Ro ~= pG then
for _, aZi in CB do
task.spawn(aZi, pG, ara)
end
end
if Rt and (not CD or Ro ~= pG) then
for _, aZj in CC do
task.spawn(aZj, pG)
end
end
CD = Rt
Ro = pG
return pG
end

local function aZk()
for _, aZl in cV do
if not aZl.complete then
return false
end
end
return true
end

local function aZm(bkK, aZn)
local arc = vg
vg += 1
CC[arc] = aZn
return function()
CC[arc] = nil
end
end

local function aZo(bkL, aZp)
local ard = vg
vg += 1
CB[ard] = aZp
return function()
CB[ard] = nil
end
end

local function aZq()
CD = false
vg = 1
CE()
table.clear(CB)
table.clear(CC)
table.clear(CA)
for _, Ru in cV do
if Ru.destructor then
Ru.destructor()
Ru.destructor = nil
end
end
end
local are = {
state = cV,
start = aYr,
stop = CE,
get = aYu,
set = aYA,
getVelocity = aYx,
setVelocity = aYL,
impulse = aYH,
patch = aYE,
to = aYQ,
immediate = aYR,
linear = aYU,
spring = aYY,
tween = aZc,
step = aZg,
isComplete = aZk,
onComplete = aZm,
onStep = aZo,
destroy = aZq
}
if aqP.start then
are:start()
end
return are
end
return aYn
end)()
end,




[103] = function()
local bkM, CI, CJ = g(103)
return (function(...)
return function()
local bkN, cw, bV, pH = CJ(CI.Parent.types), CJ(CI.Parent.createMotion), CJ(CI.Parent.solvers.linear), CJ(CI.Parent.utils.spy)
it('should return a Motion', function()
local cg = cw(0)
expect(cg).to.be.ok()
expect(cg.state).to.be.a'table'
expect(cg.start).to.be.a'function'
expect(cg.stop).to.be.a'function'
expect(cg.get).to.be.a'function'
expect(cg.set).to.be.a'function'
expect(cg.getVelocity).to.be.a'function'
expect(cg.setVelocity).to.be.a'function'
expect(cg.patch).to.be.a'function'
expect(cg.impulse).to.be.a'function'
expect(cg.to).to.be.a'function'
expect(cg.step).to.be.a'function'
expect(cg.isComplete).to.be.a'function'
expect(cg.onComplete).to.be.a'function'
expect(cg.onStep).to.be.a'function'
expect(cg.destroy).to.be.a'function'
end)
it('should animate a number', function()
local lU = cw(0)
lU:to(bV(1, {speed = 1}))
lU:step(0.5)
expect(lU:get()).to.equal(0.5)
expect(lU:isComplete()).to.equal(false)
lU:step(0.5)
expect(lU:get()).to.equal(1)
expect(lU:isComplete()).to.equal(true)
end)
it('should animate a vector', function()
local lV = cw(Vector3.new())
lV:to(bV(Vector3.new(0.5, 0.75, 1), {speed = 1}))
lV:step(0.5)
expect(lV:get()).to.equal(Vector3.new(0.5, 0.5, 0.5))
expect(lV:isComplete()).to.equal(false)
lV:step(0.5)
expect(lV:get()).to.equal(Vector3.new(0.5, 0.75, 1))
expect(lV:isComplete()).to.equal(true)
end)
it('should animate an array', function()
local hw = cw {0, 0, 0}
hw:to(bV({0.5, 0.75, 1}, {speed = 1}))
hw:step(0.5)
expect(hw:get()[1]).to.equal(0.5)
expect(hw:get()[2]).to.equal(0.5)
expect(hw:get()[3]).to.equal(0.5)
hw:step(0.5)
expect(hw:get()[1]).to.equal(0.5)
expect(hw:get()[2]).to.equal(0.75)
expect(hw:get()[3]).to.equal(1)
end)
describe("when calling 'step'", function()
it('should call onStep', function()
local lW, fg = cw(0), pH()
lW:onStep(fg.handle)
lW:to(bV(1, {speed = 1}))
lW:step(0.5)
expect(fg.calls).to.equal(1)
expect(fg.arguments[1][1]).to.equal(0.5)
expect(fg.arguments[1][2]).to.equal(0.5)
lW:step(0.5)
expect(fg.calls).to.equal(2)
expect(fg.arguments[2][1]).to.equal(1)
expect(fg.arguments[2][2]).to.equal(0.5)
lW:step(0.5)
expect(fg.calls).to.equal(2)
lW:to(bV(0, {speed = 1}))
lW:step(0.5)
expect(fg.calls).to.equal(3)
expect(fg.arguments[3][1]).to.equal(0.5)
expect(fg.arguments[3][2]).to.equal(0.5)
end)
it('should call onComplete', function()
local lX, lY = cw(0), pH()
lX:onComplete(lY.handle)
lX:to(bV(1, {speed = 1}))
lX:step(0.5)
expect(lY.calls).to.equal(0)
lX:step(0.5)
expect(lY.calls).to.equal(1)
expect(lY.arguments[1][1]).to.equal(1)
lX:step(0.5)
expect(lY.calls).to.equal(1)
lX:to(bV(0, {speed = 1}))
lX:step(1)
expect(lY.calls).to.equal(2)
expect(lY.arguments[2][1]).to.equal(0)
end)
it('should not run completed solvers', function()
local pI, Rv, Rw = cw {a = 0, b = 0}, pH(), pH()
pI:to {
a = Rv.handle,
b = function(aZr, Rx, aZs)
Rw.handle(aZr, Rx, aZs)
Rx.value = 1
Rx.complete = true
end
}
expect(pI.state.a.complete).to.equal(false)
expect(pI.state.b.complete).to.equal(true)
expect(Rv.calls).to.equal(1)
expect(Rw.calls).to.equal(1)
pI:step(1)
expect(pI.state.a.complete).to.equal(false)
expect(pI.state.b.complete).to.equal(true)
expect(Rv.calls).to.equal(2)
expect(Rw.calls).to.equal(1)
end)
end)
describe("when calling 'to'", function()
it('should destroy the old solver', function()
local Ry, Rz = cw(0), pH()
Ry:to(function(bkO, aZt)
aZt.destructor = Rz.handle
end)
Ry:step(1)
expect(Rz.calls).to.equal(0)
Ry:to(bV(1))
expect(Rz.calls).to.equal(1)
end)
it('should accept solvers per key', function()
local dF = cw {a = 0, b = 0}
dF:to {a = bV(1, {speed = 1}), b = bV(1, {speed = 0.5})}
dF:step(0.5)
expect(dF:get().a).to.equal(0.5)
expect(dF:get().b).to.equal(0.25)
expect(dF:isComplete()).to.equal(false)
dF:step(0.5)
expect(dF:get().a).to.equal(1)
expect(dF:get().b).to.equal(0.5)
expect(dF:isComplete()).to.equal(false)
dF:step(1)
expect(dF:get().a).to.equal(1)
expect(dF:get().b).to.equal(1)
expect(dF:isComplete()).to.equal(true)
end)
it('should mount the solver', function()
local aZu, vj = cw(0), pH()
aZu:to(vj.handle)
expect(vj.calls).to.equal(1)
expect(vj.arguments[1][1]).to.equal(1)
expect(vj.arguments[1][2]).to.be.a'table'
expect(vj.arguments[1][3]).to.equal(0)
end)
it('should accept complex solvers', function()
local fT = cw {a = 0, b = 0}
fT:to(bV({a = 1}, {speed = 1}))
fT:to(bV({b = 1}, {speed = 1}))
fT:step(0.5)
expect(fT:get().a).to.equal(0.5)
expect(fT:get().b).to.equal(0.5)
expect(fT:isComplete()).to.equal(false)
fT:step(0.5)
expect(fT:get().a).to.equal(1)
expect(fT:get().b).to.equal(1)
expect(fT:isComplete()).to.equal(true)
end)
end)
describe('when passing options', function()
it('should accept heartbeat', function()
local CK, arf = {}

local function aZv(bkP, arg)
table.insert(CK, arg)

local function aZw()
table.remove(CK, table.find(CK, arg) or -1)
end
return {Disconnect = aZw}
end

local function arh(aZx)
for _, aZy in CK do
aZy(aZx)
end
end
arf = {Connect = aZv}
local vk = cw(0, {heartbeat = arf, start = true})
vk:to(bV(1, {speed = 1}))
arh(0.5)
expect(vk:get()).to.equal(0.5)
expect(vk:isComplete()).to.equal(false)
arh(0.5)
expect(vk:get()).to.equal(1)
expect(vk:isComplete()).to.equal(true)
end)
end)
describe('patching state', function()
it('should set a value', function()
local jD = cw {a = 0, b = 0}
jD:to {a = bV(1, {speed = 1}), b = bV(1, {speed = 0.5})}
jD:step(0.5)
expect(jD:get().a).to.equal(0.5)
expect(jD:get().b).to.equal(0.25)
jD:set {a = 2}
jD:step(0.5)
expect(jD:get().a).to.equal(1.5)
expect(jD:get().b).to.equal(0.5)
end)
it('should flag as incomplete', function()
local lZ = cw {a = 0, b = 0}
lZ:to {a = bV(1, {speed = 1}), b = bV(1, {speed = 1})}
lZ:step(1)
expect(lZ:isComplete()).to.equal(true)
lZ:set {a = 2}
expect(lZ:isComplete()).to.equal(false)
lZ:step(1)
expect(lZ:isComplete()).to.equal(true)
end)
it('should patch the state', function()
local RA = cw {a = 0, b = 0}
RA:patch {a = {value = 1}}
expect(RA:get().a).to.equal(1)
expect(RA:get().b).to.equal(0)
end)
end)
end
end)()
end,




[105] = function()
local bkQ, ari, arj = g(105)
return (function(...)
local bkR, ark = arj(ari.Parent.Parent.types), arj(ari.Parent.Parent.utils.intermediate)

local function aZz(aZA)
local aZB = ark.to(aZA)
return function(aZC, arl)
local arm = ark.index(aZB, aZC)
if not arm then
return false
end
arl.value = arm
arl.complete = true
end
end
return aZz
end)()
end,




[106] = function()
local bkS, arn, aro = g(106)
return (function(...)
return function()
local CL, vl = aro(arn.Parent.Parent.createMotion), aro(arn.Parent.immediate)
it('should set a value', function()
local pJ = CL {x = 0, y = 0}
pJ:to(vl {x = 1, y = 1})
pJ:step(1)
expect(pJ:get()).to.be.ok()
expect(pJ:get().x).to.equal(1)
expect(pJ:get().y).to.equal(1)
expect(pJ:isComplete()).to.equal(true)
end)
it('should set multiple values', function()
local es = CL {x = 0, y = 0}
es:to {x = vl(1), y = vl(1)}
es:step(1)
expect(es:get()).to.be.ok()
expect(es:get().x).to.equal(1)
expect(es:get().y).to.equal(1)
expect(es:isComplete()).to.equal(true)
es:to {x = vl(2), y = vl(2)}
es:step(1)
expect(es:get()).to.be.ok()
expect(es:get().x).to.equal(2)
expect(es:get().y).to.equal(2)
expect(es:isComplete()).to.equal(true)
end)
it('should wake spring after last completion', function()
local hx = CL(0)
hx:linear(1, {speed = 1})
hx:step(1)
expect(hx:isComplete()).to.equal(true)
local RB, RC = 0, 0
hx:onStep(function()
RB += 1
end)
hx:onComplete(function()
RC += 1
end)
hx:immediate(0)
hx:step(1)
expect(hx:isComplete()).to.equal(true)
expect(RB).to.equal(1)
expect(RC).to.equal(1)
hx:step(1)
expect(RB).to.equal(1)
expect(RC).to.equal(1)
end)
it('should trigger events', function()
local pK, RD, RE = CL(0), 0, 0
pK:onStep(function()
RD += 1
end)
pK:onComplete(function()
RE += 1
end)
pK:immediate(0)
pK:step(1)
expect(pK:isComplete()).to.equal(true)
expect(RD).to.equal(1)
expect(RE).to.equal(1)
pK:step(1)
expect(RD).to.equal(1)
expect(RE).to.equal(1)
end)
end
end)()
end,




[107] = function()
local bkT, RF, RG = g(107)
return (function(...)
local bkU, aZD, arp = RG(RF.Parent.Parent.types), RG(RF.Parent.Parent.config), RG(RF.Parent.Parent.utils.intermediate)

local function aZE(RH)
local aZF = (type(RH) == 'table' and {(RH.speed)} or {RH})[1]
return {speed = aZF or aZD.linear.default.speed}
end

local function aZG(aZH, aZI)
local aZJ, aZK = aZE(aZI), arp.to(aZH)
return function(aZL, ma, aZM)
local CM = arp.index(aZK, aZL)
if not CM then
return false
end
local RI = aZJ.speed * aZM * math.sign(CM - ma.value)
if math.abs(RI) >= math.abs(CM - ma.value) then
ma.complete = true
ma.value = CM
ma.velocity = 0
else
ma.value += RI
ma.velocity = RI
end
end
end
return aZG
end)()
end,




[108] = function()
local bkV, arq, arr = g(108)
return (function(...)
return function()
local RJ, vm = arr(arq.Parent.Parent.createMotion), arr(arq.Parent.linear)
it('should animate a value', function()
local mb = RJ(0)
mb:to(vm(1, {speed = 1}))
mb:step(0.5)
expect(mb:get()).to.equal(0.5)
expect(mb:isComplete()).to.equal(false)
mb:step(0.5)
expect(mb:get()).to.equal(1)
expect(mb:isComplete()).to.equal(true)
end)
it('should animate multiple values', function()
local ax = RJ {x = 0, y = 0}
ax:to(vm({x = 1, y = 1}, {speed = 1}))
ax:step(0.5)
expect(ax:get()).to.be.ok()
expect(ax:get().x).to.equal(0.5)
expect(ax:get().y).to.equal(0.5)
expect(ax:isComplete()).to.equal(false)
ax:step(0.5)
expect(ax:get()).to.be.ok()
expect(ax:get().x).to.equal(1)
expect(ax:get().y).to.equal(1)
expect(ax:isComplete()).to.equal(true)
ax:to {x = vm(2, {speed = 1}), y = vm(2, {speed = 0.5})}
ax:step(0.5)
expect(ax:get()).to.be.ok()
expect(ax:get().x).to.equal(1.5)
expect(ax:get().y).to.equal(1.25)
expect(ax:isComplete()).to.equal(false)
ax:step(0.5)
expect(ax:get()).to.be.ok()
expect(ax:get().x).to.equal(2)
expect(ax:get().y).to.equal(1.5)
expect(ax:isComplete()).to.equal(false)
ax:step(1)
expect(ax:get()).to.be.ok()
expect(ax:get().x).to.equal(2)
expect(ax:get().y).to.equal(2)
expect(ax:isComplete()).to.equal(true)
end)
it('should complete if overshooting', function()
local CN = RJ(0)
CN:to(vm(1, {speed = 1}))
CN:step(1000)
expect(CN:get()).to.equal(1)
expect(CN:isComplete()).to.equal(true)
end)
end
end)()
end,




[109] = function()
local bkW, RK, RL = g(109)
return (function(...)
local bkX, ars, art, RM, aZN = RL(RK.Parent.Parent.types), RL(RK.Parent.Parent.config), RL(RK.Parent.Parent.utils.intermediate), 1, 100

local function aZO(et)
local RN, aru, arv = et.mass or 1, et.tension or ars.spring.default.tension, et.friction or ars.spring.default.friction
if et.frequency or et.damping then
local arw, aZP = et.frequency or 0.5, et.damping or 1
aru = (2 * math.pi / arw) ^ 2 * RN
arv = (4 * math.pi * aZP * RN) / arw
end
return {
mass = RN,
tension = aru,
friction = arv,
position = et.position,
velocity = et.velocity,
impulse = et.impulse,
restingVelocity = et.restingVelocity or 0.001,
restingPosition = et.restingPosition or 0.0001
}
end

local function aZQ(aZR, aZS)
local jE, aZT, arx = aZO(aZS or {}), art.to(aZR), true
return function(aZU, fh, aZV)
local CO = art.index(aZT, aZU)
if not CO then
return false
end
if arx then
arx = false
fh.value = (jE.position or fh.value or 0)
fh.velocity = (jE.velocity or fh.velocity or 0) + (jE.impulse or 0)
end
local CP, vn, aZW = fh.value, fh.velocity or 0, math.min(math.ceil((aZV * 1000) / RM), aZN)
for bkY = 1, aZW do
local aZX, aZY = -jE.tension * 0.000001 * (CP - CO), -jE.friction * 0.001 * vn
local aZZ = (aZX + aZY) / jE.mass
vn += aZZ * RM
CP += vn * RM
end
if math.abs(vn) < jE.restingVelocity and math.abs(CP - CO) < jE.restingPosition then
fh.complete = true
fh.value = CO
fh.velocity = 0
else
fh.value = CP
fh.velocity = vn
end
end
end
return aZQ
end)()
end,




[110] = function()
local bkZ, RO, RP = g(110)
return (function(...)
return function()
local RQ, fU, cW, fV = RP(RO.Parent.Parent.createMotion), RP(RO.Parent.Parent.utils.snapshot), RP(RO.Parent.spring), {
default = '[0.37,0.73,0.9,0.96,0.98,0.99,0.99,0.99,0.99,1]',
underdamped = '[0.41,0.84,1.01,1.03,1.02,1.01,0.99,0.99,0.99,1]',
critical = '[0.36,0.71,0.89,0.95,0.98,0.99,0.99,0.99,0.99,1]',
overdamped = [=[[0.31,0.6,0.78,0.87,0.93,0.96,0.97,0.98,0.99,0.99,0.99,0.99,0.99,0.99,0.99,0.99]]=],
tension_200 = '[0.43,0.81,0.95,0.99,0.99,1.01,1.01,1]',
tension_300 = '[0.61,0.98,1.03,1.01,0.99,0.99,1]',
mass_half = [=[[0.44,0.74,0.87,0.94,0.97,0.98,0.99,0.99,0.99,0.99,0.99,0.99,1]]=],
mass_2 = [=[[0.27,0.67,0.92,1.03,1.05,1.03,1.02,1.01,0.99,0.99,0.99,0.99,1]]=],
friction_20 = '[0.43,0.85,1.01,1.03,1.01,1.01,0.99,0.99,0.99,1]',
friction_30 = [=[[0.35,0.67,0.84,0.92,0.96,0.98,0.99,0.99,0.99,0.99,0.99,0.99,1]]=]
}
it('should animate a value', function()
local ary = fU.testSnapshot(cW(1), fV.default)
expect(ary:get()).to.equal(1)
expect(ary:isComplete()).to.equal(true)
end)
it('should accept damping ratio', function()
local pL
pL = fU.testSnapshot(cW(1, {damping = 0.75}), fV.underdamped)
expect(pL:isComplete()).to.equal(true)
pL = fU.testSnapshot(cW(1, {damping = 1}), fV.critical)
expect(pL:isComplete()).to.equal(true)
pL = fU.testSnapshot(cW(1, {damping = 1.3}), fV.overdamped)
expect(pL:isComplete()).to.equal(false)
end)
it('should accept tension', function()
local CQ
CQ = fU.testSnapshot(cW(1, {tension = 200}), fV.tension_200)
expect(CQ:isComplete()).to.equal(true)
CQ = fU.testSnapshot(cW(1, {tension = 300}), fV.tension_300)
expect(CQ:isComplete()).to.equal(true)
end)
it('should accept mass', function()
local CR
CR = fU.testSnapshot(cW(1, {mass = 0.5}), fV.mass_half)
expect(CR:isComplete()).to.equal(true)
CR = fU.testSnapshot(cW(1, {mass = 2}), fV.mass_2)
expect(CR:isComplete()).to.equal(true)
end)
it('should accept friction', function()
local CS
CS = fU.testSnapshot(cW(1, {friction = 20}), fV.friction_20)
expect(CS:isComplete()).to.equal(true)
CS = fU.testSnapshot(cW(1, {friction = 30}), fV.friction_30)
expect(CS:isComplete()).to.equal(true)
end)
describe('when passed initial values', function()
it('should accept position', function()
local arz = RQ(0)
arz:to(cW(1, {position = 0.5}))
expect(arz:get()).to.equal(0.5)
end)
it('should accept velocity', function()
local CT = RQ(0)
CT:to(cW(1, {velocity = 1000}))
expect(CT.state[1].velocity).to.equal(1000)
CT:step(0.1)
expect(CT:get() > 1).to.equal(true)
end)
it('should apply impulse', function()
local RR = RQ(0)
RR:to(cW(1, {impulse = 1}))
RR:to(cW(1, {impulse = 1}))
expect(RR.state[1].velocity).to.equal(2)
end)
end)
end
end)()
end,




[111] = function()
local bla, CU, CV = g(111)
return (function(...)
local baa, blb, bab, arA, bac = game:GetService'TweenService', CV(CU.Parent.Parent.types), CV(CU.Parent.Parent.config), CV(CU.Parent.Parent.utils.intermediate), CV(CU.Parent.Parent.utils.merge)

local function bad(bae, baf, pM)
local bag, RS = TweenInfo.new(pM.time, pM.style, pM.direction, pM.repeatCount, pM.reverses, pM.delayTime), Instance.new'NumberValue'
local bah = baa:Create(RS, bag, {Value = baf})
RS.Value = bae
return {value = RS, tween = bah, complete = false}
end

local function bai(baj, bak)
local bal, bam, RT = bac(bab.tween.default, bak or {}), arA.to(baj), {}
return function(CW, mc)
local RU = arA.index(bam, CW)
if not RU then
return false
end
if not mc.destructor then
local jF = bad(mc.value, RU, bal)
RT[CW] = jF
jF.tween.Completed:Connect(function()
jF.complete = true
jF.value:Destroy()
jF.tween:Destroy()
end)
jF.tween:Play()

function mc.destructor()
jF.tween:Destroy()
jF.value:Destroy()
RT[CW] = nil
end
end
local RV = RT[CW]
if not RV then
mc.complete = true
elseif RV.complete then
mc.complete = true
mc.value = RU
else
mc.value = RV.value.Value
end
end
end
return bai
end)()
end,




[112] = function()
local blc, arB, arC = g(112)
return (function(...)
return function()
local arD, CX = arC(arB.Parent.Parent.createMotion), arC(arB.Parent.tween)
it('should animate a value', function()
local vo = arD(0)
vo:to(CX(1, {time = 0.01}))
vo:step(0)
expect(vo:get()).to.equal(0)
task.wait(0.05)
vo:step(0)
expect(vo:get()).to.equal(1)
end)
it('should animate multiple values', function()
local ba = arD {x = 0, y = 0}
ba:to(CX({x = 1, y = 2}, {time = 0.01}))
ba:step(0)
expect(ba:get()).to.be.ok()
expect(ba:get().x).to.equal(0)
expect(ba:get().y).to.equal(0)
task.wait(0.05)
ba:step(0)
expect(ba:get()).to.be.ok()
expect(ba:get().x).to.equal(1)
expect(ba:get().y).to.equal(2)
ba:to {x = CX(2, {time = 0.01}), y = CX(3, {time = 0.1})}
ba:step(0)
expect(ba:get()).to.be.ok()
expect(ba:get().x).to.equal(1)
expect(ba:get().y).to.equal(2)
task.wait(0.05)
ba:step(0)
expect(ba:get()).to.be.ok()
expect(ba:get().x).to.equal(2)
expect(ba:get().y).to.never.equal(3)
task.wait(0.05)
ba:step(0)
expect(ba:get()).to.be.ok()
expect(ba:get().x).to.equal(2)
expect(ba:get().y).to.equal(3)
end)
end
end)()
end,




[113] = function()
g(113)
return (function(...)
return nil
end)()
end,




[115] = function()
g(115)
return (function(...)
local function ban(CY, ...)
assert(type(CY) == 'table', `Expected a table for first argument, got ${type(CY)}`)
for bao = 1, select('#', ...) do
local bap = select(bao, ...)
for baq, bar in bap do
CY[baq] = bar
end
end
return CY
end
return ban
end)()
end,




[116] = function()
g(116)
return (function(...)
local CZ = {
number = {
to = function(bas)
return {bas}
end,
from = function(bat)
return bat[1]
end
},
table = {
to = function(bau)
return bau
end,
from = function(bav)
return bav
end
},
UDim2 = {
to = function(Da)
return {Da.X.Scale, Da.X.Offset, Da.Y.Scale, Da.Y.Offset}
end,
from = function(Db)
return UDim2.new(Db[1], math.round(Db[2]), Db[3], math.round(Db[4]))
end
},
UDim = {
to = function(arE)
return {arE.Scale, arE.Offset}
end,
from = function(arF)
return UDim.new(arF[1], math.round(arF[2]))
end
},
Vector2 = {
to = function(arG)
return {arG.X, arG.Y}
end,
from = function(baw)
return Vector2.new(table.unpack(baw, 1, 2))
end
},
Vector3 = {
to = function(RW)
return {RW.X, RW.Y, RW.Z}
end,
from = function(bax)
return Vector3.new(table.unpack(bax, 1, 3))
end
},
Color3 = {
to = function(RX)
return {RX.R, RX.G, RX.B}
end,
from = function(RY)
return Color3.new(math.clamp(RY[1], 0, 1), math.clamp(RY[2], 0, 1), math.clamp(RY[3], 0, 1))
end
},
CFrame = {
to = function(bay)
return {bay:GetComponents()}
end,
from = function(baz)
return CFrame.new(table.unpack(baz))
end
}
}

local function baA(RZ)
local Sa = typeof(RZ)
if CZ[Sa] then
return CZ[Sa].to(RZ)
else
error(`Ripple received an unsupported value '{RZ}' of type '{Sa}'`)
end
end

local function baB(arH, Sb)
if CZ[Sb] then
return CZ[Sb].from(arH)
else
error(`Ripple received an unsupported value '{arH}' of type '{Sb}'`)
end
end

local function baC(arI, baD)
return arI[baD] or arI[1]
end
return {to = baA, from = baB, index = baC}
end)()
end,




[117] = function()
g(117)
return (function(...)
local function baE(baF, baG)
local arJ = table.clone(baF)
for baH, baI in pairs(baG) do
arJ[baH] = baI
end
return arJ
end
return baE
end)()
end,




[118] = function()
local bld, arK, arL = g(118)
return (function(...)
local baJ, ble, baK, baL, baM = game:GetService'HttpService', arL(arK.Parent.Parent.types), arL(arK.Parent.Parent.createMotion), 0.1, 20

local function arM(baN, baO)
local arN, Sc = {}, baK(0)
Sc:to(baN)
for blf = 1, baO or baM do
local jG = Sc:step(baL)
jG = (jG < 1 and {(math.floor(jG * 100) / 100)} or {((jG > 1 and {(math.ceil(jG * 100) / 100)} or {jG})[1])})[1]
table.insert(arN, jG)
if jG == 1 then
break
end
end
return baJ:JSONEncode(arN), Sc
end

local function baP(baQ, Sd)
local baR = select(2, string.gsub(Sd, ',', ',')) + 1
local arO, baS = arM(baQ, baR)
if arO ~= Sd then
error(`Snapshot does not match expected value.\n\nExpected:\n{Sd}\n\nActual:\n{arO}`, 2)
end
return baS
end
return {createSnapshot = arM, testSnapshot = baP}
end)()
end,




[119] = function()
g(119)
return (function(...)
local function baT()
local vp

local function baU(...)
vp.calls += 1
vp.arguments[vp.calls] = {...}
end
vp = {calls = 0, arguments = {}, handle = baU}
return vp
end
return baT
end)()
end,




[121] = function()
local blg, arP, arQ = g(121)
return (function(...)
local Se
do
Se = false
local Sf, arR = Instance.new'BindableEvent', false
Sf.Event:Connect(function()
arR = true
end)
Sf:Fire()
Sf:Destroy()
if arR == false then
Se = true
end
end
local baV = Se and arQ(arP.Deferred) or arQ(arP.Immediate)
return baV
end)()
end,




[122] = function()
g(122)
return (function(...)
local ch = {}
ch.__index = ch
local md = {}
md.__index = md

function ch.new()
return setmetatable({_active = true, _head = nil}, ch)
end

function ch.Is(arS)
return typeof(arS) == 'table' and getmetatable(arS) == ch
end

function ch:IsActive()
return self._active == true
end

function ch:Connect(arT)
assert(typeof(arT) == 'function', 'Must be function')
if self._active ~= true then
return setmetatable({Connected = false, _node = nil}, md)
end
local Sg = self._head
local Dc = {_signal = self, _connection = nil, _handler = arT, _next = Sg, _prev = nil}
if Sg ~= nil then
Sg._prev = Dc
end
self._head = Dc
local arU = setmetatable({Connected = true, _node = Dc}, md)
Dc._connection = arU
return arU
end

function ch:Once(arV)
assert(typeof(arV) == 'function', 'Must be function')
local vq
vq = self:Connect(function(...)
if vq == nil then
return
end
vq:Disconnect()
vq = nil
arV(...)
end)
return vq
end
ch.ConnectOnce = ch.Once

function ch:Wait()
local Sh
do
Sh = coroutine.running()
local Dd
Dd = self:Connect(function(...)
if Dd == nil then
return
end
Dd:Disconnect()
Dd = nil
if coroutine.status(Sh) == 'suspended' then
task.spawn(Sh, ...)
end
end)
end
return coroutine.yield()
end

function ch:Fire(...)
local De = self._head
while De ~= nil do
task.defer(De._handler, ...)
De = De._next
end
end

function ch:DisconnectAll()
local vr = self._head
while vr ~= nil do
local Si = vr._connection
if Si ~= nil then
Si.Connected = false
Si._node = nil
vr._connection = nil
end
vr = vr._next
end
self._head = nil
end

function ch:Destroy()
if self._active ~= true then
return
end
self:DisconnectAll()
self._active = false
end

function md:Disconnect()
if self.Connected ~= true then
return
end
self.Connected = false
local Df = self._node
local Sj, Dg = Df._prev, Df._next
if Dg ~= nil then
Dg._prev = Sj
end
if Sj ~= nil then
Sj._next = Dg
else
Df._signal._head = Dg
end
Df._connection = nil
self._node = nil
end
md.Destroy = md.Disconnect
return ch
end)()
end,




[123] = function()
g(123)
return (function(...)
do
error'This is not supposed to run!'
end
local eu = {}
eu.__index = eu
local Sk = {}
Sk.__index = Sk

function eu.new()
return {}
end

function eu.Is(blh)
return true
end

function eu:IsActive()
return true
end

function eu:Connect(bli) end

function eu:Once(blj) end

function eu:Wait() end

function eu:Fire(...) end

function eu:DisconnectAll() end

function eu:Destroy() end

function Sk:Disconnect() end
local Sl = {}

function Sl.new()
return eu.new()
end

function Sl.Is(blk)
return true
end
return Sl
end)()
end,




[124] = function()
local bll, baW, baX = g(124)
return (function(...)
local baY, hy = baX(baW.Parent.Deferred), {}
do
for baZ, bba in pairs(baY) do
hy[baZ] = bba
end
hy.__index = hy
end
local pN

local function bbb(bbc, ...)
local bbd = pN
pN = nil
bbc(...)
pN = bbd
end

local function bbe()
pN = coroutine.running()
while true do
bbb(coroutine.yield())
end
end

function hy.new()
return setmetatable({_active = true, _head = nil}, hy)
end

function hy.Is(arW)
return typeof(arW) == 'table' and getmetatable(arW) == hy
end

function hy:Fire(...)
local vs = self._head
while vs ~= nil do
if vs._connection ~= nil then
if pN == nil then
task.spawn(bbe)
end
task.spawn(pN, vs._handler, ...)
end
vs = vs._next
end
end
return hy
end)()
end,




[125] = function()
g(125)
return (function(...)
return error'Not meant to run.'
end)()
end,




[126] = function()
g(126)
return (function(...)
return {
package = {
authors = {'RBLXUtils', 'LucasMZReal'},
description = [[FastSignal is a signal library made with consistency and expectable behaviour in mind, it is efficient, easy to use, and widely compatible.]],
license = 'MIT',
name = 'lucasmzreal/fastsignal',
realm = 'shared',
registry = 'https://github.com/UpliftGames/wally-index',
version = '10.4.0'
}
}
end)()
end,




[128] = function()
local blm, pO, pP = g(128)
return (function(...)
local bbf = {
SingleMotor = pP(pO.SingleMotor),
GroupMotor = pP(pO.GroupMotor),
Instant = pP(pO.Instant),
Linear = pP(pO.Linear),
Spring = pP(pO.Spring),
isMotor = pP(pO.isMotor)
}
return bbf
end)()
end,




[129] = function()
local bln, bbg, bbh = g(129)
return (function(...)
local bbi, Sm, Sn, ci = game:GetService'RunService', bbh(bbg.Parent.Signal), function() end, {}
ci.__index = ci

function ci.new()
return setmetatable({_onStep = Sm.new(), _onStart = Sm.new(), _onComplete = Sm.new()}, ci)
end

function ci:onStep(bbj)
return self._onStep:connect(bbj)
end

function ci:onStart(bbk)
return self._onStart:connect(bbk)
end

function ci:onComplete(bbl)
return self._onComplete:connect(bbl)
end

function ci:start()
if not self._connection then
self._connection = bbi.RenderStepped:Connect(function(bbm)
self:step(bbm)
end)
end
end

function ci:stop()
if self._connection then
self._connection:Disconnect()
self._connection = nil
end
end
ci.destroy = ci.stop
ci.step = Sn
ci.getValue = Sn
ci.setGoal = Sn

function ci:__tostring()
return 'Motor'
end
return ci
end)()
end,




[130] = function()
local blo, bbn, bbo = g(130)
return (function(...)
return function()
local arX, arY = game:GetService'RunService', bbo(bbn.Parent.BaseMotor)
describe('connection management', function()
local Dh = arY.new()
it('should hook up connections on :start()', function()
Dh:start()
expect(typeof(Dh._connection)).to.equal'RBXScriptConnection'
end)
it('should remove connections on :stop() or :destroy()', function()
Dh:stop()
expect(Dh._connection).to.equal(nil)
end)
end)
it('should call :step() with deltaTime', function()
local So, Sp = (arY.new())

function So:step(...)
Sp = {...}
So:stop()
end
So:start()
local bbp = arX.RenderStepped:Wait()
arX.RenderStepped:Wait()
expect(Sp).to.be.ok()
expect(Sp[1]).to.equal(bbp)
end)
end
end)()
end,




[131] = function()
local blp, Sq, Sr = g(131)
return (function(...)
local arZ, bbq, bbr = Sr(Sq.Parent.BaseMotor), Sr(Sq.Parent.SingleMotor), Sr(Sq.Parent.isMotor)
local fW = setmetatable({}, arZ)
fW.__index = fW

local function bbs(pQ)
if bbr(pQ) then
return pQ
end
local Ss = typeof(pQ)
if Ss == 'number' then
return bbq.new(pQ, false)
elseif Ss == 'table' then
return fW.new(pQ, false)
end
error(('Unable to convert %q to motor; type %s is unsupported'):format(pQ, Ss), 2)
end

function fW.new(Di, asa)
assert(Di, 'Missing argument #1: initialValues')
assert(typeof(Di) == 'table', 'initialValues must be a table!')
assert(not Di.step, [[initialValues contains disallowed property "step". Did you mean to put a table of values here?]])
local pR = setmetatable(arZ.new(), fW)
if asa ~= nil then
pR._useImplicitConnections = asa
else
pR._useImplicitConnections = true
end
pR._complete = true
pR._motors = {}
for bbt, bbu in pairs(Di) do
pR._motors[bbt] = bbs(bbu)
end
return pR
end

function fW:step(bbv)
if self._complete then
return true
end
local St = true
for _, bbw in pairs(self._motors) do
local bbx = bbw:step(bbv)
if not bbx then
St = false
end
end
self._onStep:fire(self:getValue())
if St then
if self._useImplicitConnections then
self:stop()
end
self._complete = true
self._onComplete:fire()
end
return St
end

function fW:setGoal(asb)
assert(not asb.step, [[goals contains disallowed property "step". Did you mean to put a table of goals here?]])
self._complete = false
self._onStart:fire()
for asc, bby in pairs(asb) do
local bbz = assert(self._motors[asc], ('Unknown motor for key %s'):format(asc))
bbz:setGoal(bby)
end
if self._useImplicitConnections then
self:start()
end
end

function fW:getValue()
local asd = {}
for bbA, bbB in pairs(self._motors) do
asd[bbA] = bbB:getValue()
end
return asd
end

function fW:__tostring()
return 'Motor(Group)'
end
return fW
end)()
end,




[132] = function()
local blq, Su, Sv = g(132)
return (function(...)
return function()
local vt, vu, bbC = Sv(Su.Parent.GroupMotor), Sv(Su.Parent.Instant), Sv(Su.Parent.Spring)
it('should complete when all child motors are complete', function()
local me = vt.new({A = 1, B = 2}, false)
expect(me._complete).to.equal(true)
me:setGoal {A = vu.new(3), B = bbC.new(4, {frequency = 7.5, dampingRatio = 1})}
expect(me._complete).to.equal(false)
me:step(1.6666666666666665E-2)
expect(me._complete).to.equal(false)
for blr = 1, 30 do
me:step(1.6666666666666665E-2)
end
expect(me._complete).to.equal(true)
end)
it('should start when the goal is set', function()
local Sw, Dj = vt.new({A = 0}, false), false
Sw:onStart(function()
Dj = not Dj
end)
Sw:setGoal {A = vu.new(1)}
expect(Dj).to.equal(true)
Sw:setGoal {A = vu.new(1)}
expect(Dj).to.equal(false)
end)
it('should properly return all values', function()
local bbD = vt.new({A = 1, B = 2}, false)
local ase = bbD:getValue()
expect(ase.A).to.equal(1)
expect(ase.B).to.equal(2)
end)
it('should error when a goal is given to GroupMotor.new', function()
local bbE = pcall(function()
vt.new(vu.new(0))
end)
expect(bbE).to.equal(false)
end)
it([[should error when a single goal is provided to GroupMotor:step]], function()
local bbF = pcall(function()
vt.new {a = 1}:setGoal(vu.new(0))
end)
expect(bbF).to.equal(false)
end)
end
end)()
end,




[133] = function()
g(133)
return (function(...)
local pS = {}
pS.__index = pS

function pS.new(bbG)
return setmetatable({_targetValue = bbG}, pS)
end

function pS:step()
return {complete = true, value = self._targetValue}
end
return pS
end)()
end,




[134] = function()
local bls, bbH, bbI = g(134)
return (function(...)
return function()
local bbJ = bbI(bbH.Parent.Instant)
it('should return a completed state with the provided value', function()
local bbK = bbJ.new(1.23)
local asf = bbK:step(0.1, {value = 0, complete = false})
expect(asf.complete).to.equal(true)
expect(asf.value).to.equal(1.23)
end)
end
end)()
end,




[135] = function()
g(135)
return (function(...)
local pT = {}
pT.__index = pT

function pT.new(asg, Sx)
assert(asg, 'Missing argument #1: targetValue')
Sx = Sx or {}
return setmetatable({_targetValue = asg, _velocity = Sx.velocity or 1}, pT)
end

function pT:step(bbL, bbM)
local pU, Sy, ash = bbL.value, self._velocity, self._targetValue
local asi = bbM * Sy
local asj = asi >= math.abs(ash - pU)
pU = pU + asi * (ash > pU and 1 or -1)
if asj then
pU = self._targetValue
Sy = 0
end
return {complete = asj, value = pU, velocity = Sy}
end
return pT
end)()
end,




[136] = function()
local blt, ask, asl = g(136)
return (function(...)
return function()
local Sz, SA = asl(ask.Parent.SingleMotor), asl(ask.Parent.Linear)
describe('completed state', function()
local Dk, bbN = Sz.new(0, false), SA.new(1, {velocity = 1})
Dk:setGoal(bbN)
for blu = 1, 60 do
Dk:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Dk._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Dk._state.value).to.equal(1)
end)
end)
describe('uncompleted state', function()
local SB, bbO = Sz.new(0, false), SA.new(1, {velocity = 1})
SB:setGoal(bbO)
for blv = 1, 59 do
SB:step(1.6666666666666665E-2)
end
it('should be uncomplete', function()
expect(SB._state.complete).to.equal(false)
end)
end)
describe('negative velocity', function()
local Dl, bbP = Sz.new(1, false), SA.new(0, {velocity = 1})
Dl:setGoal(bbP)
for blw = 1, 60 do
Dl:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Dl._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Dl._state.value).to.equal(0)
end)
end)
end
end)()
end,




[137] = function()
g(137)
return (function(...)
local pV = {}
pV.__index = pV

function pV.new(bbQ, bbR)
return setmetatable({signal = bbQ, connected = true, _handler = bbR}, pV)
end

function pV:disconnect()
if self.connected then
self.connected = false
for bbS, bbT in pairs(self.signal._connections) do
if bbT == self then
table.remove(self.signal._connections, bbS)
return
end
end
end
end
local jH = {}
jH.__index = jH

function jH.new()
return setmetatable({_connections = {}, _threads = {}}, jH)
end

function jH:fire(...)
for _, bbU in pairs(self._connections) do
bbU._handler(...)
end
for _, bbV in pairs(self._threads) do
coroutine.resume(bbV, ...)
end
self._threads = {}
end

function jH:connect(bbW)
local asm = pV.new(self, bbW)
table.insert(self._connections, asm)
return asm
end

function jH:wait()
table.insert(self._threads, coroutine.running())
return coroutine.yield()
end
return jH
end)()
end,




[138] = function()
local blx, bbX, bbY = g(138)
return (function(...)
return function()
local SC = bbY(bbX.Parent.Signal)
it('should invoke all connections, instantly', function()
local SD, asn, aso = (SC.new())
SD:connect(function(bbZ)
asn = bbZ
end)
SD:connect(function(bca)
aso = bca
end)
SD:fire'hello'
expect(asn).to.equal'hello'
expect(aso).to.equal'hello'
end)
it('should return values when :wait() is called', function()
local asp = SC.new()
spawn(function()
asp:fire(123, 'hello')
end)
local bcb, bcc = asp:wait()
expect(bcb).to.equal(123)
expect(bcc).to.equal'hello'
end)
it('should properly handle disconnections', function()
local asq, asr = SC.new(), false
local bcd = asq:connect(function()
asr = true
end)
bcd:disconnect()
asq:fire()
expect(asr).to.equal(false)
end)
end
end)()
end,




[139] = function()
local bly, bce, bcf = g(139)
return (function(...)
local ass = bcf(bce.Parent.BaseMotor)
local hz = setmetatable({}, ass)
hz.__index = hz

function hz.new(SE, ast)
assert(SE, 'Missing argument #1: initialValue')
assert(typeof(SE) == 'number', 'initialValue must be a number!')
local vv = setmetatable(ass.new(), hz)
if ast ~= nil then
vv._useImplicitConnections = ast
else
vv._useImplicitConnections = true
end
vv._goal = nil
vv._state = {complete = true, value = SE}
return vv
end

function hz:step(bcg)
if self._state.complete then
return true
end
local Dm = self._goal:step(self._state, bcg)
self._state = Dm
self._onStep:fire(Dm.value)
if Dm.complete then
if self._useImplicitConnections then
self:stop()
end
self._onComplete:fire()
end
return Dm.complete
end

function hz:getValue()
return self._state.value
end

function hz:setGoal(bch)
self._state.complete = false
self._goal = bch
self._onStart:fire()
if self._useImplicitConnections then
self:start()
end
end

function hz:__tostring()
return 'Motor(Single)'
end
return hz
end)()
end,




[140] = function()
local blz, asu, asv = g(140)
return (function(...)
return function()
local SF, Dn = asv(asu.Parent.SingleMotor), asv(asu.Parent.Instant)
it('should assign new state on step', function()
local Do = SF.new(0, false)
Do:setGoal(Dn.new(5))
Do:step(1.6666666666666665E-2)
expect(Do._state.complete).to.equal(true)
expect(Do._state.value).to.equal(5)
end)
it([[should invoke onComplete listeners when the goal is completed]], function()
local SG, asw = SF.new(0, false), false
SG:onComplete(function()
asw = true
end)
SG:setGoal(Dn.new(5))
SG:step(1.6666666666666665E-2)
expect(asw).to.equal(true)
end)
it('should start when the goal is set', function()
local SH, Dp = SF.new(0, false), false
SH:onStart(function()
Dp = not Dp
end)
SH:setGoal(Dn.new(5))
expect(Dp).to.equal(true)
SH:setGoal(Dn.new(5))
expect(Dp).to.equal(false)
end)
end
end)()
end,




[141] = function()
g(141)
return (function(...)
local bci, bcj, asx, pW = 0.001, 0.001, 0.0001, {}
pW.__index = pW

function pW.new(asy, Dq)
assert(asy, 'Missing argument #1: targetValue')
Dq = Dq or {}
return setmetatable({_targetValue = asy, _frequency = Dq.frequency or 4, _dampingRatio = Dq.dampingRatio or 1}, pW)
end

function pW:step(asz, cj)
local fi, cx, pX, bck, vw = self._dampingRatio, self._frequency * 2 * math.pi, self._targetValue, asz.value, asz.velocity or 0
local pY, Dr, vx, vy = bck - pX, (math.exp(-fi * cx * cj))
if fi == 1 then
vx = (pY * (1 + cx * cj) + vw * cj) * Dr + pX
vy = (vw * (1 - cx * cj) - pY * (cx * cx * cj)) * Dr
elseif fi < 1 then
local dG = math.sqrt(1 - fi * fi)
local asA, asB, vz = math.cos(cx * dG * cj), (math.sin(cx * dG * cj))
if dG > asx then
vz = asB / dG
else
local pZ = cj * cx
vz = pZ + ((pZ * pZ) * (dG * dG) * (dG * dG) / 20 - dG * dG) * (pZ * pZ * pZ) / 6
end
local SI
if cx * dG > asx then
SI = asB / (cx * dG)
else
local qa = cx * dG
SI = cj + ((cj * cj) * (qa * qa) * (qa * qa) / 20 - qa * qa) * (cj * cj * cj) / 6
end
vx = (pY * (asA + fi * vz) + vw * SI) * Dr + pX
vy = (vw * (asA - vz * fi) - pY * (vz * cx)) * Dr
else
local SJ = math.sqrt(fi * fi - 1)
local SK, asC = -cx * (fi - SJ), -cx * (fi + SJ)
local asD = (vw - pY * SK) / (2 * cx * SJ)
local bcl = pY - asD
local asE, asF = bcl * math.exp(SK * cj), asD * math.exp(asC * cj)
vx = asE + asF + pX
vy = asE * SK + asF * asC
end
local asG = math.abs(vy) < bci and math.abs(vx - pX) < bcj
return {complete = asG, value = asG and pX or vx, velocity = vy}
end
return pW
end)()
end,




[142] = function()
local blA, asH, asI = g(142)
return (function(...)
return function()
local asJ, asK = asI(asH.Parent.SingleMotor), asI(asH.Parent.Spring)
describe('completed state', function()
local Ds, bcm = asJ.new(0, false), asK.new(1, {frequency = 2, dampingRatio = 0.75})
Ds:setGoal(bcm)
for blB = 1, 100 do
Ds:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Ds._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Ds._state.value).to.equal(1)
end)
end)
it('should inherit velocity', function()
local Dt = asJ.new(0, false)
Dt._state = {complete = false, value = 0, velocity = -5}
local bcn = asK.new(1, {frequency = 2, dampingRatio = 1})
Dt:setGoal(bcn)
Dt:step(1.6666666666666665E-2)
expect(Dt._state.velocity < 0).to.equal(true)
end)
end
end)()
end,




[143] = function()
g(143)
return (function(...)
local function bco(bcp)
local asL = tostring(bcp):match'^Motor%((.+)%)$'
if asL then
return true, asL
else
return false
end
end
return bco
end)()
end,




[144] = function()
local blC, SL, SM = g(144)
return (function(...)
return function()
local vA, bcq, bcr = SM(SL.Parent.isMotor), SM(SL.Parent.SingleMotor), SM(SL.Parent.GroupMotor)
local asM, asN = bcq.new(0), bcr.new {}
it('should properly detect motors', function()
expect(vA(asM)).to.equal(true)
expect(vA(asN)).to.equal(true)
end)
it("shouldn't detect things that aren't motors", function()
expect(vA {}).to.equal(false)
end)
it('should return the proper motor type', function()
local _, bcs = vA(asM)
local _, bct = vA(asN)
expect(bcs).to.equal'Single'
expect(bct).to.equal'Group'
end)
end
end)()
end,




[145] = function()
local blD, bcu, asO = g(145)
return (function(...)
local asP = bcu.Parent.Parent
local vB, bcv = asO(asP.Modules.Creator), asO(asP.Modules.Layout)
local r = vB.New
local bcw = game:GetService('Players')
local bcx = game:GetService('TweenService')
local asQ = game:GetService('UserInputService')
local asR = game:GetService('Lighting')
local SN = game:GetService('Workspace')
local blE = game:GetService('RunService')

local asS = {}

function asS.New(hA, ak)
ak = typeof(ak) == 'table' and ak or {}
local hB = bcw.LocalPlayer
local vC = ak.Parent or (hA and hA.UIContainer)
if not vC then
local bcy, asT = pcall(function()
return (gethui or get_hidden_ui)()
end)
if bcy and asT then
vC = asT
else
local bcz, bcA = pcall(function()
return game:GetService('CoreGui')
end)
vC = (bcz and bcA) or (hB and hB:WaitForChild('PlayerGui', 5))
end
end

local asU = tostring(ak.Name or 'RezHub_KaitunHUD')
local asV = tostring(ak.BlurName or 'RezHubKaitunBlur')
for _, asW in next, {vC, pcall(function() return game:GetService('CoreGui') end) and game:GetService('CoreGui') or nil, hB and hB:FindFirstChild('PlayerGui')} do
if asW then
for _, bcB in next, {asU, 'RezHub_HUD', 'RezHub_KaitunHUD'} do
local asX = asW:FindFirstChild(bcB)
if asX then
pcall(function() asX:Destroy() end)
end
end
end
end
local asY = asR:FindFirstChild(asV)
if asY then
pcall(function() asY:Destroy() end)
end

local v = {
Bg = Color3.fromRGB(16, 23, 36),
Deck = Color3.fromRGB(255, 255, 255),
Border = Color3.fromRGB(165, 195, 235),
Gold = Color3.fromRGB(255, 219, 102),
Emerald = Color3.fromRGB(72, 235, 168),
Amber = Color3.fromRGB(255, 204, 77),
Purple = Color3.fromRGB(192, 148, 255),
Cyan = Color3.fromRGB(102, 214, 255),
TextPure = Color3.fromRGB(248, 251, 255),
TextSub = Color3.fromRGB(220, 230, 244),
TextDim = Color3.fromRGB(156, 174, 198),
ErrorRed = Color3.fromRGB(255, 102, 128),
SpringExpand = TweenInfo.new(0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
SpringCollapse = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
SpringBouncy = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
Quick = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
}

local function hC(bcC)
return vB.GetCustomIconAsset(bcC) or ''
end
local hD = {
Target = hC('target'),
Shield = hC('shield'),
Cpu = hC('cpu'),
Crown = hC('crown'),
Coins = hC('coins'),
Gem = hC('gem'),
Swords = hC('swords'),
ChevronDown = hC('chevron-down'),
Minus = hC('minus')
}

local mf = bcv.IsMobile
local Du = ak.DefaultOpen ~= false
local bb = {
IsOpen = Du,
ActiveTweens = setmetatable({}, {__mode = 'k'}),
Labels = {},
CurrentIslandTask = '',
IslandTransitionId = 0,
LastIslandTransitionAt = 0,
StartTime = tonumber(ak.StartTime) or os.time(),
OldSessionTime = tonumber(ak.OldSessionTime) or 0,
AutoTimer = ak.AutoTimer ~= false
}
local vD = {}

local function cX(SO)
if SO then
vD[#vD + 1] = SO
end
return SO
end

local function ay(Dv, bcD, bcE)
if bb.ActiveTweens[Dv] then
pcall(function() bb.ActiveTweens[Dv]:Cancel() end)
end
local SP = bcx:Create(Dv, bcE or v.Quick, bcD)
bb.ActiveTweens[Dv] = SP
SP:Play()
return SP
end

local function bcF(asZ)
local ata = bb.ActiveTweens[asZ]
if ata then
bb.ActiveTweens[asZ] = nil
pcall(function() ata:Cancel() end)
end
end

local function SQ(bcG, atb, bcH)
task.spawn(function()
local bcI = bcG.Completed:Wait()
if bcI == Enum.PlaybackState.Completed and (not atb or atb == bb.IslandTransitionId) then
pcall(bcH)
end
end)
end

local fX = r('ScreenGui', {
Name = asU,
Parent = vC,
DisplayOrder = tonumber(ak.DisplayOrder) or 999999,
IgnoreGuiInset = true,
ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local bcJ = ak.Blur ~= false
local mg = bcJ and r('BlurEffect', {
Name = asV,
Parent = asR,
Size = Du and 14 or 0
}) or nil

local function SR(bcK, bcL, bcM, bcN, bcO, bcP)
local atc = r('UIStroke', {
Name = 'Stroke',
Parent = bcK,
Color = Color3.new(1, 1, 1),
Thickness = bcL or 1.2,
Transparency = 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border
})
local bcQ = bcM or v.Border
r('UIGradient', {
Parent = atc,
Rotation = 45,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.28, bcQ),
ColorSequenceKeypoint.new(0.68, Color3.fromRGB(115, 140, 180)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 240, 255))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, bcN or 0.16),
NumberSequenceKeypoint.new(0.4, bcO or 0.56),
NumberSequenceKeypoint.new(1, bcP or 0.32)
})
})
return atc
end

local function atd(bcR, bcS, SS, bcT)
local ate = r('Frame', {
Parent = bcR,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 0),
Size = UDim2.new(1, -(bcT or 28), 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
BorderSizePixel = 0,
ZIndex = bcS
})
r('UIGradient', {
Parent = ate,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.25, SS or 0.45),
NumberSequenceKeypoint.new(0.5, (SS or 0.45) * 0.72),
NumberSequenceKeypoint.new(0.75, SS or 0.45),
NumberSequenceKeypoint.new(1, 1)
})
})
return ate
end

local atf = tostring(ak.Title or 'REZ HUB')
local ST = ak.Verified ~= false
local Dw = vB.EnsureDefaultLogoAsset() or ''


local atg = mf and 308 or 354
local ath = mf and 34 or 36
local vE = UDim2.fromOffset(atg, ath)
local ati = UDim2.new(0.5, 0, 0, mf and 24 or 27)
local ev = r('TextButton', {
Name = 'DynamicIsland',
Parent = fX,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, mf and 8 or 10),
Size = vE,
BackgroundColor3 = v.Bg,
BackgroundTransparency = 0.26,
Text = '',
AutoButtonColor = false,
ZIndex = 80
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIGradient', {
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 62, 92)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 29, 46)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 19, 32))
})
})
})
local bcU = SR(ev, 1.35, v.Cyan, 0.14, 0.52, 0.30)
local SU = bcU:FindFirstChildOfClass('UIGradient')
local Dx = r('Frame', {
Parent = ev,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(9, 9),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 1,
ZIndex = 81
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local Dy = r('Frame', {
Parent = ev,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = v.Emerald,
ZIndex = 82
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})

local SV = nil
if ST and hA and hA.Utilities and hA.Utilities.Creator and vB.GetCustomIconAsset then
SV = select(1, vB.GetCustomIconAsset('verified'))
end
local mh = r('Frame', {
Parent = ev,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 24, 0.5, 0),
Size = UDim2.fromOffset(0, 24),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ZIndex = 82
}, {
r('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 5)
})
})
if Dw ~= '' then
r('ImageLabel', {
Parent = mh,
LayoutOrder = 1,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = Dw,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 82
})
end
r('TextLabel', {
Parent = mh,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = atf,
TextColor3 = v.Gold,
TextSize = mf and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 82
})
if ST then
r('ImageLabel', {
Parent = mh,
LayoutOrder = 3,
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = SV or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 83
})
end
local blF = r('Frame', {
Parent = mh,
LayoutOrder = 4,
Size = UDim2.fromOffset(1, 14),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.78,
ZIndex = 82
})
local Dz = r('Frame', {
Parent = ev,
Position = UDim2.new(0, 126, 0, 0),
Size = UDim2.new(1, -152, 1, 0),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 82
})
local function atj()
if mh.Parent and Dz.Parent then
local atk = 24 + mh.AbsoluteSize.X + 7
Dz.Position = UDim2.new(0, atk, 0, 0)
Dz.Size = UDim2.new(1, -(atk + 26), 1, 0)
end
end
cX(mh:GetPropertyChangedSignal('AbsoluteSize'):Connect(atj))
task.defer(atj)
local jI = r('TextLabel', {
Name = 'CompactTaskLabel',
Parent = Dz,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = tostring(ak.Task or 'Active'),
TextColor3 = v.TextPure,
TextSize = mf and 11 or 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 83
})
local atl = r('ImageLabel', {
Parent = ev,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -11, 0.5, 0),
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = hD.ChevronDown,
ImageColor3 = v.TextSub,
Rotation = Du and 180 or 0,
ZIndex = 83
})

local function SW(bcV)
Dx.BackgroundColor3 = bcV or Dy.BackgroundColor3
Dx.Size = UDim2.fromOffset(9, 9)
Dx.BackgroundTransparency = 0.35
ay(Dx, {Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1}, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
if SU then
SU.Rotation = 45
ay(SU, {Rotation = 225}, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
end
end

local function atm(bcW, DA)
local DB = tostring(bcW or 'Active')
if bb.CurrentIslandTask == DB then
return
end
bb.CurrentIslandTask = DB
bb.IslandTransitionId = bb.IslandTransitionId + 1
local atn = bb.IslandTransitionId
local ato = os.clock()
local bcX = bb.LastIslandTransitionAt > 0 and (ato - bb.LastIslandTransitionAt) < 0.65
bb.LastIslandTransitionAt = ato
if bcX then
bcF(jI)
jI.Text = DB
jI.Position = UDim2.new(0, 0, 0.5, 0)
jI.TextTransparency = 0
Dy.BackgroundColor3 = DA or v.Emerald
return
end
SQ(ay(jI, {Position = UDim2.new(0, 0, 0.5, -16), TextTransparency = 1}), atn, function()
jI.Text = DB
jI.Position = UDim2.new(0, 0, 0.5, 16)
ay(jI, {Position = UDim2.new(0, 0, 0.5, 0), TextTransparency = 0}, v.SpringBouncy)
end)
SW(DA)
if DA then
SQ(ay(Dy, {BackgroundColor3 = DA, Size = UDim2.fromOffset(11, 11)}), atn, function()
ay(Dy, {Size = UDim2.fromOffset(8, 8)}, v.SpringBouncy)
end)
end
end


local atp = UDim2.fromScale(0.5, 0.5)
local atq = UDim2.fromOffset(620, 448)
local fj = r('Frame', {
Name = 'Dashboard',
Parent = fX,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = atp,
Size = atq,
BackgroundTransparency = 1,
Visible = Du,
ZIndex = 48
})
local atr = r('UIScale', {Parent = fj, Scale = 1})

local function ats()
if not fX.Parent then
return
end
local att = SN.CurrentCamera
local DC = att and att.ViewportSize or Vector2.new(1280, 720)
if mf or DC.X < 750 or DC.Y < 500 then
atr.Scale = math.clamp(math.min(DC.X / 700, DC.Y / 500), 0.58, 0.86)
else
atr.Scale = 1
end
end
if SN.CurrentCamera then
cX(SN.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(ats))
ats()
end

local DD = r('Frame', {
Name = 'AmbientShadowOuter',
Parent = fj,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, 6),
Size = UDim2.new(1, 22, 1, 24),
BackgroundColor3 = Color3.fromRGB(2, 6, 16),
BackgroundTransparency = 0.80,
ZIndex = 48
})
local SX = r('UICorner', {Parent = DD, CornerRadius = UDim.new(0, 32)})

local dH = r('Frame', {
Name = 'GlassBody',
Parent = fj,
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = v.Bg,
BackgroundTransparency = 0.28,
ClipsDescendants = true,
ZIndex = 50
})
local SY = r('UICorner', {Parent = dH, CornerRadius = UDim.new(0, 24)})
r('UIGradient', {
Parent = dH,
Rotation = 100,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 62, 94)),
ColorSequenceKeypoint.new(0.4, Color3.fromRGB(19, 28, 45)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 17, 30))
})
})
SR(dH, 1.45, v.Cyan, 0.10, 0.55, 0.28)
atd(dH, 55, 0.38, 48)


local qb = r('Frame', {
Parent = dH,
Size = UDim2.new(1, 0, 0, 46),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.93,
ZIndex = 52
}, {
r('UICorner', {CornerRadius = UDim.new(0, 24)}),
r('UIGradient', {
Rotation = 90,
Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.85)})
})
})
r('Frame', {
Parent = qb,
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.fromScale(0.5, 1),
Size = UDim2.new(1, -28, 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.87,
ZIndex = 53
})

local DE = r('Frame', {
Parent = qb,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 16, 0.5, 0),
Size = UDim2.fromOffset(0, 30),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ZIndex = 53
}, {
r('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 7)
})
})
if Dw ~= '' then
r('ImageLabel', {
Parent = DE,
LayoutOrder = 1,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
Image = Dw,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 53
})
end
r('TextLabel', {
Parent = DE,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = atf,
TextColor3 = v.Gold,
TextSize = 17,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
if ST then
r('ImageLabel', {
Parent = DE,
LayoutOrder = 3,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = SV or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 54
})
end
local SZ = r('Frame', {
Parent = DE,
LayoutOrder = 4,
Size = UDim2.fromOffset(82, 22),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 0.84,
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Emerald, Thickness = 1, Transparency = 0.48})
})
local bcY = r('Frame', {
Parent = SZ,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 9, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = v.Emerald,
ZIndex = 54
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local atu = r('TextLabel', {
Parent = SZ,
Position = UDim2.fromOffset(20, 0),
Size = UDim2.new(1, -24, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(ak.StatusBadge or 'ACTIVE'),
TextColor3 = v.Emerald,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 54
})

if typeof(ak.SubTitle) == 'string' and ak.SubTitle ~= '' then
r('TextLabel', {
Parent = qb,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -50, 0.5, 0),
Size = UDim2.fromOffset(220, 20),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = ak.SubTitle,
TextColor3 = v.TextDim,
TextSize = 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
ZIndex = 53
})
end

local vF = r('TextButton', {
Parent = qb,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(28, 28),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.88,
Text = '',
AutoButtonColor = false,
ZIndex = 54
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.65}),
r('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
Image = hD.Minus,
ImageColor3 = v.TextPure,
ZIndex = 55
})
})


local Ta, atv, atw, vG = false, nil, nil, nil
cX(qb.InputBegan:Connect(function(vH)
if vH.UserInputType == Enum.UserInputType.MouseButton1 or vH.UserInputType == Enum.UserInputType.Touch then
Ta = true
atw = vH.Position
vG = fj.Position
vH.Changed:Connect(function()
if vH.UserInputState == Enum.UserInputState.End then
Ta = false
end
end)
end
end))
cX(qb.InputChanged:Connect(function(Tb)
if Tb.UserInputType == Enum.UserInputType.MouseMovement or Tb.UserInputType == Enum.UserInputType.Touch then
atv = Tb
end
end))
cX(asQ.InputChanged:Connect(function(atx)
if atx == atv and Ta and bb.IsOpen then
local aty = atx.Position - atw
fj.Position = UDim2.new(vG.X.Scale, vG.X.Offset + aty.X, vG.Y.Scale, vG.Y.Offset + aty.Y)
end
end))

local function qc(bcZ, bda, bdb, bdc)
local mi = r('Frame', {
Parent = bcZ,
Position = bda,
Size = bdb,
BackgroundColor3 = v.Deck,
BackgroundTransparency = 0.91,
ClipsDescendants = true,
ZIndex = 52
}, {
r('UICorner', {CornerRadius = UDim.new(0, 14)}),
r('UIGradient', {
Rotation = 90,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.45, Color3.fromRGB(220, 236, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 185, 225))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.08),
NumberSequenceKeypoint.new(0.45, 0.46),
NumberSequenceKeypoint.new(1, 0.72)
})
})
})
SR(mi, 1.1, bdc, 0.24, 0.66, 0.44)
atd(mi, 54, 0.56, 20)
cX(mi.MouseEnter:Connect(function() ay(mi, {BackgroundTransparency = 0.83}) end))
cX(mi.MouseLeave:Connect(function() ay(mi, {BackgroundTransparency = 0.91}) end))
return mi
end


local Tc = qc(dH, UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 40), v.Border)
local bdd = hB and hB.UserId or 1
r('ImageLabel', {
Parent = Tc,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 8, 0.5, 0),
Size = UDim2.fromOffset(28, 28),
BackgroundTransparency = 1,
Image = string.format('rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150', bdd),
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Gold, Thickness = 1.2, Transparency = 0.35})
})
r('TextLabel', {
Parent = Tc,
Position = UDim2.fromOffset(44, 0),
Size = UDim2.new(0.44, -46, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = hB and (tostring(hB.DisplayName) .. ' (@' .. tostring(hB.Name) .. ')') or 'Player',
TextColor3 = v.TextPure,
TextSize = 12.5,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local DF = r('TextLabel', {
Parent = Tc,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.new(0.54, -12, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = 'Session: 0s | Total: 0s',
TextColor3 = v.Gold,
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Right,
ZIndex = 53
})


local atz = qc(dH, UDim2.fromOffset(14, 102), UDim2.fromOffset(368, 140), v.Gold)
r('Frame', {
Parent = atz,
Position = UDim2.fromOffset(12, 10),
Size = UDim2.fromOffset(142, 22),
BackgroundColor3 = v.Gold,
BackgroundTransparency = 0.86,
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Gold, Thickness = 1, Transparency = 0.52}),
r('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 8, 0.5, 0),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
Image = hD.Target,
ImageColor3 = v.Gold,
ZIndex = 54
}),
r('TextLabel', {
Position = UDim2.fromOffset(25, 0),
Size = UDim2.new(1, -28, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(ak.MissionTitle or 'MISSION CONTROL'),
TextColor3 = v.Gold,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 54
})
})
local DG = r('TextLabel', {
Parent = atz,
Position = UDim2.fromOffset(12, 38),
Size = UDim2.new(1, -24, 0, 94),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = tostring(ak.Task or '...'),
TextColor3 = v.TextPure,
TextSize = 13.5,
LineHeight = 1.24,
TextWrapped = true,
TextTruncate = Enum.TextTruncate.AtEnd,
RichText = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ZIndex = 53
})


local atA = r('Frame', {
Parent = dH,
Position = UDim2.fromOffset(390, 102),
Size = UDim2.fromOffset(216, 140),
BackgroundTransparency = 1,
ZIndex = 52
})
local Td = qc(atA, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 66), v.Cyan)
r('ImageLabel', {Parent = Td, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hD.Shield, ImageColor3 = v.Cyan, ZIndex = 53})
r('TextLabel', {Parent = Td, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.AuxiliaryTitle or 'AUXILIARY TASK'), TextColor3 = v.Cyan, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atB = r('TextLabel', {Parent = Td, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.SideTask or 'None'), TextColor3 = v.TextSub, TextSize = 11.5, LineHeight = 1.16, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

local Te = qc(atA, UDim2.fromOffset(0, 74), UDim2.new(1, 0, 0, 66), v.Emerald)
r('ImageLabel', {Parent = Te, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hD.Cpu, ImageColor3 = v.Emerald, ZIndex = 53})
r('TextLabel', {Parent = Te, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.EngineTitle or 'ENGINE CONTROLLER'), TextColor3 = v.Emerald, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atC = r('TextLabel', {Parent = Te, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.Engine or 'Idle'), TextColor3 = v.TextSub, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})


local bde = r('Frame', {
Parent = dH,
Position = UDim2.fromOffset(14, 250),
Size = UDim2.new(1, -28, 0, 72),
BackgroundTransparency = 1,
ZIndex = 52
})
local Tf = {
{Key = 'Stat1', Label = 'PLAYER LEVEL', Value = '0', Icon = hD.Crown, Color = v.Emerald},
{Key = 'Stat2', Label = 'BELI WEALTH', Value = '$ 0', Icon = hD.Coins, Color = v.Amber},
{Key = 'Stat3', Label = 'FRAGMENTS', Value = '0', Icon = hD.Gem, Color = v.Purple}
}
local atD = typeof(ak.Stats) == 'table' and #ak.Stats > 0 and ak.Stats or Tf
local Tg = math.min(3, #atD)
local mj = {}
local atE = math.floor((592 - (11 * (Tg - 1))) / Tg)
for DH = 1, Tg do
local hE = atD[DH]
local vI = Tf[DH] or Tf[1]
local DI = typeof(hE.Color) == 'Color3' and hE.Color or vI.Color
local DJ = hE.Icon or vI.Icon
local DK = qc(bde, UDim2.fromOffset((DH - 1) * (atE + 11), 0), UDim2.new(0, atE, 1, 0), DI)
local bdf = r('Frame', {
Parent = DK,
Position = UDim2.fromOffset(10, 8),
Size = UDim2.fromOffset(20, 20),
BackgroundColor3 = DI,
BackgroundTransparency = 0.83,
ZIndex = 53
}, {r('UICorner', {CornerRadius = UDim.new(0, 6)})})
local atF = r('ImageLabel', {
Parent = bdf,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = DI,
ZIndex = 54
})
if typeof(DJ) == 'string' and not DJ:match('^rbx') and hA and hA.Utilities and hA.Utilities.Icons then
hA.Utilities.Icons:SetIcon(atF, DJ)
else
atF.Image = tostring(DJ)
end
local bdg = r('TextLabel', {
Parent = DK,
Position = UDim2.fromOffset(35, 10),
Size = UDim2.new(1, -44, 0, 15),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hE.Label or hE.Title or vI.Label),
TextColor3 = DI,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local bdh = r('TextLabel', {
Parent = DK,
Position = UDim2.fromOffset(12, 32),
Size = UDim2.new(1, -24, 0, 32),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hE.Value or vI.Value),
TextColor3 = v.TextPure,
TextSize = 20,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local atG = {Key = hE.Key or vI.Key, Title = bdg, Value = bdh, Card = DK}
mj[DH] = atG
if hE.Key then
mj[hE.Key] = atG
end
end


local Th = qc(dH, UDim2.fromOffset(14, 330), UDim2.new(1, -28, 0, 104), v.Purple)
r('ImageLabel', {Parent = Th, Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = hD.Swords, ImageColor3 = v.Purple, ZIndex = 53})
r('TextLabel', {Parent = Th, Position = UDim2.fromOffset(32, 9), Size = UDim2.new(1, -44, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.ArsenalTitle or 'COMBAT MASTERY / ARSENAL'), TextColor3 = v.Purple, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atH = r('TextLabel', {
Parent = Th,
Position = UDim2.fromOffset(14, 28),
Size = UDim2.new(1, -28, 0, 68),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = tostring(ak.Arsenal or 'Scanning data...'),
TextColor3 = v.TextPure,
TextSize = 13,
LineHeight = 1.28,
TextWrapped = true,
TextTruncate = Enum.TextTruncate.AtEnd,
RichText = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ZIndex = 53
})

local function bdi(bdj)
local atI = bdj == true
bb.IsOpen = atI
if atI then
fj.Visible = true
fj.Position = ati
fj.Size = vE
dH.BackgroundTransparency = 0.86
DD.BackgroundTransparency = 1
SY.CornerRadius = UDim.new(1, 0)
SX.CornerRadius = UDim.new(1, 0)
ay(atl, {Rotation = 180}, v.SpringBouncy)
SW(v.Gold)
ay(fj, {Position = atp, Size = atq}, v.SpringExpand)
ay(dH, {BackgroundTransparency = 0.28}, v.SpringExpand)
ay(DD, {BackgroundTransparency = 0.80}, v.SpringExpand)
ay(SY, {CornerRadius = UDim.new(0, 24)}, v.SpringExpand)
ay(SX, {CornerRadius = UDim.new(0, 32)}, v.SpringExpand)
if mg then
ay(mg, {Size = 14}, v.Quick)
end
else
ay(atl, {Rotation = 0}, v.SpringBouncy)
local bdk = ay(fj, {Position = ati, Size = vE}, v.SpringCollapse)
ay(dH, {BackgroundTransparency = 0.90}, v.SpringCollapse)
ay(DD, {BackgroundTransparency = 1}, v.SpringCollapse)
ay(SY, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
ay(SX, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
if mg then
ay(mg, {Size = 0}, v.Quick)
end
SQ(bdk, nil, function()
if not bb.IsOpen then
fj.Visible = false
SW(v.Emerald)
end
end)
end
end

local al = {
GUI = fX,
State = bb,
StatsSlots = mj,
Instances = {
Task1 = DG,
MainTextLabel = DG,
Task2 = atB,
DebugLine = atC,
Currencies = mj[1] and mj[1].Value,
Melees = atH,
LiveTime = DF
}
}

local function atJ(cy)
local DL = v.Emerald
if cy:find('error') or cy:find('loi') or cy:find('fail') or cy:find('danger') or cy:find('die') then
DL = v.ErrorRed
elseif cy:find('raid') or cy:find('boss') or cy:find('mirage') or cy:find('kitsune') or cy:find('v4') or cy:find('stronghold') then
DL = v.Purple
elseif cy:find('hop') or cy:find('wait') or cy:find('server') or cy:find('loading') then
DL = v.Amber
end
return DL
end

function al:SetTask(bdl, Ti)
local DM = tostring(bdl or 'Idle')
local atK = (typeof(Ti) == 'string' and Ti ~= '') and (DM .. '\n<font color="#7DD3FC">' .. Ti .. '</font>') or DM
DG.Text = atK
local bdm = DM:gsub('<[^>]+>', ''):match('^[^\n]+') or DM
local bdn = atJ(atK:lower())
atm(bdm, bdn)
end

function al:SetSideTask(bdo)
atB.Text = tostring(bdo or 'None')
end

function al:SetEngine(bdp)
atC.Text = tostring(bdp or 'Idle')
end
al.SetController = al.SetEngine

function al:SetStat(bdq, atL, Tj)
local Tk = mj[bdq]
if Tk then
if atL ~= nil then
Tk.Value.Text = tostring(atL)
end
if typeof(Tj) == 'string' and Tj ~= '' then
Tk.Title.Text = Tj
end
end
end

function al:SetStats(atM)
if typeof(atM) ~= 'table' then
return
end
for atN, qd in next, atM do
if typeof(qd) == 'table' then
al:SetStat(atN, qd.Value or qd[1], qd.Label or qd.Title)
else
al:SetStat(atN, qd)
end
end
end

function al:SetArsenal(bdr)
atH.Text = tostring(bdr or 'None')
end
al.SetMelees = al.SetArsenal

function al:SetTime(atO, atP)
if atP ~= nil then
DF.Text = 'Session: ' .. tostring(atO) .. ' | Total: ' .. tostring(atP)
else
DF.Text = tostring(atO or '')
end
end

function al:SetStatus(bds, atQ)
local Tl = typeof(atQ) == 'Color3' and atQ or v.Emerald
atu.Text = tostring(bds or 'ACTIVE')
atu.TextColor3 = Tl
bcY.BackgroundColor3 = Tl
SZ.BackgroundColor3 = Tl
end

function al:SetText(hF, mk)
if hF == 'Task1' or hF == 'MainTextLabel' then
local DN = tostring(mk or '')
DG.Text = DN
local bdt = DN:gsub('<[^>]+>', ''):match('^[^\n]+') or DN
atm(bdt, atJ(DN:lower()))
elseif hF == 'Task2' then
al:SetSideTask(mk)
elseif hF == 'DebugLine' then
al:SetEngine(mk)
elseif hF == 'Melees' then
al:SetArsenal(mk)
elseif hF == 'LiveTime' then
al:SetTime(mk)
elseif hF == 'Currencies' then
al:SetStat(1, mk)
elseif mj[hF] then
al:SetStat(hF, mk)
end
end

function al:Toggle(atR)
bdi(atR == nil and (not bb.IsOpen) or atR)
end
al.ToggleUI = al.Toggle
al.ToggleInterface = al.Toggle

cX(ev.MouseButton1Click:Connect(function()
ay(ev, {Size = vE}, v.SpringBouncy)
al:Toggle()
end))
cX(ev.MouseEnter:Connect(function()
ay(ev, {Size = UDim2.fromOffset(atg + 12, ath + 2), BackgroundTransparency = 0.18}, v.SpringBouncy)
end))
cX(ev.MouseLeave:Connect(function()
ay(ev, {Size = vE, BackgroundTransparency = 0.26}, v.SpringBouncy)
end))
cX(vF.MouseButton1Click:Connect(function() al:Toggle(false) end))
cX(vF.MouseEnter:Connect(function() ay(vF, {BackgroundTransparency = 0.74}) end))
cX(vF.MouseLeave:Connect(function() ay(vF, {BackgroundTransparency = 0.88}) end))

local atS = ak.MinimizeKey
cX(asQ.InputBegan:Connect(function(Tm, bdu)
if bdu or not fX.Parent then
return
end
if (atS and Tm.KeyCode == atS) or Tm.KeyCode == Enum.KeyCode.RightControl or Tm.KeyCode == Enum.KeyCode.Insert then
al:Toggle()
end
end))

if bb.AutoTimer then
local atT = ''
local function atU(qe)
qe = math.max(0, math.floor(qe))
local atV = math.floor(qe / 86400)
local Tn = math.floor((qe % 86400) / 3600)
local To = math.floor((qe % 3600) / 60)
local atW = qe % 60
if atV > 0 then
return string.format('%dd %02dh %02dm', atV, Tn, To)
elseif Tn > 0 then
return string.format('%02dh %02dm %02ds', Tn, To, atW)
else
return string.format('%02dm %02ds', To, atW)
end
end
task.spawn(function()
while fX and fX.Parent do
local atX = os.time() - bb.StartTime
local bdv = atX + bb.OldSessionTime
local Tp = 'Session: ' .. atU(atX) .. ' | Total: ' .. atU(bdv)
if Tp ~= atT then
atT = Tp
DF.Text = Tp
end
task.wait(1)
end
end)
end

function al:Destroy()
for atY = #vD, 1, -1 do
local Tq = vD[atY]
vD[atY] = nil
if Tq and Tq.Connected then
Tq:Disconnect()
end
end
if mg and mg.Parent then
mg:Destroy()
end
if fX and fX.Parent then
fX:Destroy()
end
end

return al
end

return asS
end)()
end,




[146] = function()
local blG, blH, blI = g(146)
return (function(...)
local Tr = game:GetService('HttpService')
local Ts = {
MaxVideoSeconds = 30
}

local Tt = table.clone or function(atZ)
local aua = {}
for aub = 1, #atZ do
aua[aub] = atZ[aub]
end
return aua
end

local function ml(bdw, auc)
local bdx, bdy = string.byte(bdw, auc, auc + 1)
return (bdx or 0) + (bdy or 0) * 256
end

local function mm(bdz, aud)
local bdA, bdB, bdC, aue = string.byte(bdz, aud, aud + 3)
if not aue then
return 0
end
return ((bdA * 256 + bdB) * 256 + bdC) * 256 + aue
end

local function Tu(auf, aug)
local bdD = mm(auf, aug)
local bdE = mm(auf, aug + 4)
return bdD * 4294967296 + bdE
end

local function bdF(auh, DO, Tv)
if Tv ~= 4 and Tv ~= 8 then
return nil
end
if Tv == 4 then
local aui, auj, bdG, auk = string.byte(auh, DO, DO + 3)
if not auk then return nil end
local bdH = aui >= 128 and -1 or 1
local Tw = ((aui % 128) * 2) + math.floor(auj / 128)
local bdI = ((auj % 128) * 65536 + bdG * 256 + auk) / 8388608
if Tw == 0 then
return 0
elseif Tw == 255 then
return nil
end
return bdH * (1 + bdI) * (2 ^ (Tw - 127))
else
local aul, aum, bdJ, bdK, bdL, bdM, bdN, aun = string.byte(auh, DO, DO + 7)
if not aun then return nil end
local bdO = aul >= 128 and -1 or 1
local Tx = ((aul % 128) * 16) + math.floor(aum / 16)
local bdP = ((((((aum % 16) * 256 + bdJ) * 256 + bdK) * 256 + bdL) * 256 + bdM) * 256 + bdN) * 256 + aun
if Tx == 0 then
return 0
elseif Tx == 2047 then
return nil
end
return bdO * (1 + bdP / 4503599627370496) * (2 ^ (Tx - 1023))
end
end

function Ts.InspectMp4Duration(aH)
if typeof(aH) ~= 'string' or #aH < 16 then
return nil
end
if string.sub(aH, 5, 8) == 'ftyp' then
local DP = #aH
local fk = 1
while fk + 8 <= DP do
local mn = mm(aH, fk)
local bdQ = string.sub(aH, fk + 4, fk + 7)
local Ty = 8
if mn == 1 and fk + 16 <= DP then
mn = Tu(aH, fk + 8)
Ty = 16
elseif mn == 0 then
mn = DP - fk + 1
end
if mn < Ty then
break
end
local qf = math.min(DP, fk + mn - 1)
if bdQ == 'moov' then
local fY = fk + Ty
while fY + 8 <= qf do
local qg = mm(aH, fY)
local bdR = string.sub(aH, fY + 4, fY + 7)
local Tz = 8
if qg == 1 and fY + 16 <= qf then
qg = Tu(aH, fY + 8)
Tz = 16
elseif qg == 0 then
qg = qf - fY + 1
end
if qg < Tz then
break
end
if bdR == 'mvhd' then
local jJ = fY + Tz
if jJ + 19 <= qf then
local auo = string.byte(aH, jJ) or 0
local DQ, DR = 0, 0
if auo == 0 and jJ + 19 <= qf then
DQ = mm(aH, jJ + 12)
DR = mm(aH, jJ + 16)
elseif auo == 1 and jJ + 31 <= qf then
DQ = mm(aH, jJ + 20)
DR = Tu(aH, jJ + 24)
end
if DQ > 0 and DR >= 0 then
return DR / DQ
end
end
end
fY = fY + qg
end
end
fk = fk + mn
end
elseif string.sub(aH, 1, 4) == '\26\69\223\163' then
local TA = math.min(#aH, 65536)
local DS = string.find(aH, '\21\73\169\102', 1, true)
if DS and DS < TA then
local aup = 1000000
local DT = string.find(aH, '\42\215\177', DS, true)
if DT and DT + 5 <= TA then
local TB = (string.byte(aH, DT + 3) or 0) % 128
if TB >= 1 and TB <= 8 then
local DU = 0
for bdS = 1, TB do
DU = DU * 256 + (string.byte(aH, DT + 3 + bdS) or 0)
end
if DU > 0 then
aup = DU
end
end
end
local DV = string.find(aH, '\68\137', DS, true)
if DV and DV + 6 <= TA then
local TC = string.byte(aH, DV + 2) or 0
local bdT = TC >= 128 and (TC - 128) or TC
local TD = bdF(aH, DV + 3, bdT)
if TD and TD > 0 then
return (TD * aup) / 1000000000
end
end
end
end
return nil
end

local function bdU(auq, TE, aur)
local qh = 2 ^ TE
local DW = qh + 1
local fZ = DW + 1
local ga = TE + 1
local TF = 2 ^ ga
local aus, aut, TG = {}, {}, {}
local function bdV()
fZ = DW + 1
ga = TE + 1
TF = 2 ^ ga
end
local DX = {}
local fl = 0
local vJ, qi = 0, 0
local DY, bdW = 1, #auq
local function bdX()
while qi < ga do
if DY > bdW then
return DW
end
local bdY = string.byte(auq, DY)
DY = DY + 1
vJ = vJ + bdY * (2 ^ qi)
qi = qi + 8
end
local auu = 2 ^ ga
local bdZ = vJ % auu
vJ = math.floor(vJ / auu)
qi = qi - ga
return bdZ
end

local ew = -1
local TH = {}
while fl < aur do
local qj = bdX()
if qj == qh then
bdV()
ew = -1
elseif qj == DW then
break
elseif ew == -1 then
local auv = qj
if auv < qh then
fl = fl + 1
DX[fl] = auv
ew = qj
end
else
local jK = 0
local gb = qj
if gb == fZ then
jK = jK + 1
TH[jK] = ew < qh and ew or TG[ew]
gb = ew
elseif gb > fZ then
break
end
while gb >= qh and gb < 4096 do
jK = jK + 1
TH[jK] = aut[gb]
gb = aus[gb]
if not gb or jK > 4096 then
break
end
end
local auw = gb
if fZ < 4096 then
aus[fZ] = ew
aut[fZ] = auw
TG[fZ] = ew < qh and ew or TG[ew]
fZ = fZ + 1
if fZ == TF and ga < 12 then
ga = ga + 1
TF = 2 ^ ga
end
end
fl = fl + 1
DX[fl] = auw
for bea = jK, 1, -1 do
fl = fl + 1
DX[fl] = TH[bea]
if fl >= aur then
break
end
end
ew = qj
end
end
return DX
end

local function DZ(aux, mo)
local beb = #aux
while mo <= beb do
local auy = string.byte(aux, mo) or 0
mo = mo + 1
if auy == 0 then
break
end
mo = mo + auy
end
return mo
end

function Ts.DecodeGifToAtlas(an, auz)
local qk = auz .. '_atlas.png'
local TI = auz .. '_atlas.json'
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(qk) and isfile(TI) then
local bec, TJ = pcall(readfile, TI)
if bec and typeof(TJ) == 'string' and TJ ~= '' then
local bed, gc = pcall(Tr.JSONDecode, Tr, TJ)
if bed and typeof(gc) == 'table' and gc.cols and gc.rows and gc.cellW and gc.cellH and gc.count then
gc.kind = 'atlas'
gc.imagePath = qk
gc.bmpPath = qk
return gc
end
end
end
if typeof(an) ~= 'string' or #an < 14 then
return nil
end
local auA = string.sub(an, 1, 6)
if auA ~= 'GIF87a' and auA ~= 'GIF89a' then
return nil
end
local ex = ml(an, 7)
local hG = ml(an, 9)
if ex <= 0 or hG <= 0 or ex > 2048 or hG > 2048 then
return nil
end
local auB = string.byte(an, 11) or 0
local bee = string.byte(an, 12) or 0
local M = 14
local vK = nil
if auB >= 128 then
local auC = 2 ^ ((auB % 8) + 1)
vK = {}
for TK = 0, auC - 1 do
local bef, beg, beh = string.byte(an, M + TK * 3, M + TK * 3 + 2)
vK[TK] = {bef or 0, beg or 0, beh or 0}
end
M = M + auC * 3
end


local ql = 0
local bJ = M
local qm = #an
while bJ <= qm do
local TL = string.byte(an, bJ)
bJ = bJ + 1
if TL == 59 then
break
elseif TL == 33 then
bJ = bJ + 1
bJ = DZ(an, bJ)
elseif TL == 44 then
if bJ + 9 > qm then break end
local auD = string.byte(an, bJ + 8) or 0
bJ = bJ + 9
if auD >= 128 then
bJ = bJ + (2 ^ ((auD % 8) + 1)) * 3
end
bJ = bJ + 1
bJ = DZ(an, bJ)
ql = ql + 1
else
break
end
end
if ql == 0 then
return nil
end

local auE = 28
local bei = math.max(1, ql / auE)
local TM = {}
local auF = 0
for bej = 0, math.min(ql, auE) - 1 do
auF = math.min(ql, math.floor(bej * bei) + 1)
TM[auF] = true
end
local Ea = 0
for _, _ in next, TM do
Ea = Ea + 1
end
local qn = math.max(1, math.ceil(math.sqrt(Ea)))
local TN = math.max(1, math.ceil(Ea / qn))
local auG = math.min((1024 / qn) / ex, (1024 / TN) / hG, 1)
local jL = math.max(16, math.floor((ex * auG) / 2) * 2)
local qo = math.max(16, math.floor((hG * auG) / 2) * 2)
local bek = qn * jL
local auH = TN * qo


local bel = ex * hG
local qp = (vK and vK[bee]) or {12, 16, 26}
local qq, qr, qs = {}, {}, {}
for TO = 1, bel do
qq[TO] = qp[1]
qr[TO] = qp[2]
qs[TO] = qp[3]
end

local auI, auJ, auK, Eb = {}, {}, {}, {}
local Ec, TP, vL = 8, nil, 0
local Ed = 0
local fm = 0

while M <= qm do
local TQ = string.byte(an, M)
M = M + 1
if TQ == 59 then
break
elseif TQ == 33 then
local bem = string.byte(an, M) or 0
M = M + 1
if bem == 249 then
local auL = string.byte(an, M) or 0
M = M + 1
if auL >= 4 and M + 3 <= qm then
local auM = string.byte(an, M) or 0
vL = math.floor(auM / 4) % 8
TP = (auM % 2 == 1) and (string.byte(an, M + 3) or 0) or nil
local auN = ml(an, M + 1)
Ec = auN >= 2 and auN or 8
end
M = M + auL
M = DZ(an, M)
else
M = DZ(an, M)
end
elseif TQ == 44 then
if M + 9 > qm then break end
local TR = ml(an, M)
local TS = ml(an, M + 2)
local Ee = ml(an, M + 4)
local Ef = ml(an, M + 6)
local TT = string.byte(an, M + 8) or 0
M = M + 9
local Eg = vK
if TT >= 128 then
local auO = 2 ^ ((TT % 8) + 1)
Eg = {}
for TU = 0, auO - 1 do
local ben, beo, bep = string.byte(an, M + TU * 3, M + TU * 3 + 2)
Eg[TU] = {ben or 0, beo or 0, bep or 0}
end
M = M + auO * 3
end
local beq = string.byte(an, M) or 8
M = M + 1
local TV = {}
while M <= qm do
local TW = string.byte(an, M) or 0
M = M + 1
if TW == 0 then break end
TV[#TV + 1] = string.sub(an, M, M + TW - 1)
M = M + TW
end

Ed = Ed + 1
local TX, auP, auQ
if vL == 3 then
TX, auP, auQ = Tt(qq), Tt(qr), Tt(qs)
end

local ber = bdU(table.concat(TV), beq, Ee * Ef)
local bes = (math.floor(TT / 64) % 2) == 1
local Eh
if bes then
Eh = {}
local TY = 0
local bet = {0, 4, 2, 1}
local beu = {8, 8, 4, 2}
for auR = 1, 4 do
local Ei = bet[auR]
while Ei < Ef do
TY = TY + 1
Eh[TY] = Ei
Ei = Ei + beu[auR]
end
end
end

for TZ = 0, Ef - 1 do
local Ua = TS + (Eh and Eh[TZ + 1] or TZ)
if Ua >= 0 and Ua < hG then
local bev = TZ * Ee
local bew = Ua * ex
for auS = 0, Ee - 1 do
local Ub = ber[bev + auS + 1]
if Ub ~= nil and Ub ~= TP then
local Uc = TR + auS
if Uc >= 0 and Uc < ex then
local Ej = Eg and Eg[Ub]
if Ej then
local Ud = bew + Uc + 1
qq[Ud] = Ej[1]
qr[Ud] = Ej[2]
qs[Ud] = Ej[3]
end
end
end
end
end
end

if TM[Ed] then
fm = fm + 1
local auT, auU, auV = {}, {}, {}
for auW = 0, qo - 1 do
local bex = math.min(hG - 1, math.floor((auW + 0.5) * hG / qo))
local bey = bex * ex
local bez = auW * jL
for auX = 0, jL - 1 do
local beA = math.min(ex - 1, math.floor((auX + 0.5) * ex / jL))
local Ue = bey + beA + 1
local Uf = bez + auX + 1
auT[Uf] = qq[Ue]
auU[Uf] = qr[Ue]
auV[Uf] = qs[Ue]
end
end
auI[fm] = auT
auJ[fm] = auU
auK[fm] = auV
Eb[fm] = Ec / 100
elseif fm > 0 then
Eb[fm] = (Eb[fm] or 0.08) + (Ec / 100)
end

if vL == 2 then
for beB = TS, math.min(hG - 1, TS + Ef - 1) do
local beC = beB * ex
for beD = TR, math.min(ex - 1, TR + Ee - 1) do
local Ug = beC + beD + 1
qq[Ug] = qp[1]
qr[Ug] = qp[2]
qs[Ug] = qp[3]
end
end
elseif vL == 3 and TX then
qq, qr, qs = TX, auP, auQ
end

Ec, TP, vL = 8, nil, 0
if task and task.wait and (Ed % 8 == 0) then
task.wait()
end
else
break
end
end

if fm == 0 then
return nil
end


local function vM(Ek)
local beE = Ek % 256
local beF = math.floor(Ek / 256) % 256
local beG = math.floor(Ek / 65536) % 256
local beH = math.floor(Ek / 16777216) % 256
return string.char(beH, beG, beF, beE)
end
local auY = {}
for auZ = 0, 255 do
local qt = auZ
for _ = 1, 8 do
if bit32.band(qt, 1) == 1 then
qt = bit32.bxor(bit32.rshift(qt, 1), 0xEDB88320)
else
qt = bit32.rshift(qt, 1)
end
end
auY[auZ] = qt
end
local function beI(ava)
local El = 0xFFFFFFFF
for beJ = 1, #ava do
local beK = string.byte(ava, beJ)
El = bit32.bxor(bit32.rshift(El, 8), auY[bit32.band(bit32.bxor(El, beK), 0xFF)])
end
return bit32.bxor(El, 0xFFFFFFFF)
end
local function Uh(beL, avb)
local avc = beL .. avb
return vM(#avb) .. avc .. vM(beI(avc))
end

local avd = {}
local Em = {}
local beM = string.rep('\0', jL * 3)
for Ui = 0, auH - 1 do
local ave = math.floor(Ui / qo)
local beN = Ui - (ave * qo)
local beO = beN * jL
local mp = 1
Em[1] = '\0'
for beP = 0, qn - 1 do
local Uj = ave * qn + beP + 1
local avf = auI[Uj]
local beQ = auJ[Uj]
local beR = auK[Uj]
if avf then
for beS = 1, jL do
local Uk = beO + beS
mp = mp + 1
Em[mp] = string.char(avf[Uk] or 0, beQ[Uk] or 0, beR[Uk] or 0)
end
else
mp = mp + 1
Em[mp] = beM
end
end
avd[Ui + 1] = table.concat(Em, '', 1, mp)
end
local Ul = table.concat(avd)


local vN = #Ul
local mq = {'\120\1'}
local mr = 1
while mr <= vN do
local qu = math.min(65535, vN - mr + 1)
local beT = (mr + qu - 1) >= vN
local avg = 65535 - qu
mq[#mq + 1] = string.char(
beT and 1 or 0,
qu % 256, math.floor(qu / 256),
avg % 256, math.floor(avg / 256)
)
mq[#mq + 1] = string.sub(Ul, mr, mr + qu - 1)
mr = mr + qu
end
local qv, vO = 1, 0
local En = 1
while En <= vN do
local avh = math.min(vN, En + 2047)
for beU = En, avh do
qv = qv + string.byte(Ul, beU)
vO = vO + qv
end
qv = qv % 65521
vO = vO % 65521
En = avh + 1
end
mq[#mq + 1] = vM(vO * 65536 + qv)

local beV = vM(bek) .. vM(auH) .. '\8\2\0\0\0'
local beW = '\137PNG\13\10\26\10'
.. Uh('IHDR', beV)
.. Uh('IDAT', table.concat(mq))
.. Uh('IEND', '')

local vP = {
cols = qn,
rows = TN,
cellW = jL,
cellH = qo,
count = fm,
delays = Eb
}
if typeof(writefile) == 'function' then
pcall(writefile, qk, beW)
pcall(writefile, TI, Tr:JSONEncode(vP))
end
vP.kind = 'atlas'
vP.imagePath = qk
vP.bmpPath = qk
return vP
end

return Ts
end)()
end,




[147] = function()
local blJ, beX, hH = g(147)
return (function(...)
local hI = beX.Parent.Parent
local cY = hH(hI.Modules.Creator)
local Eo = hH(hI.Modules.Layout)
local ms = hH(hI.Modules.Icons)
local beY = hH(hI.Modules.Acrylic)
local Um = hH(hI.Themes)
local avi = hH(hI.Packages.Signal)
local avj = hH(hI.Components.Element)
local beZ = hH(hI.Components.Textbox)
local Un = hH(hI.Components.Button)
local K = cY.New

local bfa = game:GetService('Players')
local jM = game:GetService('RunService')
local Uo = game:GetService('GuiService')
local Ep = game:GetService('TweenService')
local Eq = game:GetService('UserInputService')
local Er = game:GetService('Workspace')

local vQ = {}
local qw = nil





local gd = 1187
local Up = 1326
local Es = 1055
local avk = 8
local avl = Es / gd
local bfb = (370 + 720) / gd

local ge = {
Base = {PX = 3, PY = 3, PW = 582, PH = 529, X = 0, Y = 0, U = 0, V = 0, W = 1187, H = 1078, Angle = 0, Bow = 0, Swing = 0, Phase = 0},
Front = {PX = 632, PY = 3, PW = 353, PH = 146, X = 370, Y = 1029, U = 0, V = 0, W = 720, H = 297, Angle = 0, Bow = 0, Swing = 0, Phase = 0},
Eyes = {PX = 404, PY = 538, PW = 207, PH = 83, X = 406, Y = 285, U = 0, V = 0, W = 422, H = 168, Angle = 0, Bow = 0, Swing = 0, Phase = 0},
Hair = {
{PX = 238, PY = 538, PW = 114, PH = 89, X = 505, Y = 80, U = -225, V = -83, W = 232, H = 181, Angle = 0, Bow = 0.04, Swing = 3.2, Phase = 0.05},
{PX = 68, PY = 538, PW = 36, PH = 138, X = 324, Y = 245, U = -60, V = 5, W = 72, H = 280, Angle = 0.285059575, Bow = 0.19, Swing = 0, Phase = 0.69},
{PX = 706, PY = 538, PW = 25, PH = 65, X = 233, Y = 553, U = -45, V = 3, W = 50, H = 131, Angle = 0.010100667, Bow = 0.21, Swing = 0, Phase = 1.26},
{PX = 358, PY = 538, PW = 40, PH = 88, X = 218, Y = 679, U = -76, V = -2, W = 81, H = 179, Angle = -0.006992893, Bow = 0.18, Swing = 0, Phase = 1.92},
{PX = 3, PY = 538, PW = 59, PH = 139, X = 226, Y = 833, U = -108, V = -6, W = 119, H = 283, Angle = 0.378293991, Bow = 0.12, Swing = 0, Phase = 2.54},
{PX = 591, PY = 3, PW = 35, PH = 150, X = 702, Y = 71, U = -12, V = 5, W = 71, H = 305, Angle = -0.841154268, Bow = 0.2, Swing = 0, Phase = 3.41},
{PX = 110, PY = 538, PW = 45, PH = 104, X = 967, Y = 310, U = -3, V = -1, W = 90, H = 211, Angle = 0.034272289, Bow = 0.16, Swing = 0, Phase = 4.08},
{PX = 161, PY = 538, PW = 32, PH = 97, X = 994, Y = 519, U = -7, V = 5, W = 65, H = 196, Angle = -0.435946888, Bow = 0.19, Swing = 0, Phase = 4.73},
{PX = 617, PY = 538, PW = 43, PH = 77, X = 1081, Y = 673, U = -4, V = -2, W = 87, H = 157, Angle = 0.28523711, Bow = 0.18, Swing = 0, Phase = 5.14},
{PX = 666, PY = 538, PW = 34, PH = 76, X = 1071, Y = 813, U = -2, V = 2, W = 69, H = 154, Angle = -0.474399883, Bow = 0.2, Swing = 0, Phase = 5.49},
{PX = 199, PY = 538, PW = 33, PH = 90, X = 1126, Y = 897, U = -2, V = -3, W = 66, H = 182, Angle = -0.006060532, Bow = 0.13, Swing = 0, Phase = 5.94}
}
}

local function mt()
local bfc, bfd = pcall(function() return Uo.ReducedMotionEnabled end)
return bfc and bfd == true
end

local function avm(bfe, bff)
local Et = bfe - bff
if Et <= 0 or Et >= 0.28 then return 0 end
local Uq = math.min(Et / 0.082, (0.28 - Et) / 0.164, 1)
return Uq * Uq * (3 - 2 * Uq)
end

local function bfg(Ur, Us, jN)
jN = typeof(jN) == 'table' and jN or {}
if typeof(Us) ~= 'string' or Us == '' then return nil end
local dI = jN.Width or 164
local avn = jN.Position or UDim2.fromOffset(0, 0)
local vR = jN.BackZIndex or 1
local Ut = jN.FrontZIndex or 6
local qx = 2
local gf = math.floor(dI * Es / gd + 0.5)
local mu = math.floor(dI * Up / gd + 0.5)

local function Eu(bfh, bfi, bfj, bfk, bfl, bfm)
local hJ = Instance.new('Frame')
hJ.Name = bfh
hJ.BackgroundTransparency = 1
hJ.BorderSizePixel = 0
hJ.Position = bfj
hJ.Size = bfk
hJ.ZIndex = bfl
hJ.ClipsDescendants = bfm
hJ.Parent = bfi
return hJ
end
local function Ev(bfn, bfo, Ew)
local gg = Instance.new('ImageLabel')
gg.Name = 'CharacterSprite'
gg.BackgroundTransparency = 1
gg.BorderSizePixel = 0
gg.AnchorPoint = Vector2.new(0.5, 0.5)
gg.ZIndex = bfo
gg.Image = Us
gg.ImageRectOffset = Vector2.new(Ew.PX, Ew.PY)
gg.ImageRectSize = Vector2.new(Ew.PW, Ew.PH)
gg.Parent = bfn
return gg
end

local vS = Eu('CharacterBehindCard', Ur, avn, UDim2.fromOffset(dI, mu), vR, false)
local vT = Eu('CharacterInFrontOfCard', Ur, avn, UDim2.fromOffset(dI, mu), Ut, false)
local vU = Eu('AboveCardEdge', vS, UDim2.fromOffset(0, 0), UDim2.fromOffset(dI, gf + 1), vR, true)
local Uu = Eu('BelowCardEdge', vT, UDim2.fromOffset(0, gf - qx), UDim2.fromOffset(dI, mu - gf + qx), Ut, true)

local function bfp(bfq)
dI = math.max(1, bfq)
gf = math.floor(dI * Es / gd + 0.5)
mu = math.floor(dI * Up / gd + 0.5)
local avo = UDim2.fromOffset(dI, mu)
vS.Size = avo
vT.Size = avo
vU.Position = UDim2.fromOffset(0, 0)
vU.Size = UDim2.fromOffset(dI, gf + 1)
Uu.Position = UDim2.fromOffset(0, gf - qx)
Uu.Size = UDim2.fromOffset(dI, mu - gf + qx)
end

local avp = Ev(vU, vR, ge.Base)
local Uv = table.create(#ge.Hair)
for bfr, bfs in ipairs(ge.Hair) do
Uv[bfr] = Ev(vU, vR + 1, bfs)
end
local Ex = Ev(vU, vR + 2, ge.Eyes)
local avq = Ev(Uu, Ut, ge.Front)

local vV, avr, qy = 0, jN.Playing ~= false, false
local Ey, Uw, Ux

local function Ez(Uy, jO, bft, bfu, avs, avt, Uz, bfv, avu)
local avv = (jO.U + jO.W / 2) * avs
local avw = (jO.V + jO.H / 2) * avt
local avx, avy = math.cos(Uz), math.sin(Uz)
local bfw = jO.X + bft + avv * avx - avw * avy
local bfx = jO.Y + bfu + avv * avy + avw * avx
Uy.Position = UDim2.fromScale(bfw / gd, (bfx - bfv) / avu)
Uy.Size = UDim2.fromScale(jO.W * avs / gd, jO.H * avt / avu)
Uy.Rotation = math.deg(Uz)
end

local function UA(UB, vW)
local mv = UB * math.pi * 2 / avk
local EA = vW and 0 or 3.3 * math.sin(mv) + 1.4 * math.sin(2 * mv + 0.23)
local EB = vW and 0 or 2.6 * math.sin(2 * mv - 0.25)
local UC = gd / dI
local UD = (gf + 1) * UC
local bfy = (gf - qx) * UC
local bfz = (mu - gf + qx) * UC
Ez(avp, ge.Base, EA, EB, 1, 1, 0, 0, UD)
for bfA, qz in ipairs(ge.Hair) do
local avz = vW and 0 or 0.72 * math.sin(2 * mv + qz.Phase)
+ 0.28 * math.sin(3 * mv + 1.31 * qz.Phase + 0.3)
Ez(Uv[bfA], qz, EA, EB, 1 + qz.Bow * avz, 1, qz.Angle + math.rad(qz.Swing * avz), 0, UD)
end
Ez(Ex, ge.Eyes, EA, EB, 1, 1, 0, 0, UD)
local avA = vW and 0 or math.max(avm(UB, 1.98), avm(UB, 5.49))
Ex.Visible = avA > 0
Ex.ImageTransparency = 1 - avA

local avB = vW and 1 or 1 + 0.029 * math.sin(2 * mv - 0.79) + 0.005 * math.sin(4 * mv - 1.1)
local bfB = (ge.Front.Y - Es) * (avB - 1)
Ez(avq, ge.Front, EA, EB + bfB, 1, avB, 0, bfy, bfz)
end

local function avC()
if Ey then Ey:Disconnect(); Ey = nil end
end
local avD = jM.PreRender or jM.RenderStepped or jM.Heartbeat

local function UE()
avC()
if qy then return end
local avE = mt()
UA(vV, avE)
if avr and not avE and avD then
Ey = avD:Connect(function(bfC)
vV = (vV + math.clamp(bfC or 0, 0, 0.1)) % avk
UA(vV, false)
end)
end
end

local mw = {Back = vS, Front = vT}
function mw:SetPlaying(bfD) avr = bfD == true; UE() end
function mw:SetPosition(avF)
if not qy then vS.Position = avF; vT.Position = avF end
end
function mw:SetWidth(UF)
if not qy and typeof(UF) == 'number' and UF > 0 then
bfp(UF)
UA(vV, mt())
end
end
function mw:SetAtlas(qA)
if qy or typeof(qA) ~= 'string' or qA == '' then return end
avp.Image = qA; Ex.Image = qA; avq.Image = qA
for _, bfE in ipairs(Uv) do bfE.Image = qA end
end
function mw:Destroy()
if qy then return end
qy = true
avC()
if Uw then Uw:Disconnect() end
if Ux then Ux:Disconnect() end
pcall(function() vS:Destroy() end)
pcall(function() vT:Destroy() end)
end

pcall(function() Uw = Uo:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(UE) end)
Ux = Ur.Destroying:Connect(function() mw:Destroy() end)
UE()
return mw
end




local bfF = {
success = Color3.fromRGB(58, 206, 134),
warning = Color3.fromRGB(245, 185, 76),
loading = Color3.fromRGB(245, 185, 76),
error = Color3.fromRGB(240, 88, 108)
}
local avG = {
idle = 'shield',
loading = 'refresh-cw',
success = 'check-circle-2',
warning = 'alert-triangle',
error = 'circle-x'
}

local function avH(avI)
local bfG = (avI and avI.Theme) or 'Dark'
local avJ = Um[bfG] or Um.Dark
return (avJ and avJ.Accent) or Color3.fromRGB(82, 201, 255)
end

local function vX(avK)
if typeof(avK) ~= 'string' then return '' end
return (avK:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function bfH(avL)
if typeof(makefolder) ~= 'function' or typeof(avL) ~= 'string' then return end
local qB = {}
for bfI in avL:gmatch('[^/\\]+') do qB[#qB + 1] = bfI end
if #qB <= 1 then return end
local vY = ''
for avM = 1, #qB - 1 do
vY = vY == '' and qB[avM] or (vY .. '/' .. qB[avM])
if typeof(isfolder) ~= 'function' or not isfolder(vY) then pcall(makefolder, vY) end
end
end



local qC, vZ, bfJ = 24, 30, 60
local avN = {folder = 'frames60', w = 156, h = 176, edge = 137, pad = 0}
local blK = {folder = 'portrait60', w = 164, h = 185, edge = 144, pad = 2}
local function UG(bfK, avO)
return math.floor(bfK * avO.h / avO.w + 0.5)
end

local function avP(wa)
local avQ = wa.CharacterAsset or wa.CharacterImage or wa.CharacterId
return wa.Character60FPS ~= false and not wa.CharacterUrl and (not avQ or avQ == '')
end

local function avR(avS, avT)
if not avP(avS) then return nil end
local avU = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not avU or typeof(isfile) ~= 'function' then return nil end
local UH = avS.WindowPortrait and {folder='midnight60', w=156,h=176,edge=150,pad=0} or avN
local function avV() return avT.IsClosed or avT.Character end
if not aI.series(UH.folder, 4, avV) then return nil end
local avW = {}
for UI = 1, qC do
if avV() then return nil end
local bfL = aI.path('key_character/' .. UH.folder .. string.format('/%02d.png', UI))
local bfM, UJ = pcall(avU, bfL)
if not bfM or typeof(UJ) ~= 'string' or UJ == '' then return nil end
avW[UI] = UJ
if UI % 4 == 0 then task.wait() end
end
return avW, UH
end

local function avX(wb, avY, dJ, bfN, avZ, bfO)
local qD = K('Frame', {
Name = 'Portrait60', BackgroundTransparency = 1, Active = false,
ClipsDescendants = true, ZIndex = 6, Parent = wb
})
local hK = {Front = qD, IsPortrait60 = true, Renderer = 'Viewport'}
local EC, awa = {}, {}
local awb, awc = dJ.w + 2 * dJ.pad, dJ.h + 2 * dJ.pad
for ED = 0, vZ - 1 do
local awd, awe = ED % 6, math.floor(ED / 6)
EC[ED] = Vector2.new(-awd * awb - dJ.pad, -awe * awc - dJ.pad)
awa[ED] = UDim2.fromScale(-awd, -awe)
end

local hL, EE, EF, EG = false, 0, -1, 0
local EH, UK, awf, wc
local ey, wd, UL
local jP, UM, EI = {}, {}, {}
local EJ, qE
local function we()
if wd then wd:Destroy(); wd = nil end
if ey then ey:Destroy(); ey = nil end
for _, bfP in pairs(jP) do bfP:Destroy() end
table.clear(jP)
qE, EF = nil, -1
hK.Renderer = 'Viewport'
end


if bfN ~= 'Viewport' and Content then
local bfQ = pcall(function()
UL = game:GetService('AssetService')
ey = UL:CreateEditableImage({Size = Vector2.new(dJ.w, dJ.h)})
if not ey then return end
wd = K('ImageLabel', {
Name = 'PortraitCanvas', BackgroundTransparency = 1, Active = false, Selectable = false,
Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = qD
})
wd.ImageContent = Content.fromObject(ey)
hK.Renderer = 'Canvas'
end)
if not bfQ then we() end
end



local function bfR(wf)
if EI[wf] then return EI[wf] end
local wg = K('ImageLabel', {
Name = 'PortraitPage' .. wf, Size = UDim2.fromScale(6, 5),
BackgroundTransparency = 1, Active = false, Selectable = false,
ScaleType = Enum.ScaleType.Stretch, Image = avY[wf],
ImageTransparency = 1, ZIndex = 6, Parent = qD
})
if dJ.pad > 0 then
wg.Size = UDim2.fromScale(1, 1)
wg.ImageRectSize = Vector2.new(dJ.w, dJ.h)
end
EI[wf] = wg
task.defer(function()
if not hL then pcall(function() game:GetService('ContentProvider'):PreloadAsync({wg}) end) end
end)
return wg
end

local function bfS(jQ)
if hL then return end
if not ey then bfR(jQ); return end
if jP[jQ] or UM[jQ] then return end
UM[jQ] = true
local bfT, hM = pcall(function()
return UL:CreateEditableImageAsync(Content.fromUri(avY[jQ]))
end)
UM[jQ] = nil
if not bfT then hM = nil end
if hL or not ey or not qE or (jQ - qE) % qC > 2 then
if hM then hM:Destroy() end
return
end
if not hM or hM.Size.X ~= awb * 6 or hM.Size.Y ~= awc * 5 then
if hM then hM:Destroy() end
we()
task.defer(wc)
return
end
jP[jQ] = hM
end

local function awg(EK)
qE = EK
task.defer(function()
if hL or qE ~= EK then return end
for awh, bfU in pairs(jP) do
if (awh - EK) % qC > 2 then
bfU:Destroy()
jP[awh] = nil
end
end
for bfV = 0, 2 do
task.spawn(bfS, (EK - 1 + bfV) % qC + 1)
end
end)
end

local function awi(EL)
if EL == EF then return true end
local wh, EM = math.floor(EL / vZ) + 1, EL % vZ
if qE ~= wh then awg(wh) end
if ey then
if not jP[wh] then return false end
if not pcall(ey.DrawImage, ey, EC[EM], jP[wh], Enum.ImageCombineType.Overwrite) then
we()
return false
end
else
local mx = EI[wh]
if not mx or not mx.IsLoaded then return false end
if dJ.pad == 0 then
mx.Position = awa[EM]
else
mx.ImageRectOffset = Vector2.new(-EC[EM].X, -EC[EM].Y)
end
if EJ ~= mx then
mx.ImageTransparency = 0
if EJ then EJ.ImageTransparency = 1 end
EJ = mx
end
end
EF = EL
return true
end

local function awj(bfW)

return math.floor(bfW + 0.5 + 1e-6) % (qC * vZ)
end
local EN = false
local function EO()
if EH then EH:Disconnect(); EH = nil end
end
local function bfX(awk)
if hL or not wb.Visible or not wb.Parent or wb.Parent.Enabled == false then return end


local bfY = (EN and EF >= 0) and math.clamp(awk, 0, 0.1) * bfJ or 0
local awl = (EE + bfY) % (qC * vZ)
local bfZ = awj(awl)
if awi(bfZ) then
EE, EG = awl, 0
if not EN then EO() end
else
EG += awk
if EG >= 3 then
if ey then
we()
EG = 0
else
EO()
task.defer(function() if not hL then bfO(hK) end end)
end
end
end
end
wc = function()
EO()
if hL then return end
local awm = mt()
EN = avZ and not awm
if awm then EE = 0 end
if not EN and awi(awj(EE)) then return end
local bga = jM.PreRender or jM.RenderStepped or jM.Heartbeat
EH = bga:Connect(bfX)
end
function hK:SetWidth(awn) qD.Size = UDim2.fromOffset(awn, UG(awn, dJ)) end
function hK:SetPosition(bgb) qD.Position = bgb end
function hK:SetPlaying(bgc) avZ = bgc == true; wc() end
function hK:Destroy()
if hL then return end
hL = true
EO()
if UK then UK:Disconnect() end
awf:Disconnect()
we()
qD:Destroy()
end
awf = wb.Destroying:Connect(function() hK:Destroy() end)
pcall(function() UK = Uo:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(wc) end)
awg(1)
wc()
return hK
end

function vQ.AttachPortrait(my, awo)
local dK = my.Root
local wi = {IsClosed = false}
local EP, gh = {}, nil
local function hN(bgd, bge)
EP[#EP+1] = bgd:Connect(bge)
end
local function UN()
if wi.IsClosed then return end
wi.IsClosed = true
for _, bgf in ipairs(EP) do bgf:Disconnect() end
table.clear(EP)
if my.Portrait then my.Portrait:Destroy(); my.Portrait = nil end
end
hN(dK.Destroying, UN)
task.spawn(function()
local awp, EQ = avR({WindowPortrait=true}, wi)
if wi.IsClosed then return end
if not awp or not dK.Parent then UN(); return end
local mz = avX(dK, awp, EQ, awo.CharacterRenderer, true, function()
UN()
if dK.Parent then my:SetPortraitMargin(0) end
end)
my.Portrait = mz
mz.Front.ZIndex = 10
local UO = K('TextButton', {
Name = 'DragPortrait', Text = '', BackgroundTransparency = 1, AutoButtonColor = false,
Active = true, Selectable = true, ZIndex = 12, Parent = mz.Front
})
local qF, qG, ER, awq, awr = 0, 0, 0, 0, 0
local function ES()
local bgg = math.max(0,dK.AbsoluteSize.X - qG - 16)
mz:SetPosition(UDim2.fromOffset(8 + math.floor(qF * bgg + 0.5),-ER))
end
local function UP()
if wi.IsClosed then return end
local wj = dK.Parent.AbsoluteSize
if wj.X <= 0 or wj.Y <= 0 then wj = Eo.GetViewportSize() end
qG = math.clamp(math.floor(math.min(tonumber(awo.PortraitWidth) or 124,
wj.Y * 0.184, wj.X * 0.29)), 56, 156)
ER = math.floor(UG(qG,EQ) * EQ.edge / EQ.h)
mz:SetWidth(qG)
UO.Size = UDim2.fromOffset(qG,ER)
my:SetPortraitMargin(ER + 6)
ES()
end
hN(UO.InputBegan,function(ET)
if gh then return end
if ET.UserInputType == Enum.UserInputType.Touch or ET.UserInputType == Enum.UserInputType.MouseButton1 then
gh, awq, awr = ET, ET.Position.X, qF
end
end)
hN(Eq.InputChanged,function(UQ)
if not gh then return end
if UQ ~= gh and not (gh.UserInputType == Enum.UserInputType.MouseButton1 and UQ.UserInputType == Enum.UserInputType.MouseMovement) then return end
qF = math.clamp(awr + (UQ.Position.X - awq) / math.max(1,dK.AbsoluteSize.X - qG - 16), 0, 1)
ES()
end)
hN(Eq.InputEnded,function(UR)
if gh and (UR == gh or (UR.UserInputType == Enum.UserInputType.MouseButton1 and gh.UserInputType == UR.UserInputType)) then gh = nil end
end)
hN(UO.Activated,function(US)
if US and (US.KeyCode == Enum.KeyCode.ButtonA or US.KeyCode == Enum.KeyCode.Return) then
qF = qF < 0.35 and 0.5 or (qF < 0.65 and 1 or 0)
ES()
end
end)
hN(dK:GetPropertyChangedSignal('AbsoluteSize'),ES)
hN(dK:GetPropertyChangedSignal('Visible'),function()
if not dK.Visible then gh = nil end
mz:SetPlaying(dK.Visible)
end)
hN(dK.Parent:GetPropertyChangedSignal('AbsoluteSize'),UP)
if Er.CurrentCamera then hN(Er.CurrentCamera:GetPropertyChangedSignal('ViewportSize'),UP) end
UP()
mz:SetPlaying(dK.Visible)
end)
end


local function bgh(UT, UU)
local EU = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
local wk = UT.CharacterAsset or UT.CharacterImage or UT.CharacterId

if typeof(wk) == 'number' or (typeof(wk) == 'string' and wk ~= '') then
local aws = cY.NormalizeRobloxAsset and cY.NormalizeRobloxAsset(tostring(wk))
if aws then UU(aws); return end
local awt = tostring(wk)
if EU and typeof(isfile) == 'function' then
local bgi, bgj = pcall(isfile, awt)
if bgi and bgj then
local bgk, UV = pcall(EU, awt)
if bgk and typeof(UV) == 'string' and UV ~= '' then UU(UV); return end
end
end
end

if EU and typeof(isfile) == 'function' then
if aI.fetch('atlas') then
local bgl, UW = pcall(EU, aI.path('key_character/CharacterAtlas.png'))
if bgl and typeof(UW) == 'string' and UW ~= '' then UU(UW) end
end
end
end


local function UX(mA, bgm, UY)
mA.Title.Visible = false
local awu = K('Frame', {
Name = 'BtnInner',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, -14, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
Parent = mA.Frame
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, 6),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local awv = K('ImageLabel', {
Name = 'BtnIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'},
Parent = awu
})
if typeof(UY) == 'string' and UY ~= '' then
ms:SetIcon(awv, UY)
end
local bgn = K('TextLabel', {
Name = 'BtnLabel',
LayoutOrder = 2,
Text = bgm or '',
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = Eo.IsMobile and 12 or 13,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = awu
})
mA.Icon = awv
mA.Label = bgn
mA.Frame.AutoButtonColor = false
mA.Frame.Selectable = true
return mA
end






function vQ.New(bK, u)
u = typeof(u) == 'table' and u or {}
if qw and qw.Destroy then
pcall(function() qw:Destroy() end)
end
if typeof(u.Theme) == 'string' and Um[u.Theme] and bK and bK.SetTheme then
pcall(bK.SetTheme, bK, u.Theme, true)
end
if typeof(u.Language) == 'string' and u.Language ~= '' and bK and bK.SetLanguage then
pcall(bK.SetLanguage, bK, u.Language)
end

local EV = bfa.LocalPlayer
local EW = u.Parent or (bK and bK.UIContainer)
if not EW then
local bgo, aww = pcall(function() return (gethui or get_hidden_ui)() end)
if bgo and aww then
EW = aww
else
local bgp, bgq = pcall(function() return game:GetService('CoreGui') end)
EW = (bgp and bgq) or (EV and EV:FindFirstChildOfClass('PlayerGui')) or (EV and EV:WaitForChild('PlayerGui', 5))
end
end

local qH = u.Character ~= false and u.ShowCharacter ~= false
local awx = (typeof(u.CharacterSide) == 'string' and u.CharacterSide:lower() == 'right') and 'Right' or 'Left'
local UZ = u.AllowClose ~= false
local awy = u.SaveKey ~= false
local EX = (typeof(u.SaveFile) == 'string' and u.SaveFile ~= '') and u.SaveFile or 'Rez/saved_key.txt'
local bgr = u.AutoVerifySaved ~= false
local bgs = u.AutoCloseOnSuccess ~= false
local bgt = math.clamp(tonumber(u.SuccessDelay) or 0.55, 0, 3)

local function U(bgu) return cY.Translate(bgu) end
local awz = typeof(u.Title) == 'string' and u.Title ~= '' and u.Title or nil
local awA = typeof(u.SubTitle) == 'string' and u.SubTitle ~= '' and u.SubTitle or nil
local awB = typeof(u.Description) == 'string' and u.Description ~= '' and u.Description or nil
local awC = typeof(u.Placeholder) == 'string' and u.Placeholder ~= '' and u.Placeholder or nil
local awD = typeof(u.GuideTitle) == 'string' and u.GuideTitle ~= '' and u.GuideTitle or nil

local awE = u.Instructions ~= false and u.Guide ~= false
local mB = nil
local hO = u.Instructions or u.Guide
if typeof(hO) == 'table' and #hO > 0 then
mB = {}
for Va = 1, math.min(#hO, 4) do
if typeof(hO[Va]) == 'string' and hO[Va] ~= '' then
mB[#mB + 1] = hO[Va]
end
end
elseif typeof(hO) == 'string' and hO ~= '' then
mB = {hO}
end

local function awF()
if mB then
local awG = {}
for awH, bgv in ipairs(mB) do
awG[awH] = tostring(awH) .. '. ' .. bgv
end
return table.concat(awG, '\n')
end
return '1. ' .. U('KeyGuideStep1') .. '\n2. ' .. U('KeyGuideStep2') .. '\n3. ' .. U('KeyGuideStep3')
end

local cZ = {}
if typeof(u.Links) == 'table' and #u.Links > 0 then
for bgw = 1, math.min(#u.Links, 3) do
local gi = u.Links[bgw]
if typeof(gi) == 'table' and typeof(gi.Url) == 'string' and gi.Url ~= '' then
cZ[#cZ + 1] = {
Title = (typeof(gi.Title) == 'string' and gi.Title ~= '') and gi.Title or U('KeyGetLinkBtn'),
Url = gi.Url,
Icon = (typeof(gi.Icon) == 'string' and gi.Icon ~= '') and gi.Icon or 'copy'
}
end
end
else
local EY = (typeof(u.DiscordLink) == 'string' and u.DiscordLink ~= '')
and u.DiscordLink
or (u.DiscordLink ~= false and 'https://discord.gg/rezhub' or nil)
local EZ = u.KeyLink or u.GetKeyUrl
if EZ ~= false then
local awI = (typeof(EZ) == 'string' and EZ ~= '') and EZ or EY
if awI then
cZ[#cZ + 1] = {LocaleKey = 'KeyGetLinkBtn', Url = awI, Icon = 'copy'}
end
end
if EY and (#cZ == 0 or cZ[1].Url ~= EY or u.DiscordLink ~= nil) then
cZ[#cZ + 1] = {LocaleKey = 'KeyDiscordBtn', Url = EY, Icon = 'discord'}
end
end

local Fa = {}
local function bm(Vb) if Vb then Fa[#Fa + 1] = Vb end; return Vb end

local mC = K('ScreenGui', {
Name = tostring(u.Name or 'RezHub_KeyWindow'),
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = math.clamp(tonumber(u.DisplayOrder) or 920, 1, 99999),
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
pcall(function() mC.ScreenInsets = Enum.ScreenInsets.None end)

local Fb = K('Frame', {
Name = 'Scrim',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(6, 9, 14),
BackgroundTransparency = 1,
ZIndex = 1,
Active = true,
Parent = mC
})


local cz = K('Frame', {
Name = 'KeyWindowHost',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ClipsDescendants = false,
ZIndex = 2,
Parent = mC
})
local Fc = K('UIScale', {Name = 'OpenScale', Scale = 1, Parent = cz})



local hP = beY.AcrylicPaint()
hP.Frame.ZIndex = 1
local Fd = nil
for _, qI in ipairs(hP.Frame:GetChildren()) do
if qI.ClassName == 'ImageLabel' and qI.Image == 'rbxassetid://8992230677' then
qI.Name = 'CardDropShadow'
qI.ZIndex = 0
qI.Parent = cz
Fd = qI
break
end
end

local qJ = K('Frame', {
Name = 'KeyCard',
ZIndex = 4,
BackgroundTransparency = 1,
ClipsDescendants = false,
Parent = cz
}, {hP.Frame})


local mD = Eo.TitleBar
local Fe = K('Frame', {
Name = 'HeaderBar',
Size = UDim2.new(1, 0, 0, mD.Height),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 1,
Active = true,
ZIndex = 4,
Parent = qJ
}, {
K('Frame', {
Name = 'HeaderDivider',
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})

local Ff = K('Frame', {
Name = 'TitleHolder',
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = Fe
}, {
K('UIListLayout', {
Padding = UDim.new(0, 7),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local Vc = K('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
Image = '',
Visible = false,
Parent = Ff
}, {K('UICorner', {CornerRadius = UDim.new(0, 5)})})
if cY.EnsureDefaultLogoAsset then
task.spawn(function()
local bgx, Vd = pcall(cY.EnsureDefaultLogoAsset)
if bgx and typeof(Vd) == 'string' and Vd ~= '' and Vc.Parent then
Vc.Image = Vd
Vc.Visible = true
end
end)
end
local awJ = K('Frame', {
Name = 'TitleTextWrap',
LayoutOrder = 1,
BackgroundTransparency = 1,
Size = UDim2.new(1, -30, 1, 0),
Parent = Ff
})
local bgy = K('TextLabel', {
Name = 'Title',
Text = awz or U('KeyWindowTitle'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 19),
Position = UDim2.new(0, 0, 0.5, -16),
ThemeTag = {TextColor3 = 'Text'},
Parent = awJ
})
local bgz = K('TextLabel', {
Name = 'SubTitle',
Text = awA or U('KeyWindowSubTitle'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = 11,
TextTransparency = 0.16,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 14),
Position = UDim2.new(0, 0, 0.5, 3),
ThemeTag = {TextColor3 = 'SubText'},
Parent = awJ
})

local da = nil
if UZ then
local awK = K('ImageLabel', {
Name = 'Icon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(mD.IconSize, mD.IconSize),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'}
})
ms:SetIcon(awK, 'x')
da = K('TextButton', {
Name = 'CloseButton',
Size = UDim2.fromOffset(mD.ButtonSize, mD.ButtonSize),
BackgroundTransparency = 0.9,
AutoButtonColor = false,
Selectable = true,
Text = '',
ZIndex = 5,
ThemeTag = {BackgroundColor3 = 'Tab'},
Parent = Fe
}, {
K('UICorner', {CornerRadius = UDim.new(0, mD.ButtonCorner)}),
K('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
awK
})
local _, Fg = cY.SpringMotor(0.9, da, 'BackgroundTransparency', true)
bm(da.MouseEnter:Connect(function() Fg(0.82) end))
bm(da.MouseLeave:Connect(function() Fg(0.9, true) end))
bm(da.MouseButton1Down:Connect(function() Fg(0.72) end))
bm(da.MouseButton1Up:Connect(function() Fg(0.82) end))
end


local Ve = K('Frame', {
Name = 'ContentPanel',
BackgroundTransparency = 0.08,
ClipsDescendants = true,
ZIndex = 3,
ThemeTag = {BackgroundColor3 = 'Dialog'},
Parent = qJ
}, {
K('UICorner', {CornerRadius = UDim.new(0, 10)}),
K('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'DialogBorder'}})
})


local bgA = K('ScrollingFrame', {
Name = 'BodyScroll',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageTransparency = 0.65,
CanvasSize = UDim2.fromScale(0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
Parent = Ve
})


local qK = K('Frame', {
Name = 'BodyStack',
Position = UDim2.fromOffset(14, 12),
Size = UDim2.new(1, -28, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = bgA
}, {
K('UIListLayout', {
Name = 'StackLayout',
FillDirection = Enum.FillDirection.Vertical,
Padding = UDim.new(0, 10),
SortOrder = Enum.SortOrder.LayoutOrder
}),
K('UIPadding', {PaddingBottom = UDim.new(0, 14)})
})




local aR = avj(U('KeyInputLabel'), U('KeyStatusIdle'), qK, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'shield'
})
aR.Frame.Name = 'StatusElement'
aR.Frame.LayoutOrder = 1
aR.Frame.BackgroundTransparency = 0.88
aR.Border.Transparency = 0.45




local Fh = K('Frame', {
Name = 'KeyInputCard',
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'},
Parent = qK
}, {
K('UICorner', {CornerRadius = UDim.new(0, Eo.Card.Radius)}),
K('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = 0.32,
ThemeTag = {Color = 'ElementBorder'}
}),
K('UIPadding', {
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 14),
PaddingTop = UDim.new(0, 12),
PaddingBottom = UDim.new(0, 12)
}),
K('UIListLayout', {
FillDirection = Enum.FillDirection.Vertical,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local bgB = K('TextLabel', {
Name = 'InputTitle',
LayoutOrder = 1,
Text = U('KeyInputLabel'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 18),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = Fh
})
local bgC = K('TextLabel', {
Name = 'InputDescription',
LayoutOrder = 2,
Text = awB or U('KeyInputPlaceholder'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'},
Parent = Fh
})


local bgD = K('Frame', {
Name = 'TextboxSlot',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 38),
BackgroundTransparency = 1,
Parent = Fh
})
local az = beZ(bgD, true)
az.Frame.Size = UDim2.fromScale(1, 1)
az.Frame.Position = UDim2.fromOffset(0, 0)
az.Input.Text = typeof(u.DefaultKey) == 'string' and u.DefaultKey or ''
az.Input.PlaceholderText = awC or U('KeyInputPlaceholder')
az.Input.ClearTextOnFocus = false
az.Input.Selectable = true
az.Input.TextSize = 13
az.Container.Position = UDim2.fromOffset(30, 0)
az.Container.Size = UDim2.new(1, -60, 1, 0)

local Vf = K('ImageLabel', {
Name = 'KeyIcon',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = az.Frame
})
ms:SetIcon(Vf, 'key')

local Vg = K('TextButton', {
Name = 'ClearKeyButton',
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -6, 0.5, 0),
Size = UDim2.fromOffset(24, 24),
Text = '',
AutoButtonColor = false,
Selectable = true,
Visible = false,
BackgroundTransparency = 0.75,
ThemeTag = {BackgroundColor3 = 'DialogButton'},
Parent = az.Frame
}, {
K('UICorner', {CornerRadius = UDim.new(0, 5)})
})
local bgE = K('ImageLabel', {
Name = 'ClearIcon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(11, 11),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = Vg
})
ms:SetIcon(bgE, 'x')


local Fi = (typeof(getclipboard) == 'function' and getclipboard)
or (typeof(readclipboard) == 'function' and readclipboard)
or nil
local awL = K('Frame', {
Name = 'VerifyRow',
LayoutOrder = 4,
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
Parent = Fh
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local fn = UX(Un('', awL, true), U('KeyVerifyBtn'), 'shield-check')
fn.Frame.Name = 'VerifyKeyButton'
fn.Frame.LayoutOrder = 1
fn.Frame.Size = Fi and UDim2.new(0.74, -4, 0, 36) or UDim2.new(1, 0, 0, 36)
fn.Label.FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
local Vh = fn.Frame:FindFirstChildOfClass('UIStroke')
if Vh then
cY.OverrideTag(Vh, {Color = 'Accent'})
Vh.Transparency = 0.22
end
cY.OverrideTag(fn.Icon, {ImageColor3 = 'Accent'})

local jR = nil
if Fi then
jR = UX(Un('', awL, true), U('KeyPasteBtn'), 'copy')
jR.Frame.Name = 'PasteButton'
jR.Frame.LayoutOrder = 2
jR.Frame.Size = UDim2.new(0.26, -4, 0, 36)
end




local bgF = K('Frame', {
Name = 'LinksRow',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, #cZ > 0 and 34 or 0),
Visible = #cZ > 0,
BackgroundTransparency = 1,
Parent = qK
}, {
K('UIListLayout', {
Name = 'LinksLayout',
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local qL = {}
for awM, Fj in ipairs(cZ) do
local qM = UX(Un('', bgF, true), Fj.Title or U(Fj.LocaleKey), Fj.Icon)
qM.Frame.Name = 'LinkButton_' .. awM
qM.Frame.LayoutOrder = awM
qM.Frame.Size = UDim2.new(1 / #cZ, -math.floor(8 * (#cZ - 1) / #cZ), 0, 34)
qL[#qL + 1] = {
Button = qM.Frame,
Icon = qM.Icon,
Label = qM.Label,
Item = Fj,
CopySeq = 0
}
end




local jS = nil
if awE then
jS = avj(awD or U('KeyGuideTitle'), awF(), qK, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'info'
})
jS.Frame.Name = 'GuideElement'
jS.Frame.LayoutOrder = 4
jS.Frame.BackgroundTransparency = 0.88
jS.Border.Transparency = 0.48
end




local H = {
Gui = mC,
Root = cz,
Card = qJ,
Input = az.Input,
Character = nil,
Verified = avi.new(),
Closed = avi.new(),
IsVerified = false,
IsClosed = false
}
local awN = 'idle'
local mE = false
local Fk = nil
local aS = nil
local Fl = true
local gj = qH and avP(u) and avN or nil
local Vi = 0
local Vj = UDim2.fromOffset(0, 0)
local qN = 0
local awO = false
local qO = Vector2.new(0, 0)

local function awP()
local Fm = Er.CurrentCamera
if Fm and Fm.ViewportSize.X > 0 and Fm.ViewportSize.Y > 0 then
return Fm.ViewportSize
end
return Vector2.new(1280, 720)
end

local function awQ(gk, bgG, bgH)
local awR, awS = bgG * 0.5, bgH * 0.5
local bgI = math.min(gk.X * 0.5, awR + 8)
local bgJ = math.max(gk.X * 0.5, gk.X - awR - 8)
local bgK = math.min(gk.Y * 0.5, awS + 8)
local bgL = math.max(gk.Y * 0.5, gk.Y - awS - 8)
local awT = math.clamp(gk.X * 0.5 + qO.X, bgI, bgJ)
local awU = math.clamp(gk.Y * 0.5 + qO.Y, bgK, bgL)
qO = Vector2.new(awT - gk.X * 0.5, awU - gk.Y * 0.5)
cz.Position = UDim2.fromOffset(math.floor(awT + 0.5), math.floor(awU + 0.5))
end

local function qP()
if H.IsClosed then return end
local hQ = awP()
local Vk = hQ.Y < 520 or hQ.X < 520
local jT = Vk
and math.clamp(hQ.X - 28, 310, 480)
or math.clamp(math.floor(hQ.X * 0.39), 448, 496)
local gl = 0
if qH then
if hQ.Y < 520 then
gl = math.clamp(math.floor(hQ.Y * 0.25), 84, 114)
elseif hQ.X < 520 then
gl = math.clamp(math.floor(jT * 0.28), 86, 118)
else
local bgM = gj and gj.w or 158
gl = math.clamp(math.floor((tonumber(u.CharacterWidth) or bgM) + 0.5), 112, 196)
end
end
if gj then
qN = math.floor(UG(gl, gj) * gj.edge / gj.h)
else
qN = math.floor(gl * avl + 0.5)
end
local Fn = Vk and 42 or 48
local Vl = qK.AbsoluteSize.Y
local bgN = awE and 342 or 246
local bgO = (Vl and Vl > 120) and Vl or bgN
local bgP = math.max(216, hQ.Y - qN - 18)
local Fo = math.min(Fn + 14 + bgO + 14, bgP)

local awV = qN + Fo
cz.Size = UDim2.fromOffset(jT, awV)
qJ.Position = UDim2.fromOffset(0, qN)
qJ.Size = UDim2.fromOffset(jT, Fo)
if Fd then
Fd.Position = UDim2.fromOffset(math.floor(jT * 0.5), qN + math.floor(Fo * 0.5))
Fd.Size = UDim2.fromOffset(jT + 120, Fo + 116)
end
Fe.Size = UDim2.new(1, 0, 0, Fn)
Ve.Position = UDim2.fromOffset(10, Fn + 6)
Ve.Size = UDim2.new(1, -20, 1, -(Fn + 16))


local bgQ = awx == 'Right' and (jT - gl - 8) or 8
Vi = gl
Vj = UDim2.fromOffset(bgQ, 0)
if aS then
aS:SetWidth(gl)
aS:SetPosition(Vj)
end


local awW = UZ and (mD.ButtonSize + 18) or 14
local bgR = qH and (math.floor(gl * bfb) + 16) or 14
local Fp, Vm
if awx == 'Right' then
Fp = awW
Vm = qH and (gl + 14) or 14
if da then
da.AnchorPoint = Vector2.new(0, 0.5)
da.Position = UDim2.new(0, 10, 0.5, 0)
end
else
Fp = bgR
Vm = awW
if da then
da.AnchorPoint = Vector2.new(1, 0.5)
da.Position = UDim2.new(1, -10, 0.5, 0)
end
end
Ff.Position = UDim2.fromOffset(Fp, 0)
Ff.Size = UDim2.new(0, math.max(100, jT - Fp - Vm), 1, 0)


local Fq = math.max(1, #qL)
for bgS, Fr in ipairs(qL) do
if Fq == 2 and Vk then
local bgT = bgS == 1 and 0.60 or 0.40
Fr.Button.Size = UDim2.new(bgT, -4, 0, 34)
Fr.Label.TextSize = 11
else
Fr.Button.Size = UDim2.new(1 / Fq, -math.floor(8 * (Fq - 1) / Fq), 0, 34)
Fr.Label.TextSize = 13
end
end

if not awO then qO = Vector2.new(0, 0) end
awQ(hQ, jT, awV)
end

bm(qK:GetPropertyChangedSignal('AbsoluteSize'):Connect(qP))




local function awX()
if Fk then Fk:Disconnect(); Fk = nil end
if aR.IconImage then aR.IconImage.Rotation = 0 end
end

local function hR(Vn, Vo)
if H.IsClosed then return end
local qQ = (typeof(Vo) == 'string' and avG[Vo]) and Vo or 'idle'
awN = qQ
local Vp = qQ == 'idle' and avH(bK) or bfF[qQ]
if aR.IconImage then
ms:SetIcon(aR.IconImage, avG[qQ])
aR.IconImage.ImageColor3 = Vp
end
if aR.IconHolder then
local awY = aR.IconHolder:FindFirstChildOfClass('UIStroke')
if awY then awY.Color = Vp end
aR.IconHolder.BackgroundColor3 = Vp
aR.IconHolder.BackgroundTransparency = 0.84
end
if typeof(Vn) == 'string' and Vn ~= '' then
aR:SetDesc(Vn)
end
local bgU = {
idle = U('KeyInputLabel'),
loading = U('KeyVerifyingBtn'),
success = 'OK',
warning = 'Notice',
error = 'Error'
}
aR:SetTitle(bgU[qQ] or U('KeyInputLabel'))
awX()
if qQ == 'loading' and aR.IconImage and not mt() then
local awZ = jM.RenderStepped or jM.Heartbeat
if awZ then
Fk = awZ:Connect(function(bgV)
aR.IconImage.Rotation = (aR.IconImage.Rotation + (bgV or 0) * 280) % 360
end)
end
end
end

local function axa()
if mt() or H.IsClosed then return end
task.spawn(function()
local Fs = cz.Position
for _, bgW in ipairs({-7, 7, -5, 5, -2, 0}) do
if H.IsClosed or not cz.Parent then return end
cz.Position = UDim2.new(Fs.X.Scale, Fs.X.Offset + bgW, Fs.Y.Scale, Fs.Y.Offset)
task.wait(0.032)
end
end)
end

if bK and bK.ThemeChanged then
bm(bK.ThemeChanged:Connect(function()
if awN == 'idle' then
local Vq = avH(bK)
if aR.IconImage then aR.IconImage.ImageColor3 = Vq end
if aR.IconHolder then
local axb = aR.IconHolder:FindFirstChildOfClass('UIStroke')
if axb then axb.Color = Vq end
aR.IconHolder.BackgroundColor3 = Vq
end
end
end))
end

if bK and bK.LanguageChanged then
bm(bK.LanguageChanged:Connect(function()
if H.IsClosed then return end
if not awz then bgy.Text = U('KeyWindowTitle') end
if not awA then bgz.Text = U('KeyWindowSubTitle') end
bgB.Text = U('KeyInputLabel')
if not awB then bgC.Text = U('KeyInputPlaceholder') end
if not awC then az.Input.PlaceholderText = U('KeyInputPlaceholder') end
fn.Label.Text = mE and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
if jR then jR.Label.Text = U('KeyPasteBtn') end
if jS then
if not awD then jS:SetTitle(U('KeyGuideTitle')) end
if not mB then jS:SetDesc(awF()) end
end
for _, Vr in ipairs(qL) do
if Vr.Item.LocaleKey then Vr.Label.Text = U(Vr.Item.LocaleKey) end
end
end))
end




local function axc()
Vg.Visible = az.Input.Text ~= ''
end
axc()
bm(az.Input:GetPropertyChangedSignal('Text'):Connect(axc))

bm(az.Input.Focused:Connect(function()
cY.OverrideTag(Vf, {ImageColor3 = 'Accent'})
end))
bm(az.Input.FocusLost:Connect(function(bgX)
cY.OverrideTag(Vf, {ImageColor3 = 'SubText'})
if bgX and not mE and not H.IsVerified then
H:Verify()
end
end))

bm(Vg.Activated:Connect(function()
if mE then return end
az.Input.Text = ''
hR(U('KeyStatusIdle'), 'idle')
pcall(function() az.Input:CaptureFocus() end)
end))

if jR and Fi then
bm(jR.Frame.Activated:Connect(function()
if mE then return end
local bgY, Vs = pcall(Fi)
if bgY and typeof(Vs) == 'string' and vX(Vs) ~= '' then
az.Input.Text = vX(Vs)
end
end))
end

for _, ez in ipairs(qL) do
bm(ez.Button.Activated:Connect(function()
local axd = ez.Item.Url
local bgZ = cY.CopyToClipboard(axd)
ez.CopySeq += 1
local bha = ez.CopySeq
if bgZ then
ms:SetIcon(ez.Icon, 'check')
ez.Label.Text = U('KeyCopiedBtn')
if not mE and not H.IsVerified then
hR(U('KeyStatusCopied'), 'idle')
end
task.delay(1.8, function()
if H.IsClosed or ez.CopySeq ~= bha then return end
ms:SetIcon(ez.Icon, ez.Item.Icon)
ez.Label.Text = ez.Item.Title or U(ez.Item.LocaleKey)
end)
else
hR(string.format(U('KeyStatusClipboardErr'), tostring(axd)), 'warning')
end
end))
end


local Vt, Vu = false, nil
local Vv, axe = Vector2.new(0, 0), Vector2.new(0, 0)
bm(Fe.InputBegan:Connect(function(mF)
if mF.UserInputType == Enum.UserInputType.MouseButton1 or mF.UserInputType == Enum.UserInputType.Touch then
Vt = true
Vu = mF
Vv = Vector2.new(mF.Position.X, mF.Position.Y)
axe = qO
bm(mF.Changed:Connect(function()
if mF.UserInputState == Enum.UserInputState.End then
Vt = false
Vu = nil
end
end))
end
end))
bm(Eq.InputChanged:Connect(function(Ft)
if Vt and (Ft.UserInputType == Enum.UserInputType.MouseMovement or Ft == Vu) then
awO = true
qO = axe + Vector2.new(Ft.Position.X - Vv.X, Ft.Position.Y - Vv.Y)
awQ(awP(), cz.AbsoluteSize.X, cz.AbsoluteSize.Y)
end
end))




local Fu = Instance.new('BindableEvent')
local Vw = nil

local function qR(bhb)
if H.IsClosed then return end
H.IsClosed = true
if qw == H then qw = nil end
awX()
if aS then aS:SetPlaying(false) end
for _, bhc in ipairs(Fa) do pcall(function() bhc:Disconnect() end) end
table.clear(Fa)

local function axf()
if aS then
aS:Destroy()
aS = nil
H.Character = nil
end
if hP and hP.Model then
pcall(function() hP.Model:Destroy() end)
end
pcall(function() mC:Destroy() end)
H.Closed:Fire(H.IsVerified)
Fu:Fire(H.IsVerified, Vw)
task.defer(function() pcall(function() Fu:Destroy() end) end)
if typeof(u.OnClose) == 'function' then
task.defer(u.OnClose, H.IsVerified)
end
end

if bhb or mt() then
axf()
else
local axg = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
pcall(function()
Ep:Create(Fb, axg, {BackgroundTransparency = 1}):Play()
Ep:Create(Fc, axg, {Scale = 0.94}):Play()
end)
task.delay(0.19, axf)
end
end

local function bhd(axh)
local qS = u.Keys
if typeof(qS) == 'string' then qS = {qS} end
if typeof(qS) ~= 'table' or #qS == 0 then return nil end
local axi = u.CaseInsensitive == true
local bhe = axi and axh:lower() or axh
for _, Vx in ipairs(qS) do
if typeof(Vx) == 'string' then
local bhf = axi and Vx:lower() or Vx
if bhe == bhf then return true end
end
end
return false
end

local function Vy(Vz)
mE = Vz
fn.Frame.Active = not Vz
fn.Label.Text = Vz and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
end

function H:SetStatus(bhg, bhh) hR(bhg, bhh) end
function H:GetKey() return vX(az.Input.Text) end
function H:SetKey(axj)
if H.IsClosed then return end
az.Input.Text = typeof(axj) == 'string' and axj or ''
end
function H:SetCharacterAsset(VA)
if H.IsClosed or not qH then return end
if typeof(VA) ~= 'string' and typeof(VA) ~= 'number' then return end
local axk = tostring(VA)
local Fv = (cY.NormalizeRobloxAsset and cY.NormalizeRobloxAsset(axk)) or axk
if typeof(Fv) ~= 'string' or Fv == '' then return end
if gj then
if aS then aS:Destroy() end
gj, aS, H.Character = nil, nil, nil
qP()
end
if aS then
aS:SetAtlas(Fv)
else
aS = bfg(cz, Fv, {
Width = Vi > 0 and Vi or 158,
Position = Vj,
BackZIndex = 1,
FrontZIndex = 6,
Playing = Fl
})
H.Character = aS
end
end
function H:SetCharacterPlaying(bhi)
Fl = bhi == true
if aS then aS:SetPlaying(Fl) end
end

function H:Verify(axl)
if H.IsClosed or mE or H.IsVerified then return false end
if typeof(axl) == 'string' then az.Input.Text = axl end
local hS = vX(az.Input.Text)
if hS == '' then
hR(U('KeyStatusEmpty'), 'warning')
axa()
pcall(function() az.Input:CaptureFocus() end)
return false
end
Vy(true)
hR(U('KeyStatusChecking'), 'loading')

task.spawn(function()
local wl, hT = false, nil
if typeof(u.Validate) == 'function' then
local bhj, jU, axm = pcall(u.Validate, hS, H)
if not bhj then
wl, hT = false, tostring(jU)
elseif typeof(jU) == 'table' then
wl = jU.Valid == true or jU.Success == true or jU.Ok == true
hT = jU.Message or jU.Reason
else
wl = jU == true
hT = typeof(axm) == 'string' and axm or nil
end
else
local axn = bhd(hS)
wl = (axn == nil) and true or axn
end

if H.IsClosed then return end
if wl then
H.IsVerified = true
Vw = hS
Vy(false)
fn.Frame.Active = false
hR((typeof(hT) == 'string' and hT ~= '') and hT or U('KeyStatusValid'), 'success')
if awy and typeof(writefile) == 'function' then
bfH(EX)
pcall(writefile, EX, hS)
end
H.Verified:Fire(hS)
if typeof(u.OnSuccess) == 'function' then task.defer(u.OnSuccess, hS) end
if bgs then
task.delay(bgt, function()
if not H.IsClosed then qR(false) end
end)
else
Fu:Fire(true, hS)
end
else
Vy(false)
local axo = (typeof(hT) == 'string' and hT ~= '') and hT or U('KeyStatusInvalid')
hR(axo, 'error')
axa()
if typeof(u.OnFail) == 'function' then task.defer(u.OnFail, hS, axo) end
end
end)
return true
end

function H:Close() qR(false) end
function H:Destroy() qR(true) end
function H:Wait()
if H.IsClosed or H.IsVerified then return H.IsVerified, Vw end
return Fu.Event:Wait()
end

bm(fn.Frame.Activated:Connect(function() H:Verify() end))
if da then bm(da.Activated:Connect(function() qR(false) end)) end
bm(Eq.InputBegan:Connect(function(bhk, bhl)
if UZ and not bhl and bhk.KeyCode == Enum.KeyCode.Escape then qR(false) end
end))

local axp = Er.CurrentCamera
if axp then bm(axp:GetPropertyChangedSignal('ViewportSize'):Connect(qP)) end
bm(mC.Destroying:Connect(function()
if not H.IsClosed then qR(true) end
end))

qw = H
mC.Parent = EW
if hP and hP.AddParent then
pcall(hP.AddParent, qJ)
end
qP()

if mt() then
Fb.BackgroundTransparency = 0.42
Fc.Scale = 1
else
Fb.BackgroundTransparency = 1
Fc.Scale = 0.92
local axq = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
pcall(function()
Ep:Create(Fb, axq, {BackgroundTransparency = 0.42}):Play()
Ep:Create(Fc, axq, {Scale = 1}):Play()
end)
end

if qH then
local function axr()
bgh(u, function(bhm)
if not H.IsClosed and cz.Parent and not aS then
H:SetCharacterAsset(bhm)
end
end)
end
task.spawn(function()
local axs, axt = avR(u, H)
if H.IsClosed or not cz.Parent or aS then return end
if not axs then axr(); return end
gj = axt
aS = avX(cz, axs, axt, u.CharacterRenderer, Fl, function(axu)
if H.IsClosed or aS ~= axu then return end
axu:Destroy()
gj, aS, H.Character = nil, nil, nil
qP()
axr()
end)
H.Character = aS
qP()
end)
end

if awy and az.Input.Text == '' and typeof(isfile) == 'function' and typeof(readfile) == 'function' then
local bhn, bho = pcall(isfile, EX)
if bhn and bho then
local bhp, bhq = pcall(readfile, EX)
local VB = bhp and vX(bhq) or ''
if VB ~= '' then
az.Input.Text = VB
if bgr and (typeof(u.Validate) == 'function' or u.Keys ~= nil) then
task.delay(0.18, function()
if not H.IsClosed and not H.IsVerified then H:Verify(VB) end
end)
else
hR(U('KeyStatusSavedLoaded'), 'idle')
end
end
end
end

return H
end

vQ.CharacterSeamPerWidth = avl
vQ.CharacterAspectRatio = gd / Up
return vQ
end)()
end
}, {
{
1,
2,
{'Fluent Renewed'},
{
{
90,
1,
{'Packages'},
{
{
94,
1,
{'_Index'},
{
{
95,
1,
{'evaera_promise@4.0.0'},
{
{
96,
2,
{'promise'},
{
{97, 2, {'init.spec'}}
}
}
}
},
{
98,
1,
{'littensy_ripple@0.9.3'},
{
{
100,
2,
{'ripple'},
{
{103, 2, {'createMotion.spec'}},
{
114,
1,
{'utils'},
{
{117, 2, {'merge'}},
{118, 2, {'snapshot'}},
{115, 2, {'assign'}},
{119, 2, {'spy'}},
{116, 2, {'intermediate'}}
}
},
{101, 2, {'config'}},
{
104,
1,
{'solvers'},
{
{108, 2, {'linear.spec'}},
{112, 2, {'tween.spec'}},
{111, 2, {'tween'}},
{110, 2, {'spring.spec'}},
{106, 2, {'immediate.spec'}},
{105, 2, {'immediate'}},
{107, 2, {'linear'}},
{109, 2, {'spring'}}
}
},
{102, 2, {'createMotion'}},
{113, 2, {'types'}}
}
},
{99, 2, {'Promise'}}
}
},
{
127,
1,
{'reselim_flipper@2.0.0'},
{
{
128,
2,
{'flipper'},
{
{144, 2, {'isMotor.spec'}},
{131, 2, {'GroupMotor'}},
{140, 2, {'SingleMotor.spec'}},
{135, 2, {'Linear'}},
{129, 2, {'BaseMotor'}},
{142, 2, {'Spring.spec'}},
{138, 2, {'Signal.spec'}},
{137, 2, {'Signal'}},
{141, 2, {'Spring'}},
{143, 2, {'isMotor'}},
{139, 2, {'SingleMotor'}},
{136, 2, {'Linear.spec'}},
{134, 2, {'Instant.spec'}},
{130, 2, {'BaseMotor.spec'}},
{132, 2, {'GroupMotor.spec'}},
{133, 2, {'Instant'}}
}
}
}
},
{
120,
1,
{'lucasmzreal_fastsignal@10.4.0'},
{
{
121,
2,
{'fastsignal'},
{
{126, 2, {'wally'}},
{124, 2, {'Immediate'}},
{125, 2, {'Readme'}},
{123, 2, {'Docs'}},
{122, 2, {'Deferred'}}
}
}
}
}
}
},
{92, 2, {'Ripple'}},
{91, 2, {'Flipper'}},
{93, 2, {'Signal'}}
}
},
{
22,
1,
{'Modules'},
{
{
23,
2,
{'Acrylic'},
{
{27, 2, {'Utils'}},
{25, 2, {'AcrylicPaint'}},
{24, 2, {'AcrylicBlur'}},
{26, 2, {'CreateAcrylic'}}
}
},
{30, 2, {'Layout'}},
{29, 2, {'Icons'}},
{28, 2, {'Creator'}},
{146, 2, {'Media'}}
}
},
{
13,
2,
{'Elements'},
{
{16, 2, {'Dropdown'}},
{14, 2, {'Button'}},
{21, 2, {'Toggle'}},
{15, 2, {'Colorpicker'}},
{17, 2, {'Input'}},
{19, 2, {'Paragraph'}},
{20, 2, {'Slider'}},
{18, 2, {'Keybind'}}
}
},
{
31,
2,
{'Themes'},
{
{41, 2, {'Darker'}},
{35, 2, {'Amethyst Dark'}},
{78, 2, {'VSC Light+'}},
{87, 2, {'Vynixu'}},
{49, 2, {'GitHub Dark Default'}},
{77, 2, {'VSC Light Modern'}},
{38, 2, {'Arc Dark'}},
{59, 2, {'Monokai Classic'}},
{89, 2, {'Yaru'}},
{88, 2, {'Yaru Dark'}},
{33, 2, {'Adapta Nokto'}},
{85, 2, {'Viow Mars'}},
{80, 2, {'Viow Arabian Mix'}},
{61, 2, {'Monokai Vibrant'}},
{55, 2, {'GitHub Light High Contrast'}},
{64, 2, {'Rose'}},
{32, 2, {'Abyss'}},
{84, 2, {'Viow Light'}},
{83, 2, {'Viow Flat'}},
{45, 2, {'DuoTone Dark Sky'}},
{79, 2, {'VSC Red'}},
{42, 2, {'DuoTone Dark Earth'}},
{37, 2, {'Aqua'}},
{53, 2, {'GitHub Light Colorblind'}},
{74, 2, {'VSC Dark Modern'}},
{82, 2, {'Viow Darker'}},
{34, 2, {'Ambiance'}},
{62, 2, {'Monokai'}},
{60, 2, {'Monokai Dimmed'}},
{63, 2, {'Quiet Light'}},
{46, 2, {'DuoTone Dark Space'}},
{81, 2, {'Viow Arabian'}},
{67, 2, {'Tomorrow Night Blue'}},
{36, 2, {'Amethyst'}},
{51, 2, {'GitHub Dark High Contrast'}},
{75, 2, {'VSC Dark+'}},
{52, 2, {'GitHub Dark'}},
{44, 2, {'DuoTone Dark Sea'}},
{48, 2, {'GitHub Dark Colorblind'}},
{56, 2, {'GitHub Light'}},
{72, 2, {'VS Light'}},
{40, 2, {'Dark'}},
{65, 2, {'Solarized Dark'}},
{57, 2, {'Kimbie Dark'}},
{70, 2, {'United Ubuntu'}},
{69, 2, {'United GNOME'}},
{68, 2, {'Typewriter'}},
{86, 2, {'Viow Neon'}},
{39, 2, {'Dark Typewriter'}},
{71, 2, {'VS Dark'}},
{54, 2, {'GitHub Light Default'}},
{58, 2, {'Light'}},
{73, 2, {'VSC Dark High Contrast'}},
{50, 2, {'GitHub Dark Dimmed'}},
{43, 2, {'DuoTone Dark Forest'}},
{66, 2, {'Solarized Light'}},
{76, 2, {'VSC Light High Contrast'}},
{47, 2, {'Elementary'}}
}
},
{
2,
1,
{'Components'},
{
{8, 2, {'Section'}},
{6, 2, {'Element'}},
{7, 2, {'Notification'}},
{12, 2, {'Window'}},
{9, 2, {'Tab'}},
{11, 2, {'TitleBar'}},
{4, 2, {'Button'}},
{10, 2, {'Textbox'}},
{5, 2, {'Dialog'}},
{3, 2, {'Assets'}},
{145, 2, {'Kaitun'}},
{147, 2, {'KeySystem'}}
}
}
}
}
}, '0.4.1', 'Fluent Renewed', string, task, setmetatable, error, next, table, unpack, coroutine, script, type, require, pcall, xpcall, tostring, tonumber, _VERSION





local Fw, Fx, axv, bhr, wm, axw, bhs = Gf.insert, Gf.remove, Gf.freeze or function(bht)
return bht
end, ayQ.wrap, Gc.sub, Gc.match, Gc.gmatch
if Wm and wm(Wm, 1, 4) == 'Lune' then
local bhu, axx = ayS(Gh, '@lune/task')
if bhu and axx then
Gd = axx
end
end
local bhv = Gd and Gd.defer
local bhw, bhx, VC, axy, axz, axA, axB, Fy, hU = bhv or function(bhy, ...)
bhr(bhy)(...)
end, {
[1] = 'Folder',
[2] = 'ModuleScript',
[3] = 'Script',
[4] = 'LocalScript',
[5] = 'StringValue'
}, {}, {}, {}, {}, {}, {}, {}
local bhz, axC = {
GetFullName = {
{},
function(axD)
local VD, Fz = axD.Name, axD.Parent
while Fz do
VD = Fz.Name .. '.' .. VD
Fz = Fz.Parent
end
return VD
end
},
GetChildren = {
{},
function(bhA)
local axE = {}
for bhB in cl, hU[bhA] do
Fw(axE, bhB)
end
return axE
end
},
GetDescendants = {
{},
function(bhC)
local VE = {}
for axF in cl, hU[bhC] do
Fw(VE, axF)
for _, bhD in cl, axF:GetDescendants() do
Fw(VE, bhD)
end
end
return VE
end
},
FindFirstChild = {
{'string', 'boolean?'},
function(bhE, axG, bhF)
local axH = hU[bhE]
for axI in cl, axH do
if axI.Name == axG then
return axI
end
end
if bhF then
for bhG in cl, axH do
return bhG:FindFirstChild(axG, true)
end
end
end
},
FindFirstAncestor = {
{'string'},
function(bhH, bhI)
local wn = bhH.Parent
while wn do
if wn.Name == bhI then
return wn
end
wn = wn.Parent
end
end
},
WaitForChild = {
{'string', 'number?'},
function(bhJ, bhK)
return bhJ:FindFirstChild(bhK)
end
}
}, {}
for axJ, axK in cl, bhz do
local bhL, bhM, axL = axK[1], axK[2], {}
for bhN, bhO in cl, bhL do
local bhP, bhQ = axw(bhO, '^([^%?]+)(%??)')
axL[bhN] = {bhP, bhQ}
end
axC[axJ] = function(axM, ...)
if not hU[axM] then
cA("Expected ':' not '.' calling member function " .. axJ, 2)
end
local bhR = {...}
for axN, axO in cl, axL do
local VF = bhR[axN]
local VG, VH, axP = Wl(VF), axO[1], axO[2]
if VF == nil and not axP then
cA('Argument ' .. VF .. ' missing or nil', 3)
end
if VH ~= 'any' and VG ~= VH and not (VG == 'nil' and axP) then
cA('Argument ' .. axN .. ' expects type "' .. VH .. '", got "' .. VG .. '"', 2)
end
end
return bhM(axM, ...)
end
end

local function axQ(FA, FB, qT)
local axR, axS = (Ge({}, {__mode = 'k'}))

local function axT(bhS)
cA(bhS .. ' is not a valid (virtual) member of ' .. FA .. ' "' .. FB .. '"', 3)
end

local function bhT(bhU)
cA('Unable to assign (virtual) property ' .. bhU .. '. Property is read only', 3)
end
local mG, wo = {}, {}
wo.__metatable = false
wo.__index = function(blL, mH)
if mH == 'ClassName' then
return FA
elseif mH == 'Name' then
return FB
elseif mH == 'Parent' then
return qT
elseif FA == 'StringValue' and mH == 'Value' then
return axS
else
local axU = axC[mH]
if axU then
return axU
end
end
for axV in cl, axR do
if axV.Name == mH then
return axV
end
end
axT(mH)
end
wo.__newindex = function(blM, qU, qV)
if qU == 'ClassName' then
bhT(qU)
elseif qU == 'Name' then
FB = qV
elseif qU == 'Parent' then
if qV == mG then
return
end
if qT ~= nil then
hU[qT][mG] = nil
end
qT = qV
if qV ~= nil then
hU[qV][mG] = true
end
elseif FA == 'StringValue' and qU == 'Value' then
axS = qV
else
axT(qU)
end
end
wo.__tostring = function()
return FB
end
Ge(mG, wo)
hU[mG] = axR
if qT ~= nil then
hU[qT][mG] = true
end
return mG
end

local function axW(FC, bhV)
local bhW, bhX, FD, axX = FC[1], FC[2], FC[3], FC[4]
local axY = bhx[bhX]
local bhY = FD and Fx(FD, 1) or axY
local FE = axQ(axY, bhY, bhV)
VC[bhW] = FE
if FD then
for bhZ, bia in cl, FD do
FE[bhZ] = bia
end
end
if axX then
for _, bib in cl, axX do
axW(bib, FE)
end
end
return FE
end
local VI = axQ('Folder', '[' .. Wk .. ']')
for _, bic in cl, ayO do
axW(bic, VI)
end
for axZ, bid in cl, ayN do
local FF = VC[axZ]
axy[FF] = bid
axz[FF] = axZ
local aya = FF.ClassName
if aya == 'LocalScript' or aya == 'Script' then
Fw(axB, FF)
end
end

local function FG(qW)
local VJ, ayb = qW.ClassName, axA[qW]
if ayb and VJ == 'ModuleScript' then
return Gg(ayb)
end
local ayc = axy[qW]

local function ayd(FH)
FH = ayT(FH)
local aye, FI, ayf = qW:GetFullName(), axw(FH, '[^:]+:(%d+): (.+)')
if not FI or not Wn then
return aye .. ':*: ' .. (ayf or FH)
end
FI = ayU(FI)
local bie = axz[qW]
local bif = Wn[bie]
local VK = FI - bif + 1
if VK < 0 then
VK = '?'
end
return aye .. ':' .. VK .. ': ' .. ayf
end
if VJ == 'LocalScript' or VJ == 'Script' then
local big, bih = Gi(ayc, function(bii)
return ai(bii, 2)
end)
if not big then
cA(ayd(bih), 0)
end
else
local FJ = {
Gi(ayc, function(bij)
return ai(bij, 2)
end)
}
local bik = Fx(FJ, 1)
if not bik then
local bil = Fx(FJ, 1)
cA(ayd(bil), 0)
end
axA[qW] = FJ
return Gg(FJ)
end
end

function g(bim)
local FK = VC[bim]

local function bin(bio, ...)
local VL = {
Gi(bio, function(bip)
return ai(bip, 2)
end, ...)
}
local biq = Fx(VL, 1)
if not biq then
cA(VL[1], 3)
end
return Gg(VL)
end
local bir = axv(Ge({}, {
__index = Fy,
__newindex = function(blN, bis, bit)
Fy[bis] = bit
end,
__len = function()
return #Fy
end,
__iter = function()
return cl, Fy
end
}))
local biu, biv = axv {
version = ayP,
envname = Wk,
shared = bir,
script = ayR,
require = Gh
}, FK

local function biw(db, ...)
local ayg, ayh, ayi = Wl(db), 'Attempted to call require with a non-ModuleScript', 'Attempted to call require with self'
if ayg == 'table' and hU[db] then
if db.ClassName ~= 'ModuleScript' then
cA(ayh, 2)
elseif db == FK then
cA(ayi, 2)
end
return FG(db)
elseif ayg == 'string' and wm(db, 1, 1) ~= '@' then
if #db == 0 then
cA('Attempted to call require with empty string', 2)
end
local mI = FK
if wm(db, 1, 1) == '/' then
mI = VI
elseif wm(db, 1, 2) == './' then
db = wm(db, 3)
end
local ayj
for mJ in bhs(db, '([^/]*)/?') do
local FL = mJ
if mJ == '..' then
FL = 'Parent'
end
if FL ~= '' then
local FM = mI:FindFirstChild(FL)
if not FM then
local ayk = mI.Parent
if ayk then
FM = ayk:FindFirstChild(FL)
end
end
if FM then
mI = FM
elseif mJ ~= ayj and mJ ~= 'init' and mJ ~= 'init.server' and mJ ~= 'init.client' then
cA('Virtual script path "' .. db .. '" not found', 2)
end
end
ayj = mJ
end
if mI.ClassName ~= 'ModuleScript' then
cA(ayh, 2)
elseif mI == FK then
cA(ayi, 2)
end
return FG(mI)
end
return bin(Gh, db, ...)
end
return biu, biv, biw
end
for _, bix in cl, axB do
bhw(FG, bix)
end
return FG(VI:GetChildren()[1])

end
local ayl = ayK()
ayl.NightMedia = aI
return ayl
