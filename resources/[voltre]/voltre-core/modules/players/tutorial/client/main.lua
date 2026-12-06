-- ============================================================================
-- TUTORIAL SYSTEM - Client Side (v4 - lecture seule)
-- Tablette purement informative : le joueur lit et clique sur "Continuer".
-- Aucun déplacement, aucun item, aucun PED, aucun waypoint, aucun objectif.
-- ============================================================================

local tutorialActive = false
local tutorialStep = 'welcome'
local tutorialPath = nil

-- ============================================================================
-- NUI COMMUNICATION
-- ============================================================================

local function openTutorialNUI(data)
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'tutorial:open',
        data = data or {}
    })
end

local function closeTutorialNUI()
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'tutorial:close'
    })
end

local function updateTutorialNUI(step)
    SendNUIMessage({
        action = 'tutorial:updateStep',
        data = {
            step = step,
            path = tutorialPath,
        }
    })
end

-- ============================================================================
-- CLEANUP
-- ============================================================================

local function cleanupAll()
    closeTutorialNUI()
    tutorialActive = false
    tutorialStep = 'welcome'
    tutorialPath = nil
end

-- ============================================================================
-- STEP MANAGEMENT
-- ============================================================================

local function goToStep(step)
    tutorialStep = step
    TriggerServerEvent('voltre:tutorial:updateStep', step, tutorialPath)
    updateTutorialNUI(step)
end

-- ============================================================================
-- NUI CALLBACKS
-- ============================================================================

RegisterNUICallback('tutorial:startTutorial', function(data, cb)
    goToStep('categories')
    cb('ok')
end)

RegisterNUICallback('tutorial:choosePath', function(data, cb)
    tutorialPath = data.path
    goToStep('path_chosen')
    cb('ok')
end)

RegisterNUICallback('tutorial:nextStep', function(data, cb)
    if data.nextStep then
        goToStep(data.nextStep)
    end
    cb('ok')
end)

RegisterNUICallback('tutorial:skip', function(data, cb)
    cleanupAll()
    TriggerServerEvent('voltre:tutorial:skip')
    cb('ok')
end)

RegisterNUICallback('tutorial:complete', function(data, cb)
    cleanupAll()
    TriggerServerEvent('voltre:tutorial:complete')
    cb('ok')
end)

RegisterNUICallback('tutorial:close', function(data, cb)
    closeTutorialNUI()
    cb('ok')
end)

-- ============================================================================
-- TUTORIAL START/END EVENTS
-- ============================================================================

RegisterNetEvent('voltre:tutorial:started', function()
    if tutorialActive then return end

    tutorialActive = true
    tutorialStep = 'welcome'
    tutorialPath = nil

    Wait(500)

    local cfg = Config.Tutorial
    openTutorialNUI({
        step = 'welcome',
        config = {
            discordLink = cfg.discordLink,
            jobs = cfg.jobs,
        }
    })
end)

RegisterNetEvent('voltre:tutorial:ended', function()
    cleanupAll()
end)

-- ============================================================================
-- TRIGGER AFTER CHARACTER CREATION
-- ============================================================================

RegisterNetEvent('esx:charCreator:finish', function()
    if not Config.Tutorial or not Config.Tutorial.enabled then return end

    -- Petit délai pour laisser la création de personnage se fermer proprement
    Citizen.SetTimeout(2000, function()
        ESX.TriggerServerCallback('voltre:tutorial:needsTutorial', function(needsTutorial)
            if needsTutorial then
                TriggerServerEvent('voltre:tutorial:start')
            end
        end)
    end)
end)

-- Vérification à la connexion (joueurs qui se reconnectent sans avoir terminé)
RegisterNetEvent('voltre:tutorial:check', function()
    if not Config.Tutorial or not Config.Tutorial.enabled then return end

    ESX.TriggerServerCallback('voltre:tutorial:needsTutorial', function(needsTutorial)
        if needsTutorial then
            Wait(1000)
            TriggerServerEvent('voltre:tutorial:start')
        end
    end)
end)

-- ============================================================================
-- DEBUG COMMAND
-- ============================================================================

RegisterCommand('tutorial', function()
    if tutorialActive then
        cleanupAll()
        TriggerServerEvent('voltre:tutorial:skip')
    else
        TriggerServerEvent('voltre:tutorial:start')
    end
end, false)

voltre.InitPrint('Tutorial system (client) loaded')
