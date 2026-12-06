-- ============================================================================
-- PEDS DE TEST DU DON RAPIDE — /testinventoryped
-- Le panneau de don ne s'affiche que face à de vrais joueurs : impossible de
-- l'essayer seul, et encore moins d'en voir plusieurs à la fois. Cette commande
-- pose quatre peds locaux en arc devant soi, qui en tiennent le rôle : la
-- grille se remplit (trois par rangée), on peut leur glisser des objets, et le
-- transfert est seulement annoncé — rien ne quitte l'inventaire.
-- ============================================================================

while not _G.VoltreInventoryClientLoaded do
    Wait(0)
end

local DEFAULT_MODELS = {
    "a_m_y_business_01",
    "a_f_y_business_02",
    "a_m_m_business_01",
    "a_f_y_hipster_01",
}

-- Assez près pour tomber sous Config.Inventory.QuickGiveDistance (3 m), assez
-- écartés pour qu'on les distingue dans le monde.
local ARC_RADIUS = 1.8
local ARC_ANGLES = { -33.0, -11.0, 11.0, 33.0 }

local testPeds = {}

local function RemoveTestPeds()
    for _, entry in ipairs(testPeds) do
        if entry.ped and DoesEntityExist(entry.ped) then
            DeleteEntity(entry.ped)
        end
    end

    testPeds = {}
    VoltreInventory.testGiveTargets = {}
end

local function SpawnTestPeds()
    local playerPed = PlayerPedId()
    local origin = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)

    for index, modelName in ipairs(DEFAULT_MODELS) do
        local modelHash = GetHashKey(modelName)

        if not IsModelInCdimage(modelHash) or not IsModelAPed(modelHash) then
            ESX.ShowNotification(("Modèle de ped inconnu : ~r~%s"):format(modelName), "Erreur")
        else
            ESX.Streaming.RequestModel(modelHash)

            local angle = math.rad(heading + (ARC_ANGLES[index] or 0.0))
            local x = origin.x - math.sin(angle) * ARC_RADIUS
            local y = origin.y + math.cos(angle) * ARC_RADIUS

            -- isNetwork = false : peds purement locaux, ils n'apparaissent pas
            -- chez les autres joueurs et ne consomment aucune entité réseau.
            local ped = CreatePed(4, modelHash, x, y, origin.z, heading + 180.0, false, false)
            SetModelAsNoLongerNeeded(modelHash)

            if DoesEntityExist(ped) then
                FreezeEntityPosition(ped, true)
                SetEntityInvincible(ped, true)
                SetBlockingOfNonTemporaryEvents(ped, true)
                SetPedCanRagdoll(ped, false)
                SetEntityAsMissionEntity(ped, true, true)

                testPeds[#testPeds + 1] = {
                    -- Ids négatifs : jamais confondus avec un id serveur.
                    id = -index,
                    ped = ped,
                    name = ("Ped de test %d"):format(index),
                }
            end
        end
    end

    VoltreInventory.testGiveTargets = testPeds

    if #testPeds > 0 then
        ESX.ShowNotification(
            ("%d peds de test posés — ouvrez l'inventaire pour leur donner un objet"):format(#testPeds),
            "Inventaire")
    end
end

RegisterCommand("testinventoryped", function()
    -- Deuxième appel = on range les peds : la commande fait interrupteur.
    if #testPeds > 0 then
        RemoveTestPeds()
        ESX.ShowNotification("Peds de test retirés", "Inventaire")
        return
    end

    CreateThread(SpawnTestPeds)
end, false)

TriggerEvent('chat:addSuggestion', '/testinventoryped',
    "Pose (ou retire) quatre peds de test devant soi pour essayer le don rapide")

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    RemoveTestPeds()
end)
