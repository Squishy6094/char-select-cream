-- name: \\#f8f480\\[CS] Cream the Rabbit
-- description: Starring Cream. She wittle bnuuy. She go hop hop.\n\n\\#ff7777\\This Pack requires Character Select\nto use as a Library!

--[[
    API Documentation for Character Select can be found below:
    https://github.com/Squishy6094/character-select-coop/wiki/API-Documentation

    Use this if you're curious on how anything here works >v<
]]

-- Mod Name and version
CREAM_CS_MOD_NAME = "Cream the Rabbit"
CREAM_CS_MOD_VERSION = "2.0"

-- Stops mod from loading if Character Select isn't on
if not _G.charSelectExists then
    djui_popup_create("\\#ffffdc\\\n"..CREAM_CS_MOD_NAME.."\nRequires the Character Select Mod\nto use as a Library!\n\nPlease turn on the Character Select Mod\nand Restart the Room!", 6)
    return 0
end

-- All cream models and fly variants
E_MODEL_CREAM = smlua_model_util_get_id("cream_geo") -- Located in "actors"

E_MODEL_CREAM_FLY = smlua_model_util_get_id("cream_fly_geo") -- Located in "actors"

-- All hud textures
TEX_CREAM_LIFE_ICON = get_texture_info("cream-icon") -- Located in "textures"
TEX_CREAM_STAR_ICON = get_texture_info("star-icon") -- Located in "textures"

-- All Located in "sound"
-- Loads everything beforehand for better alt support
local VOICETABLE_CREAM = {
    [CHAR_SOUND_LETS_A_GO] = audio_sample_load('cream_lets_go.ogg'), -- Starting level
    [CHAR_SOUND_PUNCH_YAH] = audio_sample_load('cream_punch_yah.ogg'), -- Punch 1
    [CHAR_SOUND_PUNCH_WAH] = audio_sample_load('cream_punch_wah.ogg'), -- Punch 2
    [CHAR_SOUND_PUNCH_HOO] = audio_sample_load('cream_punch_hoo.ogg'), -- Punch 3
    [CHAR_SOUND_YAH_WAH_HOO] = {audio_sample_load('cream_punch_yah.ogg'), audio_sample_load('cream_punch_wah.ogg')}, -- First/Second jump sounds
    [CHAR_SOUND_HOOHOO] = audio_sample_load('cream_hoohoo.ogg'), -- Third jump sound
    [CHAR_SOUND_YAHOO_WAHA_YIPPEE] = {audio_sample_load('cream_yahoo.ogg'), audio_sample_load('cream_waha.ogg'), audio_sample_load('cream_yippie.ogg')}, -- Triple jump sounds
    [CHAR_SOUND_UH] = audio_sample_load('cream_uh.ogg'), -- Wall bonk
    [CHAR_SOUND_UH2] = audio_sample_load('cream_uh2.ogg'), -- Landing after long jump
    [CHAR_SOUND_UH2_2] = audio_sample_load('cream_uh2.ogg'), -- Same sound as UH2; jumping onto ledge
    [CHAR_SOUND_HAHA] = audio_sample_load('cream_haha.ogg'), -- Landing triple jump
    [CHAR_SOUND_YAHOO] = audio_sample_load('cream_yahoo.ogg'), -- Long jump
    [CHAR_SOUND_DOH] = audio_sample_load('cream_doh.ogg'), -- Long jump wall bonk
    [CHAR_SOUND_WHOA] = audio_sample_load('cream_whoa.ogg'), -- Grabbing ledge
    [CHAR_SOUND_WAH2] = audio_sample_load('cream_wah2.ogg'),
    [CHAR_SOUND_EEUH] = audio_sample_load('cream_eeuh.ogg'), -- Climbing over ledge
    [CHAR_SOUND_WAAAOOOW] = audio_sample_load('cream_scream.ogg'), -- Falling a long distance
    [CHAR_SOUND_TWIRL_BOUNCE] = audio_sample_load('cream_whee.ogg'), -- Bouncing off of a flower spring
    [CHAR_SOUND_GROUND_POUND_WAH] = audio_sample_load('cream_groundpound_wah.ogg'),
    [CHAR_SOUND_HRMM] = audio_sample_load('cream_hrmm.ogg'), -- Lifting something
    [CHAR_SOUND_OOOF] = audio_sample_load('cream_oof.ogg'), -- Getting nudged
    [CHAR_SOUND_OOOF2] = audio_sample_load('cream_oof.ogg'), -- Getting nudged
    [CHAR_SOUND_HERE_WE_GO] = audio_sample_load('cream_here_we_go.ogg'), -- Star get
    [CHAR_SOUND_SO_LONGA_BOWSER] = audio_sample_load('cream_buhbye.ogg'), -- Throwing Bowser
--DAMAGE
    [CHAR_SOUND_ATTACKED] = audio_sample_load('cream_attacked.ogg'), -- Damaged
    [CHAR_SOUND_PANTING] = {audio_sample_load('cream_panting1.ogg'), audio_sample_load('cream_panting2.ogg'), audio_sample_load('cream_panting3.ogg')}, -- Low health
    [CHAR_SOUND_ON_FIRE] = audio_sample_load('cream_onfire.ogg'), -- Burned
--SLEEP SOUNDS
    [CHAR_SOUND_IMA_TIRED] = audio_sample_load('cream_imtired.ogg'), -- Mario feeling tired
    [CHAR_SOUND_YAWNING] = audio_sample_load('cream_yawning.ogg'), -- Mario yawning before he sits down to sleep
    [CHAR_SOUND_SNORING1] = audio_sample_load('cream_snoring1.ogg'), -- Snore Inhale
    [CHAR_SOUND_SNORING2] = audio_sample_load('cream_snoring2.ogg'), -- Exhale
    [CHAR_SOUND_SNORING3] = audio_sample_load('cream_snoring3.ogg'), -- Sleep talking / mumbling
--COUGHING (USED IN THE GAS MAZE)
    [CHAR_SOUND_COUGHING1] = audio_sample_load('cream_cough1.ogg'), -- Cough take 1
    [CHAR_SOUND_COUGHING2] = audio_sample_load('cream_cough2.ogg'), -- Cough take 2
    [CHAR_SOUND_COUGHING3] = audio_sample_load('cream_cough3.ogg'), -- Cough take 3
--DEATH
    [CHAR_SOUND_DYING] = audio_sample_load('cream_dying.ogg'), -- Dying from damage
    [CHAR_SOUND_DROWNING] = audio_sample_load('cream_silent.ogg'), -- Running out of air underwater
    [CHAR_SOUND_MAMA_MIA] = audio_sample_load('cream_awww.ogg') -- Booted out of level
}

-- Cap models, all Located in "actors"
local CAPTABLE_CREAM = {
    normal = smlua_model_util_get_id("cream_cap_geo"),
    wing = smlua_model_util_get_id("cream_wing_cap_geo"),
    metal = smlua_model_util_get_id("cream_metal_cap_geo"),
    metalWing = smlua_model_util_get_id("cream_wing_cap_geo"),
}

local E_MODEL_CREAM_STAR = smlua_model_util_get_id("cream_star_geo") -- Located in "actors"

-- Old palette from original version
local PALETTE_CREAM = {
    [PANTS]  = "FCC201",
    [SHIRT]  = "FF5A00",
    [GLOVES] = "FFFFFF",
    [SHOES]  = "604D35",
    [HAIR]   = "F7A493",
    [SKIN]   = "F8E0B8",
    [CAP]    = "FF8F00",
    [EMBLEM] = "77B9E2",
}

-- All Located in "textures"
local creamHealthMeter = {
    label = {
        left = get_texture_info("creamhp-back-left"),
        right = get_texture_info("creamhp-back-right"),
    },
    pie = {
        [1] = get_texture_info("creamhp-pie-1"),
        [2] = get_texture_info("creamhp-pie-2"),
        [3] = get_texture_info("creamhp-pie-3"),
        [4] = get_texture_info("creamhp-pie-4"),
        [5] = get_texture_info("creamhp-pie-5"),
        [6] = get_texture_info("creamhp-pie-6"),
        [7] = get_texture_info("creamhp-pie-7"),
        [8] = get_texture_info("creamhp-pie-8"),
    }
}

-- MARIO_ANIM_PULL_DOOR_WALK_IN was changed in SC64 but there's no noticeable change
local creamAnimTable = {
    -- Regular animations
    [CHAR_ANIM_PUT_CAP_ON] = "cream_anim_cap_on", -- 0x36
    [CHAR_ANIM_TAKE_CAP_OFF_THEN_ON] = "cream_anim_painting_jump", -- 0x37
    [CHAR_ANIM_RUNNING] = "cream_anim_running", -- 0x72
    [CHAR_ANIM_RUNNING_UNUSED] = "cream_anim_running", -- 0x73
    [CHAR_ANIM_IDLE_HEAD_LEFT] = "cream_anim_idle_head", -- 0xC3
    [CHAR_ANIM_IDLE_HEAD_RIGHT] = "cream_anim_idle_head", -- 0xC4
    [CHAR_ANIM_IDLE_HEAD_CENTER] = "cream_anim_idle_head", -- 0xC5
    [CHAR_ANIM_STAR_DANCE] = "cream_anim_star_dance", -- 0xCD
    -- Sleeping animations
    [CHAR_ANIM_START_SLEEP_IDLE] = "cream_anim_start_sleep_idle", -- 0x81
    [CHAR_ANIM_START_SLEEP_SCRATCH] = "cream_anim_start_sleep_scratch", -- 0x82
    [CHAR_ANIM_START_SLEEP_YAWN] = "cream_anim_star_sleep_yawn", -- 0x83
    [CHAR_ANIM_START_SLEEP_SITTING] = "cream_anim_star_sleep_sitting", -- 0x84
    [CHAR_ANIM_SLEEP_IDLE] = "cream_anim_sleep_idle", -- 0x85
    [CHAR_ANIM_SLEEP_START_LYING] = "cream_anim_sleep_start_lying", -- 0x86
    [CHAR_ANIM_SLEEP_LYING] = "cream_anim_sleep_lying", -- 0x87
    [CHAR_ANIM_WAKE_FROM_SLEEP] = "cream_anim_waking_sitting", -- 0xC8
    [CHAR_ANIM_WAKE_FROM_LYING] = "cream_anim_waking_lying_down", -- 0xC9
}

-- Cream's face expressions
local function cream_star_dance_expression(m)
    if m.actionState == 0 then
        if m.actionTimer == 1 then
            return MARIO_EYES_LOOK_LEFT
        end
        if m.actionTimer == 42 or m.actionTimer == 80 then
            return MARIO_EYES_LOOK_RIGHT
        end
    end
    if m.actionState ~= 2 and m.actionTimer >= 40 then
        return MARIO_EYES_LOOK_RIGHT
    end
end

local creamAnimTableEyes = {
    [CHAR_ANIM_STAR_DANCE] = cream_star_dance_expression
}

-- Cream main character creation
-- Use default character select functions for her base models
CT_CREAM = _G.charSelect.character_add("Cream the Rabbit", {"She a bnuuy, She go hop!", "", "Straight from Super Cream 64", "Ready to go make some new friends!", "", "HUD Sprites made by SketchMeister","New voice clips by MagaicalPoptarts"}, "Gamebun", {r = 248, g = 224, b = 184}, E_MODEL_CREAM, CT_MARIO, TEX_CREAM_LIFE_ICON)

_G.charSelect.character_add_health_meter(CT_CREAM, creamHealthMeter)
_G.charSelect.character_set_nickname(CT_CREAM, "Cream")

creamFlyModels = {}

-- Handles Model-Specific stuffs
function init_cream_models(modelNormal, modelFly)
    _G.charSelect.character_add_palette_preset(modelNormal, PALETTE_CREAM)
    _G.charSelect.character_add_animations(modelNormal, creamAnimTable, creamAnimTableEyes)
    _G.charSelect.character_add_caps(modelNormal, CAPTABLE_CREAM)
    _G.charSelect.character_add_voice(modelNormal, VOICETABLE_CREAM)
    _G.charSelect.character_add_celebration_star(modelNormal, E_MODEL_CREAM_STAR, TEX_CREAM_STAR_ICON)

    _G.charSelect.character_add_palette_preset(modelFly, PALETTE_CREAM)
    _G.charSelect.character_add_animations(modelFly, creamAnimTable, creamAnimTableEyes)
    _G.charSelect.character_add_caps(modelFly, CAPTABLE_CREAM)
    _G.charSelect.character_add_voice(modelFly, VOICETABLE_CREAM)
    _G.charSelect.character_add_celebration_star(modelFly, E_MODEL_CREAM_STAR, TEX_CREAM_STAR_ICON)

    table.insert(creamFlyModels, {model = modelNormal, flyModel = modelFly})
end

init_cream_models(E_MODEL_CREAM, E_MODEL_CREAM_FLY)