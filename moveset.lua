if not _G.charSelectExists then return end

gCreamState = {}
for i = 0, MAX_PLAYERS - 1 do
    gCreamState[i] = {}
    local e = gCreamState[i]
    e.flyTimer = 0
    e.flyStamina = 0
    e.flySoundState = 0
end

ACT_CREAM_HOVERING = allocate_mario_action(ACT_GROUP_AIRBORNE | ACT_FLAG_AIR | ACT_FLAG_ALLOW_VERTICAL_WIND_ACTION)

local function convert_s16(num)
    local min = -32768
    local max = 32767
    while (num < min) do
        num = max + (num - min)
    end
    while (num > max) do
        num = min + (num - max)
    end
    return num
end

--- @param m MarioState
local function update_air_hovering(m)
    local sidewaysSpeed = 0.0
    local dragThreshold = 32.0
    local intendedDYaw = 0
    local intendedMag = 0
    if (m.input & INPUT_NONZERO_ANALOG) ~= 0 then
        intendedDYaw = m.intendedYaw - m.faceAngle.y
        intendedMag = m.intendedMag / 32.0

        m.forwardVel = m.forwardVel + intendedMag * coss(intendedDYaw) * 1.0
        sidewaysSpeed = intendedMag * sins(intendedDYaw) * 10.0
    else
        if (math.abs(m.forwardVel) > 0.1) then
            m.forwardVel = (m.forwardVel * 0.75)
        else
            m.forwardVel = 0.0
        end
    end

    if (m.forwardVel > dragThreshold) then
        m.forwardVel = m.forwardVel - 1.0
    end

    if (m.forwardVel < -16.0) then
        m.forwardVel = m.forwardVel + 2.0
    end

    m.faceAngle.y = m.intendedYaw - approach_s32(convert_s16(m.intendedYaw - m.faceAngle.y), 0, 0x800, 0x800)

    m.slideVelX = m.forwardVel * sins(m.faceAngle.y)
    m.slideVelZ = m.forwardVel * coss(m.faceAngle.y)

    m.vel.x = m.slideVelX
    m.vel.z = m.slideVelZ
end

--- @param m MarioState
local function act_cream_hovering(m)
    local e = gCreamState[m.playerIndex]
    local max_stamina = 60

    if (m.controller.buttonDown & A_BUTTON) ~= 0 and e.flyStamina < max_stamina then
        local offset = sins(m.actionTimer * 0.1)
        m.vel.y = offset

        if (e.flyTimer < 5) then
            m.forwardVel = m.forwardVel * 0.85
            m.vel.x = m.vel.x * 0.65
            m.vel.z = m.vel.z * 0.65
            play_mario_sound(m, 0, CHAR_SOUND_TWIRL_BOUNCE)
            e.flySoundState = 1
            set_camera_mode(m.area.camera, m.area.camera.defMode, 1)
        end

        --Only effect stamina when moving.
        if ((m.input & INPUT_NONZERO_ANALOG) ~= 0 and e.flyTimer > 10) then
            e.flyStamina = e.flyStamina + 1
            if (e.flySoundState == 1) then -- sound state to fix mario looping sound when holding A
                m.flags = m.flags & ~(MARIO_ACTION_SOUND_PLAYED | MARIO_MARIO_SOUND_PLAYED)
                e.flySoundState = 2
            end
        end

        if (e.flyTimer < 50) then
            m.vel.y = (50 - e.flyTimer) * 0.25
            e.flyTimer = e.flyTimer + 1
        end
    else
        --Gently float down~
        if (m.vel.y < -20) then m.vel.y = -20 end

        if (e.flyStamina >= max_stamina) then
            m.marioBodyState.eyeState = MARIO_EYES_HALF_CLOSED
        end
    end

    if (e.flyStamina >= max_stamina and e.flySoundState == 2) then
        play_mario_sound(m, 0, CHAR_SOUND_YAWNING)
        e.flySoundState = 0
    end

    if (m.input & INPUT_Z_PRESSED) ~= 0 then
        return set_mario_action(m, ACT_GROUND_POUND, 0)
    end

    smlua_anim_util_set_animation(m.marioObj, "cream_anim_hovering")
    m.actionTimer = m.actionTimer + 1

    common_air_action_step(m, ACT_FREEFALL_LAND, MARIO_ANIM_TWIRL, AIR_STEP_CHECK_LEDGE_GRAB)
    update_air_hovering(m)

    return false
end

hook_mario_action(ACT_CREAM_HOVERING, act_cream_hovering)

-- Act requirements to use hover
local creamHoverAct = {
    [ACT_JUMP] = true,
    [ACT_DOUBLE_JUMP] = true,
    [ACT_TRIPLE_JUMP] = true,
    [ACT_SIDE_FLIP] = true,
    [ACT_WALL_KICK_AIR] = true,
    [ACT_WATER_JUMP] = true,
    [ACT_TOP_OF_POLE_JUMP] = true,
    [ACT_SPECIAL_TRIPLE_JUMP] = true,
}

local function cream_update(m)
    local e = gCreamState[m.playerIndex]
    -- Hover setup values
    if m.action == ACT_CREAM_HOVERING and m.actionTimer > 2 then -- delay to account for animation call
        m.marioBodyState.wingFlutter = 1
        m.marioBodyState.capState = MARIO_HAS_WING_CAP_ON
    end

    -- Hover reset values
    if m.prevAction == ACT_CREAM_HOVERING then
        e.flyStamina = 0
        e.flyTimer = 0
        e.soundState = 0
    end

    -- Hover action checks
    if m.vel.y < 20 and m.prevAction ~= ACT_CREAM_HOVERING then
        if creamHoverAct[m.action] and (m.input & INPUT_A_PRESSED) ~= 0 then
            set_mario_action(m, ACT_CREAM_HOVERING, 0)
        end
        if m.action == ACT_LONG_JUMP and (m.input & INPUT_B_PRESSED) ~= 0 then
            set_mario_action(m, ACT_CREAM_HOVERING, 0)
        end
    end
end

-- Change cream's model to her fly one during hovering
-- I hate this method so fucking much
local function cream_model_update(m, nextAct)
    if m.playerIndex == 0 then
        local creamAlt = charSelect.character_get_current_costume(0) or 1
        local creamModels = creamFlyModels[creamAlt]
        if nextAct == ACT_CREAM_HOVERING then
            _G.charSelect.character_edit_costume(CT_CREAM, creamAlt, nil, nil, nil, nil, creamModels.flyModel)
        else
            _G.charSelect.character_edit_costume(CT_CREAM, creamAlt, nil, nil, nil, nil, creamModels.model)
        end
    end
end

_G.charSelect.character_hook_moveset(CT_CREAM, HOOK_MARIO_UPDATE, cream_update)
_G.charSelect.character_hook_moveset(CT_CREAM, HOOK_BEFORE_SET_MARIO_ACTION, cream_model_update)