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

local function axy(axz, Vn, wj)
local qO = "Rez/cache/night/" .. Vn .. "/"
local mD = { root = qO, version = Vn, icons = {} }
if wj.icons then
for _, axA in ipairs(wj.icons.files) do
local Vo = axA[1]:match("^icons/([%w_%-]+)%.png$")
if Vo then mD.icons[Vo] = true end
end
end
local Vp, FB, FC, Vq = {}, {}, {}, {}
local function axB(axC)
local jP = ""
for Vr in axC:gmatch("([^/]+)/") do
jP = jP == "" and Vr or jP .. "/" .. Vr
if not Vq[jP] then
if not isfolder(jP) then makefolder(jP) end
Vq[jP] = true
end
end
end
local function Vs(qP, wk)
if wk:sub(-5) == ".webm" then return qP:sub(1,4) == "\026\069\223\163" end
if wk:sub(-4) == ".png" then return qP:sub(1,8) == "\137PNG\r\n\26\n" end
if wk:sub(-4) == ".jpg" then return qP:sub(1,3) == "\255\216\255" end
return wk:sub(-5) == ".webp" and qP:sub(1,4) == "RIFF" and qP:sub(9,12) == "WEBP"
end
local function axD(axE, jQ)
local FD = qO .. axE .. ".ready"
if isfile(FD) and readfile(FD) == jQ.hash then
local FE = true
for _, Vt in ipairs(jQ.files) do
local wl = qO .. Vt[1]
if not isfile(wl) then FE = false; break end
if wl:sub(-5) == ".webm" then
local Vu = readfile(wl)
if #Vu ~= Vt[2] or not Vs(Vu, wl) then FE = false; break end
end
end
if FE then return true end
end
local qQ = game:HttpGet(axz .. jQ.file)
if type(qQ) ~= "string" or #qQ ~= jQ.size then return false end
if type(crypt) == "table" and type(crypt.hash) == "function" then
local axF, FF = pcall(crypt.hash, qQ, "sha256")
if axF and type(FF) == "string" and #FF == 64 and FF:lower() ~= jQ.hash then return false end
end
local wm = 1
for _, Vv in ipairs(jQ.files) do
local qR, FG = qO .. Vv[1], Vv[2]
local Vw = qQ:sub(wm, wm + FG - 1)
if not Vs(Vw, qR) then return false end
axB(qR)
writefile(qR, Vw)
if not isfile(qR) or #readfile(qR) ~= FG then return false end
wm += FG
end
if wm ~= #qQ + 1 then return false end
writefile(FD, jQ.hash)
return true
end
function mD.fetch(dG)
if not wj[dG] or type(isfile) ~= "function" or type(readfile) ~= "function"
or type(writefile) ~= "function" or type(makefolder) ~= "function" or type(isfolder) ~= "function"
or type(getcustomasset or getsynasset) ~= "function" then return false end
while FB[dG] do task.wait(.1) end
if Vp[dG] then return true end
if FC[dG] and os.clock() - FC[dG] < 30 then return false end
FB[dG] = true
local axG, axH = pcall(axD, dG, wj[dG])
FB[dG] = nil
if axG and axH then Vp[dG] = true; return true end
FC[dG] = os.clock()
warn("[Rez Hub] Missing media pack: " .. dG)
return false
end
function mD.path(axI)
return qO .. axI
end
function mD.series(axJ, axK, Vx)
for axL = 1, axK do
if (Vx and Vx()) or not mD.fetch(axJ .. "-" .. axL) then return false end
task.wait()
end
return true
end
return mD
end

local cj = axy("https://raw.githubusercontent.com/rezhubz/Library/main/assets/night/v1/", "85b24522d4fc", {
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
["video-1"]={file="banners/scene-01.webm",size=4011638,hash="a1d7abfc11ea62c845639600a31af4691a2c919b2e826a230af9e7cc010045a6",files={
{"videos/scene-1.webm",4011638}
}},
["video-2"]={file="banners/scene-02.webm",size=1044088,hash="d1b6bbb0021762aa8d89a09395fe780b6611d49b265e7c56da5dc2dd4b49a198",files={
{"videos/scene-2.webm",1044088}
}},
["video-3"]={file="banners/scene-03.webm",size=677778,hash="253758e893caa8dd9a08702b65dc72c83519b9282db835a95e2c3d90374d65ad",files={
{"videos/scene-3.webm",677778}
}},
["video-4"]={file="banners/scene-04.webm",size=1016161,hash="af3692f9209f301dcb6d74bcfc573dd36fe2f5a2e06ae25dca475c5839d59f0e",files={
{"videos/scene-4.webm",1016161}
}},
["posters"]={file="banners/posters.bin",size=130017,hash="d68dbfa05080247612f48ade6c633e0020d8f4f43d1f93af0e650d0cc2a44bbe",files={
{"videos/scene-1.jpg",31981},
{"videos/scene-2.jpg",40221},
{"videos/scene-3.jpg",37602},
{"videos/scene-4.jpg",20213}
}}
})
cj.fetch("icons")
local function axM()













local qS = debug
if type(qS) ~= "table" or type(qS.traceback) ~= "function" then
local axN, Vy = pcall(function()
return type(getrenv) == "function" and getrenv()
end)
qS = axN and type(Vy) == "table" and Vy.debug
end
local Vz = type(qS) == "table" and qS.traceback
local function ai(FH, axO)
if type(Vz) == "function" then
return Vz(FH, (axO or 1) + 1)
end
return FH == nil and "" or tostring(FH)
end


local g
local axP, axQ, axR, VA, FI, FJ, FK, cz, ck, FL, FM, axS, axT, VB, FN, axU, FO, axV, axW, VC, VD = {




function()
local bhx, axX, dH = g(1)
return (function(...)
local function jR(qT)
local FP = typeof(qT)
if FP == 'function' and (clonefunc or clonefunction) then
return (clonefunc or clonefunction)(qT), true
elseif FP == 'Instance' and (cloneref or clonereference) then
return (cloneref or clonereference)(qT), true
elseif FP == 'table' then
local function wn(hP, axY)
local mE, FQ, hQ = axY or {}, (typeof(hP))
if FQ == 'table' then
if mE[hP] then
hQ = mE[hP]
else
hQ = {}
mE[hP] = hQ
for axZ, aya in next, hP, nil do
hQ[wn(axZ, mE)] = wn(aya, mE)
end
(setrawmetatable or setmetatable)(hQ, wn((getrawmetatable or getmetatable)(hP), mE))
end
elseif FQ == 'Instance' or FQ == 'function' then
hQ = jR(hP)
else
hQ = hP
end
return hQ
end
return wn(qT), true
else
return qT, false
end
end
local bhy, ayb, ayc, VE, wo, hR = jR(game:GetService'MarketplaceService'), jR(game:GetService'TweenService'), jR(game:GetService'Workspace').CurrentCamera, jR(game:GetService'UserInputService'), jR(game:GetService'GuiService'), axX
local qU, e, ayd, VF, FR, VG, ew, wp = hR.Components, dH(hR.Modules.Creator), dH(hR.Elements), dH(hR.Modules.Acrylic), dH(hR.Modules.Icons), dH(hR.Themes), dH(hR.Modules.Layout), dH(hR.Packages.Signal)
local VH, FS, dI = dH(qU.Notification), shared or _G or (getgenv and getgenv()) or getfenv(1), e.New
local mF = dI('ScreenGui', {Name = 'Fluent Renewed Base GUI'})
mF.Parent = (function()
local jS, ex = pcall(function()
return (gethui or get_hidden_ui)()
end)
if jS and ex then
return ex
end
jS, ex = pcall(function()
local VI = game:GetService'CoreGui'
VI:GetFullName()
return VI
end)
if jS and ex then
return ex
end
jS, ex = pcall(function()
return (game:IsLoaded() or game.Loaded:Wait() or true) and game:GetService'Players'.LocalPlayer:WaitForChild('PlayerGui', 10)
end)
if jS and ex then
return ex
end
jS, ex = pcall(function()
local VJ = game:GetService'StarterGui'
VJ:GetFullName()
return VJ
end)
if jS and ex then
return ex
end
return error([[Seriously bad engine. Can't find a place to store the GUI. Robust code can't help this much incompetence.]], 0)
end)()
FS.FluentRenewed = FS.FluentRenewed or {}
VH:Init(mF)
local h = {
Version = '1.0.5',
OpenFrames = {},
Options = {},
Themes = VG.Names,
OnUnload = wp.new(),
PostUnload = wp.new(),
ThemeChanged = wp.new(),
LanguageChanged = e.Locale.Changed,
CreatedWindow = nil,
WindowFrame = nil,
UIContainer = mF.Parent,
Utilities = {Themes = VG, Shared = FS, Creator = e, Icons = FR, Layout = ew},
IsMobile = ew.IsMobile,
Connections = e.Signals,
Unloaded = false,
Loaded = true,
Theme = 'Dark',
VerifiedTick = true,
IntroPlaying = false,
IntroFinished = wp.new(),
DialogOpen = false,
UseAcrylic = false,
Acrylic = false,
Transparency = true,
MinimizeKey = Enum.KeyCode.LeftControl,
GUI = mF
}

function h:SafeCallback(FT, ...)
if typeof(FT) ~= 'function' then
error(ai(`Library:SafeCallback expects type 'function' at Argument #1, got '{typeof(FT)}'`, 2), 2)
end
task.spawn(function(...)
local aye, wq = pcall(FT, ...)
if not aye then
local bhz, VK = wq:find':%d+: '
task.defer(error, ai(wq, 2))
h:Notify {
Title = e.Translate('InterfaceTitle'),
Content = e.Translate('CallbackError'),
SubContent = (typeof(VK) == 'number' and {(wq:sub(VK + 1))} or {wq})[1],
Duration = 5
}
end
end, ...)
end

function h.Utilities:Resize(ayf, ayg)
local ayh, ayi, VL = ayf / 1920, ayg / 1080, ayc.ViewportSize
return VL.X * ayh, VL.Y * ayi
end

function h.Utilities:Truncate(VM, VN, ayj)
local wr = 10 ^ (typeof(VN) == 'number' and math.max(VN, 0) or 0)
if ayj then
return math.round(VM * wr) // 1 / wr
else
return VM * wr // 1 / wr
end
end

function h.Utilities:Round(ayk, ayl)
return h.Utilities:Truncate(ayk, ayl, true)
end

function h.Utilities:GetIcon(mG)
if typeof(mG) ~= 'string' or mG == '' or mG == 'SetIcon' then
return nil
end
local VO, aym = e.GetCustomIconAsset(mG)
if VO then
return {Image = VO, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = aym}
end
local ws = FR[mG] or FR[mG:lower()]
if typeof(ws) == 'table' and ws.Custom then
local ayn, ayo = e.GetCustomIconAsset(ws.Custom)
return {Image = ayn or '', ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Colored = ayo}
end
return ws
end

function h.Utilities:Prettify(jT)
if typeof(jT) == 'EnumItem' then
return ({jT.Name:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(jT) == 'string' then
return ({jT:gsub('(%l)(%u)', '%1 %2')})[1]
elseif typeof(jT) == 'number' then
return h.Utilities:Round(jT, 2)
else
return tostring(jT)
end
end

function h.Utilities:Clone(ayp)
return jR(ayp)
end

function h.Utilities:IsMobile()
return ew.CheckIsMobile()
end

function h.Utilities:GetOS()
local qV = 'Unknown'
if wo:IsTenFootInterface() then
local VP = VE:GetStringForKeyCode(Enum.KeyCode.ButtonL2)
qV = VP == 'ButtonLT' and 'Xbox' or (VP == 'ButtonL2' and 'PlayStation' or 'Console')
elseif wo.IsWindows then
qV = 'Windows'
elseif version():find'^0.' == 1 then
qV = 'macOS'
elseif version():find'^2.' == 1 then
qV = VE.VREnabled and 'MetaHorizon' or 'Mobile'
end
return qV
end
local ba = {}
ba.__index = ba
ba.__namecall = function(_, ayq, ...)
return ba[ayq](...)
end
for _, ey in next, ayd do
ba[`Create{ey.__type}`] = function(FU, ayr, ays)
ey.Container = FU.Container
ey.Type = FU.Type
ey.ScrollFrame = FU.ScrollFrame
ey.Library = h
return ey:New(ayr, ays)
end
ba[`Add{ey.__type}`] = ba[`Create{ey.__type}`]
ba[ey.__type] = ba[`Create{ey.__type}`]
if ey.__type == 'Banner' then
ba.CreateImageCard = ba.CreateBanner
ba.AddImageCard = ba.CreateBanner
ba.ImageCard = ba.CreateBanner
ba.CreateBannerV4 = function(ayt, ayu)
return h:BuildBannerV4(ayt, ayu)
end
ba.AddBannerV4 = ba.CreateBannerV4
ba.BannerV4 = ba.CreateBannerV4
end
end
h.Elements = ba
do






local ayv = game:GetService("Players")
local dJ = game:GetService("RunService")
local VQ = game:GetService("GuiService")
local VR = game:GetService("TextService")

local gg, dK, fk, gh = Color3.fromRGB, Vector2.new, UDim2.fromOffset, UDim2.fromScale
local hS, mH, bu, hT, wt, VS = math.clamp, math.min, math.max, math.floor, math.round, math.abs
local jU, cY, jV, ayw, FV, ayx = math.sin, math.cos, math.exp, math.deg, math.rad, math.atan2
local FW, ez = gg(0,0,0), gg(255,255,255)
local wu, mI, ayy = gg(178,190,206), gg(234,241,250), gg(150,160,174)
local ayz, qW, mJ, VT = gg(52,57,66), gg(150,205,255), gg(255,208,137), gg(255,149,57)
local FX = Enum.Font.GothamBlack


local ayA, ayB, ayC, ayD = 3.6, .5, 1, 2.25
local hU, hV, FY = .64, .068, .048
local ayE, FZ = 1, .5

local fl, VU = nil, 0

local function mK(wv,ayF,ayG,ayH) return if type(wv)=="number" and wv==wv then hS(wv,ayG,ayH) else ayF end
local function fm(ayI) return hS(ayI,0,1) end
local function aS(qX) qX=fm(qX); return qX*qX*(3-2*qX) end
local function gi(ayJ) return 1-(1-fm(ayJ))^4 end
local function VV(qY) qY=fm(qY); return if qY<.5 then 4*qY^3 else 1-(2-2*qY)^3/2 end
local function jW(ayK) return (jU(ayK*129.47+43.2)*43758.5453)%1 end

local function cA(ayL,ayM,ayN)
local Ga=Instance.new(ayL)
for ayO,ayP in ayN do Ga[ayO]=ayP end
Ga.Parent=ayM
return Ga
end
local function bv(ayQ,ayR,ayS,VW)
return cA("Frame",ayQ,{
Name=ayR, BorderSizePixel=0, BackgroundColor3=VW or FW,
BackgroundTransparency=if VW then 0 else 1, ZIndex=ayS,
AnchorPoint=dK(.5,.5), Position=gh(.5,.5),
})
end
local VX=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.5,0), NumberSequenceKeypoint.new(1,1),
})
local VY=NumberSequence.new({
NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(.32,.88),
NumberSequenceKeypoint.new(.5,.12), NumberSequenceKeypoint.new(.68,.88),
NumberSequenceKeypoint.new(1,1),
})
local VZ=NumberSequence.new(1,0)
local ayT=NumberSequence.new(.92,0)
local ayU=ColorSequence.new({
ColorSequenceKeypoint.new(0,wu), ColorSequenceKeypoint.new(.32,wu),
ColorSequenceKeypoint.new(.5,ez), ColorSequenceKeypoint.new(.68,wu), ColorSequenceKeypoint.new(1,wu),
})
local function eA(ayV,ayW,ayX,ayY,Wa)
local Gb=bv(ayV,ayW,ayX,ayY)
if Wa then Gb.Rotation=Wa end
cA("UIGradient",Gb,{Transparency=VX})
return Gb
end
local function Gc(ayZ,aza,azb,azc,azd)
return cA("TextLabel",ayZ,{
Name=aza, Text="", Font=azb, TextColor3=azc, TextXAlignment=azd,
BackgroundTransparency=1, BorderSizePixel=0, TextTruncate=Enum.TextTruncate.AtEnd, ZIndex=2,
})
end

local function bV(mL,aze,azf,azg,azh,Wb)
if not mL then return end
mL.Visible=Wb>.004
if mL.Visible then
mL.BackgroundTransparency=1-fm(Wb)
mL.Position=UDim2.new(.5,aze,.5,azf)
mL.Size=fk(bu(1,azg),bu(1,azh))
end
end
local function Gd(Ge,azi)
local Wc=0
for azj,Wd in Ge.glyphs do
Wc+=(if Wd.label then Wd.w else Ge.px*.5)+(if azj>1 then Ge.px*azi else 0)
end
return Wc
end


local function We(bW)
local qZ=bW.camRef
if not qZ then return end
pcall(function()
if bW.camAppliedCF and bW.camWrittenCF then
local ww=qZ.CFrame
if (ww.Position-bW.camWrittenCF.Position).Magnitude<1e-3
and ww.LookVector:Dot(bW.camWrittenCF.LookVector)>.9999
and ww.RightVector:Dot(bW.camWrittenCF.RightVector)>.9999 then
qZ.CFrame=ww*bW.camAppliedCF:Inverse()
end
end
if bW.camAppliedFov~=0 and bW.camWrittenFov and VS(qZ.FieldOfView-bW.camWrittenFov)<1e-3 then
qZ.FieldOfView-=bW.camAppliedFov
end
end)
bW.camAppliedCF=nil
bW.camWrittenCF=nil
bW.camAppliedFov=0
bW.camWrittenFov=nil
bW.camRef=nil
end
local function azk(aI)
if aI.reduced or not aI.cameraShake or aI.shake<=0 or aI.camBound then return end
local azl,Wf=pcall(function() return game:GetService("Workspace") end)
if not azl or not Wf or not dJ.BindToRenderStep or type(CFrame)=="nil" then return end
local Gf,Gg="RezHorizon_Pre_"..aI.id,"RezHorizon_Post_"..aI.id
local azm=pcall(function()
local azn=if Enum.RenderPriority and Enum.RenderPriority.First then Enum.RenderPriority.First.Value else 0
local azo=if Enum.RenderPriority and Enum.RenderPriority.Camera then Enum.RenderPriority.Camera.Value else 200
dJ:BindToRenderStep(Gf,azn,function()
We(aI)
end)
dJ:BindToRenderStep(Gg,azo+50,function()
if aI.done or aI.reduced or not aI.camGoalCF then return end
local jX=Wf.CurrentCamera
if not jX then return end
jX.CFrame=jX.CFrame*aI.camGoalCF
aI.camAppliedCF=aI.camGoalCF
aI.camWrittenCF=jX.CFrame
if aI.camGoalFov~=0 then
jX.FieldOfView+=aI.camGoalFov
aI.camAppliedFov=aI.camGoalFov
aI.camWrittenFov=jX.FieldOfView
end
aI.camRef=jX
end)
end)
if azm then
aI.camBound=true
aI.camPre=Gf
aI.camPost=Gg
else
pcall(dJ.UnbindFromRenderStep,dJ,Gf)
pcall(dJ.UnbindFromRenderStep,dJ,Gg)
end
end
local function Wg(jY)
We(jY)
if jY.camBound then
jY.camBound=false
pcall(dJ.UnbindFromRenderStep,dJ,jY.camPre)
pcall(dJ.UnbindFromRenderStep,dJ,jY.camPost)
end
jY.camGoalCF=nil
jY.camGoalFov=0
end

local function azp(ao)
local bX=bv(ao.stage,"SlashLayer",7)
bX.Size=gh(1,1)
bX.Visible=false
ao.slashLayer=bX
if ao.reduced then return end
ao.slashHeat=bv(bX,"SlashHeat",1,VT)
cA("UIGradient",ao.slashHeat,{Rotation=90,Transparency=VY})
ao.slashPlasma=bv(bX,"SlashPlasma",2,qW)
cA("UIGradient",ao.slashPlasma,{Rotation=90,Transparency=VY})
ao.slashMolten=bv(bX,"SlashMolten",3,mJ)
cA("UIGradient",ao.slashMolten,{Transparency=VZ})
ao.slashCore=bv(bX,"SlashCore",4,ez)
ao.shockTop=eA(bX,"ShockTop",5,qW)
ao.shockBottom=eA(bX,"ShockBottom",5,qW)
ao.tipPoint=eA(bX,"TipPoint",6,ez,-54)
ao.tipGlare=eA(bX,"TipGlare",6,ez,17)
ao.impactA=eA(bX,"ImpactCrossA",7,mJ,-62)
ao.impactB=eA(bX,"ImpactCrossB",7,ez,22)
ao.impactH=eA(bX,"ImpactStar",7,ez,0)
ao.impactFlash=bv(bX,"ImpactFlash",9,ez)
ao.impactFlash.Size=UDim2.new(1.4,96,1.4,96)
ao.impactFlash.Visible=false
if ao.lite then return end
ao.detail=bv(bX,"Filings",8)
ao.detail.Size=gh(1,1)
ao.echoes={}
for ra=1,6 do
local Wh=eA(ao.detail,"Wake"..ra,1,if ra%2==0 then qW else mJ)
Wh.Rotation=(if ra%2==0 then 1 else -1)*(.35+ra*.34)
ao.echoes[ra]=Wh
end
ao.sparks={}
for bJ=1,36 do
local Wi=jW(bJ)
local azq=if bJ%2==0 then 1 else -1
local wx=bJ<=16
local Gh=if wx then .5+(Wi-.5)*.14 else .06+Wi*.88
local azr=if bJ%5==0 then ez elseif bJ%4==0 then mI elseif bJ%3==0 then VT else mJ
local Gi=bv(ao.detail,"Spark"..bJ,3,azr)
if bJ%3==0 then cA("UIGradient",Gi,{Transparency=ayT}) end
Gi.Visible=false
local Wj=Gh*hV*2+(if Gh>.5 then FY else 0)
if wx then Wj=hV+jW(bJ+19)*.025 end
ao.sparks[bJ]={
ray=Gi, origin=Gh, born=Wj,
life=.30+jW(bJ+87)*.52,
dx=(if wx then (jW(bJ+188)-.22)*.95 else (jW(bJ+188)-.15)*.72),
dy=azq*(.04+jW(bJ+157)^2*(if wx then .46 else .30)),
len=.014+jW(bJ+81)^2*.11+(if bJ%4==0 then .085 else 0),
weight=if bJ%5==0 then .0055 else .0028,
}
end
end

local function Wk(af)
local Wl=af.viewport.AbsoluteSize
local mM,mN=bu(Wl.X,1),bu(Wl.Y,1)

local Wm=0
for azs,azt in af.glyphs do Wm+=(azt.w100 or 50)+(if azs>1 then 15 else 0) end
local rb=hT(hS(mH(mM*.088,mN*.17,mM*.84*100/bu(Wm,1)),16,112))
af.w,af.h,af.px=mM,mN,rb
for _,mO in af.glyphs do
if mO.label then
mO.w=VR:GetTextSize(mO.char,rb,FX,dK(1e4,1e4)).X
mO.label.TextSize=rb
mO.label.Size=fk(mO.w,hT(rb*1.3))
end
end
af.wordW=Gd(af,.15)
af.clipMax=hT(rb*1.6)

local Wn=mN<300 or mM<420
local Gj=if Wn then 13 else hS(hT(mN*.02),14,16)
local wy=Gj+6
local wz=hT(hS(mH(mM-32,bu(af.wordW*.8,220)),60,460))
local Wo=hT(hS(mN*.045,14,40))
local Wp=wy+10
af.lift=hT((Wo+Wp)*.5)
af.cy=-af.lift
af.hudY=af.cy+af.clipMax*.5+Wo
af.barW=wz
af.line=if Wn then 1 else 2
af.hud.Size=fk(wz,Wp)
af.status.TextSize=Gj
af.status.Size=fk(wz-60,wy)
af.status.Position=fk(0,0)
af.pct.TextSize=Gj
af.pct.Size=fk(56,wy)
af.pct.Position=fk(wz-56,0)
af.track.Position=UDim2.new(.5,0,0,wy+8)


af.span=math.ceil(mM*1.36+96)
af.travel=mN*.5+af.lift+56
af.top.Size=UDim2.new(1.36,96,.78,af.cy+120)
af.bottom.Size=UDim2.new(1.36,96,.78,-af.cy+120)
end

local function Gk(jZ)
if jZ.shaking then
jZ.stage.Position=gh(.5,.5)
jZ.stage.Rotation=0
jZ.stageScale.Scale=1
jZ.shaking=false
end
jZ.camGoalCF=nil
jZ.camGoalFov=0
end

local function azu(bl,mP)
if bl.reduced or bl.shake<=0 or mP<.48 then Gk(bl); return end
local ka=bl.shake*(if bl.lite then .55 else 1)
local cB=mP-(hU+hV)
if cB<0 then

local wA=aS((mP-.48)/(hU+hV-.48))
local Wq=wA*wA*2.4*ka
bl.stage.Position=UDim2.new(.5,wt(Wq*jU(148*mP)),.5,wt(Wq*cY(173*mP)))
bl.stage.Rotation=.28*wA*ka*jU(110*mP)
bl.stageScale.Scale=1+.012*wA*ka
bl.camGoalCF=nil
bl.camGoalFov=0
bl.shaking=true
return
end
if cB>.96 then Gk(bl); return end

local cC=cB-.115
local hW=ka*jV(-6.8*cB)
local hX=if cC<0 then 0 else ka*.68*jV(-7.8*cC)
local Wr=mH(bl.w*.026,28)
local azv=Wr*(hW*cY(68*cB)-hX*cY(88*cC))
local azw=Wr*(hW*.82*jU(89*cB-.7)+hX*.78*cY(64*cC))
local azx=2.8*(hW*cY(44*cB)-hX*.85*cY(54*cC))
local azy=1+ka*(.048*jV(-11*cB)+(if cC<0 then 0 else .024*jV(-12*cC)))
bl.stage.Position=UDim2.new(.5,wt(azv),.5,wt(azw))
bl.stage.Rotation=azx
bl.stageScale.Scale=azy
bl.shaking=true
if bl.camBound then
local azz=FV(2.6*(hW*cY(38*cB)-hX*.9*cY(48*cC)))
local azA=FV(1.4*(hW*jU(54*cB-.5)+hX*.8*cY(42*cC)))
local azB=FV(1.1*(hW*cY(62*cB+.4)-hX*.7*jU(51*cC)))
local azC=.24*(hW*cY(68*cB)-hX*cY(88*cC))
local azD=.18*(hW*jU(89*cB)+hX*cY(64*cC))
bl.camGoalCF=CFrame.new(azC,azD,0)*CFrame.Angles(azA,azB,azz)
bl.camGoalFov=ka*(5.2*jV(-9.5*cB)+(if cC<0 then 0 else 2.6*jV(-10.5*cC)))
end
end

local function azE(aq,azF)
local gj=azF-hU
local Ws=not aq.reduced and gj>=0 and gj<1.12
aq.slashLayer.Visible=Ws
if not Ws then return end
local cZ,Gl,fn=aq.cy,aq.px,aq.span
local da=gj-hV

local Wt=fm((gj-hS(da,0,FY))/(2*hV))
local mQ=fn*Wt
local Gm=mQ-fn*.5
local Gn=(mQ-fn)*.5
local fo=bu(2,Gl*.065)
local mR=if da<0 then 0 else (1-fm(da/.36))^3
local Wu=1-aS((gj-.20)/.36)
local Wv=mH(mQ,fn*.74)
local wB=1-aS((gj-.18)/.24)
local wC=bu(aq.wordW,aq.w*.42)

bV(aq.slashHeat,Gn,cZ,mQ,Gl*(.58+1.65*mR),Wu*.92)
bV(aq.slashPlasma,Gn,cZ,mQ,fo*(4.2+8.8*mR),wB*.95)
bV(aq.slashMolten,Gm-Wv*.5,cZ,Wv,fo*(2.6+4.2*mR),wB)
bV(aq.slashCore,Gn,cZ,mQ,fo*(1.1*Wu+3.1*mR),1-aS((gj-.24)/.36))
bV(aq.tipPoint,Gm,cZ,wC*(.28+.48*mR),fo*.62,wB)
bV(aq.tipGlare,Gm,cZ,wC*(.54+.22*mR),fo*.36,wB)


local hY=if da<0 then 0 else (1-fm(da/.28))^2.5
bV(aq.impactA,0,cZ,wC*(.85+.55*(1-hY)),fo*(.55+.75*hY),hY)
bV(aq.impactB,0,cZ,wC*(.62+.42*(1-hY)),fo*(.40+.55*hY),hY*.92)
bV(aq.impactH,0,cZ,fn*(.55+.45*gi(da/.12)),fo*(1.6+2.8*hY),hY*.95)
local Ww=if da>=0 and da<.095 then .28*(1-fm(da/.095))^2 else 0
aq.impactFlash.Visible=Ww>.004
if aq.impactFlash.Visible then aq.impactFlash.BackgroundTransparency=1-Ww end


local Go=if da<0 then 0 else gi(da/.44)
local Wx=if da<0 then 0 else (1-aS(da/.44))*.88
local Wy=Gl*.22+aq.travel*.92*Go
bV(aq.shockTop,0,cZ-Wy,fn,bu(1,fo*(.9-.6*Go)),Wx)
bV(aq.shockBottom,0,cZ+Wy,fn,bu(1,fo*(.9-.6*Go)),Wx)

if aq.lite or not aq.detail then return end
local kb=mH(aq.wordW*1.15,aq.w*.62)
for mS,azG in aq.echoes do
local rc=fm((gj-mS*.012)/(.26+mS*.034))
local azH=4*rc*(1-rc)
local azI=(Wt-.5)*fn-kb*(1-rc)*(.34+.08*mS)
local azJ=cZ+(if mS%2==0 then 1 else -1)*kb*.006*mS*(.24+1.55*rc)
bV(azG,azI,azJ,fn*(.42+mS*.06)*(1-rc),bu(1,kb*.0032),azH*.95)
end
for _,fp in aq.sparks do
local eB=fm((gj-fp.born)/fp.life)
local mT=fp.ray
mT.Visible=eB>0 and eB<1
if mT.Visible then
local Wz=1-(1-eB)^2
local azK=fp.dx*(1-eB)
local azL=fp.dy*(1-eB)+.11*eB
local azM=(fp.origin-.5)*fn+kb*fp.dx*Wz
local azN=cZ+kb*(fp.dy*Wz+.11*eB*eB)
mT.Rotation=ayw(ayx(azL,azK))
mT.Position=UDim2.new(.5,azM,.5,azN)
mT.Size=fk(bu(2,kb*fp.len*(1-eB)^1.8),bu(1,kb*fp.weight*(1-.5*eB)))
mT.BackgroundTransparency=.04+.96*aS((eB-.10)/.90)
end
end
end

local function WA(F,WB)
local fq=WB-F.start
local aD=if F.finaleAt then WB-F.finaleAt else -1
local wD,gk=F.px,F.cy
local mU,wE,rd,gl,Gp,wF,Gq
if F.reduced then
mU,wE,rd=1,0,.15
gl=aS((fq-.2)/.6)*(1-aS(aD/FZ))
Gp=0
wF=aS(aD/FZ)
F.seam.Visible=false
F.glow.Visible=false
F.edgeTop.Visible=false
F.edgeBottom.Visible=false
F.top.Position=UDim2.new(.5,0,.5,gk)
F.bottom.Position=UDim2.new(.5,0,.5,gk-1)
else

local azO=gi((fq-.6)/1)
mU=VV((fq-1.35)/1.1)
wE=VV((aD-.10)/.58)
local re=aS((aD-.44)/.20)
local WC=gi((aD-hU)/.14)
local WD=gi((aD-(hU+hV+FY+.006))/.11)
local WE=gi((aD-.835)/1.18)
rd=.55-.40*gi((fq-1.5)/1.6)-.08*aS((aD-.10)/.54)
local WF=aS((fq-2.4)/.6)
local WG=aS(aD/.30)
gl=WF*(1-WG)
Gp=8*(1-WF)+6*WG
wF=0


local azP=aS((fq-.6)/.3)*(1-aS(mU/.6))
local azQ=re*(1-aS((aD-.72)/.18))
local WH=bu(azP,azQ)
local Gr=F.wordW*1.25
local WI=if aD<.44 then Gr*azO
else Gr*(1.15-.37*re)+(F.span-Gr*.78)*WC
local azR=2+2.6*re*(1-aS((aD-.61)/.04))
bV(F.seam,0,gk,WI,azR,WH)
bV(F.glow,0,gk,WI*.9,wD*(.30+.85*re),WH*(.30+.58*re))

local azS=F.clipMax*mU*(1-wE)
local Gs=WD*12+WE*F.travel
local WJ=F.wordW*(.05*WD+.095*WE)
local azT=aS(mU/.2)*(1-aS((fq-2.4)/.9))
local azU=aS((aD-.10)/.24)*(1-aS((aD-1.65)/.45))
local WK=bu(azT,azU)*.95
local WL=F.wordW*1.4+(F.span-F.wordW*1.4)*WC
local WM=bu(azS*.5,Gs)
local WN=if aD>=hU then bu(1,3.4*(1-aS((aD-.80)/.46))) else 1
local WO=if aD>=hU+hV and aD<.92 then ez
elseif aD>=.92 and aD<1.26 then mJ
else mI
F.edgeTop.BackgroundColor3=WO
F.edgeBottom.BackgroundColor3=WO
bV(F.edgeTop,WJ,gk-WM,WL,WN,WK)
bV(F.edgeBottom,-WJ,gk+WM,WL,WN,WK)
F.top.Position=UDim2.new(.5,0,.5,gk-Gs)
F.bottom.Position=UDim2.new(.5,0,.5,gk-1+Gs)

local Gt=if aD>=0 then aD/.50 else (fq-2.7)/1.4
if Gt>=0 and Gt<=1 then Gq=(Gt*1.4-.7)*Gd(F,rd) end
end

local WP=F.clipMax*mU*(1-wE)
F.clip.Visible=WP>.5
F.clip.Size=UDim2.new(1,0,0,WP)
F.clip.Position=UDim2.new(.5,0,.5,gk)
local rf=-Gd(F,rd)*.5
for azV,rg in F.glyphs do
if azV>1 then rf+=wD*rd end
local Gu=rg.label
if Gu then
local WQ=if F.reduced then 1 else gi((fq-1.55-rg.order*.07)/.9)
Gu.Position=UDim2.new(.5,rf,.5,(1-WQ)*wD*.6)
Gu.TextTransparency=1-(if F.reduced then gl else WQ)
rg.sheen.Offset=dK(if Gq then (Gq-rf)/rg.w-.5 else -2,0)
rf+=rg.w
else
rf+=wD*.5
end
end

F.hud.Visible=gl>.004
if F.hud.Visible then
F.hud.Position=UDim2.new(.5,0,.5,F.hudY+Gp)
F.status.TextTransparency=1-gl
F.pct.TextTransparency=1-gl
F.track.BackgroundTransparency=1-gl
F.fill.BackgroundTransparency=1-gl
F.tip.BackgroundTransparency=1-gl
F.track.Size=fk(F.barW*(if F.reduced then 1 else gi((fq-2.4)/.9)),F.line)
end
F.top.BackgroundTransparency=wF
F.bottom.BackgroundTransparency=wF
azu(F,aD)
azE(F,aD)
end

local function gm(bY,mV,azW)
if bY.done then return end
bY.done=true
bY.reason=mV
if fl==bY then
fl=nil
h.IntroPlaying=false
end
Wg(bY)
if bY.timeout then pcall(task.cancel,bY.timeout); bY.timeout=nil end
for _,azX in bY.connections do azX:Disconnect() end
table.clear(bY.connections)
if bY.gui and not azW then bY.gui:Destroy() end
local WR=bY.callback
bY.callback=nil
bY.event:Fire(mV)
if h.IntroFinished then h.IntroFinished:Fire(mV) end
task.defer(function() bY.event:Destroy() end)
if WR and mV~="Cancelled" and mV~="Replaced" then task.defer(WR,mV) end
end

local function azY(N,azZ)
local WS=hS(bu(azZ or 0,0),0,.05)
N.clock+=WS
local rh=N.clock
N.value+=(N.target-N.value)*(1-jV(-WS*(if N.reduced then 30 else 6)))
if VS(N.target-N.value)<.001 then N.value=N.target end
if N.ready and not N.finaleAt then
if N.skipped then
N.finaleAt=rh
elseif rh-N.start>=N.minimum and N.value>=N.target then
N.finaleAt=rh+(if N.result=="Timeout" then ayC elseif N.reduced then 0 else ayB)
end
end
local WT=if N.finaleAt then rh-N.finaleAt else -1
if N.sound and not N.soundPlayed and not N.reduced and WT>=hU then
N.soundPlayed=true
N.sound:Play()
end
if WT>=(if N.reduced then FZ else ayD) then gm(N,N.result); return end

if N.status.Text~=N.message then N.status.Text=N.message end
local Gv=mH(if N.result=="Completed" then 100 else 99,hT(N.value*100+.5))
if Gv~=N.shown then N.shown=Gv; N.pct.Text=Gv.."%" end
N.fill.Size=gh(N.value,1)
N.tip.Visible=N.value>.02 and N.value<.999
WA(N,rh)
end

local function wG(dL,Gw)
if dL.done or dL.ready then return end
if dL.timeout then pcall(task.cancel,dL.timeout); dL.timeout=nil end
dL.ready=true
dL.result=Gw
if Gw=="Completed" then
dL.target=1
dL.message=dL.readyText
elseif Gw=="Timeout" then
dL.message=dL.timeoutText
end
end
local function WU(mW,aAa,Gx)
if mW.done or mW.ready then return end
mW.target=mK(aAa,mW.target,mW.target,1)
if type(Gx)=="string" and Gx~="" then mW.message=Gx end
end
local function aAb(wH)
if wH.done then return end
wH.skipped=true
if not wH.ready then wG(wH,"Skipped") end
end
local function WV()
local aAc,aAd=pcall(function() return VQ.ReducedMotionEnabled end)
return aAc and aAd==true
end

local function aAe(p,dM)
local WW=ayv.LocalPlayer
local WX=dM.Parent or h.UIContainer or (WW and WW:FindFirstChildOfClass("PlayerGui"))
if not WX then gm(p,"NoParent"); return end
local aAf=if type(dM.Title)=="string" and dM.Title:find("%S") then dM.Title:upper() else "REZ HUB"

p.gui=cA("ScreenGui",nil,{
Name="RezHub_IntroGui", ResetOnSpawn=false, IgnoreGuiInset=true,
DisplayOrder=mK(dM.DisplayOrder,999,0,100000), ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
})
pcall(function()
p.gui.ScreenInsets=Enum.ScreenInsets.None
p.gui.ClipToDeviceSafeArea=false
end)

local wI=bv(p.gui,"Viewport",1)
wI.Size=gh(1,1)
p.viewport=wI
local cD=bv(wI,"Stage",1)
cD.Size=gh(1,1)
cD.Active=true
cD.Visible=false
p.stage=cD
p.stageScale=cA("UIScale",cD,{Scale=1})

p.top=bv(cD,"Top",1,FW)
p.top.AnchorPoint=dK(.5,1)
p.bottom=bv(cD,"Bottom",1,FW)
p.bottom.AnchorPoint=dK(.5,0)
p.glow=bv(cD,"Glow",2,qW)
cA("UICorner",p.glow,{CornerRadius=UDim.new(.5,0)})
cA("UIGradient",p.glow,{Rotation=90,Transparency=VX})
p.seam=eA(cD,"Horizon",4,ez)
p.edgeTop=eA(cD,"EdgeTop",4,mI)
p.edgeBottom=eA(cD,"EdgeBottom",4,mI)
p.clip=bv(cD,"Aperture",3)
p.clip.ClipsDescendants=true

p.glyphs={}
local WY=0
for wJ in aAf:gmatch(utf8.charpattern) do
local gn={char=wJ}
if wJ:find("%S") then
gn.label=Gc(p.clip,"Glyph",FX,ez,Enum.TextXAlignment.Center)
gn.label.Text=wJ
gn.label.AnchorPoint=dK(0,.5)
gn.label.TextTruncate=Enum.TextTruncate.None
gn.sheen=cA("UIGradient",gn.label,{Color=ayU,Offset=dK(-2,0)})
gn.w100=VR:GetTextSize(wJ,100,FX,dK(1e4,1e4)).X
gn.order=WY
WY+=1
end
table.insert(p.glyphs,gn)
end

p.hud=bv(cD,"Status",5)
p.hud.AnchorPoint=dK(.5,0)
p.status=Gc(p.hud,"Phase",Enum.Font.GothamMedium,ayy,Enum.TextXAlignment.Left)
p.pct=Gc(p.hud,"Percent",Enum.Font.RobotoMono,mI,Enum.TextXAlignment.Right)
p.track=bv(p.hud,"Track",1,ayz)
p.track.AnchorPoint=dK(.5,0)
p.fill=bv(p.track,"Fill",2,mI)
p.fill.AnchorPoint=dK(0,0)
p.fill.Position=fk(0,0)
p.fill.Size=gh(0,1)
p.tip=bv(p.fill,"Tip",3,mJ)
p.tip.AnchorPoint=dK(1,0)
p.tip.Position=gh(1,0)
p.tip.Size=UDim2.new(0,12,1,0)
cA("UIGradient",p.tip,{Transparency=VZ})

azp(p)
azk(p)

if type(dM.SoundId)=="string" and dM.SoundId~="" then
p.sound=cA("Sound",p.gui,{SoundId=dM.SoundId,Volume=mK(dM.Volume,.32,0,1)})
end

table.insert(p.connections,wI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
if not p.done then Wk(p) end
end))
table.insert(p.connections,p.gui.Destroying:Connect(function() gm(p,"Cancelled",true) end))
table.insert(p.connections,p.gui.AncestryChanged:Connect(function(_,aAg)
if aAg==nil then gm(p,"Cancelled",true) end
end))
if not p.reduced then
pcall(function()
table.insert(p.connections,VQ:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
if not p.done and WV() then
p.reduced=true
Wg(p)
Gk(p)
p.slashLayer.Visible=false
end
end))
end)
end
p.gui.Parent=WX
if p.done then return end
p.start=0
p.clock=0
Wk(p)
WA(p,0)
cD.Visible=true

table.insert(p.connections,dJ.Heartbeat:Connect(function(aAh)
if p.done then return end
if not p.gui.Parent then gm(p,"Cancelled",true); return end
local aAi,aAj=pcall(azY,p,aAh)
if not aAi then
warn("[RezIntro] "..tostring(aAj))
gm(p,"Error")
end
end))
p.timeout=task.delay(mK(dM.Timeout,25,1,300),function()
p.timeout=nil
wG(p,"Timeout")
end)
function p.check()
if p.done or p.ready or not p.manualDone then return end
if dM.SkipChecks or game:IsLoaded() then
wG(p,"Completed")
elseif not p.waiting then
p.waiting=true
p.message=dM.GameStatus or "Loading scene"
table.insert(p.connections,game.Loaded:Connect(function() wG(p,"Completed") end))
end
end
p.check()
end

function h:SetIntroProgress(aAk,aAl)
if fl then WU(fl,aAk,aAl) end
end
function h:CompleteIntro()
if fl and fl.check then fl.manualDone=true; fl.check() end
end
function h:PlayIntro(ri,WZ)
if type(ri)=="function" then WZ=ri; ri={} end
local eC=if type(ri)=="table" then ri else {}
local Xa=WZ or eC.OnComplete
local Xb=eC.ReducedMotion==true or WV()
local Gy=Instance.new("BindableEvent")
VU+=1
local db={
id=VU, event=Gy, callback=if type(Xa)=="function" then Xa else nil,
connections={}, value=0, target=0, manualDone=eC.ManualReady~=true, reduced=Xb,
lite=eC.Quality=="Lite", shake=mK(eC.ShakeIntensity,1,0,2),
cameraShake=eC.CameraShake~=false, camAppliedFov=0, camGoalFov=0,
message=eC.Status or "Loading", readyText=eC.ReadyText or "Ready",
timeoutText=eC.TimeoutText or "Timed out",
minimum=if Xb then ayE else bu(ayA,mK(eC.MinDuration,0,0,30)),
}
local kc={Finished=Gy.Event}
function kc:SetProgress(aAm,aAn) WU(db,aAm,aAn) end
function kc:Complete()
if not db.done and db.check then db.manualDone=true; db.check() end
end
function kc:Wait()
if db.done then return db.reason end
return Gy.Event:Wait()
end
function kc:Destroy() gm(db,"Cancelled") end
function kc:Skip() aAb(db) end

local Xc=fl
fl=db
h.IntroPlaying=true
if Xc then gm(Xc,"Replaced") end
local aAo,aAp=pcall(aAe,db,eC)
if not aAo then
warn("[RezIntro] "..tostring(aAp))
gm(db,"Error")
end
kc.Gui=db.gui
return kc
end
h.RunIntro=h.PlayIntro
end


local Xd = (function()
local Gz = {}
local ar, w = Color3.fromRGB, UDim2.fromOffset
local go = UDim2.fromScale(1, 1)
local o = {
white = ar(246, 249, 255), text = ar(221, 226, 237), muted = ar(170, 181, 202),
panel = ar(26, 29, 37), surface = ar(37, 41, 53), border = ar(70, 79, 99),
discord = ar(83, 96, 222), mist = ar(152, 210, 255), night = ar(12, 20, 37),
moon = ar(109, 179, 255), sun = ar(255, 218, 145), music = ar(76, 225, 147),
live = ar(255, 127, 141), idle = ar(255, 193, 87), offline = ar(145, 154, 174),
monoBg = ar(10, 10, 10), monoSurface = ar(26, 26, 26), monoBorder = ar(92, 92, 92),
monoMuted = ar(176, 176, 176), monoWhite = ar(245, 245, 245)
}
local Xe = {
'◈', '◇', '✦', '✧', '❖', '⌬', '⍟', '⌘', '⟁', '⟐',
'∆', '∇', 'Ω', 'Ψ', 'Ξ', 'Σ', 'Φ', 'Λ', 'Ж', 'Я',
'Д', 'Ф', 'Ш', 'Ϟ', '҂', '‡', '§', '¤', '¥', 'Ø',
'Æ', 'Ð', 'Þ', 'ß', '†', '∞', '≠', '≈', '≡', '⊕',
'⊗', '⊘', '☉', '☽', '☾', '★', '☆', '☥', '⚶', '⛨'
}
local function Xf(Xg, aAq)
local Xh = aAq or 10
local aAr = #Xe
local Xi = table.create(Xh)
for GA = 1, Xh do
local aAs = ((Xg * 7 + GA * 13 + (Xg * GA) % 19) % aAr) + 1
Xi[GA] = Xe[aAs]
end
return table.concat(Xi)
end
local GB = 'rbxasset://fonts/families/GothamSSm.json'
local function fr(aAt, aAu) return e.GetActiveLocale() == 'en' and aAu or aAt end
local function bb(aAv, Xj)
return dI('UICorner', {CornerRadius = Xj and UDim.new(0, Xj) or UDim.new(1, 0), Parent = aAv})
end
local function rj(aAw, aAx, aAy)
return dI('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = aAx, Transparency = aAy, Thickness = 1, Parent = aAw})
end
local function aE(aAz, aAA, aAB, aAC, Xk, aAD)
return dI('Frame', {Name = aAA, BackgroundTransparency = Xk and 0 or 1, BackgroundColor3 = Xk or o.white,
Size = aAB, Position = aAC or w(0, 0), ZIndex = aAD or 1, Parent = aAz})
end
local function dc(aAE, aAF, aAG, Xl, aAH, aAI)
return dI('TextLabel', {Name = aAF, Text = aAG, RichText = false, BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, Xl + 6), TextXAlignment = Enum.TextXAlignment.Left,
TextSize = Xl, TextColor3 = aAH, TextTruncate = Enum.TextTruncate.AtEnd,
FontFace = Font.new(GB, aAI or Enum.FontWeight.Medium), ZIndex = 3, Parent = aAE})
end
local function cE(aAJ, aAK, aAL, aAM, aAN)
return dI('ImageLabel', {Name = aAK, BackgroundTransparency = 1, Size = aAL,
Position = aAM or w(0, 0), ScaleType = Enum.ScaleType.Crop, ZIndex = aAN or 1, Parent = aAJ})
end
local function kd(GC, aAO, aAP)
h.Utilities.Icons:SetIcon(GC, aAO)
GC.ScaleType, GC.ImageColor3 = Enum.ScaleType.Fit, aAP
end
local function GD(aAQ, aAR, aAS, aAT)
local Xm = dI('TextButton', {Name = aAR, AutoButtonColor = true, BackgroundColor3 = aAS,
Text = aAT or '', TextSize = 14, TextColor3 = o.white, Selectable = true,
FontFace = Font.new(GB, Enum.FontWeight.SemiBold), Parent = aAQ})
bb(Xm, 8)
return Xm
end
local function hZ(aAU, Xn, aAV, Xo)
local Xp = {}
for Xq, aAW in ipairs(Xn) do Xp[Xq] = ColorSequenceKeypoint.new((Xq - 1) / (#Xn - 1), aAW) end
local Xr = dI('UIGradient', {Color = ColorSequence.new(Xp), Rotation = aAV or 0, Parent = aAU})
if Xo then
local Xs = {}
for aAX, Xt in ipairs(Xo) do Xs[aAX] = NumberSequenceKeypoint.new(Xt[1], Xt[2]) end
Xr.Transparency = NumberSequence.new(Xs)
end
return Xr
end
local function wK(aAY)
local Xu = getcustomasset or getsynasset
if typeof(Xu) ~= 'function' or typeof(isfile) ~= 'function' then return '' end
if not cj.fetch('profile') then return '' end
local Xv = cj.path('profiles/' .. aAY)
local aAZ, GE = pcall(function() return isfile(Xv) and Xu(Xv) end)
if aAZ and typeof(GE) == 'string' and GE ~= '' then return GE end
return ''
end
local function wL(aBa, aBb)
return o.panel:Lerp(aBa, aBb)
end
local function Xw(rk)
local GF = rk.R * 0.21 + rk.G * 0.72 + rk.B * 0.07
return GF < 0.7 and rk:Lerp(o.white, (0.7 - GF) / (1 - GF)) or rk
end
local function aBc(Xx, aBd)
Xx.AutomaticSize = Enum.AutomaticSize.Y
return dI('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, aBd), Parent = Xx})
end
local function Xy(aBe)
local Xz = math.floor(math.max(0, aBe) / 1000)
local GG = math.floor(Xz / 60)
return (GG >= 60 and (math.floor(GG / 60) .. ':') or '') .. string.format('%02d:%02d', GG % 60, Xz % 60)
end
local function aBf(aBg, bc, aBh)
local aBi = {
[0] = {fr('Đang chơi', 'Playing'), 'gamepad-2', o.mist},
[1] = {fr('Đang phát trực tiếp', 'Streaming'), 'radio', o.live},
[2] = {fr('Đang nghe', 'Listening'), 'music-2', o.music},
[3] = {fr('Đang xem', 'Watching'), 'film', o.mist},
[5] = {fr('Đang thi đấu', 'Competing'), 'star', o.sun}
}
local wM = aBi[bc.kind] or {fr('Hoạt động', 'Activity'), 'activity', o.mist}
local mX = wM[3]
local wN = bc.name
local dd = bc.details or ''
local fs = bc.state or ''
if bc.spotify then
wM[1] = fr('Đang nghe Spotify', 'Listening on Spotify')
wN = dd ~= '' and dd or 'Spotify'
dd, fs = fs:gsub('; ', ', '), bc.album or ''
end
if bc.partySize and bc.partyMax and bc.partyMax >= bc.partySize and bc.partyMax > 1 then
fs = fs .. (fs ~= '' and '   ' or '') .. string.format('%d/%d', bc.partySize, bc.partyMax)
end
if dd == wN then dd = '' end
if dd == '' then dd, fs = fs, '' end
local ke, rl = bc.startMs, bc.endMs
local rm = ke and ke > 0
local ia = rm and rl and rl > ke
local XA = fs ~= '' and fs ~= dd
local rn = (XA and 96 or dd ~= '' and 80 or 72) + (ia and 12 or 0)
local gp = aE(aBg, 'DiscordActivityBox', UDim2.new(1, 0, 0, rn), nil, wL(mX, 0.065))
gp.LayoutOrder = aBh
bb(gp, 8)
rj(gp, mX, 0.85)
local ib = aE(gp, 'ActivityArtwork', w(48,48), w(12, math.floor((rn - 48 - (ia and 10 or 0))/2)), wL(mX, 0.13))
bb(ib, 8)
local XB = bc.kind == 0 and string.lower(wN):match('^%s*roblox%s*$') ~= nil
local GH = XB and 30 or 24
local ro = cE(ib, 'ActivityIcon', w(GH,GH), w(0,0))
if XB then
ib.BackgroundColor3 = ar(38, 82, 202)
kd(ro, 'roblox', o.white)
else
kd(ro, wM[2], mX)
end
if bc.largeImageUrl and bc.largeImageUrl ~= '' then
local rp = cE(ib, 'LargeImage', go, nil, 2)
bb(rp, 8)

local function XC()
ro.Visible = rp.Image == '' or not rp.IsLoaded
end
rp:GetPropertyChangedSignal('IsLoaded'):Connect(XC)
e.ApplyImageSource(rp, bc.largeImageUrl)
XC()
end
if bc.smallImageUrl then
local XD = cE(ib, 'SmallImage', w(20,20), w(32,32), 3)
bb(XD)
e.ApplyImageSource(XD, bc.smallImageUrl)
end
local kf = aE(gp, 'ActivityText', UDim2.new(1,-84,1,0), w(72,0))
local GI = dc(kf, 'Kind', wM[1], 12, mX, Enum.FontWeight.SemiBold)
GI.Position = w(0,8)
local XE = dc(kf, 'ActivityTitle', wN, 14, o.white, Enum.FontWeight.Bold)
XE.Position = w(0,dd == '' and 32 or 26)
local GJ, GK
if dd ~= '' then GJ = dc(kf,'Details',dd,12,o.text) end
if XA then GK = dc(kf,'State', fs,12,o.muted) end
local rq = dc(kf,'Timestamp','',12,o.muted)
rq.Visible = rm == true
local GL
if ia then
local XF = aE(gp, 'Duration', UDim2.new(1,-24,0,3), UDim2.new(0,12,1,-10), o.border)
GL = aE(XF, 'Progress', UDim2.fromScale(0,1), nil, mX)
bb(XF); bb(GL)
end
local wO = false
local function XG()
local GM = gp.AbsoluteSize.X
local cF = GM < 260
wO = not cF and GM < (ia and 320 or 264)
local GN = cF and 54 or dd ~= '' and 26 or 32
local kg = cF and 32 or 48
gp.Size = UDim2.new(1,0,0,cF and (rn + 28) or rn)
ib.Size = w(kg,kg)
ib.Position = w(12,cF and 12 or math.floor((rn - 48 - (ia and 10 or 0))/2))
local wP = math.min(GH, kg-10)
ro.Size = w(wP,wP)
ro.Position = w((kg-wP)/2,(kg-wP)/2)
local XH = ib:FindFirstChild('SmallImage')
if XH then XH.Position = w(kg-16,kg-16) end
kf.Position = w(cF and 12 or 72,0)
kf.Size = UDim2.new(1,cF and -24 or -84,1,0)
local aBj = not rm and 0 or wO and 62 or ia and 114 or 76
GI.Position = w(cF and 40 or 0,cF and not rm and 18 or 8)
GI.Size = UDim2.new(1,cF and -40 or -aBj,0,18)
rq.TextXAlignment = cF and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
rq.Position = cF and w(40,26) or w(0,8)
rq.Size = UDim2.new(1,cF and -40 or 0,0,18)
if cF and GM < 176 then wO = true end
XE.Position = w(0,GN)
if GJ then GJ.Position = w(0,GN+20) end
if GK then GK.Position = w(0,GN+38) end
end
gp:GetPropertyChangedSignal('AbsoluteSize'):Connect(XG)
XG()
if not rm then return end
return function(aBk)
local wQ = math.max(0, aBk - ke)
if ia then
wQ = math.min(wQ, rl - ke)
GL.Size = UDim2.fromScale(wQ / (rl - ke), 1)
end
rq.Text = Xy(wQ) .. ((ia and not wO) and (' / ' .. Xy(rl-ke)) or '')
end
end
function Gz.owner(aBl, GO, aBm, aBn)
local GP = ew.IsMobile
local wR, rr, ic = GP and 12 or 16, GP and 88 or 112, GP and 64 or 76
local GQ = aE(aBl, 'RezDiscordProfileWrap', UDim2.new(1,0,0,rr+128))
GQ.LayoutOrder = 1
local gq = aE(GQ, 'RezDiscordProfileCard', go, nil, o.panel)
bb(gq, 12)
local aBo = rj(gq, o.border, 0.5)
local aBp = hZ(gq, {o.panel, o.panel}, 90)
gq.BackgroundColor3 = Color3.new(1,1,1)
local wS = aE(gq, 'ProfileBannerWrap', UDim2.new(1,0,0,rr), nil, o.surface)
bb(wS, 12)
local XI = cE(wS, 'ProfileBannerImage', go)
bb(XI,12)
local XJ = dI('ImageLabel',{Name = 'DiscordProfileEffect', Size = go, BackgroundTransparency = 1,
ImageTransparency = 0.36, ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = wS})
bb(XJ,12)
local XK = aE(wS, 'Scrim', UDim2.new(1,0,0,56), UDim2.new(0,0,1,-56), o.panel, 3)
hZ(XK, {o.white,o.white}, 90, {{0,1},{0.68,0.55},{1,0}})
local rs = aE(gq, 'ProfileAvatarRing', w(ic,ic), w(wR,rr - math.floor(ic*0.54)), o.panel, 5)
bb(rs)
local XL = cE(rs, 'Avatar', UDim2.new(1,-8,1,-8), w(4,4))
bb(XL)
local XM = cE(rs, 'Decoration', UDim2.fromScale(1.18,1.18), UDim2.fromScale(-0.09,-0.09), 2)
XM.ScaleType = Enum.ScaleType.Fit
local GR = aE(rs, 'StatusRing', w(20,20), UDim2.new(1,-21,1,-21), o.panel, 4)
bb(GR)
local GS = aE(GR, 'Status', w(12,12), w(4,4), o.offline)
bb(GS)
local aBq = {online=o.music, idle=o.idle, dnd=o.live, offline=o.offline}
local mY = aE(gq, 'ProfileContentStack', UDim2.new(1,-2*wR,0,0), w(wR,rr+4),nil,3)
local XN = aBc(mY, 8)
local rt = dI('Frame', {Name = 'ProfileHeaderRow', BackgroundTransparency = 1, Size = UDim2.new(1,0,0,36), LayoutOrder = 1, Parent = mY})
local dN = aE(rt, 'BadgesPill', w(0,26), w(0,0), o.night, 4)
dN.BackgroundTransparency = 0.14
dN.Visible = false
bb(dN,8)
local ru = ic + 12
local id = dc(rt, 'DisplayName', 'riz beo', 20, o.white, Enum.FontWeight.Bold)
id.Position = w(ru,0)
local aBr = hZ(id, {o.white, o.white})
local ft = {}
local wT = 8
local function wU()
local XO = rt.AbsoluteSize.X
local XP = XO < ic + 178
ru = XP and 0 or ic + 12
local GT = XP and math.ceil(ic * .46) + 6 or 4
local wV = math.max(0,XO-ru)
local aBs = #ft == 0 and 0 or (wV >= 240 and 106 or wV >= 160 and 66 or 46)
local XQ = math.max(0,wV-aBs)
id.Position,id.Size = w(ru,GT),w(XQ,26)
local XR = math.min(XQ, math.ceil(id.TextBounds.X)) + 8
local GU = wV-XR
local ie = math.min(#ft,wT)
if ie < #ft or 12+ie*20 > GU then
ie = math.clamp(math.floor((GU-38)/20),0,ie)
end
local GV = #ft-ie
local XS = 12+ie*20+(GV>0 and 26 or 0)
dN.Visible = #ft>0 and XS<=GU
dN.Size = w(XS,26)
dN.Position = w(ru+XR,GT)
rt.Size = UDim2.new(1,0,0,math.max(GT+26,math.ceil(ic*.46)))
for XT=1,wT do
local XU=dN:FindFirstChild('Mark'..XT)
if XU then XU.Visible=XT<=ie end
end
local wW=dN:FindFirstChild('More')
if wW then
wW.Visible=GV>0
wW.Text,wW.Position='+'..GV,w(8+20*ie,4)
end
end
rt:GetPropertyChangedSignal('AbsoluteSize'):Connect(wU)
id:GetPropertyChangedSignal('TextBounds'):Connect(wU)
local function XV(aBt, aBu, aBv)
local kh = dc(mY,aBt,'',14,aBv)
kh.TextWrapped, kh.TextTruncate = true, Enum.TextTruncate.None
kh.LayoutOrder, kh.Size, kh.AutomaticSize = aBu,UDim2.new(1,0,0,0),Enum.AutomaticSize.Y
kh.Visible = false
return kh
end
local wX = XV('StatusBubble',2,o.mist)
local wY = XV('ProfileBioLabel',3,o.text)
wY.RichText = true
local mZ = aE(mY,'ProfileActions',UDim2.new(1,0,0,44))
mZ.LayoutOrder = 1000
local na = GD(mZ,'CopyId', o.surface)
local nb = GD(mZ,'OpenDiscord', o.discord)
na.Size, nb.Size = UDim2.new(0.4,-4,1,0), UDim2.new(0.6,-4,1,0)
nb.Position = UDim2.new(0.4,4,0,0)
local function GW()
na.Text = fr('Sao chép ID','Copy ID')
nb.Text = fr('Hồ sơ Discord','Discord profile')
end
GW()
na.Activated:Connect(function()
if e.CopyToClipboard(GO) then
na.Text = fr('Đã chép','Copied')
task.delay(1.6,function() if na.Parent then GW() end end)
else
h:Notify({Title='Discord ID', Content=GO, Duration=4})
end
end)
nb.Activated:Connect(function() aBm('https://discord.com/users/' .. GO, 'Discord') end)
local function XW()
GQ.Size = UDim2.new(1,0,0,rr+4+XN.AbsoluteContentSize.Y+wR)
end
XN:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(XW)
local function XX()
local wZ = mZ.AbsoluteSize.X < 264
mZ.Size = UDim2.new(1,0,0,wZ and 96 or 44)
na.Size = wZ and UDim2.new(1,0,0,44) or UDim2.new(0.4,-4,1,0)
nb.Size = wZ and UDim2.new(1,0,0,44) or UDim2.new(0.6,-4,1,0)
nb.Position = wZ and w(0,52) or UDim2.new(0.4,4,0,0)
end
mZ:GetPropertyChangedSignal('AbsoluteSize'):Connect(XX)
wU()
XX()
XW()

local function rv(nc, aBw)
local rw = aBw or ''
if nc:GetAttribute('Source') == rw and (rw == '' or nc.IsLoaded) then return end
nc:SetAttribute('Source', rw)
nc.Visible = rw ~= ''
if nc.Visible then e.ApplyImageSource(nc, rw) end
end
local xa, GX = {}, nil
local function XY()
local aBx = DateTime.now().UnixTimestampMillis
for _, aBy in ipairs(xa) do aBy(aBx) end
end
local function XZ()
for _, Ya in ipairs(mY:GetChildren()) do
if Ya.Name == 'DiscordActivityBox' then Ya:Destroy() end
end
table.clear(xa)
GX = nil
end
local function aBz(aBA)
return (aBA or ''):gsub('&','&amp;'):gsub('<','&lt;'):gsub('>','&gt;'):gsub('%*%*(.-)%*%*','<b>%1</b>')
end
local function aBB(bK)
if not gq.Parent then return end
GW()
if not bK then
XZ()
wX.Visible = false
GS.BackgroundColor3 = o.offline
return
end
rv(XL,bK.avatarUrl)
rv(XI,bK.bannerUrl)
rv(XM,bK.decorationUrl)
rv(XJ,bK.profileEffectUrl)
local GY = bK.themeColors or {}
local xb = wL(GY[1] or o.moon,0.135)
aBp.Color = ColorSequence.new(xb, wL(GY[2] or o.panel,0.035))
rs.BackgroundColor3, GR.BackgroundColor3, XK.BackgroundColor3 = xb,xb,xb
aBo.Color = o.border:Lerp(GY[1] or o.border,0.28)
GS.BackgroundColor3 = aBq[bK.status] or o.offline
id.Text = bK.displayName
id.FontFace = aBn[bK.displayNameFontId] or Font.new(GB, Enum.FontWeight.Bold)
local Yb = bK.displayNameColors or {}
local Yc = Yb[1] or bK.displayNameColor or o.white
aBr.Color = ColorSequence.new(Xw(Yc),Xw(Yb[2] or Yc))
wX.Text = bK.customStatus or ''
wX.Visible = wX.Text ~= ''
wY.Text = aBz(bK.bio)
wY.Visible = wY.Text ~= ''
ft = bK.badges or {}
local GZ = math.min(#ft,wT)
for rx = 1,wT do
local nd = dN:FindFirstChild('Mark' .. rx)
if rx <= GZ then
nd = nd or cE(dN,'Mark' .. rx, w(16,16),w(8+(rx-1)*20,5))
nd.ScaleType = Enum.ScaleType.Fit
rv(nd,ft[rx].iconUrl)
elseif nd then nd:Destroy() end
end
local ki = dN:FindFirstChild('More')
if #ft > 0 then
ki = ki or dc(dN,'More','',12,o.text)
ki.Text, ki.Position, ki.Size = '+' .. (#ft-GZ),w(8+20*GZ,4),w(28,18)
elseif ki then ki:Destroy() end
wU()
local Yd = (bK.activities and bK.activities[1]) or bK.playing
local Ye = Yd and {Yd} or {}
local Yf = e.GetActiveLocale() .. game:GetService('HttpService'):JSONEncode(Ye)
if GX ~= Yf then
XZ()
GX = Yf
for aBC, aBD in ipairs(Ye) do
local Yg = aBf(mY,aBD,4+aBC)
if Yg then xa[#xa+1] = Yg end
end
end
XY()
end
return gq,aBB,XY
end
function Gz.player(Ha, aBE, fu)
fu = typeof(fu) == 'table' and fu or {}
local ne = game:GetService('Players').LocalPlayer
if not ne then return end
local bd = fu.ProfileMonochrome == true
local Yh = fu.UnicodeMorphName == true
local ry = typeof(fu.Tier) == 'string' and fu.Tier or ''
local eD = ry:lower() == 'premium' or ry:lower() == 'vip'
if ry == '' then
pcall(function() eD = ne.HasRobloxSubscription == true end)
if not eD then pcall(function() eD = ne.MembershipType == Enum.MembershipType.Premium end) end
end
local gr = bd and o.monoWhite or (eD and o.sun or o.mist)
local nf = bd and o.monoBg or o.night
local be = aE(Ha.Container,'RezHomeWelcomeCard',UDim2.new(1,0,0,184),nil,nf)
be.LayoutOrder, be.ClipsDescendants = 0,true
bb(be,12)
local xc = cE(be,'Nightfall',go)
local Yi = typeof(fu.ProfileBackground) == 'string' and fu.ProfileBackground ~= '' and fu.ProfileBackground or (bd and 'nightfall_bw.png' or 'nightfall.png')
local xd = wK(Yi)
if xd == '' and Yi ~= 'nightfall.png' then
xd = wK('nightfall.png')
end
xc.Image = xd
if bd then
xc.ImageColor3 = ar(185, 185, 185)
xc.ImageTransparency = xd ~= '' and 0.35 or 1
end
bb(xc,12)
local Yj = aE(be,'Dusk',go,nil,nf,2)
bb(Yj,12)
hZ(Yj,{o.white,o.white},0,{{0,0.015},{0.34,0.09},{0.63,0.44},{1,0.78}})
local Yk = aE(be,'Horizon',go,nil,nf,3)
bb(Yk,12)
hZ(Yk,{o.white,o.white},90,{{0,0.78},{0.55,0.9},{1,0.15}})
local aBF = rj(be,Color3.new(1,1,1),0.08)
local Hb = bd and ar(64,64,64) or (eD and ar(114,89,57) or ar(48,72,105))
local aBG = dI('UIGradient',{Rotation=0,Color=ColorSequence.new({
ColorSequenceKeypoint.new(0,o.white),ColorSequenceKeypoint.new(0.045,gr),
ColorSequenceKeypoint.new(0.24,Hb),ColorSequenceKeypoint.new(0.88,Hb),
ColorSequenceKeypoint.new(1,Hb)
}),Parent=aBF})
local Yl = {}
for xe = 1,4 do
local Ym = xe % 2 == 1
local aBH = {w(12,0), UDim2.new(1,-1,0,12), UDim2.new(0,12,1,-1), w(0,12)}
local Yn = aE(be,'RimLight'..xe,Ym and UDim2.new(1,-24,0,1) or UDim2.new(0,1,1,-24),aBH[xe],o.white,10)
local aBI = hZ(Yn,{gr,o.white,gr},Ym and 0 or 90,{{0,1},{0.28,0.92},{0.5,0.06},{0.72,0.92},{1,1}})
Yl[xe] = {Yn,aBI}
end
local function aBJ(aBK)
local Yo, Yp = math.max(be.AbsoluteSize.X-24,1), math.max(be.AbsoluteSize.Y-24,1)
local rz = (Yo+Yp)*2
local Yq = ((aBK/8.5+0.18)%1)*rz
for Yr, Ys in ipairs(Yl) do
local Hc = Yr%2==1 and Yo or Yp
local Hd = (Yq + rz*0.5) % rz - rz*0.5
if Hd < -Hc*0.5 then Hd += rz end
local Yt = Hd / Hc - 0.5
local Yu = math.abs(Yt) <= 0.9
Ys[1].Visible = Yu
if Yu then
local Yv = (Yr>2 and -1 or 1)*Yt
Ys[2].Offset = Vector2.new(Yv,Yv)
end
Yq -= Hc
end
end
local ng = aE(be,'Portrait',w(164,164),UDim2.new(1,-4,1,4),nil,4)
ng.AnchorPoint = Vector2.new(1,1)
local aBL = string.format('rbxthumb://type=AvatarBust&id=%d&w=420&h=420',ne.UserId)
if eD and not bd then
local Yw = cE(ng,'CelestialArc', UDim2.fromScale(1.32,1.32),UDim2.fromScale(-0.16,-0.19),1)
Yw.Image = wK('halo.png')
Yw.ImageTransparency = 0.07
end
local Yx = aE(ng,'AvatarImages',go,nil,nil,2)

for aBM, Yy in ipairs({-4,-2,2,4,0}) do
local He = Yy == 0
local rA = cE(Yx,He and 'WelcomeAvatar' or 'SoftEdge',go,w(Yy,0),aBM)
rA.Image, rA.ScaleType = aBL, Enum.ScaleType.Fit
rA.ImageTransparency = He and 0 or 0.83
if bd then rA.ImageColor3 = o.monoWhite end
hZ(rA,{o.white,o.white},0,He and {{0,1},{0.15,0.69},{0.37,0},{1,0}}
or {{0,1},{0.15,0.08},{0.34,0.85},{0.44,1},{1,1}})
end
local Hf = cE(ng,'HiddenAvatarIcon',w(48,48),UDim2.new(0.5,-24,0.5,-24),2)
kd(Hf,'user-round',bd and o.monoMuted or o.muted)
Hf.Visible = false
local rB = aE(be,'WelcomeLeft',UDim2.new(0.60,0,1,0),w(16,16),nil,7)
local aBN = dc(rB,'Greeting','',12,gr,Enum.FontWeight.SemiBold)
local nh = dc(rB,'DisplayName','',24,bd and o.monoWhite or o.white,Enum.FontWeight.Bold)
local xf = dc(rB,'Username','',14,bd and o.monoMuted or o.text)
if eD and not bd then hZ(nh,{o.white, o.sun, o.white},12) end
nh.Position, xf.Position = w(0,24),w(0,56)
local xg = aE(be,'Privacy',UDim2.new(1,-32,0,44),UDim2.new(0,16,1,-56),nil,8)
local aBO = bd and o.monoSurface or (eD and ar(65,49,30) or ar(27,47,77))
local kj = aE(xg,'Membership',w(106,32),w(0,6),aBO)
bb(kj,8)
rj(kj,gr,0.63)
local xh = cE(kj,'Emblem',w(16,16),w(10,8))
kd(xh,eD and 'crown' or 'sparkles',gr)
local rC = dc(kj,'Tier','',12,gr,Enum.FontWeight.Bold)
rC.Position, rC.Size = w(32,6),UDim2.new(1,-36,0,20)
local function Yz(aBP,aBQ)
local rD = GD(xg,aBP,nf)
rD.BackgroundTransparency = 0.26
rj(rD,bd and o.monoBorder or o.mist,bd and 0.45 or 0.78)
local YA = cE(rD,'Icon',w(16,16),w(12,14),2)
kd(YA,aBQ,bd and o.monoWhite or o.text)
local Hg = dc(rD,'Label','',12,bd and o.monoWhite or o.text)
Hg.Position,Hg.Size = w(34,0),UDim2.new(1,-38,1,0)
return rD,YA,Hg
end
local Hh, aBR, aBS = Yz('ToggleName','eye-off')
local Hi, aBT, aBU = Yz('ToggleAvatar','user')
local kk, kl = false,false
local Hj = 0
local function YB()
if kk then
nh.Text = e.Translate('HiddenUser')
xf.Text = '@hidden'
elseif Yh then
nh.Text = Xf(Hj, 10)
xf.Text = '@' .. Xf(Hj + 17, 7)
else
nh.Text = ne.DisplayName
xf.Text = '@' .. ne.Name
end
end
local function xi()
aBN.Text = e.Translate('WelcomeBack')
YB()
Yx.Visible,Hf.Visible = not kl,kl
rC.Text = ry ~= '' and ry or e.Translate(eD and 'TierPremium' or 'TierFree')
aBS.Text,aBU.Text = e.Translate('HideNameBtn'),e.Translate('HideAvatarBtn')
Hh.BackgroundColor3 = kk and (bd and o.monoSurface or o.surface) or nf
Hi.BackgroundColor3 = kl and (bd and o.monoSurface or o.surface) or nf
kd(aBR,kk and 'eye' or 'eye-off',kk and gr or (bd and o.monoWhite or o.text))
kd(aBT,kl and 'eye' or 'user',kl and gr or (bd and o.monoWhite or o.text))
end
Hh.Activated:Connect(function() kk = not kk; xi() end)
Hi.Activated:Connect(function() kl = not kl; xi() end)
e.AddSignal(h.LanguageChanged,xi)
xi()
local xj = false
local function YC()
local fv = be.AbsoluteSize.X
xj = fv < 240
local xk = fv < 368
local ni = fv < 280 and 12 or 16
local gs = fv < 240
local YD = gs and 246 or xk and 202 or 184
local rE = math.min(math.floor(fv * (xk and 0.46 or 0.40)),YD)
be.Size = UDim2.new(1,0,0,YD)
rB.Position = w(ni,16)
rB.Size = w(gs and fv - 2*ni or math.max(72,fv - ni - math.floor(rE*0.90)),94)
nh.TextSize = xk and 20 or 24
if gs then rE = math.min(rE, math.max(60,fv - 108),100) end
ng.Size = w(rE,rE)
ng.Position = UDim2.new(1,0,1,xk and -48 or 4)
xg.Position, xg.Size = UDim2.new(0,ni,1,-56),UDim2.new(1,-2*ni,0,44)
local rF = fv - 2*ni
local Hk = (gs and rF < 160) or (not gs and rF < 270)
local Hl = gs and -8 or math.clamp(rF - 104,76,108)
local Hm = Hk and (gs and math.max(44,math.floor((rF-8)/2)) or 44) or math.min(80,math.floor((rF-Hl-16)*0.5))
kj.Size = w(gs and math.min(104,math.max(84,fv-88)) or Hl,32)
kj.Position = w(0,gs and -68 or 6)
xh.Visible = kj.Size.X.Offset >= 100
rC.Position = w(xh.Visible and 32 or 8,6)
rC.Size = UDim2.new(1,xh.Visible and -36 or -12,0,20)
for aBV,xl in ipairs({Hh,Hi}) do
xl.Size = w(Hm,44)
xl.Position = w(Hl+8+(aBV-1)*(Hm+8),0)
xl:FindFirstChild('Label').Visible = not Hk
xl:FindFirstChild('Icon').Position = w(Hk and math.floor((Hm-16)/2) or 10,14)
end
end
be:GetPropertyChangedSignal('AbsoluteSize'):Connect(YC)
YC()
local YE = wK('butterfly.png')
local YF = {}
if YE ~= '' then
for nj,rG in ipairs({{0.53,0.21,25},{0.62,0.56,17},{0.93,0.20,19},{0.45,0.48,12},{0.92,0.81,28}}) do
local nk = cE(be,'Butterfly' .. nj,w(rG[3],rG[3]*0.75),nil,nj==5 and 6 or 3)
nk.Image, nk.ImageColor3 = YE, bd and (nj%2==1 and o.monoWhite or o.monoMuted) or (eD and nj%2==1 and o.sun or o.white)
nk.AnchorPoint = Vector2.new(0.5,0.5)
nk.ScaleType = Enum.ScaleType.Stretch
if nj==4 then nk.ImageTransparency = 0.3 end
YF[nj] = {img=nk,x=rG[1],y=rG[2],size=rG[3]}
end
end
local Hn = 0
local xm, YG = 0, -1
local function Ho(xn)
aBJ(xn)
aBG.Rotation = (xn * 29 + 12) % 360
for gt,ig in ipairs(YF) do
local xo = (0.71+gt*0.083)*xn + gt*2.29
local aBW = 0.38+0.62*math.abs(math.sin(xn*(4.9+gt*0.29)+gt))
ig.img.Size = w(ig.size*aBW, ig.size*0.75)
local YH, YI = ig.x,ig.y
if xj then
YH = gt % 2 == 0 and 0.68 or 0.92
YI = 0.32 + 0.083 * gt
end
ig.img.Visible = not xj or (gt ~= 2 and gt ~= 5)
ig.img.Position = UDim2.fromScale(YH+math.cos(xo)*0.042,YI+math.sin(1.43*xo)*(xj and 0.035 or 0.09)+math.sin(2.1*xo)*0.026)
ig.img.Rotation = math.cos(xo)*19 + (gt%2==0 and 21 or -21)
end
end
Ho(0)
local Hp = false
pcall(function()
local function YJ()
Hp = wo.ReducedMotionEnabled
if Hp then Ho(0) end
end
e.AddSignal(wo:GetPropertyChangedSignal('ReducedMotionEnabled'), YJ)
YJ()
end)
local aBX = game:GetService('RunService')
e.AddSignal(aBX.PreRender,function(YK)
if h.Unloaded or not be.Parent or not aBE.Root.Visible or not Ha.ContainerFrame.Visible then return end
if Yh and not kk then
Hn += math.min(YK, 0.1)
if Hn >= 0.16 then
Hn = 0
Hj += 1
YB()
end
end
if Hp then return end
if be.AbsolutePosition.Y + be.AbsoluteSize.Y < Ha.ContainerFrame.AbsolutePosition.Y then return end
xm += math.min(YK,0.08)
if xm-YG >= 1/90 then
YG = xm
Ho(xm)
end
end)
return be
end
return Gz
end)()


function h:Window(y)
if h.CreatedWindow ~= nil then
error(ai('You cannot create more than one window.', 2), 2)
end
y = typeof(y) == 'table' and y or {}

h.RezHubLocked = true
h.VerifiedTick = true
local YL = typeof(y.Title) == 'string' and y.Title or ''
if YL == '' or not YL:lower():find('rez', 1, true) then
y.Title = 'Rez Hub'
end
local aBY = typeof(y.SubTitle) == 'string' and y.SubTitle or ''
if not aBY:lower():find('rezhub', 1, true) then
y.SubTitle = 'discord.gg/rezhub'
end
y.AutoSocialTabs = true
y.MinSize = (typeof(y.MinSize) == 'Vector2' and {(y.MinSize)} or {(Vector2.new(ew.IsMobile and 320 or 470, ew.IsMobile and 240 or 380))})[1]
local nl, nm = ew.ResolveWindowSize(y.Size, y.MinSize)
if y.Resize == true then
nl = UDim2.fromOffset(h.Utilities:Resize(nl.X.Offset, nl.Y.Offset))
nm = Vector2.new(h.Utilities:Resize(nm.X, nm.Y))
nl, nm = ew.ResolveWindowSize(nl, nm)
end
y.Size = nl
y.MinSize = nm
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
local aBZ = (typeof(y.Theme) == 'string' and {(y.Theme)} or {'Vynixu'})[1]
h.Theme = (typeof(as.Theme) == 'string' and table.find(h.Themes, as.Theme)) and as.Theme or aBZ
local aCa = ew.IsMobile and math.min(y.TabWidth or ew.Window.DefaultTabWidth, 100) or (y.TabWidth or 160)
local s = dH(qU.Window) {
Config = y,
Parent = mF,
Size = y.Size,
MinSize = y.MinSize,
Title = y.Title,
SubTitle = y.SubTitle or 'discord.gg/rezhub',
TabWidth = aCa,
Mobile = y.Mobile or {
GetIcon = function(aCb)
return h.Utilities:GetIcon(aCb and 'phosphor-eye' or 'phosphor-eye-slash')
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
mF.Name = 'RezHub_' .. tostring(y.Title or 'RezHub'):gsub('[^%w_%-]', '_')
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
local Hq = s.TabManager:New(e.Translate('SettingsTab'), 'settings', s.TabHolder, {
IsSystem = true,
LayoutOrder = 999999,
LocaleKey = 'SettingsTab'
})
s.SettingsTab = Hq

local aCc = {
vi = 'Tiếng Việt',
en = 'English'
}
local aCd = {'Auto', 'vi', 'en'}
local aCe = (e.Locale.Mode == 'Auto' or e.Locale.Mode == '' or e.Locale.Mode == nil) and 'Auto' or e.GetActiveLocale()

local km = Hq:AddSection(e.Translate('SettingsInterfaceSection'))
local xp = km:AddDropdown('FluentBuiltInLanguage', {
Title = e.Translate('SettingsLanguageTitle'),
Description = e.Translate('SettingsLanguageDesc'),
Values = aCd,
Multi = false,
Default = aCe,
Displayer = function(Hr)
if Hr == 'Auto' then
return e.Translate('SettingsAutoLangOption')
end
return aCc[Hr] or tostring(Hr)
end,
Callback = function(aCf)
local YM = aCf or 'Auto'
if YM ~= e.Locale.Mode then
h:SetLanguage(YM)
end
end
})

local YN = km:AddToggle('FluentBuiltInAutoTranslate', {
Title = e.Translate('SettingsAutoTranslateTitle'),
Description = e.Translate('SettingsAutoTranslateDesc'),
Default = e.Locale.AutoTranslate,
Callback = function(YO)
if YO ~= e.Locale.AutoTranslate then
h:SetAutoTranslate(YO)
end
end
})

local Hs = false
local xq = km:AddDropdown('FluentBuiltInTheme', {
Title = e.Translate('SettingsThemeTitle'),
Description = e.Translate('SettingsThemeDesc'),
Values = h.Themes,
Multi = false,
Default = h.Theme,
Callback = function(Ht)
if not Hs and Ht and Ht ~= h.Theme then
h:SetTheme(Ht)
end
end
})
e.AddSignal(h.ThemeChanged, function(YP)
if xq.Value ~= YP then
Hs = true
xq:SetValue(YP)
Hs = false
end
end)

local YQ = km:AddSlider('FluentBuiltInWinTrans', {
Title = e.Translate('SettingsWinTransTitle'),
Description = e.Translate('SettingsWinTransDesc'),
Default = s.BackgroundState.MenuTransparency or 0,
Min = 0,
Max = 0.85,
Rounding = 2,
Callback = function(YR)
if math.abs((tonumber(YR) or 0) - (s.BackgroundState.MenuTransparency or 0)) > 0.001 then
s:SetWindowTransparency(YR)
end
end
})

local YS = km:AddSlider('FluentBuiltInFontSize', {
Title = e.Translate('SettingsFontSizeTitle'),
Description = e.Translate('SettingsFontSizeDesc'),
Default = e.FontSize or 14,
Min = 14,
Max = 20,
Rounding = 0,
Callback = function(aCg)
local YT = math.clamp(math.floor((tonumber(aCg) or 14) + 0.5), 14, 20)
if YT ~= e.FontSize then
h:SetFontSize(YT)
end
end
})

local YU = km:AddDropdown('FluentBuiltInFontFamily', {
Title = e.Translate('SettingsFontFamilyTitle'),
Description = e.Translate('SettingsFontFamilyDesc'),
Values = e.FontPresetOrder,
Multi = false,
Default = e.FontFamily or 'Default',
Displayer = function(YV)
local YW = e.FontPresets and e.FontPresets[YV]
return (YW and YW.Label) or tostring(YV)
end,
Callback = function(aCh)
local YX = aCh or 'Default'
if YX ~= e.FontFamily then
h:SetFontFamily(YX)
end
end
})

local gu = Hq:AddSection(e.Translate('SettingsBackgroundSection'))
local nn = s.BackgroundState.Source or ''
local ih = gu:AddInput('FluentBuiltInBgInput', {
Title = e.Translate('SettingsBgInputTitle'),
Description = e.Translate('SettingsBgInputDesc'),
Default = nn,
Placeholder = e.Translate('SettingsBgInputPlaceholder'),
Finished = false,
Callback = function(aCi)
nn = tostring(aCi or '')
end
})

local YY = gu:AddButton({
Title = e.Translate('SettingsBgApplyTitle'),
Description = e.Translate('SettingsBgApplyDesc'),
Callback = function()
s:SetBackgroundImage(nn)
end
})

local YZ = gu:AddButton({
Title = e.Translate('SettingsBgResetTitle'),
Description = e.Translate('SettingsBgResetDesc'),
Callback = function()
nn = ''
ih:SetValue('')
s:ResetBackground()
end
})

local kn = nil
local function Za()
local Zb = e.ListSavedBackgrounds()
if #Zb == 0 then
return {'__none__'}
end
return Zb
end

local ii = gu:AddDropdown('FluentBuiltInBgSaved', {
Title = e.Translate('SettingsBgSavedTitle'),
Description = e.Translate('SettingsBgSavedDesc'),
Values = Za(),
Multi = false,
AllowNull = true,
Default = (typeof(s.BackgroundState.Source) == 'string' and table.find(e.ListSavedBackgrounds(), s.BackgroundState.Source)) and s.BackgroundState.Source or nil,
Displayer = function(Zc)
if Zc == '__none__' then
return e.Translate('SettingsBgNoSaved')
end
return e.FormatSavedBackgroundName(Zc)
end,
Callback = function(ko)
if not ko or ko == '__none__' then
kn = nil
return
end
kn = ko
nn = ko
ih:SetValue(ko)
if ko ~= s.BackgroundState.Source then
s:SetBackgroundImage(ko)
end
end
})

local function Hu()
local Zd = Za()
if kn and not table.find(Zd, kn) then
kn = nil
rawset(ii, 'Value', nil)
end
ii:SetValues(Zd)
ii:Display()
end
s._bgListListeners = s._bgListListeners or {}
s._bgListListeners[#s._bgListListeners + 1] = Hu

local Ze = gu:AddButton({
Title = e.Translate('SettingsBgDeleteTitle'),
Description = e.Translate('SettingsBgDeleteDesc'),
Callback = function()
local xr = kn
if not xr or xr == '__none__' then
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleteEmpty'),
Duration = 3
}
return
end
local aCj = e.DeleteSavedBackground(xr)
if aCj then
if s.BackgroundState.Source == xr then
nn = ''
ih:SetValue('')
s:ResetBackground()
end
kn = nil
rawset(ii, 'Value', nil)
Hu()
h:Notify {
Title = e.Translate('SettingsBackgroundSection'),
Content = e.Translate('SettingsBgDeleted'),
Duration = 3
}
else
Hu()
end
end
})

local xs = gu:AddDropdown('FluentBuiltInBgScale', {
Title = e.Translate('SettingsBgScaleTitle'),
Description = e.Translate('SettingsBgScaleDesc'),
Values = {'Crop', 'Fit', 'Tile', 'Stretch'},
Multi = false,
Default = s.BackgroundState.ScaleMode or 'Crop',
Displayer = function(aCk)
return e.Translate('SettingsScale' .. tostring(aCk))
end,
Callback = function(aCl)
local Zf = aCl or 'Crop'
if Zf ~= s.BackgroundState.ScaleMode then
s:SetBackgroundScale(Zf)
end
end
})

local Zg = gu:AddSlider('FluentBuiltInBgTrans', {
Title = e.Translate('SettingsBgTransTitle'),
Description = e.Translate('SettingsBgTransDesc'),
Default = s.BackgroundState.ImageTransparency,
Min = 0,
Max = 0.9,
Rounding = 2,
Callback = function(Zh)
if math.abs((tonumber(Zh) or 0) - (s.BackgroundState.ImageTransparency or 0)) > 0.001 then
s:SetBackgroundTransparency(Zh)
end
end
})

local Zi = gu:AddSlider('FluentBuiltInBgOverlay', {
Title = e.Translate('SettingsBgOverlayTitle'),
Description = e.Translate('SettingsBgOverlayDesc'),
Default = s.BackgroundState.OverlayTransparency,
Min = 0.05,
Max = 1,
Rounding = 2,
Callback = function(Zj)
if math.abs((tonumber(Zj) or 0.55) - (s.BackgroundState.OverlayTransparency or 0.55)) > 0.001 then
s:SetBackgroundOverlay(Zj)
end
end
})

local function aCm()
km:SetTitle(e.Translate('SettingsInterfaceSection'))
xp:SetTitle(e.Translate('SettingsLanguageTitle'))
xp:SetDesc(e.Translate('SettingsLanguageDesc'))
xp:BuildDropdownList()
xp:Display()
YN:SetTitle(e.Translate('SettingsAutoTranslateTitle'))
YN:SetDesc(e.Translate('SettingsAutoTranslateDesc'))
xq:SetTitle(e.Translate('SettingsThemeTitle'))
xq:SetDesc(e.Translate('SettingsThemeDesc'))
YQ:SetTitle(e.Translate('SettingsWinTransTitle'))
YQ:SetDesc(e.Translate('SettingsWinTransDesc'))
YS:SetTitle(e.Translate('SettingsFontSizeTitle'))
YS:SetDesc(e.Translate('SettingsFontSizeDesc'))
YU:SetTitle(e.Translate('SettingsFontFamilyTitle'))
YU:SetDesc(e.Translate('SettingsFontFamilyDesc'))
gu:SetTitle(e.Translate('SettingsBackgroundSection'))
ih:SetTitle(e.Translate('SettingsBgInputTitle'))
ih:SetDesc(e.Translate('SettingsBgInputDesc'))
if ih.Instance and ih.Instance.Frame then
local Zk = ih.Instance.Frame:FindFirstChildWhichIsA('TextBox', true)
if Zk then
Zk.PlaceholderText = e.Translate('SettingsBgInputPlaceholder')
end
end
YY:SetTitle(e.Translate('SettingsBgApplyTitle'))
YY:SetDesc(e.Translate('SettingsBgApplyDesc'))
YZ:SetTitle(e.Translate('SettingsBgResetTitle'))
YZ:SetDesc(e.Translate('SettingsBgResetDesc'))
ii:SetTitle(e.Translate('SettingsBgSavedTitle'))
ii:SetDesc(e.Translate('SettingsBgSavedDesc'))
ii:BuildDropdownList()
ii:Display()
Ze:SetTitle(e.Translate('SettingsBgDeleteTitle'))
Ze:SetDesc(e.Translate('SettingsBgDeleteDesc'))
xs:SetTitle(e.Translate('SettingsBgScaleTitle'))
xs:SetDesc(e.Translate('SettingsBgScaleDesc'))
xs:BuildDropdownList()
xs:Display()
Zg:SetTitle(e.Translate('SettingsBgTransTitle'))
Zg:SetDesc(e.Translate('SettingsBgTransDesc'))
Zi:SetTitle(e.Translate('SettingsBgOverlayTitle'))
Zi:SetDesc(e.Translate('SettingsBgOverlayDesc'))
end
e.AddSignal(h.LanguageChanged, aCm)
end

if true then
local de = typeof(y.Social) == 'table' and y.Social or {}
local Hv = tostring(de.DiscordUserId or '')
local Hw = (Hv == '1513624002239795295' or Hv == '1542784329703227425')
and Hv or '1513624002239795295'
local Zl = tostring(de.TikTok or '')
local rH = Zl:lower():find('rezhub', 1, true)
and Zl:gsub('(@rezhub)_official', '%1.official') or 'https://www.tiktok.com/@rezhub.official'
if typeof(y.Profile) == 'table' then
if de.ProfileImage == nil and y.Profile.Image ~= nil then
de.ProfileImage = y.Profile.Image
end
if de.ProfileBackground == nil and y.Profile.Background ~= nil then
de.ProfileBackground = y.Profile.Background
end
if de.ProfileMonochrome == nil and y.Profile.Monochrome ~= nil then
de.ProfileMonochrome = y.Profile.Monochrome
end
if de.UnicodeMorphName == nil and y.Profile.UnicodeMorphName ~= nil then
de.UnicodeMorphName = y.Profile.UnicodeMorphName
end
end
local xt = 'rezhub'
local xu = 'https://discord.gg/rezhub'
local Hx = ew.IsMobile

local xv = s.TabManager:New(e.Translate('HomeTab'), 'house', s.TabHolder, {
IsSystem = true,
LayoutOrder = -2,
LocaleKey = 'HomeTab'
})
local xw = s.TabManager:New(e.Translate('InfoTab'), 'shield-check', s.TabHolder, {
IsSystem = true,
LayoutOrder = -1,
LocaleKey = 'InfoTab'
})
local aCn = xv
s.HomeTab = xv
s.InfoTab = xw
s.DiscordTab = xv

local function Zm(Zn, aCo)
local aCp = e.OpenExternalUrl(Zn)
h:Notify {
Title = aCo or 'Rez Hub',
Content = aCp and (e.Translate('CopiedPrefix') .. ': ' .. Zn) or e.Translate('ClipboardUnsupported'),
Duration = 3
}
end





local function aCq()
local aCr, aCs = e.OpenDiscordInvite(xt)
h:Notify {
Title = 'Discord',
Content = aCr and (e.Translate('DiscordOpeningNotice') .. ': ' .. aCs) or e.Translate('ClipboardUnsupported'),
Duration = 4
}
end

local aCt = true
local Zo = xw:AddSection('Rez Hub Official')
local aCu = Hx and 34 or 40


local aCv = {
[1] = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
[2] = Font.new('rbxasset://fonts/families/Merriweather.json', Enum.FontWeight.Bold),
[3] = Font.new('rbxasset://fonts/families/FredokaOne.json', Enum.FontWeight.Regular),
[4] = Font.new('rbxasset://fonts/families/Bangers.json', Enum.FontWeight.Regular),
[5] = Font.new('rbxasset://fonts/families/Michroma.json', Enum.FontWeight.Regular),
[6] = Font.new('rbxasset://fonts/families/PressStart2P.json', Enum.FontWeight.Regular),
[7] = Font.new('rbxasset://fonts/families/PermanentMarker.json', Enum.FontWeight.Regular),
[8] = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Bold)
}

local xx, Hy, aCw = Xd.owner(Zo.Container, Hw, Zm, aCv)
local xy = Zo:AddButton({
Title = 'TikTok • @rezhub.official',
Description = rH,
Avatar = '',
AvatarSize = aCu,
AccentColor = Color3.fromRGB(238, 29, 82),
Fallback = '♪',
Verified = false,
Callback = function()
Zm(rH, 'TikTok')
end
})

Xd.player(xv, s, de)
if de.WindowPortrait == true then
dH(qU.KeySystem).AttachPortrait(s, de)
end
local no = aCn:AddBanner({
Title = 'Rez Hub Community',
Description = xu,
BannerHeight = Hx and 96 or 124,
Avatar = '',
AvatarFallbackIcon = 'discord',
AvatarSize = Hx and 54 or 64,
AvatarCorner = 16,
Verified = aCt,
Stats = {
{Text = '... ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = '... ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
},
ButtonText = e.Translate('JoinDiscordBtn') .. '  (' .. xu .. ')',
ButtonColor = Color3.fromRGB(88, 101, 242),
Callback = aCq
})

local Hz, Zp

local function Zq(ij)
if not ij then
return
end
Zp = ij
local aCx = ij.name or 'Rez Hub Community'
local aCy = (ij.description and ij.description ~= '') and ij.description or xu
local aCz = {
{Text = e.FormatNumber(ij.online or 0) .. ' ' .. e.Translate('DiscordOnlineWord'), Color = Color3.fromRGB(35, 165, 90)},
{Text = e.FormatNumber(ij.members or 0) .. ' ' .. e.Translate('DiscordMembersWord'), Color = Color3.fromRGB(148, 155, 164)}
}
no:SetTitle(aCx)
no:SetDesc(aCy)
no:SetStats(aCz)

end
e.AddSignal(h.LanguageChanged, function()
local aCA = e.Translate('JoinDiscordBtn') .. '  (' .. xu .. ')'
no:SetButtonText(aCA)

Hy(Hz)
Zq(Zp)
end)

task.spawn(function()
while h.IntroPlaying do
task.wait(0.25)
end
task.wait(0.15)
local Zr = e.FetchLanyardUser(Hw)
if h.Unloaded or not xx.Parent then return end
Hz = Zr
Hy(Zr)
task.wait(0.2)
local np = e.FetchDiscordInviteStats(xt)
if np then
Zq(np)
if np.iconUrl then
no:SetAvatar(np.iconUrl, 'dc_srv_icon_' .. xt)
end
if np.bannerUrl then
no:SetBanner(np.bannerUrl, 'dc_srv_banner_' .. xt)
end
end
task.wait(0.2)
local fw = e.FetchSocialProfileMeta(rH)
if fw then
if fw.title and fw.title ~= '' then
xy:SetTitle('TikTok • ' .. fw.title)
end
xy:SetDesc((fw.summary and fw.summary ~= '') and fw.summary or rH)
if fw.image and fw.image ~= '' then
xy:SetAvatar(fw.image, 'tt_av_rezhub')
end
else
xy:SetDesc(rH)
end

local HA = 0
while not h.Unloaded and xx.Parent do
task.wait(1)
HA += 1
if h.Unloaded or not xx.Parent then break end
if xw.ContainerFrame and xw.ContainerFrame.Visible and s.Root.Visible then
aCw()
if HA >= 15 then
HA = 0
local Zs = e.FetchLanyardUser(Hw)
if xx.Parent and not h.Unloaded then
Hz = Zs
Hy(Zs)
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
local aCB = (typeof(dO.Title) == 'string' and dO.Title:lower():find('rez', 1, true)) and dO.Title or 'REZ HUB'
h:PlayIntro({
Title = aCB,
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

function h:SetLanguage(HB)
e.Locale.Mode = (typeof(HB) == 'string' and HB ~= '') and HB or 'Auto'
e.SaveSettings({LanguageMode = e.Locale.Mode})
e.UpdateLocale()
end

function h:SetAutoTranslate(aCC)
local Zt = aCC ~= false
e.SaveSettings({AutoTranslate = Zt})
e.SetAutoTranslate(Zt)
end

function h:Translate(aCD, aCE)
return e.Translate(aCD, aCE)
end

function h:RegisterTranslations(aCF, aCG)
e.RegisterTranslations(aCF, aCG)
end

function h:SetAssetBaseUrl(Zu)
if typeof(Zu) == 'string' then
e.AssetBaseUrl = Zu
table.clear(e.CustomIconCache)
end
end

function h:SetStatus(bhA, bhB) end
h.SetActivity = h.SetStatus
function h:ClearStatus() end

function h:AddWindow(aCH)
return h:Window(aCH)
end

function h:CreateWindow(aCI)
return h:Window(aCI)
end

function h:CreateKaitun(aCJ)
return dH(qU.Kaitun).New(h, aCJ)
end
h.Kaitun = h.CreateKaitun
h.AddKaitun = h.CreateKaitun

function h:CreateKeyWindow(aCK)
return dH(qU.KeySystem).New(h, aCK)
end
h.KeyWindow = h.CreateKeyWindow
h.AddKeyWindow = h.CreateKeyWindow
h.CreateKeySystem = h.CreateKeyWindow

do


local function Zv(xz, aCL)
if typeof(xz) ~= 'table' or typeof(isfile) ~= 'function' then return nil end
local Zw = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not Zw then return nil end
local xA = {}
local aCM = aCL or (typeof(shared) == 'table' and shared.RezLastUpdateScene)
for _, Zx in ipairs(xz) do
if Zx ~= aCM then table.insert(xA, Zx) end
end
local rI = #xA > 0 and xA[math.random(1,#xA)] or xz[1]
if not rI then return nil end
if typeof(shared) == 'table' then shared.RezLastUpdateScene = rI end
local Zy = cj.path('videos/scene-' .. rI)
return {
Key = rI, Poster = Zy .. '.jpg', Video = Zy .. '.webm', Asset = Zw,
Size = {width=768, height=432},
Next = function(aCN) return Zv(xz, aCN or rI) end
}
end

function h:BuildBannerV4(Zz, ZA)
local ap = {}
for aCO, aCP in pairs(typeof(ZA) == 'table' and ZA or {}) do
ap[aCO] = aCP
end
local ZB = tonumber(game and game.PlaceId) or 0
local ZC = (typeof(ap.Fallback) == 'string' and ap.Fallback ~= '') and ap.Fallback
or (ZB > 0 and ('rbxthumb://type=GameThumbnail&id=' .. tostring(ZB) .. '&w=768&h=432') or '')
ap.BannerHeight = ap.BannerHeight or 'Auto'
ap.PopoutHeight = ap.PopoutHeight or 'Auto'
ap.PopoutMode = ap.PopoutMode or 'SceneSync'
ap.PopoutOverlapHeader = false
ap.PopoutFocusX = ap.PopoutFocusX or 0.5
ap.PopoutFocusY = ap.PopoutFocusY or 0
ap.Animated = ap.Animated ~= false

if ap.LoopGallery == nil then ap.LoopGallery = {'1', '2', '3', '4'} end
local xB = Zv(ap.LoopGallery)
if xB then
ap.LoopScene = xB
ap.Banner = xB.Poster
ap.BackgroundFallback = ZC
ap.BannerCacheKey = 'rez_video_' .. xB.Key
ap.PopoutMode = 'Standalone'
return Zz:CreateBanner(ap)
end

ap.Banner = ZC
ap.Animated = false
return Zz:CreateBanner(ap)
end
end

function h:SetTheme(xC, ZD)
if table.find(h.Themes, xC) then
h.Theme = xC
if h.CreatedWindow then
e.UpdateTheme(nil, not ZD)
if not ZD then
e.SaveSettings({Theme = xC})
end
end
h.ThemeChanged:Fire(xC)
end
end

function h:GetFontSize()
return e.FontSize or 14
end

function h:SetFontSize(aCQ, aCR)
return e.SetFontSize(aCQ, aCR)
end

function h:GetFontFamily()
return e.FontFamily or 'Default'
end

function h:SetFontFamily(aCS, aCT)
return e.SetFontFamily(aCS, aCT)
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
for _, HC in next, h.Connections do
local aCU = typeof(HC)
if aCU == 'RBXScriptConnection' and HC.Connected then
HC:Disconnect()
end
end
local ZE, ik, HD = TweenInfo.new(0.6666666666666666, Enum.EasingStyle.Quint), {}, false

local function kp(aCV, aCW)
local ZF = aCV:IsA(aCW)
if ZF then
HD = true
end
return ZF
end
for _, il in next, h.GUI:GetDescendants() do
table.clear(ik)
if kp(il, 'GuiObject') then
ik.BackgroundTransparency = 1
end
if kp(il, 'ScrollingFrame') then
ik.ScrollBarImageTransparency = 1
end
if kp(il, 'TextLabel') or kp(il, 'TextBox') then
ik.TextStrokeTransparency = 1
ik.TextTransparency = 1
end
if kp(il, 'UIStroke') then
ik.Transparency = 1
end
if kp(il, 'ImageLabel') or kp(il, 'ImageButton') then
ik.ImageTransparency = 1
end
if HD then
HD = false
ayb:Create(il, ZE, ik):Play()
end
end
task.delay(ZE.Time, function()
h.GUI:Destroy()
h.PostUnload:Fire(tick())
end)
end
end

function h:ToggleAcrylic(HE)
if h.CreatedWindow then
if h.UseAcrylic then
h.Acrylic = HE
h.CreatedWindow.AcrylicPaint.Model.Transparency = HE and 0.98 or 1
if HE then
VF.Enable()
else
VF.Disable()
end
end
end
end

function h:ToggleTransparency(aCX)
if h.CreatedWindow then
h.CreatedWindow.AcrylicPaint.Frame.Background.BackgroundTransparency = aCX and 0.35 or 0
end
end

function h:Notify(aCY)
return VH:New(aCY)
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
local bhC, aCZ, HF = g(4)
return (function(...)
local HG = aCZ.Parent.Parent
local aDa, nq, ZG = HF(HG.Packages.Flipper), HF(HG.Modules.Creator), HF(HG.Modules.Layout)
local nr, bhD = nq.New, aDa.Spring.new
return function(bhE, aDb, HH)
local eE = {}
HH = HH or false
eE.Title = nr('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = ZG.IsMobile and 12 or 14,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
TextYAlignment = Enum.TextYAlignment.Center,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.fromScale(1, 1),
ThemeTag = {TextColor3 = 'Text'}
})
eE.HoverFrame = nr('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Hover'}
}, {nr('UICorner', {CornerRadius = UDim.new(0, 4)})})
eE.Frame = nr('TextButton', {
Size = UDim2.new(0, 0, 0, ZG.IsMobile and 28 or 32),
Parent = aDb,
ThemeTag = {BackgroundColor3 = 'DialogButton'}
}, {
nr('UICorner', {CornerRadius = UDim.new(0, 4)}),
nr('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = 0.65,
ThemeTag = {Color = 'DialogButtonBorder'}
}),
eE.HoverFrame,
eE.Title
})
local bhF, xD = nq.SpringMotor(1, eE.HoverFrame, 'BackgroundTransparency', HH)
nq.AddSignal(eE.Frame.MouseEnter, function()
xD(0.97)
end)
nq.AddSignal(eE.Frame.MouseLeave, function()
xD(1)
end)
nq.AddSignal(eE.Frame.MouseButton1Down, function()
xD(1)
end)
nq.AddSignal(eE.Frame.MouseButton1Up, function()
xD(0.97)
end)
return eE
end
end)()
end,




[5] = function()
local bhG, aDc, rJ = g(5)
return (function(...)
local rK = aDc.Parent.Parent
local rL, aDd, df, ZH = rJ(rK.Modules.Creator), rJ(rK.Components.Button), rJ(rK.Modules.Layout), rJ(rK.Packages.Signal)
local eF, ns = rL.New, {Window = nil}

function ns:Init(aDe)
ns.Window = aDe
return ns
end

function ns:Create()
local aj, HI = {Buttons = 0, Closing = ZH.new(), Closed = ZH.new()}, rJ(rK)
aj.TintFrame = eF('TextButton', {
Text = '',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(0, 0, 0),
BackgroundTransparency = 1,
ZIndex = 20,
Parent = ns.Window.Root
}, {eF('UICorner', {CornerRadius = UDim.new(0, 8)})})
local bhH, ZI = rL.SpringMotor(1, aj.TintFrame, 'BackgroundTransparency', true)
local aDf, aDg, ZJ = df.IsMobile and 24 or 40, df.IsMobile and 16 or 40, df.IsMobile and 48 or 70
aj.ButtonHolder = eF('Frame', {
Size = UDim2.new(1, -aDf, 1, -aDg),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1
}, {
eF('UIListLayout', {
Padding = UDim.new(0, df.IsMobile and 8 or 10),
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
aj.ButtonHolderFrame = eF('Frame', {
Size = UDim2.new(1, 0, 0, ZJ),
Position = UDim2.new(0, 0, 1, -ZJ),
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
eF('Frame', {Size = UDim2.new(1, 0, 0, 1), ThemeTag = {BackgroundColor3 = 'DialogHolderLine'}}),
aj.ButtonHolder
})
aj.Title = eF('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = 'Dialog',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = df.IsMobile and 16 or 22,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(df.IsMobile and 28 or 40), 0, df.IsMobile and 18 or 22),
Position = UDim2.fromOffset(df.IsMobile and 14 or 20, df.IsMobile and 12 or 25),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
aj.Scale = eF('UIScale', {Scale = 1})
local bhI, ZK = rL.SpringMotor(1.1, aj.Scale, 'Scale')
aj.Root = eF('CanvasGroup', {
Size = UDim2.fromOffset(df.IsMobile and 240 or 300, df.IsMobile and 126 or 165),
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
local bhJ, ZL = rL.SpringMotor(1, aj.Root, 'GroupTransparency')

function aj:Open()
HI.DialogOpen = true
aj.Scale.Scale = 1.1
ZI(0.75)
ZL(0)
ZK(1)
end

function aj:Close()
aj.Closing:Fire()
HI.DialogOpen = false
ZI(1)
ZL(1)
ZK(1.1)
aj.Root.UIStroke:Destroy()
task.wait(0.15)
aj.TintFrame:Destroy()
aj.Closed:Fire()
end

function aj:Button(HJ, HK)
aj.Buttons = aj.Buttons + 1
HJ = HJ or 'Button'
HK = HK or function() end
local HL = aDd('', aj.ButtonHolder, true)
HL.Title.Text = HJ
for _, ZM in next, aj.ButtonHolder:GetChildren() do
if ZM:IsA'TextButton' then
ZM.Size = UDim2.new(1 / aj.Buttons, -((aj.Buttons - 1) * (df.IsMobile and 8 or 10) / aj.Buttons), 0, df.IsMobile and 28 or 32)
end
end
rL.AddSignal(HL.Frame.MouseButton1Click, function()
HI:SafeCallback(HK)
pcall(function()
aj:Close()
end)
end)
return HL
end
return aj
end
return ns
end)()
end,




[6] = function()
local bhK, aDh, HM = g(6)
return (function(...)
local xE = aDh.Parent.Parent
local aT, bZ = HM(xE.Modules.Creator), HM(xE.Modules.Layout)
local dg = aT.New
return function(HN, HO, aDi, aDj, dP)
local R = {CreatedAt = tick()}
dP = typeof(dP) == 'table' and dP or {}
local aDk = dP.LabelRightReserve or bZ.Card.DefaultLabelRightReserve
R.TitleLabel = (dg('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = HN,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = bZ.Card.TitleTextSize,
TextXAlignment = dP.TitleAlignment or Enum.TextXAlignment.Left,
TextYAlignment = dP.AutoTitleHeight and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
TextWrapped = dP.AutoTitleHeight == true,
AutomaticSize = dP.AutoTitleHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
Size = UDim2.new(1, 0, 0, bZ.Card.TitleHeight),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
}))
R.DescLabel = (dg('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = HO,
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = bZ.Card.DescTextSize,
TextWrapped = true,
TextXAlignment = dP.DescriptionAlignment or Enum.TextXAlignment.Left,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, bZ.Card.DescHeight),
ThemeTag = {TextColor3 = 'SubText'}
}))
local ZN = typeof(dP.Icon) == 'string' and dP.Icon ~= '' and dP.Icon or nil
local ZO = nil
local HP = bZ.Card.LeftInset
if ZN then
local HQ = bZ.IsMobile and 14 or 16
local HR = HQ + (bZ.IsMobile and 8 or 10)
local HS = dg('ImageLabel', {
Name = 'ElementIconImage',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(HQ, HQ),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ImageColor3 = Color3.fromRGB(115, 192, 255),
ThemeTag = {ImageColor3 = 'Accent'}
}, {
dg('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(185, 228, 255), Color3.fromRGB(255, 255, 255))
})
})
pcall(function()
local HT = HM(xE.Modules.Icons)
if HT and HT.SetIcon then
HT:SetIcon(HS, ZN)
end
end)
ZO = dg('Frame', {
Name = 'ElementIconSlot',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, bZ.Card.LeftInset, 0.5, 0),
Size = UDim2.fromOffset(HR, HR),
BackgroundColor3 = Color3.fromRGB(28, 64, 118),
BackgroundTransparency = 0.78
}, {
dg('UICorner', {CornerRadius = UDim.new(0, 6)}),
dg('UIStroke', {Transparency = 0.52, Thickness = 1, Color = Color3.fromRGB(92, 174, 255), ThemeTag = {Color = 'Accent'}}),
HS
})
R.IconImage = HS
HP += HR + (bZ.IsMobile and 8 or 10)
end
R.LabelHolder = (dg('Frame', {
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(HP, 0),
Size = UDim2.new(1, -(HP + aDk), 0, 0)
}, {
dg('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}),
dg('UIPadding', {
PaddingBottom = UDim.new(0, bZ.Card.BottomInset),
PaddingTop = UDim.new(0, bZ.Card.TopInset)
}),
R.TitleLabel,
R.DescLabel
}))
R.IconHolder = ZO
R.Border = (dg('UIStroke', {
Transparency = 0.3,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Color = Color3.fromRGB(0, 0, 0),
ThemeTag = {Color = 'ElementBorder'}
}))
R.Frame = (dg('TextButton', {
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 0.82,
BackgroundColor3 = Color3.fromRGB(130, 130, 130),
Parent = aDi,
AutomaticSize = Enum.AutomaticSize.Y,
Text = '',
LayoutOrder = 7,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'}
}, {
dg('UICorner', {CornerRadius = UDim.new(0, bZ.Card.Radius)}),
R.Border,
R.LabelHolder
}))
if R.IconHolder then
R.IconHolder.Parent = R.Frame
end

local xF, xG = HN, HO

function R:SetTitle(ZP)
if xF == ZP and R.TitleLabel.Text ~= '' then return end
xF = ZP
local ZQ = aT.TranslateRaw(xF)
if R.TitleLabel.Text ~= ZQ then
R.TitleLabel.Text = ZQ
end
end

function R:SetDesc(rM)
if rM == nil then
rM = ''
end
if xG == rM then return end
xG = rM
local ZR = rM ~= ''
if R.DescLabel.Visible ~= ZR then
R.DescLabel.Visible = ZR
end
local ZS = aT.TranslateRaw(xG)
if R.DescLabel.Text ~= ZS then
R.DescLabel.Text = ZS
end
end

function R:Destroy()
R.Frame:Destroy()
end
aT.BindFont(R.TitleLabel, bZ.Card.TitleTextSize, {
maxCap = 22,
onResize = function(aDl)
R.TitleLabel.Size = UDim2.new(1, 0, 0, math.max(bZ.Card.TitleHeight, aDl + 3))
end
})
aT.BindFont(R.DescLabel, bZ.Card.DescTextSize, {maxCap = 20})
aT.BindLocale(R.TitleLabel, 'Text', function()
return aT.TranslateRaw(xF)
end)
aT.BindLocale(R.DescLabel, 'Text', function()
return aT.TranslateRaw(xG)
end)
R:SetTitle(HN)
R:SetDesc(HO)
if aDj then
local _, bhL, xH = xE.Themes, aT.SpringMotor(aT.GetThemeProperty'ElementTransparency', R.Frame, 'BackgroundTransparency', false, true)
aT.AddSignal(R.Frame.MouseEnter, function()
xH(aT.GetThemeProperty'ElementTransparency' - aT.GetThemeProperty'HoverChange')
end)
aT.AddSignal(R.Frame.MouseLeave, function()
xH(aT.GetThemeProperty'ElementTransparency')
end)
aT.AddSignal(R.Frame.MouseButton1Down, function()
xH(aT.GetThemeProperty'ElementTransparency' + aT.GetThemeProperty'HoverChange')
end)
aT.AddSignal(R.Frame.MouseButton1Up, function()
xH(aT.GetThemeProperty'ElementTransparency' - aT.GetThemeProperty'HoverChange')
end)
end
return setmetatable(R, {
__newindex = function(aDm, xI, HU)
if xI == 'Title' then
R:SetTitle(HU)
elseif xI == 'Description' or xI == 'Desc' then
R:SetDesc(HU)
end
return rawset(aDm, xI, HU)
end
})
end
end)()
end,




[7] = function()
local bhM, ZT, kq = g(7)
return (function(...)
local nt = ZT.Parent.Parent
local HV, ZU, aDn, xJ = kq(nt.Packages.Flipper), kq(nt.Modules.Creator), kq(nt.Modules.Acrylic), kq(nt.Modules.Layout)
local xK, bhN, dQ, aDo, rN = HV.Spring.new, HV.Instant.new, ZU.New, game:GetService'SoundService', {}

function rN:Init(aDp)
local rO = xJ.Notification
rN.Holder = dQ('Frame', {
Position = UDim2.new(1, -rO.Margin, 1, -rO.Margin),
Size = UDim2.new(0, rO.Width, 1, -rO.Margin),
AnchorPoint = Vector2.new(1, 1),
BackgroundTransparency = 1,
Parent = aDp
}, {
dQ('UIListLayout', {
HorizontalAlignment = Enum.HorizontalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
Padding = UDim.new(0, rO.ListPadding)
})
})
end

function rN:New(aJ)
local ab, bw = {Closed = false}, xJ.Notification
aJ.Title = aJ.Title or 'Title'
aJ.Content = aJ.Content or 'Content'
aJ.SubContent = aJ.SubContent or ''
aJ.Duration = aJ.Duration or nil
aJ.Buttons = aJ.Buttons or {}
aJ.Sound = aJ.Sound or {}
aJ.Sound.Parent = aDo
aJ.Sound.PlayOnRemove = true
ab.AcrylicPaint = aDn.AcrylicPaint()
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
Padding = UDim.new(0, xJ.IsMobile and 2 or 3)
}),
ab.ContentLabel,
ab.SubContentLabel
})
local ZV = dQ('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(bw.CloseIconSize, bw.CloseIconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() kq(nt.Modules.Icons):SetIcon(ZV, kq(ZT.Parent.Assets).Close) end)
ab.CloseButton = dQ('TextButton', {
Text = '',
Position = UDim2.new(1, -bw.TitleX, 0, xJ.IsMobile and 8 or 13),
Size = UDim2.fromOffset(bw.CloseSize, bw.CloseSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1
}, {ZV})
ab.Root = dQ('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromScale(1, 0)}, {ab.AcrylicPaint.Frame, ab.Title, ab.CloseButton, ab.LabelHolder})
if aJ.Content == '' then
ab.ContentLabel.Visible = false
end
if aJ.SubContent == '' then
ab.SubContentLabel.Visible = false
end
ab.Holder = dQ('Frame', {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), Parent = rN.Holder}, {ab.Root})
local HW = HV.GroupMotor.new {Scale = 1, Offset = 60}
HW:onStep(function(ZW)
ab.Root.Position = UDim2.new(ZW.Scale, ZW.Offset, 0, 0)
end)
ZU.AddSignal(ab.CloseButton.MouseButton1Click, function()
ab:Close()
end)

function ab:Open()
local aDq = ab.LabelHolder.AbsoluteSize.Y
ab.Holder.Size = UDim2.new(1, 0, 0, bw.BaseHeight + aDq)
if aJ.Sound.SoundId then
ab.Sound = dQ('Sound', aJ.Sound)
if not ab.Sound.IsLoaded then
ab.Sound.Loaded:Wait()
end
ab.Sound:Destroy()
ab.Sound = nil
end
HW:setGoal {Scale = xK(0, {frequency = 5}), Offset = xK(0, {frequency = 5})}
end

function ab:Close()
if not ab.Closed then
ab.Closed = true
task.spawn(function()
HW:setGoal {Scale = xK(1, {frequency = 5}), Offset = xK(60, {frequency = 5})}
task.wait(0.4)
if kq(nt).UseAcrylic then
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
return rN
end)()
end,




[8] = function()
local bhO, aDr, ZX = g(8)
return (function(...)
local nu, ZY = game:GetService'TweenService', aDr.Parent.Parent
local im, gv = ZX(ZY.Modules.Creator), ZX(ZY.Modules.Layout)
local eG = im.New
return function(nv, aDs, io, HX, aDt)
local xL = typeof(nv) == 'table' and tostring(nv.Title or nv.Name or '') or tostring(nv or '')
local HY = typeof(nv) == 'table' and nv.Icon or aDt
HX = math.max(tonumber(HX) or 0, 0)
local kr = gv.Sidebar
local rP, rQ, Y = HX * kr.SectionIndent, kr.SectionBaseHeight, {Collapsed = false, TargetHeight = 0}
Y.Layout = eG('UIListLayout', {Padding = UDim.new(0, kr.SectionPadding)})
Y.Container = eG('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, rQ),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {eG('UIPadding', {PaddingLeft = UDim.new(0, kr.SectionPadding)}), Y.Layout})
local xM = eG('ImageLabel', {
Size = UDim2.fromOffset(gv.Card.IconSize, gv.Card.IconSize),
Position = UDim2.new(1, -gv.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Rotation = 0,
ThemeTag = {ImageColor3 = 'Text'}
})
if io and io.Utilities and io.Utilities.Icons then
pcall(function() io.Utilities.Icons:SetIcon(xM, 'chevron-down') end)
end
local HZ = gv.IsMobile and 9 or 12
local Ia = gv.IsMobile and 13 or 15
local ZZ = typeof(HY) == 'string' and HY ~= ''
local xN = nil
if ZZ then
xN = eG('ImageLabel', {
Name = 'SectionIcon',
Size = UDim2.fromOffset(Ia, Ia),
Position = UDim2.new(0, HZ, 0.5, 0),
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
if io and io.Utilities and io.Utilities.Icons then
pcall(function() io.Utilities.Icons:SetIcon(xN, HY) end)
end
end
local aaa = ZZ and (HZ + Ia + (gv.IsMobile and 6 or 8)) or HZ
Y.TitleLabel = eG('TextLabel', {
RichText = true,
Text = im.TranslateRaw(xL),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = kr.SectionTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(aaa + (gv.IsMobile and 24 or 30)), 1, 0),
Position = UDim2.fromOffset(aaa, 0),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
im.BindFont(Y.TitleLabel, kr.SectionTextSize, {maxCap = 19, deltaScale = 0.65})
im.BindLocale(Y.TitleLabel, 'Text', function()
return im.TranslateRaw(xL)
end)

function Y:SetTitle(aDu)
xL = aDu
Y.TitleLabel.Text = im.TranslateRaw(xL)
end
local Ib = {
eG('UICorner', {CornerRadius = UDim.new(0, gv.Card.Radius)}),
eG('UIStroke', {Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}}),
Y.TitleLabel,
xM
}
if xN then
Ib[#Ib + 1] = xN
end
local aab = eG('TextButton', {
Size = UDim2.new(1, 0, 0, kr.SectionHeaderHeight),
BackgroundTransparency = 0.88,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, Ib)
Y.Root = eG('Frame', {
BackgroundTransparency = 1,
Size = UDim2.new(1, -rP, 0, rQ),
Position = UDim2.fromOffset(rP, 0),
LayoutOrder = 7,
Parent = aDs,
ClipsDescendants = true
}, {aab, Y.Container})

local function aDv()
Y.TargetHeight = Y.Layout.AbsoluteContentSize.Y
if not Y.Collapsed then
Y.Container.Size = UDim2.new(1, 0, 0, Y.TargetHeight)
Y.Root.Size = UDim2.new(1, -rP, 0, Y.TargetHeight + rQ)
end
end
im.AddSignal(Y.Layout:GetPropertyChangedSignal'AbsoluteContentSize', aDv)

function Y:Toggle()
Y.Collapsed = not Y.Collapsed
local nw = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
if Y.Collapsed then
nu:Create(xM, nw, {Rotation = -90}):Play()
nu:Create(Y.Container, nw, {Size = UDim2.new(1, 0, 0, 0)}):Play()
nu:Create(Y.Root, nw, {Size = UDim2.new(1, -rP, 0, rQ)}):Play()
else
nu:Create(xM, nw, {Rotation = 0}):Play()
nu:Create(Y.Container, nw, {Size = UDim2.new(1, 0, 0, Y.TargetHeight)}):Play()
nu:Create(Y.Root, nw, {Size = UDim2.new(1, -rP, 0, Y.TargetHeight + rQ)}):Play()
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
im.AddSignal(aab.MouseButton1Click, function()
Y:Toggle()
end)
return Y
end
end)()
end,




[9] = function()
local bhP, aDw, rR = g(9)
return (function(...)
local rS = aDw.Parent.Parent
local aac, at, bm, Ic = rR(rS.Packages.Flipper), rR(rS.Modules.Creator), rR(rS.Modules.Layout), game:GetService'TweenService'
local aK, aad, bhQ, m = at.New, aac.Spring.new, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Window = nil,
Tabs = {},
UserTabs = {},
SelectedTab = 0,
SelectedItem = nil,
TabCount = 0,
SearchQuery = '',
SearchVisibility = {}
}

local function aDx(aae)
if typeof(aae) ~= 'string' then
return ''
end
return (aae:lower():gsub('^%s+', ''):gsub('%s+$', ''))
end

local function aaf(ks)
return ks:IsA'UIListLayout' or ks:IsA'UIPadding' or ks:IsA'UIGridLayout' or ks:IsA'UITableLayout' or ks:IsA'UIPageLayout' or ks:IsA'UIAspectRatioConstraint' or ks:IsA'UISizeConstraint'
end

local function kt(Id, aDy)
return typeof(Id) == 'string' and Id ~= '' and string.find(string.lower(Id), aDy, 1, true) ~= nil
end

local function aag(ku, xO)
if ku:IsA'TextLabel' or ku:IsA'TextButton' or ku:IsA'TextBox' then
if kt(ku.Text, xO) then
return true
end
end
if ku:IsA'TextBox' and kt(ku.PlaceholderText, xO) then
return true
end
for _, nx in next, ku:GetDescendants() do
if nx:IsA'TextLabel' or nx:IsA'TextButton' or nx:IsA'TextBox' then
if kt(nx.Text, xO) then
return true
end
end
if nx:IsA'TextBox' and kt(nx.PlaceholderText, xO) then
return true
end
end
return false
end

local function xP(aah, Ie)
if aah[Ie] == nil then
aah[Ie] = Ie.Visible
end
end

local function aai(rT, aDz)
if typeof(rT) ~= 'string' or rT == '' then
return nil
end
return rT:find'^rbxasset[://|id://]' == nil and aDz.Utilities:GetIcon(rT) or {Image = rT, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero}
end

local function aaj(aDA)
return aK('ScrollingFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Parent = aDA.ContainerHolder,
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

local function aak(If)
local aal = If.UIListLayout
at.AddSignal(aal:GetPropertyChangedSignal'AbsoluteContentSize', function()
local aam = UDim2.fromOffset(0, aal.AbsoluteContentSize.Y + 2)
if If.CanvasSize ~= aam then
If.CanvasSize = aam
end
end)
end

local function Ig(ip, aan, aao, aDB, aap)
function ip:Section(aDC, aDD)
local aaq = ip.Type == 'Section' and ((ip.SectionDepth or 0) + 1) or 0
local gw, kv = {Type = 'Section', SectionDepth = aaq}, rR(rS.Components.Section)(aDC, aDB, aao, aaq, aDD)
gw.Container = kv.Container
gw.ScrollFrame = aap
gw.Toggle = function()
kv:Toggle()
end
gw.Expand = function()
kv:Expand()
end
gw.Collapse = function()
kv:Collapse()
end
gw.SetTitle = function(_, aDE)
kv:SetTitle(aDE)
end
ip.Container = kv.Container
Ig(gw, aan, aao, kv.Container, aap)
setmetatable(gw, aan)
return gw
end
ip.CreateSection = ip.Section
ip.AddSection = ip.Section
end

local function aar()
for _, aas in next, m.Tabs do
aas.ContainerFrame.Visible = false
for _, aDF in next, aas.SubTabs do
aDF.ContainerFrame.Visible = false
end
end
end

local function ny(dh)
local rU, xQ = dh.SubTabCount > 0 and (dh.Expanded or dh.SearchExpanded), 0
dh.Chevron.Visible = dh.SubTabCount > 0
dh.DropdownHitbox.Visible = dh.SubTabCount > 0
dh.Chevron.Rotation = rU and 0 or -90
local Ih = 0
for _, xR in next, dh.SubTabs do
local Ii = m.SearchQuery == '' or xR.SearchVisible ~= false
xR.Root.Visible = rU and Ii
xR.Frame.Visible = rU and Ii
if rU and Ii then
Ih += 1
xQ += xR.Root.Size.Y.Offset
end
end
if Ih > 1 then
xQ += dh.SubTabLayout.Padding.Offset * (Ih - 1)
end
dh.SubTabHolder.Visible = rU
dh.SubTabHolder.Size = UDim2.new(1, 0, 0, xQ)
dh.Root.Size = UDim2.new(1, 0, 0, bm.Sidebar.TabHeight + xQ)
end

local function rV(ca)
local nz, xS, xT, Ij = ca.SubTabCount > 0 and (ca.Expanded or ca.SearchExpanded), TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), 0, 0
ca.Chevron.Visible = ca.SubTabCount > 0
ca.DropdownHitbox.Visible = ca.SubTabCount > 0
for _, xU in next, ca.SubTabs do
local Ik = m.SearchQuery == '' or xU.SearchVisible ~= false
xU.Root.Visible = nz and Ik
xU.Frame.Visible = nz and Ik
if nz and Ik then
Ij += 1
xT += xU.Root.Size.Y.Offset
end
end
if Ij > 1 then
xT += ca.SubTabLayout.Padding.Offset * (Ij - 1)
end
if nz then
ca.SubTabHolder.Visible = true
end
Ic:Create(ca.Chevron, xS, {Rotation = nz and 0 or -90}):Play()
Ic:Create(ca.SubTabHolder, xS, {Size = UDim2.new(1, 0, 0, xT)}):Play()
Ic:Create(ca.Root, xS, {Size = UDim2.new(1, 0, 0, bm.Sidebar.TabHeight + xT)}):Play()
if not nz then
task.delay(xS.Time, function()
if not ca.Expanded and not ca.SearchExpanded then
ca.SubTabHolder.Visible = false
end
end)
end
end

local function aDG(Il, aDH, aDI)
if kt(Il.Name, aDH) or aDI then
return Il
end
for _, aat in next, Il.SubTabs do
if aat.SearchVisible then
return aat
end
end
return nil
end

local function aau(aav, aDJ, xV, aDK, bhR)
aav.Shadow = aK('Frame', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1,
Visible = false,
ZIndex = 1,
Parent = aDJ
}, {aK('UICorner', {CornerRadius = aDK})})
xV.ZIndex = 2
for _, Im in next, xV:GetDescendants() do
if Im:IsA'GuiObject' then
Im.ZIndex = math.max(Im.ZIndex, 3)
end
end
aav.SetElevation = function(bhS)
if xV.Position ~= UDim2.fromOffset(0, 0) then
xV.Position = UDim2.fromOffset(0, 0)
end
end
end

function m:Init(aDL)
m.Window = aDL
return m
end

function m:GetCurrentTabPos()
if not m.SelectedItem or not m.SelectedItem.Frame then
return 0
end
local aDM, aDN = m.Window.TabHolder.AbsolutePosition.Y, m.SelectedItem.Frame.AbsolutePosition.Y
return aDN - aDM
end

function m:RestoreSearch()
for xW, aDO in next, m.SearchVisibility do
if typeof(xW) == 'Instance' and xW.Parent and xW:IsA'GuiObject' then
xW.Visible = aDO
end
end
for _, xX in next, m.Tabs do
xX.SearchExpanded = false
xX.Root.Visible = true
for _, aDP in next, xX.SubTabs do
aDP.SearchVisible = nil
end
ny(xX)
end
table.clear(m.SearchVisibility)
end

function m:SelectItem(aaw, bL)
local dR, dS = m.Window, m.Tabs[aaw]
if not dS or not bL or not bL.Frame or bL.Frame.Visible == false then
return
end
if m.SelectedItem == bL and bL.ContainerFrame and bL.ContainerFrame.Visible then
return
end
local iq = m._prevTab
local gx = m._prevItem
m.SelectedTab = aaw
m.SelectedItem = bL
m._prevTab = dS
m._prevItem = bL

if iq or gx then
if gx and gx ~= bL and gx ~= dS then
if gx.SetTransparency then gx.SetTransparency(0.99) end
if gx.SetElevation then gx.SetElevation(false) end
gx.Selected = false
end
if iq and iq ~= dS then
if iq.SetTransparency then iq.SetTransparency(0.97) end
if iq.SetElevation then iq.SetElevation(false) end
iq.Selected = false
end
else
for _, xY in next, m.Tabs do
xY.SetTransparency(0.97)
xY.SetElevation(false)
xY.Selected = false
for _, In in next, xY.SubTabs do
In.SetTransparency(0.99)
In.SetElevation(false)
In.Selected = false
end
end
end

if bL.Type == 'SubTab' then
dS.SetTransparency(0.84)
dS.SetElevation(false)
dS.Selected = true
bL.SetTransparency(0.72)
bL.SetElevation(true)
bL.Selected = true
dS.Expanded = true
ny(dS)
else
dS.SetTransparency(0.8)
dS.SetElevation(true)
dS.Selected = true
end
dR.TabDisplay.Text = bL.Name
m._animSeq = (m._animSeq or 0) + 1
dR.SelectorPosMotor:setGoal(aad(m:GetCurrentTabPos(), {frequency = 9, dampingRatio = 1}))

if m._activeContainer and m._activeContainer ~= bL.ContainerFrame then
m._activeContainer.Visible = false
elseif not m._activeContainer then
aar()
end
bL.ContainerFrame.Visible = true
m._activeContainer = bL.ContainerFrame
if dR.ContainerAnim then
dR.ContainerAnim.Visible = false
end
if dR.ContainerHolder and dR.ContainerHolder.Parent ~= dR.ContainerCanvas then
dR.ContainerHolder.Parent = dR.ContainerCanvas
end
if dR.ContainerPosMotor then
dR.ContainerPosMotor:setGoal(aac.Instant.new(6))
dR.ContainerPosMotor:setGoal(aad(0, {frequency = 14, dampingRatio = 1}))
end
end

function m:SelectTab(Io)
local Ip = m.UserTabs[Io] or m.Tabs[Io]
if Ip then
local aax = Io
for aDQ, aDR in next, m.Tabs do
if aDR == Ip then
aax = aDQ
break
end
end
m:SelectItem(aax, Ip)
end
end

function m:ApplySearch(gy)
gy = aDx(gy)
m.SearchQuery = gy
if gy == '' then
m:RestoreSearch()
if m.SelectedItem and m.SelectedItem.Frame and m.SelectedItem.Frame.Visible then
m.Window.TabDisplay.Text = m.SelectedItem.Name
elseif m.UserTabs[1] or m.Tabs[1] then
m:SelectTab(1)
end
return
end
local Iq, rW = false
for aDS = 1, m.TabCount do
local dT, xZ, ya = m.Tabs[aDS], false, false
for _, rX in next, dT.ContainerFrame:GetChildren() do
if rX:IsA'GuiObject' and not aaf(rX) then
local aay = aag(rX, gy)
xP(m.SearchVisibility, rX)
rX.Visible = aay
xZ = xZ or aay
end
end
for _, rY in next, dT.SubTabs do
local Ir = false
for _, rZ in next, rY.ContainerFrame:GetChildren() do
if rZ:IsA'GuiObject' and not aaf(rZ) then
local aaz = aag(rZ, gy)
xP(m.SearchVisibility, rZ)
rZ.Visible = aaz
Ir = Ir or aaz
end
end
rY.SearchVisible = kt(rY.Name, gy) or Ir
ya = ya or rY.SearchVisible
xP(m.SearchVisibility, rY.Root)
end
local aaA = kt(dT.Name, gy) or xZ or ya
xP(m.SearchVisibility, dT.Frame)
dT.Frame.Visible = aaA
dT.Root.Visible = aaA
dT.SearchExpanded = ya
ny(dT)
if not rW then
rW = aDG(dT, gy, xZ)
end
if m.SelectedItem == dT and dT.Frame.Visible then
Iq = true
else
for _, aaB in next, dT.SubTabs do
if m.SelectedItem == aaB and aaB.Root.Visible then
Iq = true
end
end
end
end
if not rW then
aar()
m.Window.TabDisplay.Text = at.Translate('NoResults')
return
end
if not Iq then
for aaC, Is in next, m.Tabs do
if rW == Is then
m:SelectItem(aaC, Is)
return
end
for _, aaD in next, Is.SubTabs do
if rW == aaD then
m:SelectItem(aaC, aaD)
return
end
end
end
end
end

function m:New(aDT, aDU, aDV, nA)
local nB, ir, bC = rR(rS), m.Window, bm.Sidebar
local yb, di = nB.Elements, aai(aDU, nB)
nA = typeof(nA) == 'table' and nA or {}
local It = nA.IsSystem == true
local Iu = nA.LocaleKey
m.TabCount = m.TabCount + 1
local nC = m.TabCount
local aaE = aDT
local aaF = Iu and at.Translate(Iu) or at.TranslateRaw(aaE)
local k = {
Selected = false,
Expanded = false,
SearchExpanded = false,
RawName = aaE,
LocaleKey = Iu,
Name = aaF,
IsSystem = It,
Type = 'Tab',
SubTabs = {},
SubTabCount = 0
}
if not It then
m.UserTabs[#m.UserTabs + 1] = k
end
local aDW = nA.LayoutOrder or (It and 999999 or #m.UserTabs)
k.Root = aK('Frame', {
Size = UDim2.new(1, 0, 0, bC.TabHeight),
BackgroundTransparency = 1,
Parent = aDV,
LayoutOrder = aDW,
ClipsDescendants = true
})
k.TitleLabel = aK('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = di ~= nil and UDim2.new(0, bm.IsMobile and 26 or 38, 0.5, 0) or UDim2.new(0, bm.IsMobile and 8 or 14, 0.5, 0),
Text = aaF,
RichText = true,
TextColor3 = Color3.fromRGB(255, 255, 255),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = bC.TabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bm.IsMobile and -36 or -54, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'Text'}
})
at.BindFont(k.TitleLabel, bC.TabTextSize, {maxCap = 17, deltaScale = 0.5})
at.BindLocale(k.TitleLabel, 'Text', function()
local Iv = k.LocaleKey and at.Translate(k.LocaleKey) or at.TranslateRaw(k.RawName)
k.Name = Iv
if m.SelectedItem == k and m.SearchQuery == '' and ir and ir.TabDisplay then
ir.TabDisplay.Text = Iv
end
return Iv
end)
k.Frame = aK('TextButton', {
Size = UDim2.new(1, 0, 0, bC.TabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.97,
Parent = k.Root,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
aK('UICorner', {CornerRadius = UDim.new(0, bC.TabCorner)}),
aK('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
k.TitleLabel,
aK('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bC.TabIconSize, bC.TabIconSize),
Position = UDim2.new(0, bm.IsMobile and 8 or 12, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = di and di.ImageRectOffset or Vector2.zero,
ImageRectSize = di and di.ImageRectSize or Vector2.zero,
Image = di and di.Image or nil,
ImageColor3 = (di and di.Colored) and Color3.new(1, 1, 1) or Color3.fromRGB(115, 192, 255),
ZIndex = 3,
ThemeTag = if di and di.Colored then nil else {ImageColor3 = 'Accent'}
}, (di and di.Colored) and {} or {
aK('UIGradient', {
Rotation = 45,
Color = ColorSequence.new(Color3.fromRGB(190, 232, 255), Color3.fromRGB(255, 255, 255))
})
})
})
aau(k, k.Root, k.Frame, UDim.new(0, bC.TabCorner), 0.86)
local aaG = bm.IsMobile and 12 or 14
k.Chevron = aK('ImageLabel', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -(bm.IsMobile and 8 or 12), 0.5, 0),
Size = UDim2.fromOffset(aaG, aaG),
BackgroundTransparency = 1,
Visible = false,
Rotation = -90,
ZIndex = 3,
Parent = k.Frame,
ThemeTag = {ImageColor3 = 'SubText'}
})
nB.Utilities.Icons:SetIcon(k.Chevron, 'chevron-down')
local aaH = bm.IsMobile and 24 or 32
k.DropdownHitbox = aK('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, 0, 0.5, 0),
Size = UDim2.fromOffset(aaH, aaH),
BackgroundTransparency = 1,
Text = '',
Visible = false,
ZIndex = 4,
Parent = k.Frame
})
k.SubTabLayout = aK('UIListLayout', {Padding = UDim.new(0, bm.IsMobile and 2 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
k.SubTabHolder = aK('Frame', {
Size = UDim2.new(1, 0, 0, 0),
Position = UDim2.fromOffset(0, bC.TabHeight),
BackgroundTransparency = 1,
Visible = false,
Parent = k.Root,
ClipsDescendants = true
}, {aK('UIPadding', {PaddingLeft = UDim.new(0, bC.SubTabIndent)}), k.SubTabLayout})
at.AddSignal(k.SubTabLayout:GetPropertyChangedSignal'AbsoluteContentSize', function()
ny(k)
end)
k.ContainerFrame = aaj(ir)
aak(k.ContainerFrame)
k.Motor, k.SetTransparency = at.SpringMotor(0.97, k.Frame, 'BackgroundTransparency')

function k:ToggleSubTabs()
if k.SubTabCount == 0 then
return
end
if k.Expanded and m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nC, k)
end
k.Expanded = not k.Expanded
rV(k)
end

function k:ExpandSubTabs()
if k.SubTabCount == 0 or k.Expanded then
return
end
k.Expanded = true
rV(k)
end

function k:CollapseSubTabs()
if not k.Expanded then
return
end
if m.SelectedItem and m.SelectedItem.ParentTab == k then
m:SelectItem(nC, k)
end
k.Expanded = false
rV(k)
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
m:SelectItem(nC, k)
end)
at.AddSignal(k.DropdownHitbox.MouseButton1Click, function()
k:ToggleSubTabs()
end)
m.Tabs[nC] = k
k.Container = k.ContainerFrame
k.ScrollFrame = k.ContainerFrame
Ig(k, yb, nB, k.ContainerFrame, k.ContainerFrame)

function k:SubTab(yc)
assert(typeof(yc) == 'table', 'SubTab - Missing config table')
assert(yc.Title, 'SubTab - Missing Title')
k.SubTabCount = k.SubTabCount + 1
local aaI = yc.Title
local aaJ, is, O = k.SubTabCount, aai(yc.Icon, nB), {RawName = aaI, Name = at.TranslateRaw(aaI), Type = 'SubTab', ParentTab = k, SearchVisible = nil}
O.Root = aK('Frame', {
Size = UDim2.new(1, 0, 0, bC.SubTabHeight),
BackgroundTransparency = 1,
Parent = k.SubTabHolder,
Visible = false,
LayoutOrder = aaJ
})
O.TitleLabel = aK('TextLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = is ~= nil and UDim2.new(0, bm.IsMobile and 24 or 34, 0.5, 0) or UDim2.new(0, bm.IsMobile and 8 or 14, 0.5, 0),
Text = O.Name,
RichText = true,
TextColor3 = Color3.fromRGB(220, 220, 220),
TextTransparency = 0,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = bC.SubTabTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, bm.IsMobile and -26 or -34, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
ThemeTag = {TextColor3 = 'SubText'}
})
at.BindFont(O.TitleLabel, bC.SubTabTextSize, {maxCap = 15, deltaScale = 0.5})
at.BindLocale(O.TitleLabel, 'Text', function()
local Iw = at.TranslateRaw(O.RawName)
O.Name = Iw
if m.SelectedItem == O and m.SearchQuery == '' and ir and ir.TabDisplay then
ir.TabDisplay.Text = Iw
end
return Iw
end)
O.Frame = aK('TextButton', {
Size = UDim2.new(1, 0, 0, bC.SubTabHeight),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 0.99,
Parent = O.Root,
Visible = false,
ThemeTag = {BackgroundColor3 = 'Tab'},
Text = ''
}, {
aK('UICorner', {CornerRadius = UDim.new(0, bC.SubTabCorner)}),
aK('UIStroke', {Transparency = 0.55, ThemeTag = {Color = 'InElementBorder'}}),
O.TitleLabel,
aK('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(bC.SubTabIconSize, bC.SubTabIconSize),
Position = UDim2.new(0, bm.IsMobile and 8 or 14, 0.5, 0),
BackgroundTransparency = 1,
ImageRectOffset = is and is.ImageRectOffset or Vector2.zero,
ImageRectSize = is and is.ImageRectSize or Vector2.zero,
Image = is and is.Image or nil,
Visible = is ~= nil,
ZIndex = 3,
ThemeTag = {ImageColor3 = 'SubText'}
})
})
aau(O, O.Root, O.Frame, UDim.new(0, bC.SubTabCorner), 0.9)
O.ContainerFrame = aaj(ir)
aak(O.ContainerFrame)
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
rV(k)
m:SelectItem(nC, O)
end)

function O:Select()
k.Expanded = true
rV(k)
m:SelectItem(nC, O)
end
O.Container = O.ContainerFrame
O.ScrollFrame = O.ContainerFrame
Ig(O, yb, nB, O.ContainerFrame, O.ContainerFrame)
setmetatable(O, yb)
k.SubTabs[aaJ] = O
ny(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return O
end
k.CreateSubTab = k.SubTab
k.AddSubTab = k.SubTab
setmetatable(k, yb)
ny(k)
if m.SearchQuery ~= '' then
m:ApplySearch(m.SearchQuery)
end
return k
end
return m
end)()
end,




[10] = function()
local bhT, aDX, Ix = g(10)
return (function(...)
local aDY, Iy = game:GetService'TextService', aDX.Parent.Parent
local bhU, gz, sa = Ix(Iy.Packages.Flipper), Ix(Iy.Modules.Creator), Ix(Iy.Modules.Layout)
local nD = gz.New
return function(aDZ, dU)
local ag, iu, Iz = {}, sa.IsMobile and 6 or 10, sa.IsMobile and -3 or -5
dU = dU or false
ag.Input = nD('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
TextColor3 = Color3.fromRGB(200, 200, 200),
TextSize = sa.Card.ControlTextSize,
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
ag.Container = nD('Frame', {
BackgroundTransparency = 1,
ClipsDescendants = true,
Position = UDim2.new(0, iu, 0, 0),
Size = UDim2.new(1, -(iu * 2), 1, 0)
}, {ag.Input})
ag.Indicator = nD('Frame', {
Size = UDim2.new(1, -(iu * 2), 0, 2),
Position = UDim2.new(0, iu, 1, Iz),
AnchorPoint = Vector2.new(0, 1),
BackgroundTransparency = dU and 1 or 0.4,
ThemeTag = {BackgroundColor3 = dU and 'InputIndicator' or 'DialogInputLine'}
})
ag.Frame = nD('Frame', {
Size = UDim2.new(0, 0, 0, sa.Card.ControlHeight),
BackgroundTransparency = dU and 0.8 or 0.08,
Parent = aDZ,
ThemeTag = {BackgroundColor3 = dU and 'Input' or 'DialogInput'}
}, {
nD('UICorner', {CornerRadius = UDim.new(0, sa.Card.Radius)}),
nD('UIStroke', {
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
Transparency = dU and 0.35 or 0.45,
ThemeTag = {Color = dU and 'InElementBorder' or 'DialogButtonBorder'}
}),
ag.Indicator,
ag.Container
})

local function sb()
local nE, IA = 2, ag.Container.AbsoluteSize.X
if not ag.Input:IsFocused() or ag.Input.TextBounds.X <= IA - 2 * nE then
ag.Input.Position = UDim2.new(0, nE, 0, 0)
else
local aaK = ag.Input.CursorPosition
if aaK ~= -1 then
local aEa = string.sub(ag.Input.Text, 1, aaK - 1)
local IB = aDY:GetTextSize(aEa, ag.Input.TextSize, ag.Input.Font, Vector2.new(math.huge, math.huge)).X
local aaL = ag.Input.Position.X.Offset + IB
if aaL < nE then
ag.Input.Position = UDim2.fromOffset(nE - IB, 0)
elseif aaL > IA - nE - 1 then
ag.Input.Position = UDim2.fromOffset(IA - IB - nE - 1, 0)
end
end
end
end
task.spawn(sb)
gz.AddSignal(ag.Input:GetPropertyChangedSignal'Text', sb)
gz.AddSignal(ag.Input:GetPropertyChangedSignal'CursorPosition', sb)
gz.AddSignal(ag.Input.Focused, function()
sb()
ag.Indicator.Size = UDim2.new(1, -(iu * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, iu, 1, Iz)
ag.Indicator.BackgroundTransparency = 0
gz.OverrideTag(ag.Frame, {BackgroundColor3 = dU and 'InputFocused' or 'DialogHolder'})
gz.OverrideTag(ag.Indicator, {BackgroundColor3 = 'Accent'})
end)
gz.AddSignal(ag.Input.FocusLost, function()
sb()
ag.Indicator.Size = UDim2.new(1, -(iu * 2), 0, 2)
ag.Indicator.Position = UDim2.new(0, iu, 1, Iz)
ag.Indicator.BackgroundTransparency = dU and 1 or 0.4
gz.OverrideTag(ag.Frame, {BackgroundColor3 = dU and 'Input' or 'DialogInput'})
gz.OverrideTag(ag.Indicator, {BackgroundColor3 = dU and 'InputIndicator' or 'DialogInputLine'})
end)
return ag
end
end)()
end,




[11] = function()
local bhV, aEb, IC = g(11)
return (function(...)
local ID = aEb.Parent.Parent
local gA, IE = IC(ID.Modules.Creator), IC(ID.Modules.Layout)
local dV, sc = gA.New, gA.AddSignal
return function(eH)
local bx, nF, bD = {}, IC(ID), IE.TitleBar

local function IF(sd, aEc, aEd, aEe, aEf)
local dW = {Callback = aEf or function() end, OnDebounce = false}
local aaM = dV('ImageLabel', {
Image = typeof(sd) == 'table' and sd.Image or '',
Size = UDim2.fromOffset(bD.IconSize, bD.IconSize),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Name = 'Icon',
ThemeTag = {ImageColor3 = 'Text'}
})
if typeof(sd) == 'string' and sd ~= '' then
pcall(function() nF.Utilities.Icons:SetIcon(aaM, sd) end)
end
dW.Frame = dV('TextButton', {
Size = UDim2.fromOffset(bD.ButtonSize, bD.ButtonSize),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 0.9,
Parent = aEd,
Position = aEc,
Text = '',
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
dV('UICorner', {CornerRadius = UDim.new(0, bD.ButtonCorner)}),
dV('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
aaM
})
local bhW, yd = gA.SpringMotor(0.9, dW.Frame, 'BackgroundTransparency')
sc(dW.Frame.MouseEnter, function()
yd(0.82)
end)
sc(dW.Frame.MouseLeave, function()
yd(0.9, true)
end)
sc(dW.Frame.MouseButton1Down, function()
yd(0.72)
end)
sc(dW.Frame.MouseButton1Up, function()
yd(0.82)
end)
sc(dW.Frame.MouseButton1Click, function(...)
if not dW.OnDebounce then
dW.OnDebounce = true
task.delay(aEe, rawset, dW, 'OnDebounce', false)
dW.Callback(...)
end
end)
return dW
end
bx.Frame = dV('Frame', {Size = UDim2.new(1, 0, 0, bD.Height), BackgroundTransparency = 1, Parent = eH.Parent}, {
dV('Frame', {
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})
bx.TitleHolder = dV('Frame', {
Size = UDim2.new(1, -bD.TitleRightReserve, 1, 0),
Parent = bx.Frame,
Position = UDim2.new(0, bD.TitleLeft, 0, 0),
ClipsDescendants = true,
BackgroundTransparency = 1
}, {
dV('UIListLayout', {
Padding = UDim.new(0, IE.IsMobile and 5 or 6),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local aaN = IE.IsMobile and 18 or 24
local aEg = eH.Logo ~= false
bx.Logo = dV('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(aaN, aaN),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ResampleMode = Enum.ResamplerMode.Default,
Image = '',
Visible = false,
Parent = bx.TitleHolder
}, {dV('UICorner', {CornerRadius = UDim.new(0, 5)})})
if aEg then
task.spawn(function()
local IG, kw
if typeof(eH.Logo) == 'string' and eH.Logo ~= '' or typeof(eH.Logo) == 'number' then
IG, kw = gA.ResolveImageAsset(tostring(eH.Logo), 'Rez/logo')
else
kw = gA.EnsureDefaultLogoAsset()
IG = kw ~= nil and kw ~= ''
end
if IG and typeof(kw) == 'string' and kw ~= '' and bx.Logo.Parent then
bx.Logo.Image = kw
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
TextSize = bD.TitleTextSize,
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
TextSize = bD.SubTitleTextSize,
TextXAlignment = 'Left',
TextYAlignment = 'Center',
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
bx.CloseButton = IF(nF.Utilities:GetIcon'Close', UDim2.new(1, -bD.RightMargin, 0, bD.ButtonTop), bx.Frame, 0, function()
nF.CreatedWindow:Dialog {
Title = gA.Translate('CloseTitle'),
Content = gA.Translate('CloseConfirm'),
Buttons = {{Title = gA.Translate('Yes'), Callback = nF.Destroy}, {Title = gA.Translate('No')}}
}
end)
bx.MaxButton = IF(nF.Utilities:GetIcon'Max', UDim2.new(1, -(bD.RightMargin + bD.ButtonPitch), 0, bD.ButtonTop), bx.Frame, 0, function()
eH.Window.Maximize(not eH.Window.Maximized)
end)
bx.MinButton = IF(nF.Utilities:GetIcon'Min', UDim2.new(1, -(bD.RightMargin + bD.ButtonPitch * 2), 0, bD.ButtonTop), bx.Frame, 0, function()
eH.Window:Minimize()
end)
return bx
end
end)()
end,




[12] = function()
local bhX, ye, dj = g(12)
return (function(...)
local nG = ye.Parent.Parent
local dX, j, aEh, iv, yf, aaO, se = dj(nG.Packages.Flipper), dj(nG.Modules.Creator), dj(nG.Modules.Acrylic), dj(nG.Modules.Layout), dj(nG.Packages.Signal), dj(ye.Parent.Assets), ye.Parent
local aaP, V, aEi = dj(se.Button), dj(nG), game:GetService'HttpService'
local sf, yg, aEj, sg, gB, i = V.Utilities:Clone(game:GetService'UserInputService'), V.Utilities:Clone(game:GetService'Players').LocalPlayer:GetMouse(), V.Utilities:Clone(game:GetService'Workspace').CurrentCamera, dX.Spring.new, dX.Instant.new, j.New
return function(bn)
assert(typeof(bn.Mobile) == 'table', "Config key 'Mobile' must be a table!")
assert(typeof(bn.Mobile.GetIcon) == 'function', "Mobile Config key 'GetIcon' must be a function!")
assert(typeof(bn.Mobile.Size) == 'UDim2', "Mobile Config key 'Size' must be a UDim2!")
local IH, cG = game:GetService'Players', game:GetService'TweenService'
local aEk, aEl = game:GetService'RunService', game:GetService'Stats'
local z, bo, cH, gC = iv.IsMobile, iv.Window, iv.Sidebar, iv.TitleBar
local II, aEm = iv.ResolveWindowSize(bn.Size, bn.MinSize)
local aaQ = iv.GetViewportSize()
local bp, c, IJ, aaR, aaS, sh = IH.LocalPlayer, {
Minimized = false,
OnMinimized = yf.new(),
PostMinimized = yf.new(),
Maximized = false,
OnMaximized = yf.new(),
PostMaximized = yf.new(),
Size = II,
MinSize = aEm,
CurrentPos = 0,
TabWidth = 0,
Position = UDim2.fromOffset(math.max(0, math.floor((aaQ.X - II.X.Offset) / 2)), math.max(0, math.floor((aaQ.Y - II.Y.Offset) / 2)))
}, false
local yh, aaT = false
local aaU = false
c.AcrylicPaint = aEh.AcrylicPaint()
c.TabWidth = z and math.min(bn.TabWidth or bo.DefaultTabWidth, 100) or (bn.TabWidth or bo.DefaultTabWidth)
local IK, aEn = math.floor(cH.TabHeight / 2), z and 12 or 18
local si, yi, aaV, aEo, cI = cH.SearchHeight, cH.SearchGap, cH.PlayerCardHeight, cH.PlayerCardGap, (typeof(bn.Config) == 'table' and typeof(bn.Config.Profile) == 'table' and {(bn.Config.Profile)} or {{}})[1]
local aEp = typeof(bn.SubTitle) == 'string' and bn.SubTitle:match('discord%.gg/([%w%-_]+)')
local IL = aEp or 'rezhub'
local bhY = (typeof(cI.DiscordTitle) == 'string' and {(cI.DiscordTitle)} or {'Discord Hub'})[1]
local IM = (typeof(cI.DiscordInvite) == 'string' and {(cI.DiscordInvite)} or {'discord.gg/' .. IL})[1]
local aEq = (typeof(cI.DiscordInviteUrl) == 'string' and {(cI.DiscordInviteUrl)} or {'https://discord.gg/' .. IL})[1]
local nH = aEq:match('discord%.gg/([%w%-_]+)') or IM:match('discord%.gg/([%w%-_]+)') or IL
local bhZ, bia, bib, bic, aEr, IN, aaW = (typeof(cI.OwnerLabel) == 'string' and {(cI.OwnerLabel)} or {'Owner'})[1], (typeof(cI.Owner) == 'string' and {(cI.Owner)} or {'rez'})[1], (typeof(cI.CoOwnerLabel) == 'string' and {(cI.CoOwnerLabel)} or {'Discord'})[1], (typeof(cI.CoOwner) == 'string' and {(cI.CoOwner)} or {'discord.gg/' .. nH})[1], si + yi + IK, i('Frame', {
Size = UDim2.fromOffset(3, 0),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(z and 3 or 6, IK),
AnchorPoint = Vector2.new(0, 0.5),
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {i('UICorner', {CornerRadius = UDim.new(0, 2)})}), i('Frame', {
Size = UDim2.fromOffset(20, 20),
BackgroundTransparency = 1,
Position = UDim2.new(1, -20, 1, -20),
ZIndex = 15
})
c.TabHolder = i('ScrollingFrame', {
Size = UDim2.new(1, 0, 1, -(si + yi)),
Position = UDim2.fromOffset(0, si + yi),
BackgroundTransparency = 1,
ScrollBarImageTransparency = 0.9,
ScrollBarThickness = 2,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0),
ScrollingDirection = Enum.ScrollingDirection.Y
}, {i('UIListLayout', {Padding = UDim.new(0, cH.TabListPadding), SortOrder = Enum.SortOrder.LayoutOrder})})
local IO = i('Frame', {
Size = UDim2.new(1, -(bo.SidebarInset * 2), 1, -(bo.SidebarInset * 2)),
Position = UDim2.fromOffset(bo.SidebarInset, bo.SidebarInset),
BackgroundTransparency = 1,
ClipsDescendants = true
}, {c.TabHolder, IN})
local nI, yj = bo.OuterMargin, bo.TopOffset
local yk, gD = i('Frame', {
Size = UDim2.new(0, c.TabWidth + (nI * 2), 1, -(yj + nI)),
Position = UDim2.new(0, nI, 0, yj),
BackgroundTransparency = 0.16,
ClipsDescendants = true,
ThemeTag = {BackgroundColor3 = 'DialogHolder'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, z and 8 or 12)}),
i('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'InElementBorder'}}),
IO
}), dj(se.Textbox)(IO, true)
gD.Frame.Size = UDim2.new(1, 0, 0, si)
gD.Frame.Position = UDim2.fromOffset(0, 0)
j.BindLocale(gD.Input, 'PlaceholderText', 'FindSetting')
gD.Input.Text = ''
gD.Input.TextSize = z and 11 or 13
gD.Container.Position = UDim2.fromOffset(z and 18 or 22, 0)
gD.Container.Size = UDim2.new(1, z and -22 or -28, 1, 0)
local aaX = z and 12 or 14
local aaY = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 6 or 7, 0.5, 0),
Size = UDim2.fromOffset(aaX, aaX),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'SubText'}
})
V.Utilities.Icons:SetIcon(aaY, 'search')
aaY.Parent = gD.Frame
c.SearchBox = gD
c.PlayerCard = i('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, 0, 1, 0),
Size = UDim2.new(1, 0, 0, aaV),
BackgroundTransparency = 0.22,
Parent = IO,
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
local aaZ = z and 24 or 36
c.PlayerAvatar = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, z and 7 or 12, 0.5, 0),
Size = UDim2.fromOffset(aaZ, aaZ),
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
local yl, ym, aba, bid, aEs, aEt = true, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), bp and bp.DisplayName or j.Translate('PlayerFallbackName'), bp and (`@{bp.Name}  \u{2022}  ID {bp.UserId}`) or j.Translate('UnavailableText'), c.PlayerCard.UIStroke, c.PlayerCard.UIScale

local function IP(IQ)
c.PlayerAvatar.Image = IQ
if c.ProfileAvatar then
c.ProfileAvatar.Image = IQ
end
if c.ProfileAvatarFallback then
c.ProfileAvatarFallback.ImageTransparency = IQ ~= '' and 1 or 0
end
end

local function abb(aEu)
return j.CopyToClipboard(aEu)
end

local function IR()
local aEv, abc = j.OpenDiscordInvite(nH)
V:Notify {
Title = 'Discord',
Content = aEv and (`{j.Translate('DiscordOpeningNotice')}: {abc}`) or (`{abc} ({j.Translate('ClipboardUnsupported')})`),
Duration = 4
}
end

local function IS(aEw)
return tostring(aEw or ''):match'^%s*(.-)%s*$'
end

local function aEx()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function abd()
if typeof(identifyexecutor) == 'function' then
local aEy, abe = pcall(identifyexecutor)
if aEy and abe then
return tostring(abe)
end
end
return 'Unknown'
end

local function aEz(IT, aEA, abf, aEB)
local abg = aEx()
if typeof(abg) ~= 'function' then
return false, 'HTTP requests are not supported by this executor.'
end
local aEC = {
embeds = {
{
title = `Script {IT}: {abf}`,
color = IT == 'Suggest' and 16766720 or 16740488,
fields = {
{name = 'Name Script', value = abf, inline = false},
{
name = IT == 'Suggest' and 'Suggest' or 'Report Bug',
value = aEB,
inline = false
},
{name = 'Executor', value = abd(), inline = false}
},
footer = {text = 'Time: ' .. os.date'%c'}
}
}
}
local aED, sj = pcall(abg, {
Url = aEA,
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = aEi:JSONEncode(aEC)
})
if not aED then
return false, tostring(sj)
end
if typeof(sj) == 'table' then
local yn = tonumber(sj.StatusCode or sj.Status)
if yn and (yn < 200 or yn >= 300) then
return false, sj.Body or `Request failed ({yn}).`
end
end
return true
end

local function abh()
local abi = si + yi
if not yl then
abi += aaV + aEo
end
c.PlayerCard.Visible = not yl
c.TabHolder.Size = UDim2.new(1, 0, 1, -abi)
end

local function abj()
if yl then
return
end
yl = true
abh()
end

local function sk(abk)
local IU, IV, IW, IX = 0.22, 0.35, 1, 0.35
if abk == 'hover' then
IU = 0.14
IV = 0.18
IW = 1.02
IX = 0.05
elseif abk == 'pressed' then
IU = 0.08
IV = 0
IW = 0.985
IX = 0
end
cG:Create(c.PlayerCard, ym, {BackgroundTransparency = IU}):Play()
cG:Create(aEs, ym, {Transparency = IV}):Play()
cG:Create(aEt, ym, {Scale = IW}):Play()
cG:Create(c.PlayerCardAccent, ym, {BackgroundTransparency = IX}):Play()
end
abh()
sk'default'
if bp then
task.spawn(function()
local aEE, abl, aEF = pcall(function()
return IH:GetUserThumbnailAsync(bp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aEE and abl then
IP(abl)
if not aEF then
task.wait(0.25)
local aEG, abm = pcall(function()
return IH:GetUserThumbnailAsync(bp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
end)
if aEG and abm then
IP(abm)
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
TextSize = cH.TabDisplayTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(bo.ContentInsetX * 2), 0, cH.TabDisplayHeight),
Position = UDim2.fromOffset(z and bo.ContentInsetX or 22, cH.TabDisplayY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
j.BindFont(c.TabDisplay, cH.TabDisplayTextSize, {maxCap = 28, deltaScale = 0.5})
c.TabMeta = i('TextLabel', {
RichText = true,
Text = j.Translate('WorkspaceMeta'),
TextTransparency = 0.1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = cH.TabMetaTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
Size = UDim2.new(1, -(bo.ContentInsetX * 2), 0, cH.TabMetaHeight),
Position = UDim2.fromOffset(z and bo.ContentInsetX or 22, cH.TabMetaY),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'}
}, {i('UITextSizeConstraint', {MaxTextSize = cH.TabMetaTextSize})})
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
local yo = i('Frame', {
Size = UDim2.new(1, -(c.TabWidth + nI * 4), 1, -(yj + nI)),
Position = UDim2.fromOffset(c.TabWidth + nI * 3, yj),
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
}, {c.AcrylicPaint.Frame, yk, yo, aaW})
local IY = i('UIGradient', {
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
local sl = i('Frame', {
Name = 'SheenSweep',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 0,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 9
}, {IY})
local aEH = i('UIGradient', {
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
i('UIStroke', {Thickness = 1, Transparency = 0.45, Color = Color3.fromRGB(255, 255, 255)}, {aEH}),
sl
})
local IZ = false
task.spawn(function()
while not IZ and c.Root and c.Root.Parent do
task.wait(16)
if IZ or not c.Root or not c.Root.Parent then break end
if c.Root.Visible and not c.Minimized then
IY.Offset = Vector2.new(-1.35, 0)
sl.Visible = true
local aEI, abn = pcall(function()
return cG:Create(IY, TweenInfo.new(3.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Offset = Vector2.new(1.35, 0)})
end)
if aEI and abn then abn:Play() end
task.wait(3.7)
if sl and sl.Parent then
sl.Visible = false
end
end
end
end)
c.ToggleScreenGui = nil
c.ToggleButton = nil
c.ToggleGlow = nil
c.ToggleBorderFrame = nil
c.TitleBar = dj(ye.Parent.TitleBar) {Title = bn.Title, SubTitle = bn.SubTitle, Logo = bn.Config and bn.Config.Logo, Parent = c.Root, Window = c}
c.ProfileButton = i('TextButton', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, gC.ProfileOffset, 0.5, 0),
Size = UDim2.fromOffset(gC.ProfileButtonSize, gC.ProfileButtonSize),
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
Size = UDim2.fromOffset(gC.ProfileFallbackSize, gC.ProfileFallbackSize),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'}
}),
i('ImageLabel', {
Name = 'Avatar',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(gC.ProfileAvatarSize, gC.ProfileAvatarSize),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
local aEJ = z and 5 or 7
local abo = gC.ProfileOffset - gC.ProfileButtonSize - aEJ
c.DiscordStatusButton = i('TextButton', {
Name = 'DiscordStatusPill',
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, abo, 0.5, 0),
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
local aEK = i('ImageLabel', {
Name = 'DiscordIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(z and 12 or 14, z and 12 or 14),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(88, 101, 242),
ScaleType = Enum.ScaleType.Fit,
Parent = c.DiscordStatusButton
})
V.Utilities.Icons:SetIcon(aEK, 'discord')
i('Frame', {
Name = 'OnlineDot',
LayoutOrder = 2,
Size = UDim2.fromOffset(z and 5 or 6, z and 5 or 6),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = c.DiscordStatusButton
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
local sm = i('TextLabel', {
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
local function abp()
if c.TitleBar and c.TitleBar.TitleHolder and c.DiscordStatusButton then
local aEL = math.abs(abo) + math.ceil(c.DiscordStatusButton.AbsoluteSize.X) + (z and 14 or 22)
c.TitleBar.TitleHolder.Size = UDim2.new(1, -aEL, 1, 0)
end
end
local function abq(yp)
if not sm or not sm.Parent then
return
end
if yp and yp.members then
local abr = j.FormatNumber(yp.online)
local abs = j.FormatNumber(yp.members)
if z or c.Size.X.Offset < 610 then
sm.Text = `{abr} • {abs}`
else
sm.Text = `{abr} {j.Translate('DiscordOnlineWord')} • {abs} {j.Translate('DiscordMembersWord')}`
end
else
sm.Text = IM
end
abp()
end
j.AddSignal(c.DiscordStatusButton:GetPropertyChangedSignal'AbsoluteSize', abp)
j.AddSignal(V.LanguageChanged, function()
abq(j.DiscordCache and j.DiscordCache[nH])
end)
j.AddSignal(c.DiscordStatusButton.MouseEnter, function()
cG:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseLeave, function()
cG:Create(c.DiscordStatusButton, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.14}):Play()
end)
j.AddSignal(c.DiscordStatusButton.MouseButton1Click, IR)
task.spawn(function()
local abt = true
while c.Root and c.Root.Parent do
local aEM = j.FetchDiscordInviteStats(nH, not abt)
abt = false
abq(aEM)
task.wait(90)
end
end)
c.ProfileAvatar = c.ProfileButton.Avatar
c.ProfileAvatarFallback = c.ProfileButton.FallbackIcon
V.Utilities.Icons:SetIcon(c.ProfileAvatarFallback, 'user-round')
IP(c.PlayerAvatar.Image)
if V.UseAcrylic then
c.AcrylicPaint.AddParent(c.Root)
end
local nJ, kx = dX.GroupMotor.new {X = c.Size.X.Offset, Y = c.Size.Y.Offset}, dX.GroupMotor.new {X = c.Position.X.Offset, Y = c.Position.Y.Offset}
c.SelectorPosMotor = dX.SingleMotor.new(0)
c.SelectorSizeMotor = dX.SingleMotor.new(0)
c.ContainerBackMotor = dX.SingleMotor.new(0)
c.ContainerPosMotor = dX.SingleMotor.new(0)
nJ:onStep(function(abu)
c.Root.Size = UDim2.new(0, abu.X, 0, abu.Y)
end)
kx:onStep(function(abv)
c.Root.Position = UDim2.new(0, abv.X, 0, abv.Y)
end)
local yq, Ja = 0, tick()
c.SelectorPosMotor:onStep(function(Jb)
IN.Position = UDim2.new(0, z and 3 or 6, 0, Jb + aEr)
local abw = tick()
local aEN = math.max(abw - Ja, 0.004)
if yq ~= nil then
c.SelectorSizeMotor:setGoal(sg((math.abs(Jb - yq) / (aEN * 60)) + aEn, {frequency = 8, dampingRatio = 1}))
yq = Jb
end
Ja = abw
end)
c.SelectorSizeMotor:onStep(function(aEO)
IN.Size = UDim2.new(0, 3, 0, aEO)
end)
c.ContainerBackMotor:onStep(function(aEP)
c.ContainerAnim.GroupTransparency = aEP
end)
c.ContainerPosMotor:onStep(function(aEQ)
c.ContainerHolder.Position = UDim2.fromOffset(0, aEQ)
end)
local cl = 0
function c:PlayEntranceAnim(aER, aES, aET)
if not c.Root or not c.Root.Parent then
return
end
local abx = aER or 0.34
local aby = c.Root:FindFirstChild('_RezIntroScale')
if aby then
aby:Destroy()
end
local yr = i('UIScale', {
Name = '_RezIntroScale',
Scale = aES or 0.90,
Parent = c.Root
})
local Jc, Jd = c.Position.X.Offset, c.Position.Y.Offset
if c.Maximized then
Jc, Jd = 0, cl
end
local aEU = Jd + (aET or (z and 14 or 22))
kx:setGoal {X = gB(Jc), Y = gB(aEU)}
kx:step(0)
kx:setGoal {
X = sg(Jc, {frequency = 7.5, dampingRatio = 0.9}),
Y = sg(Jd, {frequency = 7.5, dampingRatio = 0.9})
}
cG:Create(yr, TweenInfo.new(abx, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
task.delay(abx + 0.05, function()
if yr and yr.Parent then
yr:Destroy()
end
end)
end
if bn.Config and bn.Config.Intro == false then
c:PlayEntranceAnim(0.36, 0.90, z and 14 or 22)
end
local ys, yt
local Je = c.Size
function c:SetPortraitMargin(aEV)
local fx = c.Root.Parent.AbsoluteSize
if fx.X <= 0 or fx.Y <= 0 then fx = iv.GetViewportSize() end
cl = math.clamp(aEV, 0, math.max(0,fx.Y - 192))
local aEW = math.max(1, fx.Y - cl - 8)
local sn = math.min(Je.X.Offset, fx.X)
local so = math.min(Je.Y.Offset, aEW)
local Jf = math.clamp(c.Position.X.Offset, 0, math.max(0,fx.X-sn))
local Jg = math.clamp(c.Position.Y.Offset, cl, math.max(cl,fx.Y-so))
c.Position = UDim2.fromOffset(Jf,Jg)
if c.Maximized then
ys, yt = sn,so
sn,so,Jf,Jg = fx.X,fx.Y-cl,0,cl
end
c.Size = UDim2.fromOffset(sn,so)
nJ:setGoal {X=gB(sn),Y=gB(so)}
kx:setGoal {X=gB(Jf),Y=gB(Jg)}
end
c.Maximize = function(ky, aEX, abz)
c.OnMaximized:Fire(tick())
c.Maximized = ky
V.Utilities.Icons:SetIcon(c.TitleBar.MaxButton.Frame.Icon, ky and aaO.Restore or aaO.Max)
if ky then
ys = c.Size.X.Offset
yt = c.Size.Y.Offset
end
local abA = cl > 0 and c.Root.Parent.AbsoluteSize or aEj.ViewportSize
local abB, abC = ky and abA.X or ys, ky and (abA.Y-cl) or yt
nJ:setGoal {
X = dX[abz and 'Instant' or 'Spring'].new(abB, {frequency = 6}),
Y = dX[abz and 'Instant' or 'Spring'].new(abC, {frequency = 6})
}
c.Size = UDim2.fromOffset(abB, abC)
if not aEX then
kx:setGoal {
X = sg(ky and 0 or c.Position.X.Offset, {frequency = 6}),
Y = sg(ky and cl or c.Position.Y.Offset, {frequency = 6})
}
end
c.PostMaximized:Fire(tick())
end
j.AddSignal(c.TitleBar.Frame.InputBegan, function(sp)
if sp.UserInputType == Enum.UserInputType.MouseButton1 or sp.UserInputType == Enum.UserInputType.Touch then
IJ = true
aaS = sp.Position
sh = c.Root.Position
if c.Maximized then
sh = UDim2.fromOffset(yg.X - (yg.X * ((ys - 100) / c.Root.AbsoluteSize.X)), yg.Y - (yg.Y * (yt / c.Root.AbsoluteSize.Y)))
end
sp.Changed:Connect(function()
if sp.UserInputState == Enum.UserInputState.End then
IJ = false
end
end)
end
end)
j.AddSignal(c.TitleBar.Frame.InputChanged, function(Jh)
if Jh.UserInputType == Enum.UserInputType.MouseMovement or Jh.UserInputType == Enum.UserInputType.Touch then
aaR = Jh
end
end)
j.AddSignal(aaW.InputBegan, function(Ji)
if Ji.UserInputType == Enum.UserInputType.MouseButton1 or Ji.UserInputType == Enum.UserInputType.Touch then
yh = true
aaT = Ji.Position
end
end)
j.AddSignal(sf.InputChanged, function(sq)
if sq == aaR and IJ then
local Jj = sq.Position - aaS
c.Position = UDim2.fromOffset(sh.X.Offset + Jj.X, cl > 0 and math.clamp(sh.Y.Offset + Jj.Y, cl, math.max(cl, c.Root.Parent.AbsoluteSize.Y - 44)) or (sh.Y.Offset + Jj.Y))
kx:setGoal {X = gB(c.Position.X.Offset), Y = gB(c.Position.Y.Offset)}
if c.Maximized then
c.Maximize(false, true, true)
end
end
if (sq.UserInputType == Enum.UserInputType.MouseMovement or sq.UserInputType == Enum.UserInputType.Touch) and yh then
local aEY, abD, abE = sq.Position - aaT, c.Size, iv.GetViewportSize()
local aEZ, Jk = z and math.max(c.MinSize.X, abE.X) or 2048, z and math.max(c.MinSize.Y, abE.Y) or 2048
local abF = Vector3.new(abD.X.Offset, abD.Y.Offset, 0) + Vector3.new(1, 1, 0) * aEY
if cl > 0 then Jk = math.max(1,c.Root.Parent.AbsoluteSize.Y - cl) end
local yu = Vector2.new(math.clamp(abF.X, c.MinSize.X, aEZ), math.clamp(abF.Y, math.min(Jk, c.MinSize.Y), Jk))
Je = UDim2.fromOffset(yu.X, yu.Y)
nJ:setGoal {X = dX.Instant.new(yu.X), Y = dX.Instant.new(yu.Y)}
end
end)
j.AddSignal(sf.InputEnded, function(aFa)
if yh == true or aFa.UserInputType == Enum.UserInputType.Touch then
yh = false
c.Size = UDim2.fromOffset(nJ:getValue().X, nJ:getValue().Y)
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
if not aaU then
local aFb = V.MinimizeKeybind and V.MinimizeKeybind.Value or typeof(V.MinimizeKey) == 'string' and V.MinimizeKey or V.MinimizeKey.Name
aaU = true
V:Notify {
Title = j.Translate('InterfaceTitle'),
Content = string.format(j.Translate('MinimizeNotice'), tostring(V.Utilities:Prettify(aFb))),
Duration = 6
}
end
c.PostMinimized:Fire(tick(), c.Root.Visible)
end
j.AddSignal(sf.InputBegan, function(yv)
if type(V.MinimizeKeybind) == 'table' and V.MinimizeKeybind.Type == 'Keybind' and not sf:GetFocusedTextBox() then
if yv.KeyCode.Name == V.MinimizeKeybind.Value or yv.KeyCode.Name == V.MinimizeKeybind.Value.Name then
c:Minimize()
end
elseif (yv.KeyCode == V.MinimizeKey or yv.KeyCode.Name == V.MinimizeKey) and not sf:GetFocusedTextBox() then
c:Minimize()
end
end)

function c:Destroy()
IZ = true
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
local Jl = dj(se.Dialog):Init(c)

function c:Dialog(yw)
local gE = Jl:Create()
gE.Title.Text = yw.Title
local abG, abH = c.Size.X.Offset, c.Size.Y.Offset
local Jm = math.min(z and 240 or 300, math.max(200, abG - 24))
local abI = math.max(Jm, math.min(620, abG - (z and 28 or 120)))
local yx = math.min(z and 126 or 165, math.max(108, abH - 20))
local abJ = math.max(yx, abH - (z and 20 or 24))
local Jn, aFc = z and 14 or 20, z and 38 or 60
local abK = i('TextLabel', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = yw.Content,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = z and 12 or 14,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
AutomaticSize = Enum.AutomaticSize.Y,
TextWrapped = true,
Size = UDim2.new(1, -(Jn * 2), 0, 0),
Position = UDim2.fromOffset(Jn, aFc),
BackgroundTransparency = 1,
Parent = gE.Root,
ClipsDescendants = false,
ThemeTag = {TextColor3 = 'Text'}
})
i('UISizeConstraint', {MinSize = Vector2.new(Jm, yx), MaxSize = Vector2.new(abI, abJ), Parent = gE.Root})
local abL = math.clamp(abK.TextBounds.X + (Jn * 2), Jm, abI)
gE.Root.Size = UDim2.fromOffset(abL, yx)
task.wait()
gE.Root.Size = UDim2.fromOffset(abL, math.clamp(abK.TextBounds.Y + (z and 104 or 150), yx, abJ))
for _, abM in next, yw.Buttons do
gE:Button(abM.Title, abM.Callback)
end
gE:Open()
if yw.Yield then
gE.Closed:Wait()
end
return gE
end

function c:OpenFeedbackDialog(cJ)
local abN, abO = c.Size.X.Offset, c.Size.Y.Offset
local aF = z or abN < 610 or abO < 465
local abP = math.max(260, abN - (aF and 24 or 210))
local abQ = math.max(220, abO - (aF and 20 or 165))
local abR = math.min(aF and 280 or 400, abP)
local abS = math.min(aF and 230 or 300, abQ)
local aB, aFd, abT, Jo, Jp = Jl:Create(), math.clamp(abP, abR, 460), math.clamp(abQ, abS, 340), false, true
local gF, aFe, aFf = aF and 12 or 18, aF and 10 or 16, aF and 15 or 18
local aFg, aFh, aFi = aF and 34 or 48, aF and 16 or 18, aF and 11 or 12
local aFj, aFk = aF and 54 or 76, aF and 28 or 34
local abU, Jq, abV = aF and 88 or 120, aF and 46 or 58, aF and 32 or 40
local aFl = aF and math.max(60, abT - Jq - abU - 8) or 110
aB.Title.Text = cJ.Title
aB.Root.Size = UDim2.fromOffset(aFd, abT)
aB.Root.BackgroundTransparency = 0.08
aB.Root.UIStroke.Color = cJ.StrokeColor
aB.Root.UIStroke.Transparency = 0.2
aB.Root.ClipsDescendants = true
aB.Title.Position = UDim2.fromOffset(gF, aFe)
aB.Title.Size = UDim2.new(1, -(gF * 2), 0, aF and 20 or 24)
aB.Title.TextSize = aFf
i('UISizeConstraint', {MinSize = Vector2.new(abR, abS), MaxSize = Vector2.new(460, 340), Parent = aB.Root})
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
Position = UDim2.fromOffset(gF, aFg),
Size = UDim2.new(1, -(gF * 2), 0, aFh),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = cJ.Description,
TextSize = aFi,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(209, 213, 222),
Parent = aB.Root
})
local iw = dj(se.Textbox)(aB.Root, false)
iw.Frame.Size = UDim2.new(1, -(gF * 2), 0, aFk)
iw.Frame.Position = UDim2.fromOffset(gF, aFj)
iw.Input.PlaceholderText = j.Translate('ScriptNamePlaceholder')
iw.Input.ClearTextOnFocus = false
iw.Input.Text = bn.Title or ''
iw.Input.Size = UDim2.new(1, -8, 1, 0)
iw.Input.Position = UDim2.fromOffset(4, 0)
local aFm = i('Frame', {
Size = UDim2.new(1, -(gF * 2), 0, aFl),
Position = UDim2.fromOffset(gF, abU),
BackgroundTransparency = 0.08,
Parent = aB.Root,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Transparency = 0.45, ThemeTag = {Color = 'DialogButtonBorder'}})
})
local abW = i('TextBox', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(aF and 8 or 12, aF and 8 or 10),
Size = UDim2.new(1, aF and -16 or -24, 1, aF and -16 or -20),
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = '',
PlaceholderText = cJ.PlaceholderText,
TextSize = aF and 11 or 13,
ClearTextOnFocus = false,
MultiLine = true,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top,
ThemeTag = {TextColor3 = 'Text', PlaceholderColor3 = 'SubText'},
Parent = aFm
})
aB.ButtonHolderFrame.BackgroundTransparency = 1
aB.ButtonHolderFrame.Frame.BackgroundColor3 = cJ.StrokeColor
aB.ButtonHolderFrame.Frame.BackgroundTransparency = 0.9
aB.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, Jq)
aB.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -Jq)
aB.ButtonHolder.Size = UDim2.new(1, -(gF * 2), 0, abV)
aB.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local dY, eI = aaP('', aB.ButtonHolder, true), aaP('', aB.ButtonHolder, true)
dY.Title.Text = j.Translate('Send')
eI.Title.Text = j.Translate('Cancel')
for _, yy in next, {dY, eI} do
yy.Frame.Size = UDim2.new(0.5, -5, 0, abV)
yy.Frame.UICorner.CornerRadius = UDim.new(0, aF and 8 or 10)
yy.Frame.UIStroke.Transparency = 0.28
yy.Title.TextSize = aF and 11 or 12
end
dY.Frame.BackgroundTransparency = 0
dY.Frame.BackgroundColor3 = cJ.ButtonColor
dY.Frame.UIStroke.Color = cJ.StrokeColor
dY.Title.TextColor3 = cJ.ButtonTextColor
dY.HoverFrame.BackgroundTransparency = 1
eI.Frame.BackgroundColor3 = Color3.fromRGB(38, 44, 56)
eI.Frame.BackgroundTransparency = 0.14
eI.Frame.UIStroke.Color = Color3.fromRGB(145, 153, 166)
eI.Title.TextColor3 = Color3.fromRGB(215, 220, 230)
eI.HoverFrame.BackgroundTransparency = 1

local function abX(nK)
Jo = nK
dY.Title.Text = nK and j.Translate('Sending') or j.Translate('Send')
dY.Frame.Active = not nK
eI.Frame.Active = not nK
dY.Frame.AutoButtonColor = false
eI.Frame.AutoButtonColor = false
dY.Frame.BackgroundTransparency = nK and 0.12 or 0
eI.Frame.BackgroundTransparency = nK and 0.3 or 0.14
end
j.AddSignal(dY.Frame.MouseButton1Click, function()
if Jo then
return
end
local abY, abZ = IS(iw.Input.Text), IS(abW.Text)
if abY == '' or abZ == '' then
V:Notify {
Title = cJ.TypeName,
Content = j.Translate('FillBothFields'),
Duration = 4
}
return
end
abX(true)
task.spawn(function()
local aca, aFn = aEz(cJ.TypeName, cJ.WebhookUrl, abY, abZ)
task.defer(function()
if Jp then
abX(false)
end
V:Notify {
Title = cJ.TypeName,
Content = aca and string.format(j.Translate('SentSuccess'), cJ.TypeName) or (aFn or string.format(j.Translate('SentFailed'), string.lower(cJ.TypeName))),
Duration = 4
}
if aca and Jp then
abW.Text = ''
end
end)
end)
end)
j.AddSignal(eI.Frame.MouseButton1Click, function()
if Jo then
return
end
Jp = false
aB:Close()
end)
aB:Open()
end
j.AddSignal(c.PlayerVisibilityToggle.MouseButton1Click, function()
abj()
end)
j.AddSignal(c.PlayerDismissButton.MouseButton1Click, function()
abj()
end)
j.AddSignal(c.PlayerCardButton.MouseEnter, function()
sk'hover'
end)
j.AddSignal(c.PlayerCardButton.MouseLeave, function()
sk'default'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Down, function()
sk'pressed'
end)
j.AddSignal(c.PlayerCardButton.MouseButton1Up, function()
sk'hover'
end)

local function acb()
local aFo = (c.Root and c.Root.AbsoluteSize.X > 0) and c.Root.AbsoluteSize.X or c.Size.X.Offset
local aFp = (c.Root and c.Root.AbsoluteSize.Y > 0) and c.Root.AbsoluteSize.Y or c.Size.Y.Offset
local Jr, Js = math.floor(aFo), math.floor(aFp)
local C = z or Jr < 560 or Js < 410
local acc = math.clamp(Jr - (C and 20 or 160), math.min(280, math.max(240, Jr - 12)), 500)
local Jt = math.clamp(Js - (C and 18 or 140), math.min(276, math.max(240, Js - 12)), 380)
local gG = C and 10 or 16
local acd = C and 34 or 48
local ace = C and 48 or 64
local Ju = C and 40 or 52
local acf = C and 28 or 34
local yz = C and 5 or 8
local acg = C and 26 or 32
local Jv = acd + ace + yz
local aFq = math.max(96, Jt - Ju - Jv - yz)
local sr = C and 5 or 6
local Jw = math.clamp(math.floor((aFq - acg - yz - (sr * 2)) / 3), 28, 48)
local ach = (Jw * 3) + (sr * 2)
local aFr = Jv + ach + yz

local au = Jl:Create()
au.Title.Text = j.Translate('ProfileDetails')
au.Root.Size = UDim2.fromOffset(acc, Jt)
au.Root.BackgroundTransparency = 0.06
au.Root.UIStroke.Color = Color3.fromRGB(70, 78, 92)
au.Root.UIStroke.Transparency = 0.35
au.Root.ClipsDescendants = true
au.Title.Position = UDim2.fromOffset(gG, C and 10 or 14)
au.Title.Size = UDim2.new(1, -(gG * 2), 0, C and 20 or 24)
au.Title.TextSize = C and 14 or 16
i('UISizeConstraint', {MinSize = Vector2.new(math.min(280, acc), math.min(250, Jt)), MaxSize = Vector2.new(520, 400), Parent = au.Root})
i('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(16, 18, 24),
BackgroundTransparency = 0.06,
ZIndex = 0,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)})
})


local yA = i('Frame', {
Size = UDim2.new(1, -(gG * 2), 0, ace),
Position = UDim2.fromOffset(gG, acd),
BackgroundColor3 = Color3.fromRGB(24, 27, 35),
BackgroundTransparency = 0.15,
Parent = au.Root
}, {
i('UICorner', {CornerRadius = UDim.new(0, 10)}),
i('UIStroke', {Color = Color3.fromRGB(58, 66, 80), Transparency = 0.45, Thickness = 1})
})
local Jx = C and 36 or 44
local aci = i('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(Jx, Jx),
Position = UDim2.new(0, C and 8 or 12, 0.5, 0),
BackgroundColor3 = Color3.fromRGB(32, 36, 46),
Parent = yA
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(82, 92, 110), Transparency = 0.35, Thickness = 1})
})
i('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = c.PlayerAvatar.Image,
ScaleType = Enum.ScaleType.Crop,
Parent = aci
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 0, 1, 0),
Size = UDim2.fromOffset(C and 9 or 11, C and 9 or 11),
BackgroundColor3 = Color3.fromRGB(67, 181, 129),
Parent = aci
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(24, 27, 35), Thickness = 2})
})

local yB = (C and 8 or 12) + Jx + (C and 10 or 12)
local Jy = bp and ('@' .. bp.Name) or j.Translate('UnavailableText')
local yC = bp and tostring(bp.UserId) or '0'
local aFs = bp and tonumber(bp.AccountAge) or 0
local aFt = abd()

i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yB, C and 8 or 11),
Size = UDim2.new(1, -(yB + (C and 76 or 106)), 0, C and 18 or 22),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = aba,
TextSize = C and 13 or 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(244, 246, 250),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yA
})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(yB, C and 27 or 34),
Size = UDim2.new(1, -(yB + (C and 76 or 106)), 0, C and 14 or 16),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = `{Jy}  •  ID {yC}`,
TextSize = C and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(152, 160, 174),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = yA
})

local bie = i('Frame', {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, C and -8 or -12, 0.5, 0),
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromOffset(0, C and 22 or 24),
BackgroundColor3 = Color3.fromRGB(34, 39, 50),
Parent = yA
}, {
i('UICorner', {CornerRadius = UDim.new(1, 0)}),
i('UIStroke', {Color = Color3.fromRGB(72, 82, 98), Transparency = 0.4, Thickness = 1}),
i('UIPadding', {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}),
i('TextLabel', {
BackgroundTransparency = 1,
AutomaticSize = Enum.AutomaticSize.X,
Size = UDim2.fromScale(0, 1),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aFt,
TextSize = C and 10 or 11,
TextColor3 = Color3.fromRGB(215, 222, 234)
})
})


local aFu = i('Frame', {
Position = UDim2.fromOffset(gG, Jv),
Size = UDim2.new(1, -(gG * 2), 0, ach),
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = au.Root
}, {
i('UIGridLayout', {
CellSize = UDim2.new(0.5, -(math.ceil(sr / 2) + 1), 0, Jw),
CellPadding = UDim2.fromOffset(sr, sr),
FillDirectionMaxCells = 2,
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local function nL(aFv, aFw, aFx, aFy, aFz, acj)
local ix = i('TextButton', {
LayoutOrder = aFv,
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(22, 25, 33),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = aFu
}, {
i('UICorner', {CornerRadius = UDim.new(0, 8)}),
i('UIStroke', {Color = Color3.fromRGB(52, 59, 72), Transparency = 0.48, Thickness = 1})
})
local ss = Jw <= 32
local aFA = i('ImageLabel', {
Position = UDim2.fromOffset(C and 8 or 10, ss and 4 or (C and 5 or 7)),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(145, 155, 172),
Parent = ix
})
V.Utilities.Icons:SetIcon(aFA, aFw)
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 26, ss and 3 or (C and 4 or 6)),
Size = UDim2.new(1, -(C and 30 or 34), 0, 14),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aFx,
TextSize = C and 9 or 10,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 150, 165),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = ix
})
local aFB = i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 8 or 10, ss and 14 or (C and 17 or 21)),
Size = UDim2.new(1, -(C and 16 or 20), 0, ss and 15 or (C and 16 or 19)),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = aFy,
TextSize = ss and 11 or (C and 11 or 13),
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = aFz or Color3.fromRGB(238, 242, 248),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = ix
})
if acj then
j.AddSignal(ix.MouseEnter, function()
cG:Create(ix, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(30, 34, 45)}):Play()
end)
j.AddSignal(ix.MouseLeave, function()
cG:Create(ix, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(22, 25, 33)}):Play()
end)
j.AddSignal(ix.MouseButton1Click, acj)
end
return aFB
end

local function ack()
local aFC, acl = pcall(function()
return aEl.Network.ServerStatsItem['Data Ping']:GetValue()
end)
if aFC and typeof(acl) == 'number' then
return math.max(0, math.floor(acl + 0.5))
end
return nil
end

nL(1, 'user', j.Translate('StatDisplayName'), aba)
nL(2, 'at-sign', j.Translate('StatUsername'), Jy, nil, function()
if abb(bp and bp.Name or '') then
V:Notify {Title = j.Translate('StatUsername'), Content = `{j.Translate('CopiedPrefix')}: {Jy}`, Duration = 2.5}
end
end)
nL(3, 'hash', j.Translate('StatUserId'), yC, nil, function()
if abb(yC) then
V:Notify {Title = j.Translate('StatUserId'), Content = `{j.Translate('CopiedPrefix')}: {yC}`, Duration = 2.5}
end
end)
nL(4, 'calendar', j.Translate('StatAccountAge'), `{j.FormatNumber(aFs)} {j.Translate('StatDaysSuffix')}`)

local acm = ack()
local acn = nL(5, 'gauge', j.Translate('StatFps'), '-- FPS', Color3.fromRGB(87, 214, 141))
local aco = nL(6, 'wifi', j.Translate('StatPing'), acm and (`{acm} ms`) or '-- ms', Color3.fromRGB(115, 200, 255))


local Jz, yD = 0, 0
local JA = aEk.RenderStepped:Connect(function(aFD)
if not au.Root or not au.Root.Parent then
return
end
Jz += 1
yD += aFD
if yD >= 0.35 then
local JB = math.max(1, math.floor((Jz / yD) + 0.5))
Jz, yD = 0, 0
acn.Text = `{JB} FPS`
acn.TextColor3 = JB >= 55 and Color3.fromRGB(87, 214, 141) or (JB >= 30 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
local yE = ack()
if yE then
aco.Text = `{yE} ms`
aco.TextColor3 = yE <= 95 and Color3.fromRGB(87, 214, 141) or (yE <= 180 and Color3.fromRGB(245, 190, 75) or Color3.fromRGB(240, 95, 95))
end
end
end)
au.Closing:Connect(function()
if JA then
JA:Disconnect()
JA = nil
end
end)


local aFE = j.DiscordCache and j.DiscordCache[nH]
local function acp(yF)
if yF and yF.members then
return `{j.FormatNumber(yF.online)} {j.Translate('DiscordOnlineWord')}  •  {j.FormatNumber(yF.members)} {j.Translate('DiscordMembersWord')}`
end
return `...`
end

local iy = i('TextButton', {
Position = UDim2.fromOffset(gG, aFr),
Size = UDim2.new(1, -(gG * 2), 0, acg),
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
Parent = iy
}, {i('UICorner', {CornerRadius = UDim.new(1, 0)})})
i('TextLabel', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(C and 24 or 28, 0),
Size = UDim2.new(0.45, -(C and 24 or 28), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = IM,
TextSize = C and 10 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = Color3.fromRGB(142, 162, 255),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iy
})
local acq = i('TextLabel', {
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, C and -10 or -12, 0, 0),
Size = UDim2.new(0.55, -(C and 12 or 16), 1, 0),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = acp(aFE),
TextSize = C and 9 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextColor3 = Color3.fromRGB(184, 194, 210),
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = iy
})
j.AddSignal(iy.MouseEnter, function()
cG:Create(iy, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(32, 37, 52)}):Play()
end)
j.AddSignal(iy.MouseLeave, function()
cG:Create(iy, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(24, 28, 38)}):Play()
end)
j.AddSignal(iy.MouseButton1Click, IR)
task.spawn(function()
local acr = j.FetchDiscordInviteStats(nH)
if acr and acq.Parent then
acq.Text = acp(acr)
end
end)


au.ButtonHolderFrame.BackgroundTransparency = 1
au.ButtonHolderFrame.Frame.BackgroundColor3 = Color3.fromRGB(52, 58, 70)
au.ButtonHolderFrame.Frame.BackgroundTransparency = 0.5
au.ButtonHolderFrame.Size = UDim2.new(1, 0, 0, Ju)
au.ButtonHolderFrame.Position = UDim2.new(0, 0, 1, -Ju)
au.ButtonHolder.Size = UDim2.new(1, -(gG * 2), 0, acf)
au.ButtonHolder.Position = UDim2.fromScale(0.5, 0.5)
local kz, kA = au:Button(j.Translate('JoinDiscordBtn'), function()
IR()
end), au:Button(j.Translate('Close'), function() end)
for _, kB in next, {kz, kA} do
kB.Frame.Size = UDim2.new(0.5, -5, 0, acf)
kB.Frame.UICorner.CornerRadius = UDim.new(0, 8)
kB.Frame.UIStroke.Transparency = 0.45
kB.Title.TextSize = C and 11 or 12
kB.Title.TextXAlignment = Enum.TextXAlignment.Left
kB.Title.Size = UDim2.new(1, -(C and 34 or 38), 1, 0)
kB.Title.Position = UDim2.fromOffset(C and 28 or 32, 0)
end
kz.Frame.BackgroundTransparency = 0
kz.Frame.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
kz.Frame.UIStroke.Color = Color3.fromRGB(122, 134, 255)
kz.Title.TextColor3 = Color3.fromRGB(255, 255, 255)
kz.HoverFrame.BackgroundTransparency = 1
kA.Frame.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
kA.Frame.BackgroundTransparency = 0.12
kA.Frame.UIStroke.Color = Color3.fromRGB(72, 80, 96)
kA.Title.TextColor3 = Color3.fromRGB(215, 220, 232)
kA.HoverFrame.BackgroundTransparency = 1

local aFF = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(255, 255, 255),
Parent = kz.Frame
})
V.Utilities.Icons:SetIcon(aFF, 'link')
local aFG = i('ImageLabel', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, C and 9 or 11, 0.5, 0),
Size = UDim2.fromOffset(C and 13 or 15, C and 13 or 15),
BackgroundTransparency = 1,
ImageColor3 = Color3.fromRGB(180, 188, 204),
Parent = kA.Frame
})
V.Utilities.Icons:SetIcon(aFG, 'x')
au:Open()
end
j.AddSignal(c.ProfileButton.MouseEnter, function()
cG:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.02}):Play()
end)
j.AddSignal(c.ProfileButton.MouseLeave, function()
cG:Create(c.ProfileButton, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = 0.1}):Play()
end)
j.AddSignal(c.ProfileButton.MouseButton1Click, acb)
j.AddSignal(c.PlayerCardButton.MouseButton1Click, acb)
c.SidebarContainer = yk
c.ContentPanel = yo
c.BackgroundState = {
Image = '',
Media = nil,
Source = '',
ScaleMode = 'Crop',
ImageTransparency = 0,
OverlayTransparency = 0.78,
MenuTransparency = 0
}

local function nM()
local iz = c.BackgroundState
local aFH = {
Crop = Enum.ScaleType.Crop,
Fit = Enum.ScaleType.Fit,
Tile = Enum.ScaleType.Tile,
Stretch = Enum.ScaleType.Stretch
}
local aFI = aFH[iz.ScaleMode] or Enum.ScaleType.Crop
local gH = math.clamp(tonumber(iz.MenuTransparency) or 0, 0, 0.9)
if iz.Image ~= '' then
local aFJ = math.clamp(iz.ImageTransparency + gH * (1 - iz.ImageTransparency), 0, 1)
c.AcrylicPaint.SetBackground(iz.Media or iz.Image, aFI, aFJ)
c.AcrylicPaint.CustomBackground.ResampleMode = Enum.ResamplerMode.Default
c.AcrylicPaint.CustomBackground.ImageColor3 = Color3.fromRGB(255, 255, 255)
local yG = math.clamp(iz.OverlayTransparency, 0.05, 1)
local aFK = math.clamp(yG + gH * (1 - yG), 0.05, 1)
c.AcrylicPaint.Frame.BackgroundTransparency = 1
c.AcrylicPaint.SetOverlayAlpha(aFK)
local acs = math.clamp(0.20 + yG * 0.80, 0.2, 1)
local act = math.clamp(0.16 + yG * 0.84, 0.16, 1)
yk.BackgroundTransparency = math.clamp(acs + gH * (1 - acs), 0.16, 1)
yo.BackgroundTransparency = math.clamp(act + gH * (1 - act), 0.08, 1)
else
c.AcrylicPaint.Frame.BackgroundTransparency = math.clamp(0.9 + gH * 0.1, 0.9, 1)
c.AcrylicPaint.SetBackground('', Enum.ScaleType.Crop, 0)
if gH > 0 then
c.AcrylicPaint.SetOverlayAlpha(math.clamp(0.45 + gH * 0.53, 0.45, 0.98))
else
c.AcrylicPaint.SetOverlayAlpha(nil)
end
yk.BackgroundTransparency = math.clamp(0.16 + gH * 0.84, 0.16, 0.97)
yo.BackgroundTransparency = math.clamp(0.08 + gH * 0.92, 0.08, 0.97)
end
if c.AcrylicPaint.SetPaused then
local aFL = c.Root and not c.Root.Visible or false
c.AcrylicPaint.SetPaused(c.Minimized == true or aFL or V.IntroPlaying == true)
end
end

function c:SetWindowTransparency(acu, aFM)
if typeof(acu) == 'number' then
c.BackgroundState.MenuTransparency = math.clamp(acu, 0, 0.85)
nM()
if not aFM then
j.SaveSettings({WindowTransparency = c.BackgroundState.MenuTransparency})
end
end
end

function c:SetTransparency(aFN, aFO)
c:SetWindowTransparency(aFN, aFO)
end

function c:SetBackgroundScale(JC, aFP)
if typeof(JC) == 'string' then
c.BackgroundState.ScaleMode = JC
nM()
if not aFP then
j.SaveSettings({BackgroundScaleMode = JC})
end
end
end

function c:SetBackgroundTransparency(acv, aFQ)
if typeof(acv) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(acv, 0, 1)
nM()
if not aFQ then
j.SaveSettings({BackgroundTransparency = c.BackgroundState.ImageTransparency})
end
end
end

function c:SetBackgroundOverlay(acw, aFR)
if typeof(acw) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(acw, 0.05, 1)
nM()
if not aFR then
j.SaveSettings({BackgroundOverlay = c.BackgroundState.OverlayTransparency})
end
end
end

local yH = 0

function c:ResetBackground(aFS, aFT)
yH += 1
c.BackgroundState.Source = ''
c.BackgroundState.Image = ''
c.BackgroundState.Media = nil
nM()
if not aFT then
j.SaveSettings({BackgroundSource = ''})
end
if not aFS then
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

function c:SetBackgroundImage(aFU, cm)
cm = typeof(cm) == 'table' and cm or {}
if cm.ScaleMode then
c.BackgroundState.ScaleMode = cm.ScaleMode
end
if typeof(cm.Transparency) == 'number' then
c.BackgroundState.ImageTransparency = math.clamp(cm.Transparency, 0, 1)
end
if typeof(cm.Overlay) == 'number' then
c.BackgroundState.OverlayTransparency = math.clamp(cm.Overlay, 0.05, 1)
end
local nN = IS(aFU)
if nN == '' then
c:ResetBackground(cm.Silent, cm.SkipSave)
return
end
yH += 1
local aFV = yH
c.BackgroundState.Source = nN
local aFW = nN:match('^https?://') ~= nil
if aFW and not cm.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgDownloading'),
Duration = 2
}
end
task.spawn(function()
local aFX, nO = j.ResolveMediaAsset(nN, 'rezhub_bg')
if aFV ~= yH then
return
end
if aFX and typeof(nO) == 'table' then
c.BackgroundState.Media = nO
c.BackgroundState.Image = (nO.uri and nO.uri ~= '' and nO.uri) or nN
nM()
if c._bgListListeners then
for _, aFY in next, c._bgListListeners do
task.spawn(aFY)
end
end
if not cm.SkipSave then
j.SaveSettings({
BackgroundSource = nN,
BackgroundScaleMode = c.BackgroundState.ScaleMode,
BackgroundTransparency = c.BackgroundState.ImageTransparency,
BackgroundOverlay = c.BackgroundState.OverlayTransparency
})
end
if not cm.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = j.Translate('SettingsBgApplied'),
Duration = 3
}
end
elseif not cm.Silent then
V:Notify {
Title = j.Translate('SettingsBackgroundSection'),
Content = nO or j.Translate('SettingsBgInvalid'),
Duration = 4
}
end
end)
end

local nP, aFZ, JD = dj(se.Tab):Init(c), 0.15, 0
c.TabManager = nP
j.AddSignal(c.SearchBox.Input:GetPropertyChangedSignal'Text', function()
JD += 1
local aGa = JD
task.delay(aFZ, function()
if aGa ~= JD then
return
end
nP:ApplySearch(c.SearchBox.Input.Text)
end)
end)

function c:Tab(JE)
return nP:New(JE.Title, JE.Icon, c.TabHolder, JE)
end

function c:AddTab(aGb)
return c:Tab(aGb)
end

function c:CreateTab(aGc)
return c:Tab(aGc)
end

function c:SelectTab(aGd)
nP:SelectTab(aGd)
end
j.AddSignal(c.TabHolder:GetPropertyChangedSignal'CanvasPosition', function()
yq = nP:GetCurrentTabPos() + IK
Ja = 0
c.SelectorPosMotor:setGoal(gB(nP:GetCurrentTabPos()))
end)
return c
end
end)()
end,




[13] = function()
local bif, acx, JF = g(13)
return (function(...)
local acy = acx.Parent
local E, nQ = JF(acy.Modules.Creator), JF(acy.Modules.Layout)
local t = E.New
local nR = game:GetService('TweenService')
local kC = {}
for _, aGe in next, acx:GetChildren() do
kC[#kC + 1] = JF(aGe)
end

local st = {}
st.__index = st
st.__type = 'Banner'

local function aGf(Q)
local aGg = game:GetService('RunService')
local yI, cK, kD = Q.library, Q.window, Q.scrollFrame
local yJ, aGh, P, S = Q.cardFrame, Q.headerWrap, Q.bannerImg, Q.popoutImg
local B, dZ = Q.popoutState, Q.recomputePopout


local acz = t('UIGradient', {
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
local acA = t('Frame', {
Name = 'BannerAmbientShimmer',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
Visible = Q.animated and not Q.loopScene,
Active = false,
Selectable = false,
ZIndex = 3,
Parent = P
}, {acz})

local x = nil
local cn
local acB
local iA
local nS, iB, su = 0, 0, false
local dk = false
local cb = typeof(Q.bannerAtlas) == 'table' and Q.bannerAtlas or nil
local eJ = cb and typeof(cb.Pages) == 'table' and cb.Pages or nil
local yK = 0
local gI = nil
local kE, gJ = false, 0
local sv, nT, nU = true, false, 0
local sw, nV = 1, 0
local eK = typeof(P) == 'Instance' and typeof(S) == 'Instance'
local iC, gK = nil, nil
local yL, nW = 0, 0
local sx, sy = -1, -1
local acC, acD, acE, big = -99999, -99999, -1, nil
local sz = {}

local function aGi(JG)
if not eK or not JG then return nil end
local JH = JG:FindFirstChild('_RezStageFeather')
if not JH then
JH = t('UIGradient', {
Name = '_RezStageFeather',
Rotation = 0,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.055, 0),
NumberSequenceKeypoint.new(0.945, 0),
NumberSequenceKeypoint.new(1, 1)
}),
Enabled = false,
Parent = JG
})
end
return JH
end

local function JI()
if typeof(iC) == 'table' then
for _, JJ in ipairs(iC) do
if JJ.label and JJ.label.Parent then JJ.label:Destroy() end
end
end
if typeof(gK) == 'table' then
for _, JK in ipairs(gK) do
if JK.label and JK.label.Parent then JK.label:Destroy() end
end
end
iC, gK = nil, nil
B.BodyPool = nil
B.PopoutPool = nil
yL, nW = 0, 0
sx, sy = -1, -1
sz = {}
if eK then
P.ImageTransparency = 0
S.ImageTransparency = 0
end
end

local function acF(yM)
if not yM or not yM.label then return false end
if yM.uri == '' then return false end
if not eK then return true end
local aGj, aGk = pcall(function() return yM.label.IsLoaded end)
return aGj and aGk == true
end

local function acG(aGl, aGm, JL, aGn)
if not eK or typeof(JL) ~= 'table' or #JL == 0 then
return nil
end
local acH = {}
for yN, aGo in ipairs(JL) do
local JM = tostring(aGo or '')
local acI = t('ImageLabel', {
Name = aGm .. tostring(yN),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = JM,


ImageTransparency = (yN <= 3 and JM ~= '') and 0.999 or 1,
ScaleType = Enum.ScaleType.Stretch,
Active = false,
Selectable = false,
Visible = true,
ZIndex = aGn,
Parent = aGl
})
local JN = aGi(acI)
if JN and B.StageMaskGrad then
JN.Enabled = B.StageMaskGrad.Enabled
end
acH[yN] = {label = acI, grad = JN, page = yN, uri = JM, warmFrames = 0, preloaded = false}
end
return acH
end

local function aGp(iD)
if not eK or not iD or iD.uri == '' or sz[iD.uri] then
return
end
sz[iD.uri] = true
task.spawn(function()
local aGq, JO = pcall(function() return game:GetService('ContentProvider') end)
if aGq and JO and iD.label and iD.label.Parent then
pcall(JO.PreloadAsync, JO, {iD.label})
iD.preloaded = true
end
end)
end

local function acJ(yO)
if not eK or typeof(yO) ~= 'table' or #yO == 0 then
return
end
local yP = {}
for _, nX in ipairs(yO) do
if nX.uri ~= '' and nX.label and nX.label.Parent and not sz[nX.uri] then
sz[nX.uri] = true
yP[#yP + 1] = nX.label
end
end
if #yP == 0 then return end
task.spawn(function()
local aGr, JP = pcall(function() return game:GetService('ContentProvider') end)
if aGr and JP then
pcall(JP.PreloadAsync, JP, yP)
for _, aGs in ipairs(yO) do
aGs.preloaded = true
end
end
end)
end

local function acK(kF, aGt, nY, JQ, JR, yQ, dl, aGu, acL)
if not kF or #kF == 0 or not aGt then return dl end
local acM = #kF
local cc = kF[nY]
if not cc then return dl end


if not acL and nY == dl and dl > 0 then
cc.label.ImageRectOffset = JQ
cc.label.ImageRectSize = JR
cc.label.ImageTransparency = yQ
return dl
end


local JS = {}
local aGv = math.min(3, math.max(0, acM - 1))
for aGw = 1, aGv do
local JT = ((nY - 1 + aGw) % acM) + 1
JS[JT] = true
local fy = kF[JT]
if fy and fy.label then
if fy.label.Size ~= UDim2.fromScale(1, 1) then
fy.label.Size = UDim2.fromScale(1, 1)
end
if JT ~= dl then
fy.label.ZIndex = 1
fy.label.ImageTransparency = (fy.uri ~= '') and 0.999 or 1
end
if acF(fy) then
fy.warmFrames = (fy.warmFrames or 0) + 1
end
end
end

local acN = acF(cc)
local aGx = acN and ((nY == dl) or cc.preloaded or (cc.warmFrames or 0) >= 2 or dl == 0)

if aGx then
local JU = dl
dl = nY
for acO, co in ipairs(kF) do
if co == cc then
co.label.Size = UDim2.fromScale(1, 1)
co.label.ImageRectOffset = JQ
co.label.ImageRectSize = JR
co.label.ImageTransparency = yQ
co.label.ZIndex = 3
elseif (not acL) and aGu and acO == JU and JU > 0 and JU ~= nY then
co.label.Size = UDim2.fromScale(1, 1)
co.label.ImageTransparency = yQ
co.label.ZIndex = 2
elseif JS[acO] and co.uri ~= '' then
co.label.Size = UDim2.fromScale(1, 1)
co.label.ImageTransparency = 0.999
co.label.ZIndex = 1
else
co.label.ImageTransparency = 1
co.label.ZIndex = 1
end
end
else

if cc.uri ~= '' then
cc.label.Size = UDim2.fromScale(1, 1)
cc.label.ImageTransparency = 0.999
cc.label.ZIndex = 1
if acN then
cc.warmFrames = (cc.warmFrames or 0) + 1
else
aGp(cc)
end
end
for acP, iE in ipairs(kF) do
if acP == dl and dl > 0 then
iE.label.Size = UDim2.fromScale(1, 1)
iE.label.ImageRectOffset = JQ
iE.label.ImageRectSize = JR
iE.label.ImageTransparency = yQ
iE.label.ZIndex = 3
elseif iE ~= cc and not JS[acP] then
iE.label.ImageTransparency = 1
iE.label.ZIndex = 1
end
end
end
return dl
end

local function aGy(JV, JW)
JI()
if not eK then return end
local acQ = typeof(JV) == 'table' and #JV > 0
local acR = typeof(JW) == 'table' and #JW > 1
if not acQ and not acR then return end
if acQ then
iC = acG(P, 'BodyPoolSlot_', JV, 1)
B.BodyPool = iC
acJ(iC)
end
if acR then
gK = acG(S, 'PopoutPoolSlot_', JW, 1)
B.PopoutPool = gK
acJ(gK)
end
end

local function acS()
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

cn = t('ImageLabel', {
Name = 'VideoPoster', Parent = P, Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1, ZIndex = 3, ScaleType = P.ScaleType,
Image = P.Image, Visible = false
})
end
iA = function()

if Q.loopScene or not x or not P then return end
local iF = P.AbsoluteSize
if iF.X <= 4 or iF.Y <= 4 then return end
local ea = B.Metrics
if ea and ea.mode == 'SceneSync' and ea.bgVisW > 0 and ea.bgVisH > 0 then
x.AnchorPoint = Vector2.zero
x.Size = UDim2.fromOffset(iF.X * ea.bgW / ea.bgVisW, iF.Y * ea.bgH / ea.bgVisH)
x.Position = UDim2.fromOffset(-iF.X * ea.bgRectX / ea.bgVisW, -iF.Y * ea.bgRectY / ea.bgVisH)
return
end
x.AnchorPoint = Vector2.new(0.5, 0.5)
x.Position = UDim2.fromScale(0.5, 0.5)
local nZ = x.Resolution
local acT = (nZ and nZ.X > 4) and nZ.X or 768
local acU = (nZ and nZ.Y > 4) and nZ.Y or 464
local acV = math.max(iF.X / acT, iF.Y / acU)
x.Size = UDim2.fromOffset(math.ceil(acT * acV) + 2, math.ceil(acU * acV) + 2)
end
x:GetPropertyChangedSignal('Resolution'):Connect(iA)
P:GetPropertyChangedSignal('AbsoluteSize'):Connect(iA)
pcall(function()
if x.Loaded then
x.Loaded:Connect(iA)
end
end)
x:GetPropertyChangedSignal('TimeLength'):Connect(function()
if not Q.loopScene and x and typeof(x.TimeLength) == 'number' and x.TimeLength > 30.5 then
x.Playing = false
x.Visible = false
x.Video = ''
end
end)
iA()
end
return x
end

local function sA(aGz)
if Q.ambientImg and typeof(Q.ambientImg) == 'Instance' then
Q.ambientImg.Image = tostring(aGz or '')
end
end


local bM = Q.loopScene
local JX, sB, sC
local function aGA(sD, aGB)
local function oa()
return not kE and aGB == gJ and P.Parent ~= nil
end
if not oa() then return end
if cj.fetch('posters') and oa() then
local aGC, yR = pcall(sD.Asset, sD.Poster)
if aGC and type(yR) == 'string' and yR ~= '' then
local acW = game:GetService('ContentProvider')
pcall(acW.PreloadAsync, acW, {yR})
if oa() then P.Image = yR end
end
end
if not oa() or not Q.animated or not cj.fetch('video-' .. sD.Key) or not oa() then return end
local aGD, JY = pcall(sD.Asset, sD.Video)
if not oa() or not aGD or type(JY) ~= 'string' or JY == '' then return end

pcall(function()
local JZ = acS()
JZ.Visible, JZ.Playing = false, false
if cn then cn.Image = P.Image end
JZ.Video = JY
end)
end

local function Ka(aGE, ob)
if bM then
gJ += 1
nS, iB, su, dk = 0, 0, false, false
if cn then cn.Visible = false end
if x then
x.Playing, x.Visible = false, false
x.Video = ''
end
if P.Image == '' then P.Image = Q.backgroundFallback or '' end
P.Visible = true
S.Visible = false
sC = bM
if dZ then dZ() end
return
end
gJ = gJ + 1
local aGF = gJ
gI = nil
sw, nV = 1, 0
nS, iB, su, dk = 0, 0, false, false
yK = 0
sx, sy = -1, -1
if x then
x.Playing = false
x.Visible = false
x.Video = ''
end
local yS = tostring(aGE or '')
if yS == '' then
local acX = (typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '') and Q.backgroundFallback or ''
E.ApplyImageSource(P, acX, acX ~= '' and ((ob or 'rezhub_banner') .. '_fb') or ob, nil, function()
sA(P.Image)
if dZ then dZ() end
end)
return
end
local oc = yS:lower()
if oc:match('%.gif[%?#]?') or oc:match('%.gif$') or oc:match('%.mp4[%?#]?') or oc:match('%.mp4$') or oc:match('%.webm[%?#]?') or oc:match('%.webm$') then
if typeof(Q.backgroundFallback) == 'string' and Q.backgroundFallback ~= '' then
E.ApplyImageSource(P, Q.backgroundFallback, (ob or 'rezhub_banner') .. '_fb', nil, function()
sA(P.Image)
if dZ then dZ() end
end)
end
task.spawn(function()
local aGG, fz = E.ResolveMediaAsset(yS, ob or 'rezhub_banner')
if kE or aGF ~= gJ or not aGG or typeof(fz) ~= 'table' or not P.Parent then
return
end
if fz.kind == 'video' then
local Kb = acS()
Kb.Video = fz.uri
Kb.Visible = false
Kb.Playing = false
if typeof(Q.backgroundFallback) ~= 'string' or Q.backgroundFallback == '' then
P.Image = ''
end
P.Visible = true
elseif fz.kind == 'atlas' then
gI = fz
P.Image = fz.uri
sA(fz.uri)
P.ScaleType = Enum.ScaleType.Stretch
P.ImageRectOffset = Vector2.zero
P.ImageRectSize = Vector2.new(fz.cellW or 1, fz.cellH or 1)
P.Visible = true
else
E.ApplyImageSource(P, fz.uri, ob, nil, function()
sA(P.Image)
if dZ then dZ() end
end)
end
end)
else
E.ApplyImageSource(P, yS, ob, nil, function()
sA(P.Image)
if dZ then dZ() end
end)
end
end

local sE = {}
local sF = {}
local Kc, Kd = 1, 0
local aGH = tonumber(Q.frameFps) or 12
local function acY(Ke, acZ, ada)
if typeof(Ke) ~= 'table' or #Ke == 0 then
return
end
task.spawn(function()
local adb = game:GetService('ContentProvider')
local yT = {}
for adc, aGI in ipairs(Ke) do
local eL = tostring(aGI or '')
local od = nil
if eL:match('^rbxassetid://') or eL:match('^rbxthumb://') or eL:match('^rbxasset://') then
od = eL
elseif #eL > 160 and not eL:match('^https?://') and not eL:find('/') and not eL:find('\\') then
local aGJ = string.format('Rez/img_cache/%s_f%d.webp', ada, adc)
od = E.EnsureEmbeddedAsset(aGJ, eL)
elseif eL ~= '' then
local aGK, Kf = E.ResolveMediaAsset(eL, ada .. '_f' .. adc)
if aGK and typeof(Kf) == 'table' and Kf.uri ~= '' then
od = Kf.uri
end
end
if od and od ~= '' then
yT[#yT + 1] = od
end
end
local aGL = pcall(adb.PreloadAsync, adb, yT)
if aGL and not kE then
for _, aGM in ipairs(yT) do acZ[#acZ + 1] = aGM end
end
end)
end
acY(Q.bannerFrames, sE, tostring(Q.bannerCacheKey or 'banner_seq'))
acY(Q.popoutFrames, sF, tostring(Q.bannerCacheKey or 'banner_seq') .. '_pop')

local gL = 0
local oe = 1
local kG = 0
local add = 3.2
local gM = 0
local iG = 0
local Kg = 0
local of = false
local ade = 0
local yU = 0

local function adf(adg)
if typeof(adg) == 'table' then
cb = adg
eJ = typeof(cb.Pages) == 'table' and cb.Pages or nil
end
nU = nU + 1
local aGN = nU
local Kh = B.AtlasPages
local og = {}
for _, aGO in ipairs(typeof(Kh) == 'table' and Kh or {}) do og[#og + 1] = aGO end
for _, aGP in ipairs(eJ or {}) do og[#og + 1] = aGP end
nT = false
yU, oe, kG, gL = 0, 1, 0, 0
sx, sy = -1, -1
if #og == 0 then
JI()
sv = true
return
end
aGy(eJ, Kh)
if not eK then
sv = false
task.spawn(function()
local adh = game:GetService('ContentProvider')
local Ki = false
local adi = pcall(adh.PreloadAsync, adh, og, function(_, aGQ)
if aGQ ~= Enum.AssetFetchStatus.Success then Ki = true end
end)
if kE or aGN ~= nU then return end
sv, nT = adi and not Ki, not adi or Ki
if nT then warn('[Rez Hub] Banner atlas could not be preloaded; keeping the video/fallback.') end
end)
return
end
sv = true
end
adf()

if bM and cK and cK.PostMinimized then
JX = cK.PostMinimized:Connect(function(_, adj)
if kE then return end
sB = adj and 0 or nil
if not adj and x then x.Playing = false end
end)
end
local function aGR(aGS)
if sB then
sB += math.min(aGS, 1/15)
if sB < .18 then return end
sB = nil
local kH = bM.Next(bM.Key)
if kH and kH.Key ~= bM.Key then
bM = kH
B.BannerMeta = kH.Size
B.BannerRaw = kH.Poster
Ka(kH.Poster, 'rez_video_' .. kH.Key)
end
end
if sC then
local aGT = sC
sC = nil
task.defer(aGA, aGT, gJ)
end
end
local function adk(aGU)
if (yI and (yI.Unloaded or yI.IntroPlaying))
or not yJ.Parent or not S.Parent then
if bM then S.Visible = false end
if x then x.Playing = false end
of = false
return
end
if cK and (cK.Minimized or not cK.Root or not cK.Root.Visible) then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
of = false
return
end
local aGV = (not kD) or kD.Visible
if not aGV or not yJ.Visible then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
of = false
return
end

local gN = yJ.AbsolutePosition
local aGW = yJ.AbsoluteSize
local Kj = aGW.X
if Kj <= 4 then
if bM then S.Visible=false end
return
end

local adl = B.ComputedBannerHeight or B.BannerHeight or aGh.AbsoluteSize.Y
local yV = B.ComputedPopoutHeight or B.PopoutHeight or 0
local adm = 0
local adn = false
if kD then
local Kk = kD.AbsolutePosition.Y
local aGX = Kk + kD.AbsoluteSize.Y
adm = math.max(0, Kk - gN.Y)
if (gN.Y + adl + 20) < Kk or (gN.Y - yV) > aGX then
adn = true
end
end
if adn then
if B.UseOverlaySync and S.Visible then
S.Visible = false
end
if x then x.Playing = false end
of = false
return
end

if (not of) or math.abs(Kj - ade) > 0.25 then
if bM then B.ForceRecompute = true end
ade = Kj
of = true
dZ()
if iA then iA() end
end
local yW = B.MetricsDirty == true

if not sv and not nT then
S.Visible = false
if x then x.Playing = false end
return
end

local iH = math.max(0, tonumber(aGU) or 0)

if not bM and not B.UseOverlaySync and S.Image ~= '' then S.Visible = true end
if x and not Q.animated then

iB, su, dk = 0, false, false
if x.Playing then x.Playing = false end
if x.Visible then x.Visible = false end
if cn and cn.Visible then cn.Visible = false end
elseif x and x.Video ~= '' then
if B.Metrics ~= acB then
acB = B.Metrics
iA()
end
if not x.Playing then x.Playing = true end
local aGY, aGZ = pcall(function() return x.IsLoaded end)
local ado = math.max(0, tonumber(x.TimePosition) or 0)
if math.abs(ado - nS) > 0.0001 then
su, iB = true, 0
else
iB = iB + iH
end
nS = ado

dk = aGY and aGZ == true and su and iB < 0.5
if cn then
if cn.Visible == dk then cn.Visible = not dk end
if not x.Visible then x.Visible = true end
if iB > 8 then
x.Playing, x.Visible = false, false
x.Video = ''
cn.Visible = false
end
else
x.Visible = dk
end
else
dk = false
end
if Q.animated then
gL = dk and nS or gL + iH
end
if bM then
aGR(iH)
if S.Visible then S.Visible = false end
return
end
if eJ and #eJ > 0 and not dk and not nT then
local sG = math.max(1, tonumber(cb.Columns or cb.Cols) or 1)
local aHa = math.max(1, tonumber(cb.Rows) or 1)
local sH = math.max(1, tonumber(cb.FramesPerPage) or sG * aHa)
local aHb = math.max(1, tonumber(cb.TotalFrames) or #eJ * sH)
local oh = math.floor(gL * math.max(1, tonumber(cb.Fps) or 24)) % aHb
local bq = B.Metrics
if not eK or not iC then
local yX = math.min(#eJ, math.floor(oh / sH) + 1)
local adp = oh % sH
local yY, yZ = tonumber(cb.SceneWidth) or 512, tonumber(cb.SceneHeight) or 309
local adq, adr, ads, adt = 0, 0, yY, yZ
if bq and bq.mode == 'SceneSync' then
adq, adr = bq.bgRectX * yY / bq.bgW, bq.bgRectY * yZ / bq.bgH
ads, adt = bq.bgVisW * yY / bq.bgW, bq.bgVisH * yZ / bq.bgH
end
local aHc = Vector2.new((adp % sG) * yY + adq, math.floor(adp / sG) * yZ + adr)
local aHd = Vector2.new(ads, adt)
if yX ~= yK or P.Image ~= eJ[yX] then
yK = yX
P.Image = eJ[yX]
end
P.ScaleType = Enum.ScaleType.Stretch
P.ImageRectOffset = aHc
P.ImageRectSize = aHd
elseif oh ~= sx or yW then
sx = oh
local adu = math.min(#eJ, math.floor(oh / sH) + 1)
local adv = oh % sH
local za, zb = tonumber(cb.SceneWidth) or 512, tonumber(cb.SceneHeight) or 309
local adw, adx, ady, adz = 0, 0, za, zb
if bq and bq.mode == 'SceneSync' then
adw, adx = bq.bgRectX * za / bq.bgW, bq.bgRectY * zb / bq.bgH
ady, adz = bq.bgVisW * za / bq.bgW, bq.bgVisH * zb / bq.bgH
end
local aHe = Vector2.new((adv % sG) * za + adw, math.floor(adv / sG) * zb + adx)
local aHf = Vector2.new(ady, adz)
local aHg = acK(iC, eJ, adu, aHe, aHf, 0, yL, true, yW)
yL = aHg
P.ImageTransparency = (yL > 0) and 1 or 0
yK = adu
end
elseif not dk and (#sE > 1 or #sF > 1) then
Kd = Kd + iH
Kc = math.floor(Kd * math.max(1, aGH))
if #sE > 1 then
P.Image = sE[(Kc % #sE) + 1]
end
if #sF > 1 then
S.Image = sF[(Kc % #sF) + 1]
end
elseif not dk and gI then
nV = nV + iH
local adA = math.max(1, gI.count or 1)
for _ = 1, adA do
local adB = math.max(0.01, tonumber((gI.delays or {})[sw]) or 0.08)
if nV < adB then break end
nV = nV - adB
sw = (sw % adA) + 1
end
local adC = sw - 1
local adD = math.max(1, gI.cols or 1)
P.ImageRectOffset = Vector2.new((adC % adD) * gI.cellW, math.floor(adC / adD) * gI.cellH)
end

if nT then
S.Visible = false
return
end

local kI = 0
if B.UseOverlaySync then
local adE = cK.PopoutOverlay
if not adE or S.Image == '' then
if S.Visible then S.Visible = false end
return
end
local bih = adE.AbsolutePosition
local aHh = (cK.ContainerAnim and cK.ContainerAnim.Visible) and cK.ContainerAnim.GroupTransparency or 0
local aHi = math.clamp(adm / math.max(24, adl * 0.55), 0, 1)
kI = 1 - ((1 - aHh) * (1 - aHi))
if kI >= 0.98 then
S.Visible = false
return
end
S.Visible = true
S.ImageTransparency = kI
end

local kJ = typeof(B.AtlasPages) == 'table' and #B.AtlasPages > 0 and B.AtlasPages or nil
local eM = math.max(1, tonumber(B.AtlasCols) or 1)
local kK = math.max(1, tonumber(B.AtlasRows) or 1)
local Kl = kJ ~= nil
local aHj = Kl or ((eM * kK) > 1)
local adF = Q.animated and (aHj or (not gI and not (x and x.Visible)))
local adG = Kl or B.PureAtlas == true
acA.Visible = adF and not adG and not (x and x.Visible)
if not adF then
if B.UseOverlaySync then
local adH = cK.PopoutOverlay.AbsolutePosition
S.Position = UDim2.fromOffset(math.floor(gN.X - adH.X + 0.5), math.floor(gN.Y - adH.Y - yV + 0.5))
end
return
end

if acA.Visible then
acz.Offset = Vector2.new(-1.1 + ((gL * 0.16) % 2.2), 0)
end

local adI = true
local oi = -1

if Kl then
local Km = math.max(1, tonumber(B.FramesPerPage) or (eM * kK))
local aHk = math.max(1, tonumber(B.TotalFrames) or (#kJ * Km))
local adJ = gL
if dk then adJ = nS end
oe = (math.floor(adJ * math.max(1, tonumber(B.WaveFps) or 8.0)) % aHk) + 1
oi = oe - 1
adI = (oi ~= sy) or (math.abs(kI - acE) > 0.005) or yW
sy = oi
acE = kI
local Kn = math.min(#kJ, math.floor(oi / Km) + 1)
local adK = oi % Km
B.AtlasCol = adK % eM
B.AtlasRow = math.floor(adK / eM)
if not eK or not gK then
if Kn ~= yU then
yU = Kn
local zc = kJ[Kn]
if typeof(zc) == 'string' and zc ~= '' and S.Image ~= zc then
S.Image = zc
end
end
end
elseif (eM * kK) > 1 then
local adL = B.WaveFrames or {1, 2, 3, 4, 3, 2}
local adM = B.BlinkFrames or {5, 6, 5}
local Ko = 1 / math.max(1, tonumber(B.WaveFps) or 7.0)
kG = kG + iH
if kG >= Ko then
local adN = math.floor(kG / Ko)
kG = kG - adN * Ko
oe = ((oe - 1 + adN) % #adL) + 1
end

local Kp = adL[oe] or 1
if gM == 0 then
iG = iG + iH
if iG >= add then
iG = 0
gM = 1
Kg = (math.random() < 0.24) and 1 or 0
end
else
iG = iG + iH
if iG >= 0.055 then
iG = 0
gM = gM + 1
if gM > #adM then
if Kg > 0 then
Kg = 0
gM = 1
else
gM = 0
add = 3.2 + math.random() * 2.6
end
end
end
if gM > 0 then
Kp = adM[gM] or Kp
end
end

local adO = math.max(0, Kp - 1)
B.AtlasCol = adO % eM
B.AtlasRow = math.floor(adO / eM)
end

local W = B.Metrics
if not W then
return
end

if adG then
local aHl = tonumber(B.StageX) or 0
if B.UseOverlaySync then
local adP = cK.PopoutOverlay.AbsolutePosition
local Kq = math.floor(gN.X - adP.X + aHl + 0.5)
local Kr = math.floor(gN.Y - adP.Y - yV + 0.5)
if Kq ~= acC or Kr ~= acD then
acC, acD = Kq, Kr
S.Position = UDim2.fromOffset(Kq, Kr)
end
end
if eK and gK and kJ then
if adI then
local aHm = math.max(1, tonumber(B.FramesPerPage) or (eM * kK))
local aHn = math.max(0, oi)
local adQ = math.min(#kJ, math.floor(aHn / aHm) + 1)
local adR = (B.AtlasCol or 0) * (W.fgCellW or 0)
local adS = (B.AtlasRow or 0) * (W.fgCellH or 0)
local aHo = (W.mode == 'SceneSync')
and Vector2.new(adR + (W.fgRectX or 0), adS + (W.fgRectY or 0))
or (((eM * kK) > 1 and (W.fgCellW or 0) > 0) and Vector2.new(adR, adS) or Vector2.zero)
nW = acK(gK, kJ, adQ, aHo, S.ImageRectSize, kI, nW, false, yW)
S.ImageTransparency = (nW > 0) and 1 or kI
yU = nW > 0 and nW or adQ
end
else
local adT = (B.AtlasCol or 0) * (W.fgCellW or 0)
local adU = (B.AtlasRow or 0) * (W.fgCellH or 0)
if W.mode == 'SceneSync' then
S.ImageRectOffset = Vector2.new(adT + (W.fgRectX or 0), adU + (W.fgRectY or 0))
elseif (eM * kK) > 1 and (W.fgCellW or 0) > 0 then
S.ImageRectOffset = Vector2.new(adT, adU)
end
end
B.MetricsDirty = false
if S.Rotation ~= 0 then
S.Rotation = 0
end
return
end
B.MetricsDirty = false


local zd = math.sin(gL * 1.15)
local adV = math.sin(gL * 1.65)
if W.mode == 'SceneSync' then
local Ks = B.InpaintedBackground == true
local adW = Ks and 0.009 or 0.003
local adX = Ks and 0.0045 or 0.0012
local aHp = math.min(W.minBgPanX, W.maxBgPanX, W.bgW * adW)
local aHq = math.min(W.minBgPanY, W.maxBgPanY, W.bgH * adW)
P.ImageRectOffset = Vector2.new(W.bgRectX + zd * aHp, W.bgRectY + math.cos(gL * 0.85) * aHq)

local aHr = (B.AtlasCol or 0) * W.fgCellW
local aHs = (B.AtlasRow or 0) * W.fgCellH
local aHt = math.min(W.fgRectX, math.max(0, W.fgCellW - W.fgVisW - W.fgRectX), W.fgCellW * adX)
local aHu = math.min(W.fgRectY, math.max(0, W.fgCellH - W.fgVisH - W.fgRectY), W.fgCellH * adX)
local aHv = Ks and -1 or 1
S.ImageRectOffset = Vector2.new(
aHr + W.fgRectX + aHv * zd * aHt,
aHs + W.fgRectY + adV * aHu
)
elseif (eM * kK) > 1 and W.fgCellW > 0 then
S.ImageRectOffset = Vector2.new((B.AtlasCol or 0) * W.fgCellW, (B.AtlasRow or 0) * W.fgCellH)
end

if B.UseOverlaySync then
local adY = cK.PopoutOverlay.AbsolutePosition
local aHw = tonumber(B.StageX) or 0
local aHx = zd * 1.15
local aHy = adV * 1.45
S.Position = UDim2.fromOffset(
math.floor(gN.X - adY.X + aHw + aHx + 0.5),
math.floor(gN.Y - adY.Y - yV + aHy + 0.5)
)
end
S.Rotation = zd * 0.25
end

local Kt = aGg.RenderStepped:Connect(adk)
local Ku
if bM and kD then
Ku = kD:GetPropertyChangedSignal('Visible'):Connect(function()
if not kE then adk(0) end
end)
end
local function adZ()
kE = true
if bM then
sC = nil
if JX then JX:Disconnect() end
if Ku then Ku:Disconnect() end
end
gJ, nU = gJ + 1, nU + 1
if Kt then Kt:Disconnect(); Kt = nil end
JI()
if cn then cn:Destroy(); cn = nil end
if x then
x.Playing = false
x:Destroy()
x = nil
end
end
E.AddSignal(yI.OnUnload, adZ)

return {
ApplyBannerSource = Ka,
SetAtlasPages = adf,
SetAnimated = function(aHz)
Q.animated = aHz == true
B.Animated = Q.animated
if bM and Q.animated and (not x or x.Video == '') then
Ka(bM.Poster, 'rez_video_' .. bM.Key)
end
dZ()
end,
Destroy = adZ
}
end

function st:New(ze, aHA)
local eb = self.Library
local zf = eb and eb.CreatedWindow
local Kv = self.ScrollFrame
local oj = typeof(ze) == 'string' and ze or nil
local n = typeof(ze) == 'table' and ze or aHA
assert(typeof(n) == 'table', 'Banner - Missing config table')
n.Title = n.Title or ''
local aHB = n.Description ~= nil and n.Description or (n.Content or '')
local bE = nQ.IsMobile
local cp = tonumber(n.AvatarSize) or (bE and 54 or 64)
local aea = n.AvatarCorner == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(n.AvatarCorner) or 16)

local fA = n.Banner ~= nil and n.Banner or n.Image
local Z = typeof(n.PopoutAtlas) == 'table' and n.PopoutAtlas or nil
local Kw = (Z and Z.Image) or (not n.LoopScene and n.Animated ~= false and E.FindCompanionAtlasPath(n.PopoutImage or fA or '')) or nil
local kL = (Z and Z.Image) or n.PopoutImage or Kw or (n.Popout == true and (E.FindCompanionCutoutPath(fA or '') or fA) or nil)
local gO = (typeof(kL) == 'string' and kL ~= '') or n.Popout == true

local aeb = (n.BannerHeight == 'Auto') or (gO and n.BannerHeight == nil)
local Kx = tonumber(n.BannerHeight) or (gO and (bE and 140 or 206) or (bE and 96 or 124))
local dm = math.max(0, Kx)
local eN = (dm > 0 or aeb) and not n.HideBanner
local iI = n.Avatar ~= nil or n.AvatarFallback ~= nil or n.AvatarFallbackIcon ~= nil

local aHC = gO and (n.PopoutHeight == nil or n.PopoutHeight == 'Auto')
local ok = gO and (tonumber(n.PopoutHeight) or (bE and 26 or 42)) or 0



local aec = 0
if self.Container then
for _, aHD in ipairs(self.Container:GetChildren()) do
if aHD:IsA('GuiObject') then
aec += 1
end
end
end
local iJ = gO
and (n.PopoutOverlapHeader ~= false)
and not (Z and Z.HeaderOnly == true)
and (self.Container == Kv)
and (aec == 0)
and (zf ~= nil and zf.PopoutOverlay ~= nil)

if n.LoopScene then
iJ = false
end
local kM = (gO and not iJ) and ok or 0

local iK = t('Frame', {
Name = oj or 'BannerCardRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})

local fB = t('TextButton', {
Name = 'BannerCard',
Position = UDim2.fromOffset(0, kM),
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 0.86,
AutoButtonColor = false,
Text = '',
ClipsDescendants = true,
ZIndex = 2,
Parent = iK,
ThemeTag = {BackgroundColor3 = 'Element'}
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}),
t('UICorner', {CornerRadius = UDim.new(0, 12)}),
t('UIStroke', {Transparency = 0.42, ThemeTag = {Color = 'InElementBorder'}})
})

local function Ky()
if iK.Parent and fB.Parent then
iK.Size = UDim2.new(1, 0, 0, fB.AbsoluteSize.Y + kM)
end
end
E.AddSignal(fB:GetPropertyChangedSignal('AbsoluteSize'), Ky)
task.defer(Ky)

local iL = t('Frame', {
Name = 'BannerHeader',
Size = UDim2.new(1, 0, 0, eN and dm or (iI and (cp + 12) or 0)),
BackgroundColor3 = Color3.fromRGB(16, 20, 32),
BackgroundTransparency = 0,
ClipsDescendants = true,
Visible = eN or iI,
LayoutOrder = 1,
ZIndex = 2,
Parent = fB
})

local aed = t('ImageLabel', {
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
Parent = iL
})

local aee = t('UIGradient', {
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

local sI = t('ImageLabel', {
Name = 'BannerImage',
Size = UDim2.new(1, 0, 0, dm),
BackgroundColor3 = Color3.fromRGB(22, 26, 40),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = eN,
ZIndex = 2,
Parent = iL
}, {aee})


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
Parent = iL
}, {
t('UIGradient', {
Rotation = 90,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(1, 0.45)
})
})
})

local aef = t('UIGradient', {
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
Size = UDim2.new(1, 0, 0, dm + ok),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
Active = false,
Selectable = false,
ZIndex = 8,
Parent = iJ and zf.PopoutOverlay or iK
}, {aef})

local gP
local Kz = Z ~= nil or (typeof(Kw) == 'string' and Kw ~= '')
local aeg = (n.Animated ~= nil) and (n.Animated == true) or (gO or Kz)
local ae = {
AutoBannerHeight = aeb,
AutoPopoutHeight = aHC,
FixedBannerHeight = n.FixedBannerHeight == true,
IsLoopScene = n.LoopScene ~= nil,
BannerMeta = n.LoopScene and n.LoopScene.Size,
BannerAspect = n.BannerAspect,
PopoutRatio = n.PopoutRatio,
PopoutHeight = ok,
BannerHeight = dm,
BannerRaw = fA or '',
BackgroundFallback = n.BackgroundFallback,
PopoutRaw = kL or '',
PopoutMode = n.PopoutMode or ((fA and fA ~= '' and kL ~= fA) and 'SceneSync' or 'Standalone'),
Side = n.PopoutSide or 'Right',
FocusX = n.PopoutFocusX or 0.5,
FocusY = n.PopoutFocusY or 0.0,
UseOverlaySync = iJ,
Animated = aeg,
InpaintedBackground = n.InpaintedBackground == true,
ScrollFrame = Kv,
HeaderWrap = iL,
AmbientImage = aed,
StageMaskGrad = aee,
PopMaskGrad = aef,
StageX = 0,
AtlasCols = Z and (tonumber(Z.Columns or Z.Cols) or 2) or (Kz and 2 or 1),
AtlasRows = Z and (tonumber(Z.Rows) or 3) or (Kz and 3 or 1),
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
OnMetricsUpdated = function(aHE, aHF, aHG)
dm = aHE
ok = aHF
if n.LoopScene or (not iJ and gO) then
kM = n.LoopScene and math.max(0, ok - (aHG or 0)) or ok
fB.Position = UDim2.fromOffset(0, kM)
Ky()
end
if gP and eN then
gP.Position = UDim2.fromOffset(14, kM + math.max(8, dm - math.floor(cp / 2)))
end
end
}
local kN = E.BindSmartPopoutLayout(fB, sI, eO, ae)
local ol = aGf({
library = eb,
window = zf,
scrollFrame = Kv,
cardFrame = fB,
headerWrap = iL,
bannerImg = sI,
popoutImg = eO,
ambientImg = aed,
popoutState = ae,
recomputePopout = kN,
animated = aeg,
loopScene = n.LoopScene,
bannerAtlas = n.BannerAtlas,
bannerFrames = n.BannerFrames,
popoutFrames = n.PopoutFrames,
bannerCacheKey = n.BannerCacheKey or oj or 'rez_banner',
backgroundFallback = n.BackgroundFallback,
frameFps = n.FrameFps
})

local aHH = eN and math.max(8, dm - math.floor(cp / 2)) or 10
gP = t('Frame', {
Name = 'BannerAvatarWrap',
Position = UDim2.fromOffset(14, (eN and kM or 0) + aHH),
Size = UDim2.fromOffset(cp, cp),
BackgroundColor3 = n.AccentColor or Color3.fromRGB(88, 101, 242),
Visible = iI,
ZIndex = 7,
Parent = iK
}, {
t('UICorner', {CornerRadius = aea}),
t('UIStroke', {Thickness = 3, ThemeTag = {Color = 'Element'}})
})

local KA = t('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(n.AvatarFallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = math.max(14, math.floor(cp * 0.38)),
Visible = typeof(n.AvatarFallback) == 'string' and n.AvatarFallback ~= '',
ZIndex = 7,
Parent = gP
})
if n.AvatarFallbackIcon then
local aeh = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(cp * 0.54), math.floor(cp * 0.54)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ZIndex = 7,
Parent = gP
})
eb.Utilities.Icons:SetIcon(aeh, n.AvatarFallbackIcon)
KA = aeh
end

local KB = t('ImageLabel', {
Name = 'BannerAvatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 8,
Parent = gP
}, {t('UICorner', {CornerRadius = aea})})

local aei = math.floor(cp * 1.28 + 0.5)
local KC = t('ImageLabel', {
Name = 'BannerDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(aei, aei),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 9,
Parent = gP
})

local sJ = t('Frame', {
Name = 'BannerBody',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 2,
ZIndex = 4,
Parent = fB
}, {
t('UIPadding', {
PaddingTop = UDim.new(0, 8),
PaddingBottom = UDim.new(0, 12),
PaddingLeft = UDim.new(0, 14),
PaddingRight = UDim.new(0, 14)
}),
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10)})
})

local aej = t('UIPadding', {
PaddingLeft = UDim.new(0, iI and (cp + 12) or 0)
})
local KD = t('UISizeConstraint', {
MinSize = Vector2.new(0, (iI and eN) and (math.ceil(cp / 2) + 2) or 0)
})
local zg, zh = n.Title, aHB
local om = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zg),
TextSize = bE and 15 or 17,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
LayoutOrder = 1,
ThemeTag = {TextColor3 = 'Text'}
}), bE and 15 or 17, {minCap = 12, maxCap = 24})
E.BindLocale(om, 'Text', function()
return E.TranslateRaw(zg)
end)
if n.Verified then
E.SetVerifiedBadge(om, true, bE and 14 or 16)
end

local sK = E.BindFont(t('TextLabel', {
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = E.TranslateRaw(zh),
TextSize = bE and 12 or 13,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
Visible = zh ~= '',
LayoutOrder = 2,
ThemeTag = {TextColor3 = 'SubText'}
}), bE and 12 or 13, {minCap = 10, maxCap = 20})
E.BindLocale(sK, 'Text', function()
return E.TranslateRaw(zh)
end)

t('Frame', {
Name = 'BannerTitleBlock',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
LayoutOrder = 1,
Parent = sJ
}, {
aej,
KD,
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}),
om,
sK
})

local KE = E.CreateStatusBarsController(sJ, 2)
if typeof(n.Bars) == 'table' then
KE:SetBars(n.Bars)
end

local sL = t('Frame', {
Name = 'BannerStatsRow',
Size = UDim2.new(1, 0, 0, 32),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 3,
Parent = sJ
}, {
t('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, 8)
})
})

local zi = t('Frame', {
Name = 'BannerActionsRow',
Size = UDim2.new(1, 0, 0, bE and 52 or 56),
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = 4,
ZIndex = 5,
Parent = sJ
})

local iM = t('TextButton', {
Name = 'BannerCTA',
Size = UDim2.new(1, 0, 0, bE and 34 or 38),
BackgroundColor3 = n.ButtonColor or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
AutoButtonColor = false,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = n.ButtonText and E.TranslateRaw(n.ButtonText) or '',
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bE and 12 or 13,
Visible = typeof(n.ButtonText) == 'string' and n.ButtonText ~= '',
LayoutOrder = 5,
ZIndex = 4,
Parent = sJ
}, {t('UICorner', {CornerRadius = UDim.new(0, 8)})})

if fA and fA ~= '' then
ol.ApplyBannerSource(fA, n.BannerCacheKey)
end
if kL and kL ~= '' then
E.ApplyImageSource(eO, kL, n.PopoutCacheKey, nil, function()
if not iJ then
eO.Visible = true
end
kN()
end)
task.defer(kN)
end
if n.Avatar and n.Avatar ~= '' then
E.ApplyImageSource(KB, n.Avatar, n.AvatarCacheKey, KA)
end
if n.Decoration and n.Decoration ~= '' then
E.ApplyImageSource(KC, n.Decoration, n.DecorationCacheKey)
end

local aL = {
Type = 'Banner',
Instance = iK,
Frame = fB,
Root = iK,
BannerImage = sI,
PopoutImage = eO,
AvatarImage = KB,
DecorationImage = KC,
TitleLabel = om,
DescLabel = sK,
StatsRow = sL,
BarsController = KE,
Button = iM
}

function aL:SetAnimated(aHI)
ol.SetAnimated(aHI)
end

function aL:SetPopoutAtlas(aHJ, br)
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
ol.SetAtlasPages()
aL:SetPopoutImage(aHJ, br.CacheKey)
end

function aL:SetTitle(aHK)
zg = aHK or ''
om.Text = E.TranslateRaw(zg)
end

function aL:SetDesc(aek)
local KF = aek == nil and '' or tostring(aek)
zh = KF
sK.Visible = KF ~= ''
sK.Text = E.TranslateRaw(KF)
end
aL.SetContent = aL.SetDesc

function aL:SetVerified(aHL)
E.SetVerifiedBadge(om, aHL, bE and 14 or 16)
end

function aL:SetBars(aHM)
KE:SetBars(aHM)
end

function aL:SetPopoutImage(ael, aHN)
ae.PopoutRaw = tostring(ael or '')
E.ApplyImageSource(eO, ael, aHN or n.PopoutCacheKey, nil, function()
if not iJ then
eO.Visible = true
end
kN()
end)
kN()
end

function aL:SetBanner(aem, aHO)
ae.BannerRaw = tostring(aem or '')
if not eN then
eN = true
dm = Kx > 0 and Kx or (bE and 96 or 124)
ae.BannerHeight = dm
sI.Size = UDim2.new(1, 0, 0, dm)
sI.Visible = true
iL.Visible = true
iL.Size = UDim2.new(1, 0, 0, dm)
gP.Position = UDim2.fromOffset(14, kM + math.max(8, dm - math.floor(cp / 2)))
if iI then
KD.MinSize = Vector2.new(0, math.ceil(cp / 2) + 2)
end
end
ol.ApplyBannerSource(aem, aHO or n.BannerCacheKey)
kN()
end

function aL:SetAvatar(KG, aHP)
if not iI and KG and KG ~= '' then
iI = true
gP.Visible = true
iL.Visible = true
aej.PaddingLeft = UDim.new(0, cp + 12)
if eN then
KD.MinSize = Vector2.new(0, math.ceil(cp / 2) + 2)
end
end
E.ApplyImageSource(KB, KG, aHP or n.AvatarCacheKey, KA)
end

function aL:SetDecoration(aHQ, aHR)
E.ApplyImageSource(KC, aHQ, aHR or n.DecorationCacheKey)
end

function aL:SetButtonText(aen)
local aeo = aen == nil and '' or tostring(aen)
iM.Visible = aeo ~= ''
iM.Text = E.TranslateRaw(aeo)
end

function aL:SetStats(zj)
for _, aep in next, sL:GetChildren() do
if aep:IsA('Frame') then
aep:Destroy()
end
end
if typeof(zj) ~= 'table' or #zj == 0 then
sL.Visible = false
return
end
sL.Visible = true
local KH = #zj
local aHS = math.ceil(8 * (KH - 1) / KH)
for aHT, on in next, zj do
local aHU = typeof(on) == 'table' and tostring(on.Text or '') or tostring(on)
local aHV = (typeof(on) == 'table' and typeof(on.Color) == 'Color3') and on.Color or Color3.fromRGB(35, 165, 90)
local aHW = t('Frame', {
Size = UDim2.new(1 / KH, -aHS, 1, 0),
BackgroundTransparency = 0.85,
LayoutOrder = aHT,
Parent = sL,
ThemeTag = {BackgroundColor3 = 'Tab'}
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = aHV
}, {t('UICorner', {CornerRadius = UDim.new(1, 0)})})
})
E.BindFont(t('TextLabel', {
Position = UDim2.fromOffset(24, 0),
Size = UDim2.new(1, -30, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = E.TranslateRaw(aHU),
TextSize = bE and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = aHW,
ThemeTag = {TextColor3 = 'Text'}
}), bE and 11 or 12, {minCap = 9, maxCap = 18})
end
end

local aeq = 0
function aL:SetActions(zk)
for _, aer in next, zi:GetChildren() do
if aer:IsA('GuiObject') then
aer:Destroy()
end
end
if typeof(zk) ~= 'table' or #zk == 0 then
zi.Visible = false
return
end
zi.Visible = true
local zl = #zk
local aes = 8
for KI, ec in ipairs(zk) do
local aet = 1 / zl
local aHX = -math.floor((aes * (zl - 1)) / zl)
local aHY = (KI - 1) * aet
local aHZ = (KI - 1) * (aes / zl)
local kO = t('TextButton', {
Name = 'BannerAction_' .. tostring(ec.Key or ec.LocaleKey or KI),
Position = UDim2.new(aHY, math.floor(aHZ + 0.5), 0, 0),
Size = UDim2.new(aet, aHX, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
ZIndex = 5,
Parent = zi
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})
local aIa = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 8),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kO
})
if eb and eb.Utilities and eb.Utilities.Icons and ec.Icon then
pcall(function() eb.Utilities.Icons:SetIcon(aIa, ec.Icon) end)
end
local aIb = ec.LocaleKey and E.Translate(ec.LocaleKey) or E.TranslateRaw(tostring(ec.Title or ec.Label or ''))
local aIc = E.BindFont(t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -6),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = aIb,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = bE and 10 or 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kO
}), bE and 10 or 11, {minCap = 9, maxCap = 15})
if ec.LocaleKey then
E.BindLocale(aIc, 'Text', ec.LocaleKey)
end
E.AddSignal(kO.MouseEnter, function()
nR:Create(kO, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kO.MouseLeave, function()
nR:Create(kO, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kO.MouseButton1Click, function()
aeq = tick()
if typeof(ec.Callback) == 'function' then
eb:SafeCallback(ec.Callback)
end
end)
end
end

function aL:MountAtlas(aId, aeu, aIe)
local by = typeof(aeu) == 'table' and aeu or {}
gO = true
ae.AtlasCols = tonumber(by.Columns or by.Cols) or 2
ae.AtlasRows = tonumber(by.Rows) or 12
ae.WaveFrames = by.WaveFrames
ae.BlinkFrames = by.BlinkFrames
ae.WaveFps = by.Fps or by.WaveFps or 24
ae.AtlasPages = by.Pages
ae.FramesPerPage = tonumber(by.FramesPerPage)
ae.TotalFrames = tonumber(by.TotalFrames)
ae.AtlasSceneWidth = tonumber(by.SceneWidth) or 512
ae.AtlasSceneHeight = tonumber(by.SceneHeight) or 309
ae.AtlasHeaderOnly = by.HeaderOnly == true
ae.PureAtlas = (by.PureAtlas == true) or (typeof(by.Pages) == 'table' and #by.Pages > 0)
ae.PopoutRaw = tostring(aIe or (typeof(by.Pages) == 'table' and by.Pages[1]) or '')
ae.PopoutMode = 'SceneSync'
ae.Animated = true
if not iJ then
eO.Visible = true
end
ol.SetAtlasPages(aId)
kN()
if ae.PopoutRaw ~= '' then
aL:SetPopoutImage(ae.PopoutRaw, by.CacheKey)
end
end

if typeof(n.Stats) == 'table' then
aL:SetStats(n.Stats)
end
if typeof(n.Actions) == 'table' then
aL:SetActions(n.Actions)
end

local aev = 0
local function aew()
if typeof(n.Callback) == 'function' then
eb:SafeCallback(n.Callback)
end
end
E.AddSignal(iM.MouseEnter, function()
nR:Create(iM, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play()
end)
E.AddSignal(iM.MouseLeave, function()
nR:Create(iM, TweenInfo.new(0.15), {BackgroundTransparency = 0.08}):Play()
end)
E.AddSignal(iM.MouseButton1Click, function()
aev = tick()
aew()
end)
if typeof(n.Callback) == 'function' and n.Clickable ~= false then
E.AddSignal(fB.MouseButton1Click, function()
if (tick() - aev > 0.1) and (tick() - aeq > 0.1) then
aew()
end
end)
end

function aL:Destroy()
ol.Destroy()
if eO and eO.Parent then
eO:Destroy()
end
iK:Destroy()
if oj then
eb.Options[oj] = nil
end
end

if oj then
eb.Options[oj] = aL
end
return aL
end




local KJ = {}
KJ.__type = 'ServerCard'

function KJ:New(KK, aIf)
local sM, cq
if typeof(KK) == 'table' then
cq = KK
else
sM = KK
cq = aIf
end
cq = cq or {}
local kP = self.Library

local aex = nQ and nQ.IsMobile
local aIg = (nQ and nQ.Card and nQ.Card.Radius) or 10

local KL = t('Frame', {
Name = 'RezServerCardHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = self.Container
}, {
t('UIListLayout', {SortOrder = Enum.SortOrder.LayoutOrder})
})

local KM = t('Frame', {
Name = 'RezServerCard',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {
BackgroundColor3 = 'Element',
BackgroundTransparency = 'ElementTransparency'
},
Parent = KL
}, {
t('UICorner', {CornerRadius = UDim.new(0, aIg)}),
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

local aey = t('Frame', {
LayoutOrder = 1,
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
Parent = KM
})

local zm = 42
local aIh = t('Frame', {
Size = UDim2.fromOffset(zm, zm),
Position = UDim2.fromOffset(0, 1),
BackgroundColor3 = Color3.fromRGB(24, 28, 38),
ClipsDescendants = true,
Parent = aey
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(70, 78, 96), Transparency = 0.5, Thickness = 1})
})

local aIi = (typeof(cq.Icon) == 'string' and cq.Icon ~= '') and cq.Icon
or string.format('rbxthumb://type=GameIcon&id=%d&w=150&h=150', tonumber(game and game.GameId) or 0)
local aIj = t('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = aIi,
ScaleType = Enum.ScaleType.Crop,
Parent = aIh
})

local aez = t('Frame', {
Position = UDim2.fromOffset(zm + 12, 2),
Size = UDim2.new(1, -(zm + 12), 1, -2),
BackgroundTransparency = 1,
Parent = aey
})

local aeA = t('TextLabel', {
Size = UDim2.new(1, 0, 0, 20),
BackgroundTransparency = 1,
Text = tostring(cq.Title or 'Server'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold),
TextSize = aex and 14 or 15,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'Text'},
Parent = aez
})

local aeB = t('TextLabel', {
Position = UDim2.fromOffset(0, 21),
Size = UDim2.new(1, 0, 0, 16),
BackgroundTransparency = 1,
Text = tostring(cq.Subtitle or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular),
TextSize = 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ThemeTag = {TextColor3 = 'SubText'},
Parent = aez
})

local aIk = t('Frame', {
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, aex and 54 or 58),
BackgroundTransparency = 1,
Parent = KM
})

local aeC = cq.Buttons or {
{Key = 'Rejoin', LocaleKey = 'ServerRejoin', Label = E.Translate('ServerRejoin'), Icon = 'refresh-cw', Callback = cq.OnRejoin},
{Key = 'Hop', LocaleKey = 'ServerHop', Label = E.Translate('ServerHop'), Icon = 'shuffle', Callback = cq.OnHop},
{Key = 'Lowest', LocaleKey = 'ServerLowest', Label = E.Translate('ServerLowest'), Icon = 'users', Callback = cq.OnLowest},
{Key = 'JobId', LocaleKey = 'ServerJobId', Label = E.Translate('ServerJobId'), Icon = 'copy', Callback = cq.OnCopyJobId},
}
local zn = math.max(1, #aeC)
local aeD = 8

local KN = {}
for zo, gQ in ipairs(aeC) do
local aeE = 1 / zn
local aIl = -math.floor((aeD * (zn - 1)) / zn)
local aIm = (zo - 1) * aeE
local aIn = (zo - 1) * (aeD / zn)
local kQ = t('TextButton', {
Name = 'Action_' .. tostring(gQ.Key or zo),
Position = UDim2.new(aIm, math.floor(aIn + 0.5), 0, 0),
Size = UDim2.new(aeE, aIl, 1, 0),
AutoButtonColor = false,
Text = '',
BackgroundColor3 = Color3.fromRGB(30, 34, 46),
BackgroundTransparency = 0.25,
Parent = aIk
}, {
t('UICorner', {CornerRadius = UDim.new(0, 8)}),
t('UIStroke', {Color = Color3.fromRGB(68, 76, 94), Transparency = 0.45, Thickness = 1})
})

local aIo = t('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 9),
Size = UDim2.fromOffset(17, 17),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Text'},
Parent = kQ
})
if kP and kP.Utilities and kP.Utilities.Icons and gQ.Icon then
pcall(function() kP.Utilities.Icons:SetIcon(aIo, gQ.Icon) end)
end

local aeF = t('TextLabel', {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, -7),
Size = UDim2.new(1, -8, 0, 15),
BackgroundTransparency = 1,
Text = tostring(gQ.Label or gQ.Key or ''),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'SubText'},
Parent = kQ
})
if gQ.LocaleKey then
E.BindLocale(aeF, 'Text', gQ.LocaleKey)
end
KN[zo] = aeF

E.AddSignal(kQ.MouseEnter, function()
nR:Create(kQ, TweenInfo.new(0.14), {BackgroundTransparency = 0.05}):Play()
end)
E.AddSignal(kQ.MouseLeave, function()
nR:Create(kQ, TweenInfo.new(0.14), {BackgroundTransparency = 0.25}):Play()
end)
E.AddSignal(kQ.MouseButton1Click, function()
if typeof(gQ.Callback) == 'function' then
kP:SafeCallback(gQ.Callback)
end
end)
end

local aeG = t('TextLabel', {
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 15),
BackgroundTransparency = 1,
Text = tostring(cq.Footer or ''),
FontFace = Font.new('rbxasset://fonts/families/RobotoMono.json', Enum.FontWeight.Regular),
TextSize = 11,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
TextTransparency = 0.2,
ThemeTag = {TextColor3 = 'SubText'},
Parent = KM
})

local aeH = {
Instance = KL,
Type = 'ServerCard',
SetTitle = function(_, aIp) aeA.Text = tostring(aIp or '') end,
SetSubtitle = function(_, aIq) aeB.Text = tostring(aIq or '') end,
SetFooter = function(_, aIr) aeG.Text = tostring(aIr or '') end,
SetIcon = function(_, aIs) aIj.Image = tostring(aIs or '') end,
SetButtonLabel = function(_, aeI, aIt)
if KN[aeI] then
KN[aeI].Text = tostring(aIt or '')
end
end,
SetStatus = function(_, aeJ, aeK, aeL)
if aeJ ~= nil then aeA.Text = tostring(aeJ) end
if aeK ~= nil then aeB.Text = tostring(aeK) end
if aeL ~= nil then aeG.Text = tostring(aeL) end
end,
Destroy = function()
KL:Destroy()
if sM then
kP.Options[sM] = nil
end
end
}
if sM then
kP.Options[sM] = aeH
end
return aeH
end

kC[#kC + 1] = st
kC[#kC + 1] = KJ
return kC
end)()
end,




[14] = function()
local bii, aIu, KO = g(14)
return (function(...)
local KP = aIu.Parent.Parent
local eP, bN = KO(KP.Modules.Creator), KO(KP.Modules.Layout)
local aM, aIv, sN = eP.New, KP.Components, {}
sN.__index = sN
sN.__type = 'Button'

function sN:New(zp, aIw)
local KQ = typeof(zp) == 'string' and zp or nil
local I = typeof(zp) == 'table' and zp or aIw
assert(typeof(I) == 'table' and I.Title, 'Button - Missing Title')
I.Callback = I.Callback or function() end
local ac = KO(aIv.Element)(I.Title, I.Description, self.Container, true, {Icon = I.Icon})
local aeM = nil
if I.RightIcon ~= false then
aeM = (aM('ImageLabel', {
Size = UDim2.fromOffset(bN.Card.IconSize, bN.Card.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bN.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 1,
Parent = ac.Frame,
ThemeTag = {ImageColor3 = 'Text'}
}))
self.Library.Utilities.Icons:SetIcon(aeM, typeof(I.RightIcon) == 'string' and I.RightIcon or 'chevron-right')
end

if I.Verified then
eP.SetVerifiedBadge(ac.TitleLabel, true, bN.IsMobile and 13 or 15)
end
function ac:SetVerified(aIx)
eP.SetVerifiedBadge(ac.TitleLabel, aIx, bN.IsMobile and 13 or 15)
end

local sO = I.Avatar ~= nil and I.Avatar or I.Image
local aIy = sO ~= nil or I.Decoration ~= nil or I.Fallback ~= nil or I.FallbackIcon ~= nil or I.PlatformIcon ~= nil or I.Status ~= nil or I.StatusColor ~= nil or I.ShowAvatar == true
local kR = tonumber(I.AvatarSize) or (bN.IsMobile and 34 or 40)
local aeN = I.AvatarCorner == 'Circle' and UDim.new(1, 0) or (typeof(I.AvatarCorner) == 'number' and UDim.new(0, I.AvatarCorner) or UDim.new(1, 0))
local gR, zq, aeO, aeP, fC, oo, aeQ

local function op()
if gR then
return
end
local KR = bN.Card.LeftInset
local aeR = kR + 12
ac.LabelHolder.Position = UDim2.fromOffset(KR + aeR, 0)
ac.LabelHolder.Size = UDim2.new(1, -(KR + aeR + bN.Card.DefaultLabelRightReserve), 0, 0)
aM('UISizeConstraint', {
MinSize = Vector2.new(0, kR + (bN.IsMobile and 14 or 18)),
Parent = ac.Frame
})
gR = aM('Frame', {
Name = 'AvatarWrap',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, KR, 0.5, 0),
Size = UDim2.fromOffset(kR, kR),
BackgroundColor3 = I.AccentColor or I.Color or Color3.fromRGB(88, 101, 242),
BackgroundTransparency = 0.08,
ZIndex = 2,
Parent = ac.Frame
}, {
aM('UICorner', {CornerRadius = aeN}),
aM('UIStroke', {Thickness = 1.4, Transparency = 0.35, ThemeTag = {Color = 'InElementBorder'}})
})
if I.FallbackIcon then
zq = aM('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(math.floor(kR * 0.56), math.floor(kR * 0.56)),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 2,
Parent = gR
})
self.Library.Utilities.Icons:SetIcon(zq, I.FallbackIcon)
else
zq = aM('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(I.Fallback or ''),
TextColor3 = Color3.fromRGB(255, 255, 255),
TextSize = bN.IsMobile and 13 or 15,
ZIndex = 2,
Parent = gR
})
end
aeO = aM('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 3,
Parent = gR
}, {aM('UICorner', {CornerRadius = aeN})})
local aeS = math.floor(kR * 1.28 + 0.5)
aeP = aM('ImageLabel', {
Name = 'AvatarDecoration',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(aeS, aeS),
BackgroundTransparency = 1,
Image = '',
ScaleType = Enum.ScaleType.Fit,
Visible = false,
ZIndex = 5,
Parent = gR
})
if I.PlatformIcon then
local zr = bN.IsMobile and 13 or 15
aeQ = aM('Frame', {
Name = 'PlatformBadge',
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.new(0, -2, 1, 2),
Size = UDim2.fromOffset(zr, zr),
BackgroundColor3 = Color3.fromRGB(18, 20, 28),
ZIndex = 6,
Parent = gR
}, {
aM('UICorner', {CornerRadius = UDim.new(1, 0)}),
aM('UIStroke', {Thickness = 1.5, ThemeTag = {Color = 'Element'}})
})
local aIz = aM('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(zr - 4, zr - 4),
BackgroundTransparency = 1,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = 7,
Parent = aeQ
})
self.Library.Utilities.Icons:SetIcon(aIz, I.PlatformIcon)
end
end

function ac:SetAvatar(aIA, aIB)
op()
eP.ApplyImageSource(aeO, aIA, aIB or I.AvatarCacheKey, zq)
end

function ac:SetDecoration(aIC, aID)
op()
eP.ApplyImageSource(aeP, aIC, aID or I.DecorationCacheKey)
end

function ac:SetStatusColor(zs)
op()
if not fC then
fC = aM('Frame', {
Name = 'StatusDot',
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 1, 1, 1),
Size = UDim2.fromOffset(bN.IsMobile and 10 or 11, bN.IsMobile and 10 or 11),
BackgroundColor3 = typeof(zs) == 'Color3' and zs or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = gR
}, {
aM('UICorner', {CornerRadius = UDim.new(1, 0)}),
aM('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
if typeof(zs) == 'Color3' then
fC.BackgroundTransparency = 0
fC.BackgroundColor3 = zs
fC.Visible = true
if oo then
oo.Visible = false
end
else
fC.Visible = false
end
end

function ac:SetStatus(KS)
if typeof(KS) == 'Color3' then
ac:SetStatusColor(KS)
return
end
op()
local aeT, aeU = eP.ResolveStatusInfo(KS)
if not aeT then
if fC then
fC.Visible = false
end
return
end
ac:SetStatusColor(aeT)
if aeU then
local aeV = eP.GetCustomIconAsset(aeU)
if aeV then
if not oo then
local aeW = bN.IsMobile and 12 or 13
oo = aM('ImageLabel', {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(aeW, aeW),
BackgroundTransparency = 1,
ZIndex = 7,
Parent = fC
})
end
oo.Image = aeV
oo.Visible = true
fC.BackgroundTransparency = 1
end
end
end

function ac:SetAccentColor(aeX)
op()
if typeof(aeX) == 'Color3' then
gR.BackgroundColor3 = aeX
end
end

if aIy then
op()
if sO and sO ~= '' then
ac:SetAvatar(sO)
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
local zt = tonumber(I.PopoutHeight) or (bN.IsMobile and 18 or 24)
local zu = aM('Frame', {
Name = 'ButtonPopoutWrap',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
ac.Frame.Parent = zu
ac.Frame.Position = UDim2.fromOffset(0, zt)
local aeY = aM('ImageLabel', {
Name = 'PopoutCharacter',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = zu
})
eP.AddSignal(ac.Frame:GetPropertyChangedSignal('AbsoluteSize'), function()
zu.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zt)
end)
task.defer(function()
zu.Size = UDim2.new(1, 0, 0, ac.Frame.AbsoluteSize.Y + zt)
end)
local KT = I.PopoutImage or sO or ''
local aeZ = eP.BindSmartPopoutLayout(ac.Frame, nil, aeY, {
PopoutHeight = zt,
PopoutRaw = KT,
PopoutMode = 'Standalone',
Side = I.PopoutSide or 'Right'
})
if KT ~= '' then
eP.ApplyImageSource(aeY, KT, I.PopoutCacheKey, nil, aeZ)
task.defer(aeZ)
end
end

function ac:Lock(bij)
if self.Locked then
return
end
self.Locked = true
if self.DescLabel then
self.DescLabel.Visible = false
end
if not self.LockOverlay then
local afa = bN.IsMobile and 16 or 20
self.LockOverlay = aM('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = ac.Frame
}, {aM('UICorner', {CornerRadius = UDim.new(0, bN.Card.Radius)})})
self.LockIcon = aM('ImageLabel', {
Size = UDim2.fromOffset(afa, afa),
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
if KQ then
self.Library.Options[KQ] = ac
local aIE = ac.Destroy
function ac:Destroy()
aIE(self)
self.Library.Options[KQ] = nil
end
end
ac.Instance = ac
return ac
end
return sN
end)()
end,




[15] = function()
local bik, aIF, sP = g(15)
return (function(...)
local aIG = game:GetService'Players'
local afb = game:GetService'UserInputService'
local aIH = aIG.LocalPlayer
local zv, KU = aIH:GetMouse(), aIF.Parent.Parent
local dn, zw = sP(KU.Modules.Creator), sP(KU.Modules.Layout)
local ad, KV, sQ = dn.New, KU.Components, {}
sQ.__index = sQ
sQ.__type = 'Colorpicker'

function sQ:New(afc, bf)
local oq = self.Library
assert(bf.Title, 'Colorpicker - Missing Title')
assert(bf.Default, 'AddColorPicker: Missing default value.')
local A = {
Value = bf.Default or bf.Value,
Transparency = bf.Transparency or 0,
UpdateOnChange = bf.UpdateOnChange or bf.UpdateWhileSliding or false,
Type = 'Colorpicker',
Title = type(bf.Title) == 'string' and bf.Title or dn.Translate('ColorpickerTitle'),
Callback = bf.Callback or function(bil) end
}

function A:SetHSVFromRGB(aII)
local aIJ, aIK, aIL = Color3.toHSV(aII)
A.Hue = aIJ
A.Sat = aIK
A.Vib = aIL
end
A:SetHSVFromRGB(A.Value)
local kS = sP(KV.Element)(bf.Title, bf.Description, self.Container, true, {LabelRightReserve = zw.Card.SwatchLabelRightReserve})
A.SetTitle = kS.SetTitle
A.SetDesc = kS.SetDesc
local KW = (ad('Frame', {Size = UDim2.fromScale(1, 1), BackgroundColor3 = A.Value, Parent = kS.Frame}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local afd = zw.IsMobile and 20 or 26
ad('ImageLabel', {
Size = UDim2.fromOffset(afd, afd),
Position = UDim2.new(1, -zw.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
Parent = kS.Frame,
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40)
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), KW})

local function aIM()
local cL, av = sP(KV.Dialog):Create(), zw.IsMobile
cL.Title.Text = A.Title
cL.Root.Size = UDim2.fromOffset(av and 316 or 430, av and 244 or 330)
local dp, ed, ee, iN, aIN, aIO, aIP, aIQ = A.Hue, A.Sat, A.Vib, A.Transparency, A.Hue, A.Sat, A.Vib, A.Transparency
local dq = av and 36 or 55
local aIR, aIS = av and 126 or 180, av and 114 or 160
local KX = av and 12 or 20
local afe, KY, aff = av and 156 or 220, av and 61 or 88, av and 18 or 24
local afg, afh = av and 138 or 190, av and 10 or 12
local aIT, aIU = av and 146 or 210, av and 162 or 230
local aIV, afi = av and 66 or 90, av and 22 or 32
local iO = av and 28 or 40
local sR = av and (bf.Transparency and 180 or 166) or (bf.Transparency and 260 or 240)
local sS = av and (bf.Transparency and 252 or 238) or (bf.Transparency and 360 or 340)

local function sT()
local ot = sP(KV.Textbox)()
ot.Frame.Parent = cL.Root
ot.Frame.Size = UDim2.new(0, aIV, 0, afi)
if av then
ot.Input.TextSize = 11
ot.Container.Position = UDim2.new(0, 6, 0, 0)
ot.Container.Size = UDim2.new(1, -12, 1, 0)
end
return ot
end

local function sU(aIW, aIX)
return (ad('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = aIW,
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = av and 11 or 13,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, 0, 0, afi),
Position = aIX,
BackgroundTransparency = 1,
Parent = cL.Root,
ThemeTag = {TextColor3 = 'Text'}
}))
end

local function ou()
local KZ = Color3.fromHSV(dp, ed, ee)
return {
R = math.floor(KZ.R * 255),
G = math.floor(KZ.G * 255),
B = math.floor(KZ.B * 255)
}
end
local afj = (ad('ImageLabel', {
Size = UDim2.new(0, av and 14 or 18, 0, av and 14 or 18),
ScaleType = Enum.ScaleType.Fit,
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Image = 'http://www.roblox.com/asset/?id=4805639000'
}))
local ov, aIY = (ad('ImageLabel', {
Size = UDim2.fromOffset(aIR, aIS),
Position = UDim2.fromOffset(KX, dq),
Image = 'rbxassetid://4155801252',
BackgroundColor3 = A.Value,
BackgroundTransparency = 0,
Parent = cL.Root
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)}), afj})), (ad('Frame', {
BackgroundColor3 = A.Value,
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = A.Transparency
}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local bim, La = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(KX + KY + (av and 4 or 4), afe),
Size = UDim2.fromOffset(KY, aff),
Parent = cL.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
aIY
})), (ad('Frame', {BackgroundColor3 = A.Value, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0}, {ad('UICorner', {CornerRadius = UDim.new(0, 4)})}))
local bin, Lb = (ad('ImageLabel', {
Image = 'http://www.roblox.com/asset/?id=14204231522',
ImageTransparency = 0.45,
ScaleType = Enum.ScaleType.Tile,
TileSize = UDim2.fromOffset(40, 40),
BackgroundTransparency = 1,
Position = UDim2.fromOffset(KX, afe),
Size = UDim2.fromOffset(KY, aff),
Parent = cL.Root
}, {
ad('UICorner', {CornerRadius = UDim.new(0, 4)}),
ad('UIStroke', {Thickness = 2, Transparency = 0.75}),
La
})), {}
for afk = 0, 1, 0.1 do
Lb[#Lb + 1] = ColorSequenceKeypoint.new(afk, Color3.fromHSV(afk, 1, 1))
end
local aIZ, afl = (ad('UIGradient', {Color = ColorSequence.new(Lb), Rotation = 90})), (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
local aJa, Lc, zx = (ad('Frame', {
Size = UDim2.fromOffset(av and 12 or 14, av and 12 or 14),
BorderSizePixel = 0,
Parent = afl,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})})), (ad('Frame', {Size = UDim2.fromOffset(afh, afg), Position = UDim2.fromOffset(aIT, dq), Parent = cL.Root}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), aIZ, afl})), sT()
zx.Frame.Position = UDim2.fromOffset(sR, dq)
sU('Hex', UDim2.fromOffset(sS, dq))
local sV = sT()
sV.Frame.Position = UDim2.fromOffset(sR, dq + iO)
sU('Red', UDim2.fromOffset(sS, dq + iO))
local sW = sT()
sW.Frame.Position = UDim2.fromOffset(sR, dq + (iO * 2))
sU('Green', UDim2.fromOffset(sS, dq + (iO * 2)))
local sX = sT()
sX.Frame.Position = UDim2.fromOffset(sR, dq + (iO * 3))
sU('Blue', UDim2.fromOffset(sS, dq + (iO * 3)))
local sY
if bf.Transparency then
sY = sT()
sY.Frame.Position = UDim2.fromOffset(sR, dq + (iO * 4))
sU('Alpha', UDim2.fromOffset(sS, dq + (iO * 4)))
end
local zy, afm, Ld
if bf.Transparency then
local afn = (ad('Frame', {
Size = UDim2.new(1, 0, 1, -10),
Position = UDim2.fromOffset(0, 5),
BackgroundTransparency = 1
}))
afm = (ad('Frame', {
Size = UDim2.fromOffset(av and 12 or 14, av and 12 or 14),
BorderSizePixel = 0,
Parent = afn,
ThemeTag = {BackgroundColor3 = 'DialogInput'}
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)}), ad('UIStroke', {Thickness = 1.5, Color = Color3.new(1, 1, 1)})}))
Ld = (ad('Frame', {Size = UDim2.fromScale(1, 1)}, {
ad('UIGradient', {
Transparency = NumberSequence.new {NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)},
Rotation = 270
}),
ad('UICorner', {CornerRadius = UDim.new(1, 0)})
}))
zy = (ad('Frame', {
Size = UDim2.fromOffset(afh, afg),
Position = UDim2.fromOffset(aIU, dq),
Parent = cL.Root,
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
Parent = cL.Root
}, {ad('UICorner', {CornerRadius = UDim.new(1, 0)})}),
Ld,
afn
}))
end

local function gS()
ov.BackgroundColor3 = Color3.fromHSV(dp, 1, 1)
aJa.Position = UDim2.new(0, -1, dp, -6)
afj.Position = UDim2.new(ed, 0, 1 - ee, 0)
La.BackgroundColor3 = Color3.fromHSV(dp, ed, ee)
zx.Input.Text = `#{Color3.fromHSV(dp, ed, ee):ToHex()}`
sV.Input.Text = ou()['R']
sW.Input.Text = ou()['G']
sX.Input.Text = ou()['B']
if bf.Transparency then
Ld.BackgroundColor3 = Color3.fromHSV(dp, ed, ee)
La.BackgroundTransparency = iN
afm.Position = UDim2.new(0, -1, 1 - iN, -6)
sY.Input.Text = `{oq.Utilities:Round((1 - iN) * 100, 0)}%`
end
if A.UpdateOnChange then
A:SetValue({dp, ed, ee}, iN)
end
end
dn.AddSignal(zx.Input.FocusLost, function(aJb)
if aJb then
local aJc, afo = pcall(Color3.fromHex, zx.Input.Text)
if aJc and typeof(afo) == 'Color3' then
dp, ed, ee = Color3.toHSV(afo)
end
end
gS()
end)
dn.AddSignal(sV.Input.FocusLost, function(aJd)
if aJd then
local afp = ou()
local aJe, afq = pcall(Color3.fromRGB, sV.Input.Text, afp['G'], afp['B'])
if aJe and typeof(afq) == 'Color3' then
if tonumber(sV.Input.Text) <= 255 then
dp, ed, ee = Color3.toHSV(afq)
end
end
end
gS()
end)
dn.AddSignal(sW.Input.FocusLost, function(aJf)
if aJf then
local afr = ou()
local aJg, afs = pcall(Color3.fromRGB, afr['R'], sW.Input.Text, afr['B'])
if aJg and typeof(afs) == 'Color3' then
if tonumber(sW.Input.Text) <= 255 then
dp, ed, ee = Color3.toHSV(afs)
end
end
end
gS()
end)
dn.AddSignal(sX.Input.FocusLost, function(aJh)
if aJh then
local aft = ou()
local aJi, afu = pcall(Color3.fromRGB, aft['R'], aft['G'], sX.Input.Text)
if aJi and typeof(afu) == 'Color3' then
if tonumber(sX.Input.Text) <= 255 then
dp, ed, ee = Color3.toHSV(afu)
end
end
end
gS()
end)
if bf.Transparency then
dn.AddSignal(sY.Input.FocusLost, function(aJj)
if aJj then
pcall(function()
local Le = tonumber(sY.Input.Text)
iN = Le >= 0 and Le <= 100 and 1 - Le * 0.01 or iN
end)
end
gS()
end)
end

local function aJk(aJl, aJm)
local sZ = ov.AbsolutePosition.X
local Lf = sZ + ov.AbsoluteSize.X
local ta = ov.AbsolutePosition.Y
local Lg = ta + ov.AbsoluteSize.Y
if Lf <= sZ or Lg <= ta then return end
local aJn = math.clamp(aJl or zv.X, sZ, Lf)
local aJo = math.clamp(aJm or zv.Y, ta, Lg)
ed = (aJn - sZ) / (Lf - sZ)
ee = 1 - ((aJo - ta) / (Lg - ta))
gS()
end

local function aJp(bio, aJq)
local tb = Lc.AbsolutePosition.Y
local Lh = tb + Lc.AbsoluteSize.Y
if Lh <= tb then return end
local aJr = math.clamp(aJq or zv.Y, tb, Lh)
dp = ((aJr - tb) / (Lh - tb))
gS()
end

local function aJs(bip, aJt)
local tc = zy.AbsolutePosition.Y
local Li = tc + zy.AbsoluteSize.Y
if Li <= tc then return end
local aJu = math.clamp(aJt or zv.Y, tc, Li)
iN = 1 - ((aJu - tc) / (Li - tc))
gS()
end

local iP, td = nil, nil
local function afv(Lj, Lk)
if iP == 'sv' then
aJk(Lj, Lk)
elseif iP == 'hue' then
aJp(Lj, Lk)
elseif iP == 'alpha' then
aJs(Lj, Lk)
end
end
local function Ll(aJv, te)
if te.UserInputType == Enum.UserInputType.MouseButton1 or te.UserInputType == Enum.UserInputType.Touch then
iP = aJv
td = te
afv(te.Position.X, te.Position.Y)
end
end
dn.AddSignal(ov.InputBegan, function(aJw) Ll('sv', aJw) end)
dn.AddSignal(Lc.InputBegan, function(aJx) Ll('hue', aJx) end)
if bf.Transparency then
dn.AddSignal(zy.InputBegan, function(aJy) Ll('alpha', aJy) end)
end
local Lm = afb.InputChanged:Connect(function(tf)
if iP and (tf == td or tf.UserInputType == Enum.UserInputType.MouseMovement or tf.UserInputType == Enum.UserInputType.Touch) then
afv(tf.Position.X, tf.Position.Y)
end
end)
local Ln = afb.InputEnded:Connect(function(Lo)
if iP and (Lo == td or Lo.UserInputType == Enum.UserInputType.MouseButton1 or Lo.UserInputType == Enum.UserInputType.Touch) then
iP = nil
td = nil
end
end)
cL.Closing:Connect(function()
iP = nil
td = nil
if Lm then Lm:Disconnect(); Lm = nil end
if Ln then Ln:Disconnect(); Ln = nil end
end)
gS()
cL:Button(dn.Translate('Done'), function()
A:SetValue({dp, ed, ee}, iN)
end)
cL:Button(dn.Translate('Cancel'), function()
A:SetValue({aIN, aIO, aIP}, aIQ)
end)
cL:Open()
end

function A:Display()
rawset(A, 'Value', Color3.fromHSV(A.Hue, A.Sat, A.Vib))
KW.BackgroundColor3 = A.Value
KW.BackgroundTransparency = A.Transparency
if typeof(A.Callback) == 'function' then
oq:SafeCallback(A.Callback, A.Value)
end
if typeof(A.Changed) == 'function' then
oq:SafeCallback(A.Changed, A.Value)
end
end

function A:SetValue(Lp, aJz)
local aJA = Color3.fromHSV(Lp[1], Lp[2], Lp[3])
rawset(A, 'Transparency', aJz or 0)
A:SetHSVFromRGB(aJA)
A:Display()
end

function A:SetValueRGB(aJB, aJC)
rawset(A, 'Transparency', aJC or 0)
A:SetHSVFromRGB(aJB)
A:Display()
end

function A:OnChanged(afw)
A.Changed = afw
oq:SafeCallback(afw, A.Value, A.Value)
end

function A:Destroy()
kS:Destroy()
oq.Options[afc] = nil
end
dn.AddSignal(kS.Frame.MouseButton1Click, function()
aIM()
end)
A:Display()
oq.Options[afc] = A
A.Instance = kS
return setmetatable(A, {
__newindex = function(aJD, Lq, tg)
local afx = typeof(tg)
if Lq == 'Value' then
if afx == 'table' then
task.spawn(A.SetValue, A, tg, A.Transparency)
else
task.spawn(A.SetValueRGB, A, tg, A.Transparency)
end
elseif Lq == 'Transparency' and afx == 'number' then
task.spawn(A.SetValueRGB, A, A.Value, tg)
else
rawset(aJD, Lq, tg)
end
end
})
end
return sQ
end)()
end,




[16] = function()
local biq, aJE, th = g(16)
return (function(...)
local aJF, zz, Lr, zA = game:GetService'UserInputService', game:GetService'Players'.LocalPlayer:GetMouse(), game:GetService'Workspace'.CurrentCamera, aJE.Parent.Parent
local aU, afy, bO = th(zA.Modules.Creator), th(zA.Packages.Flipper), th(zA.Modules.Layout)
local aa, afz, ti = aU.New, zA.Components, {}
ti.__index = ti
ti.__type = 'Dropdown'

local function aJG(iQ)
if type(iQ) == 'table' then
return iQ.Value ~= nil and iQ.Value or (iQ.Id ~= nil and iQ.Id or (iQ.Label or tostring(iQ)))
end
return iQ
end

local function Ls(aJH)
local zB = tostring(aJH or ''):lower()
if zB == 'image' or zB == 'visual' or zB == 'card' or zB == 'media' then
return 'Image'
end
return 'Basic'
end

local function aJI(eQ)
if type(eQ) == 'table' then
return (eQ.Image or eQ.image or eQ.Url or eQ.url or eQ.Local or eQ.localPath or eQ.Model or eQ.Icon) ~= nil
end
return type(eQ) == 'string' and eQ ~= ''
end

function ti:New(afA, L)
local bP = self.Library
local zC = (type(L.Images) == 'table' and next(L.Images) ~= nil)
or typeof(L.ImageResolver) == 'function'
if not zC and type(L.Values) == 'table' then
for _, afB in next, L.Values do
if type(afB) == 'table' and aJI(afB) then
zC = true
break
end
end
end
local afC = L.Mode ~= nil and Ls(L.Mode)
or (L.VisualMode ~= nil and Ls(L.VisualMode))
or (zC and 'Image' or 'Basic')
local Lt = L.AllowModeSwitch
if Lt == nil then
Lt = (afC == 'Image' or zC)
end

local d, iR = {
Values = (function()
local Lu = {}
for _, aJJ in next, L.Values or {} do
Lu[#Lu + 1] = aJJ
end
return Lu
end)(),
Value = L.Default or L.Value,
Multi = L.Multi or false,
AutoDeselect = L.AutoDeselect or false,
Searchable = L.Searchable or false,
FocusSearch = L.FocusSearch ~= nil and L.FocusSearch or true,
SearchPlaceholder = L.SearchPlaceholder or aU.Translate('SearchPlaceholder'),
Mode = afC,
AllowModeSwitch = Lt == true,
FallbackIcon = L.FallbackIcon,
Images = type(L.Images) == 'table' and L.Images or {},
SubTexts = type(L.SubTexts) == 'table' and L.SubTexts or {},
Models = type(L.Models) == 'table' and L.Models or {},
ImageResolver = typeof(L.ImageResolver) == 'function' and L.ImageResolver or nil,
ResolvedCache = {},
Displayer = typeof(L.Displayer) == 'function' and L.Displayer or function(iS)
if type(iS) == 'table' then
local Lv = iS.Label or iS.Title or iS.Name or iS.Value
return typeof(Lv) ~= 'number' and tostring(bP.Utilities:Prettify(Lv)) or Lv
end
return typeof(iS) ~= 'number' and tostring(bP.Utilities:Prettify(iS)) or iS
end,
CustomDisplayer = (typeof(L.Displayer) == 'function' and L.Displayer and true) or false,
Buttons = {},
Opened = false,
Type = 'Dropdown',
Callback = L.Callback or function() end,
Changed = L.Changed or function() end
}, th(afz.Element)(L.Title, L.Description, self.Container, false, {LabelRightReserve = bO.Card.ControlLabelRightReserve, Icon = L.Icon})
d.SetTitle = iR.SetTitle
d.SetDesc = iR.SetDesc
local gT, aV = bO.Dropdown, bO.Card

local function afD(eR, gU, bg, aJK, aJL)
if gU then
gU.Visible = false
gU:ClearAllChildren()
end
local fD = nil
local zD = nil
local zE = aJL
if type(bg) == 'table' then
local zF = bg.Local or bg.localPath or bg.Path or bg.path
local Lw = bg.Url or bg.url or bg.Image or bg.image or bg.Asset or bg.asset
if type(zF) == 'string' and zF ~= '' and typeof(isfile) == 'function' and isfile(zF) then
fD = zF
elseif type(Lw) == 'string' and Lw ~= '' then
fD = Lw
end
zD = bg.Model or bg.model
if type(bg.Icon) == 'string' and bg.Icon ~= '' then
zE = bg.Icon
end
elseif type(bg) == 'string' and bg ~= '' then
fD = bg
elseif typeof(bg) == 'Instance' then
zD = bg
end
if fD and fD:sub(1, 7) == 'lucide:' then
eR.ImageTransparency = 0
pcall(function() bP.Utilities.Icons:SetIcon(eR, fD:sub(8)) end)
return true
elseif fD and fD ~= '' then
eR.ImageTransparency = 0
if aU.ApplyImageSource then
aU.ApplyImageSource(eR, fD, aJK)
else
eR.Image = fD
eR.Visible = true
end
return true
elseif typeof(zD) == 'Instance' and gU then
local aJM = pcall(function()
local ow = zD:Clone()
ow.Parent = gU
local tj, ox
if ow:IsA('Model') then
tj, ox = ow:GetBoundingBox()
elseif ow:IsA('BasePart') then
tj, ox = ow.CFrame, ow.Size
end
if tj and ox then
local Lx = math.max(ox.X, ox.Y, ox.Z, 1) * 1.45
local Ly = Instance.new('Camera')
Ly.CFrame = CFrame.lookAt(tj.Position + Vector3.new(Lx * 0.72, Lx * 0.48, Lx * 0.72), tj.Position)
Ly.Parent = gU
gU.CurrentCamera = Ly
gU.Visible = true
end
end)
if aJM and gU.Visible then
eR.Visible = false
return true
end
end
if type(zE) == 'string' and zE ~= '' then
eR.ImageTransparency = 0.25
pcall(function() bP.Utilities.Icons:SetIcon(eR, zE) end)
return true
end
eR.Image = ''
eR.Visible = false
return false
end

local function afE(dr, aJN)
if typeof(aJN) == 'Instance' then
return true
end
if type(dr) == 'string' then
return dr ~= '' and dr:sub(1, 7) ~= 'lucide:'
end
if type(dr) == 'table' then
return (dr.Image or dr.image or dr.Url or dr.url or dr.Local or dr.localPath or dr.Model or dr.Asset or dr.asset) ~= nil
end
return false
end

local function afF(bh)
local tk = aJG(bh)
local afG = tostring(tk)
local tl = d.ResolvedCache[afG]
if tl ~= nil and tl.hasVisual then
return tl
end
local gV = d.Images[tk]
if gV == nil and type(bh) == 'table' then
gV = bh.Image or bh.image or bh.Url or bh.url or bh.Local or bh.localPath or bh.Model or (bh.Icon and ('lucide:' .. tostring(bh.Icon)) or nil)
end
local iT = (tl and tl.subText) or d.SubTexts[tk]
if iT == nil and type(bh) == 'table' then
iT = bh.SubText or bh.Subtitle or bh.Artist or bh.Desc
end
local tm = d.Models[tk] or (type(bh) == 'table' and bh.Model or nil)
if not afE(gV, tm) and d.ImageResolver then
local aJO, bQ, Lz = pcall(d.ImageResolver, bh)
if aJO then
if type(bQ) == 'table' then
gV = bQ
if bQ.Model or bQ.model then
tm = bQ.Model or bQ.model
end
if bQ.SubText or bQ.Subtitle or bQ.Artist then
iT = iT or bQ.SubText or bQ.Subtitle or bQ.Artist
end
elseif type(bQ) == 'string' and bQ ~= '' then
gV = bQ
elseif typeof(bQ) == 'Instance' then
tm = bQ
end
if type(Lz) == 'string' and Lz ~= '' then
iT = iT or Lz
end
end
end
local afH = {
key = tk,
spec = gV,
model = tm,
subText = type(iT) == 'string' and iT or nil,
fallbackIcon = (type(gV) == 'table' and gV.Icon) or (type(bh) == 'table' and bh.Icon) or d.FallbackIcon,
hasVisual = afE(gV, tm)
}
d.ResolvedCache[afG] = afH
return afH
end

local LA = math.max(16, aV.ControlHeight - 10)
local LB = aa('ImageLabel', {
Name = 'SelectedThumb',
Size = UDim2.fromOffset(LA, LA),
Position = UDim2.new(0, 6, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.85,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
ScaleType = Enum.ScaleType.Crop,
Visible = false,
Image = ''
}, {aa('UICorner', {CornerRadius = UDim.new(0, 5)})})
local zG, aJP = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = 'Value',
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = aV.ControlTextSize,
TextWrapped = false,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.new(1, -(bO.IsMobile and 22 or 30), 0, aV.TitleHeight),
Position = UDim2.new(0, bO.IsMobile and 6 or 8, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
TextTruncate = Enum.TextTruncate.AtEnd,
ThemeTag = {TextColor3 = 'Text'}
}), (function()
local afI = aa('ImageLabel', {
Image = '',
Size = UDim2.fromOffset(aV.IconSize, aV.IconSize),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -gT.ChevronInset, 0.5, 0),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
pcall(function() bP.Utilities.Icons:SetIcon(afI, 'chevron-down') end)
return afI
end)()
local kT, aJQ, aJR = aa('TextButton', {
Size = UDim2.fromOffset(aV.ControlMaxWidth, aV.ControlHeight),
Position = UDim2.new(1, -aV.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = iR.Frame,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, aV.ControlCornerRadius)}),
aa('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
aJP,
LB,
zG
}), aV.ControlMaxWidth, aV.ControlMinWidth

local function afJ()
local aJS = iR.Frame.AbsoluteSize.X - (aV.TrailingInset + 8)
local aJT = math.max(aJR, math.min(aJQ, aJS))
kT.Size = UDim2.fromOffset(aJT, aV.ControlHeight)
end
local LC = aa('UIListLayout', {Padding = UDim.new(0, bO.IsMobile and 3 or 4), SortOrder = Enum.SortOrder.LayoutOrder})
local tn = d.Searchable or d.AllowModeSwitch
local kU = gT.SearchHeight
local afK = kU + 10
local zH = aa('ScrollingFrame', {
Size = UDim2.new(1, -10, 1, tn and -(afK + 4) or -10),
Position = UDim2.fromOffset(5, tn and afK or 5),
BackgroundTransparency = 1,
BottomImage = 'rbxassetid://6889812791',
MidImage = 'rbxassetid://6889812721',
TopImage = 'rbxassetid://6276641225',
ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
ScrollBarImageTransparency = 0.85,
ScrollBarThickness = 4,
BorderSizePixel = 0,
CanvasSize = UDim2.fromScale(0, 0)
}, {LC})
local oy = aa('Frame', {
Size = UDim2.fromScale(1, 0.6),
ThemeTag = {BackgroundColor3 = 'DropdownHolder'}
}, {
zH,
aa('UICorner', {CornerRadius = UDim.new(0, 10)}),
aa('UIStroke', {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1, Transparency = 0.25, ThemeTag = {Color = 'DropdownBorder'}})
})
local afL = aa('Frame', {
Name = 'DropdownToolbar',
Size = UDim2.new(1, -10, 0, kU),
Position = UDim2.fromOffset(5, 5),
BackgroundTransparency = 1,
Visible = tn,
Parent = oy
})
local iU = th(afz.Textbox)(afL, true)
iU.Frame.Visible = d.Searchable
iU.Frame.AnchorPoint = Vector2.new(0, 0.5)
iU.Frame.Position = UDim2.new(0, 0, 0.5, 0)
iU.Frame.Size = UDim2.new(1, d.AllowModeSwitch and -(kU + 6) or 0, 1, 0)
iU.Input.PlaceholderText = d.SearchPlaceholder
aU.BindLocale(iU.Input, 'PlaceholderText', function()
return L.SearchPlaceholder and aU.TranslateRaw(L.SearchPlaceholder) or aU.Translate('SearchPlaceholder')
end)
iU.Input.Text = ''

local zI = aa('ImageLabel', {
Size = UDim2.fromOffset(14, 14),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ThemeTag = {ImageColor3 = 'Accent'}
})
local zJ = aa('TextLabel', {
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
local aJU = aa('TextButton', {
Name = 'ModeSwitchButton',
Size = d.Searchable and UDim2.fromOffset(kU, kU) or UDim2.new(1, 0, 1, 0),
Position = d.Searchable and UDim2.new(1, 0, 0.5, 0) or UDim2.fromScale(0, 0.5),
AnchorPoint = Vector2.new(d.Searchable and 1 or 0, 0.5),
BackgroundTransparency = 0.9,
Text = '',
Visible = d.AllowModeSwitch,
Parent = afL,
ThemeTag = {BackgroundColor3 = 'DropdownFrame'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 7)}),
aa('UIStroke', {Transparency = 0.55, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, ThemeTag = {Color = 'InElementBorder'}}),
zI,
zJ
})
local function afM()
if not d.AllowModeSwitch then
return
end
local aJV = d.Mode == 'Image' and 'list' or 'layout-grid'
pcall(function() bP.Utilities.Icons:SetIcon(zI, aJV) end)
if d.Searchable then
zI.Position = UDim2.fromScale(0.5, 0.5)
zJ.Visible = false
else
zI.Position = UDim2.new(0, 13, 0.5, 0)
zJ.Visible = true
zJ.Text = d.Mode == 'Image' and 'View: Image  (Switch to Basic)' or 'View: Basic  (Switch to Image)'
end
end
afM()

local aJW = gT.OptionHeight
local kV = iU.Input
local gW = aa('Frame', {
BackgroundTransparency = 1,
Size = UDim2.fromOffset(gT.MinMenuWidth, math.min(gT.MaxMenuHeight, 320)),
Parent = self.Library.GUI,
Visible = false
}, {oy, aa('UISizeConstraint', {MinSize = Vector2.new(gT.MinMenuWidth, 0)})})
bP.OpenFrames[#bP.OpenFrames + 1] = gW

local function zK()
local zL = Lr.ViewportSize
local afN = 0
if zL.Y - kT.AbsolutePosition.Y < gW.AbsoluteSize.Y - 5 then
afN = gW.AbsoluteSize.Y - 5 - (zL.Y - kT.AbsolutePosition.Y) + (bO.IsMobile and 16 or 40)
end
local aJX = math.clamp(kT.AbsolutePosition.X - 1, 6, math.max(6, zL.X - gW.AbsoluteSize.X - 6))
local aJY = math.clamp(kT.AbsolutePosition.Y - 5 - afN, 6, math.max(6, zL.Y - gW.AbsoluteSize.Y - 6))
gW.Position = UDim2.fromOffset(aJX, aJY)
end
local gX = 0

local function afO()
local aJZ = tn and (kU + 10) or 0
local aKa = tn and (kU + 6) or 0
local aKb = math.min(gT.MaxMenuHeight + (d.Mode == 'Image' and 80 or 0), math.max(140, Lr.ViewportSize.Y - 24))
gW.Size = UDim2.fromOffset(gX, math.min(aKb - aJZ, LC.AbsoluteContentSize.Y + 12 + aKa))
end

local function aKc()
zH.CanvasSize = UDim2.fromOffset(0, LC.AbsoluteContentSize.Y)
end

local function aKd()
d:BuildDropdownList()
end
zK()
afO()
afJ()
aU.AddSignal(kT:GetPropertyChangedSignal'AbsolutePosition', zK)
aU.AddSignal(iR.Frame:GetPropertyChangedSignal'AbsoluteSize', function()
afJ()
zK()
end)
aU.AddSignal(kV:GetPropertyChangedSignal'Text', aKd)
aU.AddSignal(aJU.MouseButton1Click, function()
d:SetMode(d.Mode == 'Image' and 'Basic' or 'Image')
end)
local afP = self.ScrollFrame

function d:Open()
d.Opened = true
afP.ScrollingEnabled = false
gW.Visible = true
oy:TweenSize(UDim2.fromScale(1, 1), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
if d.Searchable then
kV.Text = ''
if d.FocusSearch then
kV:CaptureFocus()
end
end
end

function d:Close()
d.Opened = false
afP.ScrollingEnabled = true
oy.Size = UDim2.fromScale(1, 0.6)
gW.Visible = false
if d.Searchable then
kV.Text = ''
kV:ReleaseFocus()
end
end
aU.AddSignal(kT.MouseButton1Click, function()
if d.Locked then
return
end
d:Open()
end)
aU.AddSignal(aJF.InputBegan, function(afQ)
if afQ.UserInputType == Enum.UserInputType.MouseButton1 or afQ.UserInputType == Enum.UserInputType.Touch then
if not d.Opened then
return
end
local zM, afR = oy.AbsolutePosition, oy.AbsoluteSize
if zz.X < zM.X or zz.X > zM.X + afR.X or zz.Y < (zM.Y - 20 - 1) or zz.Y > zM.Y + afR.Y then
d:Close()
end
end
end)

function d:Display()
local aKe, iV = d.Values, ''
local to = nil
if d.Multi and type(d.Value) == 'table' then
for _, LD in next, aKe do
if d.Value[LD] then
if not to then
to = LD
end
iV = `{iV}{d.Displayer(LD)}, `
end
end
iV = iV:sub(1, #iV - 2)
else
to = d.Value
iV = d.Value and d.Displayer(d.Value) or ''
end
zG.Text = (iV == '' and '--' or iV)
local zN = d.Mode == 'Image' and to ~= nil
if zN then
local zO = afF(to)
local aKf = afD(LB, nil, zO.spec or zO.model, 'dd_btn_' .. tostring(zO.key), zO.fallbackIcon)
zN = aKf == true
end
LB.Visible = zN
local afS = zN and (LA + 12) or (bO.IsMobile and 6 or 8)
local aKg = bO.IsMobile and 20 or 26
zG.Position = UDim2.new(0, afS, 0.5, 0)
zG.Size = UDim2.new(1, -(afS + aKg), 0, aV.TitleHeight)
end

function d:GetActiveValues()
if d.Multi and type(d.Value) == 'table' then
local LE = {}
for aKh in next, d.Value do
LE[#LE + 1] = aKh
end
return LE
else
return d.Value and 1 or 0
end
end

function d:BuildDropdownList()
local afT, tp = d.Values, {}
for _, afU in next, zH:GetChildren() do
if not afU:IsA'UIListLayout' then
afU:Destroy()
end
end
local bR = (d.Mode == 'Image')
local zP = bR and (bO.IsMobile and 44 or 46) or aJW
local zQ = zP - 12
local afV = 0
local afW = 0
for _, gY in next, afT do
afV += 1
if afV % 200 == 0 then
task.wait()
end
local afX = d.Displayer(gY)
local cM = bR and afF(gY) or nil
if d.Searchable and kV.Text ~= '' then
local afY = string.lower(kV.Text)
local aKi = string.lower(tostring(afX)):find(afY, 1, true)
local aKj = cM and cM.subText and string.lower(cM.subText):find(afY, 1, true)
if not aKi and not aKj then
continue
end
end
afW += 1
local zR, bz = {}
local cN = aa('TextButton', {
LayoutOrder = afW,
Size = UDim2.new(1, -4, 0, zP),
BackgroundTransparency = bR and 0.94 or 1,
ZIndex = 23,
Text = '',
ThemeTag = {BackgroundColor3 = 'DropdownOption'}
}, {
aa('UICorner', {CornerRadius = UDim.new(0, bR and 9 or 6)})
})
local afZ = bR and aa('UIStroke', {
Thickness = 1,
Transparency = 0.72,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'},
Parent = cN
}) or nil
local aga = aa('Frame', {
Size = UDim2.fromOffset(4, bR and 18 or (bO.IsMobile and 10 or 14)),
BackgroundColor3 = Color3.fromRGB(76, 194, 255),
Position = UDim2.fromOffset(bR and 2 or -1, math.floor(zP / 2)),
AnchorPoint = Vector2.new(0, 0.5),
Parent = cN,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {aa('UICorner', {CornerRadius = UDim.new(0, 2)})})

local LF, agb, agc
if bR then
LF = aa('Frame', {
Name = 'ThumbBox',
Size = UDim2.fromOffset(zQ, zQ),
Position = UDim2.new(0, 10, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 0.78,
BackgroundColor3 = Color3.fromRGB(20, 24, 34),
ClipsDescendants = true,
Parent = cN
}, {
aa('UICorner', {CornerRadius = UDim.new(0, 8)}),
aa('UIStroke', {Thickness = 1, Transparency = 0.7, ThemeTag = {Color = 'InElementBorder'}})
})
agb = aa('ImageLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Image = '',
Parent = LF
}, {aa('UICorner', {CornerRadius = UDim.new(0, 8)})})
agc = aa('ViewportFrame', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Visible = false,
Parent = LF
})
afD(agb, agc, cM and (cM.spec or cM.model), cM and ('dd_opt_' .. tostring(cM.key)) or nil, cM and cM.fallbackIcon)
end

local kW = bR and (18 + zQ) or (bO.IsMobile and 8 or 10)
local zS = aV.TrailingInset + aV.IconSize + 10
local LG = bR and cM and type(cM.subText) == 'string' and cM.subText ~= ''
local agd = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', bR and Enum.FontWeight.Medium or Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(220, 220, 220),
TextSize = aV.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = LG and UDim2.new(1, -(kW + zS), 0, 17) or UDim2.new(1, -(kW + zS), 1, 0),
Position = LG and UDim2.fromOffset(kW, 6) or UDim2.fromOffset(kW, 0),
Name = 'ButtonLabel',
Text = tostring(afX),
Parent = cN,
ThemeTag = {TextColor3 = 'Text'}
})
local LH
if LG then
LH = aa('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextColor3 = Color3.fromRGB(160, 170, 185),
TextSize = math.max(10, aV.ControlTextSize - 2),
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, -(kW + zS), 0, 14),
Position = UDim2.fromOffset(kW, zP - 20),
Name = 'ButtonSubLabel',
Text = cM.subText,
Parent = cN,
ThemeTag = {TextColor3 = 'SubText'}
})
end
local aKk = (function()
local age = aa('ImageLabel', {
Size = UDim2.fromOffset(aV.IconSize, aV.IconSize),
Position = UDim2.new(1, -aV.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 1,
Image = '',
ImageTransparency = 1,
Name = 'ButtonCheck',
Parent = cN,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bP.Utilities.Icons:SetIcon(age, 'check') end)
return age
end)()

aU.BindFont(agd, aV.ControlTextSize, {maxCap = 20})
if d.Multi and type(d.Value) == 'table' then
bz = d.Value[gY]
else
bz = d.Value == gY
end
local LI = bR and 0.94 or 1
local agf = bR and 0.87 or 0.89
local LJ = bR and 0.82 or 0.89
local _, tq = aU.SpringMotor(LI, cN, 'BackgroundTransparency')
local _, aKl = aU.SpringMotor(1, aga, 'BackgroundTransparency')
local _, aKm = aU.SpringMotor(1, aKk, 'ImageTransparency')
local agg = afy.SingleMotor.new(bO.IsMobile and 4 or 6)
agg:onStep(function(aKn)
aga.Size = UDim2.new(0, 4, 0, aKn)
end)
aU.AddSignal(cN.MouseEnter, function()
tq(bz and 0.80 or agf)
end)
aU.AddSignal(cN.MouseLeave, function()
tq(bz and LJ or LI)
end)
aU.AddSignal(cN.MouseButton1Down, function()
tq(0.76)
end)
aU.AddSignal(cN.MouseButton1Up, function()
tq(bz and LJ or agf)
end)

function zR:UpdateButton()
if d.Multi and type(d.Value) == 'table' then
bz = d.Value[gY]
else
bz = d.Value == gY
end
tq(bz and LJ or LI)
if afZ then
afZ.Transparency = bz and 0.35 or 0.72
end
agg:setGoal(afy.Spring.new(bz and (bR and 20 or (bO.IsMobile and 10 or 14)) or (bO.IsMobile and 4 or 6), {frequency = 6}))
aKl(bz and 0 or 1)
aKm(bz and 0 or 1)
end

aU.AddSignal(cN.MouseButton1Click, function()
local LK = not bz
if d:GetActiveValues() == 1 and not LK and not L.AllowNull then
return
end
if d.Multi then
bz = LK
if gY == 'Select All' and bz then
table.clear(d.Value)
d.Value['Select All'] = true
for _, aKo in next, tp do
aKo:UpdateButton()
end
else
if bz and d.Value['Select All'] then
d.Value['Select All'] = nil
for _, aKp in next, tp do
aKp:UpdateButton()
end
end
d.Value[gY] = bz and true or nil
end
if typeof(d.Callback) == 'function' then
bP:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bP:SafeCallback(d.Changed, d.Value)
end
zR:UpdateButton()
d:Display()
else
bz = LK
d:SetValue(bz and gY or nil)
end
end)
cN.Parent = zH
zR:UpdateButton()
tp[cN] = zR
local aKq = LH and LH.TextBounds.X or 0
local agh = math.max(agd.TextBounds.X, aKq) + kW + zS + 10
if agh > gX then
gX = agh
end
end
d._optionButtons = tp
d._builtValuesRef = afT
d:Display()
gX = math.max(gT.MinMenuWidth, bR and math.max(gX, 230) or 0)
for agi in next, tp do
local agj = agi:FindFirstChild('ButtonLabel')
local agk = agi:FindFirstChild('ButtonSubLabel')
local aKr = math.max(agj and agj.TextBounds.X or 0, agk and agk.TextBounds.X or 0)
local agl = aKr + (bR and (zQ + 64) or 46)
if agl > gX then
gX = agl
end
end
gX = math.min(math.max(gX, gT.MinMenuWidth), math.max(260, Lr.ViewportSize.X - 24))
aKc()
afO()
zK()
end

function d:SetMode(aKs)
local agm = Ls(aKs)
if d.Mode == agm then
return
end
d.Mode = agm
afM()
d:BuildDropdownList()
d:Display()
end

function d:GetMode()
return d.Mode
end

function d:SetImages(agn, aKt)
d.Images = type(agn) == 'table' and agn or {}
if aKt ~= false then
table.clear(d.ResolvedCache)
end
d:BuildDropdownList()
d:Display()
end

function d:SetImage(ago, aKu)
d.Images[ago] = aKu
d.ResolvedCache[tostring(ago)] = nil
d:BuildDropdownList()
d:Display()
end

function d:SetSubTexts(agp)
d.SubTexts = type(agp) == 'table' and agp or {}
table.clear(d.ResolvedCache)
d:BuildDropdownList()
end

function d:ClearImageCache()
table.clear(d.ResolvedCache)
d:BuildDropdownList()
d:Display()
end

function d:RefreshVisuals()
for aKv, agq in pairs(d.ResolvedCache) do
if type(agq) == 'table' and not agq.hasVisual then
d.ResolvedCache[aKv] = nil
end
end
d:BuildDropdownList()
d:Display()
end

function d:SetValues(agr)
if agr then
rawset(d, 'Values', agr)
end
d:BuildDropdownList()
d:Display()
end

function d:OnChanged(ags)
d.Changed = ags
bP:SafeCallback(ags, d.Value, d.Value)
end

function d:SetValue(tr)
if d.Multi then
local agt = {}
if type(tr) == 'table' then
for agu in next, tr do
if table.find(d.Values, agu) then
agt[agu] = true
end
end
end
rawset(d, 'Value', agt)
else
if not tr then
rawset(d, 'Value', nil)
elseif table.find(d.Values, tr) then
rawset(d, 'Value', tr)
end
end
if d._optionButtons and d._builtValuesRef == d.Values then
for _, aKw in next, d._optionButtons do
aKw:UpdateButton()
end
else
d:BuildDropdownList()
end
d:Display()
if typeof(d.Callback) == 'function' then
bP:SafeCallback(d.Callback, d.Value)
end
if typeof(d.Changed) == 'function' then
bP:SafeCallback(d.Changed, d.Value)
end
end

function d:Destroy()
iR:Destroy()
bP.Options[afA] = nil
end

d:BuildDropdownList()
d:Display()
local gZ = {}
if type(L.Default) == 'table' then
for _, aKx in next, L.Default do
local agv = table.find(d.Values, aKx)
if agv then
gZ[#gZ + 1] = agv
end
end
table.clear(L.Default)
elseif type(L.Default) == 'number' and d.Values[L.Default] ~= nil then
gZ[#gZ + 1] = L.Default
else
local agw = table.find(d.Values, L.Default)
if agw then
gZ[#gZ + 1] = agw
end
end
if next(gZ) then
for aKy = 1, #gZ do
local agx = gZ[aKy]
if L.Multi then
if type(d.Value) ~= 'table' then
d.Value = {}
end
d.Value[d.Values[agx]] = true
else
d.Value = d.Values[agx]
break
end
end
d:BuildDropdownList()
d:Display()
end

function d:Lock(bir)
if d.Locked then
return
end
d.Locked = true
d:Close()
if not d.LockOverlay then
local agy = bO.IsMobile and 16 or 20
d.LockOverlay = aa('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = iR.Frame
}, {aa('UICorner', {CornerRadius = UDim.new(0, bO.Card.Radius)})})
d.LockIcon = aa('ImageLabel', {
Size = UDim2.fromOffset(agy, agy),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = d.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
pcall(function() bP.Utilities.Icons:SetIcon(d.LockIcon, 'lock') end)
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
bP.Options[afA] = d
d.Instance = iR
return setmetatable(d, {
__newindex = function(aKz, zT, LL)
if zT == 'Value' then
task.spawn(d.SetValue, d, LL)
elseif zT == 'Values' or zT == 'List' then
task.spawn(d.SetValues, d, LL)
end
rawset(aKz, zT, LL)
end
})
end
return ti
end)()
end,




[17] = function()
local bis, aKA, zU = g(17)
return (function(...)
local LM = aKA.Parent.Parent
local agz, fE = zU(LM.Modules.Creator), zU(LM.Modules.Layout)
local agA, agB, ts = agz.AddSignal, LM.Components, {}
ts.__index = ts
ts.__type = 'Input'

function ts:New(agC, bF)
local oz = self.Library
assert(bF.Title, 'Input - Missing Title')
bF.Callback = bF.Callback or function() end
local X, iW = {
Value = bF.Default or bF.Value or '',
Numeric = bF.Numeric or false,
Finished = bF.Finished or false,
Callback = bF.Callback or function(bit) end,
ClearOnFocusLost = bF.ClearOnFocusLost or false,
Type = 'Input'
}, zU(agB.Element)(bF.Title, bF.Description, self.Container, false, {LabelRightReserve = fE.Card.ControlLabelRightReserve, Icon = bF.Icon})
X.SetTitle = iW.SetTitle
X.SetDesc = iW.SetDesc
local kX = zU(agB.Textbox)(iW.Frame, true)
kX.Frame.Position = UDim2.new(1, -fE.Card.TrailingInset, 0.5, 0)
kX.Frame.AnchorPoint = Vector2.new(1, 0.5)
kX.Frame.Size = UDim2.fromOffset(fE.Card.ControlMaxWidth, fE.Card.ControlHeight)
kX.Input.Text = bF.Default or ''
kX.Input.PlaceholderText = bF.Placeholder or ''
local iX, aKB, aKC = kX.Input, fE.Card.ControlMaxWidth, fE.Card.ControlMinWidth

local function agD()
local aKD = iW.Frame.AbsoluteSize.X - (fE.Card.TrailingInset + 8)
local aKE = math.max(aKC, math.min(aKB, aKD))
kX.Frame.Size = UDim2.fromOffset(aKE, fE.Card.ControlHeight)
end
agz.AddSignal(iW.Frame:GetPropertyChangedSignal'AbsoluteSize', agD)
task.defer(agD)

function X:SetValue(iY)
if bF.MaxLength and #iY > bF.MaxLength then
iY = iY:sub(1, bF.MaxLength)
end
if X.Numeric then
if (not tonumber(iY)) and iY:len() > 0 then
iY = X.Value
end
end
rawset(X, 'Value', iY)
iX.Text = iY
if typeof(X.Callback) == 'function' then
oz:SafeCallback(X.Callback, X.Value)
end
if typeof(X.Changed) == 'function' then
oz:SafeCallback(X.Changed, X.Value)
end
end
if X.Finished then
agA(iX.FocusLost, function(aKF, biu)
if not aKF then
return
end
X:SetValue(iX.Text)
if bF.ClearOnFocusLost then
iX.Text = ''
end
end)
else
agA(iX:GetPropertyChangedSignal'Text', function()
X:SetValue(iX.Text)
end)
end

function X:OnChanged(agE)
X.Changed = agE
oz:SafeCallback(agE, X.Value, X.Value)
end

function X:Destroy()
iW:Destroy()
oz.Options[agC] = nil
end

function X:Lock(biv)
if X.Locked then
return
end
X.Locked = true
if not X.LockOverlay then
local agF = fE.IsMobile and 16 or 20
X.LockOverlay = New('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = iW.Frame
}, {New('UICorner', {CornerRadius = UDim.new(0, fE.Card.Radius)})})
X.LockIcon = New('ImageLabel', {
Size = UDim2.fromOffset(agF, agF),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = X.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
oz.Utilities.Icons:SetIcon(X.LockIcon, 'lock')
end
X.LockOverlay.Visible = true
iX.TextEditable = false
end

function X:Unlock()
if not X.Locked then
return
end
X.Locked = false
if X.LockOverlay then
X.LockOverlay.Visible = false
end
iX.TextEditable = true
end
oz.Options[agC] = X
X.Instance = iW
return setmetatable(X, {
__newindex = function(aKG, agG, agH)
if agG == 'Value' then
task.spawn(X.SetValue, X, agH)
end
rawset(aKG, agG, agH)
end
})
end
return ts
end)()
end,




[18] = function()
local biw, aKH, LN = g(18)
return (function(...)
local iZ, LO = game:GetService'UserInputService', aKH.Parent.Parent
local LP, kY = LN(LO.Modules.Creator), LN(LO.Modules.Layout)
local tt, aKI, tu = LP.New, LO.Components, {}
tu.__index = tu
tu.__type = 'Keybind'

function tu:New(agI, ja)
local ds, G, LQ, tv = self.Library, {
Value = ja.Default or ja.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = ja.Mode or 'Toggle',
Type = 'Keybind',
Callback = ja.Callback or function(bix) end,
ChangedCallback = ja.ChangedCallback or function(biy) end
}, false, LN(aKI.Element)(ja.Title or 'Keybind', ja.Description, self.Container, true, {LabelRightReserve = kY.Card.ControlLabelRightReserve, Icon = ja.Icon})
G.SetTitle = tv.SetTitle
G.SetDesc = tv.SetDesc
local zV = tt('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = ds.Utilities:Prettify(G.Value),
TextColor3 = Color3.fromRGB(240, 240, 240),
TextSize = kY.Card.ControlTextSize,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(0, 0, 0, kY.Card.TitleHeight),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'}
})
local agJ = kY.IsMobile and 6 or 8
local aKJ = (tt('TextButton', {
Size = UDim2.fromOffset(0, kY.Card.ControlHeight),
Position = UDim2.new(1, -kY.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = tv.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
tt('UICorner', {CornerRadius = UDim.new(0, kY.Card.ControlCornerRadius)}),
tt('UIPadding', {PaddingLeft = UDim.new(0, agJ), PaddingRight = UDim.new(0, agJ)}),
tt('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
zV
}))

function G:GetState()
if iZ:GetFocusedTextBox() and G.Mode ~= 'Always' then
return false
end
if G.Mode == 'Always' then
return true
elseif G.Mode == 'Hold' then
if G.Value == 'None' then
return false
end
local zW = G.Value
if zW == 'LeftMousebutton' or zW == 'RightMousebutton' then
return zW == 'LeftMousebutton' and iZ:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or zW == 'RightMousebutton' and iZ:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return iZ:IsKeyDown(Enum.KeyCode[G.Value])
end
else
return G.Toggled
end
end

function G:SetValue(tw, LR)
tw = tw or G.Value
LR = LR or G.Mode
rawset(G, 'Value', tw)
G.Mode = LR
zV.Text = ds.Utilities:Prettify(G.Value)
if typeof(G.ChangedCallback) == 'function' then
ds:SafeCallback(G.ChangedCallback, tw)
end
if typeof(G.Changed) == 'function' then
ds:SafeCallback(G.Changed, tw)
end
end

function G:OnClick(aKK)
G.Clicked = aKK
end

function G:OnChanged(agK)
G.Changed = agK
ds:SafeCallback(agK, G.Value, G.Value)
end

function G:DoClick()
if typeof(G.Callback) == 'function' then
ds:SafeCallback(G.Callback, G.Toggled)
end
if typeof(G.Clicked) == 'function' then
ds:SafeCallback(G.Clicked, G.Toggled)
end
end

function G:Destroy()
tv:Destroy()
ds.Options[agI] = nil
end
LP.AddSignal(aKJ.InputBegan, function(agL)
if agL.UserInputType == Enum.UserInputType.MouseButton1 or agL.UserInputType == Enum.UserInputType.Touch then
LQ = true
zV.Text = '...'
wait(0.2)
iZ.InputBegan:Once(function(zX)
local kZ
if zX.UserInputType == Enum.UserInputType.Keyboard then
kZ = zX.KeyCode.Name
elseif zX.UserInputType == Enum.UserInputType.MouseButton1 then
kZ = 'LeftMousebutton'
elseif zX.UserInputType == Enum.UserInputType.MouseButton2 then
kZ = 'RightMousebutton'
end
iZ.InputEnded:Once(function(la)
if (la.KeyCode.Name == kZ or kZ == 'LeftMousebutton' and la.UserInputType == Enum.UserInputType.MouseButton1 or kZ == 'RightMousebutton' and la.UserInputType == Enum.UserInputType.MouseButton2) and not ds.Unloaded then
LQ = false
G.Value = kZ
zV.Text = ds.Utilities:Prettify(G.Value)
ds:SafeCallback(G.ChangedCallback, la.KeyCode or la.UserInputType)
ds:SafeCallback(G.Changed, la.KeyCode or la.UserInputType)
end
end)
end)
end
end)
LP.AddSignal(iZ.InputBegan, function(tx)
if not LQ and not iZ:GetFocusedTextBox() then
if G.Mode == 'Toggle' then
local oA = G.Value
if oA == 'LeftMousebutton' or oA == 'RightMousebutton' then
if oA == 'LeftMousebutton' and tx.UserInputType == Enum.UserInputType.MouseButton1 or oA == 'RightMousebutton' and tx.UserInputType == Enum.UserInputType.MouseButton2 then
G.Toggled = not G.Toggled
G:DoClick()
end
elseif tx.UserInputType == Enum.UserInputType.Keyboard then
if tx.KeyCode.Name == oA or tx.KeyCode == oA then
G.Toggled = not G.Toggled
G:DoClick()
end
end
end
end
end)
G:SetValue(G.Value)
ds.Options[agI] = G
G.Instance = tv
return setmetatable(G, {
__newindex = function(aKL, agM, agN)
if agM == 'Value' then
task.spawn(G.SetValue, G, agN)
end
rawset(aKL, agM, agN)
end
})
end
return tu
end)()
end,




[19] = function()
local biz, aKM, LS = g(19)
return (function(...)
local LT = aKM.Parent.Parent
local fF, ty, aKN, tz = LS(LT.Modules.Creator), LS(LT.Modules.Layout), LT.Components, {}
local ef = fF.New
tz.__index = tz
tz.__type = 'Paragraph'

function tz:New(zY, aKO)
local tA = self.Library
local tB = typeof(zY) == 'string' and zY or nil
local T = typeof(zY) == 'table' and zY or aKO
assert(typeof(T) == 'table' and T.Title, 'Paragraph - Missing Title')
T.Content = T.Content ~= nil and T.Content or (T.Description or '')

local fG = ty.IsMobile
local oB = T.Avatar ~= nil and T.Avatar or T.Image
local LU = oB ~= nil or T.Fallback ~= nil or T.Status ~= nil or T.ShowAvatar == true
local tC = tonumber(T.AvatarSize or T.ImageSize) or (fG and 38 or 46)
local agO = T.AvatarCorner or T.ImageCorner
local agP = agO == 'Circle' and UDim.new(1, 0) or UDim.new(0, tonumber(agO) or 10)
local zZ = tostring(T.ImageSide or 'Left'):lower()

local oC = T.PopoutImage or (T.Popout == true and (fF.FindCompanionCutoutPath(oB or '') or oB) or nil)
local LV = (typeof(oC) == 'string' and oC ~= '') or T.Popout == true
local LW = LV and (tonumber(T.PopoutHeight) or (fG and 18 or 26)) or 0

local Aa = fG and ty.Card.LeftInset or 16
if LU and zZ == 'right' then
Aa += tC + 12
elseif LV and tostring(T.PopoutSide or 'Right'):lower() == 'right' then
Aa += (fG and 64 or 86)
end

local ah = {
Value = T.Content,
Callback = T.Callback or function(biA) end,
Type = 'Paragraph'
}

local aG = LS(aKN.Element)(T.Title, ah.Value, self.Container, false, {
AutoTitleHeight = true,
LabelRightReserve = Aa,
TitleAlignment = T.TitleAlignment == 'Middle' and 'Center' or T.TitleAlignment,
DescriptionAlignment = T.ContentAlignment == 'Middle' and 'Center' or T.ContentAlignment,
Icon = (not LU) and T.Icon or nil
})
aG.Frame.BackgroundTransparency = 0.88
aG.Border.Transparency = 0.48

local oD = aG.Frame
local LX = nil
if LV then
oD = ef('Frame', {
Name = tB or 'ParagraphPopoutRoot',
Size = UDim2.new(1, 0, 0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
LayoutOrder = 7,
Parent = self.Container
})
aG.Frame.Parent = oD
aG.Frame.Position = UDim2.fromOffset(0, LW)
LX = ef('ImageLabel', {
Name = 'ParagraphPopoutImg',
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 6,
Parent = oD
})
local function agQ()
if oD.Parent and aG.Frame.Parent then
oD.Size = UDim2.new(1, 0, 0, aG.Frame.AbsoluteSize.Y + LW)
end
end
fF.AddSignal(aG.Frame:GetPropertyChangedSignal('AbsoluteSize'), agQ)
task.defer(agQ)
local agR = fF.BindSmartPopoutLayout(aG.Frame, nil, LX, {
PopoutHeight = LW,
PopoutRaw = oC or '',
PopoutMode = 'Standalone',
Side = T.PopoutSide or 'Right'
})
if oC and oC ~= '' then
fF.ApplyImageSource(LX, oC, T.PopoutCacheKey, nil, agR)
task.defer(agR)
end
end

if T.Verified then
fF.SetVerifiedBadge(aG.TitleLabel, true, fG and 13 or 15)
end

local tD, agS, agT, Ab
local function LY()
if tD then
return
end
local Ac = ty.Card.LeftInset
if zZ ~= 'right' then
local agU = tC + 12
aG.LabelHolder.Position = UDim2.fromOffset(Ac + agU, 0)
aG.LabelHolder.Size = UDim2.new(1, -(Ac + agU + Aa), 0, 0)
end
ef('UISizeConstraint', {
MinSize = Vector2.new(0, tC + (fG and 14 or 20)),
Parent = aG.Frame
})
tD = ef('Frame', {
Name = 'ParagraphImageWrap',
AnchorPoint = zZ == 'right' and Vector2.new(1, 0) or Vector2.new(0, 0),
Position = zZ == 'right' and UDim2.new(1, -Ac, 0, ty.Card.TopInset) or UDim2.fromOffset(Ac, ty.Card.TopInset),
Size = UDim2.fromOffset(tC, tC),
BackgroundColor3 = T.AccentColor or Color3.fromRGB(36, 42, 56),
BackgroundTransparency = 0.15,
ZIndex = 3,
Parent = aG.Frame
}, {
ef('UICorner', {CornerRadius = agP}),
ef('UIStroke', {Thickness = 1.2, Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}})
})
agT = ef('TextLabel', {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Bold, Enum.FontStyle.Normal),
Text = tostring(T.Fallback or ''),
TextColor3 = Color3.new(1, 1, 1),
TextSize = fG and 13 or 15,
ZIndex = 3,
Parent = tD
})
agS = ef('ImageLabel', {
Name = 'Avatar',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Crop,
Visible = false,
ZIndex = 4,
Parent = tD
}, {ef('UICorner', {CornerRadius = agP})})
end

function ah:SetImage(aKP, aKQ)
LY()
fF.ApplyImageSource(agS, aKP, aKQ or T.AvatarCacheKey, agT)
end
ah.SetAvatar = ah.SetImage

function ah:SetStatus(aKR)
LY()
local Ad = fF.ResolveStatusInfo(aKR)
if not Ab then
local agV = fG and 10 or 12
Ab = ef('Frame', {
AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, 2, 1, 2),
Size = UDim2.fromOffset(agV, agV),
BackgroundColor3 = Ad or Color3.fromRGB(128, 132, 142),
ZIndex = 6,
Parent = tD
}, {
ef('UICorner', {CornerRadius = UDim.new(1, 0)}),
ef('UIStroke', {Thickness = 2, ThemeTag = {Color = 'Element'}})
})
end
Ab.Visible = Ad ~= nil
if Ad then
Ab.BackgroundColor3 = Ad
end
end

function ah:SetVerified(aKS)
fF.SetVerifiedBadge(aG.TitleLabel, aKS, fG and 13 or 15)
end

if LU then
LY()
if oB and oB ~= '' then
ah:SetImage(oB)
end
if T.Status ~= nil then
ah:SetStatus(T.Status)
end
end

aG.LabelHolder.UIListLayout.Padding = UDim.new(0, fG and 3 or 4)
aG.TitleLabel.LayoutOrder = 1
aG.DescLabel.LayoutOrder = 2
local LZ = fF.CreateStatusBarsController(aG.LabelHolder, 3)
if typeof(T.Bars) == 'table' then
LZ:SetBars(T.Bars)
end

function ah:SetBars(aKT)
LZ:SetBars(aKT)
end

function ah:SetTitle(aKU)
aG:SetTitle(aKU)
end

function ah:OnChanged(agW)
ah.Changed = agW
tA:SafeCallback(agW, ah.Value, ah.Value)
end

function ah:SetContent(tE)
tE = tE == nil and '' or tostring(tE)
rawset(ah, 'Value', tE)
aG:SetDesc(tE)
aG.Frame.BackgroundTransparency = 0.88
aG.Border.Transparency = 0.48
if typeof(ah.Callback) == 'function' then
tA:SafeCallback(ah.Callback, ah.Value)
end
if typeof(ah.Changed) == 'function' then
tA:SafeCallback(ah.Changed, ah.Value)
end
end

function ah:SetValue(aKV)
ah:SetContent(aKV)
end

function ah:Destroy()
oD:Destroy()
if tB then
tA.Options[tB] = nil
end
end

ah:SetValue(ah.Value)
if tB then
tA.Options[tB] = ah
end
ah.Instance = aG
ah.BarsController = LZ
return setmetatable(ah, {
__newindex = function(aKW, agX, agY)
if agX == 'Value' then
task.spawn(ah.SetValue, ah, agY)
end
rawset(aKW, agX, agY)
end
})
end
return tz
end)()
end,




[20] = function()
local biB, aKX, Ma = g(20)
return (function(...)
local agZ, Mb = game:GetService'UserInputService', aKX.Parent.Parent
local lb, dt = Ma(Mb.Modules.Creator), Ma(Mb.Modules.Layout)
local du, aKY, tF = lb.New, Mb.Components, {}
tF.__index = tF
tF.__type = 'Slider'

function tF:New(aha, cO)
local lc = self.Library
assert(cO.Max, 'Slider - Missing maximum value.')
local J, Ae, jb = {
Value = nil,
Min = typeof(cO.Min) == 'number' and cO.Min or 0,
Max = cO.Max,
Rounding = typeof(cO.Rounding) == 'number' and cO.Rounding or 0,
Callback = typeof(cO.Callback) == 'function' and cO.Callback or function(biC, biD) end,
Changed = cO.Changed or function() end,
Type = 'Slider'
}, false, Ma(aKY.Element)(cO.Title or 'Slider', cO.Description, self.Container, false, {LabelRightReserve = dt.IsMobile and 136 or 212, Icon = cO.Icon})
J.SetTitle = jb.SetTitle
J.SetDesc = jb.SetDesc
local Af = dt.IsMobile and 18 or 14
local Mc = math.floor(Af / 2)
local Md = du('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, -Mc, 0.5, 0),
Size = UDim2.fromOffset(Af, Af),
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {du('UICorner', {CornerRadius = UDim.new(1, 0)})})
local Me, ahb, Ag = du('Frame', {
BackgroundTransparency = 1,
Position = UDim2.fromOffset(Mc, 0),
Size = UDim2.new(1, -Af, 1, 0)
}, {Md}), du('Frame', {Size = UDim2.new(0, 0, 1, 0), ThemeTag = {BackgroundColor3 = 'Accent'}}, {du('UICorner', {CornerRadius = UDim.new(1, 0)})}), du('TextBox', {
FontFace = Font.new'rbxasset://fonts/families/GothamSSm.json',
Text = 'Value',
ClearTextOnFocus = true,
TextSize = dt.IsMobile and 10 or 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Right,
BackgroundColor3 = Color3.fromRGB(255, 255, 255),
BackgroundTransparency = 1,
Size = UDim2.new(0, dt.IsMobile and 44 or 100, 0, dt.Card.TitleHeight),
Position = UDim2.new(0, dt.IsMobile and -10 or -6, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
ZIndex = 7,
ThemeTag = {TextColor3 = 'SubText'}
})
local Mf = du('TextButton', {
Name = 'TouchHitbox',
Text = '',
AutoButtonColor = false,
BackgroundTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, dt.IsMobile and 28 or 18, 0, dt.IsMobile and 44 or 28),
ZIndex = 6
})
du('Frame', {
Size = UDim2.new(1, 0, 0, dt.IsMobile and 6 or 4),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -dt.Card.TrailingInset, 0.5, 0),
BackgroundTransparency = 0.4,
Parent = jb.Frame,
ThemeTag = {BackgroundColor3 = 'SliderRail'}
}, {
du('UICorner', {CornerRadius = UDim.new(1, 0)}),
du('UISizeConstraint', {MaxSize = Vector2.new(dt.IsMobile and 88 or 150, math.huge)}),
Ag,
ahb,
Me,
Mf
})
local tG, Mg = nil, {}
local function aKZ()
for Ah in next, Mg do
if Ah and Ah.Parent then
Ah.ScrollingEnabled = true
end
Mg[Ah] = nil
end
end
local function Mh()
if Ae then
Ae = false
tG = nil
aKZ()
end
end
local function ahc(aLa)
local ahd = Me.AbsoluteSize.X
if ahd <= 0 then
return
end
local aLb = math.clamp((aLa - Me.AbsolutePosition.X) / ahd, 0, 1)
J:SetValue(J.Min + ((J.Max - J.Min) * aLb))
end
local function ahe(tH)
if J.Locked then
return
end
if tH.UserInputType == Enum.UserInputType.MouseButton1 or tH.UserInputType == Enum.UserInputType.Touch then
Ae = true
tG = tH
if tH.UserInputType == Enum.UserInputType.Touch then
local ld = jb.Frame and jb.Frame.Parent
while ld do
if ld:IsA('ScrollingFrame') and ld.ScrollingEnabled then
Mg[ld] = true
ld.ScrollingEnabled = false
end
ld = ld.Parent
end
end
ahc(tH.Position.X)
end
end
lb.AddSignal(Mf.InputBegan, ahe)
lb.AddSignal(Md.InputBegan, ahe)
lb.AddSignal(Mf.InputEnded, function(Mi)
if Mi == tG or Mi.UserInputType == Enum.UserInputType.MouseButton1 or Mi.UserInputType == Enum.UserInputType.Touch then
Mh()
end
end)
lb.AddSignal(agZ.InputEnded, function(Mj)
if Mj == tG or Mj.UserInputType == Enum.UserInputType.MouseButton1 or Mj.UserInputType == Enum.UserInputType.Touch then
Mh()
end
end)

function J:OnChanged(ahf)
J.Changed = ahf
lc:SafeCallback(ahf, J.Value, J.Value)
end

function J:SetValue(ahg)
local ahh = self.Value or ahg
rawset(self, 'Value', lc.Utilities:Round(math.clamp(ahg, J.Min, J.Max), J.Rounding))
Md.Position = UDim2.new((self.Value - J.Min) / (J.Max - J.Min), -Mc, 0.5, 0)
ahb.Size = UDim2.fromScale((self.Value - J.Min) / (J.Max - J.Min), 1)
Ag.Text = tostring(self.Value)
if typeof(J.Callback) == 'function' then
lc:SafeCallback(J.Callback, self.Value, ahh)
end
if typeof(J.Changed) == 'function' then
lc:SafeCallback(J.Changed, self.Value, ahh)
end
end
lb.AddSignal(agZ.InputChanged, function(Ai)
if Ae and (Ai == tG or Ai.UserInputType == Enum.UserInputType.MouseMovement or Ai.UserInputType == Enum.UserInputType.Touch) then
ahc(Ai.Position.X)
end
end)
lb.AddSignal(Ag.FocusLost, function()
J:SetValue(tonumber(Ag.Text) or J.Value)
end)

function J:Destroy()
Mh()
jb:Destroy()
lc.Options[aha] = nil
end

function J:Lock(biE)
if J.Locked then
return
end
J.Locked = true
if not J.LockOverlay then
local ahi = dt.IsMobile and 16 or 20
J.LockOverlay = du('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = jb.Frame
}, {du('UICorner', {CornerRadius = UDim.new(0, dt.Card.Radius)})})
J.LockIcon = du('ImageLabel', {
Size = UDim2.fromOffset(ahi, ahi),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = J.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
lc.Utilities.Icons:SetIcon(J.LockIcon, 'lock')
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
J:SetValue(typeof(cO.Default) == 'number' and cO.Default or J.Min)
lc.Options[aha] = J
J.Instance = jb
return setmetatable(J, {
__newindex = function(aLc, ahj, ahk)
if ahj == 'Value' then
task.spawn(J.SetValue, J, ahk)
end
rawset(aLc, ahj, ahk)
end
})
end
return tF
end)()
end,




[21] = function()
local biF, aLd, Mk = g(21)
return (function(...)
local Aj, jc, Ml = game:GetService'TweenService', game:GetService'UserInputService', aLd.Parent.Parent
local le, bs = Mk(Ml.Modules.Creator), Mk(Ml.Modules.Layout)
local bS, aLe, tI = le.New, Ml.Components, {}
tI.__index = tI
tI.__type = 'Toggle'

function tI:New(ahl, lf)
local cd = self.Library
assert(lf.Title, 'Toggle - Missing Title')
local D, ha = {
Value = lf.Default or lf.Value or false,
Callback = lf.Callback or function(biG) end,
Type = 'Toggle',
ParticleToken = 0
}, Mk(aLe.Element)(lf.Title, lf.Description, self.Container, true, {LabelRightReserve = bs.Card.ToggleLabelRightReserve, Icon = lf.Icon})
D.SetTitle = ha.SetTitle
D.SetDesc = ha.SetDesc
local aLf, ahm = bs.IsMobile and 30 or 36, bs.IsMobile and 16 or 18
local ahn, aLg = bs.IsMobile and 12 or 14, bs.IsMobile and 16 or 19
local Ak, aho, ahp = (bS('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Size = UDim2.fromOffset(ahn, ahn),
Position = UDim2.new(0, 2, 0.5, 0),
BackgroundTransparency = 0.35,
BorderSizePixel = 0,
ThemeTag = {BackgroundColor3 = 'ToggleSlider'}
}, {bS('UICorner', {CornerRadius = UDim.new(1, 0)})})), bS('UIStroke', {Transparency = 0.5, ThemeTag = {Color = 'ToggleSlider'}}), (bS('Frame', {
Size = UDim2.new(1, -(bs.Card.ParticleInset * 2), 1, -(bs.Card.ParticleInset * 2)),
Position = UDim2.fromOffset(bs.Card.ParticleInset, bs.Card.ParticleInset),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 0,
Parent = ha.Frame
}, {bS('UICorner', {CornerRadius = UDim.new(0, bs.Card.Radius - 2)})}))
local ahq, Al = (bS('Frame', {
Size = UDim2.fromOffset(aLf, ahm),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -bs.Card.TrailingInset, 0.5, 0),
Parent = ha.Frame,
BackgroundTransparency = 1,
ThemeTag = {BackgroundColor3 = 'Accent'}
}, {bS('UICorner', {CornerRadius = UDim.new(0, math.floor(ahm / 2))}), aho, Ak})), {}

local function aLh(aLi, aLj)
for _, aLk in next, Al do
Aj:Create(aLk, TweenInfo.new(aLj, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = aLi}):Play()
end
end

local function aLl(hb, ahr)
task.spawn(function()
while D.ParticleToken == ahr and D.Value and hb.Parent do
local ahs = ahp.AbsoluteSize
local aht, ahu = math.max(18, math.floor(ahs.X) - 10), math.max(18, math.floor(ahs.Y) - 10)
local ahv = math.random(8, aht)
local aLm, ahw = math.clamp(ahv + math.random(18, 34), 8, aht), math.random(8, ahu)
local aLn, aLo, Mm = math.clamp(ahw + math.random(-6, 6), 8, ahu), math.random(45, 68) / 100, math.random(18, 30) / 10
hb.Visible = true
hb.Position = UDim2.fromOffset(ahv, ahw)
hb.BackgroundTransparency = 1
Aj:Create(hb, TweenInfo.new(Mm, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(aLm, aLn), BackgroundTransparency = aLo}):Play()
task.wait(Mm * 0.6)
if D.ParticleToken ~= ahr or not D.Value or not hb.Parent then
break
end
Aj:Create(hb, TweenInfo.new(Mm * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
task.wait(math.random(10, 24) / 100)
end
if hb.Parent then
hb.BackgroundTransparency = 1
end
end)
end
for aLp = 1, 6 do
local ahx = math.random(1, 2) + (aLp % 3 == 0 and 1 or 0)
local aLq = (bS('Frame', {
Size = UDim2.fromOffset(ahx, ahx),
Position = UDim2.fromOffset(math.random(8, 36), math.random(8, 24)),
BackgroundColor3 = Color3.fromRGB(234, 247, 255),
BackgroundTransparency = 1,
Visible = true,
Parent = ahp,
ZIndex = 0
}, {bS('UICorner', {CornerRadius = UDim.new(1, 0)})}))
Al[#Al + 1] = aLq
end

local function aLr(aLs)
D.ParticleToken += 1
local aLt = D.ParticleToken
if not aLs then
aLh(1, 0.15)
return
end
for _, aLu in next, Al do
aLl(aLu, aLt)
end
end

function D:OnChanged(ahy)
D.Changed = ahy
cd:SafeCallback(ahy, D.Value, D.Value)
end

function D:SetValue(Mn)
Mn = not not Mn
rawset(D, 'Value', Mn)
le.OverrideTag(aho, {Color = D.Value and 'Accent' or 'ToggleSlider'})
le.OverrideTag(Ak, {BackgroundColor3 = D.Value and 'ToggleToggled' or 'ToggleSlider'})
Ak:TweenPosition(UDim2.new(0, D.Value and aLg or 2, 0.5, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quint, 0.25, true)
Aj:Create(ahq, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundTransparency = D.Value and 0.08 or 1}):Play()
Ak.BackgroundTransparency = D.Value and 0 or 0.35
aLr(D.Value)
if typeof(D.Callback) == 'function' then
cd:SafeCallback(D.Callback, D.Value)
end
if typeof(D.Changed) == 'function' then
cd:SafeCallback(D.Changed, D.Value)
end
end

function D:Destroy()
D.ParticleToken += 1
ha:Destroy()
cd.Options[ahl] = nil
end

function D:Lock(biH)
if D.Locked then
return
end
D.Locked = true
if not D.LockOverlay then
local ahz = bs.IsMobile and 16 or 20
D.LockOverlay = bS('Frame', {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.6,
ZIndex = 10,
Parent = ha.Frame
}, {bS('UICorner', {CornerRadius = UDim.new(0, bs.Card.Radius)})})
D.LockIcon = bS('ImageLabel', {
Size = UDim2.fromOffset(ahz, ahz),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Parent = D.LockOverlay,
ZIndex = 11,
ThemeTag = {ImageColor3 = 'Text'}
})
cd.Utilities.Icons:SetIcon(D.LockIcon, 'lock')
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
le.AddSignal(ha.Frame.MouseButton1Click, function()
if D.Locked then
return
end
D:SetValue(not D.Value)
end)
D.Keybind = setmetatable({}, {
__call = function(biI, ahA, ahB, tJ)
local bi, Mo = {
Value = tJ.Default or tJ.Value or Enum.KeyCode.Unknown,
Toggled = false,
Mode = tJ.Mode or 'Toggle',
Type = 'Keybind',
Callback = tJ.Callback or function(biJ) end,
ChangedCallback = tJ.ChangedCallback or function(biK) end,
Instance = nil
}, false
local Mp = bS('TextLabel', {
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
Text = cd.Utilities:Prettify(bi.Value),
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
local ahC = bs.IsMobile and 6 or 8
local jd = bS('TextButton', {
Size = UDim2.fromOffset(0, bs.Card.ControlHeight),
Position = UDim2.new(1, -bs.Card.TrailingInset, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundTransparency = 0.9,
Parent = ha.Frame,
AutomaticSize = Enum.AutomaticSize.X,
ThemeTag = {BackgroundColor3 = 'Keybind'}
}, {
bS('UICorner', {CornerRadius = UDim.new(0, bs.Card.ControlCornerRadius)}),
bS('UIPadding', {PaddingLeft = UDim.new(0, ahC), PaddingRight = UDim.new(0, ahC)}),
bS('UIStroke', {
Transparency = 0.5,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
ThemeTag = {Color = 'InElementBorder'}
}),
Mp
})
bi.Instance = setmetatable({CreatedAt = tick()}, {
__index = function(ahD, Mq)
if rawget(ahD, Mq) then
return rawget(ahD, Mq)
else
return jd[Mq]
end
end
})

local function aLv()
ahq.Position = UDim2.new(1, jd.Position.X.Offset - jd.AbsoluteSize.X - bs.Card.ControlGap, 0.5, 0)
end

function bi:GetState()
if jc:GetFocusedTextBox() and self.Mode ~= 'Always' then
return false
end
if self.Mode == 'Always' then
return true
elseif self.Mode == 'Hold' then
if self.Value == 'None' then
return false
end
local Am = self.Value
if Am == 'LeftMousebutton' or Am == 'RightMousebutton' then
return Am == 'LeftMousebutton' and jc:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or Am == 'RightMousebutton' and jc:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
else
return jc:IsKeyDown(Enum.KeyCode[self.Value])
end
else
return self.Toggled
end
end

function bi:SetValue(Mr, Ms)
Mr = Mr or self.Value
Ms = Ms or self.Mode
self.Value = Mr
self.Mode = Ms
Mp.Text = cd.Utilities:Prettify(self.Value)
end

function bi:OnClick(aLw)
self.Clicked = aLw
end

function bi:OnChanged(ahE)
self.Changed = ahE
cd:SafeCallback(ahE, self.Value, self.Value)
end

function bi:DoClick()
D:SetValue(not D.Value)
if typeof(self.Callback) == 'function' then
cd:SafeCallback(self.Callback, self.Value)
end
if typeof(self.Clicked) == 'function' then
cd:SafeCallback(self.Clicked, self.Value)
end
end

function bi:Destroy()
jd.Size = UDim2.new()
jd.Position = UDim2.new()
jd:Destroy()
cd.Options[ahB] = nil
end
le.AddSignal(jd.InputBegan, function(ahF)
if ahF.UserInputType == Enum.UserInputType.MouseButton1 or ahF.UserInputType == Enum.UserInputType.Touch then
Mo = true
Mp.Text = '...'
wait(0.2)
jc.InputBegan:Once(function(An)
local lg
if An.UserInputType == Enum.UserInputType.Keyboard then
lg = An.KeyCode.Name
elseif An.UserInputType == Enum.UserInputType.MouseButton1 then
lg = 'LeftMousebutton'
elseif An.UserInputType == Enum.UserInputType.MouseButton2 then
lg = 'RightMousebutton'
end
jc.InputEnded:Once(function(lh)
if (lh.KeyCode.Name == lg or lg == 'LeftMousebutton' and lh.UserInputType == Enum.UserInputType.MouseButton1 or lg == 'RightMousebutton' and lh.UserInputType == Enum.UserInputType.MouseButton2) and not cd.Unloaded then
Mo = false
bi:SetValue(lg)
cd:SafeCallback(ahA.ChangedCallback, lh.KeyCode or lh.UserInputType)
cd:SafeCallback(ahA.Changed, lh.KeyCode or lh.UserInputType)
end
end)
end)
end
end)
le.AddSignal(jc.InputBegan, function(tK)
if not Mo and not jc:GetFocusedTextBox() then
if bi.Mode == 'Toggle' then
local oE = bi.Value
if oE == 'LeftMousebutton' or oE == 'RightMousebutton' then
if oE == 'LeftMousebutton' and tK.UserInputType == Enum.UserInputType.MouseButton1 or oE == 'RightMousebutton' and tK.UserInputType == Enum.UserInputType.MouseButton2 then
bi.Toggled = not bi.Toggled
bi:DoClick()
end
elseif tK.UserInputType == Enum.UserInputType.Keyboard then
if tK.KeyCode.Name == oE or tK.KeyCode == oE then
bi.Toggled = not bi.Toggled
bi:DoClick()
end
end
end
end
end)
le.AddSignal(jd:GetPropertyChangedSignal'AbsoluteSize', aLv)
cd.Options[ahB] = bi
D.Keybind = bi
return setmetatable(D.Keybind, {
__newindex = function(aLx, ahG, ahH)
if ahG == 'Value' then
task.spawn(bi.SetValue, bi, ahH)
end
rawset(aLx, ahG, ahH)
end
})
end
})
D:SetValue(D.Value)
cd.Options[ahl] = D
D.Instance = ha
return setmetatable(D, {
__newindex = function(aLy, ahI, ahJ)
if ahI == 'Value' then
task.spawn(D.SetValue, D, ahJ)
end
rawset(aLy, ahI, ahJ)
end
})
end
return tI
end)()
end,




[23] = function()
local biL, Mt, Mu = g(23)
return (function(...)
local Ao = {
AcrylicBlur = Mu(Mt.AcrylicBlur),
CreateAcrylic = Mu(Mt.CreateAcrylic),
AcrylicPaint = Mu(Mt.AcrylicPaint)
}

function Ao.init()
if getgenv().AcrylicController then
return
end
local tL = Instance.new'DepthOfFieldEffect'
tL.FarIntensity = 0
tL.InFocusRadius = 0.1
tL.NearIntensity = 1
local Mv = {}
getgenv().AcrylicController = {ActiveModels = {}}
getgenv().AcrylicController.Enable = function()
for _, aLz in next, Mv do
aLz.Enabled = false
end
tL.Parent = game:GetService'Lighting'
end
getgenv().AcrylicController.Disable = function()
for _, ahK in next, Mv do
ahK.Enabled = ahK.enabled
end
tL.Parent = nil
end
getgenv().AcrylicController.Update = function()
local Mw = 0
for _, aLA in next, getgenv().AcrylicController.ActiveModels do
if aLA then
Mw = Mw + 1
end
end
if Mw > 0 then
getgenv().AcrylicController.Enable()
else
getgenv().AcrylicController.Disable()
end
end

local function aLB()
local function ahL(Mx)
if Mx:IsA'DepthOfFieldEffect' then
Mv[Mx] = {enabled = Mx.Enabled}
end
end
for _, aLC in next, game:GetService'Lighting':GetChildren() do
ahL(aLC)
end
if game:GetService'Workspace'.CurrentCamera then
for _, aLD in next, game:GetService'Workspace'.CurrentCamera:GetChildren() do
ahL(aLD)
end
end
end
aLB()
getgenv().AcrylicController.Enable()
Ao.Enable = getgenv().AcrylicController.Enable
Ao.Disable = getgenv().AcrylicController.Disable
end
return Ao
end)()
end,




[24] = function()
local biM, My, Mz = g(24)
return (function(...)
local aLE = My.Parent.Parent.Parent
local Ap, aLF, MA, aLG = Mz(aLE.Modules.Creator), Mz(My.Parent.CreateAcrylic), unpack(Mz(My.Parent.Utils))
local ahM = Instance.new('Folder', game:GetService'Workspace'.CurrentCamera)

local function aLH(tM)
local li = {}
tM = tM or 0.001
local oF, oG = {topLeft = Vector2.new(), topRight = Vector2.new(), bottomRight = Vector2.new()}, aLF()
local ahN = oG:FindFirstChildWhichIsA'SpecialMesh'
oG.Parent = ahM

local function aLI(ahO, MB)
oF.topLeft = MB
oF.topRight = MB + Vector2.new(ahO.X, 0)
oF.bottomRight = MB + ahO
end

local function tN()
local ahP = game:GetService'Workspace'.CurrentCamera
local MC, aLJ, aLK, aLL = (ahP and {(ahP.CFrame)} or {(CFrame.identity)})[1], oF.topLeft, oF.topRight, oF.bottomRight
local ahQ, ahR, ahS = MA(aLJ, tM), MA(aLK, tM), MA(aLL, tM)
local aLM, aLN = (ahR - ahQ).Magnitude, (ahR - ahS).Magnitude
oG.CFrame = CFrame.fromMatrix((ahQ + ahS) / 2, MC.XVector, MC.YVector, MC.ZVector)
if ahN then
ahN.Scale = Vector3.new(aLM, aLN, 0)
end
end

local function aLO(ahT)
local Aq = aLG()
local aLP, aLQ = ahT.AbsoluteSize - Vector2.new(Aq, Aq), ahT.AbsolutePosition + Vector2.new(Aq / 2, Aq / 2)
aLI(aLP, aLQ)
task.spawn(tN)
end

local function aLR()
local Ar = game:GetService'Workspace'.CurrentCamera
if not Ar then
return
end
li[#li + 1] = Ar:GetPropertyChangedSignal'CFrame':Connect(tN)
li[#li + 1] = Ar:GetPropertyChangedSignal'ViewportSize':Connect(tN)
li[#li + 1] = Ar:GetPropertyChangedSignal'FieldOfView':Connect(tN)
task.spawn(tN)
end
oG.Destroying:Connect(function()
for _, aLS in li do
pcall(function()
aLS:Disconnect()
end)
end
local MD = getgenv().AcrylicController
if MD then
MD.ActiveModels[oG] = nil
MD.Update()
end
end)
aLR()
return aLO, oG
end
return function(aLT)
local oH, ahU, As = {}, aLH(aLT)
local tO = Ap.New('Frame', {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)})
Ap.AddSignal(tO:GetPropertyChangedSignal'AbsolutePosition', function()
ahU(tO)
end)
Ap.AddSignal(tO:GetPropertyChangedSignal'AbsoluteSize', function()
ahU(tO)
end)
oH.AddParent = function(ahV)
Ap.AddSignal(ahV:GetPropertyChangedSignal'Visible', function()
oH.SetVisibility(ahV.Visible)
end)
end
oH.SetVisibility = function(ME)
As.Transparency = ME and 0.98 or 1
As.Parent = ME and ahM or nil
local MF = getgenv().AcrylicController
if MF then
MF.ActiveModels[As] = ME or nil
MF.Update()
end
end
oH.Frame = tO
oH.Model = As
return oH
end
end)()
end,




[25] = function()
local biN, ahW, MG = g(25)
return (function(...)
local ahX = ahW.Parent.Parent.Parent
local At, aLU = MG(ahX.Modules.Creator), MG(ahW.Parent.AcrylicBlur)
local aW = At.New
local aLV = game:GetService('RunService')
return function(biO)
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

local hc = 'none'
local hd = Enum.ScaleType.Crop
local dv = nil
local Au = false
local je = nil
local tP = 1
local oI = 0
local Av = nil

local function aLW()
if je then
je:Disconnect()
je = nil
end
tP = 1
oI = 0
end

local function Aw()
if hc ~= 'video' or not l.BackgroundClip or not l.BackgroundClip.Parent then
return
end
local ahY = l.BackgroundClip.AbsoluteSize
local ahZ, aia = math.max(1, ahY.X), math.max(1, ahY.Y)
if hd == Enum.ScaleType.Stretch or hd == Enum.ScaleType.Tile then
l.CustomVideo.Size = UDim2.fromScale(1, 1)
return
end
local oJ = l.CustomVideo.Resolution
local MH = (oJ and oJ.X > 0) and oJ.X or 16
local MI = (oJ and oJ.Y > 0) and oJ.Y or 9
local aib = (hd == Enum.ScaleType.Fit) and math.min(ahZ / MH, aia / MI) or math.max(ahZ / MH, aia / MI)
l.CustomVideo.Size = UDim2.fromOffset(math.ceil(MH * aib + 1), math.ceil(MI * aib + 1))
end

local function aic()
if hc ~= 'atlas' or typeof(dv) ~= 'table' or not l.BackgroundClip.Parent then
return
end
local MJ, MK = dv.cellW or 1, dv.cellH or 1
local aid = l.BackgroundClip.AbsoluteSize
local aie, aif = math.max(1, aid.X), math.max(1, aid.Y)
if hd == Enum.ScaleType.Stretch or hd == Enum.ScaleType.Tile then
l.CustomBackground.Size = UDim2.fromScale(1, 1)
else
local aig = (hd == Enum.ScaleType.Fit) and math.min(aie / MJ, aif / MK) or math.max(aie / MJ, aif / MK)
l.CustomBackground.Size = UDim2.fromOffset(math.ceil(MJ * aig + 1), math.ceil(MK * aig + 1))
end
l.CustomBackground.ScaleType = Enum.ScaleType.Stretch
end

At.AddSignal(l.BackgroundClip:GetPropertyChangedSignal('AbsoluteSize'), function()
Aw()
aic()
end)
At.AddSignal(l.CustomVideo:GetPropertyChangedSignal('Resolution'), Aw)
pcall(function()
if l.CustomVideo.Loaded then
At.AddSignal(l.CustomVideo.Loaded, function()
Aw()
syncPlaybackState()
end)
end
end)

local function ML()
if hc == 'video' then
l.CustomVideo.Playing = not Au
elseif hc == 'atlas' and typeof(dv) == 'table' then
if Au then
if je then
je:Disconnect()
je = nil
end
elseif not je then
local aih = math.max(1, dv.cols or 1)
local aii = dv.cellW or 1
local aij = dv.cellH or 1
local aLX = math.max(1, dv.count or 1)
local aLY = dv.delays or {}
l.CustomBackground.ImageRectSize = Vector2.new(aii, aij)
je = aLV.Heartbeat:Connect(function(aLZ)
if Au or hc ~= 'atlas' or not l.CustomBackground.Parent then
return
end
oI = oI + math.min(aLZ, 0.05)
local aik = tonumber(aLY[tP]) or 0.08
if oI >= aik then
oI = oI - aik
tP = (tP % aLX) + 1
local ail = tP - 1
local aMa = ail % aih
local aMb = math.floor(ail / aih)
l.CustomBackground.ImageRectOffset = Vector2.new(aMa * aii, aMb * aij)
end
end)
end
end
end

function l.SetPaused(aMc)
Au = aMc == true
ML()
end

function l.SetBackground(oK, aim, ain)
if aim then
hd = aim
end
local MM = typeof(ain) == 'number' and math.clamp(ain, 0, 1) or l.CustomBackground.ImageTransparency
local lj = typeof(oK) == 'table' and oK or {kind = (typeof(oK) == 'string' and oK ~= '') and 'image' or 'none', uri = typeof(oK) == 'string' and oK or ''}
local oL = lj.uri or ''
local MN = (oL ~= '' and lj.kind) or 'none'

if Av then
Av:Disconnect()
Av = nil
end
aLW()

if MN == 'video' then
hc = 'video'
dv = lj
l.CustomBackground.Visible = false
l.CustomBackground.Image = ''
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.VideoCanvas.GroupTransparency = MM
l.VideoCanvas.Visible = true
if l.CustomVideo.Video ~= oL then
l.CustomVideo.Video = oL
end
Aw()
Av = l.CustomVideo:GetPropertyChangedSignal('TimeLength'):Connect(function()
local aio = l.CustomVideo.TimeLength
if typeof(aio) == 'number' and aio > 30.5 then
l.SetBackground('', Enum.ScaleType.Crop, 0)
if typeof(l.OnVideoTooLong) == 'function' then
task.defer(l.OnVideoTooLong)
end
end
end)
ML()
elseif MN == 'atlas' then
hc = 'atlas'
dv = lj
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Image = oL
l.CustomBackground.ImageTransparency = MM
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.new(lj.cellW or 1, lj.cellH or 1)
l.CustomBackground.Visible = true
aic()
ML()
elseif MN == 'image' and oL ~= '' then
hc = 'image'
dv = lj
l.VideoCanvas.Visible = false
l.CustomVideo.Playing = false
l.CustomVideo.Video = ''
l.CustomBackground.Size = UDim2.fromScale(1, 1)
l.CustomBackground.ImageRectOffset = Vector2.zero
l.CustomBackground.ImageRectSize = Vector2.zero
l.CustomBackground.ScaleType = hd
if hd == Enum.ScaleType.Tile then
l.CustomBackground.TileSize = UDim2.fromOffset(128, 128)
end
l.CustomBackground.ImageTransparency = MM
l.CustomBackground.Image = oL
l.CustomBackground.Visible = true
else
hc = 'none'
dv = nil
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

function l.SetOverlayAlpha(aip)
if typeof(aip) == 'number' then
local MO = math.clamp(aip, 0.05, 1)
l.Frame.Background.BackgroundTransparency = MO
l.GradientFrame.BackgroundTransparency = math.clamp(MO + 0.12, 0.25, 1)
local aiq = MO < 0.90
if l.NoiseLabel then
l.NoiseLabel.Visible = aiq
end
if l.FineNoiseLabel then
l.FineNoiseLabel.Visible = aiq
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
local tQ
if MG(ahX).UseAcrylic then
tQ = aLU()
tQ.Frame.Parent = l.Frame
l.Model = tQ.Model
l.AddParent = tQ.AddParent
l.SetVisibility = tQ.SetVisibility
end
return l
end
end)()
end,




[26] = function()
local biP, aMd, aMe = g(26)
return (function(...)
local aMf = aMd.Parent.Parent.Parent
local air = aMe(aMf.Modules.Creator)

local function aMg()
local aMh = air.New('Part', {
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
air.New('SpecialMesh', {MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -1E-6)})
})
return aMh
end
return aMg
end)()
end,




[27] = function()
g(27)
return (function(...)
local function aMi(aMj, ais, aMk, ait, aMl)
return (aMj - ais) * (aMl - ait) / (aMk - ais) + ait
end

local function aMm(aiu, aMn)
local aiv = game:GetService'Workspace'.CurrentCamera:ScreenPointToRay(aiu.X, aiu.Y)
return aiv.Origin + aiv.Direction * aMn
end

local function aMo()
local aMp = game:GetService'Workspace'.CurrentCamera.ViewportSize.Y
return aMi(aMp, 0, 2560, 8, 56)
end
return {aMm, aMo}
end)()
end,




[28] = function()
local biQ, aMq, he = g(28)
return (function(...)
local hf = aMq.Parent.Parent
local aMr, aMs, am, Ax, aMt = game:GetService'LocalizationService', game:GetService'Players', game:GetService'HttpService', game:GetService'TweenService', game:GetService'RunService'
local aiw, Ay, biR, MP, tR = he(hf.Themes), he(hf.Packages.Flipper), he(hf.Packages.Ripple), he(hf.Packages.Signal), he(hf.Modules.Media)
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
Changed = MP.new()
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
FontChanged = MP.new(),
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
Theme = {Updating = false, Updated = MP.new(), AnimationId = 0, ActiveTweens = {}}
}

local function aMu(aMv, MQ)
if typeof(MQ) == 'table' and MQ.ThemeTag then
b.AddThemeObject(aMv, MQ.ThemeTag)
end
end

function b.AddSignal(aMw, aMx)
b.Signals[#b.Signals + 1] = aMw:Connect(aMx)
end

function b.Disconnect()
for aMy = #b.Signals, 1, -1 do
local aix = table.remove(b.Signals, aMy)
if aix then
aix:Disconnect()
end
end
end

function b.GetThemeProperty(MR)
local MS = aiw[he(hf).Theme]
if MS and MS[MR] ~= nil then
return MS[MR]
end
return aiw['Dark'][MR]
end

local function aiy(aiz)
if typeof(aiz) ~= 'Instance' then
return false
end
local hg = aiz
while hg do
if hg:IsA('GuiObject') then
if not hg.Visible then
return false
end
elseif hg:IsA('ScreenGui') or hg:IsA('SurfaceGui') or hg:IsA('BillboardGui') then
return hg.Enabled
end
hg = hg.Parent
end
return true
end

local function aMz(tS, lk, aMA, aMB)
local tT = tS.Color
if typeof(tT) ~= 'ColorSequence' or typeof(lk) ~= 'ColorSequence' or #tT.Keypoints < 2 or #lk.Keypoints < 2 then
tS.Color = lk
return
end
local aMC, aMD = tT.Keypoints[1].Value, tT.Keypoints[#tT.Keypoints].Value
local aME, aMF = lk.Keypoints[1].Value, lk.Keypoints[#lk.Keypoints].Value
local aiA = 0
local tU
tU = aMt.RenderStepped:Connect(function(aMG)
if b.Theme.AnimationId ~= aMB or not tS.Parent then
if tU then
tU:Disconnect()
end
return
end
aiA += aMG
local aiB = math.clamp(aiA / aMA, 0, 1)
local aiC = Ax:GetValue(aiB, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
tS.Color = ColorSequence.new(aMC:Lerp(aME, aiC), aMD:Lerp(aMF, aiC))
if aiB >= 1 then
tS.Color = lk
if tU then
tU:Disconnect()
end
end
end)
end

function b.UpdateTheme(Az, MT)
if typeof(Az) == 'Instance' and b.Registry[Az] then
for aMH, aMI in next, b.Registry[Az].Properties do
local aiD = b.GetThemeProperty(aMI)
if aiD ~= nil then
Az[aMH] = aiD
end
end
return
end
b.Theme.AnimationId = (b.Theme.AnimationId or 0) + 1
local aMJ = b.Theme.AnimationId
for aiE = #b.Theme.ActiveTweens, 1, -1 do
local aiF = b.Theme.ActiveTweens[aiE]
b.Theme.ActiveTweens[aiE] = nil
pcall(aiF.Cancel, aiF)
end

local aiG = b.GetThemeProperty'ElementTransparency'
for aiH = #b.TransparencyMotors, 1, -1 do
local oM = b.TransparencyMotors[aiH]
local AA = b.MotorOwners and b.MotorOwners[oM]
if AA ~= nil and not AA.Parent then
table.remove(b.TransparencyMotors, aiH)
pcall(oM.stop, oM)
elseif not MT or (AA ~= nil and not aiy(AA)) then
oM:setGoal(Ay.Instant.new(aiG))
oM:step(0)
else
oM:setGoal(Ay.Spring.new(aiG, {frequency = 14, dampingRatio = 1}))
end
end

local aiI = 0.16
local aMK = MT and TweenInfo.new(aiI, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or nil

for AB, MU in next, b.Registry do
if AB and AB.Parent then
local ll = MU.Object
local aML = MT == true and aiy(ll)
if not aML then
for aMM, aMN in next, MU.Properties do
local aiJ = b.GetThemeProperty(aMN)
if aiJ ~= nil then
pcall(function()
ll[aMM] = aiJ
end)
end
end
else
local aiK = b.MotorProperties and b.MotorProperties[ll]
local aiL = {}
local aiM = false
for MV, aMO in next, MU.Properties do
local tV = b.GetThemeProperty(aMO)
if tV ~= nil then
if aiK and aiK[MV] then

else
local MW = typeof(tV)
if MW == 'Color3' or MW == 'number' then
aiL[MV] = tV
aiM = true
elseif MW == 'ColorSequence' and ll:IsA('UIGradient') then
aMz(ll, tV, aiI, aMJ)
else
pcall(function()
ll[MV] = tV
end)
end
end
end
end
if aiM then
local aMP, MX = pcall(Ax.Create, Ax, ll, aMK, aiL)
if aMP and MX then
b.Theme.ActiveTweens[#b.Theme.ActiveTweens + 1] = MX
MX:Play()
end
end
end
else
b.Registry[AB] = nil
if b.MotorProperties then
b.MotorProperties[AB] = nil
end
end
end
b.Theme.Updating = false
b.Theme.Updated:Fire()
end

function b.AddThemeObject(AC, aMQ)
b.ThemeSeq += 1
local aMR = {Object = AC, Properties = aMQ, Idx = b.ThemeSeq}
b.Registry[AC] = aMR
b.UpdateTheme(AC)
return AC
end

function b.OverrideTag(AD, aiN)
if not b.Registry[AD] then
return b.AddThemeObject(AD, aiN)
end
b.Registry[AD].Properties = aiN
b.UpdateTheme(AD)
end

local function aiO(tW, aiP, AE)
if typeof(tW) ~= 'Instance' or tW:GetAttribute('IgnoreFontFamily') then
return
end
local AF = aiP and aiP.face
if not AF then
return
end
if not AE or AE == 'Default' or not b.FontPresets[AE] then
pcall(function()
tW.FontFace = AF
end)
return
end
local aiQ = Font.fromEnum(b.FontPresets[AE].Enum)
local aMS = pcall(function()
tW.FontFace = Font.new(aiQ.Family, AF.Weight, AF.Style)
end)
if not aMS then
pcall(function()
tW.FontFace = aiQ
end)
end
end

local function aMT(eS)
if typeof(eS) ~= 'Instance' or eS:GetAttribute('IgnoreFontFamily') then
return
end
if not (eS:IsA('TextLabel') or eS:IsA('TextButton') or eS:IsA('TextBox')) then
return
end
if not b.FontObjects[eS] then
local aMU, aiR = pcall(function()
return eS.FontFace
end)
if aMU and aiR then
b.FontObjects[eS] = {face = aiR}
end
end
if b.FontFamily ~= 'Default' and b.FontObjects[eS] then
aiO(eS, b.FontObjects[eS], b.FontFamily)
end
end

function b.New(tX, tY, aMV)
local lm = Instance.new(tX)
for aiS, aMW in next, b.DefaultProperties[tX] or {} do

if aiS ~= 'Font' or not (tY and (tY.Font ~= nil or tY.FontFace ~= nil)) then
lm[aiS] = aMW
end
end
for MY, aiT in next, tY or {} do
if MY == 'IgnoreFontFamily' then
lm:SetAttribute('IgnoreFontFamily', aiT and true or nil)
elseif MY ~= 'ThemeTag' then
lm[MY] = aiT
end
end
for _, aMX in next, aMV or {} do
aMX.Parent = lm
end
aMu(lm, tY)
if tX == 'TextLabel' or tX == 'TextButton' or tX == 'TextBox' then
aMT(lm)
end
return lm
end

local function aiU(aMY, oN)
local aMZ = (b.FontDelta or 0) * (oN.deltaScale or 1)
local aiV = math.clamp(math.floor(oN.base + aMZ + 0.5), oN.minCap or 9, oN.maxCap or 26)
pcall(function()
aMY.TextSize = aiV
end)
if oN.onResize then
pcall(oN.onResize, aiV)
end
end

function b.BindFont(tZ, aNa, ln)
if typeof(tZ) ~= 'Instance' then
return tZ
end
ln = typeof(ln) == 'table' and ln or {}
local aiW = {
base = tonumber(aNa) or 13,
minCap = ln.minCap,
maxCap = ln.maxCap,
deltaScale = ln.deltaScale,
onResize = ln.onResize
}
b.FontBindings[tZ] = aiW
aiU(tZ, aiW)
return tZ
end

function b.SetFontSize(aNb, aNc)
local ua = math.clamp(math.floor((tonumber(aNb) or 14) + 0.5), 14, 20)
b.FontSize = ua
b.FontDelta = ua - 14
for aiX, aNd in next, b.FontBindings do
if typeof(aiX) == 'Instance' then
aiU(aiX, aNd)
end
end
b.FontChanged:Fire(ua, b.FontFamily)
if not aNc then
b.SaveSettings({MenuFontSize = ua})
end
return ua
end

function b.SetFontFamily(MZ, aNe)
local ub = (typeof(MZ) == 'string' and b.FontPresets[MZ]) and MZ or 'Default'
b.FontFamily = ub
for aiY, aNf in next, b.FontObjects do
if typeof(aiY) == 'Instance' then
aiO(aiY, aNf, ub)
end
end
b.FontChanged:Fire(b.FontSize, ub)
if not aNe then
b.SaveSettings({MenuFontFamily = ub})
end
return ub
end

function b.SpringMotor(aNg, uc, Na, Nb, Nc)
Nb = Nb or false
Nc = Nc or false
local oO = Ay.SingleMotor.new(aNg)
oO:onStep(function(aNh)
uc[Na] = aNh
end)
if Nc then
b.TransparencyMotors[#b.TransparencyMotors + 1] = oO
b.MotorOwners[oO] = uc
end
if typeof(uc) == 'Instance' then
local AG = b.MotorProperties[uc]
if not AG then
AG = {}
b.MotorProperties[uc] = AG
end
AG[Na] = oO
end

local function aNi(aNj, Nd)
Nd = Nd or false
if not Nb then
if not Nd then
if Na == 'BackgroundTransparency' and he(hf).DialogOpen then
return
end
end
end
oO:setGoal(Ay.Spring.new(aNj, {frequency = 8}))
end
return oO, aNi
end

function b.NormalizeLocale(aiZ)
if typeof(aiZ) ~= 'string' then
return 'vi'
end
local Ne = aiZ:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
if Ne == '' or Ne == 'auto' then
return b.Locale.DetectedLang or 'vi'
end
local aja = Ne:match('^([a-z]+)')
if aja == 'vi' or aja == 'vn' then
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
local jf
local Nf = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local function Ng(Nh)
if typeof(Nh) ~= 'string' or Nh == '' then
return nil
end
local aNk, AH = pcall(am.JSONDecode, am, Nh)
if aNk and typeof(AH) == 'table' and typeof(AH.country) == 'string' and AH.country ~= '' then
return AH.country:upper()
end
return nil
end
if typeof(Nf) == 'function' then
local aNl, ajb = pcall(Nf, {
Url = 'https://api.country.is',
Method = 'POST',
Headers = {['Content-Type'] = 'application/json'},
Body = '{}'
})
if aNl and typeof(ajb) == 'table' then
jf = Ng(ajb.Body)
end
if not jf then
local aNm, ajc = pcall(Nf, {
Url = 'https://api.country.is',
Method = 'GET'
})
if aNm and typeof(ajc) == 'table' then
jf = Ng(ajc.Body)
end
end
end
if not jf then
local aNn, aNo = pcall(function()
return game:HttpGet('https://api.country.is')
end)
if aNn then
jf = Ng(aNo)
end
end
if not jf then
local aNp, Ni = pcall(function()
return aMr:GetCountryRegionForPlayerAsync(aMs.LocalPlayer)
end)
if aNp and typeof(Ni) == 'string' and Ni ~= '' then
jf = Ni:upper()
end
end
b.Locale.DetectedCountry = jf or 'VN'
local ajd = (b.Locale.DetectedCountry == 'VN') and 'vi' or 'en'
local aNq = b.Locale.DetectedLang ~= ajd
b.Locale.DetectedLang = ajd
b.Locale.Detecting = false
if aNq and (b.Locale.Mode == 'Auto' or b.Locale.Mode == '' or b.Locale.Mode == nil) then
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

function b.Translate(lo, aNr)
local aje = b.GetActiveLocale()
local Nj = b.Locale.Custom[aje]
if Nj and Nj[lo] ~= nil then
return Nj[lo]
end
local Nk = b.Translations[aje]
if Nk and Nk[lo] ~= nil then
return Nk[lo]
end
local Nl = b.Translations.en
if Nl and Nl[lo] ~= nil then
return Nl[lo]
end
return aNr or lo
end

local function bG(aNs)
return tostring(aNs or ''):match('^%s*(.-)%s*$')
end

local function ajf()
return request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
end

local function ud()
return getcustomasset or getsynasset
end

local function Nm(ajg)
local Nn = 5381
for aNt = 1, #ajg do
Nn = ((Nn * 33) + string.byte(ajg, aNt)) % 2147483647
end
return tostring(Nn)
end

local aNu = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
local ajh = {}
for aji = 1, 64 do
ajh[string.byte(aNu, aji)] = aji - 1
end

function b.Base64Decode(AI)
if typeof(AI) ~= 'string' or AI == '' then
return ''
end
local lp, jg, oP = {}, 0, 0
for aNv = 1, #AI do
local ajj = string.byte(AI, aNv)
local ajk = ajh[ajj]
if ajk ~= nil then
jg = jg * 64 + ajk
oP = oP + 1
if oP == 4 then
lp[#lp + 1] = string.char(jg // 65536, (jg // 256) % 256, jg % 256)
jg, oP = 0, 0
end
elseif ajj == 61 then
if oP == 3 then
local ajl = jg * 64
lp[#lp + 1] = string.char(ajl // 65536, (ajl // 256) % 256)
elseif oP == 2 then
local aNw = jg * 4096
lp[#lp + 1] = string.char(aNw // 65536)
end
break
end
end
return table.concat(lp)
end

local function eg(ajm, ajn)
local ajo = ajf()
if typeof(ajo) == 'function' then
local ajp = {Url = ajm, Method = 'GET'}
if typeof(ajn) == 'table' then
ajp.Headers = ajn
end
local aNx, oQ = pcall(ajo, ajp)
if aNx and typeof(oQ) == 'table' and typeof(oQ.Body) == 'string' and oQ.Body ~= '' then
local No = tonumber(oQ.StatusCode or oQ.Status)
if not No or (No >= 200 and No < 300) then
return oQ.Body
end
end
end
local aNy, Np = pcall(function()
return game:HttpGet(ajm)
end)
if aNy and typeof(Np) == 'string' and Np ~= '' then
return Np
end
return nil
end

function b.OpenExternalUrl(ajq)
local aNz = b.CopyToClipboard(ajq)
local ajr = openurl or browseurl or open_url
if typeof(ajr) == 'function' then
pcall(ajr, ajq)
end
return aNz
end

local function ajs(Nq)
if typeof(Nq) ~= 'string' or Nq == '' then
return ''
end
local aNA = Nq
:gsub('&amp;', '&')
:gsub('&quot;', '"')
:gsub('&apos;', "'")
:gsub('&#39;', "'")
:gsub('&lt;', '<')
:gsub('&gt;', '>')
:gsub('&#x([%da-fA-F]+);', function(aNB)
local ajt = tonumber(aNB, 16)
return ajt and utf8.char(ajt) or ''
end)
:gsub('&#(%d+);', function(aNC)
local aju = tonumber(aNC, 10)
return aju and utf8.char(aju) or ''
end)
return bG(aNA)
end

function b.CopyToClipboard(aND)
local ajv = setclipboard or toclipboard or set_clipboard or copystring or (Clipboard and Clipboard.set) or (clipboard and clipboard.set) or (Clipboard and Clipboard.copy) or (clipboard and clipboard.copy)
if typeof(ajv) == 'function' then
return pcall(ajv, aND)
end
return false
end

function b.FormatNumber(aNE)
local aNF = math.floor(tonumber(aNE) or 0)
local Nr = tostring(aNF)
while true do
local aNG, aNH = Nr:gsub('^(%-?%d+)(%d%d%d)', '%1,%2')
Nr = aNG
if aNH == 0 then
break
end
end
return Nr
end

function b.OpenDiscordInvite(aNI)
local ajw = bG(aNI)
local Ns = ajw:match('discord%.gg/([%w%-_]+)') or ajw:match('^([%w%-_]+)$') or 'rezhub'
local ajx = 'https://discord.gg/' .. Ns
local ajy = ajf()
if typeof(ajy) == 'function' then
task.spawn(function()
pcall(ajy, {
Url = 'http://127.0.0.1:6463/rpc?v=1',
Method = 'POST',
Headers = {
['Content-Type'] = 'application/json',
['Origin'] = 'https://discord.com'
},
Body = am:JSONEncode({
cmd = 'INVITE_BROWSER',
args = {code = Ns},
nonce = am:GenerateGUID(false)
})
})
end)
end
local aNJ = b.CopyToClipboard(ajx)
return aNJ, ajx, Ns
end

local function Nt(aNK)
if typeof(isfolder) ~= 'function' or typeof(makefolder) ~= 'function' then
return
end
local ue = ''
for ajz in tostring(aNK):gmatch('[^/\\]+') do
ue = ue == '' and ajz or (ue .. '/' .. ajz)
if not isfolder(ue) then
pcall(makefolder, ue)
end
end
end

function b.FetchDiscordInviteStats(aNL, aNM)
local ajA = bG(aNL)
local AJ = ajA:match('discord%.gg/([%w%-_]+)') or ajA:match('^([%w%-_]+)$') or 'rezhub'
local AK = b.DiscordCache[AJ]
if AK and not aNM and (tick() - (AK.fetchedAt or 0)) < 90 then
return AK
end
local aNN = 'https://discord.com/api/v10/invites/' .. AJ .. '?with_counts=true'
local ajB = eg(aNN)
if ajB then
local aNO, lq = pcall(am.JSONDecode, am, ajB)
if aNO and typeof(lq) == 'table' and (lq.approximate_member_count or lq.approximate_presence_count) then
local bT = typeof(lq.guild) == 'table' and lq.guild or {}
local lr = tostring(bT.id or '')
local aNP = (lr ~= '' and typeof(bT.icon) == 'string' and bT.icon ~= '')
and string.format('https://cdn.discordapp.com/icons/%s/%s.png?size=256', lr, bT.icon) or nil
local ajC = (typeof(bT.banner) == 'string' and bT.banner ~= '' and bT.banner) or nil
local ajD = (typeof(bT.splash) == 'string' and bT.splash ~= '' and bT.splash) or nil
local Nu = nil
if lr ~= '' and ajC then
Nu = string.format('https://cdn.discordapp.com/banners/%s/%s.png?size=1024', lr, ajC)
elseif lr ~= '' and ajD then
Nu = string.format('https://cdn.discordapp.com/splashes/%s/%s.png?size=1024', lr, ajD)
end
local ajE = {
code = AJ,
guildId = lr,
members = tonumber(lq.approximate_member_count) or 0,
online = tonumber(lq.approximate_presence_count) or 0,
name = (typeof(bT.name) == 'string' and bT.name ~= '' and bT.name) or 'Rez Hub',
description = typeof(bT.description) == 'string' and bT.description or '',
boosts = tonumber(bT.premium_subscription_count) or 0,
tier = tonumber(bT.premium_tier) or 0,
iconUrl = aNP,
bannerUrl = Nu,
fetchedAt = tick()
}
b.DiscordCache[AJ] = ajE
return ajE
end
end
return AK
end

local function ajF(aNQ, aNR)
local ls = bG(aNR)
if ls == '' then return nil end
local ajG = ls:match('^spotify:([a-zA-Z0-9]+)$')
if ajG then return 'https://i.scdn.co/image/' .. ajG end
local ajH = ls:match('^mp:(attachments/.+)$')
if ajH then return 'https://media.discordapp.net/' .. ajH end
local ajI = ls:match('^mp:external/(.+)$')
if ajI then
return 'https://media.discordapp.net/external/' .. ajI
end
if ls:match('^https?://') then
return ls
end
local ajJ = bG(aNQ)
if ajJ ~= '' then
return string.format('https://cdn.discordapp.com/app-assets/%s/%s.png?size=256', ajJ, ls)
end
return nil
end

local function aNS(aNT)
local oR = tostring(aNT or '')
if oR == '' then return '' end
local lt = {}
local oS = 1
while oS <= #oR do
local hh, AL = utf8.codepoint(oR, oS), utf8.offset(oR, 2, oS)
if hh then

if hh >= 0x1D400 and hh <= 0x1D7FF then
local Nv = (hh - 0x1D400) % 52
local ajK = Nv < 26 and (65 + Nv) or (97 + Nv - 26)
if hh >= 0x1D670 and hh <= 0x1D6A3 then
local Nw = hh - 0x1D670
ajK = Nw < 26 and (65 + Nw) or (97 + Nw - 26)
end
lt[#lt + 1] = string.char(ajK)
elseif hh < 128 then
lt[#lt + 1] = string.char(hh)
else
local aNU = oR:sub(oS, (AL or (#oR + 1)) - 1)
lt[#lt + 1] = aNU
end
end
if not AL or AL <= oS then break end
oS = AL
end
return table.concat(lt)
end

function b.FetchLanyardUser(aNV)
local jh = tostring(aNV or ''):match('%d+')
if not jh or jh == '' then
return nil
end
local aNW = eg('https://api.lanyard.rest/v1/users/' .. jh)
local aNX, AM = pcall(am.JSONDecode, am, aNW or '')
local hi = aNX and typeof(AM) == 'table' and AM.success and typeof(AM.data) == 'table' and AM.data or {}
local aN = typeof(hi.discord_user) == 'table' and hi.discord_user or {}
local AN
if typeof(aN.avatar) == 'string' and aN.avatar ~= '' then
local aNY = 'png'
AN = string.format('https://cdn.discordapp.com/avatars/%s/%s.%s?size=256', jh, aN.avatar, aNY)
else
AN = 'https://cdn.discordapp.com/embed/avatars/0.png'
end
local Nx = typeof(aN.avatar_decoration_data) == 'table' and aN.avatar_decoration_data or nil
local oT = Nx and typeof(Nx.asset) == 'string' and Nx.asset or nil
local ajL = oT and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', oT) or nil

local Ny, uf, Nz = '', {}, nil
local function eh(ajM)
return typeof(ajM) == 'string' and ajM:match('^%s*(.-)%s*$') or ''
end
local function lu(ajN) return typeof(ajN) == 'table' and ajN or {} end
local function ajO(eT, ajP)
local NA = eh(eT.name)
local NB = tonumber(eT.type) or 0
if NB == 4 then
Ny = eh(eT.state)
return
end
if NA == '' then return end
local NC = NA:lower() == 'spotify' and (NB == 2 or ajP ~= nil)
if NC and hi.listening_to_spotify == false then return end
local ajQ, ajR = lu(eT.assets), lu(eT.timestamps)
local ajS = lu(lu(eT.party).size)
local hj = {
name = NA, kind = NB, spotify = NC,
details = eh(eT.details), state = eh(eT.state),
startMs = tonumber(ajR.start) or tonumber(eT.created_at),
endMs = tonumber(ajR['end']),
largeImageUrl = ajF(eT.application_id, ajQ.large_image),
smallImageUrl = ajF(eT.application_id, ajQ.small_image),
partySize = tonumber(ajS[1]), partyMax = tonumber(ajS[2])
}
if NC then
if Nz then return end
Nz = #uf + 1
local lv = lu(ajP)
local ajT = lu(lv.timestamps)
if eh(lv.song) ~= '' then hj.details = eh(lv.song) end
if eh(lv.artist) ~= '' then hj.state = eh(lv.artist) end
hj.album = eh(lv.album)
local ajU = eh(lv.album_art_url)
if ajU:match('^https://i%.scdn%.co/') then hj.largeImageUrl = ajU end
hj.startMs = tonumber(ajT.start) or hj.startMs
hj.endMs = tonumber(ajT['end']) or hj.endMs
end
uf[#uf + 1] = hj
end
for _, ND in ipairs(lu(hi.activities)) do
if typeof(ND) == 'table' then
ajO(ND, eh(ND.name):lower() == 'spotify' and hi.spotify or nil)
end
end
if not Nz and typeof(hi.spotify) == 'table' and eh(hi.spotify.song) ~= '' then
ajO({type = 2, name = 'Spotify'}, hi.spotify)
end
local ug = uf[1]
local aNZ = ug and (ug.name .. (ug.details ~= '' and ' - ' .. ug.details or '')) or Ny

local lw = typeof(aN.display_name_styles) == 'table' and aN.display_name_styles or nil
local AO = {}
local aOa = lw and tonumber(lw.font_id) or nil
local aOb = lw and tonumber(lw.effect_id) or nil
if lw and typeof(lw.colors) == 'table' then
for _, aOc in ipairs(lw.colors) do
local AP = tonumber(aOc)
if AP then
AO[#AO + 1] = Color3.fromRGB(math.floor(AP / 65536) % 256, math.floor(AP / 256) % 256, AP % 256)
end
end
end
local aOd = AO[1]

local lx = typeof(aN.primary_guild) == 'table' and aN.primary_guild or (typeof(aN.clan) == 'table' and aN.clan or nil)
local aOe = (lx and typeof(lx.tag) == 'string') and aNS(lx.tag) or ''
local ajV = lx and tostring(lx.identity_guild_id or '') or ''
local ajW = lx and tostring(lx.badge or '') or ''
local aOf = (ajV ~= '' and ajW ~= '')
and string.format('https://cdn.discordapp.com/clan-badges/%s/%s.png?size=64', ajV, ajW) or nil

local ajX, ajY, ajZ, NE = nil, '', '', {}
local aka = nil
local ly = nil
local akb = nil
pcall(function()
local akc = eg('https://dcdn.dstn.to/profile/' .. jh)
if akc then
local aOg, lz = pcall(am.JSONDecode, am, akc)
if aOg and typeof(lz) == 'table' then
local fH = typeof(lz.user) == 'table' and lz.user or {}
if not next(aN) then
aN = fH
if typeof(aN.avatar) == 'string' and aN.avatar ~= '' then
AN = string.format('https://cdn.discordapp.com/avatars/%s/%s.png?size=256', jh, aN.avatar)
end
local akd = typeof(aN.avatar_decoration_data) == 'table' and aN.avatar_decoration_data or {}
oT = typeof(akd.asset) == 'string' and akd.asset or nil
ajL = oT and string.format('https://cdn.discordapp.com/avatar-decoration-presets/%s.png?size=240&passthrough=false', oT) or nil
end
local cP = typeof(lz.user_profile) == 'table' and lz.user_profile or {}
local NF = typeof(cP.theme_colors) == 'table' and cP.theme_colors or (typeof(fH.theme_colors) == 'table' and fH.theme_colors or nil)
if NF and #NF > 0 then
ly = {}
for _, aOh in ipairs(NF) do
local AQ = tonumber(aOh)
if AQ then
ly[#ly + 1] = Color3.fromRGB(math.floor(AQ / 65536) % 256, math.floor(AQ / 256) % 256, AQ % 256)
end
end
if #ly == 0 then
ly = nil
end
elseif tonumber(cP.accent_color or fH.accent_color) then
local NG = tonumber(cP.accent_color or fH.accent_color)
local ake = Color3.fromRGB(math.floor(NG / 65536) % 256, math.floor(NG / 256) % 256, NG % 256)
ly = {ake, ake:Lerp(Color3.fromRGB(18, 20, 28), 0.72)}
end
local akf = nil
if akf then
for _, AR in ipairs(akf) do
if typeof(AR) == 'table' and tonumber(AR.type) == 3 and AR.sku_id then
local NH = tostring(AR.sku_id)
local aOi = eg('https://discord.com/api/v9/store/published-listings/skus/' .. NH)
local aOj, oU = pcall(am.JSONDecode, am, aOi or '')
local lA = aOj and typeof(oU) == 'table' and typeof(oU.sku) == 'table'
and typeof(oU.sku.tenant_metadata) == 'table' and typeof(oU.sku.tenant_metadata.collectibles) == 'table'
and oU.sku.tenant_metadata.collectibles.item or nil
if typeof(lA) == 'table' and typeof(lA.layers) == 'table' then
local AS = {}
for _, lB in ipairs(lA.layers) do
if typeof(lB) == 'table' and lB.id then
local akg = tostring(lB.id)
AS[#AS + 1] = {
id = akg,
type = tostring(lB.type or 'staple'),
order = tostring(lB.order or 'front'),
anchor = tostring(lB.anchor or 'top'),
responsive = lB.responsive == true,
url = string.format('https://cdn.discordapp.com/media/v1/collectibles-shop/%s/%s/static?format=png', NH, akg)
}
end
end
if #AS > 0 then
akb = {
skuId = NH,
name = tostring(oU.sku.name or ''),
innerWidth = tonumber(lA.inner_width) or 1200,
overflowTop = tonumber(lA.overflow_top) or 0,
overflowBottom = tonumber(lA.overflow_bottom) or 0,
overflowHorizontal = tonumber(lA.overflow_horizontal) or 0,
layers = AS
}
break
end
end
end
end
end
local NI = typeof(cP.profile_effect) == 'table' and cP.profile_effect or nil
if NI and NI.id then
local aOk = eg('https://discord.com/api/v9/user-profile-effects')
local aOl, NJ = pcall(am.JSONDecode, am, aOk or '')
if aOl and typeof(NJ) == 'table' and typeof(NJ.profile_effect_configs) == 'table' then
for _, AT in ipairs(NJ.profile_effect_configs) do
if tostring(AT.id) == tostring(NI.id) and typeof(AT.config) == 'table' then
aka = typeof(AT.config.staticFrameSrc) == 'string' and AT.config.staticFrameSrc or nil
break
end
end
end
end
local akh = (typeof(cP.banner) == 'string' and cP.banner ~= '' and cP.banner)
or (typeof(fH.banner) == 'string' and fH.banner ~= '' and fH.banner) or nil
if akh then
local aOm = 'png'
ajX = string.format('https://cdn.discordapp.com/banners/%s/%s.%s?size=1024', jh, akh, aOm)
end
ajY = typeof(cP.pronouns) == 'string' and cP.pronouns or ''
ajZ = (typeof(cP.bio) == 'string' and cP.bio ~= '' and cP.bio)
or (typeof(fH.bio) == 'string' and fH.bio or '')
if typeof(lz.badges) == 'table' then
for _, oV in ipairs(lz.badges) do
if typeof(oV) == 'table' and typeof(oV.icon) == 'string' and oV.icon ~= '' then
NE[#NE + 1] = {
id = tostring(oV.id or ''),
iconUrl = string.format('https://cdn.discordapp.com/badge-icons/%s.png', oV.icon),
description = tostring(oV.description or '')
}
end
end
end
end
end
end)

if not next(aN) then return nil end
return {
id = jh,
username = aN.username or 'rz_pr',
displayName = aN.display_name or aN.global_name or aN.username or 'riz beo',
displayNameColor = aOd,
displayNameColors = AO,
displayNameFontId = aOa,
displayNameEffectId = aOb,
pronouns = ajY,
status = hi.discord_status or 'offline',
avatarUrl = AN,
bannerUrl = ajX,
themeColors = ly,
profileFrame = akb,
profileEffectUrl = aka,
decorationAsset = oT,
decorationUrl = ajL,
clanTag = aOe,
clanBadgeUrl = aOf,
badges = NE,
bio = ajZ,
customStatus = Ny,
activities = uf,
playing = ug,
activity = aNZ
}
end

function b.FetchSocialProfileMeta(aOn)
local aOo = {
['User-Agent'] = 'facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)',
['Accept-Language'] = 'vi-VN,vi;q=0.9,en;q=0.8'
}
local AU = eg(aOn, aOo)
if not AU then
return nil
end
local function NK(aki)
local akj = AU:match('<meta[^>]+property=["\']' .. aki .. '["\'][^>]+content=["\']([^"\']*)["\']')
or AU:match('<meta[^>]+content=["\']([^"\']*)["\'][^>]+property=["\']' .. aki .. '["\']')
return akj and ajs(akj) or nil
end
local aOp = NK('og:title') or ajs(AU:match('<title>([^<]+)</title>') or '')
local oW = NK('og:description') or ''
local aOq = NK('og:image') or ''
local NL = oW
if oW ~= '' then
local akk = oW:match('([%d%.,]+%s*người theo dõi[^%.]*)') or oW:match('([%d%.,]+%s*followers?[^%.]*)')
local akl = oW:match('(@[%w_%.]+%s+[^%-]+)')
if akk then
NL = bG(akk)
elseif akl then
NL = bG(akl)
end
end
return {
title = aOp,
description = oW,
summary = NL,
image = aOq
}
end

function b.LoadRemoteImageToLabel(AV, uh, aOr, aOs)
if typeof(AV) ~= 'Instance' or typeof(uh) ~= 'string' or uh == '' then
return false
end
local akm = ud()
if typeof(akm) ~= 'function' or typeof(writefile) ~= 'function' then
return false
end
local ji = eg(uh, {['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'})
if not ji then
return false
end
local ui = nil
if #ji >= 8 then
if string.sub(ji, 1, 8) == '\137PNG\r\n\26\n' then
ui = 'png'
elseif string.sub(ji, 1, 3) == '\255\216\255' then
ui = 'jpg'
elseif string.sub(ji, 1, 4) == 'RIFF' and string.sub(ji, 9, 12) == 'WEBP' then
ui = 'webp'
end
end
if not ui then
return false
end
local akn = aOs or 'Rez/social_cache'
Nt(akn)
local aOt = tostring(aOr or Nm(uh)):gsub('[^%w_%-]', '_')
local NM = `{akn}/{aOt}.{ui}`
local aOu = pcall(writefile, NM, ji)
if not aOu then
return false
end
local NN = b.InspectImageBytes(ji)
if NN then
b.ImageMetaCache[uh] = NN
b.ImageMetaCache[NM] = NN
end
local aOv, NO = pcall(akm, NM)
if aOv and typeof(NO) == 'string' and NO ~= '' and AV.Parent then
AV.Image = NO
AV.Visible = true
return true
end
return false
end

function b.ApplyImageSource(dw, aOw, aOx, fI, jj)
if typeof(dw) ~= 'Instance' then
return false
end
local ako = (tonumber(dw:GetAttribute('_imgReqId')) or 0) + 1
dw:SetAttribute('_imgReqId', ako)
local bA = bG(aOw)
if bA == '' then
dw.Image = ''
dw.Visible = false
if typeof(fI) == 'Instance' then
fI.Visible = true
end
return false
end

if bA:match('^rbxassetid://') or bA:match('^rbxthumb://') or bA:match('^rbxasset://') then
dw.Image = bA
dw.Visible = true
if typeof(fI) == 'Instance' then
fI.Visible = false
end
if typeof(jj) == 'function' then
task.defer(jj)
end
return true
end
if bA:match('^%d+$') then
bA = 'rbxassetid://' .. bA
else
local akp = bA:match('[?&]id=(%d+)') or bA:match('roblox%.com/library/(%d+)') or bA:match('create%.roblox%.com/store/asset/(%d+)')
if akp then
bA = 'rbxassetid://' .. akp
end
end
if bA:match('^rbxassetid://') then
dw.Image = bA
dw.Visible = true
if typeof(fI) == 'Instance' then
fI.Visible = false
end
if typeof(jj) == 'function' then
task.defer(jj)
end
return true
end
if bA:match('^https?://') then
task.spawn(function()
local akq = b.LoadRemoteImageToLabel(dw, bA, aOx or ('img_' .. Nm(bA)), 'Rez/img_cache')
if tonumber(dw:GetAttribute('_imgReqId')) ~= ako then
return
end
if akq and typeof(fI) == 'Instance' then
fI.Visible = false
end
if akq and typeof(jj) == 'function' then
task.defer(jj)
end
end)
return true
end
local akr = ud()
if typeof(akr) == 'function' and typeof(isfile) == 'function' and isfile(bA) then
local aOy, NP = pcall(akr, bA)
if aOy and typeof(NP) == 'string' and NP ~= '' then
dw.Image = NP
dw.Visible = true
if typeof(fI) == 'Instance' then
fI.Visible = false
end
if typeof(jj) == 'function' then
task.defer(jj)
end
return true
end
end
return false
end

local function aks(aOz)
local fJ = aOz:lower()
if fJ:find('_tmp%.') or fJ:find('_atlas%.bmp$') or fJ:find('_atlas%.json$') then
return false
end
return fJ:match('%.png$') ~= nil or fJ:match('%.jpe?g$') ~= nil or fJ:match('%.webp$') ~= nil
or fJ:match('%.bmp$') ~= nil or fJ:match('%.gif$') ~= nil or fJ:match('%.mp4$') ~= nil
or fJ:match('%.webm$') ~= nil
end

function b.ListSavedBackgrounds()
local uj, akt = {}, {}
if typeof(listfiles) ~= 'function' then
return uj
end
local function aku(NQ, aOA)
if typeof(NQ) ~= 'string' or NQ == '' then
return
end
local lC = NQ:gsub('\\', '/'):gsub('^%./', '')
local aOB = lC:match('([^/]+)$') or lC
if aOA and not aOB:lower():match('^rezhub_bg_') then
return
end
if aks(lC) and not akt[lC:lower()] then
if typeof(isfile) ~= 'function' or isfile(lC) then
akt[lC:lower()] = true
uj[#uj + 1] = lC
end
end
end
if typeof(isfolder) == 'function' and isfolder('Rez/bg_cache') then
local aOC, akv = pcall(listfiles, 'Rez/bg_cache')
if aOC and typeof(akv) == 'table' then
for _, aOD in next, akv do
aku(aOD, false)
end
end
end
local aOE, akw = pcall(listfiles, '')
if aOE and typeof(akw) == 'table' then
for _, aOF in next, akw do
aku(aOF, true)
end
end
table.sort(uj, function(aOG, aOH)
return aOG:lower() < aOH:lower()
end)
return uj
end

function b.FormatSavedBackgroundName(NR)
if typeof(NR) ~= 'string' then
return ''
end
return (NR:gsub('\\', '/'):match('([^/]+)$')) or NR
end

function b.DeleteSavedBackground(NS)
if typeof(NS) ~= 'string' or NS == '' or typeof(delfile) ~= 'function' then
return false
end
local oX = NS:gsub('\\', '/'):gsub('^%./', '')
local akx = oX:lower()
local aOI = akx:sub(1, 13) == 'rez/bg_cache/' or akx:match('^rezhub_bg_') ~= nil
if not aOI or not aks(oX) then
return false
end
if typeof(isfile) == 'function' and not isfile(oX) then
return false
end
local aky = pcall(delfile, oX)
if aky then
local akz = oX:gsub('%.[^%./\\]+$', '')
for _, akA in next, {akz .. '_atlas.bmp', akz .. '_atlas.json'} do
if typeof(isfile) == 'function' and isfile(akA) then
pcall(delfile, akA)
end
end
end
return aky == true and (typeof(isfile) ~= 'function' or not isfile(oX))
end

local function akB(hk)
if not hk then
return false
end
return hk:match('%.mov[%?#]?') ~= nil or hk:match('%.mov$') ~= nil
or hk:match('%.m4v[%?#]?') ~= nil or hk:match('%.m4v$') ~= nil
or hk:match('%.mkv[%?#]?') ~= nil or hk:match('%.mkv$') ~= nil
or hk:match('%.avi[%?#]?') ~= nil or hk:match('%.avi$') ~= nil
end

local function akC(dx, eU)
if typeof(dx) == 'string' and #dx >= 8 then
local akD = string.sub(dx, 1, 6)
if akD == 'GIF87a' or akD == 'GIF89a' then
return 'gif'
end
if string.sub(dx, 5, 8) == 'ftyp' then
return 'mp4'
end
if string.sub(dx, 1, 4) == '\26\69\223\163' then
return 'webm'
end
if string.sub(dx, 1, 4) == 'RIFF' and string.sub(dx, 9, 12) == 'AVI ' then
return nil
end
if string.sub(dx, 1, 8) == '\137PNG\r\n\26\n' then
return 'png'
end
if string.sub(dx, 1, 3) == '\255\216\255' then
return 'jpg'
end
if string.sub(dx, 1, 4) == 'RIFF' and string.sub(dx, 9, 12) == 'WEBP' then
return 'webp'
end
if string.sub(dx, 1, 2) == 'BM' then
return 'bmp'
end
local akE = string.sub(dx, 1, 64):lower()
if akE:match('^%s*<!doctype') or akE:match('^%s*<html') then
return nil
end
end
if akB(eU) then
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

local function akF(NT, NU, eV, NV)
if NT == 'mp4' then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eV) and eV:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eV)
end
return false, b.Translate('SettingsBgMp4Unsupported')
elseif NT == 'webm' then
local NW = NU and tR.InspectMp4Duration(NU) or nil
if NW and NW > (tR.MaxVideoSeconds + 0.5) then
if typeof(delfile) == 'function' and typeof(isfile) == 'function' and isfile(eV) and eV:lower():sub(1, 13) == 'rez/bg_cache/' then
pcall(delfile, eV)
end
return false, b.Translate('SettingsBgVideoTooLong')
end
local aOJ, NX = pcall(NV, eV)
if aOJ and typeof(NX) == 'string' and NX ~= '' then
return true, {kind = 'video', uri = NX, duration = NW, path = eV}
end
return false, b.Translate('SettingsBgInvalid')
elseif NT == 'gif' then
local aOK = eV:gsub('%.[^%./\\]+$', '')
local oY = tR.DecodeGifToAtlas(NU, aOK)
local akG = oY and (oY.imagePath or oY.bmpPath) or nil
if not oY or not akG then
return false, b.Translate('SettingsBgInvalid')
end
local aOL, NY = pcall(NV, akG)
if aOL and typeof(NY) == 'string' and NY ~= '' then
oY.uri = NY
return true, oY
end
return false, b.Translate('SettingsBgInvalid')
else
local aOM, NZ = pcall(NV, eV)
if aOM and typeof(NZ) == 'string' and NZ ~= '' then
return true, {kind = 'image', uri = NZ, path = eV}
end
return false, b.Translate('SettingsBgInvalid')
end
end

function b.ResolveMediaAsset(aON, aOO)
local bt = bG(aON)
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
local akH = bt:match('[?&]id=(%d+)') or bt:match('roblox%.com/library/(%d+)') or bt:match('create%.roblox%.com/store/asset/(%d+)')
if akH then
return true, {kind = 'image', uri = 'rbxassetid://' .. akH}
end
local AW = ud()
if bt:match('^https?://') then
if typeof(AW) ~= 'function' or typeof(writefile) ~= 'function' then
return false, b.Translate('SettingsBgInvalid')
end
if akB(bt:lower()) then
return false, b.Translate('SettingsBgInvalid')
end
local uk = eg(bt)
if not uk then
return false, b.Translate('SettingsBgInvalid')
end
local ul = akC(uk, bt:lower())
if not ul then
return false, b.Translate('SettingsBgInvalid')
end
if ul == 'mp4' then
return false, b.Translate('SettingsBgMp4Unsupported')
elseif ul == 'webm' then
local akI = tR.InspectMp4Duration(uk)
if akI and akI > (tR.MaxVideoSeconds + 0.5) then
return false, b.Translate('SettingsBgVideoTooLong')
end
end
Nt('Rez/bg_cache')
local akJ = `Rez/bg_cache/{aOO or 'rezhub_bg'}_{Nm(bt)}.{ul}`
local aOP = pcall(writefile, akJ, uk)
if not aOP then
return false, b.Translate('SettingsBgInvalid')
end
return akF(ul, uk, akJ, AW)
end
if typeof(AW) == 'function' and typeof(isfile) == 'function' and isfile(bt) then
local akK = typeof(readfile) == 'function' and select(2, pcall(readfile, bt)) or nil
local akL = typeof(akK) == 'string' and akK or nil
local akM = akC(akL, bt:lower())
if not akM then
return false, b.Translate('SettingsBgInvalid')
end
return akF(akM, akL, bt, AW)
end
return false, b.Translate('SettingsBgInvalid')
end

function b.ResolveImageAsset(aOQ, aOR)
local aOS, Oa = b.ResolveMediaAsset(aOQ, aOR)
if aOS and typeof(Oa) == 'table' then
return true, Oa.uri or ''
end
return false, Oa
end

function b.EnsureEmbeddedAsset(oZ, AX)
local Ob = ud()
if typeof(Ob) ~= 'function' or typeof(oZ) ~= 'string' or oZ == '' then
return nil
end
if typeof(isfile) == 'function' and isfile(oZ) then
local aOT, Oc = pcall(Ob, oZ)
if aOT and typeof(Oc) == 'string' and Oc ~= '' then
return Oc
end
end
if typeof(writefile) == 'function' and typeof(AX) == 'string' and AX ~= '' and not AX:match('^__REZ_') then
if typeof(isfolder) == 'function' and typeof(makefolder) == 'function' and not isfolder('Rez') then
pcall(makefolder, 'Rez')
end
local akN = b.Base64Decode(AX)
if akN ~= '' then
pcall(writefile, oZ, akN)
local aOU, Od = pcall(Ob, oZ)
if aOU and typeof(Od) == 'string' and Od ~= '' then
return Od
end
end
end
return nil
end

function b.EnsureDefaultLogoAsset()
return b.EnsureEmbeddedAsset('Rez/rez_logo.png', b.DefaultLogoBase64)
end

function b.RefreshLocaleBindings()
local aOV = b.GetActiveLocale()
for aOW, aOX in next, b.Locale.Bindings do
for aOY, Oe in next, aOX do
local aOZ = typeof(Oe) == 'function' and Oe(aOV) or b.Translate(Oe)
pcall(function()
aOW[aOY] = aOZ
end)
end
end
end

local function aPa()
if b.Locale.RefreshScheduled then
return
end
b.Locale.RefreshScheduled = true
task.delay(0.12, function()
b.Locale.RefreshScheduled = false
b.RefreshLocaleBindings()
end)
end

local function akO()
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
local aPb, Of = pcall(readfile, b.SettingsPath)
if aPb and typeof(Of) == 'string' and Of ~= '' then
local aPc, akP = pcall(am.JSONDecode, am, Of)
if aPc and typeof(akP) == 'table' then
for aPd, aPe in next, akP do
b.Config[aPd] = aPe
end
end
end
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(b.TranslateCachePath) then
local aPf, Og = pcall(readfile, b.TranslateCachePath)
if aPf and typeof(Og) == 'string' and Og ~= '' then
local aPg, akQ = pcall(am.JSONDecode, am, Og)
if aPg and typeof(akQ) == 'table' then
for AY, akR in next, akQ do
if typeof(AY) == 'string' and typeof(akR) == 'table' then
b.Locale.AutoCache[AY] = b.Locale.AutoCache[AY] or {}
for akS, Oh in next, akR do
if typeof(akS) == 'string' and typeof(Oh) == 'string' and Oh ~= '' then
b.Locale.AutoCache[AY][akS] = Oh
end
end
end
end
end
end
end
return b.Config
end

function b.SaveSettings(akT)
if typeof(akT) == 'table' then
for aPh, aPi in next, akT do
b.Config[aPh] = aPi
end
end
if typeof(writefile) ~= 'function' or b.SettingsSaveScheduled then
return
end
b.SettingsSaveScheduled = true
task.delay(0.15, function()
b.SettingsSaveScheduled = false
akO()
local aPj, akU = pcall(am.JSONEncode, am, b.Config)
if aPj and typeof(akU) == 'string' then
pcall(writefile, b.SettingsPath, akU)
end
end)
end

local function aPk()
if typeof(writefile) ~= 'function' or b.CacheSaveScheduled then
return
end
b.CacheSaveScheduled = true
task.delay(1.0, function()
b.CacheSaveScheduled = false
akO()
local aPl, akV = pcall(am.JSONEncode, am, b.Locale.AutoCache)
if aPl and typeof(akV) == 'string' then
pcall(writefile, b.TranslateCachePath, akV)
end
end)
end

local function aPm(pa)
if #pa < 2 or #pa > 500 then
return false
end
local AZ = pa:lower()
if AZ:match('^https?://') or AZ:match('discord%.gg/') or AZ:match('^rbx') or AZ:match('^[%d%s%p]+$') then
return false
end
if pa:match('<[^>]+>') or pa:find('\n', 1, true) then
return false
end
if not pa:match('[%a\128-\255]') then
return false
end
return true
end

local function aPn(Oi)
local um = {}
local Ba = 1
while true do
local Oj = string.find(Oi, '\n', Ba, true)
if Oj then
um[#um + 1] = bG(string.sub(Oi, Ba, Oj - 1))
Ba = Oj + 1
else
um[#um + 1] = bG(string.sub(Oi, Ba))
break
end
end
return um
end

local function aPo(aPp, aPq, aPr)
local aPs = 'https://api.mymemory.translated.net/get?q=' .. am:UrlEncode(aPp) .. '&langpair=' .. aPq .. '|' .. aPr
local akW = eg(aPs)
if not akW then
return nil
end
local aPt, Bb = pcall(am.JSONDecode, am, akW)
if aPt and typeof(Bb) == 'table' and tonumber(Bb.responseStatus) == 200 and typeof(Bb.responseData) == 'table' then
local Bc = Bb.responseData.translatedText
if typeof(Bc) == 'string' and Bc ~= '' and not Bc:upper():find('MYMEMORY WARNING') then
return bG(Bc)
end
end
return nil
end

local function aPu(aPv, aPw)
local aPx = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=vi&tl=' .. aPw .. '&dt=t&q=' .. am:UrlEncode(aPv)
local akX = eg(aPx)
if not akX then
return nil
end
local aPy, Ok = pcall(am.JSONDecode, am, akX)
if aPy and typeof(Ok) == 'table' and typeof(Ok[1]) == 'table' then
local Ol = {}
for _, Om in ipairs(Ok[1]) do
if typeof(Om) == 'table' and typeof(Om[1]) == 'string' then
Ol[#Ol + 1] = Om[1]
end
end
local akY = table.concat(Ol)
if akY ~= '' then
return bG(akY)
end
end
return nil
end

local function On(akZ, aPz, ala)
local Oo = aPu(akZ, ala)
if not Oo then
Oo = aPo(akZ, aPz, ala)
end
return Oo
end

local function aPA()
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
local bB = table.remove(b.Locale.Queue, 1)
local jk = {bB}
local alb = #bB.text
for alc = #b.Locale.Queue, 1, -1 do
local un = b.Locale.Queue[alc]
if un.src == bB.src and un.lang == bB.lang and (alb + #un.text + 1) <= 320 and #jk < 10 then
table.remove(b.Locale.Queue, alc)
jk[#jk + 1] = un
alb += #un.text + 1
end
end
local Bd = false
if #jk > 1 then
local ald = {}
for aPB, aPC in ipairs(jk) do
ald[aPB] = aPC.text
end
local ale = On(table.concat(ald, '\n'), bB.src, bB.lang)
local pb = ale and aPn(ale)
if pb and #pb == #jk then
b.Locale.AutoCache[bB.lang] = b.Locale.AutoCache[bB.lang] or {}
for Be, Bf in ipairs(jk) do
b.Locale.AutoCache[bB.lang][Bf.text] = pb[Be] ~= '' and pb[Be] or Bf.text
b.Locale.Pending[Bf.key] = nil
if pb[Be] ~= '' and pb[Be] ~= Bf.text then
Bd = true
end
end
else
for _, fK in ipairs(jk) do
local Op = On(fK.text, fK.src, fK.lang)
if Op then
b.Locale.AutoCache[fK.lang] = b.Locale.AutoCache[fK.lang] or {}
b.Locale.AutoCache[fK.lang][fK.text] = Op
if Op ~= fK.text then
Bd = true
end
else
b.Locale.Cooldown[fK.key] = tick() + 30
end
b.Locale.Pending[fK.key] = nil
task.wait(0.15)
end
end
else
local Oq = On(bB.text, bB.src, bB.lang)
if Oq then
b.Locale.AutoCache[bB.lang] = b.Locale.AutoCache[bB.lang] or {}
b.Locale.AutoCache[bB.lang][bB.text] = Oq
if Oq ~= bB.text then
Bd = true
end
else
b.Locale.Cooldown[bB.key] = tick() + 30
end
b.Locale.Pending[bB.key] = nil
end
if Bd then
aPa()
aPk()
end
if #b.Locale.Queue > 0 then
task.wait(0.18)
end
end
b.Locale.ActiveRequests -= 1
end)
end)
end

function b.TranslateRaw(ce)
if typeof(ce) ~= 'string' or ce == '' then
return ce
end
local lD = b.GetActiveLocale()
local Or = b.Locale.Custom[lD]
if Or and Or[ce] ~= nil then
return Or[ce]
end

if lD == 'vi' then
return ce
end
if not b.Locale.AutoTranslate then
return ce
end
local aPD = bG(ce):lower()
local Os = b.CommonLabels and b.CommonLabels[aPD]
if Os and Os[lD] ~= nil then
return Os[lD]
end
local Ot = b.Locale.AutoCache[lD]
if Ot and Ot[ce] ~= nil then
return Ot[ce]
end
if aPm(ce) then
local aPE = ce:match('[\128-\255]') ~= nil
if not aPE then
return ce
end
local Bg = lD .. '\0' .. ce
local alf = b.Locale.Cooldown[Bg]
if not b.Locale.Pending[Bg] and (not alf or tick() >= alf) then
b.Locale.Pending[Bg] = true
b.Locale.Queue[#b.Locale.Queue + 1] = {src = 'vi', lang = lD, text = ce, key = Bg}
aPA()
end
end
return ce
end

function b.BindLocale(lE, alg, Bh)
if typeof(lE) ~= 'Instance' and typeof(lE) ~= 'table' then
return lE
end
local Bi = b.Locale.Bindings[lE]
if not Bi then
Bi = {}
b.Locale.Bindings[lE] = Bi
end
Bi[alg] = Bh
local aPF = typeof(Bh) == 'function' and Bh(b.GetActiveLocale()) or b.Translate(Bh)
pcall(function()
lE[alg] = aPF
end)
return lE
end

function b.UpdateLocale()
local aPG = b.GetActiveLocale()
b.RefreshLocaleBindings()
b.Locale.Changed:Fire(aPG)
end

function b.SetAutoTranslate(aPH)
b.Locale.AutoTranslate = aPH ~= false
b.UpdateLocale()
end

function b.RegisterTranslations(alh, ali)
if typeof(alh) ~= 'string' or typeof(ali) ~= 'table' then
return
end
local alj = alh:lower():gsub('_', '-'):match('^%s*(.-)%s*$')
local Ou = alj:match('^([a-z]+)') or alj
b.Locale.Custom[Ou] = b.Locale.Custom[Ou] or {}
for alk, all in next, ali do
if typeof(alk) == 'string' and typeof(all) == 'string' then
b.Locale.Custom[Ou][alk] = all
end
end
b.UpdateLocale()
end



b.VerifiedTick = true
b.AssetBaseUrl = ''
b.ImageMetaCache = {}
b.CustomIconCache = {}
b.IconNames = cj.icons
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

function b.GetCustomIconAsset(aPI)
local Ov = tostring(aPI or '')
local Ow = Ov:lower()
local Bj = b.CustomIconAliases[Ow]
local jl = Bj and Bj.key or (b.IconNames[Ov] and Ov or (b.IconNames[Ow] and Ow or nil))
local Bk = Bj and Bj.colored == true or false
if not jl then
return nil, false
end
if b.CustomIconCache[jl] then
return b.CustomIconCache[jl], Bk
end
local Bl = ud()
if typeof(Bl) == 'function' and typeof(isfile) == 'function' then
local alm = cj.path('icons/' .. jl .. '.png')
if isfile(alm) then
local aPJ, Bm = pcall(Bl, alm)
if aPJ and typeof(Bm) == 'string' and Bm ~= '' then
b.CustomIconCache[jl] = Bm
return Bm, Bk
end
end
end
if typeof(b.AssetBaseUrl) == 'string' and b.AssetBaseUrl ~= '' and typeof(writefile) == 'function' and typeof(Bl) == 'function' then
local aPK = b.AssetBaseUrl:gsub('/+$', '') .. '/icons/' .. jl .. '.png'
local Bn = eg(aPK)
if Bn and #Bn >= 8 and string.sub(Bn, 1, 8) == '\137PNG\r\n\26\n' then
Nt(cj.path('custom-icons'))
local aln = cj.path('custom-icons/' .. jl .. '.png')
if pcall(writefile, aln, Bn) then
local aPL, Bo = pcall(Bl, aln)
if aPL and typeof(Bo) == 'string' and Bo ~= '' then
b.CustomIconCache[jl] = Bo
return Bo, Bk
end
end
end
end
return nil, Bk
end

function b.NormalizeRobloxAsset(aPM)
local hl = bG(aPM)
if hl == '' then
return nil
end
if hl:match('^rbxassetid://%d+$') or hl:match('^rbxthumb://') or hl:match('^rbxasset://') then
return hl
end
local Ox = hl:match('^%d+$') or hl:match('rbxassetid://(%d+)') or hl:match('[?&]id=(%d+)') or hl:match('/asset/%?id=(%d+)')
if Ox and Ox ~= '0' then
return 'rbxassetid://' .. Ox
end
return nil
end

function b.ResolveRobloxItemVisual(pc)
if typeof(pc) ~= 'Instance' then
return nil
end
local jm = b.NormalizeRobloxAsset
local aPN = {'Icon', 'Image', 'TextureId', 'TextureID', 'Thumbnail', 'AssetId', 'IconId'}
for _, aPO in ipairs(aPN) do
local aPP, alo = pcall(pc.GetAttribute, pc, aPO)
if aPP and alo ~= nil then
local alp = jm(alo)
if alp then
return alp
end
end
end
local function alq(cr)
if cr:IsA('Tool') then
return jm(cr.TextureId)
elseif cr:IsA('Decal') or cr:IsA('Texture') then
return jm(cr.Texture)
elseif cr:IsA('ImageLabel') or cr:IsA('ImageButton') then
return jm(cr.Image)
elseif cr:IsA('SurfaceAppearance') then
return jm(cr.ColorMap)
elseif cr:IsA('SpecialMesh') then
return jm(cr.TextureId) or jm(cr.MeshId)
elseif cr:IsA('MeshPart') then
return jm(cr.TextureID)
end
return nil
end
local alr = alq(pc)
if alr then
return alr
end
local aPQ, Oy = pcall(pc.GetDescendants, pc)
if aPQ and type(Oy) == 'table' then
local aPR = math.min(#Oy, 48)
for aPS = 1, aPR do
local als = alq(Oy[aPS])
if als then
return als
end
end
end
return nil
end

function b.ResolveRobloxHeadshot(aPT, alt)
local Bp = tonumber(aPT)
if not Bp or Bp <= 0 then
return
end
task.spawn(function()
local aPU = game:GetService('Players')
local aPV, Oz, aPW = pcall(function()
return aPU:GetUserThumbnailAsync(Bp, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)
if aPV and typeof(Oz) == 'string' and Oz ~= '' then
alt(Oz)
if aPW then
return
end
end
local alu = eg(string.format('https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false', Bp))
if alu then
local aPX, Bq = pcall(am.JSONDecode, am, alu)
local OA = aPX and typeof(Bq) == 'table' and typeof(Bq.data) == 'table' and Bq.data[1] and Bq.data[1].imageUrl
if typeof(OA) == 'string' and OA ~= '' then
alt(OA)
end
end
end)
end

function b.ResolveStatusInfo(uo)
if typeof(uo) == 'Color3' then
return uo, nil
end
local cs = tostring(uo or ''):lower()
if uo == true or cs == 'active' or cs == 'online' or cs == 'ok' or cs == 'success' or cs == 'running' then
return Color3.fromRGB(35, 165, 90), 'status-active'
elseif uo == false or cs == 'failed' or cs == 'error' or cs == 'fail' or cs == 'dnd' then
return Color3.fromRGB(242, 63, 67), 'status-failed'
elseif cs == 'idle' or cs == 'warn' or cs == 'warning' or cs == 'waiting' then
return Color3.fromRGB(240, 178, 50), 'status-idle'
elseif cs == 'offline' or cs == 'none' then
return Color3.fromRGB(128, 132, 142), nil
end
return nil, nil
end

function b.SetVerifiedBadge(ei, aPY, aPZ)
if typeof(ei) ~= 'Instance' then
return nil
end
local ej = ei:FindFirstChild('_RezVerifiedBadge')
if not aPY then
if ej then
ej.Visible = false
end
return ej
end
local hm = tonumber(aPZ) or 15
if not ej then
local alv = b.GetCustomIconAsset('verified')
if alv then
ej = b.New('ImageLabel', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(hm, hm),
BackgroundTransparency = 1,
Image = alv,
ImageColor3 = Color3.new(1, 1, 1),
ScaleType = Enum.ScaleType.Fit,
ZIndex = ei.ZIndex + 2,
Parent = ei
})
else
ej = b.New('Frame', {
Name = '_RezVerifiedBadge',
Size = UDim2.fromOffset(hm, hm),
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
TextSize = math.max(9, hm - 4),
TextColor3 = Color3.new(1, 1, 1),
ZIndex = ei.ZIndex + 3
})
})
end
local function OB()
if not ej or not ej.Parent or not ej.Visible then
return
end
local OC = ei.TextBounds
local OD = ei.AbsoluteSize
local aQa = math.min(math.ceil(OC.X) + 5, math.max(0, math.floor(OD.X) - hm))
local aQb = math.max(hm, math.min(math.ceil(OC.Y > 0 and OC.Y or ei.TextSize), math.ceil(OD.Y > 0 and OD.Y or hm)))
local aQc = math.max(0, math.floor((aQb - hm) / 2))
ej.Position = UDim2.fromOffset(aQa, aQc)
end
b.AddSignal(ei:GetPropertyChangedSignal('TextBounds'), OB)
b.AddSignal(ei:GetPropertyChangedSignal('AbsoluteSize'), OB)
task.defer(OB)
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
local alw, aQd, aQe, aQf, aQg, aQh, aQi, alx, _, aly = string.byte(aX, 17, 26)
if alw and alx then
local alz = ((alw * 256 + aQd) * 256 + aQe) * 256 + aQf
local alA = ((aQg * 256 + aQh) * 256 + aQi) * 256 + alx
local aQj = (aly == 4 or aly == 6) or (string.find(aX, 'tRNS', 1, true) ~= nil)
if alz > 0 and alA > 0 then
return {width = alz, height = alA, hasAlpha = aQj, format = 'png'}
end
end
elseif string.sub(aX, 1, 4) == 'RIFF' and string.sub(aX, 9, 12) == 'WEBP' and #aX >= 30 then
local OE = string.sub(aX, 13, 16)
if OE == 'VP8X' then
local aQk = string.byte(aX, 21) or 0
local alB, aQl, aQm, aQn, aQo, alC = string.byte(aX, 25, 30)
if alB and alC then
local aQp = 1 + alB + aQl * 256 + aQm * 65536
local aQq = 1 + aQn + aQo * 256 + alC * 65536
local aQr = (math.floor(aQk / 16) % 2) == 1
return {width = aQp, height = aQq, hasAlpha = aQr, format = 'webp'}
end
elseif OE == 'VP8L' and #aX >= 25 then
local alD, aQs, aQt, alE = string.byte(aX, 22, 25)
if alD and alE then
local OF = alD + aQs * 256 + aQt * 65536 + alE * 16777216
local aQu = (OF % 16384) + 1
local aQv = (math.floor(OF / 16384) % 16384) + 1
local aQw = (math.floor(OF / 268435456) % 2) == 1
return {width = aQu, height = aQv, hasAlpha = aQw, format = 'webp'}
end
elseif OE == 'VP8 ' and #aX >= 30 then
local alF, aQx, aQy, alG = string.byte(aX, 27, 30)
if alF and alG then
local aQz = (alF + aQx * 256) % 16384
local aQA = (aQy + alG * 256) % 16384
return {width = aQz, height = aQA, hasAlpha = false, format = 'webp'}
end
end
elseif string.sub(aX, 1, 2) == '\255\216' then
local ek = 3
local alH = #aX
while ek + 8 <= alH do
if string.byte(aX, ek) ~= 255 then
ek += 1
else
local jn = string.byte(aX, ek + 1)
while jn == 255 and ek + 2 <= alH do
ek += 1
jn = string.byte(aX, ek + 1)
end
if not jn or jn == 217 or jn == 218 then
break
end
if jn == 192 or jn == 193 or jn == 194 then
local alI, aQB, aQC, alJ = string.byte(aX, ek + 5, ek + 8)
if alI and alJ then
local alK = alI * 256 + aQB
local alL = aQC * 256 + alJ
if alL > 0 and alK > 0 then
return {width = alL, height = alK, hasAlpha = false, format = 'jpg'}
end
end
break
end
local alM, alN = string.byte(aX, ek + 2, ek + 3)
if not alM or not alN then
break
end
local alO = alM * 256 + alN
if alO < 2 then
break
end
ek += 2 + alO
end
end
end
return nil
end

function b.InspectImageSourceMeta(aQD)
local pd = bG(aQD)
if pd == '' then
return nil
end
if b.ImageMetaCache[pd] then
return b.ImageMetaCache[pd]
end
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(pd) then
local aQE, alP = pcall(readfile, pd)
if aQE and typeof(alP) == 'string' then
local OG = b.InspectImageBytes(alP)
if OG then
b.ImageMetaCache[pd] = OG
return OG
end
end
end
return nil
end

function b.FindCompanionCutoutPath(aQF)
local alQ = bG(aQF)
if alQ == '' or typeof(isfile) ~= 'function' then
return nil
end
local pe = alQ:gsub('%.[^%./\\]+$', '')
for _, alR in ipairs({
pe .. '_cutout.webp',
pe .. '_cutout.png',
'Rez/img_cache/' .. (pe:match('([^/\\]+)$') or pe) .. '_cutout.webp',
'Rez/img_cache/' .. (pe:match('([^/\\]+)$') or pe) .. '_cutout.png'
}) do
if isfile(alR) then
return alR
end
end
return nil
end

function b.FindCompanionAtlasPath(aQG)
local alS = bG(aQG)
if alS == '' or typeof(isfile) ~= 'function' then
return nil
end
local Br = alS:gsub('%.[^%./\\]+$', ''):gsub('_cutout$', '')
local alT = Br:match('([^/\\]+)$') or Br
for _, alU in ipairs({
Br .. '_anim_atlas.webp',
Br .. '_anim_atlas.png',
'Rez/img_cache/' .. alT .. '_anim_atlas.webp',
'Rez/img_cache/' .. alT .. '_anim_atlas.png'
}) do
if isfile(alU) then
return alU
end
end
return nil
end




function b.BindSmartPopoutLayout(up, aA, aO, q)
local Bs = he(hf.Modules.Layout).IsMobile
local eW = typeof(aA) == 'Instance' and typeof(aO) == 'Instance'
local pf = false
local alV, alW = -1, -1
local function OH(aQH, aQI, aQJ, uq, OI, aQK)
if q.AmbientImage and typeof(q.AmbientImage) == 'Instance' then
if OI and OI ~= '' then
q.AmbientImage.Image = OI
end
local alX = tonumber(aQK) or (uq and 48 or 0)
q.AmbientImage.Visible = alX > 1
q.AmbientImage.ImageTransparency = math.clamp(1 - (alX / 48) * 0.72, 0.28, 1)
end
if q.StageMaskGrad and typeof(q.StageMaskGrad) == 'Instance' then
q.StageMaskGrad.Enabled = uq
end
if q.PopMaskGrad and typeof(q.PopMaskGrad) == 'Instance' then
q.PopMaskGrad.Enabled = uq
end
if typeof(q.BodyPool) == 'table' then
for _, OJ in ipairs(q.BodyPool) do
if OJ.grad and typeof(OJ.grad) == 'Instance' then
OJ.grad.Enabled = uq
end
end
end
if typeof(q.PopoutPool) == 'table' then
for _, OK in ipairs(q.PopoutPool) do
if OK.grad and typeof(OK.grad) == 'Instance' then
OK.grad.Enabled = uq
end
end
end
if eW and aA and aA.Parent then
aA.Position = UDim2.fromOffset(aQI, 0)
aA.Size = UDim2.fromOffset(aQH, aQJ)
end
end

local function OL()
if pf or not up or not up.Parent or not aO or not aO.Parent then
return
end
local bj = up.AbsoluteSize.X
if bj <= 4 then
return
end
local OM = (q.ScrollFrame and q.ScrollFrame.AbsoluteSize and q.ScrollFrame.AbsoluteSize.Y > 100)
and q.ScrollFrame.AbsoluteSize.Y or 420
if eW and math.abs(bj - alV) < 0.25 and math.abs(OM - alW) < 0.25 and q.ForceRecompute ~= true then
return
end
pf = true
q.ForceRecompute = nil
alV, alW = bj, OM

if q.IsLoopScene then
local alY = q.BannerMeta
local ON = math.floor(bj * alY.height / alY.width + .5)
q.ComputedBannerHeight, q.ComputedPopoutHeight = ON, 0
aA.Size = UDim2.fromScale(1,1)
aA.ScaleType = Enum.ScaleType.Fit
if q.HeaderWrap then q.HeaderWrap.Size = UDim2.new(1,0,0,ON) end
if q.OnMetricsUpdated then q.OnMetricsUpdated(ON,0,0) end
pf = false
return
end
local pg = q.PopoutMeta or b.InspectImageSourceMeta(q.PopoutRaw or '')
local aw = q.BannerMeta or b.InspectImageSourceMeta(q.BannerRaw or '')
if not aw and q.BackgroundFallback then aw = b.InspectImageSourceMeta(q.BackgroundFallback) end
local alZ = math.max(1, tonumber(q.AtlasCols) or 1)
local ama = math.max(1, tonumber(q.AtlasRows) or 1)

local jo = (pg and pg.width) and (pg.width / alZ) or nil
local eX = (pg and pg.height) and (pg.height / ama) or nil
local ph = tonumber(q.AtlasSceneWidth) or jo or (aw and aw.width)
local ur = tonumber(q.AtlasSceneHeight) or eX or (aw and aw.height)

local aP = tonumber(q.BannerHeight) or 0
local hn = tonumber(q.PopoutHeight) or 0

if q.AutoBannerHeight then
local amb = tonumber(q.BannerAspect) or 0.405
if ph and ur and ph > 0 then
local aQL = ur / ph
amb = math.clamp(aQL * 0.68, 0.34, 0.44)
end
local aQM = Bs and 182 or math.clamp(math.floor(OM * 0.44 + 0.5), 210, 340)
local aQN = math.max(1, math.floor(bj * amb + 0.5))
aP = math.clamp(aQN, Bs and 136 or 182, aQM)
q.ComputedBannerHeight = aP
elseif aP > 0 and q.FixedBannerHeight ~= true then
local amc = aP
aP = math.clamp(math.floor(bj * 0.22 + 0.5), amc, math.min(math.floor(amc * 1.85), 228))
q.ComputedBannerHeight = aP
elseif aP <= 0 then
aP = up.AbsoluteSize.Y
end

if aA and aA.Parent then
if q.HeaderWrap and q.HeaderWrap.Parent then
q.HeaderWrap.Size = UDim2.new(1, 0, 0, aP)
elseif aA.Parent:IsA('Frame') and aA.Parent.Name == 'BannerHeader' then
aA.Parent.Size = UDim2.new(1, 0, 0, aP)
end
end

local amd = (q.PopoutRaw and q.PopoutRaw ~= '') or (q.AtlasPages ~= nil)
if amd and (q.AutoPopoutHeight or hn <= 0) then
hn = math.clamp(math.floor(aP * 0.145 + 0.5), Bs and 22 or 26, Bs and 32 or 40)
end
q.ComputedPopoutHeight = hn

if q.OnMetricsUpdated then
q.OnMetricsUpdated(aP, hn)
end

local jp = aP + hn
local aQO = (q.Animated and (not eW or not q.PureAtlas)) and 0.036 or 0


if aA and q.BannerRaw and q.BannerRaw ~= '' and q.PopoutMode ~= 'Standalone' and ph and ur and ph > 0 and ur > 0 then
local eY, el = ph, ur
local aQP = eY / el
local aQQ = aQP * 1.15
local ho = eW and math.min(bj, math.floor(jp * aQQ + 0.5)) or bj
local Bt = math.floor((bj - ho) * 0.5 + 0.5)
local aQR = eW and ((bj - ho) > 6) or false
q.StageX = Bt

local us = math.max(ho / eY, jp / el) * (1 + aQO)
local ut = ho / us
local ame = jp / us
local aQS = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aQT = math.clamp(tonumber(q.FocusY) or 0.0, 0, 1)
local OO = math.clamp((eY - ut) * aQS, 0, math.max(0, eY - ut))
local Bu = math.clamp((el - ame) * aQT, 0, math.max(0, el - ame))

local aQU = tonumber(q.AtlasCol) or 0
local aQV = tonumber(q.AtlasRow) or 0
local aQW = aQU * eY
local aQX = aQV * (eX or el)
local Bv = q.AtlasHeaderOnly and hn or jp
local amf = math.min(Bv / us, math.max(0, (eX or el) - Bu))

aO.AnchorPoint = Vector2.new(0, 0)
if not q.UseOverlaySync then
aO.Position = UDim2.fromOffset(Bt, 0)
end
aO.Size = q.UseOverlaySync and UDim2.fromOffset(ho, Bv)
or (eW and UDim2.fromOffset(ho, Bv) or UDim2.new(1, 0, 0, Bv))
aO.ScaleType = Enum.ScaleType.Stretch
aO.ImageRectOffset = Vector2.new(aQW + OO, aQX + Bu)
aO.ImageRectSize = Vector2.new(ut, amf)

local Bw = (aw and aw.width) and (aw.width / eY) or 1
local Bx = (aw and aw.height) and (aw.height / el) or 1
local By = ut * Bw
local Bz = (aP / us) * Bx
local uu = OO * Bw
local uv = (Bu + (hn / us)) * Bx
aA.ScaleType = Enum.ScaleType.Stretch
aA.ImageRectOffset = Vector2.new(uu, uv)
aA.ImageRectSize = Vector2.new(By, Bz)
OH(ho, Bt, aP, aQR, eW and aA.Image or nil, bj - ho)


if eW then
local biS = math.max(1, tonumber(q.BodyAtlasCols) or 2)
local uw = nil
if typeof(q.PopoutPool) == 'table' then
for _, OP in ipairs(q.PopoutPool) do
if OP.label and OP.label.ImageTransparency < 0.99 then
uw = OP
break
end
end
end
if uw and uw.label then
uw.label.ImageRectOffset = aO.ImageRectOffset
uw.label.ImageRectSize = aO.ImageRectSize
end
if typeof(q.BodyPool) == 'table' then
for _, jq in ipairs(q.BodyPool) do
if jq.label and jq.label.ImageTransparency < 0.99 then
if jq.label.ZIndex >= 3 then
local amg = jq.label.ImageRectOffset
local aQY = math.floor(amg.X / eY) * eY
local aQZ = math.floor(amg.Y / el) * el
jq.label.ImageRectOffset = Vector2.new(aQY + (uu / Bw), aQZ + (uv / Bx))
jq.label.ImageRectSize = Vector2.new(By / Bw, Bz / Bx)
else
jq.label.ImageTransparency = 1
jq.label.ZIndex = 1
end
end
end
end
end
q.MetricsDirty = true

q.Metrics = {
mode = 'SceneSync',
cardW = bj, stageW = ho, stageX = Bt, cardH = aP, popTop = hn, totalH = jp,
fgCellW = jo or eY, fgCellH = eX or el,
fgRectX = OO, fgRectY = Bu, fgVisW = ut, fgVisH = amf,
bgW = aw and aw.width or eY, bgH = aw and aw.height or el,
bgRectX = uu, bgRectY = uv, bgVisW = By, bgVisH = Bz,
maxBgPanX = math.max(0, (aw and aw.width or eY) - By - uu),
minBgPanX = math.max(0, uu),
maxBgPanY = math.max(0, (aw and aw.height or el) - Bz - uv),
minBgPanY = math.max(0, uv)
}
pf = false
return
end


if not amd and aw and aw.width and aw.width > 0 and aw.height and aw.height > 0 then
local ux, uy = aw.width, aw.height
local aRa = math.max(2.1, (ux / uy) * 1.32)
local lF = eW and math.min(bj, math.floor(aP * aRa + 0.5)) or bj
local amh = math.floor((bj - lF) * 0.5 + 0.5)
local aRb = eW and ((bj - lF) > 6) or false
q.StageX = amh

local ami = math.max(lF / ux, aP / uy)
local OQ = lF / ami
local OR = aP / ami
local aRc = math.clamp(tonumber(q.FocusY) or 0.18, 0, 1)
local aRd = math.clamp(tonumber(q.FocusX) or 0.5, 0, 1)
local aRe = math.clamp((ux - OQ) * aRd, 0, math.max(0, ux - OQ))
local aRf = math.clamp((uy - OR) * aRc, 0, math.max(0, uy - OR))

aA.ScaleType = Enum.ScaleType.Stretch
aA.ImageRectOffset = Vector2.new(aRe, aRf)
aA.ImageRectSize = Vector2.new(OQ, OR)
OH(lF, amh, aP, aRb, eW and aA.Image or nil, bj - lF)
q.Metrics = { mode = 'StaticStage', cardW = bj, stageW = lF, cardH = aP, bgW = ux, bgH = uy }
pf = false
return
end

OH(bj, 0, aP, false, nil, 0)
if aA and aA.Parent and not (q.BodyPool ~= nil) then
aA.ScaleType = Enum.ScaleType.Crop
aA.ImageRectOffset = Vector2.zero
aA.ImageRectSize = Vector2.zero
end
q.StageX = 0


if jo and eX and (alZ > 1 or ama > 1) then
local aRg = tonumber(q.AtlasCol) or 0
local aRh = tonumber(q.AtlasRow) or 0
aO.ImageRectOffset = Vector2.new(aRg * jo, aRh * eX)
aO.ImageRectSize = Vector2.new(jo, eX)
else
aO.ImageRectOffset = Vector2.zero
aO.ImageRectSize = Vector2.zero
end
local aRi = (jo and eX and eX > 0) and (jo / eX) or 0.88
local aRj = math.clamp(math.floor(jp * aRi + 0.5), 48, math.floor(bj * 0.65))
local amj = tostring(q.Side or 'Right'):lower()
aO.ScaleType = Enum.ScaleType.Fit
aO.Size = UDim2.fromOffset(aRj, jp)
if not q.UseOverlaySync then
if amj == 'left' then
aO.AnchorPoint = Vector2.new(0, 0)
aO.Position = UDim2.fromOffset(6, 0)
elseif amj == 'center' then
aO.AnchorPoint = Vector2.new(0.5, 0)
aO.Position = UDim2.new(0.5, 0, 0, 0)
else
aO.AnchorPoint = Vector2.new(1, 0)
aO.Position = UDim2.new(1, -6, 0, 0)
end
end
q.Metrics = {
mode = 'Standalone',
cardW = bj, cardH = aP, popTop = hn, totalH = jp,
fgCellW = jo or 0, fgCellH = eX or 0
}
pf = false
end
b.AddSignal(up:GetPropertyChangedSignal('AbsoluteSize'), OL)
task.defer(OL)
return OL
end

function b.CreateStatusBarsController(aRk, aRl)
local jr = he(hf.Modules.Layout).IsMobile
local BA = b.New('Frame', {
Name = 'StatusBarsHolder',
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Visible = false,
LayoutOrder = aRl or 3,
Parent = aRk
}, {
b.New('UIListLayout', {
SortOrder = Enum.SortOrder.LayoutOrder,
Padding = UDim.new(0, jr and 5 or 7)
})
})
local lG = {}
local amk = {Frame = BA, Rows = lG}

function amk:SetBars(BB)
if typeof(BB) ~= 'table' or #BB == 0 then
BA.Visible = false
return
end
BA.Visible = true
local aml = #BB
for uz = 1, aml do
local em = BB[uz]
local dy = lG[uz]
if not dy then
local OS = b.New('Frame', {
Name = 'BarRow_' .. uz,
Size = UDim2.new(1, 0, 0, jr and 22 or 25),
BackgroundTransparency = 1,
LayoutOrder = uz,
Parent = BA
})
local OT = b.New('Frame', {
Size = UDim2.new(1, 0, 0, jr and 13 or 14),
BackgroundTransparency = 1,
Parent = OS
})
local aRm = b.New('Frame', {
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = Color3.fromRGB(77, 144, 190),
Parent = OT
}, {b.New('UICorner', {CornerRadius = UDim.new(1, 0)})})
local amm = b.BindFont(b.New('TextLabel', {
Position = UDim2.fromOffset(11, 0),
Size = UDim2.new(0.58, -11, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
Text = '',
TextSize = jr and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = OT,
ThemeTag = {TextColor3 = 'Text'}
}), jr and 10 or 11, {minCap = 9, maxCap = 16})
local aRn = b.BindFont(b.New('TextLabel', {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.fromScale(1, 0),
Size = UDim2.new(0.42, 0, 1, 0),
BackgroundTransparency = 1,
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
Text = '',
TextSize = jr and 10 or 11,
TextXAlignment = Enum.TextXAlignment.Right,
TextTruncate = Enum.TextTruncate.AtEnd,
Parent = OT,
ThemeTag = {TextColor3 = 'SubText'}
}), jr and 10 or 11, {minCap = 9, maxCap = 16})
local aRo = jr and 6 or 7
local aRp = b.New('Frame', {
AnchorPoint = Vector2.new(0, 1),
Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, aRo),
BackgroundColor3 = Color3.fromRGB(22, 25, 32),
BackgroundTransparency = 0.12,
ClipsDescendants = true,
Parent = OS
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
b.New('UIStroke', {Transparency = 0.55, Thickness = 1, ThemeTag = {Color = 'InElementBorder'}})
})
local amn = b.New('UIGradient', {
Rotation = 0,
Color = ColorSequence.new(Color3.fromRGB(77, 144, 190), Color3.fromRGB(115, 185, 235))
})
local aRq = b.New('Frame', {
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BorderSizePixel = 0,
Parent = aRp
}, {
b.New('UICorner', {CornerRadius = UDim.new(1, 0)}),
amn
})
dy = {Frame = OS, Dot = aRm, Label = amm, ValueLabel = aRn, Fill = aRq, Grad = amn, RawLabel = ''}
b.BindLocale(amm, 'Text', function()
return b.TranslateRaw(dy.RawLabel)
end)
lG[uz] = dy
end
dy.Frame.Visible = true
local amo = tonumber(em.Value) or 0
local amp = math.max(0.0001, tonumber(em.Max) or 100)
local amq = em.Percent ~= nil and math.clamp(tonumber(em.Percent) or 0, 0, 1) or math.clamp(amo / amp, 0, 1)
local OU = typeof(em.Color) == 'Color3' and em.Color or Color3.fromRGB(77, 144, 190)
local aRr = typeof(em.Gradient) == 'Color3' and em.Gradient or OU:Lerp(Color3.new(1, 1, 1), 0.22)
dy.RawLabel = tostring(em.Label or em.Title or '')
dy.Label.Text = b.TranslateRaw(dy.RawLabel)
if em.ValueText ~= nil then
dy.ValueLabel.Text = b.TranslateRaw(tostring(em.ValueText))
else
dy.ValueLabel.Text = string.format('%d / %d (%d%%)', math.floor(amo + 0.5), math.floor(amp + 0.5), math.floor(amq * 100 + 0.5))
end
dy.Dot.BackgroundColor3 = OU
dy.Grad.Color = ColorSequence.new(OU, aRr)
Ax:Create(dy.Fill, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
Size = UDim2.fromScale(amq, 1)
}):Play()
end
for OV = aml + 1, #lG do
if lG[OV] and lG[OV].Frame then
lG[OV].Frame.Visible = false
end
end
end
return amk
end

return b
end)()
end,




[29] = function()
local biT, aRs, aRt = g(29)
return (function(...)
local OW
local function aRu()
if not OW then
pcall(function() OW = aRt(aRs.Parent.Creator) end)
end
return OW
end
return {
SetIcon = function(uA, eZ, pi)
if typeof(eZ) ~= 'Instance' or typeof(pi) ~= 'string' or pi == '' then
return nil
end
local hp = aRu()
if hp and hp.GetCustomIconAsset then
local BC, OX = hp.GetCustomIconAsset(pi)
if not BC then
local OY = uA[pi] or uA[pi:lower()]
if typeof(OY) == 'table' and OY.Custom then
BC, OX = hp.GetCustomIconAsset(OY.Custom)
else
local amr, OZ = math.huge, nil
local ams = pi:lower()
for uB in next, uA do
if uB ~= 'SetIcon' and typeof(uA[uB]) == 'table' then
local amt = uB:lower()
local BD, BE, js = #amt, #ams, {}
for amu = 0, BD do js[amu] = {[0] = amu} end
for amv = 0, BE do js[0][amv] = amv end
for pj = 1, BD do
for pk = 1, BE do
local aRv = (amt:sub(pj, pj) == ams:sub(pk, pk)) and 0 or 1
js[pj][pk] = math.min(js[pj - 1][pk] + 1, js[pj][pk - 1] + 1, js[pj - 1][pk - 1] + aRv)
end
end
if js[BD][BE] < amr then
amr = js[BD][BE]
OZ = uA[uB].Custom or uB
end
end
end
if OZ then
BC, OX = hp.GetCustomIconAsset(OZ)
end
end
end
eZ.ImageRectOffset = Vector2.zero
eZ.ImageRectSize = Vector2.zero
eZ.Image = BC or ''
if OX then
if hp.Registry and hp.Registry[eZ] and hp.Registry[eZ].Properties then
hp.Registry[eZ].Properties.ImageColor3 = nil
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
local amw = game:GetService'UserInputService'
local aRw = game:GetService'Workspace'

local function Pa()
local uC = aRw.CurrentCamera
if uC and uC.ViewportSize and uC.ViewportSize.X > 0 and uC.ViewportSize.Y > 0 then
return uC.ViewportSize
end
return Vector2.new(1920, 1080)
end

local function amx()
local aRx = Pa()
return (amw.TouchEnabled and not amw.KeyboardEnabled) or aRx.Y < 520
end

local ct = amx()

local function aRy(uD, amy)
local en = Pa()
local amz = typeof(amy) == 'Vector2' and amy or Vector2.new(ct and 320 or 470, ct and 240 or 380)
local uE, uF
if typeof(uD) == 'UDim2' then
uE = (uD.X.Scale * en.X) + uD.X.Offset
uF = (uD.Y.Scale * en.Y) + uD.Y.Offset
else
uE = ct and math.clamp(en.X * 0.78, 320, 620) or 470
uF = ct and math.clamp(en.Y * 0.88, 260, 420) or 380
end
if uE <= 0 then
uE = ct and math.clamp(en.X * 0.78, 320, 620) or 470
end
if uF <= 0 then
uF = ct and math.clamp(en.Y * 0.88, 260, 420) or 380
end
local aRz = math.max(260, en.X - 16)
local aRA = math.max(200, en.Y - 16)
local BF = math.min(amz.X, aRz)
local BG = math.min(amz.Y, aRA)
if ct then
BF = math.min(BF, math.max(260, math.floor(en.X * 0.65)))
BG = math.min(BG, math.max(200, math.floor(en.Y * 0.65)))
end
local aRB = math.clamp(math.floor(uE + 0.5), BF, en.X)
local aRC = math.clamp(math.floor(uF + 0.5), BG, en.Y)
return UDim2.fromOffset(aRB, aRC), Vector2.new(BF, BG)
end

return {
IsMobile = ct,
CheckIsMobile = amx,
GetViewportSize = Pa,
ResolveWindowSize = aRy,
Window = ct and {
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
Page = ct and {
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
Card = ct and {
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
Dropdown = ct and {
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
TitleBar = ct and {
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
Sidebar = ct and {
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
Notification = ct and {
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
local biU, aRD, aRE = g(31)
return (function(...)
local Pb = {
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
for _, amA in next, Pb.Names do
local Pc = aRE(aRD[amA])
Pc.Name = amA
Pb[Pc.Name] = Pc
end
return Pb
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
local biV, aRF, aRG = g(91)
return (function(...)
return aRG(aRF.Parent._Index['reselim_flipper@2.0.0']['flipper'])
end)()
end,




[92] = function()
local biW, aRH, aRI = g(92)
return (function(...)
return aRI(aRH.Parent._Index['littensy_ripple@0.9.3']['ripple'])
end)()
end,




[93] = function()
local biX, aRJ, aRK = g(93)
return (function(...)
return aRK(aRJ.Parent._Index['lucasmzreal_fastsignal@10.4.0']['fastsignal'])
end)()
end,




[96] = function()
g(96)
return (function(...)
local Pd, BH, jt, aRL = 'Non-promise value passed into %s at index %s', 'Please pass a list of promises to %s', 'Please pass a handler function to %s!', {__mode = 'k'}

local function dz(Pe)
if type(Pe) == 'function' then
return true
end
if type(Pe) == 'table' then
local amB = getmetatable(Pe)
if amB and type(rawget(amB, '__call')) == 'function' then
return true
end
end
return false
end

local function amC(amD, aRM)
local amE = {}
for _, amF in ipairs(aRM) do
amE[amF] = amF
end
return setmetatable(amE, {
__index = function(biY, aRN)
error(string.format('%s is not in %s!', aRN, amD), 2)
end,
__newindex = function()
error(string.format('Creating new members in %s is not allowed!', amD), 2)
end
})
end
local aC
do
aC = {
Kind = amC('Promise.Error.Kind', {'ExecutionError', 'AlreadyCancelled', 'NotResolvedInTime', 'TimedOut'})
}
aC.__index = aC

function aC.new(pl, aRO)
pl = pl or {}
return setmetatable({
error = tostring(pl.error) or '[This error has no error text.]',
trace = pl.trace,
context = pl.context,
kind = pl.kind,
parent = aRO,
createdTick = os.clock(),
createdTrace = ai()
}, aC)
end

function aC.is(Pf)
if type(Pf) == 'table' then
local amG = getmetatable(Pf)
if type(amG) == 'table' then
return rawget(Pf, 'error') ~= nil and type(rawget(amG, 'extend')) == 'function'
end
end
return false
end

function aC.isKind(amH, amI)
assert(amI ~= nil, 'Argument #2 to Promise.Error.isKind must not be nil')
return aC.is(amH) and amH.kind == amI
end

function aC:extend(uG)
uG = uG or {}
uG.kind = uG.kind or self.kind
return aC.new(uG, self)
end

function aC:getErrorChain()
local pm = {self}
while pm[#pm].parent do
table.insert(pm, pm[#pm].parent)
end
return pm
end

function aC:__tostring()
local amJ = {string.format('-- Promise.Error(%s) --', self.kind or '?')}
for _, Pg in ipairs(self:getErrorChain()) do
table.insert(amJ, table.concat({Pg.trace or Pg.error, Pg.context}, '\n'))
end
return table.concat(amJ, '\n')
end
end

local function fL(...)
return select('#', ...), {...}
end

local function aRP(aRQ, ...)
return aRQ, select('#', ...), {...}
end

local function aRR(amK)
assert(amK ~= nil, 'traceback is nil')
return function(BI)
if type(BI) == 'table' then
return BI
end
return aC.new {
error = BI,
kind = aC.Kind.ExecutionError,
trace = ai(tostring(BI), 2),
context = 'Promise created at:\n\n' .. amK
}
end
end

local function Ph(aRS, aRT, ...)
return aRP(xpcall(aRT, aRR(aRS), ...))
end

local function amL(aRU, aRV, aRW, aRX)
return function(...)
local aRY, aRZ, amM = Ph(aRU, aRV, ...)
if aRY then
aRW(unpack(amM, 1, aRZ))
else
aRX(amM[1])
end
end
end

local function aSa(aSb)
return next(aSb) == nil
end
local f = {
Error = aC,
Status = amC('Promise.Status', {'Started', 'Resolved', 'Rejected', 'Cancelled'}),
_getTime = os.clock,
_timeEvent = game:GetService'RunService'.Heartbeat,
_unhandledRejectionCallbacks = {}
}
f.prototype = {}
f.__index = f.prototype

function f._new(aSc, aSd, pn)
if pn ~= nil and not f.is(pn) then
error('Argument #2 to Promise.new must be a promise or nil', 2)
end
local fa = {
_thread = nil,
_source = aSc,
_status = f.Status.Started,
_values = nil,
_valuesLength = -1,
_unhandledRejection = true,
_queuedResolve = {},
_queuedReject = {},
_queuedFinally = {},
_cancellationHook = nil,
_parent = pn,
_consumers = setmetatable({}, aRL)
}
if pn and pn._status == f.Status.Started then
pn._consumers[fa] = true
end
setmetatable(fa, f)

local function aSe(...)
fa:_resolve(...)
end

local function amN(...)
fa:_reject(...)
end

local function aSf(Pi)
if Pi then
if fa._status == f.Status.Cancelled then
Pi()
else
fa._cancellationHook = Pi
end
end
return fa._status == f.Status.Cancelled
end
fa._thread = coroutine.create(function()
local aSg, _, aSh = Ph(fa._source, aSd, aSe, amN, aSf)
if not aSg then
amN(aSh[1])
end
end)
task.spawn(fa._thread)
return fa
end

function f.new(aSi)
return f._new(ai(nil, 2), aSi)
end

function f:__tostring()
return string.format('Promise(%s)', self._status)
end

function f.defer(aSj)
local amO, amP = (ai(nil, 2))
amP = f._new(amO, function(aSk, amQ, aSl)
local amR
amR = f._timeEvent:Connect(function()
amR:Disconnect()
local aSm, _, aSn = Ph(amO, aSj, aSk, amQ, aSl)
if not aSm then
amQ(aSn[1])
end
end)
end)
return amP
end
f.async = f.defer

function f.resolve(...)
local aSo, aSp = fL(...)
return f._new(ai(nil, 2), function(aSq)
aSq(unpack(aSp, 1, aSo))
end)
end

function f.reject(...)
local aSr, aSs = fL(...)
return f._new(ai(nil, 2), function(biZ, aSt)
aSt(unpack(aSs, 1, aSr))
end)
end

function f._try(aSu, aSv, ...)
local aSw, aSx = fL(...)
return f._new(aSu, function(aSy)
aSy(aSv(unpack(aSx, 1, aSw)))
end)
end

function f.try(aSz, ...)
return f._try(ai(nil, 2), aSz, ...)
end

function f._all(aSA, po, uH)
if type(po) ~= 'table' then
error(string.format(BH, 'Promise.all'), 3)
end
for aSB, aSC in pairs(po) do
if not f.is(aSC) then
error(string.format(Pd, 'Promise.all', tostring(aSB)), 3)
end
end
if #po == 0 or uH == 0 then
return f.resolve {}
end
return f._new(aSA, function(aSD, aSE, aSF)
local Pj, amS, BJ, Pk, BK = {}, {}, 0, 0, false

local function BL()
for _, aSG in ipairs(amS) do
aSG:cancel()
end
end

local function aSH(aSI, ...)
if BK then
return
end
BJ = BJ + 1
if uH == nil then
Pj[aSI] = ...
else
Pj[BJ] = ...
end
if BJ >= (uH or #po) then
BK = true
aSD(Pj)
BL()
end
end
aSF(BL)
for amT, aSJ in ipairs(po) do
amS[amT] = aSJ:andThen(function(...)
aSH(amT, ...)
end, function(...)
Pk = Pk + 1
if uH == nil or #po - Pk < uH then
BL()
BK = true
aSE(...)
end
end)
end
if BK then
BL()
end
end)
end

function f.all(aSK)
return f._all(ai(nil, 2), aSK)
end

function f.fold(amU, amV, aSL)
assert(type(amU) == 'table', 'Bad argument #1 to Promise.fold: must be a table')
assert(dz(amV), 'Bad argument #2 to Promise.fold: must be a function')
local Pl = f.resolve(aSL)
return f.each(amU, function(aSM, aSN)
Pl = Pl:andThen(function(aSO)
return amV(aSO, aSM, aSN)
end)
end):andThen(function()
return Pl
end)
end

function f.some(aSP, amW)
assert(type(amW) == 'number', 'Bad argument #2 to Promise.some: must be a number')
return f._all(ai(nil, 2), aSP, amW)
end

function f.any(aSQ)
return f._all(ai(nil, 2), aSQ, 1):andThen(function(aSR)
return aSR[1]
end)
end

function f.allSettled(uI)
if type(uI) ~= 'table' then
error(string.format(BH, 'Promise.allSettled'), 2)
end
for aSS, aST in pairs(uI) do
if not f.is(aST) then
error(string.format(Pd, 'Promise.allSettled', tostring(aSS)), 2)
end
end
if #uI == 0 then
return f.resolve {}
end
return f._new(ai(nil, 2), function(aSU, bja, aSV)
local amX, amY, Pm = {}, {}, 0

local function aSW(aSX, ...)
Pm = Pm + 1
amX[aSX] = ...
if Pm >= #uI then
aSU(amX)
end
end
aSV(function()
for _, aSY in ipairs(amY) do
aSY:cancel()
end
end)
for amZ, aSZ in ipairs(uI) do
amY[amZ] = aSZ:finally(function(...)
aSW(amZ, ...)
end)
end
end)
end

function f.race(Pn)
assert(type(Pn) == 'table', string.format(BH, 'Promise.race'))
for aTa, aTb in pairs(Pn) do
assert(f.is(aTb), string.format(Pd, 'Promise.race', tostring(aTa)))
end
return f._new(ai(nil, 2), function(aTc, ana, aTd)
local anb, anc = {}, false

local function ane()
for _, aTe in ipairs(anb) do
aTe:cancel()
end
end

local function Po(aTf)
return function(...)
ane()
anc = true
return aTf(...)
end
end
if aTd(Po(ana)) then
return
end
for aTg, aTh in ipairs(Pn) do
anb[aTg] = aTh:andThen(Po(aTc), Po(ana))
end
if anc then
ane()
end
end)
end

function f.each(anf, ang)
assert(type(anf) == 'table', string.format(BH, 'Promise.each'))
assert(dz(ang), string.format(jt, 'Promise.each'))
return f._new(ai(nil, 2), function(aTi, BM, aTj)
local anh, Pp, ani = {}, {}, false

local function uJ()
for _, aTk in ipairs(Pp) do
aTk:cancel()
end
end
aTj(function()
ani = true
uJ()
end)
local Pq = {}
for Pr, lH in ipairs(anf) do
if f.is(lH) then
if lH:getStatus() == f.Status.Cancelled then
uJ()
return BM(aC.new {
error = 'Promise is cancelled',
kind = aC.Kind.AlreadyCancelled,
                                    context = string.format([[The Promise that was part of the array at index %d passed into Promise.each was already cancelled when Promise.each began.

That Promise was created at:

%s]], Pr, lH._source)
})
elseif lH:getStatus() == f.Status.Rejected then
uJ()
return BM(select(2, lH:await()))
end
local anj = lH:andThen(function(...)
return ...
end)
table.insert(Pp, anj)
Pq[Pr] = anj
else
Pq[Pr] = lH
end
end
for ank, uK in ipairs(Pq) do
if f.is(uK) then
local anl
anl, uK = uK:await()
if not anl then
uJ()
return BM(uK)
end
end
if ani then
return
end
local anm = f.resolve(ang(uK, ank))
table.insert(Pp, anm)
local aTl, ann = anm:await()
if not aTl then
uJ()
return BM(ann)
end
anh[ank] = ann
end
aTi(anh)
end)
end

function f.is(Ps)
if type(Ps) ~= 'table' then
return false
end
local uL = getmetatable(Ps)
if uL == f then
return true
elseif uL == nil then
return dz(Ps.andThen)
elseif type(uL) == 'table' and type(rawget(uL, '__index')) == 'table' and dz(rawget(rawget(uL, '__index'), 'andThen')) then
return true
end
return false
end

function f.promisify(aTm)
return function(...)
return f._try(ai(nil, 2), aTm, ...)
end
end
do
local cQ, pp

function f.delay(uM)
assert(type(uM) == 'number', 'Bad argument #1 to Promise.delay, must be a number.')
if not (uM >= 1.6666666666666665E-2) or uM == math.huge then
uM = 1.6666666666666665E-2
end
return f._new(ai(nil, 2), function(aTn, bjb, aTo)
local ano = f._getTime()
local Pt = ano + uM
local fb = {resolve = aTn, startTime = ano, endTime = Pt}
if pp == nil then
cQ = fb
pp = f._timeEvent:Connect(function()
local aTp = f._getTime()
while cQ ~= nil and cQ.endTime < aTp do
local Pu = cQ
cQ = Pu.next
if cQ == nil then
pp:Disconnect()
pp = nil
else
cQ.previous = nil
end
Pu.resolve(f._getTime() - Pu.startTime)
end
end)
else
if cQ.endTime < Pt then
local uN = cQ
local lI = uN.next
while lI ~= nil and lI.endTime < Pt do
uN = lI
lI = uN.next
end
uN.next = fb
fb.previous = uN
if lI ~= nil then
fb.next = lI
lI.previous = fb
end
else
fb.next = cQ
cQ.previous = fb
cQ = fb
end
end
aTo(function()
local pq = fb.next
if cQ == fb then
if pq == nil then
pp:Disconnect()
pp = nil
else
pq.previous = nil
end
cQ = pq
else
local anp = fb.previous
anp.next = pq
if pq ~= nil then
pq.previous = anp
end
end
end)
end)
end
end

function f.prototype:timeout(anq, anr)
local aTq = ai(nil, 2)
return f.race {
f.delay(anq):andThen(function()
return f.reject(anr == nil and aC.new {
kind = aC.Kind.TimedOut,
error = 'Timed out',
context = string.format('Timeout of %d seconds exceeded.\n:timeout() called at:\n\n%s', anq, aTq)
} or anr)
end),
self
}
end

function f.prototype:getStatus()
return self._status
end

function f.prototype:_andThen(Pv, ans, ant)
self._unhandledRejection = false
if self._status == f.Status.Cancelled then
local anu = f.new(function() end)
anu:cancel()
return anu
end
return f._new(Pv, function(Pw, Px, aTr)
local BN = Pw
if ans then
BN = amL(Pv, ans, Pw, Px)
end
local BO = Px
if ant then
BO = amL(Pv, ant, Pw, Px)
end
if self._status == f.Status.Started then
table.insert(self._queuedResolve, BN)
table.insert(self._queuedReject, BO)
aTr(function()
if self._status == f.Status.Started then
table.remove(self._queuedResolve, table.find(self._queuedResolve, BN))
table.remove(self._queuedReject, table.find(self._queuedReject, BO))
end
end)
elseif self._status == f.Status.Resolved then
BN(unpack(self._values, 1, self._valuesLength))
elseif self._status == f.Status.Rejected then
BO(unpack(self._values, 1, self._valuesLength))
end
end, self)
end

function f.prototype:andThen(Py, Pz)
assert(Py == nil or dz(Py), string.format(jt, 'Promise:andThen'))
assert(Pz == nil or dz(Pz), string.format(jt, 'Promise:andThen'))
return self:_andThen(ai(nil, 2), Py, Pz)
end

function f.prototype:catch(PA)
assert(PA == nil or dz(PA), string.format(jt, 'Promise:catch'))
return self:_andThen(ai(nil, 2), nil, PA)
end

function f.prototype:tap(anv)
assert(dz(anv), string.format(jt, 'Promise:tap'))
return self:_andThen(ai(nil, 2), function(...)
local anw = anv(...)
if f.is(anw) then
local aTs, aTt = fL(...)
return anw:andThen(function()
return unpack(aTt, 1, aTs)
end)
end
return ...
end)
end

function f.prototype:andThenCall(anx, ...)
assert(dz(anx), string.format(jt, 'Promise:andThenCall'))
local aTu, aTv = fL(...)
return self:_andThen(ai(nil, 2), function()
return anx(unpack(aTv, 1, aTu))
end)
end

function f.prototype:andThenReturn(...)
local aTw, aTx = fL(...)
return self:_andThen(ai(nil, 2), function()
return unpack(aTx, 1, aTw)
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
for aTy in pairs(self._consumers) do
aTy:cancel()
end
self:_finalize()
end

function f.prototype:_consumerCancelled(aTz)
if self._status ~= f.Status.Started then
return
end
self._consumers[aTz] = nil
if next(self._consumers) == nil then
self:cancel()
end
end

function f.prototype:_finally(aTA, any)
self._unhandledRejection = false
local aTB = f._new(aTA, function(PB, aTC, aTD)
local PC
aTD(function()
self:_consumerCancelled(self)
if PC then
PC:cancel()
end
end)
local PD = PB
if any then
PD = function(...)
local PE = any(...)
if f.is(PE) then
PC = PE
PE:finally(function(aTE)
if aTE ~= f.Status.Rejected then
PB(self)
end
end):catch(function(...)
aTC(...)
end)
else
PB(self)
end
end
end
if self._status == f.Status.Started then
table.insert(self._queuedFinally, PD)
else
PD(self._status)
end
end)
return aTB
end

function f.prototype:finally(PF)
assert(PF == nil or dz(PF), string.format(jt, 'Promise:finally'))
return self:_finally(ai(nil, 2), PF)
end

function f.prototype:finallyCall(anz, ...)
assert(dz(anz), string.format(jt, 'Promise:finallyCall'))
local aTF, aTG = fL(...)
return self:_finally(ai(nil, 2), function()
return anz(unpack(aTG, 1, aTF))
end)
end

function f.prototype:finallyReturn(...)
local aTH, aTI = fL(...)
return self:_finally(ai(nil, 2), function()
return unpack(aTI, 1, aTH)
end)
end

function f.prototype:awaitStatus()
self._unhandledRejection = false
if self._status == f.Status.Started then
local aTJ = coroutine.running()
self:finally(function()
task.spawn(aTJ)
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

local function aTK(aTL, ...)
return aTL == f.Status.Resolved, ...
end

function f.prototype:await()
return aTK(self:awaitStatus())
end

local function aTM(aTN, ...)
if aTN ~= f.Status.Resolved then
error((...) == nil and 'Expected Promise rejected with no value.' or (...), 3)
end
return ...
end

function f.prototype:expect()
return aTM(self:awaitStatus())
end
f.prototype.awaitValue = f.prototype.expect

function f.prototype:_unwrap()
if self._status == f.Status.Started then
error('Promise has not resolved or rejected.', 2)
end
local aTO = self._status == f.Status.Resolved
return aTO, unpack(self._values, 1, self._valuesLength)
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
                        local aTP = string.format([[When returning a Promise from andThen, extra arguments are discarded! See:

%s]], self._source)
warn(aTP)
end
local BP = ...
local BQ = BP:andThen(function(...)
self:_resolve(...)
end, function(...)
local PG = BP._values[1]
if BP._error then
PG = aC.new {
error = BP._error,
kind = aC.Kind.ExecutionError,
context = [=[[No stack trace available as this Promise originated from an older version of the Promise library (< v2)]]=]
}
end
if aC.isKind(PG, aC.Kind.ExecutionError) then
return self:_reject(PG:extend {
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
if BQ._status == f.Status.Cancelled then
self:cancel()
elseif BQ._status == f.Status.Started then
self._parent = BQ
BQ._consumers[self] = true
end
return
end
self._status = f.Status.Resolved
self._valuesLength, self._values = fL(...)
for _, aTQ in ipairs(self._queuedResolve) do
coroutine.wrap(aTQ)(...)
end
self:_finalize()
end

function f.prototype:_reject(...)
if self._status ~= f.Status.Started then
return
end
self._status = f.Status.Rejected
self._valuesLength, self._values = fL(...)
if not aSa(self._queuedReject) then
for _, aTR in ipairs(self._queuedReject) do
coroutine.wrap(aTR)(...)
end
else
local aTS = tostring((...))
coroutine.wrap(function()
f._timeEvent:Wait()
if not self._unhandledRejection then
return
end
local aTT = string.format('Unhandled Promise rejection:\n\n%s\n\n%s', aTS, self._source)
for _, aTU in ipairs(f._unhandledRejectionCallbacks) do
task.spawn(aTU, self, unpack(self._values, 1, self._valuesLength))
end
if f.TEST then
return
end
warn(aTT)
end)()
end
self:_finalize()
end

function f.prototype:_finalize()
for _, aTV in ipairs(self._queuedFinally) do
coroutine.wrap(aTV)(self._status)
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

function f.prototype:now(anA)
local anB = ai(nil, 2)
if self._status == f.Status.Resolved then
return self:_andThen(anB, function(...)
return ...
end)
else
return f.reject(anA == nil and aC.new {
kind = aC.Kind.NotResolvedInTime,
error = 'This Promise was not resolved in time for :now()',
context = ':now() was called at:\n\n' .. anB
} or anA)
end
end

function f.retry(PH, PI, ...)
assert(dz(PH), 'Parameter #1 to Promise.retry must be a function')
assert(type(PI) == 'number', 'Parameter #2 to Promise.retry must be a number')
local aTW, aTX = {...}, select('#', ...)
return f.resolve(PH(...)):catch(function(...)
if PI > 0 then
return f.retry(PH, PI - 1, unpack(aTW, 1, aTX))
else
return f.reject(...)
end
end)
end

function f.retryWithDelay(PJ, PK, PL, ...)
assert(dz(PJ), 'Parameter #1 to Promise.retry must be a function')
assert(type(PK) == 'number', 'Parameter #2 (times) to Promise.retry must be a number')
assert(type(PL) == 'number', 'Parameter #3 (seconds) to Promise.retry must be a number')
local aTY, aTZ = {...}, select('#', ...)
return f.resolve(PJ(...)):catch(function(...)
if PK > 0 then
f.delay(PL):await()
return f.retryWithDelay(PJ, PK - 1, PL, unpack(aTY, 1, aTZ))
else
return f.reject(...)
end
end)
end

function f.fromEvent(aUa, PM)
PM = PM or function()
return true
end
return f._new(ai(nil, 2), function(aUb, bjc, aUc)
local anC, uO = false

local function PN()
uO:Disconnect()
uO = nil
end
uO = aUa:Connect(function(...)
local anD = PM(...)
if anD == true then
aUb(...)
if uO then
PN()
else
anC = true
end
elseif type(anD) ~= 'boolean' then
error'Promise.fromEvent predicate should always return a boolean'
end
end)
if anC and uO then
return PN()
end
aUc(PN)
end)
end

function f.onUnhandledRejection(anE)
table.insert(f._unhandledRejectionCallbacks, anE)
return function()
local anF = table.find(f._unhandledRejectionCallbacks, anE)
if anF then
table.remove(f._unhandledRejectionCallbacks, anF)
end
end
end
return f
end)()
end,




[97] = function()
local bjd, aUd, aUe = g(97)
return (function(...)
return function()
local a = aUe(aUd.Parent)
a.TEST = true
local anG = Instance.new'BindableEvent'
a._timeEvent = anG.Event
local cu
do
local PO = 0
a._getTime = function()
return PO
end

function cu(BR)
BR = BR or (1.6666666666666665E-2)
PO = PO + BR
anG:Fire(BR)
end
end

local function lJ(...)
local aUf = select('#', ...)
return aUf, {...}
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
local aUg, PP = a.new(function(bje, aUh)
aUh(1, 2)
end), 0

local function aUi(aUj, aUk, aUl)
PP += 1
expect(aUj).to.equal(aUg)
expect(aUk).to.equal(1)
expect(aUl).to.equal(2)
end
local aUm = a.onUnhandledRejection(aUi)
cu()
expect(PP).to.equal(1)
aUm()
a.new(function(bjf, aUn)
aUn(3, 4)
end)
cu()
expect(PP).to.equal(1)
end)
end)
describe('Promise.new', function()
it('should instantiate with a callback', function()
local aUo = a.new(function() end)
expect(aUo).to.be.ok()
end)
it('should invoke the given callback with resolve and reject', function()
local PQ, anH, anI = 0
local anJ = a.new(function(aUp, aUq)
PQ = PQ + 1
anH = aUp
anI = aUq
end)
expect(anJ).to.be.ok()
expect(PQ).to.equal(1)
expect(anH).to.be.a'function'
expect(anI).to.be.a'function'
expect(anJ:getStatus()).to.equal(a.Status.Started)
end)
it('should resolve promises on resolve()', function()
local PR = 0
local anK = a.new(function(aUr)
PR = PR + 1
aUr()
end)
expect(anK).to.be.ok()
expect(PR).to.equal(1)
expect(anK:getStatus()).to.equal(a.Status.Resolved)
end)
it('should reject promises on reject()', function()
local PS = 0
local anL = a.new(function(bjg, aUs)
PS = PS + 1
aUs()
end)
expect(anL).to.be.ok()
expect(PS).to.equal(1)
expect(anL:getStatus()).to.equal(a.Status.Rejected)
end)
it('should reject on error in callback', function()
local PT = 0
local uP = a.new(function()
PT = PT + 1
error'hahah'
end)
expect(uP).to.be.ok()
expect(PT).to.equal(1)
expect(uP:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(uP._values[1]):find'hahah').to.be.ok()
expect(tostring(uP._values[1]):find'init.spec').to.be.ok()
expect(tostring(uP._values[1]):find'runExecutor').to.be.ok()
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
local anM = Instance.new'BindableEvent'
local PU = a.new(function(aUt)
anM.Event:Wait()
aUt(5)
end)
expect(PU:getStatus()).to.equal(a.Status.Started)
anM:Fire()
expect(PU:getStatus()).to.equal(a.Status.Resolved)
expect(PU._values[1]).to.equal(5)
end)
it('should preserve stack traces of resolve-chained promises', function()
local function aUu(aUv)
error(aUv)
end
local anN = a.new(function(aUw)
aUw(a.new(function()
aUu'sample text'
end))
end)
expect(anN:getStatus()).to.equal(a.Status.Rejected)
local uQ = tostring(anN._values[1])
expect(uQ:find'sample text').to.be.ok()
expect(uQ:find'nestedCall').to.be.ok()
expect(uQ:find'runExecutor').to.be.ok()
expect(uQ:find'runPlanNode').to.be.ok()
expect(uQ:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
end)
it('should report errors from Promises with _error (< v2)', function()
local anO = a.reject()
anO._error = 'Sample error'
local anP = a.resolve():andThenReturn(anO)
expect(anP:getStatus()).to.equal(a.Status.Rejected)
local PV = tostring(anP._values[1])
expect(PV:find'Sample error').to.be.ok()
expect(PV:find[[...Rejected because it was chained to the following Promise, which encountered an error:]]).to.be.ok()
expect(PV:find'%[No stack trace available').to.be.ok()
end)
it('should allow callable tables', function()
local aUx, anQ = a.new(setmetatable({}, {
__call = function(bjh, aUy)
aUy(1)
end
})), false
aUx:andThen(setmetatable({}, {
__call = function(bji, aUz)
expect(aUz).to.equal(1)
anQ = true
end
}))
expect(anQ).to.equal(true)
end)
itSKIP('should close the thread after resolve', function()
local PW = 0
a.new(function(aUA)
PW += 1
aUA()
a.delay(1):await()
PW += 1
end)
task.wait(1)
expect(PW).to.equal(1)
end)
end)
describe('Promise.defer', function()
it('should execute after the time event', function()
local uR = 0
local anR = a.defer(function(anS, aUB, aUC, aUD)
expect(type(anS)).to.equal'function'
expect(type(aUB)).to.equal'function'
expect(type(aUC)).to.equal'function'
expect(type(aUD)).to.equal'nil'
uR = uR + 1
anS'foo'
end)
expect(uR).to.equal(0)
expect(anR:getStatus()).to.equal(a.Status.Started)
cu()
expect(uR).to.equal(1)
expect(anR:getStatus()).to.equal(a.Status.Resolved)
cu()
expect(uR).to.equal(1)
end)
end)
describe('Promise.delay', function()
it('should schedule promise resolution', function()
local PX = a.delay(1)
expect(PX:getStatus()).to.equal(a.Status.Started)
cu()
expect(PX:getStatus()).to.equal(a.Status.Started)
cu(1)
expect(PX:getStatus()).to.equal(a.Status.Resolved)
end)
it('should allow for delays to be cancelled', function()
local BS = a.delay(2)
a.delay(1):andThen(function()
BS:cancel()
end)
expect(BS:getStatus()).to.equal(a.Status.Started)
cu()
expect(BS:getStatus()).to.equal(a.Status.Started)
cu(1)
expect(BS:getStatus()).to.equal(a.Status.Cancelled)
cu(1)
end)
end)
describe('Promise.resolve', function()
it('should immediately resolve with a value', function()
local BT = a.resolve(5, 6)
expect(BT).to.be.ok()
expect(BT:getStatus()).to.equal(a.Status.Resolved)
expect(BT._values[1]).to.equal(5)
expect(BT._values[2]).to.equal(6)
end)
it('should chain onto passed promises', function()
local PY = a.resolve(a.new(function(bjj, aUE)
aUE(7)
end))
expect(PY).to.be.ok()
expect(PY:getStatus()).to.equal(a.Status.Rejected)
expect(PY._values[1]).to.equal(7)
end)
end)
describe('Promise.reject', function()
it('should immediately reject with a value', function()
local BU = a.reject(6, 7)
expect(BU).to.be.ok()
expect(BU:getStatus()).to.equal(a.Status.Rejected)
expect(BU._values[1]).to.equal(6)
expect(BU._values[2]).to.equal(7)
end)
it('should pass a promise as-is as an error', function()
local anT = a.new(function(aUF)
aUF(6)
end)
local PZ = a.reject(anT)
expect(PZ).to.be.ok()
expect(PZ:getStatus()).to.equal(a.Status.Rejected)
expect(PZ._values[1]).to.equal(anT)
end)
end)
describe('Promise:andThen', function()
it('should allow yielding', function()
local anU = Instance.new'BindableEvent'
local Qa = a.resolve():andThen(function()
anU.Event:Wait()
return 5
end)
expect(Qa:getStatus()).to.equal(a.Status.Started)
anU:Fire()
expect(Qa:getStatus()).to.equal(a.Status.Resolved)
expect(Qa._values[1]).to.equal(5)
end)
it('should run andThens on a new thread', function()
local aUG, anV = (Instance.new'BindableEvent')
local Qb = a.new(function(aUH)
anV = aUH
end)
local aUI, anW = Qb:andThen(function()
aUG.Event:Wait()
return 5
end), Qb:andThen(function()
return 'foo'
end)
expect(Qb:getStatus()).to.equal(a.Status.Started)
anV()
expect(anW:getStatus()).to.equal(a.Status.Resolved)
expect(anW._values[1]).to.equal'foo'
expect(aUI:getStatus()).to.equal(a.Status.Started)
end)
it('should chain onto resolved promises', function()
local Qc, Qd, uS, anX, anY = 0, 0, (a.resolve(5))
local BV = uS:andThen(function(...)
anY, anX = lJ(...)
Qc = Qc + 1
end, function()
Qd = Qd + 1
end)
expect(Qd).to.equal(0)
expect(Qc).to.equal(1)
expect(anY).to.equal(1)
expect(anX[1]).to.equal(5)
expect(uS).to.be.ok()
expect(uS:getStatus()).to.equal(a.Status.Resolved)
expect(uS._values[1]).to.equal(5)
expect(BV).to.be.ok()
expect(BV).never.to.equal(uS)
expect(BV:getStatus()).to.equal(a.Status.Resolved)
expect(#BV._values).to.equal(0)
end)
it('should chain onto rejected promises', function()
local Qe, Qf, uT, anZ, aoa = 0, 0, (a.reject(5))
local BW = uT:andThen(function(...)
Qf = Qf + 1
end, function(...)
aoa, anZ = lJ(...)
Qe = Qe + 1
end)
expect(Qf).to.equal(0)
expect(Qe).to.equal(1)
expect(aoa).to.equal(1)
expect(anZ[1]).to.equal(5)
expect(uT).to.be.ok()
expect(uT:getStatus()).to.equal(a.Status.Rejected)
expect(uT._values[1]).to.equal(5)
expect(BW).to.be.ok()
expect(BW).never.to.equal(uT)
expect(BW:getStatus()).to.equal(a.Status.Resolved)
expect(#BW._values).to.equal(0)
end)
it('should reject on error in callback', function()
local Qg = 0
local uU = a.resolve(1):andThen(function()
Qg = Qg + 1
error'hahah'
end)
expect(uU).to.be.ok()
expect(Qg).to.equal(1)
expect(uU:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(uU._values[1]):find'hahah').to.be.ok()
expect(tostring(uU._values[1]):find'init.spec').to.be.ok()
expect(tostring(uU._values[1]):find'runExecutor').to.be.ok()
end)
it('should chain onto asynchronously resolved promises', function()
local BX, BY, aob, aoc, aod = 0, 0
local uV = a.new(function(aUJ)
aod = aUJ
end)
local BZ = uV:andThen(function(...)
aob = {...}
aoc = select('#', ...)
BX = BX + 1
end, function()
BY = BY + 1
end)
expect(BX).to.equal(0)
expect(BY).to.equal(0)
aod(6)
expect(BY).to.equal(0)
expect(BX).to.equal(1)
expect(aoc).to.equal(1)
expect(aob[1]).to.equal(6)
expect(uV).to.be.ok()
expect(uV:getStatus()).to.equal(a.Status.Resolved)
expect(uV._values[1]).to.equal(6)
expect(BZ).to.be.ok()
expect(BZ).never.to.equal(uV)
expect(BZ:getStatus()).to.equal(a.Status.Resolved)
expect(#BZ._values).to.equal(0)
end)
it('should chain onto asynchronously rejected promises', function()
local Ca, Cb, aoe, aof, aog = 0, 0
local uW = a.new(function(bjk, aUK)
aog = aUK
end)
local Cc = uW:andThen(function()
Cb = Cb + 1
end, function(...)
aoe = {...}
aof = select('#', ...)
Ca = Ca + 1
end)
expect(Ca).to.equal(0)
expect(Cb).to.equal(0)
aog(6)
expect(Cb).to.equal(0)
expect(Ca).to.equal(1)
expect(aof).to.equal(1)
expect(aoe[1]).to.equal(6)
expect(uW).to.be.ok()
expect(uW:getStatus()).to.equal(a.Status.Rejected)
expect(uW._values[1]).to.equal(6)
expect(Cc).to.be.ok()
expect(Cc).never.to.equal(uW)
expect(Cc:getStatus()).to.equal(a.Status.Resolved)
expect(#Cc._values).to.equal(0)
end)
it('should propagate errors through multiple levels', function()
local aoh, aoi, aoj
a.new(function(bjl, aUL)
aUL(1, 2, 3)
end):andThen(function() end):catch(function(aUM, aUN, aUO)
aoh, aoi, aoj = aUM, aUN, aUO
end)
expect(aoh).to.equal(1)
expect(aoi).to.equal(2)
expect(aoj).to.equal(3)
end)
it([[should not call queued callbacks from a cancelled sub-promise]], function()
local Qh, aok = 0
local aol = a.new(function(aUP)
aok = aUP
end)
aol:andThen(function()
Qh += 1
end)
aol:andThen(function()
Qh += 1
end):cancel()
aok'foo'
expect(Qh).to.equal(1)
end)
end)
describe('Promise:cancel', function()
it([[should mark promises as cancelled and not resolve or reject them]], function()
local Qi, Qj = 0, 0
local Qk = a.new(function() end):andThen(function()
Qi = Qi + 1
end):finally(function()
Qj = Qj + 1
end)
Qk:cancel()
Qk:cancel()
expect(Qi).to.equal(0)
expect(Qj).to.equal(1)
expect(Qk:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should call the cancellation hook once', function()
local Ql = 0
local aom = a.new(function(bjm, bjn, aUQ)
aUQ(function()
Ql = Ql + 1
end)
end)
aom:cancel()
aom:cancel()
expect(Ql).to.equal(1)
end)
it('should propagate cancellations', function()
local uX = a.new(function() end)
local Cd, Ce = uX:andThen(), uX:andThen()
expect(uX:getStatus()).to.equal(a.Status.Started)
expect(Cd:getStatus()).to.equal(a.Status.Started)
expect(Ce:getStatus()).to.equal(a.Status.Started)
Cd:cancel()
expect(uX:getStatus()).to.equal(a.Status.Started)
expect(Cd:getStatus()).to.equal(a.Status.Cancelled)
expect(Ce:getStatus()).to.equal(a.Status.Started)
Ce:cancel()
expect(uX:getStatus()).to.equal(a.Status.Cancelled)
expect(Cd:getStatus()).to.equal(a.Status.Cancelled)
expect(Ce:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should affect downstream promises', function()
local aon = a.new(function() end)
local aUR = aon:andThen()
aon:cancel()
expect(aUR:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should track consumers', function()
local aUS, aoo = a.new(function() end), a.resolve()
local Qm = aoo:andThen(function()
return aUS
end)
local Cf = a.new(function(aUT)
aUT(Qm)
end)
local aop = Cf:andThen(function() end)
expect(Qm._parent).to.never.equal(aoo)
expect(Cf._parent).to.never.equal(Qm)
expect(Cf._consumers[aop]).to.be.ok()
expect(aop._parent).to.equal(Cf)
end)
it('should cancel resolved pending promises', function()
local aoq = a.new(function() end)
local aor = a.new(function(aUU)
aUU(aoq)
end):finally(function() end)
aor:cancel()
expect(aoq._status).to.equal(a.Status.Cancelled)
expect(aor._status).to.equal(a.Status.Cancelled)
end)
it('should close the promise thread', function()
local Qn = 0
local aUV = a.new(function()
Qn += 1
a.delay(1):await()
Qn += 1
end)
aUV:cancel()
cu(2)
expect(Qn).to.equal(1)
end)
end)
describe('Promise:finally', function()
it('should be called upon resolve, reject, or cancel', function()
local Qo = 0

local function uY()
Qo = Qo + 1
end
a.new(function(aUW, bjo)
aUW()
end):finally(uY)
a.resolve():andThen(function() end):finally(uY):finally(uY)
a.reject():finally(uY)
local aUX = a.new(function() end):finally(uY)
aUX:cancel()
expect(Qo).to.equal(5)
end)
it('should not forward return values', function()
local aos
a.resolve(2):finally(function()
return 1
end):andThen(function(aUY)
aos = aUY
end)
expect(aos).to.equal(2)
end)
it('should not consume rejections', function()
local aot, aou = false, false
a.reject(5):finally(function()
return 42
end):andThen(function()
aou = true
end):catch(function(aUZ)
aot = true
expect(aUZ).to.equal(5)
end)
expect(aot).to.equal(true)
expect(aou).to.equal(false)
end)
it('should wait for returned promises', function()
local aov
local Qp = a.reject'foo':finally(function()
return a.new(function(aVa)
aov = aVa
end)
end)
expect(Qp:getStatus()).to.equal(a.Status.Started)
aov()
expect(Qp:getStatus()).to.equal(a.Status.Rejected)
local _, aVb = Qp:_unwrap()
expect(aVb).to.equal'foo'
end)
it("should reject with a returned rejected promise's value", function()
local aow
local Qq = a.reject'foo':finally(function()
return a.new(function(bjp, aVc)
aow = aVc
end)
end)
expect(Qq:getStatus()).to.equal(a.Status.Started)
aow'bar'
expect(Qq:getStatus()).to.equal(a.Status.Rejected)
local _, aVd = Qq:_unwrap()
expect(aVd).to.equal'bar'
end)
it('should reject when handler errors', function()
local aox = {}
local aVe = a.reject'bar':finally(function()
error(aox)
end)
local aVf, aVg = aVe:_unwrap()
expect(aVf).to.equal(false)
expect(aVg).to.equal(aox)
end)
it('should not prevent cancellation', function()
local Qr, aoy = a.new(function() end), false
Qr:finally(function()
aoy = true
end)
local aVh = Qr:andThen(function() end)
aVh:cancel()
expect(Qr:getStatus()).to.equal(a.Status.Cancelled)
expect(aoy).to.equal(true)
end)
it('should propagate cancellation downwards', function()
local aoz, aVi, Qs = false, false, a.new(function() end)
local aVj = Qs:finally(function()
aoz = true
end)
Qs:cancel()
expect(Qs:getStatus()).to.equal(a.Status.Cancelled)
expect(aVj:getStatus()).to.equal(a.Status.Cancelled)
expect(aoz).to.equal(true)
expect(aVi).to.equal(false)
end)
it('should propagate cancellation upwards', function()
local aoA, aVk, aoB = false, false, a.new(function() end)
local aoC = aoB:finally(function()
aoA = true
end)
aoC:cancel()
expect(aoB:getStatus()).to.equal(a.Status.Cancelled)
expect(aoC:getStatus()).to.equal(a.Status.Cancelled)
expect(aoA).to.equal(true)
expect(aVk).to.equal(false)
end)
it('should cancel returned promise if cancelled', function()
local aoD = a.new(function() end)
local aVl = a.resolve():finally(function()
return aoD
end)
aVl:cancel()
expect(aoD:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.all', function()
it('should error if given something other than a table', function()
expect(function()
a.all(1)
end).to.throw()
end)
it([[should resolve instantly with an empty table if given no promises]], function()
local aoE = a.all {}
local aVm, aoF = aoE:_unwrap()
expect(aVm).to.equal(true)
expect(aoE:getStatus()).to.equal(a.Status.Resolved)
expect(aoF).to.be.a'table'
expect(next(aoF)).to.equal(nil)
end)
it('should error if given non-promise values', function()
expect(function()
a.all {{}, {}, {}}
end).to.throw()
end)
it([[should wait for all promises to be resolved and return their values]], function()
local aoG, aoH, aoI = {}, lJ(1, 'A string', nil, false)
local Qt = {}
for Qu = 1, aoH do
Qt[Qu] = a.new(function(aVn)
aoG[Qu] = {aVn, aoI[Qu]}
end)
end
local aoJ = a.all(Qt)
for _, aoK in ipairs(aoG) do
expect(aoJ:getStatus()).to.equal(a.Status.Started)
aoK[1](aoK[2])
end
local aoL, aVo = lJ(aoJ:_unwrap())
local aVp, Qv = unpack(aVo, 1, aoL)
expect(aoL).to.equal(2)
expect(aVp).to.equal(true)
expect(Qv).to.be.a'table'
expect(#Qv).to.equal(#Qt)
for aoM = 1, aoH do
expect(Qv[aoM]).to.equal(aoI[aoM])
end
end)
it('should reject if any individual promise rejected', function()
local aoN, aoO
local aVq, aoP = a.new(function(bjq, aVr)
aoN = aVr
end), a.new(function(aVs)
aoO = aVs
end)
local aoQ = a.all {aVq, aoP}
expect(aoQ:getStatus()).to.equal(a.Status.Started)
aoN('baz', 'qux')
aoO('foo', 'bar')
local aoR, aVt = lJ(aoQ:_unwrap())
local aVu, aVv, aVw = unpack(aVt, 1, aoR)
expect(aoR).to.equal(3)
expect(aVu).to.equal(false)
expect(aVv).to.equal'baz'
expect(aVw).to.equal'qux'
expect(aoP:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should not resolve if resolved after rejecting', function()
local aoS, aoT
local aVx, aVy = a.new(function(bjr, aVz)
aoS = aVz
end), a.new(function(aVA)
aoT = aVA
end)
local aoU = a.all {aVx, aVy}
expect(aoU:getStatus()).to.equal(a.Status.Started)
aoS('baz', 'qux')
aoT('foo', 'bar')
local aoV, aVB = lJ(aoU:_unwrap())
local aVC, aVD, aVE = unpack(aVB, 1, aoV)
expect(aoV).to.equal(3)
expect(aVC).to.equal(false)
expect(aVD).to.equal'baz'
expect(aVE).to.equal'qux'
end)
it('should only reject once', function()
local aoW, aoX
local aVF, aVG = a.new(function(bjs, aVH)
aoW = aVH
end), a.new(function(bjt, aVI)
aoX = aVI
end)
local Qw = a.all {aVF, aVG}
expect(Qw:getStatus()).to.equal(a.Status.Started)
aoW('foo', 'bar')
expect(Qw:getStatus()).to.equal(a.Status.Rejected)
aoX('baz', 'qux')
local aoY, aVJ = lJ(Qw:_unwrap())
local aVK, aVL, aVM = unpack(aVJ, 1, aoY)
expect(aoY).to.equal(3)
expect(aVK).to.equal(false)
expect(aVL).to.equal'foo'
expect(aVM).to.equal'bar'
end)
it('should error if a non-array table is passed in', function()
local aVN, aVO = pcall(function()
a.all(a.new(function() end))
end)
expect(aVN).to.be.ok()
expect(aVO:find'Non%-promise').to.be.ok()
end)
it('should cancel pending promises if one rejects', function()
local aoZ = a.new(function() end)
expect(a.all {a.resolve(), a.reject(), aoZ}:getStatus()).to.equal(a.Status.Rejected)
expect(aoZ:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should cancel promises if it is cancelled', function()
local apa = a.new(function() end)
apa:andThen(function() end)
local Cg = {a.new(function() end), a.new(function() end), apa}
a.all(Cg):cancel()
expect(Cg[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cg[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cg[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.fold', function()
it([[should return the initial value in a promise when the list is empty]], function()
local apb = {}
local Qx = a.fold({}, function()
error'should not be called'
end, apb)
expect(a.is(Qx)).to.equal(true)
expect(Qx:getStatus()).to.equal(a.Status.Resolved)
expect(Qx:expect()).to.equal(apb)
end)
it('should accept promises in the list', function()
local apc
local Qy = a.fold({
a.new(function(aVP)
apc = aVP
end),
2,
3
}, function(aVQ, aVR)
return aVQ + aVR
end, 0)
apc(1)
expect(a.is(Qy)).to.equal(true)
expect(Qy:getStatus()).to.equal(a.Status.Resolved)
expect(Qy:expect()).to.equal(6)
end)
it([[should always return a promise even if the list or reducer don't use them]], function()
local Ch = a.fold({1, 2, 3}, function(apd, ape, aVS)
if aVS == 2 then
return a.delay(1):andThenReturn(apd + ape)
else
return apd + ape
end
end, 0)
expect(a.is(Ch)).to.equal(true)
expect(Ch:getStatus()).to.equal(a.Status.Started)
cu(2)
expect(Ch:getStatus()).to.equal(a.Status.Resolved)
expect(Ch:expect()).to.equal(6)
end)
it('should return the first rejected promise', function()
local apf = 'foo'
local apg = a.fold({1, 2, 3}, function(aVT, aVU, aVV)
if aVV == 2 then
return a.reject(apf)
else
return aVT + aVU
end
end, 0)
expect(a.is(apg)).to.equal(true)
local aVW, aVX = apg:awaitStatus()
expect(aVW).to.equal(a.Status.Rejected)
expect(aVX).to.equal(apf)
end)
it('should return the first canceled promise', function()
local Qz
local QA = a.fold({1, 2, 3}, function(aph, api, apj)
if apj == 1 then
return aph + api
elseif apj == 2 then
Qz = a.delay(1):andThenReturn(aph + api)
return Qz
else
error'this should not run if the promise is cancelled'
end
end, 0)
expect(a.is(QA)).to.equal(true)
expect(QA:getStatus()).to.equal(a.Status.Started)
Qz:cancel()
expect(QA:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.race', function()
it('should resolve with the first settled value', function()
local aVY = a.race {a.resolve(1), a.resolve(2)}:andThen(function(aVZ)
expect(aVZ).to.equal(1)
end)
expect(aVY:getStatus()).to.equal(a.Status.Resolved)
end)
it('should cancel other promises', function()
local apk = a.new(function() end)
apk:andThen(function() end)
local Ci = {
apk,
a.new(function() end),
a.new(function(aWa)
aWa(2)
end)
}
local apl = a.race(Ci)
expect(apl:getStatus()).to.equal(a.Status.Resolved)
expect(apl._values[1]).to.equal(2)
expect(Ci[1]:getStatus()).to.equal(a.Status.Started)
expect(Ci[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Ci[3]:getStatus()).to.equal(a.Status.Resolved)
local apm = a.new(function() end)
expect(a.race {a.reject(), a.resolve(), apm}:getStatus()).to.equal(a.Status.Rejected)
expect(apm:getStatus()).to.equal(a.Status.Cancelled)
end)
it('should error if a non-array table is passed in', function()
local aWb, aWc = pcall(function()
a.race(a.new(function() end))
end)
expect(aWb).to.be.ok()
expect(aWc:find'Non%-promise').to.be.ok()
end)
it('should cancel promises if it is cancelled', function()
local apn = a.new(function() end)
apn:andThen(function() end)
local Cj = {a.new(function() end), a.new(function() end), apn}
a.race(Cj):cancel()
expect(Cj[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cj[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cj[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise.promisify', function()
it('should wrap functions', function()
local function aWd(aWe)
return aWe + 1
end
local aWf = a.promisify(aWd)
local apo = aWf(1)
local aWg, aWh = apo:_unwrap()
expect(aWg).to.equal(true)
expect(apo:getStatus()).to.equal(a.Status.Resolved)
expect(aWh).to.equal(2)
end)
it('should catch errors after a yield', function()
local app = Instance.new'BindableEvent'
local aWi = a.promisify(function()
app.Event:Wait()
error'errortext'
end)
local QB = aWi()
expect(QB:getStatus()).to.equal(a.Status.Started)
app:Fire()
expect(QB:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(QB._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise.tap', function()
it('should thread through values', function()
local apq, apr
a.resolve(1):andThen(function(aWj)
return aWj + 1
end):tap(function(aps)
apq = aps
return aps + 1
end):andThen(function(aWk)
apr = aWk
end)
expect(apq).to.equal(2)
expect(apr).to.equal(2)
end)
it('should chain onto promises', function()
local apt, QC
local apu = a.resolve(1):tap(function()
return a.new(function(aWl)
apt = aWl
end)
end):andThen(function(aWm)
QC = aWm
end)
expect(apu:getStatus()).to.equal(a.Status.Started)
expect(QC).to.never.be.ok()
apt(1)
expect(apu:getStatus()).to.equal(a.Status.Resolved)
expect(QC).to.equal(1)
end)
end)
describe('Promise.try', function()
it('should catch synchronous errors', function()
local apv
a.try(function()
error'errortext'
end):catch(function(aWn)
apv = tostring(aWn)
end)
expect(apv:find'errortext').to.be.ok()
end)
it('should reject with error objects', function()
local apw = {}
local aWo, aWp = a.try(function()
error(apw)
end):_unwrap()
expect(aWo).to.equal(false)
expect(aWp).to.equal(apw)
end)
it('should catch asynchronous errors', function()
local apx = Instance.new'BindableEvent'
local QD = a.try(function()
apx.Event:Wait()
error'errortext'
end)
expect(QD:getStatus()).to.equal(a.Status.Started)
apx:Fire()
expect(QD:getStatus()).to.equal(a.Status.Rejected)
expect(tostring(QD._values[1]):find'errortext').to.be.ok()
end)
end)
describe('Promise:andThenReturn', function()
it('should return the given values', function()
local apy, apz
a.resolve():andThenReturn(1, 2):andThen(function(aWq, aWr)
apy = aWq
apz = aWr
end)
expect(apy).to.equal(1)
expect(apz).to.equal(2)
end)
end)
describe('Promise:andThenCall', function()
it('should call the given function with arguments', function()
local apA, apB
a.resolve():andThenCall(function(aWs, aWt)
apA = aWs
apB = aWt
end, 3, 4)
expect(apA).to.equal(3)
expect(apB).to.equal(4)
end)
end)
describe('Promise.some', function()
it('should resolve once the goal is reached', function()
local QE = a.some({a.resolve(1), a.reject(), a.resolve(2)}, 2)
expect(QE:getStatus()).to.equal(a.Status.Resolved)
expect(QE._values[1][1]).to.equal(1)
expect(QE._values[1][2]).to.equal(2)
end)
it("should error if the goal can't be reached", function()
expect(a.some({a.resolve(), a.reject()}, 2):getStatus()).to.equal(a.Status.Rejected)
local apC
local QF = a.some({
a.resolve(),
a.new(function(bju, aWu)
apC = aWu
end)
}, 2)
expect(QF:getStatus()).to.equal(a.Status.Started)
apC'foo'
expect(QF:getStatus()).to.equal(a.Status.Rejected)
expect(QF._values[1]).to.equal'foo'
end)
it('should cancel pending Promises once the goal is reached', function()
local QG, apD = (a.new(function() end))
local QH = a.new(function(aWv)
apD = aWv
end)
local apE = a.some({QG, QH, a.resolve()}, 2)
expect(apE:getStatus()).to.equal(a.Status.Started)
expect(QG:getStatus()).to.equal(a.Status.Started)
expect(QH:getStatus()).to.equal(a.Status.Started)
apD()
expect(apE:getStatus()).to.equal(a.Status.Resolved)
expect(QG:getStatus()).to.equal(a.Status.Cancelled)
expect(QH:getStatus()).to.equal(a.Status.Resolved)
end)
it('should error if passed a non-number', function()
expect(function()
a.some({}, 'non-number')
end).to.throw()
end)
it('should return an empty array if amount is 0', function()
local apF = a.some({a.resolve(2)}, 0)
expect(apF:getStatus()).to.equal(a.Status.Resolved)
expect(#apF._values[1]).to.equal(0)
end)
it('should not return extra values', function()
local Ck = a.some({a.resolve(1), a.resolve(2), a.resolve(3), a.resolve(4)}, 2)
expect(Ck:getStatus()).to.equal(a.Status.Resolved)
expect(#Ck._values[1]).to.equal(2)
expect(Ck._values[1][1]).to.equal(1)
expect(Ck._values[1][2]).to.equal(2)
end)
it('should cancel promises if it is cancelled', function()
local apG = a.new(function() end)
apG:andThen(function() end)
local Cl = {a.new(function() end), a.new(function() end), apG}
a.some(Cl, 3):cancel()
expect(Cl[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cl[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cl[3]:getStatus()).to.equal(a.Status.Started)
end)
describe('Promise.any', function()
it('should return the value directly', function()
local apH = a.any {a.reject(), a.reject(), a.resolve(1)}
expect(apH:getStatus()).to.equal(a.Status.Resolved)
expect(apH._values[1]).to.equal(1)
end)
it('should error if all are rejected', function()
expect(a.any {a.reject(), a.reject(), a.reject()}:getStatus()).to.equal(a.Status.Rejected)
end)
end)
end)
describe('Promise.allSettled', function()
it('should resolve with an array of PromiseStatuses', function()
local apI
local pr = a.allSettled {
a.resolve(),
a.reject(),
a.resolve(),
a.new(function(bjv, aWw)
apI = aWw
end)
}
expect(pr:getStatus()).to.equal(a.Status.Started)
apI()
expect(pr:getStatus()).to.equal(a.Status.Resolved)
expect(pr._values[1][1]).to.equal(a.Status.Resolved)
expect(pr._values[1][2]).to.equal(a.Status.Rejected)
expect(pr._values[1][3]).to.equal(a.Status.Resolved)
expect(pr._values[1][4]).to.equal(a.Status.Rejected)
end)
it('should cancel promises if it is cancelled', function()
local apJ = a.new(function() end)
apJ:andThen(function() end)
local Cm = {a.new(function() end), a.new(function() end), apJ}
a.allSettled(Cm):cancel()
expect(Cm[1]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cm[2]:getStatus()).to.equal(a.Status.Cancelled)
expect(Cm[3]:getStatus()).to.equal(a.Status.Started)
end)
end)
describe('Promise:await', function()
it('should return the correct values', function()
local aWx = a.resolve(5, 6, nil, 7)
local aWy, aWz, aWA, aWB, aWC = aWx:await()
expect(aWy).to.equal(true)
expect(aWz).to.equal(5)
expect(aWA).to.equal(6)
expect(aWB).to.equal(nil)
expect(aWC).to.equal(7)
end)
it('should work if yielding is needed', function()
local apK = false
task.spawn(function()
local _, aWD = a.delay(1):await()
expect(type(aWD)).to.equal'number'
apK = true
end)
cu(2)
expect(apK).to.equal(true)
end)
end)
describe('Promise:expect', function()
it('should throw the correct values', function()
local apL = {}
local aWE = a.reject(apL)
local aWF, aWG = pcall(function()
aWE:expect()
end)
expect(aWF).to.equal(false)
expect(aWG).to.equal(apL)
end)
end)
describe('Promise:now', function()
it('should resolve if the Promise is resolved', function()
local aWH, aWI = a.resolve'foo':now():_unwrap()
expect(aWH).to.equal(true)
expect(aWI).to.equal'foo'
end)
it('should reject if the Promise is not resolved', function()
local aWJ, aWK = a.new(function() end):now():_unwrap()
expect(aWJ).to.equal(false)
expect(a.Error.isKind(aWK, 'NotResolvedInTime')).to.equal(true)
end)
it('should reject with a custom rejection value', function()
local aWL, aWM = a.new(function() end):now'foo':_unwrap()
expect(aWL).to.equal(false)
expect(aWM).to.equal'foo'
end)
end)
describe('Promise.each', function()
it('should iterate', function()
local aWN, ju = a.each({'foo', 'bar', 'baz', 'qux'}, function(...)
return {...}
end):_unwrap()
expect(aWN).to.equal(true)
expect(ju[1][1]).to.equal'foo'
expect(ju[1][2]).to.equal(1)
expect(ju[2][1]).to.equal'bar'
expect(ju[2][2]).to.equal(2)
expect(ju[3][1]).to.equal'baz'
expect(ju[3][2]).to.equal(3)
expect(ju[4][1]).to.equal'qux'
expect(ju[4][2]).to.equal(4)
end)
it('should iterate serially', function()
local ps, fM = {}, {}
local lK = a.each({'foo', 'bar', 'baz'}, function(aWO, apM)
fM[apM] = (fM[apM] or 0) + 1
return a.new(function(aWP)
table.insert(ps, function()
aWP(aWO:upper())
end)
end)
end)
expect(lK:getStatus()).to.equal(a.Status.Started)
expect(#ps).to.equal(1)
expect(fM[1]).to.equal(1)
expect(fM[2]).to.never.be.ok()
table.remove(ps, 1)()
expect(lK:getStatus()).to.equal(a.Status.Started)
expect(#ps).to.equal(1)
expect(fM[1]).to.equal(1)
expect(fM[2]).to.equal(1)
expect(fM[3]).to.never.be.ok()
table.remove(ps, 1)()
expect(lK:getStatus()).to.equal(a.Status.Started)
expect(fM[1]).to.equal(1)
expect(fM[2]).to.equal(1)
expect(fM[3]).to.equal(1)
table.remove(ps, 1)()
expect(lK:getStatus()).to.equal(a.Status.Resolved)
expect(type(lK._values[1])).to.equal'table'
expect(type(lK._values[2])).to.equal'nil'
local QI = lK._values[1]
expect(QI[1]).to.equal'FOO'
expect(QI[2]).to.equal'BAR'
expect(QI[3]).to.equal'BAZ'
end)
it([[should reject with the value if the predicate promise rejects]], function()
local apN = a.each({1, 2, 3}, function()
return a.reject'foobar'
end)
expect(apN:getStatus()).to.equal(a.Status.Rejected)
expect(apN._values[1]).to.equal'foobar'
end)
it([[should allow Promises to be in the list and wait when it gets to them]], function()
local apO
local aWQ = a.new(function(aWR)
apO = aWR
end)
local QJ = a.each({aWQ}, function(aWS)
return aWS * 2
end)
expect(QJ:getStatus()).to.equal(a.Status.Started)
apO(2)
expect(QJ:getStatus()).to.equal(a.Status.Resolved)
expect(QJ._values[1][1]).to.equal(4)
end)
it([[should reject with the value if a Promise from the list rejects]], function()
local apP = false
local apQ = a.each({1, 2, a.reject'foobar'}, function(bjw)
apP = true
return 'never'
end)
expect(apQ:getStatus()).to.equal(a.Status.Rejected)
expect(apQ._values[1]).to.equal'foobar'
expect(apP).to.equal(false)
end)
it([[should reject immediately if there's a cancelled Promise in the list initially]], function()
local apR = a.new(function() end)
apR:cancel()
local apS = false
local apT = a.each({1, 2, apR}, function()
apS = true
end)
expect(apT:getStatus()).to.equal(a.Status.Rejected)
expect(apS).to.equal(false)
expect(apT._values[1].kind).to.equal(a.Error.Kind.AlreadyCancelled)
end)
it('should stop iteration if Promise.each is cancelled', function()
local pt = {}
local QK = a.each({'foo', 'bar', 'baz'}, function(bjx, apU)
pt[apU] = (pt[apU] or 0) + 1
return a.new(function() end)
end)
expect(QK:getStatus()).to.equal(a.Status.Started)
expect(pt[1]).to.equal(1)
expect(pt[2]).to.never.be.ok()
QK:cancel()
expect(QK:getStatus()).to.equal(a.Status.Cancelled)
expect(pt[1]).to.equal(1)
expect(pt[2]).to.never.be.ok()
end)
it([[should cancel the Promise returned from the predicate if Promise.each is cancelled]], function()
local QL
local aWT = a.each({'foo', 'bar', 'baz'}, function(bjy, bjz)
QL = a.new(function() end)
return QL
end)
aWT:cancel()
expect(QL:getStatus()).to.equal(a.Status.Cancelled)
end)
it([[should cancel Promises in the list if Promise.each is cancelled]], function()
local apV = a.new(function() end)
local aWU = a.each({apV}, function() end)
aWU:cancel()
expect(apV:getStatus()).to.equal(a.Status.Cancelled)
end)
end)
describe('Promise.retry', function()
it('should retry N times', function()
local QM = 0
local apW = a.retry(function(aWV)
expect(aWV).to.equal'foo'
QM = QM + 1
if QM == 5 then
return a.resolve'ok'
end
return a.reject'fail'
end, 5, 'foo')
expect(apW:getStatus()).to.equal(a.Status.Resolved)
expect(apW._values[1]).to.equal'ok'
end)
it('should reject if threshold is exceeded', function()
local apX = a.retry(function()
return a.reject'fail'
end, 5)
expect(apX:getStatus()).to.equal(a.Status.Rejected)
expect(apX._values[1]).to.equal'fail'
end)
end)
describe('Promise.retryWithDelay', function()
it('should retry after a delay', function()
local pu = 0
local apY = a.retryWithDelay(function(aWW)
expect(aWW).to.equal'foo'
pu = pu + 1
if pu == 3 then
return a.resolve'ok'
end
return a.reject'fail'
end, 3, 10, 'foo')
expect(pu).to.equal(1)
cu(11)
expect(pu).to.equal(2)
cu(11)
expect(pu).to.equal(3)
expect(apY:getStatus()).to.equal(a.Status.Resolved)
expect(apY._values[1]).to.equal'ok'
end)
end)
describe('Promise.fromEvent', function()
it('should convert a Promise into an event', function()
local apZ = Instance.new'BindableEvent'
local QN = a.fromEvent(apZ.Event)
expect(QN:getStatus()).to.equal(a.Status.Started)
apZ:Fire'foo'
expect(QN:getStatus()).to.equal(a.Status.Resolved)
expect(QN._values[1]).to.equal'foo'
end)
it('should convert a Promise into an event with the predicate', function()
local QO = Instance.new'BindableEvent'
local Cn = a.fromEvent(QO.Event, function(aWX)
return aWX == 'foo'
end)
expect(Cn:getStatus()).to.equal(a.Status.Started)
QO:Fire'bar'
expect(Cn:getStatus()).to.equal(a.Status.Started)
QO:Fire'foo'
expect(Cn:getStatus()).to.equal(a.Status.Resolved)
expect(Cn._values[1]).to.equal'foo'
end)
end)
describe('Promise.is', function()
it('should work with current version', function()
local aWY = a.resolve(1)
expect(a.is(aWY)).to.equal(true)
end)
it('should work with any object with an andThen', function()
local aWZ = {
andThen = function()
return 1
end
}
expect(a.is(aWZ)).to.equal(true)
end)
it('should work with older promises', function()
local uZ = {}
uZ.prototype = {}
uZ.__index = uZ.prototype

function uZ.prototype:andThen() end
local aXa = setmetatable({}, uZ)
expect(a.is(aXa)).to.equal(true)
end)
end)
end
end)()
end,




[99] = function()
local bjA, aXb, aXc = g(99)
return (function(...)
return aXc(aXb.Parent.Parent['evaera_promise@4.0.0']['promise'])
end)()
end,




[100] = function()
local bjB, lL, lM = g(100)
return (function(...)
lM(lL.types)
return {
createMotion = lM(lL.createMotion),
config = lM(lL.config),
immediate = lM(lL.solvers.immediate),
linear = lM(lL.solvers.linear),
spring = lM(lL.solvers.spring),
tween = lM(lL.solvers.tween)
}
end)()
end,




[101] = function()
g(101)
return (function(...)
local aXd = {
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
return aXd
end)()
end,




[102] = function()
local bjC, jv, jw = g(102)
return (function(...)
local aXe, bjD, aXf, aXg, aXh, aXi, pv, aXj, aXk = game:GetService'RunService', jw(jv.Parent.types), jw(jv.Parent.solvers.immediate), jw(jv.Parent.solvers.linear), jw(jv.Parent.solvers.spring), jw(jv.Parent.solvers.tween), jw(jv.Parent.utils.intermediate), jw(jv.Parent.utils.assign), jw(jv.Parent.utils.merge)
local aXl = {heartbeat = aXe.Heartbeat, start = false}

local function aXm(aqa, aXn)
local aqb, aqc, cR, Co, Cp, Cq, va, Cr, vb, QP = aXk(aXl, aXn or {}), typeof(aqa), {}, {}, {}, {}, 1, false
for aXo, aXp in pv.to(aqa) do
cR[aXo] = {value = aXp, complete = true}
end

local function Cs()
if vb then
vb:Disconnect()
vb = nil
end
end

local function aXq(aXr)
if vb then
return Cs
end
vb = aqb.heartbeat:Connect(function(aXs)
aXr:step(aXs)
end)
return Cs
end

local function aXt()
local aqd = {}
for aXu, aXv in cR do
aqd[aXu] = aXv.value
end
return pv.from(aqd, aqc)
end

local function aXw()
local aqe = {}
for aXx, aXy in cR do
aqe[aXx] = aXy.velocity or 0
end
return pv.from(aqe, aqc)
end

local function aXz(bjE, aXA)
local aXB = pv.to(aXA)
for aXC, aqf in cR do
local aqg = aXB[aXC]
if aqg then
aqf.value = aqg
aqf.complete = false
end
end
end

local function aXD(bjF, aXE)
for aXF, aqh in cR do
local aqi = aXE[aXF]
if aqi then
aqh.complete = false
aXj(aqh, aqi)
end
end
end

local function aXG(bjG, QQ)
if type(QQ) == 'number' then
for _, QR in cR do
if not QR.velocity then
continue
end
QR.complete = false
QR.velocity += QQ
end
return
end
local aXH = pv.to(QQ)
for aXI, aXJ in aXH do
local Ct = cR[aXI]
if not Ct or not Ct.velocity then
continue
end
Ct.complete = false
Ct.velocity += aXJ
end
end

local function aXK(bjH, aXL)
local aXM = pv.to(aXL)
for aXN, aXO in aXM do
local Cu = cR[aXN]
if not Cu or not Cu.velocity then
continue
end
Cu.complete = false
Cu.velocity = aXO
end
end

local function aXP(bjI, Cv)
if type(Cv) == 'function' then
for aqj, vc in cR do
if vc.destructor then
vc.destructor()
vc.destructor = nil
end
vc.complete = false
if Cv(aqj, vc, 0) ~= false then
Co[aqj] = Cv
end
end
return
end
for QS, aqk in Cv do
local pw = cR[QS]
if not pw then
continue
end
if pw.destructor then
pw.destructor()
pw.destructor = nil
end
pw.complete = false
if aqk(QS, pw, 0) ~= false then
Co[QS] = aqk
end
end
end

local function aXQ(aXR, aXS)
aXR:to(aXf(aXS))
end

local function aXT(aXU, aXV, aXW)
aXU:to(aXg(aXV, aXW))
end

local function aXX(aXY, aXZ, aYa)
aXY:to(aXh(aXZ, aYa))
end

local function aYb(aYc, aYd, aYe)
aYc:to(aXi(aYd, aYe))
end

local function aYf(aql, aqm)
for aqn, aYg in Co do
local QT = cR[aqn]
if QT and not QT.complete then
aYg(aqn, QT, aqm)
end
end
local px, QU = aql:get(), aql:isComplete()
if not QU or not Cr or QP ~= px then
for _, aYh in Cp do
task.spawn(aYh, px, aqm)
end
end
if QU and (not Cr or QP ~= px) then
for _, aYi in Cq do
task.spawn(aYi, px)
end
end
Cr = QU
QP = px
return px
end

local function aYj()
for _, aYk in cR do
if not aYk.complete then
return false
end
end
return true
end

local function aYl(bjJ, aYm)
local aqo = va
va += 1
Cq[aqo] = aYm
return function()
Cq[aqo] = nil
end
end

local function aYn(bjK, aYo)
local aqp = va
va += 1
Cp[aqp] = aYo
return function()
Cp[aqp] = nil
end
end

local function aYp()
Cr = false
va = 1
Cs()
table.clear(Cp)
table.clear(Cq)
table.clear(Co)
for _, QV in cR do
if QV.destructor then
QV.destructor()
QV.destructor = nil
end
end
end
local aqq = {
state = cR,
start = aXq,
stop = Cs,
get = aXt,
set = aXz,
getVelocity = aXw,
setVelocity = aXK,
impulse = aXG,
patch = aXD,
to = aXP,
immediate = aXQ,
linear = aXT,
spring = aXX,
tween = aYb,
step = aYf,
isComplete = aYj,
onComplete = aYl,
onStep = aYn,
destroy = aYp
}
if aqb.start then
aqq:start()
end
return aqq
end
return aXm
end)()
end,




[103] = function()
local bjL, Cw, Cx = g(103)
return (function(...)
return function()
local bjM, cv, bU, py = Cx(Cw.Parent.types), Cx(Cw.Parent.createMotion), Cx(Cw.Parent.solvers.linear), Cx(Cw.Parent.utils.spy)
it('should return a Motion', function()
local cf = cv(0)
expect(cf).to.be.ok()
expect(cf.state).to.be.a'table'
expect(cf.start).to.be.a'function'
expect(cf.stop).to.be.a'function'
expect(cf.get).to.be.a'function'
expect(cf.set).to.be.a'function'
expect(cf.getVelocity).to.be.a'function'
expect(cf.setVelocity).to.be.a'function'
expect(cf.patch).to.be.a'function'
expect(cf.impulse).to.be.a'function'
expect(cf.to).to.be.a'function'
expect(cf.step).to.be.a'function'
expect(cf.isComplete).to.be.a'function'
expect(cf.onComplete).to.be.a'function'
expect(cf.onStep).to.be.a'function'
expect(cf.destroy).to.be.a'function'
end)
it('should animate a number', function()
local lN = cv(0)
lN:to(bU(1, {speed = 1}))
lN:step(0.5)
expect(lN:get()).to.equal(0.5)
expect(lN:isComplete()).to.equal(false)
lN:step(0.5)
expect(lN:get()).to.equal(1)
expect(lN:isComplete()).to.equal(true)
end)
it('should animate a vector', function()
local lO = cv(Vector3.new())
lO:to(bU(Vector3.new(0.5, 0.75, 1), {speed = 1}))
lO:step(0.5)
expect(lO:get()).to.equal(Vector3.new(0.5, 0.5, 0.5))
expect(lO:isComplete()).to.equal(false)
lO:step(0.5)
expect(lO:get()).to.equal(Vector3.new(0.5, 0.75, 1))
expect(lO:isComplete()).to.equal(true)
end)
it('should animate an array', function()
local hq = cv {0, 0, 0}
hq:to(bU({0.5, 0.75, 1}, {speed = 1}))
hq:step(0.5)
expect(hq:get()[1]).to.equal(0.5)
expect(hq:get()[2]).to.equal(0.5)
expect(hq:get()[3]).to.equal(0.5)
hq:step(0.5)
expect(hq:get()[1]).to.equal(0.5)
expect(hq:get()[2]).to.equal(0.75)
expect(hq:get()[3]).to.equal(1)
end)
describe("when calling 'step'", function()
it('should call onStep', function()
local lP, fc = cv(0), py()
lP:onStep(fc.handle)
lP:to(bU(1, {speed = 1}))
lP:step(0.5)
expect(fc.calls).to.equal(1)
expect(fc.arguments[1][1]).to.equal(0.5)
expect(fc.arguments[1][2]).to.equal(0.5)
lP:step(0.5)
expect(fc.calls).to.equal(2)
expect(fc.arguments[2][1]).to.equal(1)
expect(fc.arguments[2][2]).to.equal(0.5)
lP:step(0.5)
expect(fc.calls).to.equal(2)
lP:to(bU(0, {speed = 1}))
lP:step(0.5)
expect(fc.calls).to.equal(3)
expect(fc.arguments[3][1]).to.equal(0.5)
expect(fc.arguments[3][2]).to.equal(0.5)
end)
it('should call onComplete', function()
local lQ, lR = cv(0), py()
lQ:onComplete(lR.handle)
lQ:to(bU(1, {speed = 1}))
lQ:step(0.5)
expect(lR.calls).to.equal(0)
lQ:step(0.5)
expect(lR.calls).to.equal(1)
expect(lR.arguments[1][1]).to.equal(1)
lQ:step(0.5)
expect(lR.calls).to.equal(1)
lQ:to(bU(0, {speed = 1}))
lQ:step(1)
expect(lR.calls).to.equal(2)
expect(lR.arguments[2][1]).to.equal(0)
end)
it('should not run completed solvers', function()
local pz, QW, QX = cv {a = 0, b = 0}, py(), py()
pz:to {
a = QW.handle,
b = function(aYq, QY, aYr)
QX.handle(aYq, QY, aYr)
QY.value = 1
QY.complete = true
end
}
expect(pz.state.a.complete).to.equal(false)
expect(pz.state.b.complete).to.equal(true)
expect(QW.calls).to.equal(1)
expect(QX.calls).to.equal(1)
pz:step(1)
expect(pz.state.a.complete).to.equal(false)
expect(pz.state.b.complete).to.equal(true)
expect(QW.calls).to.equal(2)
expect(QX.calls).to.equal(1)
end)
end)
describe("when calling 'to'", function()
it('should destroy the old solver', function()
local QZ, Ra = cv(0), py()
QZ:to(function(bjN, aYs)
aYs.destructor = Ra.handle
end)
QZ:step(1)
expect(Ra.calls).to.equal(0)
QZ:to(bU(1))
expect(Ra.calls).to.equal(1)
end)
it('should accept solvers per key', function()
local dA = cv {a = 0, b = 0}
dA:to {a = bU(1, {speed = 1}), b = bU(1, {speed = 0.5})}
dA:step(0.5)
expect(dA:get().a).to.equal(0.5)
expect(dA:get().b).to.equal(0.25)
expect(dA:isComplete()).to.equal(false)
dA:step(0.5)
expect(dA:get().a).to.equal(1)
expect(dA:get().b).to.equal(0.5)
expect(dA:isComplete()).to.equal(false)
dA:step(1)
expect(dA:get().a).to.equal(1)
expect(dA:get().b).to.equal(1)
expect(dA:isComplete()).to.equal(true)
end)
it('should mount the solver', function()
local aYt, vd = cv(0), py()
aYt:to(vd.handle)
expect(vd.calls).to.equal(1)
expect(vd.arguments[1][1]).to.equal(1)
expect(vd.arguments[1][2]).to.be.a'table'
expect(vd.arguments[1][3]).to.equal(0)
end)
it('should accept complex solvers', function()
local fN = cv {a = 0, b = 0}
fN:to(bU({a = 1}, {speed = 1}))
fN:to(bU({b = 1}, {speed = 1}))
fN:step(0.5)
expect(fN:get().a).to.equal(0.5)
expect(fN:get().b).to.equal(0.5)
expect(fN:isComplete()).to.equal(false)
fN:step(0.5)
expect(fN:get().a).to.equal(1)
expect(fN:get().b).to.equal(1)
expect(fN:isComplete()).to.equal(true)
end)
end)
describe('when passing options', function()
it('should accept heartbeat', function()
local Cy, aqr = {}

local function aYu(bjO, aqs)
table.insert(Cy, aqs)

local function aYv()
table.remove(Cy, table.find(Cy, aqs) or -1)
end
return {Disconnect = aYv}
end

local function aqt(aYw)
for _, aYx in Cy do
aYx(aYw)
end
end
aqr = {Connect = aYu}
local ve = cv(0, {heartbeat = aqr, start = true})
ve:to(bU(1, {speed = 1}))
aqt(0.5)
expect(ve:get()).to.equal(0.5)
expect(ve:isComplete()).to.equal(false)
aqt(0.5)
expect(ve:get()).to.equal(1)
expect(ve:isComplete()).to.equal(true)
end)
end)
describe('patching state', function()
it('should set a value', function()
local jx = cv {a = 0, b = 0}
jx:to {a = bU(1, {speed = 1}), b = bU(1, {speed = 0.5})}
jx:step(0.5)
expect(jx:get().a).to.equal(0.5)
expect(jx:get().b).to.equal(0.25)
jx:set {a = 2}
jx:step(0.5)
expect(jx:get().a).to.equal(1.5)
expect(jx:get().b).to.equal(0.5)
end)
it('should flag as incomplete', function()
local lS = cv {a = 0, b = 0}
lS:to {a = bU(1, {speed = 1}), b = bU(1, {speed = 1})}
lS:step(1)
expect(lS:isComplete()).to.equal(true)
lS:set {a = 2}
expect(lS:isComplete()).to.equal(false)
lS:step(1)
expect(lS:isComplete()).to.equal(true)
end)
it('should patch the state', function()
local Rb = cv {a = 0, b = 0}
Rb:patch {a = {value = 1}}
expect(Rb:get().a).to.equal(1)
expect(Rb:get().b).to.equal(0)
end)
end)
end
end)()
end,




[105] = function()
local bjP, aqu, aqv = g(105)
return (function(...)
local bjQ, aqw = aqv(aqu.Parent.Parent.types), aqv(aqu.Parent.Parent.utils.intermediate)

local function aYy(aYz)
local aYA = aqw.to(aYz)
return function(aYB, aqx)
local aqy = aqw.index(aYA, aYB)
if not aqy then
return false
end
aqx.value = aqy
aqx.complete = true
end
end
return aYy
end)()
end,




[106] = function()
local bjR, aqz, aqA = g(106)
return (function(...)
return function()
local Cz, vf = aqA(aqz.Parent.Parent.createMotion), aqA(aqz.Parent.immediate)
it('should set a value', function()
local pA = Cz {x = 0, y = 0}
pA:to(vf {x = 1, y = 1})
pA:step(1)
expect(pA:get()).to.be.ok()
expect(pA:get().x).to.equal(1)
expect(pA:get().y).to.equal(1)
expect(pA:isComplete()).to.equal(true)
end)
it('should set multiple values', function()
local eo = Cz {x = 0, y = 0}
eo:to {x = vf(1), y = vf(1)}
eo:step(1)
expect(eo:get()).to.be.ok()
expect(eo:get().x).to.equal(1)
expect(eo:get().y).to.equal(1)
expect(eo:isComplete()).to.equal(true)
eo:to {x = vf(2), y = vf(2)}
eo:step(1)
expect(eo:get()).to.be.ok()
expect(eo:get().x).to.equal(2)
expect(eo:get().y).to.equal(2)
expect(eo:isComplete()).to.equal(true)
end)
it('should wake spring after last completion', function()
local hr = Cz(0)
hr:linear(1, {speed = 1})
hr:step(1)
expect(hr:isComplete()).to.equal(true)
local Rc, Rd = 0, 0
hr:onStep(function()
Rc += 1
end)
hr:onComplete(function()
Rd += 1
end)
hr:immediate(0)
hr:step(1)
expect(hr:isComplete()).to.equal(true)
expect(Rc).to.equal(1)
expect(Rd).to.equal(1)
hr:step(1)
expect(Rc).to.equal(1)
expect(Rd).to.equal(1)
end)
it('should trigger events', function()
local pB, Re, Rf = Cz(0), 0, 0
pB:onStep(function()
Re += 1
end)
pB:onComplete(function()
Rf += 1
end)
pB:immediate(0)
pB:step(1)
expect(pB:isComplete()).to.equal(true)
expect(Re).to.equal(1)
expect(Rf).to.equal(1)
pB:step(1)
expect(Re).to.equal(1)
expect(Rf).to.equal(1)
end)
end
end)()
end,




[107] = function()
local bjS, Rg, Rh = g(107)
return (function(...)
local bjT, aYC, aqB = Rh(Rg.Parent.Parent.types), Rh(Rg.Parent.Parent.config), Rh(Rg.Parent.Parent.utils.intermediate)

local function aYD(Ri)
local aYE = (type(Ri) == 'table' and {(Ri.speed)} or {Ri})[1]
return {speed = aYE or aYC.linear.default.speed}
end

local function aYF(aYG, aYH)
local aYI, aYJ = aYD(aYH), aqB.to(aYG)
return function(aYK, lT, aYL)
local CA = aqB.index(aYJ, aYK)
if not CA then
return false
end
local Rj = aYI.speed * aYL * math.sign(CA - lT.value)
if math.abs(Rj) >= math.abs(CA - lT.value) then
lT.complete = true
lT.value = CA
lT.velocity = 0
else
lT.value += Rj
lT.velocity = Rj
end
end
end
return aYF
end)()
end,




[108] = function()
local bjU, aqC, aqD = g(108)
return (function(...)
return function()
local Rk, vg = aqD(aqC.Parent.Parent.createMotion), aqD(aqC.Parent.linear)
it('should animate a value', function()
local lU = Rk(0)
lU:to(vg(1, {speed = 1}))
lU:step(0.5)
expect(lU:get()).to.equal(0.5)
expect(lU:isComplete()).to.equal(false)
lU:step(0.5)
expect(lU:get()).to.equal(1)
expect(lU:isComplete()).to.equal(true)
end)
it('should animate multiple values', function()
local ax = Rk {x = 0, y = 0}
ax:to(vg({x = 1, y = 1}, {speed = 1}))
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
ax:to {x = vg(2, {speed = 1}), y = vg(2, {speed = 0.5})}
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
local CB = Rk(0)
CB:to(vg(1, {speed = 1}))
CB:step(1000)
expect(CB:get()).to.equal(1)
expect(CB:isComplete()).to.equal(true)
end)
end
end)()
end,




[109] = function()
local bjV, Rl, Rm = g(109)
return (function(...)
local bjW, aqE, aqF, Rn, aYM = Rm(Rl.Parent.Parent.types), Rm(Rl.Parent.Parent.config), Rm(Rl.Parent.Parent.utils.intermediate), 1, 100

local function aYN(ep)
local Ro, aqG, aqH = ep.mass or 1, ep.tension or aqE.spring.default.tension, ep.friction or aqE.spring.default.friction
if ep.frequency or ep.damping then
local aqI, aYO = ep.frequency or 0.5, ep.damping or 1
aqG = (2 * math.pi / aqI) ^ 2 * Ro
aqH = (4 * math.pi * aYO * Ro) / aqI
end
return {
mass = Ro,
tension = aqG,
friction = aqH,
position = ep.position,
velocity = ep.velocity,
impulse = ep.impulse,
restingVelocity = ep.restingVelocity or 0.001,
restingPosition = ep.restingPosition or 0.0001
}
end

local function aYP(aYQ, aYR)
local jy, aYS, aqJ = aYN(aYR or {}), aqF.to(aYQ), true
return function(aYT, fd, aYU)
local CC = aqF.index(aYS, aYT)
if not CC then
return false
end
if aqJ then
aqJ = false
fd.value = (jy.position or fd.value or 0)
fd.velocity = (jy.velocity or fd.velocity or 0) + (jy.impulse or 0)
end
local CD, vh, aYV = fd.value, fd.velocity or 0, math.min(math.ceil((aYU * 1000) / Rn), aYM)
for bjX = 1, aYV do
local aYW, aYX = -jy.tension * 0.000001 * (CD - CC), -jy.friction * 0.001 * vh
local aYY = (aYW + aYX) / jy.mass
vh += aYY * Rn
CD += vh * Rn
end
if math.abs(vh) < jy.restingVelocity and math.abs(CD - CC) < jy.restingPosition then
fd.complete = true
fd.value = CC
fd.velocity = 0
else
fd.value = CD
fd.velocity = vh
end
end
end
return aYP
end)()
end,




[110] = function()
local bjY, Rp, Rq = g(110)
return (function(...)
return function()
local Rr, fO, cS, fP = Rq(Rp.Parent.Parent.createMotion), Rq(Rp.Parent.Parent.utils.snapshot), Rq(Rp.Parent.spring), {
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
local aqK = fO.testSnapshot(cS(1), fP.default)
expect(aqK:get()).to.equal(1)
expect(aqK:isComplete()).to.equal(true)
end)
it('should accept damping ratio', function()
local pC
pC = fO.testSnapshot(cS(1, {damping = 0.75}), fP.underdamped)
expect(pC:isComplete()).to.equal(true)
pC = fO.testSnapshot(cS(1, {damping = 1}), fP.critical)
expect(pC:isComplete()).to.equal(true)
pC = fO.testSnapshot(cS(1, {damping = 1.3}), fP.overdamped)
expect(pC:isComplete()).to.equal(false)
end)
it('should accept tension', function()
local CE
CE = fO.testSnapshot(cS(1, {tension = 200}), fP.tension_200)
expect(CE:isComplete()).to.equal(true)
CE = fO.testSnapshot(cS(1, {tension = 300}), fP.tension_300)
expect(CE:isComplete()).to.equal(true)
end)
it('should accept mass', function()
local CF
CF = fO.testSnapshot(cS(1, {mass = 0.5}), fP.mass_half)
expect(CF:isComplete()).to.equal(true)
CF = fO.testSnapshot(cS(1, {mass = 2}), fP.mass_2)
expect(CF:isComplete()).to.equal(true)
end)
it('should accept friction', function()
local CG
CG = fO.testSnapshot(cS(1, {friction = 20}), fP.friction_20)
expect(CG:isComplete()).to.equal(true)
CG = fO.testSnapshot(cS(1, {friction = 30}), fP.friction_30)
expect(CG:isComplete()).to.equal(true)
end)
describe('when passed initial values', function()
it('should accept position', function()
local aqL = Rr(0)
aqL:to(cS(1, {position = 0.5}))
expect(aqL:get()).to.equal(0.5)
end)
it('should accept velocity', function()
local CH = Rr(0)
CH:to(cS(1, {velocity = 1000}))
expect(CH.state[1].velocity).to.equal(1000)
CH:step(0.1)
expect(CH:get() > 1).to.equal(true)
end)
it('should apply impulse', function()
local Rs = Rr(0)
Rs:to(cS(1, {impulse = 1}))
Rs:to(cS(1, {impulse = 1}))
expect(Rs.state[1].velocity).to.equal(2)
end)
end)
end
end)()
end,




[111] = function()
local bjZ, CI, CJ = g(111)
return (function(...)
local aYZ, bka, aZa, aqM, aZb = game:GetService'TweenService', CJ(CI.Parent.Parent.types), CJ(CI.Parent.Parent.config), CJ(CI.Parent.Parent.utils.intermediate), CJ(CI.Parent.Parent.utils.merge)

local function aZc(aZd, aZe, pD)
local aZf, Rt = TweenInfo.new(pD.time, pD.style, pD.direction, pD.repeatCount, pD.reverses, pD.delayTime), Instance.new'NumberValue'
local aZg = aYZ:Create(Rt, aZf, {Value = aZe})
Rt.Value = aZd
return {value = Rt, tween = aZg, complete = false}
end

local function aZh(aZi, aZj)
local aZk, aZl, Ru = aZb(aZa.tween.default, aZj or {}), aqM.to(aZi), {}
return function(CK, lV)
local Rv = aqM.index(aZl, CK)
if not Rv then
return false
end
if not lV.destructor then
local jz = aZc(lV.value, Rv, aZk)
Ru[CK] = jz
jz.tween.Completed:Connect(function()
jz.complete = true
jz.value:Destroy()
jz.tween:Destroy()
end)
jz.tween:Play()

function lV.destructor()
jz.tween:Destroy()
jz.value:Destroy()
Ru[CK] = nil
end
end
local Rw = Ru[CK]
if not Rw then
lV.complete = true
elseif Rw.complete then
lV.complete = true
lV.value = Rv
else
lV.value = Rw.value.Value
end
end
end
return aZh
end)()
end,




[112] = function()
local bkb, aqN, aqO = g(112)
return (function(...)
return function()
local aqP, CL = aqO(aqN.Parent.Parent.createMotion), aqO(aqN.Parent.tween)
it('should animate a value', function()
local vi = aqP(0)
vi:to(CL(1, {time = 0.01}))
vi:step(0)
expect(vi:get()).to.equal(0)
task.wait(0.05)
vi:step(0)
expect(vi:get()).to.equal(1)
end)
it('should animate multiple values', function()
local aY = aqP {x = 0, y = 0}
aY:to(CL({x = 1, y = 2}, {time = 0.01}))
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(0)
expect(aY:get().y).to.equal(0)
task.wait(0.05)
aY:step(0)
expect(aY:get()).to.be.ok()
expect(aY:get().x).to.equal(1)
expect(aY:get().y).to.equal(2)
aY:to {x = CL(2, {time = 0.01}), y = CL(3, {time = 0.1})}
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
local function aZm(CM, ...)
assert(type(CM) == 'table', `Expected a table for first argument, got ${type(CM)}`)
for aZn = 1, select('#', ...) do
local aZo = select(aZn, ...)
for aZp, aZq in aZo do
CM[aZp] = aZq
end
end
return CM
end
return aZm
end)()
end,




[116] = function()
g(116)
return (function(...)
local CN = {
number = {
to = function(aZr)
return {aZr}
end,
from = function(aZs)
return aZs[1]
end
},
table = {
to = function(aZt)
return aZt
end,
from = function(aZu)
return aZu
end
},
UDim2 = {
to = function(CO)
return {CO.X.Scale, CO.X.Offset, CO.Y.Scale, CO.Y.Offset}
end,
from = function(CP)
return UDim2.new(CP[1], math.round(CP[2]), CP[3], math.round(CP[4]))
end
},
UDim = {
to = function(aqQ)
return {aqQ.Scale, aqQ.Offset}
end,
from = function(aqR)
return UDim.new(aqR[1], math.round(aqR[2]))
end
},
Vector2 = {
to = function(aqS)
return {aqS.X, aqS.Y}
end,
from = function(aZv)
return Vector2.new(table.unpack(aZv, 1, 2))
end
},
Vector3 = {
to = function(Rx)
return {Rx.X, Rx.Y, Rx.Z}
end,
from = function(aZw)
return Vector3.new(table.unpack(aZw, 1, 3))
end
},
Color3 = {
to = function(Ry)
return {Ry.R, Ry.G, Ry.B}
end,
from = function(Rz)
return Color3.new(math.clamp(Rz[1], 0, 1), math.clamp(Rz[2], 0, 1), math.clamp(Rz[3], 0, 1))
end
},
CFrame = {
to = function(aZx)
return {aZx:GetComponents()}
end,
from = function(aZy)
return CFrame.new(table.unpack(aZy))
end
}
}

local function aZz(RA)
local RB = typeof(RA)
if CN[RB] then
return CN[RB].to(RA)
else
error(`Ripple received an unsupported value '{RA}' of type '{RB}'`)
end
end

local function aZA(aqT, RC)
if CN[RC] then
return CN[RC].from(aqT)
else
error(`Ripple received an unsupported value '{aqT}' of type '{RC}'`)
end
end

local function aZB(aqU, aZC)
return aqU[aZC] or aqU[1]
end
return {to = aZz, from = aZA, index = aZB}
end)()
end,




[117] = function()
g(117)
return (function(...)
local function aZD(aZE, aZF)
local aqV = table.clone(aZE)
for aZG, aZH in pairs(aZF) do
aqV[aZG] = aZH
end
return aqV
end
return aZD
end)()
end,




[118] = function()
local bkc, aqW, aqX = g(118)
return (function(...)
local aZI, bkd, aZJ, aZK, aZL = game:GetService'HttpService', aqX(aqW.Parent.Parent.types), aqX(aqW.Parent.Parent.createMotion), 0.1, 20

local function aqY(aZM, aZN)
local aqZ, RD = {}, aZJ(0)
RD:to(aZM)
for bke = 1, aZN or aZL do
local jA = RD:step(aZK)
jA = (jA < 1 and {(math.floor(jA * 100) / 100)} or {((jA > 1 and {(math.ceil(jA * 100) / 100)} or {jA})[1])})[1]
table.insert(aqZ, jA)
if jA == 1 then
break
end
end
return aZI:JSONEncode(aqZ), RD
end

local function aZO(aZP, RE)
local aZQ = select(2, string.gsub(RE, ',', ',')) + 1
local ara, aZR = aqY(aZP, aZQ)
if ara ~= RE then
error(`Snapshot does not match expected value.\n\nExpected:\n{RE}\n\nActual:\n{ara}`, 2)
end
return aZR
end
return {createSnapshot = aqY, testSnapshot = aZO}
end)()
end,




[119] = function()
g(119)
return (function(...)
local function aZS()
local vj

local function aZT(...)
vj.calls += 1
vj.arguments[vj.calls] = {...}
end
vj = {calls = 0, arguments = {}, handle = aZT}
return vj
end
return aZS
end)()
end,




[121] = function()
local bkf, arb, arc = g(121)
return (function(...)
local RF
do
RF = false
local RG, ard = Instance.new'BindableEvent', false
RG.Event:Connect(function()
ard = true
end)
RG:Fire()
RG:Destroy()
if ard == false then
RF = true
end
end
local aZU = RF and arc(arb.Deferred) or arc(arb.Immediate)
return aZU
end)()
end,




[122] = function()
g(122)
return (function(...)
local cg = {}
cg.__index = cg
local lW = {}
lW.__index = lW

function cg.new()
return setmetatable({_active = true, _head = nil}, cg)
end

function cg.Is(are)
return typeof(are) == 'table' and getmetatable(are) == cg
end

function cg:IsActive()
return self._active == true
end

function cg:Connect(arf)
assert(typeof(arf) == 'function', 'Must be function')
if self._active ~= true then
return setmetatable({Connected = false, _node = nil}, lW)
end
local RH = self._head
local CQ = {_signal = self, _connection = nil, _handler = arf, _next = RH, _prev = nil}
if RH ~= nil then
RH._prev = CQ
end
self._head = CQ
local arg = setmetatable({Connected = true, _node = CQ}, lW)
CQ._connection = arg
return arg
end

function cg:Once(arh)
assert(typeof(arh) == 'function', 'Must be function')
local vk
vk = self:Connect(function(...)
if vk == nil then
return
end
vk:Disconnect()
vk = nil
arh(...)
end)
return vk
end
cg.ConnectOnce = cg.Once

function cg:Wait()
local RI
do
RI = coroutine.running()
local CR
CR = self:Connect(function(...)
if CR == nil then
return
end
CR:Disconnect()
CR = nil
if coroutine.status(RI) == 'suspended' then
task.spawn(RI, ...)
end
end)
end
return coroutine.yield()
end

function cg:Fire(...)
local CS = self._head
while CS ~= nil do
task.defer(CS._handler, ...)
CS = CS._next
end
end

function cg:DisconnectAll()
local vl = self._head
while vl ~= nil do
local RJ = vl._connection
if RJ ~= nil then
RJ.Connected = false
RJ._node = nil
vl._connection = nil
end
vl = vl._next
end
self._head = nil
end

function cg:Destroy()
if self._active ~= true then
return
end
self:DisconnectAll()
self._active = false
end

function lW:Disconnect()
if self.Connected ~= true then
return
end
self.Connected = false
local CT = self._node
local RK, CU = CT._prev, CT._next
if CU ~= nil then
CU._prev = RK
end
if RK ~= nil then
RK._next = CU
else
CT._signal._head = CU
end
CT._connection = nil
self._node = nil
end
lW.Destroy = lW.Disconnect
return cg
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
local RL = {}
RL.__index = RL

function eq.new()
return {}
end

function eq.Is(bkg)
return true
end

function eq:IsActive()
return true
end

function eq:Connect(bkh) end

function eq:Once(bki) end

function eq:Wait() end

function eq:Fire(...) end

function eq:DisconnectAll() end

function eq:Destroy() end

function RL:Disconnect() end
local RM = {}

function RM.new()
return eq.new()
end

function RM.Is(bkj)
return true
end
return RM
end)()
end,




[124] = function()
local bkk, aZV, aZW = g(124)
return (function(...)
local aZX, hs = aZW(aZV.Parent.Deferred), {}
do
for aZY, aZZ in pairs(aZX) do
hs[aZY] = aZZ
end
hs.__index = hs
end
local pE

local function baa(bab, ...)
local bac = pE
pE = nil
bab(...)
pE = bac
end

local function bad()
pE = coroutine.running()
while true do
baa(coroutine.yield())
end
end

function hs.new()
return setmetatable({_active = true, _head = nil}, hs)
end

function hs.Is(ari)
return typeof(ari) == 'table' and getmetatable(ari) == hs
end

function hs:Fire(...)
local vm = self._head
while vm ~= nil do
if vm._connection ~= nil then
if pE == nil then
task.spawn(bad)
end
task.spawn(pE, vm._handler, ...)
end
vm = vm._next
end
end
return hs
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
local bkl, pF, pG = g(128)
return (function(...)
local bae = {
SingleMotor = pG(pF.SingleMotor),
GroupMotor = pG(pF.GroupMotor),
Instant = pG(pF.Instant),
Linear = pG(pF.Linear),
Spring = pG(pF.Spring),
isMotor = pG(pF.isMotor)
}
return bae
end)()
end,




[129] = function()
local bkm, baf, bag = g(129)
return (function(...)
local bah, RN, RO, ch = game:GetService'RunService', bag(baf.Parent.Signal), function() end, {}
ch.__index = ch

function ch.new()
return setmetatable({_onStep = RN.new(), _onStart = RN.new(), _onComplete = RN.new()}, ch)
end

function ch:onStep(bai)
return self._onStep:connect(bai)
end

function ch:onStart(baj)
return self._onStart:connect(baj)
end

function ch:onComplete(bak)
return self._onComplete:connect(bak)
end

function ch:start()
if not self._connection then
self._connection = bah.RenderStepped:Connect(function(bal)
self:step(bal)
end)
end
end

function ch:stop()
if self._connection then
self._connection:Disconnect()
self._connection = nil
end
end
ch.destroy = ch.stop
ch.step = RO
ch.getValue = RO
ch.setGoal = RO

function ch:__tostring()
return 'Motor'
end
return ch
end)()
end,




[130] = function()
local bkn, bam, ban = g(130)
return (function(...)
return function()
local arj, ark = game:GetService'RunService', ban(bam.Parent.BaseMotor)
describe('connection management', function()
local CV = ark.new()
it('should hook up connections on :start()', function()
CV:start()
expect(typeof(CV._connection)).to.equal'RBXScriptConnection'
end)
it('should remove connections on :stop() or :destroy()', function()
CV:stop()
expect(CV._connection).to.equal(nil)
end)
end)
it('should call :step() with deltaTime', function()
local RP, RQ = (ark.new())

function RP:step(...)
RQ = {...}
RP:stop()
end
RP:start()
local bao = arj.RenderStepped:Wait()
arj.RenderStepped:Wait()
expect(RQ).to.be.ok()
expect(RQ[1]).to.equal(bao)
end)
end
end)()
end,




[131] = function()
local bko, RR, RS = g(131)
return (function(...)
local arl, bap, baq = RS(RR.Parent.BaseMotor), RS(RR.Parent.SingleMotor), RS(RR.Parent.isMotor)
local fQ = setmetatable({}, arl)
fQ.__index = fQ

local function bar(pH)
if baq(pH) then
return pH
end
local RT = typeof(pH)
if RT == 'number' then
return bap.new(pH, false)
elseif RT == 'table' then
return fQ.new(pH, false)
end
error(('Unable to convert %q to motor; type %s is unsupported'):format(pH, RT), 2)
end

function fQ.new(CW, arm)
assert(CW, 'Missing argument #1: initialValues')
assert(typeof(CW) == 'table', 'initialValues must be a table!')
assert(not CW.step, [[initialValues contains disallowed property "step". Did you mean to put a table of values here?]])
local pI = setmetatable(arl.new(), fQ)
if arm ~= nil then
pI._useImplicitConnections = arm
else
pI._useImplicitConnections = true
end
pI._complete = true
pI._motors = {}
for bas, bat in pairs(CW) do
pI._motors[bas] = bar(bat)
end
return pI
end

function fQ:step(bau)
if self._complete then
return true
end
local RU = true
for _, bav in pairs(self._motors) do
local baw = bav:step(bau)
if not baw then
RU = false
end
end
self._onStep:fire(self:getValue())
if RU then
if self._useImplicitConnections then
self:stop()
end
self._complete = true
self._onComplete:fire()
end
return RU
end

function fQ:setGoal(arn)
assert(not arn.step, [[goals contains disallowed property "step". Did you mean to put a table of goals here?]])
self._complete = false
self._onStart:fire()
for aro, bax in pairs(arn) do
local bay = assert(self._motors[aro], ('Unknown motor for key %s'):format(aro))
bay:setGoal(bax)
end
if self._useImplicitConnections then
self:start()
end
end

function fQ:getValue()
local arp = {}
for baz, baA in pairs(self._motors) do
arp[baz] = baA:getValue()
end
return arp
end

function fQ:__tostring()
return 'Motor(Group)'
end
return fQ
end)()
end,




[132] = function()
local bkp, RV, RW = g(132)
return (function(...)
return function()
local vn, vo, baB = RW(RV.Parent.GroupMotor), RW(RV.Parent.Instant), RW(RV.Parent.Spring)
it('should complete when all child motors are complete', function()
local lX = vn.new({A = 1, B = 2}, false)
expect(lX._complete).to.equal(true)
lX:setGoal {A = vo.new(3), B = baB.new(4, {frequency = 7.5, dampingRatio = 1})}
expect(lX._complete).to.equal(false)
lX:step(1.6666666666666665E-2)
expect(lX._complete).to.equal(false)
for bkq = 1, 30 do
lX:step(1.6666666666666665E-2)
end
expect(lX._complete).to.equal(true)
end)
it('should start when the goal is set', function()
local RX, CX = vn.new({A = 0}, false), false
RX:onStart(function()
CX = not CX
end)
RX:setGoal {A = vo.new(1)}
expect(CX).to.equal(true)
RX:setGoal {A = vo.new(1)}
expect(CX).to.equal(false)
end)
it('should properly return all values', function()
local baC = vn.new({A = 1, B = 2}, false)
local arq = baC:getValue()
expect(arq.A).to.equal(1)
expect(arq.B).to.equal(2)
end)
it('should error when a goal is given to GroupMotor.new', function()
local baD = pcall(function()
vn.new(vo.new(0))
end)
expect(baD).to.equal(false)
end)
it([[should error when a single goal is provided to GroupMotor:step]], function()
local baE = pcall(function()
vn.new {a = 1}:setGoal(vo.new(0))
end)
expect(baE).to.equal(false)
end)
end
end)()
end,




[133] = function()
g(133)
return (function(...)
local pJ = {}
pJ.__index = pJ

function pJ.new(baF)
return setmetatable({_targetValue = baF}, pJ)
end

function pJ:step()
return {complete = true, value = self._targetValue}
end
return pJ
end)()
end,




[134] = function()
local bkr, baG, baH = g(134)
return (function(...)
return function()
local baI = baH(baG.Parent.Instant)
it('should return a completed state with the provided value', function()
local baJ = baI.new(1.23)
local arr = baJ:step(0.1, {value = 0, complete = false})
expect(arr.complete).to.equal(true)
expect(arr.value).to.equal(1.23)
end)
end
end)()
end,




[135] = function()
g(135)
return (function(...)
local pK = {}
pK.__index = pK

function pK.new(ars, RY)
assert(ars, 'Missing argument #1: targetValue')
RY = RY or {}
return setmetatable({_targetValue = ars, _velocity = RY.velocity or 1}, pK)
end

function pK:step(baK, baL)
local pL, RZ, art = baK.value, self._velocity, self._targetValue
local aru = baL * RZ
local arv = aru >= math.abs(art - pL)
pL = pL + aru * (art > pL and 1 or -1)
if arv then
pL = self._targetValue
RZ = 0
end
return {complete = arv, value = pL, velocity = RZ}
end
return pK
end)()
end,




[136] = function()
local bks, arw, arx = g(136)
return (function(...)
return function()
local Sa, Sb = arx(arw.Parent.SingleMotor), arx(arw.Parent.Linear)
describe('completed state', function()
local CY, baM = Sa.new(0, false), Sb.new(1, {velocity = 1})
CY:setGoal(baM)
for bkt = 1, 60 do
CY:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(CY._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(CY._state.value).to.equal(1)
end)
end)
describe('uncompleted state', function()
local Sc, baN = Sa.new(0, false), Sb.new(1, {velocity = 1})
Sc:setGoal(baN)
for bku = 1, 59 do
Sc:step(1.6666666666666665E-2)
end
it('should be uncomplete', function()
expect(Sc._state.complete).to.equal(false)
end)
end)
describe('negative velocity', function()
local CZ, baO = Sa.new(1, false), Sb.new(0, {velocity = 1})
CZ:setGoal(baO)
for bkv = 1, 60 do
CZ:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(CZ._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(CZ._state.value).to.equal(0)
end)
end)
end
end)()
end,




[137] = function()
g(137)
return (function(...)
local pM = {}
pM.__index = pM

function pM.new(baP, baQ)
return setmetatable({signal = baP, connected = true, _handler = baQ}, pM)
end

function pM:disconnect()
if self.connected then
self.connected = false
for baR, baS in pairs(self.signal._connections) do
if baS == self then
table.remove(self.signal._connections, baR)
return
end
end
end
end
local jB = {}
jB.__index = jB

function jB.new()
return setmetatable({_connections = {}, _threads = {}}, jB)
end

function jB:fire(...)
for _, baT in pairs(self._connections) do
baT._handler(...)
end
for _, baU in pairs(self._threads) do
coroutine.resume(baU, ...)
end
self._threads = {}
end

function jB:connect(baV)
local ary = pM.new(self, baV)
table.insert(self._connections, ary)
return ary
end

function jB:wait()
table.insert(self._threads, coroutine.running())
return coroutine.yield()
end
return jB
end)()
end,




[138] = function()
local bkw, baW, baX = g(138)
return (function(...)
return function()
local Sd = baX(baW.Parent.Signal)
it('should invoke all connections, instantly', function()
local Se, arz, arA = (Sd.new())
Se:connect(function(baY)
arz = baY
end)
Se:connect(function(baZ)
arA = baZ
end)
Se:fire'hello'
expect(arz).to.equal'hello'
expect(arA).to.equal'hello'
end)
it('should return values when :wait() is called', function()
local arB = Sd.new()
spawn(function()
arB:fire(123, 'hello')
end)
local bba, bbb = arB:wait()
expect(bba).to.equal(123)
expect(bbb).to.equal'hello'
end)
it('should properly handle disconnections', function()
local arC, arD = Sd.new(), false
local bbc = arC:connect(function()
arD = true
end)
bbc:disconnect()
arC:fire()
expect(arD).to.equal(false)
end)
end
end)()
end,




[139] = function()
local bkx, bbd, bbe = g(139)
return (function(...)
local arE = bbe(bbd.Parent.BaseMotor)
local ht = setmetatable({}, arE)
ht.__index = ht

function ht.new(Sf, arF)
assert(Sf, 'Missing argument #1: initialValue')
assert(typeof(Sf) == 'number', 'initialValue must be a number!')
local vp = setmetatable(arE.new(), ht)
if arF ~= nil then
vp._useImplicitConnections = arF
else
vp._useImplicitConnections = true
end
vp._goal = nil
vp._state = {complete = true, value = Sf}
return vp
end

function ht:step(bbf)
if self._state.complete then
return true
end
local Da = self._goal:step(self._state, bbf)
self._state = Da
self._onStep:fire(Da.value)
if Da.complete then
if self._useImplicitConnections then
self:stop()
end
self._onComplete:fire()
end
return Da.complete
end

function ht:getValue()
return self._state.value
end

function ht:setGoal(bbg)
self._state.complete = false
self._goal = bbg
self._onStart:fire()
if self._useImplicitConnections then
self:start()
end
end

function ht:__tostring()
return 'Motor(Single)'
end
return ht
end)()
end,




[140] = function()
local bky, arG, arH = g(140)
return (function(...)
return function()
local Sg, Db = arH(arG.Parent.SingleMotor), arH(arG.Parent.Instant)
it('should assign new state on step', function()
local Dc = Sg.new(0, false)
Dc:setGoal(Db.new(5))
Dc:step(1.6666666666666665E-2)
expect(Dc._state.complete).to.equal(true)
expect(Dc._state.value).to.equal(5)
end)
it([[should invoke onComplete listeners when the goal is completed]], function()
local Sh, arI = Sg.new(0, false), false
Sh:onComplete(function()
arI = true
end)
Sh:setGoal(Db.new(5))
Sh:step(1.6666666666666665E-2)
expect(arI).to.equal(true)
end)
it('should start when the goal is set', function()
local Si, Dd = Sg.new(0, false), false
Si:onStart(function()
Dd = not Dd
end)
Si:setGoal(Db.new(5))
expect(Dd).to.equal(true)
Si:setGoal(Db.new(5))
expect(Dd).to.equal(false)
end)
end
end)()
end,




[141] = function()
g(141)
return (function(...)
local bbh, bbi, arJ, pN = 0.001, 0.001, 0.0001, {}
pN.__index = pN

function pN.new(arK, De)
assert(arK, 'Missing argument #1: targetValue')
De = De or {}
return setmetatable({_targetValue = arK, _frequency = De.frequency or 4, _dampingRatio = De.dampingRatio or 1}, pN)
end

function pN:step(arL, ci)
local fe, cw, pO, bbj, vq = self._dampingRatio, self._frequency * 2 * math.pi, self._targetValue, arL.value, arL.velocity or 0
local pP, Df, vr, vs = bbj - pO, (math.exp(-fe * cw * ci))
if fe == 1 then
vr = (pP * (1 + cw * ci) + vq * ci) * Df + pO
vs = (vq * (1 - cw * ci) - pP * (cw * cw * ci)) * Df
elseif fe < 1 then
local dB = math.sqrt(1 - fe * fe)
local arM, arN, vt = math.cos(cw * dB * ci), (math.sin(cw * dB * ci))
if dB > arJ then
vt = arN / dB
else
local pQ = ci * cw
vt = pQ + ((pQ * pQ) * (dB * dB) * (dB * dB) / 20 - dB * dB) * (pQ * pQ * pQ) / 6
end
local Sj
if cw * dB > arJ then
Sj = arN / (cw * dB)
else
local pR = cw * dB
Sj = ci + ((ci * ci) * (pR * pR) * (pR * pR) / 20 - pR * pR) * (ci * ci * ci) / 6
end
vr = (pP * (arM + fe * vt) + vq * Sj) * Df + pO
vs = (vq * (arM - vt * fe) - pP * (vt * cw)) * Df
else
local Sk = math.sqrt(fe * fe - 1)
local Sl, arO = -cw * (fe - Sk), -cw * (fe + Sk)
local arP = (vq - pP * Sl) / (2 * cw * Sk)
local bbk = pP - arP
local arQ, arR = bbk * math.exp(Sl * ci), arP * math.exp(arO * ci)
vr = arQ + arR + pO
vs = arQ * Sl + arR * arO
end
local arS = math.abs(vs) < bbh and math.abs(vr - pO) < bbi
return {complete = arS, value = arS and pO or vr, velocity = vs}
end
return pN
end)()
end,




[142] = function()
local bkz, arT, arU = g(142)
return (function(...)
return function()
local arV, arW = arU(arT.Parent.SingleMotor), arU(arT.Parent.Spring)
describe('completed state', function()
local Dg, bbl = arV.new(0, false), arW.new(1, {frequency = 2, dampingRatio = 0.75})
Dg:setGoal(bbl)
for bkA = 1, 100 do
Dg:step(1.6666666666666665E-2)
end
it('should complete', function()
expect(Dg._state.complete).to.equal(true)
end)
it('should be exactly the goal value when completed', function()
expect(Dg._state.value).to.equal(1)
end)
end)
it('should inherit velocity', function()
local Dh = arV.new(0, false)
Dh._state = {complete = false, value = 0, velocity = -5}
local bbm = arW.new(1, {frequency = 2, dampingRatio = 1})
Dh:setGoal(bbm)
Dh:step(1.6666666666666665E-2)
expect(Dh._state.velocity < 0).to.equal(true)
end)
end
end)()
end,




[143] = function()
g(143)
return (function(...)
local function bbn(bbo)
local arX = tostring(bbo):match'^Motor%((.+)%)$'
if arX then
return true, arX
else
return false
end
end
return bbn
end)()
end,




[144] = function()
local bkB, Sm, Sn = g(144)
return (function(...)
return function()
local vu, bbp, bbq = Sn(Sm.Parent.isMotor), Sn(Sm.Parent.SingleMotor), Sn(Sm.Parent.GroupMotor)
local arY, arZ = bbp.new(0), bbq.new {}
it('should properly detect motors', function()
expect(vu(arY)).to.equal(true)
expect(vu(arZ)).to.equal(true)
end)
it("shouldn't detect things that aren't motors", function()
expect(vu {}).to.equal(false)
end)
it('should return the proper motor type', function()
local _, bbr = vu(arY)
local _, bbs = vu(arZ)
expect(bbr).to.equal'Single'
expect(bbs).to.equal'Group'
end)
end
end)()
end,




[145] = function()
local bkC, bbt, asa = g(145)
return (function(...)
local asb = bbt.Parent.Parent
local vv, bbu = asa(asb.Modules.Creator), asa(asb.Modules.Layout)
local r = vv.New
local bbv = game:GetService('Players')
local bbw = game:GetService('TweenService')
local asc = game:GetService('UserInputService')
local asd = game:GetService('Lighting')
local So = game:GetService('Workspace')
local bkD = game:GetService('RunService')

local ase = {}

function ase.New(hu, ak)
ak = typeof(ak) == 'table' and ak or {}
local hv = bbv.LocalPlayer
local vw = ak.Parent or (hu and hu.UIContainer)
if not vw then
local bbx, asf = pcall(function()
return (gethui or get_hidden_ui)()
end)
if bbx and asf then
vw = asf
else
local bby, bbz = pcall(function()
return game:GetService('CoreGui')
end)
vw = (bby and bbz) or (hv and hv:WaitForChild('PlayerGui', 5))
end
end

local asg = tostring(ak.Name or 'RezHub_KaitunHUD')
local ash = tostring(ak.BlurName or 'RezHubKaitunBlur')
for _, asi in next, {vw, pcall(function() return game:GetService('CoreGui') end) and game:GetService('CoreGui') or nil, hv and hv:FindFirstChild('PlayerGui')} do
if asi then
for _, bbA in next, {asg, 'RezHub_HUD', 'RezHub_KaitunHUD'} do
local asj = asi:FindFirstChild(bbA)
if asj then
pcall(function() asj:Destroy() end)
end
end
end
end
local ask = asd:FindFirstChild(ash)
if ask then
pcall(function() ask:Destroy() end)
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

local function hw(bbB)
return vv.GetCustomIconAsset(bbB) or ''
end
local hx = {
Target = hw('target'),
Shield = hw('shield'),
Cpu = hw('cpu'),
Crown = hw('crown'),
Coins = hw('coins'),
Gem = hw('gem'),
Swords = hw('swords'),
ChevronDown = hw('chevron-down'),
Minus = hw('minus')
}

local lY = bbu.IsMobile
local Di = ak.DefaultOpen ~= false
local aZ = {
IsOpen = Di,
ActiveTweens = setmetatable({}, {__mode = 'k'}),
Labels = {},
CurrentIslandTask = '',
IslandTransitionId = 0,
LastIslandTransitionAt = 0,
StartTime = tonumber(ak.StartTime) or os.time(),
OldSessionTime = tonumber(ak.OldSessionTime) or 0,
AutoTimer = ak.AutoTimer ~= false
}
local vx = {}

local function cT(Sp)
if Sp then
vx[#vx + 1] = Sp
end
return Sp
end

local function ay(Dj, bbC, bbD)
if aZ.ActiveTweens[Dj] then
pcall(function() aZ.ActiveTweens[Dj]:Cancel() end)
end
local Sq = bbw:Create(Dj, bbD or v.Quick, bbC)
aZ.ActiveTweens[Dj] = Sq
Sq:Play()
return Sq
end

local function bbE(asl)
local asm = aZ.ActiveTweens[asl]
if asm then
aZ.ActiveTweens[asl] = nil
pcall(function() asm:Cancel() end)
end
end

local function Sr(bbF, asn, bbG)
task.spawn(function()
local bbH = bbF.Completed:Wait()
if bbH == Enum.PlaybackState.Completed and (not asn or asn == aZ.IslandTransitionId) then
pcall(bbG)
end
end)
end

local fR = r('ScreenGui', {
Name = asg,
Parent = vw,
DisplayOrder = tonumber(ak.DisplayOrder) or 999999,
IgnoreGuiInset = true,
ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local bbI = ak.Blur ~= false
local lZ = bbI and r('BlurEffect', {
Name = ash,
Parent = asd,
Size = Di and 14 or 0
}) or nil

local function Ss(bbJ, bbK, bbL, bbM, bbN, bbO)
local aso = r('UIStroke', {
Name = 'Stroke',
Parent = bbJ,
Color = Color3.new(1, 1, 1),
Thickness = bbK or 1.2,
Transparency = 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border
})
local bbP = bbL or v.Border
r('UIGradient', {
Parent = aso,
Rotation = 45,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
ColorSequenceKeypoint.new(0.28, bbP),
ColorSequenceKeypoint.new(0.68, Color3.fromRGB(115, 140, 180)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 240, 255))
}),
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, bbM or 0.16),
NumberSequenceKeypoint.new(0.4, bbN or 0.56),
NumberSequenceKeypoint.new(1, bbO or 0.32)
})
})
return aso
end

local function asp(bbQ, bbR, St, bbS)
local asq = r('Frame', {
Parent = bbQ,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 0),
Size = UDim2.new(1, -(bbS or 28), 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0,
BorderSizePixel = 0,
ZIndex = bbR
})
r('UIGradient', {
Parent = asq,
Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 1),
NumberSequenceKeypoint.new(0.25, St or 0.45),
NumberSequenceKeypoint.new(0.5, (St or 0.45) * 0.72),
NumberSequenceKeypoint.new(0.75, St or 0.45),
NumberSequenceKeypoint.new(1, 1)
})
})
return asq
end

local asr = tostring(ak.Title or 'REZ HUB')
local Su = ak.Verified ~= false
local Dk = vv.EnsureDefaultLogoAsset() or ''


local ass = lY and 308 or 354
local ast = lY and 34 or 36
local vy = UDim2.fromOffset(ass, ast)
local asu = UDim2.new(0.5, 0, 0, lY and 24 or 27)
local er = r('TextButton', {
Name = 'DynamicIsland',
Parent = fR,
AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, lY and 8 or 10),
Size = vy,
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
local bbT = Ss(er, 1.35, v.Cyan, 0.14, 0.52, 0.30)
local Sv = bbT:FindFirstChildOfClass('UIGradient')
local Dl = r('Frame', {
Parent = er,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(9, 9),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 1,
ZIndex = 81
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local Dm = r('Frame', {
Parent = er,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0, 15, 0.5, 0),
Size = UDim2.fromOffset(8, 8),
BackgroundColor3 = v.Emerald,
ZIndex = 82
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})

local Sw = nil
if Su and hu and hu.Utilities and hu.Utilities.Creator and vv.GetCustomIconAsset then
Sw = select(1, vv.GetCustomIconAsset('verified'))
end
local ma = r('Frame', {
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
if Dk ~= '' then
r('ImageLabel', {
Parent = ma,
LayoutOrder = 1,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = Dk,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 82
})
end
r('TextLabel', {
Parent = ma,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 22),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = asr,
TextColor3 = v.Gold,
TextSize = lY and 11 or 12,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 82
})
if Su then
r('ImageLabel', {
Parent = ma,
LayoutOrder = 3,
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = Sw or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 83
})
end
local bkE = r('Frame', {
Parent = ma,
LayoutOrder = 4,
Size = UDim2.fromOffset(1, 14),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.78,
ZIndex = 82
})
local Dn = r('Frame', {
Parent = er,
Position = UDim2.new(0, 126, 0, 0),
Size = UDim2.new(1, -152, 1, 0),
BackgroundTransparency = 1,
ClipsDescendants = true,
ZIndex = 82
})
local function asv()
if ma.Parent and Dn.Parent then
local asw = 24 + ma.AbsoluteSize.X + 7
Dn.Position = UDim2.new(0, asw, 0, 0)
Dn.Size = UDim2.new(1, -(asw + 26), 1, 0)
end
end
cT(ma:GetPropertyChangedSignal('AbsoluteSize'):Connect(asv))
task.defer(asv)
local jC = r('TextLabel', {
Name = 'CompactTaskLabel',
Parent = Dn,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 0, 0.5, 0),
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamMedium,
Text = tostring(ak.Task or 'Active'),
TextColor3 = v.TextPure,
TextSize = lY and 11 or 12,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 83
})
local asx = r('ImageLabel', {
Parent = er,
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -11, 0.5, 0),
Size = UDim2.fromOffset(13, 13),
BackgroundTransparency = 1,
Image = hx.ChevronDown,
ImageColor3 = v.TextSub,
Rotation = Di and 180 or 0,
ZIndex = 83
})

local function Sx(bbU)
Dl.BackgroundColor3 = bbU or Dm.BackgroundColor3
Dl.Size = UDim2.fromOffset(9, 9)
Dl.BackgroundTransparency = 0.35
ay(Dl, {Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1}, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
if Sv then
Sv.Rotation = 45
ay(Sv, {Rotation = 225}, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
end
end

local function asy(bbV, Do)
local Dp = tostring(bbV or 'Active')
if aZ.CurrentIslandTask == Dp then
return
end
aZ.CurrentIslandTask = Dp
aZ.IslandTransitionId = aZ.IslandTransitionId + 1
local asz = aZ.IslandTransitionId
local asA = os.clock()
local bbW = aZ.LastIslandTransitionAt > 0 and (asA - aZ.LastIslandTransitionAt) < 0.65
aZ.LastIslandTransitionAt = asA
if bbW then
bbE(jC)
jC.Text = Dp
jC.Position = UDim2.new(0, 0, 0.5, 0)
jC.TextTransparency = 0
Dm.BackgroundColor3 = Do or v.Emerald
return
end
Sr(ay(jC, {Position = UDim2.new(0, 0, 0.5, -16), TextTransparency = 1}), asz, function()
jC.Text = Dp
jC.Position = UDim2.new(0, 0, 0.5, 16)
ay(jC, {Position = UDim2.new(0, 0, 0.5, 0), TextTransparency = 0}, v.SpringBouncy)
end)
Sx(Do)
if Do then
Sr(ay(Dm, {BackgroundColor3 = Do, Size = UDim2.fromOffset(11, 11)}), asz, function()
ay(Dm, {Size = UDim2.fromOffset(8, 8)}, v.SpringBouncy)
end)
end
end


local asB = UDim2.fromScale(0.5, 0.5)
local asC = UDim2.fromOffset(620, 448)
local ff = r('Frame', {
Name = 'Dashboard',
Parent = fR,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = asB,
Size = asC,
BackgroundTransparency = 1,
Visible = Di,
ZIndex = 48
})
local asD = r('UIScale', {Parent = ff, Scale = 1})

local function asE()
if not fR.Parent then
return
end
local asF = So.CurrentCamera
local Dq = asF and asF.ViewportSize or Vector2.new(1280, 720)
if lY or Dq.X < 750 or Dq.Y < 500 then
asD.Scale = math.clamp(math.min(Dq.X / 700, Dq.Y / 500), 0.58, 0.86)
else
asD.Scale = 1
end
end
if So.CurrentCamera then
cT(So.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(asE))
asE()
end

local Dr = r('Frame', {
Name = 'AmbientShadowOuter',
Parent = ff,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(0.5, 0, 0.5, 6),
Size = UDim2.new(1, 22, 1, 24),
BackgroundColor3 = Color3.fromRGB(2, 6, 16),
BackgroundTransparency = 0.80,
ZIndex = 48
})
local Sy = r('UICorner', {Parent = Dr, CornerRadius = UDim.new(0, 32)})

local dC = r('Frame', {
Name = 'GlassBody',
Parent = ff,
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = v.Bg,
BackgroundTransparency = 0.28,
ClipsDescendants = true,
ZIndex = 50
})
local Sz = r('UICorner', {Parent = dC, CornerRadius = UDim.new(0, 24)})
r('UIGradient', {
Parent = dC,
Rotation = 100,
Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 62, 94)),
ColorSequenceKeypoint.new(0.4, Color3.fromRGB(19, 28, 45)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 17, 30))
})
})
Ss(dC, 1.45, v.Cyan, 0.10, 0.55, 0.28)
asp(dC, 55, 0.38, 48)


local pS = r('Frame', {
Parent = dC,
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
Parent = pS,
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.fromScale(0.5, 1),
Size = UDim2.new(1, -28, 0, 1),
BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.87,
ZIndex = 53
})

local Ds = r('Frame', {
Parent = pS,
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
if Dk ~= '' then
r('ImageLabel', {
Parent = Ds,
LayoutOrder = 1,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
Image = Dk,
ScaleType = Enum.ScaleType.Fit,
ZIndex = 53
})
end
r('TextLabel', {
Parent = Ds,
LayoutOrder = 2,
Size = UDim2.fromOffset(0, 26),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = asr,
TextColor3 = v.Gold,
TextSize = 17,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
if Su then
r('ImageLabel', {
Parent = Ds,
LayoutOrder = 3,
Size = UDim2.fromOffset(16, 16),
BackgroundTransparency = 1,
Image = Sw or '',
ScaleType = Enum.ScaleType.Fit,
ZIndex = 54
})
end
local SA = r('Frame', {
Parent = Ds,
LayoutOrder = 4,
Size = UDim2.fromOffset(82, 22),
BackgroundColor3 = v.Emerald,
BackgroundTransparency = 0.84,
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Emerald, Thickness = 1, Transparency = 0.48})
})
local bbX = r('Frame', {
Parent = SA,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 9, 0.5, 0),
Size = UDim2.fromOffset(6, 6),
BackgroundColor3 = v.Emerald,
ZIndex = 54
}, {r('UICorner', {CornerRadius = UDim.new(1, 0)})})
local asG = r('TextLabel', {
Parent = SA,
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
Parent = pS,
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

local vz = r('TextButton', {
Parent = pS,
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
Image = hx.Minus,
ImageColor3 = v.TextPure,
ZIndex = 55
})
})


local SB, asH, asI, vA = false, nil, nil, nil
cT(pS.InputBegan:Connect(function(vB)
if vB.UserInputType == Enum.UserInputType.MouseButton1 or vB.UserInputType == Enum.UserInputType.Touch then
SB = true
asI = vB.Position
vA = ff.Position
vB.Changed:Connect(function()
if vB.UserInputState == Enum.UserInputState.End then
SB = false
end
end)
end
end))
cT(pS.InputChanged:Connect(function(SC)
if SC.UserInputType == Enum.UserInputType.MouseMovement or SC.UserInputType == Enum.UserInputType.Touch then
asH = SC
end
end))
cT(asc.InputChanged:Connect(function(asJ)
if asJ == asH and SB and aZ.IsOpen then
local asK = asJ.Position - asI
ff.Position = UDim2.new(vA.X.Scale, vA.X.Offset + asK.X, vA.Y.Scale, vA.Y.Offset + asK.Y)
end
end))

local function pT(bbY, bbZ, bca, bcb)
local mb = r('Frame', {
Parent = bbY,
Position = bbZ,
Size = bca,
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
Ss(mb, 1.1, bcb, 0.24, 0.66, 0.44)
asp(mb, 54, 0.56, 20)
cT(mb.MouseEnter:Connect(function() ay(mb, {BackgroundTransparency = 0.83}) end))
cT(mb.MouseLeave:Connect(function() ay(mb, {BackgroundTransparency = 0.91}) end))
return mb
end


local SD = pT(dC, UDim2.fromOffset(14, 54), UDim2.new(1, -28, 0, 40), v.Border)
local bcc = hv and hv.UserId or 1
r('ImageLabel', {
Parent = SD,
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 8, 0.5, 0),
Size = UDim2.fromOffset(28, 28),
BackgroundTransparency = 1,
Image = string.format('rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150', bcc),
ZIndex = 53
}, {
r('UICorner', {CornerRadius = UDim.new(1, 0)}),
r('UIStroke', {Color = v.Gold, Thickness = 1.2, Transparency = 0.35})
})
r('TextLabel', {
Parent = SD,
Position = UDim2.fromOffset(44, 0),
Size = UDim2.new(0.44, -46, 1, 0),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = hv and (tostring(hv.DisplayName) .. ' (@' .. tostring(hv.Name) .. ')') or 'Player',
TextColor3 = v.TextPure,
TextSize = 12.5,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local Dt = r('TextLabel', {
Parent = SD,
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


local asL = pT(dC, UDim2.fromOffset(14, 102), UDim2.fromOffset(368, 140), v.Gold)
r('Frame', {
Parent = asL,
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
Image = hx.Target,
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
local Du = r('TextLabel', {
Parent = asL,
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


local asM = r('Frame', {
Parent = dC,
Position = UDim2.fromOffset(390, 102),
Size = UDim2.fromOffset(216, 140),
BackgroundTransparency = 1,
ZIndex = 52
})
local SE = pT(asM, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 66), v.Cyan)
r('ImageLabel', {Parent = SE, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hx.Shield, ImageColor3 = v.Cyan, ZIndex = 53})
r('TextLabel', {Parent = SE, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.AuxiliaryTitle or 'AUXILIARY TASK'), TextColor3 = v.Cyan, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local asN = r('TextLabel', {Parent = SE, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.SideTask or 'None'), TextColor3 = v.TextSub, TextSize = 11.5, LineHeight = 1.16, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

local SF = pT(asM, UDim2.fromOffset(0, 74), UDim2.new(1, 0, 0, 66), v.Emerald)
r('ImageLabel', {Parent = SF, Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = hx.Cpu, ImageColor3 = v.Emerald, ZIndex = 53})
r('TextLabel', {Parent = SF, Position = UDim2.fromOffset(28, 7), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.EngineTitle or 'ENGINE CONTROLLER'), TextColor3 = v.Emerald, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local asO = r('TextLabel', {Parent = SF, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamMedium, Text = tostring(ak.Engine or 'Idle'), TextColor3 = v.TextSub, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})


local bcd = r('Frame', {
Parent = dC,
Position = UDim2.fromOffset(14, 250),
Size = UDim2.new(1, -28, 0, 72),
BackgroundTransparency = 1,
ZIndex = 52
})
local SG = {
{Key = 'Stat1', Label = 'PLAYER LEVEL', Value = '0', Icon = hx.Crown, Color = v.Emerald},
{Key = 'Stat2', Label = 'BELI WEALTH', Value = '$ 0', Icon = hx.Coins, Color = v.Amber},
{Key = 'Stat3', Label = 'FRAGMENTS', Value = '0', Icon = hx.Gem, Color = v.Purple}
}
local asP = typeof(ak.Stats) == 'table' and #ak.Stats > 0 and ak.Stats or SG
local SH = math.min(3, #asP)
local mc = {}
local asQ = math.floor((592 - (11 * (SH - 1))) / SH)
for Dv = 1, SH do
local hy = asP[Dv]
local vC = SG[Dv] or SG[1]
local Dw = typeof(hy.Color) == 'Color3' and hy.Color or vC.Color
local Dx = hy.Icon or vC.Icon
local Dy = pT(bcd, UDim2.fromOffset((Dv - 1) * (asQ + 11), 0), UDim2.new(0, asQ, 1, 0), Dw)
local bce = r('Frame', {
Parent = Dy,
Position = UDim2.fromOffset(10, 8),
Size = UDim2.fromOffset(20, 20),
BackgroundColor3 = Dw,
BackgroundTransparency = 0.83,
ZIndex = 53
}, {r('UICorner', {CornerRadius = UDim.new(0, 6)})})
local asR = r('ImageLabel', {
Parent = bce,
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(12, 12),
BackgroundTransparency = 1,
ImageColor3 = Dw,
ZIndex = 54
})
if typeof(Dx) == 'string' and not Dx:match('^rbx') and hu and hu.Utilities and hu.Utilities.Icons then
hu.Utilities.Icons:SetIcon(asR, Dx)
else
asR.Image = tostring(Dx)
end
local bcf = r('TextLabel', {
Parent = Dy,
Position = UDim2.fromOffset(35, 10),
Size = UDim2.new(1, -44, 0, 15),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hy.Label or hy.Title or vC.Label),
TextColor3 = Dw,
TextSize = 10,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local bcg = r('TextLabel', {
Parent = Dy,
Position = UDim2.fromOffset(12, 32),
Size = UDim2.new(1, -24, 0, 32),
BackgroundTransparency = 1,
IgnoreFontFamily = true,
Font = Enum.Font.GothamBold,
Text = tostring(hy.Value or vC.Value),
TextColor3 = v.TextPure,
TextSize = 20,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 53
})
local asS = {Key = hy.Key or vC.Key, Title = bcf, Value = bcg, Card = Dy}
mc[Dv] = asS
if hy.Key then
mc[hy.Key] = asS
end
end


local SI = pT(dC, UDim2.fromOffset(14, 330), UDim2.new(1, -28, 0, 104), v.Purple)
r('ImageLabel', {Parent = SI, Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = hx.Swords, ImageColor3 = v.Purple, ZIndex = 53})
r('TextLabel', {Parent = SI, Position = UDim2.fromOffset(32, 9), Size = UDim2.new(1, -44, 0, 14), BackgroundTransparency = 1, IgnoreFontFamily = true, Font = Enum.Font.GothamBold, Text = tostring(ak.ArsenalTitle or 'COMBAT MASTERY / ARSENAL'), TextColor3 = v.Purple, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
local asT = r('TextLabel', {
Parent = SI,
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

local function bch(bci)
local asU = bci == true
aZ.IsOpen = asU
if asU then
ff.Visible = true
ff.Position = asu
ff.Size = vy
dC.BackgroundTransparency = 0.86
Dr.BackgroundTransparency = 1
Sz.CornerRadius = UDim.new(1, 0)
Sy.CornerRadius = UDim.new(1, 0)
ay(asx, {Rotation = 180}, v.SpringBouncy)
Sx(v.Gold)
ay(ff, {Position = asB, Size = asC}, v.SpringExpand)
ay(dC, {BackgroundTransparency = 0.28}, v.SpringExpand)
ay(Dr, {BackgroundTransparency = 0.80}, v.SpringExpand)
ay(Sz, {CornerRadius = UDim.new(0, 24)}, v.SpringExpand)
ay(Sy, {CornerRadius = UDim.new(0, 32)}, v.SpringExpand)
if lZ then
ay(lZ, {Size = 14}, v.Quick)
end
else
ay(asx, {Rotation = 0}, v.SpringBouncy)
local bcj = ay(ff, {Position = asu, Size = vy}, v.SpringCollapse)
ay(dC, {BackgroundTransparency = 0.90}, v.SpringCollapse)
ay(Dr, {BackgroundTransparency = 1}, v.SpringCollapse)
ay(Sz, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
ay(Sy, {CornerRadius = UDim.new(1, 0)}, v.SpringCollapse)
if lZ then
ay(lZ, {Size = 0}, v.Quick)
end
Sr(bcj, nil, function()
if not aZ.IsOpen then
ff.Visible = false
Sx(v.Emerald)
end
end)
end
end

local al = {
GUI = fR,
State = aZ,
StatsSlots = mc,
Instances = {
Task1 = Du,
MainTextLabel = Du,
Task2 = asN,
DebugLine = asO,
Currencies = mc[1] and mc[1].Value,
Melees = asT,
LiveTime = Dt
}
}

local function asV(cx)
local Dz = v.Emerald
if cx:find('error') or cx:find('loi') or cx:find('fail') or cx:find('danger') or cx:find('die') then
Dz = v.ErrorRed
elseif cx:find('raid') or cx:find('boss') or cx:find('mirage') or cx:find('kitsune') or cx:find('v4') or cx:find('stronghold') then
Dz = v.Purple
elseif cx:find('hop') or cx:find('wait') or cx:find('server') or cx:find('loading') then
Dz = v.Amber
end
return Dz
end

function al:SetTask(bck, SJ)
local DA = tostring(bck or 'Idle')
local asW = (typeof(SJ) == 'string' and SJ ~= '') and (DA .. '\n<font color="#7DD3FC">' .. SJ .. '</font>') or DA
Du.Text = asW
local bcl = DA:gsub('<[^>]+>', ''):match('^[^\n]+') or DA
local bcm = asV(asW:lower())
asy(bcl, bcm)
end

function al:SetSideTask(bcn)
asN.Text = tostring(bcn or 'None')
end

function al:SetEngine(bco)
asO.Text = tostring(bco or 'Idle')
end
al.SetController = al.SetEngine

function al:SetStat(bcp, asX, SK)
local SL = mc[bcp]
if SL then
if asX ~= nil then
SL.Value.Text = tostring(asX)
end
if typeof(SK) == 'string' and SK ~= '' then
SL.Title.Text = SK
end
end
end

function al:SetStats(asY)
if typeof(asY) ~= 'table' then
return
end
for asZ, pU in next, asY do
if typeof(pU) == 'table' then
al:SetStat(asZ, pU.Value or pU[1], pU.Label or pU.Title)
else
al:SetStat(asZ, pU)
end
end
end

function al:SetArsenal(bcq)
asT.Text = tostring(bcq or 'None')
end
al.SetMelees = al.SetArsenal

function al:SetTime(ata, atb)
if atb ~= nil then
Dt.Text = 'Session: ' .. tostring(ata) .. ' | Total: ' .. tostring(atb)
else
Dt.Text = tostring(ata or '')
end
end

function al:SetStatus(bcr, atc)
local SM = typeof(atc) == 'Color3' and atc or v.Emerald
asG.Text = tostring(bcr or 'ACTIVE')
asG.TextColor3 = SM
bbX.BackgroundColor3 = SM
SA.BackgroundColor3 = SM
end

function al:SetText(hz, md)
if hz == 'Task1' or hz == 'MainTextLabel' then
local DB = tostring(md or '')
Du.Text = DB
local bcs = DB:gsub('<[^>]+>', ''):match('^[^\n]+') or DB
asy(bcs, asV(DB:lower()))
elseif hz == 'Task2' then
al:SetSideTask(md)
elseif hz == 'DebugLine' then
al:SetEngine(md)
elseif hz == 'Melees' then
al:SetArsenal(md)
elseif hz == 'LiveTime' then
al:SetTime(md)
elseif hz == 'Currencies' then
al:SetStat(1, md)
elseif mc[hz] then
al:SetStat(hz, md)
end
end

function al:Toggle(atd)
bch(atd == nil and (not aZ.IsOpen) or atd)
end
al.ToggleUI = al.Toggle
al.ToggleInterface = al.Toggle

cT(er.MouseButton1Click:Connect(function()
ay(er, {Size = vy}, v.SpringBouncy)
al:Toggle()
end))
cT(er.MouseEnter:Connect(function()
ay(er, {Size = UDim2.fromOffset(ass + 12, ast + 2), BackgroundTransparency = 0.18}, v.SpringBouncy)
end))
cT(er.MouseLeave:Connect(function()
ay(er, {Size = vy, BackgroundTransparency = 0.26}, v.SpringBouncy)
end))
cT(vz.MouseButton1Click:Connect(function() al:Toggle(false) end))
cT(vz.MouseEnter:Connect(function() ay(vz, {BackgroundTransparency = 0.74}) end))
cT(vz.MouseLeave:Connect(function() ay(vz, {BackgroundTransparency = 0.88}) end))

local ate = ak.MinimizeKey
cT(asc.InputBegan:Connect(function(SN, bct)
if bct or not fR.Parent then
return
end
if (ate and SN.KeyCode == ate) or SN.KeyCode == Enum.KeyCode.RightControl or SN.KeyCode == Enum.KeyCode.Insert then
al:Toggle()
end
end))

if aZ.AutoTimer then
local atf = ''
local function atg(pV)
pV = math.max(0, math.floor(pV))
local ath = math.floor(pV / 86400)
local SO = math.floor((pV % 86400) / 3600)
local SP = math.floor((pV % 3600) / 60)
local ati = pV % 60
if ath > 0 then
return string.format('%dd %02dh %02dm', ath, SO, SP)
elseif SO > 0 then
return string.format('%02dh %02dm %02ds', SO, SP, ati)
else
return string.format('%02dm %02ds', SP, ati)
end
end
task.spawn(function()
while fR and fR.Parent do
local atj = os.time() - aZ.StartTime
local bcu = atj + aZ.OldSessionTime
local SQ = 'Session: ' .. atg(atj) .. ' | Total: ' .. atg(bcu)
if SQ ~= atf then
atf = SQ
Dt.Text = SQ
end
task.wait(1)
end
end)
end

function al:Destroy()
for atk = #vx, 1, -1 do
local SR = vx[atk]
vx[atk] = nil
if SR and SR.Connected then
SR:Disconnect()
end
end
if lZ and lZ.Parent then
lZ:Destroy()
end
if fR and fR.Parent then
fR:Destroy()
end
end

return al
end

return ase
end)()
end,




[146] = function()
local bkF, bkG, bkH = g(146)
return (function(...)
local SS = game:GetService('HttpService')
local ST = {
MaxVideoSeconds = 30
}

local SU = table.clone or function(atl)
local atm = {}
for atn = 1, #atl do
atm[atn] = atl[atn]
end
return atm
end

local function me(bcv, ato)
local bcw, bcx = string.byte(bcv, ato, ato + 1)
return (bcw or 0) + (bcx or 0) * 256
end

local function mf(bcy, atp)
local bcz, bcA, bcB, atq = string.byte(bcy, atp, atp + 3)
if not atq then
return 0
end
return ((bcz * 256 + bcA) * 256 + bcB) * 256 + atq
end

local function SV(atr, ats)
local bcC = mf(atr, ats)
local bcD = mf(atr, ats + 4)
return bcC * 4294967296 + bcD
end

local function bcE(att, DC, SW)
if SW ~= 4 and SW ~= 8 then
return nil
end
if SW == 4 then
local atu, atv, bcF, atw = string.byte(att, DC, DC + 3)
if not atw then return nil end
local bcG = atu >= 128 and -1 or 1
local SX = ((atu % 128) * 2) + math.floor(atv / 128)
local bcH = ((atv % 128) * 65536 + bcF * 256 + atw) / 8388608
if SX == 0 then
return 0
elseif SX == 255 then
return nil
end
return bcG * (1 + bcH) * (2 ^ (SX - 127))
else
local atx, aty, bcI, bcJ, bcK, bcL, bcM, atz = string.byte(att, DC, DC + 7)
if not atz then return nil end
local bcN = atx >= 128 and -1 or 1
local SY = ((atx % 128) * 16) + math.floor(aty / 16)
local bcO = ((((((aty % 16) * 256 + bcI) * 256 + bcJ) * 256 + bcK) * 256 + bcL) * 256 + bcM) * 256 + atz
if SY == 0 then
return 0
elseif SY == 2047 then
return nil
end
return bcN * (1 + bcO / 4503599627370496) * (2 ^ (SY - 1023))
end
end

function ST.InspectMp4Duration(aH)
if typeof(aH) ~= 'string' or #aH < 16 then
return nil
end
if string.sub(aH, 5, 8) == 'ftyp' then
local DD = #aH
local fg = 1
while fg + 8 <= DD do
local mg = mf(aH, fg)
local bcP = string.sub(aH, fg + 4, fg + 7)
local SZ = 8
if mg == 1 and fg + 16 <= DD then
mg = SV(aH, fg + 8)
SZ = 16
elseif mg == 0 then
mg = DD - fg + 1
end
if mg < SZ then
break
end
local pW = math.min(DD, fg + mg - 1)
if bcP == 'moov' then
local fS = fg + SZ
while fS + 8 <= pW do
local pX = mf(aH, fS)
local bcQ = string.sub(aH, fS + 4, fS + 7)
local Ta = 8
if pX == 1 and fS + 16 <= pW then
pX = SV(aH, fS + 8)
Ta = 16
elseif pX == 0 then
pX = pW - fS + 1
end
if pX < Ta then
break
end
if bcQ == 'mvhd' then
local jD = fS + Ta
if jD + 19 <= pW then
local atA = string.byte(aH, jD) or 0
local DE, DF = 0, 0
if atA == 0 and jD + 19 <= pW then
DE = mf(aH, jD + 12)
DF = mf(aH, jD + 16)
elseif atA == 1 and jD + 31 <= pW then
DE = mf(aH, jD + 20)
DF = SV(aH, jD + 24)
end
if DE > 0 and DF >= 0 then
return DF / DE
end
end
end
fS = fS + pX
end
end
fg = fg + mg
end
elseif string.sub(aH, 1, 4) == '\26\69\223\163' then
local Tb = math.min(#aH, 65536)
local DG = string.find(aH, '\21\73\169\102', 1, true)
if DG and DG < Tb then
local atB = 1000000
local DH = string.find(aH, '\42\215\177', DG, true)
if DH and DH + 5 <= Tb then
local Tc = (string.byte(aH, DH + 3) or 0) % 128
if Tc >= 1 and Tc <= 8 then
local DI = 0
for bcR = 1, Tc do
DI = DI * 256 + (string.byte(aH, DH + 3 + bcR) or 0)
end
if DI > 0 then
atB = DI
end
end
end
local DJ = string.find(aH, '\68\137', DG, true)
if DJ and DJ + 6 <= Tb then
local Td = string.byte(aH, DJ + 2) or 0
local bcS = Td >= 128 and (Td - 128) or Td
local Te = bcE(aH, DJ + 3, bcS)
if Te and Te > 0 then
return (Te * atB) / 1000000000
end
end
end
end
return nil
end

local function bcT(atC, Tf, atD)
local pY = 2 ^ Tf
local DK = pY + 1
local fT = DK + 1
local fU = Tf + 1
local Tg = 2 ^ fU
local atE, atF, Th = {}, {}, {}
local function bcU()
fT = DK + 1
fU = Tf + 1
Tg = 2 ^ fU
end
local DL = {}
local fh = 0
local vD, pZ = 0, 0
local DM, bcV = 1, #atC
local function bcW()
while pZ < fU do
if DM > bcV then
return DK
end
local bcX = string.byte(atC, DM)
DM = DM + 1
vD = vD + bcX * (2 ^ pZ)
pZ = pZ + 8
end
local atG = 2 ^ fU
local bcY = vD % atG
vD = math.floor(vD / atG)
pZ = pZ - fU
return bcY
end

local es = -1
local Ti = {}
while fh < atD do
local qa = bcW()
if qa == pY then
bcU()
es = -1
elseif qa == DK then
break
elseif es == -1 then
local atH = qa
if atH < pY then
fh = fh + 1
DL[fh] = atH
es = qa
end
else
local jE = 0
local fV = qa
if fV == fT then
jE = jE + 1
Ti[jE] = es < pY and es or Th[es]
fV = es
elseif fV > fT then
break
end
while fV >= pY and fV < 4096 do
jE = jE + 1
Ti[jE] = atF[fV]
fV = atE[fV]
if not fV or jE > 4096 then
break
end
end
local atI = fV
if fT < 4096 then
atE[fT] = es
atF[fT] = atI
Th[fT] = es < pY and es or Th[es]
fT = fT + 1
if fT == Tg and fU < 12 then
fU = fU + 1
Tg = 2 ^ fU
end
end
fh = fh + 1
DL[fh] = atI
for bcZ = jE, 1, -1 do
fh = fh + 1
DL[fh] = Ti[bcZ]
if fh >= atD then
break
end
end
es = qa
end
end
return DL
end

local function DN(atJ, mh)
local bda = #atJ
while mh <= bda do
local atK = string.byte(atJ, mh) or 0
mh = mh + 1
if atK == 0 then
break
end
mh = mh + atK
end
return mh
end

function ST.DecodeGifToAtlas(an, atL)
local qb = atL .. '_atlas.png'
local Tj = atL .. '_atlas.json'
if typeof(isfile) == 'function' and typeof(readfile) == 'function' and isfile(qb) and isfile(Tj) then
local bdb, Tk = pcall(readfile, Tj)
if bdb and typeof(Tk) == 'string' and Tk ~= '' then
local bdc, fW = pcall(SS.JSONDecode, SS, Tk)
if bdc and typeof(fW) == 'table' and fW.cols and fW.rows and fW.cellW and fW.cellH and fW.count then
fW.kind = 'atlas'
fW.imagePath = qb
fW.bmpPath = qb
return fW
end
end
end
if typeof(an) ~= 'string' or #an < 14 then
return nil
end
local atM = string.sub(an, 1, 6)
if atM ~= 'GIF87a' and atM ~= 'GIF89a' then
return nil
end
local et = me(an, 7)
local hA = me(an, 9)
if et <= 0 or hA <= 0 or et > 2048 or hA > 2048 then
return nil
end
local atN = string.byte(an, 11) or 0
local bdd = string.byte(an, 12) or 0
local M = 14
local vE = nil
if atN >= 128 then
local atO = 2 ^ ((atN % 8) + 1)
vE = {}
for Tl = 0, atO - 1 do
local bde, bdf, bdg = string.byte(an, M + Tl * 3, M + Tl * 3 + 2)
vE[Tl] = {bde or 0, bdf or 0, bdg or 0}
end
M = M + atO * 3
end


local qc = 0
local bH = M
local qd = #an
while bH <= qd do
local Tm = string.byte(an, bH)
bH = bH + 1
if Tm == 59 then
break
elseif Tm == 33 then
bH = bH + 1
bH = DN(an, bH)
elseif Tm == 44 then
if bH + 9 > qd then break end
local atP = string.byte(an, bH + 8) or 0
bH = bH + 9
if atP >= 128 then
bH = bH + (2 ^ ((atP % 8) + 1)) * 3
end
bH = bH + 1
bH = DN(an, bH)
qc = qc + 1
else
break
end
end
if qc == 0 then
return nil
end

local atQ = 28
local bdh = math.max(1, qc / atQ)
local Tn = {}
local atR = 0
for bdi = 0, math.min(qc, atQ) - 1 do
atR = math.min(qc, math.floor(bdi * bdh) + 1)
Tn[atR] = true
end
local DO = 0
for _, _ in next, Tn do
DO = DO + 1
end
local qe = math.max(1, math.ceil(math.sqrt(DO)))
local To = math.max(1, math.ceil(DO / qe))
local atS = math.min((1024 / qe) / et, (1024 / To) / hA, 1)
local jF = math.max(16, math.floor((et * atS) / 2) * 2)
local qf = math.max(16, math.floor((hA * atS) / 2) * 2)
local bdj = qe * jF
local atT = To * qf


local bdk = et * hA
local qg = (vE and vE[bdd]) or {12, 16, 26}
local qh, qi, qj = {}, {}, {}
for Tp = 1, bdk do
qh[Tp] = qg[1]
qi[Tp] = qg[2]
qj[Tp] = qg[3]
end

local atU, atV, atW, DP = {}, {}, {}, {}
local DQ, Tq, vF = 8, nil, 0
local DR = 0
local fi = 0

while M <= qd do
local Tr = string.byte(an, M)
M = M + 1
if Tr == 59 then
break
elseif Tr == 33 then
local bdl = string.byte(an, M) or 0
M = M + 1
if bdl == 249 then
local atX = string.byte(an, M) or 0
M = M + 1
if atX >= 4 and M + 3 <= qd then
local atY = string.byte(an, M) or 0
vF = math.floor(atY / 4) % 8
Tq = (atY % 2 == 1) and (string.byte(an, M + 3) or 0) or nil
local atZ = me(an, M + 1)
DQ = atZ >= 2 and atZ or 8
end
M = M + atX
M = DN(an, M)
else
M = DN(an, M)
end
elseif Tr == 44 then
if M + 9 > qd then break end
local Ts = me(an, M)
local Tt = me(an, M + 2)
local DS = me(an, M + 4)
local DT = me(an, M + 6)
local Tu = string.byte(an, M + 8) or 0
M = M + 9
local DU = vE
if Tu >= 128 then
local aua = 2 ^ ((Tu % 8) + 1)
DU = {}
for Tv = 0, aua - 1 do
local bdm, bdn, bdo = string.byte(an, M + Tv * 3, M + Tv * 3 + 2)
DU[Tv] = {bdm or 0, bdn or 0, bdo or 0}
end
M = M + aua * 3
end
local bdp = string.byte(an, M) or 8
M = M + 1
local Tw = {}
while M <= qd do
local Tx = string.byte(an, M) or 0
M = M + 1
if Tx == 0 then break end
Tw[#Tw + 1] = string.sub(an, M, M + Tx - 1)
M = M + Tx
end

DR = DR + 1
local Ty, aub, auc
if vF == 3 then
Ty, aub, auc = SU(qh), SU(qi), SU(qj)
end

local bdq = bcT(table.concat(Tw), bdp, DS * DT)
local bdr = (math.floor(Tu / 64) % 2) == 1
local DV
if bdr then
DV = {}
local Tz = 0
local bds = {0, 4, 2, 1}
local bdt = {8, 8, 4, 2}
for aud = 1, 4 do
local DW = bds[aud]
while DW < DT do
Tz = Tz + 1
DV[Tz] = DW
DW = DW + bdt[aud]
end
end
end

for TA = 0, DT - 1 do
local TB = Tt + (DV and DV[TA + 1] or TA)
if TB >= 0 and TB < hA then
local bdu = TA * DS
local bdv = TB * et
for aue = 0, DS - 1 do
local TC = bdq[bdu + aue + 1]
if TC ~= nil and TC ~= Tq then
local TD = Ts + aue
if TD >= 0 and TD < et then
local DX = DU and DU[TC]
if DX then
local TE = bdv + TD + 1
qh[TE] = DX[1]
qi[TE] = DX[2]
qj[TE] = DX[3]
end
end
end
end
end
end

if Tn[DR] then
fi = fi + 1
local auf, aug, auh = {}, {}, {}
for aui = 0, qf - 1 do
local bdw = math.min(hA - 1, math.floor((aui + 0.5) * hA / qf))
local bdx = bdw * et
local bdy = aui * jF
for auj = 0, jF - 1 do
local bdz = math.min(et - 1, math.floor((auj + 0.5) * et / jF))
local TF = bdx + bdz + 1
local TG = bdy + auj + 1
auf[TG] = qh[TF]
aug[TG] = qi[TF]
auh[TG] = qj[TF]
end
end
atU[fi] = auf
atV[fi] = aug
atW[fi] = auh
DP[fi] = DQ / 100
elseif fi > 0 then
DP[fi] = (DP[fi] or 0.08) + (DQ / 100)
end

if vF == 2 then
for bdA = Tt, math.min(hA - 1, Tt + DT - 1) do
local bdB = bdA * et
for bdC = Ts, math.min(et - 1, Ts + DS - 1) do
local TH = bdB + bdC + 1
qh[TH] = qg[1]
qi[TH] = qg[2]
qj[TH] = qg[3]
end
end
elseif vF == 3 and Ty then
qh, qi, qj = Ty, aub, auc
end

DQ, Tq, vF = 8, nil, 0
if task and task.wait and (DR % 8 == 0) then
task.wait()
end
else
break
end
end

if fi == 0 then
return nil
end


local function vG(DY)
local bdD = DY % 256
local bdE = math.floor(DY / 256) % 256
local bdF = math.floor(DY / 65536) % 256
local bdG = math.floor(DY / 16777216) % 256
return string.char(bdG, bdF, bdE, bdD)
end
local auk = {}
for aul = 0, 255 do
local qk = aul
for _ = 1, 8 do
if bit32.band(qk, 1) == 1 then
qk = bit32.bxor(bit32.rshift(qk, 1), 0xEDB88320)
else
qk = bit32.rshift(qk, 1)
end
end
auk[aul] = qk
end
local function bdH(aum)
local DZ = 0xFFFFFFFF
for bdI = 1, #aum do
local bdJ = string.byte(aum, bdI)
DZ = bit32.bxor(bit32.rshift(DZ, 8), auk[bit32.band(bit32.bxor(DZ, bdJ), 0xFF)])
end
return bit32.bxor(DZ, 0xFFFFFFFF)
end
local function TI(bdK, aun)
local auo = bdK .. aun
return vG(#aun) .. auo .. vG(bdH(auo))
end

local aup = {}
local Ea = {}
local bdL = string.rep('\0', jF * 3)
for TJ = 0, atT - 1 do
local auq = math.floor(TJ / qf)
local bdM = TJ - (auq * qf)
local bdN = bdM * jF
local mi = 1
Ea[1] = '\0'
for bdO = 0, qe - 1 do
local TK = auq * qe + bdO + 1
local aur = atU[TK]
local bdP = atV[TK]
local bdQ = atW[TK]
if aur then
for bdR = 1, jF do
local TL = bdN + bdR
mi = mi + 1
Ea[mi] = string.char(aur[TL] or 0, bdP[TL] or 0, bdQ[TL] or 0)
end
else
mi = mi + 1
Ea[mi] = bdL
end
end
aup[TJ + 1] = table.concat(Ea, '', 1, mi)
end
local TM = table.concat(aup)


local vH = #TM
local mj = {'\120\1'}
local mk = 1
while mk <= vH do
local ql = math.min(65535, vH - mk + 1)
local bdS = (mk + ql - 1) >= vH
local aus = 65535 - ql
mj[#mj + 1] = string.char(
bdS and 1 or 0,
ql % 256, math.floor(ql / 256),
aus % 256, math.floor(aus / 256)
)
mj[#mj + 1] = string.sub(TM, mk, mk + ql - 1)
mk = mk + ql
end
local qm, vI = 1, 0
local Eb = 1
while Eb <= vH do
local aut = math.min(vH, Eb + 2047)
for bdT = Eb, aut do
qm = qm + string.byte(TM, bdT)
vI = vI + qm
end
qm = qm % 65521
vI = vI % 65521
Eb = aut + 1
end
mj[#mj + 1] = vG(vI * 65536 + qm)

local bdU = vG(bdj) .. vG(atT) .. '\8\2\0\0\0'
local bdV = '\137PNG\13\10\26\10'
.. TI('IHDR', bdU)
.. TI('IDAT', table.concat(mj))
.. TI('IEND', '')

local vJ = {
cols = qe,
rows = To,
cellW = jF,
cellH = qf,
count = fi,
delays = DP
}
if typeof(writefile) == 'function' then
pcall(writefile, qb, bdV)
pcall(writefile, Tj, SS:JSONEncode(vJ))
end
vJ.kind = 'atlas'
vJ.imagePath = qb
vJ.bmpPath = qb
return vJ
end

return ST
end)()
end,




[147] = function()
local bkI, bdW, hB = g(147)
return (function(...)
local hC = bdW.Parent.Parent
local cU = hB(hC.Modules.Creator)
local Ec = hB(hC.Modules.Layout)
local ml = hB(hC.Modules.Icons)
local bdX = hB(hC.Modules.Acrylic)
local TN = hB(hC.Themes)
local auu = hB(hC.Packages.Signal)
local auv = hB(hC.Components.Element)
local bdY = hB(hC.Components.Textbox)
local TO = hB(hC.Components.Button)
local K = cU.New

local bdZ = game:GetService('Players')
local jG = game:GetService('RunService')
local TP = game:GetService('GuiService')
local Ed = game:GetService('TweenService')
local Ee = game:GetService('UserInputService')
local Ef = game:GetService('Workspace')

local vK = {}
local qn = nil





local fX = 1187
local TQ = 1326
local Eg = 1055
local auw = 8
local aux = Eg / fX
local bea = (370 + 720) / fX

local fY = {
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

local function mm()
local beb, bec = pcall(function() return TP.ReducedMotionEnabled end)
return beb and bec == true
end

local function auy(bed, bee)
local Eh = bed - bee
if Eh <= 0 or Eh >= 0.28 then return 0 end
local TR = math.min(Eh / 0.082, (0.28 - Eh) / 0.164, 1)
return TR * TR * (3 - 2 * TR)
end

local function bef(TS, TT, jH)
jH = typeof(jH) == 'table' and jH or {}
if typeof(TT) ~= 'string' or TT == '' then return nil end
local dD = jH.Width or 164
local auz = jH.Position or UDim2.fromOffset(0, 0)
local vL = jH.BackZIndex or 1
local TU = jH.FrontZIndex or 6
local qo = 2
local fZ = math.floor(dD * Eg / fX + 0.5)
local mn = math.floor(dD * TQ / fX + 0.5)

local function Ei(beg, beh, bei, bej, bek, bel)
local hD = Instance.new('Frame')
hD.Name = beg
hD.BackgroundTransparency = 1
hD.BorderSizePixel = 0
hD.Position = bei
hD.Size = bej
hD.ZIndex = bek
hD.ClipsDescendants = bel
hD.Parent = beh
return hD
end
local function Ej(bem, ben, Ek)
local ga = Instance.new('ImageLabel')
ga.Name = 'CharacterSprite'
ga.BackgroundTransparency = 1
ga.BorderSizePixel = 0
ga.AnchorPoint = Vector2.new(0.5, 0.5)
ga.ZIndex = ben
ga.Image = TT
ga.ImageRectOffset = Vector2.new(Ek.PX, Ek.PY)
ga.ImageRectSize = Vector2.new(Ek.PW, Ek.PH)
ga.Parent = bem
return ga
end

local vM = Ei('CharacterBehindCard', TS, auz, UDim2.fromOffset(dD, mn), vL, false)
local vN = Ei('CharacterInFrontOfCard', TS, auz, UDim2.fromOffset(dD, mn), TU, false)
local vO = Ei('AboveCardEdge', vM, UDim2.fromOffset(0, 0), UDim2.fromOffset(dD, fZ + 1), vL, true)
local TV = Ei('BelowCardEdge', vN, UDim2.fromOffset(0, fZ - qo), UDim2.fromOffset(dD, mn - fZ + qo), TU, true)

local function beo(bep)
dD = math.max(1, bep)
fZ = math.floor(dD * Eg / fX + 0.5)
mn = math.floor(dD * TQ / fX + 0.5)
local auA = UDim2.fromOffset(dD, mn)
vM.Size = auA
vN.Size = auA
vO.Position = UDim2.fromOffset(0, 0)
vO.Size = UDim2.fromOffset(dD, fZ + 1)
TV.Position = UDim2.fromOffset(0, fZ - qo)
TV.Size = UDim2.fromOffset(dD, mn - fZ + qo)
end

local auB = Ej(vO, vL, fY.Base)
local TW = table.create(#fY.Hair)
for beq, ber in ipairs(fY.Hair) do
TW[beq] = Ej(vO, vL + 1, ber)
end
local El = Ej(vO, vL + 2, fY.Eyes)
local auC = Ej(TV, TU, fY.Front)

local vP, auD, qp = 0, jH.Playing ~= false, false
local Em, TX, TY

local function En(TZ, jI, bes, bet, auE, auF, Ua, beu, auG)
local auH = (jI.U + jI.W / 2) * auE
local auI = (jI.V + jI.H / 2) * auF
local auJ, auK = math.cos(Ua), math.sin(Ua)
local bev = jI.X + bes + auH * auJ - auI * auK
local bew = jI.Y + bet + auH * auK + auI * auJ
TZ.Position = UDim2.fromScale(bev / fX, (bew - beu) / auG)
TZ.Size = UDim2.fromScale(jI.W * auE / fX, jI.H * auF / auG)
TZ.Rotation = math.deg(Ua)
end

local function Ub(Uc, vQ)
local mo = Uc * math.pi * 2 / auw
local Eo = vQ and 0 or 3.3 * math.sin(mo) + 1.4 * math.sin(2 * mo + 0.23)
local Ep = vQ and 0 or 2.6 * math.sin(2 * mo - 0.25)
local Ud = fX / dD
local Ue = (fZ + 1) * Ud
local bex = (fZ - qo) * Ud
local bey = (mn - fZ + qo) * Ud
En(auB, fY.Base, Eo, Ep, 1, 1, 0, 0, Ue)
for bez, qq in ipairs(fY.Hair) do
local auL = vQ and 0 or 0.72 * math.sin(2 * mo + qq.Phase)
+ 0.28 * math.sin(3 * mo + 1.31 * qq.Phase + 0.3)
En(TW[bez], qq, Eo, Ep, 1 + qq.Bow * auL, 1, qq.Angle + math.rad(qq.Swing * auL), 0, Ue)
end
En(El, fY.Eyes, Eo, Ep, 1, 1, 0, 0, Ue)
local auM = vQ and 0 or math.max(auy(Uc, 1.98), auy(Uc, 5.49))
El.Visible = auM > 0
El.ImageTransparency = 1 - auM

local auN = vQ and 1 or 1 + 0.029 * math.sin(2 * mo - 0.79) + 0.005 * math.sin(4 * mo - 1.1)
local beA = (fY.Front.Y - Eg) * (auN - 1)
En(auC, fY.Front, Eo, Ep + beA, 1, auN, 0, bex, bey)
end

local function auO()
if Em then Em:Disconnect(); Em = nil end
end
local auP = jG.PreRender or jG.RenderStepped or jG.Heartbeat

local function Uf()
auO()
if qp then return end
local auQ = mm()
Ub(vP, auQ)
if auD and not auQ and auP then
Em = auP:Connect(function(beB)
vP = (vP + math.clamp(beB or 0, 0, 0.1)) % auw
Ub(vP, false)
end)
end
end

local mp = {Back = vM, Front = vN}
function mp:SetPlaying(beC) auD = beC == true; Uf() end
function mp:SetPosition(auR)
if not qp then vM.Position = auR; vN.Position = auR end
end
function mp:SetWidth(Ug)
if not qp and typeof(Ug) == 'number' and Ug > 0 then
beo(Ug)
Ub(vP, mm())
end
end
function mp:SetAtlas(qr)
if qp or typeof(qr) ~= 'string' or qr == '' then return end
auB.Image = qr; El.Image = qr; auC.Image = qr
for _, beD in ipairs(TW) do beD.Image = qr end
end
function mp:Destroy()
if qp then return end
qp = true
auO()
if TX then TX:Disconnect() end
if TY then TY:Disconnect() end
pcall(function() vM:Destroy() end)
pcall(function() vN:Destroy() end)
end

pcall(function() TX = TP:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(Uf) end)
TY = TS.Destroying:Connect(function() mp:Destroy() end)
Uf()
return mp
end




local beE = {
success = Color3.fromRGB(58, 206, 134),
warning = Color3.fromRGB(245, 185, 76),
loading = Color3.fromRGB(245, 185, 76),
error = Color3.fromRGB(240, 88, 108)
}
local auS = {
idle = 'shield',
loading = 'refresh-cw',
success = 'check-circle-2',
warning = 'alert-triangle',
error = 'circle-x'
}

local function auT(auU)
local beF = (auU and auU.Theme) or 'Dark'
local auV = TN[beF] or TN.Dark
return (auV and auV.Accent) or Color3.fromRGB(82, 201, 255)
end

local function vR(auW)
if typeof(auW) ~= 'string' then return '' end
return (auW:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function beG(auX)
if typeof(makefolder) ~= 'function' or typeof(auX) ~= 'string' then return end
local qs = {}
for beH in auX:gmatch('[^/\\]+') do qs[#qs + 1] = beH end
if #qs <= 1 then return end
local vS = ''
for auY = 1, #qs - 1 do
vS = vS == '' and qs[auY] or (vS .. '/' .. qs[auY])
if typeof(isfolder) ~= 'function' or not isfolder(vS) then pcall(makefolder, vS) end
end
end



local qt, vT, beI = 24, 30, 60
local auZ = {folder = 'frames60', w = 156, h = 176, edge = 137, pad = 0}
local bkJ = {folder = 'portrait60', w = 164, h = 185, edge = 144, pad = 2}
local function Uh(beJ, ava)
return math.floor(beJ * ava.h / ava.w + 0.5)
end

local function avb(vU)
local avc = vU.CharacterAsset or vU.CharacterImage or vU.CharacterId
return vU.Character60FPS ~= false and not vU.CharacterUrl and (not avc or avc == '')
end

local function avd(ave, avf)
if not avb(ave) then return nil end
local avg = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
if not avg or typeof(isfile) ~= 'function' then return nil end
local Ui = ave.WindowPortrait and {folder='midnight60', w=156,h=176,edge=150,pad=0} or auZ
local function avh() return avf.IsClosed or avf.Character end
if not cj.series(Ui.folder, 4, avh) then return nil end
local avi = {}
for Uj = 1, qt do
if avh() then return nil end
local beK = cj.path('key_character/' .. Ui.folder .. string.format('/%02d.png', Uj))
local beL, Uk = pcall(avg, beK)
if not beL or typeof(Uk) ~= 'string' or Uk == '' then return nil end
avi[Uj] = Uk
if Uj % 4 == 0 then task.wait() end
end
return avi, Ui
end

local function avj(vV, avk, dE, beM, avl, beN)
local qu = K('Frame', {
Name = 'Portrait60', BackgroundTransparency = 1, Active = false,
ClipsDescendants = true, ZIndex = 6, Parent = vV
})
local hE = {Front = qu, IsPortrait60 = true, Renderer = 'Viewport'}
local Eq, avm = {}, {}
local avn, avo = dE.w + 2 * dE.pad, dE.h + 2 * dE.pad
for Er = 0, vT - 1 do
local avp, avq = Er % 6, math.floor(Er / 6)
Eq[Er] = Vector2.new(-avp * avn - dE.pad, -avq * avo - dE.pad)
avm[Er] = UDim2.fromScale(-avp, -avq)
end

local hF, Es, Et, Eu = false, 0, -1, 0
local Ev, Ul, avr, vW
local eu, vX, Um
local jJ, Un, Ew = {}, {}, {}
local Ex, qv
local function vY()
if vX then vX:Destroy(); vX = nil end
if eu then eu:Destroy(); eu = nil end
for _, beO in pairs(jJ) do beO:Destroy() end
table.clear(jJ)
qv, Et = nil, -1
hE.Renderer = 'Viewport'
end


if beM ~= 'Viewport' and Content then
local beP = pcall(function()
Um = game:GetService('AssetService')
eu = Um:CreateEditableImage({Size = Vector2.new(dE.w, dE.h)})
if not eu then return end
vX = K('ImageLabel', {
Name = 'PortraitCanvas', BackgroundTransparency = 1, Active = false, Selectable = false,
Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = qu
})
vX.ImageContent = Content.fromObject(eu)
hE.Renderer = 'Canvas'
end)
if not beP then vY() end
end



local function beQ(vZ)
if Ew[vZ] then return Ew[vZ] end
local wa = K('ImageLabel', {
Name = 'PortraitPage' .. vZ, Size = UDim2.fromScale(6, 5),
BackgroundTransparency = 1, Active = false, Selectable = false,
ScaleType = Enum.ScaleType.Stretch, Image = avk[vZ],
ImageTransparency = 1, ZIndex = 6, Parent = qu
})
if dE.pad > 0 then
wa.Size = UDim2.fromScale(1, 1)
wa.ImageRectSize = Vector2.new(dE.w, dE.h)
end
Ew[vZ] = wa
task.defer(function()
if not hF then pcall(function() game:GetService('ContentProvider'):PreloadAsync({wa}) end) end
end)
return wa
end

local function beR(jK)
if hF then return end
if not eu then beQ(jK); return end
if jJ[jK] or Un[jK] then return end
Un[jK] = true
local beS, hG = pcall(function()
return Um:CreateEditableImageAsync(Content.fromUri(avk[jK]))
end)
Un[jK] = nil
if not beS then hG = nil end
if hF or not eu or not qv or (jK - qv) % qt > 2 then
if hG then hG:Destroy() end
return
end
if not hG or hG.Size.X ~= avn * 6 or hG.Size.Y ~= avo * 5 then
if hG then hG:Destroy() end
vY()
task.defer(vW)
return
end
jJ[jK] = hG
end

local function avs(Ey)
qv = Ey
task.defer(function()
if hF or qv ~= Ey then return end
for avt, beT in pairs(jJ) do
if (avt - Ey) % qt > 2 then
beT:Destroy()
jJ[avt] = nil
end
end
for beU = 0, 2 do
task.spawn(beR, (Ey - 1 + beU) % qt + 1)
end
end)
end

local function avu(Ez)
if Ez == Et then return true end
local wb, EA = math.floor(Ez / vT) + 1, Ez % vT
if qv ~= wb then avs(wb) end
if eu then
if not jJ[wb] then return false end
if not pcall(eu.DrawImage, eu, Eq[EA], jJ[wb], Enum.ImageCombineType.Overwrite) then
vY()
return false
end
else
local mq = Ew[wb]
if not mq or not mq.IsLoaded then return false end
if dE.pad == 0 then
mq.Position = avm[EA]
else
mq.ImageRectOffset = Vector2.new(-Eq[EA].X, -Eq[EA].Y)
end
if Ex ~= mq then
mq.ImageTransparency = 0
if Ex then Ex.ImageTransparency = 1 end
Ex = mq
end
end
Et = Ez
return true
end

local function avv(beV)

return math.floor(beV + 0.5 + 1e-6) % (qt * vT)
end
local EB = false
local function EC()
if Ev then Ev:Disconnect(); Ev = nil end
end
local function beW(avw)
if hF or not vV.Visible or not vV.Parent or vV.Parent.Enabled == false then return end


local beX = (EB and Et >= 0) and math.clamp(avw, 0, 0.1) * beI or 0
local avx = (Es + beX) % (qt * vT)
local beY = avv(avx)
if avu(beY) then
Es, Eu = avx, 0
if not EB then EC() end
else
Eu += avw
if Eu >= 3 then
if eu then
vY()
Eu = 0
else
EC()
task.defer(function() if not hF then beN(hE) end end)
end
end
end
end
vW = function()
EC()
if hF then return end
local avy = mm()
EB = avl and not avy
if avy then Es = 0 end
if not EB and avu(avv(Es)) then return end
local beZ = jG.PreRender or jG.RenderStepped or jG.Heartbeat
Ev = beZ:Connect(beW)
end
function hE:SetWidth(avz) qu.Size = UDim2.fromOffset(avz, Uh(avz, dE)) end
function hE:SetPosition(bfa) qu.Position = bfa end
function hE:SetPlaying(bfb) avl = bfb == true; vW() end
function hE:Destroy()
if hF then return end
hF = true
EC()
if Ul then Ul:Disconnect() end
avr:Disconnect()
vY()
qu:Destroy()
end
avr = vV.Destroying:Connect(function() hE:Destroy() end)
pcall(function() Ul = TP:GetPropertyChangedSignal('ReducedMotionEnabled'):Connect(vW) end)
avs(1)
vW()
return hE
end

function vK.AttachPortrait(mr, avA)
local dF = mr.Root
local wc = {IsClosed = false}
local ED, gb = {}, nil
local function hH(bfc, bfd)
ED[#ED+1] = bfc:Connect(bfd)
end
local function Uo()
if wc.IsClosed then return end
wc.IsClosed = true
for _, bfe in ipairs(ED) do bfe:Disconnect() end
table.clear(ED)
if mr.Portrait then mr.Portrait:Destroy(); mr.Portrait = nil end
end
hH(dF.Destroying, Uo)
task.spawn(function()
local avB, EE = avd({WindowPortrait=true}, wc)
if wc.IsClosed then return end
if not avB or not dF.Parent then Uo(); return end
local ms = avj(dF, avB, EE, avA.CharacterRenderer, true, function()
Uo()
if dF.Parent then mr:SetPortraitMargin(0) end
end)
mr.Portrait = ms
ms.Front.ZIndex = 10
local Up = K('TextButton', {
Name = 'DragPortrait', Text = '', BackgroundTransparency = 1, AutoButtonColor = false,
Active = true, Selectable = true, ZIndex = 12, Parent = ms.Front
})
local qw, qx, EF, avC, avD = 0, 0, 0, 0, 0
local function EG()
local bff = math.max(0,dF.AbsoluteSize.X - qx - 16)
ms:SetPosition(UDim2.fromOffset(8 + math.floor(qw * bff + 0.5),-EF))
end
local function Uq()
if wc.IsClosed then return end
local wd = dF.Parent.AbsoluteSize
if wd.X <= 0 or wd.Y <= 0 then wd = Ec.GetViewportSize() end
qx = math.clamp(math.floor(math.min(tonumber(avA.PortraitWidth) or 124,
wd.Y * 0.184, wd.X * 0.29)), 56, 156)
EF = math.floor(Uh(qx,EE) * EE.edge / EE.h)
ms:SetWidth(qx)
Up.Size = UDim2.fromOffset(qx,EF)
mr:SetPortraitMargin(EF + 6)
EG()
end
hH(Up.InputBegan,function(EH)
if gb then return end
if EH.UserInputType == Enum.UserInputType.Touch or EH.UserInputType == Enum.UserInputType.MouseButton1 then
gb, avC, avD = EH, EH.Position.X, qw
end
end)
hH(Ee.InputChanged,function(Ur)
if not gb then return end
if Ur ~= gb and not (gb.UserInputType == Enum.UserInputType.MouseButton1 and Ur.UserInputType == Enum.UserInputType.MouseMovement) then return end
qw = math.clamp(avD + (Ur.Position.X - avC) / math.max(1,dF.AbsoluteSize.X - qx - 16), 0, 1)
EG()
end)
hH(Ee.InputEnded,function(Us)
if gb and (Us == gb or (Us.UserInputType == Enum.UserInputType.MouseButton1 and gb.UserInputType == Us.UserInputType)) then gb = nil end
end)
hH(Up.Activated,function(Ut)
if Ut and (Ut.KeyCode == Enum.KeyCode.ButtonA or Ut.KeyCode == Enum.KeyCode.Return) then
qw = qw < 0.35 and 0.5 or (qw < 0.65 and 1 or 0)
EG()
end
end)
hH(dF:GetPropertyChangedSignal('AbsoluteSize'),EG)
hH(dF:GetPropertyChangedSignal('Visible'),function()
if not dF.Visible then gb = nil end
ms:SetPlaying(dF.Visible)
end)
hH(dF.Parent:GetPropertyChangedSignal('AbsoluteSize'),Uq)
if Ef.CurrentCamera then hH(Ef.CurrentCamera:GetPropertyChangedSignal('ViewportSize'),Uq) end
Uq()
ms:SetPlaying(dF.Visible)
end)
end


local function bfg(Uu, Uv)
local EI = (typeof(getcustomasset) == 'function' and getcustomasset)
or (typeof(getsynasset) == 'function' and getsynasset)
local we = Uu.CharacterAsset or Uu.CharacterImage or Uu.CharacterId

if typeof(we) == 'number' or (typeof(we) == 'string' and we ~= '') then
local avE = cU.NormalizeRobloxAsset and cU.NormalizeRobloxAsset(tostring(we))
if avE then Uv(avE); return end
local avF = tostring(we)
if EI and typeof(isfile) == 'function' then
local bfh, bfi = pcall(isfile, avF)
if bfh and bfi then
local bfj, Uw = pcall(EI, avF)
if bfj and typeof(Uw) == 'string' and Uw ~= '' then Uv(Uw); return end
end
end
end

if EI and typeof(isfile) == 'function' then
if cj.fetch('atlas') then
local bfk, Ux = pcall(EI, cj.path('key_character/CharacterAtlas.png'))
if bfk and typeof(Ux) == 'string' and Ux ~= '' then Uv(Ux) end
end
end
end


local function Uy(mt, bfl, Uz)
mt.Title.Visible = false
local avG = K('Frame', {
Name = 'BtnInner',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(1, -14, 1, 0),
BackgroundTransparency = 1,
ZIndex = 3,
Parent = mt.Frame
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, 6),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local avH = K('ImageLabel', {
Name = 'BtnIcon',
LayoutOrder = 1,
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'},
Parent = avG
})
if typeof(Uz) == 'string' and Uz ~= '' then
ml:SetIcon(avH, Uz)
end
local bfm = K('TextLabel', {
Name = 'BtnLabel',
LayoutOrder = 2,
Text = bfl or '',
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Medium, Enum.FontStyle.Normal),
TextSize = Ec.IsMobile and 12 or 13,
TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.fromScale(0, 1),
AutomaticSize = Enum.AutomaticSize.X,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = avG
})
mt.Icon = avH
mt.Label = bfm
mt.Frame.AutoButtonColor = false
mt.Frame.Selectable = true
return mt
end






function vK.New(bI, u)
u = typeof(u) == 'table' and u or {}
if qn and qn.Destroy then
pcall(function() qn:Destroy() end)
end
if typeof(u.Theme) == 'string' and TN[u.Theme] and bI and bI.SetTheme then
pcall(bI.SetTheme, bI, u.Theme, true)
end
if typeof(u.Language) == 'string' and u.Language ~= '' and bI and bI.SetLanguage then
pcall(bI.SetLanguage, bI, u.Language)
end

local EJ = bdZ.LocalPlayer
local EK = u.Parent or (bI and bI.UIContainer)
if not EK then
local bfn, avI = pcall(function() return (gethui or get_hidden_ui)() end)
if bfn and avI then
EK = avI
else
local bfo, bfp = pcall(function() return game:GetService('CoreGui') end)
EK = (bfo and bfp) or (EJ and EJ:FindFirstChildOfClass('PlayerGui')) or (EJ and EJ:WaitForChild('PlayerGui', 5))
end
end

local qy = u.Character ~= false and u.ShowCharacter ~= false
local avJ = (typeof(u.CharacterSide) == 'string' and u.CharacterSide:lower() == 'right') and 'Right' or 'Left'
local UA = u.AllowClose ~= false
local avK = u.SaveKey ~= false
local EL = (typeof(u.SaveFile) == 'string' and u.SaveFile ~= '') and u.SaveFile or 'Rez/saved_key.txt'
local bfq = u.AutoVerifySaved ~= false
local bfr = u.AutoCloseOnSuccess ~= false
local bfs = math.clamp(tonumber(u.SuccessDelay) or 0.55, 0, 3)

local function U(bft) return cU.Translate(bft) end
local avL = typeof(u.Title) == 'string' and u.Title ~= '' and u.Title or nil
local avM = typeof(u.SubTitle) == 'string' and u.SubTitle ~= '' and u.SubTitle or nil
local avN = typeof(u.Description) == 'string' and u.Description ~= '' and u.Description or nil
local avO = typeof(u.Placeholder) == 'string' and u.Placeholder ~= '' and u.Placeholder or nil
local avP = typeof(u.GuideTitle) == 'string' and u.GuideTitle ~= '' and u.GuideTitle or nil

local avQ = u.Instructions ~= false and u.Guide ~= false
local mu = nil
local hI = u.Instructions or u.Guide
if typeof(hI) == 'table' and #hI > 0 then
mu = {}
for UB = 1, math.min(#hI, 4) do
if typeof(hI[UB]) == 'string' and hI[UB] ~= '' then
mu[#mu + 1] = hI[UB]
end
end
elseif typeof(hI) == 'string' and hI ~= '' then
mu = {hI}
end

local function avR()
if mu then
local avS = {}
for avT, bfu in ipairs(mu) do
avS[avT] = tostring(avT) .. '. ' .. bfu
end
return table.concat(avS, '\n')
end
return '1. ' .. U('KeyGuideStep1') .. '\n2. ' .. U('KeyGuideStep2') .. '\n3. ' .. U('KeyGuideStep3')
end

local cV = {}
if typeof(u.Links) == 'table' and #u.Links > 0 then
for bfv = 1, math.min(#u.Links, 3) do
local gc = u.Links[bfv]
if typeof(gc) == 'table' and typeof(gc.Url) == 'string' and gc.Url ~= '' then
cV[#cV + 1] = {
Title = (typeof(gc.Title) == 'string' and gc.Title ~= '') and gc.Title or U('KeyGetLinkBtn'),
Url = gc.Url,
Icon = (typeof(gc.Icon) == 'string' and gc.Icon ~= '') and gc.Icon or 'copy'
}
end
end
else
local EM = (typeof(u.DiscordLink) == 'string' and u.DiscordLink ~= '')
and u.DiscordLink
or (u.DiscordLink ~= false and 'https://discord.gg/rezhub' or nil)
local EN = u.KeyLink or u.GetKeyUrl
if EN ~= false then
local avU = (typeof(EN) == 'string' and EN ~= '') and EN or EM
if avU then
cV[#cV + 1] = {LocaleKey = 'KeyGetLinkBtn', Url = avU, Icon = 'copy'}
end
end
if EM and (#cV == 0 or cV[1].Url ~= EM or u.DiscordLink ~= nil) then
cV[#cV + 1] = {LocaleKey = 'KeyDiscordBtn', Url = EM, Icon = 'discord'}
end
end

local EO = {}
local function bk(UC) if UC then EO[#EO + 1] = UC end; return UC end

local mv = K('ScreenGui', {
Name = tostring(u.Name or 'RezHub_KeyWindow'),
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = math.clamp(tonumber(u.DisplayOrder) or 920, 1, 99999),
ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})
pcall(function() mv.ScreenInsets = Enum.ScreenInsets.None end)

local EP = K('Frame', {
Name = 'Scrim',
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(6, 9, 14),
BackgroundTransparency = 1,
ZIndex = 1,
Active = true,
Parent = mv
})


local cy = K('Frame', {
Name = 'KeyWindowHost',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundTransparency = 1,
ClipsDescendants = false,
ZIndex = 2,
Parent = mv
})
local EQ = K('UIScale', {Name = 'OpenScale', Scale = 1, Parent = cy})



local hJ = bdX.AcrylicPaint()
hJ.Frame.ZIndex = 1
local ER = nil
for _, qz in ipairs(hJ.Frame:GetChildren()) do
if qz.ClassName == 'ImageLabel' and qz.Image == 'rbxassetid://8992230677' then
qz.Name = 'CardDropShadow'
qz.ZIndex = 0
qz.Parent = cy
ER = qz
break
end
end

local qA = K('Frame', {
Name = 'KeyCard',
ZIndex = 4,
BackgroundTransparency = 1,
ClipsDescendants = false,
Parent = cy
}, {hJ.Frame})


local mw = Ec.TitleBar
local ES = K('Frame', {
Name = 'HeaderBar',
Size = UDim2.new(1, 0, 0, mw.Height),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 1,
Active = true,
ZIndex = 4,
Parent = qA
}, {
K('Frame', {
Name = 'HeaderDivider',
BackgroundTransparency = 0.2,
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
ThemeTag = {BackgroundColor3 = 'TitleBarLine'}
})
})

local ET = K('Frame', {
Name = 'TitleHolder',
BackgroundTransparency = 1,
ClipsDescendants = true,
Parent = ES
}, {
K('UIListLayout', {
Padding = UDim.new(0, 7),
FillDirection = Enum.FillDirection.Horizontal,
VerticalAlignment = Enum.VerticalAlignment.Center,
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local UD = K('ImageLabel', {
Name = 'RezLogo',
LayoutOrder = 0,
Size = UDim2.fromOffset(22, 22),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
Image = '',
Visible = false,
Parent = ET
}, {K('UICorner', {CornerRadius = UDim.new(0, 5)})})
if cU.EnsureDefaultLogoAsset then
task.spawn(function()
local bfw, UE = pcall(cU.EnsureDefaultLogoAsset)
if bfw and typeof(UE) == 'string' and UE ~= '' and UD.Parent then
UD.Image = UE
UD.Visible = true
end
end)
end
local avV = K('Frame', {
Name = 'TitleTextWrap',
LayoutOrder = 1,
BackgroundTransparency = 1,
Size = UDim2.new(1, -30, 1, 0),
Parent = ET
})
local bfx = K('TextLabel', {
Name = 'Title',
Text = avL or U('KeyWindowTitle'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 15,
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
BackgroundTransparency = 1,
Size = UDim2.new(1, 0, 0, 19),
Position = UDim2.new(0, 0, 0.5, -16),
ThemeTag = {TextColor3 = 'Text'},
Parent = avV
})
local bfy = K('TextLabel', {
Name = 'SubTitle',
Text = avM or U('KeyWindowSubTitle'),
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
Parent = avV
})

local cW = nil
if UA then
local avW = K('ImageLabel', {
Name = 'Icon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(mw.IconSize, mw.IconSize),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'Text'}
})
ml:SetIcon(avW, 'x')
cW = K('TextButton', {
Name = 'CloseButton',
Size = UDim2.fromOffset(mw.ButtonSize, mw.ButtonSize),
BackgroundTransparency = 0.9,
AutoButtonColor = false,
Selectable = true,
Text = '',
ZIndex = 5,
ThemeTag = {BackgroundColor3 = 'Tab'},
Parent = ES
}, {
K('UICorner', {CornerRadius = UDim.new(0, mw.ButtonCorner)}),
K('UIStroke', {Transparency = 0.4, ThemeTag = {Color = 'InElementBorder'}}),
avW
})
local _, EU = cU.SpringMotor(0.9, cW, 'BackgroundTransparency', true)
bk(cW.MouseEnter:Connect(function() EU(0.82) end))
bk(cW.MouseLeave:Connect(function() EU(0.9, true) end))
bk(cW.MouseButton1Down:Connect(function() EU(0.72) end))
bk(cW.MouseButton1Up:Connect(function() EU(0.82) end))
end


local UF = K('Frame', {
Name = 'ContentPanel',
BackgroundTransparency = 0.08,
ClipsDescendants = true,
ZIndex = 3,
ThemeTag = {BackgroundColor3 = 'Dialog'},
Parent = qA
}, {
K('UICorner', {CornerRadius = UDim.new(0, 10)}),
K('UIStroke', {Transparency = 0.28, ThemeTag = {Color = 'DialogBorder'}})
})


local bfz = K('ScrollingFrame', {
Name = 'BodyScroll',
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageTransparency = 0.65,
CanvasSize = UDim2.fromScale(0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
Parent = UF
})


local qB = K('Frame', {
Name = 'BodyStack',
Position = UDim2.fromOffset(14, 12),
Size = UDim2.new(1, -28, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
Parent = bfz
}, {
K('UIListLayout', {
Name = 'StackLayout',
FillDirection = Enum.FillDirection.Vertical,
Padding = UDim.new(0, 10),
SortOrder = Enum.SortOrder.LayoutOrder
}),
K('UIPadding', {PaddingBottom = UDim.new(0, 14)})
})




local aQ = auv(U('KeyInputLabel'), U('KeyStatusIdle'), qB, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'shield'
})
aQ.Frame.Name = 'StatusElement'
aQ.Frame.LayoutOrder = 1
aQ.Frame.BackgroundTransparency = 0.88
aQ.Border.Transparency = 0.45




local EV = K('Frame', {
Name = 'KeyInputCard',
LayoutOrder = 2,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
ThemeTag = {BackgroundColor3 = 'Element', BackgroundTransparency = 'ElementTransparency'},
Parent = qB
}, {
K('UICorner', {CornerRadius = UDim.new(0, Ec.Card.Radius)}),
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

local bfA = K('TextLabel', {
Name = 'InputTitle',
LayoutOrder = 1,
Text = U('KeyInputLabel'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 18),
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'Text'},
Parent = EV
})
local bfB = K('TextLabel', {
Name = 'InputDescription',
LayoutOrder = 2,
Text = avN or U('KeyInputPlaceholder'),
FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.Regular, Enum.FontStyle.Normal),
TextSize = 12,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
ThemeTag = {TextColor3 = 'SubText'},
Parent = EV
})


local bfC = K('Frame', {
Name = 'TextboxSlot',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, 38),
BackgroundTransparency = 1,
Parent = EV
})
local az = bdY(bfC, true)
az.Frame.Size = UDim2.fromScale(1, 1)
az.Frame.Position = UDim2.fromOffset(0, 0)
az.Input.Text = typeof(u.DefaultKey) == 'string' and u.DefaultKey or ''
az.Input.PlaceholderText = avO or U('KeyInputPlaceholder')
az.Input.ClearTextOnFocus = false
az.Input.Selectable = true
az.Input.TextSize = 13
az.Container.Position = UDim2.fromOffset(30, 0)
az.Container.Size = UDim2.new(1, -60, 1, 0)

local UG = K('ImageLabel', {
Name = 'KeyIcon',
AnchorPoint = Vector2.new(0, 0.5),
Position = UDim2.new(0, 10, 0.5, 0),
Size = UDim2.fromOffset(15, 15),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = az.Frame
})
ml:SetIcon(UG, 'key')

local UH = K('TextButton', {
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
local bfD = K('ImageLabel', {
Name = 'ClearIcon',
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(11, 11),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
ThemeTag = {ImageColor3 = 'SubText'},
Parent = UH
})
ml:SetIcon(bfD, 'x')


local EW = (typeof(getclipboard) == 'function' and getclipboard)
or (typeof(readclipboard) == 'function' and readclipboard)
or nil
local avX = K('Frame', {
Name = 'VerifyRow',
LayoutOrder = 4,
Size = UDim2.new(1, 0, 0, 36),
BackgroundTransparency = 1,
Parent = EV
}, {
K('UIListLayout', {
FillDirection = Enum.FillDirection.Horizontal,
HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})

local fj = Uy(TO('', avX, true), U('KeyVerifyBtn'), 'shield-check')
fj.Frame.Name = 'VerifyKeyButton'
fj.Frame.LayoutOrder = 1
fj.Frame.Size = EW and UDim2.new(0.74, -4, 0, 36) or UDim2.new(1, 0, 0, 36)
fj.Label.FontFace = Font.new('rbxasset://fonts/families/GothamSSm.json', Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
local UI = fj.Frame:FindFirstChildOfClass('UIStroke')
if UI then
cU.OverrideTag(UI, {Color = 'Accent'})
UI.Transparency = 0.22
end
cU.OverrideTag(fj.Icon, {ImageColor3 = 'Accent'})

local jL = nil
if EW then
jL = Uy(TO('', avX, true), U('KeyPasteBtn'), 'copy')
jL.Frame.Name = 'PasteButton'
jL.Frame.LayoutOrder = 2
jL.Frame.Size = UDim2.new(0.26, -4, 0, 36)
end




local bfE = K('Frame', {
Name = 'LinksRow',
LayoutOrder = 3,
Size = UDim2.new(1, 0, 0, #cV > 0 and 34 or 0),
Visible = #cV > 0,
BackgroundTransparency = 1,
Parent = qB
}, {
K('UIListLayout', {
Name = 'LinksLayout',
FillDirection = Enum.FillDirection.Horizontal,
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder
})
})
local qC = {}
for avY, EX in ipairs(cV) do
local qD = Uy(TO('', bfE, true), EX.Title or U(EX.LocaleKey), EX.Icon)
qD.Frame.Name = 'LinkButton_' .. avY
qD.Frame.LayoutOrder = avY
qD.Frame.Size = UDim2.new(1 / #cV, -math.floor(8 * (#cV - 1) / #cV), 0, 34)
qC[#qC + 1] = {
Button = qD.Frame,
Icon = qD.Icon,
Label = qD.Label,
Item = EX,
CopySeq = 0
}
end




local jM = nil
if avQ then
jM = auv(avP or U('KeyGuideTitle'), avR(), qB, false, {
AutoTitleHeight = true,
LabelRightReserve = 14,
Icon = 'info'
})
jM.Frame.Name = 'GuideElement'
jM.Frame.LayoutOrder = 4
jM.Frame.BackgroundTransparency = 0.88
jM.Border.Transparency = 0.48
end




local H = {
Gui = mv,
Root = cy,
Card = qA,
Input = az.Input,
Character = nil,
Verified = auu.new(),
Closed = auu.new(),
IsVerified = false,
IsClosed = false
}
local avZ = 'idle'
local mx = false
local EY = nil
local aR = nil
local EZ = true
local gd = qy and avb(u) and auZ or nil
local UJ = 0
local UK = UDim2.fromOffset(0, 0)
local qE = 0
local awa = false
local qF = Vector2.new(0, 0)

local function awb()
local Fa = Ef.CurrentCamera
if Fa and Fa.ViewportSize.X > 0 and Fa.ViewportSize.Y > 0 then
return Fa.ViewportSize
end
return Vector2.new(1280, 720)
end

local function awc(ge, bfF, bfG)
local awd, awe = bfF * 0.5, bfG * 0.5
local bfH = math.min(ge.X * 0.5, awd + 8)
local bfI = math.max(ge.X * 0.5, ge.X - awd - 8)
local bfJ = math.min(ge.Y * 0.5, awe + 8)
local bfK = math.max(ge.Y * 0.5, ge.Y - awe - 8)
local awf = math.clamp(ge.X * 0.5 + qF.X, bfH, bfI)
local awg = math.clamp(ge.Y * 0.5 + qF.Y, bfJ, bfK)
qF = Vector2.new(awf - ge.X * 0.5, awg - ge.Y * 0.5)
cy.Position = UDim2.fromOffset(math.floor(awf + 0.5), math.floor(awg + 0.5))
end

local function qG()
if H.IsClosed then return end
local hK = awb()
local UL = hK.Y < 520 or hK.X < 520
local jN = UL
and math.clamp(hK.X - 28, 310, 480)
or math.clamp(math.floor(hK.X * 0.39), 448, 496)
local gf = 0
if qy then
if hK.Y < 520 then
gf = math.clamp(math.floor(hK.Y * 0.25), 84, 114)
elseif hK.X < 520 then
gf = math.clamp(math.floor(jN * 0.28), 86, 118)
else
local bfL = gd and gd.w or 158
gf = math.clamp(math.floor((tonumber(u.CharacterWidth) or bfL) + 0.5), 112, 196)
end
end
if gd then
qE = math.floor(Uh(gf, gd) * gd.edge / gd.h)
else
qE = math.floor(gf * aux + 0.5)
end
local Fb = UL and 42 or 48
local UM = qB.AbsoluteSize.Y
local bfM = avQ and 342 or 246
local bfN = (UM and UM > 120) and UM or bfM
local bfO = math.max(216, hK.Y - qE - 18)
local Fc = math.min(Fb + 14 + bfN + 14, bfO)

local awh = qE + Fc
cy.Size = UDim2.fromOffset(jN, awh)
qA.Position = UDim2.fromOffset(0, qE)
qA.Size = UDim2.fromOffset(jN, Fc)
if ER then
ER.Position = UDim2.fromOffset(math.floor(jN * 0.5), qE + math.floor(Fc * 0.5))
ER.Size = UDim2.fromOffset(jN + 120, Fc + 116)
end
ES.Size = UDim2.new(1, 0, 0, Fb)
UF.Position = UDim2.fromOffset(10, Fb + 6)
UF.Size = UDim2.new(1, -20, 1, -(Fb + 16))


local bfP = avJ == 'Right' and (jN - gf - 8) or 8
UJ = gf
UK = UDim2.fromOffset(bfP, 0)
if aR then
aR:SetWidth(gf)
aR:SetPosition(UK)
end


local awi = UA and (mw.ButtonSize + 18) or 14
local bfQ = qy and (math.floor(gf * bea) + 16) or 14
local Fd, UN
if avJ == 'Right' then
Fd = awi
UN = qy and (gf + 14) or 14
if cW then
cW.AnchorPoint = Vector2.new(0, 0.5)
cW.Position = UDim2.new(0, 10, 0.5, 0)
end
else
Fd = bfQ
UN = awi
if cW then
cW.AnchorPoint = Vector2.new(1, 0.5)
cW.Position = UDim2.new(1, -10, 0.5, 0)
end
end
ET.Position = UDim2.fromOffset(Fd, 0)
ET.Size = UDim2.new(0, math.max(100, jN - Fd - UN), 1, 0)


local Fe = math.max(1, #qC)
for bfR, Ff in ipairs(qC) do
if Fe == 2 and UL then
local bfS = bfR == 1 and 0.60 or 0.40
Ff.Button.Size = UDim2.new(bfS, -4, 0, 34)
Ff.Label.TextSize = 11
else
Ff.Button.Size = UDim2.new(1 / Fe, -math.floor(8 * (Fe - 1) / Fe), 0, 34)
Ff.Label.TextSize = 13
end
end

if not awa then qF = Vector2.new(0, 0) end
awc(hK, jN, awh)
end

bk(qB:GetPropertyChangedSignal('AbsoluteSize'):Connect(qG))




local function awj()
if EY then EY:Disconnect(); EY = nil end
if aQ.IconImage then aQ.IconImage.Rotation = 0 end
end

local function hL(UO, UP)
if H.IsClosed then return end
local qH = (typeof(UP) == 'string' and auS[UP]) and UP or 'idle'
avZ = qH
local UQ = qH == 'idle' and auT(bI) or beE[qH]
if aQ.IconImage then
ml:SetIcon(aQ.IconImage, auS[qH])
aQ.IconImage.ImageColor3 = UQ
end
if aQ.IconHolder then
local awk = aQ.IconHolder:FindFirstChildOfClass('UIStroke')
if awk then awk.Color = UQ end
aQ.IconHolder.BackgroundColor3 = UQ
aQ.IconHolder.BackgroundTransparency = 0.84
end
if typeof(UO) == 'string' and UO ~= '' then
aQ:SetDesc(UO)
end
local bfT = {
idle = U('KeyInputLabel'),
loading = U('KeyVerifyingBtn'),
success = 'OK',
warning = 'Notice',
error = 'Error'
}
aQ:SetTitle(bfT[qH] or U('KeyInputLabel'))
awj()
if qH == 'loading' and aQ.IconImage and not mm() then
local awl = jG.RenderStepped or jG.Heartbeat
if awl then
EY = awl:Connect(function(bfU)
aQ.IconImage.Rotation = (aQ.IconImage.Rotation + (bfU or 0) * 280) % 360
end)
end
end
end

local function awm()
if mm() or H.IsClosed then return end
task.spawn(function()
local Fg = cy.Position
for _, bfV in ipairs({-7, 7, -5, 5, -2, 0}) do
if H.IsClosed or not cy.Parent then return end
cy.Position = UDim2.new(Fg.X.Scale, Fg.X.Offset + bfV, Fg.Y.Scale, Fg.Y.Offset)
task.wait(0.032)
end
end)
end

if bI and bI.ThemeChanged then
bk(bI.ThemeChanged:Connect(function()
if avZ == 'idle' then
local UR = auT(bI)
if aQ.IconImage then aQ.IconImage.ImageColor3 = UR end
if aQ.IconHolder then
local awn = aQ.IconHolder:FindFirstChildOfClass('UIStroke')
if awn then awn.Color = UR end
aQ.IconHolder.BackgroundColor3 = UR
end
end
end))
end

if bI and bI.LanguageChanged then
bk(bI.LanguageChanged:Connect(function()
if H.IsClosed then return end
if not avL then bfx.Text = U('KeyWindowTitle') end
if not avM then bfy.Text = U('KeyWindowSubTitle') end
bfA.Text = U('KeyInputLabel')
if not avN then bfB.Text = U('KeyInputPlaceholder') end
if not avO then az.Input.PlaceholderText = U('KeyInputPlaceholder') end
fj.Label.Text = mx and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
if jL then jL.Label.Text = U('KeyPasteBtn') end
if jM then
if not avP then jM:SetTitle(U('KeyGuideTitle')) end
if not mu then jM:SetDesc(avR()) end
end
for _, US in ipairs(qC) do
if US.Item.LocaleKey then US.Label.Text = U(US.Item.LocaleKey) end
end
end))
end




local function awo()
UH.Visible = az.Input.Text ~= ''
end
awo()
bk(az.Input:GetPropertyChangedSignal('Text'):Connect(awo))

bk(az.Input.Focused:Connect(function()
cU.OverrideTag(UG, {ImageColor3 = 'Accent'})
end))
bk(az.Input.FocusLost:Connect(function(bfW)
cU.OverrideTag(UG, {ImageColor3 = 'SubText'})
if bfW and not mx and not H.IsVerified then
H:Verify()
end
end))

bk(UH.Activated:Connect(function()
if mx then return end
az.Input.Text = ''
hL(U('KeyStatusIdle'), 'idle')
pcall(function() az.Input:CaptureFocus() end)
end))

if jL and EW then
bk(jL.Frame.Activated:Connect(function()
if mx then return end
local bfX, UT = pcall(EW)
if bfX and typeof(UT) == 'string' and vR(UT) ~= '' then
az.Input.Text = vR(UT)
end
end))
end

for _, ev in ipairs(qC) do
bk(ev.Button.Activated:Connect(function()
local awp = ev.Item.Url
local bfY = cU.CopyToClipboard(awp)
ev.CopySeq += 1
local bfZ = ev.CopySeq
if bfY then
ml:SetIcon(ev.Icon, 'check')
ev.Label.Text = U('KeyCopiedBtn')
if not mx and not H.IsVerified then
hL(U('KeyStatusCopied'), 'idle')
end
task.delay(1.8, function()
if H.IsClosed or ev.CopySeq ~= bfZ then return end
ml:SetIcon(ev.Icon, ev.Item.Icon)
ev.Label.Text = ev.Item.Title or U(ev.Item.LocaleKey)
end)
else
hL(string.format(U('KeyStatusClipboardErr'), tostring(awp)), 'warning')
end
end))
end


local UU, UV = false, nil
local UW, awq = Vector2.new(0, 0), Vector2.new(0, 0)
bk(ES.InputBegan:Connect(function(my)
if my.UserInputType == Enum.UserInputType.MouseButton1 or my.UserInputType == Enum.UserInputType.Touch then
UU = true
UV = my
UW = Vector2.new(my.Position.X, my.Position.Y)
awq = qF
bk(my.Changed:Connect(function()
if my.UserInputState == Enum.UserInputState.End then
UU = false
UV = nil
end
end))
end
end))
bk(Ee.InputChanged:Connect(function(Fh)
if UU and (Fh.UserInputType == Enum.UserInputType.MouseMovement or Fh == UV) then
awa = true
qF = awq + Vector2.new(Fh.Position.X - UW.X, Fh.Position.Y - UW.Y)
awc(awb(), cy.AbsoluteSize.X, cy.AbsoluteSize.Y)
end
end))




local Fi = Instance.new('BindableEvent')
local UX = nil

local function qI(bga)
if H.IsClosed then return end
H.IsClosed = true
if qn == H then qn = nil end
awj()
if aR then aR:SetPlaying(false) end
for _, bgb in ipairs(EO) do pcall(function() bgb:Disconnect() end) end
table.clear(EO)

local function awr()
if aR then
aR:Destroy()
aR = nil
H.Character = nil
end
if hJ and hJ.Model then
pcall(function() hJ.Model:Destroy() end)
end
pcall(function() mv:Destroy() end)
H.Closed:Fire(H.IsVerified)
Fi:Fire(H.IsVerified, UX)
task.defer(function() pcall(function() Fi:Destroy() end) end)
if typeof(u.OnClose) == 'function' then
task.defer(u.OnClose, H.IsVerified)
end
end

if bga or mm() then
awr()
else
local aws = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
pcall(function()
Ed:Create(EP, aws, {BackgroundTransparency = 1}):Play()
Ed:Create(EQ, aws, {Scale = 0.94}):Play()
end)
task.delay(0.19, awr)
end
end

local function bgc(awt)
local qJ = u.Keys
if typeof(qJ) == 'string' then qJ = {qJ} end
if typeof(qJ) ~= 'table' or #qJ == 0 then return nil end
local awu = u.CaseInsensitive == true
local bgd = awu and awt:lower() or awt
for _, UY in ipairs(qJ) do
if typeof(UY) == 'string' then
local bge = awu and UY:lower() or UY
if bgd == bge then return true end
end
end
return false
end

local function UZ(Va)
mx = Va
fj.Frame.Active = not Va
fj.Label.Text = Va and U('KeyVerifyingBtn') or U('KeyVerifyBtn')
end

function H:SetStatus(bgf, bgg) hL(bgf, bgg) end
function H:GetKey() return vR(az.Input.Text) end
function H:SetKey(awv)
if H.IsClosed then return end
az.Input.Text = typeof(awv) == 'string' and awv or ''
end
function H:SetCharacterAsset(Vb)
if H.IsClosed or not qy then return end
if typeof(Vb) ~= 'string' and typeof(Vb) ~= 'number' then return end
local aww = tostring(Vb)
local Fj = (cU.NormalizeRobloxAsset and cU.NormalizeRobloxAsset(aww)) or aww
if typeof(Fj) ~= 'string' or Fj == '' then return end
if gd then
if aR then aR:Destroy() end
gd, aR, H.Character = nil, nil, nil
qG()
end
if aR then
aR:SetAtlas(Fj)
else
aR = bef(cy, Fj, {
Width = UJ > 0 and UJ or 158,
Position = UK,
BackZIndex = 1,
FrontZIndex = 6,
Playing = EZ
})
H.Character = aR
end
end
function H:SetCharacterPlaying(bgh)
EZ = bgh == true
if aR then aR:SetPlaying(EZ) end
end

function H:Verify(awx)
if H.IsClosed or mx or H.IsVerified then return false end
if typeof(awx) == 'string' then az.Input.Text = awx end
local hM = vR(az.Input.Text)
if hM == '' then
hL(U('KeyStatusEmpty'), 'warning')
awm()
pcall(function() az.Input:CaptureFocus() end)
return false
end
UZ(true)
hL(U('KeyStatusChecking'), 'loading')

task.spawn(function()
local wf, hN = false, nil
if typeof(u.Validate) == 'function' then
local bgi, jO, awy = pcall(u.Validate, hM, H)
if not bgi then
wf, hN = false, tostring(jO)
elseif typeof(jO) == 'table' then
wf = jO.Valid == true or jO.Success == true or jO.Ok == true
hN = jO.Message or jO.Reason
else
wf = jO == true
hN = typeof(awy) == 'string' and awy or nil
end
else
local awz = bgc(hM)
wf = (awz == nil) and true or awz
end

if H.IsClosed then return end
if wf then
H.IsVerified = true
UX = hM
UZ(false)
fj.Frame.Active = false
hL((typeof(hN) == 'string' and hN ~= '') and hN or U('KeyStatusValid'), 'success')
if avK and typeof(writefile) == 'function' then
beG(EL)
pcall(writefile, EL, hM)
end
H.Verified:Fire(hM)
if typeof(u.OnSuccess) == 'function' then task.defer(u.OnSuccess, hM) end
if bfr then
task.delay(bfs, function()
if not H.IsClosed then qI(false) end
end)
else
Fi:Fire(true, hM)
end
else
UZ(false)
local awA = (typeof(hN) == 'string' and hN ~= '') and hN or U('KeyStatusInvalid')
hL(awA, 'error')
awm()
if typeof(u.OnFail) == 'function' then task.defer(u.OnFail, hM, awA) end
end
end)
return true
end

function H:Close() qI(false) end
function H:Destroy() qI(true) end
function H:Wait()
if H.IsClosed or H.IsVerified then return H.IsVerified, UX end
return Fi.Event:Wait()
end

bk(fj.Frame.Activated:Connect(function() H:Verify() end))
if cW then bk(cW.Activated:Connect(function() qI(false) end)) end
bk(Ee.InputBegan:Connect(function(bgj, bgk)
if UA and not bgk and bgj.KeyCode == Enum.KeyCode.Escape then qI(false) end
end))

local awB = Ef.CurrentCamera
if awB then bk(awB:GetPropertyChangedSignal('ViewportSize'):Connect(qG)) end
bk(mv.Destroying:Connect(function()
if not H.IsClosed then qI(true) end
end))

qn = H
mv.Parent = EK
if hJ and hJ.AddParent then
pcall(hJ.AddParent, qA)
end
qG()

if mm() then
EP.BackgroundTransparency = 0.42
EQ.Scale = 1
else
EP.BackgroundTransparency = 1
EQ.Scale = 0.92
local awC = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
pcall(function()
Ed:Create(EP, awC, {BackgroundTransparency = 0.42}):Play()
Ed:Create(EQ, awC, {Scale = 1}):Play()
end)
end

if qy then
local function awD()
bfg(u, function(bgl)
if not H.IsClosed and cy.Parent and not aR then
H:SetCharacterAsset(bgl)
end
end)
end
task.spawn(function()
local awE, awF = avd(u, H)
if H.IsClosed or not cy.Parent or aR then return end
if not awE then awD(); return end
gd = awF
aR = avj(cy, awE, awF, u.CharacterRenderer, EZ, function(awG)
if H.IsClosed or aR ~= awG then return end
awG:Destroy()
gd, aR, H.Character = nil, nil, nil
qG()
awD()
end)
H.Character = aR
qG()
end)
end

if avK and az.Input.Text == '' and typeof(isfile) == 'function' and typeof(readfile) == 'function' then
local bgm, bgn = pcall(isfile, EL)
if bgm and bgn then
local bgo, bgp = pcall(readfile, EL)
local Vc = bgo and vR(bgp) or ''
if Vc ~= '' then
az.Input.Text = Vc
if bfq and (typeof(u.Validate) == 'function' or u.Keys ~= nil) then
task.delay(0.18, function()
if not H.IsClosed and not H.IsVerified then H:Verify(Vc) end
end)
else
hL(U('KeyStatusSavedLoaded'), 'idle')
end
end
end
end

return H
end

vK.CharacterSeamPerWidth = aux
vK.CharacterAspectRatio = fX / TQ
return vK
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





local Fk, Fl, awH, bgq, wg, awI, bgr = FL.insert, FL.remove, FL.freeze or function(bgs)
return bgs
end, axS.wrap, FI.sub, FI.match, FI.gmatch
if VC and wg(VC, 1, 4) == 'Lune' then
local bgt, awJ = axU(FN, '@lune/task')
if bgt and awJ then
FJ = awJ
end
end
local bgu = FJ and FJ.defer
local bgv, bgw, Vd, awK, awL, awM, awN, Fm, hO = bgu or function(bgx, ...)
bgq(bgx)(...)
end, {
[1] = 'Folder',
[2] = 'ModuleScript',
[3] = 'Script',
[4] = 'LocalScript',
[5] = 'StringValue'
}, {}, {}, {}, {}, {}, {}, {}
local bgy, awO = {
GetFullName = {
{},
function(awP)
local Ve, Fn = awP.Name, awP.Parent
while Fn do
Ve = Fn.Name .. '.' .. Ve
Fn = Fn.Parent
end
return Ve
end
},
GetChildren = {
{},
function(bgz)
local awQ = {}
for bgA in ck, hO[bgz] do
Fk(awQ, bgA)
end
return awQ
end
},
GetDescendants = {
{},
function(bgB)
local Vf = {}
for awR in ck, hO[bgB] do
Fk(Vf, awR)
for _, bgC in ck, awR:GetDescendants() do
Fk(Vf, bgC)
end
end
return Vf
end
},
FindFirstChild = {
{'string', 'boolean?'},
function(bgD, awS, bgE)
local awT = hO[bgD]
for awU in ck, awT do
if awU.Name == awS then
return awU
end
end
if bgE then
for bgF in ck, awT do
return bgF:FindFirstChild(awS, true)
end
end
end
},
FindFirstAncestor = {
{'string'},
function(bgG, bgH)
local wh = bgG.Parent
while wh do
if wh.Name == bgH then
return wh
end
wh = wh.Parent
end
end
},
WaitForChild = {
{'string', 'number?'},
function(bgI, bgJ)
return bgI:FindFirstChild(bgJ)
end
}
}, {}
for awV, awW in ck, bgy do
local bgK, bgL, awX = awW[1], awW[2], {}
for bgM, bgN in ck, bgK do
local bgO, bgP = awI(bgN, '^([^%?]+)(%??)')
awX[bgM] = {bgO, bgP}
end
awO[awV] = function(awY, ...)
if not hO[awY] then
cz("Expected ':' not '.' calling member function " .. awV, 2)
end
local bgQ = {...}
for awZ, axa in ck, awX do
local Vg = bgQ[awZ]
local Vh, Vi, axb = VB(Vg), axa[1], axa[2]
if Vg == nil and not axb then
cz('Argument ' .. Vg .. ' missing or nil', 3)
end
if Vi ~= 'any' and Vh ~= Vi and not (Vh == 'nil' and axb) then
cz('Argument ' .. awZ .. ' expects type "' .. Vi .. '", got "' .. Vh .. '"', 2)
end
end
return bgL(awY, ...)
end
end

local function axc(Fo, Fp, qK)
local axd, axe = (FK({}, {__mode = 'k'}))

local function axf(bgR)
cz(bgR .. ' is not a valid (virtual) member of ' .. Fo .. ' "' .. Fp .. '"', 3)
end

local function bgS(bgT)
cz('Unable to assign (virtual) property ' .. bgT .. '. Property is read only', 3)
end
local mz, wi = {}, {}
wi.__metatable = false
wi.__index = function(bkK, mA)
if mA == 'ClassName' then
return Fo
elseif mA == 'Name' then
return Fp
elseif mA == 'Parent' then
return qK
elseif Fo == 'StringValue' and mA == 'Value' then
return axe
else
local axg = awO[mA]
if axg then
return axg
end
end
for axh in ck, axd do
if axh.Name == mA then
return axh
end
end
axf(mA)
end
wi.__newindex = function(bkL, qL, qM)
if qL == 'ClassName' then
bgS(qL)
elseif qL == 'Name' then
Fp = qM
elseif qL == 'Parent' then
if qM == mz then
return
end
if qK ~= nil then
hO[qK][mz] = nil
end
qK = qM
if qM ~= nil then
hO[qM][mz] = true
end
elseif Fo == 'StringValue' and qL == 'Value' then
axe = qM
else
axf(qL)
end
end
wi.__tostring = function()
return Fp
end
FK(mz, wi)
hO[mz] = axd
if qK ~= nil then
hO[qK][mz] = true
end
return mz
end

local function axi(Fq, bgU)
local bgV, bgW, Fr, axj = Fq[1], Fq[2], Fq[3], Fq[4]
local axk = bgw[bgW]
local bgX = Fr and Fl(Fr, 1) or axk
local Fs = axc(axk, bgX, bgU)
Vd[bgV] = Fs
if Fr then
for bgY, bgZ in ck, Fr do
Fs[bgY] = bgZ
end
end
if axj then
for _, bha in ck, axj do
axi(bha, Fs)
end
end
return Fs
end
local Vj = axc('Folder', '[' .. VA .. ']')
for _, bhb in ck, axQ do
axi(bhb, Vj)
end
for axl, bhc in ck, axP do
local Ft = Vd[axl]
awK[Ft] = bhc
awL[Ft] = axl
local axm = Ft.ClassName
if axm == 'LocalScript' or axm == 'Script' then
Fk(awN, Ft)
end
end

local function Fu(qN)
local Vk, axn = qN.ClassName, awM[qN]
if axn and Vk == 'ModuleScript' then
return FM(axn)
end
local axo = awK[qN]

local function axp(Fv)
Fv = axV(Fv)
local axq, Fw, axr = qN:GetFullName(), awI(Fv, '[^:]+:(%d+): (.+)')
if not Fw or not VD then
return axq .. ':*: ' .. (axr or Fv)
end
Fw = axW(Fw)
local bhd = awL[qN]
local bhe = VD[bhd]
local Vl = Fw - bhe + 1
if Vl < 0 then
Vl = '?'
end
return axq .. ':' .. Vl .. ': ' .. axr
end
if Vk == 'LocalScript' or Vk == 'Script' then
local bhf, bhg = FO(axo, function(bhh)
return ai(bhh, 2)
end)
if not bhf then
cz(axp(bhg), 0)
end
else
local Fx = {
FO(axo, function(bhi)
return ai(bhi, 2)
end)
}
local bhj = Fl(Fx, 1)
if not bhj then
local bhk = Fl(Fx, 1)
cz(axp(bhk), 0)
end
awM[qN] = Fx
return FM(Fx)
end
end

function g(bhl)
local Fy = Vd[bhl]

local function bhm(bhn, ...)
local Vm = {
FO(bhn, function(bho)
return ai(bho, 2)
end, ...)
}
local bhp = Fl(Vm, 1)
if not bhp then
cz(Vm[1], 3)
end
return FM(Vm)
end
local bhq = awH(FK({}, {
__index = Fm,
__newindex = function(bkM, bhr, bhs)
Fm[bhr] = bhs
end,
__len = function()
return #Fm
end,
__iter = function()
return ck, Fm
end
}))
local bht, bhu = awH {
version = axR,
envname = VA,
shared = bhq,
script = axT,
require = FN
}, Fy

local function bhv(cX, ...)
local axs, axt, axu = VB(cX), 'Attempted to call require with a non-ModuleScript', 'Attempted to call require with self'
if axs == 'table' and hO[cX] then
if cX.ClassName ~= 'ModuleScript' then
cz(axt, 2)
elseif cX == Fy then
cz(axu, 2)
end
return Fu(cX)
elseif axs == 'string' and wg(cX, 1, 1) ~= '@' then
if #cX == 0 then
cz('Attempted to call require with empty string', 2)
end
local mB = Fy
if wg(cX, 1, 1) == '/' then
mB = Vj
elseif wg(cX, 1, 2) == './' then
cX = wg(cX, 3)
end
local axv
for mC in bgr(cX, '([^/]*)/?') do
local Fz = mC
if mC == '..' then
Fz = 'Parent'
end
if Fz ~= '' then
local FA = mB:FindFirstChild(Fz)
if not FA then
local axw = mB.Parent
if axw then
FA = axw:FindFirstChild(Fz)
end
end
if FA then
mB = FA
elseif mC ~= axv and mC ~= 'init' and mC ~= 'init.server' and mC ~= 'init.client' then
cz('Virtual script path "' .. cX .. '" not found', 2)
end
end
axv = mC
end
if mB.ClassName ~= 'ModuleScript' then
cz(axt, 2)
elseif mB == Fy then
cz(axu, 2)
end
return Fu(mB)
end
return bhm(FN, cX, ...)
end
return bht, bhu, bhv
end
for _, bhw in ck, awN do
bgv(Fu, bhw)
end
return Fu(Vj:GetChildren()[1])

end
local axx = axM()
axx.NightMedia = cj
return axx
