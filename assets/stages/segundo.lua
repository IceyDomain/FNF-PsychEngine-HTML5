local lastHealthPercent = -1
local hudFadeStarted = false
local hudOutStarted = false
local hudIn2Started = false

local swapStarted = false
local swapBackStarted = false
local notesHideStarted = false
local notesShowStarted = false

local opp01MoveStarted = false
local opp23MoveStarted = false
local playerMoveStarted = false

local whiteFlashStarted = false
local phase2Started = false
local phase2Ended = false
local phase2UIHidden = false
local healthUIRevealed = false
local newNoteSkin = 'NOTE_assets-original'
local originalNoteSkin = 'noteSkin/NOTE_assets'
local originalRatingPath = ''
local originalScoreVisible = true

local swap2Started = false
local middleStarted = false
local dimStarted = false
local hudHide2Started = false
local restoreNotesStarted = false
local hudShow3Started = false
local hudDipStarted = false
local hudRiseStarted = false

local hudDip3157Started = false
local hudRise3194Started = false
local hudHide3300Started = false
local oppSkinStarted = false
local hudShow3421Started = false

local oppHide3791Started = false
local phase3Started = false
local hudHide3927Started = false
local hudShow3952Started = false
local bfClassicStarted = false
local bfDip2Started = false
local laneSwapStarted = false
local hudHide4234Started = false

local extraStrumsReady = false
local sixKeyGap = 18
local sixKeySlots = { [0] = 0, [2] = 1, [3] = 2, [8] = 3, [1] = 4, [9] = 5 }

local classicNoteSkin = 'NOTE_assets-original'
local phase3Duration = 1.0
local phase3AmpTarget = 2.5
local phase3OppAlpha = 0.7
local laneSwapInterval = 0.2

local celesteHex = '7FD4FF'
local blinkPeriod = 0.7
local blinkActive = false
local blinkTime = 0.0
local blinkBaseR = {}
local blinkBaseG = {}

local swap2Duration = 0.5
local floatAmpTarget = 2.0
local middleDuration = 0.5
local middleSideGap = 30
local dimAlpha = 0.5
local dimDuration = 3

local floatAmpScale = 1.0
local ampScaleFrom = 1.0
local ampScaleTo = 1.0
local ampScaleDur = 0.0
local ampScaleTimer = 0.0
local ampScaleTweening = false

local strumFloatPaused = false
local strumAnimTime = 0.0
local strumShakeEnd = {}
local strumBaseX = {}
local strumBaseY = {}
local strumFloatAmpX = {}
local strumFloatAmpY = {}
local strumFloatSpeedX = {}
local strumFloatSpeedY = {}
local strumFloatPhase = {}
local baseMoveActive = {}
local baseMoveFromX = {}
local baseMoveFromY = {}
local baseMoveToX = {}
local baseMoveToY = {}
local baseMoveDur = {}
local baseMoveTimer = {}

for i = 0, 7 do
    strumShakeEnd[i] = 0.0
    strumBaseX[i] = nil
    strumBaseY[i] = nil
    strumFloatAmpX[i] = 0.0
    strumFloatAmpY[i] = 0.0
    strumFloatSpeedX[i] = 0.0
    strumFloatSpeedY[i] = 0.0
    strumFloatPhase[i] = i * 1.15
    baseMoveActive[i] = false
    baseMoveFromX[i] = 0.0
    baseMoveFromY[i] = 0.0
    baseMoveToX[i] = 0.0
    baseMoveToY[i] = 0.0
    baseMoveDur[i] = 0.0
    baseMoveTimer[i] = 0.0
end

local OPP_DRAIN_PER_NOTE = 0.00805
local PREVENT_OPP_KILL = true

local APAGADO = 0.0
local SUAVE = 0.2
local FUERTE = 0.5

local speedEvents = {
    { 390, FUERTE, 0.5 },
    { 414, SUAVE, 0.3 },
    { 421, FUERTE, 0.5 },
    { 446, APAGADO, 0.4 },

    { 455, FUERTE, 0.2 },
    { 479, SUAVE, 0.2 },
    { 486, FUERTE, 0.2 },
    { 511, SUAVE, 0.2 },
    { 519, FUERTE, 0.2 },
    { 543, SUAVE, 0.1 },
    { 551, FUERTE, 0.2 },
    { 575, SUAVE, 0.2 },
    { 583, FUERTE, 0.2 },
    { 607, SUAVE, 0.2 },
    { 615, FUERTE, 0.2 },
    { 639, APAGADO, 0.4 },
}
local speedIndex = 1
local speedTime = 0.0
local speedEffect = 0.0
local speedFrom = 0.0
local speedTo = 0.0
local speedDur = 0.0
local speedTimer = 0.0
local speedTweening = false

local flickerInterval = 0.08
local flickerStarted = false
local flickerActive = false
local flickerOn = false
local flickerTimer = 0.0
local flickerDone = false

local spaceSteps = {200, 206, 212, 221, 278, 285, 882, 1008, 2940, 2979, 2990, 3079, 3296, 3465, 3626}
local spaceIndex = 1
local spaceTimeLimit = 0.8
local spaceActive = false
local spaceTimer = 0.0

function onCreate()
    setProperty('skipCountdown', true)

    makeLuaSprite('videoBlack', '', (screenWidth - 3000) / 2, (screenHeight - 3000) / 2)
    makeGraphic('videoBlack', 3000, 3000, '000000')
    setScrollFactor('videoBlack', 0, 0)
    addLuaSprite('videoBlack', true)

    makeLuaSprite('gameBlack', '', -500, -1000)
    makeGraphic('gameBlack', 4000, 4000, '000000')
    addLuaSprite('gameBlack', true)
    setObjectCamera('gameBlack', 'other')
    setProperty('gameBlack.alpha', 1)
end

function onSongStart()
    runHaxeCode([[
        if (FlxG.sound.music != null) FlxG.sound.music.pause();
        if (game.vocals != null) game.vocals.pause();
    ]])

    startVideo('segundo nivel', false, true, false, true, 'game')
    setVideoScale(1)

    runHaxeCode([[
        if (game.videoCutscene != null) {
            game.videoCutscene.onFirstFrame = function() {
                var vid = game.videoCutscene.videoSprite;

                if (vid != null) vid.pause();

                if (FlxG.sound.music != null) FlxG.sound.music.resume();
                if (game.vocals != null) game.vocals.resume();

                new FlxTimer().start(0.2, function(_) {
                    if (vid != null) vid.resume();
                    game.callOnLuas('onVideoReady', []);
                });
            };
        }
    ]])
end

function onVideoReady()
    doTweenAlpha('blackFadeOut', 'gameBlack', 0, 0.35, 'linear')

    runHaxeCode([[
        var v = game.videoCutscene;
        if (v != null) {
            v.scrollFactor.set(1, 1);
            if (v.videoSprite != null) v.videoSprite.scrollFactor.set(1, 1);
        }
    ]])
end


function hideHealthUI()
    setProperty('healthBarBorder.visible', false)

    if not healthUIRevealed then
        setProperty('healthBar.visible', false)
        setProperty('iconP1.visible', false)
        setProperty('iconP2.visible', false)
    end
end

function revealHealthUI()
    healthUIRevealed = true

    setProperty('healthBar.alpha', 0)
    setProperty('iconP1.alpha', 0)
    setProperty('iconP2.alpha', 0)

    setProperty('healthBar.visible', true)
    setProperty('iconP1.visible', true)
    setProperty('iconP2.visible', true)

    doTweenAlpha('healthBarFadeIn', 'healthBar', 1, 0.35, 'linear')
    doTweenAlpha('iconP1FadeIn', 'iconP1', 1, 0.35, 'linear')
    doTweenAlpha('iconP2FadeIn', 'iconP2', 1, 0.35, 'linear')
end

function concealHealthUI()
    healthUIRevealed = false

    cancelTween('healthBarFadeIn')
    cancelTween('iconP1FadeIn')
    cancelTween('iconP2FadeIn')

    setProperty('healthBar.alpha', 1)
    setProperty('iconP1.alpha', 1)
    setProperty('iconP2.alpha', 1)

    hideHealthUI()
end

function isNormalNote(group, i)
    local noteType = getPropertyFromGroup(group, i, 'noteType')
    return noteType == nil or noteType == ''
end

function isOpponentNormalNote(group, i)
    return isNormalNote(group, i) and not getPropertyFromGroup(group, i, 'mustPress')
end

function isPlayerNormalNote(group, i)
    return isNormalNote(group, i) and getPropertyFromGroup(group, i, 'mustPress')
end

function applyNoteSkin(group, i, skin)
    if not isNormalNote(group, i) then
        return
    end

    setPropertyFromGroup(group, i, 'texture', skin)
end

function enableNoteGroupRGB(group)
    local count = getProperty(group..'.length')
    for i = 0, count - 1 do
        if isNormalNote(group, i) then
            setPropertyFromGroup(group, i, 'rgbShader.enabled', true)
        end
    end
end

function enableNoteRGB()
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'useRGBShader', true)
    end

    enableNoteGroupRGB('unspawnNotes')
    enableNoteGroupRGB('notes')
end

function changeNoteSkin(skin)
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'texture', skin)
    end

    local unspawnCount = getProperty('unspawnNotes.length')
    for i = 0, unspawnCount - 1 do
        applyNoteSkin('unspawnNotes', i, skin)
    end

    local spawnedCount = getProperty('notes.length')
    for i = 0, spawnedCount - 1 do
        applyNoteSkin('notes', i, skin)
    end

    enableNoteRGB()
    runTimer('reenableNoteRGB', 0.1)
end

function getOpponentStrumList()
    if extraStrumsReady then
        return {0, 1, 2, 3, 8, 9}
    end

    return {0, 1, 2, 3}
end

function enableOpponentGroupRGB(group)
    local count = getProperty(group..'.length')
    for i = 0, count - 1 do
        if isOpponentNormalNote(group, i) then
            setPropertyFromGroup(group, i, 'rgbShader.enabled', true)
        end
    end
end

function enableOpponentRGB()
    for _, idx in ipairs(getOpponentStrumList()) do
        setPropertyFromGroup('strumLineNotes', idx, 'useRGBShader', true)
    end

    enableOpponentGroupRGB('unspawnNotes')
    enableOpponentGroupRGB('notes')
end

function changeOpponentNoteSkin(skin)
    for _, idx in ipairs(getOpponentStrumList()) do
        setPropertyFromGroup('strumLineNotes', idx, 'texture', skin)
    end

    local unspawnCount = getProperty('unspawnNotes.length')
    for i = 0, unspawnCount - 1 do
        if isOpponentNormalNote('unspawnNotes', i) then
            setPropertyFromGroup('unspawnNotes', i, 'texture', skin)
        end
    end

    local spawnedCount = getProperty('notes.length')
    for i = 0, spawnedCount - 1 do
        if isOpponentNormalNote('notes', i) then
            setPropertyFromGroup('notes', i, 'texture', skin)
        end
    end

    enableOpponentRGB()
    runTimer('reenableOpponentRGB', 0.1)
end

function enablePlayerLaneRGB(lane)
    setPropertyFromGroup('strumLineNotes', lane + 4, 'useRGBShader', true)

    local groups = {'unspawnNotes', 'notes'}
    for _, group in ipairs(groups) do
        local count = getProperty(group..'.length')
        for i = 0, count - 1 do
            if isPlayerNormalNote(group, i) and getPropertyFromGroup(group, i, 'noteData') == lane then
                setPropertyFromGroup(group, i, 'rgbShader.enabled', true)
            end
        end
    end
end

function changePlayerLaneSkin(lane, skin)
    setPropertyFromGroup('strumLineNotes', lane + 4, 'texture', skin)

    local groups = {'unspawnNotes', 'notes'}
    for _, group in ipairs(groups) do
        local count = getProperty(group..'.length')
        for i = 0, count - 1 do
            if isPlayerNormalNote(group, i) and getPropertyFromGroup(group, i, 'noteData') == lane then
                setPropertyFromGroup(group, i, 'texture', skin)
            end
        end
    end

    enablePlayerLaneRGB(lane)
    runTimer('reenablePlayerLane'..lane, 0.1)
end

function changePlayerNoteSkin(skin)
    for lane = 0, 3 do
        changePlayerLaneSkin(lane, skin)
    end
end

function startBfDip(round)
    for i = 4, 7 do
        cancelTween('bfDipUp'..(3 - round)..'_'..i)
        cancelTween('bfDipDown'..round..'_'..i)
        noteTweenAlpha('bfDipDown'..round..'_'..i, i, 0.6, 0.2, 'linear')
    end

    runTimer('bfDipUp'..round, 0.2)
end

function finishBfDip(round)
    for i = 4, 7 do
        noteTweenAlpha('bfDipUp'..round..'_'..i, i, 1, 0.2, 'linear')
    end
end

function unpackColor(value)
    if value == nil then
        return 255, 255, 255
    end

    if value < 0 then
        value = value + 4294967296
    end

    local r = math.floor(value / 65536) % 256
    local g = math.floor(value / 256) % 256
    local b = math.floor(value % 256)

    return r, g, b
end

function hexToRGB(hex)
    local r = tonumber(string.sub(hex, 1, 2), 16)
    local g = tonumber(string.sub(hex, 3, 4), 16)
    local b = tonumber(string.sub(hex, 5, 6), 16)

    return r, g, b
end

function lerpToCeleste(baseColor, t)
    local r0, g0, b0 = unpackColor(baseColor)
    local rc, gc, bc = hexToRGB(celesteHex)

    local r = math.floor(r0 + (rc - r0) * t + 0.5)
    local g = math.floor(g0 + (gc - g0) * t + 0.5)
    local b = math.floor(b0 + (bc - b0) * t + 0.5)

    return getColorFromHex(string.format('%02X%02X%02X', r, g, b))
end

function startCelesteBlink()
    for lane = 0, 3 do
        blinkBaseR[lane] = getPropertyFromGroup('strumLineNotes', lane + 4, 'rgbShader.r')
        blinkBaseG[lane] = getPropertyFromGroup('strumLineNotes', lane + 4, 'rgbShader.g')
    end

    blinkTime = 0.0
    blinkActive = true
end

function applyCelesteBlink()
    local t = (1 - math.cos(2 * math.pi * blinkTime / blinkPeriod)) / 2

    local colorR = {}
    local colorG = {}

    for lane = 0, 3 do
        colorR[lane] = lerpToCeleste(blinkBaseR[lane], t)
        colorG[lane] = lerpToCeleste(blinkBaseG[lane], t)

        setPropertyFromGroup('strumLineNotes', lane + 4, 'useRGBShader', true)
        setPropertyFromGroup('strumLineNotes', lane + 4, 'rgbShader.enabled', true)
        setPropertyFromGroup('strumLineNotes', lane + 4, 'rgbShader.r', colorR[lane])
        setPropertyFromGroup('strumLineNotes', lane + 4, 'rgbShader.g', colorG[lane])
    end

    local count = getProperty('notes.length')
    for i = 0, count - 1 do
        if getPropertyFromGroup('notes', i, 'mustPress') and isNormalNote('notes', i) then
            local lane = getPropertyFromGroup('notes', i, 'noteData')
            if lane ~= nil and lane >= 0 and lane <= 3 then
                setPropertyFromGroup('notes', i, 'rgbShader.enabled', true)
                setPropertyFromGroup('notes', i, 'rgbShader.r', colorR[lane])
                setPropertyFromGroup('notes', i, 'rgbShader.g', colorG[lane])
            end
        end
    end
end

function createExtraStrums()
    runHaxeCode([[
        var cls = Type.resolveClass('objects.StrumNote');
        var template = game.opponentStrums.members[0];
        var datas = [0, 3];

        for (k in 0...2) {
            var s = Type.createInstance(cls, [-3000, template.y, datas[k], 0]);
            s.cameras = [game.camHUD];
            s.downScroll = template.downScroll;
            game.strumLineNotes.add(s);
            game.opponentStrums.add(s);
            try { s.postAddedToGroup(); } catch (e:Dynamic) {}
            s.ID = 4 + k;
            s.x = -3000;
            s.alpha = 0;
            s.visible = false;
        }
    ]])

    extraStrumsReady = getProperty('strumLineNotes.length') >= 10
end

function assignExtraLanes()
    local count = getProperty('unspawnNotes.length')
    for i = 0, count - 1 do
        local noteType = getPropertyFromGroup('unspawnNotes', i, 'noteType')
        local isPlayerNote = getPropertyFromGroup('unspawnNotes', i, 'mustPress')

        if not isPlayerNote then
            if noteType == 'left' then
                setPropertyFromGroup('unspawnNotes', i, 'noteData', 4)
                setPropertyFromGroup('unspawnNotes', i, 'noAnimation', true)
            elseif noteType == 'right' then
                setPropertyFromGroup('unspawnNotes', i, 'noteData', 5)
            end
        end
    end
end

function enableSixKey()
    if not extraStrumsReady then return end

    local spacing = _G['defaultPlayerStrumX1'] - _G['defaultPlayerStrumX0']
    local startX = _G['defaultPlayerStrumX0'] - spacing * 6 - sixKeyGap

    for idx, slot in pairs(sixKeySlots) do
        setPropertyFromGroup('strumLineNotes', idx, 'x', startX + spacing * slot)
        setPropertyFromGroup('strumLineNotes', idx, 'y', _G['defaultOpponentStrumY0'])
    end

    for idx = 8, 9 do
        setPropertyFromGroup('strumLineNotes', idx, 'visible', true)
        setPropertyFromGroup('strumLineNotes', idx, 'alpha', 1)
    end
end

function onCountdownStarted()
    createExtraStrums()

    if extraStrumsReady then
        assignExtraLanes()
    end
end

function getDefaultStrumPos(idx)
    if idx <= 3 then
        return _G['defaultOpponentStrumX'..idx], _G['defaultOpponentStrumY'..idx]
    end

    return _G['defaultPlayerStrumX'..(idx - 4)], _G['defaultPlayerStrumY'..(idx - 4)]
end

function resetStrumPositions()
    for i = 0, 7 do
        local x, y = getDefaultStrumPos(i)
        setPropertyFromGroup('strumLineNotes', i, 'x', x)
        setPropertyFromGroup('strumLineNotes', i, 'y', y)
    end
end

function getMiddleLayout()
    local spacing = _G['defaultPlayerStrumX1'] - _G['defaultPlayerStrumX0']
    local startX = screenWidth / 2 - spacing * 2
    local layout = {}

    for i = 0, 1 do
        layout[i] = {
            x = startX - middleSideGap - spacing * 2 + spacing * i,
            y = _G['defaultOpponentStrumY'..i]
        }
    end

    for i = 2, 3 do
        layout[i] = {
            x = startX + spacing * 4 + middleSideGap + spacing * (i - 2),
            y = _G['defaultOpponentStrumY'..i]
        }
    end

    for i = 4, 7 do
        layout[i] = {
            x = startX + spacing * (i - 4),
            y = _G['defaultPlayerStrumY'..(i - 4)]
        }
    end

    return layout
end

function moveStrumBase(idx, toX, toY, duration)
    if strumBaseX[idx] == nil or strumBaseY[idx] == nil then
        strumBaseX[idx] = getPropertyFromGroup('strumLineNotes', idx, 'x')
        strumBaseY[idx] = getPropertyFromGroup('strumLineNotes', idx, 'y')
        strumShakeEnd[idx] = 0.0
    end

    baseMoveFromX[idx] = strumBaseX[idx]
    baseMoveFromY[idx] = strumBaseY[idx]
    baseMoveToX[idx] = toX
    baseMoveToY[idx] = toY
    baseMoveDur[idx] = duration
    baseMoveTimer[idx] = 0.0
    baseMoveActive[idx] = true
end

function startAmpScaleTween(target, duration)
    ampScaleFrom = floatAmpScale
    ampScaleTo = target
    ampScaleDur = duration
    ampScaleTimer = 0.0
    ampScaleTweening = true
end

function restartStrumFloat()
    for i = 0, 7 do
        if strumBaseX[i] ~= nil and strumBaseY[i] ~= nil then
            strumBaseX[i] = getPropertyFromGroup('strumLineNotes', i, 'x')
            strumBaseY[i] = getPropertyFromGroup('strumLineNotes', i, 'y')
            strumShakeEnd[i] = strumAnimTime
        end
    end

    strumFloatPaused = false
end

function enterPhase2()
    local currentSkin = getPropertyFromGroup('strumLineNotes', 0, 'texture')
    if currentSkin ~= nil and currentSkin ~= '' then
        originalNoteSkin = currentSkin
    end

    local currentRating = getProperty('customRatingPath')
    if currentRating == nil then
        currentRating = ''
    end
    originalRatingPath = currentRating

    local scoreVisible = getProperty('scoreTxt.visible')
    if scoreVisible == nil then
        scoreVisible = true
    end
    originalScoreVisible = scoreVisible

    cancelTween('hudWhiteIn')
    doTweenAlpha('hudWhiteOut', 'hudWhite', 0, 0.35, 'linear')

    revealHealthUI()

    changeNoteSkin(newNoteSkin)

    strumFloatPaused = true
    resetStrumPositions()

    phase2UIHidden = true
    setProperty('healthText.visible', false)
    setProperty('scoreTxt.visible', false)

    setProperty('customRatingPath', 'ratingvariante1/')
end

function exitPhase2()
    changeNoteSkin(originalNoteSkin)

    phase2UIHidden = false
    setProperty('healthText.visible', true)
    setProperty('scoreTxt.visible', originalScoreVisible)

    setProperty('customRatingPath', originalRatingPath)

    concealHealthUI()

    restartStrumFloat()
end

function restoreNotesAndStopFloat()
    for i = 0, 7 do
        cancelTween('notesDim'..i)
        setPropertyFromGroup('strumLineNotes', i, 'alpha', 1)
        baseMoveActive[i] = false
    end

    strumFloatPaused = true
    ampScaleTweening = false
    floatAmpScale = 1.0

    resetStrumPositions()
end

function enterPhase3()
    restartStrumFloat()

    local layout = getMiddleLayout()
    for i = 0, 7 do
        moveStrumBase(i, layout[i].x, layout[i].y, phase3Duration)
    end

    for i = 0, 3 do
        cancelTween('oppHide3791_'..i)
        noteTweenAlpha('oppReturn'..i, i, phase3OppAlpha, phase3Duration, 'linear')
    end

    startAmpScaleTween(phase3AmpTarget, phase3Duration)
end

function hideOpponentNotesNow()
    for _, idx in ipairs(getOpponentStrumList()) do
        cancelTween('oppHide3791_'..idx)
        cancelTween('oppReturn'..idx)
        setPropertyFromGroup('strumLineNotes', idx, 'alpha', 0)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'reenableNoteRGB' then
        enableNoteRGB()
    elseif tag == 'reenableOpponentRGB' then
        enableOpponentRGB()
    elseif tag == 'bfDipUp1' then
        finishBfDip(1)
    elseif tag == 'bfDipUp2' then
        finishBfDip(2)
    elseif tag == 'laneSwap1' then
        changePlayerLaneSkin(1, originalNoteSkin)
    elseif tag == 'laneSwap2' then
        changePlayerLaneSkin(2, originalNoteSkin)
    elseif tag == 'laneSwap3' then
        changePlayerLaneSkin(3, originalNoteSkin)
    else
        for lane = 0, 3 do
            if tag == 'reenablePlayerLane'..lane then
                enablePlayerLaneRGB(lane)
            end
        end
    end
end

function cancelStrumTweens(idx)
    cancelTween('swapOppX'..idx)
    cancelTween('swapPlayerX'..(idx - 4))
    cancelTween('backOppX'..idx)
    cancelTween('backPlayerX'..idx)
    cancelTween('notesHide'..idx)
    cancelTween('notesShow'..idx)
end

function startStrumTransformMove(idx, shakeDuration, ampX, ampY, speedX, speedY)
    cancelStrumTweens(idx)

    local curX = getPropertyFromGroup('strumLineNotes', idx, 'x')
    local curY = getPropertyFromGroup('strumLineNotes', idx, 'y')

    strumBaseX[idx] = curX
    strumBaseY[idx] = curY
    strumShakeEnd[idx] = strumAnimTime + (shakeDuration or 0.18)
    strumFloatAmpX[idx] = ampX or 7.0
    strumFloatAmpY[idx] = ampY or 9.0
    strumFloatSpeedX[idx] = speedX or 2.4
    strumFloatSpeedY[idx] = speedY or 3.1
    strumFloatPhase[idx] = idx * 1.25
end

function onCreatePost()
    hideHealthUI()

    setProperty('camHUD.alpha', 0)

    if shadersEnabled then
        initLuaShader('SpeedEffect')
        addCameraShader('camGame', 'SpeedEffect')
        setShaderFloat('camGame.SpeedEffect', 'iTime', 0.0)
        setShaderFloat('camGame.SpeedEffect', 'effect', 0.0)
    end

    makeLuaText('healthText', '100', 300, screenWidth - 320, 20)
    setTextAlignment('healthText', 'right')
    setTextSize('healthText', 36)
    setObjectCamera('healthText', 'hud')
    addLuaText('healthText')

    makeLuaText('spaceWarning', '¡PRESIONA ESPACIO!', 700, (screenWidth - 700) / 2, screenHeight / 2 - 40)
    setTextAlignment('spaceWarning', 'center')
    setTextSize('spaceWarning', 48)
    setObjectCamera('spaceWarning', 'hud')
    addLuaText('spaceWarning')
    setProperty('spaceWarning.visible', false)

    makeLuaSprite('hudBlack', '', 0, 0)
    makeGraphic('hudBlack', screenWidth, screenHeight, '000000')
    setObjectCamera('hudBlack', 'hud')
    addLuaSprite('hudBlack', true)
    setProperty('hudBlack.alpha', 0)

    makeLuaSprite('hudWhite', '', 0, 0)
    makeGraphic('hudWhite', screenWidth, screenHeight, 'FFFFFF')
    setObjectCamera('hudWhite', 'hud')
    addLuaSprite('hudWhite', true)
    setProperty('hudWhite.alpha', 0)
end

function startSpaceCheck()
    spaceActive = true
    spaceTimer = 0.0
    setProperty('spaceWarning.visible', true)
    playSound('dodge', 0.8)
end

function stopSpaceCheck()
    spaceActive = false
    spaceTimer = 0.0
    setProperty('spaceWarning.visible', false)
end

function setSpeedEffect(target, duration)
    if not shadersEnabled then return end

    if duration <= 0 then
        speedTweening = false
        speedEffect = target
        setShaderFloat('camGame.SpeedEffect', 'effect', target)
    else
        speedFrom = speedEffect
        speedTo = target
        speedDur = duration
        speedTimer = 0.0
        speedTweening = true
    end
end

function onStepHit()
    if not hudFadeStarted and curStep >= 112 then
        hudFadeStarted = true
        doTweenAlpha('hudFadeIn', 'camHUD', 1, 1.5, 'linear')
    end

    if curStep == 1 then setProperty('cameraSpeed', 100) end
    if curStep == 135 then setProperty('cameraSpeed', 1) end

    if not swapStarted and curStep >= 386 then
        swapStarted = true
        for i = 0, 3 do
            noteTweenX('swapOppX'..i, i, _G['defaultPlayerStrumX'..i], 0.6, 'sineInOut')
            noteTweenX('swapPlayerX'..i, i + 4, _G['defaultOpponentStrumX'..i], 0.6, 'sineInOut')
        end
    end

    if not hudOutStarted and curStep >= 647 then
        hudOutStarted = true
        doTweenAlpha('hudFadeOut647', 'camHUD', 0, 0.3, 'linear')
    end

    if not swapBackStarted and curStep >= 653 then
        swapBackStarted = true
        for i = 0, 3 do
            noteTweenX('backOppX'..i, i, _G['defaultOpponentStrumX'..i], 1, 'sineInOut')
            noteTweenX('backPlayerX'..i, i + 4, _G['defaultPlayerStrumX'..i], 1, 'sineInOut')
        end
    end

    if not hudIn2Started and curStep >= 681 then
        hudIn2Started = true
        doTweenAlpha('hudFadeIn681', 'camHUD', 1, 4.2, 'linear')
    end

    if not opp01MoveStarted and curStep >= 767 then
        opp01MoveStarted = true
        startStrumTransformMove(0, 0.18, 6.5, 8.5, 2.3, 3.0)
        startStrumTransformMove(1, 0.18, 7.5, 9.5, 2.6, 2.8)
    end

    if not opp23MoveStarted and curStep >= 779 then
        opp23MoveStarted = true
        startStrumTransformMove(2, 0.18, 7.0, 9.0, 2.5, 3.2)
        startStrumTransformMove(3, 0.18, 6.5, 8.5, 2.2, 2.9)
    end

    if not flickerStarted and curStep >= 830 and curStep < 845 then
        flickerStarted = true
        flickerActive = true
        flickerOn = true
        flickerTimer = 0.0
        setProperty('hudBlack.alpha', 1)
    end

    if not flickerDone and curStep >= 845 then
        flickerDone = true
        flickerActive = false
        setProperty('hudBlack.alpha', 1)
        doTweenAlpha('hudBlackFade', 'hudBlack', 0, 0.5, 'linear')
    end

    if not playerMoveStarted and curStep >= 964 then
        playerMoveStarted = true
        for i = 4, 7 do
            startStrumTransformMove(i, 0.18, 7.0, 9.0, 2.4, 3.1)
        end
    end

    if not notesHideStarted and curStep >= 1133 then
        notesHideStarted = true
        for i = 0, 7 do
            noteTweenAlpha('notesHide'..i, i, 0, 0.2, 'linear')
        end
    end

    if not notesShowStarted and curStep >= 1150 then
        notesShowStarted = true
        for i = 0, 7 do
            noteTweenAlpha('notesShow'..i, i, 1, 0.7, 'linear')
        end
    end

    if not whiteFlashStarted and curStep >= 1856 then
        whiteFlashStarted = true
        doTweenAlpha('hudWhiteIn', 'hudWhite', 0.7, 0.65, 'linear')
    end

    if not phase2Started and curStep >= 1870 then
        phase2Started = true
        enterPhase2()
    end

    if not phase2Ended and curStep >= 2126 then
        phase2Ended = true
        exitPhase2()
    end

    if not swap2Started and curStep >= 2134 then
        swap2Started = true
        for i = 0, 3 do
            local playerX, playerY = getDefaultStrumPos(i + 4)
            local oppX, oppY = getDefaultStrumPos(i)
            moveStrumBase(i, playerX, playerY, swap2Duration)
            moveStrumBase(i + 4, oppX, oppY, swap2Duration)
        end
        startAmpScaleTween(floatAmpTarget, swap2Duration)
    end

    if not middleStarted and curStep >= 2558 then
        middleStarted = true
        local layout = getMiddleLayout()
        for i = 0, 7 do
            moveStrumBase(i, layout[i].x, layout[i].y, middleDuration)
        end
    end

    if not dimStarted and curStep >= 2574 then
        dimStarted = true
        for i = 0, 7 do
            noteTweenAlpha('notesDim'..i, i, dimAlpha, dimDuration, 'linear')
        end
    end

    if not hudHide2Started and curStep >= 2638 then
        hudHide2Started = true
        setProperty('camHUD.alpha', 0)
    end

    if not restoreNotesStarted and curStep >= 2864 then
        restoreNotesStarted = true
        restoreNotesAndStopFloat()
    end

    if not hudShow3Started and curStep >= 2907 then
        hudShow3Started = true
        doTweenAlpha('hudFadeIn2907', 'camHUD', 1, 2.8, 'linear')
    end

    if not hudDipStarted and curStep >= 2973 then
        hudDipStarted = true
        cancelTween('hudFadeIn2907')
        doTweenAlpha('hudDip2973', 'camHUD', 0.6, 1, 'linear')
    end

    if not hudRiseStarted and curStep >= 2996 then
        hudRiseStarted = true
        cancelTween('hudDip2973')
        doTweenAlpha('hudRise2996', 'camHUD', 1, 0.45, 'linear')
    end

    if not hudDip3157Started and curStep >= 3157 then
        hudDip3157Started = true
        doTweenAlpha('hudDip3157', 'camHUD', 0.6, 1, 'linear')
    end

    if not hudRise3194Started and curStep >= 3194 then
        hudRise3194Started = true
        cancelTween('hudDip3157')
        doTweenAlpha('hudRise3194', 'camHUD', 1, 0.9, 'linear')
    end

    if not hudHide3300Started and curStep >= 3300 then
        hudHide3300Started = true
        cancelTween('hudRise3194')
        doTweenAlpha('hudFadeOut3300', 'camHUD', 0, 1.3, 'linear')
    end

    if not oppSkinStarted and curStep >= 3419 then
        oppSkinStarted = true
        changeOpponentNoteSkin(newNoteSkin)
        enableSixKey()
    end

    if not hudShow3421Started and curStep >= 3421 then
        hudShow3421Started = true
        cancelTween('hudFadeOut3300')
        doTweenAlpha('hudFadeIn3421', 'camHUD', 1, 0.7, 'linear')
    end

    if not oppHide3791Started and curStep >= 3791 then
        oppHide3791Started = true
        for _, idx in ipairs(getOpponentStrumList()) do
            noteTweenAlpha('oppHide3791_'..idx, idx, 0, 0.5, 'linear')
        end
    end

    if not phase3Started and curStep >= 3810 then
        phase3Started = true
        enterPhase3()
    end

    if not hudHide3927Started and curStep >= 3927 then
        hudHide3927Started = true
        doTweenAlpha('hudFadeOut3927', 'camHUD', 0, 0.2, 'linear')
    end

    if not hudShow3952Started and curStep >= 3952 then
        hudShow3952Started = true
        cancelTween('hudFadeOut3927')
        doTweenAlpha('hudFadeIn3952', 'camHUD', 1, 0.6, 'linear')
        hideOpponentNotesNow()
    end

    if not bfClassicStarted and curStep >= 4195 then
        bfClassicStarted = true
        changePlayerNoteSkin(classicNoteSkin)
        startBfDip(1)
    end

    if not bfDip2Started and curStep >= 4198 then
        bfDip2Started = true
        startBfDip(2)
    end

    if not laneSwapStarted and curStep >= 4202 then
        laneSwapStarted = true
        changePlayerLaneSkin(0, originalNoteSkin)
        runTimer('laneSwap1', laneSwapInterval)
        runTimer('laneSwap2', laneSwapInterval * 2)
        runTimer('laneSwap3', laneSwapInterval * 3)
        startCelesteBlink()
    end

    if not hudHide4234Started and curStep >= 4475 then
        hudHide4234Started = true
        cancelTween('hudFadeIn3952')
        doTweenAlpha('hudFadeOut4234', 'camHUD', 0, 1, 'linear')
    end

    while speedIndex <= #speedEvents and curStep >= speedEvents[speedIndex][1] do
        setSpeedEffect(speedEvents[speedIndex][2], speedEvents[speedIndex][3])
        speedIndex = speedIndex + 1
    end

    while spaceIndex <= #spaceSteps and curStep >= spaceSteps[spaceIndex] do
        startSpaceCheck()
        spaceIndex = spaceIndex + 1
    end
end

function opponentNoteHit(membersIndex, noteData, noteType, isSustainNote)
    if noteType == 'left' then
        characterPlayAnim('dad', 'singLEFT', true)
        setProperty('dad.holdTimer', 0)
    end

    local drain = OPP_DRAIN_PER_NOTE
    if isSustainNote then
        drain = drain * 0.35
    end

    local currentHealth = getProperty('health')
    local nextHealth = currentHealth - drain

    if PREVENT_OPP_KILL and nextHealth < 0.05 then
        nextHealth = 0.05
    elseif nextHealth < 0 then
        nextHealth = 0
    end

    setProperty('health', nextHealth)
end

function onUpdate(elapsed)
    strumAnimTime = strumAnimTime + elapsed

    if ampScaleTweening then
        ampScaleTimer = ampScaleTimer + elapsed
        local scaleProgress = ampScaleTimer / ampScaleDur
        if scaleProgress >= 1.0 then
            scaleProgress = 1.0
            ampScaleTweening = false
        end
        floatAmpScale = ampScaleFrom + (ampScaleTo - ampScaleFrom) * scaleProgress
    end

    for i = 0, 7 do
        if baseMoveActive[i] then
            baseMoveTimer[i] = baseMoveTimer[i] + elapsed
            local moveProgress = baseMoveTimer[i] / baseMoveDur[i]
            if moveProgress >= 1.0 then
                moveProgress = 1.0
                baseMoveActive[i] = false
            end

            local eased = -(math.cos(math.pi * moveProgress) - 1) / 2
            strumBaseX[i] = baseMoveFromX[i] + (baseMoveToX[i] - baseMoveFromX[i]) * eased
            strumBaseY[i] = baseMoveFromY[i] + (baseMoveToY[i] - baseMoveFromY[i]) * eased
        end
    end

    if not strumFloatPaused then
        for i = 0, 7 do
            if strumBaseX[i] ~= nil and strumBaseY[i] ~= nil then
                local offsetX = 0.0
                local offsetY = 0.0

                if strumAnimTime < strumShakeEnd[i] then
                    offsetX = getRandomFloat(-10.0, 10.0)
                    offsetY = getRandomFloat(-10.0, 10.0)
                else
                    local phase = strumFloatPhase[i]
                    offsetX = math.sin(strumAnimTime * strumFloatSpeedX[i] + phase) * strumFloatAmpX[i] * floatAmpScale
                    offsetY = math.cos(strumAnimTime * strumFloatSpeedY[i] + phase * 0.8) * strumFloatAmpY[i] * floatAmpScale
                end

                setPropertyFromGroup('strumLineNotes', i, 'x', strumBaseX[i] + offsetX)
                setPropertyFromGroup('strumLineNotes', i, 'y', strumBaseY[i] + offsetY)
            end
        end
    end

    if shadersEnabled then
        speedTime = speedTime + elapsed
        setShaderFloat('camGame.SpeedEffect', 'iTime', speedTime)

        if speedTweening then
            speedTimer = speedTimer + elapsed
            local progress = speedTimer / speedDur
            if progress >= 1.0 then
                progress = 1.0
                speedTweening = false
            end
            speedEffect = speedFrom + (speedTo - speedFrom) * progress
            setShaderFloat('camGame.SpeedEffect', 'effect', speedEffect)
        end
    end

    if flickerActive then
        flickerTimer = flickerTimer + elapsed
        if flickerTimer >= flickerInterval then
            flickerTimer = flickerTimer - flickerInterval
            if flickerTimer > flickerInterval then flickerTimer = 0.0 end

            flickerOn = not flickerOn
            if flickerOn then
                setProperty('hudBlack.alpha', 1)
            else
                setProperty('hudBlack.alpha', 0)
            end
        end
    end

    if spaceActive then
        if keyboardJustPressed('SPACE') then
            stopSpaceCheck()
        else
            spaceTimer = spaceTimer + elapsed
            if spaceTimer >= spaceTimeLimit then
                stopSpaceCheck()
                local h = getProperty('health')
                if h < 1.0 then
                    setProperty('health', 0)
                else
                    setProperty('health', h - 1.0)
                end
            end
        end
    end
end

function onUpdatePost(elapsed)
    hideHealthUI()

    if phase2UIHidden then
        setProperty('healthText.visible', false)
        setProperty('scoreTxt.visible', false)
    end

    if blinkActive then
        blinkTime = blinkTime + elapsed
        applyCelesteBlink()
    end

    local percent = math.floor(getProperty('health') * 50 + 0.5)
    if percent < 0 then percent = 0 end
    if percent > 100 then percent = 100 end

    if percent ~= lastHealthPercent then
        lastHealthPercent = percent
        setTextString('healthText', tostring(percent))
    end
end