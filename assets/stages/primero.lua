local bwStart = 0.0
local bwTarget = 0.0
local bwDuration = 0.0
local bwTimer = 0.0
local isBwTweening = false
local lastHealthPercent = -1

local fired = {}
local function reached(step)
    if curStep >= step and not fired[step] then
        fired[step] = true
        return true
    end
    return false
end

local drainStartStep = 160
local drainNormal = 0.012
local drainSustain = 0.004
local drainMinHealth = 0.05

local spaceSteps = {396, 428, 524, 556, 652, 668, 684, 828, 956, 1084}
local spaceIndex = 1
local spaceTimeLimit = 1.0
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

    startVideo('primer nivel', false, true, false, true, 'game')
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
end

function hideHealthUI()
    setProperty('healthBar.visible', false)
    setProperty('healthBarBorder.visible', false)
    setProperty('iconP1.visible', false)
    setProperty('iconP2.visible', false)
end

function onCreatePost()
    hideHealthUI()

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

    if shadersEnabled then
        initLuaShader('blackwhite')
        addCameraShader('camGame', 'blackwhite')
        setShaderFloat('camGame.blackwhite', 'grayness', 0.0)
    end
end

function opponentNoteHit(membersIndex, noteData, noteType, isSustainNote)
    if curStep < drainStartStep then return end

    local drain = drainNormal
    if isSustainNote then drain = drainSustain end

    local h = getProperty('health')
    if h - drain > drainMinHealth then
        setProperty('health', h - drain)
    end
end

function startSpaceCheck()
    spaceActive = true
    spaceTimer = 0.0
    setProperty('spaceWarning.visible', true)
    playSound('dodge', 0.8)
end

function stopSpaceCheck()
    spaceActive = false
    spaceTimer = 0
    setProperty('spaceWarning.visible', false)
end

function onStepHit()
    while spaceIndex <= #spaceSteps and curStep >= spaceSteps[spaceIndex] do
        startSpaceCheck()
        spaceIndex = spaceIndex + 1
    end

    if reached(160) then
        for i = 0, 3 do
            noteTweenAlpha('oppIn'..i, i, 1, 1, 'sineOut')
        end
    end

    if reached(192) then
        for i = 4, 7 do
            noteTweenAlpha('playerIn'..i, i, 1, 1, 'sineOut')
        end
    end

    if reached(720) then tweenBlackWhite(0.0, 0.6, 1, 'linear') end
    if reached(849) then tweenBlackWhite(0.6, 0.0, 1.5, 'linear') end
    if reached(1233) then tweenBlackWhite(0.0, 0.9, 0.2, 'linear') end
    if reached(1329) then tweenBlackWhite(0.9, 0.6, 3, 'linear') end
    if reached(1393) then tweenBlackWhite(0.6, 0.0, 1, 'linear') end
    if reached(1457) then tweenBlackWhite(0, 0.7, 0.1, 'linear') end
    if reached(1473) then tweenBlackWhite(0.7, 0, 0.3, 'linear') end

    if reached(1516) then
        for i = 0, 3 do
            noteTweenAlpha('oppNoteAlpha'..i, i, 0, 1, 'linear')
        end
        for i = 4, 7 do
            noteTweenX('playNoteX'..i, i, _G['defaultPlayerStrumX'..(i - 4)] - 320, 1, 'sineInOut')
        end
    end

    if reached(1536) then
        setProperty('camHUD.alpha', 0)
    end

    if reached(1649) then tweenBlackWhite(0, 0.7, 0.5, 'linear') end
    if reached(1713) then tweenBlackWhite(0.7, 0, 0.5, 'linear') end
end

function onUpdate(elapsed)
    if shadersEnabled and isBwTweening then
        bwTimer = bwTimer + elapsed
        local progress = bwTimer / bwDuration

        if progress >= 1.0 then
            progress = 1.0
            isBwTweening = false
        end

        local currentValue = bwStart + (bwTarget - bwStart) * progress
        setShaderFloat('camGame.blackwhite', 'grayness', currentValue)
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
    if curStep < 160 then
        for i = 0, 3 do
            setPropertyFromGroup('strumLineNotes', i, 'alpha', 0)
        end
    end
    if curStep < 192 then
        for i = 4, 7 do
            setPropertyFromGroup('strumLineNotes', i, 'alpha', 0)
        end
    end

    hideHealthUI()

    local percent = math.floor(getProperty('health') * 50 + 0.5)
    if percent < 0 then percent = 0 end
    if percent > 100 then percent = 100 end

    if percent ~= lastHealthPercent then
        lastHealthPercent = percent
        setTextString('healthText', tostring(percent))
    end
end

function setBlackWhite(value)
    if shadersEnabled then
        isBwTweening = false
        setShaderFloat('camGame.blackwhite', 'grayness', value)
    end
end

function tweenBlackWhite(startVal, endVal, duration)
    if shadersEnabled then
        bwStart = startVal
        bwTarget = endVal
        bwDuration = duration
        bwTimer = 0.0
        isBwTweening = true
        setShaderFloat('camGame.blackwhite', 'grayness', startVal)
    end
end