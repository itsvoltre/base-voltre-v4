-- ============================================================================
-- TUTORIAL SYSTEM - Server Side (v4 - lecture seule)
-- Gère uniquement l'état du tutoriel et sa validation en base.
-- ============================================================================

local tutorialPlayers = {} -- [source] = { step, path, startTime }

-- ============================================================================
-- CHECK IF PLAYER NEEDS TUTORIAL
-- ============================================================================

ESX.RegisterServerCallback('voltre:tutorial:needsTutorial', function(source, cb)
    if not Config.Tutorial or not Config.Tutorial.enabled then
        cb(false)
        return
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end

    MySQL.Async.fetchScalar('SELECT tutorial_completed FROM users WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        cb(result == 0 or result == nil or result == false)
    end)
end)

-- ============================================================================
-- START TUTORIAL
-- ============================================================================

RegisterNetEvent('voltre:tutorial:start', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    tutorialPlayers[src] = {
        step = 'welcome',
        path = nil,
        startTime = os.time()
    }

    TriggerClientEvent('voltre:tutorial:started', src)
end)

-- ============================================================================
-- UPDATE STEP
-- ============================================================================

RegisterNetEvent('voltre:tutorial:updateStep', function(step, path)
    local src = source
    if tutorialPlayers[src] then
        tutorialPlayers[src].step = step
        if path then
            tutorialPlayers[src].path = path
        end
    end
end)

-- ============================================================================
-- SKIP / COMPLETE TUTORIAL
-- ============================================================================

local function finishTutorial(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    tutorialPlayers[src] = nil

    MySQL.Async.execute('UPDATE users SET tutorial_completed = 1 WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    })

    TriggerClientEvent('voltre:tutorial:ended', src)
end

RegisterNetEvent('voltre:tutorial:skip', function()
    finishTutorial(source)
end)

RegisterNetEvent('voltre:tutorial:complete', function()
    finishTutorial(source)
end)

-- ============================================================================
-- CLEANUP ON DISCONNECT
-- ============================================================================

AddEventHandler('playerDropped', function()
    local src = source
    if tutorialPlayers[src] then
        tutorialPlayers[src] = nil
    end
end)

-- ============================================================================
-- SQL MIGRATION
-- ============================================================================

Citizen.CreateThread(function()
    Wait(5000)
    MySQL.Async.execute([[
        ALTER TABLE users ADD COLUMN IF NOT EXISTS tutorial_completed TINYINT(1) NOT NULL DEFAULT 0
    ]], {})
end)

voltre.InitPrint('Tutorial system (server) loaded')
