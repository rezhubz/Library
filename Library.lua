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

local function axY(axZ, FJ, mF)
local mG = "Rez/cache/night/" .. FJ .. "/"
local gi = { root = mG, version = FJ, icons = {} }
if mF.icons then
for _, aya in ipairs(mF.icons.files) do
local VC = aya[1]:match("^icons/([%w_%-]+)%.png$")
if VC then gi.icons[VC] = true end
end
end
local FK, FL, FM, VD = {}, {}, {}, {}
local function ayb(ayc)
local jR = ""
for VE in ayc:gmatch("([^/]+)/") do
jR = jR == "" and VE or jR .. "/" .. VE
if not VD[jR] then
if not isfolder(jR) then makefolder(jR) end
VD[jR] = true
end
end
end
local function VF(qU, wm)
if wm:sub(-5) == ".webm" then return qU:sub(1,4) == "\026\069\223\163" end
if wm:sub(-4) == ".png" then return qU:sub(1,8) == "\137PNG\r\n\26\n" end
if wm:sub(-4) == ".jpg" then return qU:sub(1,3) == "\255\216\255" end
return wm:sub(-5) == ".webp" and qU:sub(1,4) == "RIFF" and qU:sub(9,12) == "WEBP"
end
local VG, wn = {}, {}
local function VH(wo, FN, VI)
if type(wo) ~= "string" or #wo ~= FN.size then return false end
if type(crypt) == "table" and type(crypt.hash) == "function" then
local ayd, FO = pcall(crypt.hash, wo, "sha256")
if ayd and type(FO) == "string" and #FO == 64 then
return FO:lower() == FN.hash
end
end
if VI then return VI(wo, true) == FN.hash end
return true
end
local function aye(VJ, ayf)
local VK = {}
for VL, VM in ipairs(VJ.files) do
local FP = mG .. VM[1]
if not isfile(FP) then return false end
local wp = readfile(FP)
if type(wp) ~= "string" or #wp ~= VM[2] or not VF(wp,FP) then return false end
VK[VL] = wp
if VL % 32 == 0 then task.wait() end
end
return VH(table.concat(VK), VJ, ayf)
end
local function ayg(ayh, mH, VN)
local FQ = mG .. ayh .. ".ready"
if isfile(FQ) and readfile(FQ) == mH.hash then
local ayi, ayj = pcall(aye, mH, VN)
if ayi and ayj then return true end
end
local FR = game:HttpGet(axZ .. mH.file)
if not VH(FR, mH, VN) then return false end
local wq = 1
for ayk, VO in ipairs(mH.files) do
local qV, VP = mG .. VO[1], VO[2]
local FS = FR:sub(wq, wq + VP - 1)
if not VF(FS, qV) then return false end
ayb(qV)
writefile(qV, FS)
if not isfile(qV) or readfile(qV) ~= FS then return false end
wq += VP
if ayk % 32 == 0 then task.wait() end
end
if wq ~= #FR + 1 then return false end
writefile(FQ, mH.hash)
return true
end
function gi.fetch(ck, wr)
if not mF[ck] or type(isfile) ~= "function" or type(readfile) ~= "function"
or type(writefile) ~= "function" or type(makefolder) ~= "function" or type(isfolder) ~= "function"
or type(getcustomasset or getsynasset) ~= "function" then return false end
while FL[ck] do task.wait(.1) end
if VG[ck] or (FK[ck] and not wr) then return true end
if FM[ck] and not wr then return false end
FL[ck] = true
local ayl, aym = pcall(ayg, ck, mF[ck], wr)
FL[ck] = nil
if ayl and aym then
FK[ck], FM[ck] = true, nil
if wr then VG[ck] = true end
return true
end
FM[ck], FK[ck] = true, nil
warn("[Rez Hub] Missing or damaged media pack: " .. ck)
return false
end
function gi.preload(VQ, VR, ayn)
assert(type(VQ) == "function")
local qW, ws, FT = 0, 0, {}
for ayo, ayp in pairs(mF) do
qW += #ayp.files
table.insert(FT,ayo)
end
table.sort(FT)
for _,mI in ipairs(FT) do
if ayn() then return false,mI end
VR(ws,qW,mI)
if not gi.fetch(mI,VQ) then return false,mI end
ws += #mF[mI].files
VR(ws,qW,mI)
task.wait()
end
return ws == qW and qW > 0
end

function gi.asset(hR, FU)
if FU then wn[hR] = nil end
if wn[hR] then return wn[hR] end
local VS = (FU and getsynasset) or getcustomasset or getsynasset
local wt = hR
if FU and hR:sub(-5) == ".webm" and VS == getcustomasset then

local VT = hR:match("/videos/(scene%-%d+%.webm)$")
if VT then
wt = mG .. "videos/retry-" .. FJ .. "-" .. VT
local VU = readfile(hR)
writefile(wt, VU)
if readfile(wt) ~= VU then return nil end
end
end
local wu = VS(wt)
if type(wu) == "string" and wu ~= "" then wn[hR] = wu end
return wu
end
function gi.path(ayq)
return mG .. ayq
end
function gi.series(ayr, ays, VV)
for ayt = 1, ays do
if (VV and VV()) or not gi.fetch(ayr .. "-" .. ayt) then return false end
task.wait()
end
return true
end
return gi
end

local bK = axY("https://raw.githubusercontent.com/rezhubz/Library/main/assets/night/v2/", "fb247cbb2310", {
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
["covers"]={file="ui/music-covers.bin",size=328520,hash="1bc06aaa169829c89f3ff8fb6f23c69977e36d5efc91a58b7f3647b4d2609886",files={
{"music/covers/24h_-_Lyly_5cdd5f89.jpg",19404},
{"music/covers/AMEE_x_B_RAY_-_Exs_Hate_Me_Part_2_Lyric_Video_from_album_dreAMEE_13c1551e.jpg",19651},
{"music/covers/Bnh_M_Khng_-_tG_x_DuUyn_OFFICIAL_MV_b5833503.jpg",16124},
{"music/covers/Dangrangto_-_xng_rng_intro_Prod_DONAL_3ebbe419.jpg",15600},
{"music/covers/Glass_Animals_-_Take_A_Slice_Lyrics_e0cab335.jpg",27700},
{"music/covers/Glass_Animals_-_The_Other_Side_Of_Paradise_Lyrics_94c86eb9.jpg",27700},
{"music/covers/Hero_Prod_by_Primary_Inst_4fd89470.jpg",16429},
{"music/covers/Super_Hero_88e4ae41.jpg",13235},
{"music/covers/Thm_Bao_Nhiu_Lu_Bachne_Remix_-_t_G_Bn_Hot_TikTok_Bit_u_Nhng_Cn_Say_u_i_ae520ec9.jpg",23968},
{"music/covers/Ty_m_-_Xesi_x_Masew_x_Nhatnguyen_5ce528fa.jpg",20528},
{"music/covers/Ty_m_Remix_33f8e1fd.jpg",20528},
{"music/covers/WHERE_U_AT_FULL_THI_HONG_REMIX_HOT_VIT_MIX_2022_f9ee9a2f.jpg",26009},
{"music/covers/Yu_Lm_Chi_YLC_-_Fay_x_CM1X_x_Insolent_f4784afd.jpg",17869},
{"music/covers/black-magic_b4355ae1.jpg",26175},
{"music/covers/music_c11cd4ac.jpg",1175},
{"music/covers/why_mona_-_Wannabe_speed_up_Lyrics_Video_942deedb.jpg",24149},
{"music/covers/worry_ultra_slowed_7593a1ce.jpg",12276}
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
["video-2"]={file="banners/scene-02.webm",size=1048209,hash="623a4e539220215e51bb03240da7b1ca9c9e42c1396021e141f463b4051d341e",files={
{"videos/scene-2.webm",1048209}
}},
["video-3"]={file="banners/scene-03.webm",size=678412,hash="4f3bdf27f272ab3c8b2bc1fef4757a5f7afb91315271c174e29b6bf674726359",files={
{"videos/scene-3.webm",678412}
}},
["video-4"]={file="banners/scene-04.webm",size=1018909,hash="589062deffd9f65f52a772de6d823980933e2953500d714495af507d7d6a1945",files={
{"videos/scene-4.webm",1018909}
}},
["posters"]={file="banners/posters.bin",size=129866,hash="b95a0ad4ec83a0f8e5dbf9a46646b8be60d74888c40c008c651e21d7816f5095",files={
{"videos/scene-1.jpg",31956},
{"videos/scene-2.jpg",40243},
{"videos/scene-3.jpg",37564},
{"videos/scene-4.jpg",20103}
}}
})
bK.fetch("icons")
local function ayu()













local qX = debug
if type(qX) ~= "table" or type(qX.traceback) ~= "function" then
local ayv, VW = pcall(function()
return type(getrenv) == "function" and getrenv()
end)
qX = ayv and type(VW) == "table" and VW.debug
end
local VX = type(qX) == "table" and qX.traceback
local function ai(FV, ayw)
if type(VX) == "function" then
return VX(FV, (ayw or 1) + 1)
end
return FV == nil and "" or tostring(FV)
end


local g
local ayx, ayy, ayz, VY, FW, FX, FY, cA, cl, FZ, Ga, ayA, ayB, VZ, Gb, ayC, Gc, ayD, ayE, Wa, Wb = {




function()
local bie, ayF, dH = g(1)
return (function(...)
local function jS(qY)
local Gd = typeof(qY)
if Gd == 'function' and (clonefunc or clonefunction) then
return (clonefunc or clonefunction)(qY), true
elseif Gd == 'Instance' and (cloneref or clonereference) then
return (cloneref or clonereference)(qY), true
elseif Gd == 'table' then
local function wv(hS, ayG)
local mJ, Ge, hT = ayG or {}, (typeof(hS))
if Ge == 'table' then
if mJ[hS] then
hT = mJ[hS]
else
hT = {}
mJ[hS] = hT
for ayH, ayI in next, hS, nil do
hT[wv(ayH, mJ)] = wv(ayI, mJ)
end
(setrawmetatable or setmetatable)(hT, wv((getrawmetatable or getmetatable)(hS), mJ))
end
elseif Ge == 'Instance' or Ge == 'function' then
hT = jS(hS)
else
hT = hS
end
return hT
end
return wv(qY), true
else
return qY, false
end
end
local bif, ayJ, ayK, Wc, ww, hU = jS(game:GetService'MarketplaceService'), jS(game:GetService'TweenService'), jS(game:GetService'Workspace').CurrentCamera, jS(game:GetService'UserInputService'), jS(game:GetService'GuiService'), ayF
local qZ, e, ayL, Wd, Gf, We, ew, wx = hU.Components, dH(hU.Modules.Creator), dH(hU.Elements), dH(hU.Modules.Acrylic), dH(hU.Modules.Icons), dH(hU.Themes), dH(hU.Modules.Layout), dH(hU.Packages.Signal)
local Wf, Gg, dI = dH(qZ.Notification), shared or _G or (getgenv and getgenv()) or getfenv(1), e.New
local mK = dI('ScreenGui', {Name = 'Fluent Renewed Base GUI'})
mK.Parent = (function()
local jT, ex = pcall(function()
return (gethui or get_hidden_ui)()
end)
if jT and ex then
return ex
end
jT, ex = pcall(function()
local Wg = game:GetService'CoreGui'
Wg:GetFullName()
return Wg
end)
if jT and ex then
return ex
end
jT, ex = pcall(function()
return (game:IsLoaded() or game.Loaded:Wait() or true) and game:GetService'Players'.LocalPlayer:WaitForChild('PlayerGui', 10)
end)
if jT and ex then
return ex
end
jT, ex = pcall(function()
local Wh = game:GetService'StarterGui'
Wh:GetFullName()
return Wh
end)
if jT and ex then
return ex
end
return error([[Seriously bad engine. Can't find a place to store the GUI. Robust code can't help this much incompetence.]], 0)
end)()
Gg.FluentRenewed = Gg.FluentRenewed or {}
Wf:Init(mK)
local h = {
Version = '1.0.5',
OpenFrames = {},
Options = {},
Themes = We.Names,
OnUnload = wx.new(),
PostUnload = wx.new(),
ThemeChanged = wx.new(),
LanguageChanged = e.Locale.Changed,
CreatedWindow = nil,
WindowFrame = nil,
UIContainer = mK.Parent,
Utilities = {Themes = We, Shared = Gg, Creator = e, Icons = Gf, Layout = ew},
IsMobile = ew.IsMobile,
Connections = e.Signals,
Unloaded = false,
Loaded = true,
Theme = 'Dark',
VerifiedTick = true,
IntroPlaying = false,
IntroFinished = wx.new(),
DialogOpen = false,
UseAcrylic = false,
Acrylic = false,
Transparency = true,
MinimizeKey = Enum.KeyCode.LeftControl,
GUI = mK
}

function h:SafeCallback(Gh, ...)
if typeof(Gh) ~= 'function' then
error(ai(`Library:SafeCallback expects type 'function' at Argument #1, got '{typeof(Gh)}'`, 2), 2)
end
task.spawn(function(...)
local ayM, wy = pcall(Gh, ...)
if not ayM then
local big, Wi = wy:find':%d+: '
task.defer(error, ai(wy, 2))
h:Notify {
Title = e.Translate('InterfaceTitle'),
Content = e.Translate('CallbackError'),
SubContent = (typeof(Wi) == 'number' and {(wy:sub(Wi + 1))} or {wy})[1],
Duration = 5
}
end
end, ...)
end

function h.Utilities:Resize(ayN, ayO)
local ayP, ayQ, Wj = ayN / 1920, ayO / 1080, ayK.ViewportSize
return Wj.X * ayP, Wj.Y * ayQ
end

function h.Utilities:Truncate(Wk, Wl, ayR)
local wz = 10 ^ (typeof(Wl) == 'number' and math.max(Wl, 0) or 0)
if ayR then
return math.round(Wk * wz) // 1 / wz
else
return Wk * wz // 1 / wz
end
end

function h.Utilities:Round(ayS, ayT)
return h.Utilities:Truncate(ayS, ayT, true)
end

function h.Utilities:GetIcon(mL)
if typeof(mL) ~= 'string' or mL == '' or mL == 'SetIcon' then
return nil
end
local Wm, ayU = e.GetCustomIconAsset(mL)
if Wm then
return {Image = Wm, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = ayU}
end
local wA = Gf[mL] or Gf[mL:lower()]
if typeof(wA) == 'table' and wA.Custom then
local ayV, ayW = e.GetCustomIconAsset(wA.Custom)
return {Image = ayV or '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = ayW}
end
return wA
end

function h.Utilities:Prettify(jU)
if typeof(jU) == 'EnumItem' then
return ({jU.Name:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(jU) == 'string' then
return ({jU:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(jU) == 'number' then
return h.Utilities:Round(jU, 2)
else
return tostring(jU)
end
end

function h.Utilities:Clone(ayX)
return jS(ayX)
end

function h.Utilities:IsMobile()
return ew.CheckIsMobile()
end

function h.Utilities:GetOS()
local ra = 'Unknown'
if ww:IsTenFootInterface() then
local Wn = Wc:GetStringForKeyCode(Enum.KeyCode.ButtonL2)
ra = Wn == 'ButtonLT' and 'Xbox' or (Wn == 'ButtonL2' and 'PlayStation' or 'Console')
elseif ww.IsWindows then
ra = 'Windows'
elseif version():find'^0.' == 1 then
ra = 'macOS'
elseif version():find'^2.' == 1 then
ra = Wc.VREnabled and 'MetaHorizon' or 'Mobile'
end
return ra
end
local ba = {}
ba.__index = ba
ba.__namecall = function(_, ayY, ...)
return ba[ayY](...)
end
for _, ey in next, ayL do
ba[`Create{ey.__type}`] = function(Gi, ayZ, aza)
ey.Container = Gi.Container
ey.Type = Gi.Type
ey.ScrollFrame = Gi.ScrollFrame
ey.Library = h
return ey:New(ayZ, aza)
end
ba[`Add{ey.__type}`] = ba[`Create{ey.__type}`]
ba[ey.__type] = ba[`Create{ey.__type}`]
if ey.__type == 'Banner' then
ba.CreateImageCard = ba.CreateBanner
ba.AddImageCard = ba.CreateBanner
ba.ImageCard = ba.CreateBanner
ba.CreateBannerV4 = function(azb, azc)
return h:BuildBannerV4(azb, azc)
end
ba.AddBannerV4 = ba.CreateBannerV4
ba.BannerV4 = ba.CreateBannerV4
end
end
h.Elements = ba
do






local azd = game:GetService("Players")
local dJ = game:GetService("RunService")
local Wo = game:GetService("GuiService")
local Wp = game:GetService("TextService")

local gj, dK, fk, gk = Color3.fromRGB, Vector2.new, UDim2.fromOffset, UDim2.fromScale
local hV, mM, bu, hW, wB, Wq = math.clamp, math.min, math.max, math.floor, math.round, math.abs
local jV, cZ, jW, aze, Gj, azf = math.sin, math.cos, math.exp, math.deg, math.rad, math.atan2
local Gk, ez = gj(0,0,0), gj(255,255,255)
local wC, mN, azg = gj(178,190,206), gj(234,241,250), gj(150,160,174)
local azh, rb, mO, Wr = gj(52,57,66), gj(150,205,255), gj(255,208,137), gj(255,149,57)
local Gl = Enum.Font.GothamBlack


local azi, azj, azk, azl = 3.6, .5, 1, 2.25
local hX, hY, Gm = .64, .068, .048
local azm, Gn = 1, .5

local fl, Ws = nil, 0

local function mP(wD,azn,azo,azp) return if type(wD)=="number" and wD==wD then hV(wD,azo,azp) else azn end
local function fm(azq) return hV(azq,0,1) end
local function aS(rc) rc=fm(rc); return rc*rc*(3-2*rc) end
local function gl(azr) return 1-(1-fm(azr))^4 end
local function Wt(rd) rd=fm(rd); return if rd<.5 then 4*rd^3 else 1-(2-2*rd)^3/2 end
local function jX(azs) return (jV(azs*129.47+43.2)*43758.5453)%1 end

local function cB(azt,azu,azv)
local Go=Instance.new(azt)
for azw,azx in azv do Go[azw]=azx end
Go.Parent=azu
return Go
end
local function bv(azy,azz,azA,Wu)
return cB("Frame",azy,{
Name=azz, BorderSizePixel=0, BackgroundColor3=Wu or Gk,
BackgroundTransparency=if Wu then 0 else 1, ZIndex=azA,
AnchorPoint=dK(.5,.5), Position=gk(.5,.5),
})
end
local Wv=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.5,0), NumberSequenceKeypoint.new(1,1),
})
local Ww=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.32,.88),
NumberSequenceKeypoint.new(.5,.12), NumberSequenceKeypoint.new(.68,.88),
NumberSequenceKeypoint.new(1,1),
})
local Wx=NumberSequence.new(1,0)
local azB=NumberSequence.new(.92,0)
local azC=ColorSequence.new({
ColorSequenceKeypoint.new(0,wC), ColorSequenceKeypoint.new(.32,wC),
ColorSequenceKeypoint.new(.5,ez), ColorSequenceKeypoint.new(.68,wC), ColorSequenceKeypoint.new(1,wC),
})
local function eA(azD,azE,azF,azG,Wy)
local Gp=bv(azD,azE,azF,azG)
if Wy then Gp.Rotation=Wy end
cB("UIGradient",Gp,{Transparency=Wv})
return Gp
end
local function Gq(azH,azI,azJ,azK,azL)
return cB("TextLabel",azH,{
Name=azI, Text="", Font=azJ, TextColor3=azK, TextXAlignment=azL,
BackgroundTransparency=1, BorderSizePixel=0, TextTruncate=Enum.TextTruncate.AtEnd, ZIndex=2,
})
end

local function bW(mQ,azM,azN,azO,azP,Wz)
if not mQ then return end
mQ.Visible=Wz>.004
if mQ.Visible then
mQ.BackgroundTransparency=1-fm(Wz)
mQ.Position=UDim2.new(.5,azM,.5,azN)
mQ.Size=fk(bu(1,azO),bu(1,azP))
end
end
local function Gr(Gs,azQ)
local WA=0
for azR,WB in Gs.glyphs do
WA+=(if WB.label then WB.w else Gs.px*.5)+(if azR>1 then Gs.px*azQ else 0)
end
return WA
end


local function WC(bX)
local re=bX.camRef
if not re then return end
pcall(function()
if bX.camAppliedCF and bX.camWrittenCF then
local wE=re.CFrame
if (wE.Position-bX.camWrittenCF.Position).Magnitude<1e-3
and wE.LookVector:Dot(bX.camWrittenCF.LookVector)>.9999
and wE.RightVector:Dot(bX.camWrittenCF.RightVector)>.9999 then
re.CFrame=wE*bX.camAppliedCF:Inverse()
end
end
if bX.camAppliedFov~=0 and bX.camWrittenFov and Wq(re.FieldOfView-bX.camWrittenFov)<1e-3 then
re.FieldOfView-=bX.camAppliedFov
end
end)
bX.camAppliedCF=nil
bX.camWrittenCF=nil
bX.camAppliedFov=0
bX.camWrittenFov=nil
bX.camRef=nil
end
local function azS(aI)
if aI.reduced or not aI.cameraShake or aI.shake<=0 or aI.camBound then return end
local azT,WD=pcall(function() return game:GetService("Workspace") end)
if not azT or not WD or not dJ.BindToRenderStep or type(CFrame)=="nil" then return end
local Gt,Gu="RezHorizon_Pre_"..aI.id,"RezHorizon_Post_"..aI.id
local azU=pcall(function()
local azV=if Enum.RenderPriority and Enum.RenderPriority.First then Enum.RenderPriority.First.Value else 0
local azW=if Enum.RenderPriority and Enum.RenderPriority.Camera then Enum.RenderPriority.Camera.Value else 200
dJ:BindToRenderStep(Gt,azV,function()
WC(aI)
end)
dJ:BindToRenderStep(Gu,azW+50,function()
if aI.done or aI.reduced or not aI.camGoalCF then return end
local jY=WD.CurrentCamera
if not jY then return end
jY.CFrame=jY.CFrame*aI.camGoalCF
aI.camAppliedCF=aI.camGoalCF
aI.camWrittenCF=jY.CFrame
if aI.camGoalFov~=0 then
jY.FieldOfView+=aI.camGoalFov
aI.camAppliedFov=aI.camGoalFov
aI.camWrittenFov=jY.FieldOfView
end
aI.camRef=jY
end)
end)
if azU then
aI.camBound=true
aI.camPre=Gt
aI.camPost=Gu
else
pcall(dJ.UnbindFromRenderStep,dJ,Gt)
pcall(dJ.UnbindFromRenderStep,dJ,Gu)
end
end
local function WE(jZ)
WC(jZ)
if jZ.camBound then
jZ.camBound=false
pcall(dJ.UnbindFromRenderStep,dJ,jZ.camPre)
pcall(dJ.UnbindFromRenderStep,dJ,jZ.camPost)
end
jZ.camGoalCF=nil
jZ.camGoalFov=0
end

local function azX(ao)
local bY=bv(ao.stage,"SlashLayer",7)
bY.Size=gk(1,1)
bY.Visible=false
ao.slashLayer=bY
if ao.reduced then return end
ao.slashHeat=bv(bY,"SlashHeat",1,Wr)
cB("UIGradient",ao.slashHeat,{Rotation=90,Transparency=Ww})
ao.slashPlasma=bv(bY,"SlashPlasma",2,rb)
cB("UIGradient",ao.slashPlasma,{Rotation=90,Transparency=Ww})
ao.slashMolten=bv(bY,"SlashMolten",3,mO)
cB("UIGradient",ao.slashMolten,{Transparency=Wx})
ao.slashCore=bv(bY,"SlashCore",4,ez)
ao.shockTop=eA(bY,"ShockTop",5,rb)
ao.shockBottom=eA(bY,"ShockBottom",5,rb)
ao.tipPoint=eA(bY,"TipPoint",6,ez,-54)
ao.tipGlare=eA(bY,"TipGlare",6,ez,17)
ao.impactA=eA(bY,"ImpactCrossA",7,mO,-62)
ao.impactB=eA(bY,"ImpactCrossB",7,ez,22)
ao.impactH=eA(bY,"ImpactStar",7,ez,0)
ao.impactFlash=bv(bY,"ImpactFlash",9,ez)
ao.impactFlash.Size=UDim2.new(1.4,96,1.4,96)
ao.impactFlash.Visible=false
if ao.lite then return end
ao.detail=bv(bY,"Filings",8)
ao.detail.Size=gk(1,1)
ao.echoes={}
for rf=1,6 do
local WF=eA(ao.detail,"Wake"..rf,1,if rf%2==0 then rb else mO)
WF.Rotation=(if rf%2==0 then 1 else -1)*(.35+rf*.34)
ao.echoes[rf]=WF
end
ao.sparks={}
for bL=1,36 do
local WG=jX(bL)
local azY=if bL%2==0 then 1 else -1
local wF=bL<=16
local Gv=if wF then .5+(WG-.5)*.14 else .06+WG*.88
local azZ=if bL%5==0 then ez elseif bL%4==0 then mN elseif bL%3==0 then Wr else mO
local Gw=bv(ao.detail,"Spark"..bL,3,azZ)
if bL%3==0 then cB("UIGradient",Gw,{Transparency=azB}) end
Gw.Visible=false
local WH=Gv*hY*2+(if Gv>.5 then Gm else 0)
if wF then WH=hY+jX(bL+19)*.025 end
ao.sparks[bL]={
ray=Gw, origin=Gv, born=WH,
life=.30+jX(bL+87)*.52,
dx=(if wF then (jX(bL+188)-.22)*.95 else (jX(bL+188)-.15)*.72),
dy=azY*(.04+jX(bL+157)^2*(if wF then .46 else .30)),
len=.014+jX(bL+81)^2*.11+(if bL%4==0 then .085 else 0),
weight=if bL%5==0 then .0055 else .0028,
}
end
end

local function WI(af)
local WJ=af.viewport.AbsoluteSize
local mR,mS=bu(WJ.X,1),bu(WJ.Y,1)

local WK=0
for aAa,aAb in af.glyphs do WK+=(aAb.w100 or 50)+(if aAa>1 then 15 else 0) end
local rg=hW(hV(mM(mR*.088,mS*.17,mR*.84*100/bu(WK,1)),16,112))
af.w,af.h,af.px=mR,mS,rg
for _,mT in af.glyphs do
if mT.label then
mT.w=Wp:GetTextSize(mT.char,rg,Gl,dK(1e4,1e4)).X
mT.label.TextSize=rg
mT.label.Size=fk(mT.w,hW(rg*1.3))
end
end
af.wordW=Gr(af,.15)
af.clipMax=hW(rg*1.6)

local WL=mS<300 or mR<420
local Gx=if WL then 13 else hV(hW(mS*.02),14,16)
local wG=Gx+6
local wH=hW(hV(mM(mR-32,bu(af.wordW*.8,220)),60,460))
local WM=hW(hV(mS*.045,14,40))
local WN=wG+10
af.lift=hW((WM+WN)*.5)
af.cy=-af.lift
af.hudY=af.cy+af.clipMax*.5+WM
af.barW=wH
af.line=if WL then 1 else 2
af.hud.Size=fk(wH,WN)
af.status.TextSize=Gx
af.status.Size=fk(wH-60,wG)
af.status.Position=fk(0,0)
af.pct.TextSize=Gx
af.pct.Size=fk(56,wG)
af.pct.Position=fk(wH-56,0)
af.track.Position=UDim2.new(.5,0,0,wG+8)


af.span=math.ceil(mR*1.36+96)
af.travel=mS*.5+af.lift+56
af.top.Size=UDim2.new(1.36,96,.78,af.cy+120)
af.bottom.Size=UDim2.new(1.36,96,.78,-af.cy+120)
end

local function Gy(ka)
if ka.shaking then
ka.stage.Position=gk(.5,.5)
ka.stage.Rotation=0
ka.stageScale.Scale=1
ka.shaking=false
end
ka.camGoalCF=nil
ka.camGoalFov=0
end

local function aAc(bl,mU)
if bl.reduced or bl.shake<=0 or mU<.48 then Gy(bl); return end
local kb=bl.shake*(if bl.lite then .55 else 1)
local cC=mU-(hX+hY)
if cC<0 then

local wI=aS((mU-.48)/(hX+hY-.48))
local WO=wI*wI*2.4*kb
bl.stage.Position=UDim2.new(.5,wB(WO*jV(148*mU)),.5,wB(WO*cZ(173*mU)))
bl.stage.Rotation=.28*wI*kb*jV(110*mU)
bl.stageScale.Scale=1+.012*wI*kb
bl.camGoalCF=nil
bl.camGoalFov=0
bl.shaking=true
return
end
if cC>.96 then Gy(bl); return end

local cD=cC-.115
local hZ=kb*jW(-6.8*cC)
local ia=if cD<0 then 0 else kb*.68*jW(-7.8*cD)
local WP=mM(bl.w*.026,28)
local aAd=WP*(hZ*cZ(68*cC)-ia*cZ(88*cD))
local aAe=WP*(hZ*.82*jV(89*cC-.7)+ia*.78*cZ(64*cD))
local aAf=2.8*(hZ*cZ(44*cC)-ia*.85*cZ(54*cD))
local aAg=1+kb*(.048*jW(-11*cC)+(if cD<0 then 0 else .024*jW(-12*cD)))
bl.stage.Position=UDim2.new(.5,wB(aAd),.5,wB(aAe))
bl.stage.Rotation=aAf
bl.stageScale.Scale=aAg
bl.shaking=true
if bl.camBound then
local aAh=Gj(2.6*(hZ*cZ(38*cC)-ia*.9*cZ(48*cD)))
local aAi=Gj(1.4*(hZ*jV(54*cC-.5)+ia*.8*cZ(42*cD)))
local aAj=Gj(1.1*(hZ*cZ(62*cC+.4)-ia*.7*jV(51*cD)))
local aAk=.24*(hZ*cZ(68*cC)-ia*cZ(88*cD))
local aAl=.18*(hZ*jV(89*cC)+ia*cZ(64*cD))
bl.camGoalCF=CFrame.new(aAk,aAl,0)*CFrame.Angles(aAi,aAj,aAh)
bl.camGoalFov=kb*(5.2*jW(-9.5*cC)+(if cD<0 then 0 else 2.6*jW(-10.5*cD)))
end
end

local function aAm(aq,aAn)
local gm=aAn-hX
local WQ=not aq.reduced and gm>=0 and gm<1.12
aq.slashLayer.Visible=WQ
if not WQ then return end
local da,Gz,fn=aq.cy,aq.px,aq.span
local db=gm-hY

local WR=fm((gm-hV(db,0,Gm))/(2*hY))
local mV=fn*WR
local GA=mV-fn*.5
local GB=(mV-fn)*.5
local fo=bu(2,Gz*.065)
local mW=if db<0 then 0 else (1-fm(db/.36))^3
local WS=1-aS((gm-.20)/.36)
local WT=mM(mV,fn*.74)
local wJ=1-aS((gm-.18)/.24)
local wK=bu(aq.wordW,aq.w*.42)

bW(aq.slashHeat,GB,da,mV,Gz*(.58+1.65*mW),WS*.92)
bW(aq.slashPlasma,GB,da,mV,fo*(4.2+8.8*mW),wJ*.95)
bW(aq.slashMolten,GA-WT*.5,da,WT,fo*(2.6+4.2*mW),wJ)
bW(aq.slashCore,GB,da,mV,fo*(1.1*WS+3.1*mW),1-aS((gm-.24)/.36))
bW(aq.tipPoint,GA,da,wK*(.28+.48*mW),fo*.62,wJ)
bW(aq.tipGlare,GA,da,wK*(.54+.22*mW),fo*.36,wJ)


local ib=if db<0 then 0 else (1-fm(db/.28))^2.5
bW(aq.impactA,0,da,wK*(.85+.55*(1-ib)),fo*(.55+.75*ib),ib)
bW(aq.impactB,0,da,wK*(.62+.42*(1-ib)),fo*(.40+.55*ib),ib*.92)
bW(aq.impactH,0,da,fn*(.55+.45*gl(db/.12)),fo*(1.6+2.8*ib),ib*.95)
local WU=if db>=0 and db<.095 then .28*(1-fm(db/.095))^2 else 0
aq.impactFlash.Visible=WU>.004
if aq.impactFlash.Visible then aq.impactFlash.BackgroundTransparency=1-WU end


local GC=if db<0 then 0 else gl(db/.44)
local WV=if db<0 then 0 else (1-aS(db/.44))*.88
local WW=Gz*.22+aq.travel*.92*GC
bW(aq.shockTop,0,da-WW,fn,bu(1,fo*(.9-.6*GC)),WV)
bW(aq.shockBottom,0,da+WW,fn,bu(1,fo*(.9-.6*GC)),WV)

if aq.lite or not aq.detail then return end
local kc=mM(aq.wordW*1.15,aq.w*.62)
for mX,aAo in aq.echoes do
local rh=fm((gm-mX*.012)/(.26+mX*.034))
local aAp=4*rh*(1-rh)
local aAq=(WR-.5)*fn-kc*(1-rh)*(.34+.08*mX)
local aAr=da+(if mX%2==0 then 1 else -1)*kc*.006*mX*(.24+1.55*rh)
bW(aAo,aAq,aAr,fn*(.42+mX*.06)*(1-rh),bu(1,kc*.0032),aAp*.95)
end
for _,fp in aq.sparks do
local eB=fm((gm-fp.born)/fp.life)
local mY=fp.ray
mY.Visible=eB>0 and eB<1
if mY.Visible then
local WX=1-(1-eB)^2
local aAs=fp.dx*(1-eB)
local aAt=fp.dy*(1-eB)+.11*eB
local aAu=(fp.origin-.5)*fn+kc*fp.dx*WX
local aAv=da+kc*(fp.dy*WX+.11*eB*eB)
mY.Rotation=aze(azf(aAt,aAs))
mY.Position=UDim2.new(.5,aAu,.5,aAv)
mY.Size=fk(bu(2,kc*fp.len*(1-eB)^1.8),bu(1,kc*fp.weight*(1-.5*eB)))
mY.BackgroundTransparency=.04+.96*aS((eB-.10)/.90)
end
end
end

local function WY(F,WZ)
local fq=WZ-F.start
local aD=if F.finaleAt then WZ-F.finaleAt else -1
local wL,gn=F.px,F.cy
local mZ,wM,ri,go,GD,wN,GE
if F.reduced then
mZ,wM,ri=1,0,.15
go=aS((fq-.2)/.6)*(1-aS(aD/Gn))
GD=0
wN=aS(aD/Gn)
F.seam.Visible=false
F.glow.Visible=false
F.edgeTop.Visible=false
F.edgeBottom.Visible=false
F.top.Position=UDim2.new(.5,0,.5,gn)
F.bottom.Position=UDim2.new(.5,0,.5,gn-1)
else

local aAw=gl((fq-.6)/1)
mZ=Wt((fq-1.35)/1.1)
wM=Wt((aD-.10)/.58)
local rj=aS((aD-.44)/.20)
local Xa=gl((aD-hX)/.14)
local Xb=gl((aD-(hX+hY+Gm+.006))/.11)
local Xc=gl((aD-.835)/1.18)
ri=.55-.40*gl((fq-1.5)/1.6)-.08*aS((aD-.10)/.54)
local Xd=aS((fq-2.4)/.6)
local Xe=aS(aD/.30)
go=Xd*(1-Xe)
GD=8*(1-Xd)+6*Xe
wN=0


local aAx=aS((fq-.6)/.3)*(1-aS(mZ/.6))
local aAy=rj*(1-aS((aD-.72)/.18))
local Xf=bu(aAx,aAy)
local GF=F.wordW*1.25
local Xg=if aD<.44 then GF*aAw
else GF*(1.15-.37*rj)+(F.span-GF*.78)*Xa
local aAz=2+2.6*rj*(1-aS((aD-.61)/.04))
bW(F.seam,0,gn,Xg,aAz,Xf)
bW(F.glow,0,gn,Xg*.9,wL*(.30+.85*rj),Xf*(.30+.58*rj))

local aAA=F.clipMax*mZ*(1-wM)
local GG=Xb*12+Xc*F.travel
local Xh=F.wordW*(.05*Xb+.095*Xc)
local aAB=aS(mZ/.2)*(1-aS((fq-2.4)/.9))
local aAC=aS((aD-.10)/.24)*(1-aS((aD-1.65)/.45))
local Xi=bu(aAB,aAC)*.95
local Xj=F.wordW*1.4+(F.span-F.wordW*1.4)*Xa
local Xk=bu(aAA*.5,GG)
local Xl=if aD>=hX then bu(1,3.4*(1-aS((aD-.80)/.46))) else 1
local Xm=if aD>=hX+hY and aD<.92 then ez
elseif aD>=.92 and aD<1.26 then mO
else mN
F.edgeTop.BackgroundColor3=Xm
F.edgeBottom.BackgroundColor3=Xm
bW(F.edgeTop,Xh,gn-Xk,Xj,Xl,Xi)
bW(F.edgeBottom,-Xh,gn+Xk,Xj,Xl,Xi)
F.top.Position=UDim2.new(.5,0,.5,gn-GG)
F.bottom.Position=UDim2.new(.5,0,.5,gn-1+GG)

local GH=if aD>=0 then aD/.50 else (fq-2.7)/1.4
if GH>=0 and GH<=1 then GE=(GH*1.4-.7)*Gr(F,ri) end
end

local Xn=F.clipMax*mZ*(1-wM)
F.clip.Visible=Xn>.5
F.clip.Size=UDim2.new(1,0,0,Xn)
F.clip.Position=UDim2.new(.5,0,.5,gn)
local rk=-Gr(F,ri)*.5
for aAD,rl in F.glyphs do
if aAD>1 then rk+=wL*ri end
local GI=rl.label
if GI then
local Xo=if F.reduced then 1 else gl((fq-1.55-rl.order*.07)/.9)
GI.Position=UDim2.new(.5,rk,.5,(1-Xo)*wL*.6)
GI.TextTransparency=1-(if F.reduced then go else Xo)
rl.sheen.Offset=dK(if GE then (GE-rk)/rl.w-.5 else -2,0)
rk+=rl.w
else
rk+=wL*.5
end
end

F.hud.Visible=go>.004
if F.hud.Visible then
F.hud.Position=UDim2.new(.5,0,.5,F.hudY+GD)
F.status.TextTransparency=1-go
F.pct.TextTransparency=1-go
F.track.BackgroundTransparency=1-go
F.fill.BackgroundTransparency=1-go
F.tip.BackgroundTransparency=1-go
F.track.Size=fk(F.barW*(if F.reduced then 1 else gl((fq-2.4)/.9)),F.line)
end
F.top.BackgroundTransparency=wN
F.bottom.BackgroundTransparency=wN
aAc(F,aD)
aAm(F,aD)
end

local function gp(bZ,na,aAE)
if bZ.done then return end
bZ.done=true
bZ.reason=na
if fl==bZ then
fl=nil
h.IntroPlaying=false
end
WE(bZ)
if bZ.timeout then pcall(task.cancel,bZ.timeout); bZ.timeout=nil end
for _,aAF in bZ.connections do aAF:Disconnect() end
table.clear(bZ.connections)
if bZ.gui and not aAE then bZ.gui:Destroy() end
local Xp=bZ.callback
bZ.callback=nil
bZ.event:Fire(na)
if h.IntroFinished then h.IntroFinished:Fire(na) end
task.defer(function() bZ.event:Destroy() end)
if Xp and na~="Cancelled" and na~="Replaced" then task.defer(Xp,na) end
end

local function aAG(N,aAH)
local Xq=hV(bu(aAH or 0,0),0,.05)
N.clock+=Xq
local rm=N.clock
N.value+=(N.target-N.value)*(1-jW(-Xq*(if N.reduced then 30 else 6)))
if Wq(N.target-N.value)<.001 then N.value=N.target end
if N.ready and not N.finaleAt then
if N.skipped then
N.finaleAt=rm
elseif rm-N.start>=N.minimum and N.value>=N.target then
N.finaleAt=rm+(if N.result=="Timeout" then azk elseif N.reduced then 0 else azj)
end
end
local Xr=if N.finaleAt then rm-N.finaleAt else -1
if N.sound and not N.soundPlayed and not N.reduced and Xr>=hX then
N.soundPlayed=true
N.sound:Play()
end
if Xr>=(if N.reduced then Gn else azl) then gp(N,N.result); return end

if N.status.Text~=N.message then N.status.Text=N.message end
local GJ=mM(if N.result=="Completed" then 100 else 99,hW(N.value*100+.5))
if GJ~=N.shown then N.shown=GJ; N.pct.Text=GJ.."%" end
N.fill.Size=gk(N.value,1)
N.tip.Visible=N.value>.02 and N.value<.999
WY(N,rm)
end

local function wO(dL,GK)
if dL.done or dL.ready then return end
if dL.timeout then pcall(task.cancel,dL.timeout); dL.timeout=nil end
dL.ready=true
dL.result=GK
if GK=="Completed" then
dL.target=1
dL.message=dL.readyText
elseif GK=="Timeout" then
dL.message=dL.timeoutText
end
end
local function Xs(nb,aAI,GL)
if nb.done or nb.ready then return end
nb.target=mP(aAI,nb.target,nb.target,1)
if type(GL)=="string" and GL~="" then nb.message=GL end
end
local function aAJ(wP)
if wP.done then return end
wP.skipped=true
if not wP.ready then wO(wP,"Skipped") end
end
local function Xt()
local aAK,aAL=pcall(function() return Wo.ReducedMotionEnabled end)
return aAK and aAL==true
end

local function aAM(p,dM)
local Xu=azd.LocalPlayer
local Xv=dM.Parent or h.UIContainer or (Xu and Xu:FindFirstChildOfClass("PlayerGui"))
if not Xv then gp(p,"NoParent"); return end
local aAN=if type(dM.Title)=="string" and dM.Title:find("%S") then dM.Title:upper() else "REZ HUB"

p.gui=cB("ScreenGui",nil,{
Name="RezHub_IntroGui", ResetOnSpawn=false, IgnoreGuiInset=true,
DisplayOrder=mP(dM.DisplayOrder,999,0,100000), ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
})
pcall(function()
p.gui.ScreenInsets=Enum.ScreenInsets.None
p.gui.ClipToDeviceSafeArea=false
end)

local wQ=bv(p.gui,"Viewport",1)
wQ.Size=gk(1,1)
p.viewport=wQ
local cE=bv(wQ,"Stage",1)
cE.Size=gk(1,1)
cE.Active=true
cE.Visible=false
p.stage=cE
p.stageScale=cB("UIScale",cE,{Scale=1})

p.top=bv(cE,"Top",1,Gk)
p.top.AnchorPoint=dK(.5,1)
p.bottom=bv(cE,"Bottom",1,Gk)
p.bottom.AnchorPoint=dK(.5,0)
p.glow=bv(cE,"Glow",2,rb)
cB("UICorner",p.glow,{CornerRadius=UDim.new(.5,0)})
cB("UIGradient",p.glow,{Rotation=90,Transparency=Wv})
p.seam=eA(cE,"Horizon",4,ez)
p.edgeTop=eA(cE,"EdgeTop",4,mN)
p.edgeBottom=eA(cE,"EdgeBottom",4,mN)
p.clip=bv(cE,"Aperture",3)
p.clip.ClipsDescendants=true

p.glyphs={}
local Xw=0
for wR in aAN:gmatch(utf8.charpattern) do
local gq={char=wR}
if wR:find("%S") then
gq.label=Gq(p.clip,"Glyph",Gl,ez,Enum.TextXAlignment.Center)
gq.label.Text=wR
gq.label.AnchorPoint=dK(0,.5)
gq.label.TextTruncate=Enum.TextTruncate.None
gq.sheen=cB("UIGradient",gq.label,{Color=azC,Offset=dK(-2,0)})
gq.w100=Wp:GetTextSize(wR,100,Gl,dK(1e4,1e4)).X
gq.order=Xw
Xw+=1
end
table.insert(p.glyphs,gq)
end

p.hud=bv(cE,"Status",5)
p.hud.AnchorPoint=dK(.5,0)
p.status=Gq(p.hud,"Phase",Enum.Font.GothamMedium,azg,Enum.TextXAlignment.Left)
p.pct=Gq(p.hud,"Percent",Enum.Font.RobotoMono,mN,Enum.TextXAlignment.Right)
p.track=bv(p.hud,"Track",1,azh)
p.track.AnchorPoint=dK(.5,0)
p.fill=bv(p.track,"Fill",2,mN)
p.fill.AnchorPoint=dK(0,0)
p.fill.Position=fk(0,0)
p.fill.Size=gk(0,1)
p.tip=bv(p.fill,"Tip",3,mO)
p.tip.AnchorPoint=dK(1,0)
p.tip.Position=gk(1,0)
p.tip.Size=UDim2.new(0,12,1,0)
cB("UIGradient",p.tip,{Transparency=Wx})

azX(p)
azS(p)

if type(dM.SoundId)=="string" and dM.SoundId~="" then
p.sound=cB("Sound",p.gui,{SoundId=dM.SoundId,Volume=mP(dM.Volume,.32,0,1)})
end

table.insert(p.connections,wQ:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not p.done then WI(p) end
end))
table.insert(p.connections,p.gui.Destroying:Connect(function() gp(p,"Cancelled",true) end))
table.insert(p.connections,p.gui.AncestryChanged:Connect(function(_,aAO)
if aAO==nil then gp(p,"Cancelled",true) end
end))
if not p.reduced then
pcall(function()
table.insert(p.connections,Wo:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
if not p.done and Xt() then
p.reduced=true
WE(p)
Gy(p)
p.slashLayer.Visible=false
end
end))
end)
end
p.gui.Parent=Xv
if p.done then return end
p.start=0
p.clock=0
WI(p)
WY(p,0)
cE.Visible=true

table.insert(p.connections,dJ.Heartbeat:Connect(function(aAP)
if p.done then return end
if not p.gui.Parent then gp(p,"Cancelled",true); return end
local aAQ,aAR=pcall(aAG,p,aAP)
if not aAQ then
warn("[RezIntro] "..tostring(aAR))
gp(p,"Error")
end
end))
p.timeout=task.delay(mP(dM.Timeout,25,1,300),function()
p.timeout=nil
wO(p,"Timeout")
end)
function p.check()
if p.done or p.ready or not p.manualDone then return end
if dM.SkipChecks or game:IsLoaded() then
wO(p,"Completed")
elseif not p.waiting then
p.waiting=true
p.message=dM.GameStatus or "Loading scene"
table.insert(p.connections,game.Loaded:Connect(function() wO(p,"Completed") end))
end
end
p.check()
end

function h:SetIntroProgress(aAS,aAT)
if fl then Xs(fl,aAS,aAT) end
end
function h:CompleteIntro()
if fl and fl.check then fl.manualDone=true; fl.check() end
end
function h:PlayIntro(rn,Xx)
if type(rn)=="function" then Xx=rn; rn={} end
local eC=if type(rn)=="table" then rn else {}
local Xy=Xx or eC.OnComplete
local Xz=eC.ReducedMotion==true or Xt()
local GM=Instance.new("BindableEvent")
Ws+=1
local dc={
id=Ws, event=GM, callback=if type(Xy)=="function" then Xy else nil,
connections={}, value=0, target=0, manualDone=eC.ManualReady~=true, reduced=Xz,
lite=eC.Quality=="Lite", shake=mP(eC.ShakeIntensity,1,0,2),
cameraShake=eC.CameraShake~=false, camAppliedFov=0, camGoalFov=0,
message=eC.Status or "Loading", readyText=eC.ReadyText or "Ready",
timeoutText=eC.TimeoutText or "Timed out",
minimum=if Xz then azm else bu(azi,mP(eC.MinDuration,0,0,30)),
}
local kd={Finished=GM.Event}
function kd:SetProgress(aAU,aAV) Xs(dc,aAU,aAV) end
function kd:Complete()
if not dc.done and dc.check then dc.manualDone=true; dc.check() end
end
function kd:Wait()
if dc.done then return dc.reason end
return GM.Event:Wait()
end
function kd:Destroy() gp(dc,"Cancelled") end
function kd:Skip() aAJ(dc) end

local XA=fl
fl=dc
h.IntroPlaying=true
if XA then gp(XA,"Replaced") end
local aAW,aAX=pcall(aAM,dc,eC)
if not aAW then
warn("[RezIntro] "..tostring(aAX))
gp(dc,"Error")
end
kd.Gui=dc.gui
return kd
end
h.RunIntro=h.PlayIntro
end


local XB = (function()
local GN = {}
local ar, w = Color3.fromRGB, UDim2.fromOffset
local gr = UDim2.fromScale(1, 1)
local o = {
white = ar(246, 249, 255), text = ar(221, 226, 237), muted = ar(170, 181, 202),
panel = ar(26, 29, 37), surface = ar(37, 41, 53), border = ar(70, 79, 99),
discord = ar(83, 96, 222), mist = ar(152, 210, 255), night = ar(12, 20, 37),
moon = ar(109, 179, 255), sun = ar(255, 218, 145), music = ar(76, 225, 147),
live = ar(255, 127, 141), idle = ar(255, 193, 87), offline = ar(145, 154, 174),
monoBg = ar(10, 10, 10), monoSurface = ar(26, 26, 26), monoBorder = ar(92, 92, 92),
monoMuted = ar(176, 176, 176), monoWhite = ar(245, 245, 245)
}
local XC = {
'◈', '◇', '✦', '✧', '❖', '⌬', '⍟', '⌘', '⟁', '⟐',
'∆', '∇', 'Ω', 'Ψ', 'Ξ', 'Σ', 'Φ', 'Λ', 'Ж', 'Я',
'Д', 'Ф', 'Ш', 'Ϟ', '҂', '‡', '§', '¤', '¥', 'Ø',
'Æ', 'Ð', 'Þ', 'ß', '†', '∞', '≠', '≈', '≡', '⊕',
'⊗', '⊘', '☉', '☽', '☾', '★', '☆', '☥', '⚶', '⛨'
}
local function XD(XE, aAY)
local XF = aAY or 10
local aAZ = #XC
local XG = table.create(XF)
for GO = 1, XF do
local aBa = ((XE * 7 + GO * 13 + (XE * GO) % 19) % aAZ) + 1
XG[GO] = XC[aBa]
end
return table.concat(XG)
end
local GP = 'rbxasset://fonts/families/GothamSSm.json'
local function fr(aBb, aBc) return e.GetActiveLocale() == 'en' and aBc or aBb end
local function bb(aBd, XH)
return dI('UICorner', {CornerRadius = XH and UDim.new(0, XH) or UDim.new(1, 0), Parent = aBd})
end
local function ro(aBe, aBf, aBg)
return dI('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = aBf, Transparency = aBg, Thickness = 1, Parent = aBe})
end
local function aE(aBh, aBi, aBj, aBk, XI, aBl)
return dI('Frame', {Name = aBi, BackgroundTransparency = XI and 0 or 1, BackgroundColor3 = XI or o.white,
Size = aBj, Position = aBk or w(0, 0), ZIndex = aBl or 1, Parent = aBh})
end
local function dd(aBm, aBn, aBo, XJ, aBp, aBq)
return dI('TextLabel', {Name = aBn, Text = aBo, RichText = false, BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, XJ + 6), TextXAlignment = Enum.TextXAlignment.Left,
TextSize = XJ, TextColor3 = aBp, TextTruncate = Enum.TextTruncate.AtEnd,
FontFace = Font.new(GP, aBq or Enum.FontWeight.Medium), ZIndex = 3, Parent = aBm})
end
local function cF(aBr, aBs, aBt, aBu, aBv)
return dI('ImageLabel', {Name = aBs, BackgroundTransparency = 1, Size = aBt,
Position = aBu or w(0, 0), ScaleType = Enum.ScaleType.Crop, ZIndex = aBv or 1, Parent = aBr})
end
local function ke(GQ, aBw, aBx)
h.Utilities.Icons:SetIcon(GQ, aBw)
GQ.ScaleType, GQ.ImageColor3 = Enum.ScaleType.Fit, aBx
end
local function GR(aBy, aBz, aBA, aBB)
local XK = dI('TextButton', {Name = aBz, AutoButtonColor = true, BackgroundColor3 = aBA,
Text = aBB or '', TextSize = 14, TextColor3 = o.white, Selectable = true,
FontFace = Font.new(GP, Enum.FontWeight.SemiBold), Parent = aBy})
bb(XK, 8)
return XK
end
local function ic(aBC, XL, aBD, XM)
local XN = {}
for XO, aBE in ipairs(XL) do XN[XO] = ColorSequenceKeypoint.new((XO - 1) / (#XL - 1), aBE) end
local XP = dI('UIGradient', {Color = ColorSequence.new(XN), Rotation = aBD or 0, Parent = aBC})
if XM then
local XQ = {}
for aBF, XR in ipairs(XM) do XQ[aBF] = NumberSequenceKeypoint.new(XR[1], XR[2]) end
XP.Transparency = NumberSequence.new(XQ)
end
return XP
end
local function wS(aBG)
local XS = getcustomasset or getsynasset
if typeof(XS) ~= 'function' or typeof(isfile) ~= 'function' then return '' end
if not bK.fetch('profile') then return '' end
local XT = bK.path('profiles/' .. aBG)
local aBH, GS = pcall(function() return isfile(XT) and XS(XT) end)
if aBH and typeof(GS) == 'string' and GS ~= '' then return GS end
return ''
end
local function wT(aBI, aBJ)
return o.panel:Lerp(aBI, aBJ)
end
local function XU(rp)
local GT = rp.R * 0.21 + rp.G * 0.72 + rp.B * 0.07
return GT < 0.7 and rp:Lerp(o.white, (0.7 - GT) / (1 - GT)) or rp
end
local function aBK(XV, aBL)
XV.AutomaticSize = Enum.AutomaticSize.Y
return dI('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, aBL), Parent = XV})
end
local function XW(aBM)
local XX = math.floor(math.max(0, aBM) / 1000)
local GU = math.floor(XX / 60)
return (GU >= 60 and (math.floor(GU / 60) .. ':') or '') .. string.format('%02d:%02d', GU % 60, XX % 60)
end
local function aBN(aBO, bc, aBP)
local aBQ = {
[0] = {fr('Đang chơi', 'Playing'), 'gamepad-2', o.mist},
[1] = {fr('Đang phát trực tiếp', 'Streaming'), 'radio', o.live},
[2] = {fr('Đang nghe', 'Listening'), 'music-2', o.music},
[3] = {fr('Đang xem', 'Watching'), 'film', o.mist},
[5] = {fr('Đang thi đấu', 'Competing'), 'star', o.sun}
}
local wU = aBQ[bc.kind] or {fr('Hoạt động', 'Activity'), 'activity', o.mist}
local nc = wU[3]
local wV = bc.name
local de = bc.details or ''
local fs = bc.state or ''
if bc.spotify then
wU[1] = fr('Đang nghe Spotify', 'Listening on Spotify')
wV = de ~= '' and de or 'Spotify'
de, fs = fs:gsub('; ', ', '), bc.album or ''
end
if bc.partySize and bc.partyMax and bc.partyMax >= bc.partySize and bc.partyMax > 1 then
fs = fs .. (fs ~= '' and '   ' or '') .. string.format('%d/%d', bc.partySize, bc.partyMax)
end
if de == wV then de = '' end
if de == '' then de, fs = fs, '' end
local kf, rq = bc.startMs, bc.endMs
local rr = kf and kf > 0
local id = rr and rq and rq > kf
local XY = fs ~= '' and fs ~= de
local rs = (XY and 96 or de ~= '' and 80 or 72) + (id and 12 or 0)
local gs = aE(aBO, 'DiscordActivityBox', UDim2.new(1, 0, 0, rs), nil, wT(nc, 0.065))
gs.LayoutOrder = aBP
bb(gs, 8)
ro(gs, nc, 0.85)
local ie = aE(gs, 'ActivityArtwork', w(48,48), w(12, math.floor((rs - 48 - (id and 10 or 0))/2)), wT(nc, 0.13))
bb(ie, 8)
local XZ = bc.kind == 0 and string.lower(wV):match('^%s*roblox%s*$') ~= nil
local GV = XZ and 30 or 24
local rt = cF(ie, 'ActivityIcon', w(GV,GV), w(0,0))
if XZ then
ie.BackgroundColor3 = ar(38, 82, 202)
ke(rt, 'roblox', o.white)
else
ke(rt, wU[2], nc)
end
if bc.largeImageUrl and bc.largeImageUrl ~= '' then
local ru = cF(ie, 'LargeImage', gr, nil, 2)
bb(ru, 8)

local function Ya()
rt.Visible = ru.Image == '' or not ru.IsLoaded
end
ru:GetPropertyChangedSignal('IsLoaded'):Connect(Ya)
e.ApplyImageSource(ru, bc.largeImageUrl)
Ya()
end
if bc.smallImageUrl then
local Yb = cF(ie, 'SmallImage', w(20,20), w(32,32), 3)
bb(Yb)
e.ApplyImageSource(Yb, bc.smallImageUrl)
end
local kg = aE(gs, 'ActivityText', UDim2.new(1,-84,1,0), w(72,0))
local GW = dd(kg, 'Kind', wU[1], 12, nc, Enum.FontWeight.SemiBold)
GW.Position = w(0,8)
local Yc = dd(kg, 'ActivityTitle', wV, 14, o.white, Enum.FontWeight.Bold)
Yc.Position = w(0,de == '' and 32 or 26)
local GX, GY
if de ~= '' then GX = dd(kg,'Details',de,12,o.text) end
if XY then GY = dd(kg,'State', fs,12,o.muted) end
local rv = dd(kg,'Timestamp','',12,o.muted)
rv.Visible = rr == true
local GZ
if id then
local Yd = aE(gs, 'Duration', UDim2.new(1,-24,0,3), UDim2.new(0,12,1,-10), o.border)
GZ = aE(Yd, 'Progress', UDim2.fromScale(0,1), nil, nc)
bb(Yd); bb(GZ)
end
local wW = false
local function Ye()
local Ha = gs.AbsoluteSize.X
local cG = Ha < 260
wW = not cG and Ha < (id and 320 or 264)
local Hb = cG and 54 or de ~= '' and 26 or 32
local kh = cG and 32 or 48
gs.Size = UDim2.new(1,0,0,cG and (rs + 28) or rs)
ie.Size = w(kh,kh)
ie.Position = w(12,cG and 12 or math.floor((rs - 48 - (id and 10 or 0))/2))
local wX = math.min(GV, kh-10)
rt.Size = w(wX,wX)
rt.Position = w((kh-wX)/2,(kh-wX)/2)
local Yf = ie:FindFirstChild('SmallImage')
if Yf then Yf.Position = w(kh-16,kh-16) end
kg.Position = w(cG and 12 or 72,0)
kg.Size = UDim2.new(1,cG and -24 or -84,1,0)
local aBR = not rr and 0 or wW and 62 or id and 114 or 76
GW.Position = w(cG and 40 or 0,cG and not rr and 18 or 8)
GW.Size = UDim2.new(1,cG and -40 or -aBR,0,18)
rv.TextXAlignment = cG and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
rv.Position = cG and w(40,26) or w(0,8)
rv.Size = UDim2.new(1,cG and -40 or 0,0,18)
if cG and Ha < 176 then wW = true end
Yc.Position = w(0,Hb)
if GX then GX.Position = w(0,Hb+20) end
if GY then GY.Position = w(0,Hb+38) end
end
gs:GetPropertyChangedSignal('AbsoluteSize'):Connect(Ye)
Ye()
if not rr then return end
return function(aBS)
local wY = math.max(0, aBS - kf)
if id then
wY = math.min(wY, rq - kf)
GZ.Size = UDim2.fromScale(wY / (rq - kf), 1)
end
rv.Text = XW(wY) .. ((id and not wW) and (' / ' .. XW(rq-kf)) or '')
end
end
function GN.owner(aBT, Hc, aBU, aBV)
local Hd = ew.IsMobile
local wZ, rw, ig = Hd and 12 or 16, Hd and 88 or 112, Hd and 64 or 76
local He = aE(aBT, 'RezDiscordProfileWrap', UDim2.new(1,0,0,rw+128))
He.LayoutOrder = 1
local gt = aE(He, 'RezDiscordProfileCard', gr, nil, o.panel)
bb(gt, 12)
local aBW = ro(gt, o.border, 0.5)
local aBX = ic(gt, {o.panel, o.panel}, 90)
gt.BackgroundColor3 = Color3.new(1,1,1)
local xa = aE(gt, 'ProfileBannerWrap', UDim2.new(1,0,0,rw), nil, o.surface)
bb(xa, 12)
local Yg = cF(xa, 'ProfileBannerImage', gr)
bb(Yg,12)
local Yh = dI('ImageLabel',{Name = 'DiscordProfileEffect', Size = gr, BackgroundTransparency = 1,
ImageTransparency = 0.36, ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = xa})
bb(Yh,12)
local Yi = aE(xa, 'Scrim', UDim2.new(1,0,0,56), UDim2.new(0,0,1,-56), o.panel, 3)
ic(Yi, {o.white,o.white}, 90, {{0,1},{0.68,0.55},{1,0}})
local rx = aE(gt, 'ProfileAvatarRing', w(ig,ig), w(wZ,rw - math.floor(ig*0.54)), o.panel, 5)
bb(rx)
local Yj = cF(rx, 'Avatar', UDim2.new(1,-8,1,-8), w(4,4))
bb(Yj)
local Yk = cF(rx, 'Decoration', UDim2.fromScale(1.18,1.18), UDim2.fromScale(-0.09,-0.09), 2)
Yk.ScaleType = Enum.ScaleType.Fit
local Hf = aE(rx, 'StatusRing', w(20,20), UDim2.new(1,-21,1,-21), o.panel, 4)
bb(Hf)
local Hg = aE(Hf, 'Status', w(12,12), w(4,4), o.offline)
bb(Hg)
local aBY = {online=o.music, idle=o.idle, dnd=o.live, offline=o.offline}
local nd = aE(gt, 'ProfileContentStack', UDim2.new(1,-2*wZ,0,0), w(wZ,rw+4),nil,3)
local Yl = aBK(nd, 8)
local ry = dI('Frame', {Name = 'ProfileHeaderRow', BackgroundTransparency = 1, Size = UDim2.new(1,0,0,36), LayoutOrder = 1, Parent = nd})
local dN = aE(ry, 'BadgesPill', w(0,26), w(0,0), o.night, 4)
dN.BackgroundTransparency = 0.14
dN.Visible = false
bb(dN,8)
local rz = ig + 12
local ih = dd(ry, 'DisplayName', 'riz beo', 20, o.white, Enum.FontWeight.Bold)
ih.Position = w(rz,0)
local aBZ = ic(ih, {o.white, o.white})
local ft = {}
local xb = 8
local function xc()
local Ym = ry.AbsoluteSize.X
local Yn = Ym < ig + 178
rz = Yn and 0 or ig + 12
local Hh = Yn and math.ceil(ig * .46) + 6 or 4
local xd = math.max(0,Ym-rz)
local aCa = #ft == 0 and 0 or (xd >= 240 and 106 or xd >= 160 and 66 or 46)
local Yo = math.max(0,xd-aCa)
ih.Position,ih.Size = w(rz,Hh),w(Yo,26)
local Yp = math.min(Yo, math.ceil(ih.TextBounds.X)) + 8
local Hi = xd-Yp
local ii = math.min(#ft,xb)
if ii < #ft or 12+ii*20 > Hi then
ii = math.clamp(math.floor((Hi-38)/20),0,ii)
end
local Hj = #ft-ii
local Yq = 12+ii*20+(Hj>0 and 26 or 0)
dN.Visible = #ft>0 and Yq<=Hi
dN.Size = w(Yq,26)
dN.Position = w(rz+Yp,Hh)
ry.Size = UDim2.new(1,0,0,math.max(Hh+26,math.ceil(ig*.46)))
for Yr=1,xb do
local Ys=dN:FindFirstChild('Mark'..Yr)
if Ys then Ys.Visible=Yr<=ii end
end
local xe=dN:FindFirstChild('More')
if xe then
xe.Visible=Hj>0
xe.Text,xe.Position='+'..Hj,w(8+20*ii,4)
end
end
ry:GetPropertyChangedSignal('AbsoluteSize'):Connect(xc)
ih:GetPropertyChangedSignal('TextBounds'):Connect(xc)
local function Yt(aCb, aCc, aCd)
local ki = dd(nd,aCb,'',14,aCd)
ki.TextWrapped, ki.TextTruncate = true, Enum.TextTruncate.None
ki.LayoutOrder, ki.Size, ki.AutomaticSize = aCc,UDim2.new(1,0,0,0),Enum.AutomaticSize.Y
ki.Visible = false
return ki
end
local xf = Yt('StatusBubble',2,o.mist)
local xg = Yt('ProfileBioLabel',3,o.text)
xg.RichText = true
local ne = aE(nd,'ProfileActions',UDim2.new(1,0,0,44))
ne.LayoutOrder = 1000
local nf = GR(ne,'CopyId', o.surface)
local ng = GR(ne,'OpenDiscord', o.discord)
nf.Size, ng.Size = UDim2.new(0.4,-4,1,0), UDim2.new(0.6,-4,1,0)
ng.Position = UDim2.new(0.4,4,0,0)
local function Hk()
nf.Text = fr('Sao chép ID','Copy ID')
ng.Text = fr('Hồ sơ Discord','Discord profile')
end
Hk()
nf.Activated:Connect(function()
if e.CopyToClipboard(Hc) then
nf.Text = fr('Đã chép','Copied')
task.delay(1.6,function() if nf.Parent then Hk() end end)
else
h:Notify({Title='Discord ID', Content=Hc, Duration=4})
end
end)
ng.Activated:Connect(function() aBU('https://discord.com/users/' .. Hc, 'Discord') end)
local function Yu()
He.Size = UDim2.new(1,0,0,rw+4+Yl.AbsoluteContentSize.Y+wZ)
end
Yl:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(Yu)
local function Yv()
local xh = ne.AbsoluteSize.X < 264
ne.Size = UDim2.new(1,0,0,xh and 96 or 44)
nf.Size = xh and UDim2.new(1,0,0,44) or UDim2.new(0.4,-4,1,0)
ng.Size = xh and UDim2.new(1,0,0,44) or UDim2.new(0.6,-4,1,0)
ng.Position = xh and w(0,52) or UDim2.new(0.4,4,0,0)
end
ne:GetPropertyChangedSignal('AbsoluteSize'):Connect(Yv)
xc()
Yv()
Yu()

local function rA(nh, aCe)
local rB = aCe or ''
if nh:GetAttribute('Source') == rB and (rB == '' or nh.IsLoaded) then return end
nh:SetAttribute('Source', rB)
nh.Visible = rB ~= ''
if nh.Visible then e.ApplyImageSource(nh, rB) end
end
local xi, Hl = {}, nil
local function Yw()
local aCf = DateTime.now().UnixTimestampMillis
for _, aCg in ipairs(xi) do aCg(aCf) end
end
local function Yx()
for _, Yy in ipairs(nd:GetChildren()) do
if Yy.Name == 'DiscordActivityBox' then Yy:Destroy() end
end
table.clear(xi)
Hl = nil
end
local function aCh(aCi)
return (aCi or ''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('%*%*(.-)%*%*','<b>%1</b>')
end
local function aCj(bM)
if not gt.Parent then return end
Hk()
if not bM then
Yx()
xf.Visible = false
Hg.BackgroundColor3 = o.offline
return
end
rA(Yj,bM.avatarUrl)
rA(Yg,bM.bannerUrl)
rA(Yk,bM.decorationUrl)
rA(Yh,bM.profileEffectUrl)
local Hm = bM.themeColors or {}
local xj = wT(Hm[1] or o.moon,0.135)
aBX.Color = ColorSequence.new(xj, wT(Hm[2] or o.panel,0.035))
rx.BackgroundColor3, Hf.BackgroundColor3, Yi.BackgroundColor3 = xj,xj,xj
aBW.Color = o.border:Lerp(Hm[1] or o.border,0.28)
Hg.BackgroundColor3 = aBY[bM.status] or o.offline
ih.Text = bM.displayName
ih.FontFace = aBV[bM.displayNameFontId] or Font.new(GP, Enum.FontWeight.Bold)
local Yz = bM.displayNameColors or {}
local YA = Yz[1] or bM.displayNameColor or o.white
aBZ.Color = ColorSequence.new(XU(YA),XU(Yz[2] or YA))
xf.Text = bM.customStatus or ''
xf.Visible = xf.Text ~= ''
xg.Text = aCh(bM.bio)
xg.Visible = xg.Text ~= ''
ft = bM.badges or {}
local Hn = math.min(#ft,xb)
for rC = 1,xb do
local ni = dN:FindFirstChild('Mark' .. rC)
if rC <= Hn then
ni = ni or cF(dN,'Mark' .. rC, w(16,16),w(8+(rC-1)*20,5))
ni.ScaleType = Enum.ScaleType.Fit
rA(ni,ft[rC].iconUrl)
elseif ni then ni:Destroy() end
end
local kj = dN:FindFirstChild('More')
if #ft > 0 then
kj = kj or dd(dN,'More','',12,o.text)
kj.Text, kj.Position, kj.Size = '+' .. (#ft-Hn),w(8+20*Hn,4),w(28,18)
elseif kj then kj:Destroy() end
xc()
local YB = (bM.activities and bM.activities[1]) or bM.playing
local YC = YB and {YB} or {}
local YD = e.GetActiveLocale() .. game:GetService('HttpService'):JSONEncode(YC)
if Hl ~= YD then
Yx()
Hl = YD
for aCk, aCl in ipairs(YC) do
local YE = aBN(nd,aCl,4+aCk)
if YE then xi[#xi+1] = YE end
end
end
Yw()
end
return gt,aCj,Yw
end
function GN.player(Ho, aCm, fu)
fu = typeof(fu) == 'table' and fu or {}
local nj = game:GetService('Players').LocalPlayer
if not nj then return end
local bd = fu.ProfileMonochrome == true
local YF = fu.UnicodeMorphName == true
local nk = typeof(fu.Tier) == 'string' and fu.Tier or ''
local eD = nk:lower() == 'premium' or nk:lower() == 'vip'
if nk == '' then
pcall(function() eD = nj.HasRobloxSubscription == true end)
if not eD then pcall(function() eD = nj.MembershipType == Enum.MembershipType.Premium end) end
end
local gu = bd and o.monoWhite or (eD and o.sun or o.mist)
local nl = bd and o.monoBg or o.night
local be = aE(Ho.Container,'RezHomeWelcomeCard',UDim2.new(1,0,0,184),nil,nl)
be.LayoutOrder, be.ClipsDescendants = 0,true
bb(be,12)
local xk = cF(be,'Nightfall',gr)
local YG = typeof(fu.ProfileBackground) == 'string' and fu.ProfileBackground ~= '' and fu.ProfileBackground or (bd and 'nightfall_bw.png' or 'nightfall.png')
local xl = wS(YG)
if xl == '' and YG ~= 'nightfall.png' then
xl = wS('nightfall.png')
end
xk.Image = xl
if bd then
xk.ImageColor3 = ar(185, 185, 185)
xk.ImageTransparency = xl ~= '' and 0.35 or 1
end
bb(xk,12)
local YH = aE(be,'Dusk',gr,nil,nl,2)
bb(YH,12)
ic(YH,{o.white,o.white},0,{{0,0.015},{0.34,0.09},{0.63,0.44},{1,0.78}})
local YI = aE(be,'Horizon',gr,nil,nl,3)
bb(YI,12)
ic(YI,{o.white,o.white},90,{{0,0.78},{0.55,0.9},{1,0.15}})
local aCn = ro(be,Color3.new(1,1,1),0.08)
local Hp = bd and ar(64,64,64) or (eD and ar(114,89,57) or ar(48,72,105))
local aCo = dI('UIGradient',{Rotation=0,Color=ColorSequence.new({
ColorSequenceKeypoint.new(0,o.white),ColorSequenceKeypoint.new(0.045,gu),
ColorSequenceKeypoint.new(0.24,Hp),ColorSequenceKeypoint.new(0.88,Hp),
ColorSequenceKeypoint.new(1,Hp)
}),Parent=aCn})
local YJ = {}
for xm = 1,4 do
local YK = xm % 2 == 1
local aCp = {w(12,0), UDim2.new(1,-1,0,12), UDim2.new(0,12,1,-1), w(0,12)}
local YL = aE(be,'RimLight'..xm,YK and UDim2.new(1,-24,0,1) or UDim2.new(0,1,1,-24),aCp[xm],o.white,10)
local aCq = ic(YL,{gu,o.white,gu},YK and 0 or 90,{{0,1},{0.28,0.92},{0.5,0.06},{0.72,0.92},{1,1}})
YJ[xm] = {YL,aCq}
end
local function aCr(aCs)
local YM, YN = math.max(be.AbsoluteSize.X-24,1), math.max(be.AbsoluteSize.Y-24,1)
local rD = (YM+YN)*2
local YO = ((aCs/8.5+0.18)%1)*rD
for YP, YQ in ipairs(YJ) do
local Hq = YP%2==1 and YM or YN
local Hr = (YO + rD*0.5) % rD - rD*0.5
if Hr < -Hq*0.5 then Hr += rD end
local YR = Hr / Hq - 0.5
local YS = math.abs(YR) <= 0.9
YQ[1].Visible = YS
if YS then
local YT = (YP>2 and -1 or 1)*YR
YQ[2].Offset = Vector2.new(YT,YT)
end
YO -= Hq
end
end
local nm = aE(be,'Portrait',w(164,164),UDim2.new(1,-4,1,4),nil,4)
nm.AnchorPoint = Vector2.new(1,1)
local aCt = string.format('rbxthumb://type=AvatarBust&id=%d&w=420&h=420',nj.UserId)
if eD and not bd then
local YU = cF(nm,'CelestialArc', UDim2.fromScale(1.32,1.32),UDim2.fromScale(-0.16,-0.19),1)
YU.Image = wS('halo.png')
YU.ImageTransparency = 0.07
end
local YV = aE(nm,'AvatarImages',gr,nil,nil,2)

for aCu, YW in ipairs({-4,-2,2,4,0}) do
local Hs = YW == 0
local rE = cF(YV,Hs and 'WelcomeAvatar' or 'SoftEdge',gr,w(YW,0),aCu)
rE.Image, rE.ScaleType = aCt, Enum.ScaleType.Fit
rE.ImageTransparency = Hs and 0 or 0.83
if bd then rE.ImageColor3 = o.monoWhite end
ic(rE,{o.white,o.white},0,Hs and {{0,1},{0.15,0.69},{0.37,0},{1,0}}
or {{0,1},{0.15,0.08},{0.34,0.85},{0.44,1},{1,1}})
end
local Ht = cF(nm,'HiddenAvatarIcon',w(48,48),UDim2.new(0.5,-24,0.5,-24),2)
ke(Ht,'user-round',bd and o.monoMuted or o.muted)
Ht.Visible = false
local rF = aE(be,'WelcomeLeft',UDim2.new(0.60,0,1,0),w(16,16),nil,7)
local aCv = dd(rF,'Greeting','',12,gu,Enum.FontWeight.SemiBold)
local nn = dd(rF,'DisplayName','',24,bd and o.monoWhite or o.white,Enum.FontWeight.Bold)
local xn = dd(rF,'Username','',14,bd and o.monoMuted or o.text)
if eD and not bd then ic(nn,{o.white, o.sun, o.white},12) end
nn.Position, xn.Position = w(0,24),w(0,56)
local xo = aE(be,'Privacy',UDim2.new(1,-32,0,44),UDim2.new(0,16,1,-56),nil,8)
local aCw = bd and o.monoSurface or (eD and ar(65,49,30) or ar(27,47,77))
local kk = aE(xo,'Membership',w(106,32),w(0,6),aCw)
bb(kk,8)
ro(kk,gu,0.63)
local xp = cF(kk,'Emblem',w(16,16),w(10,8))
ke(xp,eD and 'crown' or 'sparkles',gu)
local rG = dd(kk,'Tier','',12,gu,Enum.FontWeight.Bold)
rG.Position, rG.Size = w(32,6),UDim2.new(1,-36,0,20)
local function YX(aCx,aCy)
local rH = GR(xo,aCx,nl)
rH.BackgroundTransparency = 0.26
ro(rH,bd and o.monoBorder or o.mist,bd and 0.45 or 0.78)
local YY = cF(rH,'Icon',w(16,16),w(12,14),2)
ke(YY,aCy,bd and o.monoWhite or o.text)
local Hu = dd(rH,'Label','',12,bd and o.monoWhite or o.text)
Hu.Position,Hu.Size = w(34,0),UDim2.new(1,-38,1,0)
return rH,YY,Hu
end
local Hv, aCz, aCA = YX('ToggleName','eye-off')
local Hw, aCB, aCC = YX('ToggleAvatar','user')
local kl, km = false,false
local Hx = 0
local function YZ()
if kl then
nn.Text = e.Translate('HiddenUser')
xn.Text = '@hidden'
elseif YF then
nn.Text = XD(Hx, 10)
xn.Text = '@' .. XD(Hx + 17, 7)
else
nn.Text = nj.DisplayName
xn.Text = '@' .. nj.Name
end
end
local function xq()
aCv.Text = e.Translate('WelcomeBack')
YZ()
YV.Visible,Ht.Visible = not km,km
rG.Text = nk ~= '' and nk ~= 'Free' and nk or e.Translate(eD and 'TierPremium' or 'TierFree')
aCA.Text,aCC.Text = e.Translate('HideNameBtn'),e.Translate('HideAvatarBtn')
Hv.BackgroundColor3 = kl and (bd and o.monoSurface or o.surface) or nl
Hw.BackgroundColor3 = km and (bd and o.monoSurface or o.surface) or nl
ke(aCz,kl and 'eye' or 'eye-off',kl and gu or (bd and o.monoWhite or o.text))
ke(aCB,km and 'eye' or 'user',km and gu or (bd and o.monoWhite or o.text))
end
Hv.Activated:Connect(function() kl = not kl; xq() end)
Hw.Activated:Connect(function() km = not km; xq() end)
e.AddSignal(h.LanguageChanged,xq)
xq()
local xr = false
local function Za()
local fv = be.AbsoluteSize.X
xr = fv < 240
local xs = fv < 368
local no = fv < 280 and 12 or 16
local gv = fv < 240
local Zb = gv and 246 or xs and 202 or 184
local rI = math.min(math.floor(fv * (xs and 0.46 or 0.40)),Zb)
be.Size = UDim2.new(1,0,0,Zb)
rF.Position = w(no,16)
rF.Size = w(gv and fv - 2*no or math.max(72,fv - no - math.floor(rI*0.90)),94)
nn.TextSize = xs and 20 or 24
if gv then rI = math.min(rI, math.max(60,fv - 108),100) end
nm.Size = w(rI,rI)
nm.Position = UDim2.new(1,0,1,xs and -48 or 4)
xo.Position, xo.Size = UDim2.new(0,no,1,-56),UDim2.new(1,-2*no,0,44)
local rJ = fv - 2*no
local Hy = (gv and rJ < 160) or (not gv and rJ < 270)
local Hz = gv and -8 or math.clamp(rJ - 104,76,108)
local HA = Hy and (gv and math.max(44,math.floor((rJ-8)/2)) or 44) or math.min(80,math.floor((rJ-Hz-16)*0.5))
kk.Size = w(gv and math.min(104,math.max(84,fv-88)) or Hz,32)
kk.Position = w(0,gv and -68 or 6)
xp.Visible = kk.Size.X.Offset >= 100
rG.Position = w(xp.Visible and 32 or 8,6)
rG.Size = UDim2.new(1,xp.Visible and -36 or -12,0,20)
for aCD,xt in ipairs({Hv,Hw}) do
xt.Size = w(HA,44)
xt.Position = w(Hz+8+(aCD-1)*(HA+8),0)
xt:FindFirstChild('Label').Visible = not Hy
xt:FindFirstChild('Icon').Position = w(Hy and math.floor((HA-16)/2) or 10,14)
end
end
be:GetPropertyChangedSignal('AbsoluteSize'):Connect(Za)
Za()
local Zc = wS('butterfly.png')
local Zd = {}
if Zc ~= '' then
for np,rK in ipairs({{0.53,0.21,25},{0.62,0.56,17},{0.93,0.20,19},{0.45,0.48,12},{0.92,0.81,28}}) do
local nq = cF(be,'Butterfly' .. np,w(rK[3],rK[3]*0.75),nil,np==5 and 6 or 3)
nq.Image, nq.ImageColor3 = Zc, bd and (np%2==1 and o.monoWhite or o.monoMuted) or (eD and np%2==1 and o.sun or o.white)
nq.AnchorPoint = Vector2.new(0.5,0.5)
nq.ScaleType = Enum.ScaleType.Stretch
if np==4 then nq.ImageTransparency = 0.3 end
Zd[np] = {img=nq,x=rK[1],y=rK[2],size=rK[3]}
end
end
local HB = 0
local xu, Ze = 0, -1
local function HC(xv)
aCr(xv)
aCo.Rotation = (xv * 29 + 12) % 360
for gw,ij in ipairs(Zd) do
local xw = (0.71+gw*0.083)*xv + gw*2.29
local aCE = 0.38+0.62*math.abs(math.sin(xv*(4.9+gw*0.29)+gw))
ij.img.Size = w(ij.size*aCE, ij.size*0.75)
local Zf, Zg = ij.x,ij.y
if xr then
Zf = gw % 2 == 0 and 0.68 or 0.92
Zg = 0.32 + 0.083 * gw
end
ij.img.Visible = not xr or (gw ~= 2 and gw ~= 5)
ij.img.Position = UDim2.fromScale(Zf+math.cos(xw)*0.042,Zg+math.sin(1.43*xw)*(xr and 0.035 or 0.09)+math.sin(2.1*xw)*0.026)
ij.img.Rotation = math.cos(xw)*19 + (gw%2==0 and 21 or -21)
end
end
HC(0)
local HD = false
pcall(function()
local function Zh()
HD = ww.ReducedMotionEnabled
if HD then HC(0) end
end
e.AddSignal(ww:GetPropertyChangedSignal('ReducedMotionEnabled'), Zh)
Zh()
end)
local aCF = game:GetService('RunService')
e.AddSignal(aCF.PreRender,function(Zi)
if h.Unloaded or not be.Parent or not aCm.Root.Visible or not Ho.ContainerFrame.Visible then return end
if YF and not kl then
HB += math.min(Zi, 0.1)
if HB >= 0.16 then
HB = 0
Hx += 1
YZ()
end
end
if HD then return end
if be.AbsolutePosition.Y + be.AbsoluteSize.Y < Ho.ContainerFrame.AbsolutePosition.Y then return end
xu += math.min(Zi,0.08)
if xu-Ze >= 1/90 then
Ze = xu
HC(xu)
end
end)
return be
end
return GN
end)()


function h:Window(y)
if h.CreatedWindow ~= nil then
error(ai('You cannot create more than one window.', 2), 2)
end
y = typeof(y) == 'table' and y or {}

h.RezHubLocked = true
h.VerifiedTick = true
local Zj = typeof(y.Title) == 'string' and y.Title or ''
if Zj == '' or not Zj:lower():find('rez', 1, true) then
y.Title = 'Rez Hub'
end
local aCG = typeof(y.SubTitle) == 'string' and y.SubTitle or ''
if not aCG:lower():find('rezhub', 1, true) then
y.SubTitle = 'discord.gg/rezhub'
end
y.AutoSocialTabs = true
y.MinSize = (typeof(y.MinSize) == 'Vector2' and {(y.MinSize)} or {(Vector2.new(ew.IsMobile and 320 or 470, ew.IsMobile and 240 or 380))})[1]
local nr, ns = ew.ResolveWindowSize(y.Size, y.MinSize)
if y.Resize == true then
nr = UDim2.fromOffset(h.Utilities:Resize(nr.X.Offset, nr.Y.Offset))
ns = Vector2.new(h.Utilities:Resize(ns.X, ns.Y))
nr, ns = ew.ResolveWindowSize(nr, ns)
end
y.Size = nr
y.MinSize = ns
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
local aCH = (typeof(y.Theme) == 'string' and {(y.Theme)} or {'Vynixu'})[1]
h.Theme = (typeof(as.Theme) == 'string' and table.find(h.Themes, as.Theme)) and as.Theme or aCH
local aCI = ew.IsMobile and math.min(y.TabWidth or ew.Window.DefaultTabWidth, 100) or (y.TabWidth or 160)
local s = dH(qZ.Window) {
Config = y,
Parent = mK,
Size = y.Size,
MinSize = y.MinSize,
Title = y.Title,
SubTitle = y.SubTitle or 'discord.gg/rezhub',
TabWidth = aCI,
Mobile = y.Mobile or {
GetIcon = function(aCJ)
return h.Utilities:GetIcon(aCJ and 'phosphor-eye' or 'phosphor-eye-slash')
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
mK.Name = 'RezHub_' .. tostring(y.Title or 'RezHub'):gsub('[^%w_%-]', '_')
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
local HE = s.TabManager:New(e.Translate('SettingsTab'), 'settings', s.TabHolder, {
IsSystem = true,
LayoutOrder = 999999,
LocaleKey = 'SettingsTab'
})
s.SettingsTab = HE

local aCK = {
vi = 'Tiếng Việt',
en = 'English'
}
local aCL = {'Auto', 'vi', 'en'}
local aCM = (e.Locale.Mode == 'Auto' or e.Locale.Mode == '' or e.Locale.Mode == nil) and 'Auto' or e.GetActiveLocale()

local kn = HE:AddSection(e.Translate('SettingsInterfaceSection'))
local xx = kn:AddDropdown('FluentBuiltInLanguage', {
Title = e.Translate('SettingsLanguageTitle'),
Description = e.Translate('SettingsLanguageDesc'),
Values = aCL,
Multi = false,
Default = aCM,
Displayer = function(HF)
if HF == 'Auto' then
return e.Translate('SettingsAutoLangOption')
end
return aCK[HF] or tostring(HF)
end,
Callback = function(aCN)
local Zk = aCN or 'Auto'
if Zk ~= e.Locale.Mode then
h:SetLanguage(Zk)
end
end
})

local Zl = kn:AddToggle('FluentBuiltInAutoTranslate', {
Title = e.Translate('SettingsAutoTranslateTitle'),
Description = e.Translate('SettingsAutoTranslateDesc'),
Default = e.Locale.AutoTranslate,
Callback = function(Zm)
if Zm ~= e.Locale.AutoTranslate then
h:SetAutoTranslate(Zm)
end
end
})

local HG = false
local xy = kn:AddDropdown('FluentBuiltInTheme', {
Title = e.Translate('SettingsThemeTitle'),
Description = e.Translate('SettingsThemeDesc'),
Values = h.Themes,
Multi = false,
Default = h.Theme,
Callback = function(HH)
if not HG and HH and HH ~= h.Theme then
h:SetTheme(HH)
end
end
})
e.AddSignal(h.ThemeChanged, function(Zn)
if xy.Value ~= Zn then
HG = true
xy:SetValue(Zn)
HG = false
end
end)

local Zo = kn:AddSlider('FluentBuiltInWinTrans', {
Title = e.Translate('SettingsWinTransTitle'),
Description = e.Translate('SettingsWinTransDesc'),
Default = s.BackgroundState.MenuTransparency or 0,
Min = 0,
Max = 0.85,
Rounding = 2,
Callback = function(Zp)
if math.abs((tonumber(Zp) or 0) - (s.BackgroundState.MenuTransparency or 0)) > 0.001 then
s:SetWindowTransparency(Zp)
end
end
})

local Zq = kn:AddSlider('FluentBuiltInFontSize', {
Title = e.Translate('SettingsFontSizeTitle'),
Description = e.Translate('SettingsFontSizeDesc'),
Default = e.FontSize or 14,
Min = 14,
Max = 20,
Rounding = 0,
Callback = function(aCO)
local Zr = math.clamp(math.floor((tonumber(aCO) or 14) + 0.5), 14, 20)
if Zr ~= e.FontSize then
h:SetFontSize(Zr)
end
end
})

local Zs = kn:AddDropdown('FluentBuiltInFontFamily', {
Title = e.Translate('SettingsFontFamilyTitle'),
Description = e.Translate('SettingsFontFamilyDesc'),
Values = e.FontPresetOrder,
Multi = false,
Default = e.FontFamily or 'Default',
Displayer = function(Zt)
local Zu = e.FontPresets and e.FontPresets[Zt]
return (Zu and Zu.Label) or tostring(Zt)
end,
Callback = function(aCP)
local Zv = aCP or 'Default'
if Zv ~= e.FontFamily then
h:SetFontFamily(Zv)
end
end
})

local gx = HE:AddSection(e.Translate('SettingsBackgroundSection'))
local nt = s.BackgroundState.Source or ''
local ik = gx:AddInput('FluentBuiltInBgInput', {
Title = e.Translate('SettingsBgInputTitle'),
Description = e.Translate('SettingsBgInputDesc'),
Default = nt,
Placeholder = e.Translate('SettingsBgInputPlaceholder'),
Finished = false,
Callback = function(aCQ)
nt = tostring(aCQ or '')
end
})

local Zw = gx:AddButton({
Title = e.Translate('SettingsBgApplyTitle'),
Description = e.Translate('SettingsBgApplyDesc'),
Callback = function()
s:SetBackgroundImage(nt)
end
})

local Zx = gx:AddButton({
Title = e.Translate('SettingsBgResetTitle'),
Description = e.Translate('SettingsBgResetDesc'),
Callback = function()
nt = ''
ik:SetValue('')
s:ResetBackground()
end
})

local ko = nil
local function Zy()
local Zz = e.ListSavedBackgrounds()
if #Zz == 0 then
return {'__none__'}
end
return Zz
end

local il = gx:AddDropdown('FluentBuiltInBgSaved', {
Title = e.Translate('SettingsBgSavedTitle'),
Description = e.Translate('SettingsBgSavedDesc'),
Values = Zy(),
Multi = false,
AllowNull = true,
Default = (typeof(s.BackgroundState.Source) == 'string' and table.find(e.ListSavedBackgrounds(), s.BackgroundState.Source)) and s.BackgroundState.Source or nil,
Displayer = function(ZA)
if ZA == '__none__' then
return e.Translate('SettingsBgNoSaved')
end
return e.FormatSavedBackgroundName(ZA)
end,
Callback = function(kp)
if not kp or kp == '__none__' then
ko = nil
return
end
ko = kp
nt = kp
ik:SetValue(kp)
if kp ~= s.BackgroundState.Source then
s:SetBackgroundImage(kp)
end
end
})

local function HI()
local ZB = Zy()
if ko and not table.find(ZB, ko) then
ko = nil
rawset(il, 'Value', nil)
end
il:SetValues(ZB)
il:Display()
end
s._bgListListeners = s._bgListListeners or {}
s._bgListListeners[#s._bgListListeners + 1] = HI

local ZC = gx:AddButton({
Title = e.Translate('SettingsBgDeleteTitle'),
Description = e.Translate('SettingsBgDeleteDesc'),
Callback = function()
local xz = ko
if not xz or xz == '__none__' then
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleteEmpty'),
Duration = 3
}
return
end
local aCR = e.DeleteSavedBackground(xz)
if aCR then
if s.BackgroundState.Source == xz then
nt = ''
ik:SetValue('')
s:ResetBackground()
end
ko = nil
rawset(il, 'Value', nil)
HI()
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleted'),
Duration = 3
}
else
HI()
end
end
})

local xA = gx:AddDropdown('FluentBuiltInBgScale', {
Title = e.Translate('SettingsBgScaleTitle'),
Description = e.Translate('SettingsBgScaleDesc'),
Values = {'Crop', 'Fit', 'Tile', 'Stretch'},
Multi = false,
Default = s.BackgroundState.ScaleMode or 'Crop',
Displayer = function(aCS)
return e.Translate('SettingsScale' .. tostring(aCS))
end,
Callback = function(aCT)
local ZD = aCT or 'Crop'
if ZD ~= s.BackgroundState.ScaleMode then
s:SetBackgroundScale(ZD)
end
end
})

local ZE = gx:AddSlider('FluentBuiltInBgTrans', {
Title = e.Translate('SettingsBgTransTitle'),
Description = e.Translate('SettingsBgTransDesc'),
Default = s.BackgroundState.ImageTransparency,
Min = 0,
Max = 0.9,
Rounding = 2,
Callback = function(ZF)
if math.abs((tonumber(ZF) or 0) - (s.BackgroundState.ImageTransparency or 0)) > 0.001 then
s:SetBackgroundTransparency(ZF)
end
end
})

local ZG = gx:AddSlider('FluentBuiltInBgOverlay', {
Title = e.Translate('SettingsBgOverlayTitle'),
Description = e.Translate('SettingsBgOverlayDesc'),
Default = s.BackgroundState.OverlayTransparency,
Min = 0.05,
Max = 1,
Rounding = 2,
Callback = function(ZH)
if math.abs((tonumber(ZH) or 0.55) - (s.BackgroundState.OverlayTransparency or 0.55)) > 0.001 then
s:SetBackgroundOverlay(ZH)
end
end
})

local function aCU()
kn:SetTitle(e.Translate('SettingsInterfaceSection'))
xx:SetTitle(e.Translate('SettingsLanguageTitle'))
xx:SetDesc(e.Translate('SettingsLanguageDesc'))
xx:BuildDropdownList()
xx:Display()
Zl:SetTitle(e.Translate('SettingsAutoTranslateTitle'))
Zl:SetDesc(e.Translate('SettingsAutoTranslateDesc'))
xy:SetTitle(e.Translate('SettingsThemeTitle'))
xy:SetDesc(e.Translate('SettingsThemeDesc'))
Zo:SetTitle(e.Translate('SettingsWinTransTitle'))
Zo:SetDesc(e.Translate('SettingsWinTransDesc'))
Zq:SetTitle(e.Translate('SettingsFontSizeTitle'))
Zq:SetDesc(e.Translate('SettingsFontSizeDesc'))
Zs:SetTitle(e.Translate('SettingsFontFamilyTitle'))
Zs:SetDesc(e.Translate('SettingsFontFamilyDesc'))
gx:SetTitle(e.Translate('SettingsBackgroundSection'))
ik:SetTitle(e.Translate('SettingsBgInputTitle'))
ik:SetDesc(e.Translate('SettingsBgInputDesc'))
if ik.Instance and ik.Instance.Frame then
local ZI = ik.Instance.Frame:FindFirstChildWhichIsA('TextBox', true)
if ZI then
ZI.PlaceholderText = e.Translate('SettingsBgInputPlaceholder')
end
end
Zw:SetTitle(e.Translate('SettingsBgApplyTitle'))
Zw:SetDesc(e.Translate('SettingsBgApplyDesc'))
Zx:SetTitle(e.Translate('SettingsBgResetTitle'))
Zx:SetDesc(e.Translate('SettingsBgResetDesc'))
il:SetTitle(e.Translate('SettingsBgSavedTitle'))
il:SetDesc(e.Translate('SettingsBgSavedDesc'))
il:BuildDropdownList()
il:Display()
ZC:SetTitle(e.Translate('SettingsBgDeleteTitle'))
ZC:SetDesc(e.Translate('SettingsBgDeleteDesc'))
xA:SetTitle(e.Translate('SettingsBgScaleTitle'))
xA:SetDesc(e.Translate('SettingsBgScaleDesc'))
xA:BuildDropdownList()
xA:Display()
ZE:SetTitle(e.Translate('SettingsBgTransTitle'))
ZE:SetDesc(e.Translate('SettingsBgTransDesc'))
ZG:SetTitle(e.Translate('SettingsBgOverlayTitle'))
ZG:SetDesc(e.Translate('SettingsBgOverlayDesc'))
end
e.AddSignal(h.LanguageChanged, aCU)
end

if true then
local df = typeof(y.Social) == 'table' and y.Social or {}
local HJ = tostring(df.DiscordUserId or '')
local HK = (HJ == '1513624002239795295' or HJ == '1542784329703227425')
and HJ or '1513624002239795295'
local ZJ = tostring(df.TikTok or '')
local rL = ZJ:lower():find('rezhub', 1, true)
and ZJ:gsub('(@rezhub)_official', '%1.official') or 'https://www.tiktok.com/@rezhub.official'
if typeof(y.Profile) == 'table' then
if df.ProfileImage == nil and y.Profile.Image ~= nil then
df.ProfileImage = y.Profile.Image
end
if df.ProfileBackground == nil and y.Profile.Background ~= nil then
df.ProfileBackground = y.Profile.Background
end
if df.ProfileMonochrome == nil and y.Profile.Monochrome ~= nil then
df.ProfileMonochrome = y.Profile.Monochrome
end
if df.UnicodeMorphName == nil and y.Profile.UnicodeMorphName ~= nil then
df.UnicodeMorphName = y.Profile.UnicodeMorphName
end
end
local xB = 'rezhub'
local xC = 'https://discord.gg/rezhub'
local HL = ew.IsMobile

local xD = s.TabManager:New(e.Translate('HomeTab'), 'house', s.TabHolder, {
IsSystem = true,
LayoutOrder = -2,
LocaleKey = 'HomeTab'
})
local xE = s.TabManager:New(e.Translate('InfoTab'), 'shield-check', s.TabHolder, {
IsSystem = true,
LayoutOrder = -1,
LocaleKey = 'InfoTab'
})
local aCV = xD
s.HomeTab = xD
s.InfoTab = xE
s.DiscordTab = xD

local function ZK(ZL, aCW)
local aCX = e.OpenExternalUrl(ZL)
h:Notify {
Title = aCW or 'Rez Hub',
Content = aCX and (e.Translate('CopiedPrefix') .. ': ' .. ZL) or e.Translate('ClipboardUnsupported'),
Duration = 3
}
end





local function aCY()
local aCZ, aDa = e.OpenDiscordInvite(xB)
h:Notify {
Title = 'Discord',
Content = aCZ and (e.Translate('DiscordOpeningNotice') .. ': ' .. aDa) or e.Translate('ClipboardUnsupported'),
Duration = 4
}
end

local aDb = true
local ZM = xE:AddSection('Rez Hub Official')
local aDc = HL and 34 or 40


local aDd = {
[1] = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
[2] = Font.new('rbxasset://fonts/families/Merriweather.json', Enum.FontWeight.Bold),
[3] = Font.new('rbxasset://fonts/families/FredokaOne.json', Enum.FontWeight.Regular),
[4] = Font.new('rbxasset://fonts/families/Bangers.json', Enum.FontWeight.Regular),
[5] = Font.new('rbxasset://fonts/families/Michroma.json', Enum.FontWeight.Regular),
[6] = Font.new('rbxasset://fonts/families/PressStart2P.json', Enum.FontWeight.Regular),
[7] = Font.new('rbxasset://fonts/families/PermanentMarker.json', Enum.FontWeight.Regular),
[8] = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Bold)
}

local xF, HM, aDe = XB.owner(ZM.Container, HK, ZK, aDd)
local xG = ZM:AddButton({
Title = 'TikTok • @rezhub.official',
Description = rL,
Avatar = '',
AvatarSize = aDc,
AccentColor = Color3.fromRGB(238, 29, 82),
Fallback = '♪',
Verified = false,
Callback = function()
ZK(rL, 'TikTok')
end
})

XB.player(xD, s, df)
if df.WindowPortrait == true then
dH(qZ.KeySystem).AttachPortrait(s, df)
end
local nu = aCV:AddBanner({
Title = 'Rez Hub Community',
Description = xC,
BannerHeight = HL and 96 or 124,
Avatar = '',
AvatarFallbackIcon = 'discord',
AvatarSize = HL and 54 or 64,
AvatarCorner = 16,
Verified = aDb,
Stats = {
{Text = '... ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = '... ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
},
ButtonText = e.Translate('JoinDiscordBtn') .. '  (' .. xC .. ')',
ButtonColor = Color3.fromRGB(88, 101, 242),
Callback = aCY
})

local HN, ZN

local function ZO(im)
if not im then
return
end
ZN = im
local aDf = im.name or 'Rez Hub Community'
local aDg = (im.description and im.description ~= '') and im.description or xC
local aDh = {
{Text = e.FormatNumber(im.online or 0) .. ' ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = e.FormatNumber(im.members or 0) .. ' ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
}
nu:SetTitle(aDf)
nu:SetDesc(aDg)
nu:SetStats(aDh)

end
e.AddSignal(h.LanguageChanged, function()
local aDi = e.Translate('JoinDiscordBtn') .. '  (' .. xC .. ')'
nu:SetButtonText(aDi)

HM(HN)
ZO(ZN)
end)

task.spawn(function()
while h.IntroPlaying do
task.wait(0.25)
end
task.wait(0.15)
local ZP = e.FetchLanyardUser(HK)
if h.Unloaded or not xF.Parent then return end
HN = ZP
HM(ZP)
task.wait(0.2)
local nv = e.FetchDiscordInviteStats(xB)
if nv then
ZO(nv)
if nv.iconUrl then
nu:SetAvatar(nv.iconUrl, 'dc_srv_icon_' .. xB)
end
if nv.bannerUrl then
nu:SetBanner(nv.bannerUrl, 'dc_srv_banner_' .. xB)
end
end
task.wait(0.2)
local fw = e.FetchSocialProfileMeta(rL)
if fw then
if fw.title and fw.title ~= '' then
xG:SetTitle('TikTok • ' .. fw.title)
end
xG:SetDesc((fw.summary and fw.summary ~= '') and fw.summary or rL)
if fw.image and fw.image ~= '' then
xG:SetAvatar(fw.image, 'tt_av_rezhub')
end
else
xG:SetDesc(rL)
end

local HO = 0
while not h.Unloaded and xF.Parent do
task.wait(1)
HO += 1
if h.Unloaded or not xF.Parent then break end
if xE.ContainerFrame and xE.ContainerFrame.Visible and s.Root.Visible then
aDe()
if HO >= 15 then
HO = 0
local ZQ = e.FetchLanyardUser(HK)
if xF.Parent and not h.Unloaded then
HN = ZQ
HM(ZQ)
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
local dO = typeof(y.Intro) == 'table' and y.Intro or {}
s.Root.Visible = false
if s.AcrylicPaint and s.AcrylicPaint.SetPaused then
s.AcrylicPaint.SetPaused(true)
end
local aDj = (typeof(dO.Title) == 'string' and dO.Title:lower():find('rez', 1, true)) and dO.Title or 'REZ HUB'
h:PlayIntro({
Title = aDj,
SoundId = dO.SoundId,
Volume = dO.Volume,
SkipChecks = dO.SkipChecks,
ManualReady = dO.ManualReady,
MinDuration = dO.MinDuration,
ShakeIntensity = dO.ShakeIntensity,
CameraShake = dO.CameraShake,
Quality = dO.Quality,
ReducedMotion = dO.ReducedMotion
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

function h:SetLanguage(HP)
e.Locale.Mode = (typeof(HP) == 'string' and HP ~= '') and HP or 'Auto'
e.SaveSettings({LanguageMode = e.Locale.Mode})
e.UpdateLocale()
end

function h:SetAutoTranslate(aDk)
local ZR = aDk ~= false
e.SaveSettings({AutoTranslate = ZR})
e.SetAutoTranslate(ZR)
end

function h:Translate(aDl, aDm)
return e.Translate(aDl, aDm)
end

function h:RegisterTranslations(aDn, aDo)
e.RegisterTranslations(aDn, aDo)
end

function h:SetAssetBaseUrl(ZS)
if typeof(ZS) == 'string' then
e.AssetBaseUrl = ZS
table.clear(e.CustomIconCache)
end
end

function h:SetStatus(bih, bii) end
h.SetActivity = h.SetStatus
function h:ClearStatus() end

function h:AddWindow(aDp)
return h:Window(aDp)
end

function h:CreateWindow(aDq)
return h:Window(aDq)
end

function h:CreateKaitun(aDr)
return dH(qZ.Kaitun).New(h, aDr)
end
h.Kaitun = h.CreateKaitun
h.AddKaitun = h.CreateKaitun

function h:CreateKeyWindow(aDs)
return dH(qZ.KeySystem).New(h, aDs)
end
h.KeyWindow = h.CreateKeyWindow
h.AddKeyWindow = h.CreateKeyWindow
h.CreateKeySystem = h.CreateKeyWindow

do


local function ZT(xH, aDt)
if typeof(xH) ~= 'table' or typeof(isfile) ~= 'function' then return nil end
local ZU = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not ZU then return nil end
local xI = {}
local aDu = aDt or (typeof(shared) == 'table' and shared.RezLastUpdateScene)
for _, ZV in ipairs(xH) do
if ZV ~= aDu then table.insert(xI, ZV) end
end
local rM = #xI > 0 and xI[math.random(1,#xI)] or xH[1]
if not rM then return nil end
if typeof(shared) == 'table' then shared.RezLastUpdateScene = rM end
local ZW = bK.path('videos/scene-' .. rM)
return {
Key = rM, Poster = ZW .. '.jpg', Video = ZW .. '.webm', Asset = bK.asset or ZU,
Size = {width=768, height=432},
Next = function(aDv) return ZT(xH, aDv or rM) end
}
end

function h:BuildBannerV4(ZX, ZY)
local ap = {}
for aDw, aDx in pairs(typeof(ZY) == 'table' and ZY or {}) do
ap[aDw] = aDx
end
local ZZ = tonumber(game and game.PlaceId) or 0
local aaa = (typeof(ap.Fallback) == 'string' and ap.Fallback ~= '') and ap.Fallback
or (ZZ > 0 and ('rbxthumb://type=GameThumbnail&id=' .. tostring(ZZ) .. '&w=768&h=432') or '')
ap.BannerHeight = ap.BannerHeight or 'Auto'
ap.PopoutHeight = ap.PopoutHeight or 'Auto'
ap.PopoutMode = ap.PopoutMode or 'SceneSync'
ap.PopoutOverlapHeader = false
ap.PopoutFocusX = ap.PopoutFocusX or 0.5
ap.PopoutFocusY = ap.PopoutFocusY or 0
ap.Animated = ap.Animated ~= false

if ap.LoopGallery == nil then ap.LoopGallery = {'1', '2', '3', '4'} end
local xJ = ZT(ap.LoopGallery)
if xJ then
ap.LoopScene = xJ
ap.Banner = xJ.Poster
ap.BackgroundFallback = aaa
ap.BannerCacheKey = 'rez_video_' .. xJ.Key
ap.PopoutMode = 'Standalone'
return ZX:CreateBanner(ap)
end

ap.Banner = aaa
ap.Animated = false
return ZX:CreateBanner(ap)
end
end

function h:SetTheme(xK, aab)
if table.find(h.Themes, xK) then
h.Theme = xK
if h.CreatedWindow then
e.UpdateTheme(nil, not aab)
if not aab then
e.SaveSettings({Theme = xK})
end
end
h.ThemeChanged:Fire(xK)
end
end

function h:GetFontSize()
return e.FontSize or 14
end

function h:SetFontSize(aDy, aDz)
return e.SetFontSize(aDy, aDz)
end

function h:GetFontFamily()
return e.FontFamily or 'Default'
end

function h:SetFontFamily(aDA, aDB)
return e.SetFontFamily(aDA, aDB)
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
for _, HQ in next, h.Connections do
local aDC = typeof(HQ)
if aDC == 'RBXScriptConnection' and HQ.Connected then
HQ:Disconnect()
end
end
local aac, io, HR = TweenInfo.new(0.6666666666666666, Enum.EasingStyle.Quint), {}, false

local function kq(aDD, aDE)
local aad = aDD:IsA(aDE)
if aad then
HR = true
end
return aad
end
for _, ip in next, h.GUI:GetDescendants() do
table.clear(io)
if kq(ip, 'GuiObject') then
io.BackgroundTransparency = 1
end
if kq(ip, 'ScrollingFrame') then
io.ScrollBarImageTransparency = 1
end
if kq(ip, 'TextLabel') or kq(ip, 'TextBox') then
io.TextStrokeTransparency = 1
io.TextTransparency = 1
end
if kq(ip, 'UIStroke') then
io.Transparency = 1
end
if kq(ip, 'ImageLabel') or kq(ip, 'ImageButton') then
io.ImageTransparency = 1
end
if HR then
HR = false
ayJ:Create(ip, aac, io):Play()
end
end
task.delay(aac.Time, function()
h.GUI:Destroy()
h.PostUnload:Fire(tick())
end)
end
end

function h:ToggleAcrylic(HS)
if h.CreatedWindow then
if h.UseAcrylic then
h.Acrylic = HS
h.CreatedWindow.AcrylicPaint.Model.Transparency = HS and 0.98 or 1
if HS then
Wd.Enable()
else
Wd.Disable()
end
end
end
end

function h:ToggleTransparency(aDF)
if h.CreatedWindow then
h.CreatedWindow.AcrylicPaint.Frame.Background.BackgroundTransparency = aDF and 0.35 or 0
end
end

function h:Notify(aDG)
return Wf:New(aDG)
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
local bij, aDH, HT = g(4)
return (function(...)
local HU = aDH.Parent.Parent
local aDI, nw, aae = HT(HU.Packages.Flipper), HT(HU.Modules.Creator), HT(HU.Modules.Layout)
local nx, bik = nw.New, aDI.Spring.new
return function(bil, aDJ, HV)
local eE = {}
HV = HV or false
eE.Title = nx('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = aae.IsMobile and 12 or 14,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
TextYAlignment = Enum.TextYAlignment.Center,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ThemeTag = {TextColor3 = 'Text'}
})
eE.HoverFrame = nx('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Hover'}
}, {nx('UICorner', {CornerRadius = UDim.new(0, 4)})})
eE.Frame = nx('TextButton', {
Size = UDim2.new(0, 0, 0, aae.IsMobile and 28 or 32),
Parent = aDJ,
ThemeTag = {BackgroundColor3 = 'DialogButton'}
}, {
nx('UICorner', {CornerRadius = UDim.new(0, 4)}),
nx('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = 0.65,
ThemeTag = {Color = 'DialogButtonBorder'}
}),
eE.HoverFrame,
eE.Title
})
local bim, xL = nw.SpringMotor(1, eE.HoverFrame, 'BackgroundTransparency', HV)
nw.AddSignal(eE.Frame.MouseEnter, function()
xL(0.97)
end)
nw.AddSignal(eE.Frame.MouseLeave, function()
xL(1)
end)
nw.AddSignal(eE.Frame.MouseButton1Down, function()
xL(1)
end)
nw.AddSignal(eE.Frame.MouseButton1Up, function()
xL(0.97)
end)
return eE
end
end)()
end,




[5] = function()
local bin, aDK, rN = g(5)
return (function(...)
local rO = aDK.Parent.Parent
local rP, aDL, dg, aaf = rN(rO.Modules.Creator), rN(rO.Components.Button), rN(rO.Modules.Layout), rN(rO.Packages.Signal)
local eF, ny = rP.New, {Window = nil}

function ny:Init(aDM)
ny.Window = aDM
return ny
end

function ny:Create()
local aj, HW = {Buttons = 0, Closing = aaf.new(), Closed = aaf.new()}, rN(rO)
aj.TintFrame = eF('TextButton', {
Text = '',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 1,
ZIndex = 20,
Parent = ny.Window.Root
}, {eF('UICorner', {CornerRadius = UDim.new(0, 8)})})
local bio, aag = rP.SpringMotor(1, aj.TintFrame, 'BackgroundTransparency', true)
local aDN, aDO, aah = dg.IsMobile and 24 or 40, dg.IsMobile and 16 or 40, dg.IsMobile and 48 or 70
aj.ButtonHolder = eF('Frame', {
Size = UDim2.new(1, -aDN, 1, -aDO),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1
}, {
eF('UIListLayout', {
Padding = UDim.new(0, dg.IsMobile and 8 or 10),
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
aj.ButtonHolderFrame = eF('Frame', {
Size = UDim2.new(1, 0, 0, aah),
Position = UDim2.new(0, 0, 1, -aah),
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
eF('Frame', {Size = UDim2.new(1, 0, 0, 1), ThemeTag = {BackgroundColor3 = 'DialogHolderLine'}}),
aj.ButtonHolder
})
aj.Title = eF('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = 'Dialog',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = dg.IsMobile and 16 or 22,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(dg.IsMobile and 28 or 40), 0, dg.IsMobile and 18 or 22),
Position = UDim2.fromOffset(dg.IsMobile and 14 or 20, dg.IsMobile and 12 or 25),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
aj.Scale = eF('UIScale', {Scale = 1})
local bip, aai = rP.SpringMotor(1.1, aj.Scale, 'Scale')
aj.Root = eF('CanvasGroup', {
Size = UDim2.fromOffset(dg.IsMobile and 240 or 300, dg.IsMobile and 126 or 165),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
GroupTransparency = 1,
Parent = aj.TintFrame,
ThemeTag = {BackgroundColor3 = 'Dialog'}
}, {
eF('UICorner', {CornerRadius = UDim.new(0, 8)}),
eF('UIStroke', {Transparency = 0.5, ThemeTag = {Color = 'DialogBorder'}}),
aj.Scale,
aj.Title,
aj.ButtonHolderFrame
})
local biq, aaj = rP.SpringMotor(1, aj.Root, 'GroupTransparency')

function aj:Open()
HW.DialogOpen = true
aj.Scale.Scale = 1.1
aag(0.75)
aaj(0)
aai(1)
end

function aj:Close()
aj.Closing:Fire()
HW.DialogOpen = false
aag(1)
aaj(1)
aai(1.1)
aj.Root.UIStroke:Destroy()
task.wait(0.15)
aj.TintFrame:Destroy()
aj.Closed:Fire()
end

function aj:Button(HX, HY)
aj.Buttons = aj.Buttons + 1
HX = HX or 'Button'
HY = HY or function() end
local HZ = aDL('', aj.ButtonHolder, true)
HZ.Title.Text = HX
for _, aak in next, aj.ButtonHolder:GetChildren() do
if aak:IsA'TextButton' then
aak.Size = UDim2.new(1 / aj.Buttons, -((aj.Buttons - 1) * (dg.IsMobile and 8 or 10) / aj.Buttons), 0, dg.IsMobile and 28 or 32)
end
end
rP.AddSignal(HZ.Frame.MouseButton1Click, function()
HW:SafeCallback(HY)
pcall(function()
aj:Close()
end)
end)
return HZ
end
return aj
end
return ny
end)()
end,




[6] = function()
local bir, aDP, Ia = g(6)
return (function(...)
local xM = aDP.Parent.Parent
local aT, ca = Ia(xM.Modules.Creator), Ia(xM.Modules.Layout)
local dh = aT.New
return function(Ib, Ic, aDQ, aDR, dP)
local R = {CreatedAt = tick()}
dP = typeof(dP) == 'table' and dP or {}
local aDS = dP.LabelRightReserve or ca.Card.DefaultLabelRightReserve
R.TitleLabel = (dh('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = Ib,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = ca.Card.TitleTextSize,
TextXAlignment = dP.TitleAlignment or Enum.TextXAlignment.Left,
TextYAlignment = dP.AutoTitleHeight and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextWrapped = dP.AutoTitleHeight == true,
AutomaticSize = dP.AutoTitleHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
Size = UDim2.new(1, 0, 0, ca.Card.TitleHeight),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
}))
R.DescLabel = (dh('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = Ic,
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = ca.Card.DescTextSize,
TextWrapped = true,
TextXAlignment = dP.DescriptionAlignment or Enum.TextXAlignment.Left,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, ca.Card.DescHeight),
ThemeTag = {TextColor3 = 'SubText'}
}))
local aal = typeof(dP.Icon) == 'string' and dP.Icon ~= '' and dP.Icon or nil
local aam = nil
local Id = ca.Card.LeftInset
if aal then
local Ie = ca.IsMobile and 14 or 16
local If = Ie + (ca.IsMobile and 8 or 10)
local Ig = dh('ImageLabel', {
Name = 'ElementIconImage',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(Ie, Ie),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ImageColor3 = Color3.fromRGB(115, 192, 255),
ThemeTag = {ImageColor3 = 'Accent'}
}, {
dh('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(185, 228, 255), Color3.fromRGB(255, 255, 255))
})
})
pcall(function()
local Ih = Ia(xM.Modules.Icons)
if Ih and Ih.SetIcon then
Ih:SetIcon(Ig, aal)
end
end)
aam = dh('Frame', {
Name = 'ElementIconSlot',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, ca.Card.LeftInset, 0.5, 0),
Size = UDim2.fromOffset(If, If),
BackgroundColor3 = Color3.fromRGB(28, 64, 118),
BackgroundTransparency = 0.78
}, {
dh('UICorner', {CornerRadius = UDim.new(0, 6)}),
dh('UIStroke', {Transparency = 0.52, Thickness = 1, Color = Color3.fromRGB(92, 174, 255), ThemeTag = {Color = 'Accent'}}),
Ig
})
R.IconImage = Ig
Id += If + (ca.IsMobile and 8 or 10)
end
R.LabelHolder = (dh('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Id, 0),
Size = UDim2.new(1, -(Id + aDS), 0, 0)
}, {
dh('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}),
dh('UIPadding', {
PaddingBottom = UDim.new(0, ca.Card.BottomInset),
PaddingTop = UDim.new(0, ca.Card.TopInset)
}),
R.TitleLabel,
R.DescLabel
}))
R.IconHolder = aam
R.Border = (dh('UIStroke', {
Transparency = 0.3,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = Color3.fromRGB(0, 0, 0),
ThemeTag = {Color = 'ElementBorder'}
}))
R.Frame = (dh('TextButton', {
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 0.82,
BackgroundColor3 = Color3.fromRGB(130, 130, 130),
Parent = aDQ,
AutomaticSize = Enum.AutomaticSize.Y,
Text = '',
LayoutOrder = 7,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'}
}, {
dh('UICorner', {CornerRadius = UDim.new(0, ca.Card.Radius)}),
R.Border,
R.LabelHolder
}))
if R.IconHolder then
R.IconHolder.Parent = R.Frame
end

local xN, xO = Ib, Ic

function R:SetTitle(aan)
if xN == aan and R.TitleLabel.Text ~= '' then return end
xN = aan
local aao = aT.TranslateRaw(xN)
if R.TitleLabel.Text ~= aao then
R.TitleLabel.Text = aao
end
end

function R:SetDesc(rQ)
if rQ == nil then
rQ = ''
end
if xO == rQ then return end
xO = rQ
local aap = rQ ~= ''
if R.DescLabel.Visible ~= aap then
R.DescLabel.Visible = aap
end
local aaq = aT.TranslateRaw(xO)
if R.DescLabel.Text ~= aaq then
R.DescLabel.Text = aaq
end
end

function R:Destroy()
R.Frame:Destroy()
end
aT.BindFont(R.TitleLabel, ca.Card.TitleTextSize, {
maxCap = 22,
onResize = function(aDT)
R.TitleLabel.Size = UDim2.new(1, 0, 0, math.max(ca.Card.TitleHeight, aDT + 3))
end
})
aT.BindFont(R.DescLabel, ca.Card.DescTextSize, {maxCap = 20})
aT.BindLocale(R.TitleLabel, 'Text', function()
return aT.TranslateRaw(xN)
end)
aT.BindLocale(R.DescLabel, 'Text', function()
return aT.TranslateRaw(xO)
end)
R:SetTitle(Ib)
R:SetDesc(Ic)
if aDR then
local _, bis, xP = xM.Themes, aT.SpringMotor(aT.GetThemeProperty'ElementTransparency', R.Frame, 'BackgroundTransparency', false, true)
aT.AddSignal(R.Frame.MouseEnter, function()
xP(aT.GetThemeProperty'ElementTransparency' - aT.GetThemeProperty'HoverChange')
end)
aT.AddSignal(R.Frame.MouseLeave, function()
xP(aT.GetThemeProperty'ElementTransparency')
end)
aT.AddSignal(R.Frame.MouseButton1Down, function()
xP(aT.GetThemeProperty'ElementTransparency' + aT.GetThemeProperty'HoverChange')
end)
aT.AddSignal(R.Frame.MouseButton1Up, function()
xP(aT.GetThemeProperty'ElementTransparency' - aT.GetThemeProperty'HoverChange')
end)
end
return setmetatable(R, {
__newindex = function(aDU, xQ, Ii)
if xQ == 'Title' then
R:SetTitle(Ii)
elseif xQ == 'Description' or xQ == 'Desc' then
R:SetDesc(Ii)
end
return rawset(aDU, xQ, Ii)
end
})
end
end)()
end,




[7] = function()
local bit, aar, kr = g(7)
return (function(...)
local nz = aar.Parent.Parent
local Ij, aas, aDV, xR = kr(nz.Packages.Flipper), kr(nz.Modules.Creator), kr(nz.Modules.Acrylic), kr(nz.Modules.Layout)
local xS, biu, dQ, aDW, rR = Ij.Spring.new, Ij.Instant.new, aas.New, game:GetService'SoundService', {}

function rR:Init(aDX)
local rS = xR.Notification
rR.Holder = dQ('Frame', {
Position = UDim2.new(1, -rS.Margin, 1, -rS.Margin),
Size = UDim2.new(0, rS.Width, 1, -rS.Margin),
AnchorPoint = Vector2.new(1, 1),
BackgroundTransparency = 1,
Parent = aDX
}, {
dQ('UIListLayout', {
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
Padding = UDim.new(0, rS.ListPadding)
})
})
end

function rR:New(aJ)
local ab, bw = {Closed = false}, xR.Notification
aJ.Title = aJ.Title or 'Title'
aJ.Content = aJ.Content or 'Content'
aJ.SubContent = aJ.SubContent or ''
aJ.Duration = aJ.Duration or nil
aJ.Buttons = aJ.Buttons or {}
aJ.Sound = aJ.Sound or {}
aJ.Sound.Parent = aDW
aJ.Sound.PlayOnRemove = true
ab.AcrylicPaint = aDV.AcrylicPaint()
ab.Title = dQ('TextLabel', {
Position = UDim2.new(0, bw.TitleX, 0, bw.TitleY),
Text = aJ.Title,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextSize = bw.TitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.new(1, -(bw.TitleX + bw.CloseSize + 8), 0, bw.TitleTextSize),
TextWrapped = true,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
ab.ContentLabel = dQ('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = aJ.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bw.ContentTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
AutomaticSize = Enum.AutomaticSize.Y,
Size = UDim2.new(1, 0, 0, bw.ContentTextSize),
BackgroundTransparency = 1,
TextWrapped = true,
ThemeTag = {TextColor3 = 'Text'}
})
ab.SubContentLabel = dQ('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = aJ.SubContent,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bw.ContentTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
AutomaticSize = Enum.AutomaticSize.Y,
Size = UDim2.new(1, 0, 0, bw.ContentTextSize),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextWrapped = true,
ThemeTag = {TextColor3 = 'SubText'}
})
ab.LabelHolder = dQ('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(bw.TitleX, bw.ContentY),
Size = UDim2.new(1, -(bw.TitleX * 2), 0, 0)
}, {
dQ('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, xR.IsMobile and 2 or 3)
}),
ab.ContentLabel,
ab.SubContentLabel
})
local aat = dQ('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(bw.CloseIconSize, bw.CloseIconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() kr(nz.Modules.Icons):SetIcon(aat, kr(aar.Parent.Assets).Close) end)
ab.CloseButton = dQ('TextButton', {
Text = '',
Position = UDim2.new(1, -bw.TitleX, 0, xR.IsMobile and 8 or 13),
Size = UDim2.fromOffset(bw.CloseSize, bw.CloseSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1
}, {aat})
ab.Root = dQ('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromScale(1, 0)}, {ab.AcrylicPaint.Frame, ab.Title, ab.CloseButton, ab.LabelHolder})
if aJ.Content == '' then
ab.ContentLabel.Visible = false
end
if aJ.SubContent == '' then
ab.SubContentLabel.Visible = false
end
ab.Holder = dQ('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), Parent = rR.Holder}, {ab.Root})
local Ik = Ij.GroupMotor.new {Scale = 1, Offset = 60}
Ik:onStep(function(aau)
ab.Root.Position = UDim2.new(aau.Scale, aau.Offset, 0, 0)
end)
aas.AddSignal(ab.CloseButton.MouseButton1Click, function()
ab:Close()
end)

function ab:Open()
local aDY = ab.LabelHolder.AbsoluteSize.Y
ab.Holder.Size = UDim2.new(1, 0, 0, bw.BaseHeight + aDY)
if aJ.Sound.SoundId then
ab.Sound = dQ('Sound', aJ.Sound)
if not ab.Sound.IsLoaded then
ab.Sound.Loaded:Wait()
end
ab.Sound:Destroy()
ab.Sound = nil
end
Ik:setGoal {Scale = xS(0, {frequency = 5}), Offset = xS(0, {frequency = 5})}
end

function ab:Close()
if not ab.Closed then
ab.Closed = true
task.spawn(function()
Ik:setGoal {Scale = xS(1, {frequency = 5}), Offset = xS(60, {frequency = 5})}
task.wait(0.4)
if kr(nz).UseAcrylic then
ab.AcrylicPaint.Model:Destroy()
end
ab.Holder:Destroy()
end)
end
end
ab:Open()
if aJ.Duration then
task.delay(aJ.Duration, function()
ab:Close()
end)
end
return ab
end
return rR
end)()
end,




[8] = function()
local biv, aDZ, aav = g(8)
return (function(...)
local nA, aaw = game:GetService'TweenService', aDZ.Parent.Parent
local iq, gy = aav(aaw.Modules.Creator), aav(aaw.Modules.Layout)
local eG = iq.New
return function(nB, aEa, ir, Il, aEb)
local xT = typeof(nB) == 'table' and tostring(nB.Title or nB.Name or '') or tostring(nB or '')
local Im = typeof(nB) == 'table' and nB.Icon or aEb
Il = math.max(tonumber(Il) or 0, 0)
local ks = gy.Sidebar
local rT, rU, Y = Il * ks.SectionIndent, ks.SectionBaseHeight, {Collapsed = false, TargetHeight = 0}
Y.Layout = eG('UIListLayout', {Padding = UDim.new(0, ks.SectionPadding)})
Y.Container = eG('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, rU),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {eG('UIPadding', {PaddingLeft = UDim.new(0, ks.SectionPadding)}), Y.Layout})
local xU = eG('ImageLabel', {
Size = UDim2.fromOffset(gy.Card.IconSize, gy.Card.IconSize),
Position = UDim2.new(1, -gy.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Rotation = 0,
ThemeTag = {ImageColor3 = 'Text'}
})
if ir and ir.Utilities and ir.Utilities.Icons then
pcall(function() ir.Utilities.Icons:SetIcon(xU, 'chevron-down') end)
end
local In = gy.IsMobile and 9 or 12
local Io = gy.IsMobile and 13 or 15
local aax = typeof(Im) == 'string' and Im ~= ''
local xV = nil
if aax then
xV = eG('ImageLabel', {
Name = 'SectionIcon',
Size = UDim2.fromOffset(Io, Io),
Position = UDim2.new(0, In, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(115, 192, 255),
ThemeTag = {ImageColor3 = 'Accent'}
}, {
eG('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(185, 228, 255), Color3.fromRGB(255, 255, 255))
})
})
if ir and ir.Utilities and ir.Utilities.Icons then
pcall(function() ir.Utilities.Icons:SetIcon(xV, Im) end)
end
end
local aay = aax and (In + Io + (gy.IsMobile and 6 or 8)) or In
Y.TitleLabel = eG('TextLabel', {
RichText = true,
Text = iq.TranslateRaw(xT),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = ks.SectionTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(aay + (gy.IsMobile and 24 or 30)), 1, 0),
Position = UDim2.fromOffset(aay, 0),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
iq.BindFont(Y.TitleLabel, ks.SectionTextSize, {maxCap = 19, deltaScale = 0.65})
iq.BindLocale(Y.TitleLabel, 'Text', function()
return iq.TranslateRaw(xT)
end)

function Y:SetTitle(aEc)
xT = aEc
Y.TitleLabel.Text = iq.TranslateRaw(xT)
end
local Ip = {
eG('UICorner', {CornerRadius = UDim.new(0, gy.Card.Radius)}),
eG('UIStroke', {Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}}),
Y.TitleLabel,
xU
}
if xV then
Ip[#Ip + 1] = xV
end
local aaz = eG('TextButton', {
Size = UDim2.new(1, 0, 0, ks.SectionHeaderHeight),
BackgroundTransparency = 0.88,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, Ip)
Y.Root = eG('Frame', {
BackgroundTransparency = 1,
Size = UDim2.new(1, -rT, 0, rU),
Position = UDim2.fromOffset(rT, 0),
LayoutOrder = 7,
Parent = aEa,
ClipsDescendants = true
}, {aaz, Y.Container})

local function aEd()
Y.TargetHeight = Y.Layout.AbsoluteContentSize.Y
if not Y.Collapsed then
Y.Container.Size = UDim2.new(1, 0, 0, Y.TargetHeight)
Y.Root.Size = UDim2.new(1, -rT, 0, Y.TargetHeight + rU)
end
end
iq.AddSignal(Y.Layout:GetPropertyChangedSignal'AbsoluteContentSize', aEd)

function Y:Toggle()
Y.Collapsed = not Y.Collapsed
local nC = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
if Y.Collapsed then
nA:Create(xU, nC, {Rotation = -90}):Play()
nA:Create(Y.Container, nC, {Size = UDim2.new(1, 0, 0, 0)}):Play()
nA:Create(Y.Root, nC, {Size = UDim2.new(1, -rT, 0, rU)}):Play()
else
nA:Create(xU, nC, {Rotation = 0}):Play()
nA:Create(Y.Container, nC, {Size = UDim2.new(1, 0, 0, Y.TargetHeight)}):Play()
nA:Create(Y.Root, nC, {Size = UDim2.new(1, -rT, 0, Y.TargetHeight + rU)}):Play()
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
iq.AddSignal(aaz.MouseButton1Click, function()
Y:Toggle()
end)
return Y
end
end)()
end,




[9] = function()
local biw, aEe, rV = g(9)
return (function(...)
local rW = aEe.Parent.Parent
local aaA, at, bm, Iq = rV(rW.Packages.Flipper), rV(rW.Modules.Creator), rV(rW.Modules.Layout), game:GetService'TweenService'
local aK, aaB, bix, m = at.New, aaA.Spring.new, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Window = nil,
Tabs = {},
UserTabs = {},
SelectedTab = 0,
SelectedItem = nil,
TabCount = 0,
SearchQuery = '',
SearchVisibility = {}
}

local function aEf(aaC)
if typeof(aaC) ~= 'string' then
return ''
end
return (aaC:lower():gsub('^%s+', ''):gsub('%s+$', ''))
end

local function aaD(kt)
return kt:IsA'UIListLayout' or kt:IsA'UIPadding' or kt:IsA'UIGridLayout' or kt:IsA'UITableLayout' or kt:IsA'UIPageLayout' or kt:IsA'UIAspectRatioConstraint' or kt:IsA'UISizeConstraint'
end

local function ku(Ir, aEg)
return typeof(Ir) == 'string' and Ir ~= '' and string.find(string.lower(Ir), aEg, 1, true) ~= nil
end

local function aaE(kv, xW)
if kv:IsA'TextLabel' or kv:IsA'TextButton' or kv:IsA'TextBox' then
if ku(kv.Text, xW) then
return true
end
end
if kv:IsA'TextBox' and ku(kv.PlaceholderText, xW) then
return true
end
for _, nD in next, kv:GetDescendants() do
if nD:IsA'TextLabel' or nD:IsA'TextButton' or nD:IsA'TextBox' then
if ku(nD.Text, xW) then
return true
end
end
if nD:IsA'TextBox' and ku(nD.PlaceholderText, xW) then
return true
end
end
return false
end

local function xX(aaF, Is)
if aaF[Is] == nil then
aaF[Is] = Is.Visible
end
end

local function aaG(rX, aEh)
if typeof(rX) ~= 'string' or rX == '' then
return nil
end
return rX:find'^rbxasset[://|id://]' == nil and aEh.Utilities:GetIcon(rX) or {Image = rX, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero}
end

local function aaH(aEi)
return aK('ScrollingFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Parent = aEi.ContainerHolder,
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
aK('UIListLayout', {Padding = UDim.new(0, bm.Page.ItemGap), SortOrder = Enum.SortOrder.LayoutOrder}),
aK('UIPadding', {
PaddingRight = UDim.new(0, bm.Page.PaddingRight),
PaddingLeft = UDim.new(0, bm.Page.PaddingLeft),
PaddingTop = UDim.new(0, bm.Page.PaddingTop),
PaddingBottom = UDim.new(0, bm.Page.PaddingBottom)
})
})
end

local function aaI(It)
local aaJ = It.UIListLayout
at.AddSignal(aaJ:GetPropertyChangedSignal'AbsoluteContentSize', function()
local aaK = UDim2.fromOffset(0, aaJ.AbsoluteContentSize.Y + 2)
if It.CanvasSize ~= aaK then
It.CanvasSize = aaK
end
end)
end

local function Iu(is, aaL, aaM, aEj, aaN)
function is:Section(aEk, aEl)
local aaO = is.Type == 'Section' and ((is.SectionDepth or 0) + 1) or 0
local gz, kw = {Type = 'Section', SectionDepth = aaO}, rV(rW.Components.Section)(aEk, aEj, aaM, aaO, aEl)
gz.Container = kw.Container
gz.ScrollFrame = aaN
gz.Toggle = function()
kw:Toggle()
end
gz.Expand = function()
kw:Expand()
end
gz.Collapse = function()
kw:Collapse()
end
gz.SetTitle = function(_, aEm)
kw:SetTitle(aEm)
end
is.Container = kw.Container
Iu(gz, aaL, aaM, kw.Container, aaN)
setmetatable(gz, aaL)
return gz
end
is.CreateSection = is.Section
is.AddSection = is.Section
end

local function aaP()
for _, aaQ in next, m.Tabs do
aaQ.ContainerFrame.Visible = false
for _, aEn in next, aaQ.SubTabs do
aEn.ContainerFrame.Visible = false
end
end
end

local function nE(di)
local rY, xY = di.SubTabCount > 0 and (di.Expanded or di.SearchExpanded), 0
di.Chevron.Visible = di.SubTabCount > 0
di.DropdownHitbox.Visible = di.SubTabCount > 0
di.Chevron.Rotation = rY and 0 or -90
local Iv = 0
for _, xZ in next, di.SubTabs do
local Iw = m.SearchQuery == '' or xZ.SearchVisible ~= false
xZ.Root.Visible = rY and Iw
xZ.Frame.Visible = rY and Iw
if rY and Iw then
Iv += 1
xY += xZ.Root.Size.Y.Offset
end
end
if Iv > 1 then
xY += di.SubTabLayout.Padding.Offset * (Iv - 1)
end
di.SubTabHolder.Visible = rY
di.SubTabHolder.Size = UDim2.new(1, 0, 0, xY)
di.Root.Size = UDim2.new(1, 0, 0, bm.Sidebar.TabHeight + xY)
end

local function rZ(cb)
local nF, ya, yb, Ix = cb.SubTabCount > 0 and (cb.Expanded or cb.SearchExpanded), TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), 0, 0
cb.Chevron.Visible = cb.SubTabCount > 0
cb.DropdownHitbox.Visible = cb.SubTabCount > 0
for _, yc in next, cb.SubTabs do
local Iy = m.SearchQuery == '' or yc.SearchVisible ~= false
yc.Root.Visible = nF and Iy
yc.Frame.Visible = nF and Iy
if nF and Iy then
Ix += 1
yb += yc.Root.Size.Y.Offset
end
end
if Ix > 1 then
yb += cb.SubTabLayout.Padding.Offset * (Ix - 1)
end
if nF then
cb.SubTabHolder.Visible = true
end
Iq:Create(cb.Chevron, ya, {Rotation = nF and 0 or -90}):Play()
Iq:Create(cb.SubTabHolder, ya, {Size = UDim2.new(1, 0, 0, yb)}):Play()
Iq:Create(cb.Root, ya, {Size = UDim2.new(1, 0, 0, bm.Sidebar.TabHeight + yb)}):Play()
if not nF then
task.delay(ya.Time, function()
if not cb.Expanded and not cb.SearchExpanded then
cb.SubTabHolder.Visible = false
end
end)
end
end

local function aEo(Iz, aEp, aEq)
if ku(Iz.Name, aEp) or aEq then
return Iz
end
for _, aaR in next, Iz.SubTabs do
if aaR.SearchVisible then
return aaR
end
end
return nil
end

local function aaS(aaT, aEr, yd, aEs, biy)
aaT.Shadow = aK('Frame', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1,
Visible = false,
ZIndex = 1,
Parent = aEr
}, {aK('UICorner', {CornerRadius = aEs})})
yd.ZIndex = 2
for _, IA in next, yd:GetDescendants() do
if IA:IsA'GuiObject' then
IA.ZIndex = math.max(IA.ZIndex, 3)
end
end
aaT.SetElevation = function(biz)
if yd.Position ~= UDim2.fromOffset(0, 0) then
yd.Position = UDim2.fromOffset(0, 0)
end
end
end

function m:Init(aEt)
m.Window = aEt
return m
end

function m:GetCurrentTabPos()
if not m.SelectedItem or not m.SelectedItem.Frame then
return 0
end
local aEu, aEv = m.Window.TabHolder.AbsolutePosition.Y, m.SelectedItem.Frame.AbsolutePosition.Y
return aEv - aEu
end

function m:RestoreSearch()
for ye, aEw in next, m.SearchVisibility do
if typeof(ye) == 'Instance' and ye.Parent and ye:IsA'GuiObject' then
ye.Visible = aEw
end
end
for _, yf in next, m.Tabs do
yf.SearchExpanded = false
yf.Root.Visible = true
for _, aEx in next, yf.SubTabs do
aEx.SearchVisible = nil
end
nE(yf)
end
table.clear(m.SearchVisibility)
end

function m:SelectItem(aaU, bN)
local dR, dS = m.Window, m.Tabs[aaU]
if not dS or not bN or not bN.Frame or bN.Frame.Visible == false then
return
end
if m.SelectedItem == bN and bN.ContainerFrame and bN.ContainerFrame.Visible then
return
end
local iu = m._prevTab
local gA = m._prevItem
m.SelectedTab = aaU
m.SelectedItem = bN
m._prevTab = dS
m._prevItem = bN

if iu or gA then
if gA and gA ~= bN and gA ~= dS then
if gA.SetTransparency then gA.SetTransparency(0.99) end
if gA.SetElevation then gA.SetElevation(false) end
gA.Selected = false
end
if iu and iu ~= dS then
if iu.SetTransparency then iu.SetTransparency(0.97) end
if iu.SetElevation then iu.SetElevation(false) end
iu.Selected = false
end
else
for _, yg in next, m.Tabs do
yg.SetTransparency(0.97)
yg.SetElevation(false)
yg.Selected = false
for _, IB in next, yg.SubTabs do
IB.SetTransparency(0.99)
IB.SetElevation(false)
IB.Selected = false
end
end
end

if bN.Type == 'SubTab' then
dS.SetTransparency(0.84)
dS.SetElevation(false)
dS.Selected = true
bN.SetTransparency(0.72)
bN.SetElevation(true)
bN.Selected = true
dS.Expanded = true
nE(dS)
else
dS.SetTransparency(0.8)
dS.SetElevation(true)
dS.Selected = true
end
dR.TabDisplay.Text = bN.Name
m._animSeq = (m._animSeq or 0) + 1
dR.SelectorPosMotor:setGoal(aaB(m:GetCurrentTabPos(), {frequency = 9, dampingRatio = 1}))

if m._activeContainer and m._activeContainer ~= bN.ContainerFrame then
m._activeContainer.Visible = false
elseif not m._activeContainer then
aaP()
end
bN.ContainerFrame.Visible = true
m._activeContainer = bN.ContainerFrame
if dR.ContainerAnim then
dR.ContainerAnim.Visible = false
end
if dR.ContainerHolder and dR.ContainerHolder.Parent ~= dR.ContainerCanvas then
dR.ContainerHolder.Parent = dR.ContainerCanvas
end
if dR.ContainerPosMotor then
dR.ContainerPosMotor:setGoal(aaA.Instant.new(6))
dR.ContainerPosMotor:setGoal(aaB(0, {frequency = 14, dampingRatio = 1}))
end
end

function m:SelectTab(IC)
local ID = m.UserTabs[IC] or m.Tabs[IC]
if ID then
local aaV = IC
for aEy, aEz in next, m.Tabs do
if aEz == ID then
aaV = aEy
break
end
end
m:SelectItem(aaV, ID)
end
end

function m:ApplySearch(gB)
gB = aEf(gB)
m.SearchQuery = gB
if gB == '' then
m:RestoreSearch()
if m.SelectedItem and m.SelectedItem.Frame and m.SelectedItem.Frame.Visible then
m.Window.TabDisplay.Text = m.SelectedItem.Name
elseif m.UserTabs[1] or m.Tabs[1] then
m:SelectTab(1)
end
return
end
local IE, sa = false
for aEA = 1, m.TabCount do
local dT, yh, yi = m.Tabs[aEA], false, false
for _, sb in next, dT.ContainerFrame:GetChildren() do
if sb:IsA'GuiObject' and not aaD(sb) then
local aaW = aaE(sb, gB)
xX(m.SearchVisibility, sb)
sb.Visible = aaW
yh = yh or aaW
end
end
for _, sc in next, dT.SubTabs do
local IF = false
for _, sd in next, sc.ContainerFrame:GetChildren() do
if sd:IsA'GuiObject' and not aaD(sd) then
local aaX = aaE(sd, gB)
xX(m.SearchVisibility, sd)
sd.Visible = aaX
IF = IF or aaX
end
end
sc.SearchVisible = ku(sc.Name, gB) or IF
yi = yi or sc.SearchVisible
xX(m.SearchVisibility, sc.Root)
end
local aaY = ku(dT.Name, gB) or yh or yi
xX(m.SearchVisibility, dT.Frame)
dT.Frame.Visible = aaY
dT.Root.Visible = aaY
dT.SearchExpanded = yi
nE(dT)
if not sa then
sa = aEo(dT, gB, yh)
end
if m.SelectedItem == dT and dT.Frame.Visible then
IE = true
else
for _, aaZ in next, dT.SubTabs do
if m.SelectedItem == aaZ and aaZ.Root.Visible then
IE = true
end
end
end
end
if not sa then
aaP()
m.Window.TabDisplay.Text = at.Translate('NoResults')
return
end
if not IE then
for aba, IG in next, m.Tabs do
if sa == IG then
m:SelectItem(aba, IG)
return
end
for _, abb in next, IG.SubTabs do
if sa == abb then
m:SelectItem(aba, abb)
return
end
end
end
end
end

function m:New(aEB, aEC, aED, nG)
local nH, iv, bD = rV(rW), m.Window, bm.Sidebar
local yj, dj = nH.Elements, aaG(aEC, nH)
nG = typeof(nG) == 'table' and nG or {}
local IH = nG.IsSystem == true
local II = nG.LocaleKey
m.TabCount = m.TabCount + 1
local nI = m.TabCount
local abc = aEB
local abd = II and at.Translate(II) or at.TranslateRaw(abc)
local k = {
Selected = false,
Expanded = false,
SearchExpanded = false,
RawName = abc,
LocaleKey = II,
Name = abd,
IsSystem = IH,
Type = 'Tab',
SubTabs = {},
SubTabCount = 0
}
if not IH then
m.UserTabs[#m.UserTabs + 1] = k
end
local aEE = nG.LayoutOrder or (IH and 999999 or #m.UserTabs)
k.Root = aK('Frame', {
Size = UDim2.new(1, 0, 0, bD.TabHeight),
BackgroundTransparency = 1,
Parent = aED,
LayoutOrder = aEE,
ClipsDescendants = true
})
k.TitleLabel = aK('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = dj ~= nil and UDim2.new(0, bm.IsMobile and 26 or 38, 0.5, 0) or UDim2.new(0, bm.IsMobile and 8 or 14, 0.5, 0),
Text = abd,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bD.TabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bm.IsMobile and -36 or -54, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'Text'}
})
at.BindFont(k.TitleLabel, bD.TabTextSize, {maxCap = 17, deltaScale = 0.5})
at.BindLocale(k.TitleLabel, 'Text', function()
local IJ = k.LocaleKey and at.Translate(k.LocaleKey) or at.TranslateRaw(k.RawName)
k.Name = IJ
if m.SelectedItem == k and m.SearchQuery == '' and iv and iv.TabDisplay then
iv.TabDisplay.Text = IJ
end
return IJ
end)
k.Frame = aK('TextButton', {
Size = UDim2.new(1, 0, 0, bD.TabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.97,
Parent = k.Root,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
aK('UICorner', {CornerRadius = UDim.new(0, bD.TabCorner)}),
aK('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
k.TitleLabel,
aK('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bD.TabIconSize, bD.TabIconSize),
Position = UDim2.new(0, bm.IsMobile and 8 or 12, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = dj and dj.ImageRectOffset or Vector2.zero,
ImageRectSize = dj and dj.ImageRectSize or Vector2.zero,
Image = dj and dj.Image or nil,
ImageColor3 = (dj and dj.Colored) and Color3.new(1, 1, 1) or Color3.fromRGB(115, 192, 255),
ZIndex = 3,
ThemeTag = if dj and dj.Colored then nil else {ImageColor3 = 'Accent'}
}, (dj and dj.Colored) and {} or {
aK('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(190, 232, 255), Color3.fromRGB(255, 255, 255))
})
})
})
aaS(k, k.Root, k.Frame, UDim.new(0, bD.TabCorner), 0.86)
local abe = bm.IsMobile and 12 or 14
k.Chevron = aK('ImageLabel', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -(bm.IsMobile and 8 or 12), 0.5, 0),
Size = UDim2.fromOffset(abe, abe),
BackgroundTransparency = 1,
Visible = false,
Rotation = -90,
ZIndex = 3,
Parent = k.Frame,
ThemeTag = {ImageColor3 = 'SubText'}
})
nH.Utilities.Icons:SetIcon(k.Chevron, 'chevron-down')
local abf = bm.IsMobile and 24 or 32
k.DropdownHitbox = aK('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.fromOffset(abf, abf),
BackgroundTransparency = 1,
Text = '',
Visible = false,
ZIndex = 4,
Parent = k.Frame
})
k.SubTabLayout = aK('UIListLayout', {Padding = UDim.new(0, bm.IsMobile and 2 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
k.SubTabHolder = aK('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, bD.TabHeight),
BackgroundTransparency = 1,
Visible = false,
Parent = k.Root,
ClipsDescendants = true
}, {aK('UIPadding', {PaddingLeft = UDim.new(0, bD.SubTabIndent)}), k.SubTabLayout})
at.AddSignal(k.SubTabLayout:GetPropertyChangedSignal'AbsoluteContentSize', function()
nE(k)
end)
k.ContainerFrame = aaH(iv)
aaI(k.ContainerFrame)
k.Motor, k.SetTransparency = at.SpringMotor(0.97, k.Frame, 'BackgroundTransparency')

function k:ToggleSubTabs()
if k.SubTabCount == 0 then
return
end
if k.Expanded and m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nI, k)
end
k.Expanded = not k.Expanded
rZ(k)
end

function k:ExpandSubTabs()
if k.SubTabCount == 0 or k.Expanded then
return
end
k.Expanded = true
rZ(k)
end

function k:CollapseSubTabs()
if not k.Expanded then
return
end
if m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nI, k)
end
k.Expanded = false
rZ(k)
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
m:SelectItem(nI, k)
end)
at.AddSignal(k.DropdownHitbox.MouseButton1Click, function()
k:ToggleSubTabs()
end)
m.Tabs[nI] = k
k.Container = k.ContainerFrame
k.ScrollFrame = k.ContainerFrame
Iu(k, yj, nH, k.ContainerFrame, k.ContainerFrame)

function k:SubTab(yk)
assert(typeof(yk) == 'table', 'SubTab - Missing config table')
assert(yk.Title, 'SubTab - Missing Title')
k.SubTabCount = k.SubTabCount + 1
local abg = yk.Title
local abh, iw, O = k.SubTabCount, aaG(yk.Icon, nH), {RawName = abg, Name = at.TranslateRaw(abg), Type = 'SubTab', ParentTab = k, SearchVisible = nil}
O.Root = aK('Frame', {
Size = UDim2.new(1, 0, 0, bD.SubTabHeight),
BackgroundTransparency = 1,
Parent = k.SubTabHolder,
Visible = false,
LayoutOrder = abh
})
O.TitleLabel = aK('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = iw ~= nil and UDim2.new(0, bm.IsMobile and 24 or 34, 0.5, 0) or UDim2.new(0, bm.IsMobile and 8 or 14, 0.5, 0),
Text = O.Name,
RichText = true,
TextColor3 = Color3.fromRGB(220, 220, 220),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = bD.SubTabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bm.IsMobile and -26 or -34, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'SubText'}
})
at.BindFont(O.TitleLabel, bD.SubTabTextSize, {maxCap = 15, deltaScale = 0.5})
at.BindLocale(O.TitleLabel, 'Text', function()
local IK = at.TranslateRaw(O.RawName)
O.Name = IK
if m.SelectedItem == O and m.SearchQuery == '' and iv and iv.TabDisplay then
iv.TabDisplay.Text = IK
end
return IK
end)
O.Frame = aK('TextButton', {
Size = UDim2.new(1, 0, 0, bD.SubTabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.99,
Parent = O.Root,
Visible = false,
ThemeTag = {BackgroundColor3 = 'Tab'},
Text = ''
}, {
aK('UICorner', {CornerRadius = UDim.new(0, bD.SubTabCorner)}),
aK('UIStroke', {Transparency = 0.55, ThemeTag = {Color = 'InElementBorder'}}),
O.TitleLabel,
aK('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bD.SubTabIconSize, bD.SubTabIconSize),
Position = UDim2.new(0, bm.IsMobile and 8 or 14, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = iw and iw.ImageRectOffset or Vector2.zero,
ImageRectSize = iw and iw.ImageRectSize or Vector2.zero,
Image = iw and iw.Image or nil,
Visible = iw ~= nil,
ZIndex = 3,
ThemeTag = {ImageColor3 = 'SubText'}
})
})
aaS(O, O.Root, O.Frame, UDim.new(0, bD.SubTabCorner), 0.9)
O.ContainerFrame = aaH(iv)
aaI(O.ContainerFrame)
O.Motor, O.SetTransparency = at.SpringMotor(0.99, O.Frame, 'BackgroundTransparency')
at.AddSignal(O.Frame.MouseEnter, function()
O.SetTransparency(O.Selected and 0.72 or 0.9)
end)
at.AddSignal(O.Frame.MouseLeave, function()
O.SetTransparency(O.Selected and 0.8 or 0.99)
end)
at.AddSignal(O.Frame.MouseButton1Down, function()
O.SetTransparency(0.68)
end)
at.AddSignal(O.Frame.MouseButton1Up, function()
O.SetTransparency(O.Selected and 0.72 or 0.9)
end)
at.AddSignal(O.Frame.MouseButton1Click, function()
k.Expanded = true
rZ(k)
m:SelectItem(nI, O)
end)

function O:Select()
k.Expanded = true
rZ(k)
m:SelectItem(nI, O)
end
O.Container = O.ContainerFrame
O.ScrollFrame = O.ContainerFrame
Iu(O, yj, nH, O.ContainerFrame, O.ContainerFrame)
setmetatable(O, yj)
k.SubTabs[abh] = O
nE(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return O
end
k.CreateSubTab = k.SubTab
k.AddSubTab = k.SubTab
setmetatable(k, yj)
nE(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return k
end
return m
end)()
end,




[10] = function()
local biA, aEF, IL = g(10)
return (function(...)
local aEG, IM = game:GetService'TextService', aEF.Parent.Parent
local biB, gC, se = IL(IM.Packages.Flipper), IL(IM.Modules.Creator), IL(IM.Modules.Layout)
local nJ = gC.New
return function(aEH, dU)
local ag, ix, IN = {}, se.IsMobile and 6 or 10, se.IsMobile and -3 or -5
dU = dU or false
ag.Input = nJ('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = se.Card.ControlTextSize,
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
ag.Container = nJ('Frame', {
BackgroundTransparency = 1,
ClipsDescendants = true,
Position = UDim2.new(0, ix, 0, 0),
Size = UDim2.new(1, -(ix * 2), 1, 0)
}, {ag.Input})
ag.Indicator = nJ('Frame', {
Size = UDim2.new(1, -(ix * 2), 0, 2),
Position = UDim2.new(0, ix, 1, IN),
AnchorPoint = Vector2.new(0, 1),
BackgroundTransparency = dU and 1 or 0.4,
ThemeTag = {BackgroundColor3 = dU and 'InputIndicator' or 'DialogInputLine'}
})
ag.Frame = nJ('Frame', {
Size = UDim2.new(0, 0, 0, se.Card.ControlHeight),
BackgroundTransparency = dU and 0.8 or 0.08,
Parent = aEH,
ThemeTag = {BackgroundColor3 = dU and 'Input' or 'DialogInput'}
}, {
nJ('UICorner', {CornerRadius = UDim.new(0, se.Card.Radius)}),
nJ('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = dU and 0.35 or 0.45,
ThemeTag = {Color = dU and 'InElementBorder' or 'DialogButtonBorder'}
}),
ag.Indicator,
ag.Container
})

local function sf()
local nK, IO = 2, ag.Container.AbsoluteSize.X
if not ag.Input:IsFocused() or ag.Input.TextBounds.X <= IO - 2 * nK then
ag.Input.Position = UDim2.new(0, nK, 0, 0)
else
local abi = ag.Input.CursorPosition
if abi ~= -1 then
local aEI = string.sub(ag.Input.Text, 1, abi - 1)
local IP = aEG:GetTextSize(aEI, ag.Input.TextSize, ag.Input.Font, Vector2.new(math.huge, math.huge)).X
local abj = ag.Input.Position.X.Offset + IP
if abj < nK then
ag.Input.Position = UDim2.fromOffset(nK - IP, 0)
elseif abj > IO - nK - 1 then
ag.Input.Position = UDim2.fromOffset(IO - IP - nK - 1, 0)
end
end
end
end
task.spawn(sf)
gC.AddSignal(ag.Input:GetPropertyChangedSignal'Text', sf)
gC.AddSignal(ag.Input:GetPropertyChangedSignal'CursorPosition', sf)
gC.AddSignal(ag.Input.Focused, function()
sf()
ag.Indicator.Size = UDim2.new(1, -(ix * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, ix, 1, IN)
ag.Indicator.BackgroundTransparency = 0
gC.OverrideTag(ag.Frame, {BackgroundColor3 = dU and 'InputFocused' or 'DialogHolder'})
gC.OverrideTag(ag.Indicator, {BackgroundColor3 = 'Accent'})
end)
gC.AddSignal(ag.Input.FocusLost, function()
sf()
ag.Indicator.Size = UDim2.new(1, -(ix * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, ix, 1, IN)
ag.Indicator.BackgroundTransparency = dU and 1 or 0.4
gC.OverrideTag(ag.Frame, {BackgroundColor3 = dU and 'Input' or 'DialogInput'})
gC.OverrideTag(ag.Indicator, {BackgroundColor3 = dU and 'InputIndicator' or 'DialogInputLine'})
end)
return ag
end
end)()
end,




[11] = function()
local biC, aEJ, IQ = g(11)
return (function(...)
local IR = aEJ.Parent.Parent
local gD, IS = IQ(IR.Modules.Creator), IQ(IR.Modules.Layout)
local dV, sg = gD.New, gD.AddSignal
return function(eH)
local bx, nL, bE = {}, IQ(IR), IS.TitleBar

local function IT(sh, aEK, aEL, aEM, aEN)
local dW = {Callback = aEN or function() end, OnDebounce = false}
local abk = dV('ImageLabel', {
Image = typeof(sh) == 'table' and sh.Image or '',
Size = UDim2.fromOffset(bE.IconSize, bE.IconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Name = 'Icon',
ThemeTag = {ImageColor3 = 'Text'}
})
if typeof(sh) == 'string' and sh ~= '' then
pcall(function() nL.Utilities.Icons:SetIcon(abk, sh) end)
end
dW.Frame = dV('TextButton', {
Size = UDim2.fromOffset(bE.ButtonSize, bE.ButtonSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 0.9,
Parent = aEL,
Position = aEK,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
dV('UICorner', {CornerRadius = UDim.new(0, bE.ButtonCorner)}),
dV('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
abk
})
local biD, yl = gD.SpringMotor(0.9, dW.Frame, 'BackgroundTransparency')
sg(dW.Frame.MouseEnter, function()
yl(0.82)
end)
sg(dW.Frame.MouseLeave, function()
yl(0.9, true)
end)
sg(dW.Frame.MouseButton1Down, function()
yl(0.72)
end)
sg(dW.Frame.MouseButton1Up, function()
yl(0.82)
end)
sg(dW.Frame.MouseButton1Click, function(...)
if not dW.OnDebounce then
dW.OnDebounce = true
task.delay(aEM, rawset, dW, 'OnDebounce', false)
dW.Callback(...)
end
end)
return dW
end
bx.Frame = dV('Frame', {Size = UDim2.new(1, 0, 0, bE.Height), BackgroundTransparency = 1, Parent = eH.Parent}, {
dV('Frame', {
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})
bx.TitleHolder = dV('Frame', {
Size = UDim2.new(1, -bE.TitleRightReserve, 1, 0),
Parent = bx.Frame,
Position = UDim2.new(0, bE.TitleLeft, 0, 0),
ClipsDescendants = true,
BackgroundTransparency = 1
}, {
dV('UIListLayout', {
Padding = UDim.new(0, IS.IsMobile and 5 or 6),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local abl = IS.IsMobile and 18 or 24
local aEO = eH.Logo ~= false
bx.Logo = dV('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(abl, abl),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ResampleMode = Enum.ResamplerMode.Default,
Image = '',
Visible = false,
Parent = bx.TitleHolder
}, {dV('UICorner', {CornerRadius = UDim.new(0, 5)})})
if aEO then
task.spawn(function()
local IU, kx
if typeof(eH.Logo) == 'string' and eH.Logo ~= '' or typeof(eH.Logo) == 'number' then
IU, kx = gD.ResolveImageAsset(tostring(eH.Logo), 'Rez/logo')
else
kx = gD.EnsureDefaultLogoAsset()
IU = kx ~= nil and kx ~= ''
end
if IU and typeof(kx) == 'string' and kx ~= '' and bx.Logo.Parent then
bx.Logo.Image = kx
bx.Logo.Visible = true
end
end)
end
bx.Title = dV('TextLabel', {
RichText = true,
LayoutOrder = 1,
Text = eH.Title,
Parent = bx.TitleHolder,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bE.TitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bx.SubTitle = dV('TextLabel', {
RichText = true,
LayoutOrder = 2,
Text = eH.SubTitle,
Parent = bx.TitleHolder,
TextTransparency = 0.18,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = bE.SubTitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bx.CloseButton = IT(nL.Utilities:GetIcon'Close', UDim2.new(1, -bE.RightMargin, 0, bE.ButtonTop), bx.Frame, 0, function()
nL.CreatedWindow:Dialog {
Title = gD.Translate('CloseTitle'),
Content = gD.Translate('CloseConfirm'),
Buttons = {{Title = gD.Translate('Yes'), Callback = nL.Destroy}, {Title = gD.Translate('No')}}
}
end)
bx.MaxButton = IT(nL.Utilities:GetIcon'Max', UDim2.new(1, -(bE.RightMargin + bE.ButtonPitch), 0, bE.ButtonTop), bx.Frame, 0, function()
eH.Window.Maximize(not eH.Window.Maximized)
end)
bx.MinButton = IT(nL.Utilities:GetIcon'Min', UDim2.new(1, -(bE.RightMargin + bE.ButtonPitch * 2), 0, bE.ButtonTop), bx.Frame, 0, function()
eH.Window:Minimize()
end)
return bx
end
end)()
end,




[12] = function()
local biE, ym, dk = g(12)
return (function(...)
local nM = ym.Parent.Parent
local dX, j, aEP, iy, yn, abm, si = dk(nM.Packages.Flipper), dk(nM.Modules.Creator), dk(nM.Modules.Acrylic), dk(nM.Modules.Layout), dk(nM.Packages.Signal), dk(ym.Parent.Assets), ym.Parent
local abn, V, aEQ = dk(si.Button), dk(nM), game:GetService'HttpService'
local sj, yo, aER, sk, gE, i = V.Utilities:Clone(game:GetService'UserInputService'), V.Utilities:Clone(game:GetService'Players').LocalPlayer:GetMouse(), V.Utilities:Clone(game:GetService'Workspace').CurrentCamera, dX.Spring.new, dX.Instant.new, j.New
return function(bn)
assert(typeof(bn.Mobile) == 'table', "Config key 'Mobile' must be a table!")
assert(typeof(bn.Mobile.GetIcon) == 'function', "Mobile Config key 'GetIcon' must be a function!")
assert(typeof(bn.Mobile.Size) == 'UDim2', "Mobile Config key 'Size' must be a UDim2!")
local IV, cH = game:GetService'Players', game:GetService'TweenService'
local aES, aET = game:GetService'RunService', game:GetService'Stats'
local z, bo, cI, gF = iy.IsMobile, iy.Window, iy.Sidebar, iy.TitleBar
local IW, aEU = iy.ResolveWindowSize(bn.Size, bn.MinSize)
local abo = iy.GetViewportSize()
local bp, c, IX, abp, abq, sl = IV.LocalPlayer, {
Minimized = false,
OnMinimized = yn.new(),
PostMinimized = yn.new(),
Maximized = false,
OnMaximized = yn.new(),
PostMaximized = yn.new(),
Size = IW,
MinSize = aEU,
CurrentPos = 0,
TabWidth = 0,
Position = UDim2.fromOffset(math.max(0, math.floor((abo.X - IW.X.Offset) / 2)), math.max(0, math.floor((abo.Y - IW.Y.Offset) / 2)))
}, false
local yp, abr = false
local abs = false
c.AcrylicPaint = aEP.AcrylicPaint()
c.TabWidth = z and math.min(bn.TabWidth or bo.DefaultTabWidth, 100) or (bn.TabWidth or bo.DefaultTabWidth)
local IY, aEV = math.floor(cI.TabHeight / 2), z and 12 or 18
local sm, yq, abt, aEW, cJ = cI.SearchHeight, cI.SearchGap, cI.PlayerCardHeight, cI.PlayerCardGap, (typeof(bn.Config) == 'table' and typeof(bn.Config.Profile) == 'table' and {(bn.Config.Profile)} or {{}})[1]
local aEX = typeof(bn.SubTitle) == 'string' and bn.SubTitle:match('discord%.gg/([%w%-_]+)')
local IZ = aEX or 'rezhub'
local biF = (typeof(cJ.DiscordTitle) == 'string' and {(cJ.DiscordTitle)} or {'Discord Hub'})[1]
local Ja = (typeof(cJ.DiscordInvite) == 'string' and {(cJ.DiscordInvite)} or {'discord.gg/' .. IZ})[1]
local aEY = (typeof(cJ.DiscordInviteUrl) == 'string' and {(cJ.DiscordInviteUrl)} or {'https://discord.gg/' .. IZ})[1]
local nN = aEY:match('discord%.gg/([%w%-_]+)') or Ja:match('discord%.gg/([%w%-_]+)') or IZ
local biG, biH, biI, biJ, aEZ, Jb, abu = (typeof(cJ.OwnerLabel) == 'string' and {(cJ.OwnerLabel)} or {'Owner'})[1], (typeof(cJ.Owner) == 'string' and {(cJ.Owner)} or {'rez'})[1], (typeof(cJ.CoOwnerLabel) == 'string' and {(cJ.CoOwnerLabel)} or {'Discord'})[1], (typeof(cJ.CoOwner) == 'string' and {(cJ.CoOwner)} or {'discord.gg/' .. nN})[1], sm + yq + IY, i('Frame', {
Size = UDim2.fromOffset(3, 0),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(z and 3 or 6, IY),
AnchorPoint = Vector2.new(0, 0.5),
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {i('UICorner', {CornerRadius = UDim.new(0, 2)})}), i('Frame', {
Size = UDim2.fromOffset(20, 20),
BackgroundTransparency = 1,
Position = UDim2.new(1, -20, 1, -20),
ZIndex = 15
})
c.TabHolder = i('ScrollingFrame', {
Size = UDim2.new(1, 0, 1, -(sm + yq)),
Position = UDim2.fromOffset(0, sm + yq),
BackgroundTransparency = 1,
ScrollBarImageTransparency = 0.9,
ScrollBarThickness = 2,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0),
ScrollingDirection = Enum.ScrollingDirection.Y
}, {i('UIListLayout', {Padding = UDim.new(0, cI.TabListPadding), SortOrder = Enum.SortOrder.LayoutOrder})})
local Jc = i('Frame', {
Size = UDim2.new(1, -(bo.SidebarInset * 2), 1, -(bo.SidebarInset * 2)),
Position = UDim2.fromOffset(bo.SidebarInset, bo.SidebarInset),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {c.TabHolder, Jb})
local nO, yr = bo.OuterMargin, bo.TopOffset
local ys, gG = i('Frame', {
Size = UDim2.new(0, c.TabWidth + (nO * 2), 1, -(yr + nO)),
Position = UDim2.new(0, nO, 0, yr),
BackgroundTransparency = 0.16,
ClipsDescendants = true,
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, z and 8 or 12)}),
i('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'InElementBorder'}}),
Jc
}), dk(si.Textbox)(Jc, true)
gG.Frame.Size = UDim2.new(1, 0, 0, sm)
gG.Frame.Position = UDim2.fromOffset(0, 0)
j.BindLocale(gG.Input, 'PlaceholderText', 'FindSetting')
gG.Input.Text = ''
gG.Input.TextSize = z and 11 or 13
gG.Container.Position = UDim2.fromOffset(z and 18 or 22, 0)
gG.Container.Size = UDim2.new(1, z and -22 or -28, 1, 0)
local abv = z and 12 or 14
local abw = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 6 or 7, 0.5, 0),
Size = UDim2.fromOffset(abv, abv),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'SubText'}
})
V.Utilities.Icons:SetIcon(abw, 'search')
abw.Parent = gG.Frame
c.SearchBox = gG
c.PlayerCard = i('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, 0),
Size = UDim2.new(1, 0, 0, abt),
BackgroundTransparency = 0.22,
Parent = Jc,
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
local abx = z and 24 or 36
c.PlayerAvatar = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 7 or 12, 0.5, 0),
Size = UDim2.fromOffset(abx, abx),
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
Text = bp and bp.DisplayName or j.Translate('PlayerFallbackName'),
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
Text = bp and (`@{bp.Name}`) or j.Translate('UnavailableText'),
TextSize = z and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = z and 9 or 11})})
c.PlayerMeta.Parent = c.PlayerCard
local yt, yu, aby, biK, aFa, aFb = true, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), bp and bp.DisplayName or j.Translate('PlayerFallbackName'), bp and (`@{bp.Name}  \u{2022}  ID {bp.UserId}`) or j.Translate('UnavailableText'), c.PlayerCard.UIStroke, c.PlayerCard.UIScale

local function Jd(Je)
c.PlayerAvatar.Image = Je
if c.ProfileAvatar then
c.ProfileAvatar.Image = Je
end
if c.ProfileAvatarFallback then
c.ProfileAvatarFallback.ImageTransparency = Je ~= '' and 1 or 0
end
end

local function abz(aFc)
return j.CopyToClipboard(aFc)
end

local function Jf()
local aFd, abA = j.OpenDiscordInvite(nN)
V:Notify {
Title = 'Discord',
Content = aFd and (`{j.Translate('DiscordOpeningNotice')}: {abA}`) or (`{abA} ({j.Translate('ClipboardUnsupported')})`),
Duration = 4
}
end

local function Jg(aFe)
return tostring(aFe or ''):match'^%s*(.-)%s*$'
end

local function aFf()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function abB()
if typeof(identifyexecutor) == 'function' then
local aFg, abC = pcall(identifyexecutor)
if aFg and abC then
return tostring(abC)
end
end
return 'Unknown'
end

local function aFh(Jh, aFi, abD, aFj)
local abE = aFf()
if typeof(abE) ~= 'function' then
return false, 'HTTP requests are not supported by this executor.'
end
local aFk = {
embeds = {
{
title = `Script {Jh}: {abD}`,
color = Jh == 'Suggest' and 16766720 or 16740488,
fields = {
{name = 'Name Script', value = abD, inline = false},
{
name = Jh == 'Suggest' and 'Suggest' or 'Report Bug',
value = aFj,
inline = false
},
{name = 'Executor', value = abB(), inline = false}
},
footer = {text = 'Time: ' .. os.date'%c'}
}
}
}
local aFl, sn = pcall(abE, {
Url = aFi,
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = aEQ:JSONEncode(aFk)
})
if not aFl then
return false, tostring(sn)
end
if typeof(sn) == 'table' then
local yv = tonumber(sn.StatusCode or sn.Status)
if yv and (yv < 200 or yv >= 300) then
return false, sn.Body or `Request failed ({yv}).`
end
end
return true
end

local function abF()
local abG = sm + yq
if not yt then
abG += abt + aEW
end
c.PlayerCard.Visible = not yt
c.TabHolder.Size = UDim2.new(1, 0, 1, -abG)
end

local function abH()
if yt then
return
end
yt = true
abF()
end

local function so(abI)
local Ji, Jj, Jk, Jl = 0.22, 0.35, 1, 0.35
if abI == 'hover' then
Ji = 0.14
Jj = 0.18
Jk = 1.02
Jl = 0.05
elseif abI == 'pressed' then
Ji = 0.08
Jj = 0
Jk = 0.985
Jl = 0
end
cH:Create(c.PlayerCard, yu, {BackgroundTransparency = Ji}):Play()
cH:Create(aFa, yu, {Transparency = Jj}):Play()
cH:Create(aFb, yu, {Scale = Jk}):Play()
cH:Create(c.PlayerCardAccent, yu, {BackgroundTransparency = Jl}):Play()
end
abF()
so'default'
if bp then
task.spawn(function()
local aFm, abJ, aFn = pcall(function()
return IV:GetUserThumbnailAsync(bp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aFm and abJ then
Jd(abJ)
if not aFn then
task.wait(0.25)
local aFo, abK = pcall(function()
return IV:GetUserThumbnailAsync(bp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aFo and abK then
Jd(abK)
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
Size = UDim2.new(1, -(bo.ContentInsetX * 2), 0, cI.TabDisplayHeight),
Position = UDim2.fromOffset(z and bo.ContentInsetX or 22, cI.TabDisplayY),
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
Size = UDim2.new(1, -(bo.ContentInsetX * 2), 0, cI.TabMetaHeight),
Position = UDim2.fromOffset(z and bo.ContentInsetX or 22, cI.TabMetaY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = cI.TabMetaTextSize})})
j.BindLocale(c.TabMeta, 'Text', 'WorkspaceMeta')
c.ContainerHolder = i('Frame', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1})
c.ContainerAnim = i('CanvasGroup', {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false})
c.ContainerCanvas = i('Frame', {
Size = UDim2.new(1, -(bo.ContentInsetX * 2), 1, -(bo.ContentInsetTop + bo.ContentInsetBottom)),
Position = UDim2.fromOffset(bo.ContentInsetX, bo.ContentInsetTop),
BackgroundTransparency = 1
}, {c.ContainerAnim, c.ContainerHolder})
c.PopoutOverlay = i('Frame', {
Name = 'PopoutOverlay',
Position = UDim2.fromOffset(bo.ContentInsetX, 2),
Size = UDim2.new(1, -(bo.ContentInsetX * 2), 1, -(2 + bo.ContentInsetBottom)),
BackgroundTransparency = 1,
ClipsDescendants = true,
Active = false,
Selectable = false,
ZIndex = 8
})
local yw = i('Frame', {
Size = UDim2.new(1, -(c.TabWidth + nO * 4), 1, -(yr + nO)),
Position = UDim2.fromOffset(c.TabWidth + nO * 3, yr),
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
Parent = bn.Parent
}, {c.AcrylicPaint.Frame, ys, yw, abu})
local Jm = i('UIGradient', {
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
local sp = i('Frame', {
Name = 'SheenSweep',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 9
}, {Jm})
local aFp = i('UIGradient', {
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
i('UIStroke', {Thickness = 1, Transparency = 0.45, Color = Color3.fromRGB(255, 255, 255)}, {aFp}),
sp
})
local Jn = false
task.spawn(function()
while not Jn and c.Root and c.Root.Parent do
task.wait(16)
if Jn or not c.Root or not c.Root.Parent then break end
if c.Root.Visible and not c.Minimized then
Jm.Offset = Vector2.new(-1.35, 0)
sp.Visible = true
local aFq, abL = pcall(function()
return cH:Create(Jm, TweenInfo.new(3.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Offset = Vector2.new(1.35, 0)})
end)
if aFq and abL then abL:Play() end
task.wait(3.7)
if sp and sp.Parent then
sp.Visible = false
end
end
end
end)
c.ToggleScreenGui = nil
c.ToggleButton = nil
c.ToggleGlow = nil
c.ToggleBorderFrame = nil
c.TitleBar = dk(ym.Parent.TitleBar) {Title = bn.Title, SubTitle = bn.SubTitle, Logo = bn.Config and bn.Config.Logo, Parent = c.Root, Window = c}
c.ProfileButton = i('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, gF.ProfileOffset, 0.5, 0),
Size = UDim2.fromOffset(gF.ProfileButtonSize, gF.ProfileButtonSize),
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
Size = UDim2.fromOffset(gF.ProfileFallbackSize, gF.ProfileFallbackSize),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
}),
i('ImageLabel', {
Name = 'Avatar',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(gF.ProfileAvatarSize, gF.ProfileAvatarSize),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
local aFr = z and 5 or 7
local abM = gF.ProfileOffset - gF.ProfileButtonSize - aFr
c.DiscordStatusButton = i('TextButton', {
Name = 'DiscordStatusPill',
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, abM, 0.5, 0),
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
local aFs = i('ImageLabel', {
Name = 'DiscordIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(z and 12 or 14, z and 12 or 14),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(88, 101, 242),
ScaleType = Enum.ScaleType.Fit,
Parent = c.DiscordStatusButton
})
V.Utilities.Icons:SetIcon(aFs, 'discord')
i('Frame', {
Name = 'OnlineDot',
LayoutOrder = 2,
Size = UDim2.fromOffset(z and 5 or 6, z and 5 or 6),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = c.DiscordStatusButton
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
local sq = i('TextLabel', {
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
local function abN()
if c.TitleBar and c.TitleBar.TitleHolder and c.DiscordStatusButton then
local aFt = math.abs(abM) + math.ceil(c.DiscordStatusButton.AbsoluteSize.X) + (z and 14 or 22)
c.TitleBar.TitleHolder.Size = UDim2.new(1, -aFt, 1, 0)
end
end
local function abO(yx)
if not sq or not sq.Parent then
return
end
if yx and yx.members then
local abP = j.FormatNumber(yx.online)
local abQ = j.FormatNumber(yx.members)
if z or c.Size.X.Offset < 610 then
sq.Text = `{abP} • {abQ}`
else
sq.Text = `{abP} {j.Translate('DiscordOnlineWord')} • {abQ} {j.Translate('DiscordMembersWord')}`
end
else
sq.Text = Ja
end
abN()
end
j.AddSignal(c.DiscordStatusButton:GetPropertyChangedSignal'AbsoluteSize', abN)
j.AddSignal(V.LanguageChanged, function()
abO(j.DiscordCache and j.DiscordCache[nN])
end)
j.AddSignal(c.DiscordStatusButton.MouseEnter, function()
cH:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseLeave, function()
cH:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.14}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseButton1Click, Jf)
task.spawn(function()
local abR = true
while c.Root and c.Root.Parent do
local aFu = j.FetchDiscordInviteStats(nN, not abR)
abR = false
abO(aFu)
task.wait(90)
end
end)
c.ProfileAvatar = c.ProfileButton.Avatar
c.ProfileAvatarFallback = c.ProfileButton.FallbackIcon
V.Utilities.Icons:SetIcon(c.ProfileAvatarFallback, 'user-round')
Jd(c.PlayerAvatar.Image)
if V.UseAcrylic then
c.AcrylicPaint.AddParent(c.Root)
end
local nP, ky = dX.GroupMotor.new {X = c.Size.X.Offset, Y = c.Size.Y.Offset}, dX.GroupMotor.new {X = c.Position.X.Offset, Y = c.Position.Y.Offset}
c.SelectorPosMotor = dX.SingleMotor.new(0)
c.SelectorSizeMotor = dX.SingleMotor.new(0)
c.ContainerBackMotor = dX.SingleMotor.new(0)
c.ContainerPosMotor = dX.SingleMotor.new(0)
nP:onStep(function(abS)
c.Root.Size = UDim2.new(0, abS.X, 0, abS.Y)
end)
ky:onStep(function(abT)
c.Root.Position = UDim2.new(0, abT.X, 0, abT.Y)
end)
local yy, Jo = 0, tick()
c.SelectorPosMotor:onStep(function(Jp)
Jb.Position = UDim2.new(0, z and 3 or 6, 0, Jp + aEZ)
local abU = tick()
local aFv = math.max(abU - Jo, 0.004)
if yy ~= nil then
c.SelectorSizeMotor:setGoal(sk((math.abs(Jp - yy) / (aFv * 60)) + aEV, {frequency = 8, dampingRatio = 1}))
yy = Jp
end
Jo = abU
end)
c.SelectorSizeMotor:onStep(function(aFw)
Jb.Size = UDim2.new(0, 3, 0, aFw)
end)
c.ContainerBackMotor:onStep(function(aFx)
c.ContainerAnim.GroupTransparency = aFx
end)
c.ContainerPosMotor:onStep(function(aFy)
c.ContainerHolder.Position = UDim2.fromOffset(0, aFy)
end)
local cm = 0
function c:PlayEntranceAnim(aFz, aFA, aFB)
if not c.Root or not c.Root.Parent then
return
end
local abV = aFz or 0.34
local abW = c.Root:FindFirstChild('_RezIntroScale')
if abW then
abW:Destroy()
end
local yz = i('UIScale', {
Name = '_RezIntroScale',
Scale = aFA or 0.90,
Parent = c.Root
})
local Jq, Jr = c.Position.X.Offset, c.Position.Y.Offset
if c.Maximized then
Jq, Jr = 0, cm
end
local aFC = Jr + (aFB or (z and 14 or 22))
ky:setGoal {X = gE(Jq), Y = gE(aFC)}
ky:step(0)
ky:setGoal {
X = sk(Jq, {frequency = 7.5, dampingRatio = 0.9}),
Y = sk(Jr, {frequency = 7.5, dampingRatio = 0.9})
}
cH:Create(yz, TweenInfo.new(abV, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
task.delay(abV + 0.05, function()
if yz and yz.Parent then
yz:Destroy()
end
end)
end
if bn.Config and bn.Config.Intro == false then
c:PlayEntranceAnim(0.36, 0.90, z and 14 or 22)
end
local yA, yB
local Js = c.Size
function c:SetPortraitMargin(aFD)
local fx = c.Root.Parent.AbsoluteSize
if fx.X <= 0 or fx.Y <= 0 then fx = iy.GetViewportSize() end
cm = math.clamp(aFD, 0, math.max(0,fx.Y - 192))
local aFE = math.max(1, fx.Y - cm - 8)
local sr = math.min(Js.X.Offset, fx.X)
local ss = math.min(Js.Y.Offset, aFE)
local Jt = math.clamp(c.Position.X.Offset, 0, math.max(0,fx.X-sr))
local Ju = math.clamp(c.Position.Y.Offset, cm, math.max(cm,fx.Y-ss))
c.Position = UDim2.fromOffset(Jt,Ju)
if c.Maximized then
yA, yB = sr,ss
sr,ss,Jt,Ju = fx.X,fx.Y-cm,0,cm
end
c.Size = UDim2.fromOffset(sr,ss)
nP:setGoal {X=gE(sr),Y=gE(ss)}
ky:setGoal {X=gE(Jt),Y=gE(Ju)}
end
c.Maximize = function(kz, aFF, abX)
c.OnMaximized:Fire(tick())
c.Maximized = kz
V.Utilities.Icons:SetIcon(c.TitleBar.MaxButton.Frame.Icon, kz and abm.Restore or abm.Max)
if kz then
yA = c.Size.X.Offset
yB = c.Size.Y.Offset
end
local abY = cm > 0 and c.Root.Parent.AbsoluteSize or aER.ViewportSize
local abZ, aca = kz and abY.X or yA, kz and (abY.Y-cm) or yB
nP:setGoal {
X = dX[abX and 'Instant' or 'Spring'].new(abZ, {frequency = 6}),
Y = dX[abX and 'Instant' or 'Spring'].new(aca, {frequency = 6})
}
c.Size = UDim2.fromOffset(abZ, aca)
if not aFF then
ky:setGoal {
X = sk(kz and 0 or c.Position.X.Offset, {frequency = 6}),
Y = sk(kz and cm or c.Position.Y.Offset, {frequency = 6})
}
end
c.PostMaximized:Fire(tick())
end
j.AddSignal(c.TitleBar.Frame.InputBegan, function(st)
if st.UserInputType == Enum.UserInputType.MouseButton1 or st.UserInputType == Enum.UserInputType.Touch then
IX = true
abq = st.Position
sl = c.Root.Position
if c.Maximized then
sl = UDim2.fromOffset(yo.X - (yo.X * ((yA - 100) / c.Root.AbsoluteSize.X)), yo.Y - (yo.Y * (yB / c.Root.AbsoluteSize.Y)))
end
st.Changed:Connect(function()
if st.UserInputState == Enum.UserInputState.End then
IX = false
end
end)
end
end)
j.AddSignal(c.TitleBar.Frame.InputChanged, function(Jv)
if Jv.UserInputType == Enum.UserInputType.MouseMovement or Jv.UserInputType == Enum.UserInputType.Touch then
abp = Jv
end
end)
j.AddSignal(abu.InputBegan, function(Jw)
if Jw.UserInputType == Enum.UserInputType.MouseButton1 or Jw.UserInputType == Enum.UserInputType.Touch then
yp = true
abr = Jw.Position
end
end)
j.AddSignal(sj.InputChanged, function(su)
if su == abp and IX then
local Jx = su.Position - abq
c.Position = UDim2.fromOffset(sl.X.Offset + Jx.X, cm > 0 and math.clamp(sl.Y.Offset + Jx.Y, cm, math.max(cm, c.Root.Parent.AbsoluteSize.Y - 44)) or (sl.Y.Offset + Jx.Y))
ky:setGoal {X = gE(c.Position.X.Offset), Y = gE(c.Position.Y.Offset)}
if c.Maximized then
c.Maximize(false, true, true)
end
end
if (su.UserInputType == Enum.UserInputType.MouseMovement or su.UserInputType == Enum.UserInputType.Touch) and yp then
local aFG, acb, acc = su.Position - abr, c.Size, iy.GetViewportSize()
local aFH, Jy = z and math.max(c.MinSize.X, acc.X) or 2048, z and math.max(c.MinSize.Y, acc.Y) or 2048
local acd = Vector3.new(acb.X.Offset, acb.Y.Offset, 0) + Vector3.new(1, 1, 0) * aFG
if cm > 0 then Jy = math.max(1,c.Root.Parent.AbsoluteSize.Y - cm) end
local yC = Vector2.new(math.clamp(acd.X, c.MinSize.X, aFH), math.clamp(acd.Y, math.min(Jy, c.MinSize.Y), Jy))
Js = UDim2.fromOffset(yC.X, yC.Y)
nP:setGoal {X = dX.Instant.new(yC.X), Y = dX.Instant.new(yC.Y)}
end
end)
j.AddSignal(sj.InputEnded, function(aFI)
if yp == true or aFI.UserInputType == Enum.UserInputType.Touch then
yp = false
c.Size = UDim2.fromOffset(nP:getValue().X, nP:getValue().Y)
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
if not abs then
local aFJ = V.MinimizeKeybind and V.MinimizeKeybind.Value or typeof(V.MinimizeKey) == 'string' and V.MinimizeKey or V.MinimizeKey.Name
abs = true
V:Notify {
Title = j.Translate('InterfaceTitle'),
Content = string.format(j.Translate('MinimizeNotice'), tostring(V.Utilities:Prettify(aFJ))),
Duration = 6
}
end
c.PostMinimized:Fire(tick(), c.Root.Visible)
end
j.AddSignal(sj.InputBegan, function(yD)
if type(V.MinimizeKeybind) == 'table' and V.MinimizeKeybind.Type == 'Keybind' and not sj:GetFocusedTextBox() then
if yD.KeyCode.Name == V.MinimizeKeybind.Value or yD.KeyCode.Name == V.MinimizeKeybind.Value.Name then
c:Minimize()
end
elseif (yD.KeyCode == V.MinimizeKey or yD.KeyCode.Name == V.MinimizeKey) and not sj:GetFocusedTextBox() then
c:Minimize()
end
end)

function c:Destroy()
Jn = true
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
local Jz = dk(si.Dialog):Init(c)

function c:Dialog(yE)
local gH = Jz:Create()
gH.Title.Text = yE.Title
local ace, acf = c.Size.X.Offset, c.Size.Y.Offset
local JA = math.min(z and 240 or 300, math.max(200, ace - 24))
local acg = math.max(JA, math.min(620, ace - (z and 28 or 120)))
local yF = math.min(z and 126 or 165, math.max(108, acf - 20))
local ach = math.max(yF, acf - (z and 20 or 24))
local JB, aFK = z and 14 or 20, z and 38 or 60
local aci = i('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = yE.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = z and 12 or 14,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
AutomaticSize = Enum.AutomaticSize.Y,
TextWrapped = true,
Size = UDim2.new(1, -(JB * 2), 0, 0),
Position = UDim2.fromOffset(JB, aFK),
BackgroundTransparency = 1,
Parent = gH.Root,
ClipsDescendants = false,
ThemeTag = {TextColor3 = 'Text'}
})
i('UISizeConstraint', {MinSize = Vector2.new(JA, yF), MaxSize = Vector2.new(acg, ach), Parent = gH.Root})
local acj = math.clamp(aci.TextBounds.X + (JB * 2), JA, acg)
gH.Root.Size = UDim2.fromOffset(acj, yF)
task.wait()
gH.Root.Size = UDim2.fromOffset(acj, math.clamp(aci.TextBounds.Y + (z and 104 or 150), yF, ach))
for _, ack in next, yE.Buttons do
gH:Button(ack.Title, ack.Callback)
end
gH:Open()
if yE.Yield then
gH.Closed:Wait()
end
return gH
end

function c:OpenFeedbackDialog(cK)
local acl, acm = c.Size.X.Offset, c.Size.Y.Offset
local aF = z or acl < 610 or acm < 465
local acn = math.max(260, acl - (aF and 24 or 210))
local aco = math.max(220, acm - (aF and 20 or 165))
local acp = math.min(aF and 280 or 400, acn)
local acq = math.min(aF and 230 or 300, aco)
local aB, aFL, acr, JC, JD = Jz:Create(), math.clamp(acn, acp, 460), math.clamp(aco, acq, 340), false, true
local gI, aFM, aFN = aF and 12 or 18, aF and 10 or 16, aF and 15 or 18
local aFO, aFP, aFQ = aF and 34 or 48, aF and 16 or 18, aF and 11 or 12
local aFR, aFS = aF and 54 or 76, aF and 28 or 34
local acs, JE, act = aF and 88 or 120, aF and 46 or 58, aF and 32 or 40
local aFT = aF and math.max(60, acr - JE - acs - 8) or 110
aB.Title.Text = cK.Title
aB.Root.Size = UDim2.fromOffset(aFL, acr)
aB.Root.BackgroundTransparency = 0.08
aB.Root.UIStroke.Color = cK.StrokeColor
aB.Root.UIStroke.Transparency = 0.2
aB.Root.ClipsDescendants = true
aB.Title.Position = UDim2.fromOffset(gI, aFM)
aB.Title.Size = UDim2.new(1, -(gI * 2), 0, aF and 20 or 24)
aB.Title.TextSize = aFN
i('UISizeConstraint', {MinSize = Vector2.new(acp, acq), MaxSize = Vector2.new(460, 340), Parent = aB.Root})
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
Position = UDim2.fromOffset(gI, aFO),
Size = UDim2.new(1, -(gI * 2), 0, aFP),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = cK.Description,
TextSize = aFQ,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(209, 213, 222),
Parent = aB.Root
})
local iz = dk(si.Textbox)(aB.Root, false)
iz.Frame.Size = UDim2.new(1, -(gI * 2), 0, aFS)
iz.Frame.Position = UDim2.fromOffset(gI, aFR)
iz.Input.PlaceholderText = j.Translate('ScriptNamePlaceholder')
iz.Input.ClearTextOnFocus = false
iz.Input.Text = bn.Title or ''
iz.Input.Size = UDim2.new(1, -8, 1, 0)
iz.Input.Position = UDim2.fromOffset(4, 0)
local aFU = i('Frame', {
Size = UDim2.new(1, -(gI * 2), 0, aFT),
Position = UDim2.fromOffset(gI, acs),
BackgroundTransparency = 0.08,
Parent = aB.Root,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Transparency = 0.45, ThemeTag = {Color = 'DialogButtonBorder'}})
})
local acu = i('TextBox', {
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
Parent = aFU
})
aB.ButtonHolderFrame.BackgroundTransparency = 1
aB.ButtonHolderFrame.Frame.BackgroundColor3 = cK.StrokeColor
aB.ButtonHolderFrame.Frame.BackgroundTransparency = 0.9
aB.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, JE)
aB.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -JE)
aB.ButtonHolder.Size = UDim2.new(1, -(gI * 2), 0, act)
aB.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local dY, eI = abn('', aB.ButtonHolder, true), abn('', aB.ButtonHolder, true)
dY.Title.Text = j.Translate('Send')
eI.Title.Text = j.Translate('Cancel')
for _, yG in next, {dY, eI} do
yG.Frame.Size = UDim2.new(0.5, -5, 0, act)
yG.Frame.UICorner.CornerRadius = UDim.new(0, aF and 8 or 10)
yG.Frame.UIStroke.Transparency = 0.28
yG.Title.TextSize = aF and 11 or 12
end
dY.Frame.BackgroundTransparency = 0
dY.Frame.BackgroundColor3 = cK.ButtonColor
dY.Frame.UIStroke.Color = cK.StrokeColor
dY.Title.TextColor3 = cK.ButtonTextColor
dY.HoverFrame.BackgroundTransparency = 1
eI.Frame.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
eI.Frame.BackgroundTransparency = 0.14
eI.Frame.UIStroke.Color = Color3.fromRGB(145, 153, 166)
eI.Title.TextColor3 = Color3.fromRGB(215, 220, 230)
eI.HoverFrame.BackgroundTransparency = 1

local function acv(nQ)
JC = nQ
dY.Title.Text = nQ and j.Translate('Sending') or j.Translate('Send')
dY.Frame.Active = not nQ
eI.Frame.Active = not nQ
dY.Frame.AutoButtonColor = false
eI.Frame.AutoButtonColor = false
dY.Frame.BackgroundTransparency = nQ and 0.12 or 0
eI.Frame.BackgroundTransparency = nQ and 0.3 or 0.14
end
j.AddSignal(dY.Frame.MouseButton1Click, function()
if JC then
return
end
local acw, acx = Jg(iz.Input.Text), Jg(acu.Text)
if acw == '' or acx == '' then
V:Notify {
Title = cK.TypeName,
Content = j.Translate('FillBothFields'),
Duration = 4
}
return
end
acv(true)
task.spawn(function()
local acy, aFV = aFh(cK.TypeName, cK.WebhookUrl, acw, acx)
task.defer(function()
if JD then
acv(false)
end
V:Notify {
Title = cK.TypeName,
Content = acy and string.format(j.Translate('SentSuccess'), cK.TypeName) or (aFV or string.format(j.Translate('SentFailed'), string.lower(cK.TypeName))),
Duration = 4
}
if acy and JD then
acu.Text = ''
end
end)
end)
end)
j.AddSignal(eI.Frame.MouseButton1Click, function()
if JC then
return
end
JD = false
aB:Close()
end)
aB:Open()
end
j.AddSignal(c.PlayerVisibilityToggle.MouseButton1Click, function()
abH()
end)
j.AddSignal(c.PlayerDismissButton.MouseButton1Click, function()
abH()
end)
j.AddSignal(c.PlayerCardButton.MouseEnter, function()
so'hover'
end)
j.AddSignal(c.PlayerCardButton.MouseLeave, function()
so'default'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Down, function()
so'pressed'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Up, function()
so'hover'
end)

local function acz()
local aFW = (c.Root and c.Root.AbsoluteSize.X > 0) and c.Root.AbsoluteSize.X or c.Size.X.Offset
local aFX = (c.Root and c.Root.AbsoluteSize.Y > 0) and c.Root.AbsoluteSize.Y or c.Size.Y.Offset
local JF, JG = math.floor(aFW), math.floor(aFX)
local C = z or JF < 560 or JG < 410
local acA = math.clamp(JF - (C and 20 or 160), math.min(280, math.max(240, JF - 12)), 500)
local JH = math.clamp(JG - (C and 18 or 140), math.min(276, math.max(240, JG - 12)), 380)
local gJ = C and 10 or 16
local acB = C and 34 or 48
local acC = C and 48 or 64
local JI = C and 40 or 52
local acD = C and 28 or 34
local yH = C and 5 or 8
local acE = C and 26 or 32
local JJ = acB + acC + yH
local aFY = math.max(96, JH - JI - JJ - yH)
local sv = C and 5 or 6
local JK = math.clamp(math.floor((aFY - acE - yH - (sv * 2)) / 3), 28, 48)
local acF = (JK * 3) + (sv * 2)
local aFZ = JJ + acF + yH

local au = Jz:Create()
au.Title.Text = j.Translate('ProfileDetails')
au.Root.Size = UDim2.fromOffset(acA, JH)
au.Root.BackgroundTransparency = 0.06
au.Root.UIStroke.Color = Color3.fromRGB(70, 78, 92)
au.Root.UIStroke.Transparency = 0.35
au.Root.ClipsDescendants = true
au.Title.Position = UDim2.fromOffset(gJ, C and 10 or 14)
au.Title.Size = UDim2.new(1, -(gJ * 2), 0, C and 20 or 24)
au.Title.TextSize = C and 14 or 16
i('UISizeConstraint', {MinSize = Vector2.new(math.min(280, acA), math.min(250, JH)), MaxSize = Vector2.new(520, 400), Parent = au.Root})
i('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(16, 18, 24),
BackgroundTransparency = 0.06,
ZIndex = 0,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)})
})


local yI = i('Frame', {
Size = UDim2.new(1, -(gJ * 2), 0, acC),
Position = UDim2.fromOffset(gJ, acB),
BackgroundColor3 = Color3.fromRGB(24, 27, 35),
BackgroundTransparency = 0.15,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Color = Color3.fromRGB(58, 66, 80), Transparency = 0.45, Thickness = 1})
})
local JL = C and 36 or 44
local acG = i('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(JL, JL),
Position = UDim2.new(0, C and 8 or 12, 0.5, 0),
BackgroundColor3 = Color3.fromRGB(32, 36, 46),
Parent = yI
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(82, 92, 110), Transparency = 0.35, Thickness = 1})
})
i('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
Parent = acG
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 0, 1, 0),
Size = UDim2.fromOffset(C and 9 or 11, C and 9 or 11),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = acG
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(24, 27, 35), Thickness = 2})
})

local yJ = (C and 8 or 12) + JL + (C and 10 or 12)
local JM = bp and ('@' .. bp.Name) or j.Translate('UnavailableText')
local yK = bp and tostring(bp.UserId) or '0'
local aGa = bp and tonumber(bp.AccountAge) or 0
local aGb = abB()

i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yJ, C and 8 or 11),
Size = UDim2.new(1, -(yJ + (C and 76 or 106)), 0, C and 18 or 22),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = aby,
TextSize = C and 13 or 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(244, 246, 250),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yI
})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yJ, C and 27 or 34),
Size = UDim2.new(1, -(yJ + (C and 76 or 106)), 0, C and 14 or 16),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = `{JM}  •  ID {yK}`,
TextSize = C and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(152, 160, 174),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yI
})

local biL = i('Frame', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, C and -8 or -12, 0.5, 0),
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, C and 22 or 24),
BackgroundColor3 = Color3.fromRGB(34, 39, 50),
Parent = yI
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(72, 82, 98), Transparency = 0.4, Thickness = 1}),
i('UIPadding', {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}),
i('TextLabel', {
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromScale(0, 1),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aGb,
TextSize = C and 10 or 11,
TextColor3 = Color3.fromRGB(215, 222, 234)
})
})


local aGc = i('Frame', {
Position = UDim2.fromOffset(gJ, JJ),
Size = UDim2.new(1, -(gJ * 2), 0, acF),
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = au.Root
}, {
i('UIGridLayout', {
CellSize = UDim2.new(0.5, -(math.ceil(sv / 2) + 1), 0, JK),
CellPadding = UDim2.fromOffset(sv, sv),
FillDirectionMaxCells = 2,
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local function nR(aGd, aGe, aGf, aGg, aGh, acH)
local iA = i('TextButton', {
LayoutOrder = aGd,
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(22, 25, 33),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = aGc
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Color = Color3.fromRGB(52, 59, 72), Transparency = 0.48, Thickness = 1})
})
local sw = JK <= 32
local aGi = i('ImageLabel', {
Position = UDim2.fromOffset(C and 8 or 10, sw and 4 or (C and 5 or 7)),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(145, 155, 172),
Parent = iA
})
V.Utilities.Icons:SetIcon(aGi, aGe)
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 26, sw and 3 or (C and 4 or 6)),
Size = UDim2.new(1, -(C and 30 or 34), 0, 14),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aGf,
TextSize = C and 9 or 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 150, 165),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iA
})
local aGj = i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 8 or 10, sw and 14 or (C and 17 or 21)),
Size = UDim2.new(1, -(C and 16 or 20), 0, sw and 15 or (C and 16 or 19)),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aGg,
TextSize = sw and 11 or (C and 11 or 13),
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = aGh or Color3.fromRGB(238, 242, 248),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iA
})
if acH then
j.AddSignal(iA.MouseEnter, function()
cH:Create(iA, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(30, 34, 45)}):Play()
end)
j.AddSignal(iA.MouseLeave, function()
cH:Create(iA, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(22, 25, 33)}):Play()
end)
j.AddSignal(iA.MouseButton1Click, acH)
end
return aGj
end

local function acI()
local aGk, acJ = pcall(function()
return aET.Network.ServerStatsItem['Data Ping']:GetValue()
end)
if aGk and typeof(acJ) == 'number' then
return math.max(0, math.floor(acJ + 0.5))
end
return nil
end

nR(1, 'user', j.Translate('StatDisplayName'), aby)
nR(2, 'at-sign', j.Translate('StatUsername'), JM, nil, function()
if abz(bp and bp.Name or '') then
V:Notify {Title = j.Translate('StatUsername'), Content = `{j.Translate('CopiedPrefix')}: {JM}`, Duration = 2.5}
end
end)
nR(3, 'hash', j.Translate('StatUserId'), yK, nil, function()
if abz(yK) then
V:Notify {Title = j.Translate('StatUserId'), Content = `{j.Translate('CopiedPrefix')}: {yK}`, Duration = 2.5}
end
end)
nR(4, 'calendar', j.Translate('StatAccountAge'), `{j.FormatNumber(aGa)} {j.Translate('StatDaysSuffix')}`)

local acK = acI()
local acL = nR(5, 'gauge', j.Translate('StatFps'), '-- FPS', Color3.fromRGB(87, 214, 141))
local acM = nR(6, 'wifi', j.Translate('StatPing'), acK and (`{acK} ms`) or '-- ms', Color3.fromRGB(115, 200, 255))


local JN, yL = 0, 0
local JO = aES.RenderStepped:Connect(function(aGl)
if not au.Root or not au.Root.Parent then
return
end
JN += 1
yL += aGl
if yL >= 0.35 then
local JP = math.max(1, math.floor((JN / yL) + 0.5))
JN, yL = 0, 0
acL.Text = `{JP} FPS`
acL.TextColor3 = JP >= 55 and Color3.fromRGB(87, 214, 141) or (JP >= 30 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
local yM = acI()
if yM then
acM.Text = `{yM} ms`
acM.TextColor3 = yM <= 95 and Color3.fromRGB(87, 214, 141) or (yM <= 180 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
end
end
end)
au.Closing:Connect(function()
if JO then
JO:Disconnect()
JO = nil
end
end)


local aGm = j.DiscordCache and j.DiscordCache[nN]
local function acN(yN)
if yN and yN.members then
return `{j.FormatNumber(yN.online)} {j.Translate('DiscordOnlineWord')}  •  {j.FormatNumber(yN.members)} {j.Translate('DiscordMembersWord')}`
end
return `...`
end

local iB = i('TextButton', {
Position = UDim2.fromOffset(gJ, aFZ),
Size = UDim2.new(1, -(gJ * 2), 0, acE),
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
Parent = iB
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 28, 0),
Size = UDim2.new(0.45, -(C and 24 or 28), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = Ja,
TextSize = C and 10 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 162, 255),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iB
})
local acO = i('TextLabel', {
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, C and -10 or -12, 0, 0),
Size = UDim2.new(0.55, -(C and 12 or 16), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = acN(aGm),
TextSize = C and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextColor3 = Color3.fromRGB(184, 194, 210),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iB
})
j.AddSignal(iB.MouseEnter, function()
cH:Create(iB, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(32, 37, 52)}):Play()
end)
j.AddSignal(iB.MouseLeave, function()
cH:Create(iB, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(24, 28, 38)}):Play()
end)
j.AddSignal(iB.MouseButton1Click, Jf)
task.spawn(function()
local acP = j.FetchDiscordInviteStats(nN)
if acP and acO.Parent then
acO.Text = acN(acP)
end
end)


au.ButtonHolderFrame.BackgroundTransparency = 1
au.ButtonHolderFrame.Frame.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
au.ButtonHolderFrame.Frame.BackgroundTransparency = 0.5
au.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, JI)
au.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -JI)
au.ButtonHolder.Size = UDim2.new(1, -(gJ * 2), 0, acD)
au.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local kA, kB = au:Button(j.Translate('JoinDiscordBtn'), function()
Jf()
end), au:Button(j.Translate('Close'), function() end)
for _, kC in next, {kA, kB} do
kC.Frame.Size = UDim2.new(0.5, -5, 0, acD)
kC.Frame.UICorner.CornerRadius = UDim.new(0, 8)
kC.Frame.UIStroke.Transparency = 0.45
kC.Title.TextSize = C and 11 or 12
kC.Title.TextXAlignment = Enum.TextXAlignment.Left
kC.Title.Size = UDim2.new(1, -(C and 34 or 38), 1, 0)
kC.Title.Position = UDim2.fromOffset(C and 28 or 32, 0)
end
kA.Frame.BackgroundTransparency = 0
kA.Frame.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
kA.Frame.UIStroke.Color = Color3.fromRGB(122, 134, 255)
kA.Title.TextColor3 = Color3.fromRGB(255, 255, 255)
kA.HoverFrame.BackgroundTransparency = 1
kB.Frame.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
kB.Frame.BackgroundTransparency = 0.12
kB.Frame.UIStroke.Color = Color3.fromRGB(72, 80, 96)
kB.Title.TextColor3 = Color3.fromRGB(215, 220, 232)
kB.HoverFrame.BackgroundTransparency = 1

local aGn = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(255, 255, 255),
Parent = kA.Frame
})
V.Utilities.Icons:SetIcon(aGn, 'link')
local aGo = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(180, 188, 204),
Parent = kB.Frame
})
V.Utilities.Icons:SetIcon(aGo, 'x')
au:Open()
end
j.AddSignal(c.ProfileButton.MouseEnter, function()
cH:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.ProfileButton.MouseLeave, function()
cH:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.1}):Play()
end)
j.AddSignal(c.ProfileButton.MouseButton1Click, acz)
j.AddSignal(c.PlayerCardButton.MouseButton1Click, acz)
c.SidebarContainer = ys
c.ContentPanel = yw
c.BackgroundState = {
Image = '',
Media = nil,
Source = '',
ScaleMode = 'Crop',
ImageTransparency = 0,
OverlayTransparency = 0.78,
MenuTransparency = 0
}

local function nS()
local iC = c.BackgroundState
local aGp = {
Crop = Enum.ScaleType.Crop,
Fit = Enum.ScaleType.Fit,
Tile = Enum.ScaleType.Tile,
Stretch = Enum.ScaleType.Stretch
}
local aGq = aGp[iC.ScaleMode] or Enum.ScaleType.Crop
local gK = math.clamp(tonumber(iC.MenuTransparency) or 0, 0, 0.9)
if iC.Image ~= '' then
local aGr = math.clamp(iC.ImageTransparency + gK * (1 - iC.ImageTransparency), 0, 1)
c.AcrylicPaint.SetBackground(iC.Media or iC.Image, aGq, aGr)
c.AcrylicPaint.CustomBackground.ResampleMode = Enum.ResamplerMode.Default
c.AcrylicPaint.CustomBackground.ImageColor3 = Color3.fromRGB(255, 255, 255)
local yO = math.clamp(iC.OverlayTransparency, 0.05, 1)
local aGs = math.clamp(yO + gK * (1 - yO), 0.05, 1)
c.AcrylicPaint.Frame.BackgroundTransparency = 1
c.AcrylicPaint.SetOverlayAlpha(aGs)
local acQ = math.clamp(0.20 + yO * 0.80, 0.2, 1)
local acR = math.clamp(0.16 + yO * 0.84, 0.16, 1)
ys.BackgroundTransparency = math.clamp(acQ + gK * (1 - acQ), 0.16, 1)
yw.BackgroundTransparency = math.clamp(acR + gK * (1 - acR), 0.08, 1)
else
c.AcrylicPaint.Frame.BackgroundTransparency = math.clamp(0.9 + gK * 0.1, 0.9, 1)
c.AcrylicPaint.SetBackground('', Enum.ScaleType.Crop, 0)
if gK > 0 then
c.AcrylicPaint.SetOverlayAlpha(math.clamp(0.45 + gK * 0.53, 0.45, 0.98))
else
c.AcrylicPaint.SetOverlayAlpha(nil)
end
ys.BackgroundTransparency = math.clamp(0.16 + gK * 0.84, 0.16, 0.97)
yw.BackgroundTransparency = math.clamp(0.08 + gK * 0.92, 0.08, 0.97)
end
if c.AcrylicPaint.SetPaused then
local aGt = c.Root and not c.Root.Visible or false
c.AcrylicPaint.SetPaused(c.Minimized == true or aGt or V.IntroPlaying == true)
end
end

function c:SetWindowTransparency(acS, aGu)
if typeof(acS) == 'number' then
c.BackgroundState.MenuTransparency = math.clamp(acS, 0, 0.85)
nS()
if not aGu then
j.SaveSettings({WindowTransparency = c.BackgroundState.MenuTransparency})
end
end
end

function c:SetTransparency(aGv, aGw)
c:SetWindowTransparency(aGv, aGw)
end

function c:SetBackgroundScale(JQ, aGx)
if typeof(JQ) == 'string' then
c.BackgroundState.ScaleMode = JQ
nS()
if not aGx then
j.SaveSettings({BackgroundScaleMode = JQ})
end
end
end

function c:SetBackgroundTransparency(acT, aGy)
if typeof(acT) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(acT, 0, 1)
nS()
if not aGy then
j.SaveSettings({BackgroundTransparency = c.BackgroundState.ImageTransparency})
end
end
end

function c:SetBackgroundOverlay(acU, aGz)
if typeof(acU) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(acU, 0.05, 1)
nS()
if not aGz then
j.SaveSettings({BackgroundOverlay = c.BackgroundState.OverlayTransparency})
end
end
end

local yP = 0

function c:ResetBackground(aGA, aGB)
yP += 1
c.BackgroundState.Source = ''
c.BackgroundState.Image = ''
c.BackgroundState.Media = nil
nS()
if not aGB then
j.SaveSettings({BackgroundSource = ''})
end
if not aGA then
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

function c:SetBackgroundImage(aGC, cn)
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
local nT = Jg(aGC)
if nT == '' then
c:ResetBackground(cn.Silent, cn.SkipSave)
return
end
yP += 1
local aGD = yP
c.BackgroundState.Source = nT
local aGE = nT:match('^https?://') ~= nil
if aGE and not cn.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgDownloading'),
Duration = 2
}
end
task.spawn(function()
local aGF, nU = j.ResolveMediaAsset(nT, 'rezhub_bg')
if aGD ~= yP then
return
end
if aGF and typeof(nU) == 'table' then
c.BackgroundState.Media = nU
c.BackgroundState.Image = (nU.uri and nU.uri ~= '' and nU.uri) or nT
nS()
if c._bgListListeners then
for _, aGG in next, c._bgListListeners do
task.spawn(aGG)
end
end
if not cn.SkipSave then
j.SaveSettings({
BackgroundSource = nT,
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
Content = nU or j.Translate('SettingsBgInvalid'),
Duration = 4
}
end
end)
end

local nV, aGH, JR = dk(si.Tab):Init(c), 0.15, 0
c.TabManager = nV
j.AddSignal(c.SearchBox.Input:GetPropertyChangedSignal'Text', function()
JR += 1
local aGI = JR
task.delay(aGH, function()
if aGI ~= JR then
return
end
nV:ApplySearch(c.SearchBox.Input.Text)
end)
end)

function c:Tab(JS)
return nV:New(JS.Title, JS.Icon, c.TabHolder, JS)
end

function c:AddTab(aGJ)
return c:Tab(aGJ)
end

function c:CreateTab(aGK)
return c:Tab(aGK)
end

function c:SelectTab(aGL)
nV:SelectTab(aGL)
end
j.AddSignal(c.TabHolder:GetPropertyChangedSignal'CanvasPosition', function()
yy = nV:GetCurrentTabPos() + IY
Jo = 0
c.SelectorPosMotor:setGoal(gE(nV:GetCurrentTabPos()))
end)
return c
end
end)()
end,




[13] = function()
local biM, acV, JT = g(13)
return (function(...)
local acW = acV.Parent
local E, nW = JT(acW.Modules.Creator), JT(acW.Modules.Layout)
local t = E.New
local nX = game:GetService('TweenService')
local kD = {}
for _, aGM in next, acV:GetChildren() do
kD[#kD + 1] = JT(aGM)
end

local sx = {}
sx.__index = sx
sx.__type = 'Banner'

local function aGN(Q)
local aGO = game:GetService('RunService')
local yQ, cL, kE = Q.library, Q.window, Q.scrollFrame
local yR, aGP, P, S = Q.cardFrame, Q.headerWrap, Q.bannerImg, Q.popoutImg
local B, dZ = Q.popoutState, Q.recomputePopout


local acX = t('UIGradient', {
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
local acY = t('Frame', {
Name = 'BannerAmbientShimmer',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
Visible = Q.animated and not Q.loopScene,
Active = false,
Selectable = false,
ZIndex = 3,
Parent = P
}, {acX})

local x = nil
local co
local acZ
local iD
local kF, fy, nY = 0, 0, false
local dl = false
local cc = typeof(Q.bannerAtlas) == 'table' and Q.bannerAtlas or nil
local eJ = cc and typeof(cc.Pages) == 'table' and cc.Pages or nil
local yS = 0
local gL = nil
local kG, fz = false, 0
local sy, nZ, oa = true, false, 0
local sz, ob = 1, 0
local eK = typeof(P) == 'Instance' and typeof(S) == 'Instance'
local iE, gM = nil, nil
local yT, oc = 0, 0
local sA, sB = -1, -1
local ada, adb, adc, biN = -99999, -99999, -1, nil
local sC = {}

local function aGQ(JU)
if not eK or not JU then return nil end
local JV = JU:FindFirstChild('_RezStageFeather')
if not JV then
JV = t('UIGradient', {
Name = '_RezStageFeather',
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.055, 0),
NumberSequenceKeypoint.new(0.945, 0),
NumberSequenceKeypoint.new(1, 1)
}),
Enabled = false,
Parent = JU
})
end
return JV
end

local function JW()
if typeof(iE) == 'table' then
for _, JX in ipairs(iE) do
if JX.label and JX.label.Parent then JX.label:Destroy() end
end
end
if typeof(gM) == 'table' then
for _, JY in ipairs(gM) do
if JY.label and JY.label.Parent then JY.label:Destroy() end
end
end
iE, gM = nil, nil
B.BodyPool = nil
B.PopoutPool = nil
yT, oc = 0, 0
sA, sB = -1, -1
sC = {}
if eK then
P.ImageTransparency = 0
S.ImageTransparency = 0
end
end

local function add(yU)
if not yU or not yU.label then return false end
if yU.uri == '' then return false end
if not eK then return true end
local aGR, aGS = pcall(function() return yU.label.IsLoaded end)
return aGR and aGS == true
end

local function ade(aGT, aGU, JZ, aGV)
if not eK or typeof(JZ) ~= 'table' or #JZ == 0 then
return nil
end
local adf = {}
for yV, aGW in ipairs(JZ) do
local Ka = tostring(aGW or '')
local adg = t('ImageLabel', {
Name = aGU .. tostring(yV),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = Ka,


ImageTransparency = (yV <= 3 and Ka ~= '') and 0.999 or 1,
ScaleType = Enum.ScaleType.Stretch,
Active = false,
Selectable = false,
Visible = true,
ZIndex = aGV,
Parent = aGT
})
local Kb = aGQ(adg)
if Kb and B.StageMaskGrad then
Kb.Enabled = B.StageMaskGrad.Enabled
end
adf[yV] = {label = adg, grad = Kb, page = yV, uri = Ka, warmFrames = 0, preloaded = false}
end
return adf
end

local function aGX(iF)
if not eK or not iF or iF.uri == '' or sC[iF.uri] then
return
end
sC[iF.uri] = true
task.spawn(function()
local aGY, Kc = pcall(function() return game:GetService('ContentProvider') end)
if aGY and Kc and iF.label and iF.label.Parent then
pcall(Kc.PreloadAsync, Kc, {iF.label})
iF.preloaded = true
end
end)
end

local function adh(yW)
if not eK or typeof(yW) ~= 'table' or #yW == 0 then
return
end
local yX = {}
for _, od in ipairs(yW) do
if od.uri ~= '' and od.label and od.label.Parent and not sC[od.uri] then
sC[od.uri] = true
yX[#yX + 1] = od.label
end
end
if #yX == 0 then return end
task.spawn(function()
local aGZ, Kd = pcall(function() return game:GetService('ContentProvider') end)
if aGZ and Kd then
pcall(Kd.PreloadAsync, Kd, yX)
for _, aHa in ipairs(yW) do
aHa.preloaded = true
end
end
end)
end

local function adi(kH, aHb, oe, Ke, Kf, yY, dm, aHc, adj)
if not kH or #kH == 0 or not aHb then return dm end
local adk = #kH
local cd = kH[oe]
if not cd then return dm end


if not adj and oe == dm and dm > 0 then
cd.label.ImageRectOffset = Ke
cd.label.ImageRectSize = Kf
cd.label.ImageTransparency = yY
return dm
end


local Kg = {}
local aHd = math.min(3, math.max(0, adk - 1))
for aHe = 1, aHd do
local Kh = ((oe - 1 + aHe) % adk) + 1
Kg[Kh] = true
local fA = kH[Kh]
if fA and fA.label then
if fA.label.Size ~= UDim2.fromScale(1, 1) then
fA.label.Size = UDim2.fromScale(1, 1)
end
if Kh ~= dm then
fA.label.ZIndex = 1
fA.label.ImageTransparency = (fA.uri ~= '') and 0.999 or 1
end
if add(fA) then
fA.warmFrames = (fA.warmFrames or 0) + 1
end
end
end

local adl = add(cd)
local aHf = adl and ((oe == dm) or cd.preloaded or (cd.warmFrames or 0) >= 2 or dm == 0)

if aHf then
local Ki = dm
dm = oe
for adm, cp in ipairs(kH) do
if cp == cd then
cp.label.Size = UDim2.fromScale(1, 1)
cp.label.ImageRectOffset = Ke
cp.label.ImageRectSize = Kf
cp.label.ImageTransparency = yY
cp.label.ZIndex = 3
elseif (not adj) and aHc and adm == Ki and Ki > 0 and Ki ~= oe then
cp.label.Size = UDim2.fromScale(1, 1)
cp.label.ImageTransparency = yY
cp.label.ZIndex = 2
elseif Kg[adm] and cp.uri ~= '' then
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
if adl then
cd.warmFrames = (cd.warmFrames or 0) + 1
else
aGX(cd)
end
end
for adn, iG in ipairs(kH) do
if adn == dm and dm > 0 then
iG.label.Size = UDim2.fromScale(1, 1)
iG.label.ImageRectOffset = Ke
iG.label.ImageRectSize = Kf
iG.label.ImageTransparency = yY
iG.label.ZIndex = 3
elseif iG ~= cd and not Kg[adn] then
iG.label.ImageTransparency = 1
iG.label.ZIndex = 1
end
end
end
return dm
end

local function aHg(Kj, Kk)
JW()
if not eK then return end
local ado = typeof(Kj) == 'table' and #Kj > 0
local adp = typeof(Kk) == 'table' and #Kk > 1
if not ado and not adp then return end
if ado then
iE = ade(P, 'BodyPoolSlot_', Kj, 1)
B.BodyPool = iE
adh(iE)
end
if adp then
gM = ade(S, 'PopoutPoolSlot_', Kk, 1)
B.PopoutPool = gM
adh(gM)
end
end

local function adq()
if not x then
P.ClipsDescendants = true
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
Parent = P
})
if Q.loopScene then

co = t('ImageLabel', {
Name = 'VideoPoster', Parent = P, Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1, ZIndex = 3, ScaleType = P.ScaleType,
Image = P.Image, Visible = false
})
end
iD = function()

if Q.loopScene or not x or not P then return end
local iH = P.AbsoluteSize
if iH.X <= 4 or iH.Y <= 4 then return end
local ea = B.Metrics
if ea and ea.mode == 'SceneSync' and ea.bgVisW > 0 and ea.bgVisH > 0 then
x.AnchorPoint = Vector2.zero
x.Size = UDim2.fromOffset(iH.X * ea.bgW / ea.bgVisW, iH.Y * ea.bgH / ea.bgVisH)
x.Position = UDim2.fromOffset(-iH.X * ea.bgRectX / ea.bgVisW, -iH.Y * ea.bgRectY / ea.bgVisH)
return
end
x.AnchorPoint = Vector2.new(0.5, 0.5)
x.Position = UDim2.fromScale(0.5, 0.5)
local of = x.Resolution
local adr = (of and of.X > 4) and of.X or 768
local ads = (of and of.Y > 4) and of.Y or 464
local adt = math.max(iH.X / adr, iH.Y / ads)
x.Size = UDim2.fromOffset(math.ceil(adr * adt) + 2, math.ceil(ads * adt) + 2)
end
x:GetPropertyChangedSignal('Resolution'):Connect(iD)
P:GetPropertyChangedSignal('AbsoluteSize'):Connect(iD)
pcall(function()
if x.Loaded then
x.Loaded:Connect(iD)
end
end)
x:GetPropertyChangedSignal('TimeLength'):Connect(function()
if not Q.loopScene and x and typeof(x.TimeLength) == 'number' and x.TimeLength > 30.5 then
x.Playing = false
x.Visible = false
x.Video = ''
end
end)
iD()
end
return x
end

local function sD(aHh)
if Q.ambientImg and typeof(Q.ambientImg) == 'Instance' then
Q.ambientImg.Image = tostring(aHh or '')
end
end


local by = Q.loopScene
local Kl, sE, sF, Km
local function adu(sG, aHi, adv)
local function og()
return not kG and aHi == fz and P.Parent ~= nil
end
if not og() then return end
if not adv and bK.fetch('posters') and og() then
local aHj, yZ = pcall(sG.Asset, sG.Poster)
if aHj and type(yZ) == 'string' and yZ ~= '' then
local adw = game:GetService('ContentProvider')
pcall(adw.PreloadAsync, adw, {yZ})
if og() then P.Image = yZ end
end
end
if not og() or not Q.animated or not bK.fetch('video-' .. sG.Key) or not og() then return end
local aHk, Kn = pcall(sG.Asset, sG.Video, adv)
if not og() or not aHk or type(Kn) ~= 'string' or Kn == '' then return end

pcall(function()
local Ko = adq()
Ko.Visible, Ko.Playing = false, false
if co then co.Image = P.Image end
Ko.Video = Kn
end)
end

local function Kp(aHl, oh)
if by then
fz += 1
kF, fy, nY, dl = 0, 0, false, false
if co then co.Visible = false end
if x then
x.Playing, x.Visible = false, false
x.Video = ''
end
if P.Image == '' then P.Image = Q.backgroundFallback or '' end
P.Visible = true
S.Visible = false
Km = false
sF = by
if dZ then dZ() end
return
end
fz = fz + 1
local aHm = fz
gL = nil
sz, ob = 1, 0
kF, fy, nY, dl = 0, 0, false, false
yS = 0
sA, sB = -1, -1
if x then
x.Playing = false
x.Visible = false
x.Video = ''
end
local za = tostring(aHl or '')
if za == '' then
local adx = (typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '') and Q.backgroundFallback or ''
E.ApplyImageSource(P, adx, adx ~= '' and ((oh or 'rezhub_banner') .. '_fb') or oh, nil, function()
sD(P.Image)
if dZ then dZ() end
end)
return
end
local oi = za:lower()
if oi:match('%.gif[%?#]?') or oi:match('%.gif$') or oi:match('%.mp4[%?#]?') or oi:match('%.mp4$') or oi:match('%.webm[%?#]?') or oi:match('%.webm$') then
if typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '' then
E.ApplyImageSource(P, Q.backgroundFallback, (oh or 'rezhub_banner') .. '_fb', nil, function()
sD(P.Image)
if dZ then dZ() end
end)
end
task.spawn(function()
local aHn, fB = E.ResolveMediaAsset(za, oh or 'rezhub_banner')
if kG or aHm ~= fz or not aHn or typeof(fB) ~= 'table' or not P.Parent then
return
end
if fB.kind == 'video' then
local Kq = adq()
Kq.Video = fB.uri
Kq.Visible = false
Kq.Playing = false
if typeof(Q.backgroundFallback) ~= 'string' or Q.backgroundFallback == '' then
P.Image = ''
end
P.Visible = true
elseif fB.kind == 'atlas' then
gL = fB
P.Image = fB.uri
sD(fB.uri)
P.ScaleType = Enum.ScaleType.Stretch
P.ImageRectOffset = Vector2.zero
P.ImageRectSize = Vector2.new(fB.cellW or 1, fB.cellH or 1)
P.Visible = true
else
E.ApplyImageSource(P, fB.uri, oh, nil, function()
sD(P.Image)
if dZ then dZ() end
end)
end
end)
else
E.ApplyImageSource(P, za, oh, nil, function()
sD(P.Image)
if dZ then dZ() end
end)
end
end

local sH = {}
local sI = {}
local Kr, Ks = 1, 0
local aHo = tonumber(Q.frameFps) or 12
local function ady(Kt, adz, adA)
if typeof(Kt) ~= 'table' or #Kt == 0 then
return
end
task.spawn(function()
local adB = game:GetService('ContentProvider')
local zb = {}
for adC, aHp in ipairs(Kt) do
local eL = tostring(aHp or '')
local oj = nil
if eL:match('^rbxassetid://') or eL:match('^rbxthumb://') or eL:match('^rbxasset://') then
oj = eL
elseif #eL > 160 and not eL:match('^https?://') and not eL:find('/') and not eL:find('\\') then
local aHq = string.format('Rez/img_cache/%s_f%d.webp', adA, adC)
oj = E.EnsureEmbeddedAsset(aHq, eL)
elseif eL ~= '' then
local aHr, Ku = E.ResolveMediaAsset(eL, adA .. '_f' .. adC)
if aHr and typeof(Ku) == 'table' and Ku.uri ~= '' then
oj = Ku.uri
end
end
if oj and oj ~= '' then
zb[#zb + 1] = oj
end
end
local aHs = pcall(adB.PreloadAsync, adB, zb)
if aHs and not kG then
for _, aHt in ipairs(zb) do adz[#adz + 1] = aHt end
end
end)
end
ady(Q.bannerFrames, sH, tostring(Q.bannerCacheKey or 'banner_seq'))
ady(Q.popoutFrames, sI, tostring(Q.bannerCacheKey or 'banner_seq') .. '_pop')

local gN = 0
local ok = 1
local kI = 0
local adD = 3.2
local gO = 0
local iI = 0
local Kv = 0
local ol = false
local adE = 0
local zc = 0

local function adF(adG)
if typeof(adG) == 'table' then
cc = adG
eJ = typeof(cc.Pages) == 'table' and cc.Pages or nil
end
oa = oa + 1
local aHu = oa
local Kw = B.AtlasPages
local om = {}
for _, aHv in ipairs(typeof(Kw) == 'table' and Kw or {}) do om[#om + 1] = aHv end
for _, aHw in ipairs(eJ or {}) do om[#om + 1] = aHw end
nZ = false
zc, ok, kI, gN = 0, 1, 0, 0
sA, sB = -1, -1
if #om == 0 then
JW()
sy = true
return
end
aHg(eJ, Kw)
if not eK then
sy = false
task.spawn(function()
local adH = game:GetService('ContentProvider')
local Kx = false
local adI = pcall(adH.PreloadAsync, adH, om, function(_, aHx)
if aHx ~= Enum.AssetFetchStatus.Success then Kx = true end
end)
if kG or aHu ~= oa then return end
sy, nZ = adI and not Kx, not adI or Kx
if nZ then warn('[Rez Hub] Banner atlas could not be preloaded; keeping the video/fallback.') end
end)
return
end
sy = true
end
adF()

if by and cL and cL.PostMinimized then
Kl = cL.PostMinimized:Connect(function(_, adJ)
if kG then return end
sE = adJ and 0 or nil
if not adJ and x then x.Playing = false end
end)
end
local function aHy(aHz)
if sE then
sE += math.min(aHz, 1/15)
if sE < .18 then return end
sE = nil
local kJ = by.Next(by.Key)
if kJ and kJ.Key ~= by.Key then
by = kJ
B.BannerMeta = kJ.Size
B.BannerRaw = kJ.Poster
Kp(kJ.Poster, 'rez_video_' .. kJ.Key)
end
end
if sF then
local aHA = sF
sF = nil
task.defer(adu, aHA, fz)
end
end
local function adK(aHB)
if (yQ and (yQ.Unloaded or yQ.IntroPlaying))
or not yR.Parent or not S.Parent then
if by then S.Visible = false end
if x then x.Playing = false end
ol = false
return
end
if cL and (cL.Minimized or not cL.Root or not cL.Root.Visible) then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
ol = false
return
end
local aHC = (not kE) or kE.Visible
if not aHC or not yR.Visible then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
ol = false
return
end

local gP = yR.AbsolutePosition
local aHD = yR.AbsoluteSize
local Ky = aHD.X
if Ky <= 4 then
if by then S.Visible=false end
return
end

local adL = B.ComputedBannerHeight or B.BannerHeight or aGP.AbsoluteSize.Y
local zd = B.ComputedPopoutHeight or B.PopoutHeight or 0
local adM = 0
local adN = false
if kE then
local Kz = kE.AbsolutePosition.Y
local aHE = Kz + kE.AbsoluteSize.Y
adM = math.max(0, Kz - gP.Y)
if (gP.Y + adL + 20) < Kz or (gP.Y - zd) > aHE then
adN = true
end
end
if adN then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
ol = false
return
end

if (not ol) or math.abs(Ky - adE) > 0.25 then
if by then B.ForceRecompute = true end
adE = Ky
ol = true
dZ()
if iD then iD() end
end
local ze = B.MetricsDirty == true

if not sy and not nZ then
S.Visible = false
if x then x.Playing = false end
return
end

local iJ = math.max(0, tonumber(aHB) or 0)

if not by and not B.UseOverlaySync and S.Image ~= '' then S.Visible = true end
if x and not Q.animated then

fy, nY, dl = 0, false, false
if x.Playing then x.Playing = false end
if x.Visible then x.Visible = false end
if co and co.Visible then co.Visible = false end
elseif x and x.Video ~= '' then
if B.Metrics ~= acZ then
acZ = B.Metrics
iD()
end
if not x.Playing then x.Playing = true end
local aHF, aHG = pcall(function() return x.IsLoaded end)
local adO = math.max(0, tonumber(x.TimePosition) or 0)
if math.abs(adO - kF) > 0.0001 then
nY, fy = true, 0
else
fy = fy + iJ
end
kF = adO

dl = aHF and aHG == true and nY and fy < 0.5
if co then
if co.Visible == dl then co.Visible = not dl end
if not x.Visible then x.Visible = true end
if by and not Km and not nY and fy > 3 and bK.asset then
Km = true
x.Playing, x.Video = false, ''
kF, fy = 0, 0
task.spawn(adu, by, fz, true)
elseif fy > 8 then
x.Playing, x.Visible = false, false
x.Video = ''
co.Visible = false
end
else
x.Visible = dl
end
else
dl = false
end
if Q.animated then
gN = dl and kF or gN + iJ
end
if by then
aHy(iJ)
if S.Visible then S.Visible = false end
return
end
if eJ and #eJ > 0 and not dl and not nZ then
local sJ = math.max(1, tonumber(cc.Columns or cc.Cols) or 1)
local aHH = math.max(1, tonumber(cc.Rows) or 1)
local sK = math.max(1, tonumber(cc.FramesPerPage) or sJ * aHH)
local aHI = math.max(1, tonumber(cc.TotalFrames) or #eJ * sK)
local on = math.floor(gN * math.max(1, tonumber(cc.Fps) or 24)) % aHI
local bq = B.Metrics
if not eK or not iE then
local zf = math.min(#eJ, math.floor(on / sK) + 1)
local adP = on % sK
local zg, zh = tonumber(cc.SceneWidth) or 512, tonumber(cc.SceneHeight) or 309
local adQ, adR, adS, adT = 0, 0, zg, zh
if bq and bq.mode == 'SceneSync' then
adQ, adR = bq.bgRectX * zg / bq.bgW, bq.bgRectY * zh / bq.bgH
adS, adT = bq.bgVisW * zg / bq.bgW, bq.bgVisH * zh / bq.bgH
end
local aHJ = Vector2.new((adP % sJ) * zg + adQ, math.floor(adP / sJ) * zh + adR)
local aHK = Vector2.new(adS, adT)
if zf ~= yS or P.Image ~= eJ[zf] then
yS = zf
P.Image = eJ[zf]
end
P.ScaleType = Enum.ScaleType.Stretch
P.ImageRectOffset = aHJ
P.ImageRectSize = aHK
elseif on ~= sA or ze then
sA = on
local adU = math.min(#eJ, math.floor(on / sK) + 1)
local adV = on % sK
local zi, zj = tonumber(cc.SceneWidth) or 512, tonumber(cc.SceneHeight) or 309
local adW, adX, adY, adZ = 0, 0, zi, zj
if bq and bq.mode == 'SceneSync' then
adW, adX = bq.bgRectX * zi / bq.bgW, bq.bgRectY * zj / bq.bgH
adY, adZ = bq.bgVisW * zi / bq.bgW, bq.bgVisH * zj / bq.bgH
end
local aHL = Vector2.new((adV % sJ) * zi + adW, math.floor(adV / sJ) * zj + adX)
local aHM = Vector2.new(adY, adZ)
local aHN = adi(iE, eJ, adU, aHL, aHM, 0, yT, true, ze)
yT = aHN
P.ImageTransparency = (yT > 0) and 1 or 0
yS = adU
end
elseif not dl and (#sH > 1 or #sI > 1) then
Ks = Ks + iJ
Kr = math.floor(Ks * math.max(1, aHo))
if #sH > 1 then
P.Image = sH[(Kr % #sH) + 1]
end
if #sI > 1 then
S.Image = sI[(Kr % #sI) + 1]
end
elseif not dl and gL then
ob = ob + iJ
local aea = math.max(1, gL.count or 1)
for _ = 1, aea do
local aeb = math.max(0.01, tonumber((gL.delays or {})[sz]) or 0.08)
if ob < aeb then break end
ob = ob - aeb
sz = (sz % aea) + 1
end
local aec = sz - 1
local aed = math.max(1, gL.cols or 1)
P.ImageRectOffset = Vector2.new((aec % aed) * gL.cellW, math.floor(aec / aed) * gL.cellH)
end

if nZ then
S.Visible = false
return
end

local kK = 0
if B.UseOverlaySync then
local aee = cL.PopoutOverlay
if not aee or S.Image == '' then
if S.Visible then S.Visible = false end
return
end
local biO = aee.AbsolutePosition
local aHO = (cL.ContainerAnim and cL.ContainerAnim.Visible) and cL.ContainerAnim.GroupTransparency or 0
local aHP = math.clamp(adM / math.max(24, adL * 0.55), 0, 1)
kK = 1 - ((1 - aHO) * (1 - aHP))
if kK >= 0.98 then
S.Visible = false
return
end
S.Visible = true
S.ImageTransparency = kK
end

local kL = typeof(B.AtlasPages) == 'table' and #B.AtlasPages > 0 and B.AtlasPages or nil
local eM = math.max(1, tonumber(B.AtlasCols) or 1)
local kM = math.max(1, tonumber(B.AtlasRows) or 1)
local KA = kL ~= nil
local aHQ = KA or ((eM * kM) > 1)
local aef = Q.animated and (aHQ or (not gL and not (x and x.Visible)))
local aeg = KA or B.PureAtlas == true
acY.Visible = aef and not aeg and not (x and x.Visible)
if not aef then
if B.UseOverlaySync then
local aeh = cL.PopoutOverlay.AbsolutePosition
S.Position = UDim2.fromOffset(math.floor(gP.X - aeh.X + 0.5), math.floor(gP.Y - aeh.Y - zd + 0.5))
end
return
end

if acY.Visible then
acX.Offset = Vector2.new(-1.1 + ((gN * 0.16) % 2.2), 0)
end

local aei = true
local oo = -1

if KA then
local KB = math.max(1, tonumber(B.FramesPerPage) or (eM * kM))
local aHR = math.max(1, tonumber(B.TotalFrames) or (#kL * KB))
local aej = gN
if dl then aej = kF end
ok = (math.floor(aej * math.max(1, tonumber(B.WaveFps) or 8.0)) % aHR) + 1
oo = ok - 1
aei = (oo ~= sB) or (math.abs(kK - adc) > 0.005) or ze
sB = oo
adc = kK
local KC = math.min(#kL, math.floor(oo / KB) + 1)
local aek = oo % KB
B.AtlasCol = aek % eM
B.AtlasRow = math.floor(aek / eM)
if not eK or not gM then
if KC ~= zc then
zc = KC
local zk = kL[KC]
if typeof(zk) == 'string' and zk ~= '' and S.Image ~= zk then
S.Image = zk
end
end
end
elseif (eM * kM) > 1 then
local ael = B.WaveFrames or {1, 2, 3, 4, 3, 2}
local aem = B.BlinkFrames or {5, 6, 5}
local KD = 1 / math.max(1, tonumber(B.WaveFps) or 7.0)
kI = kI + iJ
if kI >= KD then
local aen = math.floor(kI / KD)
kI = kI - aen * KD
ok = ((ok - 1 + aen) % #ael) + 1
end

local KE = ael[ok] or 1
if gO == 0 then
iI = iI + iJ
if iI >= adD then
iI = 0
gO = 1
Kv = (math.random() < 0.24) and 1 or 0
end
else
iI = iI + iJ
if iI >= 0.055 then
iI = 0
gO = gO + 1
if gO > #aem then
if Kv > 0 then
Kv = 0
gO = 1
else
gO = 0
adD = 3.2 + math.random() * 2.6
end
end
end
if gO > 0 then
KE = aem[gO] or KE
end
end

local aeo = math.max(0, KE - 1)
B.AtlasCol = aeo % eM
B.AtlasRow = math.floor(aeo / eM)
end

local W = B.Metrics
if not W then
return
end

if aeg then
local aHS = tonumber(B.StageX) or 0
if B.UseOverlaySync then
local aep = cL.PopoutOverlay.AbsolutePosition
local KF = math.floor(gP.X - aep.X + aHS + 0.5)
local KG = math.floor(gP.Y - aep.Y - zd + 0.5)
if KF ~= ada or KG ~= adb then
ada, adb = KF, KG
S.Position = UDim2.fromOffset(KF, KG)
end
end
if eK and gM and kL then
if aei then
local aHT = math.max(1, tonumber(B.FramesPerPage) or (eM * kM))
local aHU = math.max(0, oo)
local aeq = math.min(#kL, math.floor(aHU / aHT) + 1)
local aer = (B.AtlasCol or 0) * (W.fgCellW or 0)
local aes = (B.AtlasRow or 0) * (W.fgCellH or 0)
local aHV = (W.mode == 'SceneSync')
and Vector2.new(aer + (W.fgRectX or 0), aes + (W.fgRectY or 0))
or (((eM * kM) > 1 and (W.fgCellW or 0) > 0) and Vector2.new(aer, aes) or Vector2.zero)
oc = adi(gM, kL, aeq, aHV, S.ImageRectSize, kK, oc, false, ze)
S.ImageTransparency = (oc > 0) and 1 or kK
zc = oc > 0 and oc or aeq
end
else
local aet = (B.AtlasCol or 0) * (W.fgCellW or 0)
local aeu = (B.AtlasRow or 0) * (W.fgCellH or 0)
if W.mode == 'SceneSync' then
S.ImageRectOffset = Vector2.new(aet + (W.fgRectX or 0), aeu + (W.fgRectY or 0))
elseif (eM * kM) > 1 and (W.fgCellW or 0) > 0 then
S.ImageRectOffset = Vector2.new(aet, aeu)
end
end
B.MetricsDirty = false
if S.Rotation ~= 0 then
S.Rotation = 0
end
return
end
B.MetricsDirty = false


local zl = math.sin(gN * 1.15)
local aev = math.sin(gN * 1.65)
if W.mode == 'SceneSync' then
local KH = B.InpaintedBackground == true
local aew = KH and 0.009 or 0.003
local aex = KH and 0.0045 or 0.0012
local aHW = math.min(W.minBgPanX, W.maxBgPanX, W.bgW * aew)
local aHX = math.min(W.minBgPanY, W.maxBgPanY, W.bgH * aew)
P.ImageRectOffset = Vector2.new(W.bgRectX + zl * aHW, W.bgRectY + math.cos(gN * 0.85) * aHX)

local aHY = (B.AtlasCol or 0) * W.fgCellW
local aHZ = (B.AtlasRow or 0) * W.fgCellH
local aIa = math.min(W.fgRectX, math.max(0, W.fgCellW - W.fgVisW - W.fgRectX), W.fgCellW * aex)
local aIb = math.min(W.fgRectY, math.max(0, W.fgCellH - W.fgVisH - W.fgRectY), W.fgCellH * aex)
local aIc = KH and -1 or 1
S.ImageRectOffset = Vector2.new(
aHY + W.fgRectX + aIc * zl * aIa,
aHZ + W.fgRectY + aev * aIb
)
elseif (eM * kM) > 1 and W.fgCellW > 0 then
S.ImageRectOffset = Vector2.new((B.AtlasCol or 0) * W.fgCellW, (B.AtlasRow or 0) * W.fgCellH)
end

if B.UseOverlaySync then
local aey = cL.PopoutOverlay.AbsolutePosition
local aId = tonumber(B.StageX) or 0
local aIe = zl * 1.15
local aIf = aev * 1.45
S.Position = UDim2.fromOffset(
math.floor(gP.X - aey.X + aId + aIe + 0.5),
math.floor(gP.Y - aey.Y - zd + aIf + 0.5)
)
end
S.Rotation = zl * 0.25
end

local KI = aGO.RenderStepped:Connect(adK)
local KJ
if by and kE then
KJ = kE:GetPropertyChangedSignal('Visible'):Connect(function()
if not kG then adK(0) end
end)
end
local function aez()
kG = true
if by then
sF = nil
if Kl then Kl:Disconnect() end
if KJ then KJ:Disconnect() end
end
fz, oa = fz + 1, oa + 1
if KI then KI:Disconnect(); KI = nil end
JW()
if co then co:Destroy(); co = nil end
if x then
x.Playing = false
x:Destroy()
x = nil
end
end
E.AddSignal(yQ.OnUnload, aez)

return {
ApplyBannerSource = Kp,
SetAtlasPages = adF,
SetAnimated = function(aIg)
Q.animated = aIg == true
B.Animated = Q.animated
if by and Q.animated and (not x or x.Video == '') then
Kp(by.Poster, 'rez_video_' .. by.Key)
end
dZ()
end,
Destroy = aez
}
end

function sx:New(zm, aIh)
local eb = self.Library
local zn = eb and eb.CreatedWindow
local KK = self.ScrollFrame
local op = typeof(zm) == 'string' and zm or nil
local n = typeof(zm) == 'table' and zm or aIh
assert(typeof(n) == 'table', 'Banner - Missing config table')
n.Title = n.Title or ''
local aIi = n.Description ~= nil and n.Description or (n.Content or '')
local bF = nW.IsMobile
local cq = tonumber(n.AvatarSize) or (bF and 54 or 64)
local aeA = n.AvatarCorner == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(n.AvatarCorner) or 16)

local fC = n.Banner ~= nil and n.Banner or n.Image
local Z = typeof(n.PopoutAtlas) == 'table' and n.PopoutAtlas or nil
local KL = (Z and Z.Image) or (not n.LoopScene and n.Animated ~= false and E.FindCompanionAtlasPath(n.PopoutImage or fC or '')) or nil
local kN = (Z and Z.Image) or n.PopoutImage or KL or (n.Popout == true and (E.FindCompanionCutoutPath(fC or '') or fC) or nil)
local gQ = (typeof(kN) == 'string' and kN ~= '') or n.Popout == true

local aeB = (n.BannerHeight == 'Auto') or (gQ and n.BannerHeight == nil)
local KM = tonumber(n.BannerHeight) or (gQ and (bF and 140 or 206) or (bF and 96 or 124))
local dn = math.max(0, KM)
local eN = (dn > 0 or aeB) and not n.HideBanner
local iK = n.Avatar ~= nil or n.AvatarFallback ~= nil or n.AvatarFallbackIcon ~= nil

local aIj = gQ and (n.PopoutHeight == nil or n.PopoutHeight == 'Auto')
local oq = gQ and (tonumber(n.PopoutHeight) or (bF and 26 or 42)) or 0



local aeC = 0
if self.Container then
for _, aIk in ipairs(self.Container:GetChildren()) do
if aIk:IsA('GuiObject') then
aeC += 1
end
end
end
local iL = gQ
and (n.PopoutOverlapHeader ~= false)
and not (Z and Z.HeaderOnly == true)
and (self.Container == KK)
and (aeC == 0)
and (zn ~= nil and zn.PopoutOverlay ~= nil)

if n.LoopScene then
iL = false
end
local kO = (gQ and not iL) and oq or 0

local iM = t('Frame', {
Name = op or 'BannerCardRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})

local fD = t('TextButton', {
Name = 'BannerCard',
Position = UDim2.fromOffset(0, kO),
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 0.86,
AutoButtonColor = false,
Text = '',
ClipsDescendants = true,
ZIndex = 2,
Parent = iM,
ThemeTag = {BackgroundColor3 = 'Element'}
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}),
t('UICorner', {CornerRadius = UDim.new(0, 12)}),
t('UIStroke', {Transparency = 0.42, ThemeTag = {Color = 'InElementBorder'}})
})

local function KN()
if iM.Parent and fD.Parent then
iM.Size = UDim2.new(1, 0, 0, fD.AbsoluteSize.Y + kO)
end
end
E.AddSignal(fD:GetPropertyChangedSignal('AbsoluteSize'), KN)
task.defer(KN)

local iN = t('Frame', {
Name = 'BannerHeader',
Size = UDim2.new(1, 0, 0, eN and dn or (iK and (cq + 12) or 0)),
BackgroundColor3 = Color3.fromRGB(16, 20, 32),
BackgroundTransparency = 0,
ClipsDescendants = true,
Visible = eN or iK,
LayoutOrder = 1,
ZIndex = 2,
Parent = fD
})

local aeD = t('ImageLabel', {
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
Parent = iN
})

local aeE = t('UIGradient', {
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

local sL = t('ImageLabel', {
Name = 'BannerImage',
Size = UDim2.new(1, 0, 0, dn),
BackgroundColor3 = Color3.fromRGB(22, 26, 40),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = eN,
ZIndex = 2,
Parent = iN
}, {aeE})


t('Frame', {
Name = 'BannerBottomScrim',
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, 42),
BackgroundColor3 = Color3.fromRGB(14, 18, 28),
BackgroundTransparency = 0,
Active = false,
Selectable = false,
Visible = eN,
ZIndex = 3,
Parent = iN
}, {
t('UIGradient', {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(1, 0.45)
})
})
})

local aeF = t('UIGradient', {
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

local eO = t('ImageLabel', {
Name = 'PopoutCharacterLayer',
Position = UDim2.fromOffset(0, 0),
Size = UDim2.new(1, 0, 0, dn + oq),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 8,
Parent = iL and zn.PopoutOverlay or iM
}, {aeF})

local gR
local KO = Z ~= nil or (typeof(KL) == 'string' and KL ~= '')
local aeG = (n.Animated ~= nil) and (n.Animated == true) or (gQ or KO)
local ae = {
AutoBannerHeight = aeB,
AutoPopoutHeight = aIj,
FixedBannerHeight = n.FixedBannerHeight == true,
IsLoopScene = n.LoopScene ~= nil,
BannerMeta = n.LoopScene and n.LoopScene.Size,
BannerAspect = n.BannerAspect,
PopoutRatio = n.PopoutRatio,
PopoutHeight = oq,
BannerHeight = dn,
BannerRaw = fC or '',
BackgroundFallback = n.BackgroundFallback,
PopoutRaw = kN or '',
PopoutMode = n.PopoutMode or ((fC and fC ~= '' and kN ~= fC) and 'SceneSync' or 'Standalone'),
Side = n.PopoutSide or 'Right',
FocusX = n.PopoutFocusX or 0.5,
FocusY = n.PopoutFocusY or 0.0,
UseOverlaySync = iL,
Animated = aeG,
InpaintedBackground = n.InpaintedBackground == true,
ScrollFrame = KK,
HeaderWrap = iN,
AmbientImage = aeD,
StageMaskGrad = aeE,
PopMaskGrad = aeF,
StageX = 0,
AtlasCols = Z and (tonumber(Z.Columns or Z.Cols) or 2) or (KO and 2 or 1),
AtlasRows = Z and (tonumber(Z.Rows) or 3) or (KO and 3 or 1),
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
OnMetricsUpdated = function(aIl, aIm, aIn)
dn = aIl
oq = aIm
if n.LoopScene or (not iL and gQ) then
kO = n.LoopScene and math.max(0, oq - (aIn or 0)) or oq
fD.Position = UDim2.fromOffset(0, kO)
KN()
end
if gR and eN then
gR.Position = UDim2.fromOffset(14, kO + math.max(8, dn - math.floor(cq / 2)))
end
end
}
local kP = E.BindSmartPopoutLayout(fD, sL, eO, ae)
local ot = aGN({
library = eb,
window = zn,
scrollFrame = KK,
cardFrame = fD,
headerWrap = iN,
bannerImg = sL,
popoutImg = eO,
ambientImg = aeD,
popoutState = ae,
recomputePopout = kP,
animated = aeG,
loopScene = n.LoopScene,
bannerAtlas = n.BannerAtlas,
bannerFrames = n.BannerFrames,
popoutFrames = n.PopoutFrames,
bannerCacheKey = n.BannerCacheKey or op or 'rez_banner',
backgroundFallback = n.BackgroundFallback,
frameFps = n.FrameFps
})

local aIo = eN and math.max(8, dn - math.floor(cq / 2)) or 10
gR = t('Frame', {
Name = 'BannerAvatarWrap',
Position = UDim2.fromOffset(14, (eN and kO or 0) + aIo),
Size = UDim2.fromOffset(cq, cq),
BackgroundColor3 = n.AccentColor or Color3.fromRGB(88, 101, 242),
Visible = iK,
ZIndex = 7,
Parent = iM
}, {
t('UICorner', {CornerRadius = aeA}),
t('UIStroke', {Thickness = 3, ThemeTag = {Color = 'Element'}})
})

local KP = t('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(n.AvatarFallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = math.max(14, math.floor(cq * 0.38)),
Visible = typeof(n.AvatarFallback) == 'string' and n.AvatarFallback ~= '',
ZIndex = 7,
Parent = gR
})
if n.AvatarFallbackIcon then
local aeH = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(cq * 0.54), math.floor(cq * 0.54)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ZIndex = 7,
Parent = gR
})
eb.Utilities.Icons:SetIcon(aeH, n.AvatarFallbackIcon)
KP = aeH
end

local KQ = t('ImageLabel', {
Name = 'BannerAvatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 8,
Parent = gR
}, {t('UICorner', {CornerRadius = aeA})})

local aeI = math.floor(cq * 1.28 + 0.5)
local KR = t('ImageLabel', {
Name = 'BannerDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(aeI, aeI),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 9,
Parent = gR
})

local sM = t('Frame', {
Name = 'BannerBody',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 2,
ZIndex = 4,
Parent = fD
}, {
t('UIPadding', {
PaddingTop = UDim.new(0, 8),
PaddingBottom = UDim.new(0, 12),
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 14)
}),
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10)})
})

local aeJ = t('UIPadding', {
PaddingLeft = UDim.new(0, iK and (cq + 12) or 0)
})
local KS = t('UISizeConstraint', {
MinSize = Vector2.new(0, (iK and eN) and (math.ceil(cq / 2) + 2) or 0)
})
local zo, zp = n.Title, aIi
local ou = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zo),
TextSize = bF and 15 or 17,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = 1,
ThemeTag = {TextColor3 = 'Text'}
}), bF and 15 or 17, {minCap = 12, maxCap = 24})
E.BindLocale(ou, 'Text', function()
return E.TranslateRaw(zo)
end)
if n.Verified then
E.SetVerifiedBadge(ou, true, bF and 14 or 16)
end

local sN = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zp),
TextSize = bF and 12 or 13,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
Visible = zp ~= '',
LayoutOrder = 2,
ThemeTag = {TextColor3 = 'SubText'}
}), bF and 12 or 13, {minCap = 10, maxCap = 20})
E.BindLocale(sN, 'Text', function()
return E.TranslateRaw(zp)
end)

t('Frame', {
Name = 'BannerTitleBlock',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
Parent = sM
}, {
aeJ,
KS,
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}),
ou,
sN
})

local KT = E.CreateStatusBarsController(sM, 2)
if typeof(n.Bars) == 'table' then
KT:SetBars(n.Bars)
end

local sO = t('Frame', {
Name = 'BannerStatsRow',
Size = UDim2.new(1, 0, 0, 32),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 3,
Parent = sM
}, {
t('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 8)
})
})

local zq = t('Frame', {
Name = 'BannerActionsRow',
Size = UDim2.new(1, 0, 0, bF and 52 or 56),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 4,
ZIndex = 5,
Parent = sM
})

local iO = t('TextButton', {
Name = 'BannerCTA',
Size = UDim2.new(1, 0, 0, bF and 34 or 38),
BackgroundColor3 = n.ButtonColor or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
AutoButtonColor = false,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = n.ButtonText and E.TranslateRaw(n.ButtonText) or '',
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bF and 12 or 13,
Visible = typeof(n.ButtonText) == 'string' and n.ButtonText ~= '',
LayoutOrder = 5,
ZIndex = 4,
Parent = sM
}, {t('UICorner', {CornerRadius = UDim.new(0, 8)})})

if fC and fC ~= '' then
ot.ApplyBannerSource(fC, n.BannerCacheKey)
end
if kN and kN ~= '' then
E.ApplyImageSource(eO, kN, n.PopoutCacheKey, nil, function()
if not iL then
eO.Visible = true
end
kP()
end)
task.defer(kP)
end
if n.Avatar and n.Avatar ~= '' then
E.ApplyImageSource(KQ, n.Avatar, n.AvatarCacheKey, KP)
end
if n.Decoration and n.Decoration ~= '' then
E.ApplyImageSource(KR, n.Decoration, n.DecorationCacheKey)
end

local aL = {
Type = 'Banner',
Instance = iM,
Frame = fD,
Root = iM,
BannerImage = sL,
PopoutImage = eO,
AvatarImage = KQ,
DecorationImage = KR,
TitleLabel = ou,
DescLabel = sN,
StatsRow = sO,
BarsController = KT,
Button = iO
}

function aL:SetAnimated(aIp)
ot.SetAnimated(aIp)
end

function aL:SetPopoutAtlas(aIq, br)
br = typeof(br) == 'table' and br or {}
ae.AtlasCols = tonumber(br.Columns or br.Cols) or 2
ae.AtlasRows = tonumber(br.Rows) or 3
ae.WaveFrames = br.WaveFrames
ae.BlinkFrames = br.BlinkFrames
ae.WaveFps = br.Fps or br.WaveFps
ae.AtlasPages = br.Pages
ae.FramesPerPage = tonumber(br.FramesPerPage)
ae.TotalFrames = tonumber(br.TotalFrames)
ae.AtlasSceneWidth = tonumber(br.SceneWidth)
ae.AtlasSceneHeight = tonumber(br.SceneHeight)
ae.AtlasHeaderOnly = br.HeaderOnly == true
ae.PureAtlas = br.PureAtlas == true or (typeof(br.Pages) == 'table' and #br.Pages > 0)
ae.Animated = true
ot.SetAtlasPages()
aL:SetPopoutImage(aIq, br.CacheKey)
end

function aL:SetTitle(aIr)
zo = aIr or ''
ou.Text = E.TranslateRaw(zo)
end

function aL:SetDesc(aeK)
local KU = aeK == nil and '' or tostring(aeK)
zp = KU
sN.Visible = KU ~= ''
sN.Text = E.TranslateRaw(KU)
end
aL.SetContent = aL.SetDesc

function aL:SetVerified(aIs)
E.SetVerifiedBadge(ou, aIs, bF and 14 or 16)
end

function aL:SetBars(aIt)
KT:SetBars(aIt)
end

function aL:SetPopoutImage(aeL, aIu)
ae.PopoutRaw = tostring(aeL or '')
E.ApplyImageSource(eO, aeL, aIu or n.PopoutCacheKey, nil, function()
if not iL then
eO.Visible = true
end
kP()
end)
kP()
end

function aL:SetBanner(aeM, aIv)
ae.BannerRaw = tostring(aeM or '')
if not eN then
eN = true
dn = KM > 0 and KM or (bF and 96 or 124)
ae.BannerHeight = dn
sL.Size = UDim2.new(1, 0, 0, dn)
sL.Visible = true
iN.Visible = true
iN.Size = UDim2.new(1, 0, 0, dn)
gR.Position = UDim2.fromOffset(14, kO + math.max(8, dn - math.floor(cq / 2)))
if iK then
KS.MinSize = Vector2.new(0, math.ceil(cq / 2) + 2)
end
end
ot.ApplyBannerSource(aeM, aIv or n.BannerCacheKey)
kP()
end

function aL:SetAvatar(KV, aIw)
if not iK and KV and KV ~= '' then
iK = true
gR.Visible = true
iN.Visible = true
aeJ.PaddingLeft = UDim.new(0, cq + 12)
if eN then
KS.MinSize = Vector2.new(0, math.ceil(cq / 2) + 2)
end
end
E.ApplyImageSource(KQ, KV, aIw or n.AvatarCacheKey, KP)
end

function aL:SetDecoration(aIx, aIy)
E.ApplyImageSource(KR, aIx, aIy or n.DecorationCacheKey)
end

function aL:SetButtonText(aeN)
local aeO = aeN == nil and '' or tostring(aeN)
iO.Visible = aeO ~= ''
iO.Text = E.TranslateRaw(aeO)
end

function aL:SetStats(zr)
for _, aeP in next, sO:GetChildren() do
if aeP:IsA('Frame') then
aeP:Destroy()
end
end
if typeof(zr) ~= 'table' or #zr == 0 then
sO.Visible = false
return
end
sO.Visible = true
local KW = #zr
local aIz = math.ceil(8 * (KW - 1) / KW)
for aIA, ov in next, zr do
local aIB = typeof(ov) == 'table' and tostring(ov.Text or '') or tostring(ov)
local aIC = (typeof(ov) == 'table' and typeof(ov.Color) == 'Color3') and ov.Color or Color3.fromRGB(35, 165, 90)
local aID = t('Frame', {
Size = UDim2.new(1 / KW, -aIz, 1, 0),
BackgroundTransparency = 0.85,
LayoutOrder = aIA,
Parent = sO,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = aIC
}, {t('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
E.BindFont(t('TextLabel', {
Position = UDim2.fromOffset(24, 0),
Size = UDim2.new(1, -30, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(aIB),
TextSize = bF and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = aID,
ThemeTag = {TextColor3 = 'Text'}
}), bF and 11 or 12, {minCap = 9, maxCap = 18})
end
end

local aeQ = 0
function aL:SetActions(zs)
for _, aeR in next, zq:GetChildren() do
if aeR:IsA('GuiObject') then
aeR:Destroy()
end
end
if typeof(zs) ~= 'table' or #zs == 0 then
zq.Visible = false
return
end
zq.Visible = true
local zt = #zs
local aeS = 8
for KX, ec in ipairs(zs) do
local aeT = 1 / zt
local aIE = -math.floor((aeS * (zt - 1)) / zt)
local aIF = (KX - 1) * aeT
local aIG = (KX - 1) * (aeS / zt)
local kQ = t('TextButton', {
Name = 'BannerAction_' .. tostring(ec.Key or ec.LocaleKey or KX),
Position = UDim2.new(aIF, math.floor(aIG + 0.5), 0, 0),
Size = UDim2.new(aeT, aIE, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
ZIndex = 5,
Parent = zq
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})
local aIH = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 8),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kQ
})
if eb and eb.Utilities and eb.Utilities.Icons and ec.Icon then
pcall(function() eb.Utilities.Icons:SetIcon(aIH, ec.Icon) end)
end
local aII = ec.LocaleKey and E.Translate(ec.LocaleKey) or E.TranslateRaw(tostring(ec.Title or ec.Label or ''))
local aIJ = E.BindFont(t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -6),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = aII,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = bF and 10 or 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kQ
}), bF and 10 or 11, {minCap = 9, maxCap = 15})
if ec.LocaleKey then
E.BindLocale(aIJ, 'Text', ec.LocaleKey)
end
E.AddSignal(kQ.MouseEnter, function()
nX:Create(kQ, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kQ.MouseLeave, function()
nX:Create(kQ, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kQ.MouseButton1Click, function()
aeQ = tick()
if typeof(ec.Callback) == 'function' then
eb:SafeCallback(ec.Callback)
end
end)
end
end

function aL:MountAtlas(aIK, aeU, aIL)
local bz = typeof(aeU) == 'table' and aeU or {}
gQ = true
ae.AtlasCols = tonumber(bz.Columns or bz.Cols) or 2
ae.AtlasRows = tonumber(bz.Rows) or 12
ae.WaveFrames = bz.WaveFrames
ae.BlinkFrames = bz.BlinkFrames
ae.WaveFps = bz.Fps or bz.WaveFps or 24
ae.AtlasPages = bz.Pages
ae.FramesPerPage = tonumber(bz.FramesPerPage)
ae.TotalFrames = tonumber(bz.TotalFrames)
ae.AtlasSceneWidth = tonumber(bz.SceneWidth) or 512
ae.AtlasSceneHeight = tonumber(bz.SceneHeight) or 309
ae.AtlasHeaderOnly = bz.HeaderOnly == true
ae.PureAtlas = (bz.PureAtlas == true) or (typeof(bz.Pages) == 'table' and #bz.Pages > 0)
ae.PopoutRaw = tostring(aIL or (typeof(bz.Pages) == 'table' and bz.Pages[1]) or '')
ae.PopoutMode = 'SceneSync'
ae.Animated = true
if not iL then
eO.Visible = true
end
ot.SetAtlasPages(aIK)
kP()
if ae.PopoutRaw ~= '' then
aL:SetPopoutImage(ae.PopoutRaw, bz.CacheKey)
end
end

if typeof(n.Stats) == 'table' then
aL:SetStats(n.Stats)
end
if typeof(n.Actions) == 'table' then
aL:SetActions(n.Actions)
end

local aeV = 0
local function aeW()
if typeof(n.Callback) == 'function' then
eb:SafeCallback(n.Callback)
end
end
E.AddSignal(iO.MouseEnter, function()
nX:Create(iO, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play()
end)
E.AddSignal(iO.MouseLeave, function()
nX:Create(iO, TweenInfo.new(0.15), {BackgroundTransparency = 0.08}):Play()
end)
E.AddSignal(iO.MouseButton1Click, function()
aeV = tick()
aeW()
end)
if typeof(n.Callback) == 'function' and n.Clickable ~= false then
E.AddSignal(fD.MouseButton1Click, function()
if (tick() - aeV > 0.1) and (tick() - aeQ > 0.1) then
aeW()
end
end)
end

function aL:Destroy()
ot.Destroy()
if eO and eO.Parent then
eO:Destroy()
end
iM:Destroy()
if op then
eb.Options[op] = nil
end
end

if op then
eb.Options[op] = aL
end
return aL
end




local KY = {}
KY.__type = 'ServerCard'

function KY:New(KZ, aIM)
local sP, cr
if typeof(KZ) == 'table' then
cr = KZ
else
sP = KZ
cr = aIM
end
cr = cr or {}
local kR = self.Library

local aeX = nW and nW.IsMobile
local aIN = (nW and nW.Card and nW.Card.Radius) or 10

local La = t('Frame', {
Name = 'RezServerCardHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = self.Container
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder})
})

local Lb = t('Frame', {
Name = 'RezServerCard',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {
BackgroundColor3 = 'Element',
BackgroundTransparency = 'ElementTransparency'
},
Parent = La
}, {
t('UICorner', {CornerRadius = UDim.new(0, aIN)}),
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

local aeY = t('Frame', {
LayoutOrder = 1,
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
Parent = Lb
})

local zu = 42
local aIO = t('Frame', {
Size = UDim2.fromOffset(zu, zu),
Position = UDim2.fromOffset(0, 1),
BackgroundColor3 = Color3.fromRGB(24, 28, 38),
ClipsDescendants = true,
Parent = aeY
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(70, 78, 96), Transparency = 0.5, Thickness = 1})
})

local aIP = (typeof(cr.Icon) == 'string' and cr.Icon ~= '') and cr.Icon
or string.format('rbxthumb://type=GameIcon&id=%d&w=150&h=150', tonumber(game and game.GameId) or 0)
local aIQ = t('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = aIP,
ScaleType = Enum.ScaleType.Crop,
Parent = aIO
})

local aeZ = t('Frame', {
Position = UDim2.fromOffset(zu + 12, 2),
Size = UDim2.new(1, -(zu + 12), 1, -2),
BackgroundTransparency = 1,
Parent = aeY
})

local afa = t('TextLabel', {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
Text = tostring(cr.Title or 'Server'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
TextSize = aeX and 14 or 15,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'Text'},
Parent = aeZ
})

local afb = t('TextLabel', {
Position = UDim2.fromOffset(0, 21),
Size = UDim2.new(1, 0, 0, 16),
BackgroundTransparency = 1,
Text = tostring(cr.Subtitle or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular),
TextSize = 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'SubText'},
Parent = aeZ
})

local aIR = t('Frame', {
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, aeX and 54 or 58),
BackgroundTransparency = 1,
Parent = Lb
})

local afc = cr.Buttons or {
{Key = 'Rejoin', LocaleKey = 'ServerRejoin', Label = E.Translate('ServerRejoin'), Icon = 'refresh-cw', Callback = cr.OnRejoin},
{Key = 'Hop', LocaleKey = 'ServerHop', Label = E.Translate('ServerHop'), Icon = 'shuffle', Callback = cr.OnHop},
{Key = 'Lowest', LocaleKey = 'ServerLowest', Label = E.Translate('ServerLowest'), Icon = 'users', Callback = cr.OnLowest},
{Key = 'JobId', LocaleKey = 'ServerJobId', Label = E.Translate('ServerJobId'), Icon = 'copy', Callback = cr.OnCopyJobId},
}
local zv = math.max(1, #afc)
local afd = 8

local Lc = {}
for zw, gS in ipairs(afc) do
local afe = 1 / zv
local aIS = -math.floor((afd * (zv - 1)) / zv)
local aIT = (zw - 1) * afe
local aIU = (zw - 1) * (afd / zv)
local kS = t('TextButton', {
Name = 'Action_' .. tostring(gS.Key or zw),
Position = UDim2.new(aIT, math.floor(aIU + 0.5), 0, 0),
Size = UDim2.new(afe, aIS, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
Parent = aIR
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})

local aIV = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 9),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kS
})
if kR and kR.Utilities and kR.Utilities.Icons and gS.Icon then
pcall(function() kR.Utilities.Icons:SetIcon(aIV, gS.Icon) end)
end

local aff = t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -7),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = tostring(gS.Label or gS.Key or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kS
})
if gS.LocaleKey then
E.BindLocale(aff, 'Text', gS.LocaleKey)
end
Lc[zw] = aff

E.AddSignal(kS.MouseEnter, function()
nX:Create(kS, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kS.MouseLeave, function()
nX:Create(kS, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kS.MouseButton1Click, function()
if typeof(gS.Callback) == 'function' then
kR:SafeCallback(gS.Callback)
end
end)
end

local afg = t('TextLabel', {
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
Parent = Lb
})

local afh = {
Instance = La,
Type = 'ServerCard',
SetTitle = function(_, aIW) afa.Text = tostring(aIW or '') end,
SetSubtitle = function(_, aIX) afb.Text = tostring(aIX or '') end,
SetFooter = function(_, aIY) afg.Text = tostring(aIY or '') end,
SetIcon = function(_, aIZ) aIQ.Image = tostring(aIZ or '') end,
SetButtonLabel = function(_, afi, aJa)
if Lc[afi] then
Lc[afi].Text = tostring(aJa or '')
end
end,
SetStatus = function(_, afj, afk, afl)
if afj ~= nil then afa.Text = tostring(afj) end
if afk ~= nil then afb.Text = tostring(afk) end
if afl ~= nil then afg.Text = tostring(afl) end
end,
Destroy = function()
La:Destroy()
if sP then
kR.Options[sP] = nil
end
end
}
if sP then
kR.Options[sP] = afh
end
return afh
end

kD[#kD + 1] = sx
kD[#kD + 1] = KY
return kD
end)()
end,




[14] = function()
local biP, aJb, Ld = g(14)
return (function(...)
local Le = aJb.Parent.Parent
local eP, bO = Ld(Le.Modules.Creator), Ld(Le.Modules.Layout)
local aM, aJc, sQ = eP.New, Le.Components, {}
sQ.__index = sQ
sQ.__type = 'Button'

function sQ:New(zx, aJd)
local Lf = typeof(zx) == 'string' and zx or nil
local I = typeof(zx) == 'table' and zx or aJd
assert(typeof(I) == 'table' and I.Title, 'Button - Missing Title')
I.Callback = I.Callback or function() end
local ac = Ld(aJc.Element)(I.Title, I.Description, self.Container, true, {Icon = I.Icon})
local afm = nil
if I.RightIcon ~= false then
afm = (aM('ImageLabel', {
Size = UDim2.fromOffset(bO.Card.IconSize, bO.Card.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bO.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 1,
Parent = ac.Frame,
ThemeTag = {ImageColor3 = 'Text'}
}))
self.Library.Utilities.Icons:SetIcon(afm, typeof(I.RightIcon) == 'string' and I.RightIcon or 'chevron-right')
end

if I.Verified then
eP.SetVerifiedBadge(ac.TitleLabel, true, bO.IsMobile and 13 or 15)
end
function ac:SetVerified(aJe)
eP.SetVerifiedBadge(ac.TitleLabel, aJe, bO.IsMobile and 13 or 15)
end

local sR = I.Avatar ~= nil and I.Avatar or I.Image
local aJf = sR ~= nil or I.Decoration ~= nil or I.Fallback ~= nil or I.FallbackIcon ~= nil or I.PlatformIcon ~= nil or I.Status ~= nil or I.StatusColor ~= nil or I.ShowAvatar == true
local kT = tonumber(I.AvatarSize) or (bO.IsMobile and 34 or 40)
local afn = I.AvatarCorner == 'Circle' and UDim.new(1, 0) or (typeof(I.AvatarCorner) == 'number' and UDim.new(0, I.AvatarCorner) or UDim.new(1, 0))
local gT, zy, afo, afp, fE, ow, afq

local function ox()
if gT then
return
end
local Lg = bO.Card.LeftInset
local afr = kT + 12
ac.LabelHolder.Position = UDim2.fromOffset(Lg + afr, 0)
ac.LabelHolder.Size = UDim2.new(1, -(Lg + afr + bO.Card.DefaultLabelRightReserve), 0, 0)
aM('UISizeConstraint', {
MinSize = Vector2.new(0, kT + (bO.IsMobile and 14 or 18)),
Parent = ac.Frame
})
gT = aM('Frame', {
Name = 'AvatarWrap',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, Lg, 0.5, 0),
Size = UDim2.fromOffset(kT, kT),
BackgroundColor3 = I.AccentColor or I.Color or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
ZIndex = 2,
Parent = ac.Frame
}, {
aM('UICorner', {CornerRadius = afn}),
aM('UIStroke', {Thickness = 1.4, Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}})
})
if I.FallbackIcon then
zy = aM('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(kT * 0.56), math.floor(kT * 0.56)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 2,
Parent = gT
})
self.Library.Utilities.Icons:SetIcon(zy, I.FallbackIcon)
else
zy = aM('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(I.Fallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bO.IsMobile and 13 or 15,
ZIndex = 2,
Parent = gT
})
end
afo = aM('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 3,
Parent = gT
}, {aM('UICorner', {CornerRadius = afn})})
local afs = math.floor(kT * 1.28 + 0.5)
afp = aM('ImageLabel', {
Name = 'AvatarDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(afs, afs),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 5,
Parent = gT
})
if I.PlatformIcon then
local zz = bO.IsMobile and 13 or 15
afq = aM('Frame', {
Name = 'PlatformBadge',
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, -2, 1, 2),
Size = UDim2.fromOffset(zz, zz),
BackgroundColor3 = Color3.fromRGB(18, 20, 28),
ZIndex = 6,
Parent = gT
}, {
aM('UICorner', {CornerRadius = UDim.new(1, 0)}),
aM('UIStroke', {Thickness = 1.5, ThemeTag = {Color = 'Element'}})
})
local aJg = aM('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(zz - 4, zz - 4),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 7,
Parent = afq
})
self.Library.Utilities.Icons:SetIcon(aJg, I.PlatformIcon)
end
end

function ac:SetAvatar(aJh, aJi)
ox()
eP.ApplyImageSource(afo, aJh, aJi or I.AvatarCacheKey, zy)
end

function ac:SetDecoration(aJj, aJk)
ox()
eP.ApplyImageSource(afp, aJj, aJk or I.DecorationCacheKey)
end

function ac:SetStatusColor(zA)
ox()
if not fE then
fE = aM('Frame', {
Name = 'StatusDot',
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 1, 1, 1),
Size = UDim2.fromOffset(bO.IsMobile and 10 or 11, bO.IsMobile and 10 or 11),
BackgroundColor3 = typeof(zA) == 'Color3' and zA or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = gT
}, {
aM('UICorner', {CornerRadius = UDim.new(1, 0)}),
aM('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
if typeof(zA) == 'Color3' then
fE.BackgroundTransparency = 0
fE.BackgroundColor3 = zA
fE.Visible = true
if ow then
ow.Visible = false
end
else
fE.Visible = false
end
end

function ac:SetStatus(Lh)
if typeof(Lh) == 'Color3' then
ac:SetStatusColor(Lh)
return
end
ox()
local aft, afu = eP.ResolveStatusInfo(Lh)
if not aft then
if fE then
fE.Visible = false
end
return
end
ac:SetStatusColor(aft)
if afu then
local afv = eP.GetCustomIconAsset(afu)
if afv then
if not ow then
local afw = bO.IsMobile and 12 or 13
ow = aM('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(afw, afw),
BackgroundTransparency = 1,
ZIndex = 7,
Parent = fE
})
end
ow.Image = afv
ow.Visible = true
fE.BackgroundTransparency = 1
end
end
end

function ac:SetAccentColor(afx)
ox()
if typeof(afx) == 'Color3' then
gT.BackgroundColor3 = afx
end
end

if aJf then
ox()
if sR and sR ~= '' then
ac:SetAvatar(sR)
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
local zB = tonumber(I.PopoutHeight) or (bO.IsMobile and 18 or 24)
local zC = aM('Frame', {
Name = 'ButtonPopoutWrap',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
ac.Frame.Parent = zC
ac.Frame.Position = UDim2.fromOffset(0, zB)
local afy = aM('ImageLabel', {
Name = 'PopoutCharacter',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = zC
})
eP.AddSignal(ac.Frame:GetPropertyChangedSignal('AbsoluteSize'), function()
zC.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zB)
end)
task.defer(function()
zC.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zB)
end)
local Li = I.PopoutImage or sR or ''
local afz = eP.BindSmartPopoutLayout(ac.Frame, nil, afy, {
PopoutHeight = zB,
PopoutRaw = Li,
PopoutMode = 'Standalone',
Side = I.PopoutSide or 'Right'
})
if Li ~= '' then
eP.ApplyImageSource(afy, Li, I.PopoutCacheKey, nil, afz)
task.defer(afz)
end
end

function ac:Lock(biQ)
if self.Locked then
return
end
self.Locked = true
if self.DescLabel then
self.DescLabel.Visible = false
end
if not self.LockOverlay then
local afA = bO.IsMobile and 16 or 20
self.LockOverlay = aM('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = ac.Frame
}, {aM('UICorner', {CornerRadius = UDim.new(0, bO.Card.Radius)})})
self.LockIcon = aM('ImageLabel', {
Size = UDim2.fromOffset(afA, afA),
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
eP.AddSignal(ac.Frame.MouseButton1Click, function()
if ac.Locked then
return
end
if typeof(I.Callback) == 'function' then
self.Library:SafeCallback(I.Callback, I.Value)
end
end)
if Lf then
self.Library.Options[Lf] = ac
local aJl = ac.Destroy
function ac:Destroy()
aJl(self)
self.Library.Options[Lf] = nil
end
end
ac.Instance = ac
return ac
end
return sQ
end)()
end,




[15] = function()
local biR, aJm, sS = g(15)
return (function(...)
local aJn = game:GetService'Players'
local afB = game:GetService'UserInputService'
local aJo = aJn.LocalPlayer
local zD, Lj = aJo:GetMouse(), aJm.Parent.Parent
local dp, zE = sS(Lj.Modules.Creator), sS(Lj.Modules.Layout)
local ad, Lk, sT = dp.New, Lj.Components, {}
sT.__index = sT
sT.__type = 'Colorpicker'

function sT:New(afC, bf)
local oy = self.Library
assert(bf.Title, 'Colorpicker - Missing Title')
assert(bf.Default, 'AddColorPicker: Missing default value.')
local A = {
Value = bf.Default or bf.Value,
Transparency = bf.Transparency or 0,
UpdateOnChange = bf.UpdateOnChange or bf.UpdateWhileSliding or false,
Type = 'Colorpicker',
Title = type(bf.Title) == 'string' and bf.Title or dp.Translate('ColorpickerTitle'),
Callback = bf.Callback or function(biS) end
}

function A:SetHSVFromRGB(aJp)
local aJq, aJr, aJs = Color3.toHSV(aJp)
A.Hue = aJq
A.Sat = aJr
A.Vib = aJs
end
A:SetHSVFromRGB(A.Value)
local kU = sS(Lk.Element)(bf.Title, bf.Description, self.Container, true, {LabelRightReserve = zE.Card.SwatchLabelRightReserve})
A.SetTitle = kU.SetTitle
A.SetDesc = kU.SetDesc
local Ll = (ad('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = A.Value, Parent = kU.Frame}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local afD = zE.IsMobile and 20 or 26
ad('ImageLabel', {
Size = UDim2.fromOffset(afD, afD),
Position = UDim2.new(1, -zE.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
Parent = kU.Frame,
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40)
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), Ll})

local function aJt()
local cM, av = sS(Lk.Dialog):Create(), zE.IsMobile
cM.Title.Text = A.Title
cM.Root.Size = UDim2.fromOffset(av and 316 or 430, av and 244 or 330)
local dq, ed, ee, iP, aJu, aJv, aJw, aJx = A.Hue, A.Sat, A.Vib, A.Transparency, A.Hue, A.Sat, A.Vib, A.Transparency
local dr = av and 36 or 55
local aJy, aJz = av and 126 or 180, av and 114 or 160
local Lm = av and 12 or 20
local afE, Ln, afF = av and 156 or 220, av and 61 or 88, av and 18 or 24
local afG, afH = av and 138 or 190, av and 10 or 12
local aJA, aJB = av and 146 or 210, av and 162 or 230
local aJC, afI = av and 66 or 90, av and 22 or 32
local iQ = av and 28 or 40
local sU = av and (bf.Transparency and 180 or 166) or (bf.Transparency and 260 or 240)
local sV = av and (bf.Transparency and 252 or 238) or (bf.Transparency and 360 or 340)

local function sW()
local oz = sS(Lk.Textbox)()
oz.Frame.Parent = cM.Root
oz.Frame.Size = UDim2.new(0, aJC, 0, afI)
if av then
oz.Input.TextSize = 11
oz.Container.Position = UDim2.new(0, 6, 0, 0)
oz.Container.Size = UDim2.new(1, -12, 1, 0)
end
return oz
end

local function sX(aJD, aJE)
return (ad('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aJD,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = av and 11 or 13,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, 0, 0, afI),
Position = aJE,
BackgroundTransparency = 1,
Parent = cM.Root,
ThemeTag = {TextColor3 = 'Text'}
}))
end

local function oA()
local Lo = Color3.fromHSV(dq, ed, ee)
return {
R = math.floor(Lo.R * 255),
G = math.floor(Lo.G * 255),
B = math.floor(Lo.B * 255)
}
end
local afJ = (ad('ImageLabel', {
Size = UDim2.new(0, av and 14 or 18, 0, av and 14 or 18),
ScaleType = Enum.ScaleType.Fit,
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Image = 'http://www.roblox.com/asset/?id=4805639000'
}))
local oB, aJF = (ad('ImageLabel', {
Size = UDim2.fromOffset(aJy, aJz),
Position = UDim2.fromOffset(Lm, dr),
Image = 'rbxassetid://4155801252',
BackgroundColor3 = A.Value,
BackgroundTransparency = 0,
Parent = cM.Root
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), afJ})), (ad('Frame', {
BackgroundColor3 = A.Value,
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = A.Transparency
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local biT, Lp = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Lm + Ln + (av and 4 or 4), afE),
Size = UDim2.fromOffset(Ln, afF),
Parent = cM.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
aJF
})), (ad('Frame', {BackgroundColor3 = A.Value, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local biU, Lq = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Lm, afE),
Size = UDim2.fromOffset(Ln, afF),
Parent = cM.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
Lp
})), {}
for afK = 0, 1, 0.1 do
Lq[#Lq + 1] = ColorSequenceKeypoint.new(afK, Color3.fromHSV(afK, 1, 1))
end
local aJG, afL = (ad('UIGradient', {Color = ColorSequence.new(Lq), Rotation = 90})), (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
local aJH, Lr, zF = (ad('Frame', {
Size = UDim2.fromOffset(av and 12 or 14, av and 12 or 14),
BorderSizePixel = 0,
Parent = afL,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})})), (ad('Frame', {Size = UDim2.fromOffset(afH, afG), Position = UDim2.fromOffset(aJA, dr), Parent = cM.Root}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), aJG, afL})), sW()
zF.Frame.Position = UDim2.fromOffset(sU, dr)
sX('Hex', UDim2.fromOffset(sV, dr))
local sY = sW()
sY.Frame.Position = UDim2.fromOffset(sU, dr + iQ)
sX('Red', UDim2.fromOffset(sV, dr + iQ))
local sZ = sW()
sZ.Frame.Position = UDim2.fromOffset(sU, dr + (iQ * 2))
sX('Green', UDim2.fromOffset(sV, dr + (iQ * 2)))
local ta = sW()
ta.Frame.Position = UDim2.fromOffset(sU, dr + (iQ * 3))
sX('Blue', UDim2.fromOffset(sV, dr + (iQ * 3)))
local tb
if bf.Transparency then
tb = sW()
tb.Frame.Position = UDim2.fromOffset(sU, dr + (iQ * 4))
sX('Alpha', UDim2.fromOffset(sV, dr + (iQ * 4)))
end
local zG, afM, Ls
if bf.Transparency then
local afN = (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
afM = (ad('Frame', {
Size = UDim2.fromOffset(av and 12 or 14, av and 12 or 14),
BorderSizePixel = 0,
Parent = afN,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})}))
Ls = (ad('Frame', {Size = UDim2.fromScale(1, 1)}, {
ad('UIGradient', {
Transparency = NumberSequence.new {NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)},
Rotation = 270
}),
ad('UICorner', {CornerRadius = UDim.new(1, 0)})
}))
zG = (ad('Frame', {
Size = UDim2.fromOffset(afH, afG),
Position = UDim2.fromOffset(aJB, dr),
Parent = cM.Root,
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
Parent = cM.Root
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)})}),
Ls,
afN
}))
end

local function gU()
oB.BackgroundColor3 = Color3.fromHSV(dq, 1, 1)
aJH.Position = UDim2.new(0, -1, dq, -6)
afJ.Position = UDim2.new(ed, 0, 1 - ee, 0)
Lp.BackgroundColor3 = Color3.fromHSV(dq, ed, ee)
zF.Input.Text = `#{Color3.fromHSV(dq, ed, ee):ToHex()}`
sY.Input.Text = oA()['R']
sZ.Input.Text = oA()['G']
ta.Input.Text = oA()['B']
if bf.Transparency then
Ls.BackgroundColor3 = Color3.fromHSV(dq, ed, ee)
Lp.BackgroundTransparency = iP
afM.Position = UDim2.new(0, -1, 1 - iP, -6)
tb.Input.Text = `{oy.Utilities:Round((1 - iP) * 100, 0)}%`
end
if A.UpdateOnChange then
A:SetValue({dq, ed, ee}, iP)
end
end
dp.AddSignal(zF.Input.FocusLost, function(aJI)
if aJI then
local aJJ, afO = pcall(Color3.fromHex, zF.Input.Text)
if aJJ and typeof(afO) == 'Color3' then
dq, ed, ee = Color3.toHSV(afO)
end
end
gU()
end)
dp.AddSignal(sY.Input.FocusLost, function(aJK)
if aJK then
local afP = oA()
local aJL, afQ = pcall(Color3.fromRGB, sY.Input.Text, afP['G'], afP['B'])
if aJL and typeof(afQ) == 'Color3' then
if tonumber(sY.Input.Text) <= 255 then
dq, ed, ee = Color3.toHSV(afQ)
end
end
end
gU()
end)
dp.AddSignal(sZ.Input.FocusLost, function(aJM)
if aJM then
local afR = oA()
local aJN, afS = pcall(Color3.fromRGB, afR['R'], sZ.Input.Text, afR['B'])
if aJN and typeof(afS) == 'Color3' then
if tonumber(sZ.Input.Text) <= 255 then
dq, ed, ee = Color3.toHSV(afS)
end
end
end
gU()
end)
dp.AddSignal(ta.Input.FocusLost, function(aJO)
if aJO then
local afT = oA()
local aJP, afU = pcall(Color3.fromRGB, afT['R'], afT['G'], ta.Input.Text)
if aJP and typeof(afU) == 'Color3' then
if tonumber(ta.Input.Text) <= 255 then
dq, ed, ee = Color3.toHSV(afU)
end
end
end
gU()
end)
if bf.Transparency then
dp.AddSignal(tb.Input.FocusLost, function(aJQ)
if aJQ then
pcall(function()
local Lt = tonumber(tb.Input.Text)
iP = Lt >= 0 and Lt <= 100 and 1 - Lt * 0.01 or iP
end)
end
gU()
end)
end

local function aJR(aJS, aJT)
local tc = oB.AbsolutePosition.X
local Lu = tc + oB.AbsoluteSize.X
local td = oB.AbsolutePosition.Y
local Lv = td + oB.AbsoluteSize.Y
if Lu <= tc or Lv <= td then return end
local aJU = math.clamp(aJS or zD.X, tc, Lu)
local aJV = math.clamp(aJT or zD.Y, td, Lv)
ed = (aJU - tc) / (Lu - tc)
ee = 1 - ((aJV - td) / (Lv - td))
gU()
end

local function aJW(biV, aJX)
local te = Lr.AbsolutePosition.Y
local Lw = te + Lr.AbsoluteSize.Y
if Lw <= te then return end
local aJY = math.clamp(aJX or zD.Y, te, Lw)
dq = ((aJY - te) / (Lw - te))
gU()
end

local function aJZ(biW, aKa)
local tf = zG.AbsolutePosition.Y
local Lx = tf + zG.AbsoluteSize.Y
if Lx <= tf then return end
local aKb = math.clamp(aKa or zD.Y, tf, Lx)
iP = 1 - ((aKb - tf) / (Lx - tf))
gU()
end

local iR, tg = nil, nil
local function afV(Ly, Lz)
if iR == 'sv' then
aJR(Ly, Lz)
elseif iR == 'hue' then
aJW(Ly, Lz)
elseif iR == 'alpha' then
aJZ(Ly, Lz)
end
end
local function LA(aKc, th)
if th.UserInputType == Enum.UserInputType.MouseButton1 or th.UserInputType == Enum.UserInputType.Touch then
iR = aKc
tg = th
afV(th.Position.X, th.Position.Y)
end
end
dp.AddSignal(oB.InputBegan, function(aKd) LA('sv', aKd) end)
dp.AddSignal(Lr.InputBegan, function(aKe) LA('hue', aKe) end)
if bf.Transparency then
dp.AddSignal(zG.InputBegan, function(aKf) LA('alpha', aKf) end)
end
local LB = afB.InputChanged:Connect(function(ti)
if iR and (ti == tg or ti.UserInputType == Enum.UserInputType.MouseMovement or ti.UserInputType == Enum.UserInputType.Touch) then
afV(ti.Position.X, ti.Position.Y)
end
end)
local LC = afB.InputEnded:Connect(function(LD)
if iR and (LD == tg or LD.UserInputType == Enum.UserInputType.MouseButton1 or LD.UserInputType == Enum.UserInputType.Touch) then
iR = nil
tg = nil
end
end)
cM.Closing:Connect(function()
iR = nil
tg = nil
if LB then LB:Disconnect(); LB = nil end
if LC then LC:Disconnect(); LC = nil end
end)
gU()
cM:Button(dp.Translate('Done'), function()
A:SetValue({dq, ed, ee}, iP)
end)
cM:Button(dp.Translate('Cancel'), function()
A:SetValue({aJu, aJv, aJw}, aJx)
end)
cM:Open()
end

function A:Display()
rawset(A, 'Value', Color3.fromHSV(A.Hue, A.Sat, A.Vib))
Ll.BackgroundColor3 = A.Value
Ll.BackgroundTransparency = A.Transparency
if typeof(A.Callback) == 'function' then
oy:SafeCallback(A.Callback, A.Value)
end
if typeof(A.Changed) == 'function' then
oy:SafeCallback(A.Changed, A.Value)
end
end

function A:SetValue(LE, aKg)
local aKh = Color3.fromHSV(LE[1], LE[2], LE[3])
rawset(A, 'Transparency', aKg or 0)
A:SetHSVFromRGB(aKh)
A:Display()
end

function A:SetValueRGB(aKi, aKj)
rawset(A, 'Transparency', aKj or 0)
A:SetHSVFromRGB(aKi)
A:Display()
end

function A:OnChanged(afW)
A.Changed = afW
oy:SafeCallback(afW, A.Value, A.Value)
end

function A:Destroy()
kU:Destroy()
oy.Options[afC] = nil
end
dp.AddSignal(kU.Frame.MouseButton1Click, function()
aJt()
end)
A:Display()
oy.Options[afC] = A
A.Instance = kU
return setmetatable(A, {
__newindex = function(aKk, LF, tj)
local afX = typeof(tj)
if LF == 'Value' then
if afX == 'table' then
task.spawn(A.SetValue, A, tj, A.Transparency)
else
task.spawn(A.SetValueRGB, A, tj, A.Transparency)
end
elseif LF == 'Transparency' and afX == 'number' then
task.spawn(A.SetValueRGB, A, A.Value, tj)
else
rawset(aKk, LF, tj)
end
end
})
end
return sT
end)()
end,




[16] = function()
local biX, aKl, tk = g(16)
return (function(...)
local aKm, zH, LG, zI = game:GetService'UserInputService', game:GetService'Players'.LocalPlayer:GetMouse(), game:GetService'Workspace'.CurrentCamera, aKl.Parent.Parent
local aU, afY, bP = tk(zI.Modules.Creator), tk(zI.Packages.Flipper), tk(zI.Modules.Layout)
local aa, afZ, tl = aU.New, zI.Components, {}
tl.__index = tl
tl.__type = 'Dropdown'

local function aKn(iS)
if type(iS) == 'table' then
return iS.Value ~= nil and iS.Value or (iS.Id ~= nil and iS.Id or (iS.Label or tostring(iS)))
end
return iS
end

local function LH(aKo)
local zJ = tostring(aKo or ''):lower()
if zJ == 'image' or zJ == 'visual' or zJ == 'card' or zJ == 'media' then
return 'Image'
end
return 'Basic'
end

local function aKp(eQ)
if type(eQ) == 'table' then
return (eQ.Image or eQ.image or eQ.Url or eQ.url or eQ.Local or eQ.localPath or eQ.Model or eQ.Icon) ~= nil
end
return type(eQ) == 'string' and eQ ~= ''
end

function tl:New(aga, L)
local bQ = self.Library
local zK = (type(L.Images) == 'table' and next(L.Images) ~= nil)
or typeof(L.ImageResolver) == 'function'
if not zK and type(L.Values) == 'table' then
for _, agb in next, L.Values do
if type(agb) == 'table' and aKp(agb) then
zK = true
break
end
end
end
local agc = L.Mode ~= nil and LH(L.Mode)
or (L.VisualMode ~= nil and LH(L.VisualMode))
or (zK and 'Image' or 'Basic')
local LI = L.AllowModeSwitch
if LI == nil then
LI = (agc == 'Image' or zK)
end

local d, iT = {
Values = (function()
local LJ = {}
for _, aKq in next, L.Values or {} do
LJ[#LJ + 1] = aKq
end
return LJ
end)(),
Value = L.Default or L.Value,
Multi = L.Multi or false,
AutoDeselect = L.AutoDeselect or false,
Searchable = L.Searchable or false,
FocusSearch = L.FocusSearch ~= nil and L.FocusSearch or true,
SearchPlaceholder = L.SearchPlaceholder or aU.Translate('SearchPlaceholder'),
Mode = agc,
AllowModeSwitch = LI == true,
FallbackIcon = L.FallbackIcon,
Images = type(L.Images) == 'table' and L.Images or {},
SubTexts = type(L.SubTexts) == 'table' and L.SubTexts or {},
Models = type(L.Models) == 'table' and L.Models or {},
ImageResolver = typeof(L.ImageResolver) == 'function' and L.ImageResolver or nil,
ResolvedCache = {},
Displayer = typeof(L.Displayer) == 'function' and L.Displayer or function(iU)
if type(iU) == 'table' then
local LK = iU.Label or iU.Title or iU.Name or iU.Value
return typeof(LK) ~= 'number' and tostring(bQ.Utilities:Prettify(LK)) or LK
end
return typeof(iU) ~= 'number' and tostring(bQ.Utilities:Prettify(iU)) or iU
end,
CustomDisplayer = (typeof(L.Displayer) == 'function' and L.Displayer and true) or false,
Buttons = {},
Opened = false,
Type = 'Dropdown',
Callback = L.Callback or function() end,
Changed = L.Changed or function() end
}, tk(afZ.Element)(L.Title, L.Description, self.Container, false, {LabelRightReserve = bP.Card.ControlLabelRightReserve, Icon = L.Icon})
d.SetTitle = iT.SetTitle
d.SetDesc = iT.SetDesc
local gV, aV = bP.Dropdown, bP.Card

local function agd(eR, gW, bg, aKr, aKs)
if gW then
gW.Visible = false
gW:ClearAllChildren()
end
local fF = nil
local zL = nil
local zM = aKs
if type(bg) == 'table' then
local zN = bg.Local or bg.localPath or bg.Path or bg.path
local LL = bg.Url or bg.url or bg.Image or bg.image or bg.Asset or bg.asset
if type(zN) == 'string' and zN ~= '' and typeof(isfile) == 'function' and isfile(zN) then
fF = zN
elseif type(LL) == 'string' and LL ~= '' then
fF = LL
end
zL = bg.Model or bg.model
if type(bg.Icon) == 'string' and bg.Icon ~= '' then
zM = bg.Icon
end
elseif type(bg) == 'string' and bg ~= '' then
fF = bg
elseif typeof(bg) == 'Instance' then
zL = bg
end
if fF and fF:sub(1, 7) == 'lucide:' then
eR.ImageTransparency = 0
pcall(function() bQ.Utilities.Icons:SetIcon(eR, fF:sub(8)) end)
return true
elseif fF and fF ~= '' then
eR.ImageTransparency = 0
if aU.ApplyImageSource then
aU.ApplyImageSource(eR, fF, aKr)
else
eR.Image = fF
eR.Visible = true
end
return true
elseif typeof(zL) == 'Instance' and gW then
local aKt = pcall(function()
local oC = zL:Clone()
oC.Parent = gW
local tm, oD
if oC:IsA('Model') then
tm, oD = oC:GetBoundingBox()
elseif oC:IsA('BasePart') then
tm, oD = oC.CFrame, oC.Size
end
if tm and oD then
local LM = math.max(oD.X, oD.Y, oD.Z, 1) * 1.45
local LN = Instance.new('Camera')
LN.CFrame = CFrame.lookAt(tm.Position + Vector3.new(LM * 0.72, LM * 0.48, LM * 0.72), tm.Position)
LN.Parent = gW
gW.CurrentCamera = LN
gW.Visible = true
end
end)
if aKt and gW.Visible then
eR.Visible = false
return true
end
end
if type(zM) == 'string' and zM ~= '' then
eR.ImageTransparency = 0.25
pcall(function() bQ.Utilities.Icons:SetIcon(eR, zM) end)
return true
end
eR.Image = ''
eR.Visible = false
return false
end

local function age(ds, aKu)
if typeof(aKu) == 'Instance' then
return true
end
if type(ds) == 'string' then
return ds ~= '' and ds:sub(1, 7) ~= 'lucide:'
end
if type(ds) == 'table' then
return (ds.Image or ds.image or ds.Url or ds.url or ds.Local or ds.localPath or ds.Model or ds.Asset or ds.asset) ~= nil
end
return false
end

local function agf(bh)
local tn = aKn(bh)
local agg = tostring(tn)
local to = d.ResolvedCache[agg]
if to ~= nil and to.hasVisual then
return to
end
local gX = d.Images[tn]
if gX == nil and type(bh) == 'table' then
gX = bh.Image or bh.image or bh.Url or bh.url or bh.Local or bh.localPath or bh.Model or (bh.Icon and ('lucide:' .. tostring(bh.Icon)) or nil)
end
local iV = (to and to.subText) or d.SubTexts[tn]
if iV == nil and type(bh) == 'table' then
iV = bh.SubText or bh.Subtitle or bh.Artist or bh.Desc
end
local tp = d.Models[tn] or (type(bh) == 'table' and bh.Model or nil)
if not age(gX, tp) and d.ImageResolver then
local aKv, bR, LO = pcall(d.ImageResolver, bh)
if aKv then
if type(bR) == 'table' then
gX = bR
if bR.Model or bR.model then
tp = bR.Model or bR.model
end
if bR.SubText or bR.Subtitle or bR.Artist then
iV = iV or bR.SubText or bR.Subtitle or bR.Artist
end
elseif type(bR) == 'string' and bR ~= '' then
gX = bR
elseif typeof(bR) == 'Instance' then
tp = bR
end
if type(LO) == 'string' and LO ~= '' then
iV = iV or LO
end
end
end
local agh = {
key = tn,
spec = gX,
model = tp,
subText = type(iV) == 'string' and iV or nil,
fallbackIcon = (type(gX) == 'table' and gX.Icon) or (type(bh) == 'table' and bh.Icon) or d.FallbackIcon,
hasVisual = age(gX, tp)
}
d.ResolvedCache[agg] = agh
return agh
end

local LP = math.max(16, aV.ControlHeight - 10)
local LQ = aa('ImageLabel', {
Name = 'SelectedThumb',
Size = UDim2.fromOffset(LP, LP),
Position = UDim2.new(0, 6, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.85,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
ScaleType = Enum.ScaleType.Crop,
Visible = false,
Image = ''
}, {aa('UICorner', {CornerRadius = UDim.new(0, 5)})})
local zO, aKw = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = 'Value',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = aV.ControlTextSize,
TextWrapped = false,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(bP.IsMobile and 22 or 30), 0, aV.TitleHeight),
Position = UDim2.new(0, bP.IsMobile and 6 or 8, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'Text'}
}), (function()
local agi = aa('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(aV.IconSize, aV.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -gV.ChevronInset, 0.5, 0),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
pcall(function() bQ.Utilities.Icons:SetIcon(agi, 'chevron-down') end)
return agi
end)()
local kV, aKx, aKy = aa('TextButton', {
Size = UDim2.fromOffset(aV.ControlMaxWidth, aV.ControlHeight),
Position = UDim2.new(1, -aV.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = iT.Frame,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, aV.ControlCornerRadius)}),
aa('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
aKw,
LQ,
zO
}), aV.ControlMaxWidth, aV.ControlMinWidth

local function agj()
local aKz = iT.Frame.AbsoluteSize.X - (aV.TrailingInset + 8)
local aKA = math.max(aKy, math.min(aKx, aKz))
kV.Size = UDim2.fromOffset(aKA, aV.ControlHeight)
end
local LR = aa('UIListLayout', {Padding = UDim.new(0, bP.IsMobile and 3 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
local tq = d.Searchable or d.AllowModeSwitch
local kW = gV.SearchHeight
local agk = kW + 10
local zP = aa('ScrollingFrame', {
Size = UDim2.new(1, -10, 1, tq and -(agk + 4) or -10),
Position = UDim2.fromOffset(5, tq and agk or 5),
BackgroundTransparency = 1,
BottomImage = 'rbxassetid://6889812791',
MidImage = 'rbxassetid://6889812721',
TopImage = 'rbxassetid://6276641225',
ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
ScrollBarImageTransparency = 0.85,
ScrollBarThickness = 4,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0)
}, {LR})
local oE = aa('Frame', {
Size = UDim2.fromScale(1, 0.6),
ThemeTag = {BackgroundColor3 = 'DropdownHolder'}
}, {
zP,
aa('UICorner', {CornerRadius = UDim.new(0, 10)}),
aa('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.25, ThemeTag = {Color = 'DropdownBorder'}})
})
local agl = aa('Frame', {
Name = 'DropdownToolbar',
Size = UDim2.new(1, -10, 0, kW),
Position = UDim2.fromOffset(5, 5),
BackgroundTransparency = 1,
Visible = tq,
Parent = oE
})
local iW = tk(afZ.Textbox)(agl, true)
iW.Frame.Visible = d.Searchable
iW.Frame.AnchorPoint = Vector2.new(0, 0.5)
iW.Frame.Position = UDim2.new(0, 0, 0.5, 0)
iW.Frame.Size = UDim2.new(1, d.AllowModeSwitch and -(kW + 6) or 0, 1, 0)
iW.Input.PlaceholderText = d.SearchPlaceholder
aU.BindLocale(iW.Input, 'PlaceholderText', function()
return L.SearchPlaceholder and aU.TranslateRaw(L.SearchPlaceholder) or aU.Translate('SearchPlaceholder')
end)
iW.Input.Text = ''

local zQ = aa('ImageLabel', {
Size = UDim2.fromOffset(14, 14),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
local zR = aa('TextLabel', {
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
local aKB = aa('TextButton', {
Name = 'ModeSwitchButton',
Size = d.Searchable and UDim2.fromOffset(kW, kW) or UDim2.new(1, 0, 1, 0),
Position = d.Searchable and UDim2.new(1, 0, 0.5, 0) or UDim2.fromScale(0, 0.5),
AnchorPoint = Vector2.new(d.Searchable and 1 or 0, 0.5),
BackgroundTransparency = 0.9,
Text = '',
Visible = d.AllowModeSwitch,
Parent = agl,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 7)}),
aa('UIStroke', {Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, ThemeTag = {Color = 'InElementBorder'}}),
zQ,
zR
})
local function agm()
if not d.AllowModeSwitch then
return
end
local aKC = d.Mode == 'Image' and 'list' or 'layout-grid'
pcall(function() bQ.Utilities.Icons:SetIcon(zQ, aKC) end)
if d.Searchable then
zQ.Position = UDim2.fromScale(0.5, 0.5)
zR.Visible = false
else
zQ.Position = UDim2.new(0, 13, 0.5, 0)
zR.Visible = true
zR.Text = d.Mode == 'Image' and 'View: Image  (Switch to Basic)' or 'View: Basic  (Switch to Image)'
end
end
agm()

local aKD = gV.OptionHeight
local kX = iW.Input
local gY = aa('Frame', {
BackgroundTransparency = 1,
Size = UDim2.fromOffset(gV.MinMenuWidth, math.min(gV.MaxMenuHeight, 320)),
Parent = self.Library.GUI,
Visible = false
}, {oE, aa('UISizeConstraint', {MinSize = Vector2.new(gV.MinMenuWidth, 0)})})
bQ.OpenFrames[#bQ.OpenFrames + 1] = gY

local function zS()
local zT = LG.ViewportSize
local agn = 0
if zT.Y - kV.AbsolutePosition.Y < gY.AbsoluteSize.Y - 5 then
agn = gY.AbsoluteSize.Y - 5 - (zT.Y - kV.AbsolutePosition.Y) + (bP.IsMobile and 16 or 40)
end
local aKE = math.clamp(kV.AbsolutePosition.X - 1, 6, math.max(6, zT.X - gY.AbsoluteSize.X - 6))
local aKF = math.clamp(kV.AbsolutePosition.Y - 5 - agn, 6, math.max(6, zT.Y - gY.AbsoluteSize.Y - 6))
gY.Position = UDim2.fromOffset(aKE, aKF)
end
local gZ = 0

local function ago()
local aKG = tq and (kW + 10) or 0
local aKH = tq and (kW + 6) or 0
local aKI = math.min(gV.MaxMenuHeight + (d.Mode == 'Image' and 80 or 0), math.max(140, LG.ViewportSize.Y - 24))
gY.Size = UDim2.fromOffset(gZ, math.min(aKI - aKG, LR.AbsoluteContentSize.Y + 12 + aKH))
end

local function aKJ()
zP.CanvasSize = UDim2.fromOffset(0, LR.AbsoluteContentSize.Y)
end

local function aKK()
d:BuildDropdownList()
end
zS()
ago()
agj()
aU.AddSignal(kV:GetPropertyChangedSignal'AbsolutePosition', zS)
aU.AddSignal(iT.Frame:GetPropertyChangedSignal'AbsoluteSize', function()
agj()
zS()
end)
aU.AddSignal(kX:GetPropertyChangedSignal'Text', aKK)
aU.AddSignal(aKB.MouseButton1Click, function()
d:SetMode(d.Mode == 'Image' and 'Basic' or 'Image')
end)
local agp = self.ScrollFrame

function d:Open()
d.Opened = true
agp.ScrollingEnabled = false
gY.Visible = true
oE:TweenSize(UDim2.fromScale(1, 1), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
if d.Searchable then
kX.Text = ''
if d.FocusSearch then
kX:CaptureFocus()
end
end
end

function d:Close()
d.Opened = false
agp.ScrollingEnabled = true
oE.Size = UDim2.fromScale(1, 0.6)
gY.Visible = false
if d.Searchable then
kX.Text = ''
kX:ReleaseFocus()
end
end
aU.AddSignal(kV.MouseButton1Click, function()
if d.Locked then
return
end
d:Open()
end)
aU.AddSignal(aKm.InputBegan, function(agq)
if agq.UserInputType == Enum.UserInputType.MouseButton1 or agq.UserInputType == Enum.UserInputType.Touch then
if not d.Opened then
return
end
local zU, agr = oE.AbsolutePosition, oE.AbsoluteSize
if zH.X < zU.X or zH.X > zU.X + agr.X or zH.Y < (zU.Y - 20 - 1) or zH.Y > zU.Y + agr.Y then
d:Close()
end
end
end)

function d:Display()
local aKL, iX = d.Values, ''
local tr = nil
if d.Multi and type(d.Value) == 'table' then
for _, LS in next, aKL do
if d.Value[LS] then
if not tr then
tr = LS
end
iX = `{iX}{d.Displayer(LS)}, `
end
end
iX = iX:sub(1, #iX - 2)
else
tr = d.Value
iX = d.Value and d.Displayer(d.Value) or ''
end
zO.Text = (iX == '' and '--' or iX)
local zV = d.Mode == 'Image' and tr ~= nil
if zV then
local zW = agf(tr)
local aKM = agd(LQ, nil, zW.spec or zW.model, 'dd_btn_' .. tostring(zW.key), zW.fallbackIcon)
zV = aKM == true
end
LQ.Visible = zV
local ags = zV and (LP + 12) or (bP.IsMobile and 6 or 8)
local aKN = bP.IsMobile and 20 or 26
zO.Position = UDim2.new(0, ags, 0.5, 0)
zO.Size = UDim2.new(1, -(ags + aKN), 0, aV.TitleHeight)
end

function d:GetActiveValues()
if d.Multi and type(d.Value) == 'table' then
local LT = {}
for aKO in next, d.Value do
LT[#LT + 1] = aKO
end
return LT
else
return d.Value and 1 or 0
end
end

function d:BuildDropdownList()
local agt, ts = d.Values, {}
for _, agu in next, zP:GetChildren() do
if not agu:IsA'UIListLayout' then
agu:Destroy()
end
end
local bS = (d.Mode == 'Image')
local zX = bS and (bP.IsMobile and 44 or 46) or aKD
local zY = zX - 12
local agv = 0
local agw = 0
for _, ha in next, agt do
agv += 1
if agv % 200 == 0 then
task.wait()
end
local agx = d.Displayer(ha)
local cN = bS and agf(ha) or nil
if d.Searchable and kX.Text ~= '' then
local agy = string.lower(kX.Text)
local aKP = string.lower(tostring(agx)):find(agy, 1, true)
local aKQ = cN and cN.subText and string.lower(cN.subText):find(agy, 1, true)
if not aKP and not aKQ then
continue
end
end
agw += 1
local zZ, bA = {}
local cO = aa('TextButton', {
LayoutOrder = agw,
Size = UDim2.new(1, -4, 0, zX),
BackgroundTransparency = bS and 0.94 or 1,
ZIndex = 23,
Text = '',
ThemeTag = {BackgroundColor3 = 'DropdownOption'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, bS and 9 or 6)})
})
local agz = bS and aa('UIStroke', {
Thickness = 1,
Transparency = 0.72,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'},
Parent = cO
}) or nil
local agA = aa('Frame', {
Size = UDim2.fromOffset(4, bS and 18 or (bP.IsMobile and 10 or 14)),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(bS and 2 or -1, math.floor(zX / 2)),
AnchorPoint = Vector2.new(0, 0.5),
Parent = cO,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {aa('UICorner', {CornerRadius = UDim.new(0, 2)})})

local LU, agB, agC
if bS then
LU = aa('Frame', {
Name = 'ThumbBox',
Size = UDim2.fromOffset(zY, zY),
Position = UDim2.new(0, 10, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.78,
BackgroundColor3 = Color3.fromRGB(20, 24, 34),
ClipsDescendants = true,
Parent = cO
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 8)}),
aa('UIStroke', {Thickness = 1, Transparency = 0.7, ThemeTag = {Color = 'InElementBorder'}})
})
agB = aa('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Image = '',
Parent = LU
}, {aa('UICorner', {CornerRadius = UDim.new(0, 8)})})
agC = aa('ViewportFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Visible = false,
Parent = LU
})
agd(agB, agC, cN and (cN.spec or cN.model), cN and ('dd_opt_' .. tostring(cN.key)) or nil, cN and cN.fallbackIcon)
end

local kY = bS and (18 + zY) or (bP.IsMobile and 8 or 10)
local Aa = aV.TrailingInset + aV.IconSize + 10
local LV = bS and cN and type(cN.subText) == 'string' and cN.subText ~= ''
local agD = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', bS and Enum.FontWeight.Medium or Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(220, 220, 220),
TextSize = aV.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = LV and UDim2.new(1, -(kY + Aa), 0, 17) or UDim2.new(1, -(kY + Aa), 1, 0),
Position = LV and UDim2.fromOffset(kY, 6) or UDim2.fromOffset(kY, 0),
Name = 'ButtonLabel',
Text = tostring(agx),
Parent = cO,
ThemeTag = {TextColor3 = 'Text'}
})
local LW
if LV then
LW = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(160, 170, 185),
TextSize = math.max(10, aV.ControlTextSize - 2),
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, -(kY + Aa), 0, 14),
Position = UDim2.fromOffset(kY, zX - 20),
Name = 'ButtonSubLabel',
Text = cN.subText,
Parent = cO,
ThemeTag = {TextColor3 = 'SubText'}
})
end
local aKR = (function()
local agE = aa('ImageLabel', {
Size = UDim2.fromOffset(aV.IconSize, aV.IconSize),
Position = UDim2.new(1, -aV.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Image = '',
ImageTransparency = 1,
Name = 'ButtonCheck',
Parent = cO,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bQ.Utilities.Icons:SetIcon(agE, 'check') end)
return agE
end)()

aU.BindFont(agD, aV.ControlTextSize, {maxCap = 20})
if d.Multi and type(d.Value) == 'table' then
bA = d.Value[ha]
else
bA = d.Value == ha
end
local LX = bS and 0.94 or 1
local agF = bS and 0.87 or 0.89
local LY = bS and 0.82 or 0.89
local _, tt = aU.SpringMotor(LX, cO, 'BackgroundTransparency')
local _, aKS = aU.SpringMotor(1, agA, 'BackgroundTransparency')
local _, aKT = aU.SpringMotor(1, aKR, 'ImageTransparency')
local agG = afY.SingleMotor.new(bP.IsMobile and 4 or 6)
agG:onStep(function(aKU)
agA.Size = UDim2.new(0, 4, 0, aKU)
end)
aU.AddSignal(cO.MouseEnter, function()
tt(bA and 0.80 or agF)
end)
aU.AddSignal(cO.MouseLeave, function()
tt(bA and LY or LX)
end)
aU.AddSignal(cO.MouseButton1Down, function()
tt(0.76)
end)
aU.AddSignal(cO.MouseButton1Up, function()
tt(bA and LY or agF)
end)

function zZ:UpdateButton()
if d.Multi and type(d.Value) == 'table' then
bA = d.Value[ha]
else
bA = d.Value == ha
end
tt(bA and LY or LX)
if agz then
agz.Transparency = bA and 0.35 or 0.72
end
agG:setGoal(afY.Spring.new(bA and (bS and 20 or (bP.IsMobile and 10 or 14)) or (bP.IsMobile and 4 or 6), {frequency = 6}))
aKS(bA and 0 or 1)
aKT(bA and 0 or 1)
end

aU.AddSignal(cO.MouseButton1Click, function()
local LZ = not bA
if d:GetActiveValues() == 1 and not LZ and not L.AllowNull then
return
end
if d.Multi then
bA = LZ
if ha == 'Select All' and bA then
table.clear(d.Value)
d.Value['Select All'] = true
for _, aKV in next, ts do
aKV:UpdateButton()
end
else
if bA and d.Value['Select All'] then
d.Value['Select All'] = nil
for _, aKW in next, ts do
aKW:UpdateButton()
end
end
d.Value[ha] = bA and true or nil
end
if typeof(d.Callback) == 'function' then
bQ:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bQ:SafeCallback(d.Changed, d.Value)
end
zZ:UpdateButton()
d:Display()
else
bA = LZ
d:SetValue(bA and ha or nil)
end
end)
cO.Parent = zP
zZ:UpdateButton()
ts[cO] = zZ
local aKX = LW and LW.TextBounds.X or 0
local agH = math.max(agD.TextBounds.X, aKX) + kY + Aa + 10
if agH > gZ then
gZ = agH
end
end
d._optionButtons = ts
d._builtValuesRef = agt
d:Display()
gZ = math.max(gV.MinMenuWidth, bS and math.max(gZ, 230) or 0)
for agI in next, ts do
local agJ = agI:FindFirstChild('ButtonLabel')
local agK = agI:FindFirstChild('ButtonSubLabel')
local aKY = math.max(agJ and agJ.TextBounds.X or 0, agK and agK.TextBounds.X or 0)
local agL = aKY + (bS and (zY + 64) or 46)
if agL > gZ then
gZ = agL
end
end
gZ = math.min(math.max(gZ, gV.MinMenuWidth), math.max(260, LG.ViewportSize.X - 24))
aKJ()
ago()
zS()
end

function d:SetMode(aKZ)
local agM = LH(aKZ)
if d.Mode == agM then
return
end
d.Mode = agM
agm()
d:BuildDropdownList()
d:Display()
end

function d:GetMode()
return d.Mode
end

function d:SetImages(agN, aLa)
d.Images = type(agN) == 'table' and agN or {}
if aLa ~= false then
table.clear(d.ResolvedCache)
end
d:BuildDropdownList()
d:Display()
end

function d:SetImage(agO, aLb)
d.Images[agO] = aLb
d.ResolvedCache[tostring(agO)] = nil
d:BuildDropdownList()
d:Display()
end

function d:SetSubTexts(agP)
d.SubTexts = type(agP) == 'table' and agP or {}
table.clear(d.ResolvedCache)
d:BuildDropdownList()
end

function d:ClearImageCache()
table.clear(d.ResolvedCache)
d:BuildDropdownList()
d:Display()
end

function d:RefreshVisuals()
for aLc, agQ in pairs(d.ResolvedCache) do
if type(agQ) == 'table' and not agQ.hasVisual then
d.ResolvedCache[aLc] = nil
end
end
d:BuildDropdownList()
d:Display()
end

function d:SetValues(agR)
if agR then
rawset(d, 'Values', agR)
end
d:BuildDropdownList()
d:Display()
end

function d:OnChanged(agS)
d.Changed = agS
bQ:SafeCallback(agS, d.Value, d.Value)
end

function d:SetValue(tu)
if d.Multi then
local agT = {}
if type(tu) == 'table' then
for agU in next, tu do
if table.find(d.Values, agU) then
agT[agU] = true
end
end
end
rawset(d, 'Value', agT)
else
if not tu then
rawset(d, 'Value', nil)
elseif table.find(d.Values, tu) then
rawset(d, 'Value', tu)
end
end
if d._optionButtons and d._builtValuesRef == d.Values then
for _, aLd in next, d._optionButtons do
aLd:UpdateButton()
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
iT:Destroy()
bQ.Options[aga] = nil
end

d:BuildDropdownList()
d:Display()
local hb = {}
if type(L.Default) == 'table' then
for _, aLe in next, L.Default do
local agV = table.find(d.Values, aLe)
if agV then
hb[#hb + 1] = agV
end
end
table.clear(L.Default)
elseif type(L.Default) == 'number' and d.Values[L.Default] ~= nil then
hb[#hb + 1] = L.Default
else
local agW = table.find(d.Values, L.Default)
if agW then
hb[#hb + 1] = agW
end
end
if next(hb) then
for aLf = 1, #hb do
local agX = hb[aLf]
if L.Multi then
if type(d.Value) ~= 'table' then
d.Value = {}
end
d.Value[d.Values[agX]] = true
else
d.Value = d.Values[agX]
break
end
end
d:BuildDropdownList()
d:Display()
end

function d:Lock(biY)
if d.Locked then
return
end
d.Locked = true
d:Close()
if not d.LockOverlay then
local agY = bP.IsMobile and 16 or 20
d.LockOverlay = aa('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = iT.Frame
}, {aa('UICorner', {CornerRadius = UDim.new(0, bP.Card.Radius)})})
d.LockIcon = aa('ImageLabel', {
Size = UDim2.fromOffset(agY, agY),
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
bQ.Options[aga] = d
d.Instance = iT
return setmetatable(d, {
__newindex = function(aLg, Ab, Ma)
if Ab == 'Value' then
task.spawn(d.SetValue, d, Ma)
elseif Ab == 'Values' or Ab == 'List' then
task.spawn(d.SetValues, d, Ma)
end
rawset(aLg, Ab, Ma)
end
})
end
return tl
end)()
end,




[17] = function()
local biZ, aLh, Ac = g(17)
return (function(...)
local Mb = aLh.Parent.Parent
local agZ, fG = Ac(Mb.Modules.Creator), Ac(Mb.Modules.Layout)
local aha, ahb, tv = agZ.AddSignal, Mb.Components, {}
tv.__index = tv
tv.__type = 'Input'

function tv:New(ahc, bG)
local oF = self.Library
assert(bG.Title, 'Input - Missing Title')
bG.Callback = bG.Callback or function() end
local X, iY = {
Value = bG.Default or bG.Value or '',
Numeric = bG.Numeric or false,
Finished = bG.Finished or false,
Callback = bG.Callback or function(bja) end,
ClearOnFocusLost = bG.ClearOnFocusLost or false,
Type = 'Input'
}, Ac(ahb.Element)(bG.Title, bG.Description, self.Container, false, {LabelRightReserve = fG.Card.ControlLabelRightReserve, Icon = bG.Icon})
X.SetTitle = iY.SetTitle
X.SetDesc = iY.SetDesc
local kZ = Ac(ahb.Textbox)(iY.Frame, true)
kZ.Frame.Position = UDim2.new(1, -fG.Card.TrailingInset, 0.5, 0)
kZ.Frame.AnchorPoint = Vector2.new(1, 0.5)
kZ.Frame.Size = UDim2.fromOffset(fG.Card.ControlMaxWidth, fG.Card.ControlHeight)
kZ.Input.Text = bG.Default or ''
kZ.Input.PlaceholderText = bG.Placeholder or ''
local iZ, aLi, aLj = kZ.Input, fG.Card.ControlMaxWidth, fG.Card.ControlMinWidth

local function ahd()
local aLk = iY.Frame.AbsoluteSize.X - (fG.Card.TrailingInset + 8)
local aLl = math.max(aLj, math.min(aLi, aLk))
kZ.Frame.Size = UDim2.fromOffset(aLl, fG.Card.ControlHeight)
end
agZ.AddSignal(iY.Frame:GetPropertyChangedSignal'AbsoluteSize', ahd)
task.defer(ahd)

function X:SetValue(ja)
if bG.MaxLength and #ja > bG.MaxLength then
ja = ja:sub(1, bG.MaxLength)
end
if X.Numeric then
if (not tonumber(ja)) and ja:len() > 0 then
ja = X.Value
end
end
rawset(X, 'Value', ja)
iZ.Text = ja
if typeof(X.Callback) == 'function' then
oF:SafeCallback(X.Callback, X.Value)
end
if typeof(X.Changed) == 'function' then
oF:SafeCallback(X.Changed, X.Value)
end
end
if X.Finished then
aha(iZ.FocusLost, function(aLm, bjb)
if not aLm then
return
end
X:SetValue(iZ.Text)
if bG.ClearOnFocusLost then
iZ.Text = ''
end
end)
else
aha(iZ:GetPropertyChangedSignal'Text', function()
X:SetValue(iZ.Text)
end)
end

function X:OnChanged(ahe)
X.Changed = ahe
oF:SafeCallback(ahe, X.Value, X.Value)
end

function X:Destroy()
iY:Destroy()
oF.Options[ahc] = nil
end

function X:Lock(bjc)
if X.Locked then
return
end
X.Locked = true
if not X.LockOverlay then
local ahf = fG.IsMobile and 16 or 20
X.LockOverlay = New('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = iY.Frame
}, {New('UICorner', {CornerRadius = UDim.new(0, fG.Card.Radius)})})
X.LockIcon = New('ImageLabel', {
Size = UDim2.fromOffset(ahf, ahf),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = X.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
oF.Utilities.Icons:SetIcon(X.LockIcon, 'lock')
end
X.LockOverlay.Visible = true
iZ.TextEditable = false
end

function X:Unlock()
if not X.Locked then
return
end
X.Locked = false
if X.LockOverlay then
X.LockOverlay.Visible = false
end
iZ.TextEditable = true
end
oF.Options[ahc] = X
X.Instance = iY
return setmetatable(X, {
__newindex = function(aLn, ahg, ahh)
if ahg == 'Value' then
task.spawn(X.SetValue, X, ahh)
end
rawset(aLn, ahg, ahh)
end
})
end
return tv
end)()
end,




[18] = function()
local bjd, aLo, Mc = g(18)
return (function(...)
local jb, Md = game:GetService'UserInputService', aLo.Parent.Parent
local Me, la = Mc(Md.Modules.Creator), Mc(Md.Modules.Layout)
local tw, aLp, tx = Me.New, Md.Components, {}
tx.__index = tx
tx.__type = 'Keybind'

function tx:New(ahi, jc)
local dt, G, Mf, ty = self.Library, {
Value = jc.Default or jc.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = jc.Mode or 'Toggle',
Type = 'Keybind',
Callback = jc.Callback or function(bje) end,
ChangedCallback = jc.ChangedCallback or function(bjf) end
}, false, Mc(aLp.Element)(jc.Title or 'Keybind', jc.Description, self.Container, true, {LabelRightReserve = la.Card.ControlLabelRightReserve, Icon = jc.Icon})
G.SetTitle = ty.SetTitle
G.SetDesc = ty.SetDesc
local Ad = tw('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = dt.Utilities:Prettify(G.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = la.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, la.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local ahj = la.IsMobile and 6 or 8
local aLq = (tw('TextButton', {
Size = UDim2.fromOffset(0, la.Card.ControlHeight),
Position = UDim2.new(1, -la.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = ty.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
tw('UICorner', {CornerRadius = UDim.new(0, la.Card.ControlCornerRadius)}),
tw('UIPadding', {PaddingLeft = UDim.new(0, ahj), PaddingRight = UDim.new(0, ahj)}),
tw('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
Ad
}))

function G:GetState()
if jb:GetFocusedTextBox() and G.Mode ~= 'Always' then
return false
end
if G.Mode == 'Always' then
return true
elseif G.Mode == 'Hold' then
if G.Value == 'None' then
return false
end
local Ae = G.Value
if Ae == 'LeftMousebutton' or Ae == 'RightMousebutton' then
return Ae == 'LeftMousebutton' and jb:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or Ae == 'RightMousebutton' and jb:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return jb:IsKeyDown(Enum.KeyCode[G.Value])
end
else
return G.Toggled
end
end

function G:SetValue(tz, Mg)
tz = tz or G.Value
Mg = Mg or G.Mode
rawset(G, 'Value', tz)
G.Mode = Mg
Ad.Text = dt.Utilities:Prettify(G.Value)
if typeof(G.ChangedCallback) == 'function' then
dt:SafeCallback(G.ChangedCallback, tz)
end
if typeof(G.Changed) == 'function' then
dt:SafeCallback(G.Changed, tz)
end
end

function G:OnClick(aLr)
G.Clicked = aLr
end

function G:OnChanged(ahk)
G.Changed = ahk
dt:SafeCallback(ahk, G.Value, G.Value)
end

function G:DoClick()
if typeof(G.Callback) == 'function' then
dt:SafeCallback(G.Callback, G.Toggled)
end
if typeof(G.Clicked) == 'function' then
dt:SafeCallback(G.Clicked, G.Toggled)
end
end

function G:Destroy()
ty:Destroy()
dt.Options[ahi] = nil
end
Me.AddSignal(aLq.InputBegan, function(ahl)
if ahl.UserInputType == Enum.UserInputType.MouseButton1 or ahl.UserInputType == Enum.UserInputType.Touch then
Mf = true
Ad.Text = '...'
wait(0.2)
jb.InputBegan:Once(function(Af)
local lb
if Af.UserInputType == Enum.UserInputType.Keyboard then
lb = Af.KeyCode.Name
elseif Af.UserInputType == Enum.UserInputType.MouseButton1 then
lb = 'LeftMousebutton'
elseif Af.UserInputType == Enum.UserInputType.MouseButton2 then
lb = 'RightMousebutton'
end
jb.InputEnded:Once(function(lc)
if (lc.KeyCode.Name == lb or lb == 'LeftMousebutton' and lc.UserInputType == Enum.UserInputType.MouseButton1 or lb == 'RightMousebutton' and lc.UserInputType == Enum.UserInputType.MouseButton2) and not dt.Unloaded then
Mf = false
G.Value = lb
Ad.Text = dt.Utilities:Prettify(G.Value)
dt:SafeCallback(G.ChangedCallback, lc.KeyCode or lc.UserInputType)
dt:SafeCallback(G.Changed, lc.KeyCode or lc.UserInputType)
end
end)
end)
end
end)
Me.AddSignal(jb.InputBegan, function(tA)
if not Mf and not jb:GetFocusedTextBox() then
if G.Mode == 'Toggle' then
local oG = G.Value
if oG == 'LeftMousebutton' or oG == 'RightMousebutton' then
if oG == 'LeftMousebutton' and tA.UserInputType == Enum.UserInputType.MouseButton1 or oG == 'RightMousebutton' and tA.UserInputType == Enum.UserInputType.MouseButton2 then
G.Toggled = not G.Toggled
G:DoClick()
end
elseif tA.UserInputType == Enum.UserInputType.Keyboard then
if tA.KeyCode.Name == oG or tA.KeyCode == oG then
G.Toggled = not G.Toggled
G:DoClick()
end
end
end
end
end)
G:SetValue(G.Value)
dt.Options[ahi] = G
G.Instance = ty
return setmetatable(G, {
__newindex = function(aLs, ahm, ahn)
if ahm == 'Value' then
task.spawn(G.SetValue, G, ahn)
end
rawset(aLs, ahm, ahn)
end
})
end
return tx
end)()
end,




[19] = function()
local bjg, aLt, Mh = g(19)
return (function(...)
local Mi = aLt.Parent.Parent
local fH, tB, aLu, tC = Mh(Mi.Modules.Creator), Mh(Mi.Modules.Layout), Mi.Components, {}
local ef = fH.New
tC.__index = tC
tC.__type = 'Paragraph'

function tC:New(Ag, aLv)
local tD = self.Library
local tE = typeof(Ag) == 'string' and Ag or nil
local T = typeof(Ag) == 'table' and Ag or aLv
assert(typeof(T) == 'table' and T.Title, 'Paragraph - Missing Title')
T.Content = T.Content ~= nil and T.Content or (T.Description or '')

local fI = tB.IsMobile
local oH = T.Avatar ~= nil and T.Avatar or T.Image
local Mj = oH ~= nil or T.Fallback ~= nil or T.Status ~= nil or T.ShowAvatar == true
local tF = tonumber(T.AvatarSize or T.ImageSize) or (fI and 38 or 46)
local aho = T.AvatarCorner or T.ImageCorner
local ahp = aho == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(aho) or 10)
local Ah = tostring(T.ImageSide or 'Left'):lower()

local oI = T.PopoutImage or (T.Popout == true and (fH.FindCompanionCutoutPath(oH or '') or oH) or nil)
local Mk = (typeof(oI) == 'string' and oI ~= '') or T.Popout == true
local Ml = Mk and (tonumber(T.PopoutHeight) or (fI and 18 or 26)) or 0

local Ai = fI and tB.Card.LeftInset or 16
if Mj and Ah == 'right' then
Ai += tF + 12
elseif Mk and tostring(T.PopoutSide or 'Right'):lower() == 'right' then
Ai += (fI and 64 or 86)
end

local ah = {
Value = T.Content,
Callback = T.Callback or function(bjh) end,
Type = 'Paragraph'
}

local aG = Mh(aLu.Element)(T.Title, ah.Value, self.Container, false, {
AutoTitleHeight = true,
LabelRightReserve = Ai,
TitleAlignment = T.TitleAlignment == 'Middle' and 'Center' or T.TitleAlignment,
DescriptionAlignment = T.ContentAlignment == 'Middle' and 'Center' or T.ContentAlignment,
Icon = (not Mj) and T.Icon or nil
})
aG.Frame.BackgroundTransparency = 0.88
aG.Border.Transparency = 0.48

local oJ = aG.Frame
local Mm = nil
if Mk then
oJ = ef('Frame', {
Name = tE or 'ParagraphPopoutRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
aG.Frame.Parent = oJ
aG.Frame.Position = UDim2.fromOffset(0, Ml)
Mm = ef('ImageLabel', {
Name = 'ParagraphPopoutImg',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = oJ
})
local function ahq()
if oJ.Parent and aG.Frame.Parent then
oJ.Size = UDim2.new(1, 0, 0, aG.Frame.AbsoluteSize.Y + Ml)
end
end
fH.AddSignal(aG.Frame:GetPropertyChangedSignal('AbsoluteSize'), ahq)
task.defer(ahq)
local ahr = fH.BindSmartPopoutLayout(aG.Frame, nil, Mm, {
PopoutHeight = Ml,
PopoutRaw = oI or '',
PopoutMode = 'Standalone',
Side = T.PopoutSide or 'Right'
})
if oI and oI ~= '' then
fH.ApplyImageSource(Mm, oI, T.PopoutCacheKey, nil, ahr)
task.defer(ahr)
end
end

if T.Verified then
fH.SetVerifiedBadge(aG.TitleLabel, true, fI and 13 or 15)
end

local tG, ahs, aht, Aj
local function Mn()
if tG then
return
end
local Ak = tB.Card.LeftInset
if Ah ~= 'right' then
local ahu = tF + 12
aG.LabelHolder.Position = UDim2.fromOffset(Ak + ahu, 0)
aG.LabelHolder.Size = UDim2.new(1, -(Ak + ahu + Ai), 0, 0)
end
ef('UISizeConstraint', {
MinSize = Vector2.new(0, tF + (fI and 14 or 20)),
Parent = aG.Frame
})
tG = ef('Frame', {
Name = 'ParagraphImageWrap',
AnchorPoint = Ah == 'right' and Vector2.new(1, 0) or Vector2.new(0, 0),
Position = Ah == 'right' and UDim2.new(1, -Ak, 0, tB.Card.TopInset) or UDim2.fromOffset(Ak, tB.Card.TopInset),
Size = UDim2.fromOffset(tF, tF),
BackgroundColor3 = T.AccentColor or Color3.fromRGB(36, 42, 56),
BackgroundTransparency = 0.15,
ZIndex = 3,
Parent = aG.Frame
}, {
ef('UICorner', {CornerRadius = ahp}),
ef('UIStroke', {Thickness = 1.2, Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}})
})
aht = ef('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(T.Fallback or ''),
TextColor3 = Color3.new(1, 1, 1),
TextSize = fI and 13 or 15,
ZIndex = 3,
Parent = tG
})
ahs = ef('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 4,
Parent = tG
}, {ef('UICorner', {CornerRadius = ahp})})
end

function ah:SetImage(aLw, aLx)
Mn()
fH.ApplyImageSource(ahs, aLw, aLx or T.AvatarCacheKey, aht)
end
ah.SetAvatar = ah.SetImage

function ah:SetStatus(aLy)
Mn()
local Al = fH.ResolveStatusInfo(aLy)
if not Aj then
local ahv = fI and 10 or 12
Aj = ef('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 2, 1, 2),
Size = UDim2.fromOffset(ahv, ahv),
BackgroundColor3 = Al or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = tG
}, {
ef('UICorner', {CornerRadius = UDim.new(1, 0)}),
ef('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
Aj.Visible = Al ~= nil
if Al then
Aj.BackgroundColor3 = Al
end
end

function ah:SetVerified(aLz)
fH.SetVerifiedBadge(aG.TitleLabel, aLz, fI and 13 or 15)
end

if Mj then
Mn()
if oH and oH ~= '' then
ah:SetImage(oH)
end
if T.Status ~= nil then
ah:SetStatus(T.Status)
end
end

aG.LabelHolder.UIListLayout.Padding = UDim.new(0, fI and 3 or 4)
aG.TitleLabel.LayoutOrder = 1
aG.DescLabel.LayoutOrder = 2
local Mo = fH.CreateStatusBarsController(aG.LabelHolder, 3)
if typeof(T.Bars) == 'table' then
Mo:SetBars(T.Bars)
end

function ah:SetBars(aLA)
Mo:SetBars(aLA)
end

function ah:SetTitle(aLB)
aG:SetTitle(aLB)
end

function ah:OnChanged(ahw)
ah.Changed = ahw
tD:SafeCallback(ahw, ah.Value, ah.Value)
end

function ah:SetContent(tH)
tH = tH == nil and '' or tostring(tH)
rawset(ah, 'Value', tH)
aG:SetDesc(tH)
aG.Frame.BackgroundTransparency = 0.88
aG.Border.Transparency = 0.48
if typeof(ah.Callback) == 'function' then
tD:SafeCallback(ah.Callback, ah.Value)
end
if typeof(ah.Changed) == 'function' then
tD:SafeCallback(ah.Changed, ah.Value)
end
end

function ah:SetValue(aLC)
ah:SetContent(aLC)
end

function ah:Destroy()
oJ:Destroy()
if tE then
tD.Options[tE] = nil
end
end

ah:SetValue(ah.Value)
if tE then
tD.Options[tE] = ah
end
ah.Instance = aG
ah.BarsController = Mo
return setmetatable(ah, {
__newindex = function(aLD, ahx, ahy)
if ahx == 'Value' then
task.spawn(ah.SetValue, ah, ahy)
end
rawset(aLD, ahx, ahy)
end
})
end
return tC
end)()
end,




[20] = function()
local bji, aLE, Mp = g(20)
return (function(...)
local ahz, Mq = game:GetService'UserInputService', aLE.Parent.Parent
local ld, du = Mp(Mq.Modules.Creator), Mp(Mq.Modules.Layout)
local dv, aLF, tI = ld.New, Mq.Components, {}
tI.__index = tI
tI.__type = 'Slider'

function tI:New(ahA, cP)
local le = self.Library
assert(cP.Max, 'Slider - Missing maximum value.')
local J, Am, jd = {
Value = nil,
Min = typeof(cP.Min) == 'number' and cP.Min or 0,
Max = cP.Max,
Rounding = typeof(cP.Rounding) == 'number' and cP.Rounding or 0,
Callback = typeof(cP.Callback) == 'function' and cP.Callback or function(bjj, bjk) end,
Changed = cP.Changed or function() end,
Type = 'Slider'
}, false, Mp(aLF.Element)(cP.Title or 'Slider', cP.Description, self.Container, false, {LabelRightReserve = du.IsMobile and 136 or 212, Icon = cP.Icon})
J.SetTitle = jd.SetTitle
J.SetDesc = jd.SetDesc
local An = du.IsMobile and 18 or 14
local Mr = math.floor(An / 2)
local Ms = dv('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, -Mr, 0.5, 0),
Size = UDim2.fromOffset(An, An),
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {dv('UICorner', {CornerRadius = UDim.new(1, 0)})})
local Mt, ahB, Ao = dv('Frame', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Mr, 0),
Size = UDim2.new(1, -An, 1, 0)
}, {Ms}), dv('Frame', {Size = UDim2.new(0, 0, 1, 0), ThemeTag = {BackgroundColor3 = 'Accent'}}, {dv('UICorner', {CornerRadius = UDim.new(1, 0)})}), dv('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = 'Value',
ClearTextOnFocus = true,
TextSize = du.IsMobile and 10 or 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Right,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Size = UDim2.new(0, du.IsMobile and 44 or 100, 0, du.Card.TitleHeight),
Position = UDim2.new(0, du.IsMobile and -10 or -6, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
ZIndex = 7,
ThemeTag = {TextColor3 = 'SubText'}
})
local Mu = dv('TextButton', {
Name = 'TouchHitbox',
Text = '',
AutoButtonColor = false,
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, du.IsMobile and 28 or 18, 0, du.IsMobile and 44 or 28),
ZIndex = 6
})
dv('Frame', {
Size = UDim2.new(1, 0, 0, du.IsMobile and 6 or 4),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -du.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 0.4,
Parent = jd.Frame,
ThemeTag = {BackgroundColor3 = 'SliderRail'}
}, {
dv('UICorner', {CornerRadius = UDim.new(1, 0)}),
dv('UISizeConstraint', {MaxSize = Vector2.new(du.IsMobile and 88 or 150, math.huge)}),
Ao,
ahB,
Mt,
Mu
})
local tJ, Mv = nil, {}
local function aLG()
for Ap in next, Mv do
if Ap and Ap.Parent then
Ap.ScrollingEnabled = true
end
Mv[Ap] = nil
end
end
local function Mw()
if Am then
Am = false
tJ = nil
aLG()
end
end
local function ahC(aLH)
local ahD = Mt.AbsoluteSize.X
if ahD <= 0 then
return
end
local aLI = math.clamp((aLH - Mt.AbsolutePosition.X) / ahD, 0, 1)
J:SetValue(J.Min + ((J.Max - J.Min) * aLI))
end
local function ahE(tK)
if J.Locked then
return
end
if tK.UserInputType == Enum.UserInputType.MouseButton1 or tK.UserInputType == Enum.UserInputType.Touch then
Am = true
tJ = tK
if tK.UserInputType == Enum.UserInputType.Touch then
local lf = jd.Frame and jd.Frame.Parent
while lf do
if lf:IsA('ScrollingFrame') and lf.ScrollingEnabled then
Mv[lf] = true
lf.ScrollingEnabled = false
end
lf = lf.Parent
end
end
ahC(tK.Position.X)
end
end
ld.AddSignal(Mu.InputBegan, ahE)
ld.AddSignal(Ms.InputBegan, ahE)
ld.AddSignal(Mu.InputEnded, function(Mx)
if Mx == tJ or Mx.UserInputType == Enum.UserInputType.MouseButton1 or Mx.UserInputType == Enum.UserInputType.Touch then
Mw()
end
end)
ld.AddSignal(ahz.InputEnded, function(My)
if My == tJ or My.UserInputType == Enum.UserInputType.MouseButton1 or My.UserInputType == Enum.UserInputType.Touch then
Mw()
end
end)

function J:OnChanged(ahF)
J.Changed = ahF
le:SafeCallback(ahF, J.Value, J.Value)
end

function J:SetValue(ahG)
local ahH = self.Value or ahG
rawset(self, 'Value', le.Utilities:Round(math.clamp(ahG, J.Min, J.Max), J.Rounding))
Ms.Position = UDim2.new((self.Value - J.Min) / (J.Max - J.Min), -Mr, 0.5, 0)
ahB.Size = UDim2.fromScale((self.Value - J.Min) / (J.Max - J.Min), 1)
Ao.Text = tostring(self.Value)
if typeof(J.Callback) == 'function' then
le:SafeCallback(J.Callback, self.Value, ahH)
end
if typeof(J.Changed) == 'function' then
le:SafeCallback(J.Changed, self.Value, ahH)
end
end
ld.AddSignal(ahz.InputChanged, function(Aq)
if Am and (Aq == tJ or Aq.UserInputType == Enum.UserInputType.MouseMovement or Aq.UserInputType == Enum.UserInputType.Touch) then
ahC(Aq.Position.X)
end
end)
ld.AddSignal(Ao.FocusLost, function()
J:SetValue(tonumber(Ao.Text) or J.Value)
end)

function J:Destroy()
Mw()
jd:Destroy()
le.Options[ahA] = nil
end

function J:Lock(bjl)
if J.Locked then
return
end
J.Locked = true
if not J.LockOverlay then
local ahI = du.IsMobile and 16 or 20
J.LockOverlay = dv('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = jd.Frame
}, {dv('UICorner', {CornerRadius = UDim.new(0, du.Card.Radius)})})
J.LockIcon = dv('ImageLabel', {
Size = UDim2.fromOffset(ahI, ahI),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = J.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
le.Utilities.Icons:SetIcon(J.LockIcon, 'lock')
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
J:SetValue(typeof(cP.Default) == 'number' and cP.Default or J.Min)
le.Options[ahA] = J
J.Instance = jd
return setmetatable(J, {
__newindex = function(aLJ, ahJ, ahK)
if ahJ == 'Value' then
task.spawn(J.SetValue, J, ahK)
end
rawset(aLJ, ahJ, ahK)
end
})
end
return tI
end)()
end,




[21] = function()
local bjm, aLK, Mz = g(21)
return (function(...)
local Ar, je, MA = game:GetService'TweenService', game:GetService'UserInputService', aLK.Parent.Parent
local lg, bs = Mz(MA.Modules.Creator), Mz(MA.Modules.Layout)
local bT, aLL, tL = lg.New, MA.Components, {}
tL.__index = tL
tL.__type = 'Toggle'

function tL:New(ahL, lh)
local ce = self.Library
assert(lh.Title, 'Toggle - Missing Title')
local D, hc = {
Value = lh.Default or lh.Value or false,
Callback = lh.Callback or function(bjn) end,
Type = 'Toggle',
ParticleToken = 0
}, Mz(aLL.Element)(lh.Title, lh.Description, self.Container, true, {LabelRightReserve = bs.Card.ToggleLabelRightReserve, Icon = lh.Icon})
D.SetTitle = hc.SetTitle
D.SetDesc = hc.SetDesc
local aLM, ahM = bs.IsMobile and 30 or 36, bs.IsMobile and 16 or 18
local ahN, aLN = bs.IsMobile and 12 or 14, bs.IsMobile and 16 or 19
local As, ahO, ahP = (bT('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(ahN, ahN),
Position = UDim2.new(0, 2, 0.5, 0),
BackgroundTransparency = 0.35,
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'ToggleSlider'}
}, {bT('UICorner', {CornerRadius = UDim.new(1, 0)})})), bT('UIStroke', {Transparency = 0.5, ThemeTag = {Color = 'ToggleSlider'}}), (bT('Frame', {
Size = UDim2.new(1, -(bs.Card.ParticleInset * 2), 1, -(bs.Card.ParticleInset * 2)),
Position = UDim2.fromOffset(bs.Card.ParticleInset, bs.Card.ParticleInset),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 0,
Parent = hc.Frame
}, {bT('UICorner', {CornerRadius = UDim.new(0, bs.Card.Radius - 2)})}))
local ahQ, At = (bT('Frame', {
Size = UDim2.fromOffset(aLM, ahM),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bs.Card.TrailingInset, 0.5, 0),
Parent = hc.Frame,
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {bT('UICorner', {CornerRadius = UDim.new(0, math.floor(ahM / 2))}), ahO, As})), {}

local function aLO(aLP, aLQ)
for _, aLR in next, At do
Ar:Create(aLR, TweenInfo.new(aLQ, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = aLP}):Play()
end
end

local function aLS(hd, ahR)
task.spawn(function()
while D.ParticleToken == ahR and D.Value and hd.Parent do
local ahS = ahP.AbsoluteSize
local ahT, ahU = math.max(18, math.floor(ahS.X) - 10), math.max(18, math.floor(ahS.Y) - 10)
local ahV = math.random(8, ahT)
local aLT, ahW = math.clamp(ahV + math.random(18, 34), 8, ahT), math.random(8, ahU)
local aLU, aLV, MB = math.clamp(ahW + math.random(-6, 6), 8, ahU), math.random(45, 68) / 100, math.random(18, 30) / 10
hd.Visible = true
hd.Position = UDim2.fromOffset(ahV, ahW)
hd.BackgroundTransparency = 1
Ar:Create(hd, TweenInfo.new(MB, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(aLT, aLU), BackgroundTransparency = aLV}):Play()
task.wait(MB * 0.6)
if D.ParticleToken ~= ahR or not D.Value or not hd.Parent then
break
end
Ar:Create(hd, TweenInfo.new(MB * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
task.wait(math.random(10, 24) / 100)
end
if hd.Parent then
hd.BackgroundTransparency = 1
end
end)
end
for aLW = 1, 6 do
local ahX = math.random(1, 2) + (aLW % 3 == 0 and 1 or 0)
local aLX = (bT('Frame', {
Size = UDim2.fromOffset(ahX, ahX),
Position = UDim2.fromOffset(math.random(8, 36), math.random(8, 24)),
BackgroundColor3 = Color3.fromRGB(234, 247, 255),
BackgroundTransparency = 1,
Visible = true,
Parent = ahP,
ZIndex = 0
}, {bT('UICorner', {CornerRadius = UDim.new(1, 0)})}))
At[#At + 1] = aLX
end

local function aLY(aLZ)
D.ParticleToken += 1
local aMa = D.ParticleToken
if not aLZ then
aLO(1, 0.15)
return
end
for _, aMb in next, At do
aLS(aMb, aMa)
end
end

function D:OnChanged(ahY)
D.Changed = ahY
ce:SafeCallback(ahY, D.Value, D.Value)
end

function D:SetValue(MC)
MC = not not MC
rawset(D, 'Value', MC)
lg.OverrideTag(ahO, {Color = D.Value and 'Accent' or 'ToggleSlider'})
lg.OverrideTag(As, {BackgroundColor3 = D.Value and 'ToggleToggled' or 'ToggleSlider'})
As:TweenPosition(UDim2.new(0, D.Value and aLN or 2, 0.5, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quint, 0.25, true)
Ar:Create(ahQ, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = D.Value and 0.08 or 1}):Play()
As.BackgroundTransparency = D.Value and 0 or 0.35
aLY(D.Value)
if typeof(D.Callback) == 'function' then
ce:SafeCallback(D.Callback, D.Value)
end
if typeof(D.Changed) == 'function' then
ce:SafeCallback(D.Changed, D.Value)
end
end

function D:Destroy()
D.ParticleToken += 1
hc:Destroy()
ce.Options[ahL] = nil
end

function D:Lock(bjo)
if D.Locked then
return
end
D.Locked = true
if not D.LockOverlay then
local ahZ = bs.IsMobile and 16 or 20
D.LockOverlay = bT('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = hc.Frame
}, {bT('UICorner', {CornerRadius = UDim.new(0, bs.Card.Radius)})})
D.LockIcon = bT('ImageLabel', {
Size = UDim2.fromOffset(ahZ, ahZ),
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
lg.AddSignal(hc.Frame.MouseButton1Click, function()
if D.Locked then
return
end
D:SetValue(not D.Value)
end)
D.Keybind = setmetatable({}, {
__call = function(bjp, aia, aib, tM)
local bi, MD = {
Value = tM.Default or tM.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = tM.Mode or 'Toggle',
Type = 'Keybind',
Callback = tM.Callback or function(bjq) end,
ChangedCallback = tM.ChangedCallback or function(bjr) end,
Instance = nil
}, false
local ME = bT('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = ce.Utilities:Prettify(bi.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bs.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, bs.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local aic = bs.IsMobile and 6 or 8
local jf = bT('TextButton', {
Size = UDim2.fromOffset(0, bs.Card.ControlHeight),
Position = UDim2.new(1, -bs.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = hc.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
bT('UICorner', {CornerRadius = UDim.new(0, bs.Card.ControlCornerRadius)}),
bT('UIPadding', {PaddingLeft = UDim.new(0, aic), PaddingRight = UDim.new(0, aic)}),
bT('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
ME
})
bi.Instance = setmetatable({CreatedAt = tick()}, {
__index = function(aid, MF)
if rawget(aid, MF) then
return rawget(aid, MF)
else
return jf[MF]
end
end
})

local function aMc()
ahQ.Position = UDim2.new(1, jf.Position.X.Offset - jf.AbsoluteSize.X - bs.Card.ControlGap, 0.5, 0)
end

function bi:GetState()
if je:GetFocusedTextBox() and self.Mode ~= 'Always' then
return false
end
if self.Mode == 'Always' then
return true
elseif self.Mode == 'Hold' then
if self.Value == 'None' then
return false
end
local Au = self.Value
if Au == 'LeftMousebutton' or Au == 'RightMousebutton' then
return Au == 'LeftMousebutton' and je:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or Au == 'RightMousebutton' and je:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return je:IsKeyDown(Enum.KeyCode[self.Value])
end
else
return self.Toggled
end
end

function bi:SetValue(MG, MH)
MG = MG or self.Value
MH = MH or self.Mode
self.Value = MG
self.Mode = MH
ME.Text = ce.Utilities:Prettify(self.Value)
end

function bi:OnClick(aMd)
self.Clicked = aMd
end

function bi:OnChanged(aie)
self.Changed = aie
ce:SafeCallback(aie, self.Value, self.Value)
end

function bi:DoClick()
D:SetValue(not D.Value)
if typeof(self.Callback) == 'function' then
ce:SafeCallback(self.Callback, self.Value)
end
if typeof(self.Clicked) == 'function' then
ce:SafeCallback(self.Clicked, self.Value)
end
end

function bi:Destroy()
jf.Size = UDim2.new()
jf.Position = UDim2.new()
jf:Destroy()
ce.Options[aib] = nil
end
lg.AddSignal(jf.InputBegan, function(aif)
if aif.UserInputType == Enum.UserInputType.MouseButton1 or aif.UserInputType == Enum.UserInputType.Touch then
MD = true
ME.Text = '...'
wait(0.2)
je.InputBegan:Once(function(Av)
local li
if Av.UserInputType == Enum.UserInputType.Keyboard then
li = Av.KeyCode.Name
elseif Av.UserInputType == Enum.UserInputType.MouseButton1 then
li = 'LeftMousebutton'
elseif Av.UserInputType == Enum.UserInputType.MouseButton2 then
li = 'RightMousebutton'
end
je.InputEnded:Once(function(lj)
if (lj.KeyCode.Name == li or li == 'LeftMousebutton' and lj.UserInputType == Enum.UserInputType.MouseButton1 or li == 'RightMousebutton' and lj.UserInputType == Enum.UserInputType.MouseButton2) and not ce.Unloaded then
MD = false
bi:SetValue(li)
ce:SafeCallback(aia.ChangedCallback, lj.KeyCode or lj.UserInputType)
ce:SafeCallback(aia.Changed, lj.KeyCode or lj.UserInputType)
end
end)
end)
end
end)
lg.AddSignal(je.InputBegan, function(tN)
if not MD and not je:GetFocusedTextBox() then
if bi.Mode == 'Toggle' then
local oK = bi.Value
if oK == 'LeftMousebutton' or oK == 'RightMousebutton' then
if oK == 'LeftMousebutton' and tN.UserInputType == Enum.UserInputType.MouseButton1 or oK == 'RightMousebutton' and tN.UserInputType == Enum.UserInputType.MouseButton2 then
bi.Toggled = not bi.Toggled
bi:DoClick()
end
elseif tN.UserInputType == Enum.UserInputType.Keyboard then
if tN.KeyCode.Name == oK or tN.KeyCode == oK then
bi.Toggled = not bi.Toggled
bi:DoClick()
end
end
end
end
end)
lg.AddSignal(jf:GetPropertyChangedSignal'AbsoluteSize', aMc)
ce.Options[aib] = bi
D.Keybind = bi
return setmetatable(D.Keybind, {
__newindex = function(aMe, aig, aih)
if aig == 'Value' then
task.spawn(bi.SetValue, bi, aih)
end
rawset(aMe, aig, aih)
end
})
end
})
D:SetValue(D.Value)
ce.Options[ahL] = D
D.Instance = hc
return setmetatable(D, {
__newindex = function(aMf, aii, aij)
if aii == 'Value' then
task.spawn(D.SetValue, D, aij)
end
rawset(aMf, aii, aij)
end
})
end
return tL
end)()
end,




[23] = function()
local bjs, MI, MJ = g(23)
return (function(...)
local Aw = {
AcrylicBlur = MJ(MI.AcrylicBlur),
CreateAcrylic = MJ(MI.CreateAcrylic),
AcrylicPaint = MJ(MI.AcrylicPaint)
}

function Aw.init()
if getgenv().AcrylicController then
return
end
local tO = Instance.new'DepthOfFieldEffect'
tO.FarIntensity = 0
tO.InFocusRadius = 0.1
tO.NearIntensity = 1
local MK = {}
getgenv().AcrylicController = {ActiveModels = {}}
getgenv().AcrylicController.Enable = function()
for _, aMg in next, MK do
aMg.Enabled = false
end
tO.Parent = game:GetService'Lighting'
end
getgenv().AcrylicController.Disable = function()
for _, aik in next, MK do
aik.Enabled = aik.enabled
end
tO.Parent = nil
end
getgenv().AcrylicController.Update = function()
local ML = 0
for _, aMh in next, getgenv().AcrylicController.ActiveModels do
if aMh then
ML = ML + 1
end
end
if ML > 0 then
getgenv().AcrylicController.Enable()
else
getgenv().AcrylicController.Disable()
end
end

local function aMi()
local function ail(MM)
if MM:IsA'DepthOfFieldEffect' then
MK[MM] = {enabled = MM.Enabled}
end
end
for _, aMj in next, game:GetService'Lighting':GetChildren() do
ail(aMj)
end
if game:GetService'Workspace'.CurrentCamera then
for _, aMk in next, game:GetService'Workspace'.CurrentCamera:GetChildren() do
ail(aMk)
end
end
end
aMi()
getgenv().AcrylicController.Enable()
Aw.Enable = getgenv().AcrylicController.Enable
Aw.Disable = getgenv().AcrylicController.Disable
end
return Aw
end)()
end,




[24] = function()
local bjt, MN, MO = g(24)
return (function(...)
local aMl = MN.Parent.Parent.Parent
local Ax, aMm, MP, aMn = MO(aMl.Modules.Creator), MO(MN.Parent.CreateAcrylic), unpack(MO(MN.Parent.Utils))
local aim = Instance.new('Folder', game:GetService'Workspace'.CurrentCamera)

local function aMo(tP)
local lk = {}
tP = tP or 0.001
local oL, oM = {topLeft = Vector2.new(), topRight = Vector2.new(), bottomRight = Vector2.new()}, aMm()
local ain = oM:FindFirstChildWhichIsA'SpecialMesh'
oM.Parent = aim

local function aMp(aio, MQ)
oL.topLeft = MQ
oL.topRight = MQ + Vector2.new(aio.X, 0)
oL.bottomRight = MQ + aio
end

local function tQ()
local aip = game:GetService'Workspace'.CurrentCamera
local MR, aMq, aMr, aMs = (aip and {(aip.CFrame)} or {(CFrame.identity)})[1], oL.topLeft, oL.topRight, oL.bottomRight
local aiq, air, ais = MP(aMq, tP), MP(aMr, tP), MP(aMs, tP)
local aMt, aMu = (air - aiq).Magnitude, (air - ais).Magnitude
oM.CFrame = CFrame.fromMatrix((aiq + ais) / 2, MR.XVector, MR.YVector, MR.ZVector)
if ain then
ain.Scale = Vector3.new(aMt, aMu, 0)
end
end

local function aMv(ait)
local Ay = aMn()
local aMw, aMx = ait.AbsoluteSize - Vector2.new(Ay, Ay), ait.AbsolutePosition + Vector2.new(Ay / 2, Ay / 2)
aMp(aMw, aMx)
task.spawn(tQ)
end

local function aMy()
local Az = game:GetService'Workspace'.CurrentCamera
if not Az then
return
end
lk[#lk + 1] = Az:GetPropertyChangedSignal'CFrame':Connect(tQ)
lk[#lk + 1] = Az:GetPropertyChangedSignal'ViewportSize':Connect(tQ)
lk[#lk + 1] = Az:GetPropertyChangedSignal'FieldOfView':Connect(tQ)
task.spawn(tQ)
end
oM.Destroying:Connect(function()
for _, aMz in lk do
pcall(function()
aMz:Disconnect()
end)
end
local MS = getgenv().AcrylicController
if MS then
MS.ActiveModels[oM] = nil
MS.Update()
end
end)
aMy()
return aMv, oM
end
return function(aMA)
local oN, aiu, AA = {}, aMo(aMA)
local tR = Ax.New('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
Ax.AddSignal(tR:GetPropertyChangedSignal'AbsolutePosition', function()
aiu(tR)
end)
Ax.AddSignal(tR:GetPropertyChangedSignal'AbsoluteSize', function()
aiu(tR)
end)
oN.AddParent = function(aiv)
Ax.AddSignal(aiv:GetPropertyChangedSignal'Visible', function()
oN.SetVisibility(aiv.Visible)
end)
end
oN.SetVisibility = function(MT)
AA.Transparency = MT and 0.98 or 1
AA.Parent = MT and aim or nil
local MU = getgenv().AcrylicController
if MU then
MU.ActiveModels[AA] = MT or nil
MU.Update()
end
end
oN.Frame = tR
oN.Model = AA
return oN
end
end)()
end,




[25] = function()
local bju, aiw, MV = g(25)
return (function(...)
local aix = aiw.Parent.Parent.Parent
local AB, aMB = MV(aix.Modules.Creator), MV(aiw.Parent.AcrylicBlur)
local aW = AB.New
local aMC = game:GetService('RunService')
return function(bjv)
local l = {}
l.CustomBackground = aW('ImageLabel', {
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
}, {aW('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.CustomVideo = aW('VideoFrame', {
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
l.VideoCanvas = aW('CanvasGroup', {
Name = 'VideoCanvas',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
GroupTransparency = 0,
Visible = false,
ZIndex = 1
}, {
aW('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.CustomVideo
})
l.BackgroundClip = aW('Frame', {
Name = 'BackgroundClip',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 1
}, {
aW('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.CustomBackground,
l.VideoCanvas
})
l.GradientFrame = aW('Frame', {
Name = 'GradientFrame',
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0.4,
Size = UDim2.fromScale(1, 1),
ZIndex = 2
}, {
aW('UICorner', {CornerRadius = UDim.new(0, 8)}),
aW('UIGradient', {Rotation = 90, ThemeTag = {Color = 'AcrylicGradient'}})
})
l.FineNoiseLabel = aW('ImageLabel', {
Image = 'rbxassetid://9968344105',
ImageTransparency = 0.98,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.new(0, 128, 0, 128),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = 2
}, {aW('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.NoiseLabel = aW('ImageLabel', {
Image = 'rbxassetid://9968344227',
ImageTransparency = 0.9,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.new(0, 128, 0, 128),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = 2,
ThemeTag = {ImageTransparency = 'AcrylicNoise'}
}, {aW('UICorner', {CornerRadius = UDim.new(0, 8)})})
l.Frame = aW('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 0.9,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BorderSizePixel = 0
}, {
aW('ImageLabel', {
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
aW('UICorner', {CornerRadius = UDim.new(0, 8)}),
l.BackgroundClip,
aW('Frame', {
BackgroundTransparency = 0.45,
Size = UDim2.fromScale(1, 1),
Name = 'Background',
ZIndex = 2,
ThemeTag = {BackgroundColor3 = 'AcrylicMain'}
}, {aW('UICorner', {CornerRadius = UDim.new(0, 8)})}),
l.GradientFrame,
l.FineNoiseLabel,
l.NoiseLabel,
aW('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3}, {
aW('UICorner', {CornerRadius = UDim.new(0, 8)}),
aW('UIStroke', {Transparency = 0.5, Thickness = 1, ThemeTag = {Color = 'AcrylicBorder'}})
})
})

local he = 'none'
local hf = Enum.ScaleType.Crop
local dw = nil
local AC = false
local jg = nil
local tS = 1
local oO = 0
local AD = nil

local function aMD()
if jg then
jg:Disconnect()
jg = nil
end
tS = 1
oO = 0
end

local function AE()
if he ~= 'video' or not l.BackgroundClip or not l.BackgroundClip.Parent then
return
end
local aiy = l.BackgroundClip.AbsoluteSize
local aiz, aiA = math.max(1, aiy.X), math.max(1, aiy.Y)
if hf == Enum.ScaleType.Stretch or hf == Enum.ScaleType.Tile then
l.CustomVideo.Size = UDim2.fromScale(1, 1)
return
end
local oP = l.CustomVideo.Resolution
local MW = (oP and oP.X > 0) and oP.X or 16
local MX = (oP and oP.Y > 0) and oP.Y or 9
local aiB = (hf == Enum.ScaleType.Fit) and math.min(aiz / MW, aiA / MX) or math.max(aiz / MW, aiA / MX)
l.CustomVideo.Size = UDim2.fromOffset(math.ceil(MW * aiB + 1), math.ceil(MX * aiB + 1))
end

local function aiC()
if he ~= 'atlas' or typeof(dw) ~= 'table' or not l.BackgroundClip.Parent then
return
end
local MY, MZ = dw.cellW or 1, dw.cellH or 1
local aiD = l.BackgroundClip.AbsoluteSize
local aiE, aiF = math.max(1, aiD.X), math.max(1, aiD.Y)
if hf == Enum.ScaleType.Stretch or hf == Enum.ScaleType.Tile then
l.CustomBackground.Size = UDim2.fromScale(1, 1)
else
local aiG = (hf == Enum.ScaleType.Fit) and math.min(aiE / MY, aiF / MZ) or math.max(aiE / MY, aiF / MZ)
l.CustomBackground.Size = UDim2.fromOffset(math.ceil(MY * aiG + 1), math.ceil(MZ * aiG + 1))
end
l.CustomBackground.ScaleType = Enum.ScaleType.Stretch
end

AB.AddSignal(l.BackgroundClip:GetPropertyChangedSignal('AbsoluteSize'), function()
AE()
aiC()
end)
AB.AddSignal(l.CustomVideo:GetPropertyChangedSignal('Resolution'), AE)
pcall(function()
if l.CustomVideo.Loaded then
AB.AddSignal(l.CustomVideo.Loaded, function()
AE()
syncPlaybackState()
end)
end
end)

local function Na()
if he == 'video' then
l.CustomVideo.Playing = not AC
elseif he == 'atlas' and typeof(dw) == 'table' then
if AC then
if jg then
jg:Disconnect()
jg = nil
end
elseif not jg then
local aiH = math.max(1, dw.cols or 1)
local aiI = dw.cellW or 1
local aiJ = dw.cellH or 1
local aME = math.max(1, dw.count or 1)
local aMF = dw.delays or {}
l.CustomBackground.ImageRectSize = Vector2.new(aiI, aiJ)
jg = aMC.Heartbeat:Connect(function(aMG)
if AC or he ~= 'atlas' or not l.CustomBackground.Parent then
return
end
oO = oO + math.min(aMG, 0.05)
local aiK = tonumber(aMF[tS]) or 0.08
if oO >= aiK then
oO = oO - aiK
tS = (tS % aME) + 1
local aiL = tS - 1
local aMH = aiL % aiH
local aMI = math.floor(aiL / aiH)
l.CustomBackground.ImageRectOffset = Vector2.new(aMH * aiI, aMI * aiJ)
end
end)
end
end
end

function l.SetPaused(aMJ)
AC = aMJ == true
Na()
end

function l.SetBackground(oQ, aiM, aiN)
if aiM then
hf = aiM
end
local Nb = typeof(aiN) == 'number' and math.clamp(aiN, 0, 1) or l.CustomBackground.ImageTransparency
local ll = typeof(oQ) == 'table' and oQ or {kind = (typeof(oQ) == 'string' and oQ ~= '') and 'image' or 'none', uri = typeof(oQ) == 'string' and oQ or ''}
local oR = ll.uri or ''
local Nc = (oR ~= '' and ll.kind) or 'none'

if AD then
AD:Disconnect()
AD = nil
end
aMD()

if Nc == 'video' then
he = 'video'
dw = ll
l.CustomBackground.Visible = false
l.CustomBackground.Image = ''
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.VideoCanvas.GroupTransparency = Nb
l.VideoCanvas.Visible = true
if l.CustomVideo.Video ~= oR then
l.CustomVideo.Video = oR
end
AE()
AD = l.CustomVideo:GetPropertyChangedSignal('TimeLength'):Connect(function()
local aiO = l.CustomVideo.TimeLength
if typeof(aiO) == 'number' and aiO > 30.5 then
l.SetBackground('', Enum.ScaleType.Crop, 0)
if typeof(l.OnVideoTooLong) == 'function' then
task.defer(l.OnVideoTooLong)
end
end
end)
Na()
elseif Nc == 'atlas' then
he = 'atlas'
dw = ll
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Image = oR
l.CustomBackground.ImageTransparency = Nb
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.new(ll.cellW or 1, ll.cellH or 1)
l.CustomBackground.Visible = true
aiC()
Na()
elseif Nc == 'image' and oR ~= '' then
he = 'image'
dw = ll
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.ScaleType = hf
if hf == Enum.ScaleType.Tile then
l.CustomBackground.TileSize = UDim2.fromOffset(128, 128)
end
l.CustomBackground.ImageTransparency = Nb
l.CustomBackground.Image = oR
l.CustomBackground.Visible = true
else
he = 'none'
dw = nil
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

function l.SetOverlayAlpha(aiP)
if typeof(aiP) == 'number' then
local Nd = math.clamp(aiP, 0.05, 1)
l.Frame.Background.BackgroundTransparency = Nd
l.GradientFrame.BackgroundTransparency = math.clamp(Nd + 0.12, 0.25, 1)
local aiQ = Nd < 0.90
if l.NoiseLabel then
l.NoiseLabel.Visible = aiQ
end
if l.FineNoiseLabel then
l.FineNoiseLabel.Visible = aiQ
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
local tT
if MV(aix).UseAcrylic then
tT = aMB()
tT.Frame.Parent = l.Frame
l.Model = tT.Model
l.AddParent = tT.AddParent
l.SetVisibility = tT.SetVisibility
end
return l
end
end)()
end,




[26] = function()
local bjw, aMK, aML = g(26)
return (function(...)
local aMM = aMK.Parent.Parent.Parent
local aiR = aML(aMM.Modules.Creator)

local function aMN()
local aMO = aiR.New('Part', {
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
aiR.New('SpecialMesh', {MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -1E-6)})
})
return aMO
end
return aMN
end)()
end,




[27] = function()
g(27)
return (function(...)
local function aMP(aMQ, aiS, aMR, aiT, aMS)
return (aMQ - aiS) * (aMS - aiT) / (aMR - aiS) + aiT
end

local function aMT(aiU, aMU)
local aiV = game:GetService'Workspace'.CurrentCamera:ScreenPointToRay(aiU.X, aiU.Y)
return aiV.Origin + aiV.Direction * aMU
end

local function aMV()
local aMW = game:GetService'Workspace'.CurrentCamera.ViewportSize.Y
return aMP(aMW, 0, 2560, 8, 56)
end
return {aMT, aMV}
end)()
end,




[28] = function()
local bjx, aMX, hg = g(28)
return (function(...)
local hh = aMX.Parent.Parent
local aMY, aMZ, am, AF, aNa = game:GetService'LocalizationService', game:GetService'Players', game:GetService'HttpService', game:GetService'TweenService', game:GetService'RunService'
local aiW, AG, bjy, Ne, tU = hg(hh.Themes), hg(hh.Packages.Flipper), hg(hh.Packages.Ripple), hg(hh.Packages.Signal), hg(hh.Modules.Media)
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
Changed = Ne.new()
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
FontChanged = Ne.new(),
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
Theme = {Updating = false, Updated = Ne.new(), AnimationId = 0, ActiveTweens = {}}
}

local function aNb(aNc, Nf)
if typeof(Nf) == 'table' and Nf.ThemeTag then
b.AddThemeObject(aNc, Nf.ThemeTag)
end
end

function b.AddSignal(aNd, aNe)
b.Signals[#b.Signals + 1] = aNd:Connect(aNe)
end

function b.Disconnect()
for aNf = #b.Signals, 1, -1 do
local aiX = table.remove(b.Signals, aNf)
if aiX then
aiX:Disconnect()
end
end
end

function b.GetThemeProperty(Ng)
local Nh = aiW[hg(hh).Theme]
if Nh and Nh[Ng] ~= nil then
return Nh[Ng]
end
return aiW['Dark'][Ng]
end

local function aiY(aiZ)
if typeof(aiZ) ~= 'Instance' then
return false
end
local hi = aiZ
while hi do
if hi:IsA('GuiObject') then
if not hi.Visible then
return false
end
elseif hi:IsA('ScreenGui') or hi:IsA('SurfaceGui') or hi:IsA('BillboardGui') then
return hi.Enabled
end
hi = hi.Parent
end
return true
end

local function aNg(tV, lm, aNh, aNi)
local tW = tV.Color
if typeof(tW) ~= 'ColorSequence' or typeof(lm) ~= 'ColorSequence' or #tW.Keypoints < 2 or #lm.Keypoints < 2 then
tV.Color = lm
return
end
local aNj, aNk = tW.Keypoints[1].Value, tW.Keypoints[#tW.Keypoints].Value
local aNl, aNm = lm.Keypoints[1].Value, lm.Keypoints[#lm.Keypoints].Value
local aja = 0
local tX
tX = aNa.RenderStepped:Connect(function(aNn)
if b.Theme.AnimationId ~= aNi or not tV.Parent then
if tX then
tX:Disconnect()
end
return
end
aja += aNn
local ajb = math.clamp(aja / aNh, 0, 1)
local ajc = AF:GetValue(ajb, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
tV.Color = ColorSequence.new(aNj:Lerp(aNl, ajc), aNk:Lerp(aNm, ajc))
if ajb >= 1 then
tV.Color = lm
if tX then
tX:Disconnect()
end
end
end)
end

function b.UpdateTheme(AH, Ni)
if typeof(AH) == 'Instance' and b.Registry[AH] then
for aNo, aNp in next, b.Registry[AH].Properties do
local ajd = b.GetThemeProperty(aNp)
if ajd ~= nil then
AH[aNo] = ajd
end
end
return
end
b.Theme.AnimationId = (b.Theme.AnimationId or 0) + 1
local aNq = b.Theme.AnimationId
for aje = #b.Theme.ActiveTweens, 1, -1 do
local ajf = b.Theme.ActiveTweens[aje]
b.Theme.ActiveTweens[aje] = nil
pcall(ajf.Cancel, ajf)
end

local ajg = b.GetThemeProperty'ElementTransparency'
for ajh = #b.TransparencyMotors, 1, -1 do
local oS = b.TransparencyMotors[ajh]
local AI = b.MotorOwners and b.MotorOwners[oS]
if AI ~= nil and not AI.Parent then
table.remove(b.TransparencyMotors, ajh)
pcall(oS.stop, oS)
elseif not Ni or (AI ~= nil and not aiY(AI)) then
oS:setGoal(AG.Instant.new(ajg))
oS:step(0)
else
oS:setGoal(AG.Spring.new(ajg, {frequency = 14, dampingRatio = 1}))
end
end

local aji = 0.16
local aNr = Ni and TweenInfo.new(aji, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or nil

for AJ, Nj in next, b.Registry do
if AJ and AJ.Parent then
local ln = Nj.Object
local aNs = Ni == true and aiY(ln)
if not aNs then
for aNt, aNu in next, Nj.Properties do
local ajj = b.GetThemeProperty(aNu)
if ajj ~= nil then
pcall(function()
ln[aNt] = ajj
end)
end
end
else
local ajk = b.MotorProperties and b.MotorProperties[ln]
local ajl = {}
local ajm = false
for Nk, aNv in next, Nj.Properties do
local tY = b.GetThemeProperty(aNv)
if tY ~= nil then
if ajk and ajk[Nk] then

else
local Nl = typeof(tY)
if Nl == 'Color3' or Nl == 'number' then
ajl[Nk] = tY
ajm = true
elseif Nl == 'ColorSequence' and ln:IsA('UIGradient') then
aNg(ln, tY, aji, aNq)
else
pcall(function()
ln[Nk] = tY
end)
end
end
end
end
if ajm then
local aNw, Nm = pcall(AF.Create, AF, ln, aNr, ajl)
if aNw and Nm then
b.Theme.ActiveTweens[#b.Theme.ActiveTweens + 1] = Nm
Nm:Play()
end
end
end
else
b.Registry[AJ] = nil
if b.MotorProperties then
b.MotorProperties[AJ] = nil
end
end
end
b.Theme.Updating = false
b.Theme.Updated:Fire()
end

function b.AddThemeObject(AK, aNx)
b.ThemeSeq += 1
local aNy = {Object = AK, Properties = aNx, Idx = b.ThemeSeq}
b.Registry[AK] = aNy
b.UpdateTheme(AK)
return AK
end

function b.OverrideTag(AL, ajn)
if not b.Registry[AL] then
return b.AddThemeObject(AL, ajn)
end
b.Registry[AL].Properties = ajn
b.UpdateTheme(AL)
end

local function ajo(tZ, ajp, AM)
if typeof(tZ) ~= 'Instance' or tZ:GetAttribute('IgnoreFontFamily') then
return
end
local AN = ajp and ajp.face
if not AN then
return
end
if not AM or AM == 'Default' or not b.FontPresets[AM] then
pcall(function()
tZ.FontFace = AN
end)
return
end
local ajq = Font.fromEnum(b.FontPresets[AM].Enum)
local aNz = pcall(function()
tZ.FontFace = Font.new(ajq.Family, AN.Weight, AN.Style)
end)
if not aNz then
pcall(function()
tZ.FontFace = ajq
end)
end
end

local function aNA(eS)
if typeof(eS) ~= 'Instance' or eS:GetAttribute('IgnoreFontFamily') then
return
end
if not (eS:IsA('TextLabel') or eS:IsA('TextButton') or eS:IsA('TextBox')) then
return
end
if not b.FontObjects[eS] then
local aNB, ajr = pcall(function()
return eS.FontFace
end)
if aNB and ajr then
b.FontObjects[eS] = {face = ajr}
end
end
if b.FontFamily ~= 'Default' and b.FontObjects[eS] then
ajo(eS, b.FontObjects[eS], b.FontFamily)
end
end

function b.New(ua, ub, aNC)
local lo = Instance.new(ua)
for ajs, aND in next, b.DefaultProperties[ua] or {} do

if ajs ~= 'Font' or not (ub and (ub.Font ~= nil or ub.FontFace ~= nil)) then
lo[ajs] = aND
end
end
for Nn, ajt in next, ub or {} do
if Nn == 'IgnoreFontFamily' then
lo:SetAttribute('IgnoreFontFamily', ajt and true or nil)
elseif Nn ~= 'ThemeTag' then
lo[Nn] = ajt
end
end
for _, aNE in next, aNC or {} do
aNE.Parent = lo
end
aNb(lo, ub)
if ua == 'TextLabel' or ua == 'TextButton' or ua == 'TextBox' then
aNA(lo)
end
return lo
end

local function aju(aNF, oT)
local aNG = (b.FontDelta or 0) * (oT.deltaScale or 1)
local ajv = math.clamp(math.floor(oT.base + aNG + 0.5), oT.minCap or 9, oT.maxCap or 26)
pcall(function()
aNF.TextSize = ajv
end)
if oT.onResize then
pcall(oT.onResize, ajv)
end
end

function b.BindFont(uc, aNH, lp)
if typeof(uc) ~= 'Instance' then
return uc
end
lp = typeof(lp) == 'table' and lp or {}
local ajw = {
base = tonumber(aNH) or 13,
minCap = lp.minCap,
maxCap = lp.maxCap,
deltaScale = lp.deltaScale,
onResize = lp.onResize
}
b.FontBindings[uc] = ajw
aju(uc, ajw)
return uc
end

function b.SetFontSize(aNI, aNJ)
local ud = math.clamp(math.floor((tonumber(aNI) or 14) + 0.5), 14, 20)
b.FontSize = ud
b.FontDelta = ud - 14
for ajx, aNK in next, b.FontBindings do
if typeof(ajx) == 'Instance' then
aju(ajx, aNK)
end
end
b.FontChanged:Fire(ud, b.FontFamily)
if not aNJ then
b.SaveSettings({MenuFontSize = ud})
end
return ud
end

function b.SetFontFamily(No, aNL)
local ue = (typeof(No) == 'string' and b.FontPresets[No]) and No or 'Default'
b.FontFamily = ue
for ajy, aNM in next, b.FontObjects do
if typeof(ajy) == 'Instance' then
ajo(ajy, aNM, ue)
end
end
b.FontChanged:Fire(b.FontSize, ue)
if not aNL then
b.SaveSettings({MenuFontFamily = ue})
end
return ue
end

function b.SpringMotor(aNN, uf, Np, Nq, Nr)
Nq = Nq or false
Nr = Nr or false
local oU = AG.SingleMotor.new(aNN)
oU:onStep(function(aNO)
uf[Np] = aNO
end)
if Nr then
b.TransparencyMotors[#b.TransparencyMotors + 1] = oU
b.MotorOwners[oU] = uf
end
if typeof(uf) == 'Instance' then
local AO = b.MotorProperties[uf]
if not AO then
AO = {}
b.MotorProperties[uf] = AO
end
AO[Np] = oU
end

local function aNP(aNQ, Ns)
Ns = Ns or false
if not Nq then
if not Ns then
if Np == 'BackgroundTransparency' and hg(hh).DialogOpen then
return
end
end
end
oU:setGoal(AG.Spring.new(aNQ, {frequency = 8}))
end
return oU, aNP
end

function b.NormalizeLocale(ajz)
if typeof(ajz) ~= 'string' then
return 'vi'
end
local Nt = ajz:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
if Nt == '' or Nt == 'auto' then
return b.Locale.DetectedLang or 'vi'
end
local ajA = Nt:match('^([a-z]+)')
if ajA == 'vi' or ajA == 'vn' then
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
local jh
local Nu = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local function Nv(Nw)
if typeof(Nw) ~= 'string' or Nw == '' then
return nil
end
local aNR, AP = pcall(am.JSONDecode, am, Nw)
if aNR and typeof(AP) == 'table' and typeof(AP.country) == 'string' and AP.country ~= '' then
return AP.country:upper()
end
return nil
end
if typeof(Nu) == 'function' then
local aNS, ajB = pcall(Nu, {
Url = 'https://api.country.is',
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = '{}'
})
if aNS and typeof(ajB) == 'table' then
jh = Nv(ajB.Body)
end
if not jh then
local aNT, ajC = pcall(Nu, {
Url = 'https://api.country.is',
Method = 'GET'
})
if aNT and typeof(ajC) == 'table' then
jh = Nv(ajC.Body)
end
end
end
if not jh then
local aNU, aNV = pcall(function()
return game:HttpGet('https://api.country.is')
end)
if aNU then
jh = Nv(aNV)
end
end
if not jh then
local aNW, Nx = pcall(function()
return aMY:GetCountryRegionForPlayerAsync(aMZ.LocalPlayer)
end)
if aNW and typeof(Nx) == 'string' and Nx ~= '' then
jh = Nx:upper()
end
end
b.Locale.DetectedCountry = jh or 'VN'
local ajD = (b.Locale.DetectedCountry == 'VN') and 'vi' or 'en'
local aNX = b.Locale.DetectedLang ~= ajD
b.Locale.DetectedLang = ajD
b.Locale.Detecting = false
if aNX and (b.Locale.Mode == 'Auto' or b.Locale.Mode == '' or b.Locale.Mode == nil) then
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

function b.Translate(lq, aNY)
local ajE = b.GetActiveLocale()
local Ny = b.Locale.Custom[ajE]
if Ny and Ny[lq] ~= nil then
return Ny[lq]
end
local Nz = b.Translations[ajE]
if Nz and Nz[lq] ~= nil then
return Nz[lq]
end
local NA = b.Translations.en
if NA and NA[lq] ~= nil then
return NA[lq]
end
return aNY or lq
end

local function bH(aNZ)
return tostring(aNZ or ''):match('^%s*(.-)%s*$')
end

local function ajF()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function ug()
return getcustomasset or getsynasset
end

local function NB(ajG)
local NC = 5381
for aOa = 1, #ajG do
NC = ((NC * 33) + string.byte(ajG, aOa)) % 2147483647
end
return tostring(NC)
end

local aOb = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local ajH = {}
for ajI = 1, 64 do
ajH[string.byte(aOb, ajI)] = ajI - 1
end

function b.Base64Decode(AQ)
if typeof(AQ) ~= 'string' or AQ == '' then
return ''
end
local lr, ji, oV = {}, 0, 0
for aOc = 1, #AQ do
local ajJ = string.byte(AQ, aOc)
local ajK = ajH[ajJ]
if ajK ~= nil then
ji = ji * 64 + ajK
oV = oV + 1
if oV == 4 then
lr[#lr + 1] = string.char(ji // 65536, (ji // 256) % 256, ji % 256)
ji, oV = 0, 0
end
elseif ajJ == 61 then
if oV == 3 then
local ajL = ji * 64
lr[#lr + 1] = string.char(ajL // 65536, (ajL // 256) % 256)
elseif oV == 2 then
local aOd = ji * 4096
lr[#lr + 1] = string.char(aOd // 65536)
end
break
end
end
return table.concat(lr)
end

local function eg(ajM, ajN)
local ajO = ajF()
if typeof(ajO) == 'function' then
local ajP = {Url = ajM, Method = 'GET'}
if typeof(ajN) == 'table' then
ajP.Headers = ajN
end
local aOe, oW = pcall(ajO, ajP)
if aOe and typeof(oW) == 'table' and typeof(oW.Body) == 'string' and oW.Body ~= '' then
local ND = tonumber(oW.StatusCode or oW.Status)
if not ND or (ND >= 200 and ND < 300) then
return oW.Body
end
end
end
local aOf, NE = pcall(function()
return game:HttpGet(ajM)
end)
if aOf and typeof(NE) == 'string' and NE ~= '' then
return NE
end
return nil
end

function b.OpenExternalUrl(ajQ)
local aOg = b.CopyToClipboard(ajQ)
local ajR = openurl or browseurl or open_url
if typeof(ajR) == 'function' then
pcall(ajR, ajQ)
end
return aOg
end

local function ajS(NF)
if typeof(NF) ~= 'string' or NF == '' then
return ''
end
local aOh = NF
:gsub('&amp;', '&')
:gsub('&quot;', '"')
:gsub('&apos;', "'")
:gsub('&#39;', "'")
:gsub('&lt;', '<')
:gsub('&gt;', '>')
:gsub('&#x([%da-fA-F]+);', function(aOi)
local ajT = tonumber(aOi, 16)
return ajT and utf8.char(ajT) or ''
end)
:gsub('&#(%d+);', function(aOj)
local ajU = tonumber(aOj, 10)
return ajU and utf8.char(ajU) or ''
end)
return bH(aOh)
end

function b.CopyToClipboard(aOk)
local ajV = setclipboard or toclipboard or set_clipboard or copystring or (Clipboard and Clipboard.set) or (clipboard and clipboard.set) or (Clipboard and Clipboard.copy) or (clipboard and clipboard.copy)
if typeof(ajV) == 'function' then
return pcall(ajV, aOk)
end
return false
end

function b.FormatNumber(aOl)
local aOm = math.floor(tonumber(aOl) or 0)
local NG = tostring(aOm)
while true do
local aOn, aOo = NG:gsub('^(%-?%d+)(%d%d%d)', '%1,%2')
NG = aOn
if aOo == 0 then
break
end
end
return NG
end

function b.OpenDiscordInvite(aOp)
local ajW = bH(aOp)
local NH = ajW:match('discord%.gg/([%w%-_]+)') or ajW:match('^([%w%-_]+)$') or 'rezhub'
local ajX = 'https://discord.gg/' .. NH
local ajY = ajF()
if typeof(ajY) == 'function' then
task.spawn(function()
pcall(ajY, {
Url = 'http://127.0.0.1:6463/rpc?v=1',
Method = 'POST',
Headers = {
['Content-Type'] = 'application/json',
['Origin'] = 'https://discord.com'
},
Body = am:JSONEncode({
cmd = 'INVITE_BROWSER',
args = {code = NH},
nonce = am:GenerateGUID(false)
})
})
end)
end
local aOq = b.CopyToClipboard(ajX)
return aOq, ajX, NH
end

local function NI(aOr)
if typeof(isfolder) ~= 'function' or typeof(makefolder) ~= 'function' then
return
end
local uh = ''
for ajZ in tostring(aOr):gmatch('[^/\\]+') do
uh = uh == '' and ajZ or (uh .. '/' .. ajZ)
if not isfolder(uh) then
pcall(makefolder, uh)
end
end
end

function b.FetchDiscordInviteStats(aOs, aOt)
local aka = bH(aOs)
local AR = aka:match('discord%.gg/([%w%-_]+)') or aka:match('^([%w%-_]+)$') or 'rezhub'
local AS = b.DiscordCache[AR]
if AS and not aOt and (tick() - (AS.fetchedAt or 0)) < 90 then
return AS
end
local aOu = 'https://discord.com/api/v10/invites/' .. AR .. '?with_counts=true'
local akb = eg(aOu)
if akb then
local aOv, ls = pcall(am.JSONDecode, am, akb)
if aOv and typeof(ls) == 'table' and (ls.approximate_member_count or ls.approximate_presence_count) then
local bU = typeof(ls.guild) == 'table' and ls.guild or {}
local lt = tostring(bU.id or '')
local aOw = (lt ~= '' and typeof(bU.icon) == 'string' and bU.icon ~= '')
and string.format('https://cdn.discordapp.com/icons/%s/%s.png?size=256', lt, bU.icon) or nil
local akc = (typeof(bU.banner) == 'string' and bU.banner ~= '' and bU.banner) or nil
local akd = (typeof(bU.splash) == 'string' and bU.splash ~= '' and bU.splash) or nil
local NJ = nil
if lt ~= '' and akc then
NJ = string.format('https://cdn.discordapp.com/banners/%s/%s.png?size=1024', lt, akc)
elseif lt ~= '' and akd then
NJ = string.format('https://cdn.discordapp.com/splashes/%s/%s.png?size=1024', lt, akd)
end
local ake = {
code = AR,
guildId = lt,
members = tonumber(ls.approximate_member_count) or 0,
online = tonumber(ls.approximate_presence_count) or 0,
name = (typeof(bU.name) == 'string' and bU.name ~= '' and bU.name) or 'Rez Hub',
description = typeof(bU.description) == 'string' and bU.description or '',
boosts = tonumber(bU.premium_subscription_count) or 0,
tier = tonumber(bU.premium_tier) or 0,
iconUrl = aOw,
bannerUrl = NJ,
fetchedAt = tick()
}
b.DiscordCache[AR] = ake
return ake
end
end
return AS
end

local function akf(aOx, aOy)
local lu = bH(aOy)
if lu == '' then return nil end
local akg = lu:match('^spotify:([a-zA-Z0-9]+)$')
if akg then return 'https://i.scdn.co/image/' .. akg end
local akh = lu:match('^mp:(attachments/.+)$')
if akh then return 'https://media.discordapp.net/' .. akh end
local aki = lu:match('^mp:external/(.+)$')
if aki then
return 'https://media.discordapp.net/external/' .. aki
end
if lu:match('^https?://') then
return lu
end
local akj = bH(aOx)
if akj ~= '' then
return string.format('https://cdn.discordapp.com/app-assets/%s/%s.png?size=256', akj, lu)
end
return nil
end

local function aOz(aOA)
local oX = tostring(aOA or '')
if oX == '' then return '' end
local lv = {}
local oY = 1
while oY <= #oX do
local hj, AT = utf8.codepoint(oX, oY), utf8.offset(oX, 2, oY)
if hj then

if hj >= 0x1D400 and hj <= 0x1D7FF then
local NK = (hj - 0x1D400) % 52
local akk = NK < 26 and (65 + NK) or (97 + NK - 26)
if hj >= 0x1D670 and hj <= 0x1D6A3 then
local NL = hj - 0x1D670
akk = NL < 26 and (65 + NL) or (97 + NL - 26)
end
lv[#lv + 1] = string.char(akk)
elseif hj < 128 then
lv[#lv + 1] = string.char(hj)
else
local aOB = oX:sub(oY, (AT or (#oX + 1)) - 1)
lv[#lv + 1] = aOB
end
end
if not AT or AT <= oY then break end
oY = AT
end
return table.concat(lv)
end

function b.FetchLanyardUser(aOC)
local jj = tostring(aOC or ''):match('%d+')
if not jj or jj == '' then
return nil
end
local aOD = eg('https://api.lanyard.rest/v1/users/' .. jj)
local aOE, AU = pcall(am.JSONDecode, am, aOD or '')
local hk = aOE and typeof(AU) == 'table' and AU.success and typeof(AU.data) == 'table' and AU.data or {}
local aN = typeof(hk.discord_user) == 'table' and hk.discord_user or {}
local AV
if typeof(aN.avatar) == 'string' and aN.avatar ~= '' then
local aOF = 'png'
AV = string.format('https://cdn.discordapp.com/avatars/%s/%s.%s?size=256', jj, aN.avatar, aOF)
else
AV = 'https://cdn.discordapp.com/embed/avatars/0.png'
end
local NM = typeof(aN.avatar_decoration_data) == 'table' and aN.avatar_decoration_data or nil
local oZ = NM and typeof(NM.asset) == 'string' and NM.asset or nil
local akl = oZ and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', oZ) or nil

local NN, ui, NO = '', {}, nil
local function eh(akm)
return typeof(akm) == 'string' and akm:match('^%s*(.-)%s*$') or ''
end
local function lw(akn) return typeof(akn) == 'table' and akn or {} end
local function ako(eT, akp)
local NP = eh(eT.name)
local NQ = tonumber(eT.type) or 0
if NQ == 4 then
NN = eh(eT.state)
return
end
if NP == '' then return end
local NR = NP:lower() == 'spotify' and (NQ == 2 or akp ~= nil)
if NR and hk.listening_to_spotify == false then return end
local akq, akr = lw(eT.assets), lw(eT.timestamps)
local aks = lw(lw(eT.party).size)
local hl = {
name = NP, kind = NQ, spotify = NR,
details = eh(eT.details), state = eh(eT.state),
startMs = tonumber(akr.start) or tonumber(eT.created_at),
endMs = tonumber(akr['end']),
largeImageUrl = akf(eT.application_id, akq.large_image),
smallImageUrl = akf(eT.application_id, akq.small_image),
partySize = tonumber(aks[1]), partyMax = tonumber(aks[2])
}
if NR then
if NO then return end
NO = #ui + 1
local lx = lw(akp)
local akt = lw(lx.timestamps)
if eh(lx.song) ~= '' then hl.details = eh(lx.song) end
if eh(lx.artist) ~= '' then hl.state = eh(lx.artist) end
hl.album = eh(lx.album)
local aku = eh(lx.album_art_url)
if aku:match('^https://i%.scdn%.co/') then hl.largeImageUrl = aku end
hl.startMs = tonumber(akt.start) or hl.startMs
hl.endMs = tonumber(akt['end']) or hl.endMs
end
ui[#ui + 1] = hl
end
for _, NS in ipairs(lw(hk.activities)) do
if typeof(NS) == 'table' then
ako(NS, eh(NS.name):lower() == 'spotify' and hk.spotify or nil)
end
end
if not NO and typeof(hk.spotify) == 'table' and eh(hk.spotify.song) ~= '' then
ako({type = 2, name = 'Spotify'}, hk.spotify)
end
local uj = ui[1]
local aOG = uj and (uj.name .. (uj.details ~= '' and ' - ' .. uj.details or '')) or NN

local ly = typeof(aN.display_name_styles) == 'table' and aN.display_name_styles or nil
local AW = {}
local aOH = ly and tonumber(ly.font_id) or nil
local aOI = ly and tonumber(ly.effect_id) or nil
if ly and typeof(ly.colors) == 'table' then
for _, aOJ in ipairs(ly.colors) do
local AX = tonumber(aOJ)
if AX then
AW[#AW + 1] = Color3.fromRGB(math.floor(AX / 65536) % 256, math.floor(AX / 256) % 256, AX % 256)
end
end
end
local aOK = AW[1]

local lz = typeof(aN.primary_guild) == 'table' and aN.primary_guild or (typeof(aN.clan) == 'table' and aN.clan or nil)
local aOL = (lz and typeof(lz.tag) == 'string') and aOz(lz.tag) or ''
local akv = lz and tostring(lz.identity_guild_id or '') or ''
local akw = lz and tostring(lz.badge or '') or ''
local aOM = (akv ~= '' and akw ~= '')
and string.format('https://cdn.discordapp.com/clan-badges/%s/%s.png?size=64', akv, akw) or nil

local akx, aky, akz, NT = nil, '', '', {}
local akA = nil
local lA = nil
local akB = nil
pcall(function()
local akC = eg('https://dcdn.dstn.to/profile/' .. jj)
if akC then
local aON, lB = pcall(am.JSONDecode, am, akC)
if aON and typeof(lB) == 'table' then
local fJ = typeof(lB.user) == 'table' and lB.user or {}
if not next(aN) then
aN = fJ
if typeof(aN.avatar) == 'string' and aN.avatar ~= '' then
AV = string.format('https://cdn.discordapp.com/avatars/%s/%s.png?size=256', jj, aN.avatar)
end
local akD = typeof(aN.avatar_decoration_data) == 'table' and aN.avatar_decoration_data or {}
oZ = typeof(akD.asset) == 'string' and akD.asset or nil
akl = oZ and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', oZ) or nil
end
local cQ = typeof(lB.user_profile) == 'table' and lB.user_profile or {}
local NU = typeof(cQ.theme_colors) == 'table' and cQ.theme_colors or (typeof(fJ.theme_colors) == 'table' and fJ.theme_colors or nil)
if NU and #NU > 0 then
lA = {}
for _, aOO in ipairs(NU) do
local AY = tonumber(aOO)
if AY then
lA[#lA + 1] = Color3.fromRGB(math.floor(AY / 65536) % 256, math.floor(AY / 256) % 256, AY % 256)
end
end
if #lA == 0 then
lA = nil
end
elseif tonumber(cQ.accent_color or fJ.accent_color) then
local NV = tonumber(cQ.accent_color or fJ.accent_color)
local akE = Color3.fromRGB(math.floor(NV / 65536) % 256, math.floor(NV / 256) % 256, NV % 256)
lA = {akE, akE:Lerp(Color3.fromRGB(18, 20, 28), 0.72)}
end
local akF = nil
if akF then
for _, AZ in ipairs(akF) do
if typeof(AZ) == 'table' and tonumber(AZ.type) == 3 and AZ.sku_id then
local NW = tostring(AZ.sku_id)
local aOP = eg('https://discord.com/api/v9/store/published-listings/skus/' .. NW)
local aOQ, pa = pcall(am.JSONDecode, am, aOP or '')
local lC = aOQ and typeof(pa) == 'table' and typeof(pa.sku) == 'table'
and typeof(pa.sku.tenant_metadata) == 'table' and typeof(pa.sku.tenant_metadata.collectibles) == 'table'
and pa.sku.tenant_metadata.collectibles.item or nil
if typeof(lC) == 'table' and typeof(lC.layers) == 'table' then
local Ba = {}
for _, lD in ipairs(lC.layers) do
if typeof(lD) == 'table' and lD.id then
local akG = tostring(lD.id)
Ba[#Ba + 1] = {
id = akG,
type = tostring(lD.type or 'staple'),
order = tostring(lD.order or 'front'),
anchor = tostring(lD.anchor or 'top'),
responsive = lD.responsive == true,
url = string.format('https://cdn.discordapp.com/media/v1/collectibles-shop/%s/%s/static?format=png', NW, akG)
}
end
end
if #Ba > 0 then
akB = {
skuId = NW,
name = tostring(pa.sku.name or ''),
innerWidth = tonumber(lC.inner_width) or 1200,
overflowTop = tonumber(lC.overflow_top) or 0,
overflowBottom = tonumber(lC.overflow_bottom) or 0,
overflowHorizontal = tonumber(lC.overflow_horizontal) or 0,
layers = Ba
}
break
end
end
end
end
end
local NX = typeof(cQ.profile_effect) == 'table' and cQ.profile_effect or nil
if NX and NX.id then
local aOR = eg('https://discord.com/api/v9/user-profile-effects')
local aOS, NY = pcall(am.JSONDecode, am, aOR or '')
if aOS and typeof(NY) == 'table' and typeof(NY.profile_effect_configs) == 'table' then
for _, Bb in ipairs(NY.profile_effect_configs) do
if tostring(Bb.id) == tostring(NX.id) and typeof(Bb.config) == 'table' then
akA = typeof(Bb.config.staticFrameSrc) == 'string' and Bb.config.staticFrameSrc or nil
break
end
end
end
end
local akH = (typeof(cQ.banner) == 'string' and cQ.banner ~= '' and cQ.banner)
or (typeof(fJ.banner) == 'string' and fJ.banner ~= '' and fJ.banner) or nil
if akH then
local aOT = 'png'
akx = string.format('https://cdn.discordapp.com/banners/%s/%s.%s?size=1024', jj, akH, aOT)
end
aky = typeof(cQ.pronouns) == 'string' and cQ.pronouns or ''
akz = (typeof(cQ.bio) == 'string' and cQ.bio ~= '' and cQ.bio)
or (typeof(fJ.bio) == 'string' and fJ.bio or '')
if typeof(lB.badges) == 'table' then
for _, pb in ipairs(lB.badges) do
if typeof(pb) == 'table' and typeof(pb.icon) == 'string' and pb.icon ~= '' then
NT[#NT + 1] = {
id = tostring(pb.id or ''),
iconUrl = string.format('https://cdn.discordapp.com/badge-icons/%s.png', pb.icon),
description = tostring(pb.description or '')
}
end
end
end
end
end
end)

if not next(aN) then return nil end
return {
id = jj,
username = aN.username or 'rz_pr',
displayName = aN.display_name or aN.global_name or aN.username or 'riz beo',
displayNameColor = aOK,
displayNameColors = AW,
displayNameFontId = aOH,
displayNameEffectId = aOI,
pronouns = aky,
status = hk.discord_status or 'offline',
avatarUrl = AV,
bannerUrl = akx,
themeColors = lA,
profileFrame = akB,
profileEffectUrl = akA,
decorationAsset = oZ,
decorationUrl = akl,
clanTag = aOL,
clanBadgeUrl = aOM,
badges = NT,
bio = akz,
customStatus = NN,
activities = ui,
playing = uj,
activity = aOG
}
end

function b.FetchSocialProfileMeta(aOU)
local aOV = {
['User-Agent'] = 'facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)',
['Accept-Language'] = 'vi-VN,vi;q=0.9,en;q=0.8'
}
local Bc = eg(aOU, aOV)
if not Bc then
return nil
end
local function NZ(akI)
local akJ = Bc:match('<meta[^>]+property=["\']' .. akI .. '["\'][^>]+content=["\']([^"\']*)["\']')
or Bc:match('<meta[^>]+content=["\']([^"\']*)["\'][^>]+property=["\']' .. akI .. '["\']')
return akJ and ajS(akJ) or nil
end
local aOW = NZ('og:title') or ajS(Bc:match('<title>([^<]+)</title>') or '')
local pc = NZ('og:description') or ''
local aOX = NZ('og:image') or ''
local Oa = pc
if pc ~= '' then
local akK = pc:match('([%d%.,]+%s*người theo dõi[^%.]*)') or pc:match('([%d%.,]+%s*followers?[^%.]*)')
local akL = pc:match('(@[%w_%.]+%s+[^%-]+)')
if akK then
Oa = bH(akK)
elseif akL then
Oa = bH(akL)
end
end
return {
title = aOW,
description = pc,
summary = Oa,
image = aOX
}
end

function b.LoadRemoteImageToLabel(Bd, uk, aOY, aOZ)
if typeof(Bd) ~= 'Instance' or typeof(uk) ~= 'string' or uk == '' then
return false
end
local akM = ug()
if typeof(akM) ~= 'function' or typeof(writefile) ~= 'function' then
return false
end
local jk = eg(uk, {['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'})
if not jk then
return false
end
local ul = nil
if #jk >= 8 then
if string.sub(jk, 1, 8) == '\137PNG\r\n\26\n' then
ul = 'png'
elseif string.sub(jk, 1, 3) == '\255\216\255' then
ul = 'jpg'
elseif string.sub(jk, 1, 4) == 'RIFF' and string.sub(jk, 9, 12) == 'WEBP' then
ul = 'webp'
end
end
if not ul then
return false
end
local akN = aOZ or 'Rez/social_cache'
NI(akN)
local aPa = tostring(aOY or NB(uk)):gsub('[^%w_%-]', '_')
local Ob = `{akN}/{aPa}.{ul}`
local aPb = pcall(writefile, Ob, jk)
if not aPb then
return false
end
local Oc = b.InspectImageBytes(jk)
if Oc then
b.ImageMetaCache[uk] = Oc
b.ImageMetaCache[Ob] = Oc
end
local aPc, Od = pcall(akM, Ob)
if aPc and typeof(Od) == 'string' and Od ~= '' and Bd.Parent then
Bd.Image = Od
Bd.Visible = true
return true
end
return false
end

function b.ApplyImageSource(dx, aPd, aPe, fK, jl)
if typeof(dx) ~= 'Instance' then
return false
end
local akO = (tonumber(dx:GetAttribute('_imgReqId')) or 0) + 1
dx:SetAttribute('_imgReqId', akO)
local bB = bH(aPd)
if bB == '' then
dx.Image = ''
dx.Visible = false
if typeof(fK) == 'Instance' then
fK.Visible = true
end
return false
end

if bB:match('^rbxassetid://') or bB:match('^rbxthumb://') or bB:match('^rbxasset://') then
dx.Image = bB
dx.Visible = true
if typeof(fK) == 'Instance' then
fK.Visible = false
end
if typeof(jl) == 'function' then
task.defer(jl)
end
return true
end
if bB:match('^%d+$') then
bB = 'rbxassetid://' .. bB
else
local akP = bB:match('[?&]id=(%d+)') or bB:match('roblox%.com/library/(%d+)') or bB:match('create%.roblox%.com/store/asset/(%d+)')
if akP then
bB = 'rbxassetid://' .. akP
end
end
if bB:match('^rbxassetid://') then
dx.Image = bB
dx.Visible = true
if typeof(fK) == 'Instance' then
fK.Visible = false
end
if typeof(jl) == 'function' then
task.defer(jl)
end
return true
end
if bB:match('^https?://') then
task.spawn(function()
local akQ = b.LoadRemoteImageToLabel(dx, bB, aPe or ('img_' .. NB(bB)), 'Rez/img_cache')
if tonumber(dx:GetAttribute('_imgReqId')) ~= akO then
return
end
if akQ and typeof(fK) == 'Instance' then
fK.Visible = false
end
if akQ and typeof(jl) == 'function' then
task.defer(jl)
end
end)
return true
end
local akR = ug()
if typeof(akR) == 'function' and typeof(isfile) == 'function' and isfile(bB) then
local aPf, Oe = pcall(akR, bB)
if aPf and typeof(Oe) == 'string' and Oe ~= '' then
dx.Image = Oe
dx.Visible = true
if typeof(fK) == 'Instance' then
fK.Visible = false
end
if typeof(jl) == 'function' then
task.defer(jl)
end
return true
end
end
return false
end

local function akS(aPg)
local fL = aPg:lower()
if fL:find('_tmp%.') or fL:find('_atlas%.bmp$') or fL:find('_atlas%.json$') then
return false
end
return fL:match('%.png$') ~= nil or fL:match('%.jpe?g$') ~= nil or fL:match('%.webp$') ~= nil
or fL:match('%.bmp$') ~= nil or fL:match('%.gif$') ~= nil or fL:match('%.mp4$') ~= nil
or fL:match('%.webm$') ~= nil
end

function b.ListSavedBackgrounds()
local um, akT = {}, {}
if typeof(listfiles) ~= 'function' then
return um
end
local function akU(Of, aPh)
if typeof(Of) ~= 'string' or Of == '' then
return
end
local lE = Of:gsub('\\', '/'):gsub('^%./', '')
local aPi = lE:match('([^/]+)$') or lE
if aPh and not aPi:lower():match('^rezhub_bg_') then
return
end
if akS(lE) and not akT[lE:lower()] then
if typeof(isfile) ~= 'function' or isfile(lE) then
akT[lE:lower()] = true
um[#um + 1] = lE
end
end
end
if typeof(isfolder) == 'function' and isfolder('Rez/bg_cache') then
local aPj, akV = pcall(listfiles, 'Rez/bg_cache')
if aPj and typeof(akV) == 'table' then
for _, aPk in next, akV do
akU(aPk, false)
end
end
end
local aPl, akW = pcall(listfiles, '')
if aPl and typeof(akW) == 'table' then
for _, aPm in next, akW do
akU(aPm, true)
end
end
table.sort(um, function(aPn, aPo)
return aPn:lower() < aPo:lower()
end)
return um
end

function b.FormatSavedBackgroundName(Og)
if typeof(Og) ~= 'string' then
return ''
end
return (Og:gsub('\\', '/'):match('([^/]+)$')) or Og
end

function b.DeleteSavedBackground(Oh)
if typeof(Oh) ~= 'string' or Oh == '' or typeof(delfile) ~= 'function' then
return false
end
local pd = Oh:gsub('\\', '/'):gsub('^%./', '')
local akX = pd:lower()
local aPp = akX:sub(1, 13) == 'rez/bg_cache/' or akX:match('^rezhub_bg_') ~= nil
if not aPp or not akS(pd) then
return false
end
if typeof(isfile) == 'function' and not isfile(pd) then
return false
end
local akY = pcall(delfile, pd)
if akY then
local akZ = pd:gsub('%.[^%./\\]+$', '')
for _, ala in next, {akZ .. '_atlas.bmp', akZ .. '_atlas.json'} do
if typeof(isfile) == 'function' and isfile(ala) then
pcall(delfile, ala)
end
end
end
return akY == true and (typeof(isfile) ~= 'function' or not isfile(pd))
end

local function alb(hm)
if not hm then
return false
end
return hm:match('%.mov[%?#]?') ~= nil or hm:match('%.mov$') ~= nil
or hm:match('%.m4v[%?#]?') ~= nil or hm:match('%.m4v$') ~= nil
or hm:match('%.mkv[%?#]?') ~= nil or hm:match('%.mkv$') ~= nil
or hm:match('%.avi[%?#]?') ~= nil or hm:match('%.avi$') ~= nil
end

local function alc(dy, eU)
if typeof(dy) == 'string' and #dy >= 8 then
local ald = string.sub(dy, 1, 6)
if ald == 'GIF87a' or ald == 'GIF89a' then
return 'gif'
end
if string.sub(dy, 5, 8) == 'ftyp' then
return 'mp4'
end
if string.sub(dy, 1, 4) == '\26\69\223\163' then
return 'webm'
end
if string.sub(dy, 1, 4) == 'RIFF' and string.sub(dy, 9, 12) == 'AVI ' then
return nil
end
if string.sub(dy, 1, 8) == '\137PNG\r\n\26\n' then
return 'png'
end
if string.sub(dy, 1, 3) == '\255\216\255' then
return 'jpg'
end
if string.sub(dy, 1, 4) == 'RIFF' and string.sub(dy, 9, 12) == 'WEBP' then
return 'webp'
end
if string.sub(dy, 1, 2) == 'BM' then
return 'bmp'
end
local ale = string.sub(dy, 1, 64):lower()
if ale:match('^%s*<!doctype') or ale:match('^%s*<html') then
return nil
end
end
if alb(eU) then
return nil
end
if eU then
if eU:match('%.gif[%?#]?') or eU:match('%.gif$') then return 'gif' end
if eU:match('%.mp4[%?#]?') or eU:match('%.mp4$') then return 'mp4' end
if eU:match('%.webm[%?#]?') or eU:match('%.webm$') then return 'webm' end
return (eU:match('%.jpe?g') and 'jpg') or (eU:match('%.webp') and 'webp') or (eU:match('%.bmp') and 'bmp') or 'png'
end
return 'png'
end

local function alf(Oi, Oj, eV, Ok)
if Oi == 'mp4' then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eV) and eV:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eV)
end
return false, b.Translate('SettingsBgMp4Unsupported')
elseif Oi == 'webm' then
local Ol = Oj and tU.InspectMp4Duration(Oj) or nil
if Ol and Ol > (tU.MaxVideoSeconds + 0.5) then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eV) and eV:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eV)
end
return false, b.Translate('SettingsBgVideoTooLong')
end
local aPq, Om = pcall(Ok, eV)
if aPq and typeof(Om) == 'string' and Om ~= '' then
return true, {kind = 'video', uri = Om, duration = Ol, path = eV}
end
return false, b.Translate('SettingsBgInvalid')
elseif Oi == 'gif' then
local aPr = eV:gsub('%.[^%./\\]+$', '')
local pe = tU.DecodeGifToAtlas(Oj, aPr)
local alg = pe and (pe.imagePath or pe.bmpPath) or nil
if not pe or not alg then
return false, b.Translate('SettingsBgInvalid')
end
local aPs, On = pcall(Ok, alg)
if aPs and typeof(On) == 'string' and On ~= '' then
pe.uri = On
return true, pe
end
return false, b.Translate('SettingsBgInvalid')
else
local aPt, Oo = pcall(Ok, eV)
if aPt and typeof(Oo) == 'string' and Oo ~= '' then
return true, {kind = 'image', uri = Oo, path = eV}
end
return false, b.Translate('SettingsBgInvalid')
end
end

function b.ResolveMediaAsset(aPu, aPv)
local bt = bH(aPu)
if bt == '' then
return true, {kind = 'none', uri = ''}
end
if bt:lower():match('^video:') then
return false, b.Translate('SettingsBgInvalid')
end
if bt:match('^%d+$') then
return true, {kind = 'image', uri = 'rbxassetid://' .. bt}
end
if bt:match('^rbxassetid://') or bt:match('^rbxthumb://') or bt:match('^rbxasset://') then
return true, {kind = 'image', uri = bt}
end
local alh = bt:match('[?&]id=(%d+)') or bt:match('roblox%.com/library/(%d+)') or bt:match('create%.roblox%.com/store/asset/(%d+)')
if alh then
return true, {kind = 'image', uri = 'rbxassetid://' .. alh}
end
local Be = ug()
if bt:match('^https?://') then
if typeof(Be) ~= 'function' or typeof(writefile) ~= 'function' then
return false, b.Translate('SettingsBgInvalid')
end
if alb(bt:lower()) then
return false, b.Translate('SettingsBgInvalid')
end
local un = eg(bt)
if not un then
return false, b.Translate('SettingsBgInvalid')
end
local uo = alc(un, bt:lower())
if not uo then
return false, b.Translate('SettingsBgInvalid')
end
if uo == 'mp4' then
return false, b.Translate('SettingsBgMp4Unsupported')
elseif uo == 'webm' then
local ali = tU.InspectMp4Duration(un)
if ali and ali > (tU.MaxVideoSeconds + 0.5) then
return false, b.Translate('SettingsBgVideoTooLong')
end
end
NI('Rez/bg_cache')
local alj = `Rez/bg_cache/{aPv or 'rezhub_bg'}_{NB(bt)}.{uo}`
local aPw = pcall(writefile, alj, un)
if not aPw then
return false, b.Translate('SettingsBgInvalid')
end
return alf(uo, un, alj, Be)
end
if typeof(Be) == 'function' and typeof(isfile) == 'function' and isfile(bt) then
local alk = typeof(readfile) == 'function' and select(2, pcall(readfile, bt)) or nil
local all = typeof(alk) == 'string' and alk or nil
local alm = alc(all, bt:lower())
if not alm then
return false, b.Translate('SettingsBgInvalid')
end
return alf(alm, all, bt, Be)
end
return false, b.Translate('SettingsBgInvalid')
end

function b.ResolveImageAsset(aPx, aPy)
local aPz, Op = b.ResolveMediaAsset(aPx, aPy)
if aPz and typeof(Op) == 'table' then
return true, Op.uri or ''
end
return false, Op
end

function b.EnsureEmbeddedAsset(pf, Bf)
local Oq = ug()
if typeof(Oq) ~= 'function' or typeof(pf) ~= 'string' or pf == '' then
return nil
end
if typeof(isfile) == 'function' and isfile(pf) then
local aPA, Or = pcall(Oq, pf)
if aPA and typeof(Or) == 'string' and Or ~= '' then
return Or
end
end
if typeof(writefile) == 'function' and typeof(Bf) == 'string' and Bf ~= '' and not Bf:match('^__REZ_') then
if typeof(isfolder) == 'function' and typeof(makefolder) == 'function' and not isfolder('Rez') then
pcall(makefolder, 'Rez')
end
local aln = b.Base64Decode(Bf)
if aln ~= '' then
pcall(writefile, pf, aln)
local aPB, Os = pcall(Oq, pf)
if aPB and typeof(Os) == 'string' and Os ~= '' then
return Os
end
end
end
return nil
end

function b.EnsureDefaultLogoAsset()
return b.EnsureEmbeddedAsset('Rez/rez_logo.png', b.DefaultLogoBase64)
end

function b.RefreshLocaleBindings()
local aPC = b.GetActiveLocale()
for aPD, aPE in next, b.Locale.Bindings do
for aPF, Ot in next, aPE do
local aPG = typeof(Ot) == 'function' and Ot(aPC) or b.Translate(Ot)
pcall(function()
aPD[aPF] = aPG
end)
end
end
end

local function aPH()
if b.Locale.RefreshScheduled then
return
end
b.Locale.RefreshScheduled = true
task.delay(0.12, function()
b.Locale.RefreshScheduled = false
b.RefreshLocaleBindings()
end)
end

local function alo()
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
local aPI, Ou = pcall(readfile, b.SettingsPath)
if aPI and typeof(Ou) == 'string' and Ou ~= '' then
local aPJ, alp = pcall(am.JSONDecode, am, Ou)
if aPJ and typeof(alp) == 'table' then
for aPK, aPL in next, alp do
b.Config[aPK] = aPL
end
end
end
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(b.TranslateCachePath) then
local aPM, Ov = pcall(readfile, b.TranslateCachePath)
if aPM and typeof(Ov) == 'string' and Ov ~= '' then
local aPN, alq = pcall(am.JSONDecode, am, Ov)
if aPN and typeof(alq) == 'table' then
for Bg, alr in next, alq do
if typeof(Bg) == 'string' and typeof(alr) == 'table' then
b.Locale.AutoCache[Bg] = b.Locale.AutoCache[Bg] or {}
for als, Ow in next, alr do
if typeof(als) == 'string' and typeof(Ow) == 'string' and Ow ~= '' then
b.Locale.AutoCache[Bg][als] = Ow
end
end
end
end
end
end
end
return b.Config
end

function b.SaveSettings(alt)
if typeof(alt) == 'table' then
for aPO, aPP in next, alt do
b.Config[aPO] = aPP
end
end
if typeof(writefile) ~= 'function' or b.SettingsSaveScheduled then
return
end
b.SettingsSaveScheduled = true
task.delay(0.15, function()
b.SettingsSaveScheduled = false
alo()
local aPQ, alu = pcall(am.JSONEncode, am, b.Config)
if aPQ and typeof(alu) == 'string' then
pcall(writefile, b.SettingsPath, alu)
end
end)
end

local function aPR()
if typeof(writefile) ~= 'function' or b.CacheSaveScheduled then
return
end
b.CacheSaveScheduled = true
task.delay(1.0, function()
b.CacheSaveScheduled = false
alo()
local aPS, alv = pcall(am.JSONEncode, am, b.Locale.AutoCache)
if aPS and typeof(alv) == 'string' then
pcall(writefile, b.TranslateCachePath, alv)
end
end)
end

local function aPT(pg)
if #pg < 2 or #pg > 500 then
return false
end
local Bh = pg:lower()
if Bh:match('^https?://') or Bh:match('discord%.gg/') or Bh:match('^rbx') or Bh:match('^[%d%s%p]+$') then
return false
end
if pg:match('<[^>]+>') or pg:find('\n', 1, true) then
return false
end
if not pg:match('[%a\128-\255]') then
return false
end
return true
end

local function aPU(Ox)
local up = {}
local Bi = 1
while true do
local Oy = string.find(Ox, '\n', Bi, true)
if Oy then
up[#up + 1] = bH(string.sub(Ox, Bi, Oy - 1))
Bi = Oy + 1
else
up[#up + 1] = bH(string.sub(Ox, Bi))
break
end
end
return up
end

local function aPV(aPW, aPX, aPY)
local aPZ = 'https://api.mymemory.translated.net/get?q=' .. am:UrlEncode(aPW) .. '&langpair=' .. aPX .. '|' .. aPY
local alw = eg(aPZ)
if not alw then
return nil
end
local aQa, Bj = pcall(am.JSONDecode, am, alw)
if aQa and typeof(Bj) == 'table' and tonumber(Bj.responseStatus) == 200 and typeof(Bj.responseData) == 'table' then
local Bk = Bj.responseData.translatedText
if typeof(Bk) == 'string' and Bk ~= '' and not Bk:upper():find('MYMEMORY WARNING') then
return bH(Bk)
end
end
return nil
end

local function aQb(aQc, aQd)
local aQe = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=vi&tl=' .. aQd .. '&dt=t&q=' .. am:UrlEncode(aQc)
local alx = eg(aQe)
if not alx then
return nil
end
local aQf, Oz = pcall(am.JSONDecode, am, alx)
if aQf and typeof(Oz) == 'table' and typeof(Oz[1]) == 'table' then
local OA = {}
for _, OB in ipairs(Oz[1]) do
if typeof(OB) == 'table' and typeof(OB[1]) == 'string' then
OA[#OA + 1] = OB[1]
end
end
local aly = table.concat(OA)
if aly ~= '' then
return bH(aly)
end
end
return nil
end

local function OC(alz, aQg, alA)
local OD = aQb(alz, alA)
if not OD then
OD = aPV(alz, aQg, alA)
end
return OD
end

local function aQh()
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
local bC = table.remove(b.Locale.Queue, 1)
local jm = {bC}
local alB = #bC.text
for alC = #b.Locale.Queue, 1, -1 do
local uq = b.Locale.Queue[alC]
if uq.src == bC.src and uq.lang == bC.lang and (alB + #uq.text + 1) <= 320 and #jm < 10 then
table.remove(b.Locale.Queue, alC)
jm[#jm + 1] = uq
alB += #uq.text + 1
end
end
local Bl = false
if #jm > 1 then
local alD = {}
for aQi, aQj in ipairs(jm) do
alD[aQi] = aQj.text
end
local alE = OC(table.concat(alD, '\n'), bC.src, bC.lang)
local ph = alE and aPU(alE)
if ph and #ph == #jm then
b.Locale.AutoCache[bC.lang] = b.Locale.AutoCache[bC.lang] or {}
for Bm, Bn in ipairs(jm) do
b.Locale.AutoCache[bC.lang][Bn.text] = ph[Bm] ~= '' and ph[Bm] or Bn.text
b.Locale.Pending[Bn.key] = nil
if ph[Bm] ~= '' and ph[Bm] ~= Bn.text then
Bl = true
end
end
else
for _, fM in ipairs(jm) do
local OE = OC(fM.text, fM.src, fM.lang)
if OE then
b.Locale.AutoCache[fM.lang] = b.Locale.AutoCache[fM.lang] or {}
b.Locale.AutoCache[fM.lang][fM.text] = OE
if OE ~= fM.text then
Bl = true
end
else
b.Locale.Cooldown[fM.key] = tick() + 30
end
b.Locale.Pending[fM.key] = nil
task.wait(0.15)
end
end
else
local OF = OC(bC.text, bC.src, bC.lang)
if OF then
b.Locale.AutoCache[bC.lang] = b.Locale.AutoCache[bC.lang] or {}
b.Locale.AutoCache[bC.lang][bC.text] = OF
if OF ~= bC.text then
Bl = true
end
else
b.Locale.Cooldown[bC.key] = tick() + 30
end
b.Locale.Pending[bC.key] = nil
end
if Bl then
aPH()
aPR()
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
local lF = b.GetActiveLocale()
local OG = b.Locale.Custom[lF]
if OG and OG[cf] ~= nil then
return OG[cf]
end

if lF == 'vi' then
return cf
end
if not b.Locale.AutoTranslate then
return cf
end
local aQk = bH(cf):lower()
local OH = b.CommonLabels and b.CommonLabels[aQk]
if OH and OH[lF] ~= nil then
return OH[lF]
end
local OI = b.Locale.AutoCache[lF]
if OI and OI[cf] ~= nil then
return OI[cf]
end
if aPT(cf) then
local aQl = cf:match('[\128-\255]') ~= nil
if not aQl then
return cf
end
local Bo = lF .. '\0' .. cf
local alF = b.Locale.Cooldown[Bo]
if not b.Locale.Pending[Bo] and (not alF or tick() >= alF) then
b.Locale.Pending[Bo] = true
b.Locale.Queue[#b.Locale.Queue + 1] = {src = 'vi', lang = lF, text = cf, key = Bo}
aQh()
end
end
return cf
end

function b.BindLocale(lG, alG, Bp)
if typeof(lG) ~= 'Instance' and typeof(lG) ~= 'table' then
return lG
end
local Bq = b.Locale.Bindings[lG]
if not Bq then
Bq = {}
b.Locale.Bindings[lG] = Bq
end
Bq[alG] = Bp
local aQm = typeof(Bp) == 'function' and Bp(b.GetActiveLocale()) or b.Translate(Bp)
pcall(function()
lG[alG] = aQm
end)
return lG
end

function b.UpdateLocale()
local aQn = b.GetActiveLocale()
b.RefreshLocaleBindings()
b.Locale.Changed:Fire(aQn)
end

function b.SetAutoTranslate(aQo)
b.Locale.AutoTranslate = aQo ~= false
b.UpdateLocale()
end

function b.RegisterTranslations(alH, alI)
if typeof(alH) ~= 'string' or typeof(alI) ~= 'table' then
return
end
local alJ = alH:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
local OJ = alJ:match('^([a-z]+)') or alJ
b.Locale.Custom[OJ] = b.Locale.Custom[OJ] or {}
for alK, alL in next, alI do
if typeof(alK) == 'string' and typeof(alL) == 'string' then
b.Locale.Custom[OJ][alK] = alL
end
end
b.UpdateLocale()
end



b.VerifiedTick = true
b.AssetBaseUrl = ''
b.ImageMetaCache = {}
b.CustomIconCache = {}
b.IconNames = bK.icons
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

function b.GetCustomIconAsset(aQp)
local OK = tostring(aQp or '')
local OL = OK:lower()
local Br = b.CustomIconAliases[OL]
local jn = Br and Br.key or (b.IconNames[OK] and OK or (b.IconNames[OL] and OL or nil))
local Bs = Br and Br.colored == true or false
if not jn then
return nil, false
end
if b.CustomIconCache[jn] then
return b.CustomIconCache[jn], Bs
end
local Bt = ug()
if typeof(Bt) == 'function' and typeof(isfile) == 'function' then
local alM = bK.path('icons/' .. jn .. '.png')
if isfile(alM) then
local aQq, Bu = pcall(Bt, alM)
if aQq and typeof(Bu) == 'string' and Bu ~= '' then
b.CustomIconCache[jn] = Bu
return Bu, Bs
end
end
end
if typeof(b.AssetBaseUrl) == 'string' and b.AssetBaseUrl ~= '' and typeof(writefile) == 'function' and typeof(Bt) == 'function' then
local aQr = b.AssetBaseUrl:gsub('/+$', '') .. '/icons/' .. jn .. '.png'
local Bv = eg(aQr)
if Bv and #Bv >= 8 and string.sub(Bv, 1, 8) == '\137PNG\r\n\26\n' then
NI(bK.path('custom-icons'))
local alN = bK.path('custom-icons/' .. jn .. '.png')
if pcall(writefile, alN, Bv) then
local aQs, Bw = pcall(Bt, alN)
if aQs and typeof(Bw) == 'string' and Bw ~= '' then
b.CustomIconCache[jn] = Bw
return Bw, Bs
end
end
end
end
return nil, Bs
end

function b.NormalizeRobloxAsset(aQt)
local hn = bH(aQt)
if hn == '' then
return nil
end
if hn:match('^rbxassetid://%d+$') or hn:match('^rbxthumb://') or hn:match('^rbxasset://') then
return hn
end
local OM = hn:match('^%d+$') or hn:match('rbxassetid://(%d+)') or hn:match('[?&]id=(%d+)') or hn:match('/asset/%?id=(%d+)')
if OM and OM ~= '0' then
return 'rbxassetid://' .. OM
end
return nil
end

function b.ResolveRobloxItemVisual(pi)
if typeof(pi) ~= 'Instance' then
return nil
end
local jo = b.NormalizeRobloxAsset
local aQu = {'Icon', 'Image', 'TextureId', 'TextureID', 'Thumbnail', 'AssetId', 'IconId'}
for _, aQv in ipairs(aQu) do
local aQw, alO = pcall(pi.GetAttribute, pi, aQv)
if aQw and alO ~= nil then
local alP = jo(alO)
if alP then
return alP
end
end
end
local function alQ(cs)
if cs:IsA('Tool') then
return jo(cs.TextureId)
elseif cs:IsA('Decal') or cs:IsA('Texture') then
return jo(cs.Texture)
elseif cs:IsA('ImageLabel') or cs:IsA('ImageButton') then
return jo(cs.Image)
elseif cs:IsA('SurfaceAppearance') then
return jo(cs.ColorMap)
elseif cs:IsA('SpecialMesh') then
return jo(cs.TextureId) or jo(cs.MeshId)
elseif cs:IsA('MeshPart') then
return jo(cs.TextureID)
end
return nil
end
local alR = alQ(pi)
if alR then
return alR
end
local aQx, ON = pcall(pi.GetDescendants, pi)
if aQx and type(ON) == 'table' then
local aQy = math.min(#ON, 48)
for aQz = 1, aQy do
local alS = alQ(ON[aQz])
if alS then
return alS
end
end
end
return nil
end

function b.ResolveRobloxHeadshot(aQA, alT)
local Bx = tonumber(aQA)
if not Bx or Bx <= 0 then
return
end
task.spawn(function()
local aQB = game:GetService('Players')
local aQC, OO, aQD = pcall(function()
return aQB:GetUserThumbnailAsync(Bx, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)
if aQC and typeof(OO) == 'string' and OO ~= '' then
alT(OO)
if aQD then
return
end
end
local alU = eg(string.format('https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false', Bx))
if alU then
local aQE, By = pcall(am.JSONDecode, am, alU)
local OP = aQE and typeof(By) == 'table' and typeof(By.data) == 'table' and By.data[1] and By.data[1].imageUrl
if typeof(OP) == 'string' and OP ~= '' then
alT(OP)
end
end
end)
end

function b.ResolveStatusInfo(ur)
if typeof(ur) == 'Color3' then
return ur, nil
end
local ct = tostring(ur or ''):lower()
if ur == true or ct == 'active' or ct == 'online' or ct == 'ok' or ct == 'success' or ct == 'running' then
return Color3.fromRGB(35, 165, 90), 'status-active'
elseif ur == false or ct == 'failed' or ct == 'error' or ct == 'fail' or ct == 'dnd' then
return Color3.fromRGB(242, 63, 67), 'status-failed'
elseif ct == 'idle' or ct == 'warn' or ct == 'warning' or ct == 'waiting' then
return Color3.fromRGB(240, 178, 50), 'status-idle'
elseif ct == 'offline' or ct == 'none' then
return Color3.fromRGB(128, 132, 142), nil
end
return nil, nil
end

function b.SetVerifiedBadge(ei, aQF, aQG)
if typeof(ei) ~= 'Instance' then
return nil
end
local ej = ei:FindFirstChild('_RezVerifiedBadge')
if not aQF then
if ej then
ej.Visible = false
end
return ej
end
local ho = tonumber(aQG) or 15
if not ej then
local alV = b.GetCustomIconAsset('verified')
if alV then
ej = b.New('ImageLabel', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(ho, ho),
BackgroundTransparency = 1,
Image = alV,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = ei.ZIndex + 2,
Parent = ei
})
else
ej = b.New('Frame', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(ho, ho),
BackgroundColor3 = Color3.fromRGB(29, 155, 240),
ZIndex = ei.ZIndex + 2,
Parent = ei
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
b.New('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = '✓',
TextSize = math.max(9, ho - 4),
TextColor3 = Color3.new(1, 1, 1),
ZIndex = ei.ZIndex + 3
})
})
end
local function OQ()
if not ej or not ej.Parent or not ej.Visible then
return
end
local OR = ei.TextBounds
local OS = ei.AbsoluteSize
local aQH = math.min(math.ceil(OR.X) + 5, math.max(0, math.floor(OS.X) - ho))
local aQI = math.max(ho, math.min(math.ceil(OR.Y > 0 and OR.Y or ei.TextSize), math.ceil(OS.Y > 0 and OS.Y or ho)))
local aQJ = math.max(0, math.floor((aQI - ho) / 2))
ej.Position = UDim2.fromOffset(aQH, aQJ)
end
b.AddSignal(ei:GetPropertyChangedSignal('TextBounds'), OQ)
b.AddSignal(ei:GetPropertyChangedSignal('AbsoluteSize'), OQ)
task.defer(OQ)
else
ej.Visible = true
end
return ej
end

function b.InspectImageBytes(aX)
if typeof(aX) ~= 'string' or #aX < 24 then
return nil
end
if string.sub(aX, 1, 8) == '\137PNG\r\n\26\n' then
local alW, aQK, aQL, aQM, aQN, aQO, aQP, alX, _, alY = string.byte(aX, 17, 26)
if alW and alX then
local alZ = ((alW * 256 + aQK) * 256 + aQL) * 256 + aQM
local ama = ((aQN * 256 + aQO) * 256 + aQP) * 256 + alX
local aQQ = (alY == 4 or alY == 6) or (string.find(aX, 'tRNS', 1, true) ~= nil)
if alZ > 0 and ama > 0 then
return {width = alZ, height = ama, hasAlpha = aQQ, format = 'png'}
end
end
elseif string.sub(aX, 1, 4) == 'RIFF' and string.sub(aX, 9, 12) == 'WEBP' and #aX >= 30 then
local OT = string.sub(aX, 13, 16)
if OT == 'VP8X' then
local aQR = string.byte(aX, 21) or 0
local amb, aQS, aQT, aQU, aQV, amc = string.byte(aX, 25, 30)
if amb and amc then
local aQW = 1 + amb + aQS * 256 + aQT * 65536
local aQX = 1 + aQU + aQV * 256 + amc * 65536
local aQY = (math.floor(aQR / 16) % 2) == 1
return {width = aQW, height = aQX, hasAlpha = aQY, format = 'webp'}
end
elseif OT == 'VP8L' and #aX >= 25 then
local amd, aQZ, aRa, ame = string.byte(aX, 22, 25)
if amd and ame then
local OU = amd + aQZ * 256 + aRa * 65536 + ame * 16777216
local aRb = (OU % 16384) + 1
local aRc = (math.floor(OU / 16384) % 16384) + 1
local aRd = (math.floor(OU / 268435456) % 2) == 1
return {width = aRb, height = aRc, hasAlpha = aRd, format = 'webp'}
end
elseif OT == 'VP8 ' and #aX >= 30 then
local amf, aRe, aRf, amg = string.byte(aX, 27, 30)
if amf and amg then
local aRg = (amf + aRe * 256) % 16384
local aRh = (aRf + amg * 256) % 16384
return {width = aRg, height = aRh, hasAlpha = false, format = 'webp'}
end
end
elseif string.sub(aX, 1, 2) == '\255\216' then
local ek = 3
local amh = #aX
while ek + 8 <= amh do
if string.byte(aX, ek) ~= 255 then
ek += 1
else
local jp = string.byte(aX, ek + 1)
while jp == 255 and ek + 2 <= amh do
ek += 1
jp = string.byte(aX, ek + 1)
end
if not jp or jp == 217 or jp == 218 then
break
end
if jp == 192 or jp == 193 or jp == 194 then
local ami, aRi, aRj, amj = string.byte(aX, ek + 5, ek + 8)
if ami and amj then
local amk = ami * 256 + aRi
local aml = aRj * 256 + amj
if aml > 0 and amk > 0 then
return {width = aml, height = amk, hasAlpha = false, format = 'jpg'}
end
end
break
end
local amm, amn = string.byte(aX, ek + 2, ek + 3)
if not amm or not amn then
break
end
local amo = amm * 256 + amn
if amo < 2 then
break
end
ek += 2 + amo
end
end
end
return nil
end

function b.InspectImageSourceMeta(aRk)
local pj = bH(aRk)
if pj == '' then
return nil
end
if b.ImageMetaCache[pj] then
return b.ImageMetaCache[pj]
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(pj) then
local aRl, amp = pcall(readfile, pj)
if aRl and typeof(amp) == 'string' then
local OV = b.InspectImageBytes(amp)
if OV then
b.ImageMetaCache[pj] = OV
return OV
end
end
end
return nil
end

function b.FindCompanionCutoutPath(aRm)
local amq = bH(aRm)
if amq == '' or typeof(isfile) ~= 'function' then
return nil
end
local pk = amq:gsub('%.[^%./\\]+$', '')
for _, amr in ipairs({
pk .. '_cutout.webp',
pk .. '_cutout.png',
'Rez/img_cache/' .. (pk:match('([^/\\]+)$') or pk) .. '_cutout.webp',
'Rez/img_cache/' .. (pk:match('([^/\\]+)$') or pk) .. '_cutout.png'
}) do
if isfile(amr) then
return amr
end
end
return nil
end

function b.FindCompanionAtlasPath(aRn)
local ams = bH(aRn)
if ams == '' or typeof(isfile) ~= 'function' then
return nil
end
local Bz = ams:gsub('%.[^%./\\]+$', ''):gsub('_cutout$', '')
local amt = Bz:match('([^/\\]+)$') or Bz
for _, amu in ipairs({
Bz .. '_anim_atlas.webp',
Bz .. '_anim_atlas.png',
'Rez/img_cache/' .. amt .. '_anim_atlas.webp',
'Rez/img_cache/' .. amt .. '_anim_atlas.png'
}) do
if isfile(amu) then
return amu
end
end
return nil
end




function b.BindSmartPopoutLayout(us, aA, aO, q)
local BA = hg(hh.Modules.Layout).IsMobile
local eW = typeof(aA) == 'Instance' and typeof(aO) == 'Instance'
local pl = false
local amv, amw = -1, -1
local function OW(aRo, aRp, aRq, ut, OX, aRr)
if q.AmbientImage and typeof(q.AmbientImage) == 'Instance' then
if OX and OX ~= '' then
q.AmbientImage.Image = OX
end
local amx = tonumber(aRr) or (ut and 48 or 0)
q.AmbientImage.Visible = amx > 1
q.AmbientImage.ImageTransparency = math.clamp(1 - (amx / 48) * 0.72, 0.28, 1)
end
if q.StageMaskGrad and typeof(q.StageMaskGrad) == 'Instance' then
q.StageMaskGrad.Enabled = ut
end
if q.PopMaskGrad and typeof(q.PopMaskGrad) == 'Instance' then
q.PopMaskGrad.Enabled = ut
end
if typeof(q.BodyPool) == 'table' then
for _, OY in ipairs(q.BodyPool) do
if OY.grad and typeof(OY.grad) == 'Instance' then
OY.grad.Enabled = ut
end
end
end
if typeof(q.PopoutPool) == 'table' then
for _, OZ in ipairs(q.PopoutPool) do
if OZ.grad and typeof(OZ.grad) == 'Instance' then
OZ.grad.Enabled = ut
end
end
end
if eW and aA and aA.Parent then
aA.Position = UDim2.fromOffset(aRp, 0)
aA.Size = UDim2.fromOffset(aRo, aRq)
end
end

local function Pa()
if pl or not us or not us.Parent or not aO or not aO.Parent then
return
end
local bj = us.AbsoluteSize.X
if bj <= 4 then
return
end
local Pb = (q.ScrollFrame and q.ScrollFrame.AbsoluteSize and q.ScrollFrame.AbsoluteSize.Y > 100)
and q.ScrollFrame.AbsoluteSize.Y or 420
if eW and math.abs(bj - amv) < 0.25 and math.abs(Pb - amw) < 0.25 and q.ForceRecompute ~= true then
return
end
pl = true
q.ForceRecompute = nil
amv, amw = bj, Pb

if q.IsLoopScene then
local amy = q.BannerMeta
local Pc = math.floor(bj * amy.height / amy.width + .5)
q.ComputedBannerHeight, q.ComputedPopoutHeight = Pc, 0
aA.Size = UDim2.fromScale(1,1)
aA.ScaleType = Enum.ScaleType.Fit
if q.HeaderWrap then q.HeaderWrap.Size = UDim2.new(1,0,0,Pc) end
if q.OnMetricsUpdated then q.OnMetricsUpdated(Pc,0,0) end
pl = false
return
end
local pm = q.PopoutMeta or b.InspectImageSourceMeta(q.PopoutRaw or '')
local aw = q.BannerMeta or b.InspectImageSourceMeta(q.BannerRaw or '')
if not aw and q.BackgroundFallback then aw = b.InspectImageSourceMeta(q.BackgroundFallback) end
local amz = math.max(1, tonumber(q.AtlasCols) or 1)
local amA = math.max(1, tonumber(q.AtlasRows) or 1)

local jq = (pm and pm.width) and (pm.width / amz) or nil
local eX = (pm and pm.height) and (pm.height / amA) or nil
local pn = tonumber(q.AtlasSceneWidth) or jq or (aw and aw.width)
local uu = tonumber(q.AtlasSceneHeight) or eX or (aw and aw.height)

local aP = tonumber(q.BannerHeight) or 0
local hp = tonumber(q.PopoutHeight) or 0

if q.AutoBannerHeight then
local amB = tonumber(q.BannerAspect) or 0.405
if pn and uu and pn > 0 then
local aRs = uu / pn
amB = math.clamp(aRs * 0.68, 0.34, 0.44)
end
local aRt = BA and 182 or math.clamp(math.floor(Pb * 0.44 + 0.5), 210, 340)
local aRu = math.max(1, math.floor(bj * amB + 0.5))
aP = math.clamp(aRu, BA and 136 or 182, aRt)
q.ComputedBannerHeight = aP
elseif aP > 0 and q.FixedBannerHeight ~= true then
local amC = aP
aP = math.clamp(math.floor(bj * 0.22 + 0.5), amC, math.min(math.floor(amC * 1.85), 228))
q.ComputedBannerHeight = aP
elseif aP <= 0 then
aP = us.AbsoluteSize.Y
end

if aA and aA.Parent then
if q.HeaderWrap and q.HeaderWrap.Parent then
q.HeaderWrap.Size = UDim2.new(1, 0, 0, aP)
elseif aA.Parent:IsA('Frame') and aA.Parent.Name == 'BannerHeader' then
aA.Parent.Size = UDim2.new(1, 0, 0, aP)
end
end

local amD = (q.PopoutRaw and q.PopoutRaw ~= '') or (q.AtlasPages ~= nil)
if amD and (q.AutoPopoutHeight or hp <= 0) then
hp = math.clamp(math.floor(aP * 0.145 + 0.5), BA and 22 or 26, BA and 32 or 40)
end
q.ComputedPopoutHeight = hp

if q.OnMetricsUpdated then
q.OnMetricsUpdated(aP, hp)
end

local jr = aP + hp
local aRv = (q.Animated and (not eW or not q.PureAtlas)) and 0.036 or 0


if aA and q.BannerRaw and q.BannerRaw ~= '' and q.PopoutMode ~= 'Standalone' and pn and uu and pn > 0 and uu > 0 then
local eY, el = pn, uu
local aRw = eY / el
local aRx = aRw * 1.15
local hq = eW and math.min(bj, math.floor(jr * aRx + 0.5)) or bj
local BB = math.floor((bj - hq) * 0.5 + 0.5)
local aRy = eW and ((bj - hq) > 6) or false
q.StageX = BB

local uv = math.max(hq / eY, jr / el) * (1 + aRv)
local uw = hq / uv
local amE = jr / uv
local aRz = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aRA = math.clamp(tonumber(q.FocusY) or 0.0, 0, 1)
local Pd = math.clamp((eY - uw) * aRz, 0, math.max(0, eY - uw))
local BC = math.clamp((el - amE) * aRA, 0, math.max(0, el - amE))

local aRB = tonumber(q.AtlasCol) or 0
local aRC = tonumber(q.AtlasRow) or 0
local aRD = aRB * eY
local aRE = aRC * (eX or el)
local BD = q.AtlasHeaderOnly and hp or jr
local amF = math.min(BD / uv, math.max(0, (eX or el) - BC))

aO.AnchorPoint = Vector2.new(0, 0)
if not q.UseOverlaySync then
aO.Position = UDim2.fromOffset(BB, 0)
end
aO.Size = q.UseOverlaySync and UDim2.fromOffset(hq, BD)
or (eW and UDim2.fromOffset(hq, BD) or UDim2.new(1, 0, 0, BD))
aO.ScaleType = Enum.ScaleType.Stretch
aO.ImageRectOffset = Vector2.new(aRD + Pd, aRE + BC)
aO.ImageRectSize = Vector2.new(uw, amF)

local BE = (aw and aw.width) and (aw.width / eY) or 1
local BF = (aw and aw.height) and (aw.height / el) or 1
local BG = uw * BE
local BH = (aP / uv) * BF
local ux = Pd * BE
local uy = (BC + (hp / uv)) * BF
aA.ScaleType = Enum.ScaleType.Stretch
aA.ImageRectOffset = Vector2.new(ux, uy)
aA.ImageRectSize = Vector2.new(BG, BH)
OW(hq, BB, aP, aRy, eW and aA.Image or nil, bj - hq)


if eW then
local bjz = math.max(1, tonumber(q.BodyAtlasCols) or 2)
local uz = nil
if typeof(q.PopoutPool) == 'table' then
for _, Pe in ipairs(q.PopoutPool) do
if Pe.label and Pe.label.ImageTransparency < 0.99 then
uz = Pe
break
end
end
end
if uz and uz.label then
uz.label.ImageRectOffset = aO.ImageRectOffset
uz.label.ImageRectSize = aO.ImageRectSize
end
if typeof(q.BodyPool) == 'table' then
for _, js in ipairs(q.BodyPool) do
if js.label and js.label.ImageTransparency < 0.99 then
if js.label.ZIndex >= 3 then
local amG = js.label.ImageRectOffset
local aRF = math.floor(amG.X / eY) * eY
local aRG = math.floor(amG.Y / el) * el
js.label.ImageRectOffset = Vector2.new(aRF + (ux / BE), aRG + (uy / BF))
js.label.ImageRectSize = Vector2.new(BG / BE, BH / BF)
else
js.label.ImageTransparency = 1
js.label.ZIndex = 1
end
end
end
end
end
q.MetricsDirty = true

q.Metrics = {
mode = 'SceneSync',
cardW = bj, stageW = hq, stageX = BB, cardH = aP, popTop = hp, totalH = jr,
fgCellW = jq or eY, fgCellH = eX or el,
fgRectX = Pd, fgRectY = BC, fgVisW = uw, fgVisH = amF,
bgW = aw and aw.width or eY, bgH = aw and aw.height or el,
bgRectX = ux, bgRectY = uy, bgVisW = BG, bgVisH = BH,
maxBgPanX = math.max(0, (aw and aw.width or eY) - BG - ux),
minBgPanX = math.max(0, ux),
maxBgPanY = math.max(0, (aw and aw.height or el) - BH - uy),
minBgPanY = math.max(0, uy)
}
pl = false
return
end


if not amD and aw and aw.width and aw.width > 0 and aw.height and aw.height > 0 then
local uA, uB = aw.width, aw.height
local aRH = math.max(2.1, (uA / uB) * 1.32)
local lH = eW and math.min(bj, math.floor(aP * aRH + 0.5)) or bj
local amH = math.floor((bj - lH) * 0.5 + 0.5)
local aRI = eW and ((bj - lH) > 6) or false
q.StageX = amH

local amI = math.max(lH / uA, aP / uB)
local Pf = lH / amI
local Pg = aP / amI
local aRJ = math.clamp(tonumber(q.FocusY) or 0.18, 0, 1)
local aRK = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aRL = math.clamp((uA - Pf) * aRK, 0, math.max(0, uA - Pf))
local aRM = math.clamp((uB - Pg) * aRJ, 0, math.max(0, uB - Pg))

aA.ScaleType = Enum.ScaleType.Stretch
aA.ImageRectOffset = Vector2.new(aRL, aRM)
aA.ImageRectSize = Vector2.new(Pf, Pg)
OW(lH, amH, aP, aRI, eW and aA.Image or nil, bj - lH)
q.Metrics = { mode = 'StaticStage', cardW = bj, stageW = lH, cardH = aP, bgW = uA, bgH = uB }
pl = false
return
end

OW(bj, 0, aP, false, nil, 0)
if aA and aA.Parent and not (q.BodyPool ~= nil) then
aA.ScaleType = Enum.ScaleType.Crop
aA.ImageRectOffset = Vector2.zero
aA.ImageRectSize = Vector2.zero
end
q.StageX = 0


if jq and eX and (amz > 1 or amA > 1) then
local aRN = tonumber(q.AtlasCol) or 0
local aRO = tonumber(q.AtlasRow) or 0
aO.ImageRectOffset = Vector2.new(aRN * jq, aRO * eX)
aO.ImageRectSize = Vector2.new(jq, eX)
else
aO.ImageRectOffset = Vector2.zero
aO.ImageRectSize = Vector2.zero
end
local aRP = (jq and eX and eX > 0) and (jq / eX) or 0.88
local aRQ = math.clamp(math.floor(jr * aRP + 0.5), 48, math.floor(bj * 0.65))
local amJ = tostring(q.Side or 'Right'):lower()
aO.ScaleType = Enum.ScaleType.Fit
aO.Size = UDim2.fromOffset(aRQ, jr)
if not q.UseOverlaySync then
if amJ == 'left' then
aO.AnchorPoint = Vector2.new(0, 0)
aO.Position = UDim2.fromOffset(6, 0)
elseif amJ == 'center' then
aO.AnchorPoint = Vector2.new(0.5, 0)
aO.Position = UDim2.new(0.5, 0, 0, 0)
else
aO.AnchorPoint = Vector2.new(1, 0)
aO.Position = UDim2.new(1, -6, 0, 0)
end
end
q.Metrics = {
mode = 'Standalone',
cardW = bj, cardH = aP, popTop = hp, totalH = jr,
fgCellW = jq or 0, fgCellH = eX or 0
}
pl = false
end
b.AddSignal(us:GetPropertyChangedSignal('AbsoluteSize'), Pa)
task.defer(Pa)
return Pa
end

function b.CreateStatusBarsController(aRR, aRS)
local jt = hg(hh.Modules.Layout).IsMobile
local BI = b.New('Frame', {
Name = 'StatusBarsHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = aRS or 3,
Parent = aRR
}, {
b.New('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, jt and 5 or 7)
})
})
local lI = {}
local amK = {Frame = BI, Rows = lI}

function amK:SetBars(BJ)
if typeof(BJ) ~= 'table' or #BJ == 0 then
BI.Visible = false
return
end
BI.Visible = true
local amL = #BJ
for uC = 1, amL do
local em = BJ[uC]
local dz = lI[uC]
if not dz then
local Ph = b.New('Frame', {
Name = 'BarRow_' .. uC,
Size = UDim2.new(1, 0, 0, jt and 22 or 25),
BackgroundTransparency = 1,
LayoutOrder = uC,
Parent = BI
})
local Pi = b.New('Frame', {
Size = UDim2.new(1, 0, 0, jt and 13 or 14),
BackgroundTransparency = 1,
Parent = Ph
})
local aRT = b.New('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = Color3.fromRGB(77, 144, 190),
Parent = Pi
}, {b.New('UICorner', {CornerRadius = UDim.new(1, 0)})})
local amM = b.BindFont(b.New('TextLabel', {
Position = UDim2.fromOffset(11, 0),
Size = UDim2.new(0.58, -11, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = '',
TextSize = jt and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = Pi,
ThemeTag = {TextColor3 = 'Text'}
}), jt and 10 or 11, {minCap = 9, maxCap = 16})
local aRU = b.BindFont(b.New('TextLabel', {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.fromScale(1, 0),
Size = UDim2.new(0.42, 0, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = '',
TextSize = jt and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = Pi,
ThemeTag = {TextColor3 = 'SubText'}
}), jt and 10 or 11, {minCap = 9, maxCap = 16})
local aRV = jt and 6 or 7
local aRW = b.New('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, aRV),
BackgroundColor3 = Color3.fromRGB(22, 25, 32),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = Ph
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
b.New('UIStroke', {Transparency = 0.55, Thickness = 1, ThemeTag = {Color = 'InElementBorder'}})
})
local amN = b.New('UIGradient', {
Rotation = 0,
Color = ColorSequence.new(Color3.fromRGB(77, 144, 190), Color3.fromRGB(115, 185, 235))
})
local aRX = b.New('Frame', {
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
Parent = aRW
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
amN
})
dz = {Frame = Ph, Dot = aRT, Label = amM, ValueLabel = aRU, Fill = aRX, Grad = amN, RawLabel = ''}
b.BindLocale(amM, 'Text', function()
return b.TranslateRaw(dz.RawLabel)
end)
lI[uC] = dz
end
dz.Frame.Visible = true
local amO = tonumber(em.Value) or 0
local amP = math.max(0.0001, tonumber(em.Max) or 100)
local amQ = em.Percent ~= nil and math.clamp(tonumber(em.Percent) or 0, 0, 1) or math.clamp(amO / amP, 0, 1)
local Pj = typeof(em.Color) == 'Color3' and em.Color or Color3.fromRGB(77, 144, 190)
local aRY = typeof(em.Gradient) == 'Color3' and em.Gradient or Pj:Lerp(Color3.new(1, 1, 1), 0.22)
dz.RawLabel = tostring(em.Label or em.Title or '')
dz.Label.Text = b.TranslateRaw(dz.RawLabel)
if em.ValueText ~= nil then
dz.ValueLabel.Text = b.TranslateRaw(tostring(em.ValueText))
else
dz.ValueLabel.Text = string.format('%d / %d (%d%%)', math.floor(amO + 0.5), math.floor(amP + 0.5), math.floor(amQ * 100 + 0.5))
end
dz.Dot.BackgroundColor3 = Pj
dz.Grad.Color = ColorSequence.new(Pj, aRY)
AF:Create(dz.Fill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Size = UDim2.fromScale(amQ, 1)
}):Play()
end
for Pk = amL + 1, #lI do
if lI[Pk] and lI[Pk].Frame then
lI[Pk].Frame.Visible = false
end
end
end
return amK
end

return b
end)()
end,




[29] = function()
local bjA, aRZ, aSa = g(29)
return (function(...)
local Pl
local function aSb()
if not Pl then
pcall(function() Pl = aSa(aRZ.Parent.Creator) end)
end
return Pl
end
return {
SetIcon = function(uD, eZ, po)
if typeof(eZ) ~= 'Instance' or typeof(po) ~= 'string' or po == '' then
return nil
end
local hr = aSb()
if hr and hr.GetCustomIconAsset then
local BK, Pm = hr.GetCustomIconAsset(po)
if not BK then
local Pn = uD[po] or uD[po:lower()]
if typeof(Pn) == 'table' and Pn.Custom then
BK, Pm = hr.GetCustomIconAsset(Pn.Custom)
else
local amR, Po = math.huge, nil
local amS = po:lower()
for uE in next, uD do
if uE ~= 'SetIcon' and typeof(uD[uE]) == 'table' then
local amT = uE:lower()
local BL, BM, ju = #amT, #amS, {}
for amU = 0, BL do ju[amU] = {[0] = amU} end
for amV = 0, BM do ju[0][amV] = amV end
for pp = 1, BL do
for pq = 1, BM do
local aSc = (amT:sub(pp, pp) == amS:sub(pq, pq)) and 0 or 1
ju[pp][pq] = math.min(ju[pp - 1][pq] + 1, ju[pp][pq - 1] + 1, ju[pp - 1][pq - 1] + aSc)
end
end
if ju[BL][BM] < amR then
amR = ju[BL][BM]
Po = uD[uE].Custom or uE
end
end
end
if Po then
BK, Pm = hr.GetCustomIconAsset(Po)
end
end
end
eZ.ImageRectOffset = Vector2.zero
eZ.ImageRectSize = Vector2.zero
eZ.Image = BK or ''
if Pm then
if hr.Registry and hr.Registry[eZ] and hr.Registry[eZ].Properties then
hr.Registry[eZ].Properties.ImageColor3 = nil
end
eZ.ImageColor3 = Color3.new(1, 1, 1)
end
return nil
end
eZ.ImageRectOffset = Vector2.zero
eZ.ImageRectSize = Vector2.zero
eZ.Image = ''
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
local amW = game:GetService'UserInputService'
local aSd = game:GetService'Workspace'

local function Pp()
local uF = aSd.CurrentCamera
if uF and uF.ViewportSize and uF.ViewportSize.X > 0 and uF.ViewportSize.Y > 0 then
return uF.ViewportSize
end
return Vector2.new(1920, 1080)
end

local function amX()
local aSe = Pp()
return (amW.TouchEnabled and not amW.KeyboardEnabled) or aSe.Y < 520
end

local cu = amX()

local function aSf(uG, amY)
local en = Pp()
local amZ = typeof(amY) == 'Vector2' and amY or Vector2.new(cu and 320 or 470, cu and 240 or 380)
local uH, uI
if typeof(uG) == 'UDim2' then
uH = (uG.X.Scale * en.X) + uG.X.Offset
uI = (uG.Y.Scale * en.Y) + uG.Y.Offset
else
uH = cu and math.clamp(en.X * 0.78, 320, 620) or 470
uI = cu and math.clamp(en.Y * 0.88, 260, 420) or 380
end
if uH <= 0 then
uH = cu and math.clamp(en.X * 0.78, 320, 620) or 470
end
if uI <= 0 then
uI = cu and math.clamp(en.Y * 0.88, 260, 420) or 380
end
local aSg = math.max(260, en.X - 16)
local aSh = math.max(200, en.Y - 16)
local BN = math.min(amZ.X, aSg)
local BO = math.min(amZ.Y, aSh)
if cu then
BN = math.min(BN, math.max(260, math.floor(en.X * 0.65)))
BO = math.min(BO, math.max(200, math.floor(en.Y * 0.65)))
end
local aSi = math.clamp(math.floor(uH + 0.5), BN, en.X)
local aSj = math.clamp(math.floor(uI + 0.5), BO, en.Y)
return UDim2.fromOffset(aSi, aSj), Vector2.new(BN, BO)
end

return {
IsMobile = cu,
CheckIsMobile = amX,
GetViewportSize = Pp,
ResolveWindowSize = aSf,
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
local bjB, aSk, aSl = g(31)
return (function(...)
local Pq = {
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
for _, ana in next, Pq.Names do
local Pr = aSl(aSk[ana])
Pr.Name = ana
Pq[Pr.Name] = Pr
end
return Pq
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
local bjC, aSm, aSn = g(91)
return (function(...)
return aSn(aSm.Parent._Index['reselim_flipper@2.0.0']['flipper'])
end)()
end,




[92] = function()
local bjD, aSo, aSp = g(92)
return (function(...)
return aSp(aSo.Parent._Index['littensy_ripple@0.9.3']['ripple'])
end)()
end,




[93] = function()
local bjE, aSq, aSr = g(93)
return (function(...)
return aSr(aSq.Parent._Index['lucasmzreal_fastsignal@10.4.0']['fastsignal'])
end)()
end,




[96] = function()
g(96)
return (function(...)
local Ps, BP, jv, aSs = 'Non-promise value passed into %s at index %s', 'Please pass a list of promises to %s', 'Please pass a handler function to %s!', {__mode = 'k'}

local function dA(Pt)
if type(Pt) == 'function' then
return true
end
if type(Pt) == 'table' then
local anb = getmetatable(Pt)
if anb and type(rawget(anb, '__call')) == 'function' then
return true
end
end
return false
end

local function anc(ane, aSt)
local anf = {}
for _, ang in ipairs(aSt) do
anf[ang] = ang
end
return setmetatable(anf, {
__index = function(bjF, aSu)
error(string.format('%s is not in %s!', aSu, ane), 2)
end,
__newindex = function()
error(string.format('Creating new members in %s is not allowed!', ane), 2)
end
})
end
local aC
do
aC = {
Kind = anc('Promise.Error.Kind', {'ExecutionError', 'AlreadyCancelled', 'NotResolvedInTime', 'TimedOut'})
}
aC.__index = aC

function aC.new(pr, aSv)
pr = pr or {}
return setmetatable({
error = tostring(pr.error) or '[This error has no error text.]',
trace = pr.trace,
context = pr.context,
kind = pr.kind,
parent = aSv,
createdTick = os.clock(),
createdTrace = ai()
}, aC)
end

function aC.is(Pu)
if type(Pu) == 'table' then
local anh = getmetatable(Pu)
if type(anh) == 'table' then
return rawget(Pu, 'error') ~= nil and type(rawget(anh, 'extend')) == 'function'
end
end
return false
end

function aC.isKind(ani, anj)
assert(anj ~= nil, 'Argument #2 to Promise.Error.isKind must not be nil')
return aC.is(ani) and ani.kind == anj
end

function aC:extend(uJ)
uJ = uJ or {}
uJ.kind = uJ.kind or self.kind
return aC.new(uJ, self)
end

function aC:getErrorChain()
local ps = {self}
while ps[#ps].parent do
table.insert(ps, ps[#ps].parent)
end
return ps
end

function aC:__tostring()
local ank = {string.format('-- Promise.Error(%s) --', self.kind or '?')}
for _, Pv in ipairs(self:getErrorChain()) do
table.insert(ank, table.concat({Pv.trace or Pv.error, Pv.context}, '\n'))
end
return table.concat(ank, '\n')
end
end

local function fN(...)
return select('#', ...), {...}
end

local function aSw(aSx, ...)
return aSx, select('#', ...), {...}
end

local function aSy(anl)
assert(anl ~= nil, 'traceback is nil')
return function(BQ)
if type(BQ) == 'table' then
return BQ
end
return aC.new {
error = BQ,
kind = aC.Kind.ExecutionError,
trace = ai(tostring(BQ), 2),
context = 'Promise created at:\n\n' .. anl
}
end
end

local function Pw(aSz, aSA, ...)
return aSw(xpcall(aSA, aSy(aSz), ...))
end

local function anm(aSB, aSC, aSD, aSE)
return function(...)
local aSF, aSG, ann = Pw(aSB, aSC, ...)
if aSF then
aSD(unpack(ann, 1, aSG))
else
aSE(ann[1])
end
end
end

local function aSH(aSI)
return next(aSI) == nil
end
local f = {
Error = aC,
Status = anc('Promise.Status', {'Started', 'Resolved', 'Rejected', 'Cancelled'}),
_getTime = os.clock,
_timeEvent = game:GetService'RunService'.Heartbeat,
_unhandledRejectionCallbacks = {}
}
f.prototype = {}
f.__index = f.prototype

function f._new(aSJ, aSK, pt)
if pt ~= nil and not f.is(pt) then
error('Argument #2 to Promise.new must be a promise or nil', 2)
end
local fa = {
_thread = nil,
_source = aSJ,
_status = f.Status.Started,
_values = nil,
_valuesLength = -1,
_unhandledRejection = true,
_queuedResolve = {},
_queuedReject = {},
_queuedFinally = {},
_cancellationHook = nil,
_parent = pt,
_consumers = setmetatable({}, aSs)
}
if pt and pt._status == f.Status.Started then
pt._consumers[fa] = true
end
setmetatable(fa, f)

local function aSL(...)
fa:_resolve(...)
end

local function ano(...)
fa:_reject(...)
end

local function aSM(Px)
if Px then
if fa._status == f.Status.Cancelled then
Px()
else
fa._cancellationHook = Px
end
end
return fa._status == f.Status.Cancelled
end
fa._thread = coroutine.create(function()
local aSN, _, aSO = Pw(fa._source, aSK, aSL, ano, aSM)
if not aSN then
ano(aSO[1])
end
end)
task.spawn(fa._thread)
return fa
end

function f.new(aSP)
return f._new(ai(nil, 2), aSP)
end

function f:__tostring()
return string.format('Promise(%s)', self._status)
end

function f.defer(aSQ)
local anp, anq = (ai(nil, 2))
anq = f._new(anp, function(aSR, anr, aSS)
local ans
ans = f._timeEvent:Connect(function()
ans:Disconnect()
local aST, _, aSU = Pw(anp, aSQ, aSR, anr, aSS)
if not aST then
anr(aSU[1])
end
end)
end)
return anq
end
f.async = f.defer

function f.resolve(...)
local aSV, aSW = fN(...)
return f._new(ai(nil, 2), function(aSX)
aSX(unpack(aSW, 1, aSV))
end)
end

function f.reject(...)
local aSY, aSZ = fN(...)
return f._new(ai(nil, 2), function(bjG, aTa)
aTa(unpack(aSZ, 1, aSY))
end)
end

function f._try(aTb, aTc, ...)
local aTd, aTe = fN(...)
return f._new(aTb, function(aTf)
aTf(aTc(unpack(aTe, 1, aTd)))
end)
end

function f.try(aTg, ...)
return f._try(ai(nil, 2), aTg, ...)
end

function f._all(aTh, pu, uK)
if type(pu) ~= 'table' then
error(string.format(BP, 'Promise.all'), 3)
end
for aTi, aTj in pairs(pu) do
if not f.is(aTj) then
error(string.format(Ps, 'Promise.all', tostring(aTi)), 3)
end
end
if #pu == 0 or uK == 0 then
return f.resolve {}
end
return f._new(aTh, function(aTk, aTl, aTm)
local Py, ant, BR, Pz, BS = {}, {}, 0, 0, false

local function BT()
for _, aTn in ipairs(ant) do
aTn:cancel()
end
end

local function aTo(aTp, ...)
if BS then
return
end
BR = BR + 1
if uK == nil then
Py[aTp] = ...
else
Py[BR] = ...
end
if BR >= (uK or #pu) then
BS = true
aTk(Py)
BT()
end
end
aTm(BT)
for anu, aTq in ipairs(pu) do
ant[anu] = aTq:andThen(function(...)
aTo(anu, ...)
end, function(...)
Pz = Pz + 1
if uK == nil or #pu - Pz < uK then
BT()
BS = true
aTl(...)
end
end)
end
if BS then
BT()
end
end)
end

function f.all(aTr)
return f._all(ai(nil, 2), aTr)
end

function f.fold(anv, anw, aTs)
assert(type(anv) == 'table', 'Bad argument #1 to Promise.fold: must be a table')
assert(dA(anw), 'Bad argument #2 to Promise.fold: must be a function')
local PA = f.resolve(aTs)
return f.each(anv, function(aTt, aTu)
PA = PA:andThen(function(aTv)
return anw(aTv, aTt, aTu)
end)
end):andThen(function()
return PA
end)
end

function f.some(aTw, anx)
assert(type(anx) == 'number', 'Bad argument #2 to Promise.some: must be a number')
return f._all(ai(nil, 2), aTw, anx)
end

function f.any(aTx)
return f._all(ai(nil, 2), aTx, 1):andThen(function(aTy)
return aTy[1]
end)
end

function f.allSettled(uL)
if type(uL) ~= 'table' then
error(string.format(BP, 'Promise.allSettled'), 2)
end
for aTz, aTA in pairs(uL) do
if not f.is(aTA) then
error(string.format(Ps, 'Promise.allSettled', tostring(aTz)), 2)
end
end
if #uL == 0 then
return f.resolve {}
end
return f._new(ai(nil, 2), function(aTB, bjH, aTC)
local any, anz, PB = {}, {}, 0

local function aTD(aTE, ...)
PB = PB + 1
any[aTE] = ...
if PB >= #uL then
aTB(any)
end
end
aTC(function()
for _, aTF in ipairs(anz) do
aTF:cancel()
end
end)
for anA, aTG in ipairs(uL) do
anz[anA] = aTG:finally(function(...)
aTD(anA, ...)
end)
end
end)
end

function f.race(PC)
assert(type(PC) == 'table', string.format(BP, 'Promise.race'))
for aTH, aTI in pairs(PC) do
assert(f.is(aTI), string.format(Ps, 'Promise.race', tostring(aTH)))
end
return f._new(ai(nil, 2), function(aTJ, anB, aTK)
local anC, anD = {}, false

local function anE()
for _, aTL in ipairs(anC) do
aTL:cancel()
end
end

local function PD(aTM)
return function(...)
anE()
anD = true
return aTM(...)
end
end
if aTK(PD(anB)) then
return
end
for aTN, aTO in ipairs(PC) do
anC[aTN] = aTO:andThen(PD(aTJ), PD(anB))
end
if anD then
anE()
end
end)
end

function f.each(anF, anG)
assert(type(anF) == 'table', string.format(BP, 'Promise.each'))
assert(dA(anG), string.format(jv, 'Promise.each'))
return f._new(ai(nil, 2), function(aTP, BU, aTQ)
local anH, PE, anI = {}, {}, false

local function uM()
for _, aTR in ipairs(PE) do
aTR:cancel()
end
end
aTQ(function()
anI = true
uM()
end)
local PF = {}
for PG, lJ in ipairs(anF) do
if f.is(lJ) then
if lJ:getStatus() == f.Status.Cancelled then
uM()
return BU(aC.new {
error = 'Promise is cancelled',
kind = aC.Kind.AlreadyCancelled,
                                    context = string.format([[The Promise that was part of the array at index %d passed into Promise.each was already cancelled when Promise.each began.

That Promise was created at:

%s]], PG, lJ._source)
})
elseif lJ:getStatus() == f.Status.Rejected then
uM()
return BU(select(2, lJ:await()))
end
local anJ = lJ:andThen(function(...)
return ...
end)
table.insert(PE, anJ)
PF[PG] = anJ
else
PF[PG] = lJ
end
end
for anK, uN in ipairs(PF) do
if f.is(uN) then
local anL
anL, uN = uN:await()
if not anL then
uM()
return BU(uN)
end
end
if anI then
return
end
local anM = f.resolve(anG(uN, anK))
table.insert(PE, anM)
local aTS, anN = anM:await()
if not aTS then
uM()
return BU(anN)
end
anH[anK] = anN
end
aTP(anH)
end)
end

function f.is(PH)
if type(PH) ~= 'table' then
return false
end
local uO = getmetatable(PH)
if uO == f then
return true
elseif uO == nil then
return dA(PH.andThen)
elseif type(uO) == 'table' and type(rawget(uO, '__index')) == 'table' and dA(rawget(rawget(uO, '__index'), 'andThen')) then
return true
end
return false
end

function f.promisify(aTT)
return function(...)
return f._try(ai(nil, 2), aTT, ...)
end
end
do
local cR, pv

function f.delay(uP)
assert(type(uP) == 'number', 'Bad argument #1 to Promise.delay, must be a number.')
if not (uP >= 1.6666666666666665E-2) or uP == math.huge then
uP = 1.6666666666666665E-2
end
return f._new(ai(nil, 2), function(aTU, bjI, aTV)
local anO = f._getTime()
local PI = anO + uP
local fb = {resolve = aTU, startTime = anO, endTime = PI}
if pv == nil then
cR = fb
pv = f._timeEvent:Connect(function()
local aTW = f._getTime()
while cR ~= nil and cR.endTime < aTW do
local PJ = cR
cR = PJ.next
if cR == nil then
pv:Disconnect()
pv = nil
else
cR.previous = nil
end
PJ.resolve(f._getTime() - PJ.startTime)
end
end)
else
if cR.endTime < PI then
local uQ = cR
local lK = uQ.next
while lK ~= nil and lK.endTime < PI do
uQ = lK
lK = uQ.next
end
uQ.next = fb
fb.previous = uQ
if lK ~= nil then
fb.next = lK
lK.previous = fb
end
else
fb.next = cR
cR.previous = fb
cR = fb
end
end
aTV(function()
local pw = fb.next
if cR == fb then
if pw == nil then
pv:Disconnect()
pv = nil
else
pw.previous = nil
end
cR = pw
else
local anP = fb.previous
anP.next = pw
if pw ~= nil then
pw.previous = anP
end
end
end)
end)
end
end

function f.prototype:timeout(anQ, anR)
local aTX = ai(nil, 2)
return f.race {
f.delay(anQ):andThen(function()
return f.reject(anR == nil and aC.new {
kind = aC.Kind.TimedOut,
error = 'Timed out',
context = string.format('Timeout of %d seconds exceeded.\n:timeout() called at:\n\n%s', anQ, aTX)
} or anR)
end),
self
}
end

function f.prototype:getStatus()
return self._status
end

function f.prototype:_andThen(PK, anS, anT)
self._unhandledRejection = false
if self._status == f.Status.Cancelled then
local anU = f.new(function() end)
anU:cancel()
return anU
end
return f._new(PK, function(PL, PM, aTY)
local BV = PL
if anS then
BV = anm(PK, anS, PL, PM)
end
local BW = PM
if anT then
BW = anm(PK, anT, PL, PM)
end
if self._status == f.Status.Started then
table.insert(self._queuedResolve, BV)
table.insert(self._queuedReject, BW)
aTY(function()
if self._status == f.Status.Started then
table.remove(self._queuedResolve, table.find(self._queuedResolve, BV))
table.remove(self._queuedReject, table.find(self._queuedReject, BW))
end
end)
elseif self._status == f.Status.Resolved then
BV(unpack(self._values, 1, self._valuesLength))
elseif self._status == f.Status.Rejected then
BW(unpack(self._values, 1, self._valuesLength))
end
end, self)
end

function f.prototype:andThen(PN, PO)
assert(PN == nil or dA(PN), string.format(jv, 'Promise:andThen'))
assert(PO == nil or dA(PO), string.format(jv, 'Promise:andThen'))
return self:_andThen(ai(nil, 2), PN, PO)
end

function f.prototype:catch(PP)
assert(PP == nil or dA(PP), string.format(jv, 'Promise:catch'))
return self:_andThen(ai(nil, 2), nil, PP)
end

function f.prototype:tap(anV)
assert(dA(anV), string.format(jv, 'Promise:tap'))
return self:_andThen(ai(nil, 2), function(...)
local anW = anV(...)
if f.is(anW) then
local aTZ, aUa = fN(...)
return anW:andThen(function()
return unpack(aUa, 1, aTZ)
end)
end
return ...
end)
end

function f.prototype:andThenCall(anX, ...)
assert(dA(anX), string.format(jv, 'Promise:andThenCall'))
local aUb, aUc = fN(...)
return self:_andThen(ai(nil, 2), function()
return anX(unpack(aUc, 1, aUb))
end)
end

function f.prototype:andThenReturn(...)
local aUd, aUe = fN(...)
return self:_andThen(ai(nil, 2), function()
return unpack(aUe, 1, aUd)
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
for aUf in pairs(self._consumers) do
aUf:cancel()
end
self:_finalize()
end

function f.prototype:_consumerCancelled(aUg)
if self._status ~= f.Status.Started then
return
end
self._consumers[aUg] = nil
if next(self._consumers) == nil then
self:cancel()
end
end

function f.prototype:_finally(aUh, anY)
self._unhandledRejection = false
local aUi = f._new(aUh, function(PQ, aUj, aUk)
local PR
aUk(function()
self:_consumerCancelled(self)
if PR then
PR:cancel()
end
end)
local PS = PQ
if anY then
PS = function(...)
local PT = anY(...)
if f.is(PT) then
PR = PT
PT:finally(function(aUl)
if aUl ~= f.Status.Rejected then
PQ(self)
end
end):catch(function(...)
aUj(...)
end)
else
PQ(self)
end
end
end
if self._status == f.Status.Started then
table.insert(self._queuedFinally, PS)
else
PS(self._status)
end
end)
return aUi
end

function f.prototype:finally(PU)
assert(PU == nil or dA(PU), string.format(jv, 'Promise:finally'))
return self:_finally(ai(nil, 2), PU)
end

function f.prototype:finallyCall(anZ, ...)
assert(dA(anZ), string.format(jv, 'Promise:finallyCall'))
local aUm, aUn = fN(...)
return self:_finally(ai(nil, 2), function()
return anZ(unpack(aUn, 1, aUm))
end)
end

function f.prototype:finallyReturn(...)
local aUo, aUp = fN(...)
return self:_finally(ai(nil, 2), function()
return unpack(aUp, 1, aUo)
end)
end

function f.prototype:awaitStatus()
self._unhandledRejection = false
if self._status == f.Status.Started then
local aUq = coroutine.running()
self:finally(function()
task.spawn(aUq)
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

local function aUr(aUs, ...)
return aUs == f.Status.Resolved, ...
end

function f.prototype:await()
return aUr(self:awaitStatus())
end

local function aUt(aUu, ...)
if aUu ~= f.Status.Resolved then
error((...) == nil and 'Expected Promise rejected with no value.' or (...), 3)
end
return ...
end

function f.prototype:expect()
return aUt(self:awaitStatus())
end
f.prototype.awaitValue = f.prototype.expect

function f.prototype:_unwrap()
if self._status == f.Status.Started then
error('Promise has not resolved or rejected.', 2)
end
local aUv = self._status == f.Status.Resolved
return aUv, unpack(self._values, 1, self._valuesLength)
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
                        local aUw = string.format([[When returning a Promise from andThen, extra arguments are discarded! See:

%s]], self._source)
warn(aUw)
end
local BX = ...
local BY = BX:andThen(function(...)
self:_resolve(...)
end, function(...)
local PV = BX._values[1]
if BX._error then
PV = aC.new {
error = BX._error,
kind = aC.Kind.ExecutionError,
context = [=[[No stack trace available as this Promise originated from an older version of the Promise library (< v2)]]=]
}
end
if aC.isKind(PV, aC.Kind.ExecutionError) then
return self:_reject(PV:extend {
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
if BY._status == f.Status.Cancelled then
self:cancel()
elseif BY._status == f.Status.Started then
self._parent = BY
BY._consumers[self] = true
end
return
end
self._status = f.Status.Resolved
self._valuesLength, self._values = fN(...)
for _, aUx in ipairs(self._queuedResolve) do
coroutine.wrap(aUx)(...)
end
self:_finalize()
end

function f.prototype:_reject(...)
if self._status ~= f.Status.Started then
return
end
self._status = f.Status.Rejected
self._valuesLength, self._values = fN(...)
if not aSH(self._queuedReject) then
for _, aUy in ipairs(self._queuedReject) do
coroutine.wrap(aUy)(...)
end
else
local aUz = tostring((...))
coroutine.wrap(function()
f._timeEvent:Wait()
if not self._unhandledRejection then
return
end
local aUA = string.format('Unhandled Promise rejection:\n\n%s\n\n%s', aUz, self._source)
for _, aUB in ipairs(f._unhandledRejectionCallbacks) do
task.spawn(aUB, self, unpack(self._values, 1, self._valuesLength))
end
if f.TEST then
return
end
warn(aUA)
end)()
end
self:_finalize()
end

function f.prototype:_finalize()
for _, aUC in ipairs(self._queuedFinally) do
coroutine.wrap(aUC)(self._status)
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

function f.prototype:now(aoa)
local aob = ai(nil, 2)
if self._status == f.Status.Resolved then
return self:_andThen(aob, function(...)
return ...
end)
else
return f.reject(aoa == nil and aC.new {
kind = aC.Kind.NotResolvedInTime,
error = 'This Promise was not resolved in time for :now()',
context = ':now() was called at:\n\n' .. aob
} or aoa)
end
end

function f.retry(PW, PX, ...)
assert(dA(PW), 'Parameter #1 to Promise.retry must be a function')
assert(type(PX) == 'number', 'Parameter #2 to Promise.retry must be a number')
local aUD, aUE = {...}, select('#', ...)
return f.resolve(PW(...)):catch(function(...)
if PX > 0 then
return f.retry(PW, PX - 1, unpack(aUD, 1, aUE))
else
return f.reject(...)
end
end)
end

function f.retryWithDelay(PY, PZ, Qa, ...)
assert(dA(PY), 'Parameter #1 to Promise.retry must be a function')
assert(type(PZ) == 'number', 'Parameter #2 (times) to Promise.retry must be a number')
assert(type(Qa) == 'number', 'Parameter #3 (seconds) to Promise.retry must be a number')
local aUF, aUG = {...}, select('#', ...)
return f.resolve(PY(...)):catch(function(...)
if PZ > 0 then
f.delay(Qa):await()
return f.retryWithDelay(PY, PZ - 1, Qa, unpack(aUF, 1, aUG))
else
return f.reject(...)
end
end)
end

function f.fromEvent(aUH, Qb)
Qb = Qb or function()
return true
end
return f._new(ai(nil, 2), function(aUI, bjJ, aUJ)
local aoc, uR = false

local function Qc()
uR:Disconnect()
uR = nil
end
uR = aUH:Connect(function(...)
local aod = Qb(...)
if aod == true then
aUI(...)
if uR then
Qc()
else
aoc = true
end
elseif type(aod) ~= 'boolean' then
error'Promise.fromEvent predicate should always return a boolean'
end
end)
if aoc and uR then
return Qc()
end
aUJ(Qc)
end)
end

function f.onUnhandledRejection(aoe)
table.insert(f._unhandledRejectionCallbacks, aoe)
return function()
local aof = table.find(f._unhandledRejectionCallbacks, aoe)
if aof then
table.remove(f._unhandledRejectionCallbacks, aof)
end
end
end
return f
end)()
end,




[97] = function()
local bjK, aUK, aUL = g(97)
return (function(...)
return function()
local a = aUL(aUK.Parent)
a.TEST = true
local aog = Instance.new'BindableEvent'
a._timeEvent = aog.Event
local cv
do
local Qd = 0
a._getTime = function()
return Qd
end

function cv(BZ)
BZ = BZ or (1.6666666666666665E-2)
Qd = Qd + BZ
aog:Fire(BZ)
end
end

local function lL(...)
local aUM = select('#', ...)
return aUM, {...}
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
local aUN, Qe = a.new(function(bjL, aUO)
aUO(1, 2)
end), 0

local function aUP(aUQ, aUR, aUS)
Qe += 1
expect(aUQ).to.equal(aUN)
expect(aUR).to.equal(1)
expect(aUS).to.equal(2)
end
local aUT = a.onUnhandledRejection(aUP)
cv()
expect(Qe).to.equal(1)
aUT()
a.new(function(bjM, aUU)
aUU(3, 4)
end)
cv()
expect(Qe).to.equal(1)
end)
end)
describe('Promise.new', function()
it('should instantiate with a callback', function()
local aUV = a.new(function() end)
expect(aUV).to.be.ok()
end)
it('should invoke the given callback with resolve and reject', function()
local Qf, aoh, aoi = 0
local aoj = a.new(function(aUW, aUX)
Qf = Qf + 1
aoh = aUW
aoi = aUX
end)
expect(aoj).to.be.ok()
expect(Qf).to.equal(1)
expect(aoh).to.be.a'function'
expect(aoi).to.be.a'function'
expect(aoj:getStatus()).to.equal(a.Status.Started)
end)
it('should resolve promises on resolve()', function()
local Qg = 0
local aok = a.new(function(aUY)
Qg = Qg + 1
aUY()
end)
expect(aok).to.be.ok()
expect(Qg).to.equal(1)
expect(aok:getStatus()).to.equal(a.Status.Resolved)
end)
it('should reject promises on reject()', function()
local Qh = 0
local aol = a.new(function(bjN, aUZ)
Qh = Qh + 1
aUZ()
end)
expect(aol).to.be.ok()
expect(Qh).to.equal(1)
expect(aol:getStatus()).to.equal(a.Status.Rejected)
end)
it('should reject on error in callback', function()
local Qi = 0
local uS = a.new(function()
Qi = Qi + 1
error'hahah'
end)
expect(uS).to.be.ok()
expect(Qi).to.equal(1)
expect(uS:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(uS._values[1]):find'hahah').to.be.ok()
expect(tostring(uS._values[1]):find'init.spec').to.be.ok()
expect(tostring(uS._values[1]):find'runExecutor').to.be.ok()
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
local aom = Instance.new'BindableEvent'
local Qj = a.new(function(aVa)
aom.Event:Wait()
aVa(5)
end)
expect(Qj:getStatus()).to.equal(a.Status.Started)
aom:Fire()
expect(Qj:getStatus()).to.equal(a.Status.Resolved)
expect(Qj._values[1]).to.equal(5)
end)
it('should preserve stack traces of resolve-chained promises', function()
local function aVb(aVc)
error(aVc)
end
local aon = a.new(function(aVd)
aVd(a.new(function()
aVb'sample text'
end))
end)
expect(aon:getStatus()).to.equal(a.Status.Rejected)
local uT = tostring(aon._values[1])
expect(uT:find'sample text').to.be.ok()
expect(uT:find'nestedCall').to.be.ok()
expect(uT:find'runExecutor').to.be.ok()
expect(uT:find'runPlanNode').to.be.ok()
expect(uT:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
end)
it('should report errors from Promises with _error (< v2)', function()
local aoo = a.reject()
aoo._error = 'Sample error'
local aop = a.resolve():andThenReturn(aoo)
expect(aop:getStatus()).to.equal(a.Status.Rejected)
local Qk = tostring(aop._values[1])
expect(Qk:find'Sample error').to.be.ok()
expect(Qk:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
expect(Qk:find'%[No stack trace available').to.be.ok()
end)
it('should allow callable tables', function()
local aVe, aoq = a.new(setmetatable({}, {
__call = function(bjO, aVf)
aVf(1)
end
})), false
aVe:andThen(setmetatable({}, {
__call = function(bjP, aVg)
expect(aVg).to.equal(1)
aoq = true
end
}))
expect(aoq).to.equal(true)
end)
itSKIP('should close the thread after resolve', function()
local Ql = 0
a.new(function(aVh)
Ql += 1
aVh()
a.delay(1):await()
Ql += 1
end)
task.wait(1)
expect(Ql).to.equal(1)
end)
end)
describe('Promise.defer', function()
it('should execute after the time event', function()
local uU = 0
local aor = a.defer(function(aos, aVi, aVj, aVk)
expect(type(aos)).to.equal'function'
expect(type(aVi)).to.equal'function'
expect(type(aVj)).to.equal'function'
expect(type(aVk)).to.equal'nil'
uU = uU + 1
aos'foo'
end)
expect(uU).to.equal(0)
expect(aor:getStatus()).to.equal(a.Status.Started)
cv()
expect(uU).to.equal(1)
expect(aor:getStatus()).to.equal(a.Status.Resolved)
cv()
expect(uU).to.equal(1)
end)
end)
describe('Promise.delay', function()
it('should schedule promise resolution', function()
local Qm = a.delay(1)
expect(Qm:getStatus()).to.equal(a.Status.Started)
cv()
expect(Qm:getStatus()).to.equal(a.Status.Started)
cv(1)
expect(Qm:getStatus()).to.equal(a.Status.Resolved)
end)
it('should allow for delays to be cancelled', function()
local Ca = a.delay(2)
a.delay(1):andThen(function()
Ca:cancel()
end)
expect(Ca:getStatus()).to.equal(a.Status.Started)
cv()
expect(Ca:getStatus()).to.equal(a.Status.Started)
cv(1)
expect(Ca:getStatus()).to.equal(a.Status.Cancelled)
cv(1)
end)
end)
describe('Promise.resolve', function()
it('should immediately resolve with a value', function()
local Cb = a.resolve(5, 6)
expect(Cb).to.be.ok()
expect(Cb:getStatus()).to.equal(a.Status.Resolved)
expect(Cb._values[1]).to.equal(5)
expect(Cb._values[2]).to.equal(6)
end)
it('should chain onto passed promises', function()
local Qn = a.resolve(a.new(function(bjQ, aVl)
aVl(7)
end))
expect(Qn).to.be.ok()
expect(Qn:getStatus()).to.equal(a.Status.Rejected)
expect(Qn._values[1]).to.equal(7)
end)
end)
describe('Promise.reject', function()
it('should immediately reject with a value', function()
local Cc = a.reject(6, 7)
expect(Cc).to.be.ok()
expect(Cc:getStatus()).to.equal(a.Status.Rejected)
expect(Cc._values[1]).to.equal(6)
expect(Cc._values[2]).to.equal(7)
end)
it('should pass a promise as-is as an error', function()
local aot = a.new(function(aVm)
aVm(6)
end)
local Qo = a.reject(aot)
expect(Qo).to.be.ok()
expect(Qo:getStatus()).to.equal(a.Status.Rejected)
expect(Qo._values[1]).to.equal(aot)
end)
end)
describe('Promise:andThen', function()
it('should allow yielding', function()
local aou = Instance.new'BindableEvent'
local Qp = a.resolve():andThen(function()
aou.Event:Wait()
return 5
end)
expect(Qp:getStatus()).to.equal(a.Status.Started)
aou:Fire()
expect(Qp:getStatus()).to.equal(a.Status.Resolved)
expect(Qp._values[1]).to.equal(5)
end)
it('should run andThens on a new thread', function()
local aVn, aov = (Instance.new'BindableEvent')
local Qq = a.new(function(aVo)
aov = aVo
end)
local aVp, aow = Qq:andThen(function()
aVn.Event:Wait()
return 5
end), Qq:andThen(function()
return 'foo'
end)
expect(Qq:getStatus()).to.equal(a.Status.Started)
aov()
expect(aow:getStatus()).to.equal(a.Status.Resolved)
expect(aow._values[1]).to.equal'foo'
expect(aVp:getStatus()).to.equal(a.Status.Started)
end)
it('should chain onto resolved promises', function()
local Qr, Qs, uV, aox, aoy = 0, 0, (a.resolve(5))
local Cd = uV:andThen(function(...)
aoy, aox = lL(...)
Qr = Qr + 1
end, function()
Qs = Qs + 1
end)
expect(Qs).to.equal(0)
expect(Qr).to.equal(1)
expect(aoy).to.equal(1)
expect(aox[1]).to.equal(5)
expect(uV).to.be.ok()
expect(uV:getStatus()).to.equal(a.Status.Resolved)
expect(uV._values[1]).to.equal(5)
expect(Cd).to.be.ok()
expect(Cd).never.to.equal(uV)
expect(Cd:getStatus()).to.equal(a.Status.Resolved)
expect(#Cd._values).to.equal(0)
end)
it('should chain onto rejected promises', function()
local Qt, Qu, uW, aoz, aoA = 0, 0, (a.reject(5))
local Ce = uW:andThen(function(...)
Qu = Qu + 1
end, function(...)
aoA, aoz = lL(...)
Qt = Qt + 1
end)
expect(Qu).to.equal(0)
expect(Qt).to.equal(1)
expect(aoA).to.equal(1)
expect(aoz[1]).to.equal(5)
expect(uW).to.be.ok()
expect(uW:getStatus()).to.equal(a.Status.Rejected)
expect(uW._values[1]).to.equal(5)
expect(Ce).to.be.ok()
expect(Ce).never.to.equal(uW)
expect(Ce:getStatus()).to.equal(a.Status.Resolved)
expect(#Ce._values).to.equal(0)
end)
it('should reject on error in callback', function()
local Qv = 0
local uX = a.resolve(1):andThen(function()
Qv = Qv + 1
error'hahah'
end)
expect(uX).to.be.ok()
expect(Qv).to.equal(1)
expect(uX:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(uX._values[1]):find'hahah').to.be.ok()
expect(tostring(uX._values[1]):find'init.spec').to.be.ok()
expect(tostring(uX._values[1]):find'runExecutor').to.be.ok()
end)
it('should chain onto asynchronously resolved promises', function()
local Cf, Cg, aoB, aoC, aoD = 0, 0
local uY = a.new(function(aVq)
aoD = aVq
end)
local Ch = uY:andThen(function(...)
aoB = {...}
aoC = select('#', ...)
Cf = Cf + 1
end, function()
Cg = Cg + 1
end)
expect(Cf).to.equal(0)
expect(Cg).to.equal(0)
aoD(6)
expect(Cg).to.equal(0)
expect(Cf).to.equal(1)
expect(aoC).to.equal(1)
expect(aoB[1]).to.equal(6)
expect(uY).to.be.ok()
expect(uY:getStatus()).to.equal(a.Status.Resolved)
expect(uY._values[1]).to.equal(6)
expect(Ch).to.be.ok()
expect(Ch).never.to.equal(uY)
expect(Ch:getStatus()).to.equal(a.Status.Resolved)
expect(#Ch._values).to.equal(0)
end)
it('should chain onto asynchronously rejected promises', function()
local Ci, Cj, aoE, aoF, aoG = 0, 0
local uZ = a.new(function(bjR, aVr)
aoG = aVr
end)
local Ck = uZ:andThen(function()
Cj = Cj + 1
end, function(...)
aoE = {...}
aoF = select('#', ...)
Ci = Ci + 1
end)
expect(Ci).to.equal(0)
expect(Cj).to.equal(0)
aoG(6)
expect(Cj).to.equal(0)
expect(Ci).to.equal(1)
expect(aoF).to.equal(1)
expect(aoE[1]).to.equal(6)
expect(uZ).to.be.ok()
expect(uZ:getStatus()).to.equal(a.Status.Rejected)
expect(uZ._values[1]).to.equal(6)
expect(Ck).to.be.ok()
expect(Ck).never.to.equal(uZ)
expect(Ck:getStatus()).to.equal(a.Status.Resolved)
expect(#Ck._values).to.equal(0)
end)
it('should propagate errors through multiple levels', function()
local aoH, aoI, aoJ
a.new(function(bjS, aVs)
aVs(1, 2, 3)
end):andThen(function() end):catch(function(aVt, aVu, aVv)
aoH, aoI, aoJ = aVt, aVu, aVv
end)
expect(aoH).to.equal(1)
expect(aoI).to.equal(2)
expect(aoJ).to.equal(3)
end)
it([[should not call queued callbacks from a cancelled sub-promise]], function()
local Qw, aoK = 0
local aoL = a.new(function(aVw)
aoK = aVw
end)
aoL:andThen(function()
Qw += 1
end)
aoL:andThen(function()
Qw += 1
end):cancel()
aoK'foo'
expect(Qw).to.equal(1)
end)
end)
describe('Promise:cancel', function()
it([[should mark promises as cancelled and not resolve or reject them]], function()
local Qx, Qy = 0, 0
local Qz = a.new(function() end):andThen(function()
Qx = Qx + 1
end):finally(function()
Qy = Qy + 1
end)
Qz:cancel()
Qz:cancel()
expect(Qx).to.equal(0)
expect(Qy).to.equal(1)
expect(Qz:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should call the cancellation hook once', function()
local QA = 0
local aoM = a.new(function(bjT, bjU, aVx)
aVx(function()
QA = QA + 1
end)
end)
aoM:cancel()
aoM:cancel()
expect(QA).to.equal(1)
end)
it('should propagate cancellations', function()
local va = a.new(function() end)
local Cl, Cm = va:andThen(), va:andThen()
expect(va:getStatus()).to.equal(a.Status.Started)
expect(Cl:getStatus()).to.equal(a.Status.Started)
expect(Cm:getStatus()).to.equal(a.Status.Started)
Cl:cancel()
expect(va:getStatus()).to.equal(a.Status.Started)
expect(Cl:getStatus()).to.equal(a.Status.Cancelled)
expect(Cm:getStatus()).to.equal(a.Status.Started)
Cm:cancel()
expect(va:getStatus()).to.equal(a.Status.Cancelled)
expect(Cl:getStatus()).to.equal(a.Status.Cancelled)
expect(Cm:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should affect downstream promises', function()
local aoN = a.new(function() end)
local aVy = aoN:andThen()
aoN:cancel()
expect(aVy:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should track consumers', function()
local aVz, aoO = a.new(function() end), a.resolve()
local QB = aoO:andThen(function()
return aVz
end)
local Cn = a.new(function(aVA)
aVA(QB)
end)
local aoP = Cn:andThen(function() end)
expect(QB._parent).to.never.equal(aoO)
expect(Cn._parent).to.never.equal(QB)
expect(Cn._consumers[aoP]).to.be.ok()
expect(aoP._parent).to.equal(Cn)
end)
it('should cancel resolved pending promises', function()
local aoQ = a.new(function() end)
local aoR = a.new(function(aVB)
aVB(aoQ)
end):finally(function() end)
aoR:cancel()
expect(aoQ._status).to.equal(a.Status.Cancelled)
expect(aoR._status).to.equal(a.Status.Cancelled)
end)
it('should close the promise thread', function()
local QC = 0
local aVC = a.new(function()
QC += 1
a.delay(1):await()
QC += 1
end)
aVC:cancel()
cv(2)
expect(QC).to.equal(1)
end)
end)
describe('Promise:finally', function()
it('should be called upon resolve, reject, or cancel', function()
local QD = 0

local function vb()
QD = QD + 1
end
a.new(function(aVD, bjV)
aVD()
end):finally(vb)
a.resolve():andThen(function() end):finally(vb):finally(vb)
a.reject():finally(vb)
local aVE = a.new(function() end):finally(vb)
aVE:cancel()
expect(QD).to.equal(5)
end)
it('should not forward return values', function()
local aoS
a.resolve(2):finally(function()
return 1
end):andThen(function(aVF)
aoS = aVF
end)
expect(aoS).to.equal(2)
end)
it('should not consume rejections', function()
local aoT, aoU = false, false
a.reject(5):finally(function()
return 42
end):andThen(function()
aoU = true
end):catch(function(aVG)
aoT = true
expect(aVG).to.equal(5)
end)
expect(aoT).to.equal(true)
expect(aoU).to.equal(false)
end)
it('should wait for returned promises', function()
local aoV
local QE = a.reject'foo':finally(function()
return a.new(function(aVH)
aoV = aVH
end)
end)
expect(QE:getStatus()).to.equal(a.Status.Started)
aoV()
expect(QE:getStatus()).to.equal(a.Status.Rejected)
local _, aVI = QE:_unwrap()
expect(aVI).to.equal'foo'
end)
it("should reject with a returned rejected promise's value", function()
local aoW
local QF = a.reject'foo':finally(function()
return a.new(function(bjW, aVJ)
aoW = aVJ
end)
end)
expect(QF:getStatus()).to.equal(a.Status.Started)
aoW'bar'
expect(QF:getStatus()).to.equal(a.Status.Rejected)
local _, aVK = QF:_unwrap()
expect(aVK).to.equal'bar'
end)
it('should reject when handler errors', function()
local aoX = {}
local aVL = a.reject'bar':finally(function()
error(aoX)
end)
local aVM, aVN = aVL:_unwrap()
expect(aVM).to.equal(false)
expect(aVN).to.equal(aoX)
end)
it('should not prevent cancellation', function()
local QG, aoY = a.new(function() end), false
QG:finally(function()
aoY = true
end)
local aVO = QG:andThen(function() end)
aVO:cancel()
expect(QG:getStatus()).to.equal(a.Status.Cancelled)
expect(aoY).to.equal(true)
end)
it('should propagate cancellation downwards', function()
local aoZ, aVP, QH = false, false, a.new(function() end)
local aVQ = QH:finally(function()
aoZ = true
end)
QH:cancel()
expect(QH:getStatus()).to.equal(a.Status.Cancelled)
expect(aVQ:getStatus()).to.equal(a.Status.Cancelled)
expect(aoZ).to.equal(true)
expect(aVP).to.equal(false)
end)
it('should propagate cancellation upwards', function()
local apa, aVR, apb = false, false, a.new(function() end)
local apc = apb:finally(function()
apa = true
end)
apc:cancel()
expect(apb:getStatus()).to.equal(a.Status.Cancelled)
expect(apc:getStatus()).to.equal(a.Status.Cancelled)
expect(apa).to.equal(true)
expect(aVR).to.equal(false)
end)
it('should cancel returned promise if cancelled', function()
local apd = a.new(function() end)
local aVS = a.resolve():finally(function()
return apd
end)
aVS:cancel()
expect(apd:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.all', function()
it('should error if given something other than a table', function()
expect(function()
a.all(1)
end).to.throw()
end)
it([[should resolve instantly with an empty table if given no promises]], function()
local ape = a.all {}
local aVT, apf = ape:_unwrap()
expect(aVT).to.equal(true)
expect(ape:getStatus()).to.equal(a.Status.Resolved)
expect(apf).to.be.a'table'
expect(next(apf)).to.equal(nil)
end)
it('should error if given non-promise values', function()
expect(function()
a.all {{}, {}, {}}
end).to.throw()
end)
it([[should wait for all promises to be resolved and return their values]], function()
local apg, aph, api = {}, lL(1, 'A string', nil, false)
local QI = {}
for QJ = 1, aph do
QI[QJ] = a.new(function(aVU)
apg[QJ] = {aVU, api[QJ]}
end)
end
local apj = a.all(QI)
for _, apk in ipairs(apg) do
expect(apj:getStatus()).to.equal(a.Status.Started)
apk[1](apk[2])
end
local apl, aVV = lL(apj:_unwrap())
local aVW, QK = unpack(aVV, 1, apl)
expect(apl).to.equal(2)
expect(aVW).to.equal(true)
expect(QK).to.be.a'table'
expect(#QK).to.equal(#QI)
for apm = 1, aph do
expect(QK[apm]).to.equal(api[apm])
end
end)
it('should reject if any individual promise rejected', function()
local apn, apo
local aVX, app = a.new(function(bjX, aVY)
apn = aVY
end), a.new(function(aVZ)
apo = aVZ
end)
local apq = a.all {aVX, app}
expect(apq:getStatus()).to.equal(a.Status.Started)
apn('baz', 'qux')
apo('foo', 'bar')
local apr, aWa = lL(apq:_unwrap())
local aWb, aWc, aWd = unpack(aWa, 1, apr)
expect(apr).to.equal(3)
expect(aWb).to.equal(false)
expect(aWc).to.equal'baz'
expect(aWd).to.equal'qux'
expect(app:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should not resolve if resolved after rejecting', function()
local aps, apt
local aWe, aWf = a.new(function(bjY, aWg)
aps = aWg
end), a.new(function(aWh)
apt = aWh
end)
local apu = a.all {aWe, aWf}
expect(apu:getStatus()).to.equal(a.Status.Started)
aps('baz', 'qux')
apt('foo', 'bar')
local apv, aWi = lL(apu:_unwrap())
local aWj, aWk, aWl = unpack(aWi, 1, apv)
expect(apv).to.equal(3)
expect(aWj).to.equal(false)
expect(aWk).to.equal'baz'
expect(aWl).to.equal'qux'
end)
it('should only reject once', function()
local apw, apx
local aWm, aWn = a.new(function(bjZ, aWo)
apw = aWo
end), a.new(function(bka, aWp)
apx = aWp
end)
local QL = a.all {aWm, aWn}
expect(QL:getStatus()).to.equal(a.Status.Started)
apw('foo', 'bar')
expect(QL:getStatus()).to.equal(a.Status.Rejected)
apx('baz', 'qux')
local apy, aWq = lL(QL:_unwrap())
local aWr, aWs, aWt = unpack(aWq, 1, apy)
expect(apy).to.equal(3)
expect(aWr).to.equal(false)
expect(aWs).to.equal'foo'
expect(aWt).to.equal'bar'
end)
it('should error if a non-array table is passed in', function()
local aWu, aWv = pcall(function()
a.all(a.new(function() end))
end)
expect(aWu).to.be.ok()
expect(aWv:find'Non%-promise').to.be.ok()
end)
it('should cancel pending promises if one rejects', function()
local apz = a.new(function() end)
expect(a.all {a.resolve(), a.reject(), apz}:getStatus()).to.equal(a.Status.Rejected)
expect(apz:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should cancel promises if it is cancelled', function()
local apA = a.new(function() end)
apA:andThen(function() end)
local Co = {a.new(function() end), a.new(function() end), apA}
a.all(Co):cancel()
expect(Co[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Co[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Co[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.fold', function()
it([[should return the initial value in a promise when the list is empty]], function()
local apB = {}
local QM = a.fold({}, function()
error'should not be called'
end, apB)
expect(a.is(QM)).to.equal(true)
expect(QM:getStatus()).to.equal(a.Status.Resolved)
expect(QM:expect()).to.equal(apB)
end)
it('should accept promises in the list', function()
local apC
local QN = a.fold({
a.new(function(aWw)
apC = aWw
end),
2,
3
}, function(aWx, aWy)
return aWx + aWy
end, 0)
apC(1)
expect(a.is(QN)).to.equal(true)
expect(QN:getStatus()).to.equal(a.Status.Resolved)
expect(QN:expect()).to.equal(6)
end)
it([[should always return a promise even if the list or reducer don't use them]], function()
local Cp = a.fold({1, 2, 3}, function(apD, apE, aWz)
if aWz == 2 then
return a.delay(1):andThenReturn(apD + apE)
else
return apD + apE
end
end, 0)
expect(a.is(Cp)).to.equal(true)
expect(Cp:getStatus()).to.equal(a.Status.Started)
cv(2)
expect(Cp:getStatus()).to.equal(a.Status.Resolved)
expect(Cp:expect()).to.equal(6)
end)
it('should return the first rejected promise', function()
local apF = 'foo'
local apG = a.fold({1, 2, 3}, function(aWA, aWB, aWC)
if aWC == 2 then
return a.reject(apF)
else
return aWA + aWB
end
end, 0)
expect(a.is(apG)).to.equal(true)
local aWD, aWE = apG:awaitStatus()
expect(aWD).to.equal(a.Status.Rejected)
expect(aWE).to.equal(apF)
end)
it('should return the first canceled promise', function()
local QO
local QP = a.fold({1, 2, 3}, function(apH, apI, apJ)
if apJ == 1 then
return apH + apI
elseif apJ == 2 then
QO = a.delay(1):andThenReturn(apH + apI)
return QO
else
error'this should not run if the promise is cancelled'
end
end, 0)
expect(a.is(QP)).to.equal(true)
expect(QP:getStatus()).to.equal(a.Status.Started)
QO:cancel()
expect(QP:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.race', function()
it('should resolve with the first settled value', function()
local aWF = a.race {a.resolve(1), a.resolve(2)}:andThen(function(aWG)
expect(aWG).to.equal(1)
end)
expect(aWF:getStatus()).to.equal(a.Status.Resolved)
end)
it('should cancel other promises', function()
local apK = a.new(function() end)
apK:andThen(function() end)
local Cq = {
apK,
a.new(function() end),
a.new(function(aWH)
aWH(2)
end)
}
local apL = a.race(Cq)
expect(apL:getStatus()).to.equal(a.Status.Resolved)
expect(apL._values[1]).to.equal(2)
expect(Cq[1]:getStatus()).to.equal(a.Status.Started)
expect(Cq[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cq[3]:getStatus()).to.equal(a.Status.Resolved)
local apM = a.new(function() end)
expect(a.race {a.reject(), a.resolve(), apM}:getStatus()).to.equal(a.Status.Rejected)
expect(apM:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should error if a non-array table is passed in', function()
local aWI, aWJ = pcall(function()
a.race(a.new(function() end))
end)
expect(aWI).to.be.ok()
expect(aWJ:find'Non%-promise').to.be.ok()
end)
it('should cancel promises if it is cancelled', function()
local apN = a.new(function() end)
apN:andThen(function() end)
local Cr = {a.new(function() end), a.new(function() end), apN}
a.race(Cr):cancel()
expect(Cr[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cr[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cr[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.promisify', function()
it('should wrap functions', function()
local function aWK(aWL)
return aWL + 1
end
local aWM = a.promisify(aWK)
local apO = aWM(1)
local aWN, aWO = apO:_unwrap()
expect(aWN).to.equal(true)
expect(apO:getStatus()).to.equal(a.Status.Resolved)
expect(aWO).to.equal(2)
end)
it('should catch errors after a yield', function()
local apP = Instance.new'BindableEvent'
local aWP = a.promisify(function()
apP.Event:Wait()
error'errortext'
end)
local QQ = aWP()
expect(QQ:getStatus()).to.equal(a.Status.Started)
apP:Fire()
expect(QQ:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(QQ._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise.tap', function()
it('should thread through values', function()
local apQ, apR
a.resolve(1):andThen(function(aWQ)
return aWQ + 1
end):tap(function(apS)
apQ = apS
return apS + 1
end):andThen(function(aWR)
apR = aWR
end)
expect(apQ).to.equal(2)
expect(apR).to.equal(2)
end)
it('should chain onto promises', function()
local apT, QR
local apU = a.resolve(1):tap(function()
return a.new(function(aWS)
apT = aWS
end)
end):andThen(function(aWT)
QR = aWT
end)
expect(apU:getStatus()).to.equal(a.Status.Started)
expect(QR).to.never.be.ok()
apT(1)
expect(apU:getStatus()).to.equal(a.Status.Resolved)
expect(QR).to.equal(1)
end)
end)
describe('Promise.try', function()
it('should catch synchronous errors', function()
local apV
a.try(function()
error'errortext'
end):catch(function(aWU)
apV = tostring(aWU)
end)
expect(apV:find'errortext').to.be.ok()
end)
it('should reject with error objects', function()
local apW = {}
local aWV, aWW = a.try(function()
error(apW)
end):_unwrap()
expect(aWV).to.equal(false)
expect(aWW).to.equal(apW)
end)
it('should catch asynchronous errors', function()
local apX = Instance.new'BindableEvent'
local QS = a.try(function()
apX.Event:Wait()
error'errortext'
end)
expect(QS:getStatus()).to.equal(a.Status.Started)
apX:Fire()
expect(QS:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(QS._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise:andThenReturn', function()
it('should return the given values', function()
local apY, apZ
a.resolve():andThenReturn(1, 2):andThen(function(aWX, aWY)
apY = aWX
apZ = aWY
end)
expect(apY).to.equal(1)
expect(apZ).to.equal(2)
end)
end)
describe('Promise:andThenCall', function()
it('should call the given function with arguments', function()
local aqa, aqb
a.resolve():andThenCall(function(aWZ, aXa)
aqa = aWZ
aqb = aXa
end, 3, 4)
expect(aqa).to.equal(3)
expect(aqb).to.equal(4)
end)
end)
describe('Promise.some', function()
it('should resolve once the goal is reached', function()
local QT = a.some({a.resolve(1), a.reject(), a.resolve(2)}, 2)
expect(QT:getStatus()).to.equal(a.Status.Resolved)
expect(QT._values[1][1]).to.equal(1)
expect(QT._values[1][2]).to.equal(2)
end)
it("should error if the goal can't be reached", function()
expect(a.some({a.resolve(), a.reject()}, 2):getStatus()).to.equal(a.Status.Rejected)
local aqc
local QU = a.some({
a.resolve(),
a.new(function(bkb, aXb)
aqc = aXb
end)
}, 2)
expect(QU:getStatus()).to.equal(a.Status.Started)
aqc'foo'
expect(QU:getStatus()).to.equal(a.Status.Rejected)
expect(QU._values[1]).to.equal'foo'
end)
it('should cancel pending Promises once the goal is reached', function()
local QV, aqd = (a.new(function() end))
local QW = a.new(function(aXc)
aqd = aXc
end)
local aqe = a.some({QV, QW, a.resolve()}, 2)
expect(aqe:getStatus()).to.equal(a.Status.Started)
expect(QV:getStatus()).to.equal(a.Status.Started)
expect(QW:getStatus()).to.equal(a.Status.Started)
aqd()
expect(aqe:getStatus()).to.equal(a.Status.Resolved)
expect(QV:getStatus()).to.equal(a.Status.Cancelled)
expect(QW:getStatus()).to.equal(a.Status.Resolved)
end)
it('should error if passed a non-number', function()
expect(function()
a.some({}, 'non-number')
end).to.throw()
end)
it('should return an empty array if amount is 0', function()
local aqf = a.some({a.resolve(2)}, 0)
expect(aqf:getStatus()).to.equal(a.Status.Resolved)
expect(#aqf._values[1]).to.equal(0)
end)
it('should not return extra values', function()
local Cs = a.some({a.resolve(1), a.resolve(2), a.resolve(3), a.resolve(4)}, 2)
expect(Cs:getStatus()).to.equal(a.Status.Resolved)
expect(#Cs._values[1]).to.equal(2)
expect(Cs._values[1][1]).to.equal(1)
expect(Cs._values[1][2]).to.equal(2)
end)
it('should cancel promises if it is cancelled', function()
local aqg = a.new(function() end)
aqg:andThen(function() end)
local Ct = {a.new(function() end), a.new(function() end), aqg}
a.some(Ct, 3):cancel()
expect(Ct[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Ct[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Ct[3]:getStatus()).to.equal(a.Status.Started)
end)
describe('Promise.any', function()
it('should return the value directly', function()
local aqh = a.any {a.reject(), a.reject(), a.resolve(1)}
expect(aqh:getStatus()).to.equal(a.Status.Resolved)
expect(aqh._values[1]).to.equal(1)
end)
it('should error if all are rejected', function()
expect(a.any {a.reject(), a.reject(), a.reject()}:getStatus()).to.equal(a.Status.Rejected)
end)
end)
end)
describe('Promise.allSettled', function()
it('should resolve with an array of PromiseStatuses', function()
local aqi
local px = a.allSettled {
a.resolve(),
a.reject(),
a.resolve(),
a.new(function(bkc, aXd)
aqi = aXd
end)
}
expect(px:getStatus()).to.equal(a.Status.Started)
aqi()
expect(px:getStatus()).to.equal(a.Status.Resolved)
expect(px._values[1][1]).to.equal(a.Status.Resolved)
expect(px._values[1][2]).to.equal(a.Status.Rejected)
expect(px._values[1][3]).to.equal(a.Status.Resolved)
expect(px._values[1][4]).to.equal(a.Status.Rejected)
end)
it('should cancel promises if it is cancelled', function()
local aqj = a.new(function() end)
aqj:andThen(function() end)
local Cu = {a.new(function() end), a.new(function() end), aqj}
a.allSettled(Cu):cancel()
expect(Cu[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cu[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cu[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise:await', function()
it('should return the correct values', function()
local aXe = a.resolve(5, 6, nil, 7)
local aXf, aXg, aXh, aXi, aXj = aXe:await()
expect(aXf).to.equal(true)
expect(aXg).to.equal(5)
expect(aXh).to.equal(6)
expect(aXi).to.equal(nil)
expect(aXj).to.equal(7)
end)
it('should work if yielding is needed', function()
local aqk = false
task.spawn(function()
local _, aXk = a.delay(1):await()
expect(type(aXk)).to.equal'number'
aqk = true
end)
cv(2)
expect(aqk).to.equal(true)
end)
end)
describe('Promise:expect', function()
it('should throw the correct values', function()
local aql = {}
local aXl = a.reject(aql)
local aXm, aXn = pcall(function()
aXl:expect()
end)
expect(aXm).to.equal(false)
expect(aXn).to.equal(aql)
end)
end)
describe('Promise:now', function()
it('should resolve if the Promise is resolved', function()
local aXo, aXp = a.resolve'foo':now():_unwrap()
expect(aXo).to.equal(true)
expect(aXp).to.equal'foo'
end)
it('should reject if the Promise is not resolved', function()
local aXq, aXr = a.new(function() end):now():_unwrap()
expect(aXq).to.equal(false)
expect(a.Error.isKind(aXr, 'NotResolvedInTime')).to.equal(true)
end)
it('should reject with a custom rejection value', function()
local aXs, aXt = a.new(function() end):now'foo':_unwrap()
expect(aXs).to.equal(false)
expect(aXt).to.equal'foo'
end)
end)
describe('Promise.each', function()
it('should iterate', function()
local aXu, jw = a.each({'foo', 'bar', 'baz', 'qux'}, function(...)
return {...}
end):_unwrap()
expect(aXu).to.equal(true)
expect(jw[1][1]).to.equal'foo'
expect(jw[1][2]).to.equal(1)
expect(jw[2][1]).to.equal'bar'
expect(jw[2][2]).to.equal(2)
expect(jw[3][1]).to.equal'baz'
expect(jw[3][2]).to.equal(3)
expect(jw[4][1]).to.equal'qux'
expect(jw[4][2]).to.equal(4)
end)
it('should iterate serially', function()
local py, fO = {}, {}
local lM = a.each({'foo', 'bar', 'baz'}, function(aXv, aqm)
fO[aqm] = (fO[aqm] or 0) + 1
return a.new(function(aXw)
table.insert(py, function()
aXw(aXv:upper())
end)
end)
end)
expect(lM:getStatus()).to.equal(a.Status.Started)
expect(#py).to.equal(1)
expect(fO[1]).to.equal(1)
expect(fO[2]).to.never.be.ok()
table.remove(py, 1)()
expect(lM:getStatus()).to.equal(a.Status.Started)
expect(#py).to.equal(1)
expect(fO[1]).to.equal(1)
expect(fO[2]).to.equal(1)
expect(fO[3]).to.never.be.ok()
table.remove(py, 1)()
expect(lM:getStatus()).to.equal(a.Status.Started)
expect(fO[1]).to.equal(1)
expect(fO[2]).to.equal(1)
expect(fO[3]).to.equal(1)
table.remove(py, 1)()
expect(lM:getStatus()).to.equal(a.Status.Resolved)
expect(type(lM._values[1])).to.equal'table'
expect(type(lM._values[2])).to.equal'nil'
local QX = lM._values[1]
expect(QX[1]).to.equal'FOO'
expect(QX[2]).to.equal'BAR'
expect(QX[3]).to.equal'BAZ'
end)
it([[should reject with the value if the predicate promise rejects]], function()
local aqn = a.each({1, 2, 3}, function()
return a.reject'foobar'
end)
expect(aqn:getStatus()).to.equal(a.Status.Rejected)
expect(aqn._values[1]).to.equal'foobar'
end)
it([[should allow Promises to be in the list and wait when it gets to them]], function()
local aqo
local aXx = a.new(function(aXy)
aqo = aXy
end)
local QY = a.each({aXx}, function(aXz)
return aXz * 2
end)
expect(QY:getStatus()).to.equal(a.Status.Started)
aqo(2)
expect(QY:getStatus()).to.equal(a.Status.Resolved)
expect(QY._values[1][1]).to.equal(4)
end)
it([[should reject with the value if a Promise from the list rejects]], function()
local aqp = false
local aqq = a.each({1, 2, a.reject'foobar'}, function(bkd)
aqp = true
return 'never'
end)
expect(aqq:getStatus()).to.equal(a.Status.Rejected)
expect(aqq._values[1]).to.equal'foobar'
expect(aqp).to.equal(false)
end)
it([[should reject immediately if there's a cancelled Promise in the list initially]], function()
local aqr = a.new(function() end)
aqr:cancel()
local aqs = false
local aqt = a.each({1, 2, aqr}, function()
aqs = true
end)
expect(aqt:getStatus()).to.equal(a.Status.Rejected)
expect(aqs).to.equal(false)
expect(aqt._values[1].kind).to.equal(a.Error.Kind.AlreadyCancelled)
end)
it('should stop iteration if Promise.each is cancelled', function()
local pz = {}
local QZ = a.each({'foo', 'bar', 'baz'}, function(bke, aqu)
pz[aqu] = (pz[aqu] or 0) + 1
return a.new(function() end)
end)
expect(QZ:getStatus()).to.equal(a.Status.Started)
expect(pz[1]).to.equal(1)
expect(pz[2]).to.never.be.ok()
QZ:cancel()
expect(QZ:getStatus()).to.equal(a.Status.Cancelled)
expect(pz[1]).to.equal(1)
expect(pz[2]).to.never.be.ok()
end)
it([[should cancel the Promise returned from the predicate if Promise.each is cancelled]], function()
local Ra
local aXA = a.each({'foo', 'bar', 'baz'}, function(bkf, bkg)
Ra = a.new(function() end)
return Ra
end)
aXA:cancel()
expect(Ra:getStatus()).to.equal(a.Status.Cancelled)
end)
it([[should cancel Promises in the list if Promise.each is cancelled]], function()
local aqv = a.new(function() end)
local aXB = a.each({aqv}, function() end)
aXB:cancel()
expect(aqv:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.retry', function()
it('should retry N times', function()
local Rb = 0
local aqw = a.retry(function(aXC)
expect(aXC).to.equal'foo'
Rb = Rb + 1
if Rb == 5 then
return a.resolve'ok'
end
return a.reject'fail'
end, 5, 'foo')
expect(aqw:getStatus()).to.equal(a.Status.Resolved)
expect(aqw._values[1]).to.equal'ok'
end)
it('should reject if threshold is exceeded', function()
local aqx = a.retry(function()
return a.reject'fail'
end, 5)
expect(aqx:getStatus()).to.equal(a.Status.Rejected)
expect(aqx._values[1]).to.equal'fail'
end)
end)
describe('Promise.retryWithDelay', function()
it('should retry after a delay', function()
local pA = 0
local aqy = a.retryWithDelay(function(aXD)
expect(aXD).to.equal'foo'
pA = pA + 1
if pA == 3 then
return a.resolve'ok'
end
return a.reject'fail'
end, 3, 10, 'foo')
expect(pA).to.equal(1)
cv(11)
expect(pA).to.equal(2)
cv(11)
expect(pA).to.equal(3)
expect(aqy:getStatus()).to.equal(a.Status.Resolved)
expect(aqy._values[1]).to.equal'ok'
end)
end)
describe('Promise.fromEvent', function()
it('should convert a Promise into an event', function()
local aqz = Instance.new'BindableEvent'
local Rc = a.fromEvent(aqz.Event)
expect(Rc:getStatus()).to.equal(a.Status.Started)
aqz:Fire'foo'
expect(Rc:getStatus()).to.equal(a.Status.Resolved)
expect(Rc._values[1]).to.equal'foo'
end)
it('should convert a Promise into an event with the predicate', function()
local Rd = Instance.new'BindableEvent'
local Cv = a.fromEvent(Rd.Event, function(aXE)
return aXE == 'foo'
end)
expect(Cv:getStatus()).to.equal(a.Status.Started)
Rd:Fire'bar'
expect(Cv:getStatus()).to.equal(a.Status.Started)
Rd:Fire'foo'
expect(Cv:getStatus()).to.equal(a.Status.Resolved)
expect(Cv._values[1]).to.equal'foo'
end)
end)
describe('Promise.is', function()
it('should work with current version', function()
local aXF = a.resolve(1)
expect(a.is(aXF)).to.equal(true)
end)
it('should work with any object with an andThen', function()
local aXG = {
andThen = function()
return 1
end
}
expect(a.is(aXG)).to.equal(true)
end)
it('should work with older promises', function()
local vc = {}
vc.prototype = {}
vc.__index = vc.prototype

function vc.prototype:andThen() end
local aXH = setmetatable({}, vc)
expect(a.is(aXH)).to.equal(true)
end)
end)
end
end)()
end,




[99] = function()
local bkh, aXI, aXJ = g(99)
return (function(...)
return aXJ(aXI.Parent.Parent['evaera_promise@4.0.0']['promise'])
end)()
end,




[100] = function()
local bki, lN, lO = g(100)
return (function(...)
lO(lN.types)
return {
createMotion = lO(lN.createMotion),
config = lO(lN.config),
immediate = lO(lN.solvers.immediate),
linear = lO(lN.solvers.linear),
spring = lO(lN.solvers.spring),
tween = lO(lN.solvers.tween)
}
end)()
end,




[101] = function()
g(101)
return (function(...)
local aXK = {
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
return aXK
end)()
end,




[102] = function()
local bkj, jx, jy = g(102)
return (function(...)
local aXL, bkk, aXM, aXN, aXO, aXP, pB, aXQ, aXR = game:GetService'RunService', jy(jx.Parent.types), jy(jx.Parent.solvers.immediate), jy(jx.Parent.solvers.linear), jy(jx.Parent.solvers.spring), jy(jx.Parent.solvers.tween), jy(jx.Parent.utils.intermediate), jy(jx.Parent.utils.assign), jy(jx.Parent.utils.merge)
local aXS = {heartbeat = aXL.Heartbeat, start = false}

local function aXT(aqA, aXU)
local aqB, aqC, cS, Cw, Cx, Cy, vd, Cz, ve, Re = aXR(aXS, aXU or {}), typeof(aqA), {}, {}, {}, {}, 1, false
for aXV, aXW in pB.to(aqA) do
cS[aXV] = {value = aXW, complete = true}
end

local function CA()
if ve then
ve:Disconnect()
ve = nil
end
end

local function aXX(aXY)
if ve then
return CA
end
ve = aqB.heartbeat:Connect(function(aXZ)
aXY:step(aXZ)
end)
return CA
end

local function aYa()
local aqD = {}
for aYb, aYc in cS do
aqD[aYb] = aYc.value
end
return pB.from(aqD, aqC)
end

local function aYd()
local aqE = {}
for aYe, aYf in cS do
aqE[aYe] = aYf.velocity or 0
end
return pB.from(aqE, aqC)
end

local function aYg(bkl, aYh)
local aYi = pB.to(aYh)
for aYj, aqF in cS do
local aqG = aYi[aYj]
if aqG then
aqF.value = aqG
aqF.complete = false
end
end
end

local function aYk(bkm, aYl)
for aYm, aqH in cS do
local aqI = aYl[aYm]
if aqI then
aqH.complete = false
aXQ(aqH, aqI)
end
end
end

local function aYn(bkn, Rf)
if type(Rf) == 'number' then
for _, Rg in cS do
if not Rg.velocity then
continue
end
Rg.complete = false
Rg.velocity += Rf
end
return
end
local aYo = pB.to(Rf)
for aYp, aYq in aYo do
local CB = cS[aYp]
if not CB or not CB.velocity then
continue
end
CB.complete = false
CB.velocity += aYq
end
end

local function aYr(bko, aYs)
local aYt = pB.to(aYs)
for aYu, aYv in aYt do
local CC = cS[aYu]
if not CC or not CC.velocity then
continue
end
CC.complete = false
CC.velocity = aYv
end
end

local function aYw(bkp, CD)
if type(CD) == 'function' then
for aqJ, vf in cS do
if vf.destructor then
vf.destructor()
vf.destructor = nil
end
vf.complete = false
if CD(aqJ, vf, 0) ~= false then
Cw[aqJ] = CD
end
end
return
end
for Rh, aqK in CD do
local pC = cS[Rh]
if not pC then
continue
end
if pC.destructor then
pC.destructor()
pC.destructor = nil
end
pC.complete = false
if aqK(Rh, pC, 0) ~= false then
Cw[Rh] = aqK
end
end
end

local function aYx(aYy, aYz)
aYy:to(aXM(aYz))
end

local function aYA(aYB, aYC, aYD)
aYB:to(aXN(aYC, aYD))
end

local function aYE(aYF, aYG, aYH)
aYF:to(aXO(aYG, aYH))
end

local function aYI(aYJ, aYK, aYL)
aYJ:to(aXP(aYK, aYL))
end

local function aYM(aqL, aqM)
for aqN, aYN in Cw do
local Ri = cS[aqN]
if Ri and not Ri.complete then
aYN(aqN, Ri, aqM)
end
end
local pD, Rj = aqL:get(), aqL:isComplete()
if not Rj or not Cz or Re ~= pD then
for _, aYO in Cx do
task.spawn(aYO, pD, aqM)
end
end
if Rj and (not Cz or Re ~= pD) then
for _, aYP in Cy do
task.spawn(aYP, pD)
end
end
Cz = Rj
Re = pD
return pD
end

local function aYQ()
for _, aYR in cS do
if not aYR.complete then
return false
end
end
return true
end

local function aYS(bkq, aYT)
local aqO = vd
vd += 1
Cy[aqO] = aYT
return function()
Cy[aqO] = nil
end
end

local function aYU(bkr, aYV)
local aqP = vd
vd += 1
Cx[aqP] = aYV
return function()
Cx[aqP] = nil
end
end

local function aYW()
Cz = false
vd = 1
CA()
table.clear(Cx)
table.clear(Cy)
table.clear(Cw)
for _, Rk in cS do
if Rk.destructor then
Rk.destructor()
Rk.destructor = nil
end
end
end
local aqQ = {
state = cS,
start = aXX,
stop = CA,
get = aYa,
set = aYg,
getVelocity = aYd,
setVelocity = aYr,
impulse = aYn,
patch = aYk,
to = aYw,
immediate = aYx,
linear = aYA,
spring = aYE,
tween = aYI,
step = aYM,
isComplete = aYQ,
onComplete = aYS,
onStep = aYU,
destroy = aYW
}
if aqB.start then
aqQ:start()
end
return aqQ
end
return aXT
end)()
end,




[103] = function()
local bks, CE, CF = g(103)
return (function(...)
return function()
local bkt, cw, bV, pE = CF(CE.Parent.types), CF(CE.Parent.createMotion), CF(CE.Parent.solvers.linear), CF(CE.Parent.utils.spy)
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
local lP = cw(0)
lP:to(bV(1, {speed = 1}))
lP:step(0.5)
expect(lP:get()).to.equal(0.5)
expect(lP:isComplete()).to.equal(false)
lP:step(0.5)
expect(lP:get()).to.equal(1)
expect(lP:isComplete()).to.equal(true)
end)
it('should animate a vector', function()
local lQ = cw(Vector3.new())
lQ:to(bV(Vector3.new(0.5, 0.75, 1), {speed = 1}))
lQ:step(0.5)
expect(lQ:get()).to.equal(Vector3.new(0.5, 0.5, 0.5))
expect(lQ:isComplete()).to.equal(false)
lQ:step(0.5)
expect(lQ:get()).to.equal(Vector3.new(0.5, 0.75, 1))
expect(lQ:isComplete()).to.equal(true)
end)
it('should animate an array', function()
local hs = cw {0, 0, 0}
hs:to(bV({0.5, 0.75, 1}, {speed = 1}))
hs:step(0.5)
expect(hs:get()[1]).to.equal(0.5)
expect(hs:get()[2]).to.equal(0.5)
expect(hs:get()[3]).to.equal(0.5)
hs:step(0.5)
expect(hs:get()[1]).to.equal(0.5)
expect(hs:get()[2]).to.equal(0.75)
expect(hs:get()[3]).to.equal(1)
end)
describe("when calling 'step'", function()
it('should call onStep', function()
local lR, fc = cw(0), pE()
lR:onStep(fc.handle)
lR:to(bV(1, {speed = 1}))
lR:step(0.5)
expect(fc.calls).to.equal(1)
expect(fc.arguments[1][1]).to.equal(0.5)
expect(fc.arguments[1][2]).to.equal(0.5)
lR:step(0.5)
expect(fc.calls).to.equal(2)
expect(fc.arguments[2][1]).to.equal(1)
expect(fc.arguments[2][2]).to.equal(0.5)
lR:step(0.5)
expect(fc.calls).to.equal(2)
lR:to(bV(0, {speed = 1}))
lR:step(0.5)
expect(fc.calls).to.equal(3)
expect(fc.arguments[3][1]).to.equal(0.5)
expect(fc.arguments[3][2]).to.equal(0.5)
end)
it('should call onComplete', function()
local lS, lT = cw(0), pE()
lS:onComplete(lT.handle)
lS:to(bV(1, {speed = 1}))
lS:step(0.5)
expect(lT.calls).to.equal(0)
lS:step(0.5)
expect(lT.calls).to.equal(1)
expect(lT.arguments[1][1]).to.equal(1)
lS:step(0.5)
expect(lT.calls).to.equal(1)
lS:to(bV(0, {speed = 1}))
lS:step(1)
expect(lT.calls).to.equal(2)
expect(lT.arguments[2][1]).to.equal(0)
end)
it('should not run completed solvers', function()
local pF, Rl, Rm = cw {a = 0, b = 0}, pE(), pE()
pF:to {
a = Rl.handle,
b = function(aYX, Rn, aYY)
Rm.handle(aYX, Rn, aYY)
Rn.value = 1
Rn.complete = true
end
}
expect(pF.state.a.complete).to.equal(false)
expect(pF.state.b.complete).to.equal(true)
expect(Rl.calls).to.equal(1)
expect(Rm.calls).to.equal(1)
pF:step(1)
expect(pF.state.a.complete).to.equal(false)
expect(pF.state.b.complete).to.equal(true)
expect(Rl.calls).to.equal(2)
expect(Rm.calls).to.equal(1)
end)
end)
describe("when calling 'to'", function()
it('should destroy the old solver', function()
local Ro, Rp = cw(0), pE()
Ro:to(function(bku, aYZ)
aYZ.destructor = Rp.handle
end)
Ro:step(1)
expect(Rp.calls).to.equal(0)
Ro:to(bV(1))
expect(Rp.calls).to.equal(1)
end)
it('should accept solvers per key', function()
local dB = cw {a = 0, b = 0}
dB:to {a = bV(1, {speed = 1}), b = bV(1, {speed = 0.5})}
dB:step(0.5)
expect(dB:get().a).to.equal(0.5)
expect(dB:get().b).to.equal(0.25)
expect(dB:isComplete()).to.equal(false)
dB:step(0.5)
expect(dB:get().a).to.equal(1)
expect(dB:get().b).to.equal(0.5)
expect(dB:isComplete()).to.equal(false)
dB:step(1)
expect(dB:get().a).to.equal(1)
expect(dB:get().b).to.equal(1)
expect(dB:isComplete()).to.equal(true)
end)
it('should mount the solver', function()
local aZa, vg = cw(0), pE()
aZa:to(vg.handle)
expect(vg.calls).to.equal(1)
expect(vg.arguments[1][1]).to.equal(1)
expect(vg.arguments[1][2]).to.be.a'table'
expect(vg.arguments[1][3]).to.equal(0)
end)
it('should accept complex solvers', function()
local fP = cw {a = 0, b = 0}
fP:to(bV({a = 1}, {speed = 1}))
fP:to(bV({b = 1}, {speed = 1}))
fP:step(0.5)
expect(fP:get().a).to.equal(0.5)
expect(fP:get().b).to.equal(0.5)
expect(fP:isComplete()).to.equal(false)
fP:step(0.5)
expect(fP:get().a).to.equal(1)
expect(fP:get().b).to.equal(1)
expect(fP:isComplete()).to.equal(true)
end)
end)
describe('when passing options', function()
it('should accept heartbeat', function()
local CG, aqR = {}

local function aZb(bkv, aqS)
table.insert(CG, aqS)

local function aZc()
table.remove(CG, table.find(CG, aqS) or -1)
end
return {Disconnect = aZc}
end

local function aqT(aZd)
for _, aZe in CG do
aZe(aZd)
end
end
aqR = {Connect = aZb}
local vh = cw(0, {heartbeat = aqR, start = true})
vh:to(bV(1, {speed = 1}))
aqT(0.5)
expect(vh:get()).to.equal(0.5)
expect(vh:isComplete()).to.equal(false)
aqT(0.5)
expect(vh:get()).to.equal(1)
expect(vh:isComplete()).to.equal(true)
end)
end)
describe('patching state', function()
it('should set a value', function()
local jz = cw {a = 0, b = 0}
jz:to {a = bV(1, {speed = 1}), b = bV(1, {speed = 0.5})}
jz:step(0.5)
expect(jz:get().a).to.equal(0.5)
expect(jz:get().b).to.equal(0.25)
jz:set {a = 2}
jz:step(0.5)
expect(jz:get().a).to.equal(1.5)
expect(jz:get().b).to.equal(0.5)
end)
it('should flag as incomplete', function()
local lU = cw {a = 0, b = 0}
lU:to {a = bV(1, {speed = 1}), b = bV(1, {speed = 1})}
lU:step(1)
expect(lU:isComplete()).to.equal(true)
lU:set {a = 2}
expect(lU:isComplete()).to.equal(false)
lU:step(1)
expect(lU:isComplete()).to.equal(true)
end)
it('should patch the state', function()
local Rq = cw {a = 0, b = 0}
Rq:patch {a = {value = 1}}
expect(Rq:get().a).to.equal(1)
expect(Rq:get().b).to.equal(0)
end)
end)
end
end)()
end,




[105] = function()
local bkw, aqU, aqV = g(105)
return (function(...)
local bkx, aqW = aqV(aqU.Parent.Parent.types), aqV(aqU.Parent.Parent.utils.intermediate)

local function aZf(aZg)
local aZh = aqW.to(aZg)
return function(aZi, aqX)
local aqY = aqW.index(aZh, aZi)
if not aqY then
return false
end
aqX.value = aqY
aqX.complete = true
end
end
return aZf
end)()
end,




[106] = function()
local bky, aqZ, ara = g(106)
return (function(...)
return function()
local CH, vi = ara(aqZ.Parent.Parent.createMotion), ara(aqZ.Parent.immediate)
it('should set a value', function()
local pG = CH {x = 0, y = 0}
pG:to(vi {x = 1, y = 1})
pG:step(1)
expect(pG:get()).to.be.ok()
expect(pG:get().x).to.equal(1)
expect(pG:get().y).to.equal(1)
expect(pG:isComplete()).to.equal(true)
end)
it('should set multiple values', function()
local eo = CH {x = 0, y = 0}
eo:to {x = vi(1), y = vi(1)}
eo:step(1)
expect(eo:get()).to.be.ok()
expect(eo:get().x).to.equal(1)
expect(eo:get().y).to.equal(1)
expect(eo:isComplete()).to.equal(true)
eo:to {x = vi(2), y = vi(2)}
eo:step(1)
expect(eo:get()).to.be.ok()
expect(eo:get().x).to.equal(2)
expect(eo:get().y).to.equal(2)
expect(eo:isComplete()).to.equal(true)
end)
it('should wake spring after last completion', function()
local ht = CH(0)
ht:linear(1, {speed = 1})
ht:step(1)
expect(ht:isComplete()).to.equal(true)
local Rr, Rs = 0, 0
ht:onStep(function()
Rr += 1
end)
ht:onComplete(function()
Rs += 1
end)
ht:immediate(0)
ht:step(1)
expect(ht:isComplete()).to.equal(true)
expect(Rr).to.equal(1)
expect(Rs).to.equal(1)
ht:step(1)
expect(Rr).to.equal(1)
expect(Rs).to.equal(1)
end)
it('should trigger events', function()
local pH, Rt, Ru = CH(0), 0, 0
pH:onStep(function()
Rt += 1
end)
pH:onComplete(function()
Ru += 1
end)
pH:immediate(0)
pH:step(1)
expect(pH:isComplete()).to.equal(true)
expect(Rt).to.equal(1)
expect(Ru).to.equal(1)
pH:step(1)
expect(Rt).to.equal(1)
expect(Ru).to.equal(1)
end)
end
end)()
end,




[107] = function()
local bkz, Rv, Rw = g(107)
return (function(...)
local bkA, aZj, arb = Rw(Rv.Parent.Parent.types), Rw(Rv.Parent.Parent.config), Rw(Rv.Parent.Parent.utils.intermediate)

local function aZk(Rx)
local aZl = (type(Rx) == 'table' and {(Rx.speed)} or {Rx})[1]
return {speed = aZl or aZj.linear.default.speed}
end

local function aZm(aZn, aZo)
local aZp, aZq = aZk(aZo), arb.to(aZn)
return function(aZr, lV, aZs)
local CI = arb.index(aZq, aZr)
if not CI then
return false
end
local Ry = aZp.speed * aZs * math.sign(CI - lV.value)
if math.abs(Ry) >= math.abs(CI - lV.value) then
lV.complete = true
lV.value = CI
lV.velocity = 0
else
lV.value += Ry
lV.velocity = Ry
end
end
end
return aZm
end)()
end,




[108] = function()
local bkB, arc, ard = g(108)
return (function(...)
return function()
local Rz, vj = ard(arc.Parent.Parent.createMotion), ard(arc.Parent.linear)
it('should animate a value', function()
local lW = Rz(0)
lW:to(vj(1, {speed = 1}))
lW:step(0.5)
expect(lW:get()).to.equal(0.5)
expect(lW:isComplete()).to.equal(false)
lW:step(0.5)
expect(lW:get()).to.equal(1)
expect(lW:isComplete()).to.equal(true)
end)
it('should animate multiple values', function()
local ax = Rz {x = 0, y = 0}
ax:to(vj({x = 1, y = 1}, {speed = 1}))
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
ax:to {x = vj(2, {speed = 1}), y = vj(2, {speed = 0.5})}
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
local CJ = Rz(0)
CJ:to(vj(1, {speed = 1}))
CJ:step(1000)
expect(CJ:get()).to.equal(1)
expect(CJ:isComplete()).to.equal(true)
end)
end
end)()
end,




[109] = function()
local bkC, RA, RB = g(109)
return (function(...)
local bkD, are, arf, RC, aZt = RB(RA.Parent.Parent.types), RB(RA.Parent.Parent.config), RB(RA.Parent.Parent.utils.intermediate), 1, 100

local function aZu(ep)
local RD, arg, arh = ep.mass or 1, ep.tension or are.spring.default.tension, ep.friction or are.spring.default.friction
if ep.frequency or ep.damping then
local ari, aZv = ep.frequency or 0.5, ep.damping or 1
arg = (2 * math.pi / ari) ^ 2 * RD
arh = (4 * math.pi * aZv * RD) / ari
end
return {
mass = RD,
tension = arg,
friction = arh,
position = ep.position,
velocity = ep.velocity,
impulse = ep.impulse,
restingVelocity = ep.restingVelocity or 0.001,
restingPosition = ep.restingPosition or 0.0001
}
end

local function aZw(aZx, aZy)
local jA, aZz, arj = aZu(aZy or {}), arf.to(aZx), true
return function(aZA, fd, aZB)
local CK = arf.index(aZz, aZA)
if not CK then
return false
end
if arj then
arj = false
fd.value = (jA.position or fd.value or 0)
fd.velocity = (jA.velocity or fd.velocity or 0) + (jA.impulse or 0)
end
local CL, vk, aZC = fd.value, fd.velocity or 0, math.min(math.ceil((aZB * 1000) / RC), aZt)
for bkE = 1, aZC do
local aZD, aZE = -jA.tension * 0.000001 * (CL - CK), -jA.friction * 0.001 * vk
local aZF = (aZD + aZE) / jA.mass
vk += aZF * RC
CL += vk * RC
end
if math.abs(vk) < jA.restingVelocity and math.abs(CL - CK) < jA.restingPosition then
fd.complete = true
fd.value = CK
fd.velocity = 0
else
fd.value = CL
fd.velocity = vk
end
end
end
return aZw
end)()
end,




[110] = function()
local bkF, RE, RF = g(110)
return (function(...)
return function()
local RG, fQ, cT, fR = RF(RE.Parent.Parent.createMotion), RF(RE.Parent.Parent.utils.snapshot), RF(RE.Parent.spring), {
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
local ark = fQ.testSnapshot(cT(1), fR.default)
expect(ark:get()).to.equal(1)
expect(ark:isComplete()).to.equal(true)
end)
it('should accept damping ratio', function()
local pI
pI = fQ.testSnapshot(cT(1, {damping = 0.75}), fR.underdamped)
expect(pI:isComplete()).to.equal(true)
pI = fQ.testSnapshot(cT(1, {damping = 1}), fR.critical)
expect(pI:isComplete()).to.equal(true)
pI = fQ.testSnapshot(cT(1, {damping = 1.3}), fR.overdamped)
expect(pI:isComplete()).to.equal(false)
end)
it('should accept tension', function()
local CM
CM = fQ.testSnapshot(cT(1, {tension = 200}), fR.tension_200)
expect(CM:isComplete()).to.equal(true)
CM = fQ.testSnapshot(cT(1, {tension = 300}), fR.tension_300)
expect(CM:isComplete()).to.equal(true)
end)
it('should accept mass', function()
local CN
CN = fQ.testSnapshot(cT(1, {mass = 0.5}), fR.mass_half)
expect(CN:isComplete()).to.equal(true)
CN = fQ.testSnapshot(cT(1, {mass = 2}), fR.mass_2)
expect(CN:isComplete()).to.equal(true)
end)
it('should accept friction', function()
local CO
CO = fQ.testSnapshot(cT(1, {friction = 20}), fR.friction_20)
expect(CO:isComplete()).to.equal(true)
CO = fQ.testSnapshot(cT(1, {friction = 30}), fR.friction_30)
expect(CO:isComplete()).to.equal(true)
end)
describe('when passed initial values', function()
it('should accept position', function()
local arl = RG(0)
arl:to(cT(1, {position = 0.5}))
expect(arl:get()).to.equal(0.5)
end)
it('should accept velocity', function()
local CP = RG(0)
CP:to(cT(1, {velocity = 1000}))
expect(CP.state[1].velocity).to.equal(1000)
CP:step(0.1)
expect(CP:get() > 1).to.equal(true)
end)
it('should apply impulse', function()
local RH = RG(0)
RH:to(cT(1, {impulse = 1}))
RH:to(cT(1, {impulse = 1}))
expect(RH.state[1].velocity).to.equal(2)
end)
end)
end
end)()
end,




[111] = function()
local bkG, CQ, CR = g(111)
return (function(...)
local aZG, bkH, aZH, arm, aZI = game:GetService'TweenService', CR(CQ.Parent.Parent.types), CR(CQ.Parent.Parent.config), CR(CQ.Parent.Parent.utils.intermediate), CR(CQ.Parent.Parent.utils.merge)

local function aZJ(aZK, aZL, pJ)
local aZM, RI = TweenInfo.new(pJ.time, pJ.style, pJ.direction, pJ.repeatCount, pJ.reverses, pJ.delayTime), Instance.new'NumberValue'
local aZN = aZG:Create(RI, aZM, {Value = aZL})
RI.Value = aZK
return {value = RI, tween = aZN, complete = false}
end

local function aZO(aZP, aZQ)
local aZR, aZS, RJ = aZI(aZH.tween.default, aZQ or {}), arm.to(aZP), {}
return function(CS, lX)
local RK = arm.index(aZS, CS)
if not RK then
return false
end
if not lX.destructor then
local jB = aZJ(lX.value, RK, aZR)
RJ[CS] = jB
jB.tween.Completed:Connect(function()
jB.complete = true
jB.value:Destroy()
jB.tween:Destroy()
end)
jB.tween:Play()

function lX.destructor()
jB.tween:Destroy()
jB.value:Destroy()
RJ[CS] = nil
end
end
local RL = RJ[CS]
if not RL then
lX.complete = true
elseif RL.complete then
lX.complete = true
lX.value = RK
else
lX.value = RL.value.Value
end
end
end
return aZO
end)()
end,




[112] = function()
local bkI, arn, aro = g(112)
return (function(...)
return function()
local arp, CT = aro(arn.Parent.Parent.createMotion), aro(arn.Parent.tween)
it('should animate a value', function()
local vl = arp(0)
vl:to(CT(1, {time = 0.01}))
vl:step(0)
expect(vl:get()).to.equal(0)
task.wait(0.05)
vl:step(0)
expect(vl:get()).to.equal(1)
end)
it('should animate multiple values', function()
local aY = arp {x = 0, y = 0}
aY:to(CT({x = 1, y = 2}, {time = 0.01}))
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(0)
expect(aY:get().y).to.equal(0)
task.wait(0.05)
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(1)
expect(aY:get().y).to.equal(2)
aY:to {x = CT(2, {time = 0.01}), y = CT(3, {time = 0.1})}
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(1)
expect(aY:get().y).to.equal(2)
task.wait(0.05)
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(2)
expect(aY:get().y).to.never.equal(3)
task.wait(0.05)
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(2)
expect(aY:get().y).to.equal(3)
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
local function aZT(CU, ...)
assert(type(CU) == 'table', `Expected a table for first argument, got ${type(CU)}`)
for aZU = 1, select('#', ...) do
local aZV = select(aZU, ...)
for aZW, aZX in aZV do
CU[aZW] = aZX
end
end
return CU
end
return aZT
end)()
end,




[116] = function()
g(116)
return (function(...)
local CV = {
number = {
to = function(aZY)
return {aZY}
end,
from = function(aZZ)
return aZZ[1]
end
},
table = {
to = function(baa)
return baa
end,
from = function(bab)
return bab
end
},
UDim2 = {
to = function(CW)
return {CW.X.Scale, CW.X.Offset, CW.Y.Scale, CW.Y.Offset}
end,
from = function(CX)
return UDim2.new(CX[1], math.round(CX[2]), CX[3], math.round(CX[4]))
end
},
UDim = {
to = function(arq)
return {arq.Scale, arq.Offset}
end,
from = function(arr)
return UDim.new(arr[1], math.round(arr[2]))
end
},
Vector2 = {
to = function(ars)
return {ars.X, ars.Y}
end,
from = function(bac)
return Vector2.new(table.unpack(bac, 1, 2))
end
},
Vector3 = {
to = function(RM)
return {RM.X, RM.Y, RM.Z}
end,
from = function(bad)
return Vector3.new(table.unpack(bad, 1, 3))
end
},
Color3 = {
to = function(RN)
return {RN.R, RN.G, RN.B}
end,
from = function(RO)
return Color3.new(math.clamp(RO[1], 0, 1), math.clamp(RO[2], 0, 1), math.clamp(RO[3], 0, 1))
end
},
CFrame = {
to = function(bae)
return {bae:GetComponents()}
end,
from = function(baf)
return CFrame.new(table.unpack(baf))
end
}
}

local function bag(RP)
local RQ = typeof(RP)
if CV[RQ] then
return CV[RQ].to(RP)
else
error(`Ripple received an unsupported value '{RP}' of type '{RQ}'`)
end
end

local function bah(art, RR)
if CV[RR] then
return CV[RR].from(art)
else
error(`Ripple received an unsupported value '{art}' of type '{RR}'`)
end
end

local function bai(aru, baj)
return aru[baj] or aru[1]
end
return {to = bag, from = bah, index = bai}
end)()
end,




[117] = function()
g(117)
return (function(...)
local function bak(bal, bam)
local arv = table.clone(bal)
for ban, bao in pairs(bam) do
arv[ban] = bao
end
return arv
end
return bak
end)()
end,




[118] = function()
local bkJ, arw, arx = g(118)
return (function(...)
local bap, bkK, baq, bar, bas = game:GetService'HttpService', arx(arw.Parent.Parent.types), arx(arw.Parent.Parent.createMotion), 0.1, 20

local function ary(bat, bau)
local arz, RS = {}, baq(0)
RS:to(bat)
for bkL = 1, bau or bas do
local jC = RS:step(bar)
jC = (jC < 1 and {(math.floor(jC * 100) / 100)} or {((jC > 1 and {(math.ceil(jC * 100) / 100)} or {jC})[1])})[1]
table.insert(arz, jC)
if jC == 1 then
break
end
end
return bap:JSONEncode(arz), RS
end

local function bav(baw, RT)
local bax = select(2, string.gsub(RT, ',', ',')) + 1
local arA, bay = ary(baw, bax)
if arA ~= RT then
error(`Snapshot does not match expected value.\n\nExpected:\n{RT}\n\nActual:\n{arA}`, 2)
end
return bay
end
return {createSnapshot = ary, testSnapshot = bav}
end)()
end,




[119] = function()
g(119)
return (function(...)
local function baz()
local vm

local function baA(...)
vm.calls += 1
vm.arguments[vm.calls] = {...}
end
vm = {calls = 0, arguments = {}, handle = baA}
return vm
end
return baz
end)()
end,




[121] = function()
local bkM, arB, arC = g(121)
return (function(...)
local RU
do
RU = false
local RV, arD = Instance.new'BindableEvent', false
RV.Event:Connect(function()
arD = true
end)
RV:Fire()
RV:Destroy()
if arD == false then
RU = true
end
end
local baB = RU and arC(arB.Deferred) or arC(arB.Immediate)
return baB
end)()
end,




[122] = function()
g(122)
return (function(...)
local ch = {}
ch.__index = ch
local lY = {}
lY.__index = lY

function ch.new()
return setmetatable({_active = true, _head = nil}, ch)
end

function ch.Is(arE)
return typeof(arE) == 'table' and getmetatable(arE) == ch
end

function ch:IsActive()
return self._active == true
end

function ch:Connect(arF)
assert(typeof(arF) == 'function', 'Must be function')
if self._active ~= true then
return setmetatable({Connected = false, _node = nil}, lY)
end
local RW = self._head
local CY = {_signal = self, _connection = nil, _handler = arF, _next = RW, _prev = nil}
if RW ~= nil then
RW._prev = CY
end
self._head = CY
local arG = setmetatable({Connected = true, _node = CY}, lY)
CY._connection = arG
return arG
end

function ch:Once(arH)
assert(typeof(arH) == 'function', 'Must be function')
local vn
vn = self:Connect(function(...)
if vn == nil then
return
end
vn:Disconnect()
vn = nil
arH(...)
end)
return vn
end
ch.ConnectOnce = ch.Once

function ch:Wait()
local RX
do
RX = coroutine.running()
local CZ
CZ = self:Connect(function(...)
if CZ == nil then
return
end
CZ:Disconnect()
CZ = nil
if coroutine.status(RX) == 'suspended' then
task.spawn(RX, ...)
end
end)
end
return coroutine.yield()
end

function ch:Fire(...)
local Da = self._head
while Da ~= nil do
task.defer(Da._handler, ...)
Da = Da._next
end
end

function ch:DisconnectAll()
local vo = self._head
while vo ~= nil do
local RY = vo._connection
if RY ~= nil then
RY.Connected = false
RY._node = nil
vo._connection = nil
end
vo = vo._next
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

function lY:Disconnect()
if self.Connected ~= true then
return
end
self.Connected = false
local Db = self._node
local RZ, Dc = Db._prev, Db._next
if Dc ~= nil then
Dc._prev = RZ
end
if RZ ~= nil then
RZ._next = Dc
else
Db._signal._head = Dc
end
Db._connection = nil
self._node = nil
end
lY.Destroy = lY.Disconnect
return ch
end)()
end,




[123] = function()
g(123)
return (function(...)
do
error'This is not supposed to run!'
end
local eq = {}
eq.__index = eq
local Sa = {}
Sa.__index = Sa

function eq.new()
return {}
end

function eq.Is(bkN)
return true
end

function eq:IsActive()
return true
end

function eq:Connect(bkO) end

function eq:Once(bkP) end

function eq:Wait() end

function eq:Fire(...) end

function eq:DisconnectAll() end

function eq:Destroy() end

function Sa:Disconnect() end
local Sb = {}

function Sb.new()
return eq.new()
end

function Sb.Is(bkQ)
return true
end
return Sb
end)()
end,




[124] = function()
local bkR, baC, baD = g(124)
return (function(...)
local baE, hu = baD(baC.Parent.Deferred), {}
do
for baF, baG in pairs(baE) do
hu[baF] = baG
end
hu.__index = hu
end
local pK

local function baH(baI, ...)
local baJ = pK
pK = nil
baI(...)
pK = baJ
end

local function baK()
pK = coroutine.running()
while true do
baH(coroutine.yield())
end
end

function hu.new()
return setmetatable({_active = true, _head = nil}, hu)
end

function hu.Is(arI)
return typeof(arI) == 'table' and getmetatable(arI) == hu
end

function hu:Fire(...)
local vp = self._head
while vp ~= nil do
if vp._connection ~= nil then
if pK == nil then
task.spawn(baK)
end
task.spawn(pK, vp._handler, ...)
end
vp = vp._next
end
end
return hu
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
local bkS, pL, pM = g(128)
return (function(...)
local baL = {
SingleMotor = pM(pL.SingleMotor),
GroupMotor = pM(pL.GroupMotor),
Instant = pM(pL.Instant),
Linear = pM(pL.Linear),
Spring = pM(pL.Spring),
isMotor = pM(pL.isMotor)
}
return baL
end)()
end,




[129] = function()
local bkT, baM, baN = g(129)
return (function(...)
local baO, Sc, Sd, ci = game:GetService'RunService', baN(baM.Parent.Signal), function() end, {}
ci.__index = ci

function ci.new()
return setmetatable({_onStep = Sc.new(), _onStart = Sc.new(), _onComplete = Sc.new()}, ci)
end

function ci:onStep(baP)
return self._onStep:connect(baP)
end

function ci:onStart(baQ)
return self._onStart:connect(baQ)
end

function ci:onComplete(baR)
return self._onComplete:connect(baR)
end

function ci:start()
if not self._connection then
self._connection = baO.RenderStepped:Connect(function(baS)
self:step(baS)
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
ci.step = Sd
ci.getValue = Sd
ci.setGoal = Sd

function ci:__tostring()
return 'Motor'
end
return ci
end)()
end,




[130] = function()
local bkU, baT, baU = g(130)
return (function(...)
return function()
local arJ, arK = game:GetService'RunService', baU(baT.Parent.BaseMotor)
describe('connection management', function()
local Dd = arK.new()
it('should hook up connections on :start()', function()
Dd:start()
expect(typeof(Dd._connection)).to.equal'RBXScriptConnection'
end)
it('should remove connections on :stop() or :destroy()', function()
Dd:stop()
expect(Dd._connection).to.equal(nil)
end)
end)
it('should call :step() with deltaTime', function()
local Se, Sf = (arK.new())

function Se:step(...)
Sf = {...}
Se:stop()
end
Se:start()
local baV = arJ.RenderStepped:Wait()
arJ.RenderStepped:Wait()
expect(Sf).to.be.ok()
expect(Sf[1]).to.equal(baV)
end)
end
end)()
end,




[131] = function()
local bkV, Sg, Sh = g(131)
return (function(...)
local arL, baW, baX = Sh(Sg.Parent.BaseMotor), Sh(Sg.Parent.SingleMotor), Sh(Sg.Parent.isMotor)
local fS = setmetatable({}, arL)
fS.__index = fS

local function baY(pN)
if baX(pN) then
return pN
end
local Si = typeof(pN)
if Si == 'number' then
return baW.new(pN, false)
elseif Si == 'table' then
return fS.new(pN, false)
end
error(('Unable to convert %q to motor; type %s is unsupported'):format(pN, Si), 2)
end

function fS.new(De, arM)
assert(De, 'Missing argument #1: initialValues')
assert(typeof(De) == 'table', 'initialValues must be a table!')
assert(not De.step, [[initialValues contains disallowed property "step". Did you mean to put a table of values here?]])
local pO = setmetatable(arL.new(), fS)
if arM ~= nil then
pO._useImplicitConnections = arM
else
pO._useImplicitConnections = true
end
pO._complete = true
pO._motors = {}
for baZ, bba in pairs(De) do
pO._motors[baZ] = baY(bba)
end
return pO
end

function fS:step(bbb)
if self._complete then
return true
end
local Sj = true
for _, bbc in pairs(self._motors) do
local bbd = bbc:step(bbb)
if not bbd then
Sj = false
end
end
self._onStep:fire(self:getValue())
if Sj then
if self._useImplicitConnections then
self:stop()
end
self._complete = true
self._onComplete:fire()
end
return Sj
end

function fS:setGoal(arN)
assert(not arN.step, [[goals contains disallowed property "step". Did you mean to put a table of goals here?]])
self._complete = false
self._onStart:fire()
for arO, bbe in pairs(arN) do
local bbf = assert(self._motors[arO], ('Unknown motor for key %s'):format(arO))
bbf:setGoal(bbe)
end
if self._useImplicitConnections then
self:start()
end
end

function fS:getValue()
local arP = {}
for bbg, bbh in pairs(self._motors) do
arP[bbg] = bbh:getValue()
end
return arP
end

function fS:__tostring()
return 'Motor(Group)'
end
return fS
end)()
end,




[132] = function()
local bkW, Sk, Sl = g(132)
return (function(...)
return function()
local vq, vr, bbi = Sl(Sk.Parent.GroupMotor), Sl(Sk.Parent.Instant), Sl(Sk.Parent.Spring)
it('should complete when all child motors are complete', function()
local lZ = vq.new({A = 1, B = 2}, false)
expect(lZ._complete).to.equal(true)
lZ:setGoal {A = vr.new(3), B = bbi.new(4, {frequency = 7.5, dampingRatio = 1})}
expect(lZ._complete).to.equal(false)
lZ:step(1.6666666666666665E-2)
expect(lZ._complete).to.equal(false)
for bkX = 1, 30 do
lZ:step(1.6666666666666665E-2)
end
expect(lZ._complete).to.equal(true)
end)
it('should start when the goal is set', function()
local Sm, Df = vq.new({A = 0}, false), false
Sm:onStart(function()
Df = not Df
end)
Sm:setGoal {A = vr.new(1)}
expect(Df).to.equal(true)
Sm:setGoal {A = vr.new(1)}
expect(Df).to.equal(false)
end)
it('should properly return all values', function()
local bbj = vq.new({A = 1, B = 2}, false)
local arQ = bbj:getValue()
expect(arQ.A).to.equal(1)
expect(arQ.B).to.equal(2)
end)
it('should error when a goal is given to GroupMotor.new', function()
local bbk = pcall(function()
vq.new(vr.new(0))
end)
expect(bbk).to.equal(false)
end)
it([[should error when a single goal is provided to GroupMotor:step]], function()
local bbl = pcall(function()
vq.new {a = 1}:setGoal(vr.new(0))
end)
expect(bbl).to.equal(false)
end)
end
end)()
end,




[133] = function()
g(133)
return (function(...)
local pP = {}
pP.__index = pP

function pP.new(bbm)
return setmetatable({_targetValue = bbm}, pP)
end

function pP:step()
return {complete = true, value = self._targetValue}
end
return pP
end)()
end,




[134] = function()
local bkY, bbn, bbo = g(134)
return (function(...)
return function()
local bbp = bbo(bbn.Parent.Instant)
it('should return a completed state with the provided value', function()
local bbq = bbp.new(1.23)
local arR = bbq:step(0.1, {value = 0, complete = false})
expect(arR.complete).to.equal(true)
expect(arR.value).to.equal(1.23)
end)
end
end)()
end,




[135] = function()
g(135)
return (function(...)
local pQ = {}
pQ.__index = pQ

function pQ.new(arS, Sn)
assert(arS, 'Missing argument #1: targetValue')
Sn = Sn or {}
return setmetatable({_targetValue = arS, _velocity = Sn.velocity or 1}, pQ)
end

function pQ:step(bbr, bbs)
local pR, So, arT = bbr.value, self._velocity, self._targetValue
local arU = bbs * So
local arV = arU >= math.abs(arT - pR)
pR = pR + arU * (arT > pR and 1 or -1)
if arV then
pR = self._targetValue
So = 0
end
return {complete = arV, value = pR, velocity = So}
end
return pQ
end)()
end,




[136] = function()
local bkZ, arW, arX = g(136)
return (function(...)
return function()
local Sp, Sq = arX(arW.Parent.SingleMotor), arX(arW.Parent.Linear)
describe('completed state', function()
local Dg, bbt = Sp.new(0, false), Sq.new(1, {velocity = 1})
Dg:setGoal(bbt)
for bla = 1, 60 do
Dg:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Dg._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Dg._state.value).to.equal(1)
end)
end)
describe('uncompleted state', function()
local Sr, bbu = Sp.new(0, false), Sq.new(1, {velocity = 1})
Sr:setGoal(bbu)
for blb = 1, 59 do
Sr:step(1.6666666666666665E-2)
end
it('should be uncomplete', function()
expect(Sr._state.complete).to.equal(false)
end)
end)
describe('negative velocity', function()
local Dh, bbv = Sp.new(1, false), Sq.new(0, {velocity = 1})
Dh:setGoal(bbv)
for blc = 1, 60 do
Dh:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Dh._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Dh._state.value).to.equal(0)
end)
end)
end
end)()
end,




[137] = function()
g(137)
return (function(...)
local pS = {}
pS.__index = pS

function pS.new(bbw, bbx)
return setmetatable({signal = bbw, connected = true, _handler = bbx}, pS)
end

function pS:disconnect()
if self.connected then
self.connected = false
for bby, bbz in pairs(self.signal._connections) do
if bbz == self then
table.remove(self.signal._connections, bby)
return
end
end
end
end
local jD = {}
jD.__index = jD

function jD.new()
return setmetatable({_connections = {}, _threads = {}}, jD)
end

function jD:fire(...)
for _, bbA in pairs(self._connections) do
bbA._handler(...)
end
for _, bbB in pairs(self._threads) do
coroutine.resume(bbB, ...)
end
self._threads = {}
end

function jD:connect(bbC)
local arY = pS.new(self, bbC)
table.insert(self._connections, arY)
return arY
end

function jD:wait()
table.insert(self._threads, coroutine.running())
return coroutine.yield()
end
return jD
end)()
end,




[138] = function()
local bld, bbD, bbE = g(138)
return (function(...)
return function()
local Ss = bbE(bbD.Parent.Signal)
it('should invoke all connections, instantly', function()
local St, arZ, asa = (Ss.new())
St:connect(function(bbF)
arZ = bbF
end)
St:connect(function(bbG)
asa = bbG
end)
St:fire'hello'
expect(arZ).to.equal'hello'
expect(asa).to.equal'hello'
end)
it('should return values when :wait() is called', function()
local asb = Ss.new()
spawn(function()
asb:fire(123, 'hello')
end)
local bbH, bbI = asb:wait()
expect(bbH).to.equal(123)
expect(bbI).to.equal'hello'
end)
it('should properly handle disconnections', function()
local asc, asd = Ss.new(), false
local bbJ = asc:connect(function()
asd = true
end)
bbJ:disconnect()
asc:fire()
expect(asd).to.equal(false)
end)
end
end)()
end,




[139] = function()
local ble, bbK, bbL = g(139)
return (function(...)
local ase = bbL(bbK.Parent.BaseMotor)
local hv = setmetatable({}, ase)
hv.__index = hv

function hv.new(Su, asf)
assert(Su, 'Missing argument #1: initialValue')
assert(typeof(Su) == 'number', 'initialValue must be a number!')
local vs = setmetatable(ase.new(), hv)
if asf ~= nil then
vs._useImplicitConnections = asf
else
vs._useImplicitConnections = true
end
vs._goal = nil
vs._state = {complete = true, value = Su}
return vs
end

function hv:step(bbM)
if self._state.complete then
return true
end
local Di = self._goal:step(self._state, bbM)
self._state = Di
self._onStep:fire(Di.value)
if Di.complete then
if self._useImplicitConnections then
self:stop()
end
self._onComplete:fire()
end
return Di.complete
end

function hv:getValue()
return self._state.value
end

function hv:setGoal(bbN)
self._state.complete = false
self._goal = bbN
self._onStart:fire()
if self._useImplicitConnections then
self:start()
end
end

function hv:__tostring()
return 'Motor(Single)'
end
return hv
end)()
end,




[140] = function()
local blf, asg, ash = g(140)
return (function(...)
return function()
local Sv, Dj = ash(asg.Parent.SingleMotor), ash(asg.Parent.Instant)
it('should assign new state on step', function()
local Dk = Sv.new(0, false)
Dk:setGoal(Dj.new(5))
Dk:step(1.6666666666666665E-2)
expect(Dk._state.complete).to.equal(true)
expect(Dk._state.value).to.equal(5)
end)
it([[should invoke onComplete listeners when the goal is completed]], function()
local Sw, asi = Sv.new(0, false), false
Sw:onComplete(function()
asi = true
end)
Sw:setGoal(Dj.new(5))
Sw:step(1.6666666666666665E-2)
expect(asi).to.equal(true)
end)
it('should start when the goal is set', function()
local Sx, Dl = Sv.new(0, false), false
Sx:onStart(function()
Dl = not Dl
end)
Sx:setGoal(Dj.new(5))
expect(Dl).to.equal(true)
Sx:setGoal(Dj.new(5))
expect(Dl).to.equal(false)
end)
end
end)()
end,




[141] = function()
g(141)
return (function(...)
local bbO, bbP, asj, pT = 0.001, 0.001, 0.0001, {}
pT.__index = pT

function pT.new(ask, Dm)
assert(ask, 'Missing argument #1: targetValue')
Dm = Dm or {}
return setmetatable({_targetValue = ask, _frequency = Dm.frequency or 4, _dampingRatio = Dm.dampingRatio or 1}, pT)
end

function pT:step(asl, cj)
local fe, cx, pU, bbQ, vt = self._dampingRatio, self._frequency * 2 * math.pi, self._targetValue, asl.value, asl.velocity or 0
local pV, Dn, vu, vv = bbQ - pU, (math.exp(-fe * cx * cj))
if fe == 1 then
vu = (pV * (1 + cx * cj) + vt * cj) * Dn + pU
vv = (vt * (1 - cx * cj) - pV * (cx * cx * cj)) * Dn
elseif fe < 1 then
local dC = math.sqrt(1 - fe * fe)
local asm, asn, vw = math.cos(cx * dC * cj), (math.sin(cx * dC * cj))
if dC > asj then
vw = asn / dC
else
local pW = cj * cx
vw = pW + ((pW * pW) * (dC * dC) * (dC * dC) / 20 - dC * dC) * (pW * pW * pW) / 6
end
local Sy
if cx * dC > asj then
Sy = asn / (cx * dC)
else
local pX = cx * dC
Sy = cj + ((cj * cj) * (pX * pX) * (pX * pX) / 20 - pX * pX) * (cj * cj * cj) / 6
end
vu = (pV * (asm + fe * vw) + vt * Sy) * Dn + pU
vv = (vt * (asm - vw * fe) - pV * (vw * cx)) * Dn
else
local Sz = math.sqrt(fe * fe - 1)
local SA, aso = -cx * (fe - Sz), -cx * (fe + Sz)
local asp = (vt - pV * SA) / (2 * cx * Sz)
local bbR = pV - asp
local asq, asr = bbR * math.exp(SA * cj), asp * math.exp(aso * cj)
vu = asq + asr + pU
vv = asq * SA + asr * aso
end
local ass = math.abs(vv) < bbO and math.abs(vu - pU) < bbP
return {complete = ass, value = ass and pU or vu, velocity = vv}
end
return pT
end)()
end,




[142] = function()
local blg, ast, asu = g(142)
return (function(...)
return function()
local asv, asw = asu(ast.Parent.SingleMotor), asu(ast.Parent.Spring)
describe('completed state', function()
local Do, bbS = asv.new(0, false), asw.new(1, {frequency = 2, dampingRatio = 0.75})
Do:setGoal(bbS)
for blh = 1, 100 do
Do:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Do._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Do._state.value).to.equal(1)
end)
end)
it('should inherit velocity', function()
local Dp = asv.new(0, false)
Dp._state = {complete = false, value = 0, velocity = -5}
local bbT = asw.new(1, {frequency = 2, dampingRatio = 1})
Dp:setGoal(bbT)
Dp:step(1.6666666666666665E-2)
expect(Dp._state.velocity < 0).to.equal(true)
end)
end
end)()
end,




[143] = function()
g(143)
return (function(...)
local function bbU(bbV)
local asx = tostring(bbV):match'^Motor%((.+)%)$'
if asx then
return true, asx
else
return false
end
end
return bbU
end)()
end,




[144] = function()
local bli, SB, SC = g(144)
return (function(...)
return function()
local vx, bbW, bbX = SC(SB.Parent.isMotor), SC(SB.Parent.SingleMotor), SC(SB.Parent.GroupMotor)
local asy, asz = bbW.new(0), bbX.new {}
it('should properly detect motors', function()
expect(vx(asy)).to.equal(true)
expect(vx(asz)).to.equal(true)
end)
it("shouldn't detect things that aren't motors", function()
expect(vx {}).to.equal(false)
end)
it('should return the proper motor type', function()
local _, bbY = vx(asy)
local _, bbZ = vx(asz)
expect(bbY).to.equal'Single'
expect(bbZ).to.equal'Group'
end)
end
end)()
end,




[145] = function()
local blj, bca, asA = g(145)
return (function(...)
local asB = bca.Parent.Parent
local vy, bcb = asA(asB.Modules.Creator), asA(asB.Modules.Layout)
local r = vy.New
local bcc = game:GetService('Players')
local bcd = game:GetService('TweenService')
local asC = game:GetService('UserInputService')
local asD = game:GetService('Lighting')
local SD = game:GetService('Workspace')
local blk = game:GetService('RunService')

local asE = {}

function asE.New(hw, ak)
ak = typeof(ak) == 'table' and ak or {}
local hx = bcc.LocalPlayer
local vz = ak.Parent or (hw and hw.UIContainer)
if not vz then
local bce, asF = pcall(function()
return (gethui or get_hidden_ui)()
end)
if bce and asF then
vz = asF
else
local bcf, bcg = pcall(function()
return game:GetService('CoreGui')
end)
vz = (bcf and bcg) or (hx and hx:WaitForChild('PlayerGui', 5))
end
end

local asG = tostring(ak.Name or 'RezHub_KaitunHUD')
local asH = tostring(ak.BlurName or 'RezHubKaitunBlur')
for _, asI in next, {vz, pcall(function() return game:GetService('CoreGui') end) and game:GetService('CoreGui') or nil, hx and hx:FindFirstChild('PlayerGui')} do
if asI then
for _, bch in next, {asG, 'RezHub_HUD', 'RezHub_KaitunHUD'} do
local asJ = asI:FindFirstChild(bch)
if asJ then
pcall(function() asJ:Destroy() end)
end
end
end
end
local asK = asD:FindFirstChild(asH)
if asK then
pcall(function() asK:Destroy() end)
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

local function hy(bci)
return vy.GetCustomIconAsset(bci) or ''
end
local hz = {
Target = hy('target'),
Shield = hy('shield'),
Cpu = hy('cpu'),
Crown = hy('crown'),
Coins = hy('coins'),
Gem = hy('gem'),
Swords = hy('swords'),
ChevronDown = hy('chevron-down'),
Minus = hy('minus')
}

local ma = bcb.IsMobile
local Dq = ak.DefaultOpen ~= false
local aZ = {
IsOpen = Dq,
ActiveTweens = setmetatable({}, {__mode = 'k'}),
Labels = {},
CurrentIslandTask = '',
IslandTransitionId = 0,
LastIslandTransitionAt = 0,
StartTime = tonumber(ak.StartTime) or os.time(),
OldSessionTime = tonumber(ak.OldSessionTime) or 0,
AutoTimer = ak.AutoTimer ~= false
}
local vA = {}

local function cU(SE)
if SE then
vA[#vA + 1] = SE
end
return SE
end

local function ay(Dr, bcj, bck)
if aZ.ActiveTweens[Dr] then
pcall(function() aZ.ActiveTweens[Dr]:Cancel() end)
end
local SF = bcd:Create(Dr, bck or v.Quick, bcj)
aZ.ActiveTweens[Dr] = SF
SF:Play()
return SF
end

local function bcl(asL)
local asM = aZ.ActiveTweens[asL]
if asM then
aZ.ActiveTweens[asL] = nil
pcall(function() asM:Cancel() end)
end
end

local function SG(bcm, asN, bcn)
task.spawn(function()
local bco = bcm.Completed:Wait()
if bco == Enum.PlaybackState.Completed and (not asN or asN == aZ.IslandTransitionId) then
pcall(bcn)
end
end)
end

local fT = r('ScreenGui', {
Name = asG,
Parent = vz,
DisplayOrder = tonumber(ak.DisplayOrder) or 999999,
IgnoreGuiInset = true,
ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local bcp = ak.Blur ~= false
local mb = bcp and r('BlurEffect', {
Name = asH,
Parent = asD,
Size = Dq and 14 or 0
}) or nil

local function SH(bcq, bcr, bcs, bct, bcu, bcv)
local asO = r('UIStroke', {
Name = 'Stroke',
Parent = bcq,
Color = Color3.new(1, 1, 1),
Thickness = bcr or 1.2,
Transparency = 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border
})
local bcw = bcs or v.Border
r('UIGradient', {
Parent = asO,
Rotation = 45,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.28, bcw),
ColorSequenceKeypoint.new(0.68, Color3.fromRGB(115, 140, 180)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 240, 255))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, bct or 0.16),
NumberSequenceKeypoint.new(0.4, bcu or 0.56),
NumberSequenceKeypoint.new(1, bcv or 0.32)
})
})
return asO
end

local function asP(bcx, bcy, SI, bcz)
local asQ = r('Frame', {
Parent = bcx,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 0),
Size = UDim2.new(1, -(bcz or 28), 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
BorderSizePixel = 0,
ZIndex = bcy
})
r('UIGradient', {
Parent = asQ,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.25, SI or 0.45),
NumberSequenceKeypoint.new(0.5, (SI or 0.45) * 0.72),
NumberSequenceKeypoint.new(0.75, SI or 0.45),
NumberSequenceKeypoint.new(1, 1)
})
})
return asQ
end

local asR = tostring(ak.Title or 'REZ HUB')
local SJ = ak.Verified ~= false
local Ds = vy.EnsureDefaultLogoAsset() or ''


local asS = ma and 308 or 354
local asT = ma and 34 or 36
local vB = UDim2.fromOffset(asS, asT)
local asU = UDim2.new(0.5, 0, 0, ma and 24 or 27)
local er = r('TextButton', {
Name = 'DynamicIsland',
Parent = fT,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, ma and 8 or 10),
Size = vB,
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
local bcA = SH(er, 1.35, v.Cyan, 0.14, 0.52, 0.30)
local SK = bcA:FindFirstChildOfClass('UIGradient')
local Dt = r('Frame', {
Parent = er,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(9, 9),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 1,
ZIndex = 81
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local Du = r('Frame', {
Parent = er,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = v.Emerald,
ZIndex = 82
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})

local SL = nil
if SJ and hw and hw.Utilities and hw.Utilities.Creator and vy.GetCustomIconAsset then
SL = select(1, vy.GetCustomIconAsset('verified'))
end
local mc = r('Frame', {
Parent = er,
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
if Ds ~= '' then
r('ImageLabel', {
Parent = mc,
LayoutOrder = 1,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = Ds,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 82
})
end
r('TextLabel', {
Parent = mc,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = asR,
TextColor3 = v.Gold,
TextSize = ma and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 82
})
if SJ then
r('ImageLabel', {
Parent = mc,
LayoutOrder = 3,
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = SL or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 83
})
end
local bll = r('Frame', {
Parent = mc,
LayoutOrder = 4,
Size = UDim2.fromOffset(1, 14),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.78,
ZIndex = 82
})
local Dv = r('Frame', {
Parent = er,
Position = UDim2.new(0, 126, 0, 0),
Size = UDim2.new(1, -152, 1, 0),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 82
})
local function asV()
if mc.Parent and Dv.Parent then
local asW = 24 + mc.AbsoluteSize.X + 7
Dv.Position = UDim2.new(0, asW, 0, 0)
Dv.Size = UDim2.new(1, -(asW + 26), 1, 0)
end
end
cU(mc:GetPropertyChangedSignal('AbsoluteSize'):Connect(asV))
task.defer(asV)
local jE = r('TextLabel', {
Name = 'CompactTaskLabel',
Parent = Dv,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = tostring(ak.Task or 'Active'),
TextColor3 = v.TextPure,
TextSize = ma and 11 or 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 83
})
local asX = r('ImageLabel', {
Parent = er,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -11, 0.5, 0),
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = hz.ChevronDown,
ImageColor3 = v.TextSub,
Rotation = Dq and 180 or 0,
ZIndex = 83
})

local function SM(bcB)
Dt.BackgroundColor3 = bcB or Du.BackgroundColor3
Dt.Size = UDim2.fromOffset(9, 9)
Dt.BackgroundTransparency = 0.35
ay(Dt, {Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1}, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
if SK then
SK.Rotation = 45
ay(SK, {Rotation = 225}, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
end
end

local function asY(bcC, Dw)
local Dx = tostring(bcC or 'Active')
if aZ.CurrentIslandTask == Dx then
return
end
aZ.CurrentIslandTask = Dx
aZ.IslandTransitionId = aZ.IslandTransitionId + 1
local asZ = aZ.IslandTransitionId
local ata = os.clock()
local bcD = aZ.LastIslandTransitionAt > 0 and (ata - aZ.LastIslandTransitionAt) < 0.65
aZ.LastIslandTransitionAt = ata
if bcD then
bcl(jE)
jE.Text = Dx
jE.Position = UDim2.new(0, 0, 0.5, 0)
jE.TextTransparency = 0
Du.BackgroundColor3 = Dw or v.Emerald
return
end
SG(ay(jE, {Position = UDim2.new(0, 0, 0.5, -16), TextTransparency = 1}), asZ, function()
jE.Text = Dx
jE.Position = UDim2.new(0, 0, 0.5, 16)
ay(jE, {Position = UDim2.new(0, 0, 0.5, 0), TextTransparency = 0}, v.SpringBouncy)
end)
SM(Dw)
if Dw then
SG(ay(Du, {BackgroundColor3 = Dw, Size = UDim2.fromOffset(11, 11)}), asZ, function()
ay(Du, {Size = UDim2.fromOffset(8, 8)}, v.SpringBouncy)
end)
end
end


local atb = UDim2.fromScale(0.5, 0.5)
local atc = UDim2.fromOffset(620, 448)
local ff = r('Frame', {
Name = 'Dashboard',
Parent = fT,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = atb,
Size = atc,
BackgroundTransparency = 1,
Visible = Dq,
ZIndex = 48
})
local atd = r('UIScale', {Parent = ff, Scale = 1})

local function ate()
if not fT.Parent then
return
end
local atf = SD.CurrentCamera
local Dy = atf and atf.ViewportSize or Vector2.new(1280, 720)
if ma or Dy.X < 750 or Dy.Y < 500 then
atd.Scale = math.clamp(math.min(Dy.X / 700, Dy.Y / 500), 0.58, 0.86)
else
atd.Scale = 1
end
end
if SD.CurrentCamera then
cU(SD.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(ate))
ate()
end

local Dz = r('Frame', {
Name = 'AmbientShadowOuter',
Parent = ff,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, 6),
Size = UDim2.new(1, 22, 1, 24),
BackgroundColor3 = Color3.fromRGB(2, 6, 16),
BackgroundTransparency = 0.80,
ZIndex = 48
})
local SN = r('UICorner', {Parent = Dz, CornerRadius = UDim.new(0, 32)})

local dD = r('Frame', {
Name = 'GlassBody',
Parent = ff,
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = v.Bg,
BackgroundTransparency = 0.28,
ClipsDescendants = true,
ZIndex = 50
})
local SO = r('UICorner', {Parent = dD, CornerRadius = UDim.new(0, 24)})
r('UIGradient', {
Parent = dD,
Rotation = 100,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 62, 94)),
ColorSequenceKeypoint.new(0.4, Color3.fromRGB(19, 28, 45)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 17, 30))
})
})
SH(dD, 1.45, v.Cyan, 0.10, 0.55, 0.28)
asP(dD, 55, 0.38, 48)


local pY = r('Frame', {
Parent = dD,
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
Parent = pY,
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.fromScale(0.5, 1),
Size = UDim2.new(1, -28, 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.87,
ZIndex = 53
})

local DA = r('Frame', {
Parent = pY,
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
if Ds ~= '' then
r('ImageLabel', {
Parent = DA,
LayoutOrder = 1,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
Image = Ds,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 53
})
end
r('TextLabel', {
Parent = DA,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = asR,
TextColor3 = v.Gold,
TextSize = 17,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
if SJ then
r('ImageLabel', {
Parent = DA,
LayoutOrder = 3,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = SL or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 54
})
end
local SP = r('Frame', {
Parent = DA,
LayoutOrder = 4,
Size = UDim2.fromOffset(82, 22),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 0.84,
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Emerald, Thickness = 1, Transparency = 0.48})
})
local bcE = r('Frame', {
Parent = SP,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 9, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = v.Emerald,
ZIndex = 54
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local atg = r('TextLabel', {
Parent = SP,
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
Parent = pY,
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

local vC = r('TextButton', {
Parent = pY,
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
Image = hz.Minus,
ImageColor3 = v.TextPure,
ZIndex = 55
})
})


local SQ, ath, ati, vD = false, nil, nil, nil
cU(pY.InputBegan:Connect(function(vE)
if vE.UserInputType == Enum.UserInputType.MouseButton1 or vE.UserInputType == Enum.UserInputType.Touch then
SQ = true
ati = vE.Position
vD = ff.Position
vE.Changed:Connect(function()
if vE.UserInputState == Enum.UserInputState.End then
SQ = false
end
end)
end
end))
cU(pY.InputChanged:Connect(function(SR)
if SR.UserInputType == Enum.UserInputType.MouseMovement or SR.UserInputType == Enum.UserInputType.Touch then
ath = SR
end
end))
cU(asC.InputChanged:Connect(function(atj)
if atj == ath and SQ and aZ.IsOpen then
local atk = atj.Position - ati
ff.Position = UDim2.new(vD.X.Scale, vD.X.Offset + atk.X, vD.Y.Scale, vD.Y.Offset + atk.Y)
end
end))

local function pZ(bcF, bcG, bcH, bcI)
local md = r('Frame', {
Parent = bcF,
Position = bcG,
Size = bcH,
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
SH(md, 1.1, bcI, 0.24, 0.66, 0.44)
asP(md, 54, 0.56, 20)
cU(md.MouseEnter:Connect(function() ay(md, {BackgroundTransparency = 0.83}) end))
cU(md.MouseLeave:Connect(function() ay(md, {BackgroundTransparency = 0.91}) end))
return md
end


local SS = pZ(dD, UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 40), v.Border)
local bcJ = hx and hx.UserId or 1
r('ImageLabel', {
Parent = SS,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 8, 0.5, 0),
Size = UDim2.fromOffset(28, 28),
BackgroundTransparency = 1,
Image = string.format('rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150', bcJ),
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Gold, Thickness = 1.2, Transparency = 0.35})
})
r('TextLabel', {
Parent = SS,
Position = UDim2.fromOffset(44, 0),
Size = UDim2.new(0.44, -46, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = hx and (tostring(hx.DisplayName) .. ' (@' .. tostring(hx.Name) .. ')') or 'Player',
TextColor3 = v.TextPure,
TextSize = 12.5,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local DB = r('TextLabel', {
Parent = SS,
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


local atl = pZ(dD, UDim2.fromOffset(14, 102), UDim2.fromOffset(368, 140), v.Gold)
r('Frame', {
Parent = atl,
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
Image = hz.Target,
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
local DC = r('TextLabel', {
Parent = atl,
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


local atm = r('Frame', {
Parent = dD,
Position = UDim2.fromOffset(390, 102),
Size = UDim2.fromOffset(216, 140),
BackgroundTransparency = 1,
ZIndex = 52
})
local ST = pZ(atm, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 66), v.Cyan)
r('ImageLabel', {Parent = ST, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hz.Shield, ImageColor3 = v.Cyan, ZIndex = 53})
r('TextLabel', {Parent = ST, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.AuxiliaryTitle or 'AUXILIARY TASK'), TextColor3 = v.Cyan, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local atn = r('TextLabel', {Parent = ST, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.SideTask or 'None'), TextColor3 = v.TextSub, TextSize = 11.5, LineHeight = 1.16, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

local SU = pZ(atm, UDim2.fromOffset(0, 74), UDim2.new(1, 0, 0, 66), v.Emerald)
r('ImageLabel', {Parent = SU, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hz.Cpu, ImageColor3 = v.Emerald, ZIndex = 53})
r('TextLabel', {Parent = SU, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.EngineTitle or 'ENGINE CONTROLLER'), TextColor3 = v.Emerald, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local ato = r('TextLabel', {Parent = SU, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.Engine or 'Idle'), TextColor3 = v.TextSub, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})


local bcK = r('Frame', {
Parent = dD,
Position = UDim2.fromOffset(14, 250),
Size = UDim2.new(1, -28, 0, 72),
BackgroundTransparency = 1,
ZIndex = 52
})
local SV = {
{Key = 'Stat1', Label = 'PLAYER LEVEL', Value = '0', Icon = hz.Crown, Color = v.Emerald},
{Key = 'Stat2', Label = 'BELI WEALTH', Value = '$ 0', Icon = hz.Coins, Color = v.Amber},
{Key = 'Stat3', Label = 'FRAGMENTS', Value = '0', Icon = hz.Gem, Color = v.Purple}
}
local atp = typeof(ak.Stats) == 'table' and #ak.Stats > 0 and ak.Stats or SV
local SW = math.min(3, #atp)
local me = {}
local atq = math.floor((592 - (11 * (SW - 1))) / SW)
for DD = 1, SW do
local hA = atp[DD]
local vF = SV[DD] or SV[1]
local DE = typeof(hA.Color) == 'Color3' and hA.Color or vF.Color
local DF = hA.Icon or vF.Icon
local DG = pZ(bcK, UDim2.fromOffset((DD - 1) * (atq + 11), 0), UDim2.new(0, atq, 1, 0), DE)
local bcL = r('Frame', {
Parent = DG,
Position = UDim2.fromOffset(10, 8),
Size = UDim2.fromOffset(20, 20),
BackgroundColor3 = DE,
BackgroundTransparency = 0.83,
ZIndex = 53
}, {r('UICorner', {CornerRadius = UDim.new(0, 6)})})
local atr = r('ImageLabel', {
Parent = bcL,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = DE,
ZIndex = 54
})
if typeof(DF) == 'string' and not DF:match('^rbx') and hw and hw.Utilities and hw.Utilities.Icons then
hw.Utilities.Icons:SetIcon(atr, DF)
else
atr.Image = tostring(DF)
end
local bcM = r('TextLabel', {
Parent = DG,
Position = UDim2.fromOffset(35, 10),
Size = UDim2.new(1, -44, 0, 15),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hA.Label or hA.Title or vF.Label),
TextColor3 = DE,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local bcN = r('TextLabel', {
Parent = DG,
Position = UDim2.fromOffset(12, 32),
Size = UDim2.new(1, -24, 0, 32),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hA.Value or vF.Value),
TextColor3 = v.TextPure,
TextSize = 20,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local ats = {Key = hA.Key or vF.Key, Title = bcM, Value = bcN, Card = DG}
me[DD] = ats
if hA.Key then
me[hA.Key] = ats
end
end


local SX = pZ(dD, UDim2.fromOffset(14, 330), UDim2.new(1, -28, 0, 104), v.Purple)
r('ImageLabel', {Parent = SX, Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = hz.Swords, ImageColor3 = v.Purple, ZIndex = 53})
r('TextLabel', {Parent = SX, Position = UDim2.fromOffset(32, 9), Size = UDim2.new(1, -44, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.ArsenalTitle or 'COMBAT MASTERY / ARSENAL'), TextColor3 = v.Purple, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local att = r('TextLabel', {
Parent = SX,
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

local function bcO(bcP)
local atu = bcP == true
aZ.IsOpen = atu
if atu then
ff.Visible = true
ff.Position = asU
ff.Size = vB
dD.BackgroundTransparency = 0.86
Dz.BackgroundTransparency = 1
SO.CornerRadius = UDim.new(1, 0)
SN.CornerRadius = UDim.new(1, 0)
ay(asX, {Rotation = 180}, v.SpringBouncy)
SM(v.Gold)
ay(ff, {Position = atb, Size = atc}, v.SpringExpand)
ay(dD, {BackgroundTransparency = 0.28}, v.SpringExpand)
ay(Dz, {BackgroundTransparency = 0.80}, v.SpringExpand)
ay(SO, {CornerRadius = UDim.new(0, 24)}, v.SpringExpand)
ay(SN, {CornerRadius = UDim.new(0, 32)}, v.SpringExpand)
if mb then
ay(mb, {Size = 14}, v.Quick)
end
else
ay(asX, {Rotation = 0}, v.SpringBouncy)
local bcQ = ay(ff, {Position = asU, Size = vB}, v.SpringCollapse)
ay(dD, {BackgroundTransparency = 0.90}, v.SpringCollapse)
ay(Dz, {BackgroundTransparency = 1}, v.SpringCollapse)
ay(SO, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
ay(SN, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
if mb then
ay(mb, {Size = 0}, v.Quick)
end
SG(bcQ, nil, function()
if not aZ.IsOpen then
ff.Visible = false
SM(v.Emerald)
end
end)
end
end

local al = {
GUI = fT,
State = aZ,
StatsSlots = me,
Instances = {
Task1 = DC,
MainTextLabel = DC,
Task2 = atn,
DebugLine = ato,
Currencies = me[1] and me[1].Value,
Melees = att,
LiveTime = DB
}
}

local function atv(cy)
local DH = v.Emerald
if cy:find('error') or cy:find('loi') or cy:find('fail') or cy:find('danger') or cy:find('die') then
DH = v.ErrorRed
elseif cy:find('raid') or cy:find('boss') or cy:find('mirage') or cy:find('kitsune') or cy:find('v4') or cy:find('stronghold') then
DH = v.Purple
elseif cy:find('hop') or cy:find('wait') or cy:find('server') or cy:find('loading') then
DH = v.Amber
end
return DH
end

function al:SetTask(bcR, SY)
local DI = tostring(bcR or 'Idle')
local atw = (typeof(SY) == 'string' and SY ~= '') and (DI .. '\n<font color="#7DD3FC">' .. SY .. '</font>') or DI
DC.Text = atw
local bcS = DI:gsub('<[^>]+>', ''):match('^[^\n]+') or DI
local bcT = atv(atw:lower())
asY(bcS, bcT)
end

function al:SetSideTask(bcU)
atn.Text = tostring(bcU or 'None')
end

function al:SetEngine(bcV)
ato.Text = tostring(bcV or 'Idle')
end
al.SetController = al.SetEngine

function al:SetStat(bcW, atx, SZ)
local Ta = me[bcW]
if Ta then
if atx ~= nil then
Ta.Value.Text = tostring(atx)
end
if typeof(SZ) == 'string' and SZ ~= '' then
Ta.Title.Text = SZ
end
end
end

function al:SetStats(aty)
if typeof(aty) ~= 'table' then
return
end
for atz, qa in next, aty do
if typeof(qa) == 'table' then
al:SetStat(atz, qa.Value or qa[1], qa.Label or qa.Title)
else
al:SetStat(atz, qa)
end
end
end

function al:SetArsenal(bcX)
att.Text = tostring(bcX or 'None')
end
al.SetMelees = al.SetArsenal

function al:SetTime(atA, atB)
if atB ~= nil then
DB.Text = 'Session: ' .. tostring(atA) .. ' | Total: ' .. tostring(atB)
else
DB.Text = tostring(atA or '')
end
end

function al:SetStatus(bcY, atC)
local Tb = typeof(atC) == 'Color3' and atC or v.Emerald
atg.Text = tostring(bcY or 'ACTIVE')
atg.TextColor3 = Tb
bcE.BackgroundColor3 = Tb
SP.BackgroundColor3 = Tb
end

function al:SetText(hB, mf)
if hB == 'Task1' or hB == 'MainTextLabel' then
local DJ = tostring(mf or '')
DC.Text = DJ
local bcZ = DJ:gsub('<[^>]+>', ''):match('^[^\n]+') or DJ
asY(bcZ, atv(DJ:lower()))
elseif hB == 'Task2' then
al:SetSideTask(mf)
elseif hB == 'DebugLine' then
al:SetEngine(mf)
elseif hB == 'Melees' then
al:SetArsenal(mf)
elseif hB == 'LiveTime' then
al:SetTime(mf)
elseif hB == 'Currencies' then
al:SetStat(1, mf)
elseif me[hB] then
al:SetStat(hB, mf)
end
end

function al:Toggle(atD)
bcO(atD == nil and (not aZ.IsOpen) or atD)
end
al.ToggleUI = al.Toggle
al.ToggleInterface = al.Toggle

cU(er.MouseButton1Click:Connect(function()
ay(er, {Size = vB}, v.SpringBouncy)
al:Toggle()
end))
cU(er.MouseEnter:Connect(function()
ay(er, {Size = UDim2.fromOffset(asS + 12, asT + 2), BackgroundTransparency = 0.18}, v.SpringBouncy)
end))
cU(er.MouseLeave:Connect(function()
ay(er, {Size = vB, BackgroundTransparency = 0.26}, v.SpringBouncy)
end))
cU(vC.MouseButton1Click:Connect(function() al:Toggle(false) end))
cU(vC.MouseEnter:Connect(function() ay(vC, {BackgroundTransparency = 0.74}) end))
cU(vC.MouseLeave:Connect(function() ay(vC, {BackgroundTransparency = 0.88}) end))

local atE = ak.MinimizeKey
cU(asC.InputBegan:Connect(function(Tc, bda)
if bda or not fT.Parent then
return
end
if (atE and Tc.KeyCode == atE) or Tc.KeyCode == Enum.KeyCode.RightControl or Tc.KeyCode == Enum.KeyCode.Insert then
al:Toggle()
end
end))

if aZ.AutoTimer then
local atF = ''
local function atG(qb)
qb = math.max(0, math.floor(qb))
local atH = math.floor(qb / 86400)
local Td = math.floor((qb % 86400) / 3600)
local Te = math.floor((qb % 3600) / 60)
local atI = qb % 60
if atH > 0 then
return string.format('%dd %02dh %02dm', atH, Td, Te)
elseif Td > 0 then
return string.format('%02dh %02dm %02ds', Td, Te, atI)
else
return string.format('%02dm %02ds', Te, atI)
end
end
task.spawn(function()
while fT and fT.Parent do
local atJ = os.time() - aZ.StartTime
local bdb = atJ + aZ.OldSessionTime
local Tf = 'Session: ' .. atG(atJ) .. ' | Total: ' .. atG(bdb)
if Tf ~= atF then
atF = Tf
DB.Text = Tf
end
task.wait(1)
end
end)
end

function al:Destroy()
for atK = #vA, 1, -1 do
local Tg = vA[atK]
vA[atK] = nil
if Tg and Tg.Connected then
Tg:Disconnect()
end
end
if mb and mb.Parent then
mb:Destroy()
end
if fT and fT.Parent then
fT:Destroy()
end
end

return al
end

return asE
end)()
end,




[146] = function()
local blm, bln, blo = g(146)
return (function(...)
local Th = game:GetService('HttpService')
local Ti = {
MaxVideoSeconds = 30
}

local Tj = table.clone or function(atL)
local atM = {}
for atN = 1, #atL do
atM[atN] = atL[atN]
end
return atM
end

local function mg(bdc, atO)
local bdd, bde = string.byte(bdc, atO, atO + 1)
return (bdd or 0) + (bde or 0) * 256
end

local function mh(bdf, atP)
local bdg, bdh, bdi, atQ = string.byte(bdf, atP, atP + 3)
if not atQ then
return 0
end
return ((bdg * 256 + bdh) * 256 + bdi) * 256 + atQ
end

local function Tk(atR, atS)
local bdj = mh(atR, atS)
local bdk = mh(atR, atS + 4)
return bdj * 4294967296 + bdk
end

local function bdl(atT, DK, Tl)
if Tl ~= 4 and Tl ~= 8 then
return nil
end
if Tl == 4 then
local atU, atV, bdm, atW = string.byte(atT, DK, DK + 3)
if not atW then return nil end
local bdn = atU >= 128 and -1 or 1
local Tm = ((atU % 128) * 2) + math.floor(atV / 128)
local bdo = ((atV % 128) * 65536 + bdm * 256 + atW) / 8388608
if Tm == 0 then
return 0
elseif Tm == 255 then
return nil
end
return bdn * (1 + bdo) * (2 ^ (Tm - 127))
else
local atX, atY, bdp, bdq, bdr, bds, bdt, atZ = string.byte(atT, DK, DK + 7)
if not atZ then return nil end
local bdu = atX >= 128 and -1 or 1
local Tn = ((atX % 128) * 16) + math.floor(atY / 16)
local bdv = ((((((atY % 16) * 256 + bdp) * 256 + bdq) * 256 + bdr) * 256 + bds) * 256 + bdt) * 256 + atZ
if Tn == 0 then
return 0
elseif Tn == 2047 then
return nil
end
return bdu * (1 + bdv / 4503599627370496) * (2 ^ (Tn - 1023))
end
end

function Ti.InspectMp4Duration(aH)
if typeof(aH) ~= 'string' or #aH < 16 then
return nil
end
if string.sub(aH, 5, 8) == 'ftyp' then
local DL = #aH
local fg = 1
while fg + 8 <= DL do
local mi = mh(aH, fg)
local bdw = string.sub(aH, fg + 4, fg + 7)
local To = 8
if mi == 1 and fg + 16 <= DL then
mi = Tk(aH, fg + 8)
To = 16
elseif mi == 0 then
mi = DL - fg + 1
end
if mi < To then
break
end
local qc = math.min(DL, fg + mi - 1)
if bdw == 'moov' then
local fU = fg + To
while fU + 8 <= qc do
local qd = mh(aH, fU)
local bdx = string.sub(aH, fU + 4, fU + 7)
local Tp = 8
if qd == 1 and fU + 16 <= qc then
qd = Tk(aH, fU + 8)
Tp = 16
elseif qd == 0 then
qd = qc - fU + 1
end
if qd < Tp then
break
end
if bdx == 'mvhd' then
local jF = fU + Tp
if jF + 19 <= qc then
local aua = string.byte(aH, jF) or 0
local DM, DN = 0, 0
if aua == 0 and jF + 19 <= qc then
DM = mh(aH, jF + 12)
DN = mh(aH, jF + 16)
elseif aua == 1 and jF + 31 <= qc then
DM = mh(aH, jF + 20)
DN = Tk(aH, jF + 24)
end
if DM > 0 and DN >= 0 then
return DN / DM
end
end
end
fU = fU + qd
end
end
fg = fg + mi
end
elseif string.sub(aH, 1, 4) == '\26\69\223\163' then
local Tq = math.min(#aH, 65536)
local DO = string.find(aH, '\21\73\169\102', 1, true)
if DO and DO < Tq then
local aub = 1000000
local DP = string.find(aH, '\42\215\177', DO, true)
if DP and DP + 5 <= Tq then
local Tr = (string.byte(aH, DP + 3) or 0) % 128
if Tr >= 1 and Tr <= 8 then
local DQ = 0
for bdy = 1, Tr do
DQ = DQ * 256 + (string.byte(aH, DP + 3 + bdy) or 0)
end
if DQ > 0 then
aub = DQ
end
end
end
local DR = string.find(aH, '\68\137', DO, true)
if DR and DR + 6 <= Tq then
local Ts = string.byte(aH, DR + 2) or 0
local bdz = Ts >= 128 and (Ts - 128) or Ts
local Tt = bdl(aH, DR + 3, bdz)
if Tt and Tt > 0 then
return (Tt * aub) / 1000000000
end
end
end
end
return nil
end

local function bdA(auc, Tu, aud)
local qe = 2 ^ Tu
local DS = qe + 1
local fV = DS + 1
local fW = Tu + 1
local Tv = 2 ^ fW
local aue, auf, Tw = {}, {}, {}
local function bdB()
fV = DS + 1
fW = Tu + 1
Tv = 2 ^ fW
end
local DT = {}
local fh = 0
local vG, qf = 0, 0
local DU, bdC = 1, #auc
local function bdD()
while qf < fW do
if DU > bdC then
return DS
end
local bdE = string.byte(auc, DU)
DU = DU + 1
vG = vG + bdE * (2 ^ qf)
qf = qf + 8
end
local aug = 2 ^ fW
local bdF = vG % aug
vG = math.floor(vG / aug)
qf = qf - fW
return bdF
end

local es = -1
local Tx = {}
while fh < aud do
local qg = bdD()
if qg == qe then
bdB()
es = -1
elseif qg == DS then
break
elseif es == -1 then
local auh = qg
if auh < qe then
fh = fh + 1
DT[fh] = auh
es = qg
end
else
local jG = 0
local fX = qg
if fX == fV then
jG = jG + 1
Tx[jG] = es < qe and es or Tw[es]
fX = es
elseif fX > fV then
break
end
while fX >= qe and fX < 4096 do
jG = jG + 1
Tx[jG] = auf[fX]
fX = aue[fX]
if not fX or jG > 4096 then
break
end
end
local aui = fX
if fV < 4096 then
aue[fV] = es
auf[fV] = aui
Tw[fV] = es < qe and es or Tw[es]
fV = fV + 1
if fV == Tv and fW < 12 then
fW = fW + 1
Tv = 2 ^ fW
end
end
fh = fh + 1
DT[fh] = aui
for bdG = jG, 1, -1 do
fh = fh + 1
DT[fh] = Tx[bdG]
if fh >= aud then
break
end
end
es = qg
end
end
return DT
end

local function DV(auj, mj)
local bdH = #auj
while mj <= bdH do
local auk = string.byte(auj, mj) or 0
mj = mj + 1
if auk == 0 then
break
end
mj = mj + auk
end
return mj
end

function Ti.DecodeGifToAtlas(an, aul)
local qh = aul .. '_atlas.png'
local Ty = aul .. '_atlas.json'
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(qh) and isfile(Ty) then
local bdI, Tz = pcall(readfile, Ty)
if bdI and typeof(Tz) == 'string' and Tz ~= '' then
local bdJ, fY = pcall(Th.JSONDecode, Th, Tz)
if bdJ and typeof(fY) == 'table' and fY.cols and fY.rows and fY.cellW and fY.cellH and fY.count then
fY.kind = 'atlas'
fY.imagePath = qh
fY.bmpPath = qh
return fY
end
end
end
if typeof(an) ~= 'string' or #an < 14 then
return nil
end
local aum = string.sub(an, 1, 6)
if aum ~= 'GIF87a' and aum ~= 'GIF89a' then
return nil
end
local et = mg(an, 7)
local hC = mg(an, 9)
if et <= 0 or hC <= 0 or et > 2048 or hC > 2048 then
return nil
end
local aun = string.byte(an, 11) or 0
local bdK = string.byte(an, 12) or 0
local M = 14
local vH = nil
if aun >= 128 then
local auo = 2 ^ ((aun % 8) + 1)
vH = {}
for TA = 0, auo - 1 do
local bdL, bdM, bdN = string.byte(an, M + TA * 3, M + TA * 3 + 2)
vH[TA] = {bdL or 0, bdM or 0, bdN or 0}
end
M = M + auo * 3
end


local qi = 0
local bI = M
local qj = #an
while bI <= qj do
local TB = string.byte(an, bI)
bI = bI + 1
if TB == 59 then
break
elseif TB == 33 then
bI = bI + 1
bI = DV(an, bI)
elseif TB == 44 then
if bI + 9 > qj then break end
local aup = string.byte(an, bI + 8) or 0
bI = bI + 9
if aup >= 128 then
bI = bI + (2 ^ ((aup % 8) + 1)) * 3
end
bI = bI + 1
bI = DV(an, bI)
qi = qi + 1
else
break
end
end
if qi == 0 then
return nil
end

local auq = 28
local bdO = math.max(1, qi / auq)
local TC = {}
local aur = 0
for bdP = 0, math.min(qi, auq) - 1 do
aur = math.min(qi, math.floor(bdP * bdO) + 1)
TC[aur] = true
end
local DW = 0
for _, _ in next, TC do
DW = DW + 1
end
local qk = math.max(1, math.ceil(math.sqrt(DW)))
local TD = math.max(1, math.ceil(DW / qk))
local aus = math.min((1024 / qk) / et, (1024 / TD) / hC, 1)
local jH = math.max(16, math.floor((et * aus) / 2) * 2)
local ql = math.max(16, math.floor((hC * aus) / 2) * 2)
local bdQ = qk * jH
local aut = TD * ql


local bdR = et * hC
local qm = (vH and vH[bdK]) or {12, 16, 26}
local qn, qo, qp = {}, {}, {}
for TE = 1, bdR do
qn[TE] = qm[1]
qo[TE] = qm[2]
qp[TE] = qm[3]
end

local auu, auv, auw, DX = {}, {}, {}, {}
local DY, TF, vI = 8, nil, 0
local DZ = 0
local fi = 0

while M <= qj do
local TG = string.byte(an, M)
M = M + 1
if TG == 59 then
break
elseif TG == 33 then
local bdS = string.byte(an, M) or 0
M = M + 1
if bdS == 249 then
local aux = string.byte(an, M) or 0
M = M + 1
if aux >= 4 and M + 3 <= qj then
local auy = string.byte(an, M) or 0
vI = math.floor(auy / 4) % 8
TF = (auy % 2 == 1) and (string.byte(an, M + 3) or 0) or nil
local auz = mg(an, M + 1)
DY = auz >= 2 and auz or 8
end
M = M + aux
M = DV(an, M)
else
M = DV(an, M)
end
elseif TG == 44 then
if M + 9 > qj then break end
local TH = mg(an, M)
local TI = mg(an, M + 2)
local Ea = mg(an, M + 4)
local Eb = mg(an, M + 6)
local TJ = string.byte(an, M + 8) or 0
M = M + 9
local Ec = vH
if TJ >= 128 then
local auA = 2 ^ ((TJ % 8) + 1)
Ec = {}
for TK = 0, auA - 1 do
local bdT, bdU, bdV = string.byte(an, M + TK * 3, M + TK * 3 + 2)
Ec[TK] = {bdT or 0, bdU or 0, bdV or 0}
end
M = M + auA * 3
end
local bdW = string.byte(an, M) or 8
M = M + 1
local TL = {}
while M <= qj do
local TM = string.byte(an, M) or 0
M = M + 1
if TM == 0 then break end
TL[#TL + 1] = string.sub(an, M, M + TM - 1)
M = M + TM
end

DZ = DZ + 1
local TN, auB, auC
if vI == 3 then
TN, auB, auC = Tj(qn), Tj(qo), Tj(qp)
end

local bdX = bdA(table.concat(TL), bdW, Ea * Eb)
local bdY = (math.floor(TJ / 64) % 2) == 1
local Ed
if bdY then
Ed = {}
local TO = 0
local bdZ = {0, 4, 2, 1}
local bea = {8, 8, 4, 2}
for auD = 1, 4 do
local Ee = bdZ[auD]
while Ee < Eb do
TO = TO + 1
Ed[TO] = Ee
Ee = Ee + bea[auD]
end
end
end

for TP = 0, Eb - 1 do
local TQ = TI + (Ed and Ed[TP + 1] or TP)
if TQ >= 0 and TQ < hC then
local beb = TP * Ea
local bec = TQ * et
for auE = 0, Ea - 1 do
local TR = bdX[beb + auE + 1]
if TR ~= nil and TR ~= TF then
local TS = TH + auE
if TS >= 0 and TS < et then
local Ef = Ec and Ec[TR]
if Ef then
local TT = bec + TS + 1
qn[TT] = Ef[1]
qo[TT] = Ef[2]
qp[TT] = Ef[3]
end
end
end
end
end
end

if TC[DZ] then
fi = fi + 1
local auF, auG, auH = {}, {}, {}
for auI = 0, ql - 1 do
local bed = math.min(hC - 1, math.floor((auI + 0.5) * hC / ql))
local bee = bed * et
local bef = auI * jH
for auJ = 0, jH - 1 do
local beg = math.min(et - 1, math.floor((auJ + 0.5) * et / jH))
local TU = bee + beg + 1
local TV = bef + auJ + 1
auF[TV] = qn[TU]
auG[TV] = qo[TU]
auH[TV] = qp[TU]
end
end
auu[fi] = auF
auv[fi] = auG
auw[fi] = auH
DX[fi] = DY / 100
elseif fi > 0 then
DX[fi] = (DX[fi] or 0.08) + (DY / 100)
end

if vI == 2 then
for beh = TI, math.min(hC - 1, TI + Eb - 1) do
local bei = beh * et
for bej = TH, math.min(et - 1, TH + Ea - 1) do
local TW = bei + bej + 1
qn[TW] = qm[1]
qo[TW] = qm[2]
qp[TW] = qm[3]
end
end
elseif vI == 3 and TN then
qn, qo, qp = TN, auB, auC
end

DY, TF, vI = 8, nil, 0
if task and task.wait and (DZ % 8 == 0) then
task.wait()
end
else
break
end
end

if fi == 0 then
return nil
end


local function vJ(Eg)
local bek = Eg % 256
local bel = math.floor(Eg / 256) % 256
local bem = math.floor(Eg / 65536) % 256
local ben = math.floor(Eg / 16777216) % 256
return string.char(ben, bem, bel, bek)
end
local auK = {}
for auL = 0, 255 do
local qq = auL
for _ = 1, 8 do
if bit32.band(qq, 1) == 1 then
qq = bit32.bxor(bit32.rshift(qq, 1), 0xEDB88320)
else
qq = bit32.rshift(qq, 1)
end
end
auK[auL] = qq
end
local function beo(auM)
local Eh = 0xFFFFFFFF
for bep = 1, #auM do
local beq = string.byte(auM, bep)
Eh = bit32.bxor(bit32.rshift(Eh, 8), auK[bit32.band(bit32.bxor(Eh, beq), 0xFF)])
end
return bit32.bxor(Eh, 0xFFFFFFFF)
end
local function TX(ber, auN)
local auO = ber .. auN
return vJ(#auN) .. auO .. vJ(beo(auO))
end

local auP = {}
local Ei = {}
local bes = string.rep('\0', jH * 3)
for TY = 0, aut - 1 do
local auQ = math.floor(TY / ql)
local bet = TY - (auQ * ql)
local beu = bet * jH
local mk = 1
Ei[1] = '\0'
for bev = 0, qk - 1 do
local TZ = auQ * qk + bev + 1
local auR = auu[TZ]
local bew = auv[TZ]
local bex = auw[TZ]
if auR then
for bey = 1, jH do
local Ua = beu + bey
mk = mk + 1
Ei[mk] = string.char(auR[Ua] or 0, bew[Ua] or 0, bex[Ua] or 0)
end
else
mk = mk + 1
Ei[mk] = bes
end
end
auP[TY + 1] = table.concat(Ei, '', 1, mk)
end
local Ub = table.concat(auP)


local vK = #Ub
local ml = {'\120\1'}
local mm = 1
while mm <= vK do
local qr = math.min(65535, vK - mm + 1)
local bez = (mm + qr - 1) >= vK
local auS = 65535 - qr
ml[#ml + 1] = string.char(
bez and 1 or 0,
qr % 256, math.floor(qr / 256),
auS % 256, math.floor(auS / 256)
)
ml[#ml + 1] = string.sub(Ub, mm, mm + qr - 1)
mm = mm + qr
end
local qs, vL = 1, 0
local Ej = 1
while Ej <= vK do
local auT = math.min(vK, Ej + 2047)
for beA = Ej, auT do
qs = qs + string.byte(Ub, beA)
vL = vL + qs
end
qs = qs % 65521
vL = vL % 65521
Ej = auT + 1
end
ml[#ml + 1] = vJ(vL * 65536 + qs)

local beB = vJ(bdQ) .. vJ(aut) .. '\8\2\0\0\0'
local beC = '\137PNG\13\10\26\10'
.. TX('IHDR', beB)
.. TX('IDAT', table.concat(ml))
.. TX('IEND', '')

local vM = {
cols = qk,
rows = TD,
cellW = jH,
cellH = ql,
count = fi,
delays = DX
}
if typeof(writefile) == 'function' then
pcall(writefile, qh, beC)
pcall(writefile, Ty, Th:JSONEncode(vM))
end
vM.kind = 'atlas'
vM.imagePath = qh
vM.bmpPath = qh
return vM
end

return Ti
end)()
end,




[147] = function()
local blp, beD, hD = g(147)
return (function(...)
local hE = beD.Parent.Parent
local cV = hD(hE.Modules.Creator)
local Ek = hD(hE.Modules.Layout)
local mn = hD(hE.Modules.Icons)
local beE = hD(hE.Modules.Acrylic)
local Uc = hD(hE.Themes)
local auU = hD(hE.Packages.Signal)
local auV = hD(hE.Components.Element)
local beF = hD(hE.Components.Textbox)
local Ud = hD(hE.Components.Button)
local K = cV.New

local beG = game:GetService('Players')
local jI = game:GetService('RunService')
local Ue = game:GetService('GuiService')
local El = game:GetService('TweenService')
local Em = game:GetService('UserInputService')
local En = game:GetService('Workspace')

local vN = {}
local qt = nil





local fZ = 1187
local Uf = 1326
local Eo = 1055
local auW = 8
local auX = Eo / fZ
local beH = (370 + 720) / fZ

local ga = {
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

local function mo()
local beI, beJ = pcall(function() return Ue.ReducedMotionEnabled end)
return beI and beJ == true
end

local function auY(beK, beL)
local Ep = beK - beL
if Ep <= 0 or Ep >= 0.28 then return 0 end
local Ug = math.min(Ep / 0.082, (0.28 - Ep) / 0.164, 1)
return Ug * Ug * (3 - 2 * Ug)
end

local function beM(Uh, Ui, jJ)
jJ = typeof(jJ) == 'table' and jJ or {}
if typeof(Ui) ~= 'string' or Ui == '' then return nil end
local dE = jJ.Width or 164
local auZ = jJ.Position or UDim2.fromOffset(0, 0)
local vO = jJ.BackZIndex or 1
local Uj = jJ.FrontZIndex or 6
local qu = 2
local gb = math.floor(dE * Eo / fZ + 0.5)
local mp = math.floor(dE * Uf / fZ + 0.5)

local function Eq(beN, beO, beP, beQ, beR, beS)
local hF = Instance.new('Frame')
hF.Name = beN
hF.BackgroundTransparency = 1
hF.BorderSizePixel = 0
hF.Position = beP
hF.Size = beQ
hF.ZIndex = beR
hF.ClipsDescendants = beS
hF.Parent = beO
return hF
end
local function Er(beT, beU, Es)
local gc = Instance.new('ImageLabel')
gc.Name = 'CharacterSprite'
gc.BackgroundTransparency = 1
gc.BorderSizePixel = 0
gc.AnchorPoint = Vector2.new(0.5, 0.5)
gc.ZIndex = beU
gc.Image = Ui
gc.ImageRectOffset = Vector2.new(Es.PX, Es.PY)
gc.ImageRectSize = Vector2.new(Es.PW, Es.PH)
gc.Parent = beT
return gc
end

local vP = Eq('CharacterBehindCard', Uh, auZ, UDim2.fromOffset(dE, mp), vO, false)
local vQ = Eq('CharacterInFrontOfCard', Uh, auZ, UDim2.fromOffset(dE, mp), Uj, false)
local vR = Eq('AboveCardEdge', vP, UDim2.fromOffset(0, 0), UDim2.fromOffset(dE, gb + 1), vO, true)
local Uk = Eq('BelowCardEdge', vQ, UDim2.fromOffset(0, gb - qu), UDim2.fromOffset(dE, mp - gb + qu), Uj, true)

local function beV(beW)
dE = math.max(1, beW)
gb = math.floor(dE * Eo / fZ + 0.5)
mp = math.floor(dE * Uf / fZ + 0.5)
local ava = UDim2.fromOffset(dE, mp)
vP.Size = ava
vQ.Size = ava
vR.Position = UDim2.fromOffset(0, 0)
vR.Size = UDim2.fromOffset(dE, gb + 1)
Uk.Position = UDim2.fromOffset(0, gb - qu)
Uk.Size = UDim2.fromOffset(dE, mp - gb + qu)
end

local avb = Er(vR, vO, ga.Base)
local Ul = table.create(#ga.Hair)
for beX, beY in ipairs(ga.Hair) do
Ul[beX] = Er(vR, vO + 1, beY)
end
local Et = Er(vR, vO + 2, ga.Eyes)
local avc = Er(Uk, Uj, ga.Front)

local vS, avd, qv = 0, jJ.Playing ~= false, false
local Eu, Um, Un

local function Ev(Uo, jK, beZ, bfa, ave, avf, Up, bfb, avg)
local avh = (jK.U + jK.W / 2) * ave
local avi = (jK.V + jK.H / 2) * avf
local avj, avk = math.cos(Up), math.sin(Up)
local bfc = jK.X + beZ + avh * avj - avi * avk
local bfd = jK.Y + bfa + avh * avk + avi * avj
Uo.Position = UDim2.fromScale(bfc / fZ, (bfd - bfb) / avg)
Uo.Size = UDim2.fromScale(jK.W * ave / fZ, jK.H * avf / avg)
Uo.Rotation = math.deg(Up)
end

local function Uq(Ur, vT)
local mq = Ur * math.pi * 2 / auW
local Ew = vT and 0 or 3.3 * math.sin(mq) + 1.4 * math.sin(2 * mq + 0.23)
local Ex = vT and 0 or 2.6 * math.sin(2 * mq - 0.25)
local Us = fZ / dE
local Ut = (gb + 1) * Us
local bfe = (gb - qu) * Us
local bff = (mp - gb + qu) * Us
Ev(avb, ga.Base, Ew, Ex, 1, 1, 0, 0, Ut)
for bfg, qw in ipairs(ga.Hair) do
local avl = vT and 0 or 0.72 * math.sin(2 * mq + qw.Phase)
+ 0.28 * math.sin(3 * mq + 1.31 * qw.Phase + 0.3)
Ev(Ul[bfg], qw, Ew, Ex, 1 + qw.Bow * avl, 1, qw.Angle + math.rad(qw.Swing * avl), 0, Ut)
end
Ev(Et, ga.Eyes, Ew, Ex, 1, 1, 0, 0, Ut)
local avm = vT and 0 or math.max(auY(Ur, 1.98), auY(Ur, 5.49))
Et.Visible = avm > 0
Et.ImageTransparency = 1 - avm

local avn = vT and 1 or 1 + 0.029 * math.sin(2 * mq - 0.79) + 0.005 * math.sin(4 * mq - 1.1)
local bfh = (ga.Front.Y - Eo) * (avn - 1)
Ev(avc, ga.Front, Ew, Ex + bfh, 1, avn, 0, bfe, bff)
end

local function avo()
if Eu then Eu:Disconnect(); Eu = nil end
end
local avp = jI.PreRender or jI.RenderStepped or jI.Heartbeat

local function Uu()
avo()
if qv then return end
local avq = mo()
Uq(vS, avq)
if avd and not avq and avp then
Eu = avp:Connect(function(bfi)
vS = (vS + math.clamp(bfi or 0, 0, 0.1)) % auW
Uq(vS, false)
end)
end
end

local mr = {Back = vP, Front = vQ}
function mr:SetPlaying(bfj) avd = bfj == true; Uu() end
function mr:SetPosition(avr)
if not qv then vP.Position = avr; vQ.Position = avr end
end
function mr:SetWidth(Uv)
if not qv and typeof(Uv) == 'number' and Uv > 0 then
beV(Uv)
Uq(vS, mo())
end
end
function mr:SetAtlas(qx)
if qv or typeof(qx) ~= 'string' or qx == '' then return end
avb.Image = qx; Et.Image = qx; avc.Image = qx
for _, bfk in ipairs(Ul) do bfk.Image = qx end
end
function mr:Destroy()
if qv then return end
qv = true
avo()
if Um then Um:Disconnect() end
if Un then Un:Disconnect() end
pcall(function() vP:Destroy() end)
pcall(function() vQ:Destroy() end)
end

pcall(function() Um = Ue:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(Uu) end)
Un = Uh.Destroying:Connect(function() mr:Destroy() end)
Uu()
return mr
end




local bfl = {
success = Color3.fromRGB(58, 206, 134),
warning = Color3.fromRGB(245, 185, 76),
loading = Color3.fromRGB(245, 185, 76),
error = Color3.fromRGB(240, 88, 108)
}
local avs = {
idle = 'shield',
loading = 'refresh-cw',
success = 'check-circle-2',
warning = 'alert-triangle',
error = 'circle-x'
}

local function avt(avu)
local bfm = (avu and avu.Theme) or 'Dark'
local avv = Uc[bfm] or Uc.Dark
return (avv and avv.Accent) or Color3.fromRGB(82, 201, 255)
end

local function vU(avw)
if typeof(avw) ~= 'string' then return '' end
return (avw:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function bfn(avx)
if typeof(makefolder) ~= 'function' or typeof(avx) ~= 'string' then return end
local qy = {}
for bfo in avx:gmatch('[^/\\]+') do qy[#qy + 1] = bfo end
if #qy <= 1 then return end
local vV = ''
for avy = 1, #qy - 1 do
vV = vV == '' and qy[avy] or (vV .. '/' .. qy[avy])
if typeof(isfolder) ~= 'function' or not isfolder(vV) then pcall(makefolder, vV) end
end
end



local qz, vW, bfp = 24, 30, 60
local avz = {folder = 'frames60', w = 156, h = 176, edge = 137, pad = 0}
local blq = {folder = 'portrait60', w = 164, h = 185, edge = 144, pad = 2}
local function Uw(bfq, avA)
return math.floor(bfq * avA.h / avA.w + 0.5)
end

local function avB(vX)
local avC = vX.CharacterAsset or vX.CharacterImage or vX.CharacterId
return vX.Character60FPS ~= false and not vX.CharacterUrl and (not avC or avC == '')
end

local function avD(avE, avF)
if not avB(avE) then return nil end
local avG = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not avG or typeof(isfile) ~= 'function' then return nil end
local Ux = avE.WindowPortrait and {folder='midnight60', w=156,h=176,edge=150,pad=0} or avz
local function avH() return avF.IsClosed or avF.Character end
if not bK.series(Ux.folder, 4, avH) then return nil end
local avI = {}
for Uy = 1, qz do
if avH() then return nil end
local bfr = bK.path('key_character/' .. Ux.folder .. string.format('/%02d.png', Uy))
local bfs, Uz = pcall(avG, bfr)
if not bfs or typeof(Uz) ~= 'string' or Uz == '' then return nil end
avI[Uy] = Uz
if Uy % 4 == 0 then task.wait() end
end
return avI, Ux
end

local function avJ(vY, avK, dF, bft, avL, bfu)
local qA = K('Frame', {
Name = 'Portrait60', BackgroundTransparency = 1, Active = false,
ClipsDescendants = true, ZIndex = 6, Parent = vY
})
local hG = {Front = qA, IsPortrait60 = true, Renderer = 'Viewport'}
local Ey, avM = {}, {}
local avN, avO = dF.w + 2 * dF.pad, dF.h + 2 * dF.pad
for Ez = 0, vW - 1 do
local avP, avQ = Ez % 6, math.floor(Ez / 6)
Ey[Ez] = Vector2.new(-avP * avN - dF.pad, -avQ * avO - dF.pad)
avM[Ez] = UDim2.fromScale(-avP, -avQ)
end

local hH, EA, EB, EC = false, 0, -1, 0
local ED, UA, avR, vZ
local eu, wa, UB
local jL, UC, EE = {}, {}, {}
local EF, qB
local function wb()
if wa then wa:Destroy(); wa = nil end
if eu then eu:Destroy(); eu = nil end
for _, bfv in pairs(jL) do bfv:Destroy() end
table.clear(jL)
qB, EB = nil, -1
hG.Renderer = 'Viewport'
end


if bft ~= 'Viewport' and Content then
local bfw = pcall(function()
UB = game:GetService('AssetService')
eu = UB:CreateEditableImage({Size = Vector2.new(dF.w, dF.h)})
if not eu then return end
wa = K('ImageLabel', {
Name = 'PortraitCanvas', BackgroundTransparency = 1, Active = false, Selectable = false,
Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = qA
})
wa.ImageContent = Content.fromObject(eu)
hG.Renderer = 'Canvas'
end)
if not bfw then wb() end
end



local function bfx(wc)
if EE[wc] then return EE[wc] end
local wd = K('ImageLabel', {
Name = 'PortraitPage' .. wc, Size = UDim2.fromScale(6, 5),
BackgroundTransparency = 1, Active = false, Selectable = false,
ScaleType = Enum.ScaleType.Stretch, Image = avK[wc],
ImageTransparency = 1, ZIndex = 6, Parent = qA
})
if dF.pad > 0 then
wd.Size = UDim2.fromScale(1, 1)
wd.ImageRectSize = Vector2.new(dF.w, dF.h)
end
EE[wc] = wd
task.defer(function()
if not hH then pcall(function() game:GetService('ContentProvider'):PreloadAsync({wd}) end) end
end)
return wd
end

local function bfy(jM)
if hH then return end
if not eu then bfx(jM); return end
if jL[jM] or UC[jM] then return end
UC[jM] = true
local bfz, hI = pcall(function()
return UB:CreateEditableImageAsync(Content.fromUri(avK[jM]))
end)
UC[jM] = nil
if not bfz then hI = nil end
if hH or not eu or not qB or (jM - qB) % qz > 2 then
if hI then hI:Destroy() end
return
end
if not hI or hI.Size.X ~= avN * 6 or hI.Size.Y ~= avO * 5 then
if hI then hI:Destroy() end
wb()
task.defer(vZ)
return
end
jL[jM] = hI
end

local function avS(EG)
qB = EG
task.defer(function()
if hH or qB ~= EG then return end
for avT, bfA in pairs(jL) do
if (avT - EG) % qz > 2 then
bfA:Destroy()
jL[avT] = nil
end
end
for bfB = 0, 2 do
task.spawn(bfy, (EG - 1 + bfB) % qz + 1)
end
end)
end

local function avU(EH)
if EH == EB then return true end
local we, EI = math.floor(EH / vW) + 1, EH % vW
if qB ~= we then avS(we) end
if eu then
if not jL[we] then return false end
if not pcall(eu.DrawImage, eu, Ey[EI], jL[we], Enum.ImageCombineType.Overwrite) then
wb()
return false
end
else
local ms = EE[we]
if not ms or not ms.IsLoaded then return false end
if dF.pad == 0 then
ms.Position = avM[EI]
else
ms.ImageRectOffset = Vector2.new(-Ey[EI].X, -Ey[EI].Y)
end
if EF ~= ms then
ms.ImageTransparency = 0
if EF then EF.ImageTransparency = 1 end
EF = ms
end
end
EB = EH
return true
end

local function avV(bfC)

return math.floor(bfC + 0.5 + 1e-6) % (qz * vW)
end
local EJ = false
local function EK()
if ED then ED:Disconnect(); ED = nil end
end
local function bfD(avW)
if hH or not vY.Visible or not vY.Parent or vY.Parent.Enabled == false then return end


local bfE = (EJ and EB >= 0) and math.clamp(avW, 0, 0.1) * bfp or 0
local avX = (EA + bfE) % (qz * vW)
local bfF = avV(avX)
if avU(bfF) then
EA, EC = avX, 0
if not EJ then EK() end
else
EC += avW
if EC >= 3 then
if eu then
wb()
EC = 0
else
EK()
task.defer(function() if not hH then bfu(hG) end end)
end
end
end
end
vZ = function()
EK()
if hH then return end
local avY = mo()
EJ = avL and not avY
if avY then EA = 0 end
if not EJ and avU(avV(EA)) then return end
local bfG = jI.PreRender or jI.RenderStepped or jI.Heartbeat
ED = bfG:Connect(bfD)
end
function hG:SetWidth(avZ) qA.Size = UDim2.fromOffset(avZ, Uw(avZ, dF)) end
function hG:SetPosition(bfH) qA.Position = bfH end
function hG:SetPlaying(bfI) avL = bfI == true; vZ() end
function hG:Destroy()
if hH then return end
hH = true
EK()
if UA then UA:Disconnect() end
avR:Disconnect()
wb()
qA:Destroy()
end
avR = vY.Destroying:Connect(function() hG:Destroy() end)
pcall(function() UA = Ue:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(vZ) end)
avS(1)
vZ()
return hG
end

function vN.AttachPortrait(mt, awa)
local dG = mt.Root
local wf = {IsClosed = false}
local EL, gd = {}, nil
local function hJ(bfJ, bfK)
EL[#EL+1] = bfJ:Connect(bfK)
end
local function UD()
if wf.IsClosed then return end
wf.IsClosed = true
for _, bfL in ipairs(EL) do bfL:Disconnect() end
table.clear(EL)
if mt.Portrait then mt.Portrait:Destroy(); mt.Portrait = nil end
end
hJ(dG.Destroying, UD)
task.spawn(function()
local awb, EM = avD({WindowPortrait=true}, wf)
if wf.IsClosed then return end
if not awb or not dG.Parent then UD(); return end
local mu = avJ(dG, awb, EM, awa.CharacterRenderer, true, function()
UD()
if dG.Parent then mt:SetPortraitMargin(0) end
end)
mt.Portrait = mu
mu.Front.ZIndex = 10
local UE = K('TextButton', {
Name = 'DragPortrait', Text = '', BackgroundTransparency = 1, AutoButtonColor = false,
Active = true, Selectable = true, ZIndex = 12, Parent = mu.Front
})
local qC, qD, EN, awc, awd = 0, 0, 0, 0, 0
local function EO()
local bfM = math.max(0,dG.AbsoluteSize.X - qD - 16)
mu:SetPosition(UDim2.fromOffset(8 + math.floor(qC * bfM + 0.5),-EN))
end
local function UF()
if wf.IsClosed then return end
local wg = dG.Parent.AbsoluteSize
if wg.X <= 0 or wg.Y <= 0 then wg = Ek.GetViewportSize() end
qD = math.clamp(math.floor(math.min(tonumber(awa.PortraitWidth) or 124,
wg.Y * 0.184, wg.X * 0.29)), 56, 156)
EN = math.floor(Uw(qD,EM) * EM.edge / EM.h)
mu:SetWidth(qD)
UE.Size = UDim2.fromOffset(qD,EN)
mt:SetPortraitMargin(EN + 6)
EO()
end
hJ(UE.InputBegan,function(EP)
if gd then return end
if EP.UserInputType == Enum.UserInputType.Touch or EP.UserInputType == Enum.UserInputType.MouseButton1 then
gd, awc, awd = EP, EP.Position.X, qC
end
end)
hJ(Em.InputChanged,function(UG)
if not gd then return end
if UG ~= gd and not (gd.UserInputType == Enum.UserInputType.MouseButton1 and UG.UserInputType == Enum.UserInputType.MouseMovement) then return end
qC = math.clamp(awd + (UG.Position.X - awc) / math.max(1,dG.AbsoluteSize.X - qD - 16), 0, 1)
EO()
end)
hJ(Em.InputEnded,function(UH)
if gd and (UH == gd or (UH.UserInputType == Enum.UserInputType.MouseButton1 and gd.UserInputType == UH.UserInputType)) then gd = nil end
end)
hJ(UE.Activated,function(UI)
if UI and (UI.KeyCode == Enum.KeyCode.ButtonA or UI.KeyCode == Enum.KeyCode.Return) then
qC = qC < 0.35 and 0.5 or (qC < 0.65 and 1 or 0)
EO()
end
end)
hJ(dG:GetPropertyChangedSignal('AbsoluteSize'),EO)
hJ(dG:GetPropertyChangedSignal('Visible'),function()
if not dG.Visible then gd = nil end
mu:SetPlaying(dG.Visible)
end)
hJ(dG.Parent:GetPropertyChangedSignal('AbsoluteSize'),UF)
if En.CurrentCamera then hJ(En.CurrentCamera:GetPropertyChangedSignal('ViewportSize'),UF) end
UF()
mu:SetPlaying(dG.Visible)
end)
end


local function bfN(UJ, UK)
local EQ = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
local wh = UJ.CharacterAsset or UJ.CharacterImage or UJ.CharacterId

if typeof(wh) == 'number' or (typeof(wh) == 'string' and wh ~= '') then
local awe = cV.NormalizeRobloxAsset and cV.NormalizeRobloxAsset(tostring(wh))
if awe then UK(awe); return end
local awf = tostring(wh)
if EQ and typeof(isfile) == 'function' then
local bfO, bfP = pcall(isfile, awf)
if bfO and bfP then
local bfQ, UL = pcall(EQ, awf)
if bfQ and typeof(UL) == 'string' and UL ~= '' then UK(UL); return end
end
end
end

if EQ and typeof(isfile) == 'function' then
if bK.fetch('atlas') then
local bfR, UM = pcall(EQ, bK.path('key_character/CharacterAtlas.png'))
if bfR and typeof(UM) == 'string' and UM ~= '' then UK(UM) end
end
end
end


local function UN(mv, bfS, UO)
mv.Title.Visible = false
local awg = K('Frame', {
Name = 'BtnInner',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, -14, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
Parent = mv.Frame
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, 6),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local awh = K('ImageLabel', {
Name = 'BtnIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'},
Parent = awg
})
if typeof(UO) == 'string' and UO ~= '' then
mn:SetIcon(awh, UO)
end
local bfT = K('TextLabel', {
Name = 'BtnLabel',
LayoutOrder = 2,
Text = bfS or '',
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = Ek.IsMobile and 12 or 13,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = awg
})
mv.Icon = awh
mv.Label = bfT
mv.Frame.AutoButtonColor = false
mv.Frame.Selectable = true
return mv
end






function vN.New(bJ, u)
u = typeof(u) == 'table' and u or {}
if qt and qt.Destroy then
pcall(function() qt:Destroy() end)
end
if typeof(u.Theme) == 'string' and Uc[u.Theme] and bJ and bJ.SetTheme then
pcall(bJ.SetTheme, bJ, u.Theme, true)
end
if typeof(u.Language) == 'string' and u.Language ~= '' and bJ and bJ.SetLanguage then
pcall(bJ.SetLanguage, bJ, u.Language)
end

local ER = beG.LocalPlayer
local ES = u.Parent or (bJ and bJ.UIContainer)
if not ES then
local bfU, awi = pcall(function() return (gethui or get_hidden_ui)() end)
if bfU and awi then
ES = awi
else
local bfV, bfW = pcall(function() return game:GetService('CoreGui') end)
ES = (bfV and bfW) or (ER and ER:FindFirstChildOfClass('PlayerGui')) or (ER and ER:WaitForChild('PlayerGui', 5))
end
end

local qE = u.Character ~= false and u.ShowCharacter ~= false
local awj = (typeof(u.CharacterSide) == 'string' and u.CharacterSide:lower() == 'right') and 'Right' or 'Left'
local UP = u.AllowClose ~= false
local awk = u.SaveKey ~= false
local ET = (typeof(u.SaveFile) == 'string' and u.SaveFile ~= '') and u.SaveFile or 'Rez/saved_key.txt'
local bfX = u.AutoVerifySaved ~= false
local bfY = u.AutoCloseOnSuccess ~= false
local bfZ = math.clamp(tonumber(u.SuccessDelay) or 0.55, 0, 3)

local function U(bga) return cV.Translate(bga) end
local awl = typeof(u.Title) == 'string' and u.Title ~= '' and u.Title or nil
local awm = typeof(u.SubTitle) == 'string' and u.SubTitle ~= '' and u.SubTitle or nil
local awn = typeof(u.Description) == 'string' and u.Description ~= '' and u.Description or nil
local awo = typeof(u.Placeholder) == 'string' and u.Placeholder ~= '' and u.Placeholder or nil
local awp = typeof(u.GuideTitle) == 'string' and u.GuideTitle ~= '' and u.GuideTitle or nil

local awq = u.Instructions ~= false and u.Guide ~= false
local mw = nil
local hK = u.Instructions or u.Guide
if typeof(hK) == 'table' and #hK > 0 then
mw = {}
for UQ = 1, math.min(#hK, 4) do
if typeof(hK[UQ]) == 'string' and hK[UQ] ~= '' then
mw[#mw + 1] = hK[UQ]
end
end
elseif typeof(hK) == 'string' and hK ~= '' then
mw = {hK}
end

local function awr()
if mw then
local aws = {}
for awt, bgb in ipairs(mw) do
aws[awt] = tostring(awt) .. '. ' .. bgb
end
return table.concat(aws, '\n')
end
return '1. ' .. U('KeyGuideStep1') .. '\n2. ' .. U('KeyGuideStep2') .. '\n3. ' .. U('KeyGuideStep3')
end

local cW = {}
if typeof(u.Links) == 'table' and #u.Links > 0 then
for bgc = 1, math.min(#u.Links, 3) do
local ge = u.Links[bgc]
if typeof(ge) == 'table' and typeof(ge.Url) == 'string' and ge.Url ~= '' then
cW[#cW + 1] = {
Title = (typeof(ge.Title) == 'string' and ge.Title ~= '') and ge.Title or U('KeyGetLinkBtn'),
Url = ge.Url,
Icon = (typeof(ge.Icon) == 'string' and ge.Icon ~= '') and ge.Icon or 'copy'
}
end
end
else
local EU = (typeof(u.DiscordLink) == 'string' and u.DiscordLink ~= '')
and u.DiscordLink
or (u.DiscordLink ~= false and 'https://discord.gg/rezhub' or nil)
local EV = u.KeyLink or u.GetKeyUrl
if EV ~= false then
local awu = (typeof(EV) == 'string' and EV ~= '') and EV or EU
if awu then
cW[#cW + 1] = {LocaleKey = 'KeyGetLinkBtn', Url = awu, Icon = 'copy'}
end
end
if EU and (#cW == 0 or cW[1].Url ~= EU or u.DiscordLink ~= nil) then
cW[#cW + 1] = {LocaleKey = 'KeyDiscordBtn', Url = EU, Icon = 'discord'}
end
end

local EW = {}
local function bk(UR) if UR then EW[#EW + 1] = UR end; return UR end

local mx = K('ScreenGui', {
Name = tostring(u.Name or 'RezHub_KeyWindow'),
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = math.clamp(tonumber(u.DisplayOrder) or 920, 1, 99999),
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
pcall(function() mx.ScreenInsets = Enum.ScreenInsets.None end)

local EX = K('Frame', {
Name = 'Scrim',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(6, 9, 14),
BackgroundTransparency = 1,
ZIndex = 1,
Active = true,
Parent = mx
})


local cz = K('Frame', {
Name = 'KeyWindowHost',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ClipsDescendants = false,
ZIndex = 2,
Parent = mx
})
local EY = K('UIScale', {Name = 'OpenScale', Scale = 1, Parent = cz})



local hL = beE.AcrylicPaint()
hL.Frame.ZIndex = 1
local EZ = nil
for _, qF in ipairs(hL.Frame:GetChildren()) do
if qF.ClassName == 'ImageLabel' and qF.Image == 'rbxassetid://8992230677' then
qF.Name = 'CardDropShadow'
qF.ZIndex = 0
qF.Parent = cz
EZ = qF
break
end
end

local qG = K('Frame', {
Name = 'KeyCard',
ZIndex = 4,
BackgroundTransparency = 1,
ClipsDescendants = false,
Parent = cz
}, {hL.Frame})


local my = Ek.TitleBar
local Fa = K('Frame', {
Name = 'HeaderBar',
Size = UDim2.new(1, 0, 0, my.Height),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 1,
Active = true,
ZIndex = 4,
Parent = qG
}, {
K('Frame', {
Name = 'HeaderDivider',
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})

local Fb = K('Frame', {
Name = 'TitleHolder',
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = Fa
}, {
K('UIListLayout', {
Padding = UDim.new(0, 7),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local US = K('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
Image = '',
Visible = false,
Parent = Fb
}, {K('UICorner', {CornerRadius = UDim.new(0, 5)})})
if cV.EnsureDefaultLogoAsset then
task.spawn(function()
local bgd, UT = pcall(cV.EnsureDefaultLogoAsset)
if bgd and typeof(UT) == 'string' and UT ~= '' and US.Parent then
US.Image = UT
US.Visible = true
end
end)
end
local awv = K('Frame', {
Name = 'TitleTextWrap',
LayoutOrder = 1,
BackgroundTransparency = 1,
Size = UDim2.new(1, -30, 1, 0),
Parent = Fb
})
local bge = K('TextLabel', {
Name = 'Title',
Text = awl or U('KeyWindowTitle'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 19),
Position = UDim2.new(0, 0, 0.5, -16),
ThemeTag = {TextColor3 = 'Text'},
Parent = awv
})
local bgf = K('TextLabel', {
Name = 'SubTitle',
Text = awm or U('KeyWindowSubTitle'),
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
Parent = awv
})

local cX = nil
if UP then
local aww = K('ImageLabel', {
Name = 'Icon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(my.IconSize, my.IconSize),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'}
})
mn:SetIcon(aww, 'x')
cX = K('TextButton', {
Name = 'CloseButton',
Size = UDim2.fromOffset(my.ButtonSize, my.ButtonSize),
BackgroundTransparency = 0.9,
AutoButtonColor = false,
Selectable = true,
Text = '',
ZIndex = 5,
ThemeTag = {BackgroundColor3 = 'Tab'},
Parent = Fa
}, {
K('UICorner', {CornerRadius = UDim.new(0, my.ButtonCorner)}),
K('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
aww
})
local _, Fc = cV.SpringMotor(0.9, cX, 'BackgroundTransparency', true)
bk(cX.MouseEnter:Connect(function() Fc(0.82) end))
bk(cX.MouseLeave:Connect(function() Fc(0.9, true) end))
bk(cX.MouseButton1Down:Connect(function() Fc(0.72) end))
bk(cX.MouseButton1Up:Connect(function() Fc(0.82) end))
end


local UU = K('Frame', {
Name = 'ContentPanel',
BackgroundTransparency = 0.08,
ClipsDescendants = true,
ZIndex = 3,
ThemeTag = {BackgroundColor3 = 'Dialog'},
Parent = qG
}, {
K('UICorner', {CornerRadius = UDim.new(0, 10)}),
K('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'DialogBorder'}})
})


local bgg = K('ScrollingFrame', {
Name = 'BodyScroll',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageTransparency = 0.65,
CanvasSize = UDim2.fromScale(0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
Parent = UU
})


local qH = K('Frame', {
Name = 'BodyStack',
Position = UDim2.fromOffset(14, 12),
Size = UDim2.new(1, -28, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = bgg
}, {
K('UIListLayout', {
Name = 'StackLayout',
FillDirection = Enum.FillDirection.Vertical,
Padding = UDim.new(0, 10),
SortOrder = Enum.SortOrder.LayoutOrder
}),
K('UIPadding', {PaddingBottom = UDim.new(0, 14)})
})




local aQ = auV(U('KeyInputLabel'), U('KeyStatusIdle'), qH, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'shield'
})
aQ.Frame.Name = 'StatusElement'
aQ.Frame.LayoutOrder = 1
aQ.Frame.BackgroundTransparency = 0.88
aQ.Border.Transparency = 0.45




local Fd = K('Frame', {
Name = 'KeyInputCard',
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'},
Parent = qH
}, {
K('UICorner', {CornerRadius = UDim.new(0, Ek.Card.Radius)}),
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

local bgh = K('TextLabel', {
Name = 'InputTitle',
LayoutOrder = 1,
Text = U('KeyInputLabel'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 18),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = Fd
})
local bgi = K('TextLabel', {
Name = 'InputDescription',
LayoutOrder = 2,
Text = awn or U('KeyInputPlaceholder'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'},
Parent = Fd
})


local bgj = K('Frame', {
Name = 'TextboxSlot',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 38),
BackgroundTransparency = 1,
Parent = Fd
})
local az = beF(bgj, true)
az.Frame.Size = UDim2.fromScale(1, 1)
az.Frame.Position = UDim2.fromOffset(0, 0)
az.Input.Text = typeof(u.DefaultKey) == 'string' and u.DefaultKey or ''
az.Input.PlaceholderText = awo or U('KeyInputPlaceholder')
az.Input.ClearTextOnFocus = false
az.Input.Selectable = true
az.Input.TextSize = 13
az.Container.Position = UDim2.fromOffset(30, 0)
az.Container.Size = UDim2.new(1, -60, 1, 0)

local UV = K('ImageLabel', {
Name = 'KeyIcon',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = az.Frame
})
mn:SetIcon(UV, 'key')

local UW = K('TextButton', {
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
local bgk = K('ImageLabel', {
Name = 'ClearIcon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(11, 11),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = UW
})
mn:SetIcon(bgk, 'x')


local Fe = (typeof(getclipboard) == 'function' and getclipboard)
or (typeof(readclipboard) == 'function' and readclipboard)
or nil
local awx = K('Frame', {
Name = 'VerifyRow',
LayoutOrder = 4,
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
Parent = Fd
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local fj = UN(Ud('', awx, true), U('KeyVerifyBtn'), 'shield-check')
fj.Frame.Name = 'VerifyKeyButton'
fj.Frame.LayoutOrder = 1
fj.Frame.Size = Fe and UDim2.new(0.74, -4, 0, 36) or UDim2.new(1, 0, 0, 36)
fj.Label.FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
local UX = fj.Frame:FindFirstChildOfClass('UIStroke')
if UX then
cV.OverrideTag(UX, {Color = 'Accent'})
UX.Transparency = 0.22
end
cV.OverrideTag(fj.Icon, {ImageColor3 = 'Accent'})

local jN = nil
if Fe then
jN = UN(Ud('', awx, true), U('KeyPasteBtn'), 'copy')
jN.Frame.Name = 'PasteButton'
jN.Frame.LayoutOrder = 2
jN.Frame.Size = UDim2.new(0.26, -4, 0, 36)
end




local bgl = K('Frame', {
Name = 'LinksRow',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, #cW > 0 and 34 or 0),
Visible = #cW > 0,
BackgroundTransparency = 1,
Parent = qH
}, {
K('UIListLayout', {
Name = 'LinksLayout',
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local qI = {}
for awy, Ff in ipairs(cW) do
local qJ = UN(Ud('', bgl, true), Ff.Title or U(Ff.LocaleKey), Ff.Icon)
qJ.Frame.Name = 'LinkButton_' .. awy
qJ.Frame.LayoutOrder = awy
qJ.Frame.Size = UDim2.new(1 / #cW, -math.floor(8 * (#cW - 1) / #cW), 0, 34)
qI[#qI + 1] = {
Button = qJ.Frame,
Icon = qJ.Icon,
Label = qJ.Label,
Item = Ff,
CopySeq = 0
}
end




local jO = nil
if awq then
jO = auV(awp or U('KeyGuideTitle'), awr(), qH, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'info'
})
jO.Frame.Name = 'GuideElement'
jO.Frame.LayoutOrder = 4
jO.Frame.BackgroundTransparency = 0.88
jO.Border.Transparency = 0.48
end




local H = {
Gui = mx,
Root = cz,
Card = qG,
Input = az.Input,
Character = nil,
Verified = auU.new(),
Closed = auU.new(),
IsVerified = false,
IsClosed = false
}
local awz = 'idle'
local mz = false
local Fg = nil
local aR = nil
local Fh = true
local gf = qE and avB(u) and avz or nil
local UY = 0
local UZ = UDim2.fromOffset(0, 0)
local qK = 0
local awA = false
local qL = Vector2.new(0, 0)

local function awB()
local Fi = En.CurrentCamera
if Fi and Fi.ViewportSize.X > 0 and Fi.ViewportSize.Y > 0 then
return Fi.ViewportSize
end
return Vector2.new(1280, 720)
end

local function awC(gg, bgm, bgn)
local awD, awE = bgm * 0.5, bgn * 0.5
local bgo = math.min(gg.X * 0.5, awD + 8)
local bgp = math.max(gg.X * 0.5, gg.X - awD - 8)
local bgq = math.min(gg.Y * 0.5, awE + 8)
local bgr = math.max(gg.Y * 0.5, gg.Y - awE - 8)
local awF = math.clamp(gg.X * 0.5 + qL.X, bgo, bgp)
local awG = math.clamp(gg.Y * 0.5 + qL.Y, bgq, bgr)
qL = Vector2.new(awF - gg.X * 0.5, awG - gg.Y * 0.5)
cz.Position = UDim2.fromOffset(math.floor(awF + 0.5), math.floor(awG + 0.5))
end

local function qM()
if H.IsClosed then return end
local hM = awB()
local Va = hM.Y < 520 or hM.X < 520
local jP = Va
and math.clamp(hM.X - 28, 310, 480)
or math.clamp(math.floor(hM.X * 0.39), 448, 496)
local gh = 0
if qE then
if hM.Y < 520 then
gh = math.clamp(math.floor(hM.Y * 0.25), 84, 114)
elseif hM.X < 520 then
gh = math.clamp(math.floor(jP * 0.28), 86, 118)
else
local bgs = gf and gf.w or 158
gh = math.clamp(math.floor((tonumber(u.CharacterWidth) or bgs) + 0.5), 112, 196)
end
end
if gf then
qK = math.floor(Uw(gh, gf) * gf.edge / gf.h)
else
qK = math.floor(gh * auX + 0.5)
end
local Fj = Va and 42 or 48
local Vb = qH.AbsoluteSize.Y
local bgt = awq and 342 or 246
local bgu = (Vb and Vb > 120) and Vb or bgt
local bgv = math.max(216, hM.Y - qK - 18)
local Fk = math.min(Fj + 14 + bgu + 14, bgv)

local awH = qK + Fk
cz.Size = UDim2.fromOffset(jP, awH)
qG.Position = UDim2.fromOffset(0, qK)
qG.Size = UDim2.fromOffset(jP, Fk)
if EZ then
EZ.Position = UDim2.fromOffset(math.floor(jP * 0.5), qK + math.floor(Fk * 0.5))
EZ.Size = UDim2.fromOffset(jP + 120, Fk + 116)
end
Fa.Size = UDim2.new(1, 0, 0, Fj)
UU.Position = UDim2.fromOffset(10, Fj + 6)
UU.Size = UDim2.new(1, -20, 1, -(Fj + 16))


local bgw = awj == 'Right' and (jP - gh - 8) or 8
UY = gh
UZ = UDim2.fromOffset(bgw, 0)
if aR then
aR:SetWidth(gh)
aR:SetPosition(UZ)
end


local awI = UP and (my.ButtonSize + 18) or 14
local bgx = qE and (math.floor(gh * beH) + 16) or 14
local Fl, Vc
if awj == 'Right' then
Fl = awI
Vc = qE and (gh + 14) or 14
if cX then
cX.AnchorPoint = Vector2.new(0, 0.5)
cX.Position = UDim2.new(0, 10, 0.5, 0)
end
else
Fl = bgx
Vc = awI
if cX then
cX.AnchorPoint = Vector2.new(1, 0.5)
cX.Position = UDim2.new(1, -10, 0.5, 0)
end
end
Fb.Position = UDim2.fromOffset(Fl, 0)
Fb.Size = UDim2.new(0, math.max(100, jP - Fl - Vc), 1, 0)


local Fm = math.max(1, #qI)
for bgy, Fn in ipairs(qI) do
if Fm == 2 and Va then
local bgz = bgy == 1 and 0.60 or 0.40
Fn.Button.Size = UDim2.new(bgz, -4, 0, 34)
Fn.Label.TextSize = 11
else
Fn.Button.Size = UDim2.new(1 / Fm, -math.floor(8 * (Fm - 1) / Fm), 0, 34)
Fn.Label.TextSize = 13
end
end

if not awA then qL = Vector2.new(0, 0) end
awC(hM, jP, awH)
end

bk(qH:GetPropertyChangedSignal('AbsoluteSize'):Connect(qM))




local function awJ()
if Fg then Fg:Disconnect(); Fg = nil end
if aQ.IconImage then aQ.IconImage.Rotation = 0 end
end

local function hN(Vd, Ve)
if H.IsClosed then return end
local qN = (typeof(Ve) == 'string' and avs[Ve]) and Ve or 'idle'
awz = qN
local Vf = qN == 'idle' and avt(bJ) or bfl[qN]
if aQ.IconImage then
mn:SetIcon(aQ.IconImage, avs[qN])
aQ.IconImage.ImageColor3 = Vf
end
if aQ.IconHolder then
local awK = aQ.IconHolder:FindFirstChildOfClass('UIStroke')
if awK then awK.Color = Vf end
aQ.IconHolder.BackgroundColor3 = Vf
aQ.IconHolder.BackgroundTransparency = 0.84
end
if typeof(Vd) == 'string' and Vd ~= '' then
aQ:SetDesc(Vd)
end
local bgA = {
idle = U('KeyInputLabel'),
loading = U('KeyVerifyingBtn'),
success = 'OK',
warning = 'Notice',
error = 'Error'
}
aQ:SetTitle(bgA[qN] or U('KeyInputLabel'))
awJ()
if qN == 'loading' and aQ.IconImage and not mo() then
local awL = jI.RenderStepped or jI.Heartbeat
if awL then
Fg = awL:Connect(function(bgB)
aQ.IconImage.Rotation = (aQ.IconImage.Rotation + (bgB or 0) * 280) % 360
end)
end
end
end

local function awM()
if mo() or H.IsClosed then return end
task.spawn(function()
local Fo = cz.Position
for _, bgC in ipairs({-7, 7, -5, 5, -2, 0}) do
if H.IsClosed or not cz.Parent then return end
cz.Position = UDim2.new(Fo.X.Scale, Fo.X.Offset + bgC, Fo.Y.Scale, Fo.Y.Offset)
task.wait(0.032)
end
end)
end

if bJ and bJ.ThemeChanged then
bk(bJ.ThemeChanged:Connect(function()
if awz == 'idle' then
local Vg = avt(bJ)
if aQ.IconImage then aQ.IconImage.ImageColor3 = Vg end
if aQ.IconHolder then
local awN = aQ.IconHolder:FindFirstChildOfClass('UIStroke')
if awN then awN.Color = Vg end
aQ.IconHolder.BackgroundColor3 = Vg
end
end
end))
end

if bJ and bJ.LanguageChanged then
bk(bJ.LanguageChanged:Connect(function()
if H.IsClosed then return end
if not awl then bge.Text = U('KeyWindowTitle') end
if not awm then bgf.Text = U('KeyWindowSubTitle') end
bgh.Text = U('KeyInputLabel')
if not awn then bgi.Text = U('KeyInputPlaceholder') end
if not awo then az.Input.PlaceholderText = U('KeyInputPlaceholder') end
fj.Label.Text = mz and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
if jN then jN.Label.Text = U('KeyPasteBtn') end
if jO then
if not awp then jO:SetTitle(U('KeyGuideTitle')) end
if not mw then jO:SetDesc(awr()) end
end
for _, Vh in ipairs(qI) do
if Vh.Item.LocaleKey then Vh.Label.Text = U(Vh.Item.LocaleKey) end
end
end))
end




local function awO()
UW.Visible = az.Input.Text ~= ''
end
awO()
bk(az.Input:GetPropertyChangedSignal('Text'):Connect(awO))

bk(az.Input.Focused:Connect(function()
cV.OverrideTag(UV, {ImageColor3 = 'Accent'})
end))
bk(az.Input.FocusLost:Connect(function(bgD)
cV.OverrideTag(UV, {ImageColor3 = 'SubText'})
if bgD and not mz and not H.IsVerified then
H:Verify()
end
end))

bk(UW.Activated:Connect(function()
if mz then return end
az.Input.Text = ''
hN(U('KeyStatusIdle'), 'idle')
pcall(function() az.Input:CaptureFocus() end)
end))

if jN and Fe then
bk(jN.Frame.Activated:Connect(function()
if mz then return end
local bgE, Vi = pcall(Fe)
if bgE and typeof(Vi) == 'string' and vU(Vi) ~= '' then
az.Input.Text = vU(Vi)
end
end))
end

for _, ev in ipairs(qI) do
bk(ev.Button.Activated:Connect(function()
local awP = ev.Item.Url
local bgF = cV.CopyToClipboard(awP)
ev.CopySeq += 1
local bgG = ev.CopySeq
if bgF then
mn:SetIcon(ev.Icon, 'check')
ev.Label.Text = U('KeyCopiedBtn')
if not mz and not H.IsVerified then
hN(U('KeyStatusCopied'), 'idle')
end
task.delay(1.8, function()
if H.IsClosed or ev.CopySeq ~= bgG then return end
mn:SetIcon(ev.Icon, ev.Item.Icon)
ev.Label.Text = ev.Item.Title or U(ev.Item.LocaleKey)
end)
else
hN(string.format(U('KeyStatusClipboardErr'), tostring(awP)), 'warning')
end
end))
end


local Vj, Vk = false, nil
local Vl, awQ = Vector2.new(0, 0), Vector2.new(0, 0)
bk(Fa.InputBegan:Connect(function(mA)
if mA.UserInputType == Enum.UserInputType.MouseButton1 or mA.UserInputType == Enum.UserInputType.Touch then
Vj = true
Vk = mA
Vl = Vector2.new(mA.Position.X, mA.Position.Y)
awQ = qL
bk(mA.Changed:Connect(function()
if mA.UserInputState == Enum.UserInputState.End then
Vj = false
Vk = nil
end
end))
end
end))
bk(Em.InputChanged:Connect(function(Fp)
if Vj and (Fp.UserInputType == Enum.UserInputType.MouseMovement or Fp == Vk) then
awA = true
qL = awQ + Vector2.new(Fp.Position.X - Vl.X, Fp.Position.Y - Vl.Y)
awC(awB(), cz.AbsoluteSize.X, cz.AbsoluteSize.Y)
end
end))




local Fq = Instance.new('BindableEvent')
local Vm = nil

local function qO(bgH)
if H.IsClosed then return end
H.IsClosed = true
if qt == H then qt = nil end
awJ()
if aR then aR:SetPlaying(false) end
for _, bgI in ipairs(EW) do pcall(function() bgI:Disconnect() end) end
table.clear(EW)

local function awR()
if aR then
aR:Destroy()
aR = nil
H.Character = nil
end
if hL and hL.Model then
pcall(function() hL.Model:Destroy() end)
end
pcall(function() mx:Destroy() end)
H.Closed:Fire(H.IsVerified)
Fq:Fire(H.IsVerified, Vm)
task.defer(function() pcall(function() Fq:Destroy() end) end)
if typeof(u.OnClose) == 'function' then
task.defer(u.OnClose, H.IsVerified)
end
end

if bgH or mo() then
awR()
else
local awS = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
pcall(function()
El:Create(EX, awS, {BackgroundTransparency = 1}):Play()
El:Create(EY, awS, {Scale = 0.94}):Play()
end)
task.delay(0.19, awR)
end
end

local function bgJ(awT)
local qP = u.Keys
if typeof(qP) == 'string' then qP = {qP} end
if typeof(qP) ~= 'table' or #qP == 0 then return nil end
local awU = u.CaseInsensitive == true
local bgK = awU and awT:lower() or awT
for _, Vn in ipairs(qP) do
if typeof(Vn) == 'string' then
local bgL = awU and Vn:lower() or Vn
if bgK == bgL then return true end
end
end
return false
end

local function Vo(Vp)
mz = Vp
fj.Frame.Active = not Vp
fj.Label.Text = Vp and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
end

function H:SetStatus(bgM, bgN) hN(bgM, bgN) end
function H:GetKey() return vU(az.Input.Text) end
function H:SetKey(awV)
if H.IsClosed then return end
az.Input.Text = typeof(awV) == 'string' and awV or ''
end
function H:SetCharacterAsset(Vq)
if H.IsClosed or not qE then return end
if typeof(Vq) ~= 'string' and typeof(Vq) ~= 'number' then return end
local awW = tostring(Vq)
local Fr = (cV.NormalizeRobloxAsset and cV.NormalizeRobloxAsset(awW)) or awW
if typeof(Fr) ~= 'string' or Fr == '' then return end
if gf then
if aR then aR:Destroy() end
gf, aR, H.Character = nil, nil, nil
qM()
end
if aR then
aR:SetAtlas(Fr)
else
aR = beM(cz, Fr, {
Width = UY > 0 and UY or 158,
Position = UZ,
BackZIndex = 1,
FrontZIndex = 6,
Playing = Fh
})
H.Character = aR
end
end
function H:SetCharacterPlaying(bgO)
Fh = bgO == true
if aR then aR:SetPlaying(Fh) end
end

function H:Verify(awX)
if H.IsClosed or mz or H.IsVerified then return false end
if typeof(awX) == 'string' then az.Input.Text = awX end
local hO = vU(az.Input.Text)
if hO == '' then
hN(U('KeyStatusEmpty'), 'warning')
awM()
pcall(function() az.Input:CaptureFocus() end)
return false
end
Vo(true)
hN(U('KeyStatusChecking'), 'loading')

task.spawn(function()
local wi, hP = false, nil
if typeof(u.Validate) == 'function' then
local bgP, jQ, awY = pcall(u.Validate, hO, H)
if not bgP then
wi, hP = false, tostring(jQ)
elseif typeof(jQ) == 'table' then
wi = jQ.Valid == true or jQ.Success == true or jQ.Ok == true
hP = jQ.Message or jQ.Reason
else
wi = jQ == true
hP = typeof(awY) == 'string' and awY or nil
end
else
local awZ = bgJ(hO)
wi = (awZ == nil) and true or awZ
end

if H.IsClosed then return end
if wi then
H.IsVerified = true
Vm = hO
Vo(false)
fj.Frame.Active = false
hN((typeof(hP) == 'string' and hP ~= '') and hP or U('KeyStatusValid'), 'success')
if awk and typeof(writefile) == 'function' then
bfn(ET)
pcall(writefile, ET, hO)
end
H.Verified:Fire(hO)
if typeof(u.OnSuccess) == 'function' then task.defer(u.OnSuccess, hO) end
if bfY then
task.delay(bfZ, function()
if not H.IsClosed then qO(false) end
end)
else
Fq:Fire(true, hO)
end
else
Vo(false)
local axa = (typeof(hP) == 'string' and hP ~= '') and hP or U('KeyStatusInvalid')
hN(axa, 'error')
awM()
if typeof(u.OnFail) == 'function' then task.defer(u.OnFail, hO, axa) end
end
end)
return true
end

function H:Close() qO(false) end
function H:Destroy() qO(true) end
function H:Wait()
if H.IsClosed or H.IsVerified then return H.IsVerified, Vm end
return Fq.Event:Wait()
end

bk(fj.Frame.Activated:Connect(function() H:Verify() end))
if cX then bk(cX.Activated:Connect(function() qO(false) end)) end
bk(Em.InputBegan:Connect(function(bgQ, bgR)
if UP and not bgR and bgQ.KeyCode == Enum.KeyCode.Escape then qO(false) end
end))

local axb = En.CurrentCamera
if axb then bk(axb:GetPropertyChangedSignal('ViewportSize'):Connect(qM)) end
bk(mx.Destroying:Connect(function()
if not H.IsClosed then qO(true) end
end))

qt = H
mx.Parent = ES
if hL and hL.AddParent then
pcall(hL.AddParent, qG)
end
qM()

if mo() then
EX.BackgroundTransparency = 0.42
EY.Scale = 1
else
EX.BackgroundTransparency = 1
EY.Scale = 0.92
local axc = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
pcall(function()
El:Create(EX, axc, {BackgroundTransparency = 0.42}):Play()
El:Create(EY, axc, {Scale = 1}):Play()
end)
end

if qE then
local function axd()
bfN(u, function(bgS)
if not H.IsClosed and cz.Parent and not aR then
H:SetCharacterAsset(bgS)
end
end)
end
task.spawn(function()
local axe, axf = avD(u, H)
if H.IsClosed or not cz.Parent or aR then return end
if not axe then axd(); return end
gf = axf
aR = avJ(cz, axe, axf, u.CharacterRenderer, Fh, function(axg)
if H.IsClosed or aR ~= axg then return end
axg:Destroy()
gf, aR, H.Character = nil, nil, nil
qM()
axd()
end)
H.Character = aR
qM()
end)
end

if awk and az.Input.Text == '' and typeof(isfile) == 'function' and typeof(readfile) == 'function' then
local bgT, bgU = pcall(isfile, ET)
if bgT and bgU then
local bgV, bgW = pcall(readfile, ET)
local Vr = bgV and vU(bgW) or ''
if Vr ~= '' then
az.Input.Text = Vr
if bfX and (typeof(u.Validate) == 'function' or u.Keys ~= nil) then
task.delay(0.18, function()
if not H.IsClosed and not H.IsVerified then H:Verify(Vr) end
end)
else
hN(U('KeyStatusSavedLoaded'), 'idle')
end
end
end
end

return H
end

vN.CharacterSeamPerWidth = auX
vN.CharacterAspectRatio = fZ / Uf
return vN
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





local Fs, Ft, axh, bgX, wj, axi, bgY = FZ.insert, FZ.remove, FZ.freeze or function(bgZ)
return bgZ
end, ayA.wrap, FW.sub, FW.match, FW.gmatch
if Wa and wj(Wa, 1, 4) == 'Lune' then
local bha, axj = ayC(Gb, '@lune/task')
if bha and axj then
FX = axj
end
end
local bhb = FX and FX.defer
local bhc, bhd, Vs, axk, axl, axm, axn, Fu, hQ = bhb or function(bhe, ...)
bgX(bhe)(...)
end, {
[1] = 'Folder',
[2] = 'ModuleScript',
[3] = 'Script',
[4] = 'LocalScript',
[5] = 'StringValue'
}, {}, {}, {}, {}, {}, {}, {}
local bhf, axo = {
GetFullName = {
{},
function(axp)
local Vt, Fv = axp.Name, axp.Parent
while Fv do
Vt = Fv.Name .. '.' .. Vt
Fv = Fv.Parent
end
return Vt
end
},
GetChildren = {
{},
function(bhg)
local axq = {}
for bhh in cl, hQ[bhg] do
Fs(axq, bhh)
end
return axq
end
},
GetDescendants = {
{},
function(bhi)
local Vu = {}
for axr in cl, hQ[bhi] do
Fs(Vu, axr)
for _, bhj in cl, axr:GetDescendants() do
Fs(Vu, bhj)
end
end
return Vu
end
},
FindFirstChild = {
{'string', 'boolean?'},
function(bhk, axs, bhl)
local axt = hQ[bhk]
for axu in cl, axt do
if axu.Name == axs then
return axu
end
end
if bhl then
for bhm in cl, axt do
return bhm:FindFirstChild(axs, true)
end
end
end
},
FindFirstAncestor = {
{'string'},
function(bhn, bho)
local wk = bhn.Parent
while wk do
if wk.Name == bho then
return wk
end
wk = wk.Parent
end
end
},
WaitForChild = {
{'string', 'number?'},
function(bhp, bhq)
return bhp:FindFirstChild(bhq)
end
}
}, {}
for axv, axw in cl, bhf do
local bhr, bhs, axx = axw[1], axw[2], {}
for bht, bhu in cl, bhr do
local bhv, bhw = axi(bhu, '^([^%?]+)(%??)')
axx[bht] = {bhv, bhw}
end
axo[axv] = function(axy, ...)
if not hQ[axy] then
cA("Expected ':' not '.' calling member function " .. axv, 2)
end
local bhx = {...}
for axz, axA in cl, axx do
local Vv = bhx[axz]
local Vw, Vx, axB = VZ(Vv), axA[1], axA[2]
if Vv == nil and not axB then
cA('Argument ' .. Vv .. ' missing or nil', 3)
end
if Vx ~= 'any' and Vw ~= Vx and not (Vw == 'nil' and axB) then
cA('Argument ' .. axz .. ' expects type "' .. Vx .. '", got "' .. Vw .. '"', 2)
end
end
return bhs(axy, ...)
end
end

local function axC(Fw, Fx, qQ)
local axD, axE = (FY({}, {__mode = 'k'}))

local function axF(bhy)
cA(bhy .. ' is not a valid (virtual) member of ' .. Fw .. ' "' .. Fx .. '"', 3)
end

local function bhz(bhA)
cA('Unable to assign (virtual) property ' .. bhA .. '. Property is read only', 3)
end
local mB, wl = {}, {}
wl.__metatable = false
wl.__index = function(blr, mC)
if mC == 'ClassName' then
return Fw
elseif mC == 'Name' then
return Fx
elseif mC == 'Parent' then
return qQ
elseif Fw == 'StringValue' and mC == 'Value' then
return axE
else
local axG = axo[mC]
if axG then
return axG
end
end
for axH in cl, axD do
if axH.Name == mC then
return axH
end
end
axF(mC)
end
wl.__newindex = function(bls, qR, qS)
if qR == 'ClassName' then
bhz(qR)
elseif qR == 'Name' then
Fx = qS
elseif qR == 'Parent' then
if qS == mB then
return
end
if qQ ~= nil then
hQ[qQ][mB] = nil
end
qQ = qS
if qS ~= nil then
hQ[qS][mB] = true
end
elseif Fw == 'StringValue' and qR == 'Value' then
axE = qS
else
axF(qR)
end
end
wl.__tostring = function()
return Fx
end
FY(mB, wl)
hQ[mB] = axD
if qQ ~= nil then
hQ[qQ][mB] = true
end
return mB
end

local function axI(Fy, bhB)
local bhC, bhD, Fz, axJ = Fy[1], Fy[2], Fy[3], Fy[4]
local axK = bhd[bhD]
local bhE = Fz and Ft(Fz, 1) or axK
local FA = axC(axK, bhE, bhB)
Vs[bhC] = FA
if Fz then
for bhF, bhG in cl, Fz do
FA[bhF] = bhG
end
end
if axJ then
for _, bhH in cl, axJ do
axI(bhH, FA)
end
end
return FA
end
local Vy = axC('Folder', '[' .. VY .. ']')
for _, bhI in cl, ayy do
axI(bhI, Vy)
end
for axL, bhJ in cl, ayx do
local FB = Vs[axL]
axk[FB] = bhJ
axl[FB] = axL
local axM = FB.ClassName
if axM == 'LocalScript' or axM == 'Script' then
Fs(axn, FB)
end
end

local function FC(qT)
local Vz, axN = qT.ClassName, axm[qT]
if axN and Vz == 'ModuleScript' then
return Ga(axN)
end
local axO = axk[qT]

local function axP(FD)
FD = ayD(FD)
local axQ, FE, axR = qT:GetFullName(), axi(FD, '[^:]+:(%d+): (.+)')
if not FE or not Wb then
return axQ .. ':*: ' .. (axR or FD)
end
FE = ayE(FE)
local bhK = axl[qT]
local bhL = Wb[bhK]
local VA = FE - bhL + 1
if VA < 0 then
VA = '?'
end
return axQ .. ':' .. VA .. ': ' .. axR
end
if Vz == 'LocalScript' or Vz == 'Script' then
local bhM, bhN = Gc(axO, function(bhO)
return ai(bhO, 2)
end)
if not bhM then
cA(axP(bhN), 0)
end
else
local FF = {
Gc(axO, function(bhP)
return ai(bhP, 2)
end)
}
local bhQ = Ft(FF, 1)
if not bhQ then
local bhR = Ft(FF, 1)
cA(axP(bhR), 0)
end
axm[qT] = FF
return Ga(FF)
end
end

function g(bhS)
local FG = Vs[bhS]

local function bhT(bhU, ...)
local VB = {
Gc(bhU, function(bhV)
return ai(bhV, 2)
end, ...)
}
local bhW = Ft(VB, 1)
if not bhW then
cA(VB[1], 3)
end
return Ga(VB)
end
local bhX = axh(FY({}, {
__index = Fu,
__newindex = function(blt, bhY, bhZ)
Fu[bhY] = bhZ
end,
__len = function()
return #Fu
end,
__iter = function()
return cl, Fu
end
}))
local bia, bib = axh {
version = ayz,
envname = VY,
shared = bhX,
script = ayB,
require = Gb
}, FG

local function bic(cY, ...)
local axS, axT, axU = VZ(cY), 'Attempted to call require with a non-ModuleScript', 'Attempted to call require with self'
if axS == 'table' and hQ[cY] then
if cY.ClassName ~= 'ModuleScript' then
cA(axT, 2)
elseif cY == FG then
cA(axU, 2)
end
return FC(cY)
elseif axS == 'string' and wj(cY, 1, 1) ~= '@' then
if #cY == 0 then
cA('Attempted to call require with empty string', 2)
end
local mD = FG
if wj(cY, 1, 1) == '/' then
mD = Vy
elseif wj(cY, 1, 2) == './' then
cY = wj(cY, 3)
end
local axV
for mE in bgY(cY, '([^/]*)/?') do
local FH = mE
if mE == '..' then
FH = 'Parent'
end
if FH ~= '' then
local FI = mD:FindFirstChild(FH)
if not FI then
local axW = mD.Parent
if axW then
FI = axW:FindFirstChild(FH)
end
end
if FI then
mD = FI
elseif mE ~= axV and mE ~= 'init' and mE ~= 'init.server' and mE ~= 'init.client' then
cA('Virtual script path "' .. cY .. '" not found', 2)
end
end
axV = mE
end
if mD.ClassName ~= 'ModuleScript' then
cA(axT, 2)
elseif mD == FG then
cA(axU, 2)
end
return FC(mD)
end
return bhT(Gb, cY, ...)
end
return bia, bib, bic
end
for _, bid in cl, axn do
bhc(FC, bid)
end
return FC(Vy:GetChildren()[1])

end
local axX = ayu()
axX.NightMedia = bK
return axX
