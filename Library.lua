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

local function ayv(ayw, FW, jY)
local jZ = "Rez/cache/night/" .. FW .. "/"
local db = { root = jZ, version = FW, icons = {} }
if jY.icons then
for _, ayx in ipairs(jY.icons.files) do
local VS = ayx[1]:match("^icons/([%w_%-]+)%.png$")
if VS then db.icons[VS] = true end
end
end
local FX, FY, FZ, VT = {}, {}, {}, {}
local function ayy(ayz)
local ka = ""
for VU in ayz:gmatch("([^/]+)/") do
ka = ka == "" and VU or ka .. "/" .. VU
if not VT[ka] then
if not isfolder(ka) then makefolder(ka) end
VT[ka] = true
end
end
end
local function VV(rc, wv)
if wv:sub(-5) == ".webm" then return rc:sub(1,4) == "\026\069\223\163" end
if wv:sub(-4) == ".png" then return rc:sub(1,8) == "\137PNG\r\n\26\n" end
if wv:sub(-4) == ".jpg" then return rc:sub(1,3) == "\255\216\255" end
return wv:sub(-5) == ".webp" and rc:sub(1,4) == "RIFF" and rc:sub(9,12) == "WEBP"
end
local VW, ww = {}, {}
local function VX(wx, Ga, VY)
if type(wx) ~= "string" or #wx ~= Ga.size then return false end
if type(crypt) == "table" and type(crypt.hash) == "function" then
local ayA, Gb = pcall(crypt.hash, wx, "sha256")
if ayA and type(Gb) == "string" and #Gb == 64 then
return Gb:lower() == Ga.hash
end
end
if VY then return VY(wx, true) == Ga.hash end
return true
end
local function ayB(VZ, ayC)
local Wa = {}
for Wb, Wc in ipairs(VZ.files) do
local Gc = jZ .. Wc[1]
if not isfile(Gc) then return false end
local wy = readfile(Gc)
if type(wy) ~= "string" or #wy ~= Wc[2] or not VV(wy,Gc) then return false end
Wa[Wb] = wy
if Wb % 32 == 0 then task.wait() end
end
return VX(table.concat(Wa), VZ, ayC)
end
local function ayD(ayE, mO, Wd)
local Gd = jZ .. ayE .. ".ready"
if isfile(Gd) and readfile(Gd) == mO.hash then
local ayF, ayG = pcall(ayB, mO, Wd)
if ayF and ayG then return true end
end
local Ge = game:HttpGet(ayw .. mO.file)
if not VX(Ge, mO, Wd) then return false end
local wz = 1
for ayH, We in ipairs(mO.files) do
local rd, Wf = jZ .. We[1], We[2]
local Gf = Ge:sub(wz, wz + Wf - 1)
if not VV(Gf, rd) then return false end
ayy(rd)
writefile(rd, Gf)
if not isfile(rd) or readfile(rd) ~= Gf then return false end
wz += Wf
if ayH % 32 == 0 then task.wait() end
end
if wz ~= #Ge + 1 then return false end
writefile(Gd, mO.hash)
return true
end
function db.fetch(cl, wA)
if not jY[cl] or type(isfile) ~= "function" or type(readfile) ~= "function"
or type(writefile) ~= "function" or type(makefolder) ~= "function" or type(isfolder) ~= "function"
or type(getcustomasset or getsynasset) ~= "function" then return false end
while FY[cl] do task.wait(.1) end
if VW[cl] or (FX[cl] and not wA) then return true end
if FZ[cl] and not wA then return false end
FY[cl] = true
local ayI, ayJ = pcall(ayD, cl, jY[cl], wA)
FY[cl] = nil
if ayI and ayJ then
FX[cl], FZ[cl] = true, nil
if wA then VW[cl] = true end
return true
end
FZ[cl], FX[cl] = true, nil
warn("[Rez Hub] Missing or damaged media pack: " .. cl)
return false
end
function db.preload(Wg, Wh, ayK)
assert(type(Wg) == "function")
local re, wB, Gg = 0, 0, {}
for ayL, ayM in pairs(jY) do
re += #ayM.files
table.insert(Gg,ayL)
end
table.sort(Gg)
for _,mP in ipairs(Gg) do
if ayK() then return false,mP end
Wh(wB,re,mP)
if not db.fetch(mP,Wg) then return false,mP end
wB += #jY[mP].files
Wh(wB,re,mP)
task.wait()
end
return wB == re and re > 0
end

function db.asset(hX, Gh)
if Gh then ww[hX] = nil end
if ww[hX] then return ww[hX] end
local Wi = (Gh and getsynasset) or getcustomasset or getsynasset
local wC = hX
if Gh and hX:sub(-5) == ".webm" and Wi == getcustomasset then

local Wj = hX:match("/videos/(scene%-%d+%.webm)$")
if Wj then
wC = jZ .. "videos/retry-" .. FW .. "-" .. Wj
local Wk = readfile(hX)
writefile(wC, Wk)
if readfile(wC) ~= Wk then return nil end
end
end
local wD = Wi(wC)
if type(wD) == "string" and wD ~= "" then ww[hX] = wD end
return wD
end
db.usePreview = {}
function db.preview(Wl)
local rf = jY["preview-" .. Wl]
if not rf or not db.fetch("preview-" .. Wl) then return nil end
local wE = tonumber(rf.files[1][1]:match("%-(%d+)%-%d+%.jpg$"))
local Wm = 8
if not wE or wE < 1 or math.ceil(wE/Wm) ~= #rf.files then return nil end

return {
frames=wE, fps=30, perPage=Wm, count=#rf.files,
page=function(ayN) return db.asset(jZ .. rf.files[ayN][1]) end
}
end
function db.path(ayO)
return jZ .. ayO
end
function db.series(ayP, ayQ, Wn)
for ayR = 1, ayQ do
if (Wn and Wn()) or not db.fetch(ayP .. "-" .. ayR) then return false end
task.wait()
end
return true
end
return db
end

local aJ = ayv("https://raw.githubusercontent.com/rezhubz/Library/main/assets/night/v4/", "05c09ec2d983", {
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
["preview-1"]={file="banners/preview-01.bin",size=4608123,hash="e5f45065d28931a42c3b088b2724a8554552b10825c7921a648f87f959e09d31",files={
{"videos/scene-1-360-01.jpg",101672},
{"videos/scene-1-360-02.jpg",101355},
{"videos/scene-1-360-03.jpg",100711},
{"videos/scene-1-360-04.jpg",100872},
{"videos/scene-1-360-05.jpg",100997},
{"videos/scene-1-360-06.jpg",100223},
{"videos/scene-1-360-07.jpg",100175},
{"videos/scene-1-360-08.jpg",101624},
{"videos/scene-1-360-09.jpg",101820},
{"videos/scene-1-360-10.jpg",101303},
{"videos/scene-1-360-11.jpg",101207},
{"videos/scene-1-360-12.jpg",101147},
{"videos/scene-1-360-13.jpg",101625},
{"videos/scene-1-360-14.jpg",100812},
{"videos/scene-1-360-15.jpg",100843},
{"videos/scene-1-360-16.jpg",102199},
{"videos/scene-1-360-17.jpg",101820},
{"videos/scene-1-360-18.jpg",102274},
{"videos/scene-1-360-19.jpg",101622},
{"videos/scene-1-360-20.jpg",101935},
{"videos/scene-1-360-21.jpg",102179},
{"videos/scene-1-360-22.jpg",103051},
{"videos/scene-1-360-23.jpg",104286},
{"videos/scene-1-360-24.jpg",104681},
{"videos/scene-1-360-25.jpg",103569},
{"videos/scene-1-360-26.jpg",102695},
{"videos/scene-1-360-27.jpg",102881},
{"videos/scene-1-360-28.jpg",102647},
{"videos/scene-1-360-29.jpg",101950},
{"videos/scene-1-360-30.jpg",101258},
{"videos/scene-1-360-31.jpg",102733},
{"videos/scene-1-360-32.jpg",101498},
{"videos/scene-1-360-33.jpg",102904},
{"videos/scene-1-360-34.jpg",102698},
{"videos/scene-1-360-35.jpg",103050},
{"videos/scene-1-360-36.jpg",102736},
{"videos/scene-1-360-37.jpg",102811},
{"videos/scene-1-360-38.jpg",103714},
{"videos/scene-1-360-39.jpg",104419},
{"videos/scene-1-360-40.jpg",103706},
{"videos/scene-1-360-41.jpg",103135},
{"videos/scene-1-360-42.jpg",103600},
{"videos/scene-1-360-43.jpg",104575},
{"videos/scene-1-360-44.jpg",105685},
{"videos/scene-1-360-45.jpg",105426}
}},
["video-2"]={file="banners/scene-02.webm",size=1048209,hash="623a4e539220215e51bb03240da7b1ca9c9e42c1396021e141f463b4051d341e",files={
{"videos/scene-2.webm",1048209}
}},
["preview-2"]={file="banners/preview-02.bin",size=3638922,hash="f4c54cd84f64e719b9e68a79b2dce1e8211ef7fd52b8431fbf5fb146f26e5b2d",files={
{"videos/scene-2-240-01.jpg",125175},
{"videos/scene-2-240-02.jpg",124608},
{"videos/scene-2-240-03.jpg",125134},
{"videos/scene-2-240-04.jpg",124680},
{"videos/scene-2-240-05.jpg",123629},
{"videos/scene-2-240-06.jpg",118384},
{"videos/scene-2-240-07.jpg",115011},
{"videos/scene-2-240-08.jpg",116025},
{"videos/scene-2-240-09.jpg",114641},
{"videos/scene-2-240-10.jpg",115666},
{"videos/scene-2-240-11.jpg",119472},
{"videos/scene-2-240-12.jpg",124086},
{"videos/scene-2-240-13.jpg",125109},
{"videos/scene-2-240-14.jpg",125671},
{"videos/scene-2-240-15.jpg",125011},
{"videos/scene-2-240-16.jpg",126965},
{"videos/scene-2-240-17.jpg",126286},
{"videos/scene-2-240-18.jpg",125466},
{"videos/scene-2-240-19.jpg",124686},
{"videos/scene-2-240-20.jpg",121142},
{"videos/scene-2-240-21.jpg",115981},
{"videos/scene-2-240-22.jpg",113500},
{"videos/scene-2-240-23.jpg",114862},
{"videos/scene-2-240-24.jpg",115583},
{"videos/scene-2-240-25.jpg",114957},
{"videos/scene-2-240-26.jpg",122877},
{"videos/scene-2-240-27.jpg",123630},
{"videos/scene-2-240-28.jpg",124224},
{"videos/scene-2-240-29.jpg",123586},
{"videos/scene-2-240-30.jpg",122875}
}},
["video-3"]={file="banners/scene-03.webm",size=678412,hash="4f3bdf27f272ab3c8b2bc1fef4757a5f7afb91315271c174e29b6bf674726359",files={
{"videos/scene-3.webm",678412}
}},
["preview-3"]={file="banners/preview-03.bin",size=2077026,hash="6f2a4338b5ecb445775958330c13a9a771cf076b6a55fdc69e61815ccacc846e",files={
{"videos/scene-3-138-01.jpg",128808},
{"videos/scene-3-138-02.jpg",128946},
{"videos/scene-3-138-03.jpg",126767},
{"videos/scene-3-138-04.jpg",125229},
{"videos/scene-3-138-05.jpg",112433},
{"videos/scene-3-138-06.jpg",102908},
{"videos/scene-3-138-07.jpg",103399},
{"videos/scene-3-138-08.jpg",103184},
{"videos/scene-3-138-09.jpg",109657},
{"videos/scene-3-138-10.jpg",120811},
{"videos/scene-3-138-11.jpg",125343},
{"videos/scene-3-138-12.jpg",127537},
{"videos/scene-3-138-13.jpg",127130},
{"videos/scene-3-138-14.jpg",125654},
{"videos/scene-3-138-15.jpg",127170},
{"videos/scene-3-138-16.jpg",127406},
{"videos/scene-3-138-17.jpg",117383},
{"videos/scene-3-138-18.jpg",37261}
}},
["video-4"]={file="banners/scene-04.webm",size=1018909,hash="589062deffd9f65f52a772de6d823980933e2953500d714495af507d7d6a1945",files={
{"videos/scene-4.webm",1018909}
}},
["preview-4"]={file="banners/preview-04.bin",size=2079850,hash="d5e03deb07b09860266ab962ed9922d525b53111c1b806db6cad3cb8156626fc",files={
{"videos/scene-4-240-01.jpg",65695},
{"videos/scene-4-240-02.jpg",68308},
{"videos/scene-4-240-03.jpg",70565},
{"videos/scene-4-240-04.jpg",71601},
{"videos/scene-4-240-05.jpg",71853},
{"videos/scene-4-240-06.jpg",70194},
{"videos/scene-4-240-07.jpg",68168},
{"videos/scene-4-240-08.jpg",69086},
{"videos/scene-4-240-09.jpg",70357},
{"videos/scene-4-240-10.jpg",69935},
{"videos/scene-4-240-11.jpg",70227},
{"videos/scene-4-240-12.jpg",70368},
{"videos/scene-4-240-13.jpg",68733},
{"videos/scene-4-240-14.jpg",66406},
{"videos/scene-4-240-15.jpg",65763},
{"videos/scene-4-240-16.jpg",71201},
{"videos/scene-4-240-17.jpg",71925},
{"videos/scene-4-240-18.jpg",71646},
{"videos/scene-4-240-19.jpg",72029},
{"videos/scene-4-240-20.jpg",71866},
{"videos/scene-4-240-21.jpg",69315},
{"videos/scene-4-240-22.jpg",68711},
{"videos/scene-4-240-23.jpg",70889},
{"videos/scene-4-240-24.jpg",71197},
{"videos/scene-4-240-25.jpg",69968},
{"videos/scene-4-240-26.jpg",69695},
{"videos/scene-4-240-27.jpg",68191},
{"videos/scene-4-240-28.jpg",66413},
{"videos/scene-4-240-29.jpg",65293},
{"videos/scene-4-240-30.jpg",64252}
}},
["posters"]={file="banners/posters.bin",size=129866,hash="b95a0ad4ec83a0f8e5dbf9a46646b8be60d74888c40c008c651e21d7816f5095",files={
{"videos/scene-1.jpg",31956},
{"videos/scene-2.jpg",40243},
{"videos/scene-3.jpg",37564},
{"videos/scene-4.jpg",20103}
}}
})
aJ.fetch("icons")
local function ayS()













local rg = debug
if type(rg) ~= "table" or type(rg.traceback) ~= "function" then
local ayT, Wo = pcall(function()
return type(getrenv) == "function" and getrenv()
end)
rg = ayT and type(Wo) == "table" and Wo.debug
end
local Wp = type(rg) == "table" and rg.traceback
local function ai(Gi, ayU)
if type(Wp) == "function" then
return Wp(Gi, (ayU or 1) + 1)
end
return Gi == nil and "" or tostring(Gi)
end


local g
local ayV, ayW, ayX, Wq, Gj, Gk, Gl, cC, cm, Gm, Gn, ayY, ayZ, Wr, Go, aza, Gp, azb, azc, Ws, Wt = {




function()
local biI, azd, dL = g(1)
return (function(...)
local function kb(rh)
local Gq = typeof(rh)
if Gq == 'function' and (clonefunc or clonefunction) then
return (clonefunc or clonefunction)(rh), true
elseif Gq == 'Instance' and (cloneref or clonereference) then
return (cloneref or clonereference)(rh), true
elseif Gq == 'table' then
local function wF(hY, aze)
local mQ, Gr, hZ = aze or {}, (typeof(hY))
if Gr == 'table' then
if mQ[hY] then
hZ = mQ[hY]
else
hZ = {}
mQ[hY] = hZ
for azf, azg in next, hY, nil do
hZ[wF(azf, mQ)] = wF(azg, mQ)
end
(setrawmetatable or setmetatable)(hZ, wF((getrawmetatable or getmetatable)(hY), mQ))
end
elseif Gr == 'Instance' or Gr == 'function' then
hZ = kb(hY)
else
hZ = hY
end
return hZ
end
return wF(rh), true
else
return rh, false
end
end
local biJ, azh, azi, Wu, wG, ia = kb(game:GetService'MarketplaceService'), kb(game:GetService'TweenService'), kb(game:GetService'Workspace').CurrentCamera, kb(game:GetService'UserInputService'), kb(game:GetService'GuiService'), azd
local ri, e, azj, Wv, Gs, Ww, eA, wH = ia.Components, dL(ia.Modules.Creator), dL(ia.Elements), dL(ia.Modules.Acrylic), dL(ia.Modules.Icons), dL(ia.Themes), dL(ia.Modules.Layout), dL(ia.Packages.Signal)
local Wx, Gt, dM = dL(ri.Notification), shared or _G or (getgenv and getgenv()) or getfenv(1), e.New
local mR = dM('ScreenGui', {Name = 'Fluent Renewed Base GUI'})
mR.Parent = (function()
local kc, eB = pcall(function()
return (gethui or get_hidden_ui)()
end)
if kc and eB then
return eB
end
kc, eB = pcall(function()
local Wy = game:GetService'CoreGui'
Wy:GetFullName()
return Wy
end)
if kc and eB then
return eB
end
kc, eB = pcall(function()
return (game:IsLoaded() or game.Loaded:Wait() or true) and game:GetService'Players'.LocalPlayer:WaitForChild('PlayerGui', 10)
end)
if kc and eB then
return eB
end
kc, eB = pcall(function()
local Wz = game:GetService'StarterGui'
Wz:GetFullName()
return Wz
end)
if kc and eB then
return eB
end
return error([[Seriously bad engine. Can't find a place to store the GUI. Robust code can't help this much incompetence.]], 0)
end)()
Gt.FluentRenewed = Gt.FluentRenewed or {}
Wx:Init(mR)
local h = {
Version = '1.0.5',
OpenFrames = {},
Options = {},
Themes = Ww.Names,
OnUnload = wH.new(),
PostUnload = wH.new(),
ThemeChanged = wH.new(),
LanguageChanged = e.Locale.Changed,
CreatedWindow = nil,
WindowFrame = nil,
UIContainer = mR.Parent,
Utilities = {Themes = Ww, Shared = Gt, Creator = e, Icons = Gs, Layout = eA},
IsMobile = eA.IsMobile,
Connections = e.Signals,
Unloaded = false,
Loaded = true,
Theme = 'Dark',
VerifiedTick = true,
IntroPlaying = false,
IntroFinished = wH.new(),
DialogOpen = false,
UseAcrylic = false,
Acrylic = false,
Transparency = true,
MinimizeKey = Enum.KeyCode.LeftControl,
GUI = mR
}

function h:SafeCallback(Gu, ...)
if typeof(Gu) ~= 'function' then
error(ai(`Library:SafeCallback expects type 'function' at Argument #1, got '{typeof(Gu)}'`, 2), 2)
end
task.spawn(function(...)
local azk, wI = pcall(Gu, ...)
if not azk then
local biK, WA = wI:find':%d+: '
task.defer(error, ai(wI, 2))
h:Notify {
Title = e.Translate('InterfaceTitle'),
Content = e.Translate('CallbackError'),
SubContent = (typeof(WA) == 'number' and {(wI:sub(WA + 1))} or {wI})[1],
Duration = 5
}
end
end, ...)
end

function h.Utilities:Resize(azl, azm)
local azn, azo, WB = azl / 1920, azm / 1080, azi.ViewportSize
return WB.X * azn, WB.Y * azo
end

function h.Utilities:Truncate(WC, WD, azp)
local wJ = 10 ^ (typeof(WD) == 'number' and math.max(WD, 0) or 0)
if azp then
return math.round(WC * wJ) // 1 / wJ
else
return WC * wJ // 1 / wJ
end
end

function h.Utilities:Round(azq, azr)
return h.Utilities:Truncate(azq, azr, true)
end

function h.Utilities:GetIcon(mS)
if typeof(mS) ~= 'string' or mS == '' or mS == 'SetIcon' then
return nil
end
local WE, azs = e.GetCustomIconAsset(mS)
if WE then
return {Image = WE, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = azs}
end
local wK = Gs[mS] or Gs[mS:lower()]
if typeof(wK) == 'table' and wK.Custom then
local azt, azu = e.GetCustomIconAsset(wK.Custom)
return {Image = azt or '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = azu}
end
return wK
end

function h.Utilities:Prettify(kd)
if typeof(kd) == 'EnumItem' then
return ({kd.Name:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(kd) == 'string' then
return ({kd:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(kd) == 'number' then
return h.Utilities:Round(kd, 2)
else
return tostring(kd)
end
end

function h.Utilities:Clone(azv)
return kb(azv)
end

function h.Utilities:IsMobile()
return eA.CheckIsMobile()
end

function h.Utilities:GetOS()
local rj = 'Unknown'
if wG:IsTenFootInterface() then
local WF = Wu:GetStringForKeyCode(Enum.KeyCode.ButtonL2)
rj = WF == 'ButtonLT' and 'Xbox' or (WF == 'ButtonL2' and 'PlayStation' or 'Console')
elseif wG.IsWindows then
rj = 'Windows'
elseif version():find'^0.' == 1 then
rj = 'macOS'
elseif version():find'^2.' == 1 then
rj = Wu.VREnabled and 'MetaHorizon' or 'Mobile'
end
return rj
end
local bd = {}
bd.__index = bd
bd.__namecall = function(_, azw, ...)
return bd[azw](...)
end
for _, eC in next, azj do
bd[`Create{eC.__type}`] = function(Gv, azx, azy)
eC.Container = Gv.Container
eC.Type = Gv.Type
eC.ScrollFrame = Gv.ScrollFrame
eC.Library = h
return eC:New(azx, azy)
end
bd[`Add{eC.__type}`] = bd[`Create{eC.__type}`]
bd[eC.__type] = bd[`Create{eC.__type}`]
if eC.__type == 'Banner' then
bd.CreateImageCard = bd.CreateBanner
bd.AddImageCard = bd.CreateBanner
bd.ImageCard = bd.CreateBanner
bd.CreateBannerV4 = function(azz, azA)
return h:BuildBannerV4(azz, azA)
end
bd.AddBannerV4 = bd.CreateBannerV4
bd.BannerV4 = bd.CreateBannerV4
end
end
h.Elements = bd
do






local azB = game:GetService("Players")
local dN = game:GetService("RunService")
local WG = game:GetService("GuiService")
local WH = game:GetService("TextService")

local gm, dO, fo, gn = Color3.fromRGB, Vector2.new, UDim2.fromOffset, UDim2.fromScale
local ib, mT, bx, ic, wL, WI = math.clamp, math.min, math.max, math.floor, math.round, math.abs
local ke, dc, kf, azC, Gw, azD = math.sin, math.cos, math.exp, math.deg, math.rad, math.atan2
local Gx, eD = gm(0,0,0), gm(255,255,255)
local wM, mU, azE = gm(178,190,206), gm(234,241,250), gm(150,160,174)
local azF, rk, mV, WJ = gm(52,57,66), gm(150,205,255), gm(255,208,137), gm(255,149,57)
local Gy = Enum.Font.GothamBlack


local azG, azH, azI, azJ = 3.6, .5, 1, 2.25
local id, ie, Gz = .64, .068, .048
local azK, GA = 1, .5

local fp, WK = nil, 0

local function mW(wN,azL,azM,azN) return if type(wN)=="number" and wN==wN then ib(wN,azM,azN) else azL end
local function fq(azO) return ib(azO,0,1) end
local function aU(rl) rl=fq(rl); return rl*rl*(3-2*rl) end
local function go(azP) return 1-(1-fq(azP))^4 end
local function WL(rm) rm=fq(rm); return if rm<.5 then 4*rm^3 else 1-(2-2*rm)^3/2 end
local function kg(azQ) return (ke(azQ*129.47+43.2)*43758.5453)%1 end

local function cD(azR,azS,azT)
local GB=Instance.new(azR)
for azU,azV in azT do GB[azU]=azV end
GB.Parent=azS
return GB
end
local function by(azW,azX,azY,WM)
return cD("Frame",azW,{
Name=azX, BorderSizePixel=0, BackgroundColor3=WM or Gx,
BackgroundTransparency=if WM then 0 else 1, ZIndex=azY,
AnchorPoint=dO(.5,.5), Position=gn(.5,.5),
})
end
local WN=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.5,0), NumberSequenceKeypoint.new(1,1),
})
local WO=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.32,.88),
NumberSequenceKeypoint.new(.5,.12), NumberSequenceKeypoint.new(.68,.88),
NumberSequenceKeypoint.new(1,1),
})
local WP=NumberSequence.new(1,0)
local azZ=NumberSequence.new(.92,0)
local aAa=ColorSequence.new({
ColorSequenceKeypoint.new(0,wM), ColorSequenceKeypoint.new(.32,wM),
ColorSequenceKeypoint.new(.5,eD), ColorSequenceKeypoint.new(.68,wM), ColorSequenceKeypoint.new(1,wM),
})
local function eE(aAb,aAc,aAd,aAe,WQ)
local GC=by(aAb,aAc,aAd,aAe)
if WQ then GC.Rotation=WQ end
cD("UIGradient",GC,{Transparency=WN})
return GC
end
local function GD(aAf,aAg,aAh,aAi,aAj)
return cD("TextLabel",aAf,{
Name=aAg, Text="", Font=aAh, TextColor3=aAi, TextXAlignment=aAj,
BackgroundTransparency=1, BorderSizePixel=0, TextTruncate=Enum.TextTruncate.AtEnd, ZIndex=2,
})
end

local function bX(mX,aAk,aAl,aAm,aAn,WR)
if not mX then return end
mX.Visible=WR>.004
if mX.Visible then
mX.BackgroundTransparency=1-fq(WR)
mX.Position=UDim2.new(.5,aAk,.5,aAl)
mX.Size=fo(bx(1,aAm),bx(1,aAn))
end
end
local function GE(GF,aAo)
local WS=0
for aAp,WT in GF.glyphs do
WS+=(if WT.label then WT.w else GF.px*.5)+(if aAp>1 then GF.px*aAo else 0)
end
return WS
end


local function WU(bY)
local rn=bY.camRef
if not rn then return end
pcall(function()
if bY.camAppliedCF and bY.camWrittenCF then
local wO=rn.CFrame
if (wO.Position-bY.camWrittenCF.Position).Magnitude<1e-3
and wO.LookVector:Dot(bY.camWrittenCF.LookVector)>.9999
and wO.RightVector:Dot(bY.camWrittenCF.RightVector)>.9999 then
rn.CFrame=wO*bY.camAppliedCF:Inverse()
end
end
if bY.camAppliedFov~=0 and bY.camWrittenFov and WI(rn.FieldOfView-bY.camWrittenFov)<1e-3 then
rn.FieldOfView-=bY.camAppliedFov
end
end)
bY.camAppliedCF=nil
bY.camWrittenCF=nil
bY.camAppliedFov=0
bY.camWrittenFov=nil
bY.camRef=nil
end
local function aAq(aK)
if aK.reduced or not aK.cameraShake or aK.shake<=0 or aK.camBound then return end
local aAr,WV=pcall(function() return game:GetService("Workspace") end)
if not aAr or not WV or not dN.BindToRenderStep or type(CFrame)=="nil" then return end
local GG,GH="RezHorizon_Pre_"..aK.id,"RezHorizon_Post_"..aK.id
local aAs=pcall(function()
local aAt=if Enum.RenderPriority and Enum.RenderPriority.First then Enum.RenderPriority.First.Value else 0
local aAu=if Enum.RenderPriority and Enum.RenderPriority.Camera then Enum.RenderPriority.Camera.Value else 200
dN:BindToRenderStep(GG,aAt,function()
WU(aK)
end)
dN:BindToRenderStep(GH,aAu+50,function()
if aK.done or aK.reduced or not aK.camGoalCF then return end
local kh=WV.CurrentCamera
if not kh then return end
kh.CFrame=kh.CFrame*aK.camGoalCF
aK.camAppliedCF=aK.camGoalCF
aK.camWrittenCF=kh.CFrame
if aK.camGoalFov~=0 then
kh.FieldOfView+=aK.camGoalFov
aK.camAppliedFov=aK.camGoalFov
aK.camWrittenFov=kh.FieldOfView
end
aK.camRef=kh
end)
end)
if aAs then
aK.camBound=true
aK.camPre=GG
aK.camPost=GH
else
pcall(dN.UnbindFromRenderStep,dN,GG)
pcall(dN.UnbindFromRenderStep,dN,GH)
end
end
local function WW(ki)
WU(ki)
if ki.camBound then
ki.camBound=false
pcall(dN.UnbindFromRenderStep,dN,ki.camPre)
pcall(dN.UnbindFromRenderStep,dN,ki.camPost)
end
ki.camGoalCF=nil
ki.camGoalFov=0
end

local function aAv(ap)
local bZ=by(ap.stage,"SlashLayer",7)
bZ.Size=gn(1,1)
bZ.Visible=false
ap.slashLayer=bZ
if ap.reduced then return end
ap.slashHeat=by(bZ,"SlashHeat",1,WJ)
cD("UIGradient",ap.slashHeat,{Rotation=90,Transparency=WO})
ap.slashPlasma=by(bZ,"SlashPlasma",2,rk)
cD("UIGradient",ap.slashPlasma,{Rotation=90,Transparency=WO})
ap.slashMolten=by(bZ,"SlashMolten",3,mV)
cD("UIGradient",ap.slashMolten,{Transparency=WP})
ap.slashCore=by(bZ,"SlashCore",4,eD)
ap.shockTop=eE(bZ,"ShockTop",5,rk)
ap.shockBottom=eE(bZ,"ShockBottom",5,rk)
ap.tipPoint=eE(bZ,"TipPoint",6,eD,-54)
ap.tipGlare=eE(bZ,"TipGlare",6,eD,17)
ap.impactA=eE(bZ,"ImpactCrossA",7,mV,-62)
ap.impactB=eE(bZ,"ImpactCrossB",7,eD,22)
ap.impactH=eE(bZ,"ImpactStar",7,eD,0)
ap.impactFlash=by(bZ,"ImpactFlash",9,eD)
ap.impactFlash.Size=UDim2.new(1.4,96,1.4,96)
ap.impactFlash.Visible=false
if ap.lite then return end
ap.detail=by(bZ,"Filings",8)
ap.detail.Size=gn(1,1)
ap.echoes={}
for ro=1,6 do
local WX=eE(ap.detail,"Wake"..ro,1,if ro%2==0 then rk else mV)
WX.Rotation=(if ro%2==0 then 1 else -1)*(.35+ro*.34)
ap.echoes[ro]=WX
end
ap.sparks={}
for bM=1,36 do
local WY=kg(bM)
local aAw=if bM%2==0 then 1 else -1
local wP=bM<=16
local GI=if wP then .5+(WY-.5)*.14 else .06+WY*.88
local aAx=if bM%5==0 then eD elseif bM%4==0 then mU elseif bM%3==0 then WJ else mV
local GJ=by(ap.detail,"Spark"..bM,3,aAx)
if bM%3==0 then cD("UIGradient",GJ,{Transparency=azZ}) end
GJ.Visible=false
local WZ=GI*ie*2+(if GI>.5 then Gz else 0)
if wP then WZ=ie+kg(bM+19)*.025 end
ap.sparks[bM]={
ray=GJ, origin=GI, born=WZ,
life=.30+kg(bM+87)*.52,
dx=(if wP then (kg(bM+188)-.22)*.95 else (kg(bM+188)-.15)*.72),
dy=aAw*(.04+kg(bM+157)^2*(if wP then .46 else .30)),
len=.014+kg(bM+81)^2*.11+(if bM%4==0 then .085 else 0),
weight=if bM%5==0 then .0055 else .0028,
}
end
end

local function Xa(af)
local Xb=af.viewport.AbsoluteSize
local mY,mZ=bx(Xb.X,1),bx(Xb.Y,1)

local Xc=0
for aAy,aAz in af.glyphs do Xc+=(aAz.w100 or 50)+(if aAy>1 then 15 else 0) end
local rp=ic(ib(mT(mY*.088,mZ*.17,mY*.84*100/bx(Xc,1)),16,112))
af.w,af.h,af.px=mY,mZ,rp
for _,na in af.glyphs do
if na.label then
na.w=WH:GetTextSize(na.char,rp,Gy,dO(1e4,1e4)).X
na.label.TextSize=rp
na.label.Size=fo(na.w,ic(rp*1.3))
end
end
af.wordW=GE(af,.15)
af.clipMax=ic(rp*1.6)

local Xd=mZ<300 or mY<420
local GK=if Xd then 13 else ib(ic(mZ*.02),14,16)
local wQ=GK+6
local wR=ic(ib(mT(mY-32,bx(af.wordW*.8,220)),60,460))
local Xe=ic(ib(mZ*.045,14,40))
local Xf=wQ+10
af.lift=ic((Xe+Xf)*.5)
af.cy=-af.lift
af.hudY=af.cy+af.clipMax*.5+Xe
af.barW=wR
af.line=if Xd then 1 else 2
af.hud.Size=fo(wR,Xf)
af.status.TextSize=GK
af.status.Size=fo(wR-60,wQ)
af.status.Position=fo(0,0)
af.pct.TextSize=GK
af.pct.Size=fo(56,wQ)
af.pct.Position=fo(wR-56,0)
af.track.Position=UDim2.new(.5,0,0,wQ+8)


af.span=math.ceil(mY*1.36+96)
af.travel=mZ*.5+af.lift+56
af.top.Size=UDim2.new(1.36,96,.78,af.cy+120)
af.bottom.Size=UDim2.new(1.36,96,.78,-af.cy+120)
end

local function GL(kj)
if kj.shaking then
kj.stage.Position=gn(.5,.5)
kj.stage.Rotation=0
kj.stageScale.Scale=1
kj.shaking=false
end
kj.camGoalCF=nil
kj.camGoalFov=0
end

local function aAA(bo,nb)
if bo.reduced or bo.shake<=0 or nb<.48 then GL(bo); return end
local kk=bo.shake*(if bo.lite then .55 else 1)
local cE=nb-(id+ie)
if cE<0 then

local wS=aU((nb-.48)/(id+ie-.48))
local Xg=wS*wS*2.4*kk
bo.stage.Position=UDim2.new(.5,wL(Xg*ke(148*nb)),.5,wL(Xg*dc(173*nb)))
bo.stage.Rotation=.28*wS*kk*ke(110*nb)
bo.stageScale.Scale=1+.012*wS*kk
bo.camGoalCF=nil
bo.camGoalFov=0
bo.shaking=true
return
end
if cE>.96 then GL(bo); return end

local cF=cE-.115
local ig=kk*kf(-6.8*cE)
local ih=if cF<0 then 0 else kk*.68*kf(-7.8*cF)
local Xh=mT(bo.w*.026,28)
local aAB=Xh*(ig*dc(68*cE)-ih*dc(88*cF))
local aAC=Xh*(ig*.82*ke(89*cE-.7)+ih*.78*dc(64*cF))
local aAD=2.8*(ig*dc(44*cE)-ih*.85*dc(54*cF))
local aAE=1+kk*(.048*kf(-11*cE)+(if cF<0 then 0 else .024*kf(-12*cF)))
bo.stage.Position=UDim2.new(.5,wL(aAB),.5,wL(aAC))
bo.stage.Rotation=aAD
bo.stageScale.Scale=aAE
bo.shaking=true
if bo.camBound then
local aAF=Gw(2.6*(ig*dc(38*cE)-ih*.9*dc(48*cF)))
local aAG=Gw(1.4*(ig*ke(54*cE-.5)+ih*.8*dc(42*cF)))
local aAH=Gw(1.1*(ig*dc(62*cE+.4)-ih*.7*ke(51*cF)))
local aAI=.24*(ig*dc(68*cE)-ih*dc(88*cF))
local aAJ=.18*(ig*ke(89*cE)+ih*dc(64*cF))
bo.camGoalCF=CFrame.new(aAI,aAJ,0)*CFrame.Angles(aAG,aAH,aAF)
bo.camGoalFov=kk*(5.2*kf(-9.5*cE)+(if cF<0 then 0 else 2.6*kf(-10.5*cF)))
end
end

local function aAK(ar,aAL)
local gp=aAL-id
local Xi=not ar.reduced and gp>=0 and gp<1.12
ar.slashLayer.Visible=Xi
if not Xi then return end
local dd,GM,fr=ar.cy,ar.px,ar.span
local de=gp-ie

local Xj=fq((gp-ib(de,0,Gz))/(2*ie))
local nc=fr*Xj
local GN=nc-fr*.5
local GO=(nc-fr)*.5
local fs=bx(2,GM*.065)
local nd=if de<0 then 0 else (1-fq(de/.36))^3
local Xk=1-aU((gp-.20)/.36)
local Xl=mT(nc,fr*.74)
local wT=1-aU((gp-.18)/.24)
local wU=bx(ar.wordW,ar.w*.42)

bX(ar.slashHeat,GO,dd,nc,GM*(.58+1.65*nd),Xk*.92)
bX(ar.slashPlasma,GO,dd,nc,fs*(4.2+8.8*nd),wT*.95)
bX(ar.slashMolten,GN-Xl*.5,dd,Xl,fs*(2.6+4.2*nd),wT)
bX(ar.slashCore,GO,dd,nc,fs*(1.1*Xk+3.1*nd),1-aU((gp-.24)/.36))
bX(ar.tipPoint,GN,dd,wU*(.28+.48*nd),fs*.62,wT)
bX(ar.tipGlare,GN,dd,wU*(.54+.22*nd),fs*.36,wT)


local ii=if de<0 then 0 else (1-fq(de/.28))^2.5
bX(ar.impactA,0,dd,wU*(.85+.55*(1-ii)),fs*(.55+.75*ii),ii)
bX(ar.impactB,0,dd,wU*(.62+.42*(1-ii)),fs*(.40+.55*ii),ii*.92)
bX(ar.impactH,0,dd,fr*(.55+.45*go(de/.12)),fs*(1.6+2.8*ii),ii*.95)
local Xm=if de>=0 and de<.095 then .28*(1-fq(de/.095))^2 else 0
ar.impactFlash.Visible=Xm>.004
if ar.impactFlash.Visible then ar.impactFlash.BackgroundTransparency=1-Xm end


local GP=if de<0 then 0 else go(de/.44)
local Xn=if de<0 then 0 else (1-aU(de/.44))*.88
local Xo=GM*.22+ar.travel*.92*GP
bX(ar.shockTop,0,dd-Xo,fr,bx(1,fs*(.9-.6*GP)),Xn)
bX(ar.shockBottom,0,dd+Xo,fr,bx(1,fs*(.9-.6*GP)),Xn)

if ar.lite or not ar.detail then return end
local kl=mT(ar.wordW*1.15,ar.w*.62)
for ne,aAM in ar.echoes do
local rq=fq((gp-ne*.012)/(.26+ne*.034))
local aAN=4*rq*(1-rq)
local aAO=(Xj-.5)*fr-kl*(1-rq)*(.34+.08*ne)
local aAP=dd+(if ne%2==0 then 1 else -1)*kl*.006*ne*(.24+1.55*rq)
bX(aAM,aAO,aAP,fr*(.42+ne*.06)*(1-rq),bx(1,kl*.0032),aAN*.95)
end
for _,ft in ar.sparks do
local eF=fq((gp-ft.born)/ft.life)
local nf=ft.ray
nf.Visible=eF>0 and eF<1
if nf.Visible then
local Xp=1-(1-eF)^2
local aAQ=ft.dx*(1-eF)
local aAR=ft.dy*(1-eF)+.11*eF
local aAS=(ft.origin-.5)*fr+kl*ft.dx*Xp
local aAT=dd+kl*(ft.dy*Xp+.11*eF*eF)
nf.Rotation=azC(azD(aAR,aAQ))
nf.Position=UDim2.new(.5,aAS,.5,aAT)
nf.Size=fo(bx(2,kl*ft.len*(1-eF)^1.8),bx(1,kl*ft.weight*(1-.5*eF)))
nf.BackgroundTransparency=.04+.96*aU((eF-.10)/.90)
end
end
end

local function Xq(F,Xr)
local fu=Xr-F.start
local aE=if F.finaleAt then Xr-F.finaleAt else -1
local wV,gq=F.px,F.cy
local ng,wW,rr,gr,GQ,wX,GR
if F.reduced then
ng,wW,rr=1,0,.15
gr=aU((fu-.2)/.6)*(1-aU(aE/GA))
GQ=0
wX=aU(aE/GA)
F.seam.Visible=false
F.glow.Visible=false
F.edgeTop.Visible=false
F.edgeBottom.Visible=false
F.top.Position=UDim2.new(.5,0,.5,gq)
F.bottom.Position=UDim2.new(.5,0,.5,gq-1)
else

local aAU=go((fu-.6)/1)
ng=WL((fu-1.35)/1.1)
wW=WL((aE-.10)/.58)
local rs=aU((aE-.44)/.20)
local Xs=go((aE-id)/.14)
local Xt=go((aE-(id+ie+Gz+.006))/.11)
local Xu=go((aE-.835)/1.18)
rr=.55-.40*go((fu-1.5)/1.6)-.08*aU((aE-.10)/.54)
local Xv=aU((fu-2.4)/.6)
local Xw=aU(aE/.30)
gr=Xv*(1-Xw)
GQ=8*(1-Xv)+6*Xw
wX=0


local aAV=aU((fu-.6)/.3)*(1-aU(ng/.6))
local aAW=rs*(1-aU((aE-.72)/.18))
local Xx=bx(aAV,aAW)
local GS=F.wordW*1.25
local Xy=if aE<.44 then GS*aAU
else GS*(1.15-.37*rs)+(F.span-GS*.78)*Xs
local aAX=2+2.6*rs*(1-aU((aE-.61)/.04))
bX(F.seam,0,gq,Xy,aAX,Xx)
bX(F.glow,0,gq,Xy*.9,wV*(.30+.85*rs),Xx*(.30+.58*rs))

local aAY=F.clipMax*ng*(1-wW)
local GT=Xt*12+Xu*F.travel
local Xz=F.wordW*(.05*Xt+.095*Xu)
local aAZ=aU(ng/.2)*(1-aU((fu-2.4)/.9))
local aBa=aU((aE-.10)/.24)*(1-aU((aE-1.65)/.45))
local XA=bx(aAZ,aBa)*.95
local XB=F.wordW*1.4+(F.span-F.wordW*1.4)*Xs
local XC=bx(aAY*.5,GT)
local XD=if aE>=id then bx(1,3.4*(1-aU((aE-.80)/.46))) else 1
local XE=if aE>=id+ie and aE<.92 then eD
elseif aE>=.92 and aE<1.26 then mV
else mU
F.edgeTop.BackgroundColor3=XE
F.edgeBottom.BackgroundColor3=XE
bX(F.edgeTop,Xz,gq-XC,XB,XD,XA)
bX(F.edgeBottom,-Xz,gq+XC,XB,XD,XA)
F.top.Position=UDim2.new(.5,0,.5,gq-GT)
F.bottom.Position=UDim2.new(.5,0,.5,gq-1+GT)

local GU=if aE>=0 then aE/.50 else (fu-2.7)/1.4
if GU>=0 and GU<=1 then GR=(GU*1.4-.7)*GE(F,rr) end
end

local XF=F.clipMax*ng*(1-wW)
F.clip.Visible=XF>.5
F.clip.Size=UDim2.new(1,0,0,XF)
F.clip.Position=UDim2.new(.5,0,.5,gq)
local rt=-GE(F,rr)*.5
for aBb,ru in F.glyphs do
if aBb>1 then rt+=wV*rr end
local GV=ru.label
if GV then
local XG=if F.reduced then 1 else go((fu-1.55-ru.order*.07)/.9)
GV.Position=UDim2.new(.5,rt,.5,(1-XG)*wV*.6)
GV.TextTransparency=1-(if F.reduced then gr else XG)
ru.sheen.Offset=dO(if GR then (GR-rt)/ru.w-.5 else -2,0)
rt+=ru.w
else
rt+=wV*.5
end
end

F.hud.Visible=gr>.004
if F.hud.Visible then
F.hud.Position=UDim2.new(.5,0,.5,F.hudY+GQ)
F.status.TextTransparency=1-gr
F.pct.TextTransparency=1-gr
F.track.BackgroundTransparency=1-gr
F.fill.BackgroundTransparency=1-gr
F.tip.BackgroundTransparency=1-gr
F.track.Size=fo(F.barW*(if F.reduced then 1 else go((fu-2.4)/.9)),F.line)
end
F.top.BackgroundTransparency=wX
F.bottom.BackgroundTransparency=wX
aAA(F,aE)
aAK(F,aE)
end

local function gs(ca,nh,aBc)
if ca.done then return end
ca.done=true
ca.reason=nh
if fp==ca then
fp=nil
h.IntroPlaying=false
end
WW(ca)
if ca.timeout then pcall(task.cancel,ca.timeout); ca.timeout=nil end
for _,aBd in ca.connections do aBd:Disconnect() end
table.clear(ca.connections)
if ca.gui and not aBc then ca.gui:Destroy() end
local XH=ca.callback
ca.callback=nil
ca.event:Fire(nh)
if h.IntroFinished then h.IntroFinished:Fire(nh) end
task.defer(function() ca.event:Destroy() end)
if XH and nh~="Cancelled" and nh~="Replaced" then task.defer(XH,nh) end
end

local function aBe(N,aBf)
local XI=ib(bx(aBf or 0,0),0,.05)
N.clock+=XI
local rv=N.clock
N.value+=(N.target-N.value)*(1-kf(-XI*(if N.reduced then 30 else 6)))
if WI(N.target-N.value)<.001 then N.value=N.target end
if N.ready and not N.finaleAt then
if N.skipped then
N.finaleAt=rv
elseif rv-N.start>=N.minimum and N.value>=N.target then
N.finaleAt=rv+(if N.result=="Timeout" then azI elseif N.reduced then 0 else azH)
end
end
local XJ=if N.finaleAt then rv-N.finaleAt else -1
if N.sound and not N.soundPlayed and not N.reduced and XJ>=id then
N.soundPlayed=true
N.sound:Play()
end
if XJ>=(if N.reduced then GA else azJ) then gs(N,N.result); return end

if N.status.Text~=N.message then N.status.Text=N.message end
local GW=mT(if N.result=="Completed" then 100 else 99,ic(N.value*100+.5))
if GW~=N.shown then N.shown=GW; N.pct.Text=GW.."%" end
N.fill.Size=gn(N.value,1)
N.tip.Visible=N.value>.02 and N.value<.999
Xq(N,rv)
end

local function wY(dP,GX)
if dP.done or dP.ready then return end
if dP.timeout then pcall(task.cancel,dP.timeout); dP.timeout=nil end
dP.ready=true
dP.result=GX
if GX=="Completed" then
dP.target=1
dP.message=dP.readyText
elseif GX=="Timeout" then
dP.message=dP.timeoutText
end
end
local function XK(ni,aBg,GY)
if ni.done or ni.ready then return end
ni.target=mW(aBg,ni.target,ni.target,1)
if type(GY)=="string" and GY~="" then ni.message=GY end
end
local function aBh(wZ)
if wZ.done then return end
wZ.skipped=true
if not wZ.ready then wY(wZ,"Skipped") end
end
local function XL()
local aBi,aBj=pcall(function() return WG.ReducedMotionEnabled end)
return aBi and aBj==true
end

local function aBk(p,dQ)
local XM=azB.LocalPlayer
local XN=dQ.Parent or h.UIContainer or (XM and XM:FindFirstChildOfClass("PlayerGui"))
if not XN then gs(p,"NoParent"); return end
local aBl=if type(dQ.Title)=="string" and dQ.Title:find("%S") then dQ.Title:upper() else "REZ HUB"

p.gui=cD("ScreenGui",nil,{
Name="RezHub_IntroGui", ResetOnSpawn=false, IgnoreGuiInset=true,
DisplayOrder=mW(dQ.DisplayOrder,999,0,100000), ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
})
pcall(function()
p.gui.ScreenInsets=Enum.ScreenInsets.None
p.gui.ClipToDeviceSafeArea=false
end)

local xa=by(p.gui,"Viewport",1)
xa.Size=gn(1,1)
p.viewport=xa
local cG=by(xa,"Stage",1)
cG.Size=gn(1,1)
cG.Active=true
cG.Visible=false
p.stage=cG
p.stageScale=cD("UIScale",cG,{Scale=1})

p.top=by(cG,"Top",1,Gx)
p.top.AnchorPoint=dO(.5,1)
p.bottom=by(cG,"Bottom",1,Gx)
p.bottom.AnchorPoint=dO(.5,0)
p.glow=by(cG,"Glow",2,rk)
cD("UICorner",p.glow,{CornerRadius=UDim.new(.5,0)})
cD("UIGradient",p.glow,{Rotation=90,Transparency=WN})
p.seam=eE(cG,"Horizon",4,eD)
p.edgeTop=eE(cG,"EdgeTop",4,mU)
p.edgeBottom=eE(cG,"EdgeBottom",4,mU)
p.clip=by(cG,"Aperture",3)
p.clip.ClipsDescendants=true

p.glyphs={}
local XO=0
for xb in aBl:gmatch(utf8.charpattern) do
local gt={char=xb}
if xb:find("%S") then
gt.label=GD(p.clip,"Glyph",Gy,eD,Enum.TextXAlignment.Center)
gt.label.Text=xb
gt.label.AnchorPoint=dO(0,.5)
gt.label.TextTruncate=Enum.TextTruncate.None
gt.sheen=cD("UIGradient",gt.label,{Color=aAa,Offset=dO(-2,0)})
gt.w100=WH:GetTextSize(xb,100,Gy,dO(1e4,1e4)).X
gt.order=XO
XO+=1
end
table.insert(p.glyphs,gt)
end

p.hud=by(cG,"Status",5)
p.hud.AnchorPoint=dO(.5,0)
p.status=GD(p.hud,"Phase",Enum.Font.GothamMedium,azE,Enum.TextXAlignment.Left)
p.pct=GD(p.hud,"Percent",Enum.Font.RobotoMono,mU,Enum.TextXAlignment.Right)
p.track=by(p.hud,"Track",1,azF)
p.track.AnchorPoint=dO(.5,0)
p.fill=by(p.track,"Fill",2,mU)
p.fill.AnchorPoint=dO(0,0)
p.fill.Position=fo(0,0)
p.fill.Size=gn(0,1)
p.tip=by(p.fill,"Tip",3,mV)
p.tip.AnchorPoint=dO(1,0)
p.tip.Position=gn(1,0)
p.tip.Size=UDim2.new(0,12,1,0)
cD("UIGradient",p.tip,{Transparency=WP})

aAv(p)
aAq(p)

if type(dQ.SoundId)=="string" and dQ.SoundId~="" then
p.sound=cD("Sound",p.gui,{SoundId=dQ.SoundId,Volume=mW(dQ.Volume,.32,0,1)})
end

table.insert(p.connections,xa:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not p.done then Xa(p) end
end))
table.insert(p.connections,p.gui.Destroying:Connect(function() gs(p,"Cancelled",true) end))
table.insert(p.connections,p.gui.AncestryChanged:Connect(function(_,aBm)
if aBm==nil then gs(p,"Cancelled",true) end
end))
if not p.reduced then
pcall(function()
table.insert(p.connections,WG:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
if not p.done and XL() then
p.reduced=true
WW(p)
GL(p)
p.slashLayer.Visible=false
end
end))
end)
end
p.gui.Parent=XN
if p.done then return end
p.start=0
p.clock=0
Xa(p)
Xq(p,0)
cG.Visible=true

table.insert(p.connections,dN.Heartbeat:Connect(function(aBn)
if p.done then return end
if not p.gui.Parent then gs(p,"Cancelled",true); return end
local aBo,aBp=pcall(aBe,p,aBn)
if not aBo then
warn("[RezIntro] "..tostring(aBp))
gs(p,"Error")
end
end))
p.timeout=task.delay(mW(dQ.Timeout,25,1,300),function()
p.timeout=nil
wY(p,"Timeout")
end)
function p.check()
if p.done or p.ready or not p.manualDone then return end
if dQ.SkipChecks or game:IsLoaded() then
wY(p,"Completed")
elseif not p.waiting then
p.waiting=true
p.message=dQ.GameStatus or "Loading scene"
table.insert(p.connections,game.Loaded:Connect(function() wY(p,"Completed") end))
end
end
p.check()
end

function h:SetIntroProgress(aBq,aBr)
if fp then XK(fp,aBq,aBr) end
end
function h:CompleteIntro()
if fp and fp.check then fp.manualDone=true; fp.check() end
end
function h:PlayIntro(rw,XP)
if type(rw)=="function" then XP=rw; rw={} end
local eG=if type(rw)=="table" then rw else {}
local XQ=XP or eG.OnComplete
local XR=eG.ReducedMotion==true or XL()
local GZ=Instance.new("BindableEvent")
WK+=1
local df={
id=WK, event=GZ, callback=if type(XQ)=="function" then XQ else nil,
connections={}, value=0, target=0, manualDone=eG.ManualReady~=true, reduced=XR,
lite=eG.Quality=="Lite", shake=mW(eG.ShakeIntensity,1,0,2),
cameraShake=eG.CameraShake~=false, camAppliedFov=0, camGoalFov=0,
message=eG.Status or "Loading", readyText=eG.ReadyText or "Ready",
timeoutText=eG.TimeoutText or "Timed out",
minimum=if XR then azK else bx(azG,mW(eG.MinDuration,0,0,30)),
}
local km={Finished=GZ.Event}
function km:SetProgress(aBs,aBt) XK(df,aBs,aBt) end
function km:Complete()
if not df.done and df.check then df.manualDone=true; df.check() end
end
function km:Wait()
if df.done then return df.reason end
return GZ.Event:Wait()
end
function km:Destroy() gs(df,"Cancelled") end
function km:Skip() aBh(df) end

local XS=fp
fp=df
h.IntroPlaying=true
if XS then gs(XS,"Replaced") end
local aBu,aBv=pcall(aBk,df,eG)
if not aBu then
warn("[RezIntro] "..tostring(aBv))
gs(df,"Error")
end
km.Gui=df.gui
return km
end
h.RunIntro=h.PlayIntro
end


local XT = (function()
local Ha = {}
local as, w = Color3.fromRGB, UDim2.fromOffset
local gu = UDim2.fromScale(1, 1)
local o = {
white = as(246, 249, 255), text = as(221, 226, 237), muted = as(170, 181, 202),
panel = as(26, 29, 37), surface = as(37, 41, 53), border = as(70, 79, 99),
discord = as(83, 96, 222), mist = as(152, 210, 255), night = as(12, 20, 37),
moon = as(109, 179, 255), sun = as(255, 218, 145), music = as(76, 225, 147),
live = as(255, 127, 141), idle = as(255, 193, 87), offline = as(145, 154, 174),
monoBg = as(10, 10, 10), monoSurface = as(26, 26, 26), monoBorder = as(92, 92, 92),
monoMuted = as(176, 176, 176), monoWhite = as(245, 245, 245)
}
local XU = {
'◈', '◇', '✦', '✧', '❖', '⌬', '⍟', '⌘', '⟁', '⟐',
'∆', '∇', 'Ω', 'Ψ', 'Ξ', 'Σ', 'Φ', 'Λ', 'Ж', 'Я',
'Д', 'Ф', 'Ш', 'Ϟ', '҂', '‡', '§', '¤', '¥', 'Ø',
'Æ', 'Ð', 'Þ', 'ß', '†', '∞', '≠', '≈', '≡', '⊕',
'⊗', '⊘', '☉', '☽', '☾', '★', '☆', '☥', '⚶', '⛨'
}
local function XV(XW, aBw)
local XX = aBw or 10
local aBx = #XU
local XY = table.create(XX)
for Hb = 1, XX do
local aBy = ((XW * 7 + Hb * 13 + (XW * Hb) % 19) % aBx) + 1
XY[Hb] = XU[aBy]
end
return table.concat(XY)
end
local Hc = 'rbxasset://fonts/families/GothamSSm.json'
local function fv(aBz, aBA) return e.GetActiveLocale() == 'en' and aBA or aBz end
local function be(aBB, XZ)
return dM('UICorner', {CornerRadius = XZ and UDim.new(0, XZ) or UDim.new(1, 0), Parent = aBB})
end
local function rx(aBC, aBD, aBE)
return dM('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = aBD, Transparency = aBE, Thickness = 1, Parent = aBC})
end
local function aF(aBF, aBG, aBH, aBI, Ya, aBJ)
return dM('Frame', {Name = aBG, BackgroundTransparency = Ya and 0 or 1, BackgroundColor3 = Ya or o.white,
Size = aBH, Position = aBI or w(0, 0), ZIndex = aBJ or 1, Parent = aBF})
end
local function dg(aBK, aBL, aBM, Yb, aBN, aBO)
return dM('TextLabel', {Name = aBL, Text = aBM, RichText = false, BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, Yb + 6), TextXAlignment = Enum.TextXAlignment.Left,
TextSize = Yb, TextColor3 = aBN, TextTruncate = Enum.TextTruncate.AtEnd,
FontFace = Font.new(Hc, aBO or Enum.FontWeight.Medium), ZIndex = 3, Parent = aBK})
end
local function cH(aBP, aBQ, aBR, aBS, aBT)
return dM('ImageLabel', {Name = aBQ, BackgroundTransparency = 1, Size = aBR,
Position = aBS or w(0, 0), ScaleType = Enum.ScaleType.Crop, ZIndex = aBT or 1, Parent = aBP})
end
local function kn(Hd, aBU, aBV)
h.Utilities.Icons:SetIcon(Hd, aBU)
Hd.ScaleType, Hd.ImageColor3 = Enum.ScaleType.Fit, aBV
end
local function He(aBW, aBX, aBY, aBZ)
local Yc = dM('TextButton', {Name = aBX, AutoButtonColor = true, BackgroundColor3 = aBY,
Text = aBZ or '', TextSize = 14, TextColor3 = o.white, Selectable = true,
FontFace = Font.new(Hc, Enum.FontWeight.SemiBold), Parent = aBW})
be(Yc, 8)
return Yc
end
local function ij(aCa, Yd, aCb, Ye)
local Yf = {}
for Yg, aCc in ipairs(Yd) do Yf[Yg] = ColorSequenceKeypoint.new((Yg - 1) / (#Yd - 1), aCc) end
local Yh = dM('UIGradient', {Color = ColorSequence.new(Yf), Rotation = aCb or 0, Parent = aCa})
if Ye then
local Yi = {}
for aCd, Yj in ipairs(Ye) do Yi[aCd] = NumberSequenceKeypoint.new(Yj[1], Yj[2]) end
Yh.Transparency = NumberSequence.new(Yi)
end
return Yh
end
local function xc(aCe)
local Yk = getcustomasset or getsynasset
if typeof(Yk) ~= 'function' or typeof(isfile) ~= 'function' then return '' end
if not aJ.fetch('profile') then return '' end
local Yl = aJ.path('profiles/' .. aCe)
local aCf, Hf = pcall(function() return isfile(Yl) and Yk(Yl) end)
if aCf and typeof(Hf) == 'string' and Hf ~= '' then return Hf end
return ''
end
local function xd(aCg, aCh)
return o.panel:Lerp(aCg, aCh)
end
local function Ym(ry)
local Hg = ry.R * 0.21 + ry.G * 0.72 + ry.B * 0.07
return Hg < 0.7 and ry:Lerp(o.white, (0.7 - Hg) / (1 - Hg)) or ry
end
local function aCi(Yn, aCj)
Yn.AutomaticSize = Enum.AutomaticSize.Y
return dM('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, aCj), Parent = Yn})
end
local function Yo(aCk)
local Yp = math.floor(math.max(0, aCk) / 1000)
local Hh = math.floor(Yp / 60)
return (Hh >= 60 and (math.floor(Hh / 60) .. ':') or '') .. string.format('%02d:%02d', Hh % 60, Yp % 60)
end
local function aCl(aCm, bf, aCn)
local aCo = {
[0] = {fv('Đang chơi', 'Playing'), 'gamepad-2', o.mist},
[1] = {fv('Đang phát trực tiếp', 'Streaming'), 'radio', o.live},
[2] = {fv('Đang nghe', 'Listening'), 'music-2', o.music},
[3] = {fv('Đang xem', 'Watching'), 'film', o.mist},
[5] = {fv('Đang thi đấu', 'Competing'), 'star', o.sun}
}
local xe = aCo[bf.kind] or {fv('Hoạt động', 'Activity'), 'activity', o.mist}
local nj = xe[3]
local xf = bf.name
local dh = bf.details or ''
local fw = bf.state or ''
if bf.spotify then
xe[1] = fv('Đang nghe Spotify', 'Listening on Spotify')
xf = dh ~= '' and dh or 'Spotify'
dh, fw = fw:gsub('; ', ', '), bf.album or ''
end
if bf.partySize and bf.partyMax and bf.partyMax >= bf.partySize and bf.partyMax > 1 then
fw = fw .. (fw ~= '' and '   ' or '') .. string.format('%d/%d', bf.partySize, bf.partyMax)
end
if dh == xf then dh = '' end
if dh == '' then dh, fw = fw, '' end
local ko, rz = bf.startMs, bf.endMs
local rA = ko and ko > 0
local ik = rA and rz and rz > ko
local Yq = fw ~= '' and fw ~= dh
local rB = (Yq and 96 or dh ~= '' and 80 or 72) + (ik and 12 or 0)
local gv = aF(aCm, 'DiscordActivityBox', UDim2.new(1, 0, 0, rB), nil, xd(nj, 0.065))
gv.LayoutOrder = aCn
be(gv, 8)
rx(gv, nj, 0.85)
local il = aF(gv, 'ActivityArtwork', w(48,48), w(12, math.floor((rB - 48 - (ik and 10 or 0))/2)), xd(nj, 0.13))
be(il, 8)
local Yr = bf.kind == 0 and string.lower(xf):match('^%s*roblox%s*$') ~= nil
local Hi = Yr and 30 or 24
local rC = cH(il, 'ActivityIcon', w(Hi,Hi), w(0,0))
if Yr then
il.BackgroundColor3 = as(38, 82, 202)
kn(rC, 'roblox', o.white)
else
kn(rC, xe[2], nj)
end
if bf.largeImageUrl and bf.largeImageUrl ~= '' then
local rD = cH(il, 'LargeImage', gu, nil, 2)
be(rD, 8)

local function Ys()
rC.Visible = rD.Image == '' or not rD.IsLoaded
end
rD:GetPropertyChangedSignal('IsLoaded'):Connect(Ys)
e.ApplyImageSource(rD, bf.largeImageUrl)
Ys()
end
if bf.smallImageUrl then
local Yt = cH(il, 'SmallImage', w(20,20), w(32,32), 3)
be(Yt)
e.ApplyImageSource(Yt, bf.smallImageUrl)
end
local kp = aF(gv, 'ActivityText', UDim2.new(1,-84,1,0), w(72,0))
local Hj = dg(kp, 'Kind', xe[1], 12, nj, Enum.FontWeight.SemiBold)
Hj.Position = w(0,8)
local Yu = dg(kp, 'ActivityTitle', xf, 14, o.white, Enum.FontWeight.Bold)
Yu.Position = w(0,dh == '' and 32 or 26)
local Hk, Hl
if dh ~= '' then Hk = dg(kp,'Details',dh,12,o.text) end
if Yq then Hl = dg(kp,'State', fw,12,o.muted) end
local rE = dg(kp,'Timestamp','',12,o.muted)
rE.Visible = rA == true
local Hm
if ik then
local Yv = aF(gv, 'Duration', UDim2.new(1,-24,0,3), UDim2.new(0,12,1,-10), o.border)
Hm = aF(Yv, 'Progress', UDim2.fromScale(0,1), nil, nj)
be(Yv); be(Hm)
end
local xg = false
local function Yw()
local Hn = gv.AbsoluteSize.X
local cI = Hn < 260
xg = not cI and Hn < (ik and 320 or 264)
local Ho = cI and 54 or dh ~= '' and 26 or 32
local kq = cI and 32 or 48
gv.Size = UDim2.new(1,0,0,cI and (rB + 28) or rB)
il.Size = w(kq,kq)
il.Position = w(12,cI and 12 or math.floor((rB - 48 - (ik and 10 or 0))/2))
local xh = math.min(Hi, kq-10)
rC.Size = w(xh,xh)
rC.Position = w((kq-xh)/2,(kq-xh)/2)
local Yx = il:FindFirstChild('SmallImage')
if Yx then Yx.Position = w(kq-16,kq-16) end
kp.Position = w(cI and 12 or 72,0)
kp.Size = UDim2.new(1,cI and -24 or -84,1,0)
local aCp = not rA and 0 or xg and 62 or ik and 114 or 76
Hj.Position = w(cI and 40 or 0,cI and not rA and 18 or 8)
Hj.Size = UDim2.new(1,cI and -40 or -aCp,0,18)
rE.TextXAlignment = cI and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
rE.Position = cI and w(40,26) or w(0,8)
rE.Size = UDim2.new(1,cI and -40 or 0,0,18)
if cI and Hn < 176 then xg = true end
Yu.Position = w(0,Ho)
if Hk then Hk.Position = w(0,Ho+20) end
if Hl then Hl.Position = w(0,Ho+38) end
end
gv:GetPropertyChangedSignal('AbsoluteSize'):Connect(Yw)
Yw()
if not rA then return end
return function(aCq)
local xi = math.max(0, aCq - ko)
if ik then
xi = math.min(xi, rz - ko)
Hm.Size = UDim2.fromScale(xi / (rz - ko), 1)
end
rE.Text = Yo(xi) .. ((ik and not xg) and (' / ' .. Yo(rz-ko)) or '')
end
end
function Ha.owner(aCr, Hp, aCs, aCt)
local Hq = eA.IsMobile
local xj, rF, im = Hq and 12 or 16, Hq and 88 or 112, Hq and 64 or 76
local Hr = aF(aCr, 'RezDiscordProfileWrap', UDim2.new(1,0,0,rF+128))
Hr.LayoutOrder = 1
local gw = aF(Hr, 'RezDiscordProfileCard', gu, nil, o.panel)
be(gw, 12)
local aCu = rx(gw, o.border, 0.5)
local aCv = ij(gw, {o.panel, o.panel}, 90)
gw.BackgroundColor3 = Color3.new(1,1,1)
local xk = aF(gw, 'ProfileBannerWrap', UDim2.new(1,0,0,rF), nil, o.surface)
be(xk, 12)
local Yy = cH(xk, 'ProfileBannerImage', gu)
be(Yy,12)
local Yz = dM('ImageLabel',{Name = 'DiscordProfileEffect', Size = gu, BackgroundTransparency = 1,
ImageTransparency = 0.36, ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = xk})
be(Yz,12)
local YA = aF(xk, 'Scrim', UDim2.new(1,0,0,56), UDim2.new(0,0,1,-56), o.panel, 3)
ij(YA, {o.white,o.white}, 90, {{0,1},{0.68,0.55},{1,0}})
local rG = aF(gw, 'ProfileAvatarRing', w(im,im), w(xj,rF - math.floor(im*0.54)), o.panel, 5)
be(rG)
local YB = cH(rG, 'Avatar', UDim2.new(1,-8,1,-8), w(4,4))
be(YB)
local YC = cH(rG, 'Decoration', UDim2.fromScale(1.18,1.18), UDim2.fromScale(-0.09,-0.09), 2)
YC.ScaleType = Enum.ScaleType.Fit
local Hs = aF(rG, 'StatusRing', w(20,20), UDim2.new(1,-21,1,-21), o.panel, 4)
be(Hs)
local Ht = aF(Hs, 'Status', w(12,12), w(4,4), o.offline)
be(Ht)
local aCw = {online=o.music, idle=o.idle, dnd=o.live, offline=o.offline}
local nk = aF(gw, 'ProfileContentStack', UDim2.new(1,-2*xj,0,0), w(xj,rF+4),nil,3)
local YD = aCi(nk, 8)
local rH = dM('Frame', {Name = 'ProfileHeaderRow', BackgroundTransparency = 1, Size = UDim2.new(1,0,0,36), LayoutOrder = 1, Parent = nk})
local dR = aF(rH, 'BadgesPill', w(0,26), w(0,0), o.night, 4)
dR.BackgroundTransparency = 0.14
dR.Visible = false
be(dR,8)
local rI = im + 12
local io = dg(rH, 'DisplayName', 'riz beo', 20, o.white, Enum.FontWeight.Bold)
io.Position = w(rI,0)
local aCx = ij(io, {o.white, o.white})
local fx = {}
local xl = 8
local function xm()
local YE = rH.AbsoluteSize.X
local YF = YE < im + 178
rI = YF and 0 or im + 12
local Hu = YF and math.ceil(im * .46) + 6 or 4
local xn = math.max(0,YE-rI)
local aCy = #fx == 0 and 0 or (xn >= 240 and 106 or xn >= 160 and 66 or 46)
local YG = math.max(0,xn-aCy)
io.Position,io.Size = w(rI,Hu),w(YG,26)
local YH = math.min(YG, math.ceil(io.TextBounds.X)) + 8
local Hv = xn-YH
local ip = math.min(#fx,xl)
if ip < #fx or 12+ip*20 > Hv then
ip = math.clamp(math.floor((Hv-38)/20),0,ip)
end
local Hw = #fx-ip
local YI = 12+ip*20+(Hw>0 and 26 or 0)
dR.Visible = #fx>0 and YI<=Hv
dR.Size = w(YI,26)
dR.Position = w(rI+YH,Hu)
rH.Size = UDim2.new(1,0,0,math.max(Hu+26,math.ceil(im*.46)))
for YJ=1,xl do
local YK=dR:FindFirstChild('Mark'..YJ)
if YK then YK.Visible=YJ<=ip end
end
local xo=dR:FindFirstChild('More')
if xo then
xo.Visible=Hw>0
xo.Text,xo.Position='+'..Hw,w(8+20*ip,4)
end
end
rH:GetPropertyChangedSignal('AbsoluteSize'):Connect(xm)
io:GetPropertyChangedSignal('TextBounds'):Connect(xm)
local function YL(aCz, aCA, aCB)
local kr = dg(nk,aCz,'',14,aCB)
kr.TextWrapped, kr.TextTruncate = true, Enum.TextTruncate.None
kr.LayoutOrder, kr.Size, kr.AutomaticSize = aCA,UDim2.new(1,0,0,0),Enum.AutomaticSize.Y
kr.Visible = false
return kr
end
local xp = YL('StatusBubble',2,o.mist)
local xq = YL('ProfileBioLabel',3,o.text)
xq.RichText = true
local nl = aF(nk,'ProfileActions',UDim2.new(1,0,0,44))
nl.LayoutOrder = 1000
local nm = He(nl,'CopyId', o.surface)
local nn = He(nl,'OpenDiscord', o.discord)
nm.Size, nn.Size = UDim2.new(0.4,-4,1,0), UDim2.new(0.6,-4,1,0)
nn.Position = UDim2.new(0.4,4,0,0)
local function Hx()
nm.Text = fv('Sao chép ID','Copy ID')
nn.Text = fv('Hồ sơ Discord','Discord profile')
end
Hx()
nm.Activated:Connect(function()
if e.CopyToClipboard(Hp) then
nm.Text = fv('Đã chép','Copied')
task.delay(1.6,function() if nm.Parent then Hx() end end)
else
h:Notify({Title='Discord ID', Content=Hp, Duration=4})
end
end)
nn.Activated:Connect(function() aCs('https://discord.com/users/' .. Hp, 'Discord') end)
local function YM()
Hr.Size = UDim2.new(1,0,0,rF+4+YD.AbsoluteContentSize.Y+xj)
end
YD:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(YM)
local function YN()
local xr = nl.AbsoluteSize.X < 264
nl.Size = UDim2.new(1,0,0,xr and 96 or 44)
nm.Size = xr and UDim2.new(1,0,0,44) or UDim2.new(0.4,-4,1,0)
nn.Size = xr and UDim2.new(1,0,0,44) or UDim2.new(0.6,-4,1,0)
nn.Position = xr and w(0,52) or UDim2.new(0.4,4,0,0)
end
nl:GetPropertyChangedSignal('AbsoluteSize'):Connect(YN)
xm()
YN()
YM()

local function rJ(no, aCC)
local rK = aCC or ''
if no:GetAttribute('Source') == rK and (rK == '' or no.IsLoaded) then return end
no:SetAttribute('Source', rK)
no.Visible = rK ~= ''
if no.Visible then e.ApplyImageSource(no, rK) end
end
local xs, Hy = {}, nil
local function YO()
local aCD = DateTime.now().UnixTimestampMillis
for _, aCE in ipairs(xs) do aCE(aCD) end
end
local function YP()
for _, YQ in ipairs(nk:GetChildren()) do
if YQ.Name == 'DiscordActivityBox' then YQ:Destroy() end
end
table.clear(xs)
Hy = nil
end
local function aCF(aCG)
return (aCG or ''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('%*%*(.-)%*%*','<b>%1</b>')
end
local function aCH(bN)
if not gw.Parent then return end
Hx()
if not bN then
YP()
xp.Visible = false
Ht.BackgroundColor3 = o.offline
return
end
rJ(YB,bN.avatarUrl)
rJ(Yy,bN.bannerUrl)
rJ(YC,bN.decorationUrl)
rJ(Yz,bN.profileEffectUrl)
local Hz = bN.themeColors or {}
local xt = xd(Hz[1] or o.moon,0.135)
aCv.Color = ColorSequence.new(xt, xd(Hz[2] or o.panel,0.035))
rG.BackgroundColor3, Hs.BackgroundColor3, YA.BackgroundColor3 = xt,xt,xt
aCu.Color = o.border:Lerp(Hz[1] or o.border,0.28)
Ht.BackgroundColor3 = aCw[bN.status] or o.offline
io.Text = bN.displayName
io.FontFace = aCt[bN.displayNameFontId] or Font.new(Hc, Enum.FontWeight.Bold)
local YR = bN.displayNameColors or {}
local YS = YR[1] or bN.displayNameColor or o.white
aCx.Color = ColorSequence.new(Ym(YS),Ym(YR[2] or YS))
xp.Text = bN.customStatus or ''
xp.Visible = xp.Text ~= ''
xq.Text = aCF(bN.bio)
xq.Visible = xq.Text ~= ''
fx = bN.badges or {}
local HA = math.min(#fx,xl)
for rL = 1,xl do
local np = dR:FindFirstChild('Mark' .. rL)
if rL <= HA then
np = np or cH(dR,'Mark' .. rL, w(16,16),w(8+(rL-1)*20,5))
np.ScaleType = Enum.ScaleType.Fit
rJ(np,fx[rL].iconUrl)
elseif np then np:Destroy() end
end
local ks = dR:FindFirstChild('More')
if #fx > 0 then
ks = ks or dg(dR,'More','',12,o.text)
ks.Text, ks.Position, ks.Size = '+' .. (#fx-HA),w(8+20*HA,4),w(28,18)
elseif ks then ks:Destroy() end
xm()
local YT = (bN.activities and bN.activities[1]) or bN.playing
local YU = YT and {YT} or {}
local YV = e.GetActiveLocale() .. game:GetService('HttpService'):JSONEncode(YU)
if Hy ~= YV then
YP()
Hy = YV
for aCI, aCJ in ipairs(YU) do
local YW = aCl(nk,aCJ,4+aCI)
if YW then xs[#xs+1] = YW end
end
end
YO()
end
return gw,aCH,YO
end
function Ha.player(HB, aCK, fy)
fy = typeof(fy) == 'table' and fy or {}
local nq = game:GetService('Players').LocalPlayer
if not nq then return end
local bg = fy.ProfileMonochrome == true
local YX = fy.UnicodeMorphName == true
local nr = typeof(fy.Tier) == 'string' and fy.Tier or ''
local eH = nr:lower() == 'premium' or nr:lower() == 'vip'
if nr == '' then
pcall(function() eH = nq.HasRobloxSubscription == true end)
if not eH then pcall(function() eH = nq.MembershipType == Enum.MembershipType.Premium end) end
end
local gx = bg and o.monoWhite or (eH and o.sun or o.mist)
local ns = bg and o.monoBg or o.night
local bh = aF(HB.Container,'RezHomeWelcomeCard',UDim2.new(1,0,0,184),nil,ns)
bh.LayoutOrder, bh.ClipsDescendants = 0,true
be(bh,12)
local xu = cH(bh,'Nightfall',gu)
local YY = typeof(fy.ProfileBackground) == 'string' and fy.ProfileBackground ~= '' and fy.ProfileBackground or (bg and 'nightfall_bw.png' or 'nightfall.png')
local xv = xc(YY)
if xv == '' and YY ~= 'nightfall.png' then
xv = xc('nightfall.png')
end
xu.Image = xv
if bg then
xu.ImageColor3 = as(185, 185, 185)
xu.ImageTransparency = xv ~= '' and 0.35 or 1
end
be(xu,12)
local YZ = aF(bh,'Dusk',gu,nil,ns,2)
be(YZ,12)
ij(YZ,{o.white,o.white},0,{{0,0.015},{0.34,0.09},{0.63,0.44},{1,0.78}})
local Za = aF(bh,'Horizon',gu,nil,ns,3)
be(Za,12)
ij(Za,{o.white,o.white},90,{{0,0.78},{0.55,0.9},{1,0.15}})
local aCL = rx(bh,Color3.new(1,1,1),0.08)
local HC = bg and as(64,64,64) or (eH and as(114,89,57) or as(48,72,105))
local aCM = dM('UIGradient',{Rotation=0,Color=ColorSequence.new({
ColorSequenceKeypoint.new(0,o.white),ColorSequenceKeypoint.new(0.045,gx),
ColorSequenceKeypoint.new(0.24,HC),ColorSequenceKeypoint.new(0.88,HC),
ColorSequenceKeypoint.new(1,HC)
}),Parent=aCL})
local Zb = {}
for xw = 1,4 do
local Zc = xw % 2 == 1
local aCN = {w(12,0), UDim2.new(1,-1,0,12), UDim2.new(0,12,1,-1), w(0,12)}
local Zd = aF(bh,'RimLight'..xw,Zc and UDim2.new(1,-24,0,1) or UDim2.new(0,1,1,-24),aCN[xw],o.white,10)
local aCO = ij(Zd,{gx,o.white,gx},Zc and 0 or 90,{{0,1},{0.28,0.92},{0.5,0.06},{0.72,0.92},{1,1}})
Zb[xw] = {Zd,aCO}
end
local function aCP(aCQ)
local Ze, Zf = math.max(bh.AbsoluteSize.X-24,1), math.max(bh.AbsoluteSize.Y-24,1)
local rM = (Ze+Zf)*2
local Zg = ((aCQ/8.5+0.18)%1)*rM
for Zh, Zi in ipairs(Zb) do
local HD = Zh%2==1 and Ze or Zf
local HE = (Zg + rM*0.5) % rM - rM*0.5
if HE < -HD*0.5 then HE += rM end
local Zj = HE / HD - 0.5
local Zk = math.abs(Zj) <= 0.9
Zi[1].Visible = Zk
if Zk then
local Zl = (Zh>2 and -1 or 1)*Zj
Zi[2].Offset = Vector2.new(Zl,Zl)
end
Zg -= HD
end
end
local nt = aF(bh,'Portrait',w(164,164),UDim2.new(1,-4,1,4),nil,4)
nt.AnchorPoint = Vector2.new(1,1)
local aCR = string.format('rbxthumb://type=AvatarBust&id=%d&w=420&h=420',nq.UserId)
if eH and not bg then
local Zm = cH(nt,'CelestialArc', UDim2.fromScale(1.32,1.32),UDim2.fromScale(-0.16,-0.19),1)
Zm.Image = xc('halo.png')
Zm.ImageTransparency = 0.07
end
local Zn = aF(nt,'AvatarImages',gu,nil,nil,2)

for aCS, Zo in ipairs({-4,-2,2,4,0}) do
local HF = Zo == 0
local rN = cH(Zn,HF and 'WelcomeAvatar' or 'SoftEdge',gu,w(Zo,0),aCS)
rN.Image, rN.ScaleType = aCR, Enum.ScaleType.Fit
rN.ImageTransparency = HF and 0 or 0.83
if bg then rN.ImageColor3 = o.monoWhite end
ij(rN,{o.white,o.white},0,HF and {{0,1},{0.15,0.69},{0.37,0},{1,0}}
or {{0,1},{0.15,0.08},{0.34,0.85},{0.44,1},{1,1}})
end
local HG = cH(nt,'HiddenAvatarIcon',w(48,48),UDim2.new(0.5,-24,0.5,-24),2)
kn(HG,'user-round',bg and o.monoMuted or o.muted)
HG.Visible = false
local rO = aF(bh,'WelcomeLeft',UDim2.new(0.60,0,1,0),w(16,16),nil,7)
local aCT = dg(rO,'Greeting','',12,gx,Enum.FontWeight.SemiBold)
local nu = dg(rO,'DisplayName','',24,bg and o.monoWhite or o.white,Enum.FontWeight.Bold)
local xx = dg(rO,'Username','',14,bg and o.monoMuted or o.text)
if eH and not bg then ij(nu,{o.white, o.sun, o.white},12) end
nu.Position, xx.Position = w(0,24),w(0,56)
local xy = aF(bh,'Privacy',UDim2.new(1,-32,0,44),UDim2.new(0,16,1,-56),nil,8)
local aCU = bg and o.monoSurface or (eH and as(65,49,30) or as(27,47,77))
local kt = aF(xy,'Membership',w(106,32),w(0,6),aCU)
be(kt,8)
rx(kt,gx,0.63)
local xz = cH(kt,'Emblem',w(16,16),w(10,8))
kn(xz,eH and 'crown' or 'sparkles',gx)
local rP = dg(kt,'Tier','',12,gx,Enum.FontWeight.Bold)
rP.Position, rP.Size = w(32,6),UDim2.new(1,-36,0,20)
local function Zp(aCV,aCW)
local rQ = He(xy,aCV,ns)
rQ.BackgroundTransparency = 0.26
rx(rQ,bg and o.monoBorder or o.mist,bg and 0.45 or 0.78)
local Zq = cH(rQ,'Icon',w(16,16),w(12,14),2)
kn(Zq,aCW,bg and o.monoWhite or o.text)
local HH = dg(rQ,'Label','',12,bg and o.monoWhite or o.text)
HH.Position,HH.Size = w(34,0),UDim2.new(1,-38,1,0)
return rQ,Zq,HH
end
local HI, aCX, aCY = Zp('ToggleName','eye-off')
local HJ, aCZ, aDa = Zp('ToggleAvatar','user')
local ku, kv = false,false
local HK = 0
local function Zr()
if ku then
nu.Text = e.Translate('HiddenUser')
xx.Text = '@hidden'
elseif YX then
nu.Text = XV(HK, 10)
xx.Text = '@' .. XV(HK + 17, 7)
else
nu.Text = nq.DisplayName
xx.Text = '@' .. nq.Name
end
end
local function xA()
aCT.Text = e.Translate('WelcomeBack')
Zr()
Zn.Visible,HG.Visible = not kv,kv
rP.Text = nr ~= '' and nr ~= 'Free' and nr or e.Translate(eH and 'TierPremium' or 'TierFree')
aCY.Text,aDa.Text = e.Translate('HideNameBtn'),e.Translate('HideAvatarBtn')
HI.BackgroundColor3 = ku and (bg and o.monoSurface or o.surface) or ns
HJ.BackgroundColor3 = kv and (bg and o.monoSurface or o.surface) or ns
kn(aCX,ku and 'eye' or 'eye-off',ku and gx or (bg and o.monoWhite or o.text))
kn(aCZ,kv and 'eye' or 'user',kv and gx or (bg and o.monoWhite or o.text))
end
HI.Activated:Connect(function() ku = not ku; xA() end)
HJ.Activated:Connect(function() kv = not kv; xA() end)
e.AddSignal(h.LanguageChanged,xA)
xA()
local xB = false
local function Zs()
local fz = bh.AbsoluteSize.X
xB = fz < 240
local xC = fz < 368
local nv = fz < 280 and 12 or 16
local gy = fz < 240
local Zt = gy and 246 or xC and 202 or 184
local rR = math.min(math.floor(fz * (xC and 0.46 or 0.40)),Zt)
bh.Size = UDim2.new(1,0,0,Zt)
rO.Position = w(nv,16)
rO.Size = w(gy and fz - 2*nv or math.max(72,fz - nv - math.floor(rR*0.90)),94)
nu.TextSize = xC and 20 or 24
if gy then rR = math.min(rR, math.max(60,fz - 108),100) end
nt.Size = w(rR,rR)
nt.Position = UDim2.new(1,0,1,xC and -48 or 4)
xy.Position, xy.Size = UDim2.new(0,nv,1,-56),UDim2.new(1,-2*nv,0,44)
local rS = fz - 2*nv
local HL = (gy and rS < 160) or (not gy and rS < 270)
local HM = gy and -8 or math.clamp(rS - 104,76,108)
local HN = HL and (gy and math.max(44,math.floor((rS-8)/2)) or 44) or math.min(80,math.floor((rS-HM-16)*0.5))
kt.Size = w(gy and math.min(104,math.max(84,fz-88)) or HM,32)
kt.Position = w(0,gy and -68 or 6)
xz.Visible = kt.Size.X.Offset >= 100
rP.Position = w(xz.Visible and 32 or 8,6)
rP.Size = UDim2.new(1,xz.Visible and -36 or -12,0,20)
for aDb,xD in ipairs({HI,HJ}) do
xD.Size = w(HN,44)
xD.Position = w(HM+8+(aDb-1)*(HN+8),0)
xD:FindFirstChild('Label').Visible = not HL
xD:FindFirstChild('Icon').Position = w(HL and math.floor((HN-16)/2) or 10,14)
end
end
bh:GetPropertyChangedSignal('AbsoluteSize'):Connect(Zs)
Zs()
local Zu = xc('butterfly.png')
local Zv = {}
if Zu ~= '' then
for nw,rT in ipairs({{0.53,0.21,25},{0.62,0.56,17},{0.93,0.20,19},{0.45,0.48,12},{0.92,0.81,28}}) do
local nx = cH(bh,'Butterfly' .. nw,w(rT[3],rT[3]*0.75),nil,nw==5 and 6 or 3)
nx.Image, nx.ImageColor3 = Zu, bg and (nw%2==1 and o.monoWhite or o.monoMuted) or (eH and nw%2==1 and o.sun or o.white)
nx.AnchorPoint = Vector2.new(0.5,0.5)
nx.ScaleType = Enum.ScaleType.Stretch
if nw==4 then nx.ImageTransparency = 0.3 end
Zv[nw] = {img=nx,x=rT[1],y=rT[2],size=rT[3]}
end
end
local HO = 0
local xE, Zw = 0, -1
local function HP(xF)
aCP(xF)
aCM.Rotation = (xF * 29 + 12) % 360
for gz,iq in ipairs(Zv) do
local xG = (0.71+gz*0.083)*xF + gz*2.29
local aDc = 0.38+0.62*math.abs(math.sin(xF*(4.9+gz*0.29)+gz))
iq.img.Size = w(iq.size*aDc, iq.size*0.75)
local Zx, Zy = iq.x,iq.y
if xB then
Zx = gz % 2 == 0 and 0.68 or 0.92
Zy = 0.32 + 0.083 * gz
end
iq.img.Visible = not xB or (gz ~= 2 and gz ~= 5)
iq.img.Position = UDim2.fromScale(Zx+math.cos(xG)*0.042,Zy+math.sin(1.43*xG)*(xB and 0.035 or 0.09)+math.sin(2.1*xG)*0.026)
iq.img.Rotation = math.cos(xG)*19 + (gz%2==0 and 21 or -21)
end
end
HP(0)
local HQ = false
pcall(function()
local function Zz()
HQ = wG.ReducedMotionEnabled
if HQ then HP(0) end
end
e.AddSignal(wG:GetPropertyChangedSignal('ReducedMotionEnabled'), Zz)
Zz()
end)
local aDd = game:GetService('RunService')
e.AddSignal(aDd.PreRender,function(ZA)
if h.Unloaded or not bh.Parent or not aCK.Root.Visible or not HB.ContainerFrame.Visible then return end
if YX and not ku then
HO += math.min(ZA, 0.1)
if HO >= 0.16 then
HO = 0
HK += 1
Zr()
end
end
if HQ then return end
if bh.AbsolutePosition.Y + bh.AbsoluteSize.Y < HB.ContainerFrame.AbsolutePosition.Y then return end
xE += math.min(ZA,0.08)
if xE-Zw >= 1/90 then
Zw = xE
HP(xE)
end
end)
return bh
end
return Ha
end)()


function h:Window(y)
if h.CreatedWindow ~= nil then
error(ai('You cannot create more than one window.', 2), 2)
end
y = typeof(y) == 'table' and y or {}

h.RezHubLocked = true
h.VerifiedTick = true
local ZB = typeof(y.Title) == 'string' and y.Title or ''
if ZB == '' or not ZB:lower():find('rez', 1, true) then
y.Title = 'Rez Hub'
end
local aDe = typeof(y.SubTitle) == 'string' and y.SubTitle or ''
if not aDe:lower():find('rezhub', 1, true) then
y.SubTitle = 'discord.gg/rezhub'
end
y.AutoSocialTabs = true
y.MinSize = (typeof(y.MinSize) == 'Vector2' and {(y.MinSize)} or {(Vector2.new(eA.IsMobile and 320 or 470, eA.IsMobile and 240 or 380))})[1]
local ny, nz = eA.ResolveWindowSize(y.Size, y.MinSize)
if y.Resize == true then
ny = UDim2.fromOffset(h.Utilities:Resize(ny.X.Offset, ny.Y.Offset))
nz = Vector2.new(h.Utilities:Resize(nz.X, nz.Y))
ny, nz = eA.ResolveWindowSize(ny, nz)
end
y.Size = ny
y.MinSize = nz
h.MinimizeKey = ((typeof(y.MinimizeKey) == 'string' or typeof(y.MinimizeKey) == 'EnumItem' and y.MinimizeKey.EnumType == Enum.KeyCode) and {(y.MinimizeKey)} or {(Enum.KeyCode.LeftControl)})[1]
h.UseAcrylic = false
h.Acrylic = false
local at = e.LoadSettings()
if typeof(at.MenuFontSize) == 'number' then
e.SetFontSize(at.MenuFontSize, true)
elseif typeof(y.FontSize) == 'number' then
e.SetFontSize(y.FontSize, true)
end
if typeof(at.MenuFontFamily) == 'string' and at.MenuFontFamily ~= '' then
e.SetFontFamily(at.MenuFontFamily, true)
elseif typeof(y.FontFamily) == 'string' and y.FontFamily ~= '' then
e.SetFontFamily(y.FontFamily, true)
end
local aDf = (typeof(y.Theme) == 'string' and {(y.Theme)} or {'Vynixu'})[1]
h.Theme = (typeof(at.Theme) == 'string' and table.find(h.Themes, at.Theme)) and at.Theme or aDf
local aDg = eA.IsMobile and math.min(y.TabWidth or eA.Window.DefaultTabWidth, 100) or (y.TabWidth or 160)
local s = dL(ri.Window) {
Config = y,
Parent = mR,
Size = y.Size,
MinSize = y.MinSize,
Title = y.Title,
SubTitle = y.SubTitle or 'discord.gg/rezhub',
TabWidth = aDg,
Mobile = y.Mobile or {
GetIcon = function(aDh)
return h.Utilities:GetIcon(aDh and 'phosphor-eye' or 'phosphor-eye-slash')
end,
Size = UDim2.fromOffset(30, 30)
}
}
if typeof(at.LanguageMode) == 'string' and at.LanguageMode ~= '' then
e.Locale.Mode = at.LanguageMode
elseif typeof(y.Language) == 'string' and y.Language ~= '' then
e.Locale.Mode = y.Language
end
if at.AutoTranslate ~= nil then
e.Locale.AutoTranslate = at.AutoTranslate ~= false
elseif y.AutoTranslate ~= nil then
e.Locale.AutoTranslate = y.AutoTranslate ~= false
end
if e.Locale.Mode == 'Auto' and e.Locale.DetectedLang == nil then
e.DetectCountryLocaleAsync()
end
e.UpdateLocale()
mR.Name = 'RezHub_' .. tostring(y.Title or 'RezHub'):gsub('[^%w_%-]', '_')
h.CreatedWindow = s
h:SetTheme(h.Theme, true)

if typeof(at.WindowTransparency) == 'number' then
s:SetWindowTransparency(at.WindowTransparency, true)
elseif typeof(y.Transparency) == 'number' then
s:SetWindowTransparency(y.Transparency, true)
end

if typeof(at.BackgroundScaleMode) == 'string' then
s:SetBackgroundScale(at.BackgroundScaleMode, true)
end
if typeof(at.BackgroundTransparency) == 'number' then
s:SetBackgroundTransparency(at.BackgroundTransparency, true)
end
if typeof(at.BackgroundOverlay) == 'number' then
s:SetBackgroundOverlay(at.BackgroundOverlay, true)
end

if at.BackgroundSource ~= nil then
if at.BackgroundSource ~= '' then
s:SetBackgroundImage(at.BackgroundSource, {
ScaleMode = at.BackgroundScaleMode or s.BackgroundState.ScaleMode,
Transparency = at.BackgroundTransparency or s.BackgroundState.ImageTransparency,
Overlay = at.BackgroundOverlay or s.BackgroundState.OverlayTransparency,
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
local HR = s.TabManager:New(e.Translate('SettingsTab'), 'settings', s.TabHolder, {
IsSystem = true,
LayoutOrder = 999999,
LocaleKey = 'SettingsTab'
})
s.SettingsTab = HR

local aDi = {
vi = 'Tiếng Việt',
en = 'English'
}
local aDj = {'Auto', 'vi', 'en'}
local aDk = (e.Locale.Mode == 'Auto' or e.Locale.Mode == '' or e.Locale.Mode == nil) and 'Auto' or e.GetActiveLocale()

local kw = HR:AddSection(e.Translate('SettingsInterfaceSection'))
local xH = kw:AddDropdown('FluentBuiltInLanguage', {
Title = e.Translate('SettingsLanguageTitle'),
Description = e.Translate('SettingsLanguageDesc'),
Values = aDj,
Multi = false,
Default = aDk,
Displayer = function(HS)
if HS == 'Auto' then
return e.Translate('SettingsAutoLangOption')
end
return aDi[HS] or tostring(HS)
end,
Callback = function(aDl)
local ZC = aDl or 'Auto'
if ZC ~= e.Locale.Mode then
h:SetLanguage(ZC)
end
end
})

local ZD = kw:AddToggle('FluentBuiltInAutoTranslate', {
Title = e.Translate('SettingsAutoTranslateTitle'),
Description = e.Translate('SettingsAutoTranslateDesc'),
Default = e.Locale.AutoTranslate,
Callback = function(ZE)
if ZE ~= e.Locale.AutoTranslate then
h:SetAutoTranslate(ZE)
end
end
})

local HT = false
local xI = kw:AddDropdown('FluentBuiltInTheme', {
Title = e.Translate('SettingsThemeTitle'),
Description = e.Translate('SettingsThemeDesc'),
Values = h.Themes,
Multi = false,
Default = h.Theme,
Callback = function(HU)
if not HT and HU and HU ~= h.Theme then
h:SetTheme(HU)
end
end
})
e.AddSignal(h.ThemeChanged, function(ZF)
if xI.Value ~= ZF then
HT = true
xI:SetValue(ZF)
HT = false
end
end)

local ZG = kw:AddSlider('FluentBuiltInWinTrans', {
Title = e.Translate('SettingsWinTransTitle'),
Description = e.Translate('SettingsWinTransDesc'),
Default = s.BackgroundState.MenuTransparency or 0,
Min = 0,
Max = 0.85,
Rounding = 2,
Callback = function(ZH)
if math.abs((tonumber(ZH) or 0) - (s.BackgroundState.MenuTransparency or 0)) > 0.001 then
s:SetWindowTransparency(ZH)
end
end
})

local ZI = kw:AddSlider('FluentBuiltInFontSize', {
Title = e.Translate('SettingsFontSizeTitle'),
Description = e.Translate('SettingsFontSizeDesc'),
Default = e.FontSize or 14,
Min = 14,
Max = 20,
Rounding = 0,
Callback = function(aDm)
local ZJ = math.clamp(math.floor((tonumber(aDm) or 14) + 0.5), 14, 20)
if ZJ ~= e.FontSize then
h:SetFontSize(ZJ)
end
end
})

local ZK = kw:AddDropdown('FluentBuiltInFontFamily', {
Title = e.Translate('SettingsFontFamilyTitle'),
Description = e.Translate('SettingsFontFamilyDesc'),
Values = e.FontPresetOrder,
Multi = false,
Default = e.FontFamily or 'Default',
Displayer = function(ZL)
local ZM = e.FontPresets and e.FontPresets[ZL]
return (ZM and ZM.Label) or tostring(ZL)
end,
Callback = function(aDn)
local ZN = aDn or 'Default'
if ZN ~= e.FontFamily then
h:SetFontFamily(ZN)
end
end
})

local gA = HR:AddSection(e.Translate('SettingsBackgroundSection'))
local nA = s.BackgroundState.Source or ''
local ir = gA:AddInput('FluentBuiltInBgInput', {
Title = e.Translate('SettingsBgInputTitle'),
Description = e.Translate('SettingsBgInputDesc'),
Default = nA,
Placeholder = e.Translate('SettingsBgInputPlaceholder'),
Finished = false,
Callback = function(aDo)
nA = tostring(aDo or '')
end
})

local ZO = gA:AddButton({
Title = e.Translate('SettingsBgApplyTitle'),
Description = e.Translate('SettingsBgApplyDesc'),
Callback = function()
s:SetBackgroundImage(nA)
end
})

local ZP = gA:AddButton({
Title = e.Translate('SettingsBgResetTitle'),
Description = e.Translate('SettingsBgResetDesc'),
Callback = function()
nA = ''
ir:SetValue('')
s:ResetBackground()
end
})

local kx = nil
local function ZQ()
local ZR = e.ListSavedBackgrounds()
if #ZR == 0 then
return {'__none__'}
end
return ZR
end

local is = gA:AddDropdown('FluentBuiltInBgSaved', {
Title = e.Translate('SettingsBgSavedTitle'),
Description = e.Translate('SettingsBgSavedDesc'),
Values = ZQ(),
Multi = false,
AllowNull = true,
Default = (typeof(s.BackgroundState.Source) == 'string' and table.find(e.ListSavedBackgrounds(), s.BackgroundState.Source)) and s.BackgroundState.Source or nil,
Displayer = function(ZS)
if ZS == '__none__' then
return e.Translate('SettingsBgNoSaved')
end
return e.FormatSavedBackgroundName(ZS)
end,
Callback = function(ky)
if not ky or ky == '__none__' then
kx = nil
return
end
kx = ky
nA = ky
ir:SetValue(ky)
if ky ~= s.BackgroundState.Source then
s:SetBackgroundImage(ky)
end
end
})

local function HV()
local ZT = ZQ()
if kx and not table.find(ZT, kx) then
kx = nil
rawset(is, 'Value', nil)
end
is:SetValues(ZT)
is:Display()
end
s._bgListListeners = s._bgListListeners or {}
s._bgListListeners[#s._bgListListeners + 1] = HV

local ZU = gA:AddButton({
Title = e.Translate('SettingsBgDeleteTitle'),
Description = e.Translate('SettingsBgDeleteDesc'),
Callback = function()
local xJ = kx
if not xJ or xJ == '__none__' then
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleteEmpty'),
Duration = 3
}
return
end
local aDp = e.DeleteSavedBackground(xJ)
if aDp then
if s.BackgroundState.Source == xJ then
nA = ''
ir:SetValue('')
s:ResetBackground()
end
kx = nil
rawset(is, 'Value', nil)
HV()
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleted'),
Duration = 3
}
else
HV()
end
end
})

local xK = gA:AddDropdown('FluentBuiltInBgScale', {
Title = e.Translate('SettingsBgScaleTitle'),
Description = e.Translate('SettingsBgScaleDesc'),
Values = {'Crop', 'Fit', 'Tile', 'Stretch'},
Multi = false,
Default = s.BackgroundState.ScaleMode or 'Crop',
Displayer = function(aDq)
return e.Translate('SettingsScale' .. tostring(aDq))
end,
Callback = function(aDr)
local ZV = aDr or 'Crop'
if ZV ~= s.BackgroundState.ScaleMode then
s:SetBackgroundScale(ZV)
end
end
})

local ZW = gA:AddSlider('FluentBuiltInBgTrans', {
Title = e.Translate('SettingsBgTransTitle'),
Description = e.Translate('SettingsBgTransDesc'),
Default = s.BackgroundState.ImageTransparency,
Min = 0,
Max = 0.9,
Rounding = 2,
Callback = function(ZX)
if math.abs((tonumber(ZX) or 0) - (s.BackgroundState.ImageTransparency or 0)) > 0.001 then
s:SetBackgroundTransparency(ZX)
end
end
})

local ZY = gA:AddSlider('FluentBuiltInBgOverlay', {
Title = e.Translate('SettingsBgOverlayTitle'),
Description = e.Translate('SettingsBgOverlayDesc'),
Default = s.BackgroundState.OverlayTransparency,
Min = 0.05,
Max = 1,
Rounding = 2,
Callback = function(ZZ)
if math.abs((tonumber(ZZ) or 0.55) - (s.BackgroundState.OverlayTransparency or 0.55)) > 0.001 then
s:SetBackgroundOverlay(ZZ)
end
end
})

local function aDs()
kw:SetTitle(e.Translate('SettingsInterfaceSection'))
xH:SetTitle(e.Translate('SettingsLanguageTitle'))
xH:SetDesc(e.Translate('SettingsLanguageDesc'))
xH:BuildDropdownList()
xH:Display()
ZD:SetTitle(e.Translate('SettingsAutoTranslateTitle'))
ZD:SetDesc(e.Translate('SettingsAutoTranslateDesc'))
xI:SetTitle(e.Translate('SettingsThemeTitle'))
xI:SetDesc(e.Translate('SettingsThemeDesc'))
ZG:SetTitle(e.Translate('SettingsWinTransTitle'))
ZG:SetDesc(e.Translate('SettingsWinTransDesc'))
ZI:SetTitle(e.Translate('SettingsFontSizeTitle'))
ZI:SetDesc(e.Translate('SettingsFontSizeDesc'))
ZK:SetTitle(e.Translate('SettingsFontFamilyTitle'))
ZK:SetDesc(e.Translate('SettingsFontFamilyDesc'))
gA:SetTitle(e.Translate('SettingsBackgroundSection'))
ir:SetTitle(e.Translate('SettingsBgInputTitle'))
ir:SetDesc(e.Translate('SettingsBgInputDesc'))
if ir.Instance and ir.Instance.Frame then
local aaa = ir.Instance.Frame:FindFirstChildWhichIsA('TextBox', true)
if aaa then
aaa.PlaceholderText = e.Translate('SettingsBgInputPlaceholder')
end
end
ZO:SetTitle(e.Translate('SettingsBgApplyTitle'))
ZO:SetDesc(e.Translate('SettingsBgApplyDesc'))
ZP:SetTitle(e.Translate('SettingsBgResetTitle'))
ZP:SetDesc(e.Translate('SettingsBgResetDesc'))
is:SetTitle(e.Translate('SettingsBgSavedTitle'))
is:SetDesc(e.Translate('SettingsBgSavedDesc'))
is:BuildDropdownList()
is:Display()
ZU:SetTitle(e.Translate('SettingsBgDeleteTitle'))
ZU:SetDesc(e.Translate('SettingsBgDeleteDesc'))
xK:SetTitle(e.Translate('SettingsBgScaleTitle'))
xK:SetDesc(e.Translate('SettingsBgScaleDesc'))
xK:BuildDropdownList()
xK:Display()
ZW:SetTitle(e.Translate('SettingsBgTransTitle'))
ZW:SetDesc(e.Translate('SettingsBgTransDesc'))
ZY:SetTitle(e.Translate('SettingsBgOverlayTitle'))
ZY:SetDesc(e.Translate('SettingsBgOverlayDesc'))
end
e.AddSignal(h.LanguageChanged, aDs)
end

if true then
local di = typeof(y.Social) == 'table' and y.Social or {}
local HW = tostring(di.DiscordUserId or '')
local HX = (HW == '1513624002239795295' or HW == '1542784329703227425')
and HW or '1513624002239795295'
local aab = tostring(di.TikTok or '')
local rU = aab:lower():find('rezhub', 1, true)
and aab:gsub('(@rezhub)_official', '%1.official') or 'https://www.tiktok.com/@rezhub.official'
if typeof(y.Profile) == 'table' then
if di.ProfileImage == nil and y.Profile.Image ~= nil then
di.ProfileImage = y.Profile.Image
end
if di.ProfileBackground == nil and y.Profile.Background ~= nil then
di.ProfileBackground = y.Profile.Background
end
if di.ProfileMonochrome == nil and y.Profile.Monochrome ~= nil then
di.ProfileMonochrome = y.Profile.Monochrome
end
if di.UnicodeMorphName == nil and y.Profile.UnicodeMorphName ~= nil then
di.UnicodeMorphName = y.Profile.UnicodeMorphName
end
end
local xL = 'rezhub'
local xM = 'https://discord.gg/rezhub'
local HY = eA.IsMobile

local xN = s.TabManager:New(e.Translate('HomeTab'), 'house', s.TabHolder, {
IsSystem = true,
LayoutOrder = -2,
LocaleKey = 'HomeTab'
})
local xO = s.TabManager:New(e.Translate('InfoTab'), 'shield-check', s.TabHolder, {
IsSystem = true,
LayoutOrder = -1,
LocaleKey = 'InfoTab'
})
local aDt = xN
s.HomeTab = xN
s.InfoTab = xO
s.DiscordTab = xN

local function aac(aad, aDu)
local aDv = e.OpenExternalUrl(aad)
h:Notify {
Title = aDu or 'Rez Hub',
Content = aDv and (e.Translate('CopiedPrefix') .. ': ' .. aad) or e.Translate('ClipboardUnsupported'),
Duration = 3
}
end





local function aDw()
local aDx, aDy = e.OpenDiscordInvite(xL)
h:Notify {
Title = 'Discord',
Content = aDx and (e.Translate('DiscordOpeningNotice') .. ': ' .. aDy) or e.Translate('ClipboardUnsupported'),
Duration = 4
}
end

local aDz = true
local aae = xO:AddSection('Rez Hub Official')
local aDA = HY and 34 or 40


local aDB = {
[1] = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
[2] = Font.new('rbxasset://fonts/families/Merriweather.json', Enum.FontWeight.Bold),
[3] = Font.new('rbxasset://fonts/families/FredokaOne.json', Enum.FontWeight.Regular),
[4] = Font.new('rbxasset://fonts/families/Bangers.json', Enum.FontWeight.Regular),
[5] = Font.new('rbxasset://fonts/families/Michroma.json', Enum.FontWeight.Regular),
[6] = Font.new('rbxasset://fonts/families/PressStart2P.json', Enum.FontWeight.Regular),
[7] = Font.new('rbxasset://fonts/families/PermanentMarker.json', Enum.FontWeight.Regular),
[8] = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Bold)
}

local xP, HZ, aDC = XT.owner(aae.Container, HX, aac, aDB)
local xQ = aae:AddButton({
Title = 'TikTok • @rezhub.official',
Description = rU,
Avatar = '',
AvatarSize = aDA,
AccentColor = Color3.fromRGB(238, 29, 82),
Fallback = '♪',
Verified = false,
Callback = function()
aac(rU, 'TikTok')
end
})

XT.player(xN, s, di)
if di.WindowPortrait == true then
dL(ri.KeySystem).AttachPortrait(s, di)
end
local nB = aDt:AddBanner({
Title = 'Rez Hub Community',
Description = xM,
BannerHeight = HY and 96 or 124,
Avatar = '',
AvatarFallbackIcon = 'discord',
AvatarSize = HY and 54 or 64,
AvatarCorner = 16,
Verified = aDz,
Stats = {
{Text = '... ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = '... ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
},
ButtonText = e.Translate('JoinDiscordBtn') .. '  (' .. xM .. ')',
ButtonColor = Color3.fromRGB(88, 101, 242),
Callback = aDw
})

local Ia, aaf

local function aag(iu)
if not iu then
return
end
aaf = iu
local aDD = iu.name or 'Rez Hub Community'
local aDE = (iu.description and iu.description ~= '') and iu.description or xM
local aDF = {
{Text = e.FormatNumber(iu.online or 0) .. ' ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = e.FormatNumber(iu.members or 0) .. ' ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
}
nB:SetTitle(aDD)
nB:SetDesc(aDE)
nB:SetStats(aDF)

end
e.AddSignal(h.LanguageChanged, function()
local aDG = e.Translate('JoinDiscordBtn') .. '  (' .. xM .. ')'
nB:SetButtonText(aDG)

HZ(Ia)
aag(aaf)
end)

task.spawn(function()
while h.IntroPlaying do
task.wait(0.25)
end
task.wait(0.15)
local aah = e.FetchLanyardUser(HX)
if h.Unloaded or not xP.Parent then return end
Ia = aah
HZ(aah)
task.wait(0.2)
local nC = e.FetchDiscordInviteStats(xL)
if nC then
aag(nC)
if nC.iconUrl then
nB:SetAvatar(nC.iconUrl, 'dc_srv_icon_' .. xL)
end
if nC.bannerUrl then
nB:SetBanner(nC.bannerUrl, 'dc_srv_banner_' .. xL)
end
end
task.wait(0.2)
local fA = e.FetchSocialProfileMeta(rU)
if fA then
if fA.title and fA.title ~= '' then
xQ:SetTitle('TikTok • ' .. fA.title)
end
xQ:SetDesc((fA.summary and fA.summary ~= '') and fA.summary or rU)
if fA.image and fA.image ~= '' then
xQ:SetAvatar(fA.image, 'tt_av_rezhub')
end
else
xQ:SetDesc(rU)
end

local Ib = 0
while not h.Unloaded and xP.Parent do
task.wait(1)
Ib += 1
if h.Unloaded or not xP.Parent then break end
if xO.ContainerFrame and xO.ContainerFrame.Visible and s.Root.Visible then
aDC()
if Ib >= 15 then
Ib = 0
local aai = e.FetchLanyardUser(HX)
if xP.Parent and not h.Unloaded then
Ia = aai
HZ(aai)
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
local aDH = (typeof(dS.Title) == 'string' and dS.Title:lower():find('rez', 1, true)) and dS.Title or 'REZ HUB'
h:PlayIntro({
Title = aDH,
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

function h:SetLanguage(Ic)
e.Locale.Mode = (typeof(Ic) == 'string' and Ic ~= '') and Ic or 'Auto'
e.SaveSettings({LanguageMode = e.Locale.Mode})
e.UpdateLocale()
end

function h:SetAutoTranslate(aDI)
local aaj = aDI ~= false
e.SaveSettings({AutoTranslate = aaj})
e.SetAutoTranslate(aaj)
end

function h:Translate(aDJ, aDK)
return e.Translate(aDJ, aDK)
end

function h:RegisterTranslations(aDL, aDM)
e.RegisterTranslations(aDL, aDM)
end

function h:SetAssetBaseUrl(aak)
if typeof(aak) == 'string' then
e.AssetBaseUrl = aak
table.clear(e.CustomIconCache)
end
end

function h:SetStatus(biL, biM) end
h.SetActivity = h.SetStatus
function h:ClearStatus() end

function h:AddWindow(aDN)
return h:Window(aDN)
end

function h:CreateWindow(aDO)
return h:Window(aDO)
end

function h:CreateKaitun(aDP)
return dL(ri.Kaitun).New(h, aDP)
end
h.Kaitun = h.CreateKaitun
h.AddKaitun = h.CreateKaitun

function h:CreateKeyWindow(aDQ)
return dL(ri.KeySystem).New(h, aDQ)
end
h.KeyWindow = h.CreateKeyWindow
h.AddKeyWindow = h.CreateKeyWindow
h.CreateKeySystem = h.CreateKeyWindow

do


local function aal(xR, aDR)
if typeof(xR) ~= 'table' or typeof(isfile) ~= 'function' then return nil end
local aam = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not aam then return nil end
local xS = {}
local aDS = aDR or (typeof(shared) == 'table' and shared.RezLastUpdateScene)
for _, aan in ipairs(xR) do
if aan ~= aDS then table.insert(xS, aan) end
end
local rV = #xS > 0 and xS[math.random(1,#xS)] or xR[1]
if not rV then return nil end
if typeof(shared) == 'table' then shared.RezLastUpdateScene = rV end
local aao = aJ.path('videos/scene-' .. rV)
return {
Key = rV, Poster = aao .. '.jpg', Video = aao .. '.webm', Asset = aJ.asset or aam,
Size = {width=768, height=432},
Next = function(aDT) return aal(xR, aDT or rV) end
}
end

function h:BuildBannerV4(aap, aaq)
local aq = {}
for aDU, aDV in pairs(typeof(aaq) == 'table' and aaq or {}) do
aq[aDU] = aDV
end
local aar = tonumber(game and game.PlaceId) or 0
local aas = (typeof(aq.Fallback) == 'string' and aq.Fallback ~= '') and aq.Fallback
or (aar > 0 and ('rbxthumb://type=GameThumbnail&id=' .. tostring(aar) .. '&w=768&h=432') or '')
aq.BannerHeight = aq.BannerHeight or 'Auto'
aq.PopoutHeight = aq.PopoutHeight or 'Auto'
aq.PopoutMode = aq.PopoutMode or 'SceneSync'
aq.PopoutOverlapHeader = false
aq.PopoutFocusX = aq.PopoutFocusX or 0.5
aq.PopoutFocusY = aq.PopoutFocusY or 0
aq.Animated = aq.Animated ~= false

if aq.LoopGallery == nil then aq.LoopGallery = {'1', '2', '3', '4'} end
local xT = aal(aq.LoopGallery)
if xT then
aq.LoopScene = xT
aq.Banner = xT.Poster
aq.BackgroundFallback = aas
aq.BannerCacheKey = 'rez_video_' .. xT.Key
aq.PopoutMode = 'Standalone'
return aap:CreateBanner(aq)
end

aq.Banner = aas
aq.Animated = false
return aap:CreateBanner(aq)
end
end

function h:SetTheme(xU, aat)
if table.find(h.Themes, xU) then
h.Theme = xU
if h.CreatedWindow then
e.UpdateTheme(nil, not aat)
if not aat then
e.SaveSettings({Theme = xU})
end
end
h.ThemeChanged:Fire(xU)
end
end

function h:GetFontSize()
return e.FontSize or 14
end

function h:SetFontSize(aDW, aDX)
return e.SetFontSize(aDW, aDX)
end

function h:GetFontFamily()
return e.FontFamily or 'Default'
end

function h:SetFontFamily(aDY, aDZ)
return e.SetFontFamily(aDY, aDZ)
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
for _, Id in next, h.Connections do
local aEa = typeof(Id)
if aEa == 'RBXScriptConnection' and Id.Connected then
Id:Disconnect()
end
end
local aau, iv, Ie = TweenInfo.new(0.6666666666666666, Enum.EasingStyle.Quint), {}, false

local function kz(aEb, aEc)
local aav = aEb:IsA(aEc)
if aav then
Ie = true
end
return aav
end
for _, iw in next, h.GUI:GetDescendants() do
table.clear(iv)
if kz(iw, 'GuiObject') then
iv.BackgroundTransparency = 1
end
if kz(iw, 'ScrollingFrame') then
iv.ScrollBarImageTransparency = 1
end
if kz(iw, 'TextLabel') or kz(iw, 'TextBox') then
iv.TextStrokeTransparency = 1
iv.TextTransparency = 1
end
if kz(iw, 'UIStroke') then
iv.Transparency = 1
end
if kz(iw, 'ImageLabel') or kz(iw, 'ImageButton') then
iv.ImageTransparency = 1
end
if Ie then
Ie = false
azh:Create(iw, aau, iv):Play()
end
end
task.delay(aau.Time, function()
h.GUI:Destroy()
h.PostUnload:Fire(tick())
end)
end
end

function h:ToggleAcrylic(If)
if h.CreatedWindow then
if h.UseAcrylic then
h.Acrylic = If
h.CreatedWindow.AcrylicPaint.Model.Transparency = If and 0.98 or 1
if If then
Wv.Enable()
else
Wv.Disable()
end
end
end
end

function h:ToggleTransparency(aEd)
if h.CreatedWindow then
h.CreatedWindow.AcrylicPaint.Frame.Background.BackgroundTransparency = aEd and 0.35 or 0
end
end

function h:Notify(aEe)
return Wx:New(aEe)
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
local biN, aEf, Ig = g(4)
return (function(...)
local Ih = aEf.Parent.Parent
local aEg, nD, aaw = Ig(Ih.Packages.Flipper), Ig(Ih.Modules.Creator), Ig(Ih.Modules.Layout)
local nE, biO = nD.New, aEg.Spring.new
return function(biP, aEh, Ii)
local eI = {}
Ii = Ii or false
eI.Title = nE('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = aaw.IsMobile and 12 or 14,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
TextYAlignment = Enum.TextYAlignment.Center,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ThemeTag = {TextColor3 = 'Text'}
})
eI.HoverFrame = nE('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Hover'}
}, {nE('UICorner', {CornerRadius = UDim.new(0, 4)})})
eI.Frame = nE('TextButton', {
Size = UDim2.new(0, 0, 0, aaw.IsMobile and 28 or 32),
Parent = aEh,
ThemeTag = {BackgroundColor3 = 'DialogButton'}
}, {
nE('UICorner', {CornerRadius = UDim.new(0, 4)}),
nE('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = 0.65,
ThemeTag = {Color = 'DialogButtonBorder'}
}),
eI.HoverFrame,
eI.Title
})
local biQ, xV = nD.SpringMotor(1, eI.HoverFrame, 'BackgroundTransparency', Ii)
nD.AddSignal(eI.Frame.MouseEnter, function()
xV(0.97)
end)
nD.AddSignal(eI.Frame.MouseLeave, function()
xV(1)
end)
nD.AddSignal(eI.Frame.MouseButton1Down, function()
xV(1)
end)
nD.AddSignal(eI.Frame.MouseButton1Up, function()
xV(0.97)
end)
return eI
end
end)()
end,




[5] = function()
local biR, aEi, rW = g(5)
return (function(...)
local rX = aEi.Parent.Parent
local rY, aEj, dj, aax = rW(rX.Modules.Creator), rW(rX.Components.Button), rW(rX.Modules.Layout), rW(rX.Packages.Signal)
local eJ, nF = rY.New, {Window = nil}

function nF:Init(aEk)
nF.Window = aEk
return nF
end

function nF:Create()
local aj, Ij = {Buttons = 0, Closing = aax.new(), Closed = aax.new()}, rW(rX)
aj.TintFrame = eJ('TextButton', {
Text = '',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 1,
ZIndex = 20,
Parent = nF.Window.Root
}, {eJ('UICorner', {CornerRadius = UDim.new(0, 8)})})
local biS, aay = rY.SpringMotor(1, aj.TintFrame, 'BackgroundTransparency', true)
local aEl, aEm, aaz = dj.IsMobile and 24 or 40, dj.IsMobile and 16 or 40, dj.IsMobile and 48 or 70
aj.ButtonHolder = eJ('Frame', {
Size = UDim2.new(1, -aEl, 1, -aEm),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1
}, {
eJ('UIListLayout', {
Padding = UDim.new(0, dj.IsMobile and 8 or 10),
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
aj.ButtonHolderFrame = eJ('Frame', {
Size = UDim2.new(1, 0, 0, aaz),
Position = UDim2.new(0, 0, 1, -aaz),
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
eJ('Frame', {Size = UDim2.new(1, 0, 0, 1), ThemeTag = {BackgroundColor3 = 'DialogHolderLine'}}),
aj.ButtonHolder
})
aj.Title = eJ('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = 'Dialog',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = dj.IsMobile and 16 or 22,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(dj.IsMobile and 28 or 40), 0, dj.IsMobile and 18 or 22),
Position = UDim2.fromOffset(dj.IsMobile and 14 or 20, dj.IsMobile and 12 or 25),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
aj.Scale = eJ('UIScale', {Scale = 1})
local biT, aaA = rY.SpringMotor(1.1, aj.Scale, 'Scale')
aj.Root = eJ('CanvasGroup', {
Size = UDim2.fromOffset(dj.IsMobile and 240 or 300, dj.IsMobile and 126 or 165),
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
local biU, aaB = rY.SpringMotor(1, aj.Root, 'GroupTransparency')

function aj:Open()
Ij.DialogOpen = true
aj.Scale.Scale = 1.1
aay(0.75)
aaB(0)
aaA(1)
end

function aj:Close()
aj.Closing:Fire()
Ij.DialogOpen = false
aay(1)
aaB(1)
aaA(1.1)
aj.Root.UIStroke:Destroy()
task.wait(0.15)
aj.TintFrame:Destroy()
aj.Closed:Fire()
end

function aj:Button(Ik, Il)
aj.Buttons = aj.Buttons + 1
Ik = Ik or 'Button'
Il = Il or function() end
local Im = aEj('', aj.ButtonHolder, true)
Im.Title.Text = Ik
for _, aaC in next, aj.ButtonHolder:GetChildren() do
if aaC:IsA'TextButton' then
aaC.Size = UDim2.new(1 / aj.Buttons, -((aj.Buttons - 1) * (dj.IsMobile and 8 or 10) / aj.Buttons), 0, dj.IsMobile and 28 or 32)
end
end
rY.AddSignal(Im.Frame.MouseButton1Click, function()
Ij:SafeCallback(Il)
pcall(function()
aj:Close()
end)
end)
return Im
end
return aj
end
return nF
end)()
end,




[6] = function()
local biV, aEn, In = g(6)
return (function(...)
local xW = aEn.Parent.Parent
local aV, cb = In(xW.Modules.Creator), In(xW.Modules.Layout)
local dk = aV.New
return function(Io, Ip, aEo, aEp, dT)
local R = {CreatedAt = tick()}
dT = typeof(dT) == 'table' and dT or {}
local aEq = dT.LabelRightReserve or cb.Card.DefaultLabelRightReserve
R.TitleLabel = (dk('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = Io,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = cb.Card.TitleTextSize,
TextXAlignment = dT.TitleAlignment or Enum.TextXAlignment.Left,
TextYAlignment = dT.AutoTitleHeight and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextWrapped = dT.AutoTitleHeight == true,
AutomaticSize = dT.AutoTitleHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
Size = UDim2.new(1, 0, 0, cb.Card.TitleHeight),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
}))
R.DescLabel = (dk('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = Ip,
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = cb.Card.DescTextSize,
TextWrapped = true,
TextXAlignment = dT.DescriptionAlignment or Enum.TextXAlignment.Left,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, cb.Card.DescHeight),
ThemeTag = {TextColor3 = 'SubText'}
}))
local aaD = typeof(dT.Icon) == 'string' and dT.Icon ~= '' and dT.Icon or nil
local aaE = nil
local Iq = cb.Card.LeftInset
if aaD then
local Ir = cb.IsMobile and 14 or 16
local Is = Ir + (cb.IsMobile and 8 or 10)
local It = dk('ImageLabel', {
Name = 'ElementIconImage',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(Ir, Ir),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ImageColor3 = Color3.fromRGB(115, 192, 255),
ThemeTag = {ImageColor3 = 'Accent'}
}, {
dk('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(185, 228, 255), Color3.fromRGB(255, 255, 255))
})
})
pcall(function()
local Iu = In(xW.Modules.Icons)
if Iu and Iu.SetIcon then
Iu:SetIcon(It, aaD)
end
end)
aaE = dk('Frame', {
Name = 'ElementIconSlot',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, cb.Card.LeftInset, 0.5, 0),
Size = UDim2.fromOffset(Is, Is),
BackgroundColor3 = Color3.fromRGB(28, 64, 118),
BackgroundTransparency = 0.78
}, {
dk('UICorner', {CornerRadius = UDim.new(0, 6)}),
dk('UIStroke', {Transparency = 0.52, Thickness = 1, Color = Color3.fromRGB(92, 174, 255), ThemeTag = {Color = 'Accent'}}),
It
})
R.IconImage = It
Iq += Is + (cb.IsMobile and 8 or 10)
end
R.LabelHolder = (dk('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Iq, 0),
Size = UDim2.new(1, -(Iq + aEq), 0, 0)
}, {
dk('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}),
dk('UIPadding', {
PaddingBottom = UDim.new(0, cb.Card.BottomInset),
PaddingTop = UDim.new(0, cb.Card.TopInset)
}),
R.TitleLabel,
R.DescLabel
}))
R.IconHolder = aaE
R.Border = (dk('UIStroke', {
Transparency = 0.3,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = Color3.fromRGB(0, 0, 0),
ThemeTag = {Color = 'ElementBorder'}
}))
R.Frame = (dk('TextButton', {
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 0.82,
BackgroundColor3 = Color3.fromRGB(130, 130, 130),
Parent = aEo,
AutomaticSize = Enum.AutomaticSize.Y,
Text = '',
LayoutOrder = 7,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'}
}, {
dk('UICorner', {CornerRadius = UDim.new(0, cb.Card.Radius)}),
R.Border,
R.LabelHolder
}))
if R.IconHolder then
R.IconHolder.Parent = R.Frame
end

local xX, xY = Io, Ip

function R:SetTitle(aaF)
if xX == aaF and R.TitleLabel.Text ~= '' then return end
xX = aaF
local aaG = aV.TranslateRaw(xX)
if R.TitleLabel.Text ~= aaG then
R.TitleLabel.Text = aaG
end
end

function R:SetDesc(rZ)
if rZ == nil then
rZ = ''
end
if xY == rZ then return end
xY = rZ
local aaH = rZ ~= ''
if R.DescLabel.Visible ~= aaH then
R.DescLabel.Visible = aaH
end
local aaI = aV.TranslateRaw(xY)
if R.DescLabel.Text ~= aaI then
R.DescLabel.Text = aaI
end
end

function R:Destroy()
R.Frame:Destroy()
end
aV.BindFont(R.TitleLabel, cb.Card.TitleTextSize, {
maxCap = 22,
onResize = function(aEr)
R.TitleLabel.Size = UDim2.new(1, 0, 0, math.max(cb.Card.TitleHeight, aEr + 3))
end
})
aV.BindFont(R.DescLabel, cb.Card.DescTextSize, {maxCap = 20})
aV.BindLocale(R.TitleLabel, 'Text', function()
return aV.TranslateRaw(xX)
end)
aV.BindLocale(R.DescLabel, 'Text', function()
return aV.TranslateRaw(xY)
end)
R:SetTitle(Io)
R:SetDesc(Ip)
if aEp then
local _, biW, xZ = xW.Themes, aV.SpringMotor(aV.GetThemeProperty'ElementTransparency', R.Frame, 'BackgroundTransparency', false, true)
aV.AddSignal(R.Frame.MouseEnter, function()
xZ(aV.GetThemeProperty'ElementTransparency' - aV.GetThemeProperty'HoverChange')
end)
aV.AddSignal(R.Frame.MouseLeave, function()
xZ(aV.GetThemeProperty'ElementTransparency')
end)
aV.AddSignal(R.Frame.MouseButton1Down, function()
xZ(aV.GetThemeProperty'ElementTransparency' + aV.GetThemeProperty'HoverChange')
end)
aV.AddSignal(R.Frame.MouseButton1Up, function()
xZ(aV.GetThemeProperty'ElementTransparency' - aV.GetThemeProperty'HoverChange')
end)
end
return setmetatable(R, {
__newindex = function(aEs, ya, Iv)
if ya == 'Title' then
R:SetTitle(Iv)
elseif ya == 'Description' or ya == 'Desc' then
R:SetDesc(Iv)
end
return rawset(aEs, ya, Iv)
end
})
end
end)()
end,




[7] = function()
local biX, aaJ, kA = g(7)
return (function(...)
local nG = aaJ.Parent.Parent
local Iw, aaK, aEt, yb = kA(nG.Packages.Flipper), kA(nG.Modules.Creator), kA(nG.Modules.Acrylic), kA(nG.Modules.Layout)
local yc, biY, dU, aEu, sa = Iw.Spring.new, Iw.Instant.new, aaK.New, game:GetService'SoundService', {}

function sa:Init(aEv)
local sb = yb.Notification
sa.Holder = dU('Frame', {
Position = UDim2.new(1, -sb.Margin, 1, -sb.Margin),
Size = UDim2.new(0, sb.Width, 1, -sb.Margin),
AnchorPoint = Vector2.new(1, 1),
BackgroundTransparency = 1,
Parent = aEv
}, {
dU('UIListLayout', {
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
Padding = UDim.new(0, sb.ListPadding)
})
})
end

function sa:New(aL)
local ab, bz = {Closed = false}, yb.Notification
aL.Title = aL.Title or 'Title'
aL.Content = aL.Content or 'Content'
aL.SubContent = aL.SubContent or ''
aL.Duration = aL.Duration or nil
aL.Buttons = aL.Buttons or {}
aL.Sound = aL.Sound or {}
aL.Sound.Parent = aEu
aL.Sound.PlayOnRemove = true
ab.AcrylicPaint = aEt.AcrylicPaint()
ab.Title = dU('TextLabel', {
Position = UDim2.new(0, bz.TitleX, 0, bz.TitleY),
Text = aL.Title,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextSize = bz.TitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.new(1, -(bz.TitleX + bz.CloseSize + 8), 0, bz.TitleTextSize),
TextWrapped = true,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
ab.ContentLabel = dU('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = aL.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bz.ContentTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
AutomaticSize = Enum.AutomaticSize.Y,
Size = UDim2.new(1, 0, 0, bz.ContentTextSize),
BackgroundTransparency = 1,
TextWrapped = true,
ThemeTag = {TextColor3 = 'Text'}
})
ab.SubContentLabel = dU('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = aL.SubContent,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bz.ContentTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
AutomaticSize = Enum.AutomaticSize.Y,
Size = UDim2.new(1, 0, 0, bz.ContentTextSize),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextWrapped = true,
ThemeTag = {TextColor3 = 'SubText'}
})
ab.LabelHolder = dU('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(bz.TitleX, bz.ContentY),
Size = UDim2.new(1, -(bz.TitleX * 2), 0, 0)
}, {
dU('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, yb.IsMobile and 2 or 3)
}),
ab.ContentLabel,
ab.SubContentLabel
})
local aaL = dU('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(bz.CloseIconSize, bz.CloseIconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() kA(nG.Modules.Icons):SetIcon(aaL, kA(aaJ.Parent.Assets).Close) end)
ab.CloseButton = dU('TextButton', {
Text = '',
Position = UDim2.new(1, -bz.TitleX, 0, yb.IsMobile and 8 or 13),
Size = UDim2.fromOffset(bz.CloseSize, bz.CloseSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1
}, {aaL})
ab.Root = dU('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromScale(1, 0)}, {ab.AcrylicPaint.Frame, ab.Title, ab.CloseButton, ab.LabelHolder})
if aL.Content == '' then
ab.ContentLabel.Visible = false
end
if aL.SubContent == '' then
ab.SubContentLabel.Visible = false
end
ab.Holder = dU('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), Parent = sa.Holder}, {ab.Root})
local Ix = Iw.GroupMotor.new {Scale = 1, Offset = 60}
Ix:onStep(function(aaM)
ab.Root.Position = UDim2.new(aaM.Scale, aaM.Offset, 0, 0)
end)
aaK.AddSignal(ab.CloseButton.MouseButton1Click, function()
ab:Close()
end)

function ab:Open()
local aEw = ab.LabelHolder.AbsoluteSize.Y
ab.Holder.Size = UDim2.new(1, 0, 0, bz.BaseHeight + aEw)
if aL.Sound.SoundId then
ab.Sound = dU('Sound', aL.Sound)
if not ab.Sound.IsLoaded then
ab.Sound.Loaded:Wait()
end
ab.Sound:Destroy()
ab.Sound = nil
end
Ix:setGoal {Scale = yc(0, {frequency = 5}), Offset = yc(0, {frequency = 5})}
end

function ab:Close()
if not ab.Closed then
ab.Closed = true
task.spawn(function()
Ix:setGoal {Scale = yc(1, {frequency = 5}), Offset = yc(60, {frequency = 5})}
task.wait(0.4)
if kA(nG).UseAcrylic then
ab.AcrylicPaint.Model:Destroy()
end
ab.Holder:Destroy()
end)
end
end
ab:Open()
if aL.Duration then
task.delay(aL.Duration, function()
ab:Close()
end)
end
return ab
end
return sa
end)()
end,




[8] = function()
local biZ, aEx, aaN = g(8)
return (function(...)
local nH, aaO = game:GetService'TweenService', aEx.Parent.Parent
local ix, gB = aaN(aaO.Modules.Creator), aaN(aaO.Modules.Layout)
local eK = ix.New
return function(nI, aEy, iy, Iy, aEz)
local yd = typeof(nI) == 'table' and tostring(nI.Title or nI.Name or '') or tostring(nI or '')
local Iz = typeof(nI) == 'table' and nI.Icon or aEz
Iy = math.max(tonumber(Iy) or 0, 0)
local kB = gB.Sidebar
local sc, sd, Y = Iy * kB.SectionIndent, kB.SectionBaseHeight, {Collapsed = false, TargetHeight = 0}
Y.Layout = eK('UIListLayout', {Padding = UDim.new(0, kB.SectionPadding)})
Y.Container = eK('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, sd),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {eK('UIPadding', {PaddingLeft = UDim.new(0, kB.SectionPadding)}), Y.Layout})
local ye = eK('ImageLabel', {
Size = UDim2.fromOffset(gB.Card.IconSize, gB.Card.IconSize),
Position = UDim2.new(1, -gB.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Rotation = 0,
ThemeTag = {ImageColor3 = 'Text'}
})
if iy and iy.Utilities and iy.Utilities.Icons then
pcall(function() iy.Utilities.Icons:SetIcon(ye, 'chevron-down') end)
end
local IA = gB.IsMobile and 9 or 12
local IB = gB.IsMobile and 13 or 15
local aaP = typeof(Iz) == 'string' and Iz ~= ''
local yf = nil
if aaP then
yf = eK('ImageLabel', {
Name = 'SectionIcon',
Size = UDim2.fromOffset(IB, IB),
Position = UDim2.new(0, IA, 0.5, 0),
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
if iy and iy.Utilities and iy.Utilities.Icons then
pcall(function() iy.Utilities.Icons:SetIcon(yf, Iz) end)
end
end
local aaQ = aaP and (IA + IB + (gB.IsMobile and 6 or 8)) or IA
Y.TitleLabel = eK('TextLabel', {
RichText = true,
Text = ix.TranslateRaw(yd),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = kB.SectionTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(aaQ + (gB.IsMobile and 24 or 30)), 1, 0),
Position = UDim2.fromOffset(aaQ, 0),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
ix.BindFont(Y.TitleLabel, kB.SectionTextSize, {maxCap = 19, deltaScale = 0.65})
ix.BindLocale(Y.TitleLabel, 'Text', function()
return ix.TranslateRaw(yd)
end)

function Y:SetTitle(aEA)
yd = aEA
Y.TitleLabel.Text = ix.TranslateRaw(yd)
end
local IC = {
eK('UICorner', {CornerRadius = UDim.new(0, gB.Card.Radius)}),
eK('UIStroke', {Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}}),
Y.TitleLabel,
ye
}
if yf then
IC[#IC + 1] = yf
end
local aaR = eK('TextButton', {
Size = UDim2.new(1, 0, 0, kB.SectionHeaderHeight),
BackgroundTransparency = 0.88,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, IC)
Y.Root = eK('Frame', {
BackgroundTransparency = 1,
Size = UDim2.new(1, -sc, 0, sd),
Position = UDim2.fromOffset(sc, 0),
LayoutOrder = 7,
Parent = aEy,
ClipsDescendants = true
}, {aaR, Y.Container})

local function aEB()
Y.TargetHeight = Y.Layout.AbsoluteContentSize.Y
if not Y.Collapsed then
Y.Container.Size = UDim2.new(1, 0, 0, Y.TargetHeight)
Y.Root.Size = UDim2.new(1, -sc, 0, Y.TargetHeight + sd)
end
end
ix.AddSignal(Y.Layout:GetPropertyChangedSignal'AbsoluteContentSize', aEB)

function Y:Toggle()
Y.Collapsed = not Y.Collapsed
local nJ = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
if Y.Collapsed then
nH:Create(ye, nJ, {Rotation = -90}):Play()
nH:Create(Y.Container, nJ, {Size = UDim2.new(1, 0, 0, 0)}):Play()
nH:Create(Y.Root, nJ, {Size = UDim2.new(1, -sc, 0, sd)}):Play()
else
nH:Create(ye, nJ, {Rotation = 0}):Play()
nH:Create(Y.Container, nJ, {Size = UDim2.new(1, 0, 0, Y.TargetHeight)}):Play()
nH:Create(Y.Root, nJ, {Size = UDim2.new(1, -sc, 0, Y.TargetHeight + sd)}):Play()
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
ix.AddSignal(aaR.MouseButton1Click, function()
Y:Toggle()
end)
return Y
end
end)()
end,




[9] = function()
local bja, aEC, se = g(9)
return (function(...)
local sf = aEC.Parent.Parent
local aaS, au, bp, ID = se(sf.Packages.Flipper), se(sf.Modules.Creator), se(sf.Modules.Layout), game:GetService'TweenService'
local aM, aaT, bjb, m = au.New, aaS.Spring.new, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Window = nil,
Tabs = {},
UserTabs = {},
SelectedTab = 0,
SelectedItem = nil,
TabCount = 0,
SearchQuery = '',
SearchVisibility = {}
}

local function aED(aaU)
if typeof(aaU) ~= 'string' then
return ''
end
return (aaU:lower():gsub('^%s+', ''):gsub('%s+$', ''))
end

local function aaV(kC)
return kC:IsA'UIListLayout' or kC:IsA'UIPadding' or kC:IsA'UIGridLayout' or kC:IsA'UITableLayout' or kC:IsA'UIPageLayout' or kC:IsA'UIAspectRatioConstraint' or kC:IsA'UISizeConstraint'
end

local function kD(IE, aEE)
return typeof(IE) == 'string' and IE ~= '' and string.find(string.lower(IE), aEE, 1, true) ~= nil
end

local function aaW(kE, yg)
if kE:IsA'TextLabel' or kE:IsA'TextButton' or kE:IsA'TextBox' then
if kD(kE.Text, yg) then
return true
end
end
if kE:IsA'TextBox' and kD(kE.PlaceholderText, yg) then
return true
end
for _, nK in next, kE:GetDescendants() do
if nK:IsA'TextLabel' or nK:IsA'TextButton' or nK:IsA'TextBox' then
if kD(nK.Text, yg) then
return true
end
end
if nK:IsA'TextBox' and kD(nK.PlaceholderText, yg) then
return true
end
end
return false
end

local function yh(aaX, IF)
if aaX[IF] == nil then
aaX[IF] = IF.Visible
end
end

local function aaY(sg, aEF)
if typeof(sg) ~= 'string' or sg == '' then
return nil
end
return sg:find'^rbxasset[://|id://]' == nil and aEF.Utilities:GetIcon(sg) or {Image = sg, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero}
end

local function aaZ(aEG)
return aM('ScrollingFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Parent = aEG.ContainerHolder,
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
aM('UIListLayout', {Padding = UDim.new(0, bp.Page.ItemGap), SortOrder = Enum.SortOrder.LayoutOrder}),
aM('UIPadding', {
PaddingRight = UDim.new(0, bp.Page.PaddingRight),
PaddingLeft = UDim.new(0, bp.Page.PaddingLeft),
PaddingTop = UDim.new(0, bp.Page.PaddingTop),
PaddingBottom = UDim.new(0, bp.Page.PaddingBottom)
})
})
end

local function aba(IG)
local abb = IG.UIListLayout
au.AddSignal(abb:GetPropertyChangedSignal'AbsoluteContentSize', function()
local abc = UDim2.fromOffset(0, abb.AbsoluteContentSize.Y + 2)
if IG.CanvasSize ~= abc then
IG.CanvasSize = abc
end
end)
end

local function IH(iz, abd, abe, aEH, abf)
function iz:Section(aEI, aEJ)
local abg = iz.Type == 'Section' and ((iz.SectionDepth or 0) + 1) or 0
local gC, kF = {Type = 'Section', SectionDepth = abg}, se(sf.Components.Section)(aEI, aEH, abe, abg, aEJ)
gC.Container = kF.Container
gC.ScrollFrame = abf
gC.Toggle = function()
kF:Toggle()
end
gC.Expand = function()
kF:Expand()
end
gC.Collapse = function()
kF:Collapse()
end
gC.SetTitle = function(_, aEK)
kF:SetTitle(aEK)
end
iz.Container = kF.Container
IH(gC, abd, abe, kF.Container, abf)
setmetatable(gC, abd)
return gC
end
iz.CreateSection = iz.Section
iz.AddSection = iz.Section
end

local function abh()
for _, abi in next, m.Tabs do
abi.ContainerFrame.Visible = false
for _, aEL in next, abi.SubTabs do
aEL.ContainerFrame.Visible = false
end
end
end

local function nL(dl)
local sh, yi = dl.SubTabCount > 0 and (dl.Expanded or dl.SearchExpanded), 0
dl.Chevron.Visible = dl.SubTabCount > 0
dl.DropdownHitbox.Visible = dl.SubTabCount > 0
dl.Chevron.Rotation = sh and 0 or -90
local II = 0
for _, yj in next, dl.SubTabs do
local IJ = m.SearchQuery == '' or yj.SearchVisible ~= false
yj.Root.Visible = sh and IJ
yj.Frame.Visible = sh and IJ
if sh and IJ then
II += 1
yi += yj.Root.Size.Y.Offset
end
end
if II > 1 then
yi += dl.SubTabLayout.Padding.Offset * (II - 1)
end
dl.SubTabHolder.Visible = sh
dl.SubTabHolder.Size = UDim2.new(1, 0, 0, yi)
dl.Root.Size = UDim2.new(1, 0, 0, bp.Sidebar.TabHeight + yi)
end

local function si(cc)
local nM, yk, yl, IK = cc.SubTabCount > 0 and (cc.Expanded or cc.SearchExpanded), TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), 0, 0
cc.Chevron.Visible = cc.SubTabCount > 0
cc.DropdownHitbox.Visible = cc.SubTabCount > 0
for _, ym in next, cc.SubTabs do
local IL = m.SearchQuery == '' or ym.SearchVisible ~= false
ym.Root.Visible = nM and IL
ym.Frame.Visible = nM and IL
if nM and IL then
IK += 1
yl += ym.Root.Size.Y.Offset
end
end
if IK > 1 then
yl += cc.SubTabLayout.Padding.Offset * (IK - 1)
end
if nM then
cc.SubTabHolder.Visible = true
end
ID:Create(cc.Chevron, yk, {Rotation = nM and 0 or -90}):Play()
ID:Create(cc.SubTabHolder, yk, {Size = UDim2.new(1, 0, 0, yl)}):Play()
ID:Create(cc.Root, yk, {Size = UDim2.new(1, 0, 0, bp.Sidebar.TabHeight + yl)}):Play()
if not nM then
task.delay(yk.Time, function()
if not cc.Expanded and not cc.SearchExpanded then
cc.SubTabHolder.Visible = false
end
end)
end
end

local function aEM(IM, aEN, aEO)
if kD(IM.Name, aEN) or aEO then
return IM
end
for _, abj in next, IM.SubTabs do
if abj.SearchVisible then
return abj
end
end
return nil
end

local function abk(abl, aEP, yn, aEQ, bjc)
abl.Shadow = aM('Frame', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1,
Visible = false,
ZIndex = 1,
Parent = aEP
}, {aM('UICorner', {CornerRadius = aEQ})})
yn.ZIndex = 2
for _, IN in next, yn:GetDescendants() do
if IN:IsA'GuiObject' then
IN.ZIndex = math.max(IN.ZIndex, 3)
end
end
abl.SetElevation = function(bjd)
if yn.Position ~= UDim2.fromOffset(0, 0) then
yn.Position = UDim2.fromOffset(0, 0)
end
end
end

function m:Init(aER)
m.Window = aER
return m
end

function m:GetCurrentTabPos()
if not m.SelectedItem or not m.SelectedItem.Frame then
return 0
end
local aES, aET = m.Window.TabHolder.AbsolutePosition.Y, m.SelectedItem.Frame.AbsolutePosition.Y
return aET - aES
end

function m:RestoreSearch()
for yo, aEU in next, m.SearchVisibility do
if typeof(yo) == 'Instance' and yo.Parent and yo:IsA'GuiObject' then
yo.Visible = aEU
end
end
for _, yp in next, m.Tabs do
yp.SearchExpanded = false
yp.Root.Visible = true
for _, aEV in next, yp.SubTabs do
aEV.SearchVisible = nil
end
nL(yp)
end
table.clear(m.SearchVisibility)
end

function m:SelectItem(abm, bO)
local dV, dW = m.Window, m.Tabs[abm]
if not dW or not bO or not bO.Frame or bO.Frame.Visible == false then
return
end
if m.SelectedItem == bO and bO.ContainerFrame and bO.ContainerFrame.Visible then
return
end
local iA = m._prevTab
local gD = m._prevItem
m.SelectedTab = abm
m.SelectedItem = bO
m._prevTab = dW
m._prevItem = bO

if iA or gD then
if gD and gD ~= bO and gD ~= dW then
if gD.SetTransparency then gD.SetTransparency(0.99) end
if gD.SetElevation then gD.SetElevation(false) end
gD.Selected = false
end
if iA and iA ~= dW then
if iA.SetTransparency then iA.SetTransparency(0.97) end
if iA.SetElevation then iA.SetElevation(false) end
iA.Selected = false
end
else
for _, yq in next, m.Tabs do
yq.SetTransparency(0.97)
yq.SetElevation(false)
yq.Selected = false
for _, IO in next, yq.SubTabs do
IO.SetTransparency(0.99)
IO.SetElevation(false)
IO.Selected = false
end
end
end

if bO.Type == 'SubTab' then
dW.SetTransparency(0.84)
dW.SetElevation(false)
dW.Selected = true
bO.SetTransparency(0.72)
bO.SetElevation(true)
bO.Selected = true
dW.Expanded = true
nL(dW)
else
dW.SetTransparency(0.8)
dW.SetElevation(true)
dW.Selected = true
end
dV.TabDisplay.Text = bO.Name
m._animSeq = (m._animSeq or 0) + 1
dV.SelectorPosMotor:setGoal(aaT(m:GetCurrentTabPos(), {frequency = 9, dampingRatio = 1}))

if m._activeContainer and m._activeContainer ~= bO.ContainerFrame then
m._activeContainer.Visible = false
elseif not m._activeContainer then
abh()
end
bO.ContainerFrame.Visible = true
m._activeContainer = bO.ContainerFrame
if dV.ContainerAnim then
dV.ContainerAnim.Visible = false
end
if dV.ContainerHolder and dV.ContainerHolder.Parent ~= dV.ContainerCanvas then
dV.ContainerHolder.Parent = dV.ContainerCanvas
end
if dV.ContainerPosMotor then
dV.ContainerPosMotor:setGoal(aaS.Instant.new(6))
dV.ContainerPosMotor:setGoal(aaT(0, {frequency = 14, dampingRatio = 1}))
end
end

function m:SelectTab(IP)
local IQ = m.UserTabs[IP] or m.Tabs[IP]
if IQ then
local abn = IP
for aEW, aEX in next, m.Tabs do
if aEX == IQ then
abn = aEW
break
end
end
m:SelectItem(abn, IQ)
end
end

function m:ApplySearch(gE)
gE = aED(gE)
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
local IR, sj = false
for aEY = 1, m.TabCount do
local dX, yr, ys = m.Tabs[aEY], false, false
for _, sk in next, dX.ContainerFrame:GetChildren() do
if sk:IsA'GuiObject' and not aaV(sk) then
local abo = aaW(sk, gE)
yh(m.SearchVisibility, sk)
sk.Visible = abo
yr = yr or abo
end
end
for _, sl in next, dX.SubTabs do
local IS = false
for _, sm in next, sl.ContainerFrame:GetChildren() do
if sm:IsA'GuiObject' and not aaV(sm) then
local abp = aaW(sm, gE)
yh(m.SearchVisibility, sm)
sm.Visible = abp
IS = IS or abp
end
end
sl.SearchVisible = kD(sl.Name, gE) or IS
ys = ys or sl.SearchVisible
yh(m.SearchVisibility, sl.Root)
end
local abq = kD(dX.Name, gE) or yr or ys
yh(m.SearchVisibility, dX.Frame)
dX.Frame.Visible = abq
dX.Root.Visible = abq
dX.SearchExpanded = ys
nL(dX)
if not sj then
sj = aEM(dX, gE, yr)
end
if m.SelectedItem == dX and dX.Frame.Visible then
IR = true
else
for _, abr in next, dX.SubTabs do
if m.SelectedItem == abr and abr.Root.Visible then
IR = true
end
end
end
end
if not sj then
abh()
m.Window.TabDisplay.Text = au.Translate('NoResults')
return
end
if not IR then
for abs, IT in next, m.Tabs do
if sj == IT then
m:SelectItem(abs, IT)
return
end
for _, abt in next, IT.SubTabs do
if sj == abt then
m:SelectItem(abs, abt)
return
end
end
end
end
end

function m:New(aEZ, aFa, aFb, nN)
local nO, iB, bF = se(sf), m.Window, bp.Sidebar
local yt, dm = nO.Elements, aaY(aFa, nO)
nN = typeof(nN) == 'table' and nN or {}
local IU = nN.IsSystem == true
local IV = nN.LocaleKey
m.TabCount = m.TabCount + 1
local nP = m.TabCount
local abu = aEZ
local abv = IV and au.Translate(IV) or au.TranslateRaw(abu)
local k = {
Selected = false,
Expanded = false,
SearchExpanded = false,
RawName = abu,
LocaleKey = IV,
Name = abv,
IsSystem = IU,
Type = 'Tab',
SubTabs = {},
SubTabCount = 0
}
if not IU then
m.UserTabs[#m.UserTabs + 1] = k
end
local aFc = nN.LayoutOrder or (IU and 999999 or #m.UserTabs)
k.Root = aM('Frame', {
Size = UDim2.new(1, 0, 0, bF.TabHeight),
BackgroundTransparency = 1,
Parent = aFb,
LayoutOrder = aFc,
ClipsDescendants = true
})
k.TitleLabel = aM('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = dm ~= nil and UDim2.new(0, bp.IsMobile and 26 or 38, 0.5, 0) or UDim2.new(0, bp.IsMobile and 8 or 14, 0.5, 0),
Text = abv,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bF.TabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bp.IsMobile and -36 or -54, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'Text'}
})
au.BindFont(k.TitleLabel, bF.TabTextSize, {maxCap = 17, deltaScale = 0.5})
au.BindLocale(k.TitleLabel, 'Text', function()
local IW = k.LocaleKey and au.Translate(k.LocaleKey) or au.TranslateRaw(k.RawName)
k.Name = IW
if m.SelectedItem == k and m.SearchQuery == '' and iB and iB.TabDisplay then
iB.TabDisplay.Text = IW
end
return IW
end)
k.Frame = aM('TextButton', {
Size = UDim2.new(1, 0, 0, bF.TabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.97,
Parent = k.Root,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
aM('UICorner', {CornerRadius = UDim.new(0, bF.TabCorner)}),
aM('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
k.TitleLabel,
aM('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bF.TabIconSize, bF.TabIconSize),
Position = UDim2.new(0, bp.IsMobile and 8 or 12, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = dm and dm.ImageRectOffset or Vector2.zero,
ImageRectSize = dm and dm.ImageRectSize or Vector2.zero,
Image = dm and dm.Image or nil,
ImageColor3 = (dm and dm.Colored) and Color3.new(1, 1, 1) or Color3.fromRGB(115, 192, 255),
ZIndex = 3,
ThemeTag = if dm and dm.Colored then nil else {ImageColor3 = 'Accent'}
}, (dm and dm.Colored) and {} or {
aM('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(190, 232, 255), Color3.fromRGB(255, 255, 255))
})
})
})
abk(k, k.Root, k.Frame, UDim.new(0, bF.TabCorner), 0.86)
local abw = bp.IsMobile and 12 or 14
k.Chevron = aM('ImageLabel', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -(bp.IsMobile and 8 or 12), 0.5, 0),
Size = UDim2.fromOffset(abw, abw),
BackgroundTransparency = 1,
Visible = false,
Rotation = -90,
ZIndex = 3,
Parent = k.Frame,
ThemeTag = {ImageColor3 = 'SubText'}
})
nO.Utilities.Icons:SetIcon(k.Chevron, 'chevron-down')
local abx = bp.IsMobile and 24 or 32
k.DropdownHitbox = aM('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.fromOffset(abx, abx),
BackgroundTransparency = 1,
Text = '',
Visible = false,
ZIndex = 4,
Parent = k.Frame
})
k.SubTabLayout = aM('UIListLayout', {Padding = UDim.new(0, bp.IsMobile and 2 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
k.SubTabHolder = aM('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, bF.TabHeight),
BackgroundTransparency = 1,
Visible = false,
Parent = k.Root,
ClipsDescendants = true
}, {aM('UIPadding', {PaddingLeft = UDim.new(0, bF.SubTabIndent)}), k.SubTabLayout})
au.AddSignal(k.SubTabLayout:GetPropertyChangedSignal'AbsoluteContentSize', function()
nL(k)
end)
k.ContainerFrame = aaZ(iB)
aba(k.ContainerFrame)
k.Motor, k.SetTransparency = au.SpringMotor(0.97, k.Frame, 'BackgroundTransparency')

function k:ToggleSubTabs()
if k.SubTabCount == 0 then
return
end
if k.Expanded and m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nP, k)
end
k.Expanded = not k.Expanded
si(k)
end

function k:ExpandSubTabs()
if k.SubTabCount == 0 or k.Expanded then
return
end
k.Expanded = true
si(k)
end

function k:CollapseSubTabs()
if not k.Expanded then
return
end
if m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nP, k)
end
k.Expanded = false
si(k)
end
au.AddSignal(k.Frame.MouseEnter, function()
k.SetTransparency(k.Selected and 0.72 or 0.9)
end)
au.AddSignal(k.Frame.MouseLeave, function()
k.SetTransparency(k.Selected and 0.8 or 0.97)
end)
au.AddSignal(k.Frame.MouseButton1Down, function()
k.SetTransparency(0.66)
end)
au.AddSignal(k.Frame.MouseButton1Up, function()
if k.Selected and m.SelectedItem ~= k then
k.SetTransparency(0.86)
else
k.SetTransparency(k.Selected and 0.72 or 0.9)
end
end)
au.AddSignal(k.Frame.MouseButton1Click, function()
m:SelectItem(nP, k)
end)
au.AddSignal(k.DropdownHitbox.MouseButton1Click, function()
k:ToggleSubTabs()
end)
m.Tabs[nP] = k
k.Container = k.ContainerFrame
k.ScrollFrame = k.ContainerFrame
IH(k, yt, nO, k.ContainerFrame, k.ContainerFrame)

function k:SubTab(yu)
assert(typeof(yu) == 'table', 'SubTab - Missing config table')
assert(yu.Title, 'SubTab - Missing Title')
k.SubTabCount = k.SubTabCount + 1
local aby = yu.Title
local abz, iC, P = k.SubTabCount, aaY(yu.Icon, nO), {RawName = aby, Name = au.TranslateRaw(aby), Type = 'SubTab', ParentTab = k, SearchVisible = nil}
P.Root = aM('Frame', {
Size = UDim2.new(1, 0, 0, bF.SubTabHeight),
BackgroundTransparency = 1,
Parent = k.SubTabHolder,
Visible = false,
LayoutOrder = abz
})
P.TitleLabel = aM('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = iC ~= nil and UDim2.new(0, bp.IsMobile and 24 or 34, 0.5, 0) or UDim2.new(0, bp.IsMobile and 8 or 14, 0.5, 0),
Text = P.Name,
RichText = true,
TextColor3 = Color3.fromRGB(220, 220, 220),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = bF.SubTabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bp.IsMobile and -26 or -34, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'SubText'}
})
au.BindFont(P.TitleLabel, bF.SubTabTextSize, {maxCap = 15, deltaScale = 0.5})
au.BindLocale(P.TitleLabel, 'Text', function()
local IX = au.TranslateRaw(P.RawName)
P.Name = IX
if m.SelectedItem == P and m.SearchQuery == '' and iB and iB.TabDisplay then
iB.TabDisplay.Text = IX
end
return IX
end)
P.Frame = aM('TextButton', {
Size = UDim2.new(1, 0, 0, bF.SubTabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.99,
Parent = P.Root,
Visible = false,
ThemeTag = {BackgroundColor3 = 'Tab'},
Text = ''
}, {
aM('UICorner', {CornerRadius = UDim.new(0, bF.SubTabCorner)}),
aM('UIStroke', {Transparency = 0.55, ThemeTag = {Color = 'InElementBorder'}}),
P.TitleLabel,
aM('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bF.SubTabIconSize, bF.SubTabIconSize),
Position = UDim2.new(0, bp.IsMobile and 8 or 14, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = iC and iC.ImageRectOffset or Vector2.zero,
ImageRectSize = iC and iC.ImageRectSize or Vector2.zero,
Image = iC and iC.Image or nil,
Visible = iC ~= nil,
ZIndex = 3,
ThemeTag = {ImageColor3 = 'SubText'}
})
})
abk(P, P.Root, P.Frame, UDim.new(0, bF.SubTabCorner), 0.9)
P.ContainerFrame = aaZ(iB)
aba(P.ContainerFrame)
P.Motor, P.SetTransparency = au.SpringMotor(0.99, P.Frame, 'BackgroundTransparency')
au.AddSignal(P.Frame.MouseEnter, function()
P.SetTransparency(P.Selected and 0.72 or 0.9)
end)
au.AddSignal(P.Frame.MouseLeave, function()
P.SetTransparency(P.Selected and 0.8 or 0.99)
end)
au.AddSignal(P.Frame.MouseButton1Down, function()
P.SetTransparency(0.68)
end)
au.AddSignal(P.Frame.MouseButton1Up, function()
P.SetTransparency(P.Selected and 0.72 or 0.9)
end)
au.AddSignal(P.Frame.MouseButton1Click, function()
k.Expanded = true
si(k)
m:SelectItem(nP, P)
end)

function P:Select()
k.Expanded = true
si(k)
m:SelectItem(nP, P)
end
P.Container = P.ContainerFrame
P.ScrollFrame = P.ContainerFrame
IH(P, yt, nO, P.ContainerFrame, P.ContainerFrame)
setmetatable(P, yt)
k.SubTabs[abz] = P
nL(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return P
end
k.CreateSubTab = k.SubTab
k.AddSubTab = k.SubTab
setmetatable(k, yt)
nL(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return k
end
return m
end)()
end,




[10] = function()
local bje, aFd, IY = g(10)
return (function(...)
local aFe, IZ = game:GetService'TextService', aFd.Parent.Parent
local bjf, gF, sn = IY(IZ.Packages.Flipper), IY(IZ.Modules.Creator), IY(IZ.Modules.Layout)
local nQ = gF.New
return function(aFf, dY)
local ag, iD, Ja = {}, sn.IsMobile and 6 or 10, sn.IsMobile and -3 or -5
dY = dY or false
ag.Input = nQ('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = sn.Card.ControlTextSize,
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
ag.Container = nQ('Frame', {
BackgroundTransparency = 1,
ClipsDescendants = true,
Position = UDim2.new(0, iD, 0, 0),
Size = UDim2.new(1, -(iD * 2), 1, 0)
}, {ag.Input})
ag.Indicator = nQ('Frame', {
Size = UDim2.new(1, -(iD * 2), 0, 2),
Position = UDim2.new(0, iD, 1, Ja),
AnchorPoint = Vector2.new(0, 1),
BackgroundTransparency = dY and 1 or 0.4,
ThemeTag = {BackgroundColor3 = dY and 'InputIndicator' or 'DialogInputLine'}
})
ag.Frame = nQ('Frame', {
Size = UDim2.new(0, 0, 0, sn.Card.ControlHeight),
BackgroundTransparency = dY and 0.8 or 0.08,
Parent = aFf,
ThemeTag = {BackgroundColor3 = dY and 'Input' or 'DialogInput'}
}, {
nQ('UICorner', {CornerRadius = UDim.new(0, sn.Card.Radius)}),
nQ('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = dY and 0.35 or 0.45,
ThemeTag = {Color = dY and 'InElementBorder' or 'DialogButtonBorder'}
}),
ag.Indicator,
ag.Container
})

local function so()
local nR, Jb = 2, ag.Container.AbsoluteSize.X
if not ag.Input:IsFocused() or ag.Input.TextBounds.X <= Jb - 2 * nR then
ag.Input.Position = UDim2.new(0, nR, 0, 0)
else
local abA = ag.Input.CursorPosition
if abA ~= -1 then
local aFg = string.sub(ag.Input.Text, 1, abA - 1)
local Jc = aFe:GetTextSize(aFg, ag.Input.TextSize, ag.Input.Font, Vector2.new(math.huge, math.huge)).X
local abB = ag.Input.Position.X.Offset + Jc
if abB < nR then
ag.Input.Position = UDim2.fromOffset(nR - Jc, 0)
elseif abB > Jb - nR - 1 then
ag.Input.Position = UDim2.fromOffset(Jb - Jc - nR - 1, 0)
end
end
end
end
task.spawn(so)
gF.AddSignal(ag.Input:GetPropertyChangedSignal'Text', so)
gF.AddSignal(ag.Input:GetPropertyChangedSignal'CursorPosition', so)
gF.AddSignal(ag.Input.Focused, function()
so()
ag.Indicator.Size = UDim2.new(1, -(iD * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, iD, 1, Ja)
ag.Indicator.BackgroundTransparency = 0
gF.OverrideTag(ag.Frame, {BackgroundColor3 = dY and 'InputFocused' or 'DialogHolder'})
gF.OverrideTag(ag.Indicator, {BackgroundColor3 = 'Accent'})
end)
gF.AddSignal(ag.Input.FocusLost, function()
so()
ag.Indicator.Size = UDim2.new(1, -(iD * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, iD, 1, Ja)
ag.Indicator.BackgroundTransparency = dY and 1 or 0.4
gF.OverrideTag(ag.Frame, {BackgroundColor3 = dY and 'Input' or 'DialogInput'})
gF.OverrideTag(ag.Indicator, {BackgroundColor3 = dY and 'InputIndicator' or 'DialogInputLine'})
end)
return ag
end
end)()
end,




[11] = function()
local bjg, aFh, Jd = g(11)
return (function(...)
local Je = aFh.Parent.Parent
local gG, Jf = Jd(Je.Modules.Creator), Jd(Je.Modules.Layout)
local dZ, sp = gG.New, gG.AddSignal
return function(eL)
local bA, nS, bG = {}, Jd(Je), Jf.TitleBar

local function Jg(sq, aFi, aFj, aFk, aFl)
local ea = {Callback = aFl or function() end, OnDebounce = false}
local abC = dZ('ImageLabel', {
Image = typeof(sq) == 'table' and sq.Image or '',
Size = UDim2.fromOffset(bG.IconSize, bG.IconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Name = 'Icon',
ThemeTag = {ImageColor3 = 'Text'}
})
if typeof(sq) == 'string' and sq ~= '' then
pcall(function() nS.Utilities.Icons:SetIcon(abC, sq) end)
end
ea.Frame = dZ('TextButton', {
Size = UDim2.fromOffset(bG.ButtonSize, bG.ButtonSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 0.9,
Parent = aFj,
Position = aFi,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
dZ('UICorner', {CornerRadius = UDim.new(0, bG.ButtonCorner)}),
dZ('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
abC
})
local bjh, yv = gG.SpringMotor(0.9, ea.Frame, 'BackgroundTransparency')
sp(ea.Frame.MouseEnter, function()
yv(0.82)
end)
sp(ea.Frame.MouseLeave, function()
yv(0.9, true)
end)
sp(ea.Frame.MouseButton1Down, function()
yv(0.72)
end)
sp(ea.Frame.MouseButton1Up, function()
yv(0.82)
end)
sp(ea.Frame.MouseButton1Click, function(...)
if not ea.OnDebounce then
ea.OnDebounce = true
task.delay(aFk, rawset, ea, 'OnDebounce', false)
ea.Callback(...)
end
end)
return ea
end
bA.Frame = dZ('Frame', {Size = UDim2.new(1, 0, 0, bG.Height), BackgroundTransparency = 1, Parent = eL.Parent}, {
dZ('Frame', {
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})
bA.TitleHolder = dZ('Frame', {
Size = UDim2.new(1, -bG.TitleRightReserve, 1, 0),
Parent = bA.Frame,
Position = UDim2.new(0, bG.TitleLeft, 0, 0),
ClipsDescendants = true,
BackgroundTransparency = 1
}, {
dZ('UIListLayout', {
Padding = UDim.new(0, Jf.IsMobile and 5 or 6),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local abD = Jf.IsMobile and 18 or 24
local aFm = eL.Logo ~= false
bA.Logo = dZ('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(abD, abD),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ResampleMode = Enum.ResamplerMode.Default,
Image = '',
Visible = false,
Parent = bA.TitleHolder
}, {dZ('UICorner', {CornerRadius = UDim.new(0, 5)})})
if aFm then
task.spawn(function()
local Jh, kG
if typeof(eL.Logo) == 'string' and eL.Logo ~= '' or typeof(eL.Logo) == 'number' then
Jh, kG = gG.ResolveImageAsset(tostring(eL.Logo), 'Rez/logo')
else
kG = gG.EnsureDefaultLogoAsset()
Jh = kG ~= nil and kG ~= ''
end
if Jh and typeof(kG) == 'string' and kG ~= '' and bA.Logo.Parent then
bA.Logo.Image = kG
bA.Logo.Visible = true
end
end)
end
bA.Title = dZ('TextLabel', {
RichText = true,
LayoutOrder = 1,
Text = eL.Title,
Parent = bA.TitleHolder,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bG.TitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bA.SubTitle = dZ('TextLabel', {
RichText = true,
LayoutOrder = 2,
Text = eL.SubTitle,
Parent = bA.TitleHolder,
TextTransparency = 0.18,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = bG.SubTitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bA.CloseButton = Jg(nS.Utilities:GetIcon'Close', UDim2.new(1, -bG.RightMargin, 0, bG.ButtonTop), bA.Frame, 0, function()
nS.CreatedWindow:Dialog {
Title = gG.Translate('CloseTitle'),
Content = gG.Translate('CloseConfirm'),
Buttons = {{Title = gG.Translate('Yes'), Callback = nS.Destroy}, {Title = gG.Translate('No')}}
}
end)
bA.MaxButton = Jg(nS.Utilities:GetIcon'Max', UDim2.new(1, -(bG.RightMargin + bG.ButtonPitch), 0, bG.ButtonTop), bA.Frame, 0, function()
eL.Window.Maximize(not eL.Window.Maximized)
end)
bA.MinButton = Jg(nS.Utilities:GetIcon'Min', UDim2.new(1, -(bG.RightMargin + bG.ButtonPitch * 2), 0, bG.ButtonTop), bA.Frame, 0, function()
eL.Window:Minimize()
end)
return bA
end
end)()
end,




[12] = function()
local bji, yw, dn = g(12)
return (function(...)
local nT = yw.Parent.Parent
local eb, j, aFn, iE, yx, abE, sr = dn(nT.Packages.Flipper), dn(nT.Modules.Creator), dn(nT.Modules.Acrylic), dn(nT.Modules.Layout), dn(nT.Packages.Signal), dn(yw.Parent.Assets), yw.Parent
local abF, V, aFo = dn(sr.Button), dn(nT), game:GetService'HttpService'
local ss, yy, aFp, st, gH, i = V.Utilities:Clone(game:GetService'UserInputService'), V.Utilities:Clone(game:GetService'Players').LocalPlayer:GetMouse(), V.Utilities:Clone(game:GetService'Workspace').CurrentCamera, eb.Spring.new, eb.Instant.new, j.New
return function(bq)
assert(typeof(bq.Mobile) == 'table', "Config key 'Mobile' must be a table!")
assert(typeof(bq.Mobile.GetIcon) == 'function', "Mobile Config key 'GetIcon' must be a function!")
assert(typeof(bq.Mobile.Size) == 'UDim2', "Mobile Config key 'Size' must be a UDim2!")
local Ji, cJ = game:GetService'Players', game:GetService'TweenService'
local aFq, aFr = game:GetService'RunService', game:GetService'Stats'
local z, br, cK, gI = iE.IsMobile, iE.Window, iE.Sidebar, iE.TitleBar
local Jj, aFs = iE.ResolveWindowSize(bq.Size, bq.MinSize)
local abG = iE.GetViewportSize()
local bs, c, Jk, abH, abI, su = Ji.LocalPlayer, {
Minimized = false,
OnMinimized = yx.new(),
PostMinimized = yx.new(),
Maximized = false,
OnMaximized = yx.new(),
PostMaximized = yx.new(),
Size = Jj,
MinSize = aFs,
CurrentPos = 0,
TabWidth = 0,
Position = UDim2.fromOffset(math.max(0, math.floor((abG.X - Jj.X.Offset) / 2)), math.max(0, math.floor((abG.Y - Jj.Y.Offset) / 2)))
}, false
local yz, abJ = false
local abK = false
c.AcrylicPaint = aFn.AcrylicPaint()
c.TabWidth = z and math.min(bq.TabWidth or br.DefaultTabWidth, 100) or (bq.TabWidth or br.DefaultTabWidth)
local Jl, aFt = math.floor(cK.TabHeight / 2), z and 12 or 18
local sv, yA, abL, aFu, cL = cK.SearchHeight, cK.SearchGap, cK.PlayerCardHeight, cK.PlayerCardGap, (typeof(bq.Config) == 'table' and typeof(bq.Config.Profile) == 'table' and {(bq.Config.Profile)} or {{}})[1]
local aFv = typeof(bq.SubTitle) == 'string' and bq.SubTitle:match('discord%.gg/([%w%-_]+)')
local Jm = aFv or 'rezhub'
local bjj = (typeof(cL.DiscordTitle) == 'string' and {(cL.DiscordTitle)} or {'Discord Hub'})[1]
local Jn = (typeof(cL.DiscordInvite) == 'string' and {(cL.DiscordInvite)} or {'discord.gg/' .. Jm})[1]
local aFw = (typeof(cL.DiscordInviteUrl) == 'string' and {(cL.DiscordInviteUrl)} or {'https://discord.gg/' .. Jm})[1]
local nU = aFw:match('discord%.gg/([%w%-_]+)') or Jn:match('discord%.gg/([%w%-_]+)') or Jm
local bjk, bjl, bjm, bjn, aFx, Jo, abM = (typeof(cL.OwnerLabel) == 'string' and {(cL.OwnerLabel)} or {'Owner'})[1], (typeof(cL.Owner) == 'string' and {(cL.Owner)} or {'rez'})[1], (typeof(cL.CoOwnerLabel) == 'string' and {(cL.CoOwnerLabel)} or {'Discord'})[1], (typeof(cL.CoOwner) == 'string' and {(cL.CoOwner)} or {'discord.gg/' .. nU})[1], sv + yA + Jl, i('Frame', {
Size = UDim2.fromOffset(3, 0),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(z and 3 or 6, Jl),
AnchorPoint = Vector2.new(0, 0.5),
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {i('UICorner', {CornerRadius = UDim.new(0, 2)})}), i('Frame', {
Size = UDim2.fromOffset(20, 20),
BackgroundTransparency = 1,
Position = UDim2.new(1, -20, 1, -20),
ZIndex = 15
})
c.TabHolder = i('ScrollingFrame', {
Size = UDim2.new(1, 0, 1, -(sv + yA)),
Position = UDim2.fromOffset(0, sv + yA),
BackgroundTransparency = 1,
ScrollBarImageTransparency = 0.9,
ScrollBarThickness = 2,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0),
ScrollingDirection = Enum.ScrollingDirection.Y
}, {i('UIListLayout', {Padding = UDim.new(0, cK.TabListPadding), SortOrder = Enum.SortOrder.LayoutOrder})})
local Jp = i('Frame', {
Size = UDim2.new(1, -(br.SidebarInset * 2), 1, -(br.SidebarInset * 2)),
Position = UDim2.fromOffset(br.SidebarInset, br.SidebarInset),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {c.TabHolder, Jo})
local nV, yB = br.OuterMargin, br.TopOffset
local yC, gJ = i('Frame', {
Size = UDim2.new(0, c.TabWidth + (nV * 2), 1, -(yB + nV)),
Position = UDim2.new(0, nV, 0, yB),
BackgroundTransparency = 0.16,
ClipsDescendants = true,
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, z and 8 or 12)}),
i('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'InElementBorder'}}),
Jp
}), dn(sr.Textbox)(Jp, true)
gJ.Frame.Size = UDim2.new(1, 0, 0, sv)
gJ.Frame.Position = UDim2.fromOffset(0, 0)
j.BindLocale(gJ.Input, 'PlaceholderText', 'FindSetting')
gJ.Input.Text = ''
gJ.Input.TextSize = z and 11 or 13
gJ.Container.Position = UDim2.fromOffset(z and 18 or 22, 0)
gJ.Container.Size = UDim2.new(1, z and -22 or -28, 1, 0)
local abN = z and 12 or 14
local abO = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 6 or 7, 0.5, 0),
Size = UDim2.fromOffset(abN, abN),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'SubText'}
})
V.Utilities.Icons:SetIcon(abO, 'search')
abO.Parent = gJ.Frame
c.SearchBox = gJ
c.PlayerCard = i('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, 0),
Size = UDim2.new(1, 0, 0, abL),
BackgroundTransparency = 0.22,
Parent = Jp,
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
local abP = z and 24 or 36
c.PlayerAvatar = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 7 or 12, 0.5, 0),
Size = UDim2.fromOffset(abP, abP),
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
Text = bs and bs.DisplayName or j.Translate('PlayerFallbackName'),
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
Text = bs and (`@{bs.Name}`) or j.Translate('UnavailableText'),
TextSize = z and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = z and 9 or 11})})
c.PlayerMeta.Parent = c.PlayerCard
local yD, yE, abQ, bjo, aFy, aFz = true, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), bs and bs.DisplayName or j.Translate('PlayerFallbackName'), bs and (`@{bs.Name}  \u{2022}  ID {bs.UserId}`) or j.Translate('UnavailableText'), c.PlayerCard.UIStroke, c.PlayerCard.UIScale

local function Jq(Jr)
c.PlayerAvatar.Image = Jr
if c.ProfileAvatar then
c.ProfileAvatar.Image = Jr
end
if c.ProfileAvatarFallback then
c.ProfileAvatarFallback.ImageTransparency = Jr ~= '' and 1 or 0
end
end

local function abR(aFA)
return j.CopyToClipboard(aFA)
end

local function Js()
local aFB, abS = j.OpenDiscordInvite(nU)
V:Notify {
Title = 'Discord',
Content = aFB and (`{j.Translate('DiscordOpeningNotice')}: {abS}`) or (`{abS} ({j.Translate('ClipboardUnsupported')})`),
Duration = 4
}
end

local function Jt(aFC)
return tostring(aFC or ''):match'^%s*(.-)%s*$'
end

local function aFD()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function abT()
if typeof(identifyexecutor) == 'function' then
local aFE, abU = pcall(identifyexecutor)
if aFE and abU then
return tostring(abU)
end
end
return 'Unknown'
end

local function aFF(Ju, aFG, abV, aFH)
local abW = aFD()
if typeof(abW) ~= 'function' then
return false, 'HTTP requests are not supported by this executor.'
end
local aFI = {
embeds = {
{
title = `Script {Ju}: {abV}`,
color = Ju == 'Suggest' and 16766720 or 16740488,
fields = {
{name = 'Name Script', value = abV, inline = false},
{
name = Ju == 'Suggest' and 'Suggest' or 'Report Bug',
value = aFH,
inline = false
},
{name = 'Executor', value = abT(), inline = false}
},
footer = {text = 'Time: ' .. os.date'%c'}
}
}
}
local aFJ, sw = pcall(abW, {
Url = aFG,
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = aFo:JSONEncode(aFI)
})
if not aFJ then
return false, tostring(sw)
end
if typeof(sw) == 'table' then
local yF = tonumber(sw.StatusCode or sw.Status)
if yF and (yF < 200 or yF >= 300) then
return false, sw.Body or `Request failed ({yF}).`
end
end
return true
end

local function abX()
local abY = sv + yA
if not yD then
abY += abL + aFu
end
c.PlayerCard.Visible = not yD
c.TabHolder.Size = UDim2.new(1, 0, 1, -abY)
end

local function abZ()
if yD then
return
end
yD = true
abX()
end

local function sx(aca)
local Jv, Jw, Jx, Jy = 0.22, 0.35, 1, 0.35
if aca == 'hover' then
Jv = 0.14
Jw = 0.18
Jx = 1.02
Jy = 0.05
elseif aca == 'pressed' then
Jv = 0.08
Jw = 0
Jx = 0.985
Jy = 0
end
cJ:Create(c.PlayerCard, yE, {BackgroundTransparency = Jv}):Play()
cJ:Create(aFy, yE, {Transparency = Jw}):Play()
cJ:Create(aFz, yE, {Scale = Jx}):Play()
cJ:Create(c.PlayerCardAccent, yE, {BackgroundTransparency = Jy}):Play()
end
abX()
sx'default'
if bs then
task.spawn(function()
local aFK, acb, aFL = pcall(function()
return Ji:GetUserThumbnailAsync(bs.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aFK and acb then
Jq(acb)
if not aFL then
task.wait(0.25)
local aFM, acc = pcall(function()
return Ji:GetUserThumbnailAsync(bs.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aFM and acc then
Jq(acc)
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
TextSize = cK.TabDisplayTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(br.ContentInsetX * 2), 0, cK.TabDisplayHeight),
Position = UDim2.fromOffset(z and br.ContentInsetX or 22, cK.TabDisplayY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
j.BindFont(c.TabDisplay, cK.TabDisplayTextSize, {maxCap = 28, deltaScale = 0.5})
c.TabMeta = i('TextLabel', {
RichText = true,
Text = j.Translate('WorkspaceMeta'),
TextTransparency = 0.1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = cK.TabMetaTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(br.ContentInsetX * 2), 0, cK.TabMetaHeight),
Position = UDim2.fromOffset(z and br.ContentInsetX or 22, cK.TabMetaY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = cK.TabMetaTextSize})})
j.BindLocale(c.TabMeta, 'Text', 'WorkspaceMeta')
c.ContainerHolder = i('Frame', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1})
c.ContainerAnim = i('CanvasGroup', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false})
c.ContainerCanvas = i('Frame', {
Size = UDim2.new(1, -(br.ContentInsetX * 2), 1, -(br.ContentInsetTop + br.ContentInsetBottom)),
Position = UDim2.fromOffset(br.ContentInsetX, br.ContentInsetTop),
BackgroundTransparency = 1
}, {c.ContainerAnim, c.ContainerHolder})
c.PopoutOverlay = i('Frame', {
Name = 'PopoutOverlay',
Position = UDim2.fromOffset(br.ContentInsetX, 2),
Size = UDim2.new(1, -(br.ContentInsetX * 2), 1, -(2 + br.ContentInsetBottom)),
BackgroundTransparency = 1,
ClipsDescendants = true,
Active = false,
Selectable = false,
ZIndex = 8
})
local yG = i('Frame', {
Size = UDim2.new(1, -(c.TabWidth + nV * 4), 1, -(yB + nV)),
Position = UDim2.fromOffset(c.TabWidth + nV * 3, yB),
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
Parent = bq.Parent
}, {c.AcrylicPaint.Frame, yC, yG, abM})
local Jz = i('UIGradient', {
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
local sy = i('Frame', {
Name = 'SheenSweep',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 9
}, {Jz})
local aFN = i('UIGradient', {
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
i('UIStroke', {Thickness = 1, Transparency = 0.45, Color = Color3.fromRGB(255, 255, 255)}, {aFN}),
sy
})
local JA = false
task.spawn(function()
while not JA and c.Root and c.Root.Parent do
task.wait(16)
if JA or not c.Root or not c.Root.Parent then break end
if c.Root.Visible and not c.Minimized then
Jz.Offset = Vector2.new(-1.35, 0)
sy.Visible = true
local aFO, acd = pcall(function()
return cJ:Create(Jz, TweenInfo.new(3.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Offset = Vector2.new(1.35, 0)})
end)
if aFO and acd then acd:Play() end
task.wait(3.7)
if sy and sy.Parent then
sy.Visible = false
end
end
end
end)
c.ToggleScreenGui = nil
c.ToggleButton = nil
c.ToggleGlow = nil
c.ToggleBorderFrame = nil
c.TitleBar = dn(yw.Parent.TitleBar) {Title = bq.Title, SubTitle = bq.SubTitle, Logo = bq.Config and bq.Config.Logo, Parent = c.Root, Window = c}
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
local aFP = z and 5 or 7
local ace = gI.ProfileOffset - gI.ProfileButtonSize - aFP
c.DiscordStatusButton = i('TextButton', {
Name = 'DiscordStatusPill',
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, ace, 0.5, 0),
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
local aFQ = i('ImageLabel', {
Name = 'DiscordIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(z and 12 or 14, z and 12 or 14),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(88, 101, 242),
ScaleType = Enum.ScaleType.Fit,
Parent = c.DiscordStatusButton
})
V.Utilities.Icons:SetIcon(aFQ, 'discord')
i('Frame', {
Name = 'OnlineDot',
LayoutOrder = 2,
Size = UDim2.fromOffset(z and 5 or 6, z and 5 or 6),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = c.DiscordStatusButton
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
local sz = i('TextLabel', {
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
local function acf()
if c.TitleBar and c.TitleBar.TitleHolder and c.DiscordStatusButton then
local aFR = math.abs(ace) + math.ceil(c.DiscordStatusButton.AbsoluteSize.X) + (z and 14 or 22)
c.TitleBar.TitleHolder.Size = UDim2.new(1, -aFR, 1, 0)
end
end
local function acg(yH)
if not sz or not sz.Parent then
return
end
if yH and yH.members then
local ach = j.FormatNumber(yH.online)
local aci = j.FormatNumber(yH.members)
if z or c.Size.X.Offset < 610 then
sz.Text = `{ach} • {aci}`
else
sz.Text = `{ach} {j.Translate('DiscordOnlineWord')} • {aci} {j.Translate('DiscordMembersWord')}`
end
else
sz.Text = Jn
end
acf()
end
j.AddSignal(c.DiscordStatusButton:GetPropertyChangedSignal'AbsoluteSize', acf)
j.AddSignal(V.LanguageChanged, function()
acg(j.DiscordCache and j.DiscordCache[nU])
end)
j.AddSignal(c.DiscordStatusButton.MouseEnter, function()
cJ:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseLeave, function()
cJ:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.14}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseButton1Click, Js)
task.spawn(function()
local acj = true
while c.Root and c.Root.Parent do
local aFS = j.FetchDiscordInviteStats(nU, not acj)
acj = false
acg(aFS)
task.wait(90)
end
end)
c.ProfileAvatar = c.ProfileButton.Avatar
c.ProfileAvatarFallback = c.ProfileButton.FallbackIcon
V.Utilities.Icons:SetIcon(c.ProfileAvatarFallback, 'user-round')
Jq(c.PlayerAvatar.Image)
if V.UseAcrylic then
c.AcrylicPaint.AddParent(c.Root)
end
local nW, kH = eb.GroupMotor.new {X = c.Size.X.Offset, Y = c.Size.Y.Offset}, eb.GroupMotor.new {X = c.Position.X.Offset, Y = c.Position.Y.Offset}
c.SelectorPosMotor = eb.SingleMotor.new(0)
c.SelectorSizeMotor = eb.SingleMotor.new(0)
c.ContainerBackMotor = eb.SingleMotor.new(0)
c.ContainerPosMotor = eb.SingleMotor.new(0)
nW:onStep(function(ack)
c.Root.Size = UDim2.new(0, ack.X, 0, ack.Y)
end)
kH:onStep(function(acl)
c.Root.Position = UDim2.new(0, acl.X, 0, acl.Y)
end)
local yI, JB = 0, tick()
c.SelectorPosMotor:onStep(function(JC)
Jo.Position = UDim2.new(0, z and 3 or 6, 0, JC + aFx)
local acm = tick()
local aFT = math.max(acm - JB, 0.004)
if yI ~= nil then
c.SelectorSizeMotor:setGoal(st((math.abs(JC - yI) / (aFT * 60)) + aFt, {frequency = 8, dampingRatio = 1}))
yI = JC
end
JB = acm
end)
c.SelectorSizeMotor:onStep(function(aFU)
Jo.Size = UDim2.new(0, 3, 0, aFU)
end)
c.ContainerBackMotor:onStep(function(aFV)
c.ContainerAnim.GroupTransparency = aFV
end)
c.ContainerPosMotor:onStep(function(aFW)
c.ContainerHolder.Position = UDim2.fromOffset(0, aFW)
end)
local cn = 0
function c:PlayEntranceAnim(aFX, aFY, aFZ)
if not c.Root or not c.Root.Parent then
return
end
local acn = aFX or 0.34
local aco = c.Root:FindFirstChild('_RezIntroScale')
if aco then
aco:Destroy()
end
local yJ = i('UIScale', {
Name = '_RezIntroScale',
Scale = aFY or 0.90,
Parent = c.Root
})
local JD, JE = c.Position.X.Offset, c.Position.Y.Offset
if c.Maximized then
JD, JE = 0, cn
end
local aGa = JE + (aFZ or (z and 14 or 22))
kH:setGoal {X = gH(JD), Y = gH(aGa)}
kH:step(0)
kH:setGoal {
X = st(JD, {frequency = 7.5, dampingRatio = 0.9}),
Y = st(JE, {frequency = 7.5, dampingRatio = 0.9})
}
cJ:Create(yJ, TweenInfo.new(acn, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
task.delay(acn + 0.05, function()
if yJ and yJ.Parent then
yJ:Destroy()
end
end)
end
if bq.Config and bq.Config.Intro == false then
c:PlayEntranceAnim(0.36, 0.90, z and 14 or 22)
end
local yK, yL
local JF = c.Size
function c:SetPortraitMargin(aGb)
local fB = c.Root.Parent.AbsoluteSize
if fB.X <= 0 or fB.Y <= 0 then fB = iE.GetViewportSize() end
cn = math.clamp(aGb, 0, math.max(0,fB.Y - 192))
local aGc = math.max(1, fB.Y - cn - 8)
local sA = math.min(JF.X.Offset, fB.X)
local sB = math.min(JF.Y.Offset, aGc)
local JG = math.clamp(c.Position.X.Offset, 0, math.max(0,fB.X-sA))
local JH = math.clamp(c.Position.Y.Offset, cn, math.max(cn,fB.Y-sB))
c.Position = UDim2.fromOffset(JG,JH)
if c.Maximized then
yK, yL = sA,sB
sA,sB,JG,JH = fB.X,fB.Y-cn,0,cn
end
c.Size = UDim2.fromOffset(sA,sB)
nW:setGoal {X=gH(sA),Y=gH(sB)}
kH:setGoal {X=gH(JG),Y=gH(JH)}
end
c.Maximize = function(kI, aGd, acp)
c.OnMaximized:Fire(tick())
c.Maximized = kI
V.Utilities.Icons:SetIcon(c.TitleBar.MaxButton.Frame.Icon, kI and abE.Restore or abE.Max)
if kI then
yK = c.Size.X.Offset
yL = c.Size.Y.Offset
end
local acq = cn > 0 and c.Root.Parent.AbsoluteSize or aFp.ViewportSize
local acr, acs = kI and acq.X or yK, kI and (acq.Y-cn) or yL
nW:setGoal {
X = eb[acp and 'Instant' or 'Spring'].new(acr, {frequency = 6}),
Y = eb[acp and 'Instant' or 'Spring'].new(acs, {frequency = 6})
}
c.Size = UDim2.fromOffset(acr, acs)
if not aGd then
kH:setGoal {
X = st(kI and 0 or c.Position.X.Offset, {frequency = 6}),
Y = st(kI and cn or c.Position.Y.Offset, {frequency = 6})
}
end
c.PostMaximized:Fire(tick())
end
j.AddSignal(c.TitleBar.Frame.InputBegan, function(sC)
if sC.UserInputType == Enum.UserInputType.MouseButton1 or sC.UserInputType == Enum.UserInputType.Touch then
Jk = true
abI = sC.Position
su = c.Root.Position
if c.Maximized then
su = UDim2.fromOffset(yy.X - (yy.X * ((yK - 100) / c.Root.AbsoluteSize.X)), yy.Y - (yy.Y * (yL / c.Root.AbsoluteSize.Y)))
end
sC.Changed:Connect(function()
if sC.UserInputState == Enum.UserInputState.End then
Jk = false
end
end)
end
end)
j.AddSignal(c.TitleBar.Frame.InputChanged, function(JI)
if JI.UserInputType == Enum.UserInputType.MouseMovement or JI.UserInputType == Enum.UserInputType.Touch then
abH = JI
end
end)
j.AddSignal(abM.InputBegan, function(JJ)
if JJ.UserInputType == Enum.UserInputType.MouseButton1 or JJ.UserInputType == Enum.UserInputType.Touch then
yz = true
abJ = JJ.Position
end
end)
j.AddSignal(ss.InputChanged, function(sD)
if sD == abH and Jk then
local JK = sD.Position - abI
c.Position = UDim2.fromOffset(su.X.Offset + JK.X, cn > 0 and math.clamp(su.Y.Offset + JK.Y, cn, math.max(cn, c.Root.Parent.AbsoluteSize.Y - 44)) or (su.Y.Offset + JK.Y))
kH:setGoal {X = gH(c.Position.X.Offset), Y = gH(c.Position.Y.Offset)}
if c.Maximized then
c.Maximize(false, true, true)
end
end
if (sD.UserInputType == Enum.UserInputType.MouseMovement or sD.UserInputType == Enum.UserInputType.Touch) and yz then
local aGe, act, acu = sD.Position - abJ, c.Size, iE.GetViewportSize()
local aGf, JL = z and math.max(c.MinSize.X, acu.X) or 2048, z and math.max(c.MinSize.Y, acu.Y) or 2048
local acv = Vector3.new(act.X.Offset, act.Y.Offset, 0) + Vector3.new(1, 1, 0) * aGe
if cn > 0 then JL = math.max(1,c.Root.Parent.AbsoluteSize.Y - cn) end
local yM = Vector2.new(math.clamp(acv.X, c.MinSize.X, aGf), math.clamp(acv.Y, math.min(JL, c.MinSize.Y), JL))
JF = UDim2.fromOffset(yM.X, yM.Y)
nW:setGoal {X = eb.Instant.new(yM.X), Y = eb.Instant.new(yM.Y)}
end
end)
j.AddSignal(ss.InputEnded, function(aGg)
if yz == true or aGg.UserInputType == Enum.UserInputType.Touch then
yz = false
c.Size = UDim2.fromOffset(nW:getValue().X, nW:getValue().Y)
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
if not abK then
local aGh = V.MinimizeKeybind and V.MinimizeKeybind.Value or typeof(V.MinimizeKey) == 'string' and V.MinimizeKey or V.MinimizeKey.Name
abK = true
V:Notify {
Title = j.Translate('InterfaceTitle'),
Content = string.format(j.Translate('MinimizeNotice'), tostring(V.Utilities:Prettify(aGh))),
Duration = 6
}
end
c.PostMinimized:Fire(tick(), c.Root.Visible)
end
j.AddSignal(ss.InputBegan, function(yN)
if type(V.MinimizeKeybind) == 'table' and V.MinimizeKeybind.Type == 'Keybind' and not ss:GetFocusedTextBox() then
if yN.KeyCode.Name == V.MinimizeKeybind.Value or yN.KeyCode.Name == V.MinimizeKeybind.Value.Name then
c:Minimize()
end
elseif (yN.KeyCode == V.MinimizeKey or yN.KeyCode.Name == V.MinimizeKey) and not ss:GetFocusedTextBox() then
c:Minimize()
end
end)

function c:Destroy()
JA = true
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
local JM = dn(sr.Dialog):Init(c)

function c:Dialog(yO)
local gK = JM:Create()
gK.Title.Text = yO.Title
local acw, acx = c.Size.X.Offset, c.Size.Y.Offset
local JN = math.min(z and 240 or 300, math.max(200, acw - 24))
local acy = math.max(JN, math.min(620, acw - (z and 28 or 120)))
local yP = math.min(z and 126 or 165, math.max(108, acx - 20))
local acz = math.max(yP, acx - (z and 20 or 24))
local JO, aGi = z and 14 or 20, z and 38 or 60
local acA = i('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = yO.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = z and 12 or 14,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
AutomaticSize = Enum.AutomaticSize.Y,
TextWrapped = true,
Size = UDim2.new(1, -(JO * 2), 0, 0),
Position = UDim2.fromOffset(JO, aGi),
BackgroundTransparency = 1,
Parent = gK.Root,
ClipsDescendants = false,
ThemeTag = {TextColor3 = 'Text'}
})
i('UISizeConstraint', {MinSize = Vector2.new(JN, yP), MaxSize = Vector2.new(acy, acz), Parent = gK.Root})
local acB = math.clamp(acA.TextBounds.X + (JO * 2), JN, acy)
gK.Root.Size = UDim2.fromOffset(acB, yP)
task.wait()
gK.Root.Size = UDim2.fromOffset(acB, math.clamp(acA.TextBounds.Y + (z and 104 or 150), yP, acz))
for _, acC in next, yO.Buttons do
gK:Button(acC.Title, acC.Callback)
end
gK:Open()
if yO.Yield then
gK.Closed:Wait()
end
return gK
end

function c:OpenFeedbackDialog(cM)
local acD, acE = c.Size.X.Offset, c.Size.Y.Offset
local aG = z or acD < 610 or acE < 465
local acF = math.max(260, acD - (aG and 24 or 210))
local acG = math.max(220, acE - (aG and 20 or 165))
local acH = math.min(aG and 280 or 400, acF)
local acI = math.min(aG and 230 or 300, acG)
local aC, aGj, acJ, JP, JQ = JM:Create(), math.clamp(acF, acH, 460), math.clamp(acG, acI, 340), false, true
local gL, aGk, aGl = aG and 12 or 18, aG and 10 or 16, aG and 15 or 18
local aGm, aGn, aGo = aG and 34 or 48, aG and 16 or 18, aG and 11 or 12
local aGp, aGq = aG and 54 or 76, aG and 28 or 34
local acK, JR, acL = aG and 88 or 120, aG and 46 or 58, aG and 32 or 40
local aGr = aG and math.max(60, acJ - JR - acK - 8) or 110
aC.Title.Text = cM.Title
aC.Root.Size = UDim2.fromOffset(aGj, acJ)
aC.Root.BackgroundTransparency = 0.08
aC.Root.UIStroke.Color = cM.StrokeColor
aC.Root.UIStroke.Transparency = 0.2
aC.Root.ClipsDescendants = true
aC.Title.Position = UDim2.fromOffset(gL, aGk)
aC.Title.Size = UDim2.new(1, -(gL * 2), 0, aG and 20 or 24)
aC.Title.TextSize = aGl
i('UISizeConstraint', {MinSize = Vector2.new(acH, acI), MaxSize = Vector2.new(460, 340), Parent = aC.Root})
i('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(10, 13, 19),
BackgroundTransparency = 0.06,
ZIndex = 0,
Parent = aC.Root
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
Position = UDim2.fromOffset(gL, aGm),
Size = UDim2.new(1, -(gL * 2), 0, aGn),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = cM.Description,
TextSize = aGo,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(209, 213, 222),
Parent = aC.Root
})
local iF = dn(sr.Textbox)(aC.Root, false)
iF.Frame.Size = UDim2.new(1, -(gL * 2), 0, aGq)
iF.Frame.Position = UDim2.fromOffset(gL, aGp)
iF.Input.PlaceholderText = j.Translate('ScriptNamePlaceholder')
iF.Input.ClearTextOnFocus = false
iF.Input.Text = bq.Title or ''
iF.Input.Size = UDim2.new(1, -8, 1, 0)
iF.Input.Position = UDim2.fromOffset(4, 0)
local aGs = i('Frame', {
Size = UDim2.new(1, -(gL * 2), 0, aGr),
Position = UDim2.fromOffset(gL, acK),
BackgroundTransparency = 0.08,
Parent = aC.Root,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Transparency = 0.45, ThemeTag = {Color = 'DialogButtonBorder'}})
})
local acM = i('TextBox', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(aG and 8 or 12, aG and 8 or 10),
Size = UDim2.new(1, aG and -16 or -24, 1, aG and -16 or -20),
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = '',
PlaceholderText = cM.PlaceholderText,
TextSize = aG and 11 or 13,
ClearTextOnFocus = false,
MultiLine = true,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ThemeTag = {TextColor3 = 'Text', PlaceholderColor3 = 'SubText'},
Parent = aGs
})
aC.ButtonHolderFrame.BackgroundTransparency = 1
aC.ButtonHolderFrame.Frame.BackgroundColor3 = cM.StrokeColor
aC.ButtonHolderFrame.Frame.BackgroundTransparency = 0.9
aC.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, JR)
aC.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -JR)
aC.ButtonHolder.Size = UDim2.new(1, -(gL * 2), 0, acL)
aC.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local ec, eM = abF('', aC.ButtonHolder, true), abF('', aC.ButtonHolder, true)
ec.Title.Text = j.Translate('Send')
eM.Title.Text = j.Translate('Cancel')
for _, yQ in next, {ec, eM} do
yQ.Frame.Size = UDim2.new(0.5, -5, 0, acL)
yQ.Frame.UICorner.CornerRadius = UDim.new(0, aG and 8 or 10)
yQ.Frame.UIStroke.Transparency = 0.28
yQ.Title.TextSize = aG and 11 or 12
end
ec.Frame.BackgroundTransparency = 0
ec.Frame.BackgroundColor3 = cM.ButtonColor
ec.Frame.UIStroke.Color = cM.StrokeColor
ec.Title.TextColor3 = cM.ButtonTextColor
ec.HoverFrame.BackgroundTransparency = 1
eM.Frame.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
eM.Frame.BackgroundTransparency = 0.14
eM.Frame.UIStroke.Color = Color3.fromRGB(145, 153, 166)
eM.Title.TextColor3 = Color3.fromRGB(215, 220, 230)
eM.HoverFrame.BackgroundTransparency = 1

local function acN(nX)
JP = nX
ec.Title.Text = nX and j.Translate('Sending') or j.Translate('Send')
ec.Frame.Active = not nX
eM.Frame.Active = not nX
ec.Frame.AutoButtonColor = false
eM.Frame.AutoButtonColor = false
ec.Frame.BackgroundTransparency = nX and 0.12 or 0
eM.Frame.BackgroundTransparency = nX and 0.3 or 0.14
end
j.AddSignal(ec.Frame.MouseButton1Click, function()
if JP then
return
end
local acO, acP = Jt(iF.Input.Text), Jt(acM.Text)
if acO == '' or acP == '' then
V:Notify {
Title = cM.TypeName,
Content = j.Translate('FillBothFields'),
Duration = 4
}
return
end
acN(true)
task.spawn(function()
local acQ, aGt = aFF(cM.TypeName, cM.WebhookUrl, acO, acP)
task.defer(function()
if JQ then
acN(false)
end
V:Notify {
Title = cM.TypeName,
Content = acQ and string.format(j.Translate('SentSuccess'), cM.TypeName) or (aGt or string.format(j.Translate('SentFailed'), string.lower(cM.TypeName))),
Duration = 4
}
if acQ and JQ then
acM.Text = ''
end
end)
end)
end)
j.AddSignal(eM.Frame.MouseButton1Click, function()
if JP then
return
end
JQ = false
aC:Close()
end)
aC:Open()
end
j.AddSignal(c.PlayerVisibilityToggle.MouseButton1Click, function()
abZ()
end)
j.AddSignal(c.PlayerDismissButton.MouseButton1Click, function()
abZ()
end)
j.AddSignal(c.PlayerCardButton.MouseEnter, function()
sx'hover'
end)
j.AddSignal(c.PlayerCardButton.MouseLeave, function()
sx'default'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Down, function()
sx'pressed'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Up, function()
sx'hover'
end)

local function acR()
local aGu = (c.Root and c.Root.AbsoluteSize.X > 0) and c.Root.AbsoluteSize.X or c.Size.X.Offset
local aGv = (c.Root and c.Root.AbsoluteSize.Y > 0) and c.Root.AbsoluteSize.Y or c.Size.Y.Offset
local JS, JT = math.floor(aGu), math.floor(aGv)
local C = z or JS < 560 or JT < 410
local acS = math.clamp(JS - (C and 20 or 160), math.min(280, math.max(240, JS - 12)), 500)
local JU = math.clamp(JT - (C and 18 or 140), math.min(276, math.max(240, JT - 12)), 380)
local gM = C and 10 or 16
local acT = C and 34 or 48
local acU = C and 48 or 64
local JV = C and 40 or 52
local acV = C and 28 or 34
local yR = C and 5 or 8
local acW = C and 26 or 32
local JW = acT + acU + yR
local aGw = math.max(96, JU - JV - JW - yR)
local sE = C and 5 or 6
local JX = math.clamp(math.floor((aGw - acW - yR - (sE * 2)) / 3), 28, 48)
local acX = (JX * 3) + (sE * 2)
local aGx = JW + acX + yR

local av = JM:Create()
av.Title.Text = j.Translate('ProfileDetails')
av.Root.Size = UDim2.fromOffset(acS, JU)
av.Root.BackgroundTransparency = 0.06
av.Root.UIStroke.Color = Color3.fromRGB(70, 78, 92)
av.Root.UIStroke.Transparency = 0.35
av.Root.ClipsDescendants = true
av.Title.Position = UDim2.fromOffset(gM, C and 10 or 14)
av.Title.Size = UDim2.new(1, -(gM * 2), 0, C and 20 or 24)
av.Title.TextSize = C and 14 or 16
i('UISizeConstraint', {MinSize = Vector2.new(math.min(280, acS), math.min(250, JU)), MaxSize = Vector2.new(520, 400), Parent = av.Root})
i('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(16, 18, 24),
BackgroundTransparency = 0.06,
ZIndex = 0,
Parent = av.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)})
})


local yS = i('Frame', {
Size = UDim2.new(1, -(gM * 2), 0, acU),
Position = UDim2.fromOffset(gM, acT),
BackgroundColor3 = Color3.fromRGB(24, 27, 35),
BackgroundTransparency = 0.15,
Parent = av.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Color = Color3.fromRGB(58, 66, 80), Transparency = 0.45, Thickness = 1})
})
local JY = C and 36 or 44
local acY = i('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(JY, JY),
Position = UDim2.new(0, C and 8 or 12, 0.5, 0),
BackgroundColor3 = Color3.fromRGB(32, 36, 46),
Parent = yS
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(82, 92, 110), Transparency = 0.35, Thickness = 1})
})
i('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
Parent = acY
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 0, 1, 0),
Size = UDim2.fromOffset(C and 9 or 11, C and 9 or 11),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = acY
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(24, 27, 35), Thickness = 2})
})

local yT = (C and 8 or 12) + JY + (C and 10 or 12)
local JZ = bs and ('@' .. bs.Name) or j.Translate('UnavailableText')
local yU = bs and tostring(bs.UserId) or '0'
local aGy = bs and tonumber(bs.AccountAge) or 0
local aGz = abT()

i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yT, C and 8 or 11),
Size = UDim2.new(1, -(yT + (C and 76 or 106)), 0, C and 18 or 22),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = abQ,
TextSize = C and 13 or 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(244, 246, 250),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yS
})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yT, C and 27 or 34),
Size = UDim2.new(1, -(yT + (C and 76 or 106)), 0, C and 14 or 16),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = `{JZ}  •  ID {yU}`,
TextSize = C and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(152, 160, 174),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yS
})

local bjp = i('Frame', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, C and -8 or -12, 0.5, 0),
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, C and 22 or 24),
BackgroundColor3 = Color3.fromRGB(34, 39, 50),
Parent = yS
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(72, 82, 98), Transparency = 0.4, Thickness = 1}),
i('UIPadding', {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}),
i('TextLabel', {
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromScale(0, 1),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aGz,
TextSize = C and 10 or 11,
TextColor3 = Color3.fromRGB(215, 222, 234)
})
})


local aGA = i('Frame', {
Position = UDim2.fromOffset(gM, JW),
Size = UDim2.new(1, -(gM * 2), 0, acX),
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = av.Root
}, {
i('UIGridLayout', {
CellSize = UDim2.new(0.5, -(math.ceil(sE / 2) + 1), 0, JX),
CellPadding = UDim2.fromOffset(sE, sE),
FillDirectionMaxCells = 2,
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local function nY(aGB, aGC, aGD, aGE, aGF, acZ)
local iG = i('TextButton', {
LayoutOrder = aGB,
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(22, 25, 33),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = aGA
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Color = Color3.fromRGB(52, 59, 72), Transparency = 0.48, Thickness = 1})
})
local sF = JX <= 32
local aGG = i('ImageLabel', {
Position = UDim2.fromOffset(C and 8 or 10, sF and 4 or (C and 5 or 7)),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(145, 155, 172),
Parent = iG
})
V.Utilities.Icons:SetIcon(aGG, aGC)
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 26, sF and 3 or (C and 4 or 6)),
Size = UDim2.new(1, -(C and 30 or 34), 0, 14),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aGD,
TextSize = C and 9 or 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 150, 165),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iG
})
local aGH = i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 8 or 10, sF and 14 or (C and 17 or 21)),
Size = UDim2.new(1, -(C and 16 or 20), 0, sF and 15 or (C and 16 or 19)),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aGE,
TextSize = sF and 11 or (C and 11 or 13),
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = aGF or Color3.fromRGB(238, 242, 248),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iG
})
if acZ then
j.AddSignal(iG.MouseEnter, function()
cJ:Create(iG, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(30, 34, 45)}):Play()
end)
j.AddSignal(iG.MouseLeave, function()
cJ:Create(iG, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(22, 25, 33)}):Play()
end)
j.AddSignal(iG.MouseButton1Click, acZ)
end
return aGH
end

local function ada()
local aGI, adb = pcall(function()
return aFr.Network.ServerStatsItem['Data Ping']:GetValue()
end)
if aGI and typeof(adb) == 'number' then
return math.max(0, math.floor(adb + 0.5))
end
return nil
end

nY(1, 'user', j.Translate('StatDisplayName'), abQ)
nY(2, 'at-sign', j.Translate('StatUsername'), JZ, nil, function()
if abR(bs and bs.Name or '') then
V:Notify {Title = j.Translate('StatUsername'), Content = `{j.Translate('CopiedPrefix')}: {JZ}`, Duration = 2.5}
end
end)
nY(3, 'hash', j.Translate('StatUserId'), yU, nil, function()
if abR(yU) then
V:Notify {Title = j.Translate('StatUserId'), Content = `{j.Translate('CopiedPrefix')}: {yU}`, Duration = 2.5}
end
end)
nY(4, 'calendar', j.Translate('StatAccountAge'), `{j.FormatNumber(aGy)} {j.Translate('StatDaysSuffix')}`)

local adc = ada()
local add = nY(5, 'gauge', j.Translate('StatFps'), '-- FPS', Color3.fromRGB(87, 214, 141))
local ade = nY(6, 'wifi', j.Translate('StatPing'), adc and (`{adc} ms`) or '-- ms', Color3.fromRGB(115, 200, 255))


local Ka, yV = 0, 0
local Kb = aFq.RenderStepped:Connect(function(aGJ)
if not av.Root or not av.Root.Parent then
return
end
Ka += 1
yV += aGJ
if yV >= 0.35 then
local Kc = math.max(1, math.floor((Ka / yV) + 0.5))
Ka, yV = 0, 0
add.Text = `{Kc} FPS`
add.TextColor3 = Kc >= 55 and Color3.fromRGB(87, 214, 141) or (Kc >= 30 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
local yW = ada()
if yW then
ade.Text = `{yW} ms`
ade.TextColor3 = yW <= 95 and Color3.fromRGB(87, 214, 141) or (yW <= 180 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
end
end
end)
av.Closing:Connect(function()
if Kb then
Kb:Disconnect()
Kb = nil
end
end)


local aGK = j.DiscordCache and j.DiscordCache[nU]
local function adf(yX)
if yX and yX.members then
return `{j.FormatNumber(yX.online)} {j.Translate('DiscordOnlineWord')}  •  {j.FormatNumber(yX.members)} {j.Translate('DiscordMembersWord')}`
end
return `...`
end

local iH = i('TextButton', {
Position = UDim2.fromOffset(gM, aGx),
Size = UDim2.new(1, -(gM * 2), 0, acW),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(24, 28, 38),
BackgroundTransparency = 0.1,
Parent = av.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Color = Color3.fromRGB(64, 74, 96), Transparency = 0.4, Thickness = 1})
})
i('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 10 or 12, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = iH
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 28, 0),
Size = UDim2.new(0.45, -(C and 24 or 28), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = Jn,
TextSize = C and 10 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 162, 255),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iH
})
local adg = i('TextLabel', {
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, C and -10 or -12, 0, 0),
Size = UDim2.new(0.55, -(C and 12 or 16), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = adf(aGK),
TextSize = C and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextColor3 = Color3.fromRGB(184, 194, 210),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iH
})
j.AddSignal(iH.MouseEnter, function()
cJ:Create(iH, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(32, 37, 52)}):Play()
end)
j.AddSignal(iH.MouseLeave, function()
cJ:Create(iH, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(24, 28, 38)}):Play()
end)
j.AddSignal(iH.MouseButton1Click, Js)
task.spawn(function()
local adh = j.FetchDiscordInviteStats(nU)
if adh and adg.Parent then
adg.Text = adf(adh)
end
end)


av.ButtonHolderFrame.BackgroundTransparency = 1
av.ButtonHolderFrame.Frame.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
av.ButtonHolderFrame.Frame.BackgroundTransparency = 0.5
av.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, JV)
av.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -JV)
av.ButtonHolder.Size = UDim2.new(1, -(gM * 2), 0, acV)
av.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local kJ, kK = av:Button(j.Translate('JoinDiscordBtn'), function()
Js()
end), av:Button(j.Translate('Close'), function() end)
for _, kL in next, {kJ, kK} do
kL.Frame.Size = UDim2.new(0.5, -5, 0, acV)
kL.Frame.UICorner.CornerRadius = UDim.new(0, 8)
kL.Frame.UIStroke.Transparency = 0.45
kL.Title.TextSize = C and 11 or 12
kL.Title.TextXAlignment = Enum.TextXAlignment.Left
kL.Title.Size = UDim2.new(1, -(C and 34 or 38), 1, 0)
kL.Title.Position = UDim2.fromOffset(C and 28 or 32, 0)
end
kJ.Frame.BackgroundTransparency = 0
kJ.Frame.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
kJ.Frame.UIStroke.Color = Color3.fromRGB(122, 134, 255)
kJ.Title.TextColor3 = Color3.fromRGB(255, 255, 255)
kJ.HoverFrame.BackgroundTransparency = 1
kK.Frame.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
kK.Frame.BackgroundTransparency = 0.12
kK.Frame.UIStroke.Color = Color3.fromRGB(72, 80, 96)
kK.Title.TextColor3 = Color3.fromRGB(215, 220, 232)
kK.HoverFrame.BackgroundTransparency = 1

local aGL = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(255, 255, 255),
Parent = kJ.Frame
})
V.Utilities.Icons:SetIcon(aGL, 'link')
local aGM = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(180, 188, 204),
Parent = kK.Frame
})
V.Utilities.Icons:SetIcon(aGM, 'x')
av:Open()
end
j.AddSignal(c.ProfileButton.MouseEnter, function()
cJ:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.ProfileButton.MouseLeave, function()
cJ:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.1}):Play()
end)
j.AddSignal(c.ProfileButton.MouseButton1Click, acR)
j.AddSignal(c.PlayerCardButton.MouseButton1Click, acR)
c.SidebarContainer = yC
c.ContentPanel = yG
c.BackgroundState = {
Image = '',
Media = nil,
Source = '',
ScaleMode = 'Crop',
ImageTransparency = 0,
OverlayTransparency = 0.78,
MenuTransparency = 0
}

local function nZ()
local iI = c.BackgroundState
local aGN = {
Crop = Enum.ScaleType.Crop,
Fit = Enum.ScaleType.Fit,
Tile = Enum.ScaleType.Tile,
Stretch = Enum.ScaleType.Stretch
}
local aGO = aGN[iI.ScaleMode] or Enum.ScaleType.Crop
local gN = math.clamp(tonumber(iI.MenuTransparency) or 0, 0, 0.9)
if iI.Image ~= '' then
local aGP = math.clamp(iI.ImageTransparency + gN * (1 - iI.ImageTransparency), 0, 1)
c.AcrylicPaint.SetBackground(iI.Media or iI.Image, aGO, aGP)
c.AcrylicPaint.CustomBackground.ResampleMode = Enum.ResamplerMode.Default
c.AcrylicPaint.CustomBackground.ImageColor3 = Color3.fromRGB(255, 255, 255)
local yY = math.clamp(iI.OverlayTransparency, 0.05, 1)
local aGQ = math.clamp(yY + gN * (1 - yY), 0.05, 1)
c.AcrylicPaint.Frame.BackgroundTransparency = 1
c.AcrylicPaint.SetOverlayAlpha(aGQ)
local adi = math.clamp(0.20 + yY * 0.80, 0.2, 1)
local adj = math.clamp(0.16 + yY * 0.84, 0.16, 1)
yC.BackgroundTransparency = math.clamp(adi + gN * (1 - adi), 0.16, 1)
yG.BackgroundTransparency = math.clamp(adj + gN * (1 - adj), 0.08, 1)
else
c.AcrylicPaint.Frame.BackgroundTransparency = math.clamp(0.9 + gN * 0.1, 0.9, 1)
c.AcrylicPaint.SetBackground('', Enum.ScaleType.Crop, 0)
if gN > 0 then
c.AcrylicPaint.SetOverlayAlpha(math.clamp(0.45 + gN * 0.53, 0.45, 0.98))
else
c.AcrylicPaint.SetOverlayAlpha(nil)
end
yC.BackgroundTransparency = math.clamp(0.16 + gN * 0.84, 0.16, 0.97)
yG.BackgroundTransparency = math.clamp(0.08 + gN * 0.92, 0.08, 0.97)
end
if c.AcrylicPaint.SetPaused then
local aGR = c.Root and not c.Root.Visible or false
c.AcrylicPaint.SetPaused(c.Minimized == true or aGR or V.IntroPlaying == true)
end
end

function c:SetWindowTransparency(adk, aGS)
if typeof(adk) == 'number' then
c.BackgroundState.MenuTransparency = math.clamp(adk, 0, 0.85)
nZ()
if not aGS then
j.SaveSettings({WindowTransparency = c.BackgroundState.MenuTransparency})
end
end
end

function c:SetTransparency(aGT, aGU)
c:SetWindowTransparency(aGT, aGU)
end

function c:SetBackgroundScale(Kd, aGV)
if typeof(Kd) == 'string' then
c.BackgroundState.ScaleMode = Kd
nZ()
if not aGV then
j.SaveSettings({BackgroundScaleMode = Kd})
end
end
end

function c:SetBackgroundTransparency(adl, aGW)
if typeof(adl) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(adl, 0, 1)
nZ()
if not aGW then
j.SaveSettings({BackgroundTransparency = c.BackgroundState.ImageTransparency})
end
end
end

function c:SetBackgroundOverlay(adm, aGX)
if typeof(adm) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(adm, 0.05, 1)
nZ()
if not aGX then
j.SaveSettings({BackgroundOverlay = c.BackgroundState.OverlayTransparency})
end
end
end

local yZ = 0

function c:ResetBackground(aGY, aGZ)
yZ += 1
c.BackgroundState.Source = ''
c.BackgroundState.Image = ''
c.BackgroundState.Media = nil
nZ()
if not aGZ then
j.SaveSettings({BackgroundSource = ''})
end
if not aGY then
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

function c:SetBackgroundImage(aHa, co)
co = typeof(co) == 'table' and co or {}
if co.ScaleMode then
c.BackgroundState.ScaleMode = co.ScaleMode
end
if typeof(co.Transparency) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(co.Transparency, 0, 1)
end
if typeof(co.Overlay) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(co.Overlay, 0.05, 1)
end
local oa = Jt(aHa)
if oa == '' then
c:ResetBackground(co.Silent, co.SkipSave)
return
end
yZ += 1
local aHb = yZ
c.BackgroundState.Source = oa
local aHc = oa:match('^https?://') ~= nil
if aHc and not co.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgDownloading'),
Duration = 2
}
end
task.spawn(function()
local aHd, ob = j.ResolveMediaAsset(oa, 'rezhub_bg')
if aHb ~= yZ then
return
end
if aHd and typeof(ob) == 'table' then
c.BackgroundState.Media = ob
c.BackgroundState.Image = (ob.uri and ob.uri ~= '' and ob.uri) or oa
nZ()
if c._bgListListeners then
for _, aHe in next, c._bgListListeners do
task.spawn(aHe)
end
end
if not co.SkipSave then
j.SaveSettings({
BackgroundSource = oa,
BackgroundScaleMode = c.BackgroundState.ScaleMode,
BackgroundTransparency = c.BackgroundState.ImageTransparency,
BackgroundOverlay = c.BackgroundState.OverlayTransparency
})
end
if not co.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgApplied'),
Duration = 3
}
end
elseif not co.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = ob or j.Translate('SettingsBgInvalid'),
Duration = 4
}
end
end)
end

local oc, aHf, Ke = dn(sr.Tab):Init(c), 0.15, 0
c.TabManager = oc
j.AddSignal(c.SearchBox.Input:GetPropertyChangedSignal'Text', function()
Ke += 1
local aHg = Ke
task.delay(aHf, function()
if aHg ~= Ke then
return
end
oc:ApplySearch(c.SearchBox.Input.Text)
end)
end)

function c:Tab(Kf)
return oc:New(Kf.Title, Kf.Icon, c.TabHolder, Kf)
end

function c:AddTab(aHh)
return c:Tab(aHh)
end

function c:CreateTab(aHi)
return c:Tab(aHi)
end

function c:SelectTab(aHj)
oc:SelectTab(aHj)
end
j.AddSignal(c.TabHolder:GetPropertyChangedSignal'CanvasPosition', function()
yI = oc:GetCurrentTabPos() + Jl
JB = 0
c.SelectorPosMotor:setGoal(gH(oc:GetCurrentTabPos()))
end)
return c
end
end)()
end,




[13] = function()
local bjq, adn, Kg = g(13)
return (function(...)
local ado = adn.Parent
local E, od = Kg(ado.Modules.Creator), Kg(ado.Modules.Layout)
local t = E.New
local oe = game:GetService('TweenService')
local kM = {}
for _, aHk in next, adn:GetChildren() do
kM[#kM + 1] = Kg(aHk)
end

local sG = {}
sG.__index = sG
sG.__type = 'Banner'

local function aHl(Q)
local aHm = game:GetService('RunService')
local za, cN, kN = Q.library, Q.window, Q.scrollFrame
local zb, aHn, O, S = Q.cardFrame, Q.headerWrap, Q.bannerImg, Q.popoutImg
local B, ed = Q.popoutState, Q.recomputePopout


local adp = t('UIGradient', {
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
local adq = t('Frame', {
Name = 'BannerAmbientShimmer',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
Visible = Q.animated and not Q.loopScene,
Active = false,
Selectable = false,
ZIndex = 3,
Parent = O
}, {adp})

local x = nil
local cp
local adr
local iJ
local kO, fC, of = 0, 0, false
local dp = false
local cd = typeof(Q.bannerAtlas) == 'table' and Q.bannerAtlas or nil
local eN = cd and typeof(cd.Pages) == 'table' and cd.Pages or nil
local zc = 0
local gO = nil
local gP, dq = false, 0
local sH, og, oh = true, false, 0
local sI, oi = 1, 0
local eO = typeof(O) == 'Instance' and typeof(S) == 'Instance'
local iK, gQ = nil, nil
local zd, oj = 0, 0
local sJ, sK = -1, -1
local ads, adt, adu, bjr = -99999, -99999, -1, nil
local sL = {}

local function aHo(Kh)
if not eO or not Kh then return nil end
local Ki = Kh:FindFirstChild('_RezStageFeather')
if not Ki then
Ki = t('UIGradient', {
Name = '_RezStageFeather',
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.055, 0),
NumberSequenceKeypoint.new(0.945, 0),
NumberSequenceKeypoint.new(1, 1)
}),
Enabled = false,
Parent = Kh
})
end
return Ki
end

local function Kj()
if typeof(iK) == 'table' then
for _, Kk in ipairs(iK) do
if Kk.label and Kk.label.Parent then Kk.label:Destroy() end
end
end
if typeof(gQ) == 'table' then
for _, Kl in ipairs(gQ) do
if Kl.label and Kl.label.Parent then Kl.label:Destroy() end
end
end
iK, gQ = nil, nil
B.BodyPool = nil
B.PopoutPool = nil
zd, oj = 0, 0
sJ, sK = -1, -1
sL = {}
if eO then
O.ImageTransparency = 0
S.ImageTransparency = 0
end
end

local function adv(ze)
if not ze or not ze.label then return false end
if ze.uri == '' then return false end
if not eO then return true end
local aHp, aHq = pcall(function() return ze.label.IsLoaded end)
return aHp and aHq == true
end

local function adw(aHr, aHs, Km, aHt)
if not eO or typeof(Km) ~= 'table' or #Km == 0 then
return nil
end
local adx = {}
for zf, aHu in ipairs(Km) do
local Kn = tostring(aHu or '')
local ady = t('ImageLabel', {
Name = aHs .. tostring(zf),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = Kn,


ImageTransparency = (zf <= 3 and Kn ~= '') and 0.999 or 1,
ScaleType = Enum.ScaleType.Stretch,
Active = false,
Selectable = false,
Visible = true,
ZIndex = aHt,
Parent = aHr
})
local Ko = aHo(ady)
if Ko and B.StageMaskGrad then
Ko.Enabled = B.StageMaskGrad.Enabled
end
adx[zf] = {label = ady, grad = Ko, page = zf, uri = Kn, warmFrames = 0, preloaded = false}
end
return adx
end

local function aHv(iL)
if not eO or not iL or iL.uri == '' or sL[iL.uri] then
return
end
sL[iL.uri] = true
task.spawn(function()
local aHw, Kp = pcall(function() return game:GetService('ContentProvider') end)
if aHw and Kp and iL.label and iL.label.Parent then
pcall(Kp.PreloadAsync, Kp, {iL.label})
iL.preloaded = true
end
end)
end

local function adz(zg)
if not eO or typeof(zg) ~= 'table' or #zg == 0 then
return
end
local zh = {}
for _, ok in ipairs(zg) do
if ok.uri ~= '' and ok.label and ok.label.Parent and not sL[ok.uri] then
sL[ok.uri] = true
zh[#zh + 1] = ok.label
end
end
if #zh == 0 then return end
task.spawn(function()
local aHx, Kq = pcall(function() return game:GetService('ContentProvider') end)
if aHx and Kq then
pcall(Kq.PreloadAsync, Kq, zh)
for _, aHy in ipairs(zg) do
aHy.preloaded = true
end
end
end)
end

local function adA(kP, aHz, ol, Kr, Ks, zi, dr, aHA, adB)
if not kP or #kP == 0 or not aHz then return dr end
local adC = #kP
local ce = kP[ol]
if not ce then return dr end


if not adB and ol == dr and dr > 0 then
ce.label.ImageRectOffset = Kr
ce.label.ImageRectSize = Ks
ce.label.ImageTransparency = zi
return dr
end


local Kt = {}
local aHB = math.min(3, math.max(0, adC - 1))
for aHC = 1, aHB do
local Ku = ((ol - 1 + aHC) % adC) + 1
Kt[Ku] = true
local fD = kP[Ku]
if fD and fD.label then
if fD.label.Size ~= UDim2.fromScale(1, 1) then
fD.label.Size = UDim2.fromScale(1, 1)
end
if Ku ~= dr then
fD.label.ZIndex = 1
fD.label.ImageTransparency = (fD.uri ~= '') and 0.999 or 1
end
if adv(fD) then
fD.warmFrames = (fD.warmFrames or 0) + 1
end
end
end

local adD = adv(ce)
local aHD = adD and ((ol == dr) or ce.preloaded or (ce.warmFrames or 0) >= 2 or dr == 0)

if aHD then
local Kv = dr
dr = ol
for adE, cq in ipairs(kP) do
if cq == ce then
cq.label.Size = UDim2.fromScale(1, 1)
cq.label.ImageRectOffset = Kr
cq.label.ImageRectSize = Ks
cq.label.ImageTransparency = zi
cq.label.ZIndex = 3
elseif (not adB) and aHA and adE == Kv and Kv > 0 and Kv ~= ol then
cq.label.Size = UDim2.fromScale(1, 1)
cq.label.ImageTransparency = zi
cq.label.ZIndex = 2
elseif Kt[adE] and cq.uri ~= '' then
cq.label.Size = UDim2.fromScale(1, 1)
cq.label.ImageTransparency = 0.999
cq.label.ZIndex = 1
else
cq.label.ImageTransparency = 1
cq.label.ZIndex = 1
end
end
else

if ce.uri ~= '' then
ce.label.Size = UDim2.fromScale(1, 1)
ce.label.ImageTransparency = 0.999
ce.label.ZIndex = 1
if adD then
ce.warmFrames = (ce.warmFrames or 0) + 1
else
aHv(ce)
end
end
for adF, iM in ipairs(kP) do
if adF == dr and dr > 0 then
iM.label.Size = UDim2.fromScale(1, 1)
iM.label.ImageRectOffset = Kr
iM.label.ImageRectSize = Ks
iM.label.ImageTransparency = zi
iM.label.ZIndex = 3
elseif iM ~= ce and not Kt[adF] then
iM.label.ImageTransparency = 1
iM.label.ZIndex = 1
end
end
end
return dr
end

local function aHE(Kw, Kx)
Kj()
if not eO then return end
local adG = typeof(Kw) == 'table' and #Kw > 0
local adH = typeof(Kx) == 'table' and #Kx > 1
if not adG and not adH then return end
if adG then
iK = adw(O, 'BodyPoolSlot_', Kw, 1)
B.BodyPool = iK
adz(iK)
end
if adH then
gQ = adw(S, 'PopoutPoolSlot_', Kx, 1)
B.PopoutPool = gQ
adz(gQ)
end
end

local function adI()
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

cp = t('ImageLabel', {
Name = 'VideoPoster', Parent = O, Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1, ZIndex = 3, ScaleType = O.ScaleType,
Image = O.Image, Visible = false
})
end
iJ = function()

if Q.loopScene or not x or not O then return end
local iN = O.AbsoluteSize
if iN.X <= 4 or iN.Y <= 4 then return end
local ee = B.Metrics
if ee and ee.mode == 'SceneSync' and ee.bgVisW > 0 and ee.bgVisH > 0 then
x.AnchorPoint = Vector2.zero
x.Size = UDim2.fromOffset(iN.X * ee.bgW / ee.bgVisW, iN.Y * ee.bgH / ee.bgVisH)
x.Position = UDim2.fromOffset(-iN.X * ee.bgRectX / ee.bgVisW, -iN.Y * ee.bgRectY / ee.bgVisH)
return
end
x.AnchorPoint = Vector2.new(0.5, 0.5)
x.Position = UDim2.fromScale(0.5, 0.5)
local om = x.Resolution
local adJ = (om and om.X > 4) and om.X or 768
local adK = (om and om.Y > 4) and om.Y or 464
local adL = math.max(iN.X / adJ, iN.Y / adK)
x.Size = UDim2.fromOffset(math.ceil(adJ * adL) + 2, math.ceil(adK * adL) + 2)
end
x:GetPropertyChangedSignal('Resolution'):Connect(iJ)
O:GetPropertyChangedSignal('AbsoluteSize'):Connect(iJ)
pcall(function()
if x.Loaded then
x.Loaded:Connect(iJ)
end
end)
x:GetPropertyChangedSignal('TimeLength'):Connect(function()
if not Q.loopScene and x and typeof(x.TimeLength) == 'number' and x.TimeLength > 30.5 then
x.Playing = false
x.Visible = false
x.Video = ''
end
end)
iJ()
end
return x
end

local function sM(aHF)
if Q.ambientImg and typeof(Q.ambientImg) == 'Instance' then
Q.ambientImg.Image = tostring(aHF or '')
end
end


local aW = Q.loopScene
local Ky, sN, sO, Kz
local kQ, cr, fE
local function aHG()
kQ = nil
if cr then
cr.Visible, fE.Visible = false, false
cr.Image, fE.Image = '', ''
end
end
local function zj(gR, zk)
gR.nextPage, gR.pending, gR.waited = zk, nil, 0
local aHH = fE
task.defer(function()
if kQ ~= gR or gR.nextPage ~= zk then return end
local aHI, sP = pcall(gR.page, zk)
if not aHI or not sP or sP == '' or kQ ~= gR or gR.nextPage ~= zk then return end
aHH.Image = sP
gR.pending = sP
local adM = game:GetService('ContentProvider')
pcall(adM.PreloadAsync, adM, {sP})
end)
end
local function KA(aHJ, adN)
if not aJ.preview or gP or adN ~= dq then return end
local aHK, on = pcall(aJ.preview, aHJ.Key)
if not aHK or not on or gP or adN ~= dq or not O.Parent then return end
if not cr then
local function adO()
return t('ImageLabel', {
Name='BannerFrames', Parent=O, Size=UDim2.fromScale(1,1), Visible=false,
ZIndex=3, BackgroundTransparency=1, ImageRectSize=Vector2.new(448,252)
})
end
cr, fE = adO(), adO()
end
kQ = on
on.clock, on.last, on.current = 0, -1, 0
zj(on, 1)
end
local function aHL(aHM)
local am = kQ
if not am then return end
if not Q.animated then cr.Visible=false; return end
if am.current > 0 and not cr.Visible then cr.Visible=true end
local adP = math.min(aHM, 0.1)
local KB = am.current == 0 and am.clock or (am.clock + adP * am.fps) % am.frames
local zl = math.floor(KB + 1e-6) % am.frames
if zl == am.last then am.clock=KB; return end
local iO = math.floor(zl/am.perPage)+1
if iO ~= am.current then

if iO ~= am.nextPage then
am.clock = (iO-1)*am.perPage
zj(am, iO)
return
end
if not am.pending or not fE.IsLoaded then
am.waited += adP
if am.waited >= 1 then
am.clock = (iO % am.count)*am.perPage
zj(am, iO % am.count + 1)
end
return
end
cr, fE = fE, cr
fE.Visible = false
am.current = iO
zj(am, iO % am.count + 1)
end
local adQ = zl % am.perPage
cr.ImageRectOffset = Vector2.new((adQ%2)*448, math.floor(adQ/2)*256+2)
cr.Visible = true
am.clock, am.last = KB, zl
end
local function adR(iP, KC, adS)
local function oo()
return not gP and KC == dq and O.Parent ~= nil
end
if not oo() then return end
if not adS and aJ.fetch('posters') and oo() then
local aHN, zm = pcall(iP.Asset, iP.Poster)
if aHN and type(zm) == 'string' and zm ~= '' then
local adT = game:GetService('ContentProvider')
pcall(adT.PreloadAsync, adT, {zm})
if oo() then O.Image = zm end
end
end
if not oo() or not Q.animated then return end
if (aJ.usePreview and aJ.usePreview[iP.Key]) or not aJ.fetch('video-' .. iP.Key) then
KA(iP,KC)
return
end
if not oo() then return end
local aHO, KD = pcall(iP.Asset, iP.Video, adS)
if not oo() then return end
if not aHO or type(KD) ~= 'string' or KD == '' then KA(iP,KC); return end

pcall(function()
local KE = adI()
KE.Visible, KE.Playing = false, false
if cp then cp.Image = O.Image end
KE.Video = KD
end)
end

local function KF(aHP, op)
if aW then
dq += 1
kO, fC, of, dp = 0, 0, false, false
if cp then cp.Visible = false end
if x then
x.Playing, x.Visible = false, false
x.Video = ''
end
if O.Image == '' then O.Image = Q.backgroundFallback or '' end
O.Visible = true
S.Visible = false
aHG()
Kz = false
sO = aW
if ed then ed() end
return
end
dq = dq + 1
local aHQ = dq
gO = nil
sI, oi = 1, 0
kO, fC, of, dp = 0, 0, false, false
zc = 0
sJ, sK = -1, -1
if x then
x.Playing = false
x.Visible = false
x.Video = ''
end
local zn = tostring(aHP or '')
if zn == '' then
local adU = (typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '') and Q.backgroundFallback or ''
E.ApplyImageSource(O, adU, adU ~= '' and ((op or 'rezhub_banner') .. '_fb') or op, nil, function()
sM(O.Image)
if ed then ed() end
end)
return
end
local oq = zn:lower()
if oq:match('%.gif[%?#]?') or oq:match('%.gif$') or oq:match('%.mp4[%?#]?') or oq:match('%.mp4$') or oq:match('%.webm[%?#]?') or oq:match('%.webm$') then
if typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '' then
E.ApplyImageSource(O, Q.backgroundFallback, (op or 'rezhub_banner') .. '_fb', nil, function()
sM(O.Image)
if ed then ed() end
end)
end
task.spawn(function()
local aHR, fF = E.ResolveMediaAsset(zn, op or 'rezhub_banner')
if gP or aHQ ~= dq or not aHR or typeof(fF) ~= 'table' or not O.Parent then
return
end
if fF.kind == 'video' then
local KG = adI()
KG.Video = fF.uri
KG.Visible = false
KG.Playing = false
if typeof(Q.backgroundFallback) ~= 'string' or Q.backgroundFallback == '' then
O.Image = ''
end
O.Visible = true
elseif fF.kind == 'atlas' then
gO = fF
O.Image = fF.uri
sM(fF.uri)
O.ScaleType = Enum.ScaleType.Stretch
O.ImageRectOffset = Vector2.zero
O.ImageRectSize = Vector2.new(fF.cellW or 1, fF.cellH or 1)
O.Visible = true
else
E.ApplyImageSource(O, fF.uri, op, nil, function()
sM(O.Image)
if ed then ed() end
end)
end
end)
else
E.ApplyImageSource(O, zn, op, nil, function()
sM(O.Image)
if ed then ed() end
end)
end
end

local sQ = {}
local sR = {}
local KH, KI = 1, 0
local aHS = tonumber(Q.frameFps) or 12
local function adV(KJ, adW, adX)
if typeof(KJ) ~= 'table' or #KJ == 0 then
return
end
task.spawn(function()
local adY = game:GetService('ContentProvider')
local zo = {}
for adZ, aHT in ipairs(KJ) do
local eP = tostring(aHT or '')
local ot = nil
if eP:match('^rbxassetid://') or eP:match('^rbxthumb://') or eP:match('^rbxasset://') then
ot = eP
elseif #eP > 160 and not eP:match('^https?://') and not eP:find('/') and not eP:find('\\') then
local aHU = string.format('Rez/img_cache/%s_f%d.webp', adX, adZ)
ot = E.EnsureEmbeddedAsset(aHU, eP)
elseif eP ~= '' then
local aHV, KK = E.ResolveMediaAsset(eP, adX .. '_f' .. adZ)
if aHV and typeof(KK) == 'table' and KK.uri ~= '' then
ot = KK.uri
end
end
if ot and ot ~= '' then
zo[#zo + 1] = ot
end
end
local aHW = pcall(adY.PreloadAsync, adY, zo)
if aHW and not gP then
for _, aHX in ipairs(zo) do adW[#adW + 1] = aHX end
end
end)
end
adV(Q.bannerFrames, sQ, tostring(Q.bannerCacheKey or 'banner_seq'))
adV(Q.popoutFrames, sR, tostring(Q.bannerCacheKey or 'banner_seq') .. '_pop')

local gS = 0
local ou = 1
local kR = 0
local aea = 3.2
local gT = 0
local iQ = 0
local KL = 0
local ov = false
local aeb = 0
local zp = 0

local function aec(aed)
if typeof(aed) == 'table' then
cd = aed
eN = typeof(cd.Pages) == 'table' and cd.Pages or nil
end
oh = oh + 1
local aHY = oh
local KM = B.AtlasPages
local ow = {}
for _, aHZ in ipairs(typeof(KM) == 'table' and KM or {}) do ow[#ow + 1] = aHZ end
for _, aIa in ipairs(eN or {}) do ow[#ow + 1] = aIa end
og = false
zp, ou, kR, gS = 0, 1, 0, 0
sJ, sK = -1, -1
if #ow == 0 then
Kj()
sH = true
return
end
aHE(eN, KM)
if not eO then
sH = false
task.spawn(function()
local aee = game:GetService('ContentProvider')
local KN = false
local aef = pcall(aee.PreloadAsync, aee, ow, function(_, aIb)
if aIb ~= Enum.AssetFetchStatus.Success then KN = true end
end)
if gP or aHY ~= oh then return end
sH, og = aef and not KN, not aef or KN
if og then warn('[Rez Hub] Banner atlas could not be preloaded; keeping the video/fallback.') end
end)
return
end
sH = true
end
aec()

if aW and cN and cN.PostMinimized then
Ky = cN.PostMinimized:Connect(function(_, aeg)
if gP then return end
sN = aeg and 0 or nil
if not aeg and x then x.Playing = false end
end)
end
local function aIc(aId)
if sN then
sN += math.min(aId, 1/15)
if sN < .18 then return end
sN = nil
local kS = aW.Next(aW.Key)
if kS and kS.Key ~= aW.Key then
aW = kS
B.BannerMeta = kS.Size
B.BannerRaw = kS.Poster
KF(kS.Poster, 'rez_video_' .. kS.Key)
end
end
if sO then
local aIe = sO
sO = nil
task.defer(adR, aIe, dq)
end
end
local function aeh(aIf)
if (za and (za.Unloaded or za.IntroPlaying))
or not zb.Parent or not S.Parent then
if aW then S.Visible = false end
if x then x.Playing = false end
ov = false
return
end
if cN and (cN.Minimized or not cN.Root or not cN.Root.Visible) then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
ov = false
return
end
local aIg = (not kN) or kN.Visible
if not aIg or not zb.Visible then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
ov = false
return
end

local gU = zb.AbsolutePosition
local aIh = zb.AbsoluteSize
local KO = aIh.X
if KO <= 4 then
if aW then S.Visible=false end
return
end

local aei = B.ComputedBannerHeight or B.BannerHeight or aHn.AbsoluteSize.Y
local zq = B.ComputedPopoutHeight or B.PopoutHeight or 0
local aej = 0
local aek = false
if kN then
local KP = kN.AbsolutePosition.Y
local aIi = KP + kN.AbsoluteSize.Y
aej = math.max(0, KP - gU.Y)
if (gU.Y + aei + 20) < KP or (gU.Y - zq) > aIi then
aek = true
end
end
if aek then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
ov = false
return
end

if (not ov) or math.abs(KO - aeb) > 0.25 then
if aW then B.ForceRecompute = true end
aeb = KO
ov = true
ed()
if iJ then iJ() end
end
local zr = B.MetricsDirty == true

if not sH and not og then
S.Visible = false
if x then x.Playing = false end
return
end

local gV = math.max(0, tonumber(aIf) or 0)

if not aW and not B.UseOverlaySync and S.Image ~= '' then S.Visible = true end
if x and not Q.animated then

fC, of, dp = 0, false, false
if x.Playing then x.Playing = false end
if x.Visible then x.Visible = false end
if cp and cp.Visible then cp.Visible = false end
elseif x and x.Video ~= '' then
if B.Metrics ~= adr then
adr = B.Metrics
iJ()
end
if not x.Playing then x.Playing = true end
local aIj, aIk = pcall(function() return x.IsLoaded end)
local ael = math.max(0, tonumber(x.TimePosition) or 0)
if math.abs(ael - kO) > 0.0001 then
of, fC = true, 0
else
fC = fC + gV
end
kO = ael

dp = aIj and aIk == true and of and fC < 0.5
if cp then
if cp.Visible == dp then cp.Visible = not dp end
if not x.Visible then x.Visible = true end
if aW and not Kz and not of and fC > 3 and aJ.asset then
Kz = true
x.Playing, x.Video = false, ''
kO, fC = 0, 0
task.spawn(adR, aW, dq, true)
elseif fC > 8 then
x.Playing, x.Visible = false, false
x.Video = ''
cp.Visible = false
if aW and aJ.usePreview then
aJ.usePreview[aW.Key] = true
task.defer(KA,aW,dq)
end
end
else
x.Visible = dp
end
else
dp = false
end
if Q.animated then
gS = dp and kO or gS + gV
end
if aW then
aIc(gV)
aHL(gV)
if S.Visible then S.Visible = false end
return
end
if eN and #eN > 0 and not dp and not og then
local sS = math.max(1, tonumber(cd.Columns or cd.Cols) or 1)
local aIl = math.max(1, tonumber(cd.Rows) or 1)
local sT = math.max(1, tonumber(cd.FramesPerPage) or sS * aIl)
local aIm = math.max(1, tonumber(cd.TotalFrames) or #eN * sT)
local ox = math.floor(gS * math.max(1, tonumber(cd.Fps) or 24)) % aIm
local bt = B.Metrics
if not eO or not iK then
local zs = math.min(#eN, math.floor(ox / sT) + 1)
local aem = ox % sT
local zt, zu = tonumber(cd.SceneWidth) or 512, tonumber(cd.SceneHeight) or 309
local aen, aeo, aep, aeq = 0, 0, zt, zu
if bt and bt.mode == 'SceneSync' then
aen, aeo = bt.bgRectX * zt / bt.bgW, bt.bgRectY * zu / bt.bgH
aep, aeq = bt.bgVisW * zt / bt.bgW, bt.bgVisH * zu / bt.bgH
end
local aIn = Vector2.new((aem % sS) * zt + aen, math.floor(aem / sS) * zu + aeo)
local aIo = Vector2.new(aep, aeq)
if zs ~= zc or O.Image ~= eN[zs] then
zc = zs
O.Image = eN[zs]
end
O.ScaleType = Enum.ScaleType.Stretch
O.ImageRectOffset = aIn
O.ImageRectSize = aIo
elseif ox ~= sJ or zr then
sJ = ox
local aer = math.min(#eN, math.floor(ox / sT) + 1)
local aes = ox % sT
local zv, zw = tonumber(cd.SceneWidth) or 512, tonumber(cd.SceneHeight) or 309
local aet, aeu, aev, aew = 0, 0, zv, zw
if bt and bt.mode == 'SceneSync' then
aet, aeu = bt.bgRectX * zv / bt.bgW, bt.bgRectY * zw / bt.bgH
aev, aew = bt.bgVisW * zv / bt.bgW, bt.bgVisH * zw / bt.bgH
end
local aIp = Vector2.new((aes % sS) * zv + aet, math.floor(aes / sS) * zw + aeu)
local aIq = Vector2.new(aev, aew)
local aIr = adA(iK, eN, aer, aIp, aIq, 0, zd, true, zr)
zd = aIr
O.ImageTransparency = (zd > 0) and 1 or 0
zc = aer
end
elseif not dp and (#sQ > 1 or #sR > 1) then
KI = KI + gV
KH = math.floor(KI * math.max(1, aHS))
if #sQ > 1 then
O.Image = sQ[(KH % #sQ) + 1]
end
if #sR > 1 then
S.Image = sR[(KH % #sR) + 1]
end
elseif not dp and gO then
oi = oi + gV
local aex = math.max(1, gO.count or 1)
for _ = 1, aex do
local aey = math.max(0.01, tonumber((gO.delays or {})[sI]) or 0.08)
if oi < aey then break end
oi = oi - aey
sI = (sI % aex) + 1
end
local aez = sI - 1
local aeA = math.max(1, gO.cols or 1)
O.ImageRectOffset = Vector2.new((aez % aeA) * gO.cellW, math.floor(aez / aeA) * gO.cellH)
end

if og then
S.Visible = false
return
end

local kT = 0
if B.UseOverlaySync then
local aeB = cN.PopoutOverlay
if not aeB or S.Image == '' then
if S.Visible then S.Visible = false end
return
end
local bjs = aeB.AbsolutePosition
local aIs = (cN.ContainerAnim and cN.ContainerAnim.Visible) and cN.ContainerAnim.GroupTransparency or 0
local aIt = math.clamp(aej / math.max(24, aei * 0.55), 0, 1)
kT = 1 - ((1 - aIs) * (1 - aIt))
if kT >= 0.98 then
S.Visible = false
return
end
S.Visible = true
S.ImageTransparency = kT
end

local kU = typeof(B.AtlasPages) == 'table' and #B.AtlasPages > 0 and B.AtlasPages or nil
local eQ = math.max(1, tonumber(B.AtlasCols) or 1)
local kV = math.max(1, tonumber(B.AtlasRows) or 1)
local KQ = kU ~= nil
local aIu = KQ or ((eQ * kV) > 1)
local aeC = Q.animated and (aIu or (not gO and not (x and x.Visible)))
local aeD = KQ or B.PureAtlas == true
adq.Visible = aeC and not aeD and not (x and x.Visible)
if not aeC then
if B.UseOverlaySync then
local aeE = cN.PopoutOverlay.AbsolutePosition
S.Position = UDim2.fromOffset(math.floor(gU.X - aeE.X + 0.5), math.floor(gU.Y - aeE.Y - zq + 0.5))
end
return
end

if adq.Visible then
adp.Offset = Vector2.new(-1.1 + ((gS * 0.16) % 2.2), 0)
end

local aeF = true
local oy = -1

if KQ then
local KR = math.max(1, tonumber(B.FramesPerPage) or (eQ * kV))
local aIv = math.max(1, tonumber(B.TotalFrames) or (#kU * KR))
local aeG = gS
if dp then aeG = kO end
ou = (math.floor(aeG * math.max(1, tonumber(B.WaveFps) or 8.0)) % aIv) + 1
oy = ou - 1
aeF = (oy ~= sK) or (math.abs(kT - adu) > 0.005) or zr
sK = oy
adu = kT
local KS = math.min(#kU, math.floor(oy / KR) + 1)
local aeH = oy % KR
B.AtlasCol = aeH % eQ
B.AtlasRow = math.floor(aeH / eQ)
if not eO or not gQ then
if KS ~= zp then
zp = KS
local zx = kU[KS]
if typeof(zx) == 'string' and zx ~= '' and S.Image ~= zx then
S.Image = zx
end
end
end
elseif (eQ * kV) > 1 then
local aeI = B.WaveFrames or {1, 2, 3, 4, 3, 2}
local aeJ = B.BlinkFrames or {5, 6, 5}
local KT = 1 / math.max(1, tonumber(B.WaveFps) or 7.0)
kR = kR + gV
if kR >= KT then
local aeK = math.floor(kR / KT)
kR = kR - aeK * KT
ou = ((ou - 1 + aeK) % #aeI) + 1
end

local KU = aeI[ou] or 1
if gT == 0 then
iQ = iQ + gV
if iQ >= aea then
iQ = 0
gT = 1
KL = (math.random() < 0.24) and 1 or 0
end
else
iQ = iQ + gV
if iQ >= 0.055 then
iQ = 0
gT = gT + 1
if gT > #aeJ then
if KL > 0 then
KL = 0
gT = 1
else
gT = 0
aea = 3.2 + math.random() * 2.6
end
end
end
if gT > 0 then
KU = aeJ[gT] or KU
end
end

local aeL = math.max(0, KU - 1)
B.AtlasCol = aeL % eQ
B.AtlasRow = math.floor(aeL / eQ)
end

local W = B.Metrics
if not W then
return
end

if aeD then
local aIw = tonumber(B.StageX) or 0
if B.UseOverlaySync then
local aeM = cN.PopoutOverlay.AbsolutePosition
local KV = math.floor(gU.X - aeM.X + aIw + 0.5)
local KW = math.floor(gU.Y - aeM.Y - zq + 0.5)
if KV ~= ads or KW ~= adt then
ads, adt = KV, KW
S.Position = UDim2.fromOffset(KV, KW)
end
end
if eO and gQ and kU then
if aeF then
local aIx = math.max(1, tonumber(B.FramesPerPage) or (eQ * kV))
local aIy = math.max(0, oy)
local aeN = math.min(#kU, math.floor(aIy / aIx) + 1)
local aeO = (B.AtlasCol or 0) * (W.fgCellW or 0)
local aeP = (B.AtlasRow or 0) * (W.fgCellH or 0)
local aIz = (W.mode == 'SceneSync')
and Vector2.new(aeO + (W.fgRectX or 0), aeP + (W.fgRectY or 0))
or (((eQ * kV) > 1 and (W.fgCellW or 0) > 0) and Vector2.new(aeO, aeP) or Vector2.zero)
oj = adA(gQ, kU, aeN, aIz, S.ImageRectSize, kT, oj, false, zr)
S.ImageTransparency = (oj > 0) and 1 or kT
zp = oj > 0 and oj or aeN
end
else
local aeQ = (B.AtlasCol or 0) * (W.fgCellW or 0)
local aeR = (B.AtlasRow or 0) * (W.fgCellH or 0)
if W.mode == 'SceneSync' then
S.ImageRectOffset = Vector2.new(aeQ + (W.fgRectX or 0), aeR + (W.fgRectY or 0))
elseif (eQ * kV) > 1 and (W.fgCellW or 0) > 0 then
S.ImageRectOffset = Vector2.new(aeQ, aeR)
end
end
B.MetricsDirty = false
if S.Rotation ~= 0 then
S.Rotation = 0
end
return
end
B.MetricsDirty = false


local zy = math.sin(gS * 1.15)
local aeS = math.sin(gS * 1.65)
if W.mode == 'SceneSync' then
local KX = B.InpaintedBackground == true
local aeT = KX and 0.009 or 0.003
local aeU = KX and 0.0045 or 0.0012
local aIA = math.min(W.minBgPanX, W.maxBgPanX, W.bgW * aeT)
local aIB = math.min(W.minBgPanY, W.maxBgPanY, W.bgH * aeT)
O.ImageRectOffset = Vector2.new(W.bgRectX + zy * aIA, W.bgRectY + math.cos(gS * 0.85) * aIB)

local aIC = (B.AtlasCol or 0) * W.fgCellW
local aID = (B.AtlasRow or 0) * W.fgCellH
local aIE = math.min(W.fgRectX, math.max(0, W.fgCellW - W.fgVisW - W.fgRectX), W.fgCellW * aeU)
local aIF = math.min(W.fgRectY, math.max(0, W.fgCellH - W.fgVisH - W.fgRectY), W.fgCellH * aeU)
local aIG = KX and -1 or 1
S.ImageRectOffset = Vector2.new(
aIC + W.fgRectX + aIG * zy * aIE,
aID + W.fgRectY + aeS * aIF
)
elseif (eQ * kV) > 1 and W.fgCellW > 0 then
S.ImageRectOffset = Vector2.new((B.AtlasCol or 0) * W.fgCellW, (B.AtlasRow or 0) * W.fgCellH)
end

if B.UseOverlaySync then
local aeV = cN.PopoutOverlay.AbsolutePosition
local aIH = tonumber(B.StageX) or 0
local aII = zy * 1.15
local aIJ = aeS * 1.45
S.Position = UDim2.fromOffset(
math.floor(gU.X - aeV.X + aIH + aII + 0.5),
math.floor(gU.Y - aeV.Y - zq + aIJ + 0.5)
)
end
S.Rotation = zy * 0.25
end

local KY = aHm.RenderStepped:Connect(aeh)
local KZ
if aW and kN then
KZ = kN:GetPropertyChangedSignal('Visible'):Connect(function()
if not gP then aeh(0) end
end)
end
local function aeW()
gP = true
if aW then
sO = nil
if Ky then Ky:Disconnect() end
if KZ then KZ:Disconnect() end
end
dq, oh = dq + 1, oh + 1
if KY then KY:Disconnect(); KY = nil end
Kj()
if cr then
cr:Destroy()
fE:Destroy()
cr, fE, kQ = nil, nil, nil
end
if cp then cp:Destroy(); cp = nil end
if x then
x.Playing = false
x:Destroy()
x = nil
end
end
E.AddSignal(za.OnUnload, aeW)

return {
ApplyBannerSource = KF,
SetAtlasPages = aec,
SetAnimated = function(aIK)
Q.animated = aIK == true
B.Animated = Q.animated
if aW and Q.animated and not kQ and (not x or x.Video == '') then
KF(aW.Poster, 'rez_video_' .. aW.Key)
end
ed()
end,
Destroy = aeW
}
end

function sG:New(zz, aIL)
local ef = self.Library
local zA = ef and ef.CreatedWindow
local La = self.ScrollFrame
local oz = typeof(zz) == 'string' and zz or nil
local n = typeof(zz) == 'table' and zz or aIL
assert(typeof(n) == 'table', 'Banner - Missing config table')
n.Title = n.Title or ''
local aIM = n.Description ~= nil and n.Description or (n.Content or '')
local bH = od.IsMobile
local cs = tonumber(n.AvatarSize) or (bH and 54 or 64)
local aeX = n.AvatarCorner == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(n.AvatarCorner) or 16)

local fG = n.Banner ~= nil and n.Banner or n.Image
local Z = typeof(n.PopoutAtlas) == 'table' and n.PopoutAtlas or nil
local Lb = (Z and Z.Image) or (not n.LoopScene and n.Animated ~= false and E.FindCompanionAtlasPath(n.PopoutImage or fG or '')) or nil
local kW = (Z and Z.Image) or n.PopoutImage or Lb or (n.Popout == true and (E.FindCompanionCutoutPath(fG or '') or fG) or nil)
local gW = (typeof(kW) == 'string' and kW ~= '') or n.Popout == true

local aeY = (n.BannerHeight == 'Auto') or (gW and n.BannerHeight == nil)
local Lc = tonumber(n.BannerHeight) or (gW and (bH and 140 or 206) or (bH and 96 or 124))
local ds = math.max(0, Lc)
local eR = (ds > 0 or aeY) and not n.HideBanner
local iR = n.Avatar ~= nil or n.AvatarFallback ~= nil or n.AvatarFallbackIcon ~= nil

local aIN = gW and (n.PopoutHeight == nil or n.PopoutHeight == 'Auto')
local oA = gW and (tonumber(n.PopoutHeight) or (bH and 26 or 42)) or 0



local aeZ = 0
if self.Container then
for _, aIO in ipairs(self.Container:GetChildren()) do
if aIO:IsA('GuiObject') then
aeZ += 1
end
end
end
local iS = gW
and (n.PopoutOverlapHeader ~= false)
and not (Z and Z.HeaderOnly == true)
and (self.Container == La)
and (aeZ == 0)
and (zA ~= nil and zA.PopoutOverlay ~= nil)

if n.LoopScene then
iS = false
end
local kX = (gW and not iS) and oA or 0

local iT = t('Frame', {
Name = oz or 'BannerCardRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})

local fH = t('TextButton', {
Name = 'BannerCard',
Position = UDim2.fromOffset(0, kX),
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 0.86,
AutoButtonColor = false,
Text = '',
ClipsDescendants = true,
ZIndex = 2,
Parent = iT,
ThemeTag = {BackgroundColor3 = 'Element'}
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}),
t('UICorner', {CornerRadius = UDim.new(0, 12)}),
t('UIStroke', {Transparency = 0.42, ThemeTag = {Color = 'InElementBorder'}})
})

local function Ld()
if iT.Parent and fH.Parent then
iT.Size = UDim2.new(1, 0, 0, fH.AbsoluteSize.Y + kX)
end
end
E.AddSignal(fH:GetPropertyChangedSignal('AbsoluteSize'), Ld)
task.defer(Ld)

local iU = t('Frame', {
Name = 'BannerHeader',
Size = UDim2.new(1, 0, 0, eR and ds or (iR and (cs + 12) or 0)),
BackgroundColor3 = Color3.fromRGB(16, 20, 32),
BackgroundTransparency = 0,
ClipsDescendants = true,
Visible = eR or iR,
LayoutOrder = 1,
ZIndex = 2,
Parent = fH
})

local afa = t('ImageLabel', {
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
Parent = iU
})

local afb = t('UIGradient', {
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

local sU = t('ImageLabel', {
Name = 'BannerImage',
Size = UDim2.new(1, 0, 0, ds),
BackgroundColor3 = Color3.fromRGB(22, 26, 40),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = eR,
ZIndex = 2,
Parent = iU
}, {afb})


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
Parent = iU
}, {
t('UIGradient', {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(1, 0.45)
})
})
})

local afc = t('UIGradient', {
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
Size = UDim2.new(1, 0, 0, ds + oA),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 8,
Parent = iS and zA.PopoutOverlay or iT
}, {afc})

local gX
local Le = Z ~= nil or (typeof(Lb) == 'string' and Lb ~= '')
local afd = (n.Animated ~= nil) and (n.Animated == true) or (gW or Le)
local ae = {
AutoBannerHeight = aeY,
AutoPopoutHeight = aIN,
FixedBannerHeight = n.FixedBannerHeight == true,
IsLoopScene = n.LoopScene ~= nil,
BannerMeta = n.LoopScene and n.LoopScene.Size,
BannerAspect = n.BannerAspect,
PopoutRatio = n.PopoutRatio,
PopoutHeight = oA,
BannerHeight = ds,
BannerRaw = fG or '',
BackgroundFallback = n.BackgroundFallback,
PopoutRaw = kW or '',
PopoutMode = n.PopoutMode or ((fG and fG ~= '' and kW ~= fG) and 'SceneSync' or 'Standalone'),
Side = n.PopoutSide or 'Right',
FocusX = n.PopoutFocusX or 0.5,
FocusY = n.PopoutFocusY or 0.0,
UseOverlaySync = iS,
Animated = afd,
InpaintedBackground = n.InpaintedBackground == true,
ScrollFrame = La,
HeaderWrap = iU,
AmbientImage = afa,
StageMaskGrad = afb,
PopMaskGrad = afc,
StageX = 0,
AtlasCols = Z and (tonumber(Z.Columns or Z.Cols) or 2) or (Le and 2 or 1),
AtlasRows = Z and (tonumber(Z.Rows) or 3) or (Le and 3 or 1),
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
OnMetricsUpdated = function(aIP, aIQ, aIR)
ds = aIP
oA = aIQ
if n.LoopScene or (not iS and gW) then
kX = n.LoopScene and math.max(0, oA - (aIR or 0)) or oA
fH.Position = UDim2.fromOffset(0, kX)
Ld()
end
if gX and eR then
gX.Position = UDim2.fromOffset(14, kX + math.max(8, ds - math.floor(cs / 2)))
end
end
}
local kY = E.BindSmartPopoutLayout(fH, sU, eS, ae)
local oB = aHl({
library = ef,
window = zA,
scrollFrame = La,
cardFrame = fH,
headerWrap = iU,
bannerImg = sU,
popoutImg = eS,
ambientImg = afa,
popoutState = ae,
recomputePopout = kY,
animated = afd,
loopScene = n.LoopScene,
bannerAtlas = n.BannerAtlas,
bannerFrames = n.BannerFrames,
popoutFrames = n.PopoutFrames,
bannerCacheKey = n.BannerCacheKey or oz or 'rez_banner',
backgroundFallback = n.BackgroundFallback,
frameFps = n.FrameFps
})

local aIS = eR and math.max(8, ds - math.floor(cs / 2)) or 10
gX = t('Frame', {
Name = 'BannerAvatarWrap',
Position = UDim2.fromOffset(14, (eR and kX or 0) + aIS),
Size = UDim2.fromOffset(cs, cs),
BackgroundColor3 = n.AccentColor or Color3.fromRGB(88, 101, 242),
Visible = iR,
ZIndex = 7,
Parent = iT
}, {
t('UICorner', {CornerRadius = aeX}),
t('UIStroke', {Thickness = 3, ThemeTag = {Color = 'Element'}})
})

local Lf = t('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(n.AvatarFallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = math.max(14, math.floor(cs * 0.38)),
Visible = typeof(n.AvatarFallback) == 'string' and n.AvatarFallback ~= '',
ZIndex = 7,
Parent = gX
})
if n.AvatarFallbackIcon then
local afe = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(cs * 0.54), math.floor(cs * 0.54)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ZIndex = 7,
Parent = gX
})
ef.Utilities.Icons:SetIcon(afe, n.AvatarFallbackIcon)
Lf = afe
end

local Lg = t('ImageLabel', {
Name = 'BannerAvatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 8,
Parent = gX
}, {t('UICorner', {CornerRadius = aeX})})

local aff = math.floor(cs * 1.28 + 0.5)
local Lh = t('ImageLabel', {
Name = 'BannerDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(aff, aff),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 9,
Parent = gX
})

local sV = t('Frame', {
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

local afg = t('UIPadding', {
PaddingLeft = UDim.new(0, iR and (cs + 12) or 0)
})
local Li = t('UISizeConstraint', {
MinSize = Vector2.new(0, (iR and eR) and (math.ceil(cs / 2) + 2) or 0)
})
local zB, zC = n.Title, aIM
local oC = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zB),
TextSize = bH and 15 or 17,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = 1,
ThemeTag = {TextColor3 = 'Text'}
}), bH and 15 or 17, {minCap = 12, maxCap = 24})
E.BindLocale(oC, 'Text', function()
return E.TranslateRaw(zB)
end)
if n.Verified then
E.SetVerifiedBadge(oC, true, bH and 14 or 16)
end

local sW = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zC),
TextSize = bH and 12 or 13,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
Visible = zC ~= '',
LayoutOrder = 2,
ThemeTag = {TextColor3 = 'SubText'}
}), bH and 12 or 13, {minCap = 10, maxCap = 20})
E.BindLocale(sW, 'Text', function()
return E.TranslateRaw(zC)
end)

t('Frame', {
Name = 'BannerTitleBlock',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
Parent = sV
}, {
afg,
Li,
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}),
oC,
sW
})

local Lj = E.CreateStatusBarsController(sV, 2)
if typeof(n.Bars) == 'table' then
Lj:SetBars(n.Bars)
end

local sX = t('Frame', {
Name = 'BannerStatsRow',
Size = UDim2.new(1, 0, 0, 32),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 3,
Parent = sV
}, {
t('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 8)
})
})

local zD = t('Frame', {
Name = 'BannerActionsRow',
Size = UDim2.new(1, 0, 0, bH and 52 or 56),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 4,
ZIndex = 5,
Parent = sV
})

local iV = t('TextButton', {
Name = 'BannerCTA',
Size = UDim2.new(1, 0, 0, bH and 34 or 38),
BackgroundColor3 = n.ButtonColor or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
AutoButtonColor = false,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = n.ButtonText and E.TranslateRaw(n.ButtonText) or '',
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bH and 12 or 13,
Visible = typeof(n.ButtonText) == 'string' and n.ButtonText ~= '',
LayoutOrder = 5,
ZIndex = 4,
Parent = sV
}, {t('UICorner', {CornerRadius = UDim.new(0, 8)})})

if fG and fG ~= '' then
oB.ApplyBannerSource(fG, n.BannerCacheKey)
end
if kW and kW ~= '' then
E.ApplyImageSource(eS, kW, n.PopoutCacheKey, nil, function()
if not iS then
eS.Visible = true
end
kY()
end)
task.defer(kY)
end
if n.Avatar and n.Avatar ~= '' then
E.ApplyImageSource(Lg, n.Avatar, n.AvatarCacheKey, Lf)
end
if n.Decoration and n.Decoration ~= '' then
E.ApplyImageSource(Lh, n.Decoration, n.DecorationCacheKey)
end

local aN = {
Type = 'Banner',
Instance = iT,
Frame = fH,
Root = iT,
BannerImage = sU,
PopoutImage = eS,
AvatarImage = Lg,
DecorationImage = Lh,
TitleLabel = oC,
DescLabel = sW,
StatsRow = sX,
BarsController = Lj,
Button = iV
}

function aN:SetAnimated(aIT)
oB.SetAnimated(aIT)
end

function aN:SetPopoutAtlas(aIU, bu)
bu = typeof(bu) == 'table' and bu or {}
ae.AtlasCols = tonumber(bu.Columns or bu.Cols) or 2
ae.AtlasRows = tonumber(bu.Rows) or 3
ae.WaveFrames = bu.WaveFrames
ae.BlinkFrames = bu.BlinkFrames
ae.WaveFps = bu.Fps or bu.WaveFps
ae.AtlasPages = bu.Pages
ae.FramesPerPage = tonumber(bu.FramesPerPage)
ae.TotalFrames = tonumber(bu.TotalFrames)
ae.AtlasSceneWidth = tonumber(bu.SceneWidth)
ae.AtlasSceneHeight = tonumber(bu.SceneHeight)
ae.AtlasHeaderOnly = bu.HeaderOnly == true
ae.PureAtlas = bu.PureAtlas == true or (typeof(bu.Pages) == 'table' and #bu.Pages > 0)
ae.Animated = true
oB.SetAtlasPages()
aN:SetPopoutImage(aIU, bu.CacheKey)
end

function aN:SetTitle(aIV)
zB = aIV or ''
oC.Text = E.TranslateRaw(zB)
end

function aN:SetDesc(afh)
local Lk = afh == nil and '' or tostring(afh)
zC = Lk
sW.Visible = Lk ~= ''
sW.Text = E.TranslateRaw(Lk)
end
aN.SetContent = aN.SetDesc

function aN:SetVerified(aIW)
E.SetVerifiedBadge(oC, aIW, bH and 14 or 16)
end

function aN:SetBars(aIX)
Lj:SetBars(aIX)
end

function aN:SetPopoutImage(afi, aIY)
ae.PopoutRaw = tostring(afi or '')
E.ApplyImageSource(eS, afi, aIY or n.PopoutCacheKey, nil, function()
if not iS then
eS.Visible = true
end
kY()
end)
kY()
end

function aN:SetBanner(afj, aIZ)
ae.BannerRaw = tostring(afj or '')
if not eR then
eR = true
ds = Lc > 0 and Lc or (bH and 96 or 124)
ae.BannerHeight = ds
sU.Size = UDim2.new(1, 0, 0, ds)
sU.Visible = true
iU.Visible = true
iU.Size = UDim2.new(1, 0, 0, ds)
gX.Position = UDim2.fromOffset(14, kX + math.max(8, ds - math.floor(cs / 2)))
if iR then
Li.MinSize = Vector2.new(0, math.ceil(cs / 2) + 2)
end
end
oB.ApplyBannerSource(afj, aIZ or n.BannerCacheKey)
kY()
end

function aN:SetAvatar(Ll, aJa)
if not iR and Ll and Ll ~= '' then
iR = true
gX.Visible = true
iU.Visible = true
afg.PaddingLeft = UDim.new(0, cs + 12)
if eR then
Li.MinSize = Vector2.new(0, math.ceil(cs / 2) + 2)
end
end
E.ApplyImageSource(Lg, Ll, aJa or n.AvatarCacheKey, Lf)
end

function aN:SetDecoration(aJb, aJc)
E.ApplyImageSource(Lh, aJb, aJc or n.DecorationCacheKey)
end

function aN:SetButtonText(afk)
local afl = afk == nil and '' or tostring(afk)
iV.Visible = afl ~= ''
iV.Text = E.TranslateRaw(afl)
end

function aN:SetStats(zE)
for _, afm in next, sX:GetChildren() do
if afm:IsA('Frame') then
afm:Destroy()
end
end
if typeof(zE) ~= 'table' or #zE == 0 then
sX.Visible = false
return
end
sX.Visible = true
local Lm = #zE
local aJd = math.ceil(8 * (Lm - 1) / Lm)
for aJe, oD in next, zE do
local aJf = typeof(oD) == 'table' and tostring(oD.Text or '') or tostring(oD)
local aJg = (typeof(oD) == 'table' and typeof(oD.Color) == 'Color3') and oD.Color or Color3.fromRGB(35, 165, 90)
local aJh = t('Frame', {
Size = UDim2.new(1 / Lm, -aJd, 1, 0),
BackgroundTransparency = 0.85,
LayoutOrder = aJe,
Parent = sX,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = aJg
}, {t('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
E.BindFont(t('TextLabel', {
Position = UDim2.fromOffset(24, 0),
Size = UDim2.new(1, -30, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(aJf),
TextSize = bH and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = aJh,
ThemeTag = {TextColor3 = 'Text'}
}), bH and 11 or 12, {minCap = 9, maxCap = 18})
end
end

local afn = 0
function aN:SetActions(zF)
for _, afo in next, zD:GetChildren() do
if afo:IsA('GuiObject') then
afo:Destroy()
end
end
if typeof(zF) ~= 'table' or #zF == 0 then
zD.Visible = false
return
end
zD.Visible = true
local zG = #zF
local afp = 8
for Ln, eg in ipairs(zF) do
local afq = 1 / zG
local aJi = -math.floor((afp * (zG - 1)) / zG)
local aJj = (Ln - 1) * afq
local aJk = (Ln - 1) * (afp / zG)
local kZ = t('TextButton', {
Name = 'BannerAction_' .. tostring(eg.Key or eg.LocaleKey or Ln),
Position = UDim2.new(aJj, math.floor(aJk + 0.5), 0, 0),
Size = UDim2.new(afq, aJi, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
ZIndex = 5,
Parent = zD
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})
local aJl = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 8),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kZ
})
if ef and ef.Utilities and ef.Utilities.Icons and eg.Icon then
pcall(function() ef.Utilities.Icons:SetIcon(aJl, eg.Icon) end)
end
local aJm = eg.LocaleKey and E.Translate(eg.LocaleKey) or E.TranslateRaw(tostring(eg.Title or eg.Label or ''))
local aJn = E.BindFont(t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -6),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = aJm,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = bH and 10 or 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kZ
}), bH and 10 or 11, {minCap = 9, maxCap = 15})
if eg.LocaleKey then
E.BindLocale(aJn, 'Text', eg.LocaleKey)
end
E.AddSignal(kZ.MouseEnter, function()
oe:Create(kZ, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kZ.MouseLeave, function()
oe:Create(kZ, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kZ.MouseButton1Click, function()
afn = tick()
if typeof(eg.Callback) == 'function' then
ef:SafeCallback(eg.Callback)
end
end)
end
end

function aN:MountAtlas(aJo, afr, aJp)
local bB = typeof(afr) == 'table' and afr or {}
gW = true
ae.AtlasCols = tonumber(bB.Columns or bB.Cols) or 2
ae.AtlasRows = tonumber(bB.Rows) or 12
ae.WaveFrames = bB.WaveFrames
ae.BlinkFrames = bB.BlinkFrames
ae.WaveFps = bB.Fps or bB.WaveFps or 24
ae.AtlasPages = bB.Pages
ae.FramesPerPage = tonumber(bB.FramesPerPage)
ae.TotalFrames = tonumber(bB.TotalFrames)
ae.AtlasSceneWidth = tonumber(bB.SceneWidth) or 512
ae.AtlasSceneHeight = tonumber(bB.SceneHeight) or 309
ae.AtlasHeaderOnly = bB.HeaderOnly == true
ae.PureAtlas = (bB.PureAtlas == true) or (typeof(bB.Pages) == 'table' and #bB.Pages > 0)
ae.PopoutRaw = tostring(aJp or (typeof(bB.Pages) == 'table' and bB.Pages[1]) or '')
ae.PopoutMode = 'SceneSync'
ae.Animated = true
if not iS then
eS.Visible = true
end
oB.SetAtlasPages(aJo)
kY()
if ae.PopoutRaw ~= '' then
aN:SetPopoutImage(ae.PopoutRaw, bB.CacheKey)
end
end

if typeof(n.Stats) == 'table' then
aN:SetStats(n.Stats)
end
if typeof(n.Actions) == 'table' then
aN:SetActions(n.Actions)
end

local afs = 0
local function aft()
if typeof(n.Callback) == 'function' then
ef:SafeCallback(n.Callback)
end
end
E.AddSignal(iV.MouseEnter, function()
oe:Create(iV, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play()
end)
E.AddSignal(iV.MouseLeave, function()
oe:Create(iV, TweenInfo.new(0.15), {BackgroundTransparency = 0.08}):Play()
end)
E.AddSignal(iV.MouseButton1Click, function()
afs = tick()
aft()
end)
if typeof(n.Callback) == 'function' and n.Clickable ~= false then
E.AddSignal(fH.MouseButton1Click, function()
if (tick() - afs > 0.1) and (tick() - afn > 0.1) then
aft()
end
end)
end

function aN:Destroy()
oB.Destroy()
if eS and eS.Parent then
eS:Destroy()
end
iT:Destroy()
if oz then
ef.Options[oz] = nil
end
end

if oz then
ef.Options[oz] = aN
end
return aN
end




local Lo = {}
Lo.__type = 'ServerCard'

function Lo:New(Lp, aJq)
local sY, ct
if typeof(Lp) == 'table' then
ct = Lp
else
sY = Lp
ct = aJq
end
ct = ct or {}
local la = self.Library

local afu = od and od.IsMobile
local aJr = (od and od.Card and od.Card.Radius) or 10

local Lq = t('Frame', {
Name = 'RezServerCardHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = self.Container
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder})
})

local Lr = t('Frame', {
Name = 'RezServerCard',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {
BackgroundColor3 = 'Element',
BackgroundTransparency = 'ElementTransparency'
},
Parent = Lq
}, {
t('UICorner', {CornerRadius = UDim.new(0, aJr)}),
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

local afv = t('Frame', {
LayoutOrder = 1,
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
Parent = Lr
})

local zH = 42
local aJs = t('Frame', {
Size = UDim2.fromOffset(zH, zH),
Position = UDim2.fromOffset(0, 1),
BackgroundColor3 = Color3.fromRGB(24, 28, 38),
ClipsDescendants = true,
Parent = afv
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(70, 78, 96), Transparency = 0.5, Thickness = 1})
})

local aJt = (typeof(ct.Icon) == 'string' and ct.Icon ~= '') and ct.Icon
or string.format('rbxthumb://type=GameIcon&id=%d&w=150&h=150', tonumber(game and game.GameId) or 0)
local aJu = t('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = aJt,
ScaleType = Enum.ScaleType.Crop,
Parent = aJs
})

local afw = t('Frame', {
Position = UDim2.fromOffset(zH + 12, 2),
Size = UDim2.new(1, -(zH + 12), 1, -2),
BackgroundTransparency = 1,
Parent = afv
})

local afx = t('TextLabel', {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
Text = tostring(ct.Title or 'Server'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
TextSize = afu and 14 or 15,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'Text'},
Parent = afw
})

local afy = t('TextLabel', {
Position = UDim2.fromOffset(0, 21),
Size = UDim2.new(1, 0, 0, 16),
BackgroundTransparency = 1,
Text = tostring(ct.Subtitle or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular),
TextSize = 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'SubText'},
Parent = afw
})

local aJv = t('Frame', {
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, afu and 54 or 58),
BackgroundTransparency = 1,
Parent = Lr
})

local afz = ct.Buttons or {
{Key = 'Rejoin', LocaleKey = 'ServerRejoin', Label = E.Translate('ServerRejoin'), Icon = 'refresh-cw', Callback = ct.OnRejoin},
{Key = 'Hop', LocaleKey = 'ServerHop', Label = E.Translate('ServerHop'), Icon = 'shuffle', Callback = ct.OnHop},
{Key = 'Lowest', LocaleKey = 'ServerLowest', Label = E.Translate('ServerLowest'), Icon = 'users', Callback = ct.OnLowest},
{Key = 'JobId', LocaleKey = 'ServerJobId', Label = E.Translate('ServerJobId'), Icon = 'copy', Callback = ct.OnCopyJobId},
}
local zI = math.max(1, #afz)
local afA = 8

local Ls = {}
for zJ, gY in ipairs(afz) do
local afB = 1 / zI
local aJw = -math.floor((afA * (zI - 1)) / zI)
local aJx = (zJ - 1) * afB
local aJy = (zJ - 1) * (afA / zI)
local lb = t('TextButton', {
Name = 'Action_' .. tostring(gY.Key or zJ),
Position = UDim2.new(aJx, math.floor(aJy + 0.5), 0, 0),
Size = UDim2.new(afB, aJw, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
Parent = aJv
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})

local aJz = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 9),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = lb
})
if la and la.Utilities and la.Utilities.Icons and gY.Icon then
pcall(function() la.Utilities.Icons:SetIcon(aJz, gY.Icon) end)
end

local afC = t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -7),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = tostring(gY.Label or gY.Key or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = lb
})
if gY.LocaleKey then
E.BindLocale(afC, 'Text', gY.LocaleKey)
end
Ls[zJ] = afC

E.AddSignal(lb.MouseEnter, function()
oe:Create(lb, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(lb.MouseLeave, function()
oe:Create(lb, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(lb.MouseButton1Click, function()
if typeof(gY.Callback) == 'function' then
la:SafeCallback(gY.Callback)
end
end)
end

local afD = t('TextLabel', {
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 15),
BackgroundTransparency = 1,
Text = tostring(ct.Footer or ''),
FontFace = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Regular),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
TextTransparency = 0.2,
ThemeTag = {TextColor3 = 'SubText'},
Parent = Lr
})

local afE = {
Instance = Lq,
Type = 'ServerCard',
SetTitle = function(_, aJA) afx.Text = tostring(aJA or '') end,
SetSubtitle = function(_, aJB) afy.Text = tostring(aJB or '') end,
SetFooter = function(_, aJC) afD.Text = tostring(aJC or '') end,
SetIcon = function(_, aJD) aJu.Image = tostring(aJD or '') end,
SetButtonLabel = function(_, afF, aJE)
if Ls[afF] then
Ls[afF].Text = tostring(aJE or '')
end
end,
SetStatus = function(_, afG, afH, afI)
if afG ~= nil then afx.Text = tostring(afG) end
if afH ~= nil then afy.Text = tostring(afH) end
if afI ~= nil then afD.Text = tostring(afI) end
end,
Destroy = function()
Lq:Destroy()
if sY then
la.Options[sY] = nil
end
end
}
if sY then
la.Options[sY] = afE
end
return afE
end

kM[#kM + 1] = sG
kM[#kM + 1] = Lo
return kM
end)()
end,




[14] = function()
local bjt, aJF, Lt = g(14)
return (function(...)
local Lu = aJF.Parent.Parent
local eT, bP = Lt(Lu.Modules.Creator), Lt(Lu.Modules.Layout)
local aO, aJG, sZ = eT.New, Lu.Components, {}
sZ.__index = sZ
sZ.__type = 'Button'

function sZ:New(zK, aJH)
local Lv = typeof(zK) == 'string' and zK or nil
local I = typeof(zK) == 'table' and zK or aJH
assert(typeof(I) == 'table' and I.Title, 'Button - Missing Title')
I.Callback = I.Callback or function() end
local ac = Lt(aJG.Element)(I.Title, I.Description, self.Container, true, {Icon = I.Icon})
local afJ = nil
if I.RightIcon ~= false then
afJ = (aO('ImageLabel', {
Size = UDim2.fromOffset(bP.Card.IconSize, bP.Card.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bP.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 1,
Parent = ac.Frame,
ThemeTag = {ImageColor3 = 'Text'}
}))
self.Library.Utilities.Icons:SetIcon(afJ, typeof(I.RightIcon) == 'string' and I.RightIcon or 'chevron-right')
end

if I.Verified then
eT.SetVerifiedBadge(ac.TitleLabel, true, bP.IsMobile and 13 or 15)
end
function ac:SetVerified(aJI)
eT.SetVerifiedBadge(ac.TitleLabel, aJI, bP.IsMobile and 13 or 15)
end

local ta = I.Avatar ~= nil and I.Avatar or I.Image
local aJJ = ta ~= nil or I.Decoration ~= nil or I.Fallback ~= nil or I.FallbackIcon ~= nil or I.PlatformIcon ~= nil or I.Status ~= nil or I.StatusColor ~= nil or I.ShowAvatar == true
local lc = tonumber(I.AvatarSize) or (bP.IsMobile and 34 or 40)
local afK = I.AvatarCorner == 'Circle' and UDim.new(1, 0) or (typeof(I.AvatarCorner) == 'number' and UDim.new(0, I.AvatarCorner) or UDim.new(1, 0))
local gZ, zL, afL, afM, fI, oE, afN

local function oF()
if gZ then
return
end
local Lw = bP.Card.LeftInset
local afO = lc + 12
ac.LabelHolder.Position = UDim2.fromOffset(Lw + afO, 0)
ac.LabelHolder.Size = UDim2.new(1, -(Lw + afO + bP.Card.DefaultLabelRightReserve), 0, 0)
aO('UISizeConstraint', {
MinSize = Vector2.new(0, lc + (bP.IsMobile and 14 or 18)),
Parent = ac.Frame
})
gZ = aO('Frame', {
Name = 'AvatarWrap',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, Lw, 0.5, 0),
Size = UDim2.fromOffset(lc, lc),
BackgroundColor3 = I.AccentColor or I.Color or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
ZIndex = 2,
Parent = ac.Frame
}, {
aO('UICorner', {CornerRadius = afK}),
aO('UIStroke', {Thickness = 1.4, Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}})
})
if I.FallbackIcon then
zL = aO('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(lc * 0.56), math.floor(lc * 0.56)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 2,
Parent = gZ
})
self.Library.Utilities.Icons:SetIcon(zL, I.FallbackIcon)
else
zL = aO('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(I.Fallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bP.IsMobile and 13 or 15,
ZIndex = 2,
Parent = gZ
})
end
afL = aO('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 3,
Parent = gZ
}, {aO('UICorner', {CornerRadius = afK})})
local afP = math.floor(lc * 1.28 + 0.5)
afM = aO('ImageLabel', {
Name = 'AvatarDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(afP, afP),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 5,
Parent = gZ
})
if I.PlatformIcon then
local zM = bP.IsMobile and 13 or 15
afN = aO('Frame', {
Name = 'PlatformBadge',
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, -2, 1, 2),
Size = UDim2.fromOffset(zM, zM),
BackgroundColor3 = Color3.fromRGB(18, 20, 28),
ZIndex = 6,
Parent = gZ
}, {
aO('UICorner', {CornerRadius = UDim.new(1, 0)}),
aO('UIStroke', {Thickness = 1.5, ThemeTag = {Color = 'Element'}})
})
local aJK = aO('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(zM - 4, zM - 4),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 7,
Parent = afN
})
self.Library.Utilities.Icons:SetIcon(aJK, I.PlatformIcon)
end
end

function ac:SetAvatar(aJL, aJM)
oF()
eT.ApplyImageSource(afL, aJL, aJM or I.AvatarCacheKey, zL)
end

function ac:SetDecoration(aJN, aJO)
oF()
eT.ApplyImageSource(afM, aJN, aJO or I.DecorationCacheKey)
end

function ac:SetStatusColor(zN)
oF()
if not fI then
fI = aO('Frame', {
Name = 'StatusDot',
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 1, 1, 1),
Size = UDim2.fromOffset(bP.IsMobile and 10 or 11, bP.IsMobile and 10 or 11),
BackgroundColor3 = typeof(zN) == 'Color3' and zN or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = gZ
}, {
aO('UICorner', {CornerRadius = UDim.new(1, 0)}),
aO('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
if typeof(zN) == 'Color3' then
fI.BackgroundTransparency = 0
fI.BackgroundColor3 = zN
fI.Visible = true
if oE then
oE.Visible = false
end
else
fI.Visible = false
end
end

function ac:SetStatus(Lx)
if typeof(Lx) == 'Color3' then
ac:SetStatusColor(Lx)
return
end
oF()
local afQ, afR = eT.ResolveStatusInfo(Lx)
if not afQ then
if fI then
fI.Visible = false
end
return
end
ac:SetStatusColor(afQ)
if afR then
local afS = eT.GetCustomIconAsset(afR)
if afS then
if not oE then
local afT = bP.IsMobile and 12 or 13
oE = aO('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(afT, afT),
BackgroundTransparency = 1,
ZIndex = 7,
Parent = fI
})
end
oE.Image = afS
oE.Visible = true
fI.BackgroundTransparency = 1
end
end
end

function ac:SetAccentColor(afU)
oF()
if typeof(afU) == 'Color3' then
gZ.BackgroundColor3 = afU
end
end

if aJJ then
oF()
if ta and ta ~= '' then
ac:SetAvatar(ta)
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
local zO = tonumber(I.PopoutHeight) or (bP.IsMobile and 18 or 24)
local zP = aO('Frame', {
Name = 'ButtonPopoutWrap',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
ac.Frame.Parent = zP
ac.Frame.Position = UDim2.fromOffset(0, zO)
local afV = aO('ImageLabel', {
Name = 'PopoutCharacter',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = zP
})
eT.AddSignal(ac.Frame:GetPropertyChangedSignal('AbsoluteSize'), function()
zP.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zO)
end)
task.defer(function()
zP.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zO)
end)
local Ly = I.PopoutImage or ta or ''
local afW = eT.BindSmartPopoutLayout(ac.Frame, nil, afV, {
PopoutHeight = zO,
PopoutRaw = Ly,
PopoutMode = 'Standalone',
Side = I.PopoutSide or 'Right'
})
if Ly ~= '' then
eT.ApplyImageSource(afV, Ly, I.PopoutCacheKey, nil, afW)
task.defer(afW)
end
end

function ac:Lock(bju)
if self.Locked then
return
end
self.Locked = true
if self.DescLabel then
self.DescLabel.Visible = false
end
if not self.LockOverlay then
local afX = bP.IsMobile and 16 or 20
self.LockOverlay = aO('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = ac.Frame
}, {aO('UICorner', {CornerRadius = UDim.new(0, bP.Card.Radius)})})
self.LockIcon = aO('ImageLabel', {
Size = UDim2.fromOffset(afX, afX),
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
if Lv then
self.Library.Options[Lv] = ac
local aJP = ac.Destroy
function ac:Destroy()
aJP(self)
self.Library.Options[Lv] = nil
end
end
ac.Instance = ac
return ac
end
return sZ
end)()
end,




[15] = function()
local bjv, aJQ, tb = g(15)
return (function(...)
local aJR = game:GetService'Players'
local afY = game:GetService'UserInputService'
local aJS = aJR.LocalPlayer
local zQ, Lz = aJS:GetMouse(), aJQ.Parent.Parent
local dt, zR = tb(Lz.Modules.Creator), tb(Lz.Modules.Layout)
local ad, LA, tc = dt.New, Lz.Components, {}
tc.__index = tc
tc.__type = 'Colorpicker'

function tc:New(afZ, bi)
local oG = self.Library
assert(bi.Title, 'Colorpicker - Missing Title')
assert(bi.Default, 'AddColorPicker: Missing default value.')
local A = {
Value = bi.Default or bi.Value,
Transparency = bi.Transparency or 0,
UpdateOnChange = bi.UpdateOnChange or bi.UpdateWhileSliding or false,
Type = 'Colorpicker',
Title = type(bi.Title) == 'string' and bi.Title or dt.Translate('ColorpickerTitle'),
Callback = bi.Callback or function(bjw) end
}

function A:SetHSVFromRGB(aJT)
local aJU, aJV, aJW = Color3.toHSV(aJT)
A.Hue = aJU
A.Sat = aJV
A.Vib = aJW
end
A:SetHSVFromRGB(A.Value)
local ld = tb(LA.Element)(bi.Title, bi.Description, self.Container, true, {LabelRightReserve = zR.Card.SwatchLabelRightReserve})
A.SetTitle = ld.SetTitle
A.SetDesc = ld.SetDesc
local LB = (ad('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = A.Value, Parent = ld.Frame}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local aga = zR.IsMobile and 20 or 26
ad('ImageLabel', {
Size = UDim2.fromOffset(aga, aga),
Position = UDim2.new(1, -zR.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
Parent = ld.Frame,
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40)
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), LB})

local function aJX()
local cO, aw = tb(LA.Dialog):Create(), zR.IsMobile
cO.Title.Text = A.Title
cO.Root.Size = UDim2.fromOffset(aw and 316 or 430, aw and 244 or 330)
local du, eh, ei, iW, aJY, aJZ, aKa, aKb = A.Hue, A.Sat, A.Vib, A.Transparency, A.Hue, A.Sat, A.Vib, A.Transparency
local dv = aw and 36 or 55
local aKc, aKd = aw and 126 or 180, aw and 114 or 160
local LC = aw and 12 or 20
local agb, LD, agc = aw and 156 or 220, aw and 61 or 88, aw and 18 or 24
local agd, age = aw and 138 or 190, aw and 10 or 12
local aKe, aKf = aw and 146 or 210, aw and 162 or 230
local aKg, agf = aw and 66 or 90, aw and 22 or 32
local iX = aw and 28 or 40
local td = aw and (bi.Transparency and 180 or 166) or (bi.Transparency and 260 or 240)
local te = aw and (bi.Transparency and 252 or 238) or (bi.Transparency and 360 or 340)

local function tf()
local oH = tb(LA.Textbox)()
oH.Frame.Parent = cO.Root
oH.Frame.Size = UDim2.new(0, aKg, 0, agf)
if aw then
oH.Input.TextSize = 11
oH.Container.Position = UDim2.new(0, 6, 0, 0)
oH.Container.Size = UDim2.new(1, -12, 1, 0)
end
return oH
end

local function tg(aKh, aKi)
return (ad('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aKh,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = aw and 11 or 13,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, 0, 0, agf),
Position = aKi,
BackgroundTransparency = 1,
Parent = cO.Root,
ThemeTag = {TextColor3 = 'Text'}
}))
end

local function oI()
local LE = Color3.fromHSV(du, eh, ei)
return {
R = math.floor(LE.R * 255),
G = math.floor(LE.G * 255),
B = math.floor(LE.B * 255)
}
end
local agg = (ad('ImageLabel', {
Size = UDim2.new(0, aw and 14 or 18, 0, aw and 14 or 18),
ScaleType = Enum.ScaleType.Fit,
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Image = 'http://www.roblox.com/asset/?id=4805639000'
}))
local oJ, aKj = (ad('ImageLabel', {
Size = UDim2.fromOffset(aKc, aKd),
Position = UDim2.fromOffset(LC, dv),
Image = 'rbxassetid://4155801252',
BackgroundColor3 = A.Value,
BackgroundTransparency = 0,
Parent = cO.Root
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), agg})), (ad('Frame', {
BackgroundColor3 = A.Value,
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = A.Transparency
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local bjx, LF = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(LC + LD + (aw and 4 or 4), agb),
Size = UDim2.fromOffset(LD, agc),
Parent = cO.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
aKj
})), (ad('Frame', {BackgroundColor3 = A.Value, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local bjy, LG = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(LC, agb),
Size = UDim2.fromOffset(LD, agc),
Parent = cO.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
LF
})), {}
for agh = 0, 1, 0.1 do
LG[#LG + 1] = ColorSequenceKeypoint.new(agh, Color3.fromHSV(agh, 1, 1))
end
local aKk, agi = (ad('UIGradient', {Color = ColorSequence.new(LG), Rotation = 90})), (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
local aKl, LH, zS = (ad('Frame', {
Size = UDim2.fromOffset(aw and 12 or 14, aw and 12 or 14),
BorderSizePixel = 0,
Parent = agi,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})})), (ad('Frame', {Size = UDim2.fromOffset(age, agd), Position = UDim2.fromOffset(aKe, dv), Parent = cO.Root}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), aKk, agi})), tf()
zS.Frame.Position = UDim2.fromOffset(td, dv)
tg('Hex', UDim2.fromOffset(te, dv))
local th = tf()
th.Frame.Position = UDim2.fromOffset(td, dv + iX)
tg('Red', UDim2.fromOffset(te, dv + iX))
local ti = tf()
ti.Frame.Position = UDim2.fromOffset(td, dv + (iX * 2))
tg('Green', UDim2.fromOffset(te, dv + (iX * 2)))
local tj = tf()
tj.Frame.Position = UDim2.fromOffset(td, dv + (iX * 3))
tg('Blue', UDim2.fromOffset(te, dv + (iX * 3)))
local tk
if bi.Transparency then
tk = tf()
tk.Frame.Position = UDim2.fromOffset(td, dv + (iX * 4))
tg('Alpha', UDim2.fromOffset(te, dv + (iX * 4)))
end
local zT, agj, LI
if bi.Transparency then
local agk = (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
agj = (ad('Frame', {
Size = UDim2.fromOffset(aw and 12 or 14, aw and 12 or 14),
BorderSizePixel = 0,
Parent = agk,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})}))
LI = (ad('Frame', {Size = UDim2.fromScale(1, 1)}, {
ad('UIGradient', {
Transparency = NumberSequence.new {NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)},
Rotation = 270
}),
ad('UICorner', {CornerRadius = UDim.new(1, 0)})
}))
zT = (ad('Frame', {
Size = UDim2.fromOffset(age, agd),
Position = UDim2.fromOffset(aKf, dv),
Parent = cO.Root,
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
Parent = cO.Root
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)})}),
LI,
agk
}))
end

local function ha()
oJ.BackgroundColor3 = Color3.fromHSV(du, 1, 1)
aKl.Position = UDim2.new(0, -1, du, -6)
agg.Position = UDim2.new(eh, 0, 1 - ei, 0)
LF.BackgroundColor3 = Color3.fromHSV(du, eh, ei)
zS.Input.Text = `#{Color3.fromHSV(du, eh, ei):ToHex()}`
th.Input.Text = oI()['R']
ti.Input.Text = oI()['G']
tj.Input.Text = oI()['B']
if bi.Transparency then
LI.BackgroundColor3 = Color3.fromHSV(du, eh, ei)
LF.BackgroundTransparency = iW
agj.Position = UDim2.new(0, -1, 1 - iW, -6)
tk.Input.Text = `{oG.Utilities:Round((1 - iW) * 100, 0)}%`
end
if A.UpdateOnChange then
A:SetValue({du, eh, ei}, iW)
end
end
dt.AddSignal(zS.Input.FocusLost, function(aKm)
if aKm then
local aKn, agl = pcall(Color3.fromHex, zS.Input.Text)
if aKn and typeof(agl) == 'Color3' then
du, eh, ei = Color3.toHSV(agl)
end
end
ha()
end)
dt.AddSignal(th.Input.FocusLost, function(aKo)
if aKo then
local agm = oI()
local aKp, agn = pcall(Color3.fromRGB, th.Input.Text, agm['G'], agm['B'])
if aKp and typeof(agn) == 'Color3' then
if tonumber(th.Input.Text) <= 255 then
du, eh, ei = Color3.toHSV(agn)
end
end
end
ha()
end)
dt.AddSignal(ti.Input.FocusLost, function(aKq)
if aKq then
local ago = oI()
local aKr, agp = pcall(Color3.fromRGB, ago['R'], ti.Input.Text, ago['B'])
if aKr and typeof(agp) == 'Color3' then
if tonumber(ti.Input.Text) <= 255 then
du, eh, ei = Color3.toHSV(agp)
end
end
end
ha()
end)
dt.AddSignal(tj.Input.FocusLost, function(aKs)
if aKs then
local agq = oI()
local aKt, agr = pcall(Color3.fromRGB, agq['R'], agq['G'], tj.Input.Text)
if aKt and typeof(agr) == 'Color3' then
if tonumber(tj.Input.Text) <= 255 then
du, eh, ei = Color3.toHSV(agr)
end
end
end
ha()
end)
if bi.Transparency then
dt.AddSignal(tk.Input.FocusLost, function(aKu)
if aKu then
pcall(function()
local LJ = tonumber(tk.Input.Text)
iW = LJ >= 0 and LJ <= 100 and 1 - LJ * 0.01 or iW
end)
end
ha()
end)
end

local function aKv(aKw, aKx)
local tl = oJ.AbsolutePosition.X
local LK = tl + oJ.AbsoluteSize.X
local tm = oJ.AbsolutePosition.Y
local LL = tm + oJ.AbsoluteSize.Y
if LK <= tl or LL <= tm then return end
local aKy = math.clamp(aKw or zQ.X, tl, LK)
local aKz = math.clamp(aKx or zQ.Y, tm, LL)
eh = (aKy - tl) / (LK - tl)
ei = 1 - ((aKz - tm) / (LL - tm))
ha()
end

local function aKA(bjz, aKB)
local tn = LH.AbsolutePosition.Y
local LM = tn + LH.AbsoluteSize.Y
if LM <= tn then return end
local aKC = math.clamp(aKB or zQ.Y, tn, LM)
du = ((aKC - tn) / (LM - tn))
ha()
end

local function aKD(bjA, aKE)
local to = zT.AbsolutePosition.Y
local LN = to + zT.AbsoluteSize.Y
if LN <= to then return end
local aKF = math.clamp(aKE or zQ.Y, to, LN)
iW = 1 - ((aKF - to) / (LN - to))
ha()
end

local iY, tp = nil, nil
local function ags(LO, LP)
if iY == 'sv' then
aKv(LO, LP)
elseif iY == 'hue' then
aKA(LO, LP)
elseif iY == 'alpha' then
aKD(LO, LP)
end
end
local function LQ(aKG, tq)
if tq.UserInputType == Enum.UserInputType.MouseButton1 or tq.UserInputType == Enum.UserInputType.Touch then
iY = aKG
tp = tq
ags(tq.Position.X, tq.Position.Y)
end
end
dt.AddSignal(oJ.InputBegan, function(aKH) LQ('sv', aKH) end)
dt.AddSignal(LH.InputBegan, function(aKI) LQ('hue', aKI) end)
if bi.Transparency then
dt.AddSignal(zT.InputBegan, function(aKJ) LQ('alpha', aKJ) end)
end
local LR = afY.InputChanged:Connect(function(tr)
if iY and (tr == tp or tr.UserInputType == Enum.UserInputType.MouseMovement or tr.UserInputType == Enum.UserInputType.Touch) then
ags(tr.Position.X, tr.Position.Y)
end
end)
local LS = afY.InputEnded:Connect(function(LT)
if iY and (LT == tp or LT.UserInputType == Enum.UserInputType.MouseButton1 or LT.UserInputType == Enum.UserInputType.Touch) then
iY = nil
tp = nil
end
end)
cO.Closing:Connect(function()
iY = nil
tp = nil
if LR then LR:Disconnect(); LR = nil end
if LS then LS:Disconnect(); LS = nil end
end)
ha()
cO:Button(dt.Translate('Done'), function()
A:SetValue({du, eh, ei}, iW)
end)
cO:Button(dt.Translate('Cancel'), function()
A:SetValue({aJY, aJZ, aKa}, aKb)
end)
cO:Open()
end

function A:Display()
rawset(A, 'Value', Color3.fromHSV(A.Hue, A.Sat, A.Vib))
LB.BackgroundColor3 = A.Value
LB.BackgroundTransparency = A.Transparency
if typeof(A.Callback) == 'function' then
oG:SafeCallback(A.Callback, A.Value)
end
if typeof(A.Changed) == 'function' then
oG:SafeCallback(A.Changed, A.Value)
end
end

function A:SetValue(LU, aKK)
local aKL = Color3.fromHSV(LU[1], LU[2], LU[3])
rawset(A, 'Transparency', aKK or 0)
A:SetHSVFromRGB(aKL)
A:Display()
end

function A:SetValueRGB(aKM, aKN)
rawset(A, 'Transparency', aKN or 0)
A:SetHSVFromRGB(aKM)
A:Display()
end

function A:OnChanged(agt)
A.Changed = agt
oG:SafeCallback(agt, A.Value, A.Value)
end

function A:Destroy()
ld:Destroy()
oG.Options[afZ] = nil
end
dt.AddSignal(ld.Frame.MouseButton1Click, function()
aJX()
end)
A:Display()
oG.Options[afZ] = A
A.Instance = ld
return setmetatable(A, {
__newindex = function(aKO, LV, ts)
local agu = typeof(ts)
if LV == 'Value' then
if agu == 'table' then
task.spawn(A.SetValue, A, ts, A.Transparency)
else
task.spawn(A.SetValueRGB, A, ts, A.Transparency)
end
elseif LV == 'Transparency' and agu == 'number' then
task.spawn(A.SetValueRGB, A, A.Value, ts)
else
rawset(aKO, LV, ts)
end
end
})
end
return tc
end)()
end,




[16] = function()
local bjB, aKP, tt = g(16)
return (function(...)
local aKQ, zU, LW, zV = game:GetService'UserInputService', game:GetService'Players'.LocalPlayer:GetMouse(), game:GetService'Workspace'.CurrentCamera, aKP.Parent.Parent
local aX, agv, bQ = tt(zV.Modules.Creator), tt(zV.Packages.Flipper), tt(zV.Modules.Layout)
local aa, agw, tu = aX.New, zV.Components, {}
tu.__index = tu
tu.__type = 'Dropdown'

local function aKR(iZ)
if type(iZ) == 'table' then
return iZ.Value ~= nil and iZ.Value or (iZ.Id ~= nil and iZ.Id or (iZ.Label or tostring(iZ)))
end
return iZ
end

local function LX(aKS)
local zW = tostring(aKS or ''):lower()
if zW == 'image' or zW == 'visual' or zW == 'card' or zW == 'media' then
return 'Image'
end
return 'Basic'
end

local function aKT(eU)
if type(eU) == 'table' then
return (eU.Image or eU.image or eU.Url or eU.url or eU.Local or eU.localPath or eU.Model or eU.Icon) ~= nil
end
return type(eU) == 'string' and eU ~= ''
end

function tu:New(agx, L)
local bR = self.Library
local zX = (type(L.Images) == 'table' and next(L.Images) ~= nil)
or typeof(L.ImageResolver) == 'function'
if not zX and type(L.Values) == 'table' then
for _, agy in next, L.Values do
if type(agy) == 'table' and aKT(agy) then
zX = true
break
end
end
end
local agz = L.Mode ~= nil and LX(L.Mode)
or (L.VisualMode ~= nil and LX(L.VisualMode))
or (zX and 'Image' or 'Basic')
local LY = L.AllowModeSwitch
if LY == nil then
LY = (agz == 'Image' or zX)
end

local d, ja = {
Values = (function()
local LZ = {}
for _, aKU in next, L.Values or {} do
LZ[#LZ + 1] = aKU
end
return LZ
end)(),
Value = L.Default or L.Value,
Multi = L.Multi or false,
AutoDeselect = L.AutoDeselect or false,
Searchable = L.Searchable or false,
FocusSearch = L.FocusSearch ~= nil and L.FocusSearch or true,
SearchPlaceholder = L.SearchPlaceholder or aX.Translate('SearchPlaceholder'),
Mode = agz,
AllowModeSwitch = LY == true,
FallbackIcon = L.FallbackIcon,
Images = type(L.Images) == 'table' and L.Images or {},
SubTexts = type(L.SubTexts) == 'table' and L.SubTexts or {},
Models = type(L.Models) == 'table' and L.Models or {},
ImageResolver = typeof(L.ImageResolver) == 'function' and L.ImageResolver or nil,
ResolvedCache = {},
Displayer = typeof(L.Displayer) == 'function' and L.Displayer or function(jb)
if type(jb) == 'table' then
local Ma = jb.Label or jb.Title or jb.Name or jb.Value
return typeof(Ma) ~= 'number' and tostring(bR.Utilities:Prettify(Ma)) or Ma
end
return typeof(jb) ~= 'number' and tostring(bR.Utilities:Prettify(jb)) or jb
end,
CustomDisplayer = (typeof(L.Displayer) == 'function' and L.Displayer and true) or false,
Buttons = {},
Opened = false,
Type = 'Dropdown',
Callback = L.Callback or function() end,
Changed = L.Changed or function() end
}, tt(agw.Element)(L.Title, L.Description, self.Container, false, {LabelRightReserve = bQ.Card.ControlLabelRightReserve, Icon = L.Icon})
d.SetTitle = ja.SetTitle
d.SetDesc = ja.SetDesc
local hb, aY = bQ.Dropdown, bQ.Card

local function agA(eV, hc, bj, aKV, aKW)
if hc then
hc.Visible = false
hc:ClearAllChildren()
end
local fJ = nil
local zY = nil
local zZ = aKW
if type(bj) == 'table' then
local Aa = bj.Local or bj.localPath or bj.Path or bj.path
local Mb = bj.Url or bj.url or bj.Image or bj.image or bj.Asset or bj.asset
if type(Aa) == 'string' and Aa ~= '' and typeof(isfile) == 'function' and isfile(Aa) then
fJ = Aa
elseif type(Mb) == 'string' and Mb ~= '' then
fJ = Mb
end
zY = bj.Model or bj.model
if type(bj.Icon) == 'string' and bj.Icon ~= '' then
zZ = bj.Icon
end
elseif type(bj) == 'string' and bj ~= '' then
fJ = bj
elseif typeof(bj) == 'Instance' then
zY = bj
end
if fJ and fJ:sub(1, 7) == 'lucide:' then
eV.ImageTransparency = 0
pcall(function() bR.Utilities.Icons:SetIcon(eV, fJ:sub(8)) end)
return true
elseif fJ and fJ ~= '' then
eV.ImageTransparency = 0
if aX.ApplyImageSource then
aX.ApplyImageSource(eV, fJ, aKV)
else
eV.Image = fJ
eV.Visible = true
end
return true
elseif typeof(zY) == 'Instance' and hc then
local aKX = pcall(function()
local oK = zY:Clone()
oK.Parent = hc
local tv, oL
if oK:IsA('Model') then
tv, oL = oK:GetBoundingBox()
elseif oK:IsA('BasePart') then
tv, oL = oK.CFrame, oK.Size
end
if tv and oL then
local Mc = math.max(oL.X, oL.Y, oL.Z, 1) * 1.45
local Md = Instance.new('Camera')
Md.CFrame = CFrame.lookAt(tv.Position + Vector3.new(Mc * 0.72, Mc * 0.48, Mc * 0.72), tv.Position)
Md.Parent = hc
hc.CurrentCamera = Md
hc.Visible = true
end
end)
if aKX and hc.Visible then
eV.Visible = false
return true
end
end
if type(zZ) == 'string' and zZ ~= '' then
eV.ImageTransparency = 0.25
pcall(function() bR.Utilities.Icons:SetIcon(eV, zZ) end)
return true
end
eV.Image = ''
eV.Visible = false
return false
end

local function agB(dw, aKY)
if typeof(aKY) == 'Instance' then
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

local function agC(bk)
local tw = aKR(bk)
local agD = tostring(tw)
local tx = d.ResolvedCache[agD]
if tx ~= nil and tx.hasVisual then
return tx
end
local hd = d.Images[tw]
if hd == nil and type(bk) == 'table' then
hd = bk.Image or bk.image or bk.Url or bk.url or bk.Local or bk.localPath or bk.Model or (bk.Icon and ('lucide:' .. tostring(bk.Icon)) or nil)
end
local jc = (tx and tx.subText) or d.SubTexts[tw]
if jc == nil and type(bk) == 'table' then
jc = bk.SubText or bk.Subtitle or bk.Artist or bk.Desc
end
local ty = d.Models[tw] or (type(bk) == 'table' and bk.Model or nil)
if not agB(hd, ty) and d.ImageResolver then
local aKZ, bS, Me = pcall(d.ImageResolver, bk)
if aKZ then
if type(bS) == 'table' then
hd = bS
if bS.Model or bS.model then
ty = bS.Model or bS.model
end
if bS.SubText or bS.Subtitle or bS.Artist then
jc = jc or bS.SubText or bS.Subtitle or bS.Artist
end
elseif type(bS) == 'string' and bS ~= '' then
hd = bS
elseif typeof(bS) == 'Instance' then
ty = bS
end
if type(Me) == 'string' and Me ~= '' then
jc = jc or Me
end
end
end
local agE = {
key = tw,
spec = hd,
model = ty,
subText = type(jc) == 'string' and jc or nil,
fallbackIcon = (type(hd) == 'table' and hd.Icon) or (type(bk) == 'table' and bk.Icon) or d.FallbackIcon,
hasVisual = agB(hd, ty)
}
d.ResolvedCache[agD] = agE
return agE
end

local Mf = math.max(16, aY.ControlHeight - 10)
local Mg = aa('ImageLabel', {
Name = 'SelectedThumb',
Size = UDim2.fromOffset(Mf, Mf),
Position = UDim2.new(0, 6, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.85,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
ScaleType = Enum.ScaleType.Crop,
Visible = false,
Image = ''
}, {aa('UICorner', {CornerRadius = UDim.new(0, 5)})})
local Ab, aLa = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = 'Value',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = aY.ControlTextSize,
TextWrapped = false,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(bQ.IsMobile and 22 or 30), 0, aY.TitleHeight),
Position = UDim2.new(0, bQ.IsMobile and 6 or 8, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'Text'}
}), (function()
local agF = aa('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(aY.IconSize, aY.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -hb.ChevronInset, 0.5, 0),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
pcall(function() bR.Utilities.Icons:SetIcon(agF, 'chevron-down') end)
return agF
end)()
local le, aLb, aLc = aa('TextButton', {
Size = UDim2.fromOffset(aY.ControlMaxWidth, aY.ControlHeight),
Position = UDim2.new(1, -aY.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = ja.Frame,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, aY.ControlCornerRadius)}),
aa('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
aLa,
Mg,
Ab
}), aY.ControlMaxWidth, aY.ControlMinWidth

local function agG()
local aLd = ja.Frame.AbsoluteSize.X - (aY.TrailingInset + 8)
local aLe = math.max(aLc, math.min(aLb, aLd))
le.Size = UDim2.fromOffset(aLe, aY.ControlHeight)
end
local Mh = aa('UIListLayout', {Padding = UDim.new(0, bQ.IsMobile and 3 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
local tz = d.Searchable or d.AllowModeSwitch
local lf = hb.SearchHeight
local agH = lf + 10
local Ac = aa('ScrollingFrame', {
Size = UDim2.new(1, -10, 1, tz and -(agH + 4) or -10),
Position = UDim2.fromOffset(5, tz and agH or 5),
BackgroundTransparency = 1,
BottomImage = 'rbxassetid://6889812791',
MidImage = 'rbxassetid://6889812721',
TopImage = 'rbxassetid://6276641225',
ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
ScrollBarImageTransparency = 0.85,
ScrollBarThickness = 4,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0)
}, {Mh})
local oM = aa('Frame', {
Size = UDim2.fromScale(1, 0.6),
ThemeTag = {BackgroundColor3 = 'DropdownHolder'}
}, {
Ac,
aa('UICorner', {CornerRadius = UDim.new(0, 10)}),
aa('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.25, ThemeTag = {Color = 'DropdownBorder'}})
})
local agI = aa('Frame', {
Name = 'DropdownToolbar',
Size = UDim2.new(1, -10, 0, lf),
Position = UDim2.fromOffset(5, 5),
BackgroundTransparency = 1,
Visible = tz,
Parent = oM
})
local jd = tt(agw.Textbox)(agI, true)
jd.Frame.Visible = d.Searchable
jd.Frame.AnchorPoint = Vector2.new(0, 0.5)
jd.Frame.Position = UDim2.new(0, 0, 0.5, 0)
jd.Frame.Size = UDim2.new(1, d.AllowModeSwitch and -(lf + 6) or 0, 1, 0)
jd.Input.PlaceholderText = d.SearchPlaceholder
aX.BindLocale(jd.Input, 'PlaceholderText', function()
return L.SearchPlaceholder and aX.TranslateRaw(L.SearchPlaceholder) or aX.Translate('SearchPlaceholder')
end)
jd.Input.Text = ''

local Ad = aa('ImageLabel', {
Size = UDim2.fromOffset(14, 14),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
local Ae = aa('TextLabel', {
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
local aLf = aa('TextButton', {
Name = 'ModeSwitchButton',
Size = d.Searchable and UDim2.fromOffset(lf, lf) or UDim2.new(1, 0, 1, 0),
Position = d.Searchable and UDim2.new(1, 0, 0.5, 0) or UDim2.fromScale(0, 0.5),
AnchorPoint = Vector2.new(d.Searchable and 1 or 0, 0.5),
BackgroundTransparency = 0.9,
Text = '',
Visible = d.AllowModeSwitch,
Parent = agI,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 7)}),
aa('UIStroke', {Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, ThemeTag = {Color = 'InElementBorder'}}),
Ad,
Ae
})
local function agJ()
if not d.AllowModeSwitch then
return
end
local aLg = d.Mode == 'Image' and 'list' or 'layout-grid'
pcall(function() bR.Utilities.Icons:SetIcon(Ad, aLg) end)
if d.Searchable then
Ad.Position = UDim2.fromScale(0.5, 0.5)
Ae.Visible = false
else
Ad.Position = UDim2.new(0, 13, 0.5, 0)
Ae.Visible = true
Ae.Text = d.Mode == 'Image' and 'View: Image  (Switch to Basic)' or 'View: Basic  (Switch to Image)'
end
end
agJ()

local aLh = hb.OptionHeight
local lg = jd.Input
local he = aa('Frame', {
BackgroundTransparency = 1,
Size = UDim2.fromOffset(hb.MinMenuWidth, math.min(hb.MaxMenuHeight, 320)),
Parent = self.Library.GUI,
Visible = false
}, {oM, aa('UISizeConstraint', {MinSize = Vector2.new(hb.MinMenuWidth, 0)})})
bR.OpenFrames[#bR.OpenFrames + 1] = he

local function Af()
local Ag = LW.ViewportSize
local agK = 0
if Ag.Y - le.AbsolutePosition.Y < he.AbsoluteSize.Y - 5 then
agK = he.AbsoluteSize.Y - 5 - (Ag.Y - le.AbsolutePosition.Y) + (bQ.IsMobile and 16 or 40)
end
local aLi = math.clamp(le.AbsolutePosition.X - 1, 6, math.max(6, Ag.X - he.AbsoluteSize.X - 6))
local aLj = math.clamp(le.AbsolutePosition.Y - 5 - agK, 6, math.max(6, Ag.Y - he.AbsoluteSize.Y - 6))
he.Position = UDim2.fromOffset(aLi, aLj)
end
local hf = 0

local function agL()
local aLk = tz and (lf + 10) or 0
local aLl = tz and (lf + 6) or 0
local aLm = math.min(hb.MaxMenuHeight + (d.Mode == 'Image' and 80 or 0), math.max(140, LW.ViewportSize.Y - 24))
he.Size = UDim2.fromOffset(hf, math.min(aLm - aLk, Mh.AbsoluteContentSize.Y + 12 + aLl))
end

local function aLn()
Ac.CanvasSize = UDim2.fromOffset(0, Mh.AbsoluteContentSize.Y)
end

local function aLo()
d:BuildDropdownList()
end
Af()
agL()
agG()
aX.AddSignal(le:GetPropertyChangedSignal'AbsolutePosition', Af)
aX.AddSignal(ja.Frame:GetPropertyChangedSignal'AbsoluteSize', function()
agG()
Af()
end)
aX.AddSignal(lg:GetPropertyChangedSignal'Text', aLo)
aX.AddSignal(aLf.MouseButton1Click, function()
d:SetMode(d.Mode == 'Image' and 'Basic' or 'Image')
end)
local agM = self.ScrollFrame

function d:Open()
d.Opened = true
agM.ScrollingEnabled = false
he.Visible = true
oM:TweenSize(UDim2.fromScale(1, 1), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
if d.Searchable then
lg.Text = ''
if d.FocusSearch then
lg:CaptureFocus()
end
end
end

function d:Close()
d.Opened = false
agM.ScrollingEnabled = true
oM.Size = UDim2.fromScale(1, 0.6)
he.Visible = false
if d.Searchable then
lg.Text = ''
lg:ReleaseFocus()
end
end
aX.AddSignal(le.MouseButton1Click, function()
if d.Locked then
return
end
d:Open()
end)
aX.AddSignal(aKQ.InputBegan, function(agN)
if agN.UserInputType == Enum.UserInputType.MouseButton1 or agN.UserInputType == Enum.UserInputType.Touch then
if not d.Opened then
return
end
local Ah, agO = oM.AbsolutePosition, oM.AbsoluteSize
if zU.X < Ah.X or zU.X > Ah.X + agO.X or zU.Y < (Ah.Y - 20 - 1) or zU.Y > Ah.Y + agO.Y then
d:Close()
end
end
end)

function d:Display()
local aLp, je = d.Values, ''
local tA = nil
if d.Multi and type(d.Value) == 'table' then
for _, Mi in next, aLp do
if d.Value[Mi] then
if not tA then
tA = Mi
end
je = `{je}{d.Displayer(Mi)}, `
end
end
je = je:sub(1, #je - 2)
else
tA = d.Value
je = d.Value and d.Displayer(d.Value) or ''
end
Ab.Text = (je == '' and '--' or je)
local Ai = d.Mode == 'Image' and tA ~= nil
if Ai then
local Aj = agC(tA)
local aLq = agA(Mg, nil, Aj.spec or Aj.model, 'dd_btn_' .. tostring(Aj.key), Aj.fallbackIcon)
Ai = aLq == true
end
Mg.Visible = Ai
local agP = Ai and (Mf + 12) or (bQ.IsMobile and 6 or 8)
local aLr = bQ.IsMobile and 20 or 26
Ab.Position = UDim2.new(0, agP, 0.5, 0)
Ab.Size = UDim2.new(1, -(agP + aLr), 0, aY.TitleHeight)
end

function d:GetActiveValues()
if d.Multi and type(d.Value) == 'table' then
local Mj = {}
for aLs in next, d.Value do
Mj[#Mj + 1] = aLs
end
return Mj
else
return d.Value and 1 or 0
end
end

function d:BuildDropdownList()
local agQ, tB = d.Values, {}
for _, agR in next, Ac:GetChildren() do
if not agR:IsA'UIListLayout' then
agR:Destroy()
end
end
local bT = (d.Mode == 'Image')
local Ak = bT and (bQ.IsMobile and 44 or 46) or aLh
local Al = Ak - 12
local agS = 0
local agT = 0
for _, hg in next, agQ do
agS += 1
if agS % 200 == 0 then
task.wait()
end
local agU = d.Displayer(hg)
local cP = bT and agC(hg) or nil
if d.Searchable and lg.Text ~= '' then
local agV = string.lower(lg.Text)
local aLt = string.lower(tostring(agU)):find(agV, 1, true)
local aLu = cP and cP.subText and string.lower(cP.subText):find(agV, 1, true)
if not aLt and not aLu then
continue
end
end
agT += 1
local Am, bC = {}
local cQ = aa('TextButton', {
LayoutOrder = agT,
Size = UDim2.new(1, -4, 0, Ak),
BackgroundTransparency = bT and 0.94 or 1,
ZIndex = 23,
Text = '',
ThemeTag = {BackgroundColor3 = 'DropdownOption'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, bT and 9 or 6)})
})
local agW = bT and aa('UIStroke', {
Thickness = 1,
Transparency = 0.72,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'},
Parent = cQ
}) or nil
local agX = aa('Frame', {
Size = UDim2.fromOffset(4, bT and 18 or (bQ.IsMobile and 10 or 14)),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(bT and 2 or -1, math.floor(Ak / 2)),
AnchorPoint = Vector2.new(0, 0.5),
Parent = cQ,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {aa('UICorner', {CornerRadius = UDim.new(0, 2)})})

local Mk, agY, agZ
if bT then
Mk = aa('Frame', {
Name = 'ThumbBox',
Size = UDim2.fromOffset(Al, Al),
Position = UDim2.new(0, 10, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.78,
BackgroundColor3 = Color3.fromRGB(20, 24, 34),
ClipsDescendants = true,
Parent = cQ
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 8)}),
aa('UIStroke', {Thickness = 1, Transparency = 0.7, ThemeTag = {Color = 'InElementBorder'}})
})
agY = aa('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Image = '',
Parent = Mk
}, {aa('UICorner', {CornerRadius = UDim.new(0, 8)})})
agZ = aa('ViewportFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Visible = false,
Parent = Mk
})
agA(agY, agZ, cP and (cP.spec or cP.model), cP and ('dd_opt_' .. tostring(cP.key)) or nil, cP and cP.fallbackIcon)
end

local lh = bT and (18 + Al) or (bQ.IsMobile and 8 or 10)
local An = aY.TrailingInset + aY.IconSize + 10
local Ml = bT and cP and type(cP.subText) == 'string' and cP.subText ~= ''
local aha = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', bT and Enum.FontWeight.Medium or Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(220, 220, 220),
TextSize = aY.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = Ml and UDim2.new(1, -(lh + An), 0, 17) or UDim2.new(1, -(lh + An), 1, 0),
Position = Ml and UDim2.fromOffset(lh, 6) or UDim2.fromOffset(lh, 0),
Name = 'ButtonLabel',
Text = tostring(agU),
Parent = cQ,
ThemeTag = {TextColor3 = 'Text'}
})
local Mm
if Ml then
Mm = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(160, 170, 185),
TextSize = math.max(10, aY.ControlTextSize - 2),
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, -(lh + An), 0, 14),
Position = UDim2.fromOffset(lh, Ak - 20),
Name = 'ButtonSubLabel',
Text = cP.subText,
Parent = cQ,
ThemeTag = {TextColor3 = 'SubText'}
})
end
local aLv = (function()
local ahb = aa('ImageLabel', {
Size = UDim2.fromOffset(aY.IconSize, aY.IconSize),
Position = UDim2.new(1, -aY.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Image = '',
ImageTransparency = 1,
Name = 'ButtonCheck',
Parent = cQ,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bR.Utilities.Icons:SetIcon(ahb, 'check') end)
return ahb
end)()

aX.BindFont(aha, aY.ControlTextSize, {maxCap = 20})
if d.Multi and type(d.Value) == 'table' then
bC = d.Value[hg]
else
bC = d.Value == hg
end
local Mn = bT and 0.94 or 1
local ahc = bT and 0.87 or 0.89
local Mo = bT and 0.82 or 0.89
local _, tC = aX.SpringMotor(Mn, cQ, 'BackgroundTransparency')
local _, aLw = aX.SpringMotor(1, agX, 'BackgroundTransparency')
local _, aLx = aX.SpringMotor(1, aLv, 'ImageTransparency')
local ahd = agv.SingleMotor.new(bQ.IsMobile and 4 or 6)
ahd:onStep(function(aLy)
agX.Size = UDim2.new(0, 4, 0, aLy)
end)
aX.AddSignal(cQ.MouseEnter, function()
tC(bC and 0.80 or ahc)
end)
aX.AddSignal(cQ.MouseLeave, function()
tC(bC and Mo or Mn)
end)
aX.AddSignal(cQ.MouseButton1Down, function()
tC(0.76)
end)
aX.AddSignal(cQ.MouseButton1Up, function()
tC(bC and Mo or ahc)
end)

function Am:UpdateButton()
if d.Multi and type(d.Value) == 'table' then
bC = d.Value[hg]
else
bC = d.Value == hg
end
tC(bC and Mo or Mn)
if agW then
agW.Transparency = bC and 0.35 or 0.72
end
ahd:setGoal(agv.Spring.new(bC and (bT and 20 or (bQ.IsMobile and 10 or 14)) or (bQ.IsMobile and 4 or 6), {frequency = 6}))
aLw(bC and 0 or 1)
aLx(bC and 0 or 1)
end

aX.AddSignal(cQ.MouseButton1Click, function()
local Mp = not bC
if d:GetActiveValues() == 1 and not Mp and not L.AllowNull then
return
end
if d.Multi then
bC = Mp
if hg == 'Select All' and bC then
table.clear(d.Value)
d.Value['Select All'] = true
for _, aLz in next, tB do
aLz:UpdateButton()
end
else
if bC and d.Value['Select All'] then
d.Value['Select All'] = nil
for _, aLA in next, tB do
aLA:UpdateButton()
end
end
d.Value[hg] = bC and true or nil
end
if typeof(d.Callback) == 'function' then
bR:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bR:SafeCallback(d.Changed, d.Value)
end
Am:UpdateButton()
d:Display()
else
bC = Mp
d:SetValue(bC and hg or nil)
end
end)
cQ.Parent = Ac
Am:UpdateButton()
tB[cQ] = Am
local aLB = Mm and Mm.TextBounds.X or 0
local ahe = math.max(aha.TextBounds.X, aLB) + lh + An + 10
if ahe > hf then
hf = ahe
end
end
d._optionButtons = tB
d._builtValuesRef = agQ
d:Display()
hf = math.max(hb.MinMenuWidth, bT and math.max(hf, 230) or 0)
for ahf in next, tB do
local ahg = ahf:FindFirstChild('ButtonLabel')
local ahh = ahf:FindFirstChild('ButtonSubLabel')
local aLC = math.max(ahg and ahg.TextBounds.X or 0, ahh and ahh.TextBounds.X or 0)
local ahi = aLC + (bT and (Al + 64) or 46)
if ahi > hf then
hf = ahi
end
end
hf = math.min(math.max(hf, hb.MinMenuWidth), math.max(260, LW.ViewportSize.X - 24))
aLn()
agL()
Af()
end

function d:SetMode(aLD)
local ahj = LX(aLD)
if d.Mode == ahj then
return
end
d.Mode = ahj
agJ()
d:BuildDropdownList()
d:Display()
end

function d:GetMode()
return d.Mode
end

function d:SetImages(ahk, aLE)
d.Images = type(ahk) == 'table' and ahk or {}
if aLE ~= false then
table.clear(d.ResolvedCache)
end
d:BuildDropdownList()
d:Display()
end

function d:SetImage(ahl, aLF)
d.Images[ahl] = aLF
d.ResolvedCache[tostring(ahl)] = nil
d:BuildDropdownList()
d:Display()
end

function d:SetSubTexts(ahm)
d.SubTexts = type(ahm) == 'table' and ahm or {}
table.clear(d.ResolvedCache)
d:BuildDropdownList()
end

function d:ClearImageCache()
table.clear(d.ResolvedCache)
d:BuildDropdownList()
d:Display()
end

function d:RefreshVisuals()
for aLG, ahn in pairs(d.ResolvedCache) do
if type(ahn) == 'table' and not ahn.hasVisual then
d.ResolvedCache[aLG] = nil
end
end
d:BuildDropdownList()
d:Display()
end

function d:SetValues(aho)
if aho then
rawset(d, 'Values', aho)
end
d:BuildDropdownList()
d:Display()
end

function d:OnChanged(ahp)
d.Changed = ahp
bR:SafeCallback(ahp, d.Value, d.Value)
end

function d:SetValue(tD)
if d.Multi then
local ahq = {}
if type(tD) == 'table' then
for ahr in next, tD do
if table.find(d.Values, ahr) then
ahq[ahr] = true
end
end
end
rawset(d, 'Value', ahq)
else
if not tD then
rawset(d, 'Value', nil)
elseif table.find(d.Values, tD) then
rawset(d, 'Value', tD)
end
end
if d._optionButtons and d._builtValuesRef == d.Values then
for _, aLH in next, d._optionButtons do
aLH:UpdateButton()
end
else
d:BuildDropdownList()
end
d:Display()
if typeof(d.Callback) == 'function' then
bR:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bR:SafeCallback(d.Changed, d.Value)
end
end

function d:Destroy()
ja:Destroy()
bR.Options[agx] = nil
end

d:BuildDropdownList()
d:Display()
local hh = {}
if type(L.Default) == 'table' then
for _, aLI in next, L.Default do
local ahs = table.find(d.Values, aLI)
if ahs then
hh[#hh + 1] = ahs
end
end
table.clear(L.Default)
elseif type(L.Default) == 'number' and d.Values[L.Default] ~= nil then
hh[#hh + 1] = L.Default
else
local aht = table.find(d.Values, L.Default)
if aht then
hh[#hh + 1] = aht
end
end
if next(hh) then
for aLJ = 1, #hh do
local ahu = hh[aLJ]
if L.Multi then
if type(d.Value) ~= 'table' then
d.Value = {}
end
d.Value[d.Values[ahu]] = true
else
d.Value = d.Values[ahu]
break
end
end
d:BuildDropdownList()
d:Display()
end

function d:Lock(bjC)
if d.Locked then
return
end
d.Locked = true
d:Close()
if not d.LockOverlay then
local ahv = bQ.IsMobile and 16 or 20
d.LockOverlay = aa('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = ja.Frame
}, {aa('UICorner', {CornerRadius = UDim.new(0, bQ.Card.Radius)})})
d.LockIcon = aa('ImageLabel', {
Size = UDim2.fromOffset(ahv, ahv),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = d.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bR.Utilities.Icons:SetIcon(d.LockIcon, 'lock') end)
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
bR.Options[agx] = d
d.Instance = ja
return setmetatable(d, {
__newindex = function(aLK, Ao, Mq)
if Ao == 'Value' then
task.spawn(d.SetValue, d, Mq)
elseif Ao == 'Values' or Ao == 'List' then
task.spawn(d.SetValues, d, Mq)
end
rawset(aLK, Ao, Mq)
end
})
end
return tu
end)()
end,




[17] = function()
local bjD, aLL, Ap = g(17)
return (function(...)
local Mr = aLL.Parent.Parent
local ahw, fK = Ap(Mr.Modules.Creator), Ap(Mr.Modules.Layout)
local ahx, ahy, tE = ahw.AddSignal, Mr.Components, {}
tE.__index = tE
tE.__type = 'Input'

function tE:New(ahz, bI)
local oN = self.Library
assert(bI.Title, 'Input - Missing Title')
bI.Callback = bI.Callback or function() end
local X, jf = {
Value = bI.Default or bI.Value or '',
Numeric = bI.Numeric or false,
Finished = bI.Finished or false,
Callback = bI.Callback or function(bjE) end,
ClearOnFocusLost = bI.ClearOnFocusLost or false,
Type = 'Input'
}, Ap(ahy.Element)(bI.Title, bI.Description, self.Container, false, {LabelRightReserve = fK.Card.ControlLabelRightReserve, Icon = bI.Icon})
X.SetTitle = jf.SetTitle
X.SetDesc = jf.SetDesc
local li = Ap(ahy.Textbox)(jf.Frame, true)
li.Frame.Position = UDim2.new(1, -fK.Card.TrailingInset, 0.5, 0)
li.Frame.AnchorPoint = Vector2.new(1, 0.5)
li.Frame.Size = UDim2.fromOffset(fK.Card.ControlMaxWidth, fK.Card.ControlHeight)
li.Input.Text = bI.Default or ''
li.Input.PlaceholderText = bI.Placeholder or ''
local jg, aLM, aLN = li.Input, fK.Card.ControlMaxWidth, fK.Card.ControlMinWidth

local function ahA()
local aLO = jf.Frame.AbsoluteSize.X - (fK.Card.TrailingInset + 8)
local aLP = math.max(aLN, math.min(aLM, aLO))
li.Frame.Size = UDim2.fromOffset(aLP, fK.Card.ControlHeight)
end
ahw.AddSignal(jf.Frame:GetPropertyChangedSignal'AbsoluteSize', ahA)
task.defer(ahA)

function X:SetValue(jh)
if bI.MaxLength and #jh > bI.MaxLength then
jh = jh:sub(1, bI.MaxLength)
end
if X.Numeric then
if (not tonumber(jh)) and jh:len() > 0 then
jh = X.Value
end
end
rawset(X, 'Value', jh)
jg.Text = jh
if typeof(X.Callback) == 'function' then
oN:SafeCallback(X.Callback, X.Value)
end
if typeof(X.Changed) == 'function' then
oN:SafeCallback(X.Changed, X.Value)
end
end
if X.Finished then
ahx(jg.FocusLost, function(aLQ, bjF)
if not aLQ then
return
end
X:SetValue(jg.Text)
if bI.ClearOnFocusLost then
jg.Text = ''
end
end)
else
ahx(jg:GetPropertyChangedSignal'Text', function()
X:SetValue(jg.Text)
end)
end

function X:OnChanged(ahB)
X.Changed = ahB
oN:SafeCallback(ahB, X.Value, X.Value)
end

function X:Destroy()
jf:Destroy()
oN.Options[ahz] = nil
end

function X:Lock(bjG)
if X.Locked then
return
end
X.Locked = true
if not X.LockOverlay then
local ahC = fK.IsMobile and 16 or 20
X.LockOverlay = New('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = jf.Frame
}, {New('UICorner', {CornerRadius = UDim.new(0, fK.Card.Radius)})})
X.LockIcon = New('ImageLabel', {
Size = UDim2.fromOffset(ahC, ahC),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = X.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
oN.Utilities.Icons:SetIcon(X.LockIcon, 'lock')
end
X.LockOverlay.Visible = true
jg.TextEditable = false
end

function X:Unlock()
if not X.Locked then
return
end
X.Locked = false
if X.LockOverlay then
X.LockOverlay.Visible = false
end
jg.TextEditable = true
end
oN.Options[ahz] = X
X.Instance = jf
return setmetatable(X, {
__newindex = function(aLR, ahD, ahE)
if ahD == 'Value' then
task.spawn(X.SetValue, X, ahE)
end
rawset(aLR, ahD, ahE)
end
})
end
return tE
end)()
end,




[18] = function()
local bjH, aLS, Ms = g(18)
return (function(...)
local ji, Mt = game:GetService'UserInputService', aLS.Parent.Parent
local Mu, lj = Ms(Mt.Modules.Creator), Ms(Mt.Modules.Layout)
local tF, aLT, tG = Mu.New, Mt.Components, {}
tG.__index = tG
tG.__type = 'Keybind'

function tG:New(ahF, jj)
local dx, G, Mv, tH = self.Library, {
Value = jj.Default or jj.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = jj.Mode or 'Toggle',
Type = 'Keybind',
Callback = jj.Callback or function(bjI) end,
ChangedCallback = jj.ChangedCallback or function(bjJ) end
}, false, Ms(aLT.Element)(jj.Title or 'Keybind', jj.Description, self.Container, true, {LabelRightReserve = lj.Card.ControlLabelRightReserve, Icon = jj.Icon})
G.SetTitle = tH.SetTitle
G.SetDesc = tH.SetDesc
local Aq = tF('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = dx.Utilities:Prettify(G.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = lj.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, lj.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local ahG = lj.IsMobile and 6 or 8
local aLU = (tF('TextButton', {
Size = UDim2.fromOffset(0, lj.Card.ControlHeight),
Position = UDim2.new(1, -lj.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = tH.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
tF('UICorner', {CornerRadius = UDim.new(0, lj.Card.ControlCornerRadius)}),
tF('UIPadding', {PaddingLeft = UDim.new(0, ahG), PaddingRight = UDim.new(0, ahG)}),
tF('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
Aq
}))

function G:GetState()
if ji:GetFocusedTextBox() and G.Mode ~= 'Always' then
return false
end
if G.Mode == 'Always' then
return true
elseif G.Mode == 'Hold' then
if G.Value == 'None' then
return false
end
local Ar = G.Value
if Ar == 'LeftMousebutton' or Ar == 'RightMousebutton' then
return Ar == 'LeftMousebutton' and ji:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or Ar == 'RightMousebutton' and ji:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return ji:IsKeyDown(Enum.KeyCode[G.Value])
end
else
return G.Toggled
end
end

function G:SetValue(tI, Mw)
tI = tI or G.Value
Mw = Mw or G.Mode
rawset(G, 'Value', tI)
G.Mode = Mw
Aq.Text = dx.Utilities:Prettify(G.Value)
if typeof(G.ChangedCallback) == 'function' then
dx:SafeCallback(G.ChangedCallback, tI)
end
if typeof(G.Changed) == 'function' then
dx:SafeCallback(G.Changed, tI)
end
end

function G:OnClick(aLV)
G.Clicked = aLV
end

function G:OnChanged(ahH)
G.Changed = ahH
dx:SafeCallback(ahH, G.Value, G.Value)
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
tH:Destroy()
dx.Options[ahF] = nil
end
Mu.AddSignal(aLU.InputBegan, function(ahI)
if ahI.UserInputType == Enum.UserInputType.MouseButton1 or ahI.UserInputType == Enum.UserInputType.Touch then
Mv = true
Aq.Text = '...'
wait(0.2)
ji.InputBegan:Once(function(As)
local lk
if As.UserInputType == Enum.UserInputType.Keyboard then
lk = As.KeyCode.Name
elseif As.UserInputType == Enum.UserInputType.MouseButton1 then
lk = 'LeftMousebutton'
elseif As.UserInputType == Enum.UserInputType.MouseButton2 then
lk = 'RightMousebutton'
end
ji.InputEnded:Once(function(ll)
if (ll.KeyCode.Name == lk or lk == 'LeftMousebutton' and ll.UserInputType == Enum.UserInputType.MouseButton1 or lk == 'RightMousebutton' and ll.UserInputType == Enum.UserInputType.MouseButton2) and not dx.Unloaded then
Mv = false
G.Value = lk
Aq.Text = dx.Utilities:Prettify(G.Value)
dx:SafeCallback(G.ChangedCallback, ll.KeyCode or ll.UserInputType)
dx:SafeCallback(G.Changed, ll.KeyCode or ll.UserInputType)
end
end)
end)
end
end)
Mu.AddSignal(ji.InputBegan, function(tJ)
if not Mv and not ji:GetFocusedTextBox() then
if G.Mode == 'Toggle' then
local oO = G.Value
if oO == 'LeftMousebutton' or oO == 'RightMousebutton' then
if oO == 'LeftMousebutton' and tJ.UserInputType == Enum.UserInputType.MouseButton1 or oO == 'RightMousebutton' and tJ.UserInputType == Enum.UserInputType.MouseButton2 then
G.Toggled = not G.Toggled
G:DoClick()
end
elseif tJ.UserInputType == Enum.UserInputType.Keyboard then
if tJ.KeyCode.Name == oO or tJ.KeyCode == oO then
G.Toggled = not G.Toggled
G:DoClick()
end
end
end
end
end)
G:SetValue(G.Value)
dx.Options[ahF] = G
G.Instance = tH
return setmetatable(G, {
__newindex = function(aLW, ahJ, ahK)
if ahJ == 'Value' then
task.spawn(G.SetValue, G, ahK)
end
rawset(aLW, ahJ, ahK)
end
})
end
return tG
end)()
end,




[19] = function()
local bjK, aLX, Mx = g(19)
return (function(...)
local My = aLX.Parent.Parent
local fL, tK, aLY, tL = Mx(My.Modules.Creator), Mx(My.Modules.Layout), My.Components, {}
local ej = fL.New
tL.__index = tL
tL.__type = 'Paragraph'

function tL:New(At, aLZ)
local tM = self.Library
local tN = typeof(At) == 'string' and At or nil
local T = typeof(At) == 'table' and At or aLZ
assert(typeof(T) == 'table' and T.Title, 'Paragraph - Missing Title')
T.Content = T.Content ~= nil and T.Content or (T.Description or '')

local fM = tK.IsMobile
local oP = T.Avatar ~= nil and T.Avatar or T.Image
local Mz = oP ~= nil or T.Fallback ~= nil or T.Status ~= nil or T.ShowAvatar == true
local tO = tonumber(T.AvatarSize or T.ImageSize) or (fM and 38 or 46)
local ahL = T.AvatarCorner or T.ImageCorner
local ahM = ahL == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(ahL) or 10)
local Au = tostring(T.ImageSide or 'Left'):lower()

local oQ = T.PopoutImage or (T.Popout == true and (fL.FindCompanionCutoutPath(oP or '') or oP) or nil)
local MA = (typeof(oQ) == 'string' and oQ ~= '') or T.Popout == true
local MB = MA and (tonumber(T.PopoutHeight) or (fM and 18 or 26)) or 0

local Av = fM and tK.Card.LeftInset or 16
if Mz and Au == 'right' then
Av += tO + 12
elseif MA and tostring(T.PopoutSide or 'Right'):lower() == 'right' then
Av += (fM and 64 or 86)
end

local ah = {
Value = T.Content,
Callback = T.Callback or function(bjL) end,
Type = 'Paragraph'
}

local aH = Mx(aLY.Element)(T.Title, ah.Value, self.Container, false, {
AutoTitleHeight = true,
LabelRightReserve = Av,
TitleAlignment = T.TitleAlignment == 'Middle' and 'Center' or T.TitleAlignment,
DescriptionAlignment = T.ContentAlignment == 'Middle' and 'Center' or T.ContentAlignment,
Icon = (not Mz) and T.Icon or nil
})
aH.Frame.BackgroundTransparency = 0.88
aH.Border.Transparency = 0.48

local oR = aH.Frame
local MC = nil
if MA then
oR = ej('Frame', {
Name = tN or 'ParagraphPopoutRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
aH.Frame.Parent = oR
aH.Frame.Position = UDim2.fromOffset(0, MB)
MC = ej('ImageLabel', {
Name = 'ParagraphPopoutImg',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = oR
})
local function ahN()
if oR.Parent and aH.Frame.Parent then
oR.Size = UDim2.new(1, 0, 0, aH.Frame.AbsoluteSize.Y + MB)
end
end
fL.AddSignal(aH.Frame:GetPropertyChangedSignal('AbsoluteSize'), ahN)
task.defer(ahN)
local ahO = fL.BindSmartPopoutLayout(aH.Frame, nil, MC, {
PopoutHeight = MB,
PopoutRaw = oQ or '',
PopoutMode = 'Standalone',
Side = T.PopoutSide or 'Right'
})
if oQ and oQ ~= '' then
fL.ApplyImageSource(MC, oQ, T.PopoutCacheKey, nil, ahO)
task.defer(ahO)
end
end

if T.Verified then
fL.SetVerifiedBadge(aH.TitleLabel, true, fM and 13 or 15)
end

local tP, ahP, ahQ, Aw
local function MD()
if tP then
return
end
local Ax = tK.Card.LeftInset
if Au ~= 'right' then
local ahR = tO + 12
aH.LabelHolder.Position = UDim2.fromOffset(Ax + ahR, 0)
aH.LabelHolder.Size = UDim2.new(1, -(Ax + ahR + Av), 0, 0)
end
ej('UISizeConstraint', {
MinSize = Vector2.new(0, tO + (fM and 14 or 20)),
Parent = aH.Frame
})
tP = ej('Frame', {
Name = 'ParagraphImageWrap',
AnchorPoint = Au == 'right' and Vector2.new(1, 0) or Vector2.new(0, 0),
Position = Au == 'right' and UDim2.new(1, -Ax, 0, tK.Card.TopInset) or UDim2.fromOffset(Ax, tK.Card.TopInset),
Size = UDim2.fromOffset(tO, tO),
BackgroundColor3 = T.AccentColor or Color3.fromRGB(36, 42, 56),
BackgroundTransparency = 0.15,
ZIndex = 3,
Parent = aH.Frame
}, {
ej('UICorner', {CornerRadius = ahM}),
ej('UIStroke', {Thickness = 1.2, Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}})
})
ahQ = ej('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(T.Fallback or ''),
TextColor3 = Color3.new(1, 1, 1),
TextSize = fM and 13 or 15,
ZIndex = 3,
Parent = tP
})
ahP = ej('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 4,
Parent = tP
}, {ej('UICorner', {CornerRadius = ahM})})
end

function ah:SetImage(aMa, aMb)
MD()
fL.ApplyImageSource(ahP, aMa, aMb or T.AvatarCacheKey, ahQ)
end
ah.SetAvatar = ah.SetImage

function ah:SetStatus(aMc)
MD()
local Ay = fL.ResolveStatusInfo(aMc)
if not Aw then
local ahS = fM and 10 or 12
Aw = ej('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 2, 1, 2),
Size = UDim2.fromOffset(ahS, ahS),
BackgroundColor3 = Ay or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = tP
}, {
ej('UICorner', {CornerRadius = UDim.new(1, 0)}),
ej('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
Aw.Visible = Ay ~= nil
if Ay then
Aw.BackgroundColor3 = Ay
end
end

function ah:SetVerified(aMd)
fL.SetVerifiedBadge(aH.TitleLabel, aMd, fM and 13 or 15)
end

if Mz then
MD()
if oP and oP ~= '' then
ah:SetImage(oP)
end
if T.Status ~= nil then
ah:SetStatus(T.Status)
end
end

aH.LabelHolder.UIListLayout.Padding = UDim.new(0, fM and 3 or 4)
aH.TitleLabel.LayoutOrder = 1
aH.DescLabel.LayoutOrder = 2
local ME = fL.CreateStatusBarsController(aH.LabelHolder, 3)
if typeof(T.Bars) == 'table' then
ME:SetBars(T.Bars)
end

function ah:SetBars(aMe)
ME:SetBars(aMe)
end

function ah:SetTitle(aMf)
aH:SetTitle(aMf)
end

function ah:OnChanged(ahT)
ah.Changed = ahT
tM:SafeCallback(ahT, ah.Value, ah.Value)
end

function ah:SetContent(tQ)
tQ = tQ == nil and '' or tostring(tQ)
rawset(ah, 'Value', tQ)
aH:SetDesc(tQ)
aH.Frame.BackgroundTransparency = 0.88
aH.Border.Transparency = 0.48
if typeof(ah.Callback) == 'function' then
tM:SafeCallback(ah.Callback, ah.Value)
end
if typeof(ah.Changed) == 'function' then
tM:SafeCallback(ah.Changed, ah.Value)
end
end

function ah:SetValue(aMg)
ah:SetContent(aMg)
end

function ah:Destroy()
oR:Destroy()
if tN then
tM.Options[tN] = nil
end
end

ah:SetValue(ah.Value)
if tN then
tM.Options[tN] = ah
end
ah.Instance = aH
ah.BarsController = ME
return setmetatable(ah, {
__newindex = function(aMh, ahU, ahV)
if ahU == 'Value' then
task.spawn(ah.SetValue, ah, ahV)
end
rawset(aMh, ahU, ahV)
end
})
end
return tL
end)()
end,




[20] = function()
local bjM, aMi, MF = g(20)
return (function(...)
local ahW, MG = game:GetService'UserInputService', aMi.Parent.Parent
local lm, dy = MF(MG.Modules.Creator), MF(MG.Modules.Layout)
local dz, aMj, tR = lm.New, MG.Components, {}
tR.__index = tR
tR.__type = 'Slider'

function tR:New(ahX, cR)
local ln = self.Library
assert(cR.Max, 'Slider - Missing maximum value.')
local J, Az, jk = {
Value = nil,
Min = typeof(cR.Min) == 'number' and cR.Min or 0,
Max = cR.Max,
Rounding = typeof(cR.Rounding) == 'number' and cR.Rounding or 0,
Callback = typeof(cR.Callback) == 'function' and cR.Callback or function(bjN, bjO) end,
Changed = cR.Changed or function() end,
Type = 'Slider'
}, false, MF(aMj.Element)(cR.Title or 'Slider', cR.Description, self.Container, false, {LabelRightReserve = dy.IsMobile and 136 or 212, Icon = cR.Icon})
J.SetTitle = jk.SetTitle
J.SetDesc = jk.SetDesc
local AA = dy.IsMobile and 18 or 14
local MH = math.floor(AA / 2)
local MI = dz('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, -MH, 0.5, 0),
Size = UDim2.fromOffset(AA, AA),
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {dz('UICorner', {CornerRadius = UDim.new(1, 0)})})
local MJ, ahY, AB = dz('Frame', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(MH, 0),
Size = UDim2.new(1, -AA, 1, 0)
}, {MI}), dz('Frame', {Size = UDim2.new(0, 0, 1, 0), ThemeTag = {BackgroundColor3 = 'Accent'}}, {dz('UICorner', {CornerRadius = UDim.new(1, 0)})}), dz('TextBox', {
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
local MK = dz('TextButton', {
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
Parent = jk.Frame,
ThemeTag = {BackgroundColor3 = 'SliderRail'}
}, {
dz('UICorner', {CornerRadius = UDim.new(1, 0)}),
dz('UISizeConstraint', {MaxSize = Vector2.new(dy.IsMobile and 88 or 150, math.huge)}),
AB,
ahY,
MJ,
MK
})
local tS, ML = nil, {}
local function aMk()
for AC in next, ML do
if AC and AC.Parent then
AC.ScrollingEnabled = true
end
ML[AC] = nil
end
end
local function MM()
if Az then
Az = false
tS = nil
aMk()
end
end
local function ahZ(aMl)
local aia = MJ.AbsoluteSize.X
if aia <= 0 then
return
end
local aMm = math.clamp((aMl - MJ.AbsolutePosition.X) / aia, 0, 1)
J:SetValue(J.Min + ((J.Max - J.Min) * aMm))
end
local function aib(tT)
if J.Locked then
return
end
if tT.UserInputType == Enum.UserInputType.MouseButton1 or tT.UserInputType == Enum.UserInputType.Touch then
Az = true
tS = tT
if tT.UserInputType == Enum.UserInputType.Touch then
local lo = jk.Frame and jk.Frame.Parent
while lo do
if lo:IsA('ScrollingFrame') and lo.ScrollingEnabled then
ML[lo] = true
lo.ScrollingEnabled = false
end
lo = lo.Parent
end
end
ahZ(tT.Position.X)
end
end
lm.AddSignal(MK.InputBegan, aib)
lm.AddSignal(MI.InputBegan, aib)
lm.AddSignal(MK.InputEnded, function(MN)
if MN == tS or MN.UserInputType == Enum.UserInputType.MouseButton1 or MN.UserInputType == Enum.UserInputType.Touch then
MM()
end
end)
lm.AddSignal(ahW.InputEnded, function(MO)
if MO == tS or MO.UserInputType == Enum.UserInputType.MouseButton1 or MO.UserInputType == Enum.UserInputType.Touch then
MM()
end
end)

function J:OnChanged(aic)
J.Changed = aic
ln:SafeCallback(aic, J.Value, J.Value)
end

function J:SetValue(aid)
local aie = self.Value or aid
rawset(self, 'Value', ln.Utilities:Round(math.clamp(aid, J.Min, J.Max), J.Rounding))
MI.Position = UDim2.new((self.Value - J.Min) / (J.Max - J.Min), -MH, 0.5, 0)
ahY.Size = UDim2.fromScale((self.Value - J.Min) / (J.Max - J.Min), 1)
AB.Text = tostring(self.Value)
if typeof(J.Callback) == 'function' then
ln:SafeCallback(J.Callback, self.Value, aie)
end
if typeof(J.Changed) == 'function' then
ln:SafeCallback(J.Changed, self.Value, aie)
end
end
lm.AddSignal(ahW.InputChanged, function(AD)
if Az and (AD == tS or AD.UserInputType == Enum.UserInputType.MouseMovement or AD.UserInputType == Enum.UserInputType.Touch) then
ahZ(AD.Position.X)
end
end)
lm.AddSignal(AB.FocusLost, function()
J:SetValue(tonumber(AB.Text) or J.Value)
end)

function J:Destroy()
MM()
jk:Destroy()
ln.Options[ahX] = nil
end

function J:Lock(bjP)
if J.Locked then
return
end
J.Locked = true
if not J.LockOverlay then
local aif = dy.IsMobile and 16 or 20
J.LockOverlay = dz('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = jk.Frame
}, {dz('UICorner', {CornerRadius = UDim.new(0, dy.Card.Radius)})})
J.LockIcon = dz('ImageLabel', {
Size = UDim2.fromOffset(aif, aif),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = J.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
ln.Utilities.Icons:SetIcon(J.LockIcon, 'lock')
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
J:SetValue(typeof(cR.Default) == 'number' and cR.Default or J.Min)
ln.Options[ahX] = J
J.Instance = jk
return setmetatable(J, {
__newindex = function(aMn, aig, aih)
if aig == 'Value' then
task.spawn(J.SetValue, J, aih)
end
rawset(aMn, aig, aih)
end
})
end
return tR
end)()
end,




[21] = function()
local bjQ, aMo, MP = g(21)
return (function(...)
local AE, jl, MQ = game:GetService'TweenService', game:GetService'UserInputService', aMo.Parent.Parent
local lp, bv = MP(MQ.Modules.Creator), MP(MQ.Modules.Layout)
local bU, aMp, tU = lp.New, MQ.Components, {}
tU.__index = tU
tU.__type = 'Toggle'

function tU:New(aii, lq)
local cf = self.Library
assert(lq.Title, 'Toggle - Missing Title')
local D, hi = {
Value = lq.Default or lq.Value or false,
Callback = lq.Callback or function(bjR) end,
Type = 'Toggle',
ParticleToken = 0
}, MP(aMp.Element)(lq.Title, lq.Description, self.Container, true, {LabelRightReserve = bv.Card.ToggleLabelRightReserve, Icon = lq.Icon})
D.SetTitle = hi.SetTitle
D.SetDesc = hi.SetDesc
local aMq, aij = bv.IsMobile and 30 or 36, bv.IsMobile and 16 or 18
local aik, aMr = bv.IsMobile and 12 or 14, bv.IsMobile and 16 or 19
local AF, ail, aim = (bU('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(aik, aik),
Position = UDim2.new(0, 2, 0.5, 0),
BackgroundTransparency = 0.35,
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'ToggleSlider'}
}, {bU('UICorner', {CornerRadius = UDim.new(1, 0)})})), bU('UIStroke', {Transparency = 0.5, ThemeTag = {Color = 'ToggleSlider'}}), (bU('Frame', {
Size = UDim2.new(1, -(bv.Card.ParticleInset * 2), 1, -(bv.Card.ParticleInset * 2)),
Position = UDim2.fromOffset(bv.Card.ParticleInset, bv.Card.ParticleInset),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 0,
Parent = hi.Frame
}, {bU('UICorner', {CornerRadius = UDim.new(0, bv.Card.Radius - 2)})}))
local ain, AG = (bU('Frame', {
Size = UDim2.fromOffset(aMq, aij),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bv.Card.TrailingInset, 0.5, 0),
Parent = hi.Frame,
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {bU('UICorner', {CornerRadius = UDim.new(0, math.floor(aij / 2))}), ail, AF})), {}

local function aMs(aMt, aMu)
for _, aMv in next, AG do
AE:Create(aMv, TweenInfo.new(aMu, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = aMt}):Play()
end
end

local function aMw(hj, aio)
task.spawn(function()
while D.ParticleToken == aio and D.Value and hj.Parent do
local aip = aim.AbsoluteSize
local aiq, air = math.max(18, math.floor(aip.X) - 10), math.max(18, math.floor(aip.Y) - 10)
local ais = math.random(8, aiq)
local aMx, ait = math.clamp(ais + math.random(18, 34), 8, aiq), math.random(8, air)
local aMy, aMz, MR = math.clamp(ait + math.random(-6, 6), 8, air), math.random(45, 68) / 100, math.random(18, 30) / 10
hj.Visible = true
hj.Position = UDim2.fromOffset(ais, ait)
hj.BackgroundTransparency = 1
AE:Create(hj, TweenInfo.new(MR, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(aMx, aMy), BackgroundTransparency = aMz}):Play()
task.wait(MR * 0.6)
if D.ParticleToken ~= aio or not D.Value or not hj.Parent then
break
end
AE:Create(hj, TweenInfo.new(MR * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
task.wait(math.random(10, 24) / 100)
end
if hj.Parent then
hj.BackgroundTransparency = 1
end
end)
end
for aMA = 1, 6 do
local aiu = math.random(1, 2) + (aMA % 3 == 0 and 1 or 0)
local aMB = (bU('Frame', {
Size = UDim2.fromOffset(aiu, aiu),
Position = UDim2.fromOffset(math.random(8, 36), math.random(8, 24)),
BackgroundColor3 = Color3.fromRGB(234, 247, 255),
BackgroundTransparency = 1,
Visible = true,
Parent = aim,
ZIndex = 0
}, {bU('UICorner', {CornerRadius = UDim.new(1, 0)})}))
AG[#AG + 1] = aMB
end

local function aMC(aMD)
D.ParticleToken += 1
local aME = D.ParticleToken
if not aMD then
aMs(1, 0.15)
return
end
for _, aMF in next, AG do
aMw(aMF, aME)
end
end

function D:OnChanged(aiv)
D.Changed = aiv
cf:SafeCallback(aiv, D.Value, D.Value)
end

function D:SetValue(MS)
MS = not not MS
rawset(D, 'Value', MS)
lp.OverrideTag(ail, {Color = D.Value and 'Accent' or 'ToggleSlider'})
lp.OverrideTag(AF, {BackgroundColor3 = D.Value and 'ToggleToggled' or 'ToggleSlider'})
AF:TweenPosition(UDim2.new(0, D.Value and aMr or 2, 0.5, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quint, 0.25, true)
AE:Create(ain, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = D.Value and 0.08 or 1}):Play()
AF.BackgroundTransparency = D.Value and 0 or 0.35
aMC(D.Value)
if typeof(D.Callback) == 'function' then
cf:SafeCallback(D.Callback, D.Value)
end
if typeof(D.Changed) == 'function' then
cf:SafeCallback(D.Changed, D.Value)
end
end

function D:Destroy()
D.ParticleToken += 1
hi:Destroy()
cf.Options[aii] = nil
end

function D:Lock(bjS)
if D.Locked then
return
end
D.Locked = true
if not D.LockOverlay then
local aiw = bv.IsMobile and 16 or 20
D.LockOverlay = bU('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = hi.Frame
}, {bU('UICorner', {CornerRadius = UDim.new(0, bv.Card.Radius)})})
D.LockIcon = bU('ImageLabel', {
Size = UDim2.fromOffset(aiw, aiw),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = D.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
cf.Utilities.Icons:SetIcon(D.LockIcon, 'lock')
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
lp.AddSignal(hi.Frame.MouseButton1Click, function()
if D.Locked then
return
end
D:SetValue(not D.Value)
end)
D.Keybind = setmetatable({}, {
__call = function(bjT, aix, aiy, tV)
local bl, MT = {
Value = tV.Default or tV.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = tV.Mode or 'Toggle',
Type = 'Keybind',
Callback = tV.Callback or function(bjU) end,
ChangedCallback = tV.ChangedCallback or function(bjV) end,
Instance = nil
}, false
local MU = bU('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = cf.Utilities:Prettify(bl.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bv.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, bv.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local aiz = bv.IsMobile and 6 or 8
local jm = bU('TextButton', {
Size = UDim2.fromOffset(0, bv.Card.ControlHeight),
Position = UDim2.new(1, -bv.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = hi.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
bU('UICorner', {CornerRadius = UDim.new(0, bv.Card.ControlCornerRadius)}),
bU('UIPadding', {PaddingLeft = UDim.new(0, aiz), PaddingRight = UDim.new(0, aiz)}),
bU('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
MU
})
bl.Instance = setmetatable({CreatedAt = tick()}, {
__index = function(aiA, MV)
if rawget(aiA, MV) then
return rawget(aiA, MV)
else
return jm[MV]
end
end
})

local function aMG()
ain.Position = UDim2.new(1, jm.Position.X.Offset - jm.AbsoluteSize.X - bv.Card.ControlGap, 0.5, 0)
end

function bl:GetState()
if jl:GetFocusedTextBox() and self.Mode ~= 'Always' then
return false
end
if self.Mode == 'Always' then
return true
elseif self.Mode == 'Hold' then
if self.Value == 'None' then
return false
end
local AH = self.Value
if AH == 'LeftMousebutton' or AH == 'RightMousebutton' then
return AH == 'LeftMousebutton' and jl:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or AH == 'RightMousebutton' and jl:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return jl:IsKeyDown(Enum.KeyCode[self.Value])
end
else
return self.Toggled
end
end

function bl:SetValue(MW, MX)
MW = MW or self.Value
MX = MX or self.Mode
self.Value = MW
self.Mode = MX
MU.Text = cf.Utilities:Prettify(self.Value)
end

function bl:OnClick(aMH)
self.Clicked = aMH
end

function bl:OnChanged(aiB)
self.Changed = aiB
cf:SafeCallback(aiB, self.Value, self.Value)
end

function bl:DoClick()
D:SetValue(not D.Value)
if typeof(self.Callback) == 'function' then
cf:SafeCallback(self.Callback, self.Value)
end
if typeof(self.Clicked) == 'function' then
cf:SafeCallback(self.Clicked, self.Value)
end
end

function bl:Destroy()
jm.Size = UDim2.new()
jm.Position = UDim2.new()
jm:Destroy()
cf.Options[aiy] = nil
end
lp.AddSignal(jm.InputBegan, function(aiC)
if aiC.UserInputType == Enum.UserInputType.MouseButton1 or aiC.UserInputType == Enum.UserInputType.Touch then
MT = true
MU.Text = '...'
wait(0.2)
jl.InputBegan:Once(function(AI)
local lr
if AI.UserInputType == Enum.UserInputType.Keyboard then
lr = AI.KeyCode.Name
elseif AI.UserInputType == Enum.UserInputType.MouseButton1 then
lr = 'LeftMousebutton'
elseif AI.UserInputType == Enum.UserInputType.MouseButton2 then
lr = 'RightMousebutton'
end
jl.InputEnded:Once(function(ls)
if (ls.KeyCode.Name == lr or lr == 'LeftMousebutton' and ls.UserInputType == Enum.UserInputType.MouseButton1 or lr == 'RightMousebutton' and ls.UserInputType == Enum.UserInputType.MouseButton2) and not cf.Unloaded then
MT = false
bl:SetValue(lr)
cf:SafeCallback(aix.ChangedCallback, ls.KeyCode or ls.UserInputType)
cf:SafeCallback(aix.Changed, ls.KeyCode or ls.UserInputType)
end
end)
end)
end
end)
lp.AddSignal(jl.InputBegan, function(tW)
if not MT and not jl:GetFocusedTextBox() then
if bl.Mode == 'Toggle' then
local oS = bl.Value
if oS == 'LeftMousebutton' or oS == 'RightMousebutton' then
if oS == 'LeftMousebutton' and tW.UserInputType == Enum.UserInputType.MouseButton1 or oS == 'RightMousebutton' and tW.UserInputType == Enum.UserInputType.MouseButton2 then
bl.Toggled = not bl.Toggled
bl:DoClick()
end
elseif tW.UserInputType == Enum.UserInputType.Keyboard then
if tW.KeyCode.Name == oS or tW.KeyCode == oS then
bl.Toggled = not bl.Toggled
bl:DoClick()
end
end
end
end
end)
lp.AddSignal(jm:GetPropertyChangedSignal'AbsoluteSize', aMG)
cf.Options[aiy] = bl
D.Keybind = bl
return setmetatable(D.Keybind, {
__newindex = function(aMI, aiD, aiE)
if aiD == 'Value' then
task.spawn(bl.SetValue, bl, aiE)
end
rawset(aMI, aiD, aiE)
end
})
end
})
D:SetValue(D.Value)
cf.Options[aii] = D
D.Instance = hi
return setmetatable(D, {
__newindex = function(aMJ, aiF, aiG)
if aiF == 'Value' then
task.spawn(D.SetValue, D, aiG)
end
rawset(aMJ, aiF, aiG)
end
})
end
return tU
end)()
end,




[23] = function()
local bjW, MY, MZ = g(23)
return (function(...)
local AJ = {
AcrylicBlur = MZ(MY.AcrylicBlur),
CreateAcrylic = MZ(MY.CreateAcrylic),
AcrylicPaint = MZ(MY.AcrylicPaint)
}

function AJ.init()
if getgenv().AcrylicController then
return
end
local tX = Instance.new'DepthOfFieldEffect'
tX.FarIntensity = 0
tX.InFocusRadius = 0.1
tX.NearIntensity = 1
local Na = {}
getgenv().AcrylicController = {ActiveModels = {}}
getgenv().AcrylicController.Enable = function()
for _, aMK in next, Na do
aMK.Enabled = false
end
tX.Parent = game:GetService'Lighting'
end
getgenv().AcrylicController.Disable = function()
for _, aiH in next, Na do
aiH.Enabled = aiH.enabled
end
tX.Parent = nil
end
getgenv().AcrylicController.Update = function()
local Nb = 0
for _, aML in next, getgenv().AcrylicController.ActiveModels do
if aML then
Nb = Nb + 1
end
end
if Nb > 0 then
getgenv().AcrylicController.Enable()
else
getgenv().AcrylicController.Disable()
end
end

local function aMM()
local function aiI(Nc)
if Nc:IsA'DepthOfFieldEffect' then
Na[Nc] = {enabled = Nc.Enabled}
end
end
for _, aMN in next, game:GetService'Lighting':GetChildren() do
aiI(aMN)
end
if game:GetService'Workspace'.CurrentCamera then
for _, aMO in next, game:GetService'Workspace'.CurrentCamera:GetChildren() do
aiI(aMO)
end
end
end
aMM()
getgenv().AcrylicController.Enable()
AJ.Enable = getgenv().AcrylicController.Enable
AJ.Disable = getgenv().AcrylicController.Disable
end
return AJ
end)()
end,




[24] = function()
local bjX, Nd, Ne = g(24)
return (function(...)
local aMP = Nd.Parent.Parent.Parent
local AK, aMQ, Nf, aMR = Ne(aMP.Modules.Creator), Ne(Nd.Parent.CreateAcrylic), unpack(Ne(Nd.Parent.Utils))
local aiJ = Instance.new('Folder', game:GetService'Workspace'.CurrentCamera)

local function aMS(tY)
local lt = {}
tY = tY or 0.001
local oT, oU = {topLeft = Vector2.new(), topRight = Vector2.new(), bottomRight = Vector2.new()}, aMQ()
local aiK = oU:FindFirstChildWhichIsA'SpecialMesh'
oU.Parent = aiJ

local function aMT(aiL, Ng)
oT.topLeft = Ng
oT.topRight = Ng + Vector2.new(aiL.X, 0)
oT.bottomRight = Ng + aiL
end

local function tZ()
local aiM = game:GetService'Workspace'.CurrentCamera
local Nh, aMU, aMV, aMW = (aiM and {(aiM.CFrame)} or {(CFrame.identity)})[1], oT.topLeft, oT.topRight, oT.bottomRight
local aiN, aiO, aiP = Nf(aMU, tY), Nf(aMV, tY), Nf(aMW, tY)
local aMX, aMY = (aiO - aiN).Magnitude, (aiO - aiP).Magnitude
oU.CFrame = CFrame.fromMatrix((aiN + aiP) / 2, Nh.XVector, Nh.YVector, Nh.ZVector)
if aiK then
aiK.Scale = Vector3.new(aMX, aMY, 0)
end
end

local function aMZ(aiQ)
local AL = aMR()
local aNa, aNb = aiQ.AbsoluteSize - Vector2.new(AL, AL), aiQ.AbsolutePosition + Vector2.new(AL / 2, AL / 2)
aMT(aNa, aNb)
task.spawn(tZ)
end

local function aNc()
local AM = game:GetService'Workspace'.CurrentCamera
if not AM then
return
end
lt[#lt + 1] = AM:GetPropertyChangedSignal'CFrame':Connect(tZ)
lt[#lt + 1] = AM:GetPropertyChangedSignal'ViewportSize':Connect(tZ)
lt[#lt + 1] = AM:GetPropertyChangedSignal'FieldOfView':Connect(tZ)
task.spawn(tZ)
end
oU.Destroying:Connect(function()
for _, aNd in lt do
pcall(function()
aNd:Disconnect()
end)
end
local Ni = getgenv().AcrylicController
if Ni then
Ni.ActiveModels[oU] = nil
Ni.Update()
end
end)
aNc()
return aMZ, oU
end
return function(aNe)
local oV, aiR, AN = {}, aMS(aNe)
local ua = AK.New('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
AK.AddSignal(ua:GetPropertyChangedSignal'AbsolutePosition', function()
aiR(ua)
end)
AK.AddSignal(ua:GetPropertyChangedSignal'AbsoluteSize', function()
aiR(ua)
end)
oV.AddParent = function(aiS)
AK.AddSignal(aiS:GetPropertyChangedSignal'Visible', function()
oV.SetVisibility(aiS.Visible)
end)
end
oV.SetVisibility = function(Nj)
AN.Transparency = Nj and 0.98 or 1
AN.Parent = Nj and aiJ or nil
local Nk = getgenv().AcrylicController
if Nk then
Nk.ActiveModels[AN] = Nj or nil
Nk.Update()
end
end
oV.Frame = ua
oV.Model = AN
return oV
end
end)()
end,




[25] = function()
local bjY, aiT, Nl = g(25)
return (function(...)
local aiU = aiT.Parent.Parent.Parent
local AO, aNf = Nl(aiU.Modules.Creator), Nl(aiT.Parent.AcrylicBlur)
local aZ = AO.New
local aNg = game:GetService('RunService')
return function(bjZ)
local l = {}
l.CustomBackground = aZ('ImageLabel', {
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
}, {aZ('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.CustomVideo = aZ('VideoFrame', {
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
l.VideoCanvas = aZ('CanvasGroup', {
Name = 'VideoCanvas',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
GroupTransparency = 0,
Visible = false,
ZIndex = 1
}, {
aZ('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.CustomVideo
})
l.BackgroundClip = aZ('Frame', {
Name = 'BackgroundClip',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 1
}, {
aZ('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.CustomBackground,
l.VideoCanvas
})
l.GradientFrame = aZ('Frame', {
Name = 'GradientFrame',
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.4,
Size = UDim2.fromScale(1, 1),
ZIndex = 2
}, {
aZ('UICorner', {CornerRadius = UDim.new(0, 8)}),
aZ('UIGradient', {Rotation = 90, ThemeTag = {Color = 'AcrylicGradient'}})
})
l.FineNoiseLabel = aZ('ImageLabel', {
Image = 'rbxassetid://9968344105',
ImageTransparency = 0.98,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.new(0, 128, 0, 128),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = 2
}, {aZ('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.NoiseLabel = aZ('ImageLabel', {
Image = 'rbxassetid://9968344227',
ImageTransparency = 0.9,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.new(0, 128, 0, 128),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = 2,
ThemeTag = {ImageTransparency = 'AcrylicNoise'}
}, {aZ('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.Frame = aZ('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 0.9,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BorderSizePixel = 0
}, {
aZ('ImageLabel', {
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
aZ('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.BackgroundClip,
aZ('Frame', {
BackgroundTransparency = 0.45,
Size = UDim2.fromScale(1, 1),
Name = 'Background',
ZIndex = 2,
ThemeTag = {BackgroundColor3 = 'AcrylicMain'}
}, {aZ('UICorner', {CornerRadius = UDim.new(0, 8)})}),
l.GradientFrame,
l.FineNoiseLabel,
l.NoiseLabel,
aZ('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3}, {
aZ('UICorner', {CornerRadius = UDim.new(0, 8)}),
aZ('UIStroke', {Transparency = 0.5, Thickness = 1, ThemeTag = {Color = 'AcrylicBorder'}})
})
})

local hk = 'none'
local hl = Enum.ScaleType.Crop
local dA = nil
local AP = false
local jn = nil
local ub = 1
local oW = 0
local AQ = nil

local function aNh()
if jn then
jn:Disconnect()
jn = nil
end
ub = 1
oW = 0
end

local function AR()
if hk ~= 'video' or not l.BackgroundClip or not l.BackgroundClip.Parent then
return
end
local aiV = l.BackgroundClip.AbsoluteSize
local aiW, aiX = math.max(1, aiV.X), math.max(1, aiV.Y)
if hl == Enum.ScaleType.Stretch or hl == Enum.ScaleType.Tile then
l.CustomVideo.Size = UDim2.fromScale(1, 1)
return
end
local oX = l.CustomVideo.Resolution
local Nm = (oX and oX.X > 0) and oX.X or 16
local Nn = (oX and oX.Y > 0) and oX.Y or 9
local aiY = (hl == Enum.ScaleType.Fit) and math.min(aiW / Nm, aiX / Nn) or math.max(aiW / Nm, aiX / Nn)
l.CustomVideo.Size = UDim2.fromOffset(math.ceil(Nm * aiY + 1), math.ceil(Nn * aiY + 1))
end

local function aiZ()
if hk ~= 'atlas' or typeof(dA) ~= 'table' or not l.BackgroundClip.Parent then
return
end
local No, Np = dA.cellW or 1, dA.cellH or 1
local aja = l.BackgroundClip.AbsoluteSize
local ajb, ajc = math.max(1, aja.X), math.max(1, aja.Y)
if hl == Enum.ScaleType.Stretch or hl == Enum.ScaleType.Tile then
l.CustomBackground.Size = UDim2.fromScale(1, 1)
else
local ajd = (hl == Enum.ScaleType.Fit) and math.min(ajb / No, ajc / Np) or math.max(ajb / No, ajc / Np)
l.CustomBackground.Size = UDim2.fromOffset(math.ceil(No * ajd + 1), math.ceil(Np * ajd + 1))
end
l.CustomBackground.ScaleType = Enum.ScaleType.Stretch
end

AO.AddSignal(l.BackgroundClip:GetPropertyChangedSignal('AbsoluteSize'), function()
AR()
aiZ()
end)
AO.AddSignal(l.CustomVideo:GetPropertyChangedSignal('Resolution'), AR)
pcall(function()
if l.CustomVideo.Loaded then
AO.AddSignal(l.CustomVideo.Loaded, function()
AR()
syncPlaybackState()
end)
end
end)

local function Nq()
if hk == 'video' then
l.CustomVideo.Playing = not AP
elseif hk == 'atlas' and typeof(dA) == 'table' then
if AP then
if jn then
jn:Disconnect()
jn = nil
end
elseif not jn then
local aje = math.max(1, dA.cols or 1)
local ajf = dA.cellW or 1
local ajg = dA.cellH or 1
local aNi = math.max(1, dA.count or 1)
local aNj = dA.delays or {}
l.CustomBackground.ImageRectSize = Vector2.new(ajf, ajg)
jn = aNg.Heartbeat:Connect(function(aNk)
if AP or hk ~= 'atlas' or not l.CustomBackground.Parent then
return
end
oW = oW + math.min(aNk, 0.05)
local ajh = tonumber(aNj[ub]) or 0.08
if oW >= ajh then
oW = oW - ajh
ub = (ub % aNi) + 1
local aji = ub - 1
local aNl = aji % aje
local aNm = math.floor(aji / aje)
l.CustomBackground.ImageRectOffset = Vector2.new(aNl * ajf, aNm * ajg)
end
end)
end
end
end

function l.SetPaused(aNn)
AP = aNn == true
Nq()
end

function l.SetBackground(oY, ajj, ajk)
if ajj then
hl = ajj
end
local Nr = typeof(ajk) == 'number' and math.clamp(ajk, 0, 1) or l.CustomBackground.ImageTransparency
local lu = typeof(oY) == 'table' and oY or {kind = (typeof(oY) == 'string' and oY ~= '') and 'image' or 'none', uri = typeof(oY) == 'string' and oY or ''}
local oZ = lu.uri or ''
local Ns = (oZ ~= '' and lu.kind) or 'none'

if AQ then
AQ:Disconnect()
AQ = nil
end
aNh()

if Ns == 'video' then
hk = 'video'
dA = lu
l.CustomBackground.Visible = false
l.CustomBackground.Image = ''
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.VideoCanvas.GroupTransparency = Nr
l.VideoCanvas.Visible = true
if l.CustomVideo.Video ~= oZ then
l.CustomVideo.Video = oZ
end
AR()
AQ = l.CustomVideo:GetPropertyChangedSignal('TimeLength'):Connect(function()
local ajl = l.CustomVideo.TimeLength
if typeof(ajl) == 'number' and ajl > 30.5 then
l.SetBackground('', Enum.ScaleType.Crop, 0)
if typeof(l.OnVideoTooLong) == 'function' then
task.defer(l.OnVideoTooLong)
end
end
end)
Nq()
elseif Ns == 'atlas' then
hk = 'atlas'
dA = lu
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Image = oZ
l.CustomBackground.ImageTransparency = Nr
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.new(lu.cellW or 1, lu.cellH or 1)
l.CustomBackground.Visible = true
aiZ()
Nq()
elseif Ns == 'image' and oZ ~= '' then
hk = 'image'
dA = lu
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.ScaleType = hl
if hl == Enum.ScaleType.Tile then
l.CustomBackground.TileSize = UDim2.fromOffset(128, 128)
end
l.CustomBackground.ImageTransparency = Nr
l.CustomBackground.Image = oZ
l.CustomBackground.Visible = true
else
hk = 'none'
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

function l.SetOverlayAlpha(ajm)
if typeof(ajm) == 'number' then
local Nt = math.clamp(ajm, 0.05, 1)
l.Frame.Background.BackgroundTransparency = Nt
l.GradientFrame.BackgroundTransparency = math.clamp(Nt + 0.12, 0.25, 1)
local ajn = Nt < 0.90
if l.NoiseLabel then
l.NoiseLabel.Visible = ajn
end
if l.FineNoiseLabel then
l.FineNoiseLabel.Visible = ajn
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
local uc
if Nl(aiU).UseAcrylic then
uc = aNf()
uc.Frame.Parent = l.Frame
l.Model = uc.Model
l.AddParent = uc.AddParent
l.SetVisibility = uc.SetVisibility
end
return l
end
end)()
end,




[26] = function()
local bka, aNo, aNp = g(26)
return (function(...)
local aNq = aNo.Parent.Parent.Parent
local ajo = aNp(aNq.Modules.Creator)

local function aNr()
local aNs = ajo.New('Part', {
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
ajo.New('SpecialMesh', {MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -1E-6)})
})
return aNs
end
return aNr
end)()
end,




[27] = function()
g(27)
return (function(...)
local function aNt(aNu, ajp, aNv, ajq, aNw)
return (aNu - ajp) * (aNw - ajq) / (aNv - ajp) + ajq
end

local function aNx(ajr, aNy)
local ajs = game:GetService'Workspace'.CurrentCamera:ScreenPointToRay(ajr.X, ajr.Y)
return ajs.Origin + ajs.Direction * aNy
end

local function aNz()
local aNA = game:GetService'Workspace'.CurrentCamera.ViewportSize.Y
return aNt(aNA, 0, 2560, 8, 56)
end
return {aNx, aNz}
end)()
end,




[28] = function()
local bkb, aNB, hm = g(28)
return (function(...)
local hn = aNB.Parent.Parent
local aNC, aND, an, AS, aNE = game:GetService'LocalizationService', game:GetService'Players', game:GetService'HttpService', game:GetService'TweenService', game:GetService'RunService'
local ajt, AT, bkc, Nu, ud = hm(hn.Themes), hm(hn.Packages.Flipper), hm(hn.Packages.Ripple), hm(hn.Packages.Signal), hm(hn.Modules.Media)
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
Changed = Nu.new()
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
FontChanged = Nu.new(),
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
Theme = {Updating = false, Updated = Nu.new(), AnimationId = 0, ActiveTweens = {}}
}

local function aNF(aNG, Nv)
if typeof(Nv) == 'table' and Nv.ThemeTag then
b.AddThemeObject(aNG, Nv.ThemeTag)
end
end

function b.AddSignal(aNH, aNI)
b.Signals[#b.Signals + 1] = aNH:Connect(aNI)
end

function b.Disconnect()
for aNJ = #b.Signals, 1, -1 do
local aju = table.remove(b.Signals, aNJ)
if aju then
aju:Disconnect()
end
end
end

function b.GetThemeProperty(Nw)
local Nx = ajt[hm(hn).Theme]
if Nx and Nx[Nw] ~= nil then
return Nx[Nw]
end
return ajt['Dark'][Nw]
end

local function ajv(ajw)
if typeof(ajw) ~= 'Instance' then
return false
end
local ho = ajw
while ho do
if ho:IsA('GuiObject') then
if not ho.Visible then
return false
end
elseif ho:IsA('ScreenGui') or ho:IsA('SurfaceGui') or ho:IsA('BillboardGui') then
return ho.Enabled
end
ho = ho.Parent
end
return true
end

local function aNK(ue, lv, aNL, aNM)
local uf = ue.Color
if typeof(uf) ~= 'ColorSequence' or typeof(lv) ~= 'ColorSequence' or #uf.Keypoints < 2 or #lv.Keypoints < 2 then
ue.Color = lv
return
end
local aNN, aNO = uf.Keypoints[1].Value, uf.Keypoints[#uf.Keypoints].Value
local aNP, aNQ = lv.Keypoints[1].Value, lv.Keypoints[#lv.Keypoints].Value
local ajx = 0
local ug
ug = aNE.RenderStepped:Connect(function(aNR)
if b.Theme.AnimationId ~= aNM or not ue.Parent then
if ug then
ug:Disconnect()
end
return
end
ajx += aNR
local ajy = math.clamp(ajx / aNL, 0, 1)
local ajz = AS:GetValue(ajy, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
ue.Color = ColorSequence.new(aNN:Lerp(aNP, ajz), aNO:Lerp(aNQ, ajz))
if ajy >= 1 then
ue.Color = lv
if ug then
ug:Disconnect()
end
end
end)
end

function b.UpdateTheme(AU, Ny)
if typeof(AU) == 'Instance' and b.Registry[AU] then
for aNS, aNT in next, b.Registry[AU].Properties do
local ajA = b.GetThemeProperty(aNT)
if ajA ~= nil then
AU[aNS] = ajA
end
end
return
end
b.Theme.AnimationId = (b.Theme.AnimationId or 0) + 1
local aNU = b.Theme.AnimationId
for ajB = #b.Theme.ActiveTweens, 1, -1 do
local ajC = b.Theme.ActiveTweens[ajB]
b.Theme.ActiveTweens[ajB] = nil
pcall(ajC.Cancel, ajC)
end

local ajD = b.GetThemeProperty'ElementTransparency'
for ajE = #b.TransparencyMotors, 1, -1 do
local pa = b.TransparencyMotors[ajE]
local AV = b.MotorOwners and b.MotorOwners[pa]
if AV ~= nil and not AV.Parent then
table.remove(b.TransparencyMotors, ajE)
pcall(pa.stop, pa)
elseif not Ny or (AV ~= nil and not ajv(AV)) then
pa:setGoal(AT.Instant.new(ajD))
pa:step(0)
else
pa:setGoal(AT.Spring.new(ajD, {frequency = 14, dampingRatio = 1}))
end
end

local ajF = 0.16
local aNV = Ny and TweenInfo.new(ajF, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or nil

for AW, Nz in next, b.Registry do
if AW and AW.Parent then
local lw = Nz.Object
local aNW = Ny == true and ajv(lw)
if not aNW then
for aNX, aNY in next, Nz.Properties do
local ajG = b.GetThemeProperty(aNY)
if ajG ~= nil then
pcall(function()
lw[aNX] = ajG
end)
end
end
else
local ajH = b.MotorProperties and b.MotorProperties[lw]
local ajI = {}
local ajJ = false
for NA, aNZ in next, Nz.Properties do
local uh = b.GetThemeProperty(aNZ)
if uh ~= nil then
if ajH and ajH[NA] then

else
local NB = typeof(uh)
if NB == 'Color3' or NB == 'number' then
ajI[NA] = uh
ajJ = true
elseif NB == 'ColorSequence' and lw:IsA('UIGradient') then
aNK(lw, uh, ajF, aNU)
else
pcall(function()
lw[NA] = uh
end)
end
end
end
end
if ajJ then
local aOa, NC = pcall(AS.Create, AS, lw, aNV, ajI)
if aOa and NC then
b.Theme.ActiveTweens[#b.Theme.ActiveTweens + 1] = NC
NC:Play()
end
end
end
else
b.Registry[AW] = nil
if b.MotorProperties then
b.MotorProperties[AW] = nil
end
end
end
b.Theme.Updating = false
b.Theme.Updated:Fire()
end

function b.AddThemeObject(AX, aOb)
b.ThemeSeq += 1
local aOc = {Object = AX, Properties = aOb, Idx = b.ThemeSeq}
b.Registry[AX] = aOc
b.UpdateTheme(AX)
return AX
end

function b.OverrideTag(AY, ajK)
if not b.Registry[AY] then
return b.AddThemeObject(AY, ajK)
end
b.Registry[AY].Properties = ajK
b.UpdateTheme(AY)
end

local function ajL(ui, ajM, AZ)
if typeof(ui) ~= 'Instance' or ui:GetAttribute('IgnoreFontFamily') then
return
end
local Ba = ajM and ajM.face
if not Ba then
return
end
if not AZ or AZ == 'Default' or not b.FontPresets[AZ] then
pcall(function()
ui.FontFace = Ba
end)
return
end
local ajN = Font.fromEnum(b.FontPresets[AZ].Enum)
local aOd = pcall(function()
ui.FontFace = Font.new(ajN.Family, Ba.Weight, Ba.Style)
end)
if not aOd then
pcall(function()
ui.FontFace = ajN
end)
end
end

local function aOe(eW)
if typeof(eW) ~= 'Instance' or eW:GetAttribute('IgnoreFontFamily') then
return
end
if not (eW:IsA('TextLabel') or eW:IsA('TextButton') or eW:IsA('TextBox')) then
return
end
if not b.FontObjects[eW] then
local aOf, ajO = pcall(function()
return eW.FontFace
end)
if aOf and ajO then
b.FontObjects[eW] = {face = ajO}
end
end
if b.FontFamily ~= 'Default' and b.FontObjects[eW] then
ajL(eW, b.FontObjects[eW], b.FontFamily)
end
end

function b.New(uj, uk, aOg)
local lx = Instance.new(uj)
for ajP, aOh in next, b.DefaultProperties[uj] or {} do

if ajP ~= 'Font' or not (uk and (uk.Font ~= nil or uk.FontFace ~= nil)) then
lx[ajP] = aOh
end
end
for ND, ajQ in next, uk or {} do
if ND == 'IgnoreFontFamily' then
lx:SetAttribute('IgnoreFontFamily', ajQ and true or nil)
elseif ND ~= 'ThemeTag' then
lx[ND] = ajQ
end
end
for _, aOi in next, aOg or {} do
aOi.Parent = lx
end
aNF(lx, uk)
if uj == 'TextLabel' or uj == 'TextButton' or uj == 'TextBox' then
aOe(lx)
end
return lx
end

local function ajR(aOj, pb)
local aOk = (b.FontDelta or 0) * (pb.deltaScale or 1)
local ajS = math.clamp(math.floor(pb.base + aOk + 0.5), pb.minCap or 9, pb.maxCap or 26)
pcall(function()
aOj.TextSize = ajS
end)
if pb.onResize then
pcall(pb.onResize, ajS)
end
end

function b.BindFont(ul, aOl, ly)
if typeof(ul) ~= 'Instance' then
return ul
end
ly = typeof(ly) == 'table' and ly or {}
local ajT = {
base = tonumber(aOl) or 13,
minCap = ly.minCap,
maxCap = ly.maxCap,
deltaScale = ly.deltaScale,
onResize = ly.onResize
}
b.FontBindings[ul] = ajT
ajR(ul, ajT)
return ul
end

function b.SetFontSize(aOm, aOn)
local um = math.clamp(math.floor((tonumber(aOm) or 14) + 0.5), 14, 20)
b.FontSize = um
b.FontDelta = um - 14
for ajU, aOo in next, b.FontBindings do
if typeof(ajU) == 'Instance' then
ajR(ajU, aOo)
end
end
b.FontChanged:Fire(um, b.FontFamily)
if not aOn then
b.SaveSettings({MenuFontSize = um})
end
return um
end

function b.SetFontFamily(NE, aOp)
local un = (typeof(NE) == 'string' and b.FontPresets[NE]) and NE or 'Default'
b.FontFamily = un
for ajV, aOq in next, b.FontObjects do
if typeof(ajV) == 'Instance' then
ajL(ajV, aOq, un)
end
end
b.FontChanged:Fire(b.FontSize, un)
if not aOp then
b.SaveSettings({MenuFontFamily = un})
end
return un
end

function b.SpringMotor(aOr, uo, NF, NG, NH)
NG = NG or false
NH = NH or false
local pc = AT.SingleMotor.new(aOr)
pc:onStep(function(aOs)
uo[NF] = aOs
end)
if NH then
b.TransparencyMotors[#b.TransparencyMotors + 1] = pc
b.MotorOwners[pc] = uo
end
if typeof(uo) == 'Instance' then
local Bb = b.MotorProperties[uo]
if not Bb then
Bb = {}
b.MotorProperties[uo] = Bb
end
Bb[NF] = pc
end

local function aOt(aOu, NI)
NI = NI or false
if not NG then
if not NI then
if NF == 'BackgroundTransparency' and hm(hn).DialogOpen then
return
end
end
end
pc:setGoal(AT.Spring.new(aOu, {frequency = 8}))
end
return pc, aOt
end

function b.NormalizeLocale(ajW)
if typeof(ajW) ~= 'string' then
return 'vi'
end
local NJ = ajW:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
if NJ == '' or NJ == 'auto' then
return b.Locale.DetectedLang or 'vi'
end
local ajX = NJ:match('^([a-z]+)')
if ajX == 'vi' or ajX == 'vn' then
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
local jo
local NK = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local function NL(NM)
if typeof(NM) ~= 'string' or NM == '' then
return nil
end
local aOv, Bc = pcall(an.JSONDecode, an, NM)
if aOv and typeof(Bc) == 'table' and typeof(Bc.country) == 'string' and Bc.country ~= '' then
return Bc.country:upper()
end
return nil
end
if typeof(NK) == 'function' then
local aOw, ajY = pcall(NK, {
Url = 'https://api.country.is',
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = '{}'
})
if aOw and typeof(ajY) == 'table' then
jo = NL(ajY.Body)
end
if not jo then
local aOx, ajZ = pcall(NK, {
Url = 'https://api.country.is',
Method = 'GET'
})
if aOx and typeof(ajZ) == 'table' then
jo = NL(ajZ.Body)
end
end
end
if not jo then
local aOy, aOz = pcall(function()
return game:HttpGet('https://api.country.is')
end)
if aOy then
jo = NL(aOz)
end
end
if not jo then
local aOA, NN = pcall(function()
return aNC:GetCountryRegionForPlayerAsync(aND.LocalPlayer)
end)
if aOA and typeof(NN) == 'string' and NN ~= '' then
jo = NN:upper()
end
end
b.Locale.DetectedCountry = jo or 'VN'
local aka = (b.Locale.DetectedCountry == 'VN') and 'vi' or 'en'
local aOB = b.Locale.DetectedLang ~= aka
b.Locale.DetectedLang = aka
b.Locale.Detecting = false
if aOB and (b.Locale.Mode == 'Auto' or b.Locale.Mode == '' or b.Locale.Mode == nil) then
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

function b.Translate(lz, aOC)
local akb = b.GetActiveLocale()
local NO = b.Locale.Custom[akb]
if NO and NO[lz] ~= nil then
return NO[lz]
end
local NP = b.Translations[akb]
if NP and NP[lz] ~= nil then
return NP[lz]
end
local NQ = b.Translations.en
if NQ and NQ[lz] ~= nil then
return NQ[lz]
end
return aOC or lz
end

local function bJ(aOD)
return tostring(aOD or ''):match('^%s*(.-)%s*$')
end

local function akc()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function up()
return getcustomasset or getsynasset
end

local function NR(akd)
local NS = 5381
for aOE = 1, #akd do
NS = ((NS * 33) + string.byte(akd, aOE)) % 2147483647
end
return tostring(NS)
end

local aOF = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local ake = {}
for akf = 1, 64 do
ake[string.byte(aOF, akf)] = akf - 1
end

function b.Base64Decode(Bd)
if typeof(Bd) ~= 'string' or Bd == '' then
return ''
end
local lA, jp, pd = {}, 0, 0
for aOG = 1, #Bd do
local akg = string.byte(Bd, aOG)
local akh = ake[akg]
if akh ~= nil then
jp = jp * 64 + akh
pd = pd + 1
if pd == 4 then
lA[#lA + 1] = string.char(jp // 65536, (jp // 256) % 256, jp % 256)
jp, pd = 0, 0
end
elseif akg == 61 then
if pd == 3 then
local aki = jp * 64
lA[#lA + 1] = string.char(aki // 65536, (aki // 256) % 256)
elseif pd == 2 then
local aOH = jp * 4096
lA[#lA + 1] = string.char(aOH // 65536)
end
break
end
end
return table.concat(lA)
end

local function ek(akj, akk)
local akl = akc()
if typeof(akl) == 'function' then
local akm = {Url = akj, Method = 'GET'}
if typeof(akk) == 'table' then
akm.Headers = akk
end
local aOI, pe = pcall(akl, akm)
if aOI and typeof(pe) == 'table' and typeof(pe.Body) == 'string' and pe.Body ~= '' then
local NT = tonumber(pe.StatusCode or pe.Status)
if not NT or (NT >= 200 and NT < 300) then
return pe.Body
end
end
end
local aOJ, NU = pcall(function()
return game:HttpGet(akj)
end)
if aOJ and typeof(NU) == 'string' and NU ~= '' then
return NU
end
return nil
end

function b.OpenExternalUrl(akn)
local aOK = b.CopyToClipboard(akn)
local ako = openurl or browseurl or open_url
if typeof(ako) == 'function' then
pcall(ako, akn)
end
return aOK
end

local function akp(NV)
if typeof(NV) ~= 'string' or NV == '' then
return ''
end
local aOL = NV
:gsub('&amp;', '&')
:gsub('&quot;', '"')
:gsub('&apos;', "'")
:gsub('&#39;', "'")
:gsub('&lt;', '<')
:gsub('&gt;', '>')
:gsub('&#x([%da-fA-F]+);', function(aOM)
local akq = tonumber(aOM, 16)
return akq and utf8.char(akq) or ''
end)
:gsub('&#(%d+);', function(aON)
local akr = tonumber(aON, 10)
return akr and utf8.char(akr) or ''
end)
return bJ(aOL)
end

function b.CopyToClipboard(aOO)
local aks = setclipboard or toclipboard or set_clipboard or copystring or (Clipboard and Clipboard.set) or (clipboard and clipboard.set) or (Clipboard and Clipboard.copy) or (clipboard and clipboard.copy)
if typeof(aks) == 'function' then
return pcall(aks, aOO)
end
return false
end

function b.FormatNumber(aOP)
local aOQ = math.floor(tonumber(aOP) or 0)
local NW = tostring(aOQ)
while true do
local aOR, aOS = NW:gsub('^(%-?%d+)(%d%d%d)', '%1,%2')
NW = aOR
if aOS == 0 then
break
end
end
return NW
end

function b.OpenDiscordInvite(aOT)
local akt = bJ(aOT)
local NX = akt:match('discord%.gg/([%w%-_]+)') or akt:match('^([%w%-_]+)$') or 'rezhub'
local aku = 'https://discord.gg/' .. NX
local akv = akc()
if typeof(akv) == 'function' then
task.spawn(function()
pcall(akv, {
Url = 'http://127.0.0.1:6463/rpc?v=1',
Method = 'POST',
Headers = {
['Content-Type'] = 'application/json',
['Origin'] = 'https://discord.com'
},
Body = an:JSONEncode({
cmd = 'INVITE_BROWSER',
args = {code = NX},
nonce = an:GenerateGUID(false)
})
})
end)
end
local aOU = b.CopyToClipboard(aku)
return aOU, aku, NX
end

local function NY(aOV)
if typeof(isfolder) ~= 'function' or typeof(makefolder) ~= 'function' then
return
end
local uq = ''
for akw in tostring(aOV):gmatch('[^/\\]+') do
uq = uq == '' and akw or (uq .. '/' .. akw)
if not isfolder(uq) then
pcall(makefolder, uq)
end
end
end

function b.FetchDiscordInviteStats(aOW, aOX)
local akx = bJ(aOW)
local Be = akx:match('discord%.gg/([%w%-_]+)') or akx:match('^([%w%-_]+)$') or 'rezhub'
local Bf = b.DiscordCache[Be]
if Bf and not aOX and (tick() - (Bf.fetchedAt or 0)) < 90 then
return Bf
end
local aOY = 'https://discord.com/api/v10/invites/' .. Be .. '?with_counts=true'
local aky = ek(aOY)
if aky then
local aOZ, lB = pcall(an.JSONDecode, an, aky)
if aOZ and typeof(lB) == 'table' and (lB.approximate_member_count or lB.approximate_presence_count) then
local bV = typeof(lB.guild) == 'table' and lB.guild or {}
local lC = tostring(bV.id or '')
local aPa = (lC ~= '' and typeof(bV.icon) == 'string' and bV.icon ~= '')
and string.format('https://cdn.discordapp.com/icons/%s/%s.png?size=256', lC, bV.icon) or nil
local akz = (typeof(bV.banner) == 'string' and bV.banner ~= '' and bV.banner) or nil
local akA = (typeof(bV.splash) == 'string' and bV.splash ~= '' and bV.splash) or nil
local NZ = nil
if lC ~= '' and akz then
NZ = string.format('https://cdn.discordapp.com/banners/%s/%s.png?size=1024', lC, akz)
elseif lC ~= '' and akA then
NZ = string.format('https://cdn.discordapp.com/splashes/%s/%s.png?size=1024', lC, akA)
end
local akB = {
code = Be,
guildId = lC,
members = tonumber(lB.approximate_member_count) or 0,
online = tonumber(lB.approximate_presence_count) or 0,
name = (typeof(bV.name) == 'string' and bV.name ~= '' and bV.name) or 'Rez Hub',
description = typeof(bV.description) == 'string' and bV.description or '',
boosts = tonumber(bV.premium_subscription_count) or 0,
tier = tonumber(bV.premium_tier) or 0,
iconUrl = aPa,
bannerUrl = NZ,
fetchedAt = tick()
}
b.DiscordCache[Be] = akB
return akB
end
end
return Bf
end

local function akC(aPb, aPc)
local lD = bJ(aPc)
if lD == '' then return nil end
local akD = lD:match('^spotify:([a-zA-Z0-9]+)$')
if akD then return 'https://i.scdn.co/image/' .. akD end
local akE = lD:match('^mp:(attachments/.+)$')
if akE then return 'https://media.discordapp.net/' .. akE end
local akF = lD:match('^mp:external/(.+)$')
if akF then
return 'https://media.discordapp.net/external/' .. akF
end
if lD:match('^https?://') then
return lD
end
local akG = bJ(aPb)
if akG ~= '' then
return string.format('https://cdn.discordapp.com/app-assets/%s/%s.png?size=256', akG, lD)
end
return nil
end

local function aPd(aPe)
local pf = tostring(aPe or '')
if pf == '' then return '' end
local lE = {}
local pg = 1
while pg <= #pf do
local hp, Bg = utf8.codepoint(pf, pg), utf8.offset(pf, 2, pg)
if hp then

if hp >= 0x1D400 and hp <= 0x1D7FF then
local Oa = (hp - 0x1D400) % 52
local akH = Oa < 26 and (65 + Oa) or (97 + Oa - 26)
if hp >= 0x1D670 and hp <= 0x1D6A3 then
local Ob = hp - 0x1D670
akH = Ob < 26 and (65 + Ob) or (97 + Ob - 26)
end
lE[#lE + 1] = string.char(akH)
elseif hp < 128 then
lE[#lE + 1] = string.char(hp)
else
local aPf = pf:sub(pg, (Bg or (#pf + 1)) - 1)
lE[#lE + 1] = aPf
end
end
if not Bg or Bg <= pg then break end
pg = Bg
end
return table.concat(lE)
end

function b.FetchLanyardUser(aPg)
local jq = tostring(aPg or ''):match('%d+')
if not jq or jq == '' then
return nil
end
local aPh = ek('https://api.lanyard.rest/v1/users/' .. jq)
local aPi, Bh = pcall(an.JSONDecode, an, aPh or '')
local hq = aPi and typeof(Bh) == 'table' and Bh.success and typeof(Bh.data) == 'table' and Bh.data or {}
local aP = typeof(hq.discord_user) == 'table' and hq.discord_user or {}
local Bi
if typeof(aP.avatar) == 'string' and aP.avatar ~= '' then
local aPj = 'png'
Bi = string.format('https://cdn.discordapp.com/avatars/%s/%s.%s?size=256', jq, aP.avatar, aPj)
else
Bi = 'https://cdn.discordapp.com/embed/avatars/0.png'
end
local Oc = typeof(aP.avatar_decoration_data) == 'table' and aP.avatar_decoration_data or nil
local ph = Oc and typeof(Oc.asset) == 'string' and Oc.asset or nil
local akI = ph and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', ph) or nil

local Od, ur, Oe = '', {}, nil
local function el(akJ)
return typeof(akJ) == 'string' and akJ:match('^%s*(.-)%s*$') or ''
end
local function lF(akK) return typeof(akK) == 'table' and akK or {} end
local function akL(eX, akM)
local Of = el(eX.name)
local Og = tonumber(eX.type) or 0
if Og == 4 then
Od = el(eX.state)
return
end
if Of == '' then return end
local Oh = Of:lower() == 'spotify' and (Og == 2 or akM ~= nil)
if Oh and hq.listening_to_spotify == false then return end
local akN, akO = lF(eX.assets), lF(eX.timestamps)
local akP = lF(lF(eX.party).size)
local hr = {
name = Of, kind = Og, spotify = Oh,
details = el(eX.details), state = el(eX.state),
startMs = tonumber(akO.start) or tonumber(eX.created_at),
endMs = tonumber(akO['end']),
largeImageUrl = akC(eX.application_id, akN.large_image),
smallImageUrl = akC(eX.application_id, akN.small_image),
partySize = tonumber(akP[1]), partyMax = tonumber(akP[2])
}
if Oh then
if Oe then return end
Oe = #ur + 1
local lG = lF(akM)
local akQ = lF(lG.timestamps)
if el(lG.song) ~= '' then hr.details = el(lG.song) end
if el(lG.artist) ~= '' then hr.state = el(lG.artist) end
hr.album = el(lG.album)
local akR = el(lG.album_art_url)
if akR:match('^https://i%.scdn%.co/') then hr.largeImageUrl = akR end
hr.startMs = tonumber(akQ.start) or hr.startMs
hr.endMs = tonumber(akQ['end']) or hr.endMs
end
ur[#ur + 1] = hr
end
for _, Oi in ipairs(lF(hq.activities)) do
if typeof(Oi) == 'table' then
akL(Oi, el(Oi.name):lower() == 'spotify' and hq.spotify or nil)
end
end
if not Oe and typeof(hq.spotify) == 'table' and el(hq.spotify.song) ~= '' then
akL({type = 2, name = 'Spotify'}, hq.spotify)
end
local us = ur[1]
local aPk = us and (us.name .. (us.details ~= '' and ' - ' .. us.details or '')) or Od

local lH = typeof(aP.display_name_styles) == 'table' and aP.display_name_styles or nil
local Bj = {}
local aPl = lH and tonumber(lH.font_id) or nil
local aPm = lH and tonumber(lH.effect_id) or nil
if lH and typeof(lH.colors) == 'table' then
for _, aPn in ipairs(lH.colors) do
local Bk = tonumber(aPn)
if Bk then
Bj[#Bj + 1] = Color3.fromRGB(math.floor(Bk / 65536) % 256, math.floor(Bk / 256) % 256, Bk % 256)
end
end
end
local aPo = Bj[1]

local lI = typeof(aP.primary_guild) == 'table' and aP.primary_guild or (typeof(aP.clan) == 'table' and aP.clan or nil)
local aPp = (lI and typeof(lI.tag) == 'string') and aPd(lI.tag) or ''
local akS = lI and tostring(lI.identity_guild_id or '') or ''
local akT = lI and tostring(lI.badge or '') or ''
local aPq = (akS ~= '' and akT ~= '')
and string.format('https://cdn.discordapp.com/clan-badges/%s/%s.png?size=64', akS, akT) or nil

local akU, akV, akW, Oj = nil, '', '', {}
local akX = nil
local lJ = nil
local akY = nil
pcall(function()
local akZ = ek('https://dcdn.dstn.to/profile/' .. jq)
if akZ then
local aPr, lK = pcall(an.JSONDecode, an, akZ)
if aPr and typeof(lK) == 'table' then
local fN = typeof(lK.user) == 'table' and lK.user or {}
if not next(aP) then
aP = fN
if typeof(aP.avatar) == 'string' and aP.avatar ~= '' then
Bi = string.format('https://cdn.discordapp.com/avatars/%s/%s.png?size=256', jq, aP.avatar)
end
local ala = typeof(aP.avatar_decoration_data) == 'table' and aP.avatar_decoration_data or {}
ph = typeof(ala.asset) == 'string' and ala.asset or nil
akI = ph and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', ph) or nil
end
local cS = typeof(lK.user_profile) == 'table' and lK.user_profile or {}
local Ok = typeof(cS.theme_colors) == 'table' and cS.theme_colors or (typeof(fN.theme_colors) == 'table' and fN.theme_colors or nil)
if Ok and #Ok > 0 then
lJ = {}
for _, aPs in ipairs(Ok) do
local Bl = tonumber(aPs)
if Bl then
lJ[#lJ + 1] = Color3.fromRGB(math.floor(Bl / 65536) % 256, math.floor(Bl / 256) % 256, Bl % 256)
end
end
if #lJ == 0 then
lJ = nil
end
elseif tonumber(cS.accent_color or fN.accent_color) then
local Ol = tonumber(cS.accent_color or fN.accent_color)
local alb = Color3.fromRGB(math.floor(Ol / 65536) % 256, math.floor(Ol / 256) % 256, Ol % 256)
lJ = {alb, alb:Lerp(Color3.fromRGB(18, 20, 28), 0.72)}
end
local alc = nil
if alc then
for _, Bm in ipairs(alc) do
if typeof(Bm) == 'table' and tonumber(Bm.type) == 3 and Bm.sku_id then
local Om = tostring(Bm.sku_id)
local aPt = ek('https://discord.com/api/v9/store/published-listings/skus/' .. Om)
local aPu, pi = pcall(an.JSONDecode, an, aPt or '')
local lL = aPu and typeof(pi) == 'table' and typeof(pi.sku) == 'table'
and typeof(pi.sku.tenant_metadata) == 'table' and typeof(pi.sku.tenant_metadata.collectibles) == 'table'
and pi.sku.tenant_metadata.collectibles.item or nil
if typeof(lL) == 'table' and typeof(lL.layers) == 'table' then
local Bn = {}
for _, lM in ipairs(lL.layers) do
if typeof(lM) == 'table' and lM.id then
local ald = tostring(lM.id)
Bn[#Bn + 1] = {
id = ald,
type = tostring(lM.type or 'staple'),
order = tostring(lM.order or 'front'),
anchor = tostring(lM.anchor or 'top'),
responsive = lM.responsive == true,
url = string.format('https://cdn.discordapp.com/media/v1/collectibles-shop/%s/%s/static?format=png', Om, ald)
}
end
end
if #Bn > 0 then
akY = {
skuId = Om,
name = tostring(pi.sku.name or ''),
innerWidth = tonumber(lL.inner_width) or 1200,
overflowTop = tonumber(lL.overflow_top) or 0,
overflowBottom = tonumber(lL.overflow_bottom) or 0,
overflowHorizontal = tonumber(lL.overflow_horizontal) or 0,
layers = Bn
}
break
end
end
end
end
end
local On = typeof(cS.profile_effect) == 'table' and cS.profile_effect or nil
if On and On.id then
local aPv = ek('https://discord.com/api/v9/user-profile-effects')
local aPw, Oo = pcall(an.JSONDecode, an, aPv or '')
if aPw and typeof(Oo) == 'table' and typeof(Oo.profile_effect_configs) == 'table' then
for _, Bo in ipairs(Oo.profile_effect_configs) do
if tostring(Bo.id) == tostring(On.id) and typeof(Bo.config) == 'table' then
akX = typeof(Bo.config.staticFrameSrc) == 'string' and Bo.config.staticFrameSrc or nil
break
end
end
end
end
local ale = (typeof(cS.banner) == 'string' and cS.banner ~= '' and cS.banner)
or (typeof(fN.banner) == 'string' and fN.banner ~= '' and fN.banner) or nil
if ale then
local aPx = 'png'
akU = string.format('https://cdn.discordapp.com/banners/%s/%s.%s?size=1024', jq, ale, aPx)
end
akV = typeof(cS.pronouns) == 'string' and cS.pronouns or ''
akW = (typeof(cS.bio) == 'string' and cS.bio ~= '' and cS.bio)
or (typeof(fN.bio) == 'string' and fN.bio or '')
if typeof(lK.badges) == 'table' then
for _, pj in ipairs(lK.badges) do
if typeof(pj) == 'table' and typeof(pj.icon) == 'string' and pj.icon ~= '' then
Oj[#Oj + 1] = {
id = tostring(pj.id or ''),
iconUrl = string.format('https://cdn.discordapp.com/badge-icons/%s.png', pj.icon),
description = tostring(pj.description or '')
}
end
end
end
end
end
end)

if not next(aP) then return nil end
return {
id = jq,
username = aP.username or 'rz_pr',
displayName = aP.display_name or aP.global_name or aP.username or 'riz beo',
displayNameColor = aPo,
displayNameColors = Bj,
displayNameFontId = aPl,
displayNameEffectId = aPm,
pronouns = akV,
status = hq.discord_status or 'offline',
avatarUrl = Bi,
bannerUrl = akU,
themeColors = lJ,
profileFrame = akY,
profileEffectUrl = akX,
decorationAsset = ph,
decorationUrl = akI,
clanTag = aPp,
clanBadgeUrl = aPq,
badges = Oj,
bio = akW,
customStatus = Od,
activities = ur,
playing = us,
activity = aPk
}
end

function b.FetchSocialProfileMeta(aPy)
local aPz = {
['User-Agent'] = 'facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)',
['Accept-Language'] = 'vi-VN,vi;q=0.9,en;q=0.8'
}
local Bp = ek(aPy, aPz)
if not Bp then
return nil
end
local function Op(alf)
local alg = Bp:match('<meta[^>]+property=["\']' .. alf .. '["\'][^>]+content=["\']([^"\']*)["\']')
or Bp:match('<meta[^>]+content=["\']([^"\']*)["\'][^>]+property=["\']' .. alf .. '["\']')
return alg and akp(alg) or nil
end
local aPA = Op('og:title') or akp(Bp:match('<title>([^<]+)</title>') or '')
local pk = Op('og:description') or ''
local aPB = Op('og:image') or ''
local Oq = pk
if pk ~= '' then
local alh = pk:match('([%d%.,]+%s*người theo dõi[^%.]*)') or pk:match('([%d%.,]+%s*followers?[^%.]*)')
local ali = pk:match('(@[%w_%.]+%s+[^%-]+)')
if alh then
Oq = bJ(alh)
elseif ali then
Oq = bJ(ali)
end
end
return {
title = aPA,
description = pk,
summary = Oq,
image = aPB
}
end

function b.LoadRemoteImageToLabel(Bq, ut, aPC, aPD)
if typeof(Bq) ~= 'Instance' or typeof(ut) ~= 'string' or ut == '' then
return false
end
local alj = up()
if typeof(alj) ~= 'function' or typeof(writefile) ~= 'function' then
return false
end
local jr = ek(ut, {['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'})
if not jr then
return false
end
local uu = nil
if #jr >= 8 then
if string.sub(jr, 1, 8) == '\137PNG\r\n\26\n' then
uu = 'png'
elseif string.sub(jr, 1, 3) == '\255\216\255' then
uu = 'jpg'
elseif string.sub(jr, 1, 4) == 'RIFF' and string.sub(jr, 9, 12) == 'WEBP' then
uu = 'webp'
end
end
if not uu then
return false
end
local alk = aPD or 'Rez/social_cache'
NY(alk)
local aPE = tostring(aPC or NR(ut)):gsub('[^%w_%-]', '_')
local Or = `{alk}/{aPE}.{uu}`
local aPF = pcall(writefile, Or, jr)
if not aPF then
return false
end
local Os = b.InspectImageBytes(jr)
if Os then
b.ImageMetaCache[ut] = Os
b.ImageMetaCache[Or] = Os
end
local aPG, Ot = pcall(alj, Or)
if aPG and typeof(Ot) == 'string' and Ot ~= '' and Bq.Parent then
Bq.Image = Ot
Bq.Visible = true
return true
end
return false
end

function b.ApplyImageSource(dB, aPH, aPI, fO, js)
if typeof(dB) ~= 'Instance' then
return false
end
local all = (tonumber(dB:GetAttribute('_imgReqId')) or 0) + 1
dB:SetAttribute('_imgReqId', all)
local bD = bJ(aPH)
if bD == '' then
dB.Image = ''
dB.Visible = false
if typeof(fO) == 'Instance' then
fO.Visible = true
end
return false
end

if bD:match('^rbxassetid://') or bD:match('^rbxthumb://') or bD:match('^rbxasset://') then
dB.Image = bD
dB.Visible = true
if typeof(fO) == 'Instance' then
fO.Visible = false
end
if typeof(js) == 'function' then
task.defer(js)
end
return true
end
if bD:match('^%d+$') then
bD = 'rbxassetid://' .. bD
else
local alm = bD:match('[?&]id=(%d+)') or bD:match('roblox%.com/library/(%d+)') or bD:match('create%.roblox%.com/store/asset/(%d+)')
if alm then
bD = 'rbxassetid://' .. alm
end
end
if bD:match('^rbxassetid://') then
dB.Image = bD
dB.Visible = true
if typeof(fO) == 'Instance' then
fO.Visible = false
end
if typeof(js) == 'function' then
task.defer(js)
end
return true
end
if bD:match('^https?://') then
task.spawn(function()
local aln = b.LoadRemoteImageToLabel(dB, bD, aPI or ('img_' .. NR(bD)), 'Rez/img_cache')
if tonumber(dB:GetAttribute('_imgReqId')) ~= all then
return
end
if aln and typeof(fO) == 'Instance' then
fO.Visible = false
end
if aln and typeof(js) == 'function' then
task.defer(js)
end
end)
return true
end
local alo = up()
if typeof(alo) == 'function' and typeof(isfile) == 'function' and isfile(bD) then
local aPJ, Ou = pcall(alo, bD)
if aPJ and typeof(Ou) == 'string' and Ou ~= '' then
dB.Image = Ou
dB.Visible = true
if typeof(fO) == 'Instance' then
fO.Visible = false
end
if typeof(js) == 'function' then
task.defer(js)
end
return true
end
end
return false
end

local function alp(aPK)
local fP = aPK:lower()
if fP:find('_tmp%.') or fP:find('_atlas%.bmp$') or fP:find('_atlas%.json$') then
return false
end
return fP:match('%.png$') ~= nil or fP:match('%.jpe?g$') ~= nil or fP:match('%.webp$') ~= nil
or fP:match('%.bmp$') ~= nil or fP:match('%.gif$') ~= nil or fP:match('%.mp4$') ~= nil
or fP:match('%.webm$') ~= nil
end

function b.ListSavedBackgrounds()
local uv, alq = {}, {}
if typeof(listfiles) ~= 'function' then
return uv
end
local function alr(Ov, aPL)
if typeof(Ov) ~= 'string' or Ov == '' then
return
end
local lN = Ov:gsub('\\', '/'):gsub('^%./', '')
local aPM = lN:match('([^/]+)$') or lN
if aPL and not aPM:lower():match('^rezhub_bg_') then
return
end
if alp(lN) and not alq[lN:lower()] then
if typeof(isfile) ~= 'function' or isfile(lN) then
alq[lN:lower()] = true
uv[#uv + 1] = lN
end
end
end
if typeof(isfolder) == 'function' and isfolder('Rez/bg_cache') then
local aPN, als = pcall(listfiles, 'Rez/bg_cache')
if aPN and typeof(als) == 'table' then
for _, aPO in next, als do
alr(aPO, false)
end
end
end
local aPP, alt = pcall(listfiles, '')
if aPP and typeof(alt) == 'table' then
for _, aPQ in next, alt do
alr(aPQ, true)
end
end
table.sort(uv, function(aPR, aPS)
return aPR:lower() < aPS:lower()
end)
return uv
end

function b.FormatSavedBackgroundName(Ow)
if typeof(Ow) ~= 'string' then
return ''
end
return (Ow:gsub('\\', '/'):match('([^/]+)$')) or Ow
end

function b.DeleteSavedBackground(Ox)
if typeof(Ox) ~= 'string' or Ox == '' or typeof(delfile) ~= 'function' then
return false
end
local pl = Ox:gsub('\\', '/'):gsub('^%./', '')
local alu = pl:lower()
local aPT = alu:sub(1, 13) == 'rez/bg_cache/' or alu:match('^rezhub_bg_') ~= nil
if not aPT or not alp(pl) then
return false
end
if typeof(isfile) == 'function' and not isfile(pl) then
return false
end
local alv = pcall(delfile, pl)
if alv then
local alw = pl:gsub('%.[^%./\\]+$', '')
for _, alx in next, {alw .. '_atlas.bmp', alw .. '_atlas.json'} do
if typeof(isfile) == 'function' and isfile(alx) then
pcall(delfile, alx)
end
end
end
return alv == true and (typeof(isfile) ~= 'function' or not isfile(pl))
end

local function aly(hs)
if not hs then
return false
end
return hs:match('%.mov[%?#]?') ~= nil or hs:match('%.mov$') ~= nil
or hs:match('%.m4v[%?#]?') ~= nil or hs:match('%.m4v$') ~= nil
or hs:match('%.mkv[%?#]?') ~= nil or hs:match('%.mkv$') ~= nil
or hs:match('%.avi[%?#]?') ~= nil or hs:match('%.avi$') ~= nil
end

local function alz(dC, eY)
if typeof(dC) == 'string' and #dC >= 8 then
local alA = string.sub(dC, 1, 6)
if alA == 'GIF87a' or alA == 'GIF89a' then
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
local alB = string.sub(dC, 1, 64):lower()
if alB:match('^%s*<!doctype') or alB:match('^%s*<html') then
return nil
end
end
if aly(eY) then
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

local function alC(Oy, Oz, eZ, OA)
if Oy == 'mp4' then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eZ) and eZ:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eZ)
end
return false, b.Translate('SettingsBgMp4Unsupported')
elseif Oy == 'webm' then
local OB = Oz and ud.InspectMp4Duration(Oz) or nil
if OB and OB > (ud.MaxVideoSeconds + 0.5) then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eZ) and eZ:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eZ)
end
return false, b.Translate('SettingsBgVideoTooLong')
end
local aPU, OC = pcall(OA, eZ)
if aPU and typeof(OC) == 'string' and OC ~= '' then
return true, {kind = 'video', uri = OC, duration = OB, path = eZ}
end
return false, b.Translate('SettingsBgInvalid')
elseif Oy == 'gif' then
local aPV = eZ:gsub('%.[^%./\\]+$', '')
local pm = ud.DecodeGifToAtlas(Oz, aPV)
local alD = pm and (pm.imagePath or pm.bmpPath) or nil
if not pm or not alD then
return false, b.Translate('SettingsBgInvalid')
end
local aPW, OD = pcall(OA, alD)
if aPW and typeof(OD) == 'string' and OD ~= '' then
pm.uri = OD
return true, pm
end
return false, b.Translate('SettingsBgInvalid')
else
local aPX, OE = pcall(OA, eZ)
if aPX and typeof(OE) == 'string' and OE ~= '' then
return true, {kind = 'image', uri = OE, path = eZ}
end
return false, b.Translate('SettingsBgInvalid')
end
end

function b.ResolveMediaAsset(aPY, aPZ)
local bw = bJ(aPY)
if bw == '' then
return true, {kind = 'none', uri = ''}
end
if bw:lower():match('^video:') then
return false, b.Translate('SettingsBgInvalid')
end
if bw:match('^%d+$') then
return true, {kind = 'image', uri = 'rbxassetid://' .. bw}
end
if bw:match('^rbxassetid://') or bw:match('^rbxthumb://') or bw:match('^rbxasset://') then
return true, {kind = 'image', uri = bw}
end
local alE = bw:match('[?&]id=(%d+)') or bw:match('roblox%.com/library/(%d+)') or bw:match('create%.roblox%.com/store/asset/(%d+)')
if alE then
return true, {kind = 'image', uri = 'rbxassetid://' .. alE}
end
local Br = up()
if bw:match('^https?://') then
if typeof(Br) ~= 'function' or typeof(writefile) ~= 'function' then
return false, b.Translate('SettingsBgInvalid')
end
if aly(bw:lower()) then
return false, b.Translate('SettingsBgInvalid')
end
local uw = ek(bw)
if not uw then
return false, b.Translate('SettingsBgInvalid')
end
local ux = alz(uw, bw:lower())
if not ux then
return false, b.Translate('SettingsBgInvalid')
end
if ux == 'mp4' then
return false, b.Translate('SettingsBgMp4Unsupported')
elseif ux == 'webm' then
local alF = ud.InspectMp4Duration(uw)
if alF and alF > (ud.MaxVideoSeconds + 0.5) then
return false, b.Translate('SettingsBgVideoTooLong')
end
end
NY('Rez/bg_cache')
local alG = `Rez/bg_cache/{aPZ or 'rezhub_bg'}_{NR(bw)}.{ux}`
local aQa = pcall(writefile, alG, uw)
if not aQa then
return false, b.Translate('SettingsBgInvalid')
end
return alC(ux, uw, alG, Br)
end
if typeof(Br) == 'function' and typeof(isfile) == 'function' and isfile(bw) then
local alH = typeof(readfile) == 'function' and select(2, pcall(readfile, bw)) or nil
local alI = typeof(alH) == 'string' and alH or nil
local alJ = alz(alI, bw:lower())
if not alJ then
return false, b.Translate('SettingsBgInvalid')
end
return alC(alJ, alI, bw, Br)
end
return false, b.Translate('SettingsBgInvalid')
end

function b.ResolveImageAsset(aQb, aQc)
local aQd, OF = b.ResolveMediaAsset(aQb, aQc)
if aQd and typeof(OF) == 'table' then
return true, OF.uri or ''
end
return false, OF
end

function b.EnsureEmbeddedAsset(pn, Bs)
local OG = up()
if typeof(OG) ~= 'function' or typeof(pn) ~= 'string' or pn == '' then
return nil
end
if typeof(isfile) == 'function' and isfile(pn) then
local aQe, OH = pcall(OG, pn)
if aQe and typeof(OH) == 'string' and OH ~= '' then
return OH
end
end
if typeof(writefile) == 'function' and typeof(Bs) == 'string' and Bs ~= '' and not Bs:match('^__REZ_') then
if typeof(isfolder) == 'function' and typeof(makefolder) == 'function' and not isfolder('Rez') then
pcall(makefolder, 'Rez')
end
local alK = b.Base64Decode(Bs)
if alK ~= '' then
pcall(writefile, pn, alK)
local aQf, OI = pcall(OG, pn)
if aQf and typeof(OI) == 'string' and OI ~= '' then
return OI
end
end
end
return nil
end

function b.EnsureDefaultLogoAsset()
return b.EnsureEmbeddedAsset('Rez/rez_logo.png', b.DefaultLogoBase64)
end

function b.RefreshLocaleBindings()
local aQg = b.GetActiveLocale()
for aQh, aQi in next, b.Locale.Bindings do
for aQj, OJ in next, aQi do
local aQk = typeof(OJ) == 'function' and OJ(aQg) or b.Translate(OJ)
pcall(function()
aQh[aQj] = aQk
end)
end
end
end

local function aQl()
if b.Locale.RefreshScheduled then
return
end
b.Locale.RefreshScheduled = true
task.delay(0.12, function()
b.Locale.RefreshScheduled = false
b.RefreshLocaleBindings()
end)
end

local function alL()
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
local aQm, OK = pcall(readfile, b.SettingsPath)
if aQm and typeof(OK) == 'string' and OK ~= '' then
local aQn, alM = pcall(an.JSONDecode, an, OK)
if aQn and typeof(alM) == 'table' then
for aQo, aQp in next, alM do
b.Config[aQo] = aQp
end
end
end
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(b.TranslateCachePath) then
local aQq, OL = pcall(readfile, b.TranslateCachePath)
if aQq and typeof(OL) == 'string' and OL ~= '' then
local aQr, alN = pcall(an.JSONDecode, an, OL)
if aQr and typeof(alN) == 'table' then
for Bt, alO in next, alN do
if typeof(Bt) == 'string' and typeof(alO) == 'table' then
b.Locale.AutoCache[Bt] = b.Locale.AutoCache[Bt] or {}
for alP, OM in next, alO do
if typeof(alP) == 'string' and typeof(OM) == 'string' and OM ~= '' then
b.Locale.AutoCache[Bt][alP] = OM
end
end
end
end
end
end
end
return b.Config
end

function b.SaveSettings(alQ)
if typeof(alQ) == 'table' then
for aQs, aQt in next, alQ do
b.Config[aQs] = aQt
end
end
if typeof(writefile) ~= 'function' or b.SettingsSaveScheduled then
return
end
b.SettingsSaveScheduled = true
task.delay(0.15, function()
b.SettingsSaveScheduled = false
alL()
local aQu, alR = pcall(an.JSONEncode, an, b.Config)
if aQu and typeof(alR) == 'string' then
pcall(writefile, b.SettingsPath, alR)
end
end)
end

local function aQv()
if typeof(writefile) ~= 'function' or b.CacheSaveScheduled then
return
end
b.CacheSaveScheduled = true
task.delay(1.0, function()
b.CacheSaveScheduled = false
alL()
local aQw, alS = pcall(an.JSONEncode, an, b.Locale.AutoCache)
if aQw and typeof(alS) == 'string' then
pcall(writefile, b.TranslateCachePath, alS)
end
end)
end

local function aQx(po)
if #po < 2 or #po > 500 then
return false
end
local Bu = po:lower()
if Bu:match('^https?://') or Bu:match('discord%.gg/') or Bu:match('^rbx') or Bu:match('^[%d%s%p]+$') then
return false
end
if po:match('<[^>]+>') or po:find('\n', 1, true) then
return false
end
if not po:match('[%a\128-\255]') then
return false
end
return true
end

local function aQy(ON)
local uy = {}
local Bv = 1
while true do
local OO = string.find(ON, '\n', Bv, true)
if OO then
uy[#uy + 1] = bJ(string.sub(ON, Bv, OO - 1))
Bv = OO + 1
else
uy[#uy + 1] = bJ(string.sub(ON, Bv))
break
end
end
return uy
end

local function aQz(aQA, aQB, aQC)
local aQD = 'https://api.mymemory.translated.net/get?q=' .. an:UrlEncode(aQA) .. '&langpair=' .. aQB .. '|' .. aQC
local alT = ek(aQD)
if not alT then
return nil
end
local aQE, Bw = pcall(an.JSONDecode, an, alT)
if aQE and typeof(Bw) == 'table' and tonumber(Bw.responseStatus) == 200 and typeof(Bw.responseData) == 'table' then
local Bx = Bw.responseData.translatedText
if typeof(Bx) == 'string' and Bx ~= '' and not Bx:upper():find('MYMEMORY WARNING') then
return bJ(Bx)
end
end
return nil
end

local function aQF(aQG, aQH)
local aQI = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=vi&tl=' .. aQH .. '&dt=t&q=' .. an:UrlEncode(aQG)
local alU = ek(aQI)
if not alU then
return nil
end
local aQJ, OP = pcall(an.JSONDecode, an, alU)
if aQJ and typeof(OP) == 'table' and typeof(OP[1]) == 'table' then
local OQ = {}
for _, OR in ipairs(OP[1]) do
if typeof(OR) == 'table' and typeof(OR[1]) == 'string' then
OQ[#OQ + 1] = OR[1]
end
end
local alV = table.concat(OQ)
if alV ~= '' then
return bJ(alV)
end
end
return nil
end

local function OS(alW, aQK, alX)
local OT = aQF(alW, alX)
if not OT then
OT = aQz(alW, aQK, alX)
end
return OT
end

local function aQL()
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
local bE = table.remove(b.Locale.Queue, 1)
local jt = {bE}
local alY = #bE.text
for alZ = #b.Locale.Queue, 1, -1 do
local uz = b.Locale.Queue[alZ]
if uz.src == bE.src and uz.lang == bE.lang and (alY + #uz.text + 1) <= 320 and #jt < 10 then
table.remove(b.Locale.Queue, alZ)
jt[#jt + 1] = uz
alY += #uz.text + 1
end
end
local By = false
if #jt > 1 then
local ama = {}
for aQM, aQN in ipairs(jt) do
ama[aQM] = aQN.text
end
local amb = OS(table.concat(ama, '\n'), bE.src, bE.lang)
local pp = amb and aQy(amb)
if pp and #pp == #jt then
b.Locale.AutoCache[bE.lang] = b.Locale.AutoCache[bE.lang] or {}
for Bz, BA in ipairs(jt) do
b.Locale.AutoCache[bE.lang][BA.text] = pp[Bz] ~= '' and pp[Bz] or BA.text
b.Locale.Pending[BA.key] = nil
if pp[Bz] ~= '' and pp[Bz] ~= BA.text then
By = true
end
end
else
for _, fQ in ipairs(jt) do
local OU = OS(fQ.text, fQ.src, fQ.lang)
if OU then
b.Locale.AutoCache[fQ.lang] = b.Locale.AutoCache[fQ.lang] or {}
b.Locale.AutoCache[fQ.lang][fQ.text] = OU
if OU ~= fQ.text then
By = true
end
else
b.Locale.Cooldown[fQ.key] = tick() + 30
end
b.Locale.Pending[fQ.key] = nil
task.wait(0.15)
end
end
else
local OV = OS(bE.text, bE.src, bE.lang)
if OV then
b.Locale.AutoCache[bE.lang] = b.Locale.AutoCache[bE.lang] or {}
b.Locale.AutoCache[bE.lang][bE.text] = OV
if OV ~= bE.text then
By = true
end
else
b.Locale.Cooldown[bE.key] = tick() + 30
end
b.Locale.Pending[bE.key] = nil
end
if By then
aQl()
aQv()
end
if #b.Locale.Queue > 0 then
task.wait(0.18)
end
end
b.Locale.ActiveRequests -= 1
end)
end)
end

function b.TranslateRaw(cg)
if typeof(cg) ~= 'string' or cg == '' then
return cg
end
local lO = b.GetActiveLocale()
local OW = b.Locale.Custom[lO]
if OW and OW[cg] ~= nil then
return OW[cg]
end

if lO == 'vi' then
return cg
end
if not b.Locale.AutoTranslate then
return cg
end
local aQO = bJ(cg):lower()
local OX = b.CommonLabels and b.CommonLabels[aQO]
if OX and OX[lO] ~= nil then
return OX[lO]
end
local OY = b.Locale.AutoCache[lO]
if OY and OY[cg] ~= nil then
return OY[cg]
end
if aQx(cg) then
local aQP = cg:match('[\128-\255]') ~= nil
if not aQP then
return cg
end
local BB = lO .. '\0' .. cg
local amc = b.Locale.Cooldown[BB]
if not b.Locale.Pending[BB] and (not amc or tick() >= amc) then
b.Locale.Pending[BB] = true
b.Locale.Queue[#b.Locale.Queue + 1] = {src = 'vi', lang = lO, text = cg, key = BB}
aQL()
end
end
return cg
end

function b.BindLocale(lP, amd, BC)
if typeof(lP) ~= 'Instance' and typeof(lP) ~= 'table' then
return lP
end
local BD = b.Locale.Bindings[lP]
if not BD then
BD = {}
b.Locale.Bindings[lP] = BD
end
BD[amd] = BC
local aQQ = typeof(BC) == 'function' and BC(b.GetActiveLocale()) or b.Translate(BC)
pcall(function()
lP[amd] = aQQ
end)
return lP
end

function b.UpdateLocale()
local aQR = b.GetActiveLocale()
b.RefreshLocaleBindings()
b.Locale.Changed:Fire(aQR)
end

function b.SetAutoTranslate(aQS)
b.Locale.AutoTranslate = aQS ~= false
b.UpdateLocale()
end

function b.RegisterTranslations(ame, amf)
if typeof(ame) ~= 'string' or typeof(amf) ~= 'table' then
return
end
local amg = ame:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
local OZ = amg:match('^([a-z]+)') or amg
b.Locale.Custom[OZ] = b.Locale.Custom[OZ] or {}
for amh, ami in next, amf do
if typeof(amh) == 'string' and typeof(ami) == 'string' then
b.Locale.Custom[OZ][amh] = ami
end
end
b.UpdateLocale()
end



b.VerifiedTick = true
b.AssetBaseUrl = ''
b.ImageMetaCache = {}
b.CustomIconCache = {}
b.IconNames = aJ.icons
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

function b.GetCustomIconAsset(aQT)
local Pa = tostring(aQT or '')
local Pb = Pa:lower()
local BE = b.CustomIconAliases[Pb]
local ju = BE and BE.key or (b.IconNames[Pa] and Pa or (b.IconNames[Pb] and Pb or nil))
local BF = BE and BE.colored == true or false
if not ju then
return nil, false
end
if b.CustomIconCache[ju] then
return b.CustomIconCache[ju], BF
end
local BG = up()
if typeof(BG) == 'function' and typeof(isfile) == 'function' then
local amj = aJ.path('icons/' .. ju .. '.png')
if isfile(amj) then
local aQU, BH = pcall(BG, amj)
if aQU and typeof(BH) == 'string' and BH ~= '' then
b.CustomIconCache[ju] = BH
return BH, BF
end
end
end
if typeof(b.AssetBaseUrl) == 'string' and b.AssetBaseUrl ~= '' and typeof(writefile) == 'function' and typeof(BG) == 'function' then
local aQV = b.AssetBaseUrl:gsub('/+$', '') .. '/icons/' .. ju .. '.png'
local BI = ek(aQV)
if BI and #BI >= 8 and string.sub(BI, 1, 8) == '\137PNG\r\n\26\n' then
NY(aJ.path('custom-icons'))
local amk = aJ.path('custom-icons/' .. ju .. '.png')
if pcall(writefile, amk, BI) then
local aQW, BJ = pcall(BG, amk)
if aQW and typeof(BJ) == 'string' and BJ ~= '' then
b.CustomIconCache[ju] = BJ
return BJ, BF
end
end
end
end
return nil, BF
end

function b.NormalizeRobloxAsset(aQX)
local ht = bJ(aQX)
if ht == '' then
return nil
end
if ht:match('^rbxassetid://%d+$') or ht:match('^rbxthumb://') or ht:match('^rbxasset://') then
return ht
end
local Pc = ht:match('^%d+$') or ht:match('rbxassetid://(%d+)') or ht:match('[?&]id=(%d+)') or ht:match('/asset/%?id=(%d+)')
if Pc and Pc ~= '0' then
return 'rbxassetid://' .. Pc
end
return nil
end

function b.ResolveRobloxItemVisual(pq)
if typeof(pq) ~= 'Instance' then
return nil
end
local jv = b.NormalizeRobloxAsset
local aQY = {'Icon', 'Image', 'TextureId', 'TextureID', 'Thumbnail', 'AssetId', 'IconId'}
for _, aQZ in ipairs(aQY) do
local aRa, aml = pcall(pq.GetAttribute, pq, aQZ)
if aRa and aml ~= nil then
local amm = jv(aml)
if amm then
return amm
end
end
end
local function amn(cu)
if cu:IsA('Tool') then
return jv(cu.TextureId)
elseif cu:IsA('Decal') or cu:IsA('Texture') then
return jv(cu.Texture)
elseif cu:IsA('ImageLabel') or cu:IsA('ImageButton') then
return jv(cu.Image)
elseif cu:IsA('SurfaceAppearance') then
return jv(cu.ColorMap)
elseif cu:IsA('SpecialMesh') then
return jv(cu.TextureId) or jv(cu.MeshId)
elseif cu:IsA('MeshPart') then
return jv(cu.TextureID)
end
return nil
end
local amo = amn(pq)
if amo then
return amo
end
local aRb, Pd = pcall(pq.GetDescendants, pq)
if aRb and type(Pd) == 'table' then
local aRc = math.min(#Pd, 48)
for aRd = 1, aRc do
local amp = amn(Pd[aRd])
if amp then
return amp
end
end
end
return nil
end

function b.ResolveRobloxHeadshot(aRe, amq)
local BK = tonumber(aRe)
if not BK or BK <= 0 then
return
end
task.spawn(function()
local aRf = game:GetService('Players')
local aRg, Pe, aRh = pcall(function()
return aRf:GetUserThumbnailAsync(BK, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)
if aRg and typeof(Pe) == 'string' and Pe ~= '' then
amq(Pe)
if aRh then
return
end
end
local amr = ek(string.format('https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false', BK))
if amr then
local aRi, BL = pcall(an.JSONDecode, an, amr)
local Pf = aRi and typeof(BL) == 'table' and typeof(BL.data) == 'table' and BL.data[1] and BL.data[1].imageUrl
if typeof(Pf) == 'string' and Pf ~= '' then
amq(Pf)
end
end
end)
end

function b.ResolveStatusInfo(uA)
if typeof(uA) == 'Color3' then
return uA, nil
end
local cv = tostring(uA or ''):lower()
if uA == true or cv == 'active' or cv == 'online' or cv == 'ok' or cv == 'success' or cv == 'running' then
return Color3.fromRGB(35, 165, 90), 'status-active'
elseif uA == false or cv == 'failed' or cv == 'error' or cv == 'fail' or cv == 'dnd' then
return Color3.fromRGB(242, 63, 67), 'status-failed'
elseif cv == 'idle' or cv == 'warn' or cv == 'warning' or cv == 'waiting' then
return Color3.fromRGB(240, 178, 50), 'status-idle'
elseif cv == 'offline' or cv == 'none' then
return Color3.fromRGB(128, 132, 142), nil
end
return nil, nil
end

function b.SetVerifiedBadge(em, aRj, aRk)
if typeof(em) ~= 'Instance' then
return nil
end
local en = em:FindFirstChild('_RezVerifiedBadge')
if not aRj then
if en then
en.Visible = false
end
return en
end
local hu = tonumber(aRk) or 15
if not en then
local ams = b.GetCustomIconAsset('verified')
if ams then
en = b.New('ImageLabel', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(hu, hu),
BackgroundTransparency = 1,
Image = ams,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = em.ZIndex + 2,
Parent = em
})
else
en = b.New('Frame', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(hu, hu),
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
TextSize = math.max(9, hu - 4),
TextColor3 = Color3.new(1, 1, 1),
ZIndex = em.ZIndex + 3
})
})
end
local function Pg()
if not en or not en.Parent or not en.Visible then
return
end
local Ph = em.TextBounds
local Pi = em.AbsoluteSize
local aRl = math.min(math.ceil(Ph.X) + 5, math.max(0, math.floor(Pi.X) - hu))
local aRm = math.max(hu, math.min(math.ceil(Ph.Y > 0 and Ph.Y or em.TextSize), math.ceil(Pi.Y > 0 and Pi.Y or hu)))
local aRn = math.max(0, math.floor((aRm - hu) / 2))
en.Position = UDim2.fromOffset(aRl, aRn)
end
b.AddSignal(em:GetPropertyChangedSignal('TextBounds'), Pg)
b.AddSignal(em:GetPropertyChangedSignal('AbsoluteSize'), Pg)
task.defer(Pg)
else
en.Visible = true
end
return en
end

function b.InspectImageBytes(ba)
if typeof(ba) ~= 'string' or #ba < 24 then
return nil
end
if string.sub(ba, 1, 8) == '\137PNG\r\n\26\n' then
local amt, aRo, aRp, aRq, aRr, aRs, aRt, amu, _, amv = string.byte(ba, 17, 26)
if amt and amu then
local amw = ((amt * 256 + aRo) * 256 + aRp) * 256 + aRq
local amx = ((aRr * 256 + aRs) * 256 + aRt) * 256 + amu
local aRu = (amv == 4 or amv == 6) or (string.find(ba, 'tRNS', 1, true) ~= nil)
if amw > 0 and amx > 0 then
return {width = amw, height = amx, hasAlpha = aRu, format = 'png'}
end
end
elseif string.sub(ba, 1, 4) == 'RIFF' and string.sub(ba, 9, 12) == 'WEBP' and #ba >= 30 then
local Pj = string.sub(ba, 13, 16)
if Pj == 'VP8X' then
local aRv = string.byte(ba, 21) or 0
local amy, aRw, aRx, aRy, aRz, amz = string.byte(ba, 25, 30)
if amy and amz then
local aRA = 1 + amy + aRw * 256 + aRx * 65536
local aRB = 1 + aRy + aRz * 256 + amz * 65536
local aRC = (math.floor(aRv / 16) % 2) == 1
return {width = aRA, height = aRB, hasAlpha = aRC, format = 'webp'}
end
elseif Pj == 'VP8L' and #ba >= 25 then
local amA, aRD, aRE, amB = string.byte(ba, 22, 25)
if amA and amB then
local Pk = amA + aRD * 256 + aRE * 65536 + amB * 16777216
local aRF = (Pk % 16384) + 1
local aRG = (math.floor(Pk / 16384) % 16384) + 1
local aRH = (math.floor(Pk / 268435456) % 2) == 1
return {width = aRF, height = aRG, hasAlpha = aRH, format = 'webp'}
end
elseif Pj == 'VP8 ' and #ba >= 30 then
local amC, aRI, aRJ, amD = string.byte(ba, 27, 30)
if amC and amD then
local aRK = (amC + aRI * 256) % 16384
local aRL = (aRJ + amD * 256) % 16384
return {width = aRK, height = aRL, hasAlpha = false, format = 'webp'}
end
end
elseif string.sub(ba, 1, 2) == '\255\216' then
local eo = 3
local amE = #ba
while eo + 8 <= amE do
if string.byte(ba, eo) ~= 255 then
eo += 1
else
local jw = string.byte(ba, eo + 1)
while jw == 255 and eo + 2 <= amE do
eo += 1
jw = string.byte(ba, eo + 1)
end
if not jw or jw == 217 or jw == 218 then
break
end
if jw == 192 or jw == 193 or jw == 194 then
local amF, aRM, aRN, amG = string.byte(ba, eo + 5, eo + 8)
if amF and amG then
local amH = amF * 256 + aRM
local amI = aRN * 256 + amG
if amI > 0 and amH > 0 then
return {width = amI, height = amH, hasAlpha = false, format = 'jpg'}
end
end
break
end
local amJ, amK = string.byte(ba, eo + 2, eo + 3)
if not amJ or not amK then
break
end
local amL = amJ * 256 + amK
if amL < 2 then
break
end
eo += 2 + amL
end
end
end
return nil
end

function b.InspectImageSourceMeta(aRO)
local pr = bJ(aRO)
if pr == '' then
return nil
end
if b.ImageMetaCache[pr] then
return b.ImageMetaCache[pr]
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(pr) then
local aRP, amM = pcall(readfile, pr)
if aRP and typeof(amM) == 'string' then
local Pl = b.InspectImageBytes(amM)
if Pl then
b.ImageMetaCache[pr] = Pl
return Pl
end
end
end
return nil
end

function b.FindCompanionCutoutPath(aRQ)
local amN = bJ(aRQ)
if amN == '' or typeof(isfile) ~= 'function' then
return nil
end
local ps = amN:gsub('%.[^%./\\]+$', '')
for _, amO in ipairs({
ps .. '_cutout.webp',
ps .. '_cutout.png',
'Rez/img_cache/' .. (ps:match('([^/\\]+)$') or ps) .. '_cutout.webp',
'Rez/img_cache/' .. (ps:match('([^/\\]+)$') or ps) .. '_cutout.png'
}) do
if isfile(amO) then
return amO
end
end
return nil
end

function b.FindCompanionAtlasPath(aRR)
local amP = bJ(aRR)
if amP == '' or typeof(isfile) ~= 'function' then
return nil
end
local BM = amP:gsub('%.[^%./\\]+$', ''):gsub('_cutout$', '')
local amQ = BM:match('([^/\\]+)$') or BM
for _, amR in ipairs({
BM .. '_anim_atlas.webp',
BM .. '_anim_atlas.png',
'Rez/img_cache/' .. amQ .. '_anim_atlas.webp',
'Rez/img_cache/' .. amQ .. '_anim_atlas.png'
}) do
if isfile(amR) then
return amR
end
end
return nil
end




function b.BindSmartPopoutLayout(uB, aB, aQ, q)
local BN = hm(hn.Modules.Layout).IsMobile
local fa = typeof(aB) == 'Instance' and typeof(aQ) == 'Instance'
local pt = false
local amS, amT = -1, -1
local function Pm(aRS, aRT, aRU, uC, Pn, aRV)
if q.AmbientImage and typeof(q.AmbientImage) == 'Instance' then
if Pn and Pn ~= '' then
q.AmbientImage.Image = Pn
end
local amU = tonumber(aRV) or (uC and 48 or 0)
q.AmbientImage.Visible = amU > 1
q.AmbientImage.ImageTransparency = math.clamp(1 - (amU / 48) * 0.72, 0.28, 1)
end
if q.StageMaskGrad and typeof(q.StageMaskGrad) == 'Instance' then
q.StageMaskGrad.Enabled = uC
end
if q.PopMaskGrad and typeof(q.PopMaskGrad) == 'Instance' then
q.PopMaskGrad.Enabled = uC
end
if typeof(q.BodyPool) == 'table' then
for _, Po in ipairs(q.BodyPool) do
if Po.grad and typeof(Po.grad) == 'Instance' then
Po.grad.Enabled = uC
end
end
end
if typeof(q.PopoutPool) == 'table' then
for _, Pp in ipairs(q.PopoutPool) do
if Pp.grad and typeof(Pp.grad) == 'Instance' then
Pp.grad.Enabled = uC
end
end
end
if fa and aB and aB.Parent then
aB.Position = UDim2.fromOffset(aRT, 0)
aB.Size = UDim2.fromOffset(aRS, aRU)
end
end

local function Pq()
if pt or not uB or not uB.Parent or not aQ or not aQ.Parent then
return
end
local bm = uB.AbsoluteSize.X
if bm <= 4 then
return
end
local Pr = (q.ScrollFrame and q.ScrollFrame.AbsoluteSize and q.ScrollFrame.AbsoluteSize.Y > 100)
and q.ScrollFrame.AbsoluteSize.Y or 420
if fa and math.abs(bm - amS) < 0.25 and math.abs(Pr - amT) < 0.25 and q.ForceRecompute ~= true then
return
end
pt = true
q.ForceRecompute = nil
amS, amT = bm, Pr

if q.IsLoopScene then
local amV = q.BannerMeta
local Ps = math.floor(bm * amV.height / amV.width + .5)
q.ComputedBannerHeight, q.ComputedPopoutHeight = Ps, 0
aB.Size = UDim2.fromScale(1,1)
aB.ScaleType = Enum.ScaleType.Fit
if q.HeaderWrap then q.HeaderWrap.Size = UDim2.new(1,0,0,Ps) end
if q.OnMetricsUpdated then q.OnMetricsUpdated(Ps,0,0) end
pt = false
return
end
local pu = q.PopoutMeta or b.InspectImageSourceMeta(q.PopoutRaw or '')
local ax = q.BannerMeta or b.InspectImageSourceMeta(q.BannerRaw or '')
if not ax and q.BackgroundFallback then ax = b.InspectImageSourceMeta(q.BackgroundFallback) end
local amW = math.max(1, tonumber(q.AtlasCols) or 1)
local amX = math.max(1, tonumber(q.AtlasRows) or 1)

local jx = (pu and pu.width) and (pu.width / amW) or nil
local fb = (pu and pu.height) and (pu.height / amX) or nil
local pv = tonumber(q.AtlasSceneWidth) or jx or (ax and ax.width)
local uD = tonumber(q.AtlasSceneHeight) or fb or (ax and ax.height)

local aR = tonumber(q.BannerHeight) or 0
local hv = tonumber(q.PopoutHeight) or 0

if q.AutoBannerHeight then
local amY = tonumber(q.BannerAspect) or 0.405
if pv and uD and pv > 0 then
local aRW = uD / pv
amY = math.clamp(aRW * 0.68, 0.34, 0.44)
end
local aRX = BN and 182 or math.clamp(math.floor(Pr * 0.44 + 0.5), 210, 340)
local aRY = math.max(1, math.floor(bm * amY + 0.5))
aR = math.clamp(aRY, BN and 136 or 182, aRX)
q.ComputedBannerHeight = aR
elseif aR > 0 and q.FixedBannerHeight ~= true then
local amZ = aR
aR = math.clamp(math.floor(bm * 0.22 + 0.5), amZ, math.min(math.floor(amZ * 1.85), 228))
q.ComputedBannerHeight = aR
elseif aR <= 0 then
aR = uB.AbsoluteSize.Y
end

if aB and aB.Parent then
if q.HeaderWrap and q.HeaderWrap.Parent then
q.HeaderWrap.Size = UDim2.new(1, 0, 0, aR)
elseif aB.Parent:IsA('Frame') and aB.Parent.Name == 'BannerHeader' then
aB.Parent.Size = UDim2.new(1, 0, 0, aR)
end
end

local ana = (q.PopoutRaw and q.PopoutRaw ~= '') or (q.AtlasPages ~= nil)
if ana and (q.AutoPopoutHeight or hv <= 0) then
hv = math.clamp(math.floor(aR * 0.145 + 0.5), BN and 22 or 26, BN and 32 or 40)
end
q.ComputedPopoutHeight = hv

if q.OnMetricsUpdated then
q.OnMetricsUpdated(aR, hv)
end

local jy = aR + hv
local aRZ = (q.Animated and (not fa or not q.PureAtlas)) and 0.036 or 0


if aB and q.BannerRaw and q.BannerRaw ~= '' and q.PopoutMode ~= 'Standalone' and pv and uD and pv > 0 and uD > 0 then
local fc, ep = pv, uD
local aSa = fc / ep
local aSb = aSa * 1.15
local hw = fa and math.min(bm, math.floor(jy * aSb + 0.5)) or bm
local BO = math.floor((bm - hw) * 0.5 + 0.5)
local aSc = fa and ((bm - hw) > 6) or false
q.StageX = BO

local uE = math.max(hw / fc, jy / ep) * (1 + aRZ)
local uF = hw / uE
local anb = jy / uE
local aSd = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aSe = math.clamp(tonumber(q.FocusY) or 0.0, 0, 1)
local Pt = math.clamp((fc - uF) * aSd, 0, math.max(0, fc - uF))
local BP = math.clamp((ep - anb) * aSe, 0, math.max(0, ep - anb))

local aSf = tonumber(q.AtlasCol) or 0
local aSg = tonumber(q.AtlasRow) or 0
local aSh = aSf * fc
local aSi = aSg * (fb or ep)
local BQ = q.AtlasHeaderOnly and hv or jy
local anc = math.min(BQ / uE, math.max(0, (fb or ep) - BP))

aQ.AnchorPoint = Vector2.new(0, 0)
if not q.UseOverlaySync then
aQ.Position = UDim2.fromOffset(BO, 0)
end
aQ.Size = q.UseOverlaySync and UDim2.fromOffset(hw, BQ)
or (fa and UDim2.fromOffset(hw, BQ) or UDim2.new(1, 0, 0, BQ))
aQ.ScaleType = Enum.ScaleType.Stretch
aQ.ImageRectOffset = Vector2.new(aSh + Pt, aSi + BP)
aQ.ImageRectSize = Vector2.new(uF, anc)

local BR = (ax and ax.width) and (ax.width / fc) or 1
local BS = (ax and ax.height) and (ax.height / ep) or 1
local BT = uF * BR
local BU = (aR / uE) * BS
local uG = Pt * BR
local uH = (BP + (hv / uE)) * BS
aB.ScaleType = Enum.ScaleType.Stretch
aB.ImageRectOffset = Vector2.new(uG, uH)
aB.ImageRectSize = Vector2.new(BT, BU)
Pm(hw, BO, aR, aSc, fa and aB.Image or nil, bm - hw)


if fa then
local bkd = math.max(1, tonumber(q.BodyAtlasCols) or 2)
local uI = nil
if typeof(q.PopoutPool) == 'table' then
for _, Pu in ipairs(q.PopoutPool) do
if Pu.label and Pu.label.ImageTransparency < 0.99 then
uI = Pu
break
end
end
end
if uI and uI.label then
uI.label.ImageRectOffset = aQ.ImageRectOffset
uI.label.ImageRectSize = aQ.ImageRectSize
end
if typeof(q.BodyPool) == 'table' then
for _, jz in ipairs(q.BodyPool) do
if jz.label and jz.label.ImageTransparency < 0.99 then
if jz.label.ZIndex >= 3 then
local ane = jz.label.ImageRectOffset
local aSj = math.floor(ane.X / fc) * fc
local aSk = math.floor(ane.Y / ep) * ep
jz.label.ImageRectOffset = Vector2.new(aSj + (uG / BR), aSk + (uH / BS))
jz.label.ImageRectSize = Vector2.new(BT / BR, BU / BS)
else
jz.label.ImageTransparency = 1
jz.label.ZIndex = 1
end
end
end
end
end
q.MetricsDirty = true

q.Metrics = {
mode = 'SceneSync',
cardW = bm, stageW = hw, stageX = BO, cardH = aR, popTop = hv, totalH = jy,
fgCellW = jx or fc, fgCellH = fb or ep,
fgRectX = Pt, fgRectY = BP, fgVisW = uF, fgVisH = anc,
bgW = ax and ax.width or fc, bgH = ax and ax.height or ep,
bgRectX = uG, bgRectY = uH, bgVisW = BT, bgVisH = BU,
maxBgPanX = math.max(0, (ax and ax.width or fc) - BT - uG),
minBgPanX = math.max(0, uG),
maxBgPanY = math.max(0, (ax and ax.height or ep) - BU - uH),
minBgPanY = math.max(0, uH)
}
pt = false
return
end


if not ana and ax and ax.width and ax.width > 0 and ax.height and ax.height > 0 then
local uJ, uK = ax.width, ax.height
local aSl = math.max(2.1, (uJ / uK) * 1.32)
local lQ = fa and math.min(bm, math.floor(aR * aSl + 0.5)) or bm
local anf = math.floor((bm - lQ) * 0.5 + 0.5)
local aSm = fa and ((bm - lQ) > 6) or false
q.StageX = anf

local ang = math.max(lQ / uJ, aR / uK)
local Pv = lQ / ang
local Pw = aR / ang
local aSn = math.clamp(tonumber(q.FocusY) or 0.18, 0, 1)
local aSo = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aSp = math.clamp((uJ - Pv) * aSo, 0, math.max(0, uJ - Pv))
local aSq = math.clamp((uK - Pw) * aSn, 0, math.max(0, uK - Pw))

aB.ScaleType = Enum.ScaleType.Stretch
aB.ImageRectOffset = Vector2.new(aSp, aSq)
aB.ImageRectSize = Vector2.new(Pv, Pw)
Pm(lQ, anf, aR, aSm, fa and aB.Image or nil, bm - lQ)
q.Metrics = { mode = 'StaticStage', cardW = bm, stageW = lQ, cardH = aR, bgW = uJ, bgH = uK }
pt = false
return
end

Pm(bm, 0, aR, false, nil, 0)
if aB and aB.Parent and not (q.BodyPool ~= nil) then
aB.ScaleType = Enum.ScaleType.Crop
aB.ImageRectOffset = Vector2.zero
aB.ImageRectSize = Vector2.zero
end
q.StageX = 0


if jx and fb and (amW > 1 or amX > 1) then
local aSr = tonumber(q.AtlasCol) or 0
local aSs = tonumber(q.AtlasRow) or 0
aQ.ImageRectOffset = Vector2.new(aSr * jx, aSs * fb)
aQ.ImageRectSize = Vector2.new(jx, fb)
else
aQ.ImageRectOffset = Vector2.zero
aQ.ImageRectSize = Vector2.zero
end
local aSt = (jx and fb and fb > 0) and (jx / fb) or 0.88
local aSu = math.clamp(math.floor(jy * aSt + 0.5), 48, math.floor(bm * 0.65))
local anh = tostring(q.Side or 'Right'):lower()
aQ.ScaleType = Enum.ScaleType.Fit
aQ.Size = UDim2.fromOffset(aSu, jy)
if not q.UseOverlaySync then
if anh == 'left' then
aQ.AnchorPoint = Vector2.new(0, 0)
aQ.Position = UDim2.fromOffset(6, 0)
elseif anh == 'center' then
aQ.AnchorPoint = Vector2.new(0.5, 0)
aQ.Position = UDim2.new(0.5, 0, 0, 0)
else
aQ.AnchorPoint = Vector2.new(1, 0)
aQ.Position = UDim2.new(1, -6, 0, 0)
end
end
q.Metrics = {
mode = 'Standalone',
cardW = bm, cardH = aR, popTop = hv, totalH = jy,
fgCellW = jx or 0, fgCellH = fb or 0
}
pt = false
end
b.AddSignal(uB:GetPropertyChangedSignal('AbsoluteSize'), Pq)
task.defer(Pq)
return Pq
end

function b.CreateStatusBarsController(aSv, aSw)
local jA = hm(hn.Modules.Layout).IsMobile
local BV = b.New('Frame', {
Name = 'StatusBarsHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = aSw or 3,
Parent = aSv
}, {
b.New('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, jA and 5 or 7)
})
})
local lR = {}
local ani = {Frame = BV, Rows = lR}

function ani:SetBars(BW)
if typeof(BW) ~= 'table' or #BW == 0 then
BV.Visible = false
return
end
BV.Visible = true
local anj = #BW
for uL = 1, anj do
local eq = BW[uL]
local dD = lR[uL]
if not dD then
local Px = b.New('Frame', {
Name = 'BarRow_' .. uL,
Size = UDim2.new(1, 0, 0, jA and 22 or 25),
BackgroundTransparency = 1,
LayoutOrder = uL,
Parent = BV
})
local Py = b.New('Frame', {
Size = UDim2.new(1, 0, 0, jA and 13 or 14),
BackgroundTransparency = 1,
Parent = Px
})
local aSx = b.New('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = Color3.fromRGB(77, 144, 190),
Parent = Py
}, {b.New('UICorner', {CornerRadius = UDim.new(1, 0)})})
local ank = b.BindFont(b.New('TextLabel', {
Position = UDim2.fromOffset(11, 0),
Size = UDim2.new(0.58, -11, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = '',
TextSize = jA and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = Py,
ThemeTag = {TextColor3 = 'Text'}
}), jA and 10 or 11, {minCap = 9, maxCap = 16})
local aSy = b.BindFont(b.New('TextLabel', {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.fromScale(1, 0),
Size = UDim2.new(0.42, 0, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = '',
TextSize = jA and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = Py,
ThemeTag = {TextColor3 = 'SubText'}
}), jA and 10 or 11, {minCap = 9, maxCap = 16})
local aSz = jA and 6 or 7
local aSA = b.New('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, aSz),
BackgroundColor3 = Color3.fromRGB(22, 25, 32),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = Px
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
b.New('UIStroke', {Transparency = 0.55, Thickness = 1, ThemeTag = {Color = 'InElementBorder'}})
})
local anl = b.New('UIGradient', {
Rotation = 0,
Color = ColorSequence.new(Color3.fromRGB(77, 144, 190), Color3.fromRGB(115, 185, 235))
})
local aSB = b.New('Frame', {
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
Parent = aSA
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
anl
})
dD = {Frame = Px, Dot = aSx, Label = ank, ValueLabel = aSy, Fill = aSB, Grad = anl, RawLabel = ''}
b.BindLocale(ank, 'Text', function()
return b.TranslateRaw(dD.RawLabel)
end)
lR[uL] = dD
end
dD.Frame.Visible = true
local anm = tonumber(eq.Value) or 0
local ann = math.max(0.0001, tonumber(eq.Max) or 100)
local ano = eq.Percent ~= nil and math.clamp(tonumber(eq.Percent) or 0, 0, 1) or math.clamp(anm / ann, 0, 1)
local Pz = typeof(eq.Color) == 'Color3' and eq.Color or Color3.fromRGB(77, 144, 190)
local aSC = typeof(eq.Gradient) == 'Color3' and eq.Gradient or Pz:Lerp(Color3.new(1, 1, 1), 0.22)
dD.RawLabel = tostring(eq.Label or eq.Title or '')
dD.Label.Text = b.TranslateRaw(dD.RawLabel)
if eq.ValueText ~= nil then
dD.ValueLabel.Text = b.TranslateRaw(tostring(eq.ValueText))
else
dD.ValueLabel.Text = string.format('%d / %d (%d%%)', math.floor(anm + 0.5), math.floor(ann + 0.5), math.floor(ano * 100 + 0.5))
end
dD.Dot.BackgroundColor3 = Pz
dD.Grad.Color = ColorSequence.new(Pz, aSC)
AS:Create(dD.Fill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Size = UDim2.fromScale(ano, 1)
}):Play()
end
for PA = anj + 1, #lR do
if lR[PA] and lR[PA].Frame then
lR[PA].Frame.Visible = false
end
end
end
return ani
end

return b
end)()
end,




[29] = function()
local bke, aSD, aSE = g(29)
return (function(...)
local PB
local function aSF()
if not PB then
pcall(function() PB = aSE(aSD.Parent.Creator) end)
end
return PB
end
return {
SetIcon = function(uM, fd, pw)
if typeof(fd) ~= 'Instance' or typeof(pw) ~= 'string' or pw == '' then
return nil
end
local hx = aSF()
if hx and hx.GetCustomIconAsset then
local BX, PC = hx.GetCustomIconAsset(pw)
if not BX then
local PD = uM[pw] or uM[pw:lower()]
if typeof(PD) == 'table' and PD.Custom then
BX, PC = hx.GetCustomIconAsset(PD.Custom)
else
local anp, PE = math.huge, nil
local anq = pw:lower()
for uN in next, uM do
if uN ~= 'SetIcon' and typeof(uM[uN]) == 'table' then
local anr = uN:lower()
local BY, BZ, jB = #anr, #anq, {}
for ans = 0, BY do jB[ans] = {[0] = ans} end
for ant = 0, BZ do jB[0][ant] = ant end
for px = 1, BY do
for py = 1, BZ do
local aSG = (anr:sub(px, px) == anq:sub(py, py)) and 0 or 1
jB[px][py] = math.min(jB[px - 1][py] + 1, jB[px][py - 1] + 1, jB[px - 1][py - 1] + aSG)
end
end
if jB[BY][BZ] < anp then
anp = jB[BY][BZ]
PE = uM[uN].Custom or uN
end
end
end
if PE then
BX, PC = hx.GetCustomIconAsset(PE)
end
end
end
fd.ImageRectOffset = Vector2.zero
fd.ImageRectSize = Vector2.zero
fd.Image = BX or ''
if PC then
if hx.Registry and hx.Registry[fd] and hx.Registry[fd].Properties then
hx.Registry[fd].Properties.ImageColor3 = nil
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
local anu = game:GetService'UserInputService'
local aSH = game:GetService'Workspace'

local function PF()
local uO = aSH.CurrentCamera
if uO and uO.ViewportSize and uO.ViewportSize.X > 0 and uO.ViewportSize.Y > 0 then
return uO.ViewportSize
end
return Vector2.new(1920, 1080)
end

local function anv()
local aSI = PF()
return (anu.TouchEnabled and not anu.KeyboardEnabled) or aSI.Y < 520
end

local cw = anv()

local function aSJ(uP, anw)
local er = PF()
local anx = typeof(anw) == 'Vector2' and anw or Vector2.new(cw and 320 or 470, cw and 240 or 380)
local uQ, uR
if typeof(uP) == 'UDim2' then
uQ = (uP.X.Scale * er.X) + uP.X.Offset
uR = (uP.Y.Scale * er.Y) + uP.Y.Offset
else
uQ = cw and math.clamp(er.X * 0.78, 320, 620) or 470
uR = cw and math.clamp(er.Y * 0.88, 260, 420) or 380
end
if uQ <= 0 then
uQ = cw and math.clamp(er.X * 0.78, 320, 620) or 470
end
if uR <= 0 then
uR = cw and math.clamp(er.Y * 0.88, 260, 420) or 380
end
local aSK = math.max(260, er.X - 16)
local aSL = math.max(200, er.Y - 16)
local Ca = math.min(anx.X, aSK)
local Cb = math.min(anx.Y, aSL)
if cw then
Ca = math.min(Ca, math.max(260, math.floor(er.X * 0.65)))
Cb = math.min(Cb, math.max(200, math.floor(er.Y * 0.65)))
end
local aSM = math.clamp(math.floor(uQ + 0.5), Ca, er.X)
local aSN = math.clamp(math.floor(uR + 0.5), Cb, er.Y)
return UDim2.fromOffset(aSM, aSN), Vector2.new(Ca, Cb)
end

return {
IsMobile = cw,
CheckIsMobile = anv,
GetViewportSize = PF,
ResolveWindowSize = aSJ,
Window = cw and {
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
Page = cw and {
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
Card = cw and {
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
Dropdown = cw and {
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
TitleBar = cw and {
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
Sidebar = cw and {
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
Notification = cw and {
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
local bkf, aSO, aSP = g(31)
return (function(...)
local PG = {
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
for _, any in next, PG.Names do
local PH = aSP(aSO[any])
PH.Name = any
PG[PH.Name] = PH
end
return PG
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
local bkg, aSQ, aSR = g(91)
return (function(...)
return aSR(aSQ.Parent._Index['reselim_flipper@2.0.0']['flipper'])
end)()
end,




[92] = function()
local bkh, aSS, aST = g(92)
return (function(...)
return aST(aSS.Parent._Index['littensy_ripple@0.9.3']['ripple'])
end)()
end,




[93] = function()
local bki, aSU, aSV = g(93)
return (function(...)
return aSV(aSU.Parent._Index['lucasmzreal_fastsignal@10.4.0']['fastsignal'])
end)()
end,




[96] = function()
g(96)
return (function(...)
local PI, Cc, jC, aSW = 'Non-promise value passed into %s at index %s', 'Please pass a list of promises to %s', 'Please pass a handler function to %s!', {__mode = 'k'}

local function dE(PJ)
if type(PJ) == 'function' then
return true
end
if type(PJ) == 'table' then
local anz = getmetatable(PJ)
if anz and type(rawget(anz, '__call')) == 'function' then
return true
end
end
return false
end

local function anA(anB, aSX)
local anC = {}
for _, anD in ipairs(aSX) do
anC[anD] = anD
end
return setmetatable(anC, {
__index = function(bkj, aSY)
error(string.format('%s is not in %s!', aSY, anB), 2)
end,
__newindex = function()
error(string.format('Creating new members in %s is not allowed!', anB), 2)
end
})
end
local aD
do
aD = {
Kind = anA('Promise.Error.Kind', {'ExecutionError', 'AlreadyCancelled', 'NotResolvedInTime', 'TimedOut'})
}
aD.__index = aD

function aD.new(pz, aSZ)
pz = pz or {}
return setmetatable({
error = tostring(pz.error) or '[This error has no error text.]',
trace = pz.trace,
context = pz.context,
kind = pz.kind,
parent = aSZ,
createdTick = os.clock(),
createdTrace = ai()
}, aD)
end

function aD.is(PK)
if type(PK) == 'table' then
local anE = getmetatable(PK)
if type(anE) == 'table' then
return rawget(PK, 'error') ~= nil and type(rawget(anE, 'extend')) == 'function'
end
end
return false
end

function aD.isKind(anF, anG)
assert(anG ~= nil, 'Argument #2 to Promise.Error.isKind must not be nil')
return aD.is(anF) and anF.kind == anG
end

function aD:extend(uS)
uS = uS or {}
uS.kind = uS.kind or self.kind
return aD.new(uS, self)
end

function aD:getErrorChain()
local pA = {self}
while pA[#pA].parent do
table.insert(pA, pA[#pA].parent)
end
return pA
end

function aD:__tostring()
local anH = {string.format('-- Promise.Error(%s) --', self.kind or '?')}
for _, PL in ipairs(self:getErrorChain()) do
table.insert(anH, table.concat({PL.trace or PL.error, PL.context}, '\n'))
end
return table.concat(anH, '\n')
end
end

local function fR(...)
return select('#', ...), {...}
end

local function aTa(aTb, ...)
return aTb, select('#', ...), {...}
end

local function aTc(anI)
assert(anI ~= nil, 'traceback is nil')
return function(Cd)
if type(Cd) == 'table' then
return Cd
end
return aD.new {
error = Cd,
kind = aD.Kind.ExecutionError,
trace = ai(tostring(Cd), 2),
context = 'Promise created at:\n\n' .. anI
}
end
end

local function PM(aTd, aTe, ...)
return aTa(xpcall(aTe, aTc(aTd), ...))
end

local function anJ(aTf, aTg, aTh, aTi)
return function(...)
local aTj, aTk, anK = PM(aTf, aTg, ...)
if aTj then
aTh(unpack(anK, 1, aTk))
else
aTi(anK[1])
end
end
end

local function aTl(aTm)
return next(aTm) == nil
end
local f = {
Error = aD,
Status = anA('Promise.Status', {'Started', 'Resolved', 'Rejected', 'Cancelled'}),
_getTime = os.clock,
_timeEvent = game:GetService'RunService'.Heartbeat,
_unhandledRejectionCallbacks = {}
}
f.prototype = {}
f.__index = f.prototype

function f._new(aTn, aTo, pB)
if pB ~= nil and not f.is(pB) then
error('Argument #2 to Promise.new must be a promise or nil', 2)
end
local fe = {
_thread = nil,
_source = aTn,
_status = f.Status.Started,
_values = nil,
_valuesLength = -1,
_unhandledRejection = true,
_queuedResolve = {},
_queuedReject = {},
_queuedFinally = {},
_cancellationHook = nil,
_parent = pB,
_consumers = setmetatable({}, aSW)
}
if pB and pB._status == f.Status.Started then
pB._consumers[fe] = true
end
setmetatable(fe, f)

local function aTp(...)
fe:_resolve(...)
end

local function anL(...)
fe:_reject(...)
end

local function aTq(PN)
if PN then
if fe._status == f.Status.Cancelled then
PN()
else
fe._cancellationHook = PN
end
end
return fe._status == f.Status.Cancelled
end
fe._thread = coroutine.create(function()
local aTr, _, aTs = PM(fe._source, aTo, aTp, anL, aTq)
if not aTr then
anL(aTs[1])
end
end)
task.spawn(fe._thread)
return fe
end

function f.new(aTt)
return f._new(ai(nil, 2), aTt)
end

function f:__tostring()
return string.format('Promise(%s)', self._status)
end

function f.defer(aTu)
local anM, anN = (ai(nil, 2))
anN = f._new(anM, function(aTv, anO, aTw)
local anP
anP = f._timeEvent:Connect(function()
anP:Disconnect()
local aTx, _, aTy = PM(anM, aTu, aTv, anO, aTw)
if not aTx then
anO(aTy[1])
end
end)
end)
return anN
end
f.async = f.defer

function f.resolve(...)
local aTz, aTA = fR(...)
return f._new(ai(nil, 2), function(aTB)
aTB(unpack(aTA, 1, aTz))
end)
end

function f.reject(...)
local aTC, aTD = fR(...)
return f._new(ai(nil, 2), function(bkk, aTE)
aTE(unpack(aTD, 1, aTC))
end)
end

function f._try(aTF, aTG, ...)
local aTH, aTI = fR(...)
return f._new(aTF, function(aTJ)
aTJ(aTG(unpack(aTI, 1, aTH)))
end)
end

function f.try(aTK, ...)
return f._try(ai(nil, 2), aTK, ...)
end

function f._all(aTL, pC, uT)
if type(pC) ~= 'table' then
error(string.format(Cc, 'Promise.all'), 3)
end
for aTM, aTN in pairs(pC) do
if not f.is(aTN) then
error(string.format(PI, 'Promise.all', tostring(aTM)), 3)
end
end
if #pC == 0 or uT == 0 then
return f.resolve {}
end
return f._new(aTL, function(aTO, aTP, aTQ)
local PO, anQ, Ce, PP, Cf = {}, {}, 0, 0, false

local function Cg()
for _, aTR in ipairs(anQ) do
aTR:cancel()
end
end

local function aTS(aTT, ...)
if Cf then
return
end
Ce = Ce + 1
if uT == nil then
PO[aTT] = ...
else
PO[Ce] = ...
end
if Ce >= (uT or #pC) then
Cf = true
aTO(PO)
Cg()
end
end
aTQ(Cg)
for anR, aTU in ipairs(pC) do
anQ[anR] = aTU:andThen(function(...)
aTS(anR, ...)
end, function(...)
PP = PP + 1
if uT == nil or #pC - PP < uT then
Cg()
Cf = true
aTP(...)
end
end)
end
if Cf then
Cg()
end
end)
end

function f.all(aTV)
return f._all(ai(nil, 2), aTV)
end

function f.fold(anS, anT, aTW)
assert(type(anS) == 'table', 'Bad argument #1 to Promise.fold: must be a table')
assert(dE(anT), 'Bad argument #2 to Promise.fold: must be a function')
local PQ = f.resolve(aTW)
return f.each(anS, function(aTX, aTY)
PQ = PQ:andThen(function(aTZ)
return anT(aTZ, aTX, aTY)
end)
end):andThen(function()
return PQ
end)
end

function f.some(aUa, anU)
assert(type(anU) == 'number', 'Bad argument #2 to Promise.some: must be a number')
return f._all(ai(nil, 2), aUa, anU)
end

function f.any(aUb)
return f._all(ai(nil, 2), aUb, 1):andThen(function(aUc)
return aUc[1]
end)
end

function f.allSettled(uU)
if type(uU) ~= 'table' then
error(string.format(Cc, 'Promise.allSettled'), 2)
end
for aUd, aUe in pairs(uU) do
if not f.is(aUe) then
error(string.format(PI, 'Promise.allSettled', tostring(aUd)), 2)
end
end
if #uU == 0 then
return f.resolve {}
end
return f._new(ai(nil, 2), function(aUf, bkl, aUg)
local anV, anW, PR = {}, {}, 0

local function aUh(aUi, ...)
PR = PR + 1
anV[aUi] = ...
if PR >= #uU then
aUf(anV)
end
end
aUg(function()
for _, aUj in ipairs(anW) do
aUj:cancel()
end
end)
for anX, aUk in ipairs(uU) do
anW[anX] = aUk:finally(function(...)
aUh(anX, ...)
end)
end
end)
end

function f.race(PS)
assert(type(PS) == 'table', string.format(Cc, 'Promise.race'))
for aUl, aUm in pairs(PS) do
assert(f.is(aUm), string.format(PI, 'Promise.race', tostring(aUl)))
end
return f._new(ai(nil, 2), function(aUn, anY, aUo)
local anZ, aoa = {}, false

local function aob()
for _, aUp in ipairs(anZ) do
aUp:cancel()
end
end

local function PT(aUq)
return function(...)
aob()
aoa = true
return aUq(...)
end
end
if aUo(PT(anY)) then
return
end
for aUr, aUs in ipairs(PS) do
anZ[aUr] = aUs:andThen(PT(aUn), PT(anY))
end
if aoa then
aob()
end
end)
end

function f.each(aoc, aod)
assert(type(aoc) == 'table', string.format(Cc, 'Promise.each'))
assert(dE(aod), string.format(jC, 'Promise.each'))
return f._new(ai(nil, 2), function(aUt, Ch, aUu)
local aoe, PU, aof = {}, {}, false

local function uV()
for _, aUv in ipairs(PU) do
aUv:cancel()
end
end
aUu(function()
aof = true
uV()
end)
local PV = {}
for PW, lS in ipairs(aoc) do
if f.is(lS) then
if lS:getStatus() == f.Status.Cancelled then
uV()
return Ch(aD.new {
error = 'Promise is cancelled',
kind = aD.Kind.AlreadyCancelled,
                                    context = string.format([[The Promise that was part of the array at index %d passed into Promise.each was already cancelled when Promise.each began.

That Promise was created at:

%s]], PW, lS._source)
})
elseif lS:getStatus() == f.Status.Rejected then
uV()
return Ch(select(2, lS:await()))
end
local aog = lS:andThen(function(...)
return ...
end)
table.insert(PU, aog)
PV[PW] = aog
else
PV[PW] = lS
end
end
for aoh, uW in ipairs(PV) do
if f.is(uW) then
local aoi
aoi, uW = uW:await()
if not aoi then
uV()
return Ch(uW)
end
end
if aof then
return
end
local aoj = f.resolve(aod(uW, aoh))
table.insert(PU, aoj)
local aUw, aok = aoj:await()
if not aUw then
uV()
return Ch(aok)
end
aoe[aoh] = aok
end
aUt(aoe)
end)
end

function f.is(PX)
if type(PX) ~= 'table' then
return false
end
local uX = getmetatable(PX)
if uX == f then
return true
elseif uX == nil then
return dE(PX.andThen)
elseif type(uX) == 'table' and type(rawget(uX, '__index')) == 'table' and dE(rawget(rawget(uX, '__index'), 'andThen')) then
return true
end
return false
end

function f.promisify(aUx)
return function(...)
return f._try(ai(nil, 2), aUx, ...)
end
end
do
local cT, pD

function f.delay(uY)
assert(type(uY) == 'number', 'Bad argument #1 to Promise.delay, must be a number.')
if not (uY >= 1.6666666666666665E-2) or uY == math.huge then
uY = 1.6666666666666665E-2
end
return f._new(ai(nil, 2), function(aUy, bkm, aUz)
local aol = f._getTime()
local PY = aol + uY
local ff = {resolve = aUy, startTime = aol, endTime = PY}
if pD == nil then
cT = ff
pD = f._timeEvent:Connect(function()
local aUA = f._getTime()
while cT ~= nil and cT.endTime < aUA do
local PZ = cT
cT = PZ.next
if cT == nil then
pD:Disconnect()
pD = nil
else
cT.previous = nil
end
PZ.resolve(f._getTime() - PZ.startTime)
end
end)
else
if cT.endTime < PY then
local uZ = cT
local lT = uZ.next
while lT ~= nil and lT.endTime < PY do
uZ = lT
lT = uZ.next
end
uZ.next = ff
ff.previous = uZ
if lT ~= nil then
ff.next = lT
lT.previous = ff
end
else
ff.next = cT
cT.previous = ff
cT = ff
end
end
aUz(function()
local pE = ff.next
if cT == ff then
if pE == nil then
pD:Disconnect()
pD = nil
else
pE.previous = nil
end
cT = pE
else
local aom = ff.previous
aom.next = pE
if pE ~= nil then
pE.previous = aom
end
end
end)
end)
end
end

function f.prototype:timeout(aon, aoo)
local aUB = ai(nil, 2)
return f.race {
f.delay(aon):andThen(function()
return f.reject(aoo == nil and aD.new {
kind = aD.Kind.TimedOut,
error = 'Timed out',
context = string.format('Timeout of %d seconds exceeded.\n:timeout() called at:\n\n%s', aon, aUB)
} or aoo)
end),
self
}
end

function f.prototype:getStatus()
return self._status
end

function f.prototype:_andThen(Qa, aop, aoq)
self._unhandledRejection = false
if self._status == f.Status.Cancelled then
local aor = f.new(function() end)
aor:cancel()
return aor
end
return f._new(Qa, function(Qb, Qc, aUC)
local Ci = Qb
if aop then
Ci = anJ(Qa, aop, Qb, Qc)
end
local Cj = Qc
if aoq then
Cj = anJ(Qa, aoq, Qb, Qc)
end
if self._status == f.Status.Started then
table.insert(self._queuedResolve, Ci)
table.insert(self._queuedReject, Cj)
aUC(function()
if self._status == f.Status.Started then
table.remove(self._queuedResolve, table.find(self._queuedResolve, Ci))
table.remove(self._queuedReject, table.find(self._queuedReject, Cj))
end
end)
elseif self._status == f.Status.Resolved then
Ci(unpack(self._values, 1, self._valuesLength))
elseif self._status == f.Status.Rejected then
Cj(unpack(self._values, 1, self._valuesLength))
end
end, self)
end

function f.prototype:andThen(Qd, Qe)
assert(Qd == nil or dE(Qd), string.format(jC, 'Promise:andThen'))
assert(Qe == nil or dE(Qe), string.format(jC, 'Promise:andThen'))
return self:_andThen(ai(nil, 2), Qd, Qe)
end

function f.prototype:catch(Qf)
assert(Qf == nil or dE(Qf), string.format(jC, 'Promise:catch'))
return self:_andThen(ai(nil, 2), nil, Qf)
end

function f.prototype:tap(aos)
assert(dE(aos), string.format(jC, 'Promise:tap'))
return self:_andThen(ai(nil, 2), function(...)
local aot = aos(...)
if f.is(aot) then
local aUD, aUE = fR(...)
return aot:andThen(function()
return unpack(aUE, 1, aUD)
end)
end
return ...
end)
end

function f.prototype:andThenCall(aou, ...)
assert(dE(aou), string.format(jC, 'Promise:andThenCall'))
local aUF, aUG = fR(...)
return self:_andThen(ai(nil, 2), function()
return aou(unpack(aUG, 1, aUF))
end)
end

function f.prototype:andThenReturn(...)
local aUH, aUI = fR(...)
return self:_andThen(ai(nil, 2), function()
return unpack(aUI, 1, aUH)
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
for aUJ in pairs(self._consumers) do
aUJ:cancel()
end
self:_finalize()
end

function f.prototype:_consumerCancelled(aUK)
if self._status ~= f.Status.Started then
return
end
self._consumers[aUK] = nil
if next(self._consumers) == nil then
self:cancel()
end
end

function f.prototype:_finally(aUL, aov)
self._unhandledRejection = false
local aUM = f._new(aUL, function(Qg, aUN, aUO)
local Qh
aUO(function()
self:_consumerCancelled(self)
if Qh then
Qh:cancel()
end
end)
local Qi = Qg
if aov then
Qi = function(...)
local Qj = aov(...)
if f.is(Qj) then
Qh = Qj
Qj:finally(function(aUP)
if aUP ~= f.Status.Rejected then
Qg(self)
end
end):catch(function(...)
aUN(...)
end)
else
Qg(self)
end
end
end
if self._status == f.Status.Started then
table.insert(self._queuedFinally, Qi)
else
Qi(self._status)
end
end)
return aUM
end

function f.prototype:finally(Qk)
assert(Qk == nil or dE(Qk), string.format(jC, 'Promise:finally'))
return self:_finally(ai(nil, 2), Qk)
end

function f.prototype:finallyCall(aow, ...)
assert(dE(aow), string.format(jC, 'Promise:finallyCall'))
local aUQ, aUR = fR(...)
return self:_finally(ai(nil, 2), function()
return aow(unpack(aUR, 1, aUQ))
end)
end

function f.prototype:finallyReturn(...)
local aUS, aUT = fR(...)
return self:_finally(ai(nil, 2), function()
return unpack(aUT, 1, aUS)
end)
end

function f.prototype:awaitStatus()
self._unhandledRejection = false
if self._status == f.Status.Started then
local aUU = coroutine.running()
self:finally(function()
task.spawn(aUU)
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

local function aUV(aUW, ...)
return aUW == f.Status.Resolved, ...
end

function f.prototype:await()
return aUV(self:awaitStatus())
end

local function aUX(aUY, ...)
if aUY ~= f.Status.Resolved then
error((...) == nil and 'Expected Promise rejected with no value.' or (...), 3)
end
return ...
end

function f.prototype:expect()
return aUX(self:awaitStatus())
end
f.prototype.awaitValue = f.prototype.expect

function f.prototype:_unwrap()
if self._status == f.Status.Started then
error('Promise has not resolved or rejected.', 2)
end
local aUZ = self._status == f.Status.Resolved
return aUZ, unpack(self._values, 1, self._valuesLength)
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
                        local aVa = string.format([[When returning a Promise from andThen, extra arguments are discarded! See:

%s]], self._source)
warn(aVa)
end
local Ck = ...
local Cl = Ck:andThen(function(...)
self:_resolve(...)
end, function(...)
local Ql = Ck._values[1]
if Ck._error then
Ql = aD.new {
error = Ck._error,
kind = aD.Kind.ExecutionError,
context = [=[[No stack trace available as this Promise originated from an older version of the Promise library (< v2)]]=]
}
end
if aD.isKind(Ql, aD.Kind.ExecutionError) then
return self:_reject(Ql:extend {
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
if Cl._status == f.Status.Cancelled then
self:cancel()
elseif Cl._status == f.Status.Started then
self._parent = Cl
Cl._consumers[self] = true
end
return
end
self._status = f.Status.Resolved
self._valuesLength, self._values = fR(...)
for _, aVb in ipairs(self._queuedResolve) do
coroutine.wrap(aVb)(...)
end
self:_finalize()
end

function f.prototype:_reject(...)
if self._status ~= f.Status.Started then
return
end
self._status = f.Status.Rejected
self._valuesLength, self._values = fR(...)
if not aTl(self._queuedReject) then
for _, aVc in ipairs(self._queuedReject) do
coroutine.wrap(aVc)(...)
end
else
local aVd = tostring((...))
coroutine.wrap(function()
f._timeEvent:Wait()
if not self._unhandledRejection then
return
end
local aVe = string.format('Unhandled Promise rejection:\n\n%s\n\n%s', aVd, self._source)
for _, aVf in ipairs(f._unhandledRejectionCallbacks) do
task.spawn(aVf, self, unpack(self._values, 1, self._valuesLength))
end
if f.TEST then
return
end
warn(aVe)
end)()
end
self:_finalize()
end

function f.prototype:_finalize()
for _, aVg in ipairs(self._queuedFinally) do
coroutine.wrap(aVg)(self._status)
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

function f.prototype:now(aox)
local aoy = ai(nil, 2)
if self._status == f.Status.Resolved then
return self:_andThen(aoy, function(...)
return ...
end)
else
return f.reject(aox == nil and aD.new {
kind = aD.Kind.NotResolvedInTime,
error = 'This Promise was not resolved in time for :now()',
context = ':now() was called at:\n\n' .. aoy
} or aox)
end
end

function f.retry(Qm, Qn, ...)
assert(dE(Qm), 'Parameter #1 to Promise.retry must be a function')
assert(type(Qn) == 'number', 'Parameter #2 to Promise.retry must be a number')
local aVh, aVi = {...}, select('#', ...)
return f.resolve(Qm(...)):catch(function(...)
if Qn > 0 then
return f.retry(Qm, Qn - 1, unpack(aVh, 1, aVi))
else
return f.reject(...)
end
end)
end

function f.retryWithDelay(Qo, Qp, Qq, ...)
assert(dE(Qo), 'Parameter #1 to Promise.retry must be a function')
assert(type(Qp) == 'number', 'Parameter #2 (times) to Promise.retry must be a number')
assert(type(Qq) == 'number', 'Parameter #3 (seconds) to Promise.retry must be a number')
local aVj, aVk = {...}, select('#', ...)
return f.resolve(Qo(...)):catch(function(...)
if Qp > 0 then
f.delay(Qq):await()
return f.retryWithDelay(Qo, Qp - 1, Qq, unpack(aVj, 1, aVk))
else
return f.reject(...)
end
end)
end

function f.fromEvent(aVl, Qr)
Qr = Qr or function()
return true
end
return f._new(ai(nil, 2), function(aVm, bkn, aVn)
local aoz, va = false

local function Qs()
va:Disconnect()
va = nil
end
va = aVl:Connect(function(...)
local aoA = Qr(...)
if aoA == true then
aVm(...)
if va then
Qs()
else
aoz = true
end
elseif type(aoA) ~= 'boolean' then
error'Promise.fromEvent predicate should always return a boolean'
end
end)
if aoz and va then
return Qs()
end
aVn(Qs)
end)
end

function f.onUnhandledRejection(aoB)
table.insert(f._unhandledRejectionCallbacks, aoB)
return function()
local aoC = table.find(f._unhandledRejectionCallbacks, aoB)
if aoC then
table.remove(f._unhandledRejectionCallbacks, aoC)
end
end
end
return f
end)()
end,




[97] = function()
local bko, aVo, aVp = g(97)
return (function(...)
return function()
local a = aVp(aVo.Parent)
a.TEST = true
local aoD = Instance.new'BindableEvent'
a._timeEvent = aoD.Event
local cx
do
local Qt = 0
a._getTime = function()
return Qt
end

function cx(Cm)
Cm = Cm or (1.6666666666666665E-2)
Qt = Qt + Cm
aoD:Fire(Cm)
end
end

local function lU(...)
local aVq = select('#', ...)
return aVq, {...}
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
local aVr, Qu = a.new(function(bkp, aVs)
aVs(1, 2)
end), 0

local function aVt(aVu, aVv, aVw)
Qu += 1
expect(aVu).to.equal(aVr)
expect(aVv).to.equal(1)
expect(aVw).to.equal(2)
end
local aVx = a.onUnhandledRejection(aVt)
cx()
expect(Qu).to.equal(1)
aVx()
a.new(function(bkq, aVy)
aVy(3, 4)
end)
cx()
expect(Qu).to.equal(1)
end)
end)
describe('Promise.new', function()
it('should instantiate with a callback', function()
local aVz = a.new(function() end)
expect(aVz).to.be.ok()
end)
it('should invoke the given callback with resolve and reject', function()
local Qv, aoE, aoF = 0
local aoG = a.new(function(aVA, aVB)
Qv = Qv + 1
aoE = aVA
aoF = aVB
end)
expect(aoG).to.be.ok()
expect(Qv).to.equal(1)
expect(aoE).to.be.a'function'
expect(aoF).to.be.a'function'
expect(aoG:getStatus()).to.equal(a.Status.Started)
end)
it('should resolve promises on resolve()', function()
local Qw = 0
local aoH = a.new(function(aVC)
Qw = Qw + 1
aVC()
end)
expect(aoH).to.be.ok()
expect(Qw).to.equal(1)
expect(aoH:getStatus()).to.equal(a.Status.Resolved)
end)
it('should reject promises on reject()', function()
local Qx = 0
local aoI = a.new(function(bkr, aVD)
Qx = Qx + 1
aVD()
end)
expect(aoI).to.be.ok()
expect(Qx).to.equal(1)
expect(aoI:getStatus()).to.equal(a.Status.Rejected)
end)
it('should reject on error in callback', function()
local Qy = 0
local vb = a.new(function()
Qy = Qy + 1
error'hahah'
end)
expect(vb).to.be.ok()
expect(Qy).to.equal(1)
expect(vb:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(vb._values[1]):find'hahah').to.be.ok()
expect(tostring(vb._values[1]):find'init.spec').to.be.ok()
expect(tostring(vb._values[1]):find'runExecutor').to.be.ok()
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
local aoJ = Instance.new'BindableEvent'
local Qz = a.new(function(aVE)
aoJ.Event:Wait()
aVE(5)
end)
expect(Qz:getStatus()).to.equal(a.Status.Started)
aoJ:Fire()
expect(Qz:getStatus()).to.equal(a.Status.Resolved)
expect(Qz._values[1]).to.equal(5)
end)
it('should preserve stack traces of resolve-chained promises', function()
local function aVF(aVG)
error(aVG)
end
local aoK = a.new(function(aVH)
aVH(a.new(function()
aVF'sample text'
end))
end)
expect(aoK:getStatus()).to.equal(a.Status.Rejected)
local vc = tostring(aoK._values[1])
expect(vc:find'sample text').to.be.ok()
expect(vc:find'nestedCall').to.be.ok()
expect(vc:find'runExecutor').to.be.ok()
expect(vc:find'runPlanNode').to.be.ok()
expect(vc:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
end)
it('should report errors from Promises with _error (< v2)', function()
local aoL = a.reject()
aoL._error = 'Sample error'
local aoM = a.resolve():andThenReturn(aoL)
expect(aoM:getStatus()).to.equal(a.Status.Rejected)
local QA = tostring(aoM._values[1])
expect(QA:find'Sample error').to.be.ok()
expect(QA:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
expect(QA:find'%[No stack trace available').to.be.ok()
end)
it('should allow callable tables', function()
local aVI, aoN = a.new(setmetatable({}, {
__call = function(bks, aVJ)
aVJ(1)
end
})), false
aVI:andThen(setmetatable({}, {
__call = function(bkt, aVK)
expect(aVK).to.equal(1)
aoN = true
end
}))
expect(aoN).to.equal(true)
end)
itSKIP('should close the thread after resolve', function()
local QB = 0
a.new(function(aVL)
QB += 1
aVL()
a.delay(1):await()
QB += 1
end)
task.wait(1)
expect(QB).to.equal(1)
end)
end)
describe('Promise.defer', function()
it('should execute after the time event', function()
local vd = 0
local aoO = a.defer(function(aoP, aVM, aVN, aVO)
expect(type(aoP)).to.equal'function'
expect(type(aVM)).to.equal'function'
expect(type(aVN)).to.equal'function'
expect(type(aVO)).to.equal'nil'
vd = vd + 1
aoP'foo'
end)
expect(vd).to.equal(0)
expect(aoO:getStatus()).to.equal(a.Status.Started)
cx()
expect(vd).to.equal(1)
expect(aoO:getStatus()).to.equal(a.Status.Resolved)
cx()
expect(vd).to.equal(1)
end)
end)
describe('Promise.delay', function()
it('should schedule promise resolution', function()
local QC = a.delay(1)
expect(QC:getStatus()).to.equal(a.Status.Started)
cx()
expect(QC:getStatus()).to.equal(a.Status.Started)
cx(1)
expect(QC:getStatus()).to.equal(a.Status.Resolved)
end)
it('should allow for delays to be cancelled', function()
local Cn = a.delay(2)
a.delay(1):andThen(function()
Cn:cancel()
end)
expect(Cn:getStatus()).to.equal(a.Status.Started)
cx()
expect(Cn:getStatus()).to.equal(a.Status.Started)
cx(1)
expect(Cn:getStatus()).to.equal(a.Status.Cancelled)
cx(1)
end)
end)
describe('Promise.resolve', function()
it('should immediately resolve with a value', function()
local Co = a.resolve(5, 6)
expect(Co).to.be.ok()
expect(Co:getStatus()).to.equal(a.Status.Resolved)
expect(Co._values[1]).to.equal(5)
expect(Co._values[2]).to.equal(6)
end)
it('should chain onto passed promises', function()
local QD = a.resolve(a.new(function(bku, aVP)
aVP(7)
end))
expect(QD).to.be.ok()
expect(QD:getStatus()).to.equal(a.Status.Rejected)
expect(QD._values[1]).to.equal(7)
end)
end)
describe('Promise.reject', function()
it('should immediately reject with a value', function()
local Cp = a.reject(6, 7)
expect(Cp).to.be.ok()
expect(Cp:getStatus()).to.equal(a.Status.Rejected)
expect(Cp._values[1]).to.equal(6)
expect(Cp._values[2]).to.equal(7)
end)
it('should pass a promise as-is as an error', function()
local aoQ = a.new(function(aVQ)
aVQ(6)
end)
local QE = a.reject(aoQ)
expect(QE).to.be.ok()
expect(QE:getStatus()).to.equal(a.Status.Rejected)
expect(QE._values[1]).to.equal(aoQ)
end)
end)
describe('Promise:andThen', function()
it('should allow yielding', function()
local aoR = Instance.new'BindableEvent'
local QF = a.resolve():andThen(function()
aoR.Event:Wait()
return 5
end)
expect(QF:getStatus()).to.equal(a.Status.Started)
aoR:Fire()
expect(QF:getStatus()).to.equal(a.Status.Resolved)
expect(QF._values[1]).to.equal(5)
end)
it('should run andThens on a new thread', function()
local aVR, aoS = (Instance.new'BindableEvent')
local QG = a.new(function(aVS)
aoS = aVS
end)
local aVT, aoT = QG:andThen(function()
aVR.Event:Wait()
return 5
end), QG:andThen(function()
return 'foo'
end)
expect(QG:getStatus()).to.equal(a.Status.Started)
aoS()
expect(aoT:getStatus()).to.equal(a.Status.Resolved)
expect(aoT._values[1]).to.equal'foo'
expect(aVT:getStatus()).to.equal(a.Status.Started)
end)
it('should chain onto resolved promises', function()
local QH, QI, ve, aoU, aoV = 0, 0, (a.resolve(5))
local Cq = ve:andThen(function(...)
aoV, aoU = lU(...)
QH = QH + 1
end, function()
QI = QI + 1
end)
expect(QI).to.equal(0)
expect(QH).to.equal(1)
expect(aoV).to.equal(1)
expect(aoU[1]).to.equal(5)
expect(ve).to.be.ok()
expect(ve:getStatus()).to.equal(a.Status.Resolved)
expect(ve._values[1]).to.equal(5)
expect(Cq).to.be.ok()
expect(Cq).never.to.equal(ve)
expect(Cq:getStatus()).to.equal(a.Status.Resolved)
expect(#Cq._values).to.equal(0)
end)
it('should chain onto rejected promises', function()
local QJ, QK, vf, aoW, aoX = 0, 0, (a.reject(5))
local Cr = vf:andThen(function(...)
QK = QK + 1
end, function(...)
aoX, aoW = lU(...)
QJ = QJ + 1
end)
expect(QK).to.equal(0)
expect(QJ).to.equal(1)
expect(aoX).to.equal(1)
expect(aoW[1]).to.equal(5)
expect(vf).to.be.ok()
expect(vf:getStatus()).to.equal(a.Status.Rejected)
expect(vf._values[1]).to.equal(5)
expect(Cr).to.be.ok()
expect(Cr).never.to.equal(vf)
expect(Cr:getStatus()).to.equal(a.Status.Resolved)
expect(#Cr._values).to.equal(0)
end)
it('should reject on error in callback', function()
local QL = 0
local vg = a.resolve(1):andThen(function()
QL = QL + 1
error'hahah'
end)
expect(vg).to.be.ok()
expect(QL).to.equal(1)
expect(vg:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(vg._values[1]):find'hahah').to.be.ok()
expect(tostring(vg._values[1]):find'init.spec').to.be.ok()
expect(tostring(vg._values[1]):find'runExecutor').to.be.ok()
end)
it('should chain onto asynchronously resolved promises', function()
local Cs, Ct, aoY, aoZ, apa = 0, 0
local vh = a.new(function(aVU)
apa = aVU
end)
local Cu = vh:andThen(function(...)
aoY = {...}
aoZ = select('#', ...)
Cs = Cs + 1
end, function()
Ct = Ct + 1
end)
expect(Cs).to.equal(0)
expect(Ct).to.equal(0)
apa(6)
expect(Ct).to.equal(0)
expect(Cs).to.equal(1)
expect(aoZ).to.equal(1)
expect(aoY[1]).to.equal(6)
expect(vh).to.be.ok()
expect(vh:getStatus()).to.equal(a.Status.Resolved)
expect(vh._values[1]).to.equal(6)
expect(Cu).to.be.ok()
expect(Cu).never.to.equal(vh)
expect(Cu:getStatus()).to.equal(a.Status.Resolved)
expect(#Cu._values).to.equal(0)
end)
it('should chain onto asynchronously rejected promises', function()
local Cv, Cw, apb, apc, apd = 0, 0
local vi = a.new(function(bkv, aVV)
apd = aVV
end)
local Cx = vi:andThen(function()
Cw = Cw + 1
end, function(...)
apb = {...}
apc = select('#', ...)
Cv = Cv + 1
end)
expect(Cv).to.equal(0)
expect(Cw).to.equal(0)
apd(6)
expect(Cw).to.equal(0)
expect(Cv).to.equal(1)
expect(apc).to.equal(1)
expect(apb[1]).to.equal(6)
expect(vi).to.be.ok()
expect(vi:getStatus()).to.equal(a.Status.Rejected)
expect(vi._values[1]).to.equal(6)
expect(Cx).to.be.ok()
expect(Cx).never.to.equal(vi)
expect(Cx:getStatus()).to.equal(a.Status.Resolved)
expect(#Cx._values).to.equal(0)
end)
it('should propagate errors through multiple levels', function()
local ape, apf, apg
a.new(function(bkw, aVW)
aVW(1, 2, 3)
end):andThen(function() end):catch(function(aVX, aVY, aVZ)
ape, apf, apg = aVX, aVY, aVZ
end)
expect(ape).to.equal(1)
expect(apf).to.equal(2)
expect(apg).to.equal(3)
end)
it([[should not call queued callbacks from a cancelled sub-promise]], function()
local QM, aph = 0
local api = a.new(function(aWa)
aph = aWa
end)
api:andThen(function()
QM += 1
end)
api:andThen(function()
QM += 1
end):cancel()
aph'foo'
expect(QM).to.equal(1)
end)
end)
describe('Promise:cancel', function()
it([[should mark promises as cancelled and not resolve or reject them]], function()
local QN, QO = 0, 0
local QP = a.new(function() end):andThen(function()
QN = QN + 1
end):finally(function()
QO = QO + 1
end)
QP:cancel()
QP:cancel()
expect(QN).to.equal(0)
expect(QO).to.equal(1)
expect(QP:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should call the cancellation hook once', function()
local QQ = 0
local apj = a.new(function(bkx, bky, aWb)
aWb(function()
QQ = QQ + 1
end)
end)
apj:cancel()
apj:cancel()
expect(QQ).to.equal(1)
end)
it('should propagate cancellations', function()
local vj = a.new(function() end)
local Cy, Cz = vj:andThen(), vj:andThen()
expect(vj:getStatus()).to.equal(a.Status.Started)
expect(Cy:getStatus()).to.equal(a.Status.Started)
expect(Cz:getStatus()).to.equal(a.Status.Started)
Cy:cancel()
expect(vj:getStatus()).to.equal(a.Status.Started)
expect(Cy:getStatus()).to.equal(a.Status.Cancelled)
expect(Cz:getStatus()).to.equal(a.Status.Started)
Cz:cancel()
expect(vj:getStatus()).to.equal(a.Status.Cancelled)
expect(Cy:getStatus()).to.equal(a.Status.Cancelled)
expect(Cz:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should affect downstream promises', function()
local apk = a.new(function() end)
local aWc = apk:andThen()
apk:cancel()
expect(aWc:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should track consumers', function()
local aWd, apl = a.new(function() end), a.resolve()
local QR = apl:andThen(function()
return aWd
end)
local CA = a.new(function(aWe)
aWe(QR)
end)
local apm = CA:andThen(function() end)
expect(QR._parent).to.never.equal(apl)
expect(CA._parent).to.never.equal(QR)
expect(CA._consumers[apm]).to.be.ok()
expect(apm._parent).to.equal(CA)
end)
it('should cancel resolved pending promises', function()
local apn = a.new(function() end)
local apo = a.new(function(aWf)
aWf(apn)
end):finally(function() end)
apo:cancel()
expect(apn._status).to.equal(a.Status.Cancelled)
expect(apo._status).to.equal(a.Status.Cancelled)
end)
it('should close the promise thread', function()
local QS = 0
local aWg = a.new(function()
QS += 1
a.delay(1):await()
QS += 1
end)
aWg:cancel()
cx(2)
expect(QS).to.equal(1)
end)
end)
describe('Promise:finally', function()
it('should be called upon resolve, reject, or cancel', function()
local QT = 0

local function vk()
QT = QT + 1
end
a.new(function(aWh, bkz)
aWh()
end):finally(vk)
a.resolve():andThen(function() end):finally(vk):finally(vk)
a.reject():finally(vk)
local aWi = a.new(function() end):finally(vk)
aWi:cancel()
expect(QT).to.equal(5)
end)
it('should not forward return values', function()
local app
a.resolve(2):finally(function()
return 1
end):andThen(function(aWj)
app = aWj
end)
expect(app).to.equal(2)
end)
it('should not consume rejections', function()
local apq, apr = false, false
a.reject(5):finally(function()
return 42
end):andThen(function()
apr = true
end):catch(function(aWk)
apq = true
expect(aWk).to.equal(5)
end)
expect(apq).to.equal(true)
expect(apr).to.equal(false)
end)
it('should wait for returned promises', function()
local aps
local QU = a.reject'foo':finally(function()
return a.new(function(aWl)
aps = aWl
end)
end)
expect(QU:getStatus()).to.equal(a.Status.Started)
aps()
expect(QU:getStatus()).to.equal(a.Status.Rejected)
local _, aWm = QU:_unwrap()
expect(aWm).to.equal'foo'
end)
it("should reject with a returned rejected promise's value", function()
local apt
local QV = a.reject'foo':finally(function()
return a.new(function(bkA, aWn)
apt = aWn
end)
end)
expect(QV:getStatus()).to.equal(a.Status.Started)
apt'bar'
expect(QV:getStatus()).to.equal(a.Status.Rejected)
local _, aWo = QV:_unwrap()
expect(aWo).to.equal'bar'
end)
it('should reject when handler errors', function()
local apu = {}
local aWp = a.reject'bar':finally(function()
error(apu)
end)
local aWq, aWr = aWp:_unwrap()
expect(aWq).to.equal(false)
expect(aWr).to.equal(apu)
end)
it('should not prevent cancellation', function()
local QW, apv = a.new(function() end), false
QW:finally(function()
apv = true
end)
local aWs = QW:andThen(function() end)
aWs:cancel()
expect(QW:getStatus()).to.equal(a.Status.Cancelled)
expect(apv).to.equal(true)
end)
it('should propagate cancellation downwards', function()
local apw, aWt, QX = false, false, a.new(function() end)
local aWu = QX:finally(function()
apw = true
end)
QX:cancel()
expect(QX:getStatus()).to.equal(a.Status.Cancelled)
expect(aWu:getStatus()).to.equal(a.Status.Cancelled)
expect(apw).to.equal(true)
expect(aWt).to.equal(false)
end)
it('should propagate cancellation upwards', function()
local apx, aWv, apy = false, false, a.new(function() end)
local apz = apy:finally(function()
apx = true
end)
apz:cancel()
expect(apy:getStatus()).to.equal(a.Status.Cancelled)
expect(apz:getStatus()).to.equal(a.Status.Cancelled)
expect(apx).to.equal(true)
expect(aWv).to.equal(false)
end)
it('should cancel returned promise if cancelled', function()
local apA = a.new(function() end)
local aWw = a.resolve():finally(function()
return apA
end)
aWw:cancel()
expect(apA:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.all', function()
it('should error if given something other than a table', function()
expect(function()
a.all(1)
end).to.throw()
end)
it([[should resolve instantly with an empty table if given no promises]], function()
local apB = a.all {}
local aWx, apC = apB:_unwrap()
expect(aWx).to.equal(true)
expect(apB:getStatus()).to.equal(a.Status.Resolved)
expect(apC).to.be.a'table'
expect(next(apC)).to.equal(nil)
end)
it('should error if given non-promise values', function()
expect(function()
a.all {{}, {}, {}}
end).to.throw()
end)
it([[should wait for all promises to be resolved and return their values]], function()
local apD, apE, apF = {}, lU(1, 'A string', nil, false)
local QY = {}
for QZ = 1, apE do
QY[QZ] = a.new(function(aWy)
apD[QZ] = {aWy, apF[QZ]}
end)
end
local apG = a.all(QY)
for _, apH in ipairs(apD) do
expect(apG:getStatus()).to.equal(a.Status.Started)
apH[1](apH[2])
end
local apI, aWz = lU(apG:_unwrap())
local aWA, Ra = unpack(aWz, 1, apI)
expect(apI).to.equal(2)
expect(aWA).to.equal(true)
expect(Ra).to.be.a'table'
expect(#Ra).to.equal(#QY)
for apJ = 1, apE do
expect(Ra[apJ]).to.equal(apF[apJ])
end
end)
it('should reject if any individual promise rejected', function()
local apK, apL
local aWB, apM = a.new(function(bkB, aWC)
apK = aWC
end), a.new(function(aWD)
apL = aWD
end)
local apN = a.all {aWB, apM}
expect(apN:getStatus()).to.equal(a.Status.Started)
apK('baz', 'qux')
apL('foo', 'bar')
local apO, aWE = lU(apN:_unwrap())
local aWF, aWG, aWH = unpack(aWE, 1, apO)
expect(apO).to.equal(3)
expect(aWF).to.equal(false)
expect(aWG).to.equal'baz'
expect(aWH).to.equal'qux'
expect(apM:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should not resolve if resolved after rejecting', function()
local apP, apQ
local aWI, aWJ = a.new(function(bkC, aWK)
apP = aWK
end), a.new(function(aWL)
apQ = aWL
end)
local apR = a.all {aWI, aWJ}
expect(apR:getStatus()).to.equal(a.Status.Started)
apP('baz', 'qux')
apQ('foo', 'bar')
local apS, aWM = lU(apR:_unwrap())
local aWN, aWO, aWP = unpack(aWM, 1, apS)
expect(apS).to.equal(3)
expect(aWN).to.equal(false)
expect(aWO).to.equal'baz'
expect(aWP).to.equal'qux'
end)
it('should only reject once', function()
local apT, apU
local aWQ, aWR = a.new(function(bkD, aWS)
apT = aWS
end), a.new(function(bkE, aWT)
apU = aWT
end)
local Rb = a.all {aWQ, aWR}
expect(Rb:getStatus()).to.equal(a.Status.Started)
apT('foo', 'bar')
expect(Rb:getStatus()).to.equal(a.Status.Rejected)
apU('baz', 'qux')
local apV, aWU = lU(Rb:_unwrap())
local aWV, aWW, aWX = unpack(aWU, 1, apV)
expect(apV).to.equal(3)
expect(aWV).to.equal(false)
expect(aWW).to.equal'foo'
expect(aWX).to.equal'bar'
end)
it('should error if a non-array table is passed in', function()
local aWY, aWZ = pcall(function()
a.all(a.new(function() end))
end)
expect(aWY).to.be.ok()
expect(aWZ:find'Non%-promise').to.be.ok()
end)
it('should cancel pending promises if one rejects', function()
local apW = a.new(function() end)
expect(a.all {a.resolve(), a.reject(), apW}:getStatus()).to.equal(a.Status.Rejected)
expect(apW:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should cancel promises if it is cancelled', function()
local apX = a.new(function() end)
apX:andThen(function() end)
local CB = {a.new(function() end), a.new(function() end), apX}
a.all(CB):cancel()
expect(CB[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(CB[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(CB[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.fold', function()
it([[should return the initial value in a promise when the list is empty]], function()
local apY = {}
local Rc = a.fold({}, function()
error'should not be called'
end, apY)
expect(a.is(Rc)).to.equal(true)
expect(Rc:getStatus()).to.equal(a.Status.Resolved)
expect(Rc:expect()).to.equal(apY)
end)
it('should accept promises in the list', function()
local apZ
local Rd = a.fold({
a.new(function(aXa)
apZ = aXa
end),
2,
3
}, function(aXb, aXc)
return aXb + aXc
end, 0)
apZ(1)
expect(a.is(Rd)).to.equal(true)
expect(Rd:getStatus()).to.equal(a.Status.Resolved)
expect(Rd:expect()).to.equal(6)
end)
it([[should always return a promise even if the list or reducer don't use them]], function()
local CC = a.fold({1, 2, 3}, function(aqa, aqb, aXd)
if aXd == 2 then
return a.delay(1):andThenReturn(aqa + aqb)
else
return aqa + aqb
end
end, 0)
expect(a.is(CC)).to.equal(true)
expect(CC:getStatus()).to.equal(a.Status.Started)
cx(2)
expect(CC:getStatus()).to.equal(a.Status.Resolved)
expect(CC:expect()).to.equal(6)
end)
it('should return the first rejected promise', function()
local aqc = 'foo'
local aqd = a.fold({1, 2, 3}, function(aXe, aXf, aXg)
if aXg == 2 then
return a.reject(aqc)
else
return aXe + aXf
end
end, 0)
expect(a.is(aqd)).to.equal(true)
local aXh, aXi = aqd:awaitStatus()
expect(aXh).to.equal(a.Status.Rejected)
expect(aXi).to.equal(aqc)
end)
it('should return the first canceled promise', function()
local Re
local Rf = a.fold({1, 2, 3}, function(aqe, aqf, aqg)
if aqg == 1 then
return aqe + aqf
elseif aqg == 2 then
Re = a.delay(1):andThenReturn(aqe + aqf)
return Re
else
error'this should not run if the promise is cancelled'
end
end, 0)
expect(a.is(Rf)).to.equal(true)
expect(Rf:getStatus()).to.equal(a.Status.Started)
Re:cancel()
expect(Rf:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.race', function()
it('should resolve with the first settled value', function()
local aXj = a.race {a.resolve(1), a.resolve(2)}:andThen(function(aXk)
expect(aXk).to.equal(1)
end)
expect(aXj:getStatus()).to.equal(a.Status.Resolved)
end)
it('should cancel other promises', function()
local aqh = a.new(function() end)
aqh:andThen(function() end)
local CD = {
aqh,
a.new(function() end),
a.new(function(aXl)
aXl(2)
end)
}
local aqi = a.race(CD)
expect(aqi:getStatus()).to.equal(a.Status.Resolved)
expect(aqi._values[1]).to.equal(2)
expect(CD[1]:getStatus()).to.equal(a.Status.Started)
expect(CD[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(CD[3]:getStatus()).to.equal(a.Status.Resolved)
local aqj = a.new(function() end)
expect(a.race {a.reject(), a.resolve(), aqj}:getStatus()).to.equal(a.Status.Rejected)
expect(aqj:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should error if a non-array table is passed in', function()
local aXm, aXn = pcall(function()
a.race(a.new(function() end))
end)
expect(aXm).to.be.ok()
expect(aXn:find'Non%-promise').to.be.ok()
end)
it('should cancel promises if it is cancelled', function()
local aqk = a.new(function() end)
aqk:andThen(function() end)
local CE = {a.new(function() end), a.new(function() end), aqk}
a.race(CE):cancel()
expect(CE[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(CE[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(CE[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.promisify', function()
it('should wrap functions', function()
local function aXo(aXp)
return aXp + 1
end
local aXq = a.promisify(aXo)
local aql = aXq(1)
local aXr, aXs = aql:_unwrap()
expect(aXr).to.equal(true)
expect(aql:getStatus()).to.equal(a.Status.Resolved)
expect(aXs).to.equal(2)
end)
it('should catch errors after a yield', function()
local aqm = Instance.new'BindableEvent'
local aXt = a.promisify(function()
aqm.Event:Wait()
error'errortext'
end)
local Rg = aXt()
expect(Rg:getStatus()).to.equal(a.Status.Started)
aqm:Fire()
expect(Rg:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(Rg._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise.tap', function()
it('should thread through values', function()
local aqn, aqo
a.resolve(1):andThen(function(aXu)
return aXu + 1
end):tap(function(aqp)
aqn = aqp
return aqp + 1
end):andThen(function(aXv)
aqo = aXv
end)
expect(aqn).to.equal(2)
expect(aqo).to.equal(2)
end)
it('should chain onto promises', function()
local aqq, Rh
local aqr = a.resolve(1):tap(function()
return a.new(function(aXw)
aqq = aXw
end)
end):andThen(function(aXx)
Rh = aXx
end)
expect(aqr:getStatus()).to.equal(a.Status.Started)
expect(Rh).to.never.be.ok()
aqq(1)
expect(aqr:getStatus()).to.equal(a.Status.Resolved)
expect(Rh).to.equal(1)
end)
end)
describe('Promise.try', function()
it('should catch synchronous errors', function()
local aqs
a.try(function()
error'errortext'
end):catch(function(aXy)
aqs = tostring(aXy)
end)
expect(aqs:find'errortext').to.be.ok()
end)
it('should reject with error objects', function()
local aqt = {}
local aXz, aXA = a.try(function()
error(aqt)
end):_unwrap()
expect(aXz).to.equal(false)
expect(aXA).to.equal(aqt)
end)
it('should catch asynchronous errors', function()
local aqu = Instance.new'BindableEvent'
local Ri = a.try(function()
aqu.Event:Wait()
error'errortext'
end)
expect(Ri:getStatus()).to.equal(a.Status.Started)
aqu:Fire()
expect(Ri:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(Ri._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise:andThenReturn', function()
it('should return the given values', function()
local aqv, aqw
a.resolve():andThenReturn(1, 2):andThen(function(aXB, aXC)
aqv = aXB
aqw = aXC
end)
expect(aqv).to.equal(1)
expect(aqw).to.equal(2)
end)
end)
describe('Promise:andThenCall', function()
it('should call the given function with arguments', function()
local aqx, aqy
a.resolve():andThenCall(function(aXD, aXE)
aqx = aXD
aqy = aXE
end, 3, 4)
expect(aqx).to.equal(3)
expect(aqy).to.equal(4)
end)
end)
describe('Promise.some', function()
it('should resolve once the goal is reached', function()
local Rj = a.some({a.resolve(1), a.reject(), a.resolve(2)}, 2)
expect(Rj:getStatus()).to.equal(a.Status.Resolved)
expect(Rj._values[1][1]).to.equal(1)
expect(Rj._values[1][2]).to.equal(2)
end)
it("should error if the goal can't be reached", function()
expect(a.some({a.resolve(), a.reject()}, 2):getStatus()).to.equal(a.Status.Rejected)
local aqz
local Rk = a.some({
a.resolve(),
a.new(function(bkF, aXF)
aqz = aXF
end)
}, 2)
expect(Rk:getStatus()).to.equal(a.Status.Started)
aqz'foo'
expect(Rk:getStatus()).to.equal(a.Status.Rejected)
expect(Rk._values[1]).to.equal'foo'
end)
it('should cancel pending Promises once the goal is reached', function()
local Rl, aqA = (a.new(function() end))
local Rm = a.new(function(aXG)
aqA = aXG
end)
local aqB = a.some({Rl, Rm, a.resolve()}, 2)
expect(aqB:getStatus()).to.equal(a.Status.Started)
expect(Rl:getStatus()).to.equal(a.Status.Started)
expect(Rm:getStatus()).to.equal(a.Status.Started)
aqA()
expect(aqB:getStatus()).to.equal(a.Status.Resolved)
expect(Rl:getStatus()).to.equal(a.Status.Cancelled)
expect(Rm:getStatus()).to.equal(a.Status.Resolved)
end)
it('should error if passed a non-number', function()
expect(function()
a.some({}, 'non-number')
end).to.throw()
end)
it('should return an empty array if amount is 0', function()
local aqC = a.some({a.resolve(2)}, 0)
expect(aqC:getStatus()).to.equal(a.Status.Resolved)
expect(#aqC._values[1]).to.equal(0)
end)
it('should not return extra values', function()
local CF = a.some({a.resolve(1), a.resolve(2), a.resolve(3), a.resolve(4)}, 2)
expect(CF:getStatus()).to.equal(a.Status.Resolved)
expect(#CF._values[1]).to.equal(2)
expect(CF._values[1][1]).to.equal(1)
expect(CF._values[1][2]).to.equal(2)
end)
it('should cancel promises if it is cancelled', function()
local aqD = a.new(function() end)
aqD:andThen(function() end)
local CG = {a.new(function() end), a.new(function() end), aqD}
a.some(CG, 3):cancel()
expect(CG[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(CG[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(CG[3]:getStatus()).to.equal(a.Status.Started)
end)
describe('Promise.any', function()
it('should return the value directly', function()
local aqE = a.any {a.reject(), a.reject(), a.resolve(1)}
expect(aqE:getStatus()).to.equal(a.Status.Resolved)
expect(aqE._values[1]).to.equal(1)
end)
it('should error if all are rejected', function()
expect(a.any {a.reject(), a.reject(), a.reject()}:getStatus()).to.equal(a.Status.Rejected)
end)
end)
end)
describe('Promise.allSettled', function()
it('should resolve with an array of PromiseStatuses', function()
local aqF
local pF = a.allSettled {
a.resolve(),
a.reject(),
a.resolve(),
a.new(function(bkG, aXH)
aqF = aXH
end)
}
expect(pF:getStatus()).to.equal(a.Status.Started)
aqF()
expect(pF:getStatus()).to.equal(a.Status.Resolved)
expect(pF._values[1][1]).to.equal(a.Status.Resolved)
expect(pF._values[1][2]).to.equal(a.Status.Rejected)
expect(pF._values[1][3]).to.equal(a.Status.Resolved)
expect(pF._values[1][4]).to.equal(a.Status.Rejected)
end)
it('should cancel promises if it is cancelled', function()
local aqG = a.new(function() end)
aqG:andThen(function() end)
local CH = {a.new(function() end), a.new(function() end), aqG}
a.allSettled(CH):cancel()
expect(CH[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(CH[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(CH[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise:await', function()
it('should return the correct values', function()
local aXI = a.resolve(5, 6, nil, 7)
local aXJ, aXK, aXL, aXM, aXN = aXI:await()
expect(aXJ).to.equal(true)
expect(aXK).to.equal(5)
expect(aXL).to.equal(6)
expect(aXM).to.equal(nil)
expect(aXN).to.equal(7)
end)
it('should work if yielding is needed', function()
local aqH = false
task.spawn(function()
local _, aXO = a.delay(1):await()
expect(type(aXO)).to.equal'number'
aqH = true
end)
cx(2)
expect(aqH).to.equal(true)
end)
end)
describe('Promise:expect', function()
it('should throw the correct values', function()
local aqI = {}
local aXP = a.reject(aqI)
local aXQ, aXR = pcall(function()
aXP:expect()
end)
expect(aXQ).to.equal(false)
expect(aXR).to.equal(aqI)
end)
end)
describe('Promise:now', function()
it('should resolve if the Promise is resolved', function()
local aXS, aXT = a.resolve'foo':now():_unwrap()
expect(aXS).to.equal(true)
expect(aXT).to.equal'foo'
end)
it('should reject if the Promise is not resolved', function()
local aXU, aXV = a.new(function() end):now():_unwrap()
expect(aXU).to.equal(false)
expect(a.Error.isKind(aXV, 'NotResolvedInTime')).to.equal(true)
end)
it('should reject with a custom rejection value', function()
local aXW, aXX = a.new(function() end):now'foo':_unwrap()
expect(aXW).to.equal(false)
expect(aXX).to.equal'foo'
end)
end)
describe('Promise.each', function()
it('should iterate', function()
local aXY, jD = a.each({'foo', 'bar', 'baz', 'qux'}, function(...)
return {...}
end):_unwrap()
expect(aXY).to.equal(true)
expect(jD[1][1]).to.equal'foo'
expect(jD[1][2]).to.equal(1)
expect(jD[2][1]).to.equal'bar'
expect(jD[2][2]).to.equal(2)
expect(jD[3][1]).to.equal'baz'
expect(jD[3][2]).to.equal(3)
expect(jD[4][1]).to.equal'qux'
expect(jD[4][2]).to.equal(4)
end)
it('should iterate serially', function()
local pG, fS = {}, {}
local lV = a.each({'foo', 'bar', 'baz'}, function(aXZ, aqJ)
fS[aqJ] = (fS[aqJ] or 0) + 1
return a.new(function(aYa)
table.insert(pG, function()
aYa(aXZ:upper())
end)
end)
end)
expect(lV:getStatus()).to.equal(a.Status.Started)
expect(#pG).to.equal(1)
expect(fS[1]).to.equal(1)
expect(fS[2]).to.never.be.ok()
table.remove(pG, 1)()
expect(lV:getStatus()).to.equal(a.Status.Started)
expect(#pG).to.equal(1)
expect(fS[1]).to.equal(1)
expect(fS[2]).to.equal(1)
expect(fS[3]).to.never.be.ok()
table.remove(pG, 1)()
expect(lV:getStatus()).to.equal(a.Status.Started)
expect(fS[1]).to.equal(1)
expect(fS[2]).to.equal(1)
expect(fS[3]).to.equal(1)
table.remove(pG, 1)()
expect(lV:getStatus()).to.equal(a.Status.Resolved)
expect(type(lV._values[1])).to.equal'table'
expect(type(lV._values[2])).to.equal'nil'
local Rn = lV._values[1]
expect(Rn[1]).to.equal'FOO'
expect(Rn[2]).to.equal'BAR'
expect(Rn[3]).to.equal'BAZ'
end)
it([[should reject with the value if the predicate promise rejects]], function()
local aqK = a.each({1, 2, 3}, function()
return a.reject'foobar'
end)
expect(aqK:getStatus()).to.equal(a.Status.Rejected)
expect(aqK._values[1]).to.equal'foobar'
end)
it([[should allow Promises to be in the list and wait when it gets to them]], function()
local aqL
local aYb = a.new(function(aYc)
aqL = aYc
end)
local Ro = a.each({aYb}, function(aYd)
return aYd * 2
end)
expect(Ro:getStatus()).to.equal(a.Status.Started)
aqL(2)
expect(Ro:getStatus()).to.equal(a.Status.Resolved)
expect(Ro._values[1][1]).to.equal(4)
end)
it([[should reject with the value if a Promise from the list rejects]], function()
local aqM = false
local aqN = a.each({1, 2, a.reject'foobar'}, function(bkH)
aqM = true
return 'never'
end)
expect(aqN:getStatus()).to.equal(a.Status.Rejected)
expect(aqN._values[1]).to.equal'foobar'
expect(aqM).to.equal(false)
end)
it([[should reject immediately if there's a cancelled Promise in the list initially]], function()
local aqO = a.new(function() end)
aqO:cancel()
local aqP = false
local aqQ = a.each({1, 2, aqO}, function()
aqP = true
end)
expect(aqQ:getStatus()).to.equal(a.Status.Rejected)
expect(aqP).to.equal(false)
expect(aqQ._values[1].kind).to.equal(a.Error.Kind.AlreadyCancelled)
end)
it('should stop iteration if Promise.each is cancelled', function()
local pH = {}
local Rp = a.each({'foo', 'bar', 'baz'}, function(bkI, aqR)
pH[aqR] = (pH[aqR] or 0) + 1
return a.new(function() end)
end)
expect(Rp:getStatus()).to.equal(a.Status.Started)
expect(pH[1]).to.equal(1)
expect(pH[2]).to.never.be.ok()
Rp:cancel()
expect(Rp:getStatus()).to.equal(a.Status.Cancelled)
expect(pH[1]).to.equal(1)
expect(pH[2]).to.never.be.ok()
end)
it([[should cancel the Promise returned from the predicate if Promise.each is cancelled]], function()
local Rq
local aYe = a.each({'foo', 'bar', 'baz'}, function(bkJ, bkK)
Rq = a.new(function() end)
return Rq
end)
aYe:cancel()
expect(Rq:getStatus()).to.equal(a.Status.Cancelled)
end)
it([[should cancel Promises in the list if Promise.each is cancelled]], function()
local aqS = a.new(function() end)
local aYf = a.each({aqS}, function() end)
aYf:cancel()
expect(aqS:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.retry', function()
it('should retry N times', function()
local Rr = 0
local aqT = a.retry(function(aYg)
expect(aYg).to.equal'foo'
Rr = Rr + 1
if Rr == 5 then
return a.resolve'ok'
end
return a.reject'fail'
end, 5, 'foo')
expect(aqT:getStatus()).to.equal(a.Status.Resolved)
expect(aqT._values[1]).to.equal'ok'
end)
it('should reject if threshold is exceeded', function()
local aqU = a.retry(function()
return a.reject'fail'
end, 5)
expect(aqU:getStatus()).to.equal(a.Status.Rejected)
expect(aqU._values[1]).to.equal'fail'
end)
end)
describe('Promise.retryWithDelay', function()
it('should retry after a delay', function()
local pI = 0
local aqV = a.retryWithDelay(function(aYh)
expect(aYh).to.equal'foo'
pI = pI + 1
if pI == 3 then
return a.resolve'ok'
end
return a.reject'fail'
end, 3, 10, 'foo')
expect(pI).to.equal(1)
cx(11)
expect(pI).to.equal(2)
cx(11)
expect(pI).to.equal(3)
expect(aqV:getStatus()).to.equal(a.Status.Resolved)
expect(aqV._values[1]).to.equal'ok'
end)
end)
describe('Promise.fromEvent', function()
it('should convert a Promise into an event', function()
local aqW = Instance.new'BindableEvent'
local Rs = a.fromEvent(aqW.Event)
expect(Rs:getStatus()).to.equal(a.Status.Started)
aqW:Fire'foo'
expect(Rs:getStatus()).to.equal(a.Status.Resolved)
expect(Rs._values[1]).to.equal'foo'
end)
it('should convert a Promise into an event with the predicate', function()
local Rt = Instance.new'BindableEvent'
local CI = a.fromEvent(Rt.Event, function(aYi)
return aYi == 'foo'
end)
expect(CI:getStatus()).to.equal(a.Status.Started)
Rt:Fire'bar'
expect(CI:getStatus()).to.equal(a.Status.Started)
Rt:Fire'foo'
expect(CI:getStatus()).to.equal(a.Status.Resolved)
expect(CI._values[1]).to.equal'foo'
end)
end)
describe('Promise.is', function()
it('should work with current version', function()
local aYj = a.resolve(1)
expect(a.is(aYj)).to.equal(true)
end)
it('should work with any object with an andThen', function()
local aYk = {
andThen = function()
return 1
end
}
expect(a.is(aYk)).to.equal(true)
end)
it('should work with older promises', function()
local vl = {}
vl.prototype = {}
vl.__index = vl.prototype

function vl.prototype:andThen() end
local aYl = setmetatable({}, vl)
expect(a.is(aYl)).to.equal(true)
end)
end)
end
end)()
end,




[99] = function()
local bkL, aYm, aYn = g(99)
return (function(...)
return aYn(aYm.Parent.Parent['evaera_promise@4.0.0']['promise'])
end)()
end,




[100] = function()
local bkM, lW, lX = g(100)
return (function(...)
lX(lW.types)
return {
createMotion = lX(lW.createMotion),
config = lX(lW.config),
immediate = lX(lW.solvers.immediate),
linear = lX(lW.solvers.linear),
spring = lX(lW.solvers.spring),
tween = lX(lW.solvers.tween)
}
end)()
end,




[101] = function()
g(101)
return (function(...)
local aYo = {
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
return aYo
end)()
end,




[102] = function()
local bkN, jE, jF = g(102)
return (function(...)
local aYp, bkO, aYq, aYr, aYs, aYt, pJ, aYu, aYv = game:GetService'RunService', jF(jE.Parent.types), jF(jE.Parent.solvers.immediate), jF(jE.Parent.solvers.linear), jF(jE.Parent.solvers.spring), jF(jE.Parent.solvers.tween), jF(jE.Parent.utils.intermediate), jF(jE.Parent.utils.assign), jF(jE.Parent.utils.merge)
local aYw = {heartbeat = aYp.Heartbeat, start = false}

local function aYx(aqX, aYy)
local aqY, aqZ, cU, CJ, CK, CL, vm, CM, vn, Ru = aYv(aYw, aYy or {}), typeof(aqX), {}, {}, {}, {}, 1, false
for aYz, aYA in pJ.to(aqX) do
cU[aYz] = {value = aYA, complete = true}
end

local function CN()
if vn then
vn:Disconnect()
vn = nil
end
end

local function aYB(aYC)
if vn then
return CN
end
vn = aqY.heartbeat:Connect(function(aYD)
aYC:step(aYD)
end)
return CN
end

local function aYE()
local ara = {}
for aYF, aYG in cU do
ara[aYF] = aYG.value
end
return pJ.from(ara, aqZ)
end

local function aYH()
local arb = {}
for aYI, aYJ in cU do
arb[aYI] = aYJ.velocity or 0
end
return pJ.from(arb, aqZ)
end

local function aYK(bkP, aYL)
local aYM = pJ.to(aYL)
for aYN, arc in cU do
local ard = aYM[aYN]
if ard then
arc.value = ard
arc.complete = false
end
end
end

local function aYO(bkQ, aYP)
for aYQ, are in cU do
local arf = aYP[aYQ]
if arf then
are.complete = false
aYu(are, arf)
end
end
end

local function aYR(bkR, Rv)
if type(Rv) == 'number' then
for _, Rw in cU do
if not Rw.velocity then
continue
end
Rw.complete = false
Rw.velocity += Rv
end
return
end
local aYS = pJ.to(Rv)
for aYT, aYU in aYS do
local CO = cU[aYT]
if not CO or not CO.velocity then
continue
end
CO.complete = false
CO.velocity += aYU
end
end

local function aYV(bkS, aYW)
local aYX = pJ.to(aYW)
for aYY, aYZ in aYX do
local CP = cU[aYY]
if not CP or not CP.velocity then
continue
end
CP.complete = false
CP.velocity = aYZ
end
end

local function aZa(bkT, CQ)
if type(CQ) == 'function' then
for arg, vo in cU do
if vo.destructor then
vo.destructor()
vo.destructor = nil
end
vo.complete = false
if CQ(arg, vo, 0) ~= false then
CJ[arg] = CQ
end
end
return
end
for Rx, arh in CQ do
local pK = cU[Rx]
if not pK then
continue
end
if pK.destructor then
pK.destructor()
pK.destructor = nil
end
pK.complete = false
if arh(Rx, pK, 0) ~= false then
CJ[Rx] = arh
end
end
end

local function aZb(aZc, aZd)
aZc:to(aYq(aZd))
end

local function aZe(aZf, aZg, aZh)
aZf:to(aYr(aZg, aZh))
end

local function aZi(aZj, aZk, aZl)
aZj:to(aYs(aZk, aZl))
end

local function aZm(aZn, aZo, aZp)
aZn:to(aYt(aZo, aZp))
end

local function aZq(ari, arj)
for ark, aZr in CJ do
local Ry = cU[ark]
if Ry and not Ry.complete then
aZr(ark, Ry, arj)
end
end
local pL, Rz = ari:get(), ari:isComplete()
if not Rz or not CM or Ru ~= pL then
for _, aZs in CK do
task.spawn(aZs, pL, arj)
end
end
if Rz and (not CM or Ru ~= pL) then
for _, aZt in CL do
task.spawn(aZt, pL)
end
end
CM = Rz
Ru = pL
return pL
end

local function aZu()
for _, aZv in cU do
if not aZv.complete then
return false
end
end
return true
end

local function aZw(bkU, aZx)
local arl = vm
vm += 1
CL[arl] = aZx
return function()
CL[arl] = nil
end
end

local function aZy(bkV, aZz)
local arm = vm
vm += 1
CK[arm] = aZz
return function()
CK[arm] = nil
end
end

local function aZA()
CM = false
vm = 1
CN()
table.clear(CK)
table.clear(CL)
table.clear(CJ)
for _, RA in cU do
if RA.destructor then
RA.destructor()
RA.destructor = nil
end
end
end
local arn = {
state = cU,
start = aYB,
stop = CN,
get = aYE,
set = aYK,
getVelocity = aYH,
setVelocity = aYV,
impulse = aYR,
patch = aYO,
to = aZa,
immediate = aZb,
linear = aZe,
spring = aZi,
tween = aZm,
step = aZq,
isComplete = aZu,
onComplete = aZw,
onStep = aZy,
destroy = aZA
}
if aqY.start then
arn:start()
end
return arn
end
return aYx
end)()
end,




[103] = function()
local bkW, CR, CS = g(103)
return (function(...)
return function()
local bkX, cy, bW, pM = CS(CR.Parent.types), CS(CR.Parent.createMotion), CS(CR.Parent.solvers.linear), CS(CR.Parent.utils.spy)
it('should return a Motion', function()
local ch = cy(0)
expect(ch).to.be.ok()
expect(ch.state).to.be.a'table'
expect(ch.start).to.be.a'function'
expect(ch.stop).to.be.a'function'
expect(ch.get).to.be.a'function'
expect(ch.set).to.be.a'function'
expect(ch.getVelocity).to.be.a'function'
expect(ch.setVelocity).to.be.a'function'
expect(ch.patch).to.be.a'function'
expect(ch.impulse).to.be.a'function'
expect(ch.to).to.be.a'function'
expect(ch.step).to.be.a'function'
expect(ch.isComplete).to.be.a'function'
expect(ch.onComplete).to.be.a'function'
expect(ch.onStep).to.be.a'function'
expect(ch.destroy).to.be.a'function'
end)
it('should animate a number', function()
local lY = cy(0)
lY:to(bW(1, {speed = 1}))
lY:step(0.5)
expect(lY:get()).to.equal(0.5)
expect(lY:isComplete()).to.equal(false)
lY:step(0.5)
expect(lY:get()).to.equal(1)
expect(lY:isComplete()).to.equal(true)
end)
it('should animate a vector', function()
local lZ = cy(Vector3.new())
lZ:to(bW(Vector3.new(0.5, 0.75, 1), {speed = 1}))
lZ:step(0.5)
expect(lZ:get()).to.equal(Vector3.new(0.5, 0.5, 0.5))
expect(lZ:isComplete()).to.equal(false)
lZ:step(0.5)
expect(lZ:get()).to.equal(Vector3.new(0.5, 0.75, 1))
expect(lZ:isComplete()).to.equal(true)
end)
it('should animate an array', function()
local hy = cy {0, 0, 0}
hy:to(bW({0.5, 0.75, 1}, {speed = 1}))
hy:step(0.5)
expect(hy:get()[1]).to.equal(0.5)
expect(hy:get()[2]).to.equal(0.5)
expect(hy:get()[3]).to.equal(0.5)
hy:step(0.5)
expect(hy:get()[1]).to.equal(0.5)
expect(hy:get()[2]).to.equal(0.75)
expect(hy:get()[3]).to.equal(1)
end)
describe("when calling 'step'", function()
it('should call onStep', function()
local ma, fg = cy(0), pM()
ma:onStep(fg.handle)
ma:to(bW(1, {speed = 1}))
ma:step(0.5)
expect(fg.calls).to.equal(1)
expect(fg.arguments[1][1]).to.equal(0.5)
expect(fg.arguments[1][2]).to.equal(0.5)
ma:step(0.5)
expect(fg.calls).to.equal(2)
expect(fg.arguments[2][1]).to.equal(1)
expect(fg.arguments[2][2]).to.equal(0.5)
ma:step(0.5)
expect(fg.calls).to.equal(2)
ma:to(bW(0, {speed = 1}))
ma:step(0.5)
expect(fg.calls).to.equal(3)
expect(fg.arguments[3][1]).to.equal(0.5)
expect(fg.arguments[3][2]).to.equal(0.5)
end)
it('should call onComplete', function()
local mb, mc = cy(0), pM()
mb:onComplete(mc.handle)
mb:to(bW(1, {speed = 1}))
mb:step(0.5)
expect(mc.calls).to.equal(0)
mb:step(0.5)
expect(mc.calls).to.equal(1)
expect(mc.arguments[1][1]).to.equal(1)
mb:step(0.5)
expect(mc.calls).to.equal(1)
mb:to(bW(0, {speed = 1}))
mb:step(1)
expect(mc.calls).to.equal(2)
expect(mc.arguments[2][1]).to.equal(0)
end)
it('should not run completed solvers', function()
local pN, RB, RC = cy {a = 0, b = 0}, pM(), pM()
pN:to {
a = RB.handle,
b = function(aZB, RD, aZC)
RC.handle(aZB, RD, aZC)
RD.value = 1
RD.complete = true
end
}
expect(pN.state.a.complete).to.equal(false)
expect(pN.state.b.complete).to.equal(true)
expect(RB.calls).to.equal(1)
expect(RC.calls).to.equal(1)
pN:step(1)
expect(pN.state.a.complete).to.equal(false)
expect(pN.state.b.complete).to.equal(true)
expect(RB.calls).to.equal(2)
expect(RC.calls).to.equal(1)
end)
end)
describe("when calling 'to'", function()
it('should destroy the old solver', function()
local RE, RF = cy(0), pM()
RE:to(function(bkY, aZD)
aZD.destructor = RF.handle
end)
RE:step(1)
expect(RF.calls).to.equal(0)
RE:to(bW(1))
expect(RF.calls).to.equal(1)
end)
it('should accept solvers per key', function()
local dF = cy {a = 0, b = 0}
dF:to {a = bW(1, {speed = 1}), b = bW(1, {speed = 0.5})}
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
local aZE, vp = cy(0), pM()
aZE:to(vp.handle)
expect(vp.calls).to.equal(1)
expect(vp.arguments[1][1]).to.equal(1)
expect(vp.arguments[1][2]).to.be.a'table'
expect(vp.arguments[1][3]).to.equal(0)
end)
it('should accept complex solvers', function()
local fT = cy {a = 0, b = 0}
fT:to(bW({a = 1}, {speed = 1}))
fT:to(bW({b = 1}, {speed = 1}))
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
local CT, aro = {}

local function aZF(bkZ, arp)
table.insert(CT, arp)

local function aZG()
table.remove(CT, table.find(CT, arp) or -1)
end
return {Disconnect = aZG}
end

local function arq(aZH)
for _, aZI in CT do
aZI(aZH)
end
end
aro = {Connect = aZF}
local vq = cy(0, {heartbeat = aro, start = true})
vq:to(bW(1, {speed = 1}))
arq(0.5)
expect(vq:get()).to.equal(0.5)
expect(vq:isComplete()).to.equal(false)
arq(0.5)
expect(vq:get()).to.equal(1)
expect(vq:isComplete()).to.equal(true)
end)
end)
describe('patching state', function()
it('should set a value', function()
local jG = cy {a = 0, b = 0}
jG:to {a = bW(1, {speed = 1}), b = bW(1, {speed = 0.5})}
jG:step(0.5)
expect(jG:get().a).to.equal(0.5)
expect(jG:get().b).to.equal(0.25)
jG:set {a = 2}
jG:step(0.5)
expect(jG:get().a).to.equal(1.5)
expect(jG:get().b).to.equal(0.5)
end)
it('should flag as incomplete', function()
local md = cy {a = 0, b = 0}
md:to {a = bW(1, {speed = 1}), b = bW(1, {speed = 1})}
md:step(1)
expect(md:isComplete()).to.equal(true)
md:set {a = 2}
expect(md:isComplete()).to.equal(false)
md:step(1)
expect(md:isComplete()).to.equal(true)
end)
it('should patch the state', function()
local RG = cy {a = 0, b = 0}
RG:patch {a = {value = 1}}
expect(RG:get().a).to.equal(1)
expect(RG:get().b).to.equal(0)
end)
end)
end
end)()
end,




[105] = function()
local bla, arr, ars = g(105)
return (function(...)
local blb, art = ars(arr.Parent.Parent.types), ars(arr.Parent.Parent.utils.intermediate)

local function aZJ(aZK)
local aZL = art.to(aZK)
return function(aZM, aru)
local arv = art.index(aZL, aZM)
if not arv then
return false
end
aru.value = arv
aru.complete = true
end
end
return aZJ
end)()
end,




[106] = function()
local blc, arw, arx = g(106)
return (function(...)
return function()
local CU, vr = arx(arw.Parent.Parent.createMotion), arx(arw.Parent.immediate)
it('should set a value', function()
local pO = CU {x = 0, y = 0}
pO:to(vr {x = 1, y = 1})
pO:step(1)
expect(pO:get()).to.be.ok()
expect(pO:get().x).to.equal(1)
expect(pO:get().y).to.equal(1)
expect(pO:isComplete()).to.equal(true)
end)
it('should set multiple values', function()
local es = CU {x = 0, y = 0}
es:to {x = vr(1), y = vr(1)}
es:step(1)
expect(es:get()).to.be.ok()
expect(es:get().x).to.equal(1)
expect(es:get().y).to.equal(1)
expect(es:isComplete()).to.equal(true)
es:to {x = vr(2), y = vr(2)}
es:step(1)
expect(es:get()).to.be.ok()
expect(es:get().x).to.equal(2)
expect(es:get().y).to.equal(2)
expect(es:isComplete()).to.equal(true)
end)
it('should wake spring after last completion', function()
local hz = CU(0)
hz:linear(1, {speed = 1})
hz:step(1)
expect(hz:isComplete()).to.equal(true)
local RH, RI = 0, 0
hz:onStep(function()
RH += 1
end)
hz:onComplete(function()
RI += 1
end)
hz:immediate(0)
hz:step(1)
expect(hz:isComplete()).to.equal(true)
expect(RH).to.equal(1)
expect(RI).to.equal(1)
hz:step(1)
expect(RH).to.equal(1)
expect(RI).to.equal(1)
end)
it('should trigger events', function()
local pP, RJ, RK = CU(0), 0, 0
pP:onStep(function()
RJ += 1
end)
pP:onComplete(function()
RK += 1
end)
pP:immediate(0)
pP:step(1)
expect(pP:isComplete()).to.equal(true)
expect(RJ).to.equal(1)
expect(RK).to.equal(1)
pP:step(1)
expect(RJ).to.equal(1)
expect(RK).to.equal(1)
end)
end
end)()
end,




[107] = function()
local bld, RL, RM = g(107)
return (function(...)
local ble, aZN, ary = RM(RL.Parent.Parent.types), RM(RL.Parent.Parent.config), RM(RL.Parent.Parent.utils.intermediate)

local function aZO(RN)
local aZP = (type(RN) == 'table' and {(RN.speed)} or {RN})[1]
return {speed = aZP or aZN.linear.default.speed}
end

local function aZQ(aZR, aZS)
local aZT, aZU = aZO(aZS), ary.to(aZR)
return function(aZV, me, aZW)
local CV = ary.index(aZU, aZV)
if not CV then
return false
end
local RO = aZT.speed * aZW * math.sign(CV - me.value)
if math.abs(RO) >= math.abs(CV - me.value) then
me.complete = true
me.value = CV
me.velocity = 0
else
me.value += RO
me.velocity = RO
end
end
end
return aZQ
end)()
end,




[108] = function()
local blf, arz, arA = g(108)
return (function(...)
return function()
local RP, vs = arA(arz.Parent.Parent.createMotion), arA(arz.Parent.linear)
it('should animate a value', function()
local mf = RP(0)
mf:to(vs(1, {speed = 1}))
mf:step(0.5)
expect(mf:get()).to.equal(0.5)
expect(mf:isComplete()).to.equal(false)
mf:step(0.5)
expect(mf:get()).to.equal(1)
expect(mf:isComplete()).to.equal(true)
end)
it('should animate multiple values', function()
local ay = RP {x = 0, y = 0}
ay:to(vs({x = 1, y = 1}, {speed = 1}))
ay:step(0.5)
expect(ay:get()).to.be.ok()
expect(ay:get().x).to.equal(0.5)
expect(ay:get().y).to.equal(0.5)
expect(ay:isComplete()).to.equal(false)
ay:step(0.5)
expect(ay:get()).to.be.ok()
expect(ay:get().x).to.equal(1)
expect(ay:get().y).to.equal(1)
expect(ay:isComplete()).to.equal(true)
ay:to {x = vs(2, {speed = 1}), y = vs(2, {speed = 0.5})}
ay:step(0.5)
expect(ay:get()).to.be.ok()
expect(ay:get().x).to.equal(1.5)
expect(ay:get().y).to.equal(1.25)
expect(ay:isComplete()).to.equal(false)
ay:step(0.5)
expect(ay:get()).to.be.ok()
expect(ay:get().x).to.equal(2)
expect(ay:get().y).to.equal(1.5)
expect(ay:isComplete()).to.equal(false)
ay:step(1)
expect(ay:get()).to.be.ok()
expect(ay:get().x).to.equal(2)
expect(ay:get().y).to.equal(2)
expect(ay:isComplete()).to.equal(true)
end)
it('should complete if overshooting', function()
local CW = RP(0)
CW:to(vs(1, {speed = 1}))
CW:step(1000)
expect(CW:get()).to.equal(1)
expect(CW:isComplete()).to.equal(true)
end)
end
end)()
end,




[109] = function()
local blg, RQ, RR = g(109)
return (function(...)
local blh, arB, arC, RS, aZX = RR(RQ.Parent.Parent.types), RR(RQ.Parent.Parent.config), RR(RQ.Parent.Parent.utils.intermediate), 1, 100

local function aZY(et)
local RT, arD, arE = et.mass or 1, et.tension or arB.spring.default.tension, et.friction or arB.spring.default.friction
if et.frequency or et.damping then
local arF, aZZ = et.frequency or 0.5, et.damping or 1
arD = (2 * math.pi / arF) ^ 2 * RT
arE = (4 * math.pi * aZZ * RT) / arF
end
return {
mass = RT,
tension = arD,
friction = arE,
position = et.position,
velocity = et.velocity,
impulse = et.impulse,
restingVelocity = et.restingVelocity or 0.001,
restingPosition = et.restingPosition or 0.0001
}
end

local function baa(bab, bac)
local jH, bad, arG = aZY(bac or {}), arC.to(bab), true
return function(bae, fh, baf)
local CX = arC.index(bad, bae)
if not CX then
return false
end
if arG then
arG = false
fh.value = (jH.position or fh.value or 0)
fh.velocity = (jH.velocity or fh.velocity or 0) + (jH.impulse or 0)
end
local CY, vt, bag = fh.value, fh.velocity or 0, math.min(math.ceil((baf * 1000) / RS), aZX)
for bli = 1, bag do
local bah, bai = -jH.tension * 0.000001 * (CY - CX), -jH.friction * 0.001 * vt
local baj = (bah + bai) / jH.mass
vt += baj * RS
CY += vt * RS
end
if math.abs(vt) < jH.restingVelocity and math.abs(CY - CX) < jH.restingPosition then
fh.complete = true
fh.value = CX
fh.velocity = 0
else
fh.value = CY
fh.velocity = vt
end
end
end
return baa
end)()
end,




[110] = function()
local blj, RU, RV = g(110)
return (function(...)
return function()
local RW, fU, cV, fV = RV(RU.Parent.Parent.createMotion), RV(RU.Parent.Parent.utils.snapshot), RV(RU.Parent.spring), {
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
local arH = fU.testSnapshot(cV(1), fV.default)
expect(arH:get()).to.equal(1)
expect(arH:isComplete()).to.equal(true)
end)
it('should accept damping ratio', function()
local pQ
pQ = fU.testSnapshot(cV(1, {damping = 0.75}), fV.underdamped)
expect(pQ:isComplete()).to.equal(true)
pQ = fU.testSnapshot(cV(1, {damping = 1}), fV.critical)
expect(pQ:isComplete()).to.equal(true)
pQ = fU.testSnapshot(cV(1, {damping = 1.3}), fV.overdamped)
expect(pQ:isComplete()).to.equal(false)
end)
it('should accept tension', function()
local CZ
CZ = fU.testSnapshot(cV(1, {tension = 200}), fV.tension_200)
expect(CZ:isComplete()).to.equal(true)
CZ = fU.testSnapshot(cV(1, {tension = 300}), fV.tension_300)
expect(CZ:isComplete()).to.equal(true)
end)
it('should accept mass', function()
local Da
Da = fU.testSnapshot(cV(1, {mass = 0.5}), fV.mass_half)
expect(Da:isComplete()).to.equal(true)
Da = fU.testSnapshot(cV(1, {mass = 2}), fV.mass_2)
expect(Da:isComplete()).to.equal(true)
end)
it('should accept friction', function()
local Db
Db = fU.testSnapshot(cV(1, {friction = 20}), fV.friction_20)
expect(Db:isComplete()).to.equal(true)
Db = fU.testSnapshot(cV(1, {friction = 30}), fV.friction_30)
expect(Db:isComplete()).to.equal(true)
end)
describe('when passed initial values', function()
it('should accept position', function()
local arI = RW(0)
arI:to(cV(1, {position = 0.5}))
expect(arI:get()).to.equal(0.5)
end)
it('should accept velocity', function()
local Dc = RW(0)
Dc:to(cV(1, {velocity = 1000}))
expect(Dc.state[1].velocity).to.equal(1000)
Dc:step(0.1)
expect(Dc:get() > 1).to.equal(true)
end)
it('should apply impulse', function()
local RX = RW(0)
RX:to(cV(1, {impulse = 1}))
RX:to(cV(1, {impulse = 1}))
expect(RX.state[1].velocity).to.equal(2)
end)
end)
end
end)()
end,




[111] = function()
local blk, Dd, De = g(111)
return (function(...)
local bak, bll, bal, arJ, bam = game:GetService'TweenService', De(Dd.Parent.Parent.types), De(Dd.Parent.Parent.config), De(Dd.Parent.Parent.utils.intermediate), De(Dd.Parent.Parent.utils.merge)

local function ban(bao, bap, pR)
local baq, RY = TweenInfo.new(pR.time, pR.style, pR.direction, pR.repeatCount, pR.reverses, pR.delayTime), Instance.new'NumberValue'
local bar = bak:Create(RY, baq, {Value = bap})
RY.Value = bao
return {value = RY, tween = bar, complete = false}
end

local function bas(bat, bau)
local bav, baw, RZ = bam(bal.tween.default, bau or {}), arJ.to(bat), {}
return function(Df, mg)
local Sa = arJ.index(baw, Df)
if not Sa then
return false
end
if not mg.destructor then
local jI = ban(mg.value, Sa, bav)
RZ[Df] = jI
jI.tween.Completed:Connect(function()
jI.complete = true
jI.value:Destroy()
jI.tween:Destroy()
end)
jI.tween:Play()

function mg.destructor()
jI.tween:Destroy()
jI.value:Destroy()
RZ[Df] = nil
end
end
local Sb = RZ[Df]
if not Sb then
mg.complete = true
elseif Sb.complete then
mg.complete = true
mg.value = Sa
else
mg.value = Sb.value.Value
end
end
end
return bas
end)()
end,




[112] = function()
local blm, arK, arL = g(112)
return (function(...)
return function()
local arM, Dg = arL(arK.Parent.Parent.createMotion), arL(arK.Parent.tween)
it('should animate a value', function()
local vu = arM(0)
vu:to(Dg(1, {time = 0.01}))
vu:step(0)
expect(vu:get()).to.equal(0)
task.wait(0.05)
vu:step(0)
expect(vu:get()).to.equal(1)
end)
it('should animate multiple values', function()
local bb = arM {x = 0, y = 0}
bb:to(Dg({x = 1, y = 2}, {time = 0.01}))
bb:step(0)
expect(bb:get()).to.be.ok()
expect(bb:get().x).to.equal(0)
expect(bb:get().y).to.equal(0)
task.wait(0.05)
bb:step(0)
expect(bb:get()).to.be.ok()
expect(bb:get().x).to.equal(1)
expect(bb:get().y).to.equal(2)
bb:to {x = Dg(2, {time = 0.01}), y = Dg(3, {time = 0.1})}
bb:step(0)
expect(bb:get()).to.be.ok()
expect(bb:get().x).to.equal(1)
expect(bb:get().y).to.equal(2)
task.wait(0.05)
bb:step(0)
expect(bb:get()).to.be.ok()
expect(bb:get().x).to.equal(2)
expect(bb:get().y).to.never.equal(3)
task.wait(0.05)
bb:step(0)
expect(bb:get()).to.be.ok()
expect(bb:get().x).to.equal(2)
expect(bb:get().y).to.equal(3)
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
local function bax(Dh, ...)
assert(type(Dh) == 'table', `Expected a table for first argument, got ${type(Dh)}`)
for bay = 1, select('#', ...) do
local baz = select(bay, ...)
for baA, baB in baz do
Dh[baA] = baB
end
end
return Dh
end
return bax
end)()
end,




[116] = function()
g(116)
return (function(...)
local Di = {
number = {
to = function(baC)
return {baC}
end,
from = function(baD)
return baD[1]
end
},
table = {
to = function(baE)
return baE
end,
from = function(baF)
return baF
end
},
UDim2 = {
to = function(Dj)
return {Dj.X.Scale, Dj.X.Offset, Dj.Y.Scale, Dj.Y.Offset}
end,
from = function(Dk)
return UDim2.new(Dk[1], math.round(Dk[2]), Dk[3], math.round(Dk[4]))
end
},
UDim = {
to = function(arN)
return {arN.Scale, arN.Offset}
end,
from = function(arO)
return UDim.new(arO[1], math.round(arO[2]))
end
},
Vector2 = {
to = function(arP)
return {arP.X, arP.Y}
end,
from = function(baG)
return Vector2.new(table.unpack(baG, 1, 2))
end
},
Vector3 = {
to = function(Sc)
return {Sc.X, Sc.Y, Sc.Z}
end,
from = function(baH)
return Vector3.new(table.unpack(baH, 1, 3))
end
},
Color3 = {
to = function(Sd)
return {Sd.R, Sd.G, Sd.B}
end,
from = function(Se)
return Color3.new(math.clamp(Se[1], 0, 1), math.clamp(Se[2], 0, 1), math.clamp(Se[3], 0, 1))
end
},
CFrame = {
to = function(baI)
return {baI:GetComponents()}
end,
from = function(baJ)
return CFrame.new(table.unpack(baJ))
end
}
}

local function baK(Sf)
local Sg = typeof(Sf)
if Di[Sg] then
return Di[Sg].to(Sf)
else
error(`Ripple received an unsupported value '{Sf}' of type '{Sg}'`)
end
end

local function baL(arQ, Sh)
if Di[Sh] then
return Di[Sh].from(arQ)
else
error(`Ripple received an unsupported value '{arQ}' of type '{Sh}'`)
end
end

local function baM(arR, baN)
return arR[baN] or arR[1]
end
return {to = baK, from = baL, index = baM}
end)()
end,




[117] = function()
g(117)
return (function(...)
local function baO(baP, baQ)
local arS = table.clone(baP)
for baR, baS in pairs(baQ) do
arS[baR] = baS
end
return arS
end
return baO
end)()
end,




[118] = function()
local bln, arT, arU = g(118)
return (function(...)
local baT, blo, baU, baV, baW = game:GetService'HttpService', arU(arT.Parent.Parent.types), arU(arT.Parent.Parent.createMotion), 0.1, 20

local function arV(baX, baY)
local arW, Si = {}, baU(0)
Si:to(baX)
for blp = 1, baY or baW do
local jJ = Si:step(baV)
jJ = (jJ < 1 and {(math.floor(jJ * 100) / 100)} or {((jJ > 1 and {(math.ceil(jJ * 100) / 100)} or {jJ})[1])})[1]
table.insert(arW, jJ)
if jJ == 1 then
break
end
end
return baT:JSONEncode(arW), Si
end

local function baZ(bba, Sj)
local bbb = select(2, string.gsub(Sj, ',', ',')) + 1
local arX, bbc = arV(bba, bbb)
if arX ~= Sj then
error(`Snapshot does not match expected value.\n\nExpected:\n{Sj}\n\nActual:\n{arX}`, 2)
end
return bbc
end
return {createSnapshot = arV, testSnapshot = baZ}
end)()
end,




[119] = function()
g(119)
return (function(...)
local function bbd()
local vv

local function bbe(...)
vv.calls += 1
vv.arguments[vv.calls] = {...}
end
vv = {calls = 0, arguments = {}, handle = bbe}
return vv
end
return bbd
end)()
end,




[121] = function()
local blq, arY, arZ = g(121)
return (function(...)
local Sk
do
Sk = false
local Sl, asa = Instance.new'BindableEvent', false
Sl.Event:Connect(function()
asa = true
end)
Sl:Fire()
Sl:Destroy()
if asa == false then
Sk = true
end
end
local bbf = Sk and arZ(arY.Deferred) or arZ(arY.Immediate)
return bbf
end)()
end,




[122] = function()
g(122)
return (function(...)
local ci = {}
ci.__index = ci
local mh = {}
mh.__index = mh

function ci.new()
return setmetatable({_active = true, _head = nil}, ci)
end

function ci.Is(asb)
return typeof(asb) == 'table' and getmetatable(asb) == ci
end

function ci:IsActive()
return self._active == true
end

function ci:Connect(asc)
assert(typeof(asc) == 'function', 'Must be function')
if self._active ~= true then
return setmetatable({Connected = false, _node = nil}, mh)
end
local Sm = self._head
local Dl = {_signal = self, _connection = nil, _handler = asc, _next = Sm, _prev = nil}
if Sm ~= nil then
Sm._prev = Dl
end
self._head = Dl
local asd = setmetatable({Connected = true, _node = Dl}, mh)
Dl._connection = asd
return asd
end

function ci:Once(ase)
assert(typeof(ase) == 'function', 'Must be function')
local vw
vw = self:Connect(function(...)
if vw == nil then
return
end
vw:Disconnect()
vw = nil
ase(...)
end)
return vw
end
ci.ConnectOnce = ci.Once

function ci:Wait()
local Sn
do
Sn = coroutine.running()
local Dm
Dm = self:Connect(function(...)
if Dm == nil then
return
end
Dm:Disconnect()
Dm = nil
if coroutine.status(Sn) == 'suspended' then
task.spawn(Sn, ...)
end
end)
end
return coroutine.yield()
end

function ci:Fire(...)
local Dn = self._head
while Dn ~= nil do
task.defer(Dn._handler, ...)
Dn = Dn._next
end
end

function ci:DisconnectAll()
local vx = self._head
while vx ~= nil do
local So = vx._connection
if So ~= nil then
So.Connected = false
So._node = nil
vx._connection = nil
end
vx = vx._next
end
self._head = nil
end

function ci:Destroy()
if self._active ~= true then
return
end
self:DisconnectAll()
self._active = false
end

function mh:Disconnect()
if self.Connected ~= true then
return
end
self.Connected = false
local Do = self._node
local Sp, Dp = Do._prev, Do._next
if Dp ~= nil then
Dp._prev = Sp
end
if Sp ~= nil then
Sp._next = Dp
else
Do._signal._head = Dp
end
Do._connection = nil
self._node = nil
end
mh.Destroy = mh.Disconnect
return ci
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
local Sq = {}
Sq.__index = Sq

function eu.new()
return {}
end

function eu.Is(blr)
return true
end

function eu:IsActive()
return true
end

function eu:Connect(bls) end

function eu:Once(blt) end

function eu:Wait() end

function eu:Fire(...) end

function eu:DisconnectAll() end

function eu:Destroy() end

function Sq:Disconnect() end
local Sr = {}

function Sr.new()
return eu.new()
end

function Sr.Is(blu)
return true
end
return Sr
end)()
end,




[124] = function()
local blv, bbg, bbh = g(124)
return (function(...)
local bbi, hA = bbh(bbg.Parent.Deferred), {}
do
for bbj, bbk in pairs(bbi) do
hA[bbj] = bbk
end
hA.__index = hA
end
local pS

local function bbl(bbm, ...)
local bbn = pS
pS = nil
bbm(...)
pS = bbn
end

local function bbo()
pS = coroutine.running()
while true do
bbl(coroutine.yield())
end
end

function hA.new()
return setmetatable({_active = true, _head = nil}, hA)
end

function hA.Is(asf)
return typeof(asf) == 'table' and getmetatable(asf) == hA
end

function hA:Fire(...)
local vy = self._head
while vy ~= nil do
if vy._connection ~= nil then
if pS == nil then
task.spawn(bbo)
end
task.spawn(pS, vy._handler, ...)
end
vy = vy._next
end
end
return hA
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
local blw, pT, pU = g(128)
return (function(...)
local bbp = {
SingleMotor = pU(pT.SingleMotor),
GroupMotor = pU(pT.GroupMotor),
Instant = pU(pT.Instant),
Linear = pU(pT.Linear),
Spring = pU(pT.Spring),
isMotor = pU(pT.isMotor)
}
return bbp
end)()
end,




[129] = function()
local blx, bbq, bbr = g(129)
return (function(...)
local bbs, Ss, St, cj = game:GetService'RunService', bbr(bbq.Parent.Signal), function() end, {}
cj.__index = cj

function cj.new()
return setmetatable({_onStep = Ss.new(), _onStart = Ss.new(), _onComplete = Ss.new()}, cj)
end

function cj:onStep(bbt)
return self._onStep:connect(bbt)
end

function cj:onStart(bbu)
return self._onStart:connect(bbu)
end

function cj:onComplete(bbv)
return self._onComplete:connect(bbv)
end

function cj:start()
if not self._connection then
self._connection = bbs.RenderStepped:Connect(function(bbw)
self:step(bbw)
end)
end
end

function cj:stop()
if self._connection then
self._connection:Disconnect()
self._connection = nil
end
end
cj.destroy = cj.stop
cj.step = St
cj.getValue = St
cj.setGoal = St

function cj:__tostring()
return 'Motor'
end
return cj
end)()
end,




[130] = function()
local bly, bbx, bby = g(130)
return (function(...)
return function()
local asg, ash = game:GetService'RunService', bby(bbx.Parent.BaseMotor)
describe('connection management', function()
local Dq = ash.new()
it('should hook up connections on :start()', function()
Dq:start()
expect(typeof(Dq._connection)).to.equal'RBXScriptConnection'
end)
it('should remove connections on :stop() or :destroy()', function()
Dq:stop()
expect(Dq._connection).to.equal(nil)
end)
end)
it('should call :step() with deltaTime', function()
local Su, Sv = (ash.new())

function Su:step(...)
Sv = {...}
Su:stop()
end
Su:start()
local bbz = asg.RenderStepped:Wait()
asg.RenderStepped:Wait()
expect(Sv).to.be.ok()
expect(Sv[1]).to.equal(bbz)
end)
end
end)()
end,




[131] = function()
local blz, Sw, Sx = g(131)
return (function(...)
local asi, bbA, bbB = Sx(Sw.Parent.BaseMotor), Sx(Sw.Parent.SingleMotor), Sx(Sw.Parent.isMotor)
local fW = setmetatable({}, asi)
fW.__index = fW

local function bbC(pV)
if bbB(pV) then
return pV
end
local Sy = typeof(pV)
if Sy == 'number' then
return bbA.new(pV, false)
elseif Sy == 'table' then
return fW.new(pV, false)
end
error(('Unable to convert %q to motor; type %s is unsupported'):format(pV, Sy), 2)
end

function fW.new(Dr, asj)
assert(Dr, 'Missing argument #1: initialValues')
assert(typeof(Dr) == 'table', 'initialValues must be a table!')
assert(not Dr.step, [[initialValues contains disallowed property "step". Did you mean to put a table of values here?]])
local pW = setmetatable(asi.new(), fW)
if asj ~= nil then
pW._useImplicitConnections = asj
else
pW._useImplicitConnections = true
end
pW._complete = true
pW._motors = {}
for bbD, bbE in pairs(Dr) do
pW._motors[bbD] = bbC(bbE)
end
return pW
end

function fW:step(bbF)
if self._complete then
return true
end
local Sz = true
for _, bbG in pairs(self._motors) do
local bbH = bbG:step(bbF)
if not bbH then
Sz = false
end
end
self._onStep:fire(self:getValue())
if Sz then
if self._useImplicitConnections then
self:stop()
end
self._complete = true
self._onComplete:fire()
end
return Sz
end

function fW:setGoal(ask)
assert(not ask.step, [[goals contains disallowed property "step". Did you mean to put a table of goals here?]])
self._complete = false
self._onStart:fire()
for asl, bbI in pairs(ask) do
local bbJ = assert(self._motors[asl], ('Unknown motor for key %s'):format(asl))
bbJ:setGoal(bbI)
end
if self._useImplicitConnections then
self:start()
end
end

function fW:getValue()
local asm = {}
for bbK, bbL in pairs(self._motors) do
asm[bbK] = bbL:getValue()
end
return asm
end

function fW:__tostring()
return 'Motor(Group)'
end
return fW
end)()
end,




[132] = function()
local blA, SA, SB = g(132)
return (function(...)
return function()
local vz, vA, bbM = SB(SA.Parent.GroupMotor), SB(SA.Parent.Instant), SB(SA.Parent.Spring)
it('should complete when all child motors are complete', function()
local mi = vz.new({A = 1, B = 2}, false)
expect(mi._complete).to.equal(true)
mi:setGoal {A = vA.new(3), B = bbM.new(4, {frequency = 7.5, dampingRatio = 1})}
expect(mi._complete).to.equal(false)
mi:step(1.6666666666666665E-2)
expect(mi._complete).to.equal(false)
for blB = 1, 30 do
mi:step(1.6666666666666665E-2)
end
expect(mi._complete).to.equal(true)
end)
it('should start when the goal is set', function()
local SC, Ds = vz.new({A = 0}, false), false
SC:onStart(function()
Ds = not Ds
end)
SC:setGoal {A = vA.new(1)}
expect(Ds).to.equal(true)
SC:setGoal {A = vA.new(1)}
expect(Ds).to.equal(false)
end)
it('should properly return all values', function()
local bbN = vz.new({A = 1, B = 2}, false)
local asn = bbN:getValue()
expect(asn.A).to.equal(1)
expect(asn.B).to.equal(2)
end)
it('should error when a goal is given to GroupMotor.new', function()
local bbO = pcall(function()
vz.new(vA.new(0))
end)
expect(bbO).to.equal(false)
end)
it([[should error when a single goal is provided to GroupMotor:step]], function()
local bbP = pcall(function()
vz.new {a = 1}:setGoal(vA.new(0))
end)
expect(bbP).to.equal(false)
end)
end
end)()
end,




[133] = function()
g(133)
return (function(...)
local pX = {}
pX.__index = pX

function pX.new(bbQ)
return setmetatable({_targetValue = bbQ}, pX)
end

function pX:step()
return {complete = true, value = self._targetValue}
end
return pX
end)()
end,




[134] = function()
local blC, bbR, bbS = g(134)
return (function(...)
return function()
local bbT = bbS(bbR.Parent.Instant)
it('should return a completed state with the provided value', function()
local bbU = bbT.new(1.23)
local aso = bbU:step(0.1, {value = 0, complete = false})
expect(aso.complete).to.equal(true)
expect(aso.value).to.equal(1.23)
end)
end
end)()
end,




[135] = function()
g(135)
return (function(...)
local pY = {}
pY.__index = pY

function pY.new(asp, SD)
assert(asp, 'Missing argument #1: targetValue')
SD = SD or {}
return setmetatable({_targetValue = asp, _velocity = SD.velocity or 1}, pY)
end

function pY:step(bbV, bbW)
local pZ, SE, asq = bbV.value, self._velocity, self._targetValue
local asr = bbW * SE
local ass = asr >= math.abs(asq - pZ)
pZ = pZ + asr * (asq > pZ and 1 or -1)
if ass then
pZ = self._targetValue
SE = 0
end
return {complete = ass, value = pZ, velocity = SE}
end
return pY
end)()
end,




[136] = function()
local blD, ast, asu = g(136)
return (function(...)
return function()
local SF, SG = asu(ast.Parent.SingleMotor), asu(ast.Parent.Linear)
describe('completed state', function()
local Dt, bbX = SF.new(0, false), SG.new(1, {velocity = 1})
Dt:setGoal(bbX)
for blE = 1, 60 do
Dt:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Dt._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Dt._state.value).to.equal(1)
end)
end)
describe('uncompleted state', function()
local SH, bbY = SF.new(0, false), SG.new(1, {velocity = 1})
SH:setGoal(bbY)
for blF = 1, 59 do
SH:step(1.6666666666666665E-2)
end
it('should be uncomplete', function()
expect(SH._state.complete).to.equal(false)
end)
end)
describe('negative velocity', function()
local Du, bbZ = SF.new(1, false), SG.new(0, {velocity = 1})
Du:setGoal(bbZ)
for blG = 1, 60 do
Du:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Du._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Du._state.value).to.equal(0)
end)
end)
end
end)()
end,




[137] = function()
g(137)
return (function(...)
local qa = {}
qa.__index = qa

function qa.new(bca, bcb)
return setmetatable({signal = bca, connected = true, _handler = bcb}, qa)
end

function qa:disconnect()
if self.connected then
self.connected = false
for bcc, bcd in pairs(self.signal._connections) do
if bcd == self then
table.remove(self.signal._connections, bcc)
return
end
end
end
end
local jK = {}
jK.__index = jK

function jK.new()
return setmetatable({_connections = {}, _threads = {}}, jK)
end

function jK:fire(...)
for _, bce in pairs(self._connections) do
bce._handler(...)
end
for _, bcf in pairs(self._threads) do
coroutine.resume(bcf, ...)
end
self._threads = {}
end

function jK:connect(bcg)
local asv = qa.new(self, bcg)
table.insert(self._connections, asv)
return asv
end

function jK:wait()
table.insert(self._threads, coroutine.running())
return coroutine.yield()
end
return jK
end)()
end,




[138] = function()
local blH, bch, bci = g(138)
return (function(...)
return function()
local SI = bci(bch.Parent.Signal)
it('should invoke all connections, instantly', function()
local SJ, asw, asx = (SI.new())
SJ:connect(function(bcj)
asw = bcj
end)
SJ:connect(function(bck)
asx = bck
end)
SJ:fire'hello'
expect(asw).to.equal'hello'
expect(asx).to.equal'hello'
end)
it('should return values when :wait() is called', function()
local asy = SI.new()
spawn(function()
asy:fire(123, 'hello')
end)
local bcl, bcm = asy:wait()
expect(bcl).to.equal(123)
expect(bcm).to.equal'hello'
end)
it('should properly handle disconnections', function()
local asz, asA = SI.new(), false
local bcn = asz:connect(function()
asA = true
end)
bcn:disconnect()
asz:fire()
expect(asA).to.equal(false)
end)
end
end)()
end,




[139] = function()
local blI, bco, bcp = g(139)
return (function(...)
local asB = bcp(bco.Parent.BaseMotor)
local hB = setmetatable({}, asB)
hB.__index = hB

function hB.new(SK, asC)
assert(SK, 'Missing argument #1: initialValue')
assert(typeof(SK) == 'number', 'initialValue must be a number!')
local vB = setmetatable(asB.new(), hB)
if asC ~= nil then
vB._useImplicitConnections = asC
else
vB._useImplicitConnections = true
end
vB._goal = nil
vB._state = {complete = true, value = SK}
return vB
end

function hB:step(bcq)
if self._state.complete then
return true
end
local Dv = self._goal:step(self._state, bcq)
self._state = Dv
self._onStep:fire(Dv.value)
if Dv.complete then
if self._useImplicitConnections then
self:stop()
end
self._onComplete:fire()
end
return Dv.complete
end

function hB:getValue()
return self._state.value
end

function hB:setGoal(bcr)
self._state.complete = false
self._goal = bcr
self._onStart:fire()
if self._useImplicitConnections then
self:start()
end
end

function hB:__tostring()
return 'Motor(Single)'
end
return hB
end)()
end,




[140] = function()
local blJ, asD, asE = g(140)
return (function(...)
return function()
local SL, Dw = asE(asD.Parent.SingleMotor), asE(asD.Parent.Instant)
it('should assign new state on step', function()
local Dx = SL.new(0, false)
Dx:setGoal(Dw.new(5))
Dx:step(1.6666666666666665E-2)
expect(Dx._state.complete).to.equal(true)
expect(Dx._state.value).to.equal(5)
end)
it([[should invoke onComplete listeners when the goal is completed]], function()
local SM, asF = SL.new(0, false), false
SM:onComplete(function()
asF = true
end)
SM:setGoal(Dw.new(5))
SM:step(1.6666666666666665E-2)
expect(asF).to.equal(true)
end)
it('should start when the goal is set', function()
local SN, Dy = SL.new(0, false), false
SN:onStart(function()
Dy = not Dy
end)
SN:setGoal(Dw.new(5))
expect(Dy).to.equal(true)
SN:setGoal(Dw.new(5))
expect(Dy).to.equal(false)
end)
end
end)()
end,




[141] = function()
g(141)
return (function(...)
local bcs, bct, asG, qb = 0.001, 0.001, 0.0001, {}
qb.__index = qb

function qb.new(asH, Dz)
assert(asH, 'Missing argument #1: targetValue')
Dz = Dz or {}
return setmetatable({_targetValue = asH, _frequency = Dz.frequency or 4, _dampingRatio = Dz.dampingRatio or 1}, qb)
end

function qb:step(asI, ck)
local fi, cz, qc, bcu, vC = self._dampingRatio, self._frequency * 2 * math.pi, self._targetValue, asI.value, asI.velocity or 0
local qd, DA, vD, vE = bcu - qc, (math.exp(-fi * cz * ck))
if fi == 1 then
vD = (qd * (1 + cz * ck) + vC * ck) * DA + qc
vE = (vC * (1 - cz * ck) - qd * (cz * cz * ck)) * DA
elseif fi < 1 then
local dG = math.sqrt(1 - fi * fi)
local asJ, asK, vF = math.cos(cz * dG * ck), (math.sin(cz * dG * ck))
if dG > asG then
vF = asK / dG
else
local qe = ck * cz
vF = qe + ((qe * qe) * (dG * dG) * (dG * dG) / 20 - dG * dG) * (qe * qe * qe) / 6
end
local SO
if cz * dG > asG then
SO = asK / (cz * dG)
else
local qf = cz * dG
SO = ck + ((ck * ck) * (qf * qf) * (qf * qf) / 20 - qf * qf) * (ck * ck * ck) / 6
end
vD = (qd * (asJ + fi * vF) + vC * SO) * DA + qc
vE = (vC * (asJ - vF * fi) - qd * (vF * cz)) * DA
else
local SP = math.sqrt(fi * fi - 1)
local SQ, asL = -cz * (fi - SP), -cz * (fi + SP)
local asM = (vC - qd * SQ) / (2 * cz * SP)
local bcv = qd - asM
local asN, asO = bcv * math.exp(SQ * ck), asM * math.exp(asL * ck)
vD = asN + asO + qc
vE = asN * SQ + asO * asL
end
local asP = math.abs(vE) < bcs and math.abs(vD - qc) < bct
return {complete = asP, value = asP and qc or vD, velocity = vE}
end
return qb
end)()
end,




[142] = function()
local blK, asQ, asR = g(142)
return (function(...)
return function()
local asS, asT = asR(asQ.Parent.SingleMotor), asR(asQ.Parent.Spring)
describe('completed state', function()
local DB, bcw = asS.new(0, false), asT.new(1, {frequency = 2, dampingRatio = 0.75})
DB:setGoal(bcw)
for blL = 1, 100 do
DB:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(DB._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(DB._state.value).to.equal(1)
end)
end)
it('should inherit velocity', function()
local DC = asS.new(0, false)
DC._state = {complete = false, value = 0, velocity = -5}
local bcx = asT.new(1, {frequency = 2, dampingRatio = 1})
DC:setGoal(bcx)
DC:step(1.6666666666666665E-2)
expect(DC._state.velocity < 0).to.equal(true)
end)
end
end)()
end,




[143] = function()
g(143)
return (function(...)
local function bcy(bcz)
local asU = tostring(bcz):match'^Motor%((.+)%)$'
if asU then
return true, asU
else
return false
end
end
return bcy
end)()
end,




[144] = function()
local blM, SR, SS = g(144)
return (function(...)
return function()
local vG, bcA, bcB = SS(SR.Parent.isMotor), SS(SR.Parent.SingleMotor), SS(SR.Parent.GroupMotor)
local asV, asW = bcA.new(0), bcB.new {}
it('should properly detect motors', function()
expect(vG(asV)).to.equal(true)
expect(vG(asW)).to.equal(true)
end)
it("shouldn't detect things that aren't motors", function()
expect(vG {}).to.equal(false)
end)
it('should return the proper motor type', function()
local _, bcC = vG(asV)
local _, bcD = vG(asW)
expect(bcC).to.equal'Single'
expect(bcD).to.equal'Group'
end)
end
end)()
end,




[145] = function()
local blN, bcE, asX = g(145)
return (function(...)
local asY = bcE.Parent.Parent
local vH, bcF = asX(asY.Modules.Creator), asX(asY.Modules.Layout)
local r = vH.New
local bcG = game:GetService('Players')
local bcH = game:GetService('TweenService')
local asZ = game:GetService('UserInputService')
local ata = game:GetService('Lighting')
local ST = game:GetService('Workspace')
local blO = game:GetService('RunService')

local atb = {}

function atb.New(hC, ak)
ak = typeof(ak) == 'table' and ak or {}
local hD = bcG.LocalPlayer
local vI = ak.Parent or (hC and hC.UIContainer)
if not vI then
local bcI, atc = pcall(function()
return (gethui or get_hidden_ui)()
end)
if bcI and atc then
vI = atc
else
local bcJ, bcK = pcall(function()
return game:GetService('CoreGui')
end)
vI = (bcJ and bcK) or (hD and hD:WaitForChild('PlayerGui', 5))
end
end

local atd = tostring(ak.Name or 'RezHub_KaitunHUD')
local ate = tostring(ak.BlurName or 'RezHubKaitunBlur')
for _, atf in next, {vI, pcall(function() return game:GetService('CoreGui') end) and game:GetService('CoreGui') or nil, hD and hD:FindFirstChild('PlayerGui')} do
if atf then
for _, bcL in next, {atd, 'RezHub_HUD', 'RezHub_KaitunHUD'} do
local atg = atf:FindFirstChild(bcL)
if atg then
pcall(function() atg:Destroy() end)
end
end
end
end
local ath = ata:FindFirstChild(ate)
if ath then
pcall(function() ath:Destroy() end)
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

local function hE(bcM)
return vH.GetCustomIconAsset(bcM) or ''
end
local hF = {
Target = hE('target'),
Shield = hE('shield'),
Cpu = hE('cpu'),
Crown = hE('crown'),
Coins = hE('coins'),
Gem = hE('gem'),
Swords = hE('swords'),
ChevronDown = hE('chevron-down'),
Minus = hE('minus')
}

local mj = bcF.IsMobile
local DD = ak.DefaultOpen ~= false
local bc = {
IsOpen = DD,
ActiveTweens = setmetatable({}, {__mode = 'k'}),
Labels = {},
CurrentIslandTask = '',
IslandTransitionId = 0,
LastIslandTransitionAt = 0,
StartTime = tonumber(ak.StartTime) or os.time(),
OldSessionTime = tonumber(ak.OldSessionTime) or 0,
AutoTimer = ak.AutoTimer ~= false
}
local vJ = {}

local function cW(SU)
if SU then
vJ[#vJ + 1] = SU
end
return SU
end

local function az(DE, bcN, bcO)
if bc.ActiveTweens[DE] then
pcall(function() bc.ActiveTweens[DE]:Cancel() end)
end
local SV = bcH:Create(DE, bcO or v.Quick, bcN)
bc.ActiveTweens[DE] = SV
SV:Play()
return SV
end

local function bcP(ati)
local atj = bc.ActiveTweens[ati]
if atj then
bc.ActiveTweens[ati] = nil
pcall(function() atj:Cancel() end)
end
end

local function SW(bcQ, atk, bcR)
task.spawn(function()
local bcS = bcQ.Completed:Wait()
if bcS == Enum.PlaybackState.Completed and (not atk or atk == bc.IslandTransitionId) then
pcall(bcR)
end
end)
end

local fX = r('ScreenGui', {
Name = atd,
Parent = vI,
DisplayOrder = tonumber(ak.DisplayOrder) or 999999,
IgnoreGuiInset = true,
ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local bcT = ak.Blur ~= false
local mk = bcT and r('BlurEffect', {
Name = ate,
Parent = ata,
Size = DD and 14 or 0
}) or nil

local function SX(bcU, bcV, bcW, bcX, bcY, bcZ)
local atl = r('UIStroke', {
Name = 'Stroke',
Parent = bcU,
Color = Color3.new(1, 1, 1),
Thickness = bcV or 1.2,
Transparency = 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border
})
local bda = bcW or v.Border
r('UIGradient', {
Parent = atl,
Rotation = 45,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.28, bda),
ColorSequenceKeypoint.new(0.68, Color3.fromRGB(115, 140, 180)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 240, 255))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, bcX or 0.16),
NumberSequenceKeypoint.new(0.4, bcY or 0.56),
NumberSequenceKeypoint.new(1, bcZ or 0.32)
})
})
return atl
end

local function atm(bdb, bdc, SY, bdd)
local atn = r('Frame', {
Parent = bdb,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 0),
Size = UDim2.new(1, -(bdd or 28), 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
BorderSizePixel = 0,
ZIndex = bdc
})
r('UIGradient', {
Parent = atn,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.25, SY or 0.45),
NumberSequenceKeypoint.new(0.5, (SY or 0.45) * 0.72),
NumberSequenceKeypoint.new(0.75, SY or 0.45),
NumberSequenceKeypoint.new(1, 1)
})
})
return atn
end

local ato = tostring(ak.Title or 'REZ HUB')
local SZ = ak.Verified ~= false
local DF = vH.EnsureDefaultLogoAsset() or ''


local atp = mj and 308 or 354
local atq = mj and 34 or 36
local vK = UDim2.fromOffset(atp, atq)
local atr = UDim2.new(0.5, 0, 0, mj and 24 or 27)
local ev = r('TextButton', {
Name = 'DynamicIsland',
Parent = fX,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, mj and 8 or 10),
Size = vK,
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
local bde = SX(ev, 1.35, v.Cyan, 0.14, 0.52, 0.30)
local Ta = bde:FindFirstChildOfClass('UIGradient')
local DG = r('Frame', {
Parent = ev,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(9, 9),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 1,
ZIndex = 81
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local DH = r('Frame', {
Parent = ev,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = v.Emerald,
ZIndex = 82
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})

local Tb = nil
if SZ and hC and hC.Utilities and hC.Utilities.Creator and vH.GetCustomIconAsset then
Tb = select(1, vH.GetCustomIconAsset('verified'))
end
local ml = r('Frame', {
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
if DF ~= '' then
r('ImageLabel', {
Parent = ml,
LayoutOrder = 1,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = DF,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 82
})
end
r('TextLabel', {
Parent = ml,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = ato,
TextColor3 = v.Gold,
TextSize = mj and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 82
})
if SZ then
r('ImageLabel', {
Parent = ml,
LayoutOrder = 3,
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = Tb or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 83
})
end
local blP = r('Frame', {
Parent = ml,
LayoutOrder = 4,
Size = UDim2.fromOffset(1, 14),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.78,
ZIndex = 82
})
local DI = r('Frame', {
Parent = ev,
Position = UDim2.new(0, 126, 0, 0),
Size = UDim2.new(1, -152, 1, 0),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 82
})
local function ats()
if ml.Parent and DI.Parent then
local att = 24 + ml.AbsoluteSize.X + 7
DI.Position = UDim2.new(0, att, 0, 0)
DI.Size = UDim2.new(1, -(att + 26), 1, 0)
end
end
cW(ml:GetPropertyChangedSignal('AbsoluteSize'):Connect(ats))
task.defer(ats)
local jL = r('TextLabel', {
Name = 'CompactTaskLabel',
Parent = DI,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = tostring(ak.Task or 'Active'),
TextColor3 = v.TextPure,
TextSize = mj and 11 or 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 83
})
local atu = r('ImageLabel', {
Parent = ev,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -11, 0.5, 0),
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = hF.ChevronDown,
ImageColor3 = v.TextSub,
Rotation = DD and 180 or 0,
ZIndex = 83
})

local function Tc(bdf)
DG.BackgroundColor3 = bdf or DH.BackgroundColor3
DG.Size = UDim2.fromOffset(9, 9)
DG.BackgroundTransparency = 0.35
az(DG, {Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1}, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
if Ta then
Ta.Rotation = 45
az(Ta, {Rotation = 225}, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
end
end

local function atv(bdg, DJ)
local DK = tostring(bdg or 'Active')
if bc.CurrentIslandTask == DK then
return
end
bc.CurrentIslandTask = DK
bc.IslandTransitionId = bc.IslandTransitionId + 1
local atw = bc.IslandTransitionId
local atx = os.clock()
local bdh = bc.LastIslandTransitionAt > 0 and (atx - bc.LastIslandTransitionAt) < 0.65
bc.LastIslandTransitionAt = atx
if bdh then
bcP(jL)
jL.Text = DK
jL.Position = UDim2.new(0, 0, 0.5, 0)
jL.TextTransparency = 0
DH.BackgroundColor3 = DJ or v.Emerald
return
end
SW(az(jL, {Position = UDim2.new(0, 0, 0.5, -16), TextTransparency = 1}), atw, function()
jL.Text = DK
jL.Position = UDim2.new(0, 0, 0.5, 16)
az(jL, {Position = UDim2.new(0, 0, 0.5, 0), TextTransparency = 0}, v.SpringBouncy)
end)
Tc(DJ)
if DJ then
SW(az(DH, {BackgroundColor3 = DJ, Size = UDim2.fromOffset(11, 11)}), atw, function()
az(DH, {Size = UDim2.fromOffset(8, 8)}, v.SpringBouncy)
end)
end
end


local aty = UDim2.fromScale(0.5, 0.5)
local atz = UDim2.fromOffset(620, 448)
local fj = r('Frame', {
Name = 'Dashboard',
Parent = fX,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = aty,
Size = atz,
BackgroundTransparency = 1,
Visible = DD,
ZIndex = 48
})
local atA = r('UIScale', {Parent = fj, Scale = 1})

local function atB()
if not fX.Parent then
return
end
local atC = ST.CurrentCamera
local DL = atC and atC.ViewportSize or Vector2.new(1280, 720)
if mj or DL.X < 750 or DL.Y < 500 then
atA.Scale = math.clamp(math.min(DL.X / 700, DL.Y / 500), 0.58, 0.86)
else
atA.Scale = 1
end
end
if ST.CurrentCamera then
cW(ST.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(atB))
atB()
end

local DM = r('Frame', {
Name = 'AmbientShadowOuter',
Parent = fj,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, 6),
Size = UDim2.new(1, 22, 1, 24),
BackgroundColor3 = Color3.fromRGB(2, 6, 16),
BackgroundTransparency = 0.80,
ZIndex = 48
})
local Td = r('UICorner', {Parent = DM, CornerRadius = UDim.new(0, 32)})

local dH = r('Frame', {
Name = 'GlassBody',
Parent = fj,
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = v.Bg,
BackgroundTransparency = 0.28,
ClipsDescendants = true,
ZIndex = 50
})
local Te = r('UICorner', {Parent = dH, CornerRadius = UDim.new(0, 24)})
r('UIGradient', {
Parent = dH,
Rotation = 100,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 62, 94)),
ColorSequenceKeypoint.new(0.4, Color3.fromRGB(19, 28, 45)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 17, 30))
})
})
SX(dH, 1.45, v.Cyan, 0.10, 0.55, 0.28)
atm(dH, 55, 0.38, 48)


local qg = r('Frame', {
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
Parent = qg,
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.fromScale(0.5, 1),
Size = UDim2.new(1, -28, 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.87,
ZIndex = 53
})

local DN = r('Frame', {
Parent = qg,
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
if DF ~= '' then
r('ImageLabel', {
Parent = DN,
LayoutOrder = 1,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
Image = DF,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 53
})
end
r('TextLabel', {
Parent = DN,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = ato,
TextColor3 = v.Gold,
TextSize = 17,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
if SZ then
r('ImageLabel', {
Parent = DN,
LayoutOrder = 3,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = Tb or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 54
})
end
local Tf = r('Frame', {
Parent = DN,
LayoutOrder = 4,
Size = UDim2.fromOffset(82, 22),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 0.84,
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Emerald, Thickness = 1, Transparency = 0.48})
})
local bdi = r('Frame', {
Parent = Tf,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 9, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = v.Emerald,
ZIndex = 54
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local atD = r('TextLabel', {
Parent = Tf,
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
Parent = qg,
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

local vL = r('TextButton', {
Parent = qg,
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
Image = hF.Minus,
ImageColor3 = v.TextPure,
ZIndex = 55
})
})


local Tg, atE, atF, vM = false, nil, nil, nil
cW(qg.InputBegan:Connect(function(vN)
if vN.UserInputType == Enum.UserInputType.MouseButton1 or vN.UserInputType == Enum.UserInputType.Touch then
Tg = true
atF = vN.Position
vM = fj.Position
vN.Changed:Connect(function()
if vN.UserInputState == Enum.UserInputState.End then
Tg = false
end
end)
end
end))
cW(qg.InputChanged:Connect(function(Th)
if Th.UserInputType == Enum.UserInputType.MouseMovement or Th.UserInputType == Enum.UserInputType.Touch then
atE = Th
end
end))
cW(asZ.InputChanged:Connect(function(atG)
if atG == atE and Tg and bc.IsOpen then
local atH = atG.Position - atF
fj.Position = UDim2.new(vM.X.Scale, vM.X.Offset + atH.X, vM.Y.Scale, vM.Y.Offset + atH.Y)
end
end))

local function qh(bdj, bdk, bdl, bdm)
local mm = r('Frame', {
Parent = bdj,
Position = bdk,
Size = bdl,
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
SX(mm, 1.1, bdm, 0.24, 0.66, 0.44)
atm(mm, 54, 0.56, 20)
cW(mm.MouseEnter:Connect(function() az(mm, {BackgroundTransparency = 0.83}) end))
cW(mm.MouseLeave:Connect(function() az(mm, {BackgroundTransparency = 0.91}) end))
return mm
end


local Ti = qh(dH, UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 40), v.Border)
local bdn = hD and hD.UserId or 1
r('ImageLabel', {
Parent = Ti,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 8, 0.5, 0),
Size = UDim2.fromOffset(28, 28),
BackgroundTransparency = 1,
Image = string.format('rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150', bdn),
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Gold, Thickness = 1.2, Transparency = 0.35})
})
r('TextLabel', {
Parent = Ti,
Position = UDim2.fromOffset(44, 0),
Size = UDim2.new(0.44, -46, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = hD and (tostring(hD.DisplayName) .. ' (@' .. tostring(hD.Name) .. ')') or 'Player',
TextColor3 = v.TextPure,
TextSize = 12.5,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local DO = r('TextLabel', {
Parent = Ti,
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


local atI = qh(dH, UDim2.fromOffset(14, 102), UDim2.fromOffset(368, 140), v.Gold)
r('Frame', {
Parent = atI,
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
Image = hF.Target,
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
local DP = r('TextLabel', {
Parent = atI,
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


local atJ = r('Frame', {
Parent = dH,
Position = UDim2.fromOffset(390, 102),
Size = UDim2.fromOffset(216, 140),
BackgroundTransparency = 1,
ZIndex = 52
})
local Tj = qh(atJ, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 66), v.Cyan)
r('ImageLabel', {Parent = Tj, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hF.Shield, ImageColor3 = v.Cyan, ZIndex = 53})
r('TextLabel', {Parent = Tj, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.AuxiliaryTitle or 'AUXILIARY TASK'), TextColor3 = v.Cyan, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atK = r('TextLabel', {Parent = Tj, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.SideTask or 'None'), TextColor3 = v.TextSub, TextSize = 11.5, LineHeight = 1.16, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

local Tk = qh(atJ, UDim2.fromOffset(0, 74), UDim2.new(1, 0, 0, 66), v.Emerald)
r('ImageLabel', {Parent = Tk, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hF.Cpu, ImageColor3 = v.Emerald, ZIndex = 53})
r('TextLabel', {Parent = Tk, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.EngineTitle or 'ENGINE CONTROLLER'), TextColor3 = v.Emerald, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atL = r('TextLabel', {Parent = Tk, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.Engine or 'Idle'), TextColor3 = v.TextSub, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})


local bdo = r('Frame', {
Parent = dH,
Position = UDim2.fromOffset(14, 250),
Size = UDim2.new(1, -28, 0, 72),
BackgroundTransparency = 1,
ZIndex = 52
})
local Tl = {
{Key = 'Stat1', Label = 'PLAYER LEVEL', Value = '0', Icon = hF.Crown, Color = v.Emerald},
{Key = 'Stat2', Label = 'BELI WEALTH', Value = '$ 0', Icon = hF.Coins, Color = v.Amber},
{Key = 'Stat3', Label = 'FRAGMENTS', Value = '0', Icon = hF.Gem, Color = v.Purple}
}
local atM = typeof(ak.Stats) == 'table' and #ak.Stats > 0 and ak.Stats or Tl
local Tm = math.min(3, #atM)
local mn = {}
local atN = math.floor((592 - (11 * (Tm - 1))) / Tm)
for DQ = 1, Tm do
local hG = atM[DQ]
local vO = Tl[DQ] or Tl[1]
local DR = typeof(hG.Color) == 'Color3' and hG.Color or vO.Color
local DS = hG.Icon or vO.Icon
local DT = qh(bdo, UDim2.fromOffset((DQ - 1) * (atN + 11), 0), UDim2.new(0, atN, 1, 0), DR)
local bdp = r('Frame', {
Parent = DT,
Position = UDim2.fromOffset(10, 8),
Size = UDim2.fromOffset(20, 20),
BackgroundColor3 = DR,
BackgroundTransparency = 0.83,
ZIndex = 53
}, {r('UICorner', {CornerRadius = UDim.new(0, 6)})})
local atO = r('ImageLabel', {
Parent = bdp,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = DR,
ZIndex = 54
})
if typeof(DS) == 'string' and not DS:match('^rbx') and hC and hC.Utilities and hC.Utilities.Icons then
hC.Utilities.Icons:SetIcon(atO, DS)
else
atO.Image = tostring(DS)
end
local bdq = r('TextLabel', {
Parent = DT,
Position = UDim2.fromOffset(35, 10),
Size = UDim2.new(1, -44, 0, 15),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hG.Label or hG.Title or vO.Label),
TextColor3 = DR,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local bdr = r('TextLabel', {
Parent = DT,
Position = UDim2.fromOffset(12, 32),
Size = UDim2.new(1, -24, 0, 32),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hG.Value or vO.Value),
TextColor3 = v.TextPure,
TextSize = 20,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local atP = {Key = hG.Key or vO.Key, Title = bdq, Value = bdr, Card = DT}
mn[DQ] = atP
if hG.Key then
mn[hG.Key] = atP
end
end


local Tn = qh(dH, UDim2.fromOffset(14, 330), UDim2.new(1, -28, 0, 104), v.Purple)
r('ImageLabel', {Parent = Tn, Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = hF.Swords, ImageColor3 = v.Purple, ZIndex = 53})
r('TextLabel', {Parent = Tn, Position = UDim2.fromOffset(32, 9), Size = UDim2.new(1, -44, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.ArsenalTitle or 'COMBAT MASTERY / ARSENAL'), TextColor3 = v.Purple, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atQ = r('TextLabel', {
Parent = Tn,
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

local function bds(bdt)
local atR = bdt == true
bc.IsOpen = atR
if atR then
fj.Visible = true
fj.Position = atr
fj.Size = vK
dH.BackgroundTransparency = 0.86
DM.BackgroundTransparency = 1
Te.CornerRadius = UDim.new(1, 0)
Td.CornerRadius = UDim.new(1, 0)
az(atu, {Rotation = 180}, v.SpringBouncy)
Tc(v.Gold)
az(fj, {Position = aty, Size = atz}, v.SpringExpand)
az(dH, {BackgroundTransparency = 0.28}, v.SpringExpand)
az(DM, {BackgroundTransparency = 0.80}, v.SpringExpand)
az(Te, {CornerRadius = UDim.new(0, 24)}, v.SpringExpand)
az(Td, {CornerRadius = UDim.new(0, 32)}, v.SpringExpand)
if mk then
az(mk, {Size = 14}, v.Quick)
end
else
az(atu, {Rotation = 0}, v.SpringBouncy)
local bdu = az(fj, {Position = atr, Size = vK}, v.SpringCollapse)
az(dH, {BackgroundTransparency = 0.90}, v.SpringCollapse)
az(DM, {BackgroundTransparency = 1}, v.SpringCollapse)
az(Te, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
az(Td, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
if mk then
az(mk, {Size = 0}, v.Quick)
end
SW(bdu, nil, function()
if not bc.IsOpen then
fj.Visible = false
Tc(v.Emerald)
end
end)
end
end

local al = {
GUI = fX,
State = bc,
StatsSlots = mn,
Instances = {
Task1 = DP,
MainTextLabel = DP,
Task2 = atK,
DebugLine = atL,
Currencies = mn[1] and mn[1].Value,
Melees = atQ,
LiveTime = DO
}
}

local function atS(cA)
local DU = v.Emerald
if cA:find('error') or cA:find('loi') or cA:find('fail') or cA:find('danger') or cA:find('die') then
DU = v.ErrorRed
elseif cA:find('raid') or cA:find('boss') or cA:find('mirage') or cA:find('kitsune') or cA:find('v4') or cA:find('stronghold') then
DU = v.Purple
elseif cA:find('hop') or cA:find('wait') or cA:find('server') or cA:find('loading') then
DU = v.Amber
end
return DU
end

function al:SetTask(bdv, To)
local DV = tostring(bdv or 'Idle')
local atT = (typeof(To) == 'string' and To ~= '') and (DV .. '\n<font color="#7DD3FC">' .. To .. '</font>') or DV
DP.Text = atT
local bdw = DV:gsub('<[^>]+>', ''):match('^[^\n]+') or DV
local bdx = atS(atT:lower())
atv(bdw, bdx)
end

function al:SetSideTask(bdy)
atK.Text = tostring(bdy or 'None')
end

function al:SetEngine(bdz)
atL.Text = tostring(bdz or 'Idle')
end
al.SetController = al.SetEngine

function al:SetStat(bdA, atU, Tp)
local Tq = mn[bdA]
if Tq then
if atU ~= nil then
Tq.Value.Text = tostring(atU)
end
if typeof(Tp) == 'string' and Tp ~= '' then
Tq.Title.Text = Tp
end
end
end

function al:SetStats(atV)
if typeof(atV) ~= 'table' then
return
end
for atW, qi in next, atV do
if typeof(qi) == 'table' then
al:SetStat(atW, qi.Value or qi[1], qi.Label or qi.Title)
else
al:SetStat(atW, qi)
end
end
end

function al:SetArsenal(bdB)
atQ.Text = tostring(bdB or 'None')
end
al.SetMelees = al.SetArsenal

function al:SetTime(atX, atY)
if atY ~= nil then
DO.Text = 'Session: ' .. tostring(atX) .. ' | Total: ' .. tostring(atY)
else
DO.Text = tostring(atX or '')
end
end

function al:SetStatus(bdC, atZ)
local Tr = typeof(atZ) == 'Color3' and atZ or v.Emerald
atD.Text = tostring(bdC or 'ACTIVE')
atD.TextColor3 = Tr
bdi.BackgroundColor3 = Tr
Tf.BackgroundColor3 = Tr
end

function al:SetText(hH, mo)
if hH == 'Task1' or hH == 'MainTextLabel' then
local DW = tostring(mo or '')
DP.Text = DW
local bdD = DW:gsub('<[^>]+>', ''):match('^[^\n]+') or DW
atv(bdD, atS(DW:lower()))
elseif hH == 'Task2' then
al:SetSideTask(mo)
elseif hH == 'DebugLine' then
al:SetEngine(mo)
elseif hH == 'Melees' then
al:SetArsenal(mo)
elseif hH == 'LiveTime' then
al:SetTime(mo)
elseif hH == 'Currencies' then
al:SetStat(1, mo)
elseif mn[hH] then
al:SetStat(hH, mo)
end
end

function al:Toggle(aua)
bds(aua == nil and (not bc.IsOpen) or aua)
end
al.ToggleUI = al.Toggle
al.ToggleInterface = al.Toggle

cW(ev.MouseButton1Click:Connect(function()
az(ev, {Size = vK}, v.SpringBouncy)
al:Toggle()
end))
cW(ev.MouseEnter:Connect(function()
az(ev, {Size = UDim2.fromOffset(atp + 12, atq + 2), BackgroundTransparency = 0.18}, v.SpringBouncy)
end))
cW(ev.MouseLeave:Connect(function()
az(ev, {Size = vK, BackgroundTransparency = 0.26}, v.SpringBouncy)
end))
cW(vL.MouseButton1Click:Connect(function() al:Toggle(false) end))
cW(vL.MouseEnter:Connect(function() az(vL, {BackgroundTransparency = 0.74}) end))
cW(vL.MouseLeave:Connect(function() az(vL, {BackgroundTransparency = 0.88}) end))

local aub = ak.MinimizeKey
cW(asZ.InputBegan:Connect(function(Ts, bdE)
if bdE or not fX.Parent then
return
end
if (aub and Ts.KeyCode == aub) or Ts.KeyCode == Enum.KeyCode.RightControl or Ts.KeyCode == Enum.KeyCode.Insert then
al:Toggle()
end
end))

if bc.AutoTimer then
local auc = ''
local function aud(qj)
qj = math.max(0, math.floor(qj))
local aue = math.floor(qj / 86400)
local Tt = math.floor((qj % 86400) / 3600)
local Tu = math.floor((qj % 3600) / 60)
local auf = qj % 60
if aue > 0 then
return string.format('%dd %02dh %02dm', aue, Tt, Tu)
elseif Tt > 0 then
return string.format('%02dh %02dm %02ds', Tt, Tu, auf)
else
return string.format('%02dm %02ds', Tu, auf)
end
end
task.spawn(function()
while fX and fX.Parent do
local aug = os.time() - bc.StartTime
local bdF = aug + bc.OldSessionTime
local Tv = 'Session: ' .. aud(aug) .. ' | Total: ' .. aud(bdF)
if Tv ~= auc then
auc = Tv
DO.Text = Tv
end
task.wait(1)
end
end)
end

function al:Destroy()
for auh = #vJ, 1, -1 do
local Tw = vJ[auh]
vJ[auh] = nil
if Tw and Tw.Connected then
Tw:Disconnect()
end
end
if mk and mk.Parent then
mk:Destroy()
end
if fX and fX.Parent then
fX:Destroy()
end
end

return al
end

return atb
end)()
end,




[146] = function()
local blQ, blR, blS = g(146)
return (function(...)
local Tx = game:GetService('HttpService')
local Ty = {
MaxVideoSeconds = 30
}

local Tz = table.clone or function(aui)
local auj = {}
for auk = 1, #aui do
auj[auk] = aui[auk]
end
return auj
end

local function mp(bdG, aul)
local bdH, bdI = string.byte(bdG, aul, aul + 1)
return (bdH or 0) + (bdI or 0) * 256
end

local function mq(bdJ, aum)
local bdK, bdL, bdM, aun = string.byte(bdJ, aum, aum + 3)
if not aun then
return 0
end
return ((bdK * 256 + bdL) * 256 + bdM) * 256 + aun
end

local function TA(auo, aup)
local bdN = mq(auo, aup)
local bdO = mq(auo, aup + 4)
return bdN * 4294967296 + bdO
end

local function bdP(auq, DX, TB)
if TB ~= 4 and TB ~= 8 then
return nil
end
if TB == 4 then
local aur, aus, bdQ, aut = string.byte(auq, DX, DX + 3)
if not aut then return nil end
local bdR = aur >= 128 and -1 or 1
local TC = ((aur % 128) * 2) + math.floor(aus / 128)
local bdS = ((aus % 128) * 65536 + bdQ * 256 + aut) / 8388608
if TC == 0 then
return 0
elseif TC == 255 then
return nil
end
return bdR * (1 + bdS) * (2 ^ (TC - 127))
else
local auu, auv, bdT, bdU, bdV, bdW, bdX, auw = string.byte(auq, DX, DX + 7)
if not auw then return nil end
local bdY = auu >= 128 and -1 or 1
local TD = ((auu % 128) * 16) + math.floor(auv / 16)
local bdZ = ((((((auv % 16) * 256 + bdT) * 256 + bdU) * 256 + bdV) * 256 + bdW) * 256 + bdX) * 256 + auw
if TD == 0 then
return 0
elseif TD == 2047 then
return nil
end
return bdY * (1 + bdZ / 4503599627370496) * (2 ^ (TD - 1023))
end
end

function Ty.InspectMp4Duration(aI)
if typeof(aI) ~= 'string' or #aI < 16 then
return nil
end
if string.sub(aI, 5, 8) == 'ftyp' then
local DY = #aI
local fk = 1
while fk + 8 <= DY do
local mr = mq(aI, fk)
local bea = string.sub(aI, fk + 4, fk + 7)
local TE = 8
if mr == 1 and fk + 16 <= DY then
mr = TA(aI, fk + 8)
TE = 16
elseif mr == 0 then
mr = DY - fk + 1
end
if mr < TE then
break
end
local qk = math.min(DY, fk + mr - 1)
if bea == 'moov' then
local fY = fk + TE
while fY + 8 <= qk do
local ql = mq(aI, fY)
local beb = string.sub(aI, fY + 4, fY + 7)
local TF = 8
if ql == 1 and fY + 16 <= qk then
ql = TA(aI, fY + 8)
TF = 16
elseif ql == 0 then
ql = qk - fY + 1
end
if ql < TF then
break
end
if beb == 'mvhd' then
local jM = fY + TF
if jM + 19 <= qk then
local aux = string.byte(aI, jM) or 0
local DZ, Ea = 0, 0
if aux == 0 and jM + 19 <= qk then
DZ = mq(aI, jM + 12)
Ea = mq(aI, jM + 16)
elseif aux == 1 and jM + 31 <= qk then
DZ = mq(aI, jM + 20)
Ea = TA(aI, jM + 24)
end
if DZ > 0 and Ea >= 0 then
return Ea / DZ
end
end
end
fY = fY + ql
end
end
fk = fk + mr
end
elseif string.sub(aI, 1, 4) == '\26\69\223\163' then
local TG = math.min(#aI, 65536)
local Eb = string.find(aI, '\21\73\169\102', 1, true)
if Eb and Eb < TG then
local auy = 1000000
local Ec = string.find(aI, '\42\215\177', Eb, true)
if Ec and Ec + 5 <= TG then
local TH = (string.byte(aI, Ec + 3) or 0) % 128
if TH >= 1 and TH <= 8 then
local Ed = 0
for bec = 1, TH do
Ed = Ed * 256 + (string.byte(aI, Ec + 3 + bec) or 0)
end
if Ed > 0 then
auy = Ed
end
end
end
local Ee = string.find(aI, '\68\137', Eb, true)
if Ee and Ee + 6 <= TG then
local TI = string.byte(aI, Ee + 2) or 0
local bed = TI >= 128 and (TI - 128) or TI
local TJ = bdP(aI, Ee + 3, bed)
if TJ and TJ > 0 then
return (TJ * auy) / 1000000000
end
end
end
end
return nil
end

local function bee(auz, TK, auA)
local qm = 2 ^ TK
local Ef = qm + 1
local fZ = Ef + 1
local ga = TK + 1
local TL = 2 ^ ga
local auB, auC, TM = {}, {}, {}
local function bef()
fZ = Ef + 1
ga = TK + 1
TL = 2 ^ ga
end
local Eg = {}
local fl = 0
local vP, qn = 0, 0
local Eh, beg = 1, #auz
local function beh()
while qn < ga do
if Eh > beg then
return Ef
end
local bei = string.byte(auz, Eh)
Eh = Eh + 1
vP = vP + bei * (2 ^ qn)
qn = qn + 8
end
local auD = 2 ^ ga
local bej = vP % auD
vP = math.floor(vP / auD)
qn = qn - ga
return bej
end

local ew = -1
local TN = {}
while fl < auA do
local qo = beh()
if qo == qm then
bef()
ew = -1
elseif qo == Ef then
break
elseif ew == -1 then
local auE = qo
if auE < qm then
fl = fl + 1
Eg[fl] = auE
ew = qo
end
else
local jN = 0
local gb = qo
if gb == fZ then
jN = jN + 1
TN[jN] = ew < qm and ew or TM[ew]
gb = ew
elseif gb > fZ then
break
end
while gb >= qm and gb < 4096 do
jN = jN + 1
TN[jN] = auC[gb]
gb = auB[gb]
if not gb or jN > 4096 then
break
end
end
local auF = gb
if fZ < 4096 then
auB[fZ] = ew
auC[fZ] = auF
TM[fZ] = ew < qm and ew or TM[ew]
fZ = fZ + 1
if fZ == TL and ga < 12 then
ga = ga + 1
TL = 2 ^ ga
end
end
fl = fl + 1
Eg[fl] = auF
for bek = jN, 1, -1 do
fl = fl + 1
Eg[fl] = TN[bek]
if fl >= auA then
break
end
end
ew = qo
end
end
return Eg
end

local function Ei(auG, ms)
local bel = #auG
while ms <= bel do
local auH = string.byte(auG, ms) or 0
ms = ms + 1
if auH == 0 then
break
end
ms = ms + auH
end
return ms
end

function Ty.DecodeGifToAtlas(ao, auI)
local qp = auI .. '_atlas.png'
local TO = auI .. '_atlas.json'
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(qp) and isfile(TO) then
local bem, TP = pcall(readfile, TO)
if bem and typeof(TP) == 'string' and TP ~= '' then
local ben, gc = pcall(Tx.JSONDecode, Tx, TP)
if ben and typeof(gc) == 'table' and gc.cols and gc.rows and gc.cellW and gc.cellH and gc.count then
gc.kind = 'atlas'
gc.imagePath = qp
gc.bmpPath = qp
return gc
end
end
end
if typeof(ao) ~= 'string' or #ao < 14 then
return nil
end
local auJ = string.sub(ao, 1, 6)
if auJ ~= 'GIF87a' and auJ ~= 'GIF89a' then
return nil
end
local ex = mp(ao, 7)
local hI = mp(ao, 9)
if ex <= 0 or hI <= 0 or ex > 2048 or hI > 2048 then
return nil
end
local auK = string.byte(ao, 11) or 0
local beo = string.byte(ao, 12) or 0
local M = 14
local vQ = nil
if auK >= 128 then
local auL = 2 ^ ((auK % 8) + 1)
vQ = {}
for TQ = 0, auL - 1 do
local bep, beq, ber = string.byte(ao, M + TQ * 3, M + TQ * 3 + 2)
vQ[TQ] = {bep or 0, beq or 0, ber or 0}
end
M = M + auL * 3
end


local qq = 0
local bK = M
local qr = #ao
while bK <= qr do
local TR = string.byte(ao, bK)
bK = bK + 1
if TR == 59 then
break
elseif TR == 33 then
bK = bK + 1
bK = Ei(ao, bK)
elseif TR == 44 then
if bK + 9 > qr then break end
local auM = string.byte(ao, bK + 8) or 0
bK = bK + 9
if auM >= 128 then
bK = bK + (2 ^ ((auM % 8) + 1)) * 3
end
bK = bK + 1
bK = Ei(ao, bK)
qq = qq + 1
else
break
end
end
if qq == 0 then
return nil
end

local auN = 28
local bes = math.max(1, qq / auN)
local TS = {}
local auO = 0
for bet = 0, math.min(qq, auN) - 1 do
auO = math.min(qq, math.floor(bet * bes) + 1)
TS[auO] = true
end
local Ej = 0
for _, _ in next, TS do
Ej = Ej + 1
end
local qs = math.max(1, math.ceil(math.sqrt(Ej)))
local TT = math.max(1, math.ceil(Ej / qs))
local auP = math.min((1024 / qs) / ex, (1024 / TT) / hI, 1)
local jO = math.max(16, math.floor((ex * auP) / 2) * 2)
local qt = math.max(16, math.floor((hI * auP) / 2) * 2)
local beu = qs * jO
local auQ = TT * qt


local bev = ex * hI
local qu = (vQ and vQ[beo]) or {12, 16, 26}
local qv, qw, qx = {}, {}, {}
for TU = 1, bev do
qv[TU] = qu[1]
qw[TU] = qu[2]
qx[TU] = qu[3]
end

local auR, auS, auT, Ek = {}, {}, {}, {}
local El, TV, vR = 8, nil, 0
local Em = 0
local fm = 0

while M <= qr do
local TW = string.byte(ao, M)
M = M + 1
if TW == 59 then
break
elseif TW == 33 then
local bew = string.byte(ao, M) or 0
M = M + 1
if bew == 249 then
local auU = string.byte(ao, M) or 0
M = M + 1
if auU >= 4 and M + 3 <= qr then
local auV = string.byte(ao, M) or 0
vR = math.floor(auV / 4) % 8
TV = (auV % 2 == 1) and (string.byte(ao, M + 3) or 0) or nil
local auW = mp(ao, M + 1)
El = auW >= 2 and auW or 8
end
M = M + auU
M = Ei(ao, M)
else
M = Ei(ao, M)
end
elseif TW == 44 then
if M + 9 > qr then break end
local TX = mp(ao, M)
local TY = mp(ao, M + 2)
local En = mp(ao, M + 4)
local Eo = mp(ao, M + 6)
local TZ = string.byte(ao, M + 8) or 0
M = M + 9
local Ep = vQ
if TZ >= 128 then
local auX = 2 ^ ((TZ % 8) + 1)
Ep = {}
for Ua = 0, auX - 1 do
local bex, bey, bez = string.byte(ao, M + Ua * 3, M + Ua * 3 + 2)
Ep[Ua] = {bex or 0, bey or 0, bez or 0}
end
M = M + auX * 3
end
local beA = string.byte(ao, M) or 8
M = M + 1
local Ub = {}
while M <= qr do
local Uc = string.byte(ao, M) or 0
M = M + 1
if Uc == 0 then break end
Ub[#Ub + 1] = string.sub(ao, M, M + Uc - 1)
M = M + Uc
end

Em = Em + 1
local Ud, auY, auZ
if vR == 3 then
Ud, auY, auZ = Tz(qv), Tz(qw), Tz(qx)
end

local beB = bee(table.concat(Ub), beA, En * Eo)
local beC = (math.floor(TZ / 64) % 2) == 1
local Eq
if beC then
Eq = {}
local Ue = 0
local beD = {0, 4, 2, 1}
local beE = {8, 8, 4, 2}
for ava = 1, 4 do
local Er = beD[ava]
while Er < Eo do
Ue = Ue + 1
Eq[Ue] = Er
Er = Er + beE[ava]
end
end
end

for Uf = 0, Eo - 1 do
local Ug = TY + (Eq and Eq[Uf + 1] or Uf)
if Ug >= 0 and Ug < hI then
local beF = Uf * En
local beG = Ug * ex
for avb = 0, En - 1 do
local Uh = beB[beF + avb + 1]
if Uh ~= nil and Uh ~= TV then
local Ui = TX + avb
if Ui >= 0 and Ui < ex then
local Es = Ep and Ep[Uh]
if Es then
local Uj = beG + Ui + 1
qv[Uj] = Es[1]
qw[Uj] = Es[2]
qx[Uj] = Es[3]
end
end
end
end
end
end

if TS[Em] then
fm = fm + 1
local avc, avd, ave = {}, {}, {}
for avf = 0, qt - 1 do
local beH = math.min(hI - 1, math.floor((avf + 0.5) * hI / qt))
local beI = beH * ex
local beJ = avf * jO
for avg = 0, jO - 1 do
local beK = math.min(ex - 1, math.floor((avg + 0.5) * ex / jO))
local Uk = beI + beK + 1
local Ul = beJ + avg + 1
avc[Ul] = qv[Uk]
avd[Ul] = qw[Uk]
ave[Ul] = qx[Uk]
end
end
auR[fm] = avc
auS[fm] = avd
auT[fm] = ave
Ek[fm] = El / 100
elseif fm > 0 then
Ek[fm] = (Ek[fm] or 0.08) + (El / 100)
end

if vR == 2 then
for beL = TY, math.min(hI - 1, TY + Eo - 1) do
local beM = beL * ex
for beN = TX, math.min(ex - 1, TX + En - 1) do
local Um = beM + beN + 1
qv[Um] = qu[1]
qw[Um] = qu[2]
qx[Um] = qu[3]
end
end
elseif vR == 3 and Ud then
qv, qw, qx = Ud, auY, auZ
end

El, TV, vR = 8, nil, 0
if task and task.wait and (Em % 8 == 0) then
task.wait()
end
else
break
end
end

if fm == 0 then
return nil
end


local function vS(Et)
local beO = Et % 256
local beP = math.floor(Et / 256) % 256
local beQ = math.floor(Et / 65536) % 256
local beR = math.floor(Et / 16777216) % 256
return string.char(beR, beQ, beP, beO)
end
local avh = {}
for avi = 0, 255 do
local qy = avi
for _ = 1, 8 do
if bit32.band(qy, 1) == 1 then
qy = bit32.bxor(bit32.rshift(qy, 1), 0xEDB88320)
else
qy = bit32.rshift(qy, 1)
end
end
avh[avi] = qy
end
local function beS(avj)
local Eu = 0xFFFFFFFF
for beT = 1, #avj do
local beU = string.byte(avj, beT)
Eu = bit32.bxor(bit32.rshift(Eu, 8), avh[bit32.band(bit32.bxor(Eu, beU), 0xFF)])
end
return bit32.bxor(Eu, 0xFFFFFFFF)
end
local function Un(beV, avk)
local avl = beV .. avk
return vS(#avk) .. avl .. vS(beS(avl))
end

local avm = {}
local Ev = {}
local beW = string.rep('\0', jO * 3)
for Uo = 0, auQ - 1 do
local avn = math.floor(Uo / qt)
local beX = Uo - (avn * qt)
local beY = beX * jO
local mt = 1
Ev[1] = '\0'
for beZ = 0, qs - 1 do
local Up = avn * qs + beZ + 1
local avo = auR[Up]
local bfa = auS[Up]
local bfb = auT[Up]
if avo then
for bfc = 1, jO do
local Uq = beY + bfc
mt = mt + 1
Ev[mt] = string.char(avo[Uq] or 0, bfa[Uq] or 0, bfb[Uq] or 0)
end
else
mt = mt + 1
Ev[mt] = beW
end
end
avm[Uo + 1] = table.concat(Ev, '', 1, mt)
end
local Ur = table.concat(avm)


local vT = #Ur
local mu = {'\120\1'}
local mv = 1
while mv <= vT do
local qz = math.min(65535, vT - mv + 1)
local bfd = (mv + qz - 1) >= vT
local avp = 65535 - qz
mu[#mu + 1] = string.char(
bfd and 1 or 0,
qz % 256, math.floor(qz / 256),
avp % 256, math.floor(avp / 256)
)
mu[#mu + 1] = string.sub(Ur, mv, mv + qz - 1)
mv = mv + qz
end
local qA, vU = 1, 0
local Ew = 1
while Ew <= vT do
local avq = math.min(vT, Ew + 2047)
for bfe = Ew, avq do
qA = qA + string.byte(Ur, bfe)
vU = vU + qA
end
qA = qA % 65521
vU = vU % 65521
Ew = avq + 1
end
mu[#mu + 1] = vS(vU * 65536 + qA)

local bff = vS(beu) .. vS(auQ) .. '\8\2\0\0\0'
local bfg = '\137PNG\13\10\26\10'
.. Un('IHDR', bff)
.. Un('IDAT', table.concat(mu))
.. Un('IEND', '')

local vV = {
cols = qs,
rows = TT,
cellW = jO,
cellH = qt,
count = fm,
delays = Ek
}
if typeof(writefile) == 'function' then
pcall(writefile, qp, bfg)
pcall(writefile, TO, Tx:JSONEncode(vV))
end
vV.kind = 'atlas'
vV.imagePath = qp
vV.bmpPath = qp
return vV
end

return Ty
end)()
end,




[147] = function()
local blT, bfh, hJ = g(147)
return (function(...)
local hK = bfh.Parent.Parent
local cX = hJ(hK.Modules.Creator)
local Ex = hJ(hK.Modules.Layout)
local mw = hJ(hK.Modules.Icons)
local bfi = hJ(hK.Modules.Acrylic)
local Us = hJ(hK.Themes)
local avr = hJ(hK.Packages.Signal)
local avs = hJ(hK.Components.Element)
local bfj = hJ(hK.Components.Textbox)
local Ut = hJ(hK.Components.Button)
local K = cX.New

local bfk = game:GetService('Players')
local jP = game:GetService('RunService')
local Uu = game:GetService('GuiService')
local Ey = game:GetService('TweenService')
local Ez = game:GetService('UserInputService')
local EA = game:GetService('Workspace')

local vW = {}
local qB = nil





local gd = 1187
local Uv = 1326
local EB = 1055
local avt = 8
local avu = EB / gd
local bfl = (370 + 720) / gd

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

local function mx()
local bfm, bfn = pcall(function() return Uu.ReducedMotionEnabled end)
return bfm and bfn == true
end

local function avv(bfo, bfp)
local EC = bfo - bfp
if EC <= 0 or EC >= 0.28 then return 0 end
local Uw = math.min(EC / 0.082, (0.28 - EC) / 0.164, 1)
return Uw * Uw * (3 - 2 * Uw)
end

local function bfq(Ux, Uy, jQ)
jQ = typeof(jQ) == 'table' and jQ or {}
if typeof(Uy) ~= 'string' or Uy == '' then return nil end
local dI = jQ.Width or 164
local avw = jQ.Position or UDim2.fromOffset(0, 0)
local vX = jQ.BackZIndex or 1
local Uz = jQ.FrontZIndex or 6
local qC = 2
local gf = math.floor(dI * EB / gd + 0.5)
local my = math.floor(dI * Uv / gd + 0.5)

local function ED(bfr, bfs, bft, bfu, bfv, bfw)
local hL = Instance.new('Frame')
hL.Name = bfr
hL.BackgroundTransparency = 1
hL.BorderSizePixel = 0
hL.Position = bft
hL.Size = bfu
hL.ZIndex = bfv
hL.ClipsDescendants = bfw
hL.Parent = bfs
return hL
end
local function EE(bfx, bfy, EF)
local gg = Instance.new('ImageLabel')
gg.Name = 'CharacterSprite'
gg.BackgroundTransparency = 1
gg.BorderSizePixel = 0
gg.AnchorPoint = Vector2.new(0.5, 0.5)
gg.ZIndex = bfy
gg.Image = Uy
gg.ImageRectOffset = Vector2.new(EF.PX, EF.PY)
gg.ImageRectSize = Vector2.new(EF.PW, EF.PH)
gg.Parent = bfx
return gg
end

local vY = ED('CharacterBehindCard', Ux, avw, UDim2.fromOffset(dI, my), vX, false)
local vZ = ED('CharacterInFrontOfCard', Ux, avw, UDim2.fromOffset(dI, my), Uz, false)
local wa = ED('AboveCardEdge', vY, UDim2.fromOffset(0, 0), UDim2.fromOffset(dI, gf + 1), vX, true)
local UA = ED('BelowCardEdge', vZ, UDim2.fromOffset(0, gf - qC), UDim2.fromOffset(dI, my - gf + qC), Uz, true)

local function bfz(bfA)
dI = math.max(1, bfA)
gf = math.floor(dI * EB / gd + 0.5)
my = math.floor(dI * Uv / gd + 0.5)
local avx = UDim2.fromOffset(dI, my)
vY.Size = avx
vZ.Size = avx
wa.Position = UDim2.fromOffset(0, 0)
wa.Size = UDim2.fromOffset(dI, gf + 1)
UA.Position = UDim2.fromOffset(0, gf - qC)
UA.Size = UDim2.fromOffset(dI, my - gf + qC)
end

local avy = EE(wa, vX, ge.Base)
local UB = table.create(#ge.Hair)
for bfB, bfC in ipairs(ge.Hair) do
UB[bfB] = EE(wa, vX + 1, bfC)
end
local EG = EE(wa, vX + 2, ge.Eyes)
local avz = EE(UA, Uz, ge.Front)

local wb, avA, qD = 0, jQ.Playing ~= false, false
local EH, UC, UD

local function EI(UE, jR, bfD, bfE, avB, avC, UF, bfF, avD)
local avE = (jR.U + jR.W / 2) * avB
local avF = (jR.V + jR.H / 2) * avC
local avG, avH = math.cos(UF), math.sin(UF)
local bfG = jR.X + bfD + avE * avG - avF * avH
local bfH = jR.Y + bfE + avE * avH + avF * avG
UE.Position = UDim2.fromScale(bfG / gd, (bfH - bfF) / avD)
UE.Size = UDim2.fromScale(jR.W * avB / gd, jR.H * avC / avD)
UE.Rotation = math.deg(UF)
end

local function UG(UH, wc)
local mz = UH * math.pi * 2 / avt
local EJ = wc and 0 or 3.3 * math.sin(mz) + 1.4 * math.sin(2 * mz + 0.23)
local EK = wc and 0 or 2.6 * math.sin(2 * mz - 0.25)
local UI = gd / dI
local UJ = (gf + 1) * UI
local bfI = (gf - qC) * UI
local bfJ = (my - gf + qC) * UI
EI(avy, ge.Base, EJ, EK, 1, 1, 0, 0, UJ)
for bfK, qE in ipairs(ge.Hair) do
local avI = wc and 0 or 0.72 * math.sin(2 * mz + qE.Phase)
+ 0.28 * math.sin(3 * mz + 1.31 * qE.Phase + 0.3)
EI(UB[bfK], qE, EJ, EK, 1 + qE.Bow * avI, 1, qE.Angle + math.rad(qE.Swing * avI), 0, UJ)
end
EI(EG, ge.Eyes, EJ, EK, 1, 1, 0, 0, UJ)
local avJ = wc and 0 or math.max(avv(UH, 1.98), avv(UH, 5.49))
EG.Visible = avJ > 0
EG.ImageTransparency = 1 - avJ

local avK = wc and 1 or 1 + 0.029 * math.sin(2 * mz - 0.79) + 0.005 * math.sin(4 * mz - 1.1)
local bfL = (ge.Front.Y - EB) * (avK - 1)
EI(avz, ge.Front, EJ, EK + bfL, 1, avK, 0, bfI, bfJ)
end

local function avL()
if EH then EH:Disconnect(); EH = nil end
end
local avM = jP.PreRender or jP.RenderStepped or jP.Heartbeat

local function UK()
avL()
if qD then return end
local avN = mx()
UG(wb, avN)
if avA and not avN and avM then
EH = avM:Connect(function(bfM)
wb = (wb + math.clamp(bfM or 0, 0, 0.1)) % avt
UG(wb, false)
end)
end
end

local mA = {Back = vY, Front = vZ}
function mA:SetPlaying(bfN) avA = bfN == true; UK() end
function mA:SetPosition(avO)
if not qD then vY.Position = avO; vZ.Position = avO end
end
function mA:SetWidth(UL)
if not qD and typeof(UL) == 'number' and UL > 0 then
bfz(UL)
UG(wb, mx())
end
end
function mA:SetAtlas(qF)
if qD or typeof(qF) ~= 'string' or qF == '' then return end
avy.Image = qF; EG.Image = qF; avz.Image = qF
for _, bfO in ipairs(UB) do bfO.Image = qF end
end
function mA:Destroy()
if qD then return end
qD = true
avL()
if UC then UC:Disconnect() end
if UD then UD:Disconnect() end
pcall(function() vY:Destroy() end)
pcall(function() vZ:Destroy() end)
end

pcall(function() UC = Uu:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(UK) end)
UD = Ux.Destroying:Connect(function() mA:Destroy() end)
UK()
return mA
end




local bfP = {
success = Color3.fromRGB(58, 206, 134),
warning = Color3.fromRGB(245, 185, 76),
loading = Color3.fromRGB(245, 185, 76),
error = Color3.fromRGB(240, 88, 108)
}
local avP = {
idle = 'shield',
loading = 'refresh-cw',
success = 'check-circle-2',
warning = 'alert-triangle',
error = 'circle-x'
}

local function avQ(avR)
local bfQ = (avR and avR.Theme) or 'Dark'
local avS = Us[bfQ] or Us.Dark
return (avS and avS.Accent) or Color3.fromRGB(82, 201, 255)
end

local function wd(avT)
if typeof(avT) ~= 'string' then return '' end
return (avT:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function bfR(avU)
if typeof(makefolder) ~= 'function' or typeof(avU) ~= 'string' then return end
local qG = {}
for bfS in avU:gmatch('[^/\\]+') do qG[#qG + 1] = bfS end
if #qG <= 1 then return end
local we = ''
for avV = 1, #qG - 1 do
we = we == '' and qG[avV] or (we .. '/' .. qG[avV])
if typeof(isfolder) ~= 'function' or not isfolder(we) then pcall(makefolder, we) end
end
end



local qH, wf, bfT = 24, 30, 60
local avW = {folder = 'frames60', w = 156, h = 176, edge = 137, pad = 0}
local blU = {folder = 'portrait60', w = 164, h = 185, edge = 144, pad = 2}
local function UM(bfU, avX)
return math.floor(bfU * avX.h / avX.w + 0.5)
end

local function avY(wg)
local avZ = wg.CharacterAsset or wg.CharacterImage or wg.CharacterId
return wg.Character60FPS ~= false and not wg.CharacterUrl and (not avZ or avZ == '')
end

local function awa(awb, awc)
if not avY(awb) then return nil end
local awd = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not awd or typeof(isfile) ~= 'function' then return nil end
local UN = awb.WindowPortrait and {folder='midnight60', w=156,h=176,edge=150,pad=0} or avW
local function awe() return awc.IsClosed or awc.Character end
if not aJ.series(UN.folder, 4, awe) then return nil end
local awf = {}
for UO = 1, qH do
if awe() then return nil end
local bfV = aJ.path('key_character/' .. UN.folder .. string.format('/%02d.png', UO))
local bfW, UP = pcall(awd, bfV)
if not bfW or typeof(UP) ~= 'string' or UP == '' then return nil end
awf[UO] = UP
if UO % 4 == 0 then task.wait() end
end
return awf, UN
end

local function awg(wh, awh, dJ, bfX, awi, bfY)
local qI = K('Frame', {
Name = 'Portrait60', BackgroundTransparency = 1, Active = false,
ClipsDescendants = true, ZIndex = 6, Parent = wh
})
local hM = {Front = qI, IsPortrait60 = true, Renderer = 'Viewport'}
local EL, awj = {}, {}
local awk, awl = dJ.w + 2 * dJ.pad, dJ.h + 2 * dJ.pad
for EM = 0, wf - 1 do
local awm, awn = EM % 6, math.floor(EM / 6)
EL[EM] = Vector2.new(-awm * awk - dJ.pad, -awn * awl - dJ.pad)
awj[EM] = UDim2.fromScale(-awm, -awn)
end

local hN, EN, EO, EP = false, 0, -1, 0
local EQ, UQ, awo, wi
local ey, wj, UR
local jS, US, ER = {}, {}, {}
local ES, qJ
local function wk()
if wj then wj:Destroy(); wj = nil end
if ey then ey:Destroy(); ey = nil end
for _, bfZ in pairs(jS) do bfZ:Destroy() end
table.clear(jS)
qJ, EO = nil, -1
hM.Renderer = 'Viewport'
end


if bfX ~= 'Viewport' and Content then
local bga = pcall(function()
UR = game:GetService('AssetService')
ey = UR:CreateEditableImage({Size = Vector2.new(dJ.w, dJ.h)})
if not ey then return end
wj = K('ImageLabel', {
Name = 'PortraitCanvas', BackgroundTransparency = 1, Active = false, Selectable = false,
Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = qI
})
wj.ImageContent = Content.fromObject(ey)
hM.Renderer = 'Canvas'
end)
if not bga then wk() end
end



local function bgb(wl)
if ER[wl] then return ER[wl] end
local wm = K('ImageLabel', {
Name = 'PortraitPage' .. wl, Size = UDim2.fromScale(6, 5),
BackgroundTransparency = 1, Active = false, Selectable = false,
ScaleType = Enum.ScaleType.Stretch, Image = awh[wl],
ImageTransparency = 1, ZIndex = 6, Parent = qI
})
if dJ.pad > 0 then
wm.Size = UDim2.fromScale(1, 1)
wm.ImageRectSize = Vector2.new(dJ.w, dJ.h)
end
ER[wl] = wm
task.defer(function()
if not hN then pcall(function() game:GetService('ContentProvider'):PreloadAsync({wm}) end) end
end)
return wm
end

local function bgc(jT)
if hN then return end
if not ey then bgb(jT); return end
if jS[jT] or US[jT] then return end
US[jT] = true
local bgd, hO = pcall(function()
return UR:CreateEditableImageAsync(Content.fromUri(awh[jT]))
end)
US[jT] = nil
if not bgd then hO = nil end
if hN or not ey or not qJ or (jT - qJ) % qH > 2 then
if hO then hO:Destroy() end
return
end
if not hO or hO.Size.X ~= awk * 6 or hO.Size.Y ~= awl * 5 then
if hO then hO:Destroy() end
wk()
task.defer(wi)
return
end
jS[jT] = hO
end

local function awp(ET)
qJ = ET
task.defer(function()
if hN or qJ ~= ET then return end
for awq, bge in pairs(jS) do
if (awq - ET) % qH > 2 then
bge:Destroy()
jS[awq] = nil
end
end
for bgf = 0, 2 do
task.spawn(bgc, (ET - 1 + bgf) % qH + 1)
end
end)
end

local function awr(EU)
if EU == EO then return true end
local wn, EV = math.floor(EU / wf) + 1, EU % wf
if qJ ~= wn then awp(wn) end
if ey then
if not jS[wn] then return false end
if not pcall(ey.DrawImage, ey, EL[EV], jS[wn], Enum.ImageCombineType.Overwrite) then
wk()
return false
end
else
local mB = ER[wn]
if not mB or not mB.IsLoaded then return false end
if dJ.pad == 0 then
mB.Position = awj[EV]
else
mB.ImageRectOffset = Vector2.new(-EL[EV].X, -EL[EV].Y)
end
if ES ~= mB then
mB.ImageTransparency = 0
if ES then ES.ImageTransparency = 1 end
ES = mB
end
end
EO = EU
return true
end

local function aws(bgg)

return math.floor(bgg + 0.5 + 1e-6) % (qH * wf)
end
local EW = false
local function EX()
if EQ then EQ:Disconnect(); EQ = nil end
end
local function bgh(awt)
if hN or not wh.Visible or not wh.Parent or wh.Parent.Enabled == false then return end


local bgi = (EW and EO >= 0) and math.clamp(awt, 0, 0.1) * bfT or 0
local awu = (EN + bgi) % (qH * wf)
local bgj = aws(awu)
if awr(bgj) then
EN, EP = awu, 0
if not EW then EX() end
else
EP += awt
if EP >= 3 then
if ey then
wk()
EP = 0
else
EX()
task.defer(function() if not hN then bfY(hM) end end)
end
end
end
end
wi = function()
EX()
if hN then return end
local awv = mx()
EW = awi and not awv
if awv then EN = 0 end
if not EW and awr(aws(EN)) then return end
local bgk = jP.PreRender or jP.RenderStepped or jP.Heartbeat
EQ = bgk:Connect(bgh)
end
function hM:SetWidth(aww) qI.Size = UDim2.fromOffset(aww, UM(aww, dJ)) end
function hM:SetPosition(bgl) qI.Position = bgl end
function hM:SetPlaying(bgm) awi = bgm == true; wi() end
function hM:Destroy()
if hN then return end
hN = true
EX()
if UQ then UQ:Disconnect() end
awo:Disconnect()
wk()
qI:Destroy()
end
awo = wh.Destroying:Connect(function() hM:Destroy() end)
pcall(function() UQ = Uu:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(wi) end)
awp(1)
wi()
return hM
end

function vW.AttachPortrait(mC, awx)
local dK = mC.Root
local wo = {IsClosed = false}
local EY, gh = {}, nil
local function hP(bgn, bgo)
EY[#EY+1] = bgn:Connect(bgo)
end
local function UT()
if wo.IsClosed then return end
wo.IsClosed = true
for _, bgp in ipairs(EY) do bgp:Disconnect() end
table.clear(EY)
if mC.Portrait then mC.Portrait:Destroy(); mC.Portrait = nil end
end
hP(dK.Destroying, UT)
task.spawn(function()
local awy, EZ = awa({WindowPortrait=true}, wo)
if wo.IsClosed then return end
if not awy or not dK.Parent then UT(); return end
local mD = awg(dK, awy, EZ, awx.CharacterRenderer, true, function()
UT()
if dK.Parent then mC:SetPortraitMargin(0) end
end)
mC.Portrait = mD
mD.Front.ZIndex = 10
local UU = K('TextButton', {
Name = 'DragPortrait', Text = '', BackgroundTransparency = 1, AutoButtonColor = false,
Active = true, Selectable = true, ZIndex = 12, Parent = mD.Front
})
local qK, qL, Fa, awz, awA = 0, 0, 0, 0, 0
local function Fb()
local bgq = math.max(0,dK.AbsoluteSize.X - qL - 16)
mD:SetPosition(UDim2.fromOffset(8 + math.floor(qK * bgq + 0.5),-Fa))
end
local function UV()
if wo.IsClosed then return end
local wp = dK.Parent.AbsoluteSize
if wp.X <= 0 or wp.Y <= 0 then wp = Ex.GetViewportSize() end
qL = math.clamp(math.floor(math.min(tonumber(awx.PortraitWidth) or 124,
wp.Y * 0.184, wp.X * 0.29)), 56, 156)
Fa = math.floor(UM(qL,EZ) * EZ.edge / EZ.h)
mD:SetWidth(qL)
UU.Size = UDim2.fromOffset(qL,Fa)
mC:SetPortraitMargin(Fa + 6)
Fb()
end
hP(UU.InputBegan,function(Fc)
if gh then return end
if Fc.UserInputType == Enum.UserInputType.Touch or Fc.UserInputType == Enum.UserInputType.MouseButton1 then
gh, awz, awA = Fc, Fc.Position.X, qK
end
end)
hP(Ez.InputChanged,function(UW)
if not gh then return end
if UW ~= gh and not (gh.UserInputType == Enum.UserInputType.MouseButton1 and UW.UserInputType == Enum.UserInputType.MouseMovement) then return end
qK = math.clamp(awA + (UW.Position.X - awz) / math.max(1,dK.AbsoluteSize.X - qL - 16), 0, 1)
Fb()
end)
hP(Ez.InputEnded,function(UX)
if gh and (UX == gh or (UX.UserInputType == Enum.UserInputType.MouseButton1 and gh.UserInputType == UX.UserInputType)) then gh = nil end
end)
hP(UU.Activated,function(UY)
if UY and (UY.KeyCode == Enum.KeyCode.ButtonA or UY.KeyCode == Enum.KeyCode.Return) then
qK = qK < 0.35 and 0.5 or (qK < 0.65 and 1 or 0)
Fb()
end
end)
hP(dK:GetPropertyChangedSignal('AbsoluteSize'),Fb)
hP(dK:GetPropertyChangedSignal('Visible'),function()
if not dK.Visible then gh = nil end
mD:SetPlaying(dK.Visible)
end)
hP(dK.Parent:GetPropertyChangedSignal('AbsoluteSize'),UV)
if EA.CurrentCamera then hP(EA.CurrentCamera:GetPropertyChangedSignal('ViewportSize'),UV) end
UV()
mD:SetPlaying(dK.Visible)
end)
end


local function bgr(UZ, Va)
local Fd = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
local wq = UZ.CharacterAsset or UZ.CharacterImage or UZ.CharacterId

if typeof(wq) == 'number' or (typeof(wq) == 'string' and wq ~= '') then
local awB = cX.NormalizeRobloxAsset and cX.NormalizeRobloxAsset(tostring(wq))
if awB then Va(awB); return end
local awC = tostring(wq)
if Fd and typeof(isfile) == 'function' then
local bgs, bgt = pcall(isfile, awC)
if bgs and bgt then
local bgu, Vb = pcall(Fd, awC)
if bgu and typeof(Vb) == 'string' and Vb ~= '' then Va(Vb); return end
end
end
end

if Fd and typeof(isfile) == 'function' then
if aJ.fetch('atlas') then
local bgv, Vc = pcall(Fd, aJ.path('key_character/CharacterAtlas.png'))
if bgv and typeof(Vc) == 'string' and Vc ~= '' then Va(Vc) end
end
end
end


local function Vd(mE, bgw, Ve)
mE.Title.Visible = false
local awD = K('Frame', {
Name = 'BtnInner',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, -14, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
Parent = mE.Frame
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, 6),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local awE = K('ImageLabel', {
Name = 'BtnIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'},
Parent = awD
})
if typeof(Ve) == 'string' and Ve ~= '' then
mw:SetIcon(awE, Ve)
end
local bgx = K('TextLabel', {
Name = 'BtnLabel',
LayoutOrder = 2,
Text = bgw or '',
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = Ex.IsMobile and 12 or 13,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = awD
})
mE.Icon = awE
mE.Label = bgx
mE.Frame.AutoButtonColor = false
mE.Frame.Selectable = true
return mE
end






function vW.New(bL, u)
u = typeof(u) == 'table' and u or {}
if qB and qB.Destroy then
pcall(function() qB:Destroy() end)
end
if typeof(u.Theme) == 'string' and Us[u.Theme] and bL and bL.SetTheme then
pcall(bL.SetTheme, bL, u.Theme, true)
end
if typeof(u.Language) == 'string' and u.Language ~= '' and bL and bL.SetLanguage then
pcall(bL.SetLanguage, bL, u.Language)
end

local Fe = bfk.LocalPlayer
local Ff = u.Parent or (bL and bL.UIContainer)
if not Ff then
local bgy, awF = pcall(function() return (gethui or get_hidden_ui)() end)
if bgy and awF then
Ff = awF
else
local bgz, bgA = pcall(function() return game:GetService('CoreGui') end)
Ff = (bgz and bgA) or (Fe and Fe:FindFirstChildOfClass('PlayerGui')) or (Fe and Fe:WaitForChild('PlayerGui', 5))
end
end

local qM = u.Character ~= false and u.ShowCharacter ~= false
local awG = (typeof(u.CharacterSide) == 'string' and u.CharacterSide:lower() == 'right') and 'Right' or 'Left'
local Vf = u.AllowClose ~= false
local awH = u.SaveKey ~= false
local Fg = (typeof(u.SaveFile) == 'string' and u.SaveFile ~= '') and u.SaveFile or 'Rez/saved_key.txt'
local bgB = u.AutoVerifySaved ~= false
local bgC = u.AutoCloseOnSuccess ~= false
local bgD = math.clamp(tonumber(u.SuccessDelay) or 0.55, 0, 3)

local function U(bgE) return cX.Translate(bgE) end
local awI = typeof(u.Title) == 'string' and u.Title ~= '' and u.Title or nil
local awJ = typeof(u.SubTitle) == 'string' and u.SubTitle ~= '' and u.SubTitle or nil
local awK = typeof(u.Description) == 'string' and u.Description ~= '' and u.Description or nil
local awL = typeof(u.Placeholder) == 'string' and u.Placeholder ~= '' and u.Placeholder or nil
local awM = typeof(u.GuideTitle) == 'string' and u.GuideTitle ~= '' and u.GuideTitle or nil

local awN = u.Instructions ~= false and u.Guide ~= false
local mF = nil
local hQ = u.Instructions or u.Guide
if typeof(hQ) == 'table' and #hQ > 0 then
mF = {}
for Vg = 1, math.min(#hQ, 4) do
if typeof(hQ[Vg]) == 'string' and hQ[Vg] ~= '' then
mF[#mF + 1] = hQ[Vg]
end
end
elseif typeof(hQ) == 'string' and hQ ~= '' then
mF = {hQ}
end

local function awO()
if mF then
local awP = {}
for awQ, bgF in ipairs(mF) do
awP[awQ] = tostring(awQ) .. '. ' .. bgF
end
return table.concat(awP, '\n')
end
return '1. ' .. U('KeyGuideStep1') .. '\n2. ' .. U('KeyGuideStep2') .. '\n3. ' .. U('KeyGuideStep3')
end

local cY = {}
if typeof(u.Links) == 'table' and #u.Links > 0 then
for bgG = 1, math.min(#u.Links, 3) do
local gi = u.Links[bgG]
if typeof(gi) == 'table' and typeof(gi.Url) == 'string' and gi.Url ~= '' then
cY[#cY + 1] = {
Title = (typeof(gi.Title) == 'string' and gi.Title ~= '') and gi.Title or U('KeyGetLinkBtn'),
Url = gi.Url,
Icon = (typeof(gi.Icon) == 'string' and gi.Icon ~= '') and gi.Icon or 'copy'
}
end
end
else
local Fh = (typeof(u.DiscordLink) == 'string' and u.DiscordLink ~= '')
and u.DiscordLink
or (u.DiscordLink ~= false and 'https://discord.gg/rezhub' or nil)
local Fi = u.KeyLink or u.GetKeyUrl
if Fi ~= false then
local awR = (typeof(Fi) == 'string' and Fi ~= '') and Fi or Fh
if awR then
cY[#cY + 1] = {LocaleKey = 'KeyGetLinkBtn', Url = awR, Icon = 'copy'}
end
end
if Fh and (#cY == 0 or cY[1].Url ~= Fh or u.DiscordLink ~= nil) then
cY[#cY + 1] = {LocaleKey = 'KeyDiscordBtn', Url = Fh, Icon = 'discord'}
end
end

local Fj = {}
local function bn(Vh) if Vh then Fj[#Fj + 1] = Vh end; return Vh end

local mG = K('ScreenGui', {
Name = tostring(u.Name or 'RezHub_KeyWindow'),
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = math.clamp(tonumber(u.DisplayOrder) or 920, 1, 99999),
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
pcall(function() mG.ScreenInsets = Enum.ScreenInsets.None end)

local Fk = K('Frame', {
Name = 'Scrim',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(6, 9, 14),
BackgroundTransparency = 1,
ZIndex = 1,
Active = true,
Parent = mG
})


local cB = K('Frame', {
Name = 'KeyWindowHost',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ClipsDescendants = false,
ZIndex = 2,
Parent = mG
})
local Fl = K('UIScale', {Name = 'OpenScale', Scale = 1, Parent = cB})



local hR = bfi.AcrylicPaint()
hR.Frame.ZIndex = 1
local Fm = nil
for _, qN in ipairs(hR.Frame:GetChildren()) do
if qN.ClassName == 'ImageLabel' and qN.Image == 'rbxassetid://8992230677' then
qN.Name = 'CardDropShadow'
qN.ZIndex = 0
qN.Parent = cB
Fm = qN
break
end
end

local qO = K('Frame', {
Name = 'KeyCard',
ZIndex = 4,
BackgroundTransparency = 1,
ClipsDescendants = false,
Parent = cB
}, {hR.Frame})


local mH = Ex.TitleBar
local Fn = K('Frame', {
Name = 'HeaderBar',
Size = UDim2.new(1, 0, 0, mH.Height),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 1,
Active = true,
ZIndex = 4,
Parent = qO
}, {
K('Frame', {
Name = 'HeaderDivider',
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})

local Fo = K('Frame', {
Name = 'TitleHolder',
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = Fn
}, {
K('UIListLayout', {
Padding = UDim.new(0, 7),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local Vi = K('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
Image = '',
Visible = false,
Parent = Fo
}, {K('UICorner', {CornerRadius = UDim.new(0, 5)})})
if cX.EnsureDefaultLogoAsset then
task.spawn(function()
local bgH, Vj = pcall(cX.EnsureDefaultLogoAsset)
if bgH and typeof(Vj) == 'string' and Vj ~= '' and Vi.Parent then
Vi.Image = Vj
Vi.Visible = true
end
end)
end
local awS = K('Frame', {
Name = 'TitleTextWrap',
LayoutOrder = 1,
BackgroundTransparency = 1,
Size = UDim2.new(1, -30, 1, 0),
Parent = Fo
})
local bgI = K('TextLabel', {
Name = 'Title',
Text = awI or U('KeyWindowTitle'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 19),
Position = UDim2.new(0, 0, 0.5, -16),
ThemeTag = {TextColor3 = 'Text'},
Parent = awS
})
local bgJ = K('TextLabel', {
Name = 'SubTitle',
Text = awJ or U('KeyWindowSubTitle'),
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
Parent = awS
})

local cZ = nil
if Vf then
local awT = K('ImageLabel', {
Name = 'Icon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(mH.IconSize, mH.IconSize),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'}
})
mw:SetIcon(awT, 'x')
cZ = K('TextButton', {
Name = 'CloseButton',
Size = UDim2.fromOffset(mH.ButtonSize, mH.ButtonSize),
BackgroundTransparency = 0.9,
AutoButtonColor = false,
Selectable = true,
Text = '',
ZIndex = 5,
ThemeTag = {BackgroundColor3 = 'Tab'},
Parent = Fn
}, {
K('UICorner', {CornerRadius = UDim.new(0, mH.ButtonCorner)}),
K('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
awT
})
local _, Fp = cX.SpringMotor(0.9, cZ, 'BackgroundTransparency', true)
bn(cZ.MouseEnter:Connect(function() Fp(0.82) end))
bn(cZ.MouseLeave:Connect(function() Fp(0.9, true) end))
bn(cZ.MouseButton1Down:Connect(function() Fp(0.72) end))
bn(cZ.MouseButton1Up:Connect(function() Fp(0.82) end))
end


local Vk = K('Frame', {
Name = 'ContentPanel',
BackgroundTransparency = 0.08,
ClipsDescendants = true,
ZIndex = 3,
ThemeTag = {BackgroundColor3 = 'Dialog'},
Parent = qO
}, {
K('UICorner', {CornerRadius = UDim.new(0, 10)}),
K('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'DialogBorder'}})
})


local bgK = K('ScrollingFrame', {
Name = 'BodyScroll',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageTransparency = 0.65,
CanvasSize = UDim2.fromScale(0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
Parent = Vk
})


local qP = K('Frame', {
Name = 'BodyStack',
Position = UDim2.fromOffset(14, 12),
Size = UDim2.new(1, -28, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = bgK
}, {
K('UIListLayout', {
Name = 'StackLayout',
FillDirection = Enum.FillDirection.Vertical,
Padding = UDim.new(0, 10),
SortOrder = Enum.SortOrder.LayoutOrder
}),
K('UIPadding', {PaddingBottom = UDim.new(0, 14)})
})




local aS = avs(U('KeyInputLabel'), U('KeyStatusIdle'), qP, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'shield'
})
aS.Frame.Name = 'StatusElement'
aS.Frame.LayoutOrder = 1
aS.Frame.BackgroundTransparency = 0.88
aS.Border.Transparency = 0.45




local Fq = K('Frame', {
Name = 'KeyInputCard',
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'},
Parent = qP
}, {
K('UICorner', {CornerRadius = UDim.new(0, Ex.Card.Radius)}),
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

local bgL = K('TextLabel', {
Name = 'InputTitle',
LayoutOrder = 1,
Text = U('KeyInputLabel'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 18),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = Fq
})
local bgM = K('TextLabel', {
Name = 'InputDescription',
LayoutOrder = 2,
Text = awK or U('KeyInputPlaceholder'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'},
Parent = Fq
})


local bgN = K('Frame', {
Name = 'TextboxSlot',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 38),
BackgroundTransparency = 1,
Parent = Fq
})
local aA = bfj(bgN, true)
aA.Frame.Size = UDim2.fromScale(1, 1)
aA.Frame.Position = UDim2.fromOffset(0, 0)
aA.Input.Text = typeof(u.DefaultKey) == 'string' and u.DefaultKey or ''
aA.Input.PlaceholderText = awL or U('KeyInputPlaceholder')
aA.Input.ClearTextOnFocus = false
aA.Input.Selectable = true
aA.Input.TextSize = 13
aA.Container.Position = UDim2.fromOffset(30, 0)
aA.Container.Size = UDim2.new(1, -60, 1, 0)

local Vl = K('ImageLabel', {
Name = 'KeyIcon',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = aA.Frame
})
mw:SetIcon(Vl, 'key')

local Vm = K('TextButton', {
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
Parent = aA.Frame
}, {
K('UICorner', {CornerRadius = UDim.new(0, 5)})
})
local bgO = K('ImageLabel', {
Name = 'ClearIcon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(11, 11),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = Vm
})
mw:SetIcon(bgO, 'x')


local Fr = (typeof(getclipboard) == 'function' and getclipboard)
or (typeof(readclipboard) == 'function' and readclipboard)
or nil
local awU = K('Frame', {
Name = 'VerifyRow',
LayoutOrder = 4,
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
Parent = Fq
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local fn = Vd(Ut('', awU, true), U('KeyVerifyBtn'), 'shield-check')
fn.Frame.Name = 'VerifyKeyButton'
fn.Frame.LayoutOrder = 1
fn.Frame.Size = Fr and UDim2.new(0.74, -4, 0, 36) or UDim2.new(1, 0, 0, 36)
fn.Label.FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
local Vn = fn.Frame:FindFirstChildOfClass('UIStroke')
if Vn then
cX.OverrideTag(Vn, {Color = 'Accent'})
Vn.Transparency = 0.22
end
cX.OverrideTag(fn.Icon, {ImageColor3 = 'Accent'})

local jU = nil
if Fr then
jU = Vd(Ut('', awU, true), U('KeyPasteBtn'), 'copy')
jU.Frame.Name = 'PasteButton'
jU.Frame.LayoutOrder = 2
jU.Frame.Size = UDim2.new(0.26, -4, 0, 36)
end




local bgP = K('Frame', {
Name = 'LinksRow',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, #cY > 0 and 34 or 0),
Visible = #cY > 0,
BackgroundTransparency = 1,
Parent = qP
}, {
K('UIListLayout', {
Name = 'LinksLayout',
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local qQ = {}
for awV, Fs in ipairs(cY) do
local qR = Vd(Ut('', bgP, true), Fs.Title or U(Fs.LocaleKey), Fs.Icon)
qR.Frame.Name = 'LinkButton_' .. awV
qR.Frame.LayoutOrder = awV
qR.Frame.Size = UDim2.new(1 / #cY, -math.floor(8 * (#cY - 1) / #cY), 0, 34)
qQ[#qQ + 1] = {
Button = qR.Frame,
Icon = qR.Icon,
Label = qR.Label,
Item = Fs,
CopySeq = 0
}
end




local jV = nil
if awN then
jV = avs(awM or U('KeyGuideTitle'), awO(), qP, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'info'
})
jV.Frame.Name = 'GuideElement'
jV.Frame.LayoutOrder = 4
jV.Frame.BackgroundTransparency = 0.88
jV.Border.Transparency = 0.48
end




local H = {
Gui = mG,
Root = cB,
Card = qO,
Input = aA.Input,
Character = nil,
Verified = avr.new(),
Closed = avr.new(),
IsVerified = false,
IsClosed = false
}
local awW = 'idle'
local mI = false
local Ft = nil
local aT = nil
local Fu = true
local gj = qM and avY(u) and avW or nil
local Vo = 0
local Vp = UDim2.fromOffset(0, 0)
local qS = 0
local awX = false
local qT = Vector2.new(0, 0)

local function awY()
local Fv = EA.CurrentCamera
if Fv and Fv.ViewportSize.X > 0 and Fv.ViewportSize.Y > 0 then
return Fv.ViewportSize
end
return Vector2.new(1280, 720)
end

local function awZ(gk, bgQ, bgR)
local axa, axb = bgQ * 0.5, bgR * 0.5
local bgS = math.min(gk.X * 0.5, axa + 8)
local bgT = math.max(gk.X * 0.5, gk.X - axa - 8)
local bgU = math.min(gk.Y * 0.5, axb + 8)
local bgV = math.max(gk.Y * 0.5, gk.Y - axb - 8)
local axc = math.clamp(gk.X * 0.5 + qT.X, bgS, bgT)
local axd = math.clamp(gk.Y * 0.5 + qT.Y, bgU, bgV)
qT = Vector2.new(axc - gk.X * 0.5, axd - gk.Y * 0.5)
cB.Position = UDim2.fromOffset(math.floor(axc + 0.5), math.floor(axd + 0.5))
end

local function qU()
if H.IsClosed then return end
local hS = awY()
local Vq = hS.Y < 520 or hS.X < 520
local jW = Vq
and math.clamp(hS.X - 28, 310, 480)
or math.clamp(math.floor(hS.X * 0.39), 448, 496)
local gl = 0
if qM then
if hS.Y < 520 then
gl = math.clamp(math.floor(hS.Y * 0.25), 84, 114)
elseif hS.X < 520 then
gl = math.clamp(math.floor(jW * 0.28), 86, 118)
else
local bgW = gj and gj.w or 158
gl = math.clamp(math.floor((tonumber(u.CharacterWidth) or bgW) + 0.5), 112, 196)
end
end
if gj then
qS = math.floor(UM(gl, gj) * gj.edge / gj.h)
else
qS = math.floor(gl * avu + 0.5)
end
local Fw = Vq and 42 or 48
local Vr = qP.AbsoluteSize.Y
local bgX = awN and 342 or 246
local bgY = (Vr and Vr > 120) and Vr or bgX
local bgZ = math.max(216, hS.Y - qS - 18)
local Fx = math.min(Fw + 14 + bgY + 14, bgZ)

local axe = qS + Fx
cB.Size = UDim2.fromOffset(jW, axe)
qO.Position = UDim2.fromOffset(0, qS)
qO.Size = UDim2.fromOffset(jW, Fx)
if Fm then
Fm.Position = UDim2.fromOffset(math.floor(jW * 0.5), qS + math.floor(Fx * 0.5))
Fm.Size = UDim2.fromOffset(jW + 120, Fx + 116)
end
Fn.Size = UDim2.new(1, 0, 0, Fw)
Vk.Position = UDim2.fromOffset(10, Fw + 6)
Vk.Size = UDim2.new(1, -20, 1, -(Fw + 16))


local bha = awG == 'Right' and (jW - gl - 8) or 8
Vo = gl
Vp = UDim2.fromOffset(bha, 0)
if aT then
aT:SetWidth(gl)
aT:SetPosition(Vp)
end


local axf = Vf and (mH.ButtonSize + 18) or 14
local bhb = qM and (math.floor(gl * bfl) + 16) or 14
local Fy, Vs
if awG == 'Right' then
Fy = axf
Vs = qM and (gl + 14) or 14
if cZ then
cZ.AnchorPoint = Vector2.new(0, 0.5)
cZ.Position = UDim2.new(0, 10, 0.5, 0)
end
else
Fy = bhb
Vs = axf
if cZ then
cZ.AnchorPoint = Vector2.new(1, 0.5)
cZ.Position = UDim2.new(1, -10, 0.5, 0)
end
end
Fo.Position = UDim2.fromOffset(Fy, 0)
Fo.Size = UDim2.new(0, math.max(100, jW - Fy - Vs), 1, 0)


local Fz = math.max(1, #qQ)
for bhc, FA in ipairs(qQ) do
if Fz == 2 and Vq then
local bhd = bhc == 1 and 0.60 or 0.40
FA.Button.Size = UDim2.new(bhd, -4, 0, 34)
FA.Label.TextSize = 11
else
FA.Button.Size = UDim2.new(1 / Fz, -math.floor(8 * (Fz - 1) / Fz), 0, 34)
FA.Label.TextSize = 13
end
end

if not awX then qT = Vector2.new(0, 0) end
awZ(hS, jW, axe)
end

bn(qP:GetPropertyChangedSignal('AbsoluteSize'):Connect(qU))




local function axg()
if Ft then Ft:Disconnect(); Ft = nil end
if aS.IconImage then aS.IconImage.Rotation = 0 end
end

local function hT(Vt, Vu)
if H.IsClosed then return end
local qV = (typeof(Vu) == 'string' and avP[Vu]) and Vu or 'idle'
awW = qV
local Vv = qV == 'idle' and avQ(bL) or bfP[qV]
if aS.IconImage then
mw:SetIcon(aS.IconImage, avP[qV])
aS.IconImage.ImageColor3 = Vv
end
if aS.IconHolder then
local axh = aS.IconHolder:FindFirstChildOfClass('UIStroke')
if axh then axh.Color = Vv end
aS.IconHolder.BackgroundColor3 = Vv
aS.IconHolder.BackgroundTransparency = 0.84
end
if typeof(Vt) == 'string' and Vt ~= '' then
aS:SetDesc(Vt)
end
local bhe = {
idle = U('KeyInputLabel'),
loading = U('KeyVerifyingBtn'),
success = 'OK',
warning = 'Notice',
error = 'Error'
}
aS:SetTitle(bhe[qV] or U('KeyInputLabel'))
axg()
if qV == 'loading' and aS.IconImage and not mx() then
local axi = jP.RenderStepped or jP.Heartbeat
if axi then
Ft = axi:Connect(function(bhf)
aS.IconImage.Rotation = (aS.IconImage.Rotation + (bhf or 0) * 280) % 360
end)
end
end
end

local function axj()
if mx() or H.IsClosed then return end
task.spawn(function()
local FB = cB.Position
for _, bhg in ipairs({-7, 7, -5, 5, -2, 0}) do
if H.IsClosed or not cB.Parent then return end
cB.Position = UDim2.new(FB.X.Scale, FB.X.Offset + bhg, FB.Y.Scale, FB.Y.Offset)
task.wait(0.032)
end
end)
end

if bL and bL.ThemeChanged then
bn(bL.ThemeChanged:Connect(function()
if awW == 'idle' then
local Vw = avQ(bL)
if aS.IconImage then aS.IconImage.ImageColor3 = Vw end
if aS.IconHolder then
local axk = aS.IconHolder:FindFirstChildOfClass('UIStroke')
if axk then axk.Color = Vw end
aS.IconHolder.BackgroundColor3 = Vw
end
end
end))
end

if bL and bL.LanguageChanged then
bn(bL.LanguageChanged:Connect(function()
if H.IsClosed then return end
if not awI then bgI.Text = U('KeyWindowTitle') end
if not awJ then bgJ.Text = U('KeyWindowSubTitle') end
bgL.Text = U('KeyInputLabel')
if not awK then bgM.Text = U('KeyInputPlaceholder') end
if not awL then aA.Input.PlaceholderText = U('KeyInputPlaceholder') end
fn.Label.Text = mI and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
if jU then jU.Label.Text = U('KeyPasteBtn') end
if jV then
if not awM then jV:SetTitle(U('KeyGuideTitle')) end
if not mF then jV:SetDesc(awO()) end
end
for _, Vx in ipairs(qQ) do
if Vx.Item.LocaleKey then Vx.Label.Text = U(Vx.Item.LocaleKey) end
end
end))
end




local function axl()
Vm.Visible = aA.Input.Text ~= ''
end
axl()
bn(aA.Input:GetPropertyChangedSignal('Text'):Connect(axl))

bn(aA.Input.Focused:Connect(function()
cX.OverrideTag(Vl, {ImageColor3 = 'Accent'})
end))
bn(aA.Input.FocusLost:Connect(function(bhh)
cX.OverrideTag(Vl, {ImageColor3 = 'SubText'})
if bhh and not mI and not H.IsVerified then
H:Verify()
end
end))

bn(Vm.Activated:Connect(function()
if mI then return end
aA.Input.Text = ''
hT(U('KeyStatusIdle'), 'idle')
pcall(function() aA.Input:CaptureFocus() end)
end))

if jU and Fr then
bn(jU.Frame.Activated:Connect(function()
if mI then return end
local bhi, Vy = pcall(Fr)
if bhi and typeof(Vy) == 'string' and wd(Vy) ~= '' then
aA.Input.Text = wd(Vy)
end
end))
end

for _, ez in ipairs(qQ) do
bn(ez.Button.Activated:Connect(function()
local axm = ez.Item.Url
local bhj = cX.CopyToClipboard(axm)
ez.CopySeq += 1
local bhk = ez.CopySeq
if bhj then
mw:SetIcon(ez.Icon, 'check')
ez.Label.Text = U('KeyCopiedBtn')
if not mI and not H.IsVerified then
hT(U('KeyStatusCopied'), 'idle')
end
task.delay(1.8, function()
if H.IsClosed or ez.CopySeq ~= bhk then return end
mw:SetIcon(ez.Icon, ez.Item.Icon)
ez.Label.Text = ez.Item.Title or U(ez.Item.LocaleKey)
end)
else
hT(string.format(U('KeyStatusClipboardErr'), tostring(axm)), 'warning')
end
end))
end


local Vz, VA = false, nil
local VB, axn = Vector2.new(0, 0), Vector2.new(0, 0)
bn(Fn.InputBegan:Connect(function(mJ)
if mJ.UserInputType == Enum.UserInputType.MouseButton1 or mJ.UserInputType == Enum.UserInputType.Touch then
Vz = true
VA = mJ
VB = Vector2.new(mJ.Position.X, mJ.Position.Y)
axn = qT
bn(mJ.Changed:Connect(function()
if mJ.UserInputState == Enum.UserInputState.End then
Vz = false
VA = nil
end
end))
end
end))
bn(Ez.InputChanged:Connect(function(FC)
if Vz and (FC.UserInputType == Enum.UserInputType.MouseMovement or FC == VA) then
awX = true
qT = axn + Vector2.new(FC.Position.X - VB.X, FC.Position.Y - VB.Y)
awZ(awY(), cB.AbsoluteSize.X, cB.AbsoluteSize.Y)
end
end))




local FD = Instance.new('BindableEvent')
local VC = nil

local function qW(bhl)
if H.IsClosed then return end
H.IsClosed = true
if qB == H then qB = nil end
axg()
if aT then aT:SetPlaying(false) end
for _, bhm in ipairs(Fj) do pcall(function() bhm:Disconnect() end) end
table.clear(Fj)

local function axo()
if aT then
aT:Destroy()
aT = nil
H.Character = nil
end
if hR and hR.Model then
pcall(function() hR.Model:Destroy() end)
end
pcall(function() mG:Destroy() end)
H.Closed:Fire(H.IsVerified)
FD:Fire(H.IsVerified, VC)
task.defer(function() pcall(function() FD:Destroy() end) end)
if typeof(u.OnClose) == 'function' then
task.defer(u.OnClose, H.IsVerified)
end
end

if bhl or mx() then
axo()
else
local axp = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
pcall(function()
Ey:Create(Fk, axp, {BackgroundTransparency = 1}):Play()
Ey:Create(Fl, axp, {Scale = 0.94}):Play()
end)
task.delay(0.19, axo)
end
end

local function bhn(axq)
local qX = u.Keys
if typeof(qX) == 'string' then qX = {qX} end
if typeof(qX) ~= 'table' or #qX == 0 then return nil end
local axr = u.CaseInsensitive == true
local bho = axr and axq:lower() or axq
for _, VD in ipairs(qX) do
if typeof(VD) == 'string' then
local bhp = axr and VD:lower() or VD
if bho == bhp then return true end
end
end
return false
end

local function VE(VF)
mI = VF
fn.Frame.Active = not VF
fn.Label.Text = VF and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
end

function H:SetStatus(bhq, bhr) hT(bhq, bhr) end
function H:GetKey() return wd(aA.Input.Text) end
function H:SetKey(axs)
if H.IsClosed then return end
aA.Input.Text = typeof(axs) == 'string' and axs or ''
end
function H:SetCharacterAsset(VG)
if H.IsClosed or not qM then return end
if typeof(VG) ~= 'string' and typeof(VG) ~= 'number' then return end
local axt = tostring(VG)
local FE = (cX.NormalizeRobloxAsset and cX.NormalizeRobloxAsset(axt)) or axt
if typeof(FE) ~= 'string' or FE == '' then return end
if gj then
if aT then aT:Destroy() end
gj, aT, H.Character = nil, nil, nil
qU()
end
if aT then
aT:SetAtlas(FE)
else
aT = bfq(cB, FE, {
Width = Vo > 0 and Vo or 158,
Position = Vp,
BackZIndex = 1,
FrontZIndex = 6,
Playing = Fu
})
H.Character = aT
end
end
function H:SetCharacterPlaying(bhs)
Fu = bhs == true
if aT then aT:SetPlaying(Fu) end
end

function H:Verify(axu)
if H.IsClosed or mI or H.IsVerified then return false end
if typeof(axu) == 'string' then aA.Input.Text = axu end
local hU = wd(aA.Input.Text)
if hU == '' then
hT(U('KeyStatusEmpty'), 'warning')
axj()
pcall(function() aA.Input:CaptureFocus() end)
return false
end
VE(true)
hT(U('KeyStatusChecking'), 'loading')

task.spawn(function()
local wr, hV = false, nil
if typeof(u.Validate) == 'function' then
local bht, jX, axv = pcall(u.Validate, hU, H)
if not bht then
wr, hV = false, tostring(jX)
elseif typeof(jX) == 'table' then
wr = jX.Valid == true or jX.Success == true or jX.Ok == true
hV = jX.Message or jX.Reason
else
wr = jX == true
hV = typeof(axv) == 'string' and axv or nil
end
else
local axw = bhn(hU)
wr = (axw == nil) and true or axw
end

if H.IsClosed then return end
if wr then
H.IsVerified = true
VC = hU
VE(false)
fn.Frame.Active = false
hT((typeof(hV) == 'string' and hV ~= '') and hV or U('KeyStatusValid'), 'success')
if awH and typeof(writefile) == 'function' then
bfR(Fg)
pcall(writefile, Fg, hU)
end
H.Verified:Fire(hU)
if typeof(u.OnSuccess) == 'function' then task.defer(u.OnSuccess, hU) end
if bgC then
task.delay(bgD, function()
if not H.IsClosed then qW(false) end
end)
else
FD:Fire(true, hU)
end
else
VE(false)
local axx = (typeof(hV) == 'string' and hV ~= '') and hV or U('KeyStatusInvalid')
hT(axx, 'error')
axj()
if typeof(u.OnFail) == 'function' then task.defer(u.OnFail, hU, axx) end
end
end)
return true
end

function H:Close() qW(false) end
function H:Destroy() qW(true) end
function H:Wait()
if H.IsClosed or H.IsVerified then return H.IsVerified, VC end
return FD.Event:Wait()
end

bn(fn.Frame.Activated:Connect(function() H:Verify() end))
if cZ then bn(cZ.Activated:Connect(function() qW(false) end)) end
bn(Ez.InputBegan:Connect(function(bhu, bhv)
if Vf and not bhv and bhu.KeyCode == Enum.KeyCode.Escape then qW(false) end
end))

local axy = EA.CurrentCamera
if axy then bn(axy:GetPropertyChangedSignal('ViewportSize'):Connect(qU)) end
bn(mG.Destroying:Connect(function()
if not H.IsClosed then qW(true) end
end))

qB = H
mG.Parent = Ff
if hR and hR.AddParent then
pcall(hR.AddParent, qO)
end
qU()

if mx() then
Fk.BackgroundTransparency = 0.42
Fl.Scale = 1
else
Fk.BackgroundTransparency = 1
Fl.Scale = 0.92
local axz = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
pcall(function()
Ey:Create(Fk, axz, {BackgroundTransparency = 0.42}):Play()
Ey:Create(Fl, axz, {Scale = 1}):Play()
end)
end

if qM then
local function axA()
bgr(u, function(bhw)
if not H.IsClosed and cB.Parent and not aT then
H:SetCharacterAsset(bhw)
end
end)
end
task.spawn(function()
local axB, axC = awa(u, H)
if H.IsClosed or not cB.Parent or aT then return end
if not axB then axA(); return end
gj = axC
aT = awg(cB, axB, axC, u.CharacterRenderer, Fu, function(axD)
if H.IsClosed or aT ~= axD then return end
axD:Destroy()
gj, aT, H.Character = nil, nil, nil
qU()
axA()
end)
H.Character = aT
qU()
end)
end

if awH and aA.Input.Text == '' and typeof(isfile) == 'function' and typeof(readfile) == 'function' then
local bhx, bhy = pcall(isfile, Fg)
if bhx and bhy then
local bhz, bhA = pcall(readfile, Fg)
local VH = bhz and wd(bhA) or ''
if VH ~= '' then
aA.Input.Text = VH
if bgB and (typeof(u.Validate) == 'function' or u.Keys ~= nil) then
task.delay(0.18, function()
if not H.IsClosed and not H.IsVerified then H:Verify(VH) end
end)
else
hT(U('KeyStatusSavedLoaded'), 'idle')
end
end
end
end

return H
end

vW.CharacterSeamPerWidth = avu
vW.CharacterAspectRatio = gd / Uv
return vW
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





local FF, FG, axE, bhB, ws, axF, bhC = Gm.insert, Gm.remove, Gm.freeze or function(bhD)
return bhD
end, ayY.wrap, Gj.sub, Gj.match, Gj.gmatch
if Ws and ws(Ws, 1, 4) == 'Lune' then
local bhE, axG = aza(Go, '@lune/task')
if bhE and axG then
Gk = axG
end
end
local bhF = Gk and Gk.defer
local bhG, bhH, VI, axH, axI, axJ, axK, FH, hW = bhF or function(bhI, ...)
bhB(bhI)(...)
end, {
[1] = 'Folder',
[2] = 'ModuleScript',
[3] = 'Script',
[4] = 'LocalScript',
[5] = 'StringValue'
}, {}, {}, {}, {}, {}, {}, {}
local bhJ, axL = {
GetFullName = {
{},
function(axM)
local VJ, FI = axM.Name, axM.Parent
while FI do
VJ = FI.Name .. '.' .. VJ
FI = FI.Parent
end
return VJ
end
},
GetChildren = {
{},
function(bhK)
local axN = {}
for bhL in cm, hW[bhK] do
FF(axN, bhL)
end
return axN
end
},
GetDescendants = {
{},
function(bhM)
local VK = {}
for axO in cm, hW[bhM] do
FF(VK, axO)
for _, bhN in cm, axO:GetDescendants() do
FF(VK, bhN)
end
end
return VK
end
},
FindFirstChild = {
{'string', 'boolean?'},
function(bhO, axP, bhP)
local axQ = hW[bhO]
for axR in cm, axQ do
if axR.Name == axP then
return axR
end
end
if bhP then
for bhQ in cm, axQ do
return bhQ:FindFirstChild(axP, true)
end
end
end
},
FindFirstAncestor = {
{'string'},
function(bhR, bhS)
local wt = bhR.Parent
while wt do
if wt.Name == bhS then
return wt
end
wt = wt.Parent
end
end
},
WaitForChild = {
{'string', 'number?'},
function(bhT, bhU)
return bhT:FindFirstChild(bhU)
end
}
}, {}
for axS, axT in cm, bhJ do
local bhV, bhW, axU = axT[1], axT[2], {}
for bhX, bhY in cm, bhV do
local bhZ, bia = axF(bhY, '^([^%?]+)(%??)')
axU[bhX] = {bhZ, bia}
end
axL[axS] = function(axV, ...)
if not hW[axV] then
cC("Expected ':' not '.' calling member function " .. axS, 2)
end
local bib = {...}
for axW, axX in cm, axU do
local VL = bib[axW]
local VM, VN, axY = Wr(VL), axX[1], axX[2]
if VL == nil and not axY then
cC('Argument ' .. VL .. ' missing or nil', 3)
end
if VN ~= 'any' and VM ~= VN and not (VM == 'nil' and axY) then
cC('Argument ' .. axW .. ' expects type "' .. VN .. '", got "' .. VM .. '"', 2)
end
end
return bhW(axV, ...)
end
end

local function axZ(FJ, FK, qY)
local aya, ayb = (Gl({}, {__mode = 'k'}))

local function ayc(bic)
cC(bic .. ' is not a valid (virtual) member of ' .. FJ .. ' "' .. FK .. '"', 3)
end

local function bid(bie)
cC('Unable to assign (virtual) property ' .. bie .. '. Property is read only', 3)
end
local mK, wu = {}, {}
wu.__metatable = false
wu.__index = function(blV, mL)
if mL == 'ClassName' then
return FJ
elseif mL == 'Name' then
return FK
elseif mL == 'Parent' then
return qY
elseif FJ == 'StringValue' and mL == 'Value' then
return ayb
else
local ayd = axL[mL]
if ayd then
return ayd
end
end
for aye in cm, aya do
if aye.Name == mL then
return aye
end
end
ayc(mL)
end
wu.__newindex = function(blW, qZ, ra)
if qZ == 'ClassName' then
bid(qZ)
elseif qZ == 'Name' then
FK = ra
elseif qZ == 'Parent' then
if ra == mK then
return
end
if qY ~= nil then
hW[qY][mK] = nil
end
qY = ra
if ra ~= nil then
hW[ra][mK] = true
end
elseif FJ == 'StringValue' and qZ == 'Value' then
ayb = ra
else
ayc(qZ)
end
end
wu.__tostring = function()
return FK
end
Gl(mK, wu)
hW[mK] = aya
if qY ~= nil then
hW[qY][mK] = true
end
return mK
end

local function ayf(FL, bif)
local big, bih, FM, ayg = FL[1], FL[2], FL[3], FL[4]
local ayh = bhH[bih]
local bii = FM and FG(FM, 1) or ayh
local FN = axZ(ayh, bii, bif)
VI[big] = FN
if FM then
for bij, bik in cm, FM do
FN[bij] = bik
end
end
if ayg then
for _, bil in cm, ayg do
ayf(bil, FN)
end
end
return FN
end
local VO = axZ('Folder', '[' .. Wq .. ']')
for _, bim in cm, ayW do
ayf(bim, VO)
end
for ayi, bin in cm, ayV do
local FO = VI[ayi]
axH[FO] = bin
axI[FO] = ayi
local ayj = FO.ClassName
if ayj == 'LocalScript' or ayj == 'Script' then
FF(axK, FO)
end
end

local function FP(rb)
local VP, ayk = rb.ClassName, axJ[rb]
if ayk and VP == 'ModuleScript' then
return Gn(ayk)
end
local ayl = axH[rb]

local function aym(FQ)
FQ = azb(FQ)
local ayn, FR, ayo = rb:GetFullName(), axF(FQ, '[^:]+:(%d+): (.+)')
if not FR or not Wt then
return ayn .. ':*: ' .. (ayo or FQ)
end
FR = azc(FR)
local bio = axI[rb]
local bip = Wt[bio]
local VQ = FR - bip + 1
if VQ < 0 then
VQ = '?'
end
return ayn .. ':' .. VQ .. ': ' .. ayo
end
if VP == 'LocalScript' or VP == 'Script' then
local biq, bir = Gp(ayl, function(bis)
return ai(bis, 2)
end)
if not biq then
cC(aym(bir), 0)
end
else
local FS = {
Gp(ayl, function(bit)
return ai(bit, 2)
end)
}
local biu = FG(FS, 1)
if not biu then
local biv = FG(FS, 1)
cC(aym(biv), 0)
end
axJ[rb] = FS
return Gn(FS)
end
end

function g(biw)
local FT = VI[biw]

local function bix(biy, ...)
local VR = {
Gp(biy, function(biz)
return ai(biz, 2)
end, ...)
}
local biA = FG(VR, 1)
if not biA then
cC(VR[1], 3)
end
return Gn(VR)
end
local biB = axE(Gl({}, {
__index = FH,
__newindex = function(blX, biC, biD)
FH[biC] = biD
end,
__len = function()
return #FH
end,
__iter = function()
return cm, FH
end
}))
local biE, biF = axE {
version = ayX,
envname = Wq,
shared = biB,
script = ayZ,
require = Go
}, FT

local function biG(da, ...)
local ayp, ayq, ayr = Wr(da), 'Attempted to call require with a non-ModuleScript', 'Attempted to call require with self'
if ayp == 'table' and hW[da] then
if da.ClassName ~= 'ModuleScript' then
cC(ayq, 2)
elseif da == FT then
cC(ayr, 2)
end
return FP(da)
elseif ayp == 'string' and ws(da, 1, 1) ~= '@' then
if #da == 0 then
cC('Attempted to call require with empty string', 2)
end
local mM = FT
if ws(da, 1, 1) == '/' then
mM = VO
elseif ws(da, 1, 2) == './' then
da = ws(da, 3)
end
local ays
for mN in bhC(da, '([^/]*)/?') do
local FU = mN
if mN == '..' then
FU = 'Parent'
end
if FU ~= '' then
local FV = mM:FindFirstChild(FU)
if not FV then
local ayt = mM.Parent
if ayt then
FV = ayt:FindFirstChild(FU)
end
end
if FV then
mM = FV
elseif mN ~= ays and mN ~= 'init' and mN ~= 'init.server' and mN ~= 'init.client' then
cC('Virtual script path "' .. da .. '" not found', 2)
end
end
ays = mN
end
if mM.ClassName ~= 'ModuleScript' then
cC(ayq, 2)
elseif mM == FT then
cC(ayr, 2)
end
return FP(mM)
end
return bix(Go, da, ...)
end
return biE, biF, biG
end
for _, biH in cm, axK do
bhG(FP, biH)
end
return FP(VO:GetChildren()[1])

end
local ayu = ayS()
ayu.NightMedia = aJ
return ayu
