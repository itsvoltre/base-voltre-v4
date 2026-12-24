if IsDuplicityVersion() then return end

--local isload = exports["voltre-core"]:isload() local count = 0 while isload == false do count = count + 1 if count > 10 then break end Wait(1000) end if not isload then print("Probleme avec le chargement de l'API") while true do Wait(1000) end end

local statut = "~r~Hors-Ligne"
local selectedAction = false
local DescriptionModeConfig = "◀/▶ Pour changer de description.\n\nPreview: Vous serez le seul a voir les modifications. (Ne sera pas sauvegarder si vous quittez cette page)"
local TempListHud = {"sealife", "voltre"}
local result = "✅"
if Config.Hud[TempListHud[nTable.List14]] == false then result = "❌" end
local DescriptionHudSetting = "Hud selectionner: "..TempListHud[nTable.List14].."\n\nActiver: "..result..""
local oldSetting = {}
local infoStaffPositions = {"middle-left", "top-left", "top-middle", "top-right", "middle-right"}
local Stars = {"⭐", "⭐⭐", "⭐⭐⭐", "⭐⭐⭐⭐", "⭐⭐⭐⭐⭐", "Aucune note"}

function defineorNot(str) 
    if str == nil then
        return "Non Défini"
    else
        return str
    end
end
local worldVehicleDistance = false
local nightMarketActive = false
local safezone_create_zone = nil
local PositionCoffreEntreprise = nil
local namerecolteitem = nil
local labelrecolteitem = nil
local nametraitementitem = nil
local labeltraitementitem = nil
local PositionRecolte = nil
local PositionTraitement = nil
local PositionVestiaire = nil
local ChangedValueUsersTable = {}
local itemrightlabel = ""
local savecoords = vector3(0,0,0)
local targetcoords = vector3(0,0,0)

local waitmax1 = 0
local waitmax2 = 0
local waitmax3 = 0

local vitessesprint = 0.00
local superJumpactive = false
local dogtoggle = false
local search = false
local selectedReport = 0
local reportRaison = ""
local iddureport = 0
local reporttakeby = "Personne"
local idUniqueReport = 0
local reportName = ""
nPlayer = {}
local PlayerCount = 0
local vhBoutique = "Non"
local EntityLastCoords = nil
local arraysecu = {
    'Afficher',
    'Cacher'
}
local arrayIndex = 1
local arrayIndexSecu = 1


Postionlist1 = "Aucune"
Postionlist2 = "Aucune"
Postionlist3 = "Aucune"
Postionlist4 = "Aucune"
Postionlist5 = "Aucune"

local isonlineidunique = false
local Meteotype = {
    "Normal",
    "Soleil",
    "Nuageux",
    "Couvert",
    "Pluie",
    "Dégager",
    "Orages",
    "SMOG",
    "Brouillard",
    "Neige",
    "Neige légére",
    "BLIZZARD"
}
local MeteotypeIndex = 1
local MeteotypeIndexSecu = 1

local playerIdUnique = 0

Citizen.CreateThread(function() 
    nTable.VoltreLabo.init = false
    nTable.VoltreLabo.list = {}
end)


RegisterNetEvent('zmain:labs:recieve2', function(labs)
    nTable.VoltreLabo.list = labs
    nTable.VoltreLabo.init = true
end)


Config.TypeMarker = {Index = 1}
Config.HeightMarker = {Index = 1}
Config.RotateMarker = {IndexX = 1, IndexY = 1, IndexZ = 1}
Config.ListColor = {IndexMarker = 1, IndexRect = 1, "Rouge", "Vert", "Bleu", "Opacité"}
Config.CoordsList = {
    Index = 1, 
    "vector3", 
    "vector4", 
    "x, y, z", 
    "{x, y, z}",
    "point (precis)"
}
Config.DrawRectPostion = {X = 0.5, Y = 0.5}
Config.DrawRectWidth = 0.5
Config.DrawRectHeight = 0.5


local drugsitem = {}

local IDBAN = nil
local put = false
local put2 = false
local put3 = false
local string1 = nil
local string2 = nil
local string3 = nil
local select_type = "car";
local INDEXFDP = 1;


local Type = {
    { Name = "Voiture", Value = "car"},
    { Name = "Avion", Value = "aircraft" },
    { Name = "Bateau", Value = "boat" }
}

function getJailList()
    nTable.jailList = {}
    ESX.TriggerServerCallback('Voltre:jailList', function(data) 
        nTable.jailList = data
    end)
end

local handleTerritoryPreviewCrackActive = false
local handleTerritoryPreviewPed = nil

local function handleTerritoryPreviewCrack()
    handleTerritoryPreviewCrackActive = true

    Citizen.CreateThread(function()
        local animDict = "anim@heists@ornate_bank@hack"
        ESX.Streaming.RequestAnimDict(animDict)

        local previewInstructions = SetupInstructionalButtons({
            { key = 172, label = "Avant" },
            { key = 173, label = "Arrière" },
            { key = 174, label = "Gauche" },
            { key = 175, label = "Droite" },
            { key = 314, label = "Monter" },
            { key = 315, label = "Descendre" },
            { key = 14,  label = "Rotation" }
        })

        handleTerritoryPreviewPed = ClonePed(PlayerPedId(), false, false, false)
        while not DoesEntityExist(handleTerritoryPreviewPed) do Citizen.Wait(0) end

        local playerCoords, forward = GetEntityCoords(PlayerPedId()), GetEntityForwardVector(PlayerPedId())
        local pedCoords = (playerCoords + forward * 3.0)

        SetEntityCoords(handleTerritoryPreviewPed, vector3(pedCoords.x, pedCoords.y, pedCoords.z), false, false, false,
            false)
        FreezeEntityPosition(handleTerritoryPreviewPed, true)

        local relativeCoords = GetOffsetFromEntityGivenWorldCoords(PlayerPedId(), pedCoords.x, pedCoords.y, pedCoords.z)
        relativeCoords = vector3(relativeCoords.x, relativeCoords.y, relativeCoords.z)

        local rot = GetEntityRotation(handleTerritoryPreviewPed, 2)
        rot = vector3(rot.x, rot.y, rot.z)

        local scene = nil

        local function setupScene()
            if scene ~= nil then
                ClearPedTasksImmediately(handleTerritoryPreviewPed)
                scene = nil
            end

            local coords = GetEntityCoords(handleTerritoryPreviewPed)

            scene = CreateSynchronizedScene(coords.x, coords.y, coords.z, rot.x, rot.y, rot.z, 2)
            SetSynchronizedSceneLooped(scene, true)
            TaskSynchronizedScene(handleTerritoryPreviewPed, scene, animDict, "hack_loop", 1000.0, -8.0, 4, 0, 0, 0)
        end

        setupScene()

        while handleTerritoryPreviewCrackActive do
            HideHudComponentThisFrame(19)
            HideHudComponentThisFrame(20)

            DrawScaleformMovieFullscreen(previewInstructions, 255, 255, 255, 255, 0)

            playerCoords, forward = GetEntityCoords(PlayerPedId()), GetEntityForwardVector(PlayerPedId())
            pedCoords = GetOffsetFromEntityInWorldCoords(PlayerPedId(), relativeCoords.x, relativeCoords.y,
                relativeCoords.z)

            SetEntityCoords(handleTerritoryPreviewPed, vector3(pedCoords.x, pedCoords.y, pedCoords.z), false, false,
                false, false)

            if IsControlPressed(0, 314) then
                relativeCoords = vector3(relativeCoords.x, relativeCoords.y, relativeCoords.z + 0.01)
            end

            if IsControlPressed(0, 315) then
                relativeCoords = vector3(relativeCoords.x, relativeCoords.y, relativeCoords.z - 0.01)
            end

            if IsControlPressed(0, 172) then
                pedCoords = pedCoords + 0.001 * forward
                relativeCoords = GetOffsetFromEntityGivenWorldCoords(PlayerPedId(), pedCoords.x, pedCoords.y, pedCoords
                    .z)
            end

            if IsControlPressed(0, 173) then
                pedCoords = pedCoords - 0.001 * forward
                relativeCoords = GetOffsetFromEntityGivenWorldCoords(PlayerPedId(), pedCoords.x, pedCoords.y, pedCoords
                    .z)
            end

            if IsControlPressed(0, 174) then
                pedCoords = pedCoords + 0.001 * vector3(-1.0 * forward.y, 1.0 * forward.x, 0.0)
                relativeCoords = GetOffsetFromEntityGivenWorldCoords(PlayerPedId(), pedCoords.x, pedCoords.y, pedCoords
                    .z)
            end

            if IsControlPressed(0, 175) then
                pedCoords = pedCoords + 0.001 * vector3(1.0 * forward.y, -1.0 * forward.x, 0.0)
                relativeCoords = GetOffsetFromEntityGivenWorldCoords(PlayerPedId(), pedCoords.x, pedCoords.y, pedCoords
                    .z)
            end

            if IsControlPressed(0, 14) then
                rot = vector3(rot.x, rot.y, rot.z + 3.0)
            end

            if IsControlPressed(0, 15) then
                rot = vector3(rot.x, rot.y, rot.z - 3.0)
            end

            setupScene()

            Citizen.Wait(0)
        end

        if DoesEntityExist(handleTerritoryPreviewPed) then
            DeletePed(handleTerritoryPreviewPed)
            handleTerritoryPreviewPed = nil
        end
    end)
end


local function getDefaultTerritoryData()
    return {
        name = nil,
        pos = nil,
        maxSells = nil,
        pnj = nil,
        points = {},
        territoryPoints = {},
        minCops = nil,
        maxSellsCops = nil
    }
end


local function getDefaultTerritoryDrugData()
    return {
        name = nil,
        price = nil
    }
end

local function isTerritoryValid(data)
    if data.name == nil then
        return false
    end

    if data.pos == nil then
        return false
    end

    if data.minCops == nil then
        return false
    end

    if data.maxSellsCops == nil then
        return false
    end


    if data.pnj.pos == nil then
        return false
    end

    if data.points == nil then
        return false
    end

    if #data.points < 3 then
        return false
    end

    return true
end

local ShoWpedsAdmin = false
local clonedPed = nil

createPlayerPed = function(playerPed, zoom)
    if not ShoWpedsAdmin then
        local playerModel = GetEntityModel(playerPed)
        clonedPed = CreatePed(26, playerModel, 0.0, 0.0, 0.0, 0.0, false, false)
        ClonePedToTarget(playerPed, clonedPed)
        
        SetEntityCollision(clonedPed, false, false)
        SetEntityInvincible(clonedPed, true)
        SetEntityLocallyVisible(clonedPed)
        NetworkSetEntityInvisibleToNetwork(clonedPed, true)
        SetEntityCanBeDamaged(clonedPed, false)
        SetBlockingOfNonTemporaryEvents(clonedPed, true)
        SetEntityAlpha(clonedPed, 254)

        ESX.Streaming.RequestAnimDict("amb@world_human_hang_out_street@female_arms_crossed@idle_a", function()
            TaskPlayAnim(clonedPed, "amb@world_human_hang_out_street@female_arms_crossed@idle_a", "idle_a", 8.0, -8.0, -1, 49, 0, false, false, false)
        end)

        ShoWpedsAdmin = false

        local positionBuffer = {}
        local bufferSize = 5

        CreateThread(function()
            while ShoWpedsAdmin do
                local world, normal = GetWorldCoordFromScreenCoord(0.35, 0.49)
                local depth = 5
                local target = world + normal * depth
                local camRot = GetGameplayCamRot(2)

                table.insert(positionBuffer, target)
                if #positionBuffer > bufferSize then
                    table.remove(positionBuffer, 1)
                end

                local averagedTarget = vector3(0, 0, 0)
                for _, position in ipairs(positionBuffer) do
                    averagedTarget = averagedTarget + position
                end
                averagedTarget = averagedTarget / #positionBuffer

                SetEntityCoords(clonedPed, averagedTarget.x, averagedTarget.y, averagedTarget.z, false, false, false, true)
                SetEntityHeading(clonedPed, camRot.z + 170.0)
                SetEntityRotation(clonedPed, camRot.x * (-1), 0, camRot.z + 170.0, false, false)

                if not IsEntityPlayingAnim(clonedPed, "amb@world_human_hang_out_street@female_arms_crossed@idle_a", "idle_a", 3) then
                    ESX.Streaming.RequestAnimDict("amb@world_human_hang_out_street@female_arms_crossed@idle_a", function()
                        TaskPlayAnim(clonedPed, "amb@world_human_hang_out_street@female_arms_crossed@idle_a", "idle_a", 8.0, -8.0, -1, 49, 0, false, false, false)
                    end)
                end

                Wait(4)
            end
        end)
    end
end

ClosePedMenuAdmin = function()
    if clonedPed then
        ShoWpedsAdmin = false
        ClearPedTaskPreviewAdmin()
        DeleteEntity(clonedPed)
        clonedPed = nil
    end
end

ClearPedTaskPreviewAdmin = function()
    if clonedPed then
        ClearPedTasksImmediately(clonedPed)
    end
end

local function deletePlayerPed()
    if DoesEntityExist(SelectedPlayerPedPreview) then
        DeleteEntity(SelectedPlayerPedPreview)
    end
    exports["voltre-core"]:ActiveFrontend(false)
    ReplaceHudColourWithRgba(117, 0, 0, 0, 186)
end

local function isSafeZoneValid(data)
    if data.pos == nil then
        return false
    end

    if data.name == nil then
        return false
    end

    if data.points == nil then
        return false
    end

    if #data.points < 3 then
        return false
    end
    
    return true
end

local function isTerritoryShopValid(data)
    if data.name == nil then
        return false
    end

    if data.price == nil then
        return false
    end

    if data.points == nil then
        return false
    end

    if data.type == nil then
        return false
    end

    return true
end

local ShoWpedsAdmin = false
local clonedPed = nil



local isadmin = true
local StaffCount = 0
local group = "user"
local mygroup = "user"
local myidunique = 0

Citizen.CreateThread(function() 
    voltre.fct.waitPlayerLoaded()
    myidunique = ESX.PlayerData.idunique
    TriggerServerEvent("voltre:staff:requestGroupVerif")
end)

--Citizen.CreateThread(function() 
    --while true do
    --    TriggerServerEvent("voltre:staff:requestGroupVerif")
    --    Wait(60*1000)
    --end
--end)

RegisterNetEvent("voltre:staff:recevieRequestGroup", function(data)
    isadmin = data[1]
    mygroup = data[2]
end)

Citizen.CreateThread(function() 
    Wait(1000)
    TriggerServerEvent("voltre:admin:staffinit")
    --TriggerServerEvent("voltre:admin:getAllPlayers")
end)

local HowManyPerPage = 100

--[[RegisterNetEvent("voltre:admin:getAllPlayers")
AddEventHandler("voltre:admin:getAllPlayers", function(result)
    nTable.AllPlayers = result

    --nTable.AllPlayers = {}
    --local index = 1
    --while index < 15000 do
    --    nTable.AllPlayers[index] = {name="Voltre", idunique=index}
    --    index = index + 1
    --end
    
    nTable.NbrPagePlayer = #nTable.AllPlayers / HowManyPerPage
    if nTable.NbrPagePlayer < 1 then
        nTable.PagePlayers[1] = nTable.AllPlayers
        nTable.PageList = {[1]="1"}
    else
        local indexpage = 0
        while indexpage < nTable.NbrPagePlayer do
            local PlayerToPage = {}
            local Marge = indexpage * HowManyPerPage
            local Marge2 = Marge+HowManyPerPage-1
            nTable.PagePlayers[indexpage+1] = {}
            table.insert(nTable.PageList, tostring(indexpage+1))
            for k,v in pairs(nTable.AllPlayers) do
                if k > Marge and k < Marge2 then
                    nTable.PagePlayers[indexpage+1][v.idunique] = {name = v.name, idunique=v.idunique}
                end
            end
            indexpage = indexpage + 1
        end
    end
end)]]

RegisterNetEvent('voltre:admin:allrefresh')
AddEventHandler('voltre:admin:allrefresh', function(data1, data2, staff, data3)
    nPlayer = data1
    nTable.reportList = data2
    nTable.staffList = staff
    nTable.reportCount = 0
    for k,v in pairs(data2) do
        nTable.reportCount = nTable.reportCount + 1
    end
    PlayerCount = 0
    for k,v in pairs(nPlayer) do
        PlayerCount = PlayerCount + 1
    end
    StaffCount = 0
    for k,v in pairs(nTable.staffList) do
        StaffCount = StaffCount + 1
    end
    voltre.DebugPrint("Update Staff Count:", StaffCount)
    nTable.NbrTotalPlayers = data3
end) 

RegisterNetEvent("voltre:admin:staffCountUpdate")
AddEventHandler("voltre:admin:staffCountUpdate", function(count)
    StaffCount = count
end)

RegisterNetEvent('voltre:reports:refreh')
AddEventHandler('voltre:reports:refreh', function(reportList)
    nTable.reportList = reportList
    nTable.reportCount = 0
    for k,v in pairs(reportList) do
        nTable.reportCount = nTable.reportCount + 1
    end
end)

RegisterNetEvent('voltre:player:refreh')
AddEventHandler('voltre:player:refreh', function(player)
    nPlayer = player
    PlayerCount = 0
    for k,v in pairs(nPlayer) do
        PlayerCount = PlayerCount + 1
    end
end)
 
RegisterNetEvent('voltre:admin:addPlayer')
AddEventHandler('voltre:admin:addPlayer', function(idunique, data, staff)
    nPlayer[idunique] = data
    nTable.staffList[idunique] = staff
    PlayerCount = 0
    for k,v in pairs(nPlayer) do
        PlayerCount = PlayerCount + 1
    end
    StaffCount = 0
    for k,v in pairs(nTable.staffList) do
        StaffCount = StaffCount + 1
    end
    voltre.DebugPrint("Update Staff Count:",StaffCount)
end)

RegisterNetEvent('voltre:admin:refreshOnePlayer')
AddEventHandler('voltre:admin:refreshOnePlayer', function(idunique, data, staff)
    if data ~= nil then
        nPlayer[idunique] = data
        PlayerCount = 0
        for k,v in pairs(nPlayer) do
            PlayerCount = PlayerCount + 1
        end
        
        if nTable.SelectedPlayers and nTable.SelectedPlayers.idunique == idunique then
            nTable.SelectedPlayers = data
        end
    end
    if staff ~= nil then
        nTable.staffList[idunique] = staff
        StaffCount = 0
        for k,v in pairs(nTable.staffList) do
            StaffCount = StaffCount + 1
        end
        voltre.DebugPrint("Update Staff Count:",StaffCount)
    end
end)

local GroupIndex = 1
societyLabel = ""
societyName = ""

local objectIndex = 1
local coffreIndex = 1
local objectCategories = { "Mobilier", "Métier" }
local worldVehicle = {}
local lastSortTime = 0
local sortInterval = 500
local sortedVehicles = {}
EventActif = {}
EventTypeIndex = 1
TimeEvent = {}
IndexTimeEvent = 1

local postion = {
    "~b~Patron~s~",
    "~b~Récolte~s~",
    "~b~Traitement~s~",
    "~b~Vente~s~",
    "~b~Vestiaire~s~"
}
local PosIndex = 1

local postion2 = {
    "~b~Custom 1",
    "~b~Custom 2",
    "~b~Custom 3",
    "~b~Patron~s~",
    "~b~Vestiaire~s~",
}

local postion3 = {
    "~b~Bar",
    "~b~Patron~s~",
    "~b~Vestiaire~s~",
}

PostionAleatoire = false
Postionlist = "Aucune"

Citizen.CreateThread(function()
    for i = 1, 30 do
        table.insert(TimeEvent, i)
    end
end)


function UsableItemIsValid(data)
    if data.name == nil then
        return false
    end 
    if data.label == nil then
        return false
    end 
    if data.weight == nil then
        return false
    end 
    if data.usable then
        if data.type == nil then
            return false
        end 
        if data.number == nil then
            return false
        end 
    end
    return true
end

-- ============================================================
-- Helper : qualité Métabolisme pour les crafts restaurants
-- ============================================================
RestaurantCraftMetaQualities = { "junk", "meal", "gourmet", "drink", "soda", "alcohol" }
RestaurantCraftMetaQualityLabels = {
    junk    = "Junk Food (supérette)",
    meal    = "Plat équilibré (restaurant)",
    gourmet = "Gastronomie (haut de gamme)",
    drink   = "Boisson (eau / jus)",
    soda    = "Soda",
    alcohol = "Alcool",
}

function GetDefaultCraftMetabolism()
    return { quality = "meal" }
end

function EnsureCraftMetabolism()
    if nTable.CreateRestaurantCraftsMetabolism == nil then
        nTable.CreateRestaurantCraftsMetabolism = GetDefaultCraftMetabolism()
    end
    if nTable.CreateRestaurantCraftsMetabolismCatIdx == nil then
        nTable.CreateRestaurantCraftsMetabolismCatIdx = 2 -- "meal"
        for i, q in ipairs(RestaurantCraftMetaQualities) do
            if q == (nTable.CreateRestaurantCraftsMetabolism.quality or "meal") then
                nTable.CreateRestaurantCraftsMetabolismCatIdx = i
                break
            end
        end
    end
end

function RenderRestaurantCraftMetabolism()
    EnsureCraftMetabolism()
    local m = nTable.CreateRestaurantCraftsMetabolism
    RageUI.Separator("Qualité nutritionnelle")
    local display = {}
    for _, q in ipairs(RestaurantCraftMetaQualities) do
        table.insert(display, RestaurantCraftMetaQualityLabels[q])
    end
    RageUI.List("Qualité", display, nTable.CreateRestaurantCraftsMetabolismCatIdx,
        "Détermine l'impact sur la forme du joueur.", {}, true, {
        onListChange = function(Index)
            nTable.CreateRestaurantCraftsMetabolismCatIdx = Index
            m.quality = RestaurantCraftMetaQualities[Index]
        end,
    })
    RageUI.Line()
end

function ResetCraftMetabolism()
    nTable.CreateRestaurantCraftsMetabolism = GetDefaultCraftMetabolism()
    nTable.CreateRestaurantCraftsMetabolismCatIdx = 2
end

RegisterNetEvent("AdminMenu:playerAsBeenSearch")
AddEventHandler("AdminMenu:playerAsBeenSearch", function(ID)
    nTable.searchPlayerId = ID
    nTable.searchId = true
end)

local joueurenvie = ""
RegisterNetEvent("AdminMenu:playerAsBeenSearchIdUnique")
AddEventHandler("AdminMenu:playerAsBeenSearchIdUnique", function(identifier, job, job2, group, isdead, loadout, account_info, accounts, v0ltre)
    if identifier ~= nil then
        
        nTable.selectIdUnique = v0ltre.idunique

        nTable.playerAsBeenSearchIdUnique = identifier
        nTable.searchiduGroup = group
        if nTable.searchiduGroup == "fondateur" then
            nTable.fonda = true
        else
            nTable.fonda = false
        end
        nTable.name = account_info.name or 'Inconnu'
        nTable.searchiduJob = job or "Unemployed"
        nTable.searchidujob2 = job2 or "Unemployed"
        nTable.estmort = isdead
        nTable.loadoutIDU = loadout
        nTable.hasFoundPlayerByUID = true
        local foundcash = false
        local foundbank = false
        local foundblack = false
        for k,v in pairs(accounts) do
            if v.name == "cash" then
                nTable.cash = v.money
            elseif v.name == "dirtycash" then
                nTable.black = v.money
            elseif v.name == "bank" then
                nTable.bank = v.money
            end 
        end
        if not foundblack then
            nTable.dirtycash = "Inconnu"
        end
        if not foundcash then
            nTable.cash = "Inconnu"
        end
        if not foundbank then
            nTable.bank = "Inconnu"
        end
        if isdead then
            joueurenvie = ESX.Config("serverColor").."Oui"
        else
            joueurenvie = ESX.Config("serverColor").."Non"
        end
    else
        ESX.ShowNotification("Cette ID Unique n'existe pas")
    end
end)

RegisterNetEvent("voltre:staff:recevieSearchIdUniqueInfo")
AddEventHandler("voltre:staff:recevieSearchIdUniqueInfo", function(idunique, uiddata)
    if idunique and uiddata and nTable.selectIdUnique == idunique then
        nTable.selectIdUnique = uiddata.idunique
        nTable.playerAsBeenSearchIdUnique = uiddata.identifier
        if uiddata.group == "fondateur" then
            uiddata.fonda = true
        else
            uiddata.fonda = false
        end
        if uiddata.isdead then
            uiddata.joueurEnVie = "Non"
        else
            uiddata.joueurEnVie = "Oui"
        end
        voltre.DebugPrint("foundPlayerByUID", uiddata)
        if uiddata.job == nil then uiddata.job = "unemployed" end
        if uiddata.job2 == nil then uiddata.job2 = "unemployed2" end
        if type(uiddata.job) == "table" then
            uiddata.job = uiddata.job.name
        end
        if type(uiddata.job2) == "table" then
            uiddata.job2 = uiddata.job2.name
        end
        nTable.name = uiddata.name or "Inconnu" -- joueur hors-ligne : absent de nPlayer
        nTable.playerByIdU = uiddata
        nTable.hasFoundPlayerByUID = true
    else
        ESX.ShowNotification("Cette ID Unique n'existe pas")
    end
end)

RegisterNetEvent("AdminMenu:asBenFindPlate")
AddEventHandler("AdminMenu:asBenFindPlate", function(owner,plate,label,vh,boutique, four)
    if owner ~= nil then
        nTable.searchVhOwner = owner
        nTable.searchVhPlate2 = plate
        nTable.searchVhLabel = label or GetLabelText(GetDisplayNameFromVehicleModel(vh.model))
        nTable.searchVhVehicle = vh
        nTable.searchVhFouriere = four
        nTable.searchVhBoutique = boutique
        nTable.searchFindVhPlate = true
    else
        --ESX.ShowNotification("Cette plaque n'existe pas")
    end
end)


RegisterNetEvent("AdminMenu:playerAsNotSearchIdUnique")
AddEventHandler("AdminMenu:playerAsNotSearchIdUnique", function()
    nTable.hasFoundPlayerByUID = false
end)

RegisterNetEvent("AdminMenu:newReportNotif")
AddEventHandler("AdminMenu:newReportNotif", function(type, nomdumec, raisondumec)
    if isadmin and nTable.streamer == false then
        if nTable.notifreport then
            ESX.ShowNotification('~r~[Report]~s~ Un nouveau report à été effectué !')
        end
        if nTable.songreport then
            local soundId = GetSoundId();
            PlaySound(soundId, '5_SEC_WARNING', 'HUD_MINI_GAME_SOUNDSET');
            Wait(3000)
            StopSound(soundId);
            ReleaseSoundId(soundId);
        end
    end
end)

RegisterNetEvent("AdminMenu:staff:playSound")
AddEventHandler("AdminMenu:staff:playSound", function(type, nomdumec, raisondumec)
    if isadmin and nTable.streamer == false then
        if nTable.songreport then
            local soundId = GetSoundId(); 
            PlaySound(soundId, 'Event_Start_Text', 'GTAO_FM_Events_Soundset');
            Wait(3000)
            StopSound(soundId);
            ReleaseSoundId(soundId);
        end
    end
end)

RegisterNetEvent("AdminMenu:playSound")
AddEventHandler("AdminMenu:playSound", function()
    local soundId = GetSoundId();
    PlaySound(soundId, '5_SEC_WARNING', 'HUD_MINI_GAME_SOUNDSET');
    Wait(3000)
    StopSound(soundId);
    ReleaseSoundId(soundId);
end)

RegisterNetEvent("AdminMenu:reciviestaffrole")
AddEventHandler("AdminMenu:reciviestaffrole", function()
    ESX.TriggerServerCallback('AdminMenu:getGroupForNotif', function(group)
        if group ~= 'user' then
            ESX.ShowNotification("Vous avez reçu des persmissions staff !")
            isadmin = true
        else
            isadmin = false
        end
    end)
end)

function TeleportBlips()
    local entity = PlayerPedId()
    if IsPedInAnyVehicle(entity, false) then
        entity = GetVehiclePedIsUsing(entity)
    end
    local success = false
    local blipFound = false
    local blipIterator = GetBlipInfoIdIterator()
    local blip = GetFirstBlipInfoId(8)
    while DoesBlipExist(blip) do
        if GetBlipInfoIdType(blip) == 4 then
            cx, cy, cz = table.unpack(Citizen.InvokeNative(0xFA7C7F0AADF25D09, blip, Citizen.ReturnResultAnyway(), Citizen.ResultAsVector()))
            blipFound = true
            break
        end
        blip = GetNextBlipInfoId(blipIterator)
        Wait(0)
    end
    if blipFound then
        local groundFound = false
        local yaw = GetEntityHeading(entity)
        for i = 0, 1000, 1 do
            SetEntityCoordsNoOffset(entity, cx, cy, ToFloat(i), false, false, false)
            SetEntityRotation(entity, 0, 0, 0, 0, 0)
            SetEntityHeading(entity, yaw)
            Wait(0)
            if GetGroundZFor_3dCoord(cx, cy, ToFloat(i), cz, false) then
                cz = ToFloat(i)
                groundFound = true
                break
            end
        end
        if not groundFound then
            cz = -300.0
        end
        success = true
    else
        ESX.ShowNotification("~r~Aucun point sur la carte")
    end
    if success then
        ESX.ShowNotification("~g~Vous avez été téléporter sur le marker avec succès")
        SetEntityCoordsNoOffset(entity, cx, cy, cz, false, false, true)
        if IsPedSittingInAnyVehicle(PlayerPedId()) then
            if GetPedInVehicleSeat(GetVehiclePedIsUsing(PlayerPedId()), -1) == PlayerPedId() then
                SetVehicleOnGroundProperly(GetVehiclePedIsUsing(PlayerPedId()))
            end
        end
    end
end

function CreateCamProps()
    camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", 1)
    SetCamCoord(camera, -1267.07, -3025.49, -48.49)
    SetCamFov(camera, 45.0)
    AttachCamToEntity(SpawnProps, PlayerPedId())
    RenderScriptCams(1, 1, 1000, 1, 1)
end

function TeleportIPLProps()
    GetOldEntityCoord = GetEntityCoords(PlayerPedId())
    DoScreenFadeOut(1000)
    Wait(1000)
    SetEntityCoords(PlayerPedId(), -1267.07, -3025.49, -48.49)
    TriggerServerEvent("cxDevTool:setPlayerToBucket")
    SetEntityVisible(PlayerPedId(), false)
    Wait(500)
    DoScreenFadeIn(1000)
    CreateCamProps()
end

function ReturnOldPosition()
    DoScreenFadeOut(1000)
    RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(camera, false)
    DeleteEntity(SpawnProps)
    Wait(1000)
    SetEntityCoords(PlayerPedId(), GetOldEntityCoord)
    TriggerServerEvent("cxDevTool:setPlayerToNormalBucket")
    SetEntityVisible(PlayerPedId(), true)
    Wait(500)
    DoScreenFadeIn(1000)
end

function ServiceStaff(bool)
    if bool then
        nTable.staffMode = true
        Citizen.CreateThread(function ()
            while nTable.staffMode do
                if not StaffHasPerm("CHANGE_TENU") then
                    nTable.staffTenu = true
                    AdminMenu:tenueStaff(true, ESX.PlayerData.group)
                end
                Wait(2000)
            end
        end)
        if Config.Admin.AutoClothes then
            if (StaffHasPerm("CHANGE_TENU")) then
            else
                nTable.staffTenu = true
                AdminMenu:tenueStaff(true, ESX.PlayerData.group)
            end
        else
            nTable.staffTenu = true
            AdminMenu:tenueStaff(true, ESX.PlayerData.group)
        end
        TriggerServerEvent("AdminMenu:updatestaffactif", true)
        toggleShowReport(nTable.TypeInfo)
    else
        AdminMenu:tenueStaff(false, group)

        godMod(false)
        AdminMenu:setCoords(false)
        showNames(false)
        SetEntityVisible(PlayerPedId(), true)
        nTable.staffMode = false
        nTable.staffTenu = false
        nTable.superjump = false
        nTable.supersprint = false
        nTable.objets = false
        nTable.invincible = false
        nTable.delgun = false
        nTable.spawncarr = false
        nTable.spectate = false
        nTable.godMode = false
        nTable.gamerTag = false
        nTable.gamerTagAdvanced = false
        nTable.invisible = false
        nTable.blipActive = false
        if nTable.noclip then
            ToggleNoClipMode()
            nTable.noclip = false
        end
        nTable.setCoord = false

        if Config.HudOnServiceStaff then
            nTable.adminHud = false 
        end
        if nTable.adminHud then
            toggleShowReport(nTable.TypeInfo)
        end
        if Config.PedOnServiceStaff then 
            nTable.isPeds = false
        end
        TriggerServerEvent("AdminMenu:updatestaffactif", false)
    end
end

local open = false
local RColor, GColor, BColor, Opacity = 60, 66, 207, 155
local RectRcolor, RectGcolor, RectBcolor, RectOpacity = 0, 0, 0, 160
local RotateX, RotateY, RotateZ = 0.0, 0.0, 0.0
CamFov = 45.0

local model = "" 
local freeze = false

local function getDefaultTerritoryShopData()
    return {
        name = nil,
        price = nil,
        points = nil,
        type = nil,
        territories = {}
    }
end

local GangsList = {}
local SelectedGang = {}
local NewCoffrePosition = nil
local NewFabricationPosition = nil
local PositionChanged = false
local KitArmeGang = false
local NbrPointGang = 0
local NbrPointGangSave = 0
local KitArmeFabGang = false
local PositionChangedCoffre = false
local FinishKitArmeValue = false
local FinishKitArmeFabValue = false
local KitArme = false
local StarterPack = false
local KitArmeFab = false
local Point = 0
local namegang = 'Aucun'
local labelgang = 'Aucun'
local posCoffre = 'Aucune'
local createTerritoryData = getDefaultTerritoryData()
local createTerritoryData = getDefaultTerritoryData()
local currentTerritory = nil
local currentTerritoryDeleteIndex = 1
local territoryConfigZone = nil
local territoryConfigZoneArea = nil
local territoryConfigZoneAttack = nil
local searchTerritory = nil
local createTerritoryShop = getDefaultTerritoryShopData()
local currentTerritoryShop = nil
local currentTerritoryShopDeleteIndex = 1
local createTerritoryDrug = getDefaultTerritoryDrugData()
local currentTerritoryDrug = nil
local currentTerritoryDrugDeleteIndex = 1
local garage_creating = {
    name = nil,
    position = nil,
    spawnPoints = nil,
    deletePoint = nil,
    blip = false,
    type = "car",
}

RegisterNetEvent('voltre:SendGangListToClient', function(gangs)
    GangsList = gangs or {}
end)

Citizen.CreateThread(function()
    Wait(2000)
    TriggerServerEvent('voltre:initGangs')
end)

local function CreatedSubMenu()
end

MenuAdmin = LPH_NO_VIRTUALIZE(function(PlayerRank, group)
    if exports["voltre-core"]:playerIsDead() then
        return
    end

    local AdminMainMenu = RageUI.CreateMenu("", "Menu administration")
    
    local sub_Players = RageUI.CreateSubMenu(AdminMainMenu, "", "Gestion joueurs")
    local sub_Player = RageUI.CreateSubMenu(sub_Players, "", "Gestion du joueur", 13)
    local sub_Player_InfoRP = RageUI.CreateSubMenu(sub_Player, "", "Information")
    local sub_Player_InfoHRP = RageUI.CreateSubMenu(sub_Player, "", "Information")
    local sub_Player_Give_Items = RageUI.CreateSubMenu(sub_Player, "", "Donner un item")
    local sub_Player_Inventory = RageUI.CreateSubMenu(sub_Player, "", "Inventaire du joueur")
    local sub_Player_Instance = RageUI.CreateSubMenu(sub_Player, "", "Inventaire du joueur")
    local sub_Player_Garage = RageUI.CreateSubMenu(sub_Player, "", "Garage du joueur")
    local sub_Player_History_Sanctions = RageUI.CreateSubMenu(sub_Player, "", 'Actions Disponibles')
    local sub_Player_Give_Weapons = RageUI.CreateSubMenu(sub_Player, "", "Liste des rangs")
    local sub_Player_SetJob = RageUI.CreateSubMenu(sub_Player, "", 'Actions Disponibles')
    local sub_Player_SetJob_Grades = RageUI.CreateSubMenu(sub_Player_SetJob, "", "Liste des grades")

    local sub_Players_ByUID = RageUI.CreateSubMenu(AdminMainMenu, "", "Option ID UNIQUE")
    local sub_Player_ByIdUnique = RageUI.CreateSubMenu(sub_Players_ByUID, "", "Option ID UNIQUE")
    local sub_Player_ByIdUnique_give_items = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", "Donner un item")
    local sub_Player_ByIdUnique_give_weapons = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", "Donner un item")
    local sub_Player_ByIdUnique_garage = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", "Donner un item")
    local sub_Player_ByIdUnique_inventory = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", 'Actions Disponibles')
    local sub_Player_ByIdUnique_inventory_weapons = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", "ARME ID UNIQUE")
    local sub_Player_ByIdUnique_inventory_weapons_select = RageUI.CreateSubMenu(sub_Player_ByIdUnique_inventory_weapons, "", "OPTION ARME ID UNIQUE")
    local sub_Player_ByIdUnique_jailinfo = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", "Actions disponible")
    local sub_Player_ByIdUnique_InfoHRP = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", 'Actions Disponibles')
    local sub_Player_ByIdUnique_InfoRP = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", 'Actions Disponibles')
    local sub_Player_ByIdUnique_history_sanctions = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", 'Actions Disponibles')
    local sub_Player_ByIdUnique_history_connection = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", 'Actions Disponibles')
    local sub_Player_ByIdUnique_boutique = RageUI.CreateSubMenu(sub_Player_ByIdUnique, "", "Historique boutique")
    local sub_Player_ByIdUnique_boutique_packs = RageUI.CreateSubMenu(sub_Player_ByIdUnique_boutique, "", "Gestion Packs Boutique")


    local cachedInvData = {} -- { [idunique] = { inventory = ..., loadout = ... } }

    local sub_Settings_Vehicle = RageUI.CreateSubMenu(AdminMainMenu, "", "Option Véhicules")
    local sub_Settings_Personal = RageUI.CreateSubMenu(AdminMainMenu, "", "Option Personnel")
    local sub_Settings_Other = RageUI.CreateSubMenu(AdminMainMenu, "", "Option Supplémentaire")
    local sub_Settings_Other_Peds = RageUI.CreateSubMenu(sub_Settings_Other, "", "Liste des peds")
    local sub_Settings_Other_TP = RageUI.CreateSubMenu(sub_Settings_Other, "", "Option de téléportation")
    local sub_Settings_Other_GiveVehicle = RageUI.CreateSubMenu(sub_Settings_Other, "", "Option staff")
    local sub_Settings_Other_CreateItem = RageUI.CreateSubMenu(sub_Settings_Other, '', 'Actions Disponibles')

    local sub_Settings_Other_AdvancedWipe = RageUI.CreateSubMenu(sub_Settings_Other, '', 'Actions Disponibles')
    local sub_Settings_Other_AdvancedWipe_sub_1 = RageUI.CreateSubMenu(sub_Settings_Other_AdvancedWipe, '', 'Actions Disponibles')
    local sub_Settings_Other_AdvancedWipe_sub_11 = RageUI.CreateSubMenu(sub_Settings_Other_AdvancedWipe_sub_1, '', 'Actions Disponibles')
    sub_Settings_Other_AdvancedWipe_sub_11.Closed = function()
        nTable.FiltreWeapon = nil
    end
    local sub_Settings_Other_AdvancedWipe_sub_12 = RageUI.CreateSubMenu(sub_Settings_Other_AdvancedWipe_sub_1, '', 'Actions Disponibles')
    sub_Settings_Other_AdvancedWipe_sub_12.Closed = function()
        nTable.FiltreWeapon = nil
    end
    local sub_Settings_Other_AdvancedWipe_sub_2 = RageUI.CreateSubMenu(sub_Settings_Other_AdvancedWipe, '', 'Actions Disponibles')
    local sub_Settings_Other_AdvancedWipe_sub_21 = RageUI.CreateSubMenu(sub_Settings_Other_AdvancedWipe_sub_2, '', 'Actions Disponibles')
    sub_Settings_Other_AdvancedWipe_sub_21.Closed = function()
        nTable.FiltreItem = nil
    end
    local sub_Settings_Other_AdvancedWipe_sub_22 = RageUI.CreateSubMenu(sub_Settings_Other_AdvancedWipe_sub_2, '', 'Actions Disponibles')
    sub_Settings_Other_AdvancedWipe_sub_22.Closed = function()
        nTable.FiltreItem = nil
    end

    local sub_DevTools = RageUI.CreateSubMenu(sub_Settings_Other, "", "Outils de développement")
    local sub_DevTools_Coords = RageUI.CreateSubMenu(sub_DevTools, "", "Coordonées")
    local sub_DevTools_Markers = RageUI.CreateSubMenu(sub_DevTools, "", "Draw Marker")
    local sub_DevTools_DrawRect = RageUI.CreateSubMenu(sub_DevTools, "", "Draw Rect")
    sub_DevTools_DrawRect.EnableMouse = true
    local sub_DevTools_Props = RageUI.CreateSubMenu(sub_DevTools, "", 'Actions Disponibles')
    local sub_DevTools_Props_List = RageUI.CreateSubMenu(sub_DevTools_Props, "", 'Actions Disponibles')
    sub_DevTools_Props_List.Closed = function()  
        ReturnOldPosition()
    end 
    local sub_DevTools_Props_Spawn = RageUI.CreateSubMenu(sub_DevTools_Props, "", 'Actions Disponibles')
    local sub_DevTools_Cutscenes = RageUI.CreateSubMenu(sub_DevTools, "", 'Actions Disponibles')
    local sub_DevTools_JsonConfigs = RageUI.CreateSubMenu(sub_DevTools, "", 'Actions Disponibles')
    local sub_DevTools_JsonConfigs_Config = RageUI.CreateSubMenu(sub_DevTools_JsonConfigs, "", 'Actions Disponibles')
    local sub_DevTools_JsonConfigs_Config_View = RageUI.CreateSubMenu(sub_DevTools_JsonConfigs_Config, "", 'Actions Disponibles')
    sub_DevTools_JsonConfigs_Config_View.Closed = function()
        Selected = nil
    end

    local sub_Reports = RageUI.CreateSubMenu(AdminMainMenu, "", "Gestion Reports")
    local sub_Report = RageUI.CreateSubMenu(sub_Reports, "", "Option du report")
    local sub_Report_PlayerOptions = RageUI.CreateSubMenu(sub_Report, "", "Option du avancées")
    local sub_Report_All_PlayerOptions = RageUI.CreateSubMenu(sub_Report_PlayerOptions, "", "Option Avancés Report")
    local sub_Report_All_PlayerOptions_TP = RageUI.CreateSubMenu(sub_Report_All_PlayerOptions, "", "Option de téléportation")
    local sub_Report_All_PlayerOptions_Ranks = RageUI.CreateSubMenu(sub_Report_All_PlayerOptions, "", "Liste des rangs")
    local sub_Report_All_PlayerOptions_Sanctions =  RageUI.CreateSubMenu(sub_Report_All_PlayerOptions, "", "Liste des sanctions")
    local sub_Report_All_PlayerOptions_Sanctions_Ban = RageUI.CreateSubMenu(sub_Report_All_PlayerOptions_Sanctions, "", "Bannissement")
    local sub_Report_All_PlayerOptions_Sanctions_Jail = RageUI.CreateSubMenu(sub_Report_All_PlayerOptions_Sanctions, "", "Jail")
    local sub_Report_All_PlayerOptions_Sanctions_History = RageUI.CreateSubMenu(sub_Report_All_PlayerOptions_Sanctions, "", 'Actions Disponibles')

    local sub_Server = RageUI.CreateSubMenu(AdminMainMenu, "", "Gestion Serveur")
    local sub_Server_PlayersInFarming = RageUI.CreateSubMenu(sub_Server, "", "Configuration Serveur")
    local sub_Server_Streamers = RageUI.CreateSubMenu(sub_Server, "", "Configuration Serveur")

    local sub_Server_Weather = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')

    local sub_Server_Elevators = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_Elevators_Create = RageUI.CreateSubMenu(sub_Server_Elevators, "", 'Actions Disponibles')
    local sub_Server_Elevators_Create_Points = RageUI.CreateSubMenu(sub_Server_Elevators_Create, "", 'Actions Disponibles')

    local sub_Server_Robbery = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_Robbery_Brinks_Pendings = RageUI.CreateSubMenu(sub_Server_Robbery, "", 'Actions Disponibles')
    local sub_Server_Robbery_Brinks_List = RageUI.CreateSubMenu(sub_Server_Robbery, "", 'Actions Disponibles')
    local sub_Server_Robbery_Fleecas = RageUI.CreateSubMenu(sub_Server_Robbery, "", 'Actions Disponibles')
    local sub_Server_Robbery_Fleeca_Create = RageUI.CreateSubMenu(sub_Server_Robbery, "", 'Actions Disponibles')

    local sub_Server_Companies = RageUI.CreateSubMenu(sub_Server, "", "Actions disponible")
    local sub_Server_Companies_Selected = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    local sub_Server_Companies_Selected_Members = RageUI.CreateSubMenu(sub_Server_Companies_Selected, "", "Actions disponible")
    local sub_Server_Companies_Selected_SetJob = RageUI.CreateSubMenu(sub_Server_Companies_Selected, "", "Actions disponible")
    local sub_Server_Companies_Selected_Garage = RageUI.CreateSubMenu(sub_Server_Companies_Selected, "", "Actions disponible")
    local sub_Server_Companies_Selected_Crafts = RageUI.CreateSubMenu(sub_Server_Companies_Selected, "", "Actions disponible")
    local sub_Server_Companies_Selected_Crafts_Create = RageUI.CreateSubMenu(sub_Server_Companies_Selected_Crafts, "", "Actions disponible")
    local sub_Server_Companies_Selected_Restaurant_Brand = RageUI.CreateSubMenu(sub_Server_Companies_Selected, "", "Branding du restaurant")
    local sub_Server_Companies_Selected_Restaurant_OrderPoints = RageUI.CreateSubMenu(sub_Server_Companies_Selected, "", "Bornes de commande")

    local sub_Server_Companies_Create_Farm = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    local sub_Server_Companies_Create_Bar = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    local sub_Server_Companies_Create_Restaurant = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    local sub_Server_Companies_Create_Restaurant_Crafts = RageUI.CreateSubMenu(sub_Server_Companies_Create_Restaurant, "", "Actions disponible")
    local sub_Server_Companies_Create_Restaurant_Crafts_Create = RageUI.CreateSubMenu(sub_Server_Companies_Create_Restaurant_Crafts, "", "Actions disponible")
    local sub_Server_Companies_Create_Mecano = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    local sub_Server_Companies_Create_Police = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    local sub_Server_Companies_Create_Ambulance = RageUI.CreateSubMenu(sub_Server_Companies, "", "Actions disponible")
    
    local sub_Server_Jobs = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_Props = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_Props_Selected = RageUI.CreateSubMenu(sub_Server_Props, "", 'Actions Disponibles')

    local sub_Server_World_Vehicles = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_World_Vehicles_Create = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    sub_Server_World_Vehicles_Create.disableKeys = {
        [241] = true,
        [242] = true
    }

    local sub_Server_PlayersATA = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')

    local sub_Server_Boutique = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_Boutique_UniqueVehicles = RageUI.CreateSubMenu(sub_Server_Boutique, "", 'Actions Disponibles')
    local sub_Server_Boutique_UniqueVehicles_Create = RageUI.CreateSubMenu(sub_Server_Boutique_UniqueVehicles, "", 'Actions Disponibles')
    local sub_Server_Boutique_UniqueVehicles_Edit = RageUI.CreateSubMenu(sub_Server_Boutique_UniqueVehicles, "", 'Actions Disponibles')
    
    local sub_Server_Properties = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local sub_Server_Properties_PlayersIn = RageUI.CreateSubMenu(sub_Server_Properties, "", 'Actions Disponibles')


    local sub_Server_GunFightZones = RageUI.CreateSubMenu(sub_Server, '', 'Actions Disponibles')
    local sub_Server_GunFightZones_Create = RageUI.CreateSubMenu(sub_Server_GunFightZones, '', 'Actions Disponibles')
    local sub_Server_GunFightZones_List = RageUI.CreateSubMenu(sub_Server_GunFightZones, '', 'Actions Disponibles')
    local sub_Server_GunFightZones_List_Select = RageUI.CreateSubMenu(sub_Server_GunFightZones_List, '', 'Actions Disponibles')
    
    local sub_Server_Territories = RageUI.CreateSubMenu(sub_Server, '', 'Actions Disponibles')
    local sub_Server_Territories_create = RageUI.CreateSubMenu(sub_Server_Territories, '', 'Actions Disponibles')
    sub_Server_Territories_create.Closed = function()
        if territoryConfigZone ~= nil then
            territoryConfigZone:destroy()
            territoryConfigZone = nil
        end

        if territoryConfigZoneArea ~= nil then
            territoryConfigZoneArea:destroy()
            territoryConfigZoneArea = nil
        end

        if handleTerritoryPreviewCrackActive then
            handleTerritoryPreviewCrackActive = false
        end

        createTerritoryData = getDefaultTerritoryData()
    end
    local sub_Server_Territories_edit = RageUI.CreateSubMenu(sub_Server_Territories, '', 'Actions Disponibles')
    sub_Server_Territories_edit.Closed = function()
        if territoryConfigZone ~= nil then
            territoryConfigZone:destroy()
            territoryConfigZone = nil
        end

        if handleTerritoryPreviewCrackActive then
            handleTerritoryPreviewCrackActive = false
        end

        currentTerritory = nil
    end
    local sub_Server_Territories_shop = RageUI.CreateSubMenu(sub_Server_Territories, '', 'Actions Disponibles')
    local sub_Server_Territories_shop_add_weapon = RageUI.CreateSubMenu(sub_Server_Territories_shop, '', 'Actions Disponibles')
    local sub_Server_Territories_shop_add_weapon_list = RageUI.CreateSubMenu(sub_Server_Territories_shop_add_weapon, '', 'Actions Disponibles')
    local sub_Server_Territories_shop_add_item = RageUI.CreateSubMenu(sub_Server_Territories_shop, '', 'Actions Disponibles')
    local sub_Server_Territories_shop_add_item_list = RageUI.CreateSubMenu(sub_Server_Territories_shop_add_item, '', 'Actions Disponibles')

    local sub_Server_Drugs = RageUI.CreateSubMenu(sub_Server, '', 'Actions Disponibles')
    local sub_Server_Drugs_create = RageUI.CreateSubMenu(sub_Server_Drugs, '', 'Actions Disponibles')

    local sub_Server_Drugs_list = RageUI.CreateSubMenu(sub_Server_Drugs, '', 'Actions Disponibles')
    local sub_Server_Drugs_list_edit = RageUI.CreateSubMenu(sub_Server_Drugs_list, '', 'Actions Disponibles')
    local sub_Server_Drugs_list_edit_pos = RageUI.CreateSubMenu(sub_Server_Drugs_list_edit, '', 'Actions Disponibles')
    local sub_Server_Drugs_sell = RageUI.CreateSubMenu(sub_Server_Drugs, '', 'Actions Disponibles')

    local sub_Server_Garages = RageUI.CreateSubMenu(sub_Server, '', 'Actions Disponibles')
    local sub_Server_Garages_create = RageUI.CreateSubMenu(sub_Server_Garages, '', 'Actions Disponibles')
    local sub_Server_Garages_edit = RageUI.CreateSubMenu(sub_Server_Garages, '', 'Actions Disponibles')
    local sub_Server_Garages_edit_select = RageUI.CreateSubMenu(sub_Server_Garages_edit, '', 'Actions Disponibles')
    local sub_Server_Garages_delete = RageUI.CreateSubMenu(sub_Server_Garages, '', 'Actions Disponibles')

    local sub_Server_Safezones = RageUI.CreateSubMenu(sub_Server, '', 'Actions Disponibles')
    local sub_Server_Safezones_edit = RageUI.CreateSubMenu(sub_Server_Safezones, '', 'Actions Disponibles')
    local sub_Server_Safezones_create = RageUI.CreateSubMenu(sub_Server_Safezones, '', 'Actions Disponibles')
    sub_Server_Safezones_edit.Closed = function()
        if tempZoneSafeSelect ~= nil then
            tempZoneSafeSelect:destroy()
            tempZoneSafeSelect = nil
        end
    end

    local sub_Server_OwnedVehicles = RageUI.CreateSubMenu(sub_Server, "", "Gestion Owned Véhicule")
    local sub_Server_OwnedVehicles_edit = RageUI.CreateSubMenu(sub_Server_OwnedVehicles, "", "Gestion Owned Véhicule")

    local sub_Server_Laboratories = RageUI.CreateSubMenu(sub_Server, "", "Gestion Laboratoire")
    local sub_Server_Laboratories_create = RageUI.CreateSubMenu(sub_Server_Laboratories, "", "Gestion Laboratoire")
    local sub_Server_Laboratories_list = RageUI.CreateSubMenu(sub_Server_Laboratories, "", "Gestion Laboratoire")
    local sub_Server_Laboratories_list_edit = RageUI.CreateSubMenu(sub_Server_Laboratories_list, "", "Gestion Laboratoire")

    local sub_Server_Announce = RageUI.CreateSubMenu(sub_Server, "", "Annonce")
    local sub_Server_Videos = RageUI.CreateSubMenu(sub_Server, "", "Annonce")

    local sub_Server_Staffs = RageUI.CreateSubMenu(sub_Server, "", "Gestion Staffs")
    local sub_Server_Staffs_Select = RageUI.CreateSubMenu(sub_Server_Staffs, "", "Option staff")
    local sub_Server_Staffs_Select_Reviews = RageUI.CreateSubMenu(sub_Server_Staffs_Select, "", "Option staff")
    local sub_Server_Staffs_Reports = RageUI.CreateSubMenu(sub_Server_Staffs, '', 'Actions Disponibles')

    local sub_Event = RageUI.CreateSubMenu(AdminMainMenu, "", "Gestion Event")
    local sub_Event_Create_Brinks = RageUI.CreateSubMenu(sub_Event, "", "Créer un Event Brinks")
    local sub_Event_Create_Track = RageUI.CreateSubMenu(sub_Event, "", "Créer un Event Brinks")
    local sub_Event_Create_Track_Reward = RageUI.CreateSubMenu(sub_Event_Create_Track, "", "Créer un Event Brinks")
    local sub_Event_Tracks = RageUI.CreateSubMenu(sub_Event, "", "Créer un Event Brinks")
    local sub_Event_Tracks_Edit = RageUI.CreateSubMenu(sub_Event_Tracks, "", "Créer un Event Brinks")
    sub_Event_Create_Track.Closed = function()
        if zonetrack ~= nil then
            zonetrack:destroy()
            zonetrack = nil
        end
    end

    local sub_Server_Factions = RageUI.CreateSubMenu(sub_Server,'', 'Actions Disponible')
    local sub_Server_Factions_Create = RageUI.CreateSubMenu(sub_Server_Factions, '', 'Actions Disponible')
    local sub_Server_Factions_List = RageUI.CreateSubMenu(sub_Server_Factions, '', 'Actions Disponible')
    local sub_Server_Factions_List_Select = RageUI.CreateSubMenu(sub_Server_Factions_List, '', 'Actions Disponible')
    sub_Server_Factions_List_Select.Closed = function()
        if TempZoneCreateForEditGang ~= nil then
            TempZoneCreateForEditGang:destroy()
        end
    end
    local sub_Server_Factions_List_Select_Members = RageUI.CreateSubMenu(sub_Server_Factions_List_Select, '', 'Actions Disponible')
    local sub_Server_Factions_List_Select_Garage = RageUI.CreateSubMenu(sub_Server_Factions_List_Select, '', 'Actions Disponible')
    local sub_Server_Factions_List_Select_Tablet = RageUI.CreateSubMenu(sub_Server_Factions_List_Select, '', 'Gestion Tablette / XP')
    local sub_Server_Factions_List_Select_Tablet_Stats = RageUI.CreateSubMenu(sub_Server_Factions_List_Select_Tablet, '', 'Gestion Stats Groupe')
    local staffGangTabletData = nil

    -- Desactivated
    local allPlayersMenu = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local allPlayersMenuSelect = RageUI.CreateSubMenu(allPlayersMenu, "", 'Actions Disponibles')

    local openCoffreListMenu = RageUI.CreateSubMenu(sub_Server, "", 'Actions Disponibles')
    local openSelectedCoffre = RageUI.CreateSubMenu(openCoffreListMenu, "", 'Actions Disponibles')

    local subMenuAnticheat = RageUI.CreateSubMenu(sub_Server, "", "Gestion Anticheat")
    local subMenuAnticheat2 = RageUI.CreateSubMenu(subMenuAnticheat, "", "Gestion Anticheat")

    local subMenuMarkersGestion = RageUI.CreateSubMenu(sub_Server, "", "Gestion Markers")
    local subMenuMarkersModif = RageUI.CreateSubMenu(subMenuMarkersGestion, "", "Gestion Markers")
    local createmarker = RageUI.CreateSubMenu(subMenuMarkersGestion, "", "Création Markers")
    local markersjoblist = RageUI.CreateSubMenu(createmarker, "", "Job Markers")
    local actionmarkers = RageUI.CreateSubMenu(createmarker, "", "Liste des actions Markers")
    local actionmarkers2 = RageUI.CreateSubMenu(actionmarkers, "", "Liste des actions Markers")
    
    local subMenuEconomie = RageUI.CreateSubMenu(sub_Server, "", "Gestion Economies")

    RageUI.Visible(AdminMainMenu, not RageUI.Visible(AdminMainMenu))
    while AdminMainMenu do
        RageUI.IsVisible(AdminMainMenu, function()
            RageUI.Checkbox("Mode Staff", nil, nTable.staffMode, {}, {
                onChecked = function()
                    ServiceStaff(true)
                end,

                onUnChecked = function()
                    ServiceStaff(false)
                end
            })
            RageUI.Separator("Reports : "..ESX.Config("serverColor")..nTable.reportCount.."~s~ | Joueurs : "..ESX.Config("serverColor")..PlayerCount.."~s~ | Staffs : "..ESX.Config("serverColor")..StaffCount)
            if nTable.staffMode then
                if (StaffHasPerm("REPORT")) then
                    RageUI.Button("Liste des Reports ("..ESX.Config("serverColor")..nTable.reportCount.."~s~)", nil, {}, true, {}, sub_Reports)
                end
                RageUI.Button("Liste des Joueurs ("..ESX.Config("serverColor")..PlayerCount.."~s~)", nil, {}, true, {}, sub_Players)
                RageUI.Button("Options Personnelles", nil, {}, true, {}, sub_Settings_Personal)
                RageUI.Button("Options Supplémentaires", nil, {}, true, {}, sub_Settings_Other)
                if (StaffHasPerm("VEH_GESTION")) then
                    RageUI.Button("Options Véhicules", nil, {}, true, {}, sub_Settings_Vehicle)
                end
                if (StaffHasPerm("GESTION_SERVER")) then
                    RageUI.Button("Gestion Serveur", nil, {}, true, {
                        onSelected = function()

                        end
                    }, sub_Server)
                end
                if (StaffHasPerm("GESTION_EVENT")) then
                    --RageUI.Button("Gestion Noël", nil, {}, true, {}, sub_Event)
                    RageUI.Button("Gestion Événements", nil, {}, true, {}, sub_Event)
                end
                RageUI.Button("Recherche UID's ("..ESX.Config("serverColor")..nTable.NbrTotalPlayers.."~s~)", nil, {}, true, {}, sub_Players_ByUID)
            end
        end)

        RageUI.IsVisible(sub_Players, function()
            if recherchejoueur ~= nil then
                RageUI.Button("❌ Arrêter la Recherche", nil, {}, true, {
                    onSelected = function()
                        recherchejoueur = nil
                    end
                })
            else
                RageUI.Button("Rechercher un Joueur", nil, {}, true, {
                    onSelected = function()
                        local searchSetting = voltre.fct.input('Nom/Id/Id Unique du Joueur')
                        if searchSetting then
                            recherchejoueur = string.lower(searchSetting)
                        end
                    end
                })
            end
            RageUI.Checkbox('Joueurs Proche Uniquement', nil, nTable.zoneShow, {}, {
                onChecked = function()
                    nTable.zoneShow = true
                end,
                onUnChecked = function()
                    nTable.zoneShow = false
                end
            })
            RageUI.Line()
            if not nTable.zoneShow then
                for k, v in pairs(nPlayer) do
                    if recherchejoueur ~= nil then
                        if string.find(string.lower(tostring(v.source)), recherchejoueur) or string.find(string.lower(tostring(v.idunique)), recherchejoueur) or string.find(string.lower(tostring(v.name)), recherchejoueur) then
                            RageUI.Button(""..tostring(v.name).."~s~ ("..AdminMenu:rankTable(v.permission_group).."~s~)", nil, {RightLabel = "TID ~b~"..v.source.."~s~ UID ~r~"..v.idunique.."~s~"}, true, {
                                onSelected = function()
                                    nTable.SelectedPlayers = v
                                    nTable.selectId = v.source
                                    nTable.selectIdUnique = v.idunique
                                    nTable.source = v.source
                                    nTable.group = v.permission_group
                                    if v.permission_group == "fondateur" and group ~= "fondateur" and group ~= "responsable" then
                                        nTable.fonda = true
                                    else
                                        nTable.fonda = false
                                    end
                                    nTable.identifier = v.identifier
                                    nTable.name = v.name
                                    nTable.job = v.job
                                    nTable.job2 = v.job2
                                    nTable.cash = v.cash
                                    nTable.bank = v.bank
                                    nTable.black = v.black
                                    nTable.idunique = v.idunique
                                    nTable.loadout = v.loaded

                                    -- ESX.TriggerServerCallback("voltre:getIfPlayerhaveAta", function(result) 
                                    --     nTable.Ata = result
                                    -- end, v.idunique)
                                    -- ESX.TriggerServerCallback("voltre:properties:inProperty", function(result) 
                                    --     nTable.inProperty = result
                                    -- end, v.source)
                                end,
                                onActive = function()
                                    RageUI.Info("Informations", {"ID", "ID Unique", "Joueur", "Job", "Gang/Orga", "Argent Liquide", "Argent en banque", "Argent Sale", "","Evaluation Staff"}, {ESX.Config("serverColor")..v.source, ESX.Config("serverColor")..v.idunique, ESX.Config("serverColor")..v.name, ESX.Config("serverColor")..v.job.label, ESX.Config("serverColor")..v.job2.label, ESX.Config("serverColor")..v.cash, ESX.Config("serverColor")..v.bank, ESX.Config("serverColor")..v.black, "", v.noteLabel})
                                    if not ShoWpedsAdmin then
                                        --createPlayerPed(GetPlayerPed(GetPlayerFromServerId(v.source)))
                                    end
                                end,
                                onUnhovered = function()
                                    ClosePedMenuAdmin()
                                end
                            }, sub_Player)
                        end
                    else
                        RageUI.Button(tostring(v.name).."~s~ ("..AdminMenu:rankTable(v.permission_group).."~s~)", nil, {RightLabel = "TID ~b~"..v.source.."~s~ UID ~r~"..v.idunique.."~s~"}, true, {
                            onSelected = function()
                                nTable.SelectedPlayers = v
                                nTable.selectId = v.source
                                nTable.selectIdUnique = v.idunique
                                nTable.source = v.source
                                nTable.group = v.permission_group
                                if v.permission_group == "fondateur" and group ~= "fondateur" and group ~= "responsable" then
                                    nTable.fonda = true
                                else
                                    nTable.fonda = false
                                end
                                nTable.identifier = v.identifier
                                nTable.name = v.name
                                nTable.job = v.job
                                nTable.job2 = v.job2
                                nTable.cash = v.cash
                                nTable.bank = v.bank
                                nTable.black = v.black
                                nTable.idunique = v.idunique
                                nTable.loadout = v.loaded
                                -- ESX.TriggerServerCallback("voltre:getIfPlayerhaveAta", function(result) 
                                --     nTable.Ata = result
                                -- end, v.idunique)
                                -- ESX.TriggerServerCallback("voltre:properties:inProperty", function(result) 
                                --     nTable.inProperty = result
                                -- end, v.source)
                            end,
                            onActive = function()
                                RageUI.Info("Informations", {"ID", "ID Unique", "Joueur", "Job", "Gang/Orga", "Argent Liquide", "Argent en banque", "Argent Sale", "","Evaluation Staff"}, {ESX.Config("serverColor")..v.source, ESX.Config("serverColor")..v.idunique, ESX.Config("serverColor")..v.name, ESX.Config("serverColor")..v.job.label, ESX.Config("serverColor")..v.job2.label, ESX.Config("serverColor")..v.cash, ESX.Config("serverColor")..v.bank, ESX.Config("serverColor")..v.black, "", v.noteLabel})
                                if not ShoWpedsAdmin then
                                    --createPlayerPed(GetPlayerPed(GetPlayerFromServerId(v.source)))
                                end
                            end,
                            onUnhovered = function()
                                ClosePedMenuAdmin()
                            end
                        }, sub_Player)
                    end
                end
            else
                for _, player in ipairs(GetActivePlayers()) do
                    local sID = GetPlayerServerId(player)
                    local v = RetrievePlayersDataByID(GetPlayerServerId(player))
                    if nPlayer[v.idunique] then
                        local playerName = "["..AdminMenu:rankTable(v.permission_group).."~s~] "..tostring(v.name).."~s~ (U ~r~"..v.idunique.."~s~ | T ~r~"..v.source.."~s~)"
                        if (recherchejoueur) then
                            if string.match(string.lower(playerName), string.lower(recherchejoueur)) then
                                RageUI.Button(tostring(v.name).."~s~ ("..AdminMenu:rankTable(v.permission_group).."~s~)", nil, {RightLabel = "TID ~b~"..v.source.."~s~ UID ~r~"..v.idunique.."~s~"}, true, {
                                    onSelected = function()
                                        nTable.SelectedPlayers = v
                                        nTable.selectId = sID
                                        nTable.selectIdUnique = nPlayer[v.idunique].idunique
                                        nTable.selectId = v.source
                                        nTable.selectIdUnique = v.idunique
                                        nTable.source = v.source
                                        nTable.group = v.permission_group
                                        if v.permission_group == "fondateur" and group ~= "fondateur" and group ~= "responsable" then
                                            nTable.fonda = true
                                        else
                                            nTable.fonda = false
                                        end
                                        nTable.identifier = v.identifier
                                        nTable.name = v.name
                                        nTable.job = v.job
                                        nTable.job2 = v.job2
                                        nTable.cash = v.cash
                                        nTable.bank = v.bank
                                        nTable.black = v.black
                                        nTable.idunique = v.idunique
                                        nTable.loadout = v.loaded
                                        -- ESX.TriggerServerCallback("voltre:getIfPlayerhaveAta", function(result) 
                                        --     nTable.Ata = result
                                        -- end, v.idunique)
                                        -- ESX.TriggerServerCallback("voltre:properties:inProperty", function(result) 
                                        --     nTable.inProperty = result
                                        -- end, v.source)
                                    end,
                                    onActive = function()
                                        RageUI.Info("Informations", {"ID", "ID Unique", "Joueur", "Job", "Gang/Orga", "Argent Liquide", "Argent en banque", "Argent Sale", "","Evaluation Staff"}, {ESX.Config("serverColor")..v.source, ESX.Config("serverColor")..v.idunique, ESX.Config("serverColor")..v.name, ESX.Config("serverColor")..v.job.label, ESX.Config("serverColor")..v.job2.label, ESX.Config("serverColor")..v.cash, ESX.Config("serverColor")..v.bank, ESX.Config("serverColor")..v.black, "", v.noteLabel})
                                        if not ShoWpedsAdmin then
                                            --createPlayerPed(GetPlayerPed(GetPlayerFromServerId(v.source)))
                                        end
                                    end,
                                    onUnhovered = function()
                                        ClosePedMenuAdmin()
                                    end
                                }, sub_Player)
                            end
                        else
                            RageUI.Button(tostring(v.name).."~s~ ("..AdminMenu:rankTable(v.permission_group).."~s~)", nil, {RightLabel = "TID ~b~"..v.source.."~s~ UID ~r~"..v.idunique.."~s~"}, true, {
                                onSelected = function()
                                    nTable.SelectedPlayers = v
                                    nTable.selectId = sID
                                    nTable.selectIdUnique = nPlayer[sID].idunique
                                    nTable.selectId = v.source
                                    nTable.selectIdUnique = v.idunique
                                    nTable.source = v.source
                                    nTable.group = v.permission_group
                                    if v.permission_group == "fondateur" and group ~= "fondateur" and group ~= "responsable" then
                                        nTable.fonda = true
                                    else
                                        nTable.fonda = false
                                    end
                                    nTable.identifier = v.identifier
                                    nTable.name = v.name
                                    nTable.job = v.job
                                    nTable.job2 = v.job2
                                    nTable.cash = v.cash
                                    nTable.bank = v.bank
                                    nTable.black = v.black
                                    nTable.idunique = v.idunique
                                    nTable.loadout = v.loaded
                                    -- ESX.TriggerServerCallback("voltre:getIfPlayerhaveAta", function(result) 
                                    --     nTable.Ata = result
                                    -- end, v.idunique)
                                    -- ESX.TriggerServerCallback("voltre:properties:inProperty", function(result) 
                                    --     nTable.inProperty = result
                                    -- end, v.source)
                                end,
                                onActive = function()
                                    RageUI.Info("Informations", {"ID", "ID Unique", "Joueur", "Job", "Gang/Orga", "Argent Liquide", "Argent en banque", "Argent Sale", "","Evaluation Staff"}, {ESX.Config("serverColor")..v.source, ESX.Config("serverColor")..v.idunique, ESX.Config("serverColor")..v.name, ESX.Config("serverColor")..v.job.label, ESX.Config("serverColor")..v.job2.label, ESX.Config("serverColor")..v.cash, ESX.Config("serverColor")..v.bank, ESX.Config("serverColor")..v.black, "", v.noteLabel})
                                    if not ShoWpedsAdmin then
                                        --createPlayerPed(GetPlayerPed(GetPlayerFromServerId(v.source)))
                                    end
                                end,
                                onUnhovered = function()
                                    ClosePedMenuAdmin()
                                end
                            }, sub_Player)
                        end
                    end
                end
            end
        end)

        -- RageUI.IsVisible(sub_Player, function()
        --     if nTable.source ~= nil then
        --         if nTable.SelectedPlayers.source then
        --             RageUI.Info("Informations", {"ID", "ID Unique", "Joueur", "Job", "Gang/Orga", "Argent Liquide", "Argent en banque", "Argent Sale"}, 
        --             {ESX.Config("serverColor")..nTable.SelectedPlayers.source, 
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.idunique, 
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.name, 
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.job.label, 
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.job2.label,
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.cash, 
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.bank, 
        --             ESX.Config("serverColor")..nTable.SelectedPlayers.black})
        --         end
        --         RageUI.Button("Informations RP", nil, {}, true, {}, sub_Player_InfoRP)
        --         RageUI.Button("Informations HRP", nil, {}, true, {}, sub_Player_InfoHRP)
        --         RageUI.Line()
        --         RageUI.Checkbox("Spectate", nil, nTable.in_spectate, {}, {
        --             onChecked = function()
        --                 nTable.in_spectate = true
        --                 local PlayerId = GetPlayerFromServerId(nTable.source)
        --                 SpectatePlayer(GetPlayerPed(PlayerId))
        --             end,
        --             onUnChecked = function()
        --                 nTable.in_spectate = false
        --                 local PlayerId = GetPlayerFromServerId(nTable.source)
        --                 SpectatePlayer(GetPlayerPed(PlayerId))
        --             end
        --         })
        --         RageUI.Button("Screen", nil, {}, (StaffHasPerm("SCREEN")), {
        --             onSelected = function()
                        
        --                 TriggerServerEvent("voltre:staff:screenshotplayer", nTable.source)
        --             end
        --         })
        --         RageUI.Button("Envoyer un message", nil, {}, true, {
        --             onSelected = function()
        --                 local reason = voltre.fct.input("Votre Message")
        --                 if reason ~= nil and reason ~= "" then
        --                     ExecuteCommand(("msgstaff %s %s"):format(nTable.idunique, reason))
        --                 end
        --             end
        --         })                
        --         if (StaffHasPerm("INSTANCE")) then
        --             RageUI.Button("Gérer l'instance", nil, {}, (not nTable.fonda),{
        --                 onSelected = function()
        --                     ESX.TriggerServerCallback("voltre:staff:getPlayerInstance", function(result) 
        --                         nTable.SelectedPlayers.instance = result
        --                     end, nTable.source)
        --                 end
        --             }, sub_Player_Instance)
        --         end
        --         if nTable.inProperty then
        --             RageUI.Button("Sortir de la propriété", nil, {}, (not nTable.fonda),{
        --                 onSelected = function()
        --                     TriggerServerEvent("voltre:properties:forceExitProperty", nTable.source)
        --                 end
        --             })
        --         end
        --         if (StaffHasPerm("OPEN_INV")) then
        --             RageUI.Button("Inventaire", nil, {}, (not nTable.fonda),{
        --                 onSelected = function()
                            
        --                 end
        --             }, sub_Player_Inventory)
        --             RageUI.Button("Changer le poids", nil, {}, (not nTable.fonda),{
        --                 onSelected = function()
        --                     local newWeight = voltre.fct.input("Nouveau poids de l'inventaire du joueur :")
        --                     if newWeight == nil then return end
        --                     TriggerServerEvent("voltre:staff:updateplayerWeight", nTable.source, newWeight)
        --                 end
        --             })
        --         end
        --         if (StaffHasPerm("OPEN_GARAGE")) then
        --             RageUI.Button("Garage", nil, {}, (not nTable.fonda),{
        --                 onSelected = function()
        --                     ESX.TriggerServerCallback("voltre:staff:getplayerVeh", function(result1, result2, result3)
        --                         nTable.SelectedPlayers.Garage = {result1, result2, result3}
        --                     end, nTable.source)
        --                 end
        --             }, sub_Player_Garage)
        --         end
        --         RageUI.Button('Téléporter sur moi', nil, {}, true, {
        --             onSelected = function()
        --                 ExecuteCommand('bring ' .. nTable.idunique)
        --             end
        --         })
        --         RageUI.Button('Se téléporter', nil, {}, true, {
        --             onSelected = function()
        --                 ExecuteCommand('tpa ' .. nTable.idunique)
        --             end
        --         })
        --         RageUI.Button('Retourner', nil, {}, true, {
        --             onSelected = function()
        --                 ExecuteCommand('back ' .. nTable.idunique)
        --             end
        --         })
        --         if nTable.Ata ~= false then
        --             RageUI.Button("Retirer la Limite Physique", nil, {}, (StaffHasPerm("ATA")), {
        --                 onSelected = function()
        --                     TriggerServerEvent("ata:server:staff:updateNoCane", nTable.source, 0)
        --                     nTable.Ata = false
        --                 end,
        --                 onActive = function()
        --                     if nTable.Ata and (type(nTable.Ata) == "number" or type(nTable.Ata) == "string") then
        --                         RageUI.Info("Information Limite Physique", {"Temps restant"}, {tostring(nTable.Ata) .." Minutes"})
        --                     end
        --                 end
        --             })
        --         else
        --             RageUI.Button("Mettre une Limite Physique", nil, {}, (StaffHasPerm("ATA")), {
        --                 onSelected = function()
        --                     local time = voltre.fct.input("Temps de la Limite Physique (1-30 minutes)")
        --                     time = tonumber(time)
                    
        --                     if time and time >= 1 and time <= 30 then
        --                         TriggerServerEvent("ata:server:staff:updateNoCane", nTable.source, time)
        --                         nTable.Ata = time
        --                     else
        --                         ESX.ShowNotification("Veuillez entrer un temps valide entre 1 et 30 minutes")
        --                     end
        --                 end
        --             })                    
        --         end
        --         RageUI.Button("Mettre un Avertissement", nil, {}, (StaffHasPerm("WARN")), {
        --             onSelected = function()
        --                 local warn = voltre.fct.input("Raison du warn")
                
        --                 if warn and warn ~= "" then
                            
        --                     TriggerServerEvent("AdminMenu:warn", nTable.source, warn)
        --                     nTable.sanctionOk = true
        --                 else
        --                     ESX.ShowNotification("Veuillez entrer une raison valide pour l'avertissement")
        --                 end
        --             end
        --         })                
        --         RageUI.Button("Voir la liste des Warns", nil, {}, true, {
        --             onSelected = function()
        --                 nTable.SantionType = "Warn"
        --                 ESX.TriggerServerCallback("AdminMenu:getPlayerSanction", function(result)
        --                     nTable.sanction = result
        --                 end, nTable.source)
        --             end
        --         }, sub_Player_History_Sanctions)
        --         RageUI.Button("Mettre en Jail", nil, {}, (StaffHasPerm("JAIL")), {
        --             onSelected = function()
        --                 local warn = voltre.fct.input("Raison du jail")
        --                 if warn ~= nil then
        --                     local time = voltre.fct.input("Temps du jail")
        --                     ExecuteCommand("jail "..nTable.idunique.." "..time.." "..warn.."")
        --                 end
        --             end
        --         })
        --         RageUI.Button("Sortir de Jail", nil, {}, (StaffHasPerm("JAIL")), {
        --             onSelected = function()
        --                 ExecuteCommand("unjail "..nTable.idunique)
        --             end
        --         })
        --         RageUI.Button("Historique de Jail", nil, {}, true, {
        --             onSelected = function()
        --                 nTable.SantionType = "Jail"
        --                 ESX.TriggerServerCallback("AdminMenu:getPlayerSanction", function(result)
        --                     nTable.sanction = result
        --                 end, nTable.source)
        --             end
        --         }, sub_Player_History_Sanctions)
        --         RageUI.Button("Bannir", nil, {}, (StaffHasPerm("JAIL")), {
        --             onSelected = function()
        --                 local reason = voltre.fct.input("Raison du ban")
        --                 if reason ~= nil and reason ~= "" then
        --                     local time = voltre.fct.input("Temps du ban (en minutes)")
        --                     if time ~= nil and time ~= "" and tonumber(time) then
        --                         ExecuteCommand("ban "..nTable.idunique.." "..time.." "..reason)
        --                     else
        --                         ESX.ShowNotification("Veuillez entrer un temps valide !")
        --                     end
        --                 else
        --                     ESX.ShowNotification("Veuillez entrer une raison valide !")
        --                 end
        --             end
        --         })                
        --         RageUI.Button("Historique de Ban", nil, {}, true, {
        --             onSelected = function()
        --                 nTable.SantionType = "Ban"
        --                 ESX.TriggerServerCallback("AdminMenu:getPlayerSanction", function(result)
        --                     nTable.sanction = result
        --                 end, nTable.source)
        --             end
        --         }, sub_Player_History_Sanctions)
        --         if (StaffHasPerm("GIVE_ITEM")) then
        --             RageUI.Button("Give items", nil, {}, true, {
        --                 onSelected = function()
        --                     ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
        --                         nTable.items = items
        --                     end, false)
        --                     nTable.OnlyBoutiqueItem = false
        --                 end
        --             }, sub_Player_Give_Items)
        --         end
        --         if (StaffHasPerm("GIVE_ITEM_BOUTIQUE")) then
        --             RageUI.Button("Give items Boutique", nil, {}, true, {
        --                 onSelected = function()
        --                     ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
        --                         nTable.items = items
        --                     end, true)
        --                     nTable.OnlyBoutiqueItem = true
        --                 end
        --             }, sub_Player_Give_Items)
        --         end
        --         if (StaffHasPerm("GIVE_WEAPON")) then
        --             RageUI.Button("Give armes", nil, {}, true, {
        --                 onSelected = function()
        --                     ESX.TriggerServerCallback("AdminMenu:getWeapon", function(weapons)
        --                         nTable.weapons = weapons
        --                     end, false)
        --                     nTable.OnlyBoutiqueWeapon = false
        --                 end 
        --             }, sub_Player_Give_Weapons)
        --         end
        --         if (StaffHasPerm("GIVE_WEAPON_BOUTIQUE")) then
        --                 --RageUI.Button("Give armes Boutique", nil, {}, true, {
        --                 --    onSelected = function()
        --                 --        ESX.TriggerServerCallback("AdminMenu:getWeapon", function(weapons)
        --                 --            nTable.weapons = weapons
        --                 --        end, true)
        --                 --        nTable.OnlyBoutiqueWeapon = true
        --                 --    end 
        --                 --}, sub_Player_Give_Weapons)
        --         end
        --         if (StaffHasPerm("SETJOB")) then
        --             RageUI.Button("Setjob", nil, {}, true, {
        --                 onSelected = function()
        --                     ESX.TriggerServerCallback('AdminMenu:getAllJobs', function(allJobs)
        --                         nTable.allJobs = allJobs
        --                     end)
        --                 end
        --             }, sub_Player_SetJob)
        --         end
        --         RageUI.Button("Heal", nil, {}, (StaffHasPerm("HEAL")), {
        --             onSelected = function()
        --                 ExecuteCommand(("%s %s"):format(Config.Admin.Commands.heal, nTable.source))
        --             end
        --         })
                
        --         RageUI.Button("Revive", nil, {}, (StaffHasPerm("REVIVE")), {
        --             onSelected = function()
        --                 ExecuteCommand("revive "..nTable.idunique)
        --             end
        --         })
        --         --[[if (StaffHasPerm("KILL")) then
        --             RageUI.Button("Tuer", nil, {}, (not nTable.fonda), {
        --                 onSelected = function()
        --                     ExecuteCommand(("kill %s"):format(nTable.source))
        --                 end
        --             })
        --         end]]
        --         --[[RageUI.Button("Ouvrir le menu skin", nil, {}, (StaffHasPerm("OPEN_SKIN_MENU") and not nTable.fonda and not voltre.cooldown), {
        --             onSelected = function()
        --                 voltre.cooldown = true
                        
        --                 TriggerServerEvent("AdminMenu:openSkinMenu", nTable.source)
        --                 Wait(10000)
        --                 voltre.cooldown = false
        --             end
        --         })]]
        --         RageUI.Checkbox(AdminMenu:freezeByState(nTable.playerFreeze), nil, nTable.playerFreeze, {}, {
        --             onChecked = function()
        --                 if not nTable.fonda then
        --                     nTable.playerFreeze = true
        --                     ExecuteCommand("freeze "..nTable.source)
        --                 end
        --             end,
        --             onUnChecked = function()
        --                 if not nTable.fonda then
        --                     nTable.playerFreeze = false
        --                     ExecuteCommand("unfreeze "..nTable.source)
        --                 end
        --             end
        --         })
        --         if nTable.SelectedPlayers.havegfpack then
        --             RageUI.Separator("Ce joueur a un ~y~pack Graphique~s~ pas RP.")
        --         end
        --         RageUI.Button("Vérifier sont Pack Graphique", nil, {}, true, {
        --             onSelected = function()
        --                 TriggerServerEvent("voltre:staff:verifpackrp", nTable.source)
        --             end
        --         })
        --         RageUI.Line()
        --         if (StaffHasPerm("GIVE_GARAGE_VEH")) then
        --             RageUI.Button("Attribuer un véhicule", "Il sera dans le garage du joueur", {}, true, {
        --                 onSelected = function()
        --                     local targetPos = GetEntityCoords(PlayerPedId(nTable.source))
                            
        --                     if warn ~= nil and warn ~= "" then  -- Si une raison est fournie
        --                         -- Demander le modèle du véhicule
        --                         local veh = voltre.fct.input("Model du véhicule ex : sultan, cyclone")  
                                
        --                         if veh ~= nil and veh ~= "" then
        --                             local hash = GetHashKey(veh)
        --                             if IsModelValid(hash) then
        --                                 ESX.Game.SpawnVehicle(veh, {x = targetPos.x, y = targetPos.y, z = targetPos.z}, 90.0, function(vehicle)
        --                                     table.insert(nTable.vehicleSell, vehicle)
        --                                     TaskWarpPedIntoVehicle(PlayerPedId(nTable.source), vehicle, -1)
        --                                     SetModelAsNoLongerNeeded(veh)
        --                                     local plaque = AdminMenu:CreatePlate()
        --                                     local vehicleProps = ESX.Game.GetVehicleProperties(nTable.vehicleSell[#nTable.vehicleSell])
        --                                     vehicleProps.plate = plaque
        --                                     SetVehicleNumberPlateText(nTable.vehicleSell[#nTable.vehicleSell], plaque)
        --                                     TriggerServerEvent("AdminMenu:giveGarageVeh", vehicleProps, nTable.source, GetDisplayNameFromVehicleModel(veh))
        --                                 end)
        --                             else
        --                                 ESX.ShowNotification("Ce véhicule n'existe pas !")
        --                             end
        --                         else
        --                             ESX.ShowNotification("Vous devez spécifier un modèle de véhicule valide !")
        --                         end
        --                     else
        --                         ESX.ShowNotification("Vous devez spécifier une raison pour le warn !")
        --                     end
        --                 end
        --             })                    
        --         end
        --         RageUI.List("Give options : ", nTable.giveType, nTable.List, nil, {}, true, {
        --             onListChange = function(Index)
        --                 nTable.List = Index;
        --             end,
                
        --             onSelected = function(Index)               
        --                 if Index == 1 then
        --                     if (StaffHasPerm("GIVE_MONEY")) then
        --                         local amount = voltre.fct.input("Combien veux-tu give ?")
        --                         if amount ~= nil and tonumber(amount) then
                                    
        --                             TriggerServerEvent("AdminMenu:giveMoneyCash", nTable.source, tonumber(amount))
        --                         else
        --                             ESX.ShowNotification("Veuillez entrer un montant valide !")
        --                         end
        --                     else
        --                         ESX.ShowNotification("Vous n'avez pas la permission !")
        --                     end
        --                 end
                
        --                 if Index == 2 then
        --                     if (StaffHasPerm("GIVE_MONEY")) then
        --                         local amount = voltre.fct.input("Combien veux-tu give ?")
        --                         if amount ~= nil and tonumber(amount) then
                                    
        --                             TriggerServerEvent("AdminMenu:giveMoneyBank", nTable.source, tonumber(amount))
        --                         else
        --                             ESX.ShowNotification("Veuillez entrer un montant valide !")
        --                         end
        --                     else
        --                         ESX.ShowNotification("Vous n'avez pas la permission !")
        --                     end
        --                 end
                
        --                 if Index == 3 then
        --                     if (StaffHasPerm("GIVE_MONEY")) then
        --                         local amount = voltre.fct.input("Combien veux-tu give ?")
        --                         if amount ~= nil and tonumber(amount) then
                                    
        --                             TriggerServerEvent("AdminMenu:giveMoneyBlack", nTable.source, tonumber(amount))
        --                         else
        --                             ESX.ShowNotification("Veuillez entrer un montant valide !")
        --                         end
        --                     else
        --                         ESX.ShowNotification("Vous n'avez pas la permission !")
        --                     end
        --                 end

        --                 if Index == 4 then
        --                     if (StaffHasPerm("GIVE_WEAPON_LICENSE")) then
        --                         TriggerServerEvent("AdminMenu:giveLicence", nTable.source, "weapon")
        --                     else
        --                         ESX.ShowNotification("Vous n'avez pas la permission !")
        --                     end
        --                 end

        --                 if Index == 5 then
        --                     if (StaffHasPerm("GIVE_DRIVE_LICENSE")) then
        --                         TriggerServerEvent("AdminMenu:giveLicence", nTable.source, "drive")
        --                     else
        --                         ESX.ShowNotification("Vous n'avez pas la permission !")
        --                     end
        --                 end
        --             end
        --         })
        --         if (StaffHasPerm("WIPE")) then
        --             RageUI.List("Wipe option(s) : ", nTable.wipeList, nTable.List2, nil, {}, not nTable.fonda, {
        --                 onListChange = function(Index)
        --                     nTable.List2 = Index;
        --                 end,
                
        --                 onSelected = function(Index)
        --                     if Index == 1 then
        --                         local result = voltre.fct.confirm("Êtes-vous sûr de vouloir wipe l'inventaire ?")
        --                         if result then
        --                             TriggerServerEvent("AdminMenu:clearPlayerInv", nTable.source)
        --                         end
        --                     elseif Index == 2 then
        --                         local result = voltre.fct.confirm("Êtes-vous sûr de vouloir wipe ses armes ?")
        --                         if result then
        --                             TriggerServerEvent("AdminMenu:clearPlayerWeapon", nTable.source)
        --                         end
        --                     elseif Index == 3 then
        --                         local result = voltre.fct.confirm("Êtes-vous sûr de vouloir wipe ses véhicules ?")
        --                         if result then
        --                             TriggerServerEvent("AdminMenu:clearPlayerVeh", nTable.source)
        --                         end
        --                     elseif Index == 4 then
        --                         local result = voltre.fct.confirm("Êtes-vous sûr de vouloir wipe ?")
        --                         if result then
        --                             TriggerServerEvent("AdminMenu:wipe", nTable.source)
        --                         end
        --                     end
        --                 end
        --             })
        --         end
        --     end
        -- end)

        RageUI.IsVisible(sub_Player, function()
            if nTable.source ~= nil and nTable.SelectedPlayers.source then

                RageUI.InfoPanel({
                    title = "Info. Joueur",
                    items = {
                        { label = "Identité", value = nTable.SelectedPlayers.name },
                        { label = "ID / Unique", value = tostring(nTable.SelectedPlayers.source) .. " ∕ " .. tostring(nTable.SelectedPlayers.idunique) },
                        { label = "Métier", value = (nTable.SelectedPlayers.jobs and nTable.SelectedPlayers.jobs.label or (type(nTable.SelectedPlayers.job) == "table" and nTable.SelectedPlayers.job.label or nTable.SelectedPlayers.job) or "N/A") .. " - " .. (nTable.SelectedPlayers.jobs and nTable.SelectedPlayers.jobs.grade_label or (type(nTable.SelectedPlayers.job) == "table" and nTable.SelectedPlayers.job.grade_label or "")) },
                        { label = "Gang/Orga", value = (nTable.SelectedPlayers.jobs2 and nTable.SelectedPlayers.jobs2.label or (type(nTable.SelectedPlayers.job2) == "table" and nTable.SelectedPlayers.job2.label or nTable.SelectedPlayers.job2) or "N/A") .. " - " .. (nTable.SelectedPlayers.jobs2 and nTable.SelectedPlayers.jobs2.grade_label or (type(nTable.SelectedPlayers.job2) == "table" and nTable.SelectedPlayers.job2.grade_label or "")) },
                        { label = "Liquide", value = "~g~" .. nTable.SelectedPlayers.cash .. "$" },
                        { label = "Banque", value = "~b~" .. nTable.SelectedPlayers.bank .. "$" },
                        { label = "Sale", value = "~r~" .. nTable.SelectedPlayers.black .. "$" }
                    }
                })

                RageUI.Button("Voir détails RP complets", nil, {RightLabel = ""}, true, {}, sub_Player_InfoRP)
                RageUI.Button("Voir détails HRP complets", nil, {RightLabel = ""}, true, {}, sub_Player_InfoHRP)

                RageUI.Collapsible("Actions Rapides", nil, true, function()
                    
                    RageUI.Checkbox("Mode Spectateur", "Surveiller le joueur en invisible", nTable.in_spectate, {}, {
                        onChecked = function()
                            nTable.in_spectate = true
                            local PlayerId = GetPlayerFromServerId(nTable.source)
                            SpectatePlayer(GetPlayerPed(PlayerId))
                        end,
                        onUnChecked = function()
                            nTable.in_spectate = false
                            local PlayerId = GetPlayerFromServerId(nTable.source)
                            SpectatePlayer(GetPlayerPed(PlayerId))
                        end
                    })

                    RageUI.Button('Se téléporter sur lui (Goto)', nil, {}, true, {
                        onSelected = function() ExecuteCommand('tpa ' .. nTable.idunique) end
                    })
                    RageUI.Button('Le téléporter sur moi (Bring)', nil, {}, true, {
                        onSelected = function() ExecuteCommand('bring ' .. nTable.idunique) end
                    })
                    RageUI.Button('Le retourner (Back)', "Le renvoyer à sa dernière position", {}, true, {
                        onSelected = function() ExecuteCommand('back ' .. nTable.idunique) end
                    })

                    RageUI.Button("Revive (Réanimer)", nil, {RightBadge = RageUI.BadgeStyle.Heart}, (StaffHasPerm("REVIVE")), {
                        onSelected = function() ExecuteCommand("revive "..nTable.idunique) end
                    })
                end)

                RageUI.Collapsible("Discipline & Contact", nil, true, function()
                    RageUI.Button("Envoyer un message (DM)", nil, {}, true, {
                        onSelected = function()
                            local reason = voltre.fct.input("Votre Message")
                            if reason ~= nil and reason ~= "" then
                                ExecuteCommand(("msgstaff %s %s"):format(nTable.idunique, reason))
                            end
                        end
                    })
                    if (StaffHasPerm("SCREEN")) then
                        RageUI.Button("Prendre un Screenshot", "Le screen sera envoyé sur Discord", {}, true, {
                            onSelected = function() TriggerServerEvent("voltre:staff:screenshotplayer", nTable.source) end
                        })
                    end
                    RageUI.Button("Avertissement (Warn)", nil, {}, (StaffHasPerm("WARN")), {
                        onSelected = function()
                            local warn = voltre.fct.input("Raison du warn")
                            if warn and warn ~= "" then
                                TriggerServerEvent("AdminMenu:warn", nTable.source, warn)
                                nTable.sanctionOk = true
                            else
                                ESX.ShowNotification("Veuillez entrer une raison valide")
                            end
                        end
                    })
                    if (StaffHasPerm("JAIL")) then
                        RageUI.Button("Mettre en Jail", nil, {}, true, {
                            onSelected = function()
                                local warn = voltre.fct.input("Raison du jail")
                                if warn ~= nil then
                                    local time = voltre.fct.input("Temps du jail")
                                    ExecuteCommand("jail "..nTable.idunique.." "..time.." "..warn.."")
                                end
                            end
                        })
                        
                        RageUI.Button("Sortir de Jail", nil, {}, true, {
                            onSelected = function() ExecuteCommand("unjail "..nTable.idunique) end
                        })

                        RageUI.Button("Bannir le joueur", nil, {RightBadge = RageUI.BadgeStyle.Alert}, true, {
                            onSelected = function()
                                local reason = voltre.fct.input("Raison du ban")
                                if reason ~= nil and reason ~= "" then
                                    local time = voltre.fct.input("Temps du ban (en minutes)")
                                    if time ~= nil and tonumber(time) then
                                        ExecuteCommand("ban "..nTable.idunique.." "..time.." "..reason)
                                    else
                                        ESX.ShowNotification("Temps invalide !")
                                    end
                                else
                                    ESX.ShowNotification("Raison invalide !")
                                end
                            end
                        })
                    end
                    RageUI.Button("Historique des Sanctions", "Voir Warns, Jails et Bans", {RightLabel = ""}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getPlayerSanction", function(result)
                                nTable.sanction = result
                            end, nTable.source)
                        end
                    }, sub_Player_History_Sanctions)
                end)

                RageUI.Collapsible("Gestion Personnage", nil, true, function()
                    RageUI.Button("Heal (Soigner)", nil, {RightBadge = RageUI.BadgeStyle.Heart}, (StaffHasPerm("HEAL")), {
                        onSelected = function() ExecuteCommand(("%s %s"):format(Config.Admin.Commands.heal, nTable.source)) end
                    })
                    RageUI.Checkbox(AdminMenu:freezeByState(nTable.playerFreeze), nil, nTable.playerFreeze, {}, {
                        onChecked = function()
                            if not nTable.fonda then
                                nTable.playerFreeze = true
                                ExecuteCommand("freeze "..nTable.source)
                            end
                        end,
                        onUnChecked = function()
                            if not nTable.fonda then
                                nTable.playerFreeze = false
                                ExecuteCommand("unfreeze "..nTable.source)
                            end
                        end
                    })
                    if nTable.Ata ~= false then
                        RageUI.Button("Retirer la Limite Physique (ATA)", nil, {}, (StaffHasPerm("ATA")), {
                            onSelected = function()
                                TriggerServerEvent("ata:server:staff:updateNoCane", nTable.source, 0)
                                nTable.Ata = false
                            end,
                            onActive = function()
                                if nTable.Ata then
                                    RageUI.Info("Info ATA", {"Temps restant"}, {tostring(nTable.Ata) .." Minutes"})
                                end
                            end
                        })
                    else
                        RageUI.Button("Mettre une Limite Physique (ATA)", nil, {}, (StaffHasPerm("ATA")), {
                            onSelected = function()
                                local time = tonumber(voltre.fct.input("Temps (1-30 min)"))
                                if time and time >= 1 and time <= 30 then
                                    TriggerServerEvent("ata:server:staff:updateNoCane", nTable.source, time)
                                    nTable.Ata = time
                                else
                                    ESX.ShowNotification("Temps invalide (1-30)")
                                end
                            end
                        })
                    end
                    if (StaffHasPerm("INSTANCE")) then
                        RageUI.Button("Gérer l'instance", "Voir/Modifier le bucket du joueur", {}, (not nTable.fonda), {
                            onSelected = function()
                                ESX.TriggerServerCallback("voltre:staff:getPlayerInstance", function(result) 
                                    nTable.SelectedPlayers.instance = result
                                end, nTable.source)
                            end
                        }, sub_Player_Instance)
                    end
                    if nTable.inProperty then
                        RageUI.Button("Sortir de la propriété", "Force le joueur à sortir", {}, (not nTable.fonda), {
                            onSelected = function() TriggerServerEvent("voltre:properties:forceExitProperty", nTable.source) end
                        })
                    end                    
                    if nTable.SelectedPlayers.havegfpack then
                        RageUI.Button("⚠️ Vérifier Pack Graphique", "~r~Pack détecté comme non-RP", {RightBadge = RageUI.BadgeStyle.Alert}, true, {
                            onSelected = function() TriggerServerEvent("voltre:staff:verifpackrp", nTable.source) end
                        })
                    else
                        RageUI.Button("Vérifier Pack Graphique", nil, {}, true, {
                            onSelected = function() TriggerServerEvent("voltre:staff:verifpackrp", nTable.source) end
                        })
                    end
                end)

                RageUI.Collapsible("Inventaire & Économie", nil, true, function()
                    if (StaffHasPerm("OPEN_INV")) then
                        RageUI.Button("Ouvrir l'inventaire", nil, {}, (not nTable.fonda), {
                            onSelected = function()
                                ESX.TriggerServerCallback('voltre:admin:getPlayerInventory', function(inv, loadout)
                                    cachedInvData[nTable.selectIdUnique] = { inventory = inv or {}, loadout = loadout or {} }
                                end, nTable.selectIdUnique)
                            end
                        }, sub_Player_Inventory)
                        
                        RageUI.Button("Modifier le poids max", nil, {}, (not nTable.fonda), {
                            onSelected = function()
                                local newWeight = voltre.fct.input("Nouveau poids :")
                                if newWeight then TriggerServerEvent("voltre:staff:updateplayerWeight", nTable.source, newWeight) end
                            end
                        })
                    end
                    RageUI.List("Donner (Give)", {"Argent Liquide", "Argent Banque", "Argent Sale", "Permis Arme", "Permis Conduire"}, nTable.List, nil, {}, true, {
                        onListChange = function(Index) nTable.List = Index end,
                        onSelected = function(Index)
                            if Index == 1 and StaffHasPerm("GIVE_MONEY") then -- Liquide
                                local amount = tonumber(voltre.fct.input("Montant ?"))
                                if amount then TriggerServerEvent("AdminMenu:giveMoneyCash", nTable.source, amount) end

                            elseif Index == 2 and StaffHasPerm("GIVE_MONEY") then -- Banque
                                local amount = tonumber(voltre.fct.input("Montant ?"))
                                if amount then TriggerServerEvent("AdminMenu:giveMoneyBank", nTable.source, amount) end

                            elseif Index == 3 and StaffHasPerm("GIVE_MONEY") then -- Sale
                                local amount = tonumber(voltre.fct.input("Montant ?"))
                                if amount then TriggerServerEvent("AdminMenu:giveMoneyBlack", nTable.source, amount) end

                            elseif Index == 4 and StaffHasPerm("GIVE_WEAPON_LICENSE") then -- PPA
                                TriggerServerEvent("AdminMenu:giveLicence", nTable.source, "weapon")

                            elseif Index == 5 and StaffHasPerm("GIVE_DRIVE_LICENSE") then -- Permis
                                TriggerServerEvent("AdminMenu:giveLicence", nTable.source, "drive")
                            end
                        end
                    })
                    if (StaffHasPerm("GIVE_ITEM")) then
                        RageUI.Button("Donner un Item", nil, {RightLabel = ESX.Config("serverColor")..""}, true, {
                            onSelected = function()
                                ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
                                    RageUI.OpenItemGrid({
                                        items = items,
                                        title = "Donner un Item",
                                        mode = "item",
                                        callback = function(data)
                                            voltre.fct.inputCb("Nombre d'items à give", function(amount)
                                                if amount ~= nil and tonumber(amount) then
                                                    TriggerServerEvent("AdminMenu:giveItem", nTable.source, data.name, data.label, tonumber(amount))
                                                else
                                                    ESX.ShowNotification("Montant Invalide")
                                                end
                                            end)
                                        end
                                    })
                                end, false)
                            end
                        })
                    end
                    if (StaffHasPerm("GIVE_WEAPON")) then
                        RageUI.Button("Donner une Arme", nil, {RightLabel = ESX.Config("serverColor")..""}, true, {
                            onSelected = function()
                                ESX.TriggerServerCallback("AdminMenu:getWeapon", function(weapons)
                                    RageUI.OpenItemGrid({
                                        items = weapons,
                                        title = "Donner une Arme",
                                        mode = "weapon",
                                        callback = function(data)
                                            local Description = ""
                                            if ESX.ContribWeapon(data.name) then
                                                Description = "Ceci est une arme permanante"
                                            end
                                            local Options = {}
                                            if (StaffHasPerm("GIVE_WEAPON_BOUTIQUE")) then
                                                Options = voltre.fct.input2("Configuration de l'arme", true, {
                                                    {type = 'input', label = 'Nom de l\'arme', description = 'Le nom afficher de l\'arme', required = true, min = 1, max = 20, default=data.label},
                                                    {type = 'input', label = 'Description de l\'arme', description = 'La description de l\'arme', required = false, min = 1, max = 100, default=Description},
                                                    {type = 'checkbox', label = 'Numero de serie', default = true},
                                                    {type = 'checkbox', label = 'Arme Permanente'},
                                                }, false)
                                            else
                                                Options = voltre.fct.input2("Configuration de l'arme", true, {
                                                    {type = 'input', label = 'Nom de l\'arme', description = 'Le nom afficher de l\'arme', required = true, min = 1, max = 20, default=data.label},
                                                    {type = 'input', label = 'Description de l\'arme', description = 'La description de l\'arme', required = false, min = 1, max = 100, default=Description},
                                                    {type = 'checkbox', label = 'Numero de serie', default = true},
                                                }, false)
                                            end
                                            if Options == nil or Options[1] == nil then return end
                                            TriggerServerEvent("AdminMenu:giveWeapon", nTable.source, data.name, 250, Options)
                                        end
                                    })
                                end, false)
                            end
                        })
                    end
                    if (StaffHasPerm("WIPE")) then
                        RageUI.List("Wipe (Réinitialiser)", nTable.wipeList, nTable.List2, "~r~Action irréversible", {}, not nTable.fonda, {
                            onListChange = function(Index) nTable.List2 = Index end,
                            onSelected = function(Index)
                                if Index == 1 then -- Inv
                                    if voltre.fct.confirm("Wipe inventaire ?") then TriggerServerEvent("AdminMenu:clearPlayerInv", nTable.source) end
                                elseif Index == 2 then -- Armes
                                    if voltre.fct.confirm("Wipe armes ?") then TriggerServerEvent("AdminMenu:clearPlayerWeapon", nTable.source) end
                                elseif Index == 3 then -- Vehicules
                                    if voltre.fct.confirm("Wipe véhicules ?") then TriggerServerEvent("AdminMenu:clearPlayerVeh", nTable.source) end
                                elseif Index == 4 then -- Total
                                    if voltre.fct.confirm("WIPE TOTAL ?") then TriggerServerEvent("AdminMenu:wipe", nTable.source) end
                                end
                            end
                        })
                    end
                end)
                RageUI.Collapsible("Carrière & Véhicules", nil, true, function()
                    if (StaffHasPerm("SETJOB")) then
                        RageUI.Button("Définir le Métier (Setjob)", nil, {RightLabel = ""}, true, {
                            onSelected = function()
                                ESX.TriggerServerCallback('AdminMenu:getAllJobs', function(allJobs) nTable.allJobs = allJobs end)
                            end
                        }, sub_Player_SetJob)
                    end
                    if (StaffHasPerm("OPEN_GARAGE")) then
                        RageUI.Button("Voir le Garage", nil, {RightLabel = ""}, (not nTable.fonda), {
                            onSelected = function()
                                ESX.TriggerServerCallback("voltre:staff:getplayerVeh", function(result1, result2, result3)
                                    nTable.SelectedPlayers.Garage = {result1, result2, result3}
                                end, nTable.source)
                            end
                        }, sub_Player_Garage)
                    end
                    if (StaffHasPerm("GIVE_GARAGE_VEH")) then
                        RageUI.Button("Donner un Véhicule (Garage)", "Ajoute directement au garage", {RightLabel = ESX.Config("serverColor")..""}, true, {
                            onSelected = function()
                                if not nTable._vehicleList then
                                    nTable._vehicleList = {}
                                    local models = GetAllVehicleModels()
                                    for _, model in ipairs(models) do
                                        local displayName = GetDisplayNameFromVehicleModel(model)
                                        local label = GetLabelText(displayName)
                                        if label == "NULL" or label == "" then label = model end
                                        table.insert(nTable._vehicleList, { name = model, label = label })
                                    end
                                    table.sort(nTable._vehicleList, function(a, b) return a.label < b.label end)
                                end
                                RageUI.OpenItemGrid({
                                    items = nTable._vehicleList,
                                    title = "Donner un Véhicule",
                                    mode = "vehicle",
                                    callback = function(data)
                                        local vehModel = data.name
                                        local targetPos = GetEntityCoords(PlayerPedId(nTable.source))
                                        local hash = GetHashKey(vehModel)
                                        if IsModelValid(hash) then
                                            ESX.Game.SpawnVehicle(vehModel, targetPos, 90.0, function(vehicle)
                                                table.insert(nTable.vehicleSell, vehicle)
                                                TaskWarpPedIntoVehicle(PlayerPedId(nTable.source), vehicle, -1)
                                                SetModelAsNoLongerNeeded(vehModel)
                                                local plaque = AdminMenu:CreatePlate()
                                                local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
                                                vehicleProps.plate = plaque
                                                SetVehicleNumberPlateText(vehicle, plaque)
                                                TriggerServerEvent("AdminMenu:giveGarageVeh", vehicleProps, nTable.source, GetDisplayNameFromVehicleModel(vehModel))
                                            end)
                                        else
                                            ESX.ShowNotification("Modèle invalide !")
                                        end
                                    end
                                })
                            end
                        })
                    end
                end)
            end
        end)

        RageUI.IsVisible(sub_Player_InfoRP, function()
            RageUI.Button("Prenom : "..nPlayer[nTable.selectIdUnique].firstname.."~s~", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nPlayer[nTable.selectIdUnique].firstname)
                end
            })
            RageUI.Button("Nom : "..nPlayer[nTable.selectIdUnique].lastname.."~s~", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nPlayer[nTable.selectIdUnique].lastname)
                end
            })
            RageUI.Button("Date de naissance : "..nPlayer[nTable.selectIdUnique].dateofbirth.."~s~", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nPlayer[nTable.selectIdUnique].dateofbirth)
                end
            })
            RageUI.Button("Job : "..nTable.job.label.."~s~ ("..nTable.job.name..")", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.job.label)
                end
            })
            RageUI.Button("Job Grade : "..nTable.job.grade_label.."~s~ ("..nTable.job.grade..")", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.job.grade_label)
                end
            })
            RageUI.Button("Job2 : "..nTable.job2.label.."~s~ ("..nTable.job2.name..")", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.job2.label)
                end
            })
            RageUI.Button("Job2 Grade : "..nTable.job2.grade_label.."~s~ ("..nTable.job2.grade..")", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.job2.grade_label)
                end
            })
            RageUI.Button("Argent liquide : "..nTable.cash.."$", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.cash)
                end
            })
            RageUI.Button("Argent en banque : "..nTable.bank.."$", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.bank)
                end
            })
            RageUI.Button("Argent sale"..nTable.black.."$", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.black)
                end
            })
        end)
        RageUI.IsVisible(sub_Player_InfoHRP, function()
            RageUI.Button("Pseudo : "..nTable.name, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.name)
                end
            })
            RageUI.Button("ID Temporaire : "..nTable.source, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.source)
                end
            })
            RageUI.Button("ID Unique : "..nTable.idunique, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.idunique)
                end
            })
            RageUI.Button(""..nTable.identifier.."", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.identifier)
                end
            })
            RageUI.Button("Rang : "..AdminMenu:rankTable(nTable.group).."~s~ ("..nTable.group..")", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.group)
                end
            })
            RageUI.Button("AFK Points : "..nPlayer[nTable.selectIdUnique].afk_point.."~s~", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nPlayer[nTable.selectIdUnique].afk_point)
                end
            })
            if nPlayer[nTable.selectIdUnique].vip == true then
                labelvip = "Oui" else labelvip = "Non" end
            RageUI.Button("VIP : "..labelvip.."~s~", nil, {}, true, {
                onSelected = function()
                    
                end
            })
        end)

        RageUI.IsVisible(sub_Player_Give_Items, function()
            if nTable.FiltreItem == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom de l'item à rechercher")
                        if input ~= nil and input ~= "" then
                            nTable.FiltreItem = input
                        end
                    end
                })
            else
                RageUI.Button("Arrêter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreItem = nil
                    end
                })
            end        
            RageUI.Line()
            for id, items in pairs(nTable.items) do
                if nTable.FiltreItem ~= nil then
                    if string.find(string.lower(items.name), nTable.FiltreItem) or string.find(string.lower(items.label), nTable.FiltreItem) then
                        RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                            onSelected = function()
                                voltre.fct.inputCb("Nombre d'item à give",function(amount) 
                                    if amount ~= nil then
                                        
                                        TriggerServerEvent("AdminMenu:giveItem", nTable.source, items.name, items.label, tonumber(amount))
                                    else
                                        ESX.ShowNotification("Montant Invalide")
                                    end
                                end)
                            end
                        })
                    end
                else
                    RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                        onSelected = function()
                            voltre.fct.inputCb("Nombre d'item à give",function(amount) 
                                if amount ~= nil then
                                    
                                    TriggerServerEvent("AdminMenu:giveItem", nTable.source, items.name, items.label, tonumber(amount))
                                else
                                    ESX.ShowNotification("Montant Invalide")
                                end
                            end)
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(sub_Player_Garage, function()
            if nTable.SelectedPlayers.Garage == nil then
                return RageUI.Separator("Chargement du garage")
            end
            RageUI.List("Filtre(s) :", {'Aucun','Entreprise','Gang/Organisation','Boutique'}, nTable.List, nil, {}, true, {
                onListChange = function(Index)
                    nTable.List = Index;
                end
            })
            if RechercheVoltrePlayerGarage == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Plaque/Model/Nom du véhicule")
                        if not input then return end
                        RechercheVoltrePlayerGarage = string.lower(input)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        RechercheVoltrePlayerGarage = nil
                    end
                })
            end
            if nTable.List == 1 then
                for k,v in pairs(nTable.SelectedPlayers.Garage) do
                    for i,x in pairs(v) do
                        if RechercheVoltrePlayerGarage ~= nil then
                            if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                                local rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                                if x.boutique == true then
                                    rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                    boutiquelabel = "Oui"
                                end
                                if x.boutique == nil or x.boutique == false then
                                    rightBadgeBoutique = {}
                                    boutiquelabel = "Non"
                                end
                                RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                    onSelected = function()
                                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                                        if result ~= true then return end

                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                        nTable.SelectedPlayers.Garage[k][i] = nil
                                    end
                                })
                            end
                        else
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                    TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                    end
                end
            elseif nTable.List == 2 then
                for i,x in pairs(nTable.SelectedPlayers.Garage[2]) do
                    if RechercheVoltrePlayerGarage ~= nil then
                        if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur de supprimer ce véhicule ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                    else
                        local rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                        if x.boutique == true then
                            rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                            boutiquelabel = "Oui"
                        end
                        if x.boutique == nil or x.boutique == false then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                        end
                        RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                            onSelected = function()

                            end
                        })
                    end
                end
            elseif nTable.List == 3 then
                for i,x in pairs(nTable.SelectedPlayers.Garage[3]) do
                    if RechercheVoltrePlayerGarage ~= nil then
                        if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                    else
                        local rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                        if x.boutique == true then
                            rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                            boutiquelabel = "Oui"
                        end
                        if x.boutique == nil or x.boutique == false then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                        end
                        RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                            onSelected = function()

                            end
                        })
                    end
                end
            elseif nTable.List == 4 then
                for k,v in pairs(nTable.SelectedPlayers.Garage) do
                    for i,x in pairs(v) do
                        if RechercheVoltrePlayerGarage ~= nil then
                            if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or  string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                                local rightBadgeBoutique = {}
                                local boutiquelabel = "Non"
                                if x.boutique == true then
                                    rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                    boutiquelabel = "Oui"
                                else
                                    goto continue
                                end
                                if x.boutique == nil or x.boutique == false then
                                    rightBadgeBoutique = {}
                                    boutiquelabel = "Non"
                                    goto continue
                                end
                                RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                    onSelected = function()
                                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                                        if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                        nTable.SelectedPlayers.Garage[k][i] = nil
                                    end
                                })
                            end
                        else
                            local rightBadgeBoutique = {}
                            local boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            else
                                goto continue
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                                goto continue
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                        ::continue::
                    end
                end
            end
        end)
        
        RageUI.IsVisible(sub_Player_Instance, function()
            while nTable.SelectedPlayers.instance == nil do 
                return RageUI.Separator("Chargement du joueur") 
            end
            local instanceLabel = "Inconnu"
            local instanceNumber = 0

            if nTable.SelectedPlayers.instance and type(nTable.SelectedPlayers.instance) ~= "number" then
                instanceLabel = nTable.SelectedPlayers.instance.label
                instanceNumber = nTable.SelectedPlayers.instance.number or 0
            else
                instanceNumber =  nTable.SelectedPlayers.instance or 0
            end

            if instanceLabel ~= nil then
                RageUI.Separator("Instance du joueur : "..instanceLabel.." ("..instanceNumber..")")
            else
                local name = Config.Instance.GetName(instanceNumber)
                if name then
                    RageUI.Separator("Instance du joueur : "..name.." ("..instanceNumber.." - Custom) ")
                else
                    RageUI.Separator("Instance du joueur : "..instanceNumber.." (Custom) ")
                end
            end
            for k,v in pairs(Config.Instance.list) do
                RageUI.Button(k.." - "..v, "", {RightLabel = instanceNumber == k and "Oui" or "Non"}, true, {
                    onSelected = function()
                        TriggerServerEvent("voltre:staff:setInstance", nTable.source, k)
                        instanceNumber = k
                        nTable.SelectedPlayers.instance.number = k
                    end
                })
            end
            RageUI.Button("Instance custom", nil, {}, true, {
                onSelected = function()
                    local result = voltre.fct.input("Veuillez entrer le numero de l'instance")
                    if result == nil then return end
                    TriggerServerEvent("voltre:staff:setInstance", nTable.source, result)
                    instanceNumber = result
                    nTable.SelectedPlayers.instance.number = k
                end
            })
        end)

        RageUI.IsVisible(sub_Player_Inventory, function()
            if nTable.source ~= nil then
                RageUI.Button("Argent liquide "..ESX.Config("serverColor")..nPlayer[nTable.selectIdUnique].cash.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_MONEY") and nPlayer[nTable.selectIdUnique].cash > 0), {
                    onSelected = function()
                        local amount = voltre.fct.input("Combien d'argent liquide voulez-vous retirer ?")
                        if amount and tonumber(amount) then
                            TriggerServerEvent("voltre:staff:player:removemoney", nTable.source, "cash", tonumber(amount))
                        else
                            ESX.ShowNotification("Veuillez sélectionner un montant valide")
                        end
                    end
                })
                RageUI.Button("Argent en banque "..ESX.Config("serverColor")..nPlayer[nTable.selectIdUnique].bank.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_MONEY") and nPlayer[nTable.selectIdUnique].bank > 0), {
                    onSelected = function()
                        local amount = voltre.fct.input("Combien d'argent en banque voulez-vous retirer ?")
                        if amount and tonumber(amount) then
                            TriggerServerEvent("voltre:staff:player:removemoney", nTable.source, "bank", tonumber(amount))
                        else
                            ESX.ShowNotification("Veuillez sélectionner un montant valide")
                        end
                    end
                })
                RageUI.Button("Argent sale "..ESX.Config("serverColor")..nPlayer[nTable.selectIdUnique].black.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_MONEY") and nPlayer[nTable.selectIdUnique].black > 0), {
                    onSelected = function()
                        local amount = voltre.fct.input("Combien d'argent sale voulez-vous retirer ?")
                        if amount and tonumber(amount) then
                            TriggerServerEvent("voltre:staff:player:removemoney", nTable.source, "dirtycash", tonumber(amount))
                        else
                            ESX.ShowNotification("Veuillez sélectionner un montant valide")
                        end
                    end
                })                
                RageUI.Line()
                local invCache = cachedInvData[nTable.selectIdUnique]
                if invCache and invCache.inventory then
                    for k,v in pairs(invCache.inventory) do
                        if v.count > 0 then
                            if ESX.GetItemLabel(v.name) == nil then
                                v.label = v.name
                            else
                                v.label = ESX.GetItemLabel(v.name)
                            end
                            local metadata = ""
                            if v.metadata ~= nil then
                                metadata = json.encode(v.metadata)
                            end
                            RageUI.Button(v.count.."X"..v.label.." ("..v.name..")", "Metadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_ITEM")), {
                                onSelected = function()
                                    voltre.fct.inputCb("Combien voulez vous retirer de "..v.label.."",function(amount) 
                                        if amount ~= nil then
                                            
                                            TriggerServerEvent("voltre:staff:removeplayeritem", nTable.source, amount, v.name, v.label)
                                            
                                        else
                                            ESX.ShowNotification("Veuiller décrire un montant valide")
                                        end
                                    end);
                                end
                            })
                        end
                    end
                else
                    RageUI.Separator("Chargement...")
                end
                RageUI.Line()
                if invCache and invCache.loadout then
                    for i = 1, #invCache.loadout do
                        if not invCache.loadout[i].label ~= nil then
                            invCache.loadout[i].label = invCache.loadout[i].name
                        end
                        local metadata = ""
                        if invCache.loadout[i].metadata ~= nil then
                            metadata = json.encode(invCache.loadout[i].metadata)
                        end
                        local weaponLabel = ESX.GetWeaponLabel(invCache.loadout[i].name) or ""
                        RageUI.Button("1X"..weaponLabel, "Metadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_WEAPON")), {
                            onSelected = function()
                                local Options = voltre.fct.input2("Que voulez-vous faire ?", true, {
                                    {
                                        type = 'select', label = 'Que voulez-vous faire ?', default = 1, description="", options = {
                                            {value = 1, label = "Retirer l'arme"},
                                            {value = 2, label = "Réparer l'arme"}
                                        }
                                    }
                                })
                                if Options == nil or Options[1] == nil then return end
                                if Options[1] == "1" then
                                    local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer retirer cette arme ?")
                                    if result ~= true then return end
                                    TriggerServerEvent("voltre:staff:removeplayerweapon", nTable.source, invCache.loadout[i].name, weaponLabel)
                                elseif Options[1] == "2" then
                                    TriggerServerEvent("voltre:staff:repairweapon", nTable.source, invCache.loadout[i].name, weaponLabel)
                                else
                                    local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer retirer cette arme ?")
                                    if result ~= true then return end
                                    TriggerServerEvent("voltre:staff:removeplayerweapon", nTable.source, invCache.loadout[i].name, weaponLabel)
                                end
                            end
                        })
                    end
                end
            else
                RageUI.Separator(ESX.Config("serverColor").."Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)

        RageUI.IsVisible(subMenu7, function()
            if nTable.source ~= nil then
                RageUI.Button("Temps de bannissement", nil, {RightLabel = finalBanTime}, true, {
                    onSelected = function()
                        banTime = voltre.fct.input("Temps de ban en jours | 0~s~ = BAN perm")
                        if banTime ~= nil then
                            finalBanTime = ESX.Config("serverColor")..banTime.."~s~ jour(s)"
                            sendbanTime = tonumber(banTime)
                            nTable.banTimeOk = true
                        end
                    end
                })
                RageUI.Button("Raison du bannissement", nil, {}, nTable.banTimeOk, {
                    onSelected = function()
                        banReason = voltre.fct.input("Raison du bannissement")
                        if banReason ~= nil then
                            finalBanReason = "~y~Raison :"..banReason
                            nTable.banReasonOk = true
                        end
                    end
                })
                if nTable.banReasonOk then
                    RageUI.Separator(finalBanReason)
                    RageUI.Line()
                    RageUI.Button("Valider le bannissement", ESX.Config("serverColor").."Après cette action vous ne pourrais plus revinir en arrière", {RightBadge = RageUI.BadgeStyle.Alert}, true, {
                        onSelected = function()
                                --ExecuteCommand(("sqlban %s %s %s"):format(nTable.source, tonumber(banTime), banReason))
                                
                                TriggerServerEvent("AdminMenu:ban", nTable.source, sendbanTime, banReason, "ws")
                                nTable.banReasonOk = false
                                nTable.banTimeOk = false
                        end
                    })
                end
            else
                RageUI.Separator(ESX.Config("serverColor").."Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)
        
        RageUI.IsVisible(sub_Player_History_Sanctions, function()
                RageUI.List("Filtre(s) : ", nTable.histoSanction, nTable.List, nil, {}, true, {
                    onListChange = function(Index)
                        nTable.List = Index;
                    end
                })
                RageUI.Line()
                if nTable.List == 1 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "JAIL" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 2 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "WARN" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 3 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "Kick" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 4 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "BAN" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                end
        end)

        RageUI.IsVisible(sub_Player_Give_Weapons, function()
            if nTable.FiltreWeapon == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom de l'arme a rechercher")
                        if input ~= nil and input ~= "" then
                            nTable.FiltreWeapon = string.lower(input)
                        end
                    end
                })   
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreWeapon = nil
                    end
                })
            end
            RageUI.Line()
            for k, v in pairs(nTable.weapons) do
                if nTable.FiltreWeapon ~= nil then
                    if string.find(string.lower(v.label), nTable.FiltreWeapon) or string.find(string.lower(v.name), nTable.FiltreWeapon) then
                        RageUI.Button(v.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                            onSelected = function()
                                local Description = ""
                                if ESX.ContribWeapon(v.name) then
                                    Description = "Ceci est une arme permanante"
                                end
                                local Options = {}
                                if (StaffHasPerm("GIVE_WEAPON_BOUTIQUE")) then
                                    Options = voltre.fct.input2("Configuration de l'arme", true, {
                                        {type = 'input', label = 'Nom de l\'arme', description = 'Le nom afficher de l\'arme', required = true, min = 1, max = 20, default=v.label},
                                        {type = 'input', label = 'Description de l\'arme', description = 'La description de l\'arme', required = false, min = 1, max = 100, default=Description},
                                        --{type = 'checkbox', label = 'Arme temporaire (Arrive Prochainement)'},
                                        --{type = 'date', label = 'Date de suppression (Arrive Prochainement)', description="Vide si l\'arme n\'est pas temporaire",icon = {'far', 'calendar'}, default = true, format = "DD/MM/YYYY HH:MM:SS"},
                                        {type = 'checkbox', label = 'Numero de serie', default = true},
                                        {type = 'checkbox', label = 'Arme Permanente'},
                                    }, false)
                                else
                                    Options = voltre.fct.input2("Configuration de l'arme", true, {
                                        {type = 'input', label = 'Nom de l\'arme', description = 'Le nom afficher de l\'arme', required = true, min = 1, max = 20, default=v.label},
                                        {type = 'input', label = 'Description de l\'arme', description = 'La description de l\'arme', required = false, min = 1, max = 100, default=Description},
                                        --{type = 'checkbox', label = 'Arme temporaire (Arrive Prochainement)'},
                                        --{type = 'date', label = 'Date de suppression (Arrive Prochainement)', description="Vide si l\'arme n\'est pas temporaire",icon = {'far', 'calendar'}, default = true, format = "DD/MM/YYYY HH:MM:SS"}
                                        {type = 'checkbox', label = 'Numero de serie', default = true},
                                    }, false)
                                end
                                if Options == nil or Options[1] == nil then return end
                                TriggerServerEvent("AdminMenu:giveWeapon", nTable.source, v.name, 250, Options)
                            end
                        })
                    end
                else
                    RageUI.Button(v.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                        onSelected = function()
                            local Description = ""
                            if ESX.ContribWeapon(v.name) then
                                Description = "Ceci est une arme permanante"
                            end
                            local Options = {}
                            if (StaffHasPerm("GIVE_WEAPON_BOUTIQUE")) then
                                Options = voltre.fct.input2("Configuration de l'arme", true, {
                                    {type = 'input', label = 'Nom de l\'arme', description = 'Le nom afficher de l\'arme', required = true, min = 1, max = 20, default=v.label},
                                    {type = 'input', label = 'Description de l\'arme', description = 'La description de l\'arme', required = false, min = 1, max = 100, default=Description},
                                    --{type = 'checkbox', label = 'Arme temporaire (Arrive Prochainement)'},
                                    --{type = 'date', label = 'Date de suppression (Arrive Prochainement)', description="Vide si l\'arme n\'est pas temporaire",icon = {'far', 'calendar'}, default = true, format = "DD/MM/YYYY HH:MM:SS"},
                                    {type = 'checkbox', label = 'Numero de serie', default = true},
                                    {type = 'checkbox', label = 'Arme Permanente'},
                                }, false)
                            else
                                Options = voltre.fct.input2("Configuration de l'arme", true, {
                                    {type = 'input', label = 'Nom de l\'arme', description = 'Le nom afficher de l\'arme', required = true, min = 1, max = 20, default=v.label},
                                    {type = 'input', label = 'Description de l\'arme', description = 'La description de l\'arme', required = false, min = 1, max = 100, default=Description},
                                    --{type = 'checkbox', label = 'Arme temporaire (Arrive Prochainement)'},
                                    --{type = 'date', label = 'Date de suppression (Arrive Prochainement)', description="Vide si l\'arme n\'est pas temporaire",icon = {'far', 'calendar'}, default = true, format = "DD/MM/YYYY HH:MM:SS"}
                                    {type = 'checkbox', label = 'Numero de serie', default = true},
                                }, false)
                            end
                            TriggerServerEvent("AdminMenu:giveWeapon", nTable.source, v.name, 250, Options)
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(subMenu11, function()
            if nTable.source ~= nil then
                if not nTable.jailFinish then
                    RageUI.Button("Durée de jail :", nil, {RightLabel = finalJailTime}, true, {
                        onSelected = function()
                            jailTime = voltre.fct.input("Temps en minutes de jail")
                            if jailTime ~= nil then
                                finalJailTime = "~r~"..jailTime.."~s~ minute(s)"
                                nTable.jailTimeOk = true
                            end
                        end
                    })
                    RageUI.Button("Raison du Jail :", nil, {}, nTable.jailTimeOk, {
                        onSelected = function()
                            jailReason = voltre.fct.input("Raison du jail")
                            if jailReason ~= nil then
                                nTable.jailReasonOk = true
                                finalJailReason = "~y~Raison ~s~: "..jailReason
                            end
                        end
                    })
                    if nTable.jailReasonOk then
                        RageUI.Separator(finalJailReason)
                        RageUI.Line()
                        RageUI.Button("Envoyer le joueur en jail", nil, {RightBadge = RageUI.BadgeStyle.Alert}, true, {
                            onSelected = function()
                                
                                ExecuteCommand(("jail %s %s %s"):format(nTable.idunique, jailTime, jailReason))
                                --TriggerServerEvent("AdminMenu:jail", nTable.source, jailTime, jailReason, GetPlayerName(PlayerId()))
                                nTable.jailFinish = true
                            end
                        })
                    end
                else
                    RageUI.Separator("~r~Le joueur a bien été mis en jail")
                    RageUI.Button("Revinir en arrière", nil, {}, true, {
                        onSelected = function()
                            nTable.jailFinish = false
                            nTable.jailReasonOk = false
                            nTable.jailFinish = false
                            finalJailReason = ""
                            finalJailTime = ""
                        end
                    }, sub_Players)
                end
            else
                RageUI.Separator("~r~Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Player_SetJob, function()
            if jobsearch ~= nil then
                RageUI.Button("~s~Annuler la recherche", nil, {RightLabel = ""}, true, {
                    onSelected = function()
                        jobsearch = nil
                    end
                })
            else
                RageUI.Button("Rechercher un metier", nil, {RightLabel = ""}, true, {
                    onSelected = function()
                        jobsearch = voltre.fct.input("Nom du metier")
                        if jobsearch ~= nil then
                            jobsearch = string.lower(jobsearch)
                        end
                    end
                })
            end
            RageUI.Line()
            if jobsearch ~= nil then
                for k, v in pairs(nTable.allJobs) do
                    if string.find(string.lower(v.LabelSociety), jobsearch) then
                        RageUI.Button(v.LabelSociety, nil, {RightLabel = ESX.Config("serverColor").."Grades"}, true, {
                            onSelected = function()
                                societyName = v.NameSociety
                                societyLabel = v.LabelSociety
                                ESX.TriggerServerCallback("AdminMenu:getJobsGrades", function(grade)
                                    nTable.allGrades = grade
                                end, v.NameSociety)
                            end
                        }, sub_Player_SetJob_Grades)
                    end
                end
            else
                for k, v in pairs(nTable.allJobs) do
                    RageUI.Button(v.LabelSociety, nil, {RightLabel = ESX.Config("serverColor").."Grades"}, true, {
                        onSelected = function()
                            societyName = v.NameSociety
                            societyLabel = v.LabelSociety
                            ESX.TriggerServerCallback("AdminMenu:getJobsGrades", function(grade)
                                nTable.allGrades = grade
                            end, v.NameSociety)
                        end
                    }, sub_Player_SetJob_Grades)
                end
            end
        end)
        RageUI.IsVisible(sub_Player_SetJob_Grades, function()
            RageUI.Separator("Job sélectionné : ~b~" .. societyLabel)
            for k, v in pairs(nTable.allGrades) do
                RageUI.Button(v.gradeLabel, nil, {RightLabel = "~b~Attribuer"}, true, {
                    onSelected = function()
                        local job12 = voltre.fct.input("Type de job", true, {
                            {type = 'select', label = 'Type de job : ', default = "1", description="Veuillez choisir légal ou illégal",
                            options = {
                                {value="1", label="Légal"},
                                {value="2", label="Illégal"}
                            }}
                        })
                        print(job12, type(job12))
                        if tostring(job12) == "1" then
                            ExecuteCommand(("%s %s %s %s"):format(Config.Admin.Commands.setjob, nTable.idunique, societyName, v.gradeJob))
                            print(Config.Admin.Commands.setjob, nTable.idunique, societyName, v.gradeJob)
                        elseif tostring(job12) == "2" then
                            ExecuteCommand(("%s %s %s %s"):format(Config.Admin.Commands.setjob2, nTable.idunique, societyName, v.gradeJob))
                            print(Config.Admin.Commands.setjob2, nTable.idunique, societyName, v.gradeJob)
                        else
                            ESX.ShowNotification("~r~Veuillez sélectionner un type de job valide.")
                        end
                    end
                })
            end
        end)        
        RageUI.IsVisible(sub_Reports, function()
            RageUI.Checkbox("Cacher les reports pris en charge", nil, nTable.hidetaken, {}, {
                onChecked = function()
                    nTable.hidetaken = true
                    
                end,
                onUnChecked = function()
                    nTable.hidetaken = false
                end
            })
            RageUI.Line()
            for k, v in pairs(nTable.reportList) do
                if v.streamer then
                    if v.takeby == "Personne" then
                        RageUI.Button("Report #"..v.uniqueId.." ("..v.nom..") | ❌", 
                        "Le report a été pris par Personne \nRaison : "..v.args, 
                        {RightLabel = "Prioritaire /!\\"}, true, {
                            onActive = function()
                                RageUI.Info("Information du report", {
                                    "ID de l'auteur :",
                                    "ID Unique de l'auteur :",
                                    "Raison :",
                                    "",
                                    "Créé il y a~s~ :", 
                                }, {
                                    ESX.Config("serverColor")..v.id,
                                    ESX.Config("serverColor")..v.idu,
                                    ESX.Config("serverColor")..v.args,
                                    "",
                                    ESX.Config("serverColor")..v.timeElapsed[1].." minute(s)"
                                })
                            end,
                            onSelected = function()
                                selectedReport = tonumber(v.id)
                                idUniqueReport = v.idu
                                iddureport = v.uniqueId
                                reportRaison = v.args
                                reportName = v.nom
                                nTable.taken = v.taken
                                reporttakeby = v.takeby
                            end
                        }, sub_Report)
                    else
                        if nTable.hidetaken == false then
                            RageUI.Button("Report #"..v.uniqueId.." ("..v.nom..") | ✅ "..v.takeby, 
                            "Le report a été pris par "..v.nom.." \nRaison : "..v.args, 
                            {RightLabel = ""}, true, {
                                onActive = function()
                                    RageUI.Info("Information du report", {
                                        "ID de l'auteur :",
                                        "ID Unique de l'auteur :",
                                        "Raison :",
                                        "",
                                        "Créé il y a~s~ :", 
                                    }, {
                                        ESX.Config("serverColor")..v.id,
                                        ESX.Config("serverColor")..v.idu,
                                        ESX.Config("serverColor")..v.args,
                                        "",
                                        ESX.Config("serverColor")..v.timeElapsed[1].." minute(s)"
                                    })
                                end,
                                onSelected = function()
                                    selectedReport = tonumber(v.id)
                                    idUniqueReport = v.idu
                                    iddureport = v.uniqueId
                                    reportRaison = v.args
                                    reportName = v.nom
                                    nTable.taken = v.taken
                                    reporttakeby = v.takeby
                                end
                            }, sub_Report)
                        end
                    end
                end
            end
            for k, v in pairs(nTable.reportList) do
                if v.streamer then goto continue end
                if v.takeby == "Personne" then
                    RageUI.Button("Report #"..v.uniqueId.." ("..v.nom..") | ❌", 
                    "Le report a été pris par Personne \nRaison : "..v.args, 
                    {RightLabel = ""}, true, {
                        onActive = function()
                            RageUI.Info("Information du report", {
                                "ID de l'auteur :",
                                "ID Unique de l'auteur :",
                                "Raison :",
                                "",
                                "Créé il y a~s~ :", 
                            }, {
                                ESX.Config("serverColor")..v.id,
                                ESX.Config("serverColor")..v.idu,
                                ESX.Config("serverColor")..v.args,
                                "",
                                ESX.Config("serverColor")..v.timeElapsed[1].." minute(s)"
                            })
                        end,
                        onSelected = function()
                            selectedReport = tonumber(v.id)
                            idUniqueReport = v.idu
                            iddureport = v.uniqueId
                            reportRaison = v.args
                            reportName = v.nom
                            nTable.taken = v.taken
                            reporttakeby = v.takeby
                        end
                    }, sub_Report)
                else
                    if nTable.hidetaken == false then
                        RageUI.Button("Report #"..v.uniqueId.." ("..v.nom..") | ✅ "..v.takeby, 
                        "Le report a été pris par "..v.nom.." \nRaison : "..v.args, 
                        {RightLabel = ""}, true, {
                            onActive = function()
                                RageUI.Info("Information du report", {
                                    "ID de l'auteur :",
                                    "ID Unique de l'auteur :",
                                    "Raison :",
                                    "",
                                    "Créé il y a~s~ :", 
                                }, {
                                    ESX.Config("serverColor")..v.id,
                                    ESX.Config("serverColor")..v.idu,
                                    ESX.Config("serverColor")..v.args,
                                    "",
                                    ESX.Config("serverColor")..v.timeElapsed[1].." minute(s)"
                                })
                            end,
                            onSelected = function()
                                selectedReport = tonumber(v.id)
                                idUniqueReport = v.idu
                                iddureport = v.uniqueId
                                reportRaison = v.args
                                reportName = v.nom
                                nTable.taken = v.taken
                                reporttakeby = v.takeby
                            end
                        }, sub_Report)
                    end
                end
                ::continue::
            end
        end)

        RageUI.IsVisible(sub_Settings_Vehicle, function()
            RageUI.Button("Supprimer le véhicule", nil, {}, true, {
                onActive = function ()
                    ClosetVehWithDisplay()
                end,
                onSelected = function()
                    local veh, dist = ESX.Game.GetClosestVehicle()
                    if dist < 10 then
                        ESX.Game.DeleteVehicle(veh)
                       -- DeleteEntity(veh)
                    end
                end
            })
            RageUI.Button('Supprimer véhicule (zone)', nil, {}, true, {
                onSelected = function()
                    local input = tonumber(voltre.fct.input("Indiquer la zone (10-100)"))
                    if not input then
                        return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                    end
            
                    if input < 10 or input > 100 then
                        return ESX.ShowNotification("~r~La zone doit être entre 10 et 100")
                    end
            
                    local vehicles = ESX.Game.GetVehiclesInArea(PlayerState.coords, input)
            
                    for _, vehicle in ipairs(vehicles) do
                        if DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle) then
                            ESX.Game.DeleteVehicle(vehicle)
                            DeleteEntity(vehicle)
                        end
                    end
                end
            })
            
            RageUI.Button('Réparer le véhicule (zone)', nil, {}, true, {
                onSelected = function()
                    local input = tonumber(voltre.fct.input("Indiquer la zone (10-100)"))
                    if not input then
                        return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                    end
            
                    if input < 10 or input > 100 then
                        return ESX.ShowNotification("~r~La zone doit être entre 10 et 100")
                    end
            
                    local vehicles = ESX.Game.GetVehiclesInArea(PlayerState.coords, input)
            
                    for _, v in pairs(vehicles) do
                        SetVehicleFixed(v)
                        SetVehicleDeformationFixed(v)
                        SetVehicleDirtLevel(v, 0.0)
                        SetVehicleEngineHealth(v, 1000.0)
                    end
            
                    ESX.ShowNotification(('Vous avez réparé ~b~%s~s~ véhicule(s)'):format(#vehicles))
                end
            })            
                RageUI.Button('Réparer le véhicule', nil, {}, true, {
                    onActive = function()
                        ClosetVehWithDisplay()
                    end,
                    onSelected = function()
                        local veh = ESX.Game.GetClosestVehicle(PlayerState.coords)
                        if not (veh) then
                            ESX.ShowNotification('🚨 Aucun véhicule au alentours')
                        else
                            SetVehicleFixed(veh)
                            SetVehicleDeformationFixed(veh)
                            SetVehicleDirtLevel(veh, 0.0)
                            SetVehicleEngineHealth(veh, 1000.0)
                        end
                    end
                })
                RageUI.Button("Nettoyer le véhicule", nil, {}, true, {
                    onActive = function()
                        ClosetVehWithDisplay()
                    end,
                    onSelected = function()
                        local veh = ESX.Game.GetClosestVehicle(PlayerState.coords)
                        if not (veh) then
                            ESX.ShowNotification('🚨 Aucun véhicule au alentours')
                        else
                            SetVehicleDirtLevel(veh, 0.0)
                        end
                    end
                })
                --[[RageUI.Button('Freeze/Unfreeze le véhicule', nil, {}, true, {
                    onActive = function()
                        ClosetVehWithDisplay()
                    end,
                    onSelected = function()
                        local veh = ESX.Game.GetClosestVehicle(PlayerState.coords)
                        if not (veh) then
                            ESX.ShowNotification('🚨 Aucun véhicule au alentours')
                        else
                            TriggerServerEvent('voltre:admin:freezeVehicle', NetworkGetNetworkIdFromEntity(veh))
                        end
                    end
                })]]
                RageUI.Button('Retourner le véhicule', nil, {}, true, {
                    onActive = function()
                        ClosetVehWithDisplay()
                    end,
                    onSelected = function()
                        local veh = ESX.Game.GetClosestVehicle(PlayerState.coords)
                        if not (veh) then
                            ESX.ShowNotification('🚨 Aucun véhicule au alentours')
                        else
                            SetEntityCoords(veh, GetEntityCoords(veh))
                        end
                    end
                })
        end)
        RageUI.IsVisible(sub_Settings_Other, function()
            RageUI.Collapsible("Actions Zone", nil, false, function()
                RageUI.Button('Message de Zone', nil, {}, true, {
                    onSelected = function()
                        local input = tonumber(voltre.fct.input("Indiquer la zone (10-100)"))
                        if not input then
                            return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                        end

                        if input < 10 or input > 100 then
                            return ESX.ShowNotification("~r~La zone doit être entre 10 et 100")
                        end

                        local input2 = voltre.fct.input("Indiquer le message")
                        if not input2 or input2 == "" then
                            return ESX.ShowNotification("~r~Le message ne peut pas être nul")
                        end

                        local players = ESX.Game.GetPlayersServerIdsInArea(PlayerState.coords, input)

                        Citizen.CreateThread(function()
                            Citizen.Wait(500)
                            for _, v in pairs(players) do
                                TriggerServerEvent("voltre:staff:messageplayer", v, input2)
                            end
                        end)
                    end
                })

                RageUI.Button('Heal de Zone', nil, {}, true, {
                    onSelected = function()
                        local input = tonumber(voltre.fct.input("Indiquer la zone (10-100)"))
                        if not input then
                            return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                        end

                        if input < 10 or input > 100 then
                            return ESX.ShowNotification("~r~La zone doit être entre 10 et 100")
                        end

                        ExecuteCommand("healall "..input)
                    end
                })

                RageUI.Button("Revive de zone", nil, {}, true, {
                    onSelected = function()
                        local input = tonumber(voltre.fct.input("Indiquer la zone (10-100)"))
                        if not input then
                            return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                        end

                        if input < 10 or input > 100 then
                            return ESX.ShowNotification("~r~La zone doit être entre 10 et 100")
                        end

                        ExecuteCommand("reviver "..input)
                    end
                })

                RageUI.Button("Limité physiquement de zone", nil, {}, true, {
                    onSelected = function()
                        local radius = tonumber(voltre.fct.input("Nombre de mètres"))
                        local time = tonumber(voltre.fct.input("Temps de la limite physique"))
                        if radius and time then
                            local plyinzone = ESX.Game.GetClosestPlayerInRadius(GetEntityCoords(PlayerPedId()), radius)

                            for _, v in pairs(plyinzone) do
                                TriggerServerEvent("ata:server:staff:updateNoCane", v.id, time)
                            end
                        else
                            ESX.ShowNotification("🚨 Veuillez entrer des valeurs valides !")
                        end
                    end
                })
            end)
            RageUI.Collapsible("Véhicules", nil, true, function()
                RageUI.Button('Faire apparaître un véhicule', nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Indiquer le nom du véhicule")
                        if not input or input == "" then
                            return ESX.ShowNotification("~r~Le nom ne peut pas être nul")
                        end

                        local model = GetHashKey(input)
                        if not IsModelValid(model) then
                            return ESX.ShowNotification("🚨 Ce modèle n'existe pas")
                        end

                        ExecuteCommand(("car %s"):format(input))
                    end
                })

                RageUI.Button('Faire apparaître un véhicule sur un joueur', nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Indiquer le nom du véhicule")
                        if not input or input == "" then
                            return ESX.ShowNotification("~r~Le nom ne peut pas être nul")
                        end

                        local model = GetHashKey(input)
                        if not IsModelValid(model) then
                            return ESX.ShowNotification("🚨 Ce modèle n'existe pas")
                        end

                        ExecuteCommand(("car %s"):format(input))
                    end
                })

                if (StaffHasPerm("GIVE_GARAGE_VEH")) then
                    RageUI.Button("Attribuer un véhicule", nil, {}, true, {
                        onSelected = function()

                        end
                    }, sub_Settings_Other_GiveVehicle)
                end

                if (StaffHasPerm("CUSTOM_VEHICLE")) then
                    RageUI.Button("Ouvrir le menu Mécano", nil, {}, PlayerState.isInVehicle, {
                        onSelected = function()
                            RageUI.CloseAll()
                            Wait(100)
                            TriggerEvent("voltre:openMenuCustom-staff")
                        end
                    })
                end
            end)
            RageUI.Collapsible("Inventaire", nil, true, function()
                if (StaffHasPerm("LISTE_ITEMS_ARMES")) then
                    RageUI.Button("Liste des Items/Armes (Inventaire)", nil, {}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            ExecuteCommand("itemlist")
                        end
                    })
                end

                if (StaffHasPerm("LISTE_ITEMS_ARMES")) then
                    RageUI.Button("Liste des Items", nil, {}, true, {
                        onSelected = function()

                        end
                    }, gestionItems)
                end

                if (StaffHasPerm("GESTION_BUILDER")) then
                    RageUI.Button('Créer un Items', nil, {}, true, {
                        onSelected = function()
                        end
                    }, sub_Settings_Other_CreateItem)
                end

                if (StaffHasPerm("LISTE_ITEMS_ARMES")) then
                    RageUI.Button("Coffre Staff", "Permet de stocker des armes/items", {}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            ExecuteCommand("staffchest")
                        end
                    })
                end

                RageUI.Button("Debug un protect coffre", "Cette option est utils si un coffre ne peut plus s'ouvrir (A utiliser uniquement si c'est le cas)", {}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback("voltre:getProtectedCoffre", function(result)
                            if result == nil then return end
                            local optionlist = {}
                            for k,v in pairs(result) do
                                table.insert(optionlist, {value=k,label=k.." - U"..v.id.." Date: "..v.date})
                            end

                            local result2 = voltre.fct.input("Votre choix", true, {
                                {type = 'select', label = 'Qu\'elle protect coffre voulez vous debug ?',options=optionlist},})
                            if result2 == nil then return end
                            TriggerServerEvent("voltre:staff:debugCoffre", result2)
                        end)
                    end
                })
            end)
            RageUI.Collapsible("Affichage Carte", nil, true, function()
                if (StaffHasPerm("GARAGEBLIPS")) then
                    RageUI.Checkbox("Afficher les garages (map)", nil, nTable.garageblip, {}, {
                        onChecked = function()
                            ExecuteCommand("garagepos")
                            nTable.garageblip = true
                        end,
                        onUnChecked = function()
                            ExecuteCommand("garagepos")
                            nTable.garageblip = false
                        end
                    })
                end

                if (StaffHasPerm("GANGBLIPS")) then
                    RageUI.Checkbox("Afficher les gangs (map)", nil, nTable.gangblip, {}, {
                        onChecked = function()
                            ExecuteCommand("gangpos")
                            nTable.gangblip = true
                        end,
                        onUnChecked = function()
                            ExecuteCommand("gangpos")
                            nTable.gangblip = false
                        end
                    })
                end

                if (StaffHasPerm("GANGBLIPS")) then
                    RageUI.Checkbox("Afficher Lieux Illégal (map)", nil, nTable.illegalBlips, {}, {
                        onChecked = function()
                            nTable.illegalBlips = true
                            showIllegalBlips()
                        end,
                        onUnChecked = function()
                            nTable.illegalBlips = false
                            showIllegalBlips()
                        end
                    })
                end
            end)
            RageUI.Collapsible("Confort Staff", nil, true, function()
                if (StaffHasPerm("CHANGE_TENU")) then
                    RageUI.List("Tenue staff", nTable.tenueListe, nTable.List6, nil, {}, true, {
                        onListChange = function(Index)
                            nTable.List6 = Index
                        end,

                        onSelected = function(Index)
                            if Index == 1 then
                                AdminMenu:tenueStaff(true, group)
                                nTable.staffTenu = true
                            elseif Index == 2 then
                                ESX.ShowNotification("~r~Attention, n'utilisez pas votre menu staff sans tenue")
                                AdminMenu:tenueStaff(false, group)
                                nTable.staffTenu = false
                            end
                        end
                    })
                end

                if (StaffHasPerm("INFINITE_MAX_WEIGHT")) then
                    RageUI.Checkbox("Poid maximum infini", nil, nTable.infiniteMaxWeight, {}, {
                        onChecked = function()
                            nTable.infiniteMaxWeight = true
                            TriggerServerEvent('voltre:admin:desactivateInfiteMaxWeight')
                            Wait(1500)
                            TriggerServerEvent('Voltre:ChangeWeightInventory', PlayerState.playerSex, 'vnobag')
                        end,
                        onUnChecked = function()
                            nTable.infiniteMaxWeight = false
                            TriggerServerEvent('voltre:admin:desactivateInfiteMaxWeight')
                            Wait(1500)
                            TriggerServerEvent('Voltre:ChangeWeightInventory', PlayerState.playerSex, 'vnobag')
                        end
                    })
                end

                if (StaffHasPerm("PED")) then
                    RageUI.Button("Liste des peds", nil, {}, true, {}, sub_Settings_Other_Peds)
                end
            end)
            RageUI.Collapsible("Admin & Dev", nil, true, function()
                if (StaffHasPerm("WIPE")) and not (Showcase and Showcase.IsEnabled()) then
                    RageUI.Button("Wipe Avancé", nil, {RightLabel = ESX.Config("serverColor").."BÊTA"}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("voltre:staff:getInfoForUsersTable", function(result)
                                nTable.tableUsers = result
                            end)
                        end
                    }, sub_Settings_Other_AdvancedWipe)
                end

                if (StaffHasPerm("DEV")) then
                    RageUI.Button("Outils développement", nil, {}, true, {
                        onSelected = function()
                        end
                    }, sub_DevTools)
                end
            end)
        end)
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe, function()
            RageUI.Info("Information Wipe Avancé", {"Compétences require :", "Dangerosité :", "Comment ça fonctionne ?","", "Le script effectuera un wipe de toutes les données", "correspondant aux critères que vous avez définis.", "Cela signifie que les informations saisies (noms, id, ...)", "seront comparées à chaque profil utilisateur.", "Si elles correspondent, les données associées", "seront supprimées."}, {"Formation wipe~s~", "~r~7~s~/10", "","", "", "", "", "", "", ""})
            RageUI.Button("Appliquer", nil, {Color = {BackgroundColor = {0, 200, 0, 100}}}, true, {
                onSelected = function()
                    TriggerServerEvent("voltre:staff:wipetableUsers", ChangedValueUsersTable, nTable.onlyALLWeapon)
                end
            })
            RageUI.Button("Réinitialiser", nil, {Color = {BackgroundColor = {255, 0, 0, 50}}}, true, {
                onSelected = function()
                    ChangedValueUsersTable = {}
                end
            })
            for k,v in pairs(nTable.tableUsers) do
                if nTable.blTableUsers[v.Field] == true then
                    goto continue
                end
                if string.find(v.Type, "int") then
                    local number = string.match(v.Type, "%d+")
                    nTable.tableUsers[k].maxValue = tonumber(string.rep('9', number))
                    v.maxValue = tonumber(string.rep('9', number))
                    v.type = "int"
                elseif string.find(v.Type, "varchar") then
                    local number = string.match(v.Type, "%d+")
                    nTable.tableUsers[k].maxValue = number
                    v.maxValue = number
                    v.type = "varchar"
                else
                    nTable.tableUsers[k].maxValue = 0
                    v.maxValue = 9999999999999
                    v.type = v.Type
                end

                local valeurActuelle = ChangedValueUsersTable[k] or "Vide"
                if type(valeurActuelle) == "table" then valeurActuelle = json.encode(valeurActuelle) end
                local DescriptionActuelle = ""
                if ChangedValueUsersTable[k] == nil then
                    DescriptionActuelle = "\n\n[Entré] Modifier et Activer"
                else
                    DescriptionActuelle = "\n\n[Entré] Désactiver"
                end
                RageUI.Button(v.Field.." ("..v.Type..")", "Valeur Actuelle: ".. valeurActuelle .. DescriptionActuelle, {RightLabel = ChangedValueUsersTable[k] == nil and "❌" or "✅"}, true, {
                    onSelected = function()
                        if v.Field == "loadout" then
                            if ChangedValueUsersTable[k] == nil then
                                ChangedValueUsersTable[k] = {}
                                SelectedK = k
                                RageUI.Visible(sub_Settings_Other_AdvancedWipe, false)
                                RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_1, true)
                            else
                                ChangedValueUsersTable[k] = nil
                            end
                        elseif v.Field == "inventory" then
                            if ChangedValueUsersTable[k] == nil then
                                ChangedValueUsersTable[k] = {}
                                SelectedK = k
                                RageUI.Visible(sub_Settings_Other_AdvancedWipe, false)
                                RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_2, true)
                            else
                                ChangedValueUsersTable[k] = nil
                            end
                        else
                            if ChangedValueUsersTable[k] == nil then
                                local newValue = voltre.fct.input("Veuillez definir la nouvelle valeur")
                                if v.type == "int" then
                                    newValue = tonumber(newValue)
                                    if newValue > v.maxValue then return ESX.ShowNotification("❌ Veuillez noter un nombre correct (Max: "..v.maxValue..")") end
                                elseif v.type == "varchar" then
                                    if #newValue > tonumber(v.maxValue) then 
                                        ESX.ShowNotification("❌ Veuillez noter une valeur correct (Max: "..v.maxValue..")") 
                                        return 
                                    end
                                else
                                    
                                end 
                                ChangedValueUsersTable[k] = newValue
                            else
                                ChangedValueUsersTable[k] = nil
                            end
                        end
                    end,
                    onActive = function()
                        if IsControlJustPressed(0, 54) then
                            
                        end
                    end
                })
                ::continue::
            end
        end)

        -- Loadout
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe_sub_1, function()
            RageUI.Button("Ajouter une arme", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("AdminMenu:getWeapon", function(weapons)
                        nTable.weapons = weapons
                    end, false)
                end
            }, sub_Settings_Other_AdvancedWipe_sub_11)
            RageUI.Button("Retirer une arme", nil, {}, true, {}, sub_Settings_Other_AdvancedWipe_sub_12)
            if nTable.onlyALLWeapon == 1 then tempDescription = "L'armements des joueurs doit correspondre exactement aux armes préciser ci-dessus et aucune autres" end
            if nTable.onlyALLWeapon == 2 then tempDescription = "L'armements des joueurs doit avoir une des armes préciser ci-dessus" end
            if nTable.onlyALLWeapon == 3 then tempDescription = "L'armements des joueurs doit avoir toutes les armes préciser ci-dessus et/ou peut en avoir d'autre" end
            RageUI.List("Armement correspondre à", {"Toutes les armes", "Une des armes", "Toutes les armes et/ou +"}, nTable.onlyALLWeapon, tempDescription, {}, true, {
                onListChange = function(Index)
                    nTable.onlyALLWeapon = Index;
                end
            })
            RageUI.Button("Confirmer", nil, {Color = {BackgroundColor = {0, 200, 0, 150}}}, true, {
                onSelected = function()
                    RageUI.GoBack()
                end
            })
        end)
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe_sub_11, function()
            if nTable.FiltreWeapon == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        voltre.fct.inputCb("Nom de l'arme a rechercher",function(data) 
                            if data ~= nil then
                                nTable.FiltreWeapon = string.lower(data)
                            end
                        end)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreWeapon = nil
                    end
                })
            end
            RageUI.Line()
            for k, v in pairs(nTable.weapons) do
                for i,x in pairs(ChangedValueUsersTable[SelectedK]) do if x.name == v.name then goto continue end end
                if nTable.FiltreWeapon ~= nil then
                    if string.find(string.lower(v.label), nTable.FiltreWeapon) or string.find(string.lower(v.name), nTable.FiltreWeapon) then
                        RageUI.Button(v.label, nil, {}, true, {
                            onSelected = function()
                                table.insert(ChangedValueUsersTable[SelectedK], {name = v.name, label = v.label})
                            end
                        })
                    end
                else
                    RageUI.Button(v.label, nil, {}, true, {
                        onSelected = function()
                            table.insert(ChangedValueUsersTable[SelectedK], {name = v.name, label = v.label})
                        end
                    })
                end
                ::continue::
            end
        end)
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe_sub_12, function()
            if nTable.FiltreWeapon == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        voltre.fct.inputCb("Nom de l'arme a rechercher",function(data) 
                            if data ~= nil then
                                nTable.FiltreWeapon = string.lower(data)
                            end
                        end)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreWeapon = nil
                    end
                })
            end
            RageUI.Line()
            for k, v in pairs(ChangedValueUsersTable[SelectedK]) do
                if nTable.FiltreWeapon ~= nil then
                    if string.find(string.lower(v.label), nTable.FiltreWeapon) or string.find(string.lower(v.name), nTable.FiltreWeapon) then
                        RageUI.Button(v.label, nil, {}, true, {
                            onSelected = function()
                                table.remove(ChangedValueUsersTable[SelectedK], k)
                            end
                        })
                    end
                else
                    RageUI.Button(v.label, nil, {}, true, {
                        onSelected = function()
                            table.remove(ChangedValueUsersTable[SelectedK], k)
                        end
                    })
                end
                ::continue::
            end
        end)

        -- Inventory
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe_sub_2, function()
            RageUI.Button("Ajouter un item", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
                        nTable.items = items
                    end, false)
                end
            }, sub_Settings_Other_AdvancedWipe_sub_21)
            RageUI.Button("Retirer un item", nil, {}, true, {}, sub_Settings_Other_AdvancedWipe_sub_22)
            if nTable.onlyALLItems == 1 then tempDescription = "L'inventaire des joueurs doit correspondre exactement aux items préciser ci-dessus et aucun autres" end
            if nTable.onlyALLItems == 2 then tempDescription = "L'inventaire des joueurs doit avoir un des items préciser ci-dessus" end
            if nTable.onlyALLItems == 3 then tempDescription = "L'inventaire des joueurs doit avoir tous les items préciser ci-dessus et/ou peut en avoir d'autre" end
            RageUI.List("Inventaire correspond à", {"Tous les items", "Un des items", "Tous les items et/ou +"}, nTable.onlyALLItems, tempDescription, {}, true, {
                onListChange = function(Index)
                    nTable.onlyALLItems = Index;
                end
            })
            RageUI.Button("Confirmer", nil, {Color = {BackgroundColor = {0, 200, 0, 150}}}, true, {
                onSelected = function()
                    RageUI.GoBack()
                end
            })
        end)
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe_sub_21, function()
            if nTable.FiltreItem == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom de l'item a rechercher")
                        if input ~= nil and input ~= "" then
                            nTable.FiltreItem = string.lower(input)
                        end
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreItem = nil
                    end
                })
            end
            RageUI.Line()
            for k, v in pairs(nTable.items) do
                for i,x in pairs(ChangedValueUsersTable[SelectedK]) do if x.name == v.name then goto continue end end
                if nTable.FiltreItem ~= nil then
                    if string.find(string.lower(v.label), nTable.FiltreItem) or string.find(string.lower(v.name), nTable.FiltreItem) then
                        RageUI.Button(v.label, nil, {}, true, {
                            onSelected = function()
                                table.insert(ChangedValueUsersTable[SelectedK], {name = v.name, label = v.label})
                            end
                        })
                    end
                else
                    RageUI.Button(v.label, nil, {}, true, {
                        onSelected = function()
                            table.insert(ChangedValueUsersTable[SelectedK], {name = v.name, label = v.label})
                        end
                    })
                end
                ::continue::
            end
        end)
        RageUI.IsVisible(sub_Settings_Other_AdvancedWipe_sub_22, function()
            if nTable.FiltreWeapon == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        voltre.fct.inputCb("Nom de l'arme a rechercher",function(data) 
                            if data ~= nil then
                                nTable.FiltreWeapon = string.lower(data)
                            end
                        end)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreWeapon = nil
                    end
                })
            end
            RageUI.Line()
            for k, v in pairs(ChangedValueUsersTable[SelectedK]) do
                if nTable.FiltreWeapon ~= nil then
                    if string.find(string.lower(v.label), nTable.FiltreWeapon) or string.find(string.lower(v.name), nTable.FiltreWeapon) then
                        RageUI.Button(v.label, nil, {}, true, {
                            onSelected = function()
                                table.remove(ChangedValueUsersTable[SelectedK], k)
                            end
                        })
                    end
                else
                    RageUI.Button(v.label, nil, {}, true, {
                        onSelected = function()
                            table.remove(ChangedValueUsersTable[SelectedK], k)
                        end
                    })
                end
                ::continue::
            end
        end)


        RageUI.IsVisible(sub_Settings_Personal, function()
            RageUI.Checkbox("Noclip", nil, nTable.noclip, {}, {
                onChecked = function()
                    ToggleNoClipMode()
                    nTable.noclip = true
                end,
                onUnChecked = function()
                    ToggleNoClipMode()
                    nTable.noclip = false
                end
            })
            RageUI.Checkbox("Gamertag", "Vous pouvez récuperer l'id temporaire avec la commande /getid *UID*.", nTable.gamerTag, {}, {
                onChecked = function()
                    TriggerServerEvent("voltre:admin:demanderefreshallplayerforme")
                    if nTable.gamerTagAdvanced then
                        showNames(true)
                        nTable.gamerTag = true
                        nTable.gamerTagAdvanced = false
                    else
                        showNames(true)
                        nTable.gamerTag = true
                    end
                end,
                onUnChecked = function()
                    showNames(false)
                    nTable.gamerTag = false
                end
            })
            if nTable.gamerTag then
                RageUI.Checkbox("Gamertag Avancés", nil, nTable.gamerTag2, {}, {
                    onChecked = function()
                        nTable.gamerTag2 = true
                    end,
                    onUnChecked = function()
                        nTable.gamerTag2 = false
                    end
                })
            end
            if (StaffHasPerm("BLIPS")) then
                RageUI.Checkbox("Blips Joueurs", nil, nTable.blipActive, {}, {
                    onChecked = function()
                        nTable.blipActive = true
                        TriggerServerEvent("voltre:staff:activeBlips", true)
                    end,
                    onUnChecked = function()
                        nTable.blipActive = false
                        TriggerServerEvent("voltre:staff:activeBlips", false)
                    end
                })
            end
            RageUI.Checkbox("Blips Appels de tirs", nil, nTable.tirAppels, {}, {
                onChecked = function()
                    nTable.tirAppels = true
                    ActiveTirAppel()
                end,
                onUnChecked = function()
                    nTable.tirAppels = false
                    DesactiveTirAppel()
                end
            })
            if (StaffHasPerm("STAFFGUN")) then
                --[[RageUI.Checkbox("StaffGun", nil, delGunStaffActive, {}, {
                    onChecked = function()
                        delGunStaffActive = true
                        boolStaffGun()
                    end,
                    onUnChecked = function()
                        delGunStaffActive = false
                        boolStaffGun()
                    end
                })]]
            end
            if (StaffHasPerm("OBJETS")) then
                RageUI.Checkbox("Blips Objets", nil, nTable.objets, {}, {
                    onChecked = function()
                        nTable.objets = true
                        setobject()
                    end,
                    onUnChecked = function()
                        nTable.objets = false
                        setobject()
                    end
                })
            end
            RageUI.Checkbox("Informations Reports", nil, nTable.adminHud, {}, {
                onChecked = function()
                    toggleShowReport(nTable.TypeInfo)
                end,
                onUnChecked = function()
                    toggleShowReport(nTable.TypeInfo)
                    pcall(function()
                        HideInfo()
                    end)
                end
            })
            RageUI.Checkbox("Sons des Reports", nil, nTable.notifreport, {}, {
                onChecked = function()
                    nTable.notifreport = true
                    nTable.songreport = true
                end,
                onUnChecked = function()
                    nTable.notifreport = false
                    nTable.songreport = false
                end
            })
            if (StaffHasPerm("INVINCIBLE")) then
                RageUI.Checkbox("Invincible", nil, nTable.invincible, {}, {
                    onChecked = function()
                        nTable.invincible = true
                        godMod(true)
                    end,
                    onUnChecked = function()
                        nTable.invincible = false
                        godMod(false)
                    end
                })
            end
            RageUI.Checkbox("Streamer", nil, nTable.streamer, {}, {
                onChecked = function()
                    nTable.streamer = true
                end,
                onUnChecked = function()
                    nTable.streamer = false
                end
            })
            --[[if (StaffHasPerm("SUPERJUMP")) then
                RageUI.Checkbox("Super Jump", "Vous pouvez vous faire ban par l'Anticheat (Si vous n'êtes pas WL)", nTable.superjump, {}, {
                    onChecked = function()
                        waitmax1 = 0
                        nTable.superjump = true
                        SuperJump(true)
                    end,
                    onUnChecked = function()
                        waitmax1 = 800
                        nTable.superjump = false
                        SuperJump(false)
                    end
                })
            end
            if (StaffHasPerm("SUPERJUMP")) then
                RageUI.Checkbox("No RagDoll", "Vous pouvez vous faire ban par l'Anticheat (Si vous n'êtes pas WL)", nTable.noragdol, {}, {
                    onChecked = function()
                        nTable.noragdol = true
                        SetPedCanRagdoll(PlayerPedId(), false)
                    end,
                    onUnChecked = function()
                        nTable.noragdol = false
                        SetPedCanRagdoll(PlayerPedId(), true)
                    end
                })
            end
            if (StaffHasPerm("SUPERJUMP")) then
                RageUI.Checkbox("Super Sprint", "Vous pouvez vous faire ban par l'Anticheat (Si vous n'êtes pas WL)", nTable.supersprint, {}, {
                    onChecked = function()
                        waitmax2 = 0
                        nTable.supersprint = true
                        SuperSprint(true)
                        vitessesprint = 2.50
                    end,
                    onUnChecked = function()
                        waitmax2 = 800
                        nTable.supersprint = false
                        SuperSprint(false)
                        vitessesprint = 1.00
                    end
                })
                if nTable.supersprint then
                    RageUI.Button("Changer la vitesse", "Vous pouvez vous faire ban par l'Anticheat (Si vous n'êtes pas WL)", {RightLabel=vitessesprint}, true, {
                        onSelected = function()
                            vitessesprint = tonumber(AdminMenu:input("Vitesse du sprint (0.00)", "2.55", 2, true))
                        end
                    })
                end
            end]]
        end)
        RageUI.IsVisible(sub_Settings_Other_Peds, function()
            RageUI.Button("Reprendre sont personnage", nil, {}, nTable.isPeds, {
                onSelected = function()
                    ESX.TriggerServerCallback('Voltre:esx_skin:getPlayerSkin', function(skin, jobSkin)
                        local isMale = skin.sex == 0

                        TriggerEvent('Voltre:skinchanger:loadDefaultModel', isMale, function()
                            ESX.TriggerServerCallback('Voltre:esx_skin:getPlayerSkin', function(skin)
                                TriggerEvent('Voltre:skinchanger:loadSkin', skin)
                                TriggerEvent('esx:restoreLoadout')
                            end)
                        end)
                    end)
                    nTable.isPeds = false
                end
            })
            for k, v in pairs(Config.Admin.PedList) do
                RageUI.Button(v.label, nil, {RightLabel = ESX.Config("serverColor").."Equiper"}, true, {
                    onSelected = function()
                        local player = PlayerId()
                        local hash = GetHashKey(v.model)
                        RequestModel(hash)
                        while not HasModelLoaded(hash) do Wait(100) end
                        SetPlayerModel(player, hash)
                        SetModelAsNoLongerNeeded(hash)
                        ESX.ShowNotification("Ped ~g~"..v.label.."~s~ chargé")
                        nTable.isPeds = true
                        TriggerEvent('esx:restoreLoadout')
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Settings_Other_TP, function()
            RageUI.Button("Téléportation "..ESX.Config("serverColor").."marqueur", nil, {}, true, {
                onSelected = function()
                    local plyPed = PlayerPedId()
                    local waypointHandle = GetFirstBlipInfoId(8)

                    if DoesBlipExist(waypointHandle) then
                        CreateThread(function()
                            local waypointCoords = GetBlipInfoIdCoord(waypointHandle)
                            local foundGround, zCoords, zPos = false, -500.0, 0.0

                            while not foundGround do
                                zCoords = zCoords + 10.0
                                RequestCollisionAtCoord(waypointCoords.x, waypointCoords.y, zCoords)
                                Wait(0)
                                foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, zCoords)

                                if not foundGround and zCoords >= 2000.0 then
                                    foundGround = true
                                end
                            end

                            SetPedCoordsKeepVehicle(plyPed, waypointCoords.x, waypointCoords.y, zPos)
                            ESX.ShowNotification('~g~Vous avez été téléporté avec succès !')
                        end)
                    else
                        ESX.ShowNotification('~r~Aucun~s~ marqueur n\'a été placé')
                    end
                end
            })
            RageUI.Button("Téléporter "..ESX.Config("serverColor").."ID", nil, {}, true, {
                onSelected = function()
                    local ID = voltre.fct.input("ID du joueur")
                    if ID ~= nil then
                        TriggerServerEvent("voltre:staff:teleport:id", ID)
                    else
                        ESX.ShowNotification("Veuiller renseigner un ID")
                    end
                end
            })
            RageUI.Separator("Téléportation "..ESX.Config("serverColor").."Prédéfinit ")
            for k, v in pairs(Config.Admin.PlayerTeleportList) do
                RageUI.Button(ESX.Config("serverColor")..""..v.label, nil, {}, true, {
                    onSelected = function()
                        local ped = PlayerPedId()
                        SetEntityCoords(ped, v.pos.x, v.pos.y, v.pos.z, false, false, false, false)
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Report, function()
            RageUI.Info("Report : "..iddureport, {
                "Nom de l'auteur :",
                "Description du report :",
                "ID de l'auteur :",
                "ID Unique de l'auteur :"
            }, {
                ESX.Config("serverColor")..reportName,
                ESX.Config("serverColor")..reportRaison,
                ESX.Config("serverColor")..selectedReport,
                ESX.Config("serverColor")..idUniqueReport
            })
            RageUI.Button("Prendre le report en charge", "", {}, not nTable.taken, {
                onSelected = function()
                    nTable.takenReporttt = nTable.takenReporttt + 1
                    TriggerServerEvent("AdminMenu:takeReport", selectedReport, reportName, reportRaison)
                    ExecuteCommand("goto "..idUniqueReport)
                    if not nTable.noclip then
                        ToggleNoClipMode()
                    end
                    nTable.taken = true
                end
            })
            RageUI.Button("Option Joueur", "", {}, nTable.taken, {}, sub_Report_PlayerOptions)
            RageUI.Button("Cloturer le report", "", {}, nTable.taken, {
                onSelected = function()
                    nTable.taken = false
                    TriggerServerEvent("AdminMenu:closeReport", selectedReport)
                end
            }, sub_Reports)
        end)
        RageUI.IsVisible(sub_Report_PlayerOptions, function()
            RageUI.Info("Report : "..iddureport, {
                "Nom de l'auteur :",
                "Description du report :",
                "ID de l'auteur :",
                "ID Unique de l'auteur :"
            }, {
                ESX.Config("serverColor")..reportName,
                ESX.Config("serverColor")..reportRaison,
                ESX.Config("serverColor")..selectedReport,
                ESX.Config("serverColor")..idUniqueReport
            })
                RageUI.Button("Se téléporter au joueur", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand("goto "..idUniqueReport)
                    end
            })
            RageUI.Button("Téléporter le joueur à vous", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand("bring "..idUniqueReport)
                    end
            })
            RageUI.Button("Téléporter en arrière", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand("back "..idUniqueReport)
                    end
            })
            RageUI.Line()
            RageUI.Button("Heal", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand(("%s %s"):format(Config.Admin.Commands.heal, selectedReport))
                    end
            })
            if (StaffHasPerm("REVIVE")) then
                    RageUI.Button("Revive", nil, {}, true, {
                        onSelected = function()
                            ExecuteCommand("revive "..idUniqueReport)
                        end
                    })
            end
            RageUI.Button("Envoyer un message", nil, {}, true, {
                    onSelected = function()
                        local message = voltre.fct.input("Message privé")
                        if message ~= nil then
                            ExecuteCommand(("msgstaff %s %s"):format(idUniqueReport, message))
                        else
                            ESX.ShowNotification("Veuiller décrire votre message")
                        end
                    end
            })
            RageUI.Line()
            RageUI.Button("Plus d'option", nil, {RightLabel = ">"}, true, {
                    onSelected = function()
                        for _, v in ipairs(nPlayer) do
                            if selectedReport == v.source then
                                nTable.source = v.source
                                --nTable.plrPing = v.plrPing
                                nTable.group = v.permission_group
                                nTable.name = v.name
                                nTable.job = v.job
                                nTable.job2 = v.job2
                                nTable.cash = v.cash
                                nTable.bank = v.bank
                                nTable.black = v.black
                                nTable.idunique = v.idunique
                            end
                        end
                    end
            }, sub_Report_All_PlayerOptions)
        end)

        RageUI.IsVisible(sub_Server, function()
            RageUI.Collapsible("Joueurs & Staff", nil, false, function()
                
                if (StaffHasPerm("GESTIONSTAFF")) then
                    RageUI.Button("Gestion Équipe Staff", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result, result2)
                                nTable.staffListOffline = result
                                nTable.topStaff = result2
                            end)
                        end
                    }, sub_Server_Staffs)
                end

                if (StaffHasPerm("SETJOB")) then
                    RageUI.Button("Liste des Métiers/Organisations", "Pour setjob ou voir les grades", {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('AdminMenu:getAllJobs', function(allJobs)
                                nTable.allJobs = allJobs
                            end)
                        end
                    }, sub_Server_Jobs)
                end

                if (StaffHasPerm("DEV")) then
                    RageUI.Button("Liste des Joueurs en Farm", nil, {Voltre = {id = "staff-plyfarmlist", LoadingOnSelect = 500, description = "Chargement de la liste..."}}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("voltre:staff:getPlayerFarmList", function(result) 
                                nTable.PlyInFarm = result
                            end)
                        end
                    }, sub_Server_PlayersInFarming)
                    
                    RageUI.Button("Gestion des Streamers", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("voltre:getConntectedStreamer", function(result, data) 
                                nTable.StreamerConnected = result
                                nTable.StreamerList = data
                            end)
                        end
                    }, sub_Server_Streamers)
                end

                if (StaffHasPerm("ATA")) then
                    RageUI.Button("Liste des Joueurs en ATA", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("voltre:getAta", function(result) 
                                nTable.AllAta = result
                            end)
                        end
                    }, sub_Server_PlayersATA)
                end
            end)
            RageUI.Collapsible("Légal & Économie", nil, true, function()
                if (StaffHasPerm("GESTION_BUILDER")) then
                    RageUI.Button("Gestion Entreprises", "Gérer les patrons, les comptes...", {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                                nTable.Entreprises = data
                                nTable.Entreprises2 = data2
                            end)
                        end
                    }, sub_Server_Companies)

                    RageUI.Button("Gestion des Propriétés", "Gérer les maisons achetables", {}, true, {
                        onSelected = function() end
                    }, sub_Server_Properties)
                end

                if (StaffHasPerm("GESTION_BOUTIQUE")) then
                    RageUI.Button("Gestion Boutique", "Historique et attributions", {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('voltre:nightmarket:isActive', function(active)
                                nightMarketActive = active
                            end)
                        end
                    }, sub_Server_Boutique)
                end
            end)
            RageUI.Collapsible("Illégal & Criminalité", nil, true, function()
                
                if (StaffHasPerm("GESTION_BUILDER")) then
                    RageUI.Button('Gestion Groupes Illégaux', "Gestion des gangs/orga illégales", {}, true, {}, sub_Server_Factions)
                    
                    RageUI.Button('Gestion Territoires', nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("territories:getTerritoriesData", function(data)
                                nTable.territories = data
                                createTerritoryData.pnj = {}
                                RageUI.Visible(sub_Server_Territories, true)
                            end)
                        end
                    })

                    RageUI.Button('Gestion Laboratoires', "Système de production", {}, true, {
                        onSelected = function() end
                    }, sub_Server_Laboratories)

                    RageUI.Button("Gestion Braquages", "Superette, Banque, etc.", {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("voltre:staff:hacker", function(result, result2, result3)
                                nTable.DemandeBraquage = result
                                nTable.DemandeBraquageAttente = result2
                                nTable.BraquageBrinks = result3
                            end)
                        end
                    }, sub_Server_Robbery)

                    -- Ancien système gardé au cas où
                    RageUI.Button("Gestion des drogues (Legacy)", "Ancien système (récolte/traitement)", {}, true, {
                        onSelected = function() end
                    }, sub_Server_Drugs)
                end

                if (StaffHasPerm("ZONEGF_GESTION")) then
                    RageUI.Button("Gestion Zone Gunfight", nil, {}, true, {
                        onSelected = function() end
                    }, sub_Server_GunFightZones)
                end
            end)
            RageUI.Collapsible("Monde & Véhicules", nil, true, function()

                -- Partie Environnement / Builder
                RageUI.Separator("Environnement")

                if (StaffHasPerm("GESTION_BUILDER")) then
                    RageUI.Button('Gestion Météo', nil, {}, true, {}, sub_Server_Weather)
                    
                    RageUI.Button('Gérer les portes (Doorlock)', nil, {}, true, {
                        onSelected = function()
                            ExecuteCommand("doorlock")
                            RageUI.CloseAll()
                        end
                    })
                    
                    RageUI.Button("Gestion Ascenseurs", nil, {}, true, {}, sub_Server_Elevators)
                    RageUI.Button('Gestion SafeZone', nil, {}, true, {}, sub_Server_Safezones)

                    RageUI.Button("Builder Activités Farm", "Créer un point de farm sur la map", {}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            ExecuteCommand(Config.Admin.BuilderCommand.farmingsbuilder)
                        end
                    })
                end

                if (StaffHasPerm("OBJETS")) then
                    RageUI.Button("Liste des Objets (Props)", nil, {}, true, {}, sub_Server_Props)
                end

                -- Partie Véhicules
                RageUI.Separator("Véhicules")

                if (StaffHasPerm("VEHICLEMONDE")) then
                    RageUI.Button("Liste des Véhicules (Monde)", "Véhicules sortis sur la map", {}, true, {}, sub_Server_World_Vehicles)
                    RageUI.Button('Créer un véhicule fictif', nil, {}, true, {}, sub_Server_World_Vehicles_Create)
                end

                if (StaffHasPerm("GESTION_BUILDER")) then
                    RageUI.Button('Base de données Véhicules', "Liste de tous les véhicules achetés (plaque)", {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getOwnedVehList", function(result)
                                nTable.vehList = result
                            end)
                        end
                    }, sub_Server_OwnedVehicles)

                    RageUI.Button("Gestion Garages", nil, {}, true, {}, sub_Server_Garages)
                end
            end)
            RageUI.Collapsible("Communication", nil, true, function()

                if (StaffHasPerm("ANNONCE")) then
                    RageUI.Button('Gestion Annonces', nil, {}, true, {
                        onSelected = function() end
                    }, sub_Server_Announce)
                end

                if (StaffHasPerm("VIDEO")) then
                    RageUI.Button('Gestion Vidéo', nil, {}, true, {
                        onSelected = function() end
                    }, sub_Server_Videos)
                end
            end)
        end)

        RageUI.IsVisible(sub_Server_Properties, function()
            RageUI.Button("Créer une propriété", nil, {}, true, {
                onSelected = function()
                    RageUI.CloseAll()
                    TriggerEvent("voltre:properties:createmenu", true)
                end
            })
            RageUI.Button("Gérer les joueurs a l'interieur.", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("voltre:properties:getAllInProperty", function(result) 
                        AllInProperty = result
                    end)
                end
            }, sub_Server_Properties_PlayersIn)
        end)
        RageUI.IsVisible(sub_Server_Properties_PlayersIn, function()
            while AllInProperty == nil do Wait(10) end
            for propertyname,players in pairs(AllInProperty) do
                RageUI.Separator(propertyname)
                for index,id in pairs(players) do
                    local player = nPlayer[id]
                    if player == nil then
                        RageUI.Button(id.." (Aucune information)", nil, {}, true, {
                            onSelected = function()
                                TriggerServerEvent("voltre:properties:forceExitProperty", id)
                            end
                        })
                    else
                        RageUI.Button(player.name.." (UID "..player.idunique..")", nil, {}, true, {
                            onSelected = function()
                                TriggerServerEvent("voltre:properties:forceExitProperty", id)
                            end
                        })
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Laboratories, function()
            RageUI.Button("Liste des Laboratoires", nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Laboratories_list)
            RageUI.Button("Ajouter un laboratoire", nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Laboratories_create)
            RageUI.Button("Gestion du marché", nil, {}, true, {
                onSelected = function()
                    
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Announce, function()
            if (StaffHasPerm("ANNONCE")) then
                RageUI.Button('Effectuer une annonce ( Publique )', nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Contenu de l'annonce")
                        if input == nil then
                            return ESX.ShowNotification("~r~L'annonce ne peut pas être nulle")
                        end

                        ExecuteCommand("annonce "..input)
                    end
                })
                if Config.GroupeHighPerm[ESX.PlayerData.group] then
                    RageUI.Button('Effectuer une annonce ( Staff )', nil, {}, true, {
                        onSelected = function()
                            local input = voltre.fct.input("Contenu de l'annonce")
                            if input == nil then
                                return ESX.ShowNotification("~r~L'annonce ne peut pas être nulle")
                            end

                            ExecuteCommand("annoncestaff "..input)
                        end
                    })
                end
                RageUI.Button('Effectuer une annonce ( Weazel News )', nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Contenu de l'annonce")
                        if input == nil then
                            return ESX.ShowNotification("~r~L'annonce ne peut pas être nulle")
                        end

                        TriggerServerEvent("VoltreCoreUI:weazelnews:sendMsg-staff", input, 7*1000, nil) -- en secondes
                        --TriggerServerEvent("ZgegFramework:weazelnews-staff:msg", input, nil)
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Server_Videos, function()
            RageUI.Button("Lancer Petite Video", nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input('URL de la video')
                    if not input or input == "" then
                        return ESX.ShowNotification("~r~L'URL n'est pas valide.")
                    end
            
                    TriggerServerEvent('youtube:syncVideo', input, 'small')
                end
            })
            RageUI.Button("Lancer Grande Video", nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input('URL de la video')
                    if not input or input == "" then
                        return ESX.ShowNotification("~r~L'URL n'est pas valide.")
                    end
            
                    TriggerServerEvent('youtube:syncVideo', input, 'large')
                end
            })                      
            RageUI.Button("Arrêter la vidéo", nil, {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir enlever la video ?")
                    if result then
                        TriggerServerEvent("youtube:stop")
                    end
                end
            })                      
        end)
        RageUI.IsVisible(sub_Server_Laboratories_create, function()
            createLaboData = createLaboData or {}
            createLaboData.id = #voltre.data.illegals.laboratories.list+1
            tempIndexLabo = tempIndexLabo or 1
            RageUI.Separator("ID du laboratoire : ~y~"..#voltre.data.illegals.laboratories.list+1)
            RageUI.Button("Position de la porte", createLaboData.coords ~= nil and "Défini" or "Pas défini", {}, true, {
                onSelected = function()
                    createLaboData.coords = PlayerState.coords
                end,
                onActive = function()
                    TriggerEvent('SHOW_IMAGE', false)
                end
            })
            RageUI.Button("Heading de sortie", createLaboData.heading ~= nil and "Défini" or "Pas défini", {}, true, {
                onSelected = function()
                    createLaboData.heading = GetEntityHeading(PlayerState.ped)
                end,
                onActive = function()
                    TriggerEvent('SHOW_IMAGE', false)
                end
            })
            inCameraPlacement = inCameraPlacement or false
            RageUI.Button("Placer la camera exterieur", createLaboData.camera ~= nil and "Défini" or "Pas défini", {}, true, {
                onSelected = function()
                    if inCameraPlacement then return end
                    inCameraPlacement = true
                    voltre.fct.game.placeProps(GetHashKey("prop_cctv_cam_01a"), function(coords, rotation)
                        Wait(500)
                        inCameraPlacement = false
                        if coords and rotation then
                            createLaboData.camera = {
                                coords = coords,
                                rotation = rotation,
                            }
                        else
                            createLaboData.camera = nil
                        end
                    end, function()
                        Wait(500)
                        inCameraPlacement = false
                        createLaboData.camera = nil
                    end)
                end,
                onActive = function()
                    TriggerEvent('SHOW_IMAGE', false)
                end
            })
            inCartonPlacement = inCartonPlacement or false
            RageUI.Button("Placer le colis de récéption", createLaboData.dropbox ~= nil and "Défini" or "Pas défini", {}, true, {
                onSelected = function()
                    if inCartonPlacement then return end
                    inCartonPlacement = true
                    voltre.fct.game.placeProps(GetHashKey("prop_elecbox_02a"), function(coords, rotation)
                        Wait(500)
                        inCartonPlacement = false
                        if coords and rotation then
                            createLaboData.dropbox = {
                                coords = coords,
                                rotation = rotation,
                            }
                        else
                            createLaboData.dropbox = nil
                        end
                    end, function()
                        Wait(500)
                        inCartonPlacement = false
                        createLaboData.dropbox = nil
                    end)
                end,
                onActive = function()
                    TriggerEvent('SHOW_IMAGE', false)
                end
            })
            --[[tempListLaboType = {}
            local i = 0
            for k,v in pairs(Config.laboratoire.type) do 
                i += 1
                tempListLaboType[i] = v.label 
            end
            tempListLaboInfo = {}
            local i = 0
            for k,v in pairs(Config.laboratoire.type) do 
                i += 1
                tempListLaboInfo[i] = v 
            end
            RageUI.List("Type du laboratoire", tempListLaboType, tempIndexLabo, nil, {}, true, {
                onListChange = function(Index)
                    tempIndexLabo = Index
                    createLaboData.type = tempListLaboInfo[tempIndexLabo].id
                end,
                onSelected = function()
                    createLaboData.type = tempListLaboInfo[tempIndexLabo].id
                end,
                onActive = function()
                    createLaboData.type = tempListLaboInfo[tempIndexLabo].id
                    RageUI.Info(
                        "Laboratoire de "..tempListLaboInfo[tempIndexLabo].label, 
                        {
                            "~s~Prix par mois : ",
                            "~s~",
                            "~s~Items : ",
                            "~s~",
                            "~s~",
                            "~s~",
                            "~s~",
                        }, 
                        {
                            ESX.Config("serverColor")..tempListLaboInfo[tempIndexLabo].price[1].."-"..tempListLaboInfo[tempIndexLabo].price[2].."$~s~",
                            "",
                            ESX.Config("serverColor")..ESX.GetItemLabel(tempListLaboInfo[tempIndexLabo].item.plant).." ("..tempListLaboInfo[tempIndexLabo].item.plant..")".."~s~",
                            ESX.Config("serverColor")..ESX.GetItemLabel(tempListLaboInfo[tempIndexLabo].item.plantdry).." ("..tempListLaboInfo[tempIndexLabo].item.plantdry..")".."~s~",
                            ESX.Config("serverColor")..ESX.GetItemLabel(tempListLaboInfo[tempIndexLabo].item.head).." ("..tempListLaboInfo[tempIndexLabo].item.head..")".."~s~",
                            ESX.Config("serverColor")..ESX.GetItemLabel(tempListLaboInfo[tempIndexLabo].item.traitement).." ("..tempListLaboInfo[tempIndexLabo].item.traitement..")".."~s~",
                            ESX.Config("serverColor")..ESX.GetItemLabel(tempListLaboInfo[tempIndexLabo].item.pooch).." ("..tempListLaboInfo[tempIndexLabo].item.pooch..")".."~s~",
                        }
                    )
                    RageUI.RenderCaissePreview(tempListLaboInfo[tempIndexLabo].image, true)
                end
            })]]

            RageUI.Button("Confirmer", nil, {Color = {BackgroundColor = {0, 150, 0, 200}}}, true, {
                onSelected = function()
                    createLaboData.type = "empty"
                    if createLaboData.coords == nil or createLaboData.heading == nil or createLaboData.camera == nil or createLaboData.dropbox == nil then return end
                    TriggerServerEvent("voltre:labo:staff:create", createLaboData.id, createLaboData)
                    RageUI.GoBack()
                end,
                onActive = function()
                    TriggerEvent('SHOW_IMAGE', false)
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Laboratories_list, function()
            RageUI.Button("Rechercher un laboratoire", nil, {}, true, {
                onSelected = function()
                    Recherche = voltre.fct.input("Que voulez-vous chercher ? (ID, Type, Owner)")
                end
            })
            if voltre.data.illegals.laboratories.list and type(voltre.data.illegals.laboratories.list) == "table" then
                for k,v in pairs(voltre.data.illegals.laboratories.list) do
                    if Recherche then
                        if string.find(v.id, string.lower(Recherche)) or string.find(v.type, string.lower(Recherche)) or string.find(v.Owner, string.lower(Recherche)) then
                            RageUI.Button(v.id.." - "..v.owner.." ("..v.type..")", "Coordonnées : "..json.encode(v.coords), {}, true, {
                                onSelected = function()
                                    SelectedLaboratoire = k
                                end
                            }, sub_Server_Laboratories_list_edit)
                        end
                    else
                        RageUI.Button(v.id.." - "..v.owner.." ("..v.type..")", "Coordonnées : "..json.encode(v.coords), {}, true, {
                            onSelected = function()
                                SelectedLaboratoire = k
                            end
                        }, sub_Server_Laboratories_list_edit)
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Laboratories_list_edit, function()
            while SelectedLaboratoire == nil do 
                return RageUI.Separator("Chargement en cours..")
            end
            local selectLabo = voltre.data.illegals.laboratories.list[SelectedLaboratoire]
            RageUI.Separator("ID du laboratoire: ~y~"..selectLabo.id)
            RageUI.Button("Se téléporter sur ce Laboratoire", nil, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerState.ped, vec3(selectLabo.coords.x, selectLabo.coords.y, selectLabo.coords.z))
                end
            })
            RageUI.Button("Modifier la position d'entrée", nil, {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir déplacer la position du laboratoire sur vous ?")
                    if result ~= true then return end
                    TriggerServerEvent("voltre:labo:staff:editPos", selectLabo.id, GetEntityCoords(PlayerPedId()))
                end
            })
            RageUI.Button("Modifier les upgrades", nil, {}, true, {
                --[[onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir modifier les updates du laboratoire ?")
                    if result ~= true then return end
                    local upgradesList = {}
                    local upgradesList2 = {}
                    for k,v in pairs(Config.laboratoire.upgrades) do
                        if (v.type ~= nil and v.type == selectLabo.type) or v.type == "all" or selectLabo.type == nil then
                            local buyed = false
                            if voltre.data.illegals.laboratories.list[selectLabo.id].upgrades then
                                buyed = true
                            end
                            if selectLabo.upgrades[k] == nil then
                                table.insert(upgradesList2, {
                                    value = k,
                                    label = v.label.." (Prix: "..v.prices.oneTime.."$)",
                                })
                            else
                                table.insert(upgradesList, {
                                    value = k,
                                    label = v.label.." (Prix: "..v.prices.oneTime.."$)",
                                })
                            end
                        end
                    end
                    local newUpgrades = voltre.fct.input("Votre choix", true, {
                        {
                            type = "multi-select",
                            label = "à supprimer :",
                            required = true,
                            options = upgradesList,
                        },
                        {
                            type = "multi-select",
                            label = "à ajouter :",
                            required = true,
                            options = upgradesList2,
                        },
                    })
                    if newUpgrades == nil then return end
                    print(json.encode(newUpgrades))
                end]]
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir modifier les updates du laboratoire ?")
                    if result ~= true then return end
                    local upgradesList = {}
                    for k,v in pairs(Config.laboratoire.upgrades) do
                        local buyed = false
                        if voltre.data.illegals.laboratories.list[selectLabo.id].upgrades and voltre.data.illegals.laboratories.list[selectLabo.id].upgrades[k] == true then
                            buyed = true
                        end
                        local areValide = false
                        if v.type == "all" or v.type == selectLabo.type then
                            areValide = true
                        end
                        upgradesList[v.index] = {
                            type = "checkbox",
                            value = k,
                            checked = buyed,
                            disabled = not areValide, 
                            label = v.label.." (Prix: "..v.prices.oneTime.."$)",
                        }
                    end
                    local newUpgrades = voltre.fct.input2("Votre choix", true, upgradesList, false)
                    if newUpgrades == nil then 
                        return 
                    end
                    NewUpgrades = {}
                    for k,v in ipairs(newUpgrades) do 
                        local upgradeData = nil
                        for k2,v2 in pairs(Config.laboratoire.upgrades) do 
                            if v2.index == k then
                                upgradeData = k2
                            end
                        end
                        if upgradeData and v == true  then
                            NewUpgrades[upgradeData] = true
                        end
                    end
                    TriggerServerEvent("voltre:labo:staff:updateUpgrade", selectLabo.id,NewUpgrades)
                end
            })
            RageUI.Button("Modifier le type", nil, {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir modifier le type du laboratoire ?")
                    if result ~= true then return end
                    local allType = {}
                    for k,v in pairs(Config.laboratoire.type) do
                        table.insert(allType, {
                            value = k,
                            label = v.label.." (Prix: "..v.price.."$)"
                        })
                    end
                    local newType = voltre.fct.input("Votre choix", true, {
                        {
                            type = "select",
                            label = "Nouveau Type",
                            required = true,
                            options = allType,
                        }
                    })
                    if newType == nil then return end
                    TriggerServerEvent("voltre:labo:staff:updateType", selectLabo.id,newType)
                end
            })
            RageUI.Button("Supprimer ce Laboratoire", nil, {BackgroundColor = {Color = {255, 0, 0, 120}}}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir modifier le type du laboratoire ?")
                    if result ~= true then return end
                    TriggerServerEvent("voltre:labo:staff:delete", SelectedLaboratoire)
                    SelectedLaboratoire = nil
                    RageUI.GoBack()
                    RageUI.GoBack()
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Streamers, function()
            RageUI.Button("Ajouter un streamer", nil, {}, true, {
                onSelected = function()
                    idunique = voltre.fct.input("ID Unique du joueur ?")
                    if idunique == nil then return end
                    TriggerServerEvent("voltre:staff:setStreamer", tonumber(idunique), true)
                    Wait(1000)
                    ESX.TriggerServerCallback("voltre:getConntectedStreamer", function(result, data) 
                        nTable.StreamerConnected = result
                        nTable.StreamerList = data
                    end)
                end
            }, sub_Server_Streamers)
            RageUI.Button("Rechercher", nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Que voulez-vous chercher ?")
                    if not input then return end
                    RechercheStreamer = string.lower(input)
                end
            })
            RageUI.Button("Arreter la rechercher", nil, {}, true, {
                onSelected = function()
                    RechercheStreamer = nil
                end
            })
            RageUI.Line()
            RageUI.Separator("Streamer Connecter")
            for k,v in pairs(nTable.StreamerConnected) do
                if RechercheStreamer ~= nil then
                    if string.find(string.lower(v.name), RechercheStreamer) or string.find(v.idunique, RechercheStreamer) then
                        RageUI.Button(v.name.." (U"..v.idunique..")", nil, {}, true, {
                            onSelected = function()
                                result = voltre.fct.confirm("Êtes-vous sur de vouloir supprimer ce streamer ?")
                                if result == true then
                                    TriggerServerEvent("voltre:staff:setStreamer", v.idunique, false)
                                    nTable.StreamerConnected[k] = nil
                                else
                                    return
                                end
                            end
                        })
                    end
                else
                    RageUI.Button(v.name.." (U"..v.idunique..")", nil, {}, true, {
                        onSelected = function()
                            local result = voltre.fct.confirm("Êtes-vous sûr de vouloir supprimer ce streamer ?")
                            if result ~= true then return end
                    
                            TriggerServerEvent("voltre:staff:setStreamer", v.idunique, false)
                            nTable.StreamerList[k] = nil -- Suppression locale immédiate
                        end
                    })
                end
            end
            RageUI.Line()
            RageUI.Separator("Streamer Déconnecter")
            for k, v in pairs(nTable.StreamerList) do
                if nTable.StreamerConnected[k] ~= nil then goto continue end
                if RechercheStreamer ~= nil then
                    if string.find(v.name, RechercheStreamer) or string.find(v.idunique, RechercheStreamer) then
                        RageUI.Button(v.name .. " (U" .. v.idunique .. ")", nil, {}, true, {
                            onSelected = function()
                                local result = voltre.fct.confirm("Êtes-vous sûr de vouloir supprimer ce streamer ?")
                                if result ~= true then return end
                        
                                TriggerServerEvent("voltre:staff:setStreamer", v.idunique, false)
                                nTable.StreamerList[k] = nil -- Suppression locale immédiate
                            end
                        })                        
                    end
                else
                    RageUI.Button(v.name .. " (U" .. v.idunique .. ")", nil, {}, true, {
                        onSelected = function()
                            local result = voltre.fct.confirm("Êtes-vous sûr de vouloir supprimer ce streamer ?")
                            if result ~= true then return end
                    
                            TriggerServerEvent("voltre:staff:setStreamer", v.idunique, false)
                            nTable.StreamerList[k] = nil -- Suppression locale immédiate
                        end
                    })                            
            end            

                ::continue::
            end
        end)
        RageUI.IsVisible(sub_Server_PlayersInFarming, function()
            for k,v in pairs(nTable.PlyInFarm) do
                RageUI.Button(v.name.." (U"..v.idunique.." T"..v.source..")", nil, {}, true, {})
            end
        end)
        
        RageUI.IsVisible(sub_Server_Weather, function()
            local canTrigger = ActionCooldown("triggerRequestWeatherTimer", 30000, false)
            if canTrigger then TriggerServerEvent("voltre:weather:requestWeatherTimer") end
            local minutesDisplay = localTime.minutes
            if minutesDisplay < 10 then minutesDisplay = "0"..minutesDisplay end
            local hoursDisplay = localTime.hours
            if hoursDisplay < 10 then hoursDisplay = "0"..hoursDisplay end
            RageUI.Separator("Heure Actuelle: "..ESX.Config("serverColor")..hoursDisplay..":"..minutesDisplay.."~s~ Météo Actuelle: "..ESX.Config("serverColor")..LabelWeather[CurrentWeather])
            if not freezeWeather then
                RageUI.Separator("Prochaine Météo: "..ESX.Config("serverColor")..LabelWeather[NextWeather].."~s~ (dans "..ESX.Config("serverColor")..newWeatherTimer.."~s~ minutes)")
            end
            RageUI.Checkbox("Bloquer l'heure", nil, freezeTime, {}, {
                onChecked = function()
                    freezeTime = true
                    TriggerServerEvent("voltre:weather:changeFreeze", freezeTime, freezeWeather)
                end,
                onUnChecked = function()
                    freezeTime = false
                    TriggerServerEvent("voltre:weather:changeFreeze", freezeTime, freezeWeather)
                end
            })
            if Config.Weather.UseRealTime then
                RageUI.Button('Définir l\'heure', nil, {}, freezeTime, {
                    onSelected = function()
                        local input = voltre.fct.input2("Définir la nouvelle Heure du Serveur", true, {
                            {type = 'number', label = 'Nouvelle Heure', default = localTime.hours, required = true, min = 0, max = 24},
                            {type = 'number', label = 'Nouvelle Minutes', default = localTime.minutes, required = true, min = 0, max = 60},
                        })
                        if input then
                            TriggerServerEvent("voltre:weather:changeTime", input[1], input[2])
                        end
                    end
                })
            else
                RageUI.Button('Définir l\'heure', nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input2("Définir la nouvelle Heure du Serveur", true, {
                            {type = 'number', label = 'Nouvelle Heure', default = localTime.hours, required = true, min = 0, max = 24},
                            {type = 'number', label = 'Nouvelle Minutes', default = localTime.minutes, required = true, min = 0, max = 60},
                        })
                        if input then
                            TriggerServerEvent("voltre:weather:changeTime", input[1], input[2])
                        end
                    end
                })
            end
            RageUI.Checkbox("Animation des lumières", nil, blackoutAnim, {}, {
                onChecked = function()
                    blackoutAnim = true
                    TriggerServerEvent("voltre:weather:changeBlackOutAnim", blackoutAnim)
                end,
                onUnChecked = function()
                    blackoutAnim = false
                    TriggerServerEvent("voltre:weather:changeBlackOutAnim", blackoutAnim)
                end
            })
            RageUI.Checkbox("Lumière de la ville", nil, not inBlackout, {}, {
                onChecked = function()
                    inBlackout = not true
                    TriggerServerEvent("voltre:weather:changeBlackout", inBlackout)
                end,
                onUnChecked = function()
                    inBlackout = not false
                    TriggerServerEvent("voltre:weather:changeBlackout", inBlackout)
                end
            })
            RageUI.Checkbox("Bloquer la météo", nil, freezeWeather, {}, {
                onChecked = function()
                    freezeWeather = true
                    TriggerServerEvent("voltre:weather:changeFreeze", freezeTime, freezeWeather, true)
                end,
                onUnChecked = function()
                    freezeWeather = false
                    TriggerServerEvent("voltre:weather:changeFreeze", freezeTime, freezeWeather, true)
                end
            })
            RageUI.Line()
            for k,v in pairs(LabelWeather) do
                if not freezeWeather then 
                    RageUI.Button(v.." - "..k, "En appuyant vous changerez la prochaine Météo\n\nTips: pour changer la météo actuelle il faut Bloquer la météo.", {}, true, {
                        onSelected = function()
                            TriggerServerEvent("voltre:weather:changeWeather", k, true)
                        end
                    })
                else
                    RageUI.Button(v.." - "..k, "En appuyant vous changerez la Météo Actuelle\n\nTips: pour changer la prochaine météo il faut Débloquer la météo.", {}, true, {
                        onSelected = function()
                            TriggerServerEvent("voltre:weather:changeWeather", k)
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(sub_Server_GunFightZones, function()
            local close = false
            local nbrClose = 0
            local nbrTotalZoneGf = 0
            for k, v in pairs(voltreGF.zoneGf) do
                nbrTotalZoneGf = nbrTotalZoneGf + 1
                if not v.isOpen then
                    nbrClose = nbrClose + 1
                end
            end
            if nbrClose == nbrTotalZoneGf then close = true end
            RageUI.Button('Reset Zone Gunfight', nil, {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir reset la zone Gunfight ?")
                    if result then
                        TriggerServerEvent("ZoneGF:admin:resetleader")
                    end
                end
            })
            RageUI.Checkbox("Fermer les zones", "Ceci bloquera l'entrer dans les zones\n⚠️  Les joueurs present dans les zones ne seront pas expulser.", close, {}, {
                onChecked = function()
                    close = true
                    for k, v in pairs(voltreGF.zoneGf) do
                        TriggerServerEvent("voltre:zonegf:close", v.id, false)
                    end
                end,
                onUnChecked = function()
                    close = false
                    for k, v in pairs(voltreGF.zoneGf) do
                        TriggerServerEvent("voltre:zonegf:close", v.id, true)
                    end
                end
            })
            RageUI.Button('Exclure les joueurs en zone', nil, {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir exclure tous les joueurs de la zone ?")
                    if result then
                        TriggerServerEvent("ZoneGF:admin:kickzonegf", "all")
                    end
                end
            })            
            RageUI.Button('Créer une Zone Gunfight', nil, {}, true, {}, sub_Server_GunFightZones_Create)
            RageUI.Button('Gérer les Zones Gunfight', nil, {}, true, {}, sub_Server_GunFightZones_List)
        end)
        
        RageUI.IsVisible(sub_Server_GunFightZones_List, function()
            while not voltreGF.isLoad do return RageUI.Separator("Chargement en cours..") end
            for k,v in pairs(voltreGF.zoneGf) do
                local final = ""
                if v.isOpen then
                    final = "~g~Ouvert~s~"
                else
                    final = "~r~Fermer~s~"
                end
                RageUI.Button(v.label.." ("..final..")", "\n[E] Se téléporter a la zone\n[Entré] Modifier la zone\n", {RightLabel=v.nbrPlayers.."/"..v.maxPlayers}, true, {
                    onActive = function()
                        if IsControlJustPressed(0, 54) then
                            SetEntityCoords(PlayerPedId(), v.position)
                        end
                    end,
                    onSelected = function()
                        SelectedZoneGF = v
                    end
                }, sub_Server_GunFightZones_List_Select)
            end
        end)
        RageUI.IsVisible(sub_Server_GunFightZones_List_Select, function()
            while SelectedZoneGF == nil do return end
            RageUI.Separator(SelectedZoneGF.label.." ("..SelectedZoneGF.nbrPlayers.."/"..SelectedZoneGF.maxPlayers..")")
            RageUI.Button('Exclure les joueurs', nil, {}, SelectedZoneGF.nbrPlayers ~= 0 and true or false, {
                onSelected = function()
                    TriggerServerEvent("ZoneGF:admin:kickzonegf", "zone", SelectedZoneGF.id)
                end
            })
            RageUI.Checkbox("Fermer la zone", "Ceci bloquera l'entrer dans la zone\n⚠️  Les joueurs present dans la zone ne seront pas expulser.", not SelectedZoneGF.isOpen, {}, {
                onChecked = function()
                    SelectedZoneGF.isOpen = true
                    TriggerServerEvent("voltre:zonegf:close", SelectedZoneGF.id, not SelectedZoneGF.isOpen)
                end,
                onUnChecked = function()
                    SelectedZoneGF.isOpen = false
                    TriggerServerEvent("voltre:zonegf:close", SelectedZoneGF.id, not SelectedZoneGF.isOpen)
                end
            })
            RageUI.Button('Se téléporter', nil, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerPedId(), SelectedZoneGF.position)
                end
            })
            RageUI.Button('Supprimer', nil, {Color = {BackgroundColor = {255, 0, 0, 100}}}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr de vouloir supprimer cette zone ?")
                    if result then
                        TriggerServerEvent("voltre:zonegf:delete", SelectedZoneGF.id)
                        RageUI.GoBack()
                    end
                end
            })            
        end)
        RageUI.IsVisible(sub_Server_GunFightZones_Create, function()
            if nTable.CreateZoneGf.pos then
                local v = nTable.CreateZoneGf.pos
                DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                voltre.fct.draw.Text3DBar(v.x, v.y, v.z+0.15, ('Position central'))
            end
            if nTable.CreateZoneGf.spawnpos then
                for k,v in pairs(nTable.CreateZoneGf.spawnpos) do
                    DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(v.x, v.y, v.z+0.15, ('Spawn Point '..k))
                end
            end

            RageUI.Button('Label', nil, {RightLabel = nTable.CreateZoneGf.name or '~r~Indéfini~s~'}, true, {
                onSelected = function()
                    local input = voltre.fct.input('Label de la zone gf')
                    if input and input ~= '' then
                        nTable.CreateZoneGf.name = input
                    end
                end
            })
            
            RageUI.Button('Joueur maximum', nil, {RightLabel = nTable.CreateZoneGf.maxplayer or '~r~Indéfini~s~'}, true, {
                onSelected = function()
                    local input = voltre.fct.input('Nombre de joueur maximum')
                    if input and input ~= '' then
                        nTable.CreateZoneGf.maxplayer = tonumber(input) -- Assure que c'est bien un nombre
                    end
                end
            })            

            RageUI.Button('Position central', nil, {RightLabel = nTable.CreateZoneGf.pos ~= nil and "~g~Défini" or '~r~Indéfini~s~'}, true, {
                onSelected = function()
                    nTable.CreateZoneGf.pos = GetEntityCoords(PlayerPedId())
                end
            })

            RageUI.Button(('Ajouter des positions de spawn (%s) position'):format(nTable.CreateZoneGf.spawnpos and #nTable.CreateZoneGf.spawnpos or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                onActive = function()
                    if IsControlJustPressed(0, 54) then
                        nTable.CreateZoneGf.spawnpos[#nTable.CreateZoneGf.spawnpos] = nil
                    end
                end,
                onSelected = function()
                    if not nTable.CreateZoneGf.spawnpos then
                        nTable.CreateZoneGf.spawnpos = {}
                    end

                    nTable.CreateZoneGf.spawnpos[#nTable.CreateZoneGf.spawnpos+1] = GetEntityCoords(PlayerPedId())
                end
            })
            RageUI.Line()
            RageUI.Button('Confirmer', nil, {Color = {BackgroundColor = {0,255,0,150}}}, true, {
                onSelected = function()
                    if nTable.CreateZoneGf.spawnpos ~= nil and #nTable.CreateZoneGf.spawnpos > 1 and nTable.CreateZoneGf.maxplayer ~= nil and nTable.CreateZoneGf.name ~= nil and nTable.CreateZoneGf.pos ~= nil  then
                        TriggerServerEvent("voltre:zonegf:create", nTable.CreateZoneGf)
                        RageUI.GoBack()
                    else
                        ESX.ShowNotification("⚠️  Vous n'avez pas rempli toutes les conditions.")
                    end
                end
            })
        end)

        RageUI.IsVisible(sub_Server_PlayersATA, function()
            count = 0
            for k,v in pairs(nTable.AllAta) do
                count = count + 1
                if nPlayer[k] == nil then
                    RageUI.Button(k, "Appuyez sur [ENTRER] pour supprimer la limite physique", {RightLabel="Temps restant : "..v.." Minutes"}, true, {
                        onSelected = function()
                            TriggerServerEvent("ata:server:staff:updateNoCaneOffline", k, 0)
                            ESX.TriggerServerCallback("voltre:getAta", function(result) 
                                nTable.AllAta = result
                            end)
                        end
                    })
                else
                    RageUI.Button(nPlayer[k].name, "Appuyez sur [ENTRER] pour supprimer la limite physique", {RightLabel="Temps restant : "..v.." Minutes"}, true, {
                        onSelected = function()
                            TriggerServerEvent("ata:server:staff:updateNoCane", nPlayer[k].source, 0)
                            ESX.TriggerServerCallback("voltre:getAta", function(result) 
                                nTable.AllAta = result
                            end)
                        end
                    })
                end
            end
            if count == 0 then
                RageUI.Separator("Aucune Limite Physique")
            end
        end)
        RageUI.IsVisible(allPlayersMenu, function()
            RageUI.Separator("Nombre de joueur Total : "..tostring(#nTable.AllPlayers))
            RageUI.Separator("Nombre de joueur En Ligne : "..tostring(PlayerCount))
            RageUI.Separator("Nombre de joueur Hors Ligne : "..tostring(#nTable.AllPlayers - PlayerCount))
            if RechercheallPlayersMenu == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        RechercheallPlayersMenu = voltre.fct.input("ID Unique du joueur")
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        RechercheallPlayersMenu = nil
                    end
                })
            end
            RageUI.List("Page : ", nTable.PageList, nTable.ActualPage, "Entré : Choisir la page\nNombre de Page : "..ESX.Math.Round(nTable.NbrPagePlayer), {}, true, {
                onListChange = function(Index)
                    nTable.ActualPage = Index
                end,
                onSelected = function()
                    local input = tonumber(voltre.fct.input("Numéro de la Page : 1-"..ESX.Math.Round(nTable.NbrPagePlayer)..""))
                    if input ~= nil then
                        nTable.ActualPage = input
                    end
                end
            })
            if nTable.PagePlayers[nTable.ActualPage] ~= nil then
                for k,v in pairs(nTable.PagePlayers[nTable.ActualPage]) do
                    if RechercheallPlayersMenu ~= nil then
                        if string.find(v.idunique, RechercheallPlayersMenu) then
                            RageUI.Button(('%s (%s)'):format(v.name, v.idunique), nil, {}, true, {
                                onSelected = function()
                                    nTable.SelectedAllPlayer = v
                                    nTable.SelectedIsCo = false
                                    for w,y in pairs(nPlayer) do
                                        if tonumber(v.idunique) == y.idunique  then
                                            nTable.SelectedIsCo = true
                                            break
                                        end
                                    end
                                end
                            }, allPlayersMenuSelect)
                        end
                    else
                        RageUI.Button(('%s (%s)'):format(v.name, v.idunique), nil, {}, true, {
                            onSelected = function()
                                nTable.SelectedAllPlayer = v
                                nTable.SelectedIsCo = false
                                for w,y in pairs(nPlayer) do
                                    if tonumber(v.idunique) == y.idunique  then
                                        nTable.SelectedIsCo = true
                                        break
                                    end
                                end
                            end
                        }, allPlayersMenuSelect)
                    end
                end
            end
        end)

        RageUI.IsVisible(allPlayersMenuSelect, function()
            if nTable.SelectedIsCo == true then connectedlabel =  "Oui" else connectedlabel =  "Non" end
            RageUI.Separator("En ligne : "..connectedlabel)
        end)

        RageUI.IsVisible(sub_Server_Jobs, function()
            for k, v in pairs(nTable.allJobs) do
                RageUI.Button(('%s (%s)'):format(v.NameSociety, v.LabelSociety), nil, {}, true, {})
            end
        end)


        RageUI.IsVisible(openCoffreListMenu, function()
            --[[(if nTable.objectFilter == nil then
                RageUI.Button('Rechercher', "Uniquement le nom/id/id du propriétaire est reconnu dans la recherche.", {},
                    true, {
                        onSelected = function()
                            local input = voltre.fct.input("Entrez les données")
                            if input == nil then
                                return ESX.ShowNotification("~r~Les données sont incorrectes")
                            end

                            nTable.objectFilter = input
                        end
                    })
            else
                RageUI.Button('Annuler la recherche ', false, {}, true, {
                    onSelected = function()
                        nTable.objectFilter = nil
                    end
                })
            end]]

            RageUI.Checkbox("Par catégorie", nil, nTable.objectFilterUniqueId, {}, {
                onChecked = function()
                    nTable.objectFilterUniqueId = true
                end,
                onUnChecked = function()
                    nTable.objectFilterUniqueId = false
                end
            })

            RageUI.List("Trier par catégorie :", {"Petits", "Moyens", "Grands"}, coffreIndex, nil, {}, true, {
                onListChange = function(Index)
                    coffreIndex = Index
                end
            })

            for k, v in pairs(ChestLoad) do

                local filterMatch = not nTable.objectFilter or (
                    string.match(string.lower(v.label), string.lower(nTable.objectFilter)) or
                    string.match(string.lower(v.owner.Name), string.lower(nTable.objectFilter)) or
                    string.match(v.propsId, string.lower(nTable.objectFilter))
                )
                
                if nTable.objectFilterUniqueId then
                    if ((coffreIndex == 1 and v.type == "chest_25") or (coffreIndex == 2 and v.type == "chest_50") or (coffreIndex == 3 and v.type == "chest_100")) then
                        RageUI.Button(v.name.." ("..v.id..")", false, {}, true, {
                            onActive = function()
                                RageUI.Info("",
                                    {
                                        'Propriétaire :',
                                        'Modele :',
                                        --'Date : ',
                                        'Type : ',
                                        "Poids max : ",
                                        "Upgrade : "
                                    },
                                    {
                                        v.owner.name.." ("..v.owner.idunique..")",
                                        v.model,
                                        --v.owner.day.."/"..v.owner.month.."/"..v.owner.years,
                                        v.type,
                                        v.weight.." kg",
                                        json.encode(v.upgrade)
                                    })
                            end,
                            onSelected = function()
                                nTable.CoffreSelected = {
                                    tableIndex = k,
                                    data = v
                                }
                            end
                        }, openSelectedCoffre)
                    end
                else
                    RageUI.Button(v.name.." ("..v.id..")", false, {}, true, {
                        onActive = function()
                            RageUI.Info("",
                                {
                                    'Propriétaire :',
                                    'Modele :',
                                    --'Date : ',
                                    'Type : ',
                                    "Poids max : ",
                                    "Upgrade : "
                                },
                                {
                                    v.owner.name.." ("..v.owner.idunique..")",
                                    v.model,
                                    --v.owner.day.."/"..v.owner.month.."/"..v.owner.years,
                                    v.type,
                                    v.weight.." kg",
                                    json.encode(v.upgrade)
                                })
                        end,
                        onSelected = function()
                            nTable.CoffreSelected = {
                                tableIndex = k,
                                data = v
                            }
                        end
                    }, openSelectedCoffre)
                end
            end
        end)

        RageUI.IsVisible(openSelectedCoffre, function()
            while nTable.CoffreSelected == nil do
                return RageUI.Separator("Chargement en cours.")
            end

            local object = nTable.CoffreSelected.data
            while object == nil do Wait(50) end
            local description = ("Nom : %s\nId : %s\nPropriétaire : %s\nModele : %s\nPosition : (%s, %s, %s)\nRotation : (%s, %s, %s)")
                :format(object.name, object.id, object.owner.name.." ("..object.owner.idunique..")", object.model, ESX.Math.Round(object.pos.x),
                ESX.Math.Round(object.pos.y), ESX.Math.Round(object.pos.z), ESX.Math.Round(object.rotation.x),
                ESX.Math.Round(object.rotation.y), ESX.Math.Round(object.rotation.z))

            RageUI.Button("Ouvrir le coffre", description, {}, true, {
                onSelected = function()
                    RageUI.CloseAll()
                    ESX.TriggerServerCallback('voltre:getCoffre', function(data2, id)
                        if data2 then
                            local inventory = data2
                            inventory.weight = 0
                            inventory.id = id
                            inventory.maxWeight = object.weight
                            inventory.type = "STASH"
                            TriggerEvent("inventory:openTarget",inventory)
                        end
                    end, object.type.."_"..object.id, "STASH", object.weight)
                end
            })

            RageUI.Button("Se teleporter", description, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerState.ped, object.pos.x, object.pos.y, object.pos.z)
                end
            })
            if object.upgrade["cadena"] ~= nil then
                RageUI.Button("Supprimer le cadena", description, {}, true, {
                    onSelected = function()
                        TriggerServerEvent("voltre:chest:upgrade", {type = "cadena", code = 0, chest = object.id}, "staff")
                        object.upgrade["cadena"] = nil
                    end
                })
            else
                RageUI.Button("Installer un cadena", description, {}, true, {
                    onSelected = function()
                        local Code = voltre.fct.input2("Veuillez noter le code du cadena", true, {
                            {type = "number", icon = 'fa-solid fa-lock', description = "4 Chiffres, veuillez eviter les 0000, 1234, ...", min = 1111, max = 9999, required = true},
                        }, false)
    
                        TriggerServerEvent("voltre:chest:upgrade", {type = "cadena", code = Code, chest = object.id}, "staff")
                        object.upgrade["cadena"] = {Code}
                    end
                })
            end

            RageUI.Button("Changer de propriétaire", description, {}, true, {
                onSelected = function()
                    local input = ESX.GetNumberInput("Indiquer un ID Unique")
                    if input == nil then
                        return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                    end
                    --TriggerServerEvent('voltre:props:server:changeOwner', object, input)
                end
            })

            RageUI.Button("Supprimer", description, {}, true, {
                onSelected = function()
                    TriggerServerEvent('Voltre:chest:delete', "staff", object.id)
                    RageUI.GoBack()
                end
            })
        end)


        RageUI.IsVisible(sub_Server_Props, function()
            if nTable.objectFilter == nil then
                RageUI.Button('Rechercher', "Uniquement le nom/id/id du propriétaire est reconnu dans la recherche.", {},
                    true, {
                        onSelected = function()
                            local input = ESX.GetTextInput("Entrez les données")
                            if input == nil then
                                return ESX.ShowNotification("~r~Les données sont incorrectes")
                            end

                            nTable.objectFilter = input
                        end
                    })
            else
                RageUI.Button('Annuler la recherche ', false, {}, true, {
                    onSelected = function()
                        nTable.objectFilter = nil
                    end
                })
            end

            RageUI.Checkbox("Par id unique", nil, nTable.objectFilterUniqueId, {}, {
                onChecked = function()
                    nTable.objectFilterUniqueId = true
                end,
                onUnChecked = function()
                    nTable.objectFilterUniqueId = false
                end
            })

            RageUI.List("Trier par catégorie :", objectCategories, objectIndex, nil, {}, true, {
                onListChange = function(Index)
                    objectIndex = Index
                end
            })

            for k, v in pairs(voltre.data.world.props.propsSpawned) do

                local filterMatch = not nTable.objectFilter or (
                    string.match(string.lower(v.label), string.lower(nTable.objectFilter)) or
                    string.match(string.lower(v.owner.Name), string.lower(nTable.objectFilter)) or
                    string.match(v.propsId, string.lower(nTable.objectFilter))
                )

                if nTable.objectFilterUniqueId then
                    filterMatch = not nTable.objectFilter or
                        string.lower(v.owner.UniqueID) == string.lower(nTable.objectFilter)
                end
                
                if filterMatch and ((objectIndex == 1 and v.job == nil) or (objectIndex == 2 and v.job ~= nil)) then
                    RageUI.Button(v.label, false, {}, true, {
                        onActive = function()
                            RageUI.Info("",
                                {
                                    'Propriétaire :',
                                    'Modele :',
                                    'Date : ',
                                    'Metier : '
                                },
                                {
                                    v.owner.Name,
                                    v.propsName,
                                    v.owner.day.."/"..v.owner.month.."/"..v.owner.years,
                                    'Aucun'
                                })
                        end,
                        onSelected = function()
                            sub_Server_Props_Selected.Parent = sub_Server_Props
                            nTable.objectSelected = {
                                tableIndex = k,
                                data = v
                            }
                        end
                    }, sub_Server_Props_Selected)
                end
            end
        end)


        RageUI.IsVisible(sub_Server_Props_Selected, function()
            while nTable.objectSelected == nil do
                Wait(50)
            end

            local object = nTable.objectSelected.data
            while object == nil do Wait(50) end
            local description = ("Nom : %s\nId : %s\nPropriétaire : %s\nDate : %s\nModele : %s\nPosition : (%s, %s, %s)\nRotation : (%s, %s, %s)")
                :format(object.label, object.propsId, object.owner.Name, object.owner.day.."/"..object.owner.month.."/"..object.owner.years, object.propsName, ESX.Math.Round(object.position.x),
                ESX.Math.Round(object.position.y), ESX.Math.Round(object.position.z), ESX.Math.Round(object.heading.x),
                ESX.Math.Round(object.heading.y), ESX.Math.Round(object.heading.z))

            RageUI.Button("Se teleporter", description, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerState.ped, object.position.x, object.position.y, object.position.z)
                end
            })

            RageUI.Button("Changer de propriétaire", description, {}, true, {
                onSelected = function()
                    if object.job == nil then
                        local input = ESX.GetNumberInput("Indiquer un ID Unique")
                        if input == nil then
                            return ESX.ShowNotification("🚨 Vous devez indiquer un nombre")
                        end
                        TriggerServerEvent('voltre:props:server:changeOwner', object, input)
                    else
                        ESX.ShowNotification("Les mobiliers de métiers ne peuvent pas être changés de propriétaire.")
                    end
                end
            })

            RageUI.Button("Supprimer", description, {}, true, {
                onSelected = function()
                    if object.job == nil then
                        TriggerServerEvent('zmain:props:server:delete', object)
                        RageUI.GoBack()
                    else
                        --TriggerServerEvent('props:server:removeJobProp', object.job, object.propsId)
                    end
                end
            })
        end)


        RageUI.IsVisible(sub_Server_World_Vehicles, function()
            RageUI.Checkbox('Trier par le plus proche', nil, worldVehicleDistance, {}, {
                onChecked = function()
                    worldVehicleDistance = true
                end,
                onUnChecked = function()
                    worldVehicleDistance = false
                end
            })

            local currentTime = GetGameTimer()

            if worldVehicleDistance == true then
                if currentTime - lastSortTime > sortInterval then
                    lastSortTime = currentTime

                    sortedVehicles = {}

                    for k, v in pairs(voltre.data.world.vehicles.list) do
                        v.distance = #(PlayerState.coords - v.pos)
                        v.id = v.id
                        table.insert(sortedVehicles, v)
                    end

                    table.sort(sortedVehicles, function(a, b)
                        return a.distance < b.distance
                    end)
                end

                if sortedVehicles ~= nil then
                    for _, v in ipairs(sortedVehicles) do
                        local vehicleName = GetDisplayNameFromVehicleModel(getValidModel(v.model)) or v.model

                        if v.index == nil then
                            v.index = 1
                        end

                        RageUI.List(("%s (%sM)"):format(vehicleName, math.round(#(PlayerState.coords - v.pos))),
                            { "Se teleporter", "Changer la couleur", "Supprimer" }, v.index, nil,
                            { LeftBadge = RageUI.BadgeStyle.Medal, BadgeArgs = { BadgeColour = { R = v.color[1], G = v.color[2], B = v.color[3] } } },
                            true, {
                                onListChange = function(Index)
                                    v.index = Index
                                end,

                                onSelected = function(Index)
                                    if Index == 1 then
                                        SetEntityCoords(PlayerState.ped, v.pos)
                                    elseif Index == 2 then
                                        local input = lib.inputDialog(
                                            title,
                                            {
                                                { type = "color", label = "Couleur du véhicule", format = 'hex', default = "#ffffff" }
                                            },
                                            { allowCancel = true }
                                        )

                                        if input ~= nil and input[1] ~= nil then
                                            TriggerServerEvent('worldvehicle:server:changeColor', v.id, input[1])
                                        end
                                    else
                                        TriggerServerEvent('worldvehicle:server:remove', v.id)
                                    end
                                end
                            })
                    end
                end
            else
                for k, v in pairs(voltre.data.world.vehicles.list) do
                    local vehicleName = GetDisplayNameFromVehicleModel(getValidModel(v.model)) or v.model

                    if v.index == nil then
                        v.index = 1
                    end

                    RageUI.List(("%s (%sM)"):format(vehicleName, math.round(#(PlayerState.coords - v.pos))),
                        { "Se teleporter", "Changer la couleur", "Supprimer" }, v.index, nil,
                        { LeftBadge = RageUI.BadgeStyle.Medal, BadgeArgs = { BadgeColour = { R = v.color[1], G = v.color[2], B = v.color[3] } } },
                        true, {
                            onListChange = function(Index)
                                v.index = Index
                            end,

                            onSelected = function(Index)
                                if Index == 1 then
                                    SetEntityCoords(PlayerState.ped, v.pos)
                                elseif Index == 2 then
                                    local input = lib.inputDialog(
                                        title,
                                        {
                                            { type = "color", label = "Couleur du véhicule", format = 'hex', default = "#ffffff" }
                                        },
                                        { allowCancel = true }
                                    )

                                    if input ~= nil and input[1] ~= nil then
                                        TriggerServerEvent('worldvehicle:server:changeColor', k, input[1])
                                    end
                                else
                                    TriggerServerEvent('worldvehicle:server:remove', k)
                                end
                            end
                        })
                end
            end
        end)
        
        RageUI.IsVisible(sub_Server_World_Vehicles_Create, function()
            if worldVehicle['vehicle'] ~= nil and DoesEntityExist(worldVehicle['vehicle']) then
                local entity = worldVehicle['vehicle']
                local position = GetCoordsFromGamePlayCameraPointAtSynced(PlayerState.ped)
                local heading = GetEntityHeading(entity)

                EnableControlAction(0, 14, true)
                if IsControlPressed(0, 14) then
                    heading += 4.5
                end

                EnableControlAction(0, 15, true)
                if IsControlPressed(0, 15) then
                    heading -= 4
                end

                if placeEntityProperlyOnTheGround then
                    SetVehicleOnGroundProperly(previewProp)
                end

                if IsControlJustPressed(0, 22) then -- SPACE
                    placeEntityProperlyOnTheGround = not placeEntityProperlyOnTheGround
                end

                if IsMaterialAtCoordsIsWater(vec3(position.x, position.y, position.z)) then
                    ground, newZ = GetWaterHeightNoWaves(position.x, position.y, position.z)
                else
                    ground, newZ = GetGroundZFor_3dCoord(position.x, position.y, position.z + 0.5)
                end

                if ground then
                    local newPosition = vector3(position.x, position.y, newZ)
                    SetEntityCoords(entity, newPosition)
                    SetEntityHeading(entity, heading)
                end
            end

            RageUI.Button("Modèle du véhicule", false, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Modèle du véhicule")
            
                    if input and input ~= "" then
                        local model = input
            
                        if DoesEntityExist(worldVehicle['vehicle']) then
                            DeleteEntity(worldVehicle['vehicle'])
                        end
            
                        worldVehicle['model'] = model
                        worldVehicle['vehicle'] = handlePreviewEventEntity(model, 'vehicle')
            
                        if worldVehicle['colorRgb'] then
                            SetVehicleCustomPrimaryColour(worldVehicle['vehicle'], worldVehicle['colorRgb'][1], worldVehicle['colorRgb'][2], worldVehicle['colorRgb'][3])
                            SetVehicleCustomSecondaryColour(worldVehicle['vehicle'], worldVehicle['colorRgb'][1], worldVehicle['colorRgb'][2], worldVehicle['colorRgb'][3])
                        end
                    end
                end
            })            

            RageUI.Button("Couleur du véhicule", false, {}, true, {
                onSelected = function()
                    local input = lib.inputDialog(
                        title,
                        {
                            { type = "color", label = "Couleur du véhicule", format = 'hex', default = "#ffffff" }
                        },
                        { allowCancel = true }
                    )

                    if input[1] ~= nil then
                        local r, g, b = hexToRGB(input[1])

                        worldVehicle['color'] = input[1]
                        worldVehicle['colorRgb'] = { r, g, b }
                        if worldVehicle['vehicle'] and DoesEntityExist(worldVehicle['vehicle']) then
                            SetVehicleCustomPrimaryColour(worldVehicle['vehicle'], r, g, b)
                            SetVehicleCustomSecondaryColour(worldVehicle['vehicle'], r, g, b)
                        end
                    end
                end
            })

            if worldVehicle ~= nil and worldVehicle.vehicle ~= nil and DoesEntityExist(worldVehicle['vehicle']) then
                RageUI.Button("Créer le véhicule", false, {}, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(worldVehicle['vehicle'])
                        local rotation = GetEntityRotation(worldVehicle['vehicle'])
                        local color = worldVehicle['color'] or "#ffffff"
                        local model = GetEntityModel(worldVehicle['vehicle'])
                        TriggerServerEvent('worldvehicle:server:add', model, pos, rotation, color)
                        RageUI.GoBack()
                    end
                })
            end
        end)

        RageUI.IsVisible(sub_Settings_Other_CreateItem, function()
            if nTable.createdItem == nil then 
                nTable.createdItem = {}
                nTable.createdItem.utilisable = false
                nTable.createdItem.index = 1
                nTable.createdItem.weight = 1
                nTable.createdItem.number = 0
            end
            if nTable.createdItem.index == nil then nTable.createdItem.index = 0 end
            if nTable.createdItem.weight == nil then nTable.createdItem.weight = 0 end
            if nTable.createdItem.number == nil then nTable.createdItem.number = 0 end
            if nTable.createdItem.utilisable == nil then nTable.createdItem.utilisable = false end
            RageUI.Button('Nom de l\'item', nil, {RightLabel = nTable.createdItem.name == nil and nil or nTable.createdItem.name}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Nom de l'item (Ni majuscule ni Espace)")
                    nTable.createdItem.name = input
                end
            })
            RageUI.Button('Label de l\'item', nil, {RightLabel = nTable.createdItem.label == nil and nil or nTable.createdItem.label}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Label de l'item")
                    nTable.createdItem.label = input
                end
            })
            RageUI.Button('Poids de l\'item', nil, {RightLabel = nTable.createdItem.weight == nil and nil or nTable.createdItem.weight}, true, {
                onSelected = function()
                    nTable.createdItem.weight = tonumber(voltre.fct.input("Poid de l'item"))
                end
            })
            RageUI.Checkbox('Objet utilisable ?', false, nTable.createdItem.utilisable, {}, {
                onChecked = function()
                    nTable.createdItem.utilisable = true
                end,
                onUnChecked = function()
                    nTable.createdItem.utilisable = false
                end
            })
            if nTable.createdItem.utilisable then
                sub_Settings_Other_CreateItem.EnableMouse = true
                RageUI.Line()
                RageUI.List("Type : ", {"Manger","Boire","Drogue","Alcool","Medical","Armure"}, nTable.createdItem.index , nil, {}, true, {
                    onListChange = function(Index)
                        nTable.createdItem.index = Index
                        if Index == 1 then
                            nTable.createdItem.type = "hunger"
                        elseif Index == 2 then
                            nTable.createdItem.type = "thirst"
                        elseif Index == 3 then
                            nTable.createdItem.type = "drug"
                        elseif Index == 4 then
                            nTable.createdItem.type = "drunk"
                        elseif Index == 5 then
                            nTable.createdItem.type = "heal"
                        elseif Index == 6 then
                            nTable.createdItem.type = "armor"
                        end
                    end,
                    onSelected = function(Index)
                        if Index == 1 then
                            nTable.createdItem.type = "hunger"
                        elseif Index == 2 then
                            nTable.createdItem.type = "thirst"
                        elseif Index == 3 then
                            nTable.createdItem.type = "drug"
                        elseif Index == 4 then
                            nTable.createdItem.type = "drunk"
                        elseif Index == 5 then
                            nTable.createdItem.type = "heal"
                        elseif Index == 6 then
                            nTable.createdItem.type = "armor"
                        end
                    end
                })
                RageUI.PercentagePanel(nTable.createdItem.number, 'Pourcentage : ', '0%', '100%', {
                    onProgressChange = function(Percentage)
                        nTable.createdItem.number = Percentage
                    end
                }, 5) 
                RageUI.Line()

                -- ===== Qualité nutritionnelle (Métabolisme) =====
                local mtType = nTable.createdItem.type
                if mtType == "hunger" or mtType == "thirst" or mtType == "drunk" then
                    if nTable.createdItem.metabolism == nil then
                        local defQ = { hunger = "junk", thirst = "drink", drunk = "alcohol" }
                        nTable.createdItem.metabolism = { quality = defQ[mtType] or "junk" }
                    end
                    if not nTable.createdItem.metabolismCatIdx then
                        local qList = { "junk", "meal", "gourmet", "drink", "soda", "alcohol" }
                        nTable.createdItem.metabolismCatIdx = 1
                        for i, q in ipairs(qList) do
                            if q == (nTable.createdItem.metabolism.quality or "junk") then
                                nTable.createdItem.metabolismCatIdx = i; break
                            end
                        end
                    end
                    local m = nTable.createdItem.metabolism
                    local qList   = { "junk", "meal", "gourmet", "drink", "soda", "alcohol" }
                    local qLabels = {
                        junk    = "Junk Food (supérette)",
                        meal    = "Plat équilibré (restaurant)",
                        gourmet = "Gastronomie (haut de gamme)",
                        drink   = "Boisson (eau / jus)",
                        soda    = "Soda",
                        alcohol = "Alcool",
                    }
                    local qDisplay = {}
                    for _, q in ipairs(qList) do table.insert(qDisplay, qLabels[q]) end
                    RageUI.Separator("Qualité nutritionnelle")
                    RageUI.List("Qualité", qDisplay, nTable.createdItem.metabolismCatIdx,
                        "Détermine l'impact sur la forme du joueur.", {}, true, {
                        onListChange = function(Index)
                            nTable.createdItem.metabolismCatIdx = Index
                            m.quality = qList[Index]
                        end,
                    })
                    RageUI.Line()
                end
            else
                sub_Settings_Other_CreateItem.EnableMouse = false
            end
            RageUI.Button('Créer l\'item', nil, { Color = { BackgroundColor = {255,244,79, 120} } }, UsableItemIsValid(nTable.createdItem), {
                onSelected = function()
                    if nTable.createdItem.utilisable then
                        TriggerServerEvent("voltre:usableitem:new", nTable.createdItem)
                    end
                    TriggerServerEvent("voltre:item:new", nTable.createdItem)
                    RageUI.GoBack()
                end
            })
        end)

        RageUI.IsVisible(sub_Server_Garages, function()
            RageUI.Button('Crée un nouveau garage', nil, {}, true, {}, sub_Server_Garages_create)

            RageUI.Button('Modifier un garage', nil, {}, true, {
                onSelected = function()
                end
            },sub_Server_Garages_edit)

            RageUI.Button("Supprimer un garage", nil, {}, true, {
                onSelected = function()
                end
            }, sub_Server_Garages_delete)
        end)

        RageUI.IsVisible(sub_Server_Garages_edit, function()
            if GarageList == nil then
                return RageUI.Separator("Chargement en cours...")
            end

            if garageSearch == nil then
                RageUI.Button("Rechercher un garage", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom du garage")
                        if input == nil then
                            return ESX.ShowNotification("~r~Le nom du garage ne peut pas être nul")
                        end

                        garageSearch = input
                    end
                })
            else
                RageUI.Button("Réinitialiser la recherche", nil, {}, true, {
                    onSelected = function()
                        garageSearch = nil
                    end
                })
            end

            for k,v in pairs(GarageList) do
                if garageSearch == nil then
                    RageUI.Button(v.name, nil, {}, true, {
                        onSelected = function()
                            nTable.selectedGarage = v
                            RageUI.Visible(sub_Server_Garages_edit_select, true)
                        end
                    })
                else
                    if string.match(string.lower(v.name), string.lower(garageSearch)) then
                        RageUI.Button(v.name, nil, {}, true, {
                            onSelected = function()
                                nTable.selectedGarage = v
                                RageUI.Visible(sub_Server_Garages_edit_select, true)
                            end
                        })
                    end
                end
            end
        end)

        RageUI.IsVisible(sub_Server_Garages_edit_select, function()
            if nTable.selectedGarage == nil then
                return RageUI.Separator("Chargement en cours...")
            end
            RageUI.Button('Nom du Garage', nil, {
                RightLabel = nTable.selectedGarage.name == nil and "" or nTable.selectedGarage.name
            }, true, {
                onSelected = function()
                    local input = voltre.fct.input("Nouveau nom du garage")
                    if input == nil then
                        return ESX.ShowNotification("~r~Le nom du garage ne peut pas être nul")
                    end

                    nTable.selectedGarage.name = input
                end
            })
            RageUI.Button("Position du menu véhicule", "\n[Y] pour vous téléporter sur le point\n",
            { RightLabel = nTable.selectedGarage.position == nil and "" or "OK" },
            true, {
                onSelected = function()
                    nTable.selectedGarage.position = PlayerState.coords
                end,
                onActive = function()
                    if IsControlJustPressed(0, 246) then
                        SetEntityCoords(PlayerPedId(), nTable.selectedGarage.position.x, nTable.selectedGarage.position.y, nTable.selectedGarage.position.z)
                    end
                    DrawMarker(1, nTable.selectedGarage.position.x, nTable.selectedGarage.position.y, nTable.selectedGarage.position.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(nTable.selectedGarage.position.x, nTable.selectedGarage.position.y, nTable.selectedGarage.position.z+0.15, "Position du menu véhicule")
                end
            })
            RageUI.Button("Position de spawn", "\n[Y] pour vous téléporter sur le point\n",
                { RightLabel = nTable.selectedGarage.SpawnPoint == nil and "" or "OK" },
                true, {
                onSelected = function()
                    nTable.selectedGarage.SpawnPoint = PlayerState.coords
                end,
                onActive = function()
                    if IsControlJustPressed(0, 246) then
                        SetEntityCoords(PlayerPedId(), nTable.selectedGarage.SpawnPoint.x, nTable.selectedGarage.SpawnPoint.y, nTable.selectedGarage.SpawnPoint.z)
                    end
                    DrawMarker(1, nTable.selectedGarage.SpawnPoint.x, nTable.selectedGarage.SpawnPoint.y, nTable.selectedGarage.SpawnPoint.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(nTable.selectedGarage.SpawnPoint.x, nTable.selectedGarage.SpawnPoint.y, nTable.selectedGarage.SpawnPoint.z+0.15,"Position de spawn")
                end
            })
            RageUI.Button("Position du point du suppression", "\n[Y] pour vous téléporter sur le point\n",
                { RightLabel = nTable.selectedGarage.DeletePoint == nil and "" or "OK" }, true, {
                onSelected = function()
                    nTable.selectedGarage.DeletePoint = PlayerState.coords
                end,
                onActive = function()
                    if IsControlJustPressed(0, 246) then
                        SetEntityCoords(PlayerPedId(), nTable.selectedGarage.DeletePoint.x, nTable.selectedGarage.DeletePoints.y, nTable.selectedGarage.DeletePoint.z)
                    end
                    DrawMarker(1, nTable.selectedGarage.DeletePoint.x, nTable.selectedGarage.DeletePoint.y, nTable.selectedGarage.DeletePoint.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(nTable.selectedGarage.DeletePoint.x, nTable.selectedGarage.DeletePoint.y, nTable.selectedGarage.DeletePoint.z+0.15,"Position du point du suppression")
                end
            })
            RageUI.Checkbox('Blip sur la map', false, nTable.selectedGarage.blip, {}, {
                onChecked = function()
                    nTable.selectedGarage.blip = true
                end,
                onUnChecked = function()
                    nTable.selectedGarage.blip = false
                end
            })
            RageUI.Button("Type de Garage", 'car,aircraft,boat', { RightLabel = nTable.selectedGarage.type }, true, {
                onSelected = function()
                    local input = voltre.fct.input("Type de garage (car/aircraft/boat)")
                    if input == nil then
                        return ESX.ShowNotification("~r~Le type du garage ne peut pas être nul")
                    end

                    if input ~= "car" and input ~= "aircraft" and input ~= "boat" then
                        return ESX.ShowNotification("~r~Vous avez entré un mauvais type")
                    end

                    nTable.selectedGarage.type = input
                end
            })
            RageUI.Separator("")
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = {255,244,79, 120} } }, true, {
                onSelected = function()
                    TriggerServerEvent('voltre:garage:update', nTable.selectedGarage)
                    RageUI.GoBack()
            end})
        end)


        RageUI.IsVisible(sub_Server_Garages_delete, function()
            if GarageList == nil then
                return RageUI.Separator("Chargement en cours...")
            end

            if garageSearch == nil then
                RageUI.Button("Rechercher un garage", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom du garage")
                        if input == nil then
                            return ESX.ShowNotification("~r~Le nom du garage ne peut pas être nul")
                        end

                        garageSearch = input
                    end
                })
            else
                RageUI.Button("Réinitialiser la recherche", nil, {}, true, {
                    onSelected = function()
                        garageSearch = nil
                    end
                })
            end

            for k,v in pairs(GarageList) do
                if garageSearch == nil then
                    RageUI.Button(v.name, nil, {}, true, {
                        onSelected = function()
                            local result = voltre.fct.confirm("Êtes-vous sûr de vouloir supprimer ?")
                            if result then
                                TriggerServerEvent("voltre:deleteGarage", v.name)
                            end
                        end
                    })                                      
                else
                    if string.match(string.lower(v.name), string.lower(garageSearch)) then
                        RageUI.Button(v.name, nil, {}, true, {
                            onSelected = function()
                                local input = voltre.fct.input("Êtes-vous sur ? (Y ou N)")
                                if input == nil then
                                    return 
                                end
                                if input ~= "y" and input ~= "Y" then
                                    return
                                end
                                TriggerServerEvent("voltre:deleteGarage", v.name)
                            end
                        })
                    end
                end
            end
        end)

        
        RageUI.IsVisible(sub_Server_Garages_create, function()
            RageUI.Button('Nom du Garage', nil, {
                RightLabel = garage_creating.name == nil and "" or garage_creating.name
            }, true, {
                onSelected = function()
                    local input = voltre.fct.input("Nom du garage")
                    if input == nil then
                        return ESX.ShowNotification("~r~Le nom du garage ne peut pas être nul")
                    end

                    garage_creating.name = input
                end
            })
            RageUI.Button("Position du menu véhicule", nil,
                { RightLabel = garage_creating.position == nil and "" or "OK" },
                true, {
                    onSelected = function()
                        garage_creating.position = PlayerState.coords
                    end
            })
            RageUI.Button("Position de spawn", nil,
                { RightLabel = garage_creating.spawnPoints == nil and "" or "OK" },
                true, {
                    onSelected = function()
                        garage_creating.spawnPoints = PlayerState.coords
                    end
                })
            RageUI.Button("Position du point du suppression", nil,
                { RightLabel = garage_creating.deletePoint == nil and "" or "OK" }, true, {
                    onSelected = function()
                        garage_creating.deletePoint = PlayerState.coords
                    end
                })
            RageUI.Checkbox('Blip sur la map', false, garage_creating.blip, {}, {
                onChecked = function()
                    garage_creating.blip = true
                end,
                onUnChecked = function()
                    garage_creating.blip = false
                end
            })
            RageUI.Button("Type de Garage", 'car,aircraft,boat', { RightLabel = garage_creating.type }, true, {
                onSelected = function()
                    local input = voltre.fct.input("Type de garage (car/aircraft/boat)")
                    if input == nil then
                        return ESX.ShowNotification("~r~Le type du garage ne peut pas être nul")
                    end

                    if input ~= "car" and input ~= "aircraft" and input ~= "boat" then
                        return ESX.ShowNotification("~r~Vous avez entré un mauvais type")
                    end

                    garage_creating.type = input
                end
            })
            RageUI.Separator("")
            local canUseMenu = false
            if garage_creating.type ~= nil and garage_creating.spawnPoints ~= nil and garage_creating.position ~= nil and garage_creating.name ~= nil and garage_creating.deletePoint ~= nil then
                canUseMenu = true
            end
            RageUI.Button("Confirmer la création", nil, {}, canUseMenu, {
                onSelected = function()
                    --TriggerServerEvent("voltre:vehicles:garage:create", garage_creating)
                    TriggerServerEvent('voltre:createGarage', garage_creating)
                end
            })
        end)
        

        RageUI.IsVisible(sub_Server_Robbery, function()
            RageUI.Button("Créer un Braquage Fleeca", nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Robbery_Fleeca_Create)
            RageUI.Button("Gestion Braquage Fleeca", nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Robbery_Fleecas)
            RageUI.Button("Listes des demandes de braquage", nil, {RightLabel=ESX.Config("serverColor")..tostring(#nTable.DemandeBraquage + #nTable.DemandeBraquageAttente)}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("voltre:staff:hacker", function(result, result2, result3)
                        nTable.DemandeBraquage = result
                        nTable.DemandeBraquageAttente = result2
                        nTable.BraquageBrinks = result3
                    end)
                end
            }, sub_Server_Robbery_Brinks_Pendings)
            RageUI.Button("Listes des braquages Brinks", nil, {RightLabel=ESX.Config("serverColor")..tostring(#nTable.BraquageBrinks)}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("voltre:staff:hacker", function(result, result2, result3)
                        nTable.DemandeBraquage = result
                        nTable.DemandeBraquageAttente = result2
                        nTable.BraquageBrinks = result3
                    end)
                end
            }, sub_Server_Robbery_Brinks_List)

        end)

        RageUI.IsVisible(sub_Server_Robbery_Fleecas, function()
            for k,v in pairs(Fleeca.posFleeca) do
                if v.drills then
                    RageUI.Button(k.." - "..v.label.."", "Drills: "..#v.drills.."\nMin par casier: ~y~"..v.moneywin.min.."$~s~\nMax par casier: ~y~"..v.moneywin.max.."$~s~", {}, true, {
                        onSelected = function()
                            SuppConfirm = voltre.fct.confirm("Voulez-vous vraiment supprimer ce Braquage ? ")
                            if SuppConfirm then
                                TriggerServerEvent("voltre:fleeca:braquage:supp", k)
                            end
                        end
                    })
                else
                    RageUI.Button(k.." - "..v.label.."", "Drills: 0\nMin par casier: ~y~"..v.moneywin.min.."$~s~\nMax par casier: ~y~"..v.moneywin.max.."$~s~", nil, {}, true, {
                        onSelected = function()
                            SuppConfirm = voltre.fct.confirm("Voulez-vous vraiment supprimer ce Braquage ? ")
                            if SuppConfirm then
                                TriggerServerEvent("voltre:fleeca:braquage:supp", k)
                            end
                        end
                    })
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Robbery_Fleeca_Create, function()
            if dataFleeca == nil then dataFleeca = {} end
            if dataFleeca.rewards == nil then dataFleeca.rewards = {0, 1} end
            if dataFleeca.zone == nil then dataFleeca.zone = {} end
            if dataFleeca.label == nil then dataFleeca.label = "Fleeca Bank" end
            if dataFleeca.drills then
                for k,v in pairs(dataFleeca.drills) do
                    if v.rotation == nil then v.rotation = {} v.rotation.z = 0.0 end
                    DrawMarker(44, v.pos.x, v.pos.y, v.pos.z,  0.0, 0.0, 0.0,  0.0, 0.0, v.rotation.z,  0.5, 0.5, 0.5, 255, 255, 255, 255, false, false, 2, false, false, false, false)
                    DrawMarker(26, v.pos.x, v.pos.y, v.pos.z-0.98,  0.0, 0.0, 0.0,  0.0, 0.0, v.rotation.z,  0.5, 0.5, 0.5, 255, 255, 255, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(v.pos.x, v.pos.y, v.pos.z+0.15, ('Drill '..k))
                end
            end
            if dataFleeca.hackPos then
                DrawMarker(26, dataFleeca.hackPos.pos.x, dataFleeca.hackPos.pos.y, dataFleeca.hackPos.pos.z-0.98, 0.0, 0.0, 0.0, 0.0, 0.0, dataFleeca.hackPos.rotation.z, 0.55, 0.55, 0.55, 255, 0, 0, 255, false, false, 2, false, false, false, false)
                voltre.fct.draw.Text3DBar(dataFleeca.hackPos.pos.x, dataFleeca.hackPos.pos.y, dataFleeca.hackPos.pos.z+0.15, ('Position du Hack'))
            end

            RageUI.Button("Récompenses du Braquage", nil, {RightLabel = "Min "..dataFleeca.rewards[1].."$ Max "..dataFleeca.rewards[2].."$"}, true, {
                onSelected = function()
                    local Options = voltre.fct.input2("Récompenses du braquage Fleeca", true, {
                        {type = 'number', label = 'Montant Minimal', required = true, min = 0, max = 10000000, default=0},
                        {type = 'number', label = 'Montant Maximal', required = true, min = 1, max = 100000000, default=1},
                    }, false)
                    if Options == nil then return end
                    if #Options ~= 2 then return end
                    dataFleeca.rewards = Options
                end
            })

            RageUI.Button("Label du Braquage", nil, {RightLabel = dataFleeca.label or "Fleeca Bank"}, true, {
                onSelected = function()
                    local label = voltre.fct.input("Label du braquage (Exemple: Fleeca Bank)")
                    if label == nil then label = 'Fleeca Bank' end
                    dataFleeca.label = label
                end
            })

            RageUI.Button("Ajouter un point de zone de la Fleeca", nil, {}, true, {
                onSelected = function()
                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(dataFleeca.zone, vector2(pos.x, pos.y))

                    if zonefleeca == nil then
                        zonefleeca = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = "fleecazone",
                            debugGrid = true
                        })
                    else
                        zonefleeca.points[#zonefleeca.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #dataFleeca.zone > 0 then
                RageUI.Button("Retirer le dernier point de zone", nil, {}, true, {
                    onSelected = function()
                        dataFleeca.zone[#dataFleeca.zone] = nil

                        if zonefleeca ~= nil then
                            zonefleeca.points[#zonefleeca.points] = nil
                        end

                        if #dataFleeca.zone == 0 then
                            if zonefleeca ~= nil then
                                zonefleeca:destroy()
                                zonefleeca = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de zone", nil, {}, true, {
                    onSelected = function()
                        if zonefleeca ~= nil then
                            zonefleeca:destroy()
                            zonefleeca = nil
                        end

                        dataFleeca.zone = {}
                    end
                })
            end

            RageUI.Button("Position du Hack", "Prends en compte votre Heading", {RightLabel = dataFleeca.hackPos and "Défini" or nil}, true, {
                onSelected = function()
                    dataFleeca.hackPos = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId()), rotation = GetEntityRotation(PlayerPedId())}
                end,
                onActive = function()
                    if DoesEntityExist(previewProp) then 
                        DeleteEntity(previewProp)
                        previewProp = nil
                    end
                end
            })
            RageUI.Button("Séléctionner la porte blindé", nil, {RightLabel = dataFleeca.vault and "Défini" or nil}, true, {
                onSelected = function()
                    newdata = voltre.fct.game.SelectProps({"v_ilev_gb_vauldr", "hei_prop_heist_sec_door", "prop_bank_vaultdoor", "v_ilev_bk_vaultdoor"})
                    if newdata and newdata ~= nil and newdata.heading ~= nil then
                        print(json.encode(newdata))
                        dataFleeca.vault = newdata
                    end
                end,
                onActive = function()
                    if DoesEntityExist(previewProp) then 
                        DeleteEntity(previewProp)
                        previewProp = nil
                    end
                end
            })
            if dataFleeca.addDoor == nil then dataFleeca.addDoor = {} end

                RageUI.Button("Ajouter une porte supplémentaire", nil, {}, true, {
                    onSelected = function()
                        dataFleeca.addDoor[#dataFleeca.addDoor+1] = {}
                    end
                })

                if #dataFleeca.addDoor > 0 then
                    RageUI.Button("Retirer le dernier point de zone", nil, {}, true, {
                        onSelected = function()
                            dataFleeca.addDoor[#dataFleeca.addDoor] = nil
                        end
                    })
                    RageUI.Line()
                    for k,v in ipairs(dataFleeca.addDoor) do 
                        if v.hackpos then
                            DrawMarker(26, v.hackpos.pos.x, v.hackpos.pos.y, v.hackpos.pos.z-0.98, 0.0, 0.0, 0.0, 0.0, 0.0, v.hackpos.rotation.z, 0.55, 0.55, 0.55, 255, 0, 0, 255, false, false, 2, false, false, false, false)
                            voltre.fct.draw.Text3DBar(v.hackpos.pos.x, v.hackpos.pos.y, v.hackpos.pos.z+0.15, ('Position du Hack'))
                        end
                        RageUI.Button("Position du Hack #"..tostring(k), "Prends en compte votre Heading", {RightLabel = v.hackpos and "Défini" or nil}, true, {
                            onSelected = function()
                                v.hackpos = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId()), rotation = GetEntityRotation(PlayerPedId())}
                            end,
                            onActive = function()
                                if DoesEntityExist(previewProp) then 
                                    DeleteEntity(previewProp)
                                    previewProp = nil
                                end
                            end
                        })
                        RageUI.Button("Séléctionner la porte #"..tostring(k), nil, {RightLabel = v.doorprops and "Défini" or nil}, true, {
                            onSelected = function()
                                newdata = voltre.fct.game.SelectProps({"hei_v_ilev_bk_gate2_pris", "409280169"})
                                if newdata and newdata ~= nil and newdata.heading ~= nil then
                                    v.doorprops = newdata
                                end
                            end,
                            onActive = function()
                                if DoesEntityExist(previewProp) then 
                                    DeleteEntity(previewProp)
                                    previewProp = nil
                                end
                            end
                        })
                        RageUI.Line()
                    end
                end

            RageUI.Button(('Ajouter des positions de drills (%s) position'):format(dataFleeca.drills and #dataFleeca.drills or 0), 'Rapprochez-vous du casier autant que possible et placez-vous au centre.\n[E] pour retirer la dernière position\n', {}, true, {
                onActive = function()
                    if IsControlJustPressed(0, 54) then
                        dataFleeca.drills[#dataFleeca.drills] = nil
                    end
                end,
                onSelected = function()
                    if not dataFleeca.drills then
                        dataFleeca.drills = {}
                    end
                    dataFleeca.drills[#dataFleeca.drills+1] = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId()), rotation = GetEntityRotation(PlayerPedId())}
                end
            })
            
            
            RageUI.Button("~g~Confirmer", nil, {}, true, {
                onSelected = function()
                    RageUI.GoBack()
                    TriggerServerEvent("Staff:Fleeca:Create", dataFleeca)
                    dataFleeca = {}
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Robbery_Brinks_List, function()
            for k,v in pairs(nTable.BraquageBrinks) do
                RageUI.Button("Brinks - "..v.name.." ("..k..")", "Nombre de Protecteur : "..v.nbrPedAlive.."\nPosition : Y pour vous téléporter\nEntrée : Supprimer le Brinks", {}, true, {
                    onSelected = function()
                        
                    end,
                    onActive = function()
                        if IsControlJustPressed(0, 246) then
                            SetEntityCoords(PlayerPedId(), v.position.x, v.position.y, v.position.z)
                        end
                    end
                })
            end
        end)

        RageUI.IsVisible(sub_Server_Robbery_Brinks_Pendings, function()
            RageUI.Separator('En attente')
            for k,v in pairs(nTable.DemandeBraquage) do
                RageUI.Button(v.id.." - "..v.name.." ("..k..")", "Temps passer : "..v.timepassed.."/"..v.secondtowait.." secondes", {
                    onSelected = function()
                        
                    end
                }, true, {})
            end
            RageUI.Separator('Joueur déconnecter')
            for k,v in pairs(nTable.DemandeBraquageAttente) do
                RageUI.Button("", nil, {
                    onSelected = function()
                        RageUI.Button(v.id.." - "..v.name.." ("..v.phonenumber..")", "Fini", {
                            onSelected = function()
                                
                            end
                        }, true, {})
                    end
                }, true, {})
            end
        end)

        RageUI.IsVisible(sub_Server_Elevators, function()
            RageUI.Button("Créer un ascenseur", nil, {}, true, {}, sub_Server_Elevators_Create)
            RageUI.Separator("↓↓ Liste des ascenseurs ↓↓")

                for k, v in pairs(AscenseurList) do
                    RageUI.Button(v.name,
                    ("Nombre de points : %s"):format(#v.data), {}, true, {
                        onSelected = function()
                            local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer cette ascenseur ?")
                            if result == true then
                                TriggerServerEvent("voltre:ascenseur:remove",v.name)
                            end
                        end
                    })
                end
        end)

        RageUI.IsVisible(sub_Server_Elevators_Create, function()
            RageUI.Button("Nom de l'ascenseur", nil,
                {
                    RightLabel = nTable.elevatorCreate.name == nil and 'Ascenseur' or
                        nTable.elevatorCreate.name
                }, true, {
                    onSelected = function()
                        local name = voltre.fct.input("Nom de l'ascenseur")
                        if name ~= nil then
                            nTable.elevatorCreate["name"] = name
                        end
                    end
                })

            RageUI.Button("Position centrale", nil, { RightLabel = nTable.elevatorCreate["pospos"] == nil and "" or "Defini"},
                true, {
                    onSelected = function()
                        nTable.elevatorCreate["pospos"] = GetEntityCoords(PlayerPedId())
                    end
            })

            RageUI.Button("Points", nil, { RightLabel = ("%s points"):format(#nTable.elevatorCreate.positions) },
                true, {
                    onSelected = function()
                    end
            }, sub_Server_Elevators_Create_Points)

            RageUI.Button("Créer un ascenseur", nil, {}, true, {
                onSelected = function()
                    -- 0 elements = return
                    ---nTable.elevatorCreate.name, nTable.elevatorCreate.positions, nTable.elevatorCreate.jobs
                    TriggerServerEvent('voltre:ascenseur:create', nTable.elevatorCreate["name"],
                        nTable.elevatorCreate["positions"], nTable.elevatorCreate["pospos"])
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Elevators_Create_Points, function()
            RageUI.Button("Ajouter un point", "La position et l'orientation sera celle de votre personnage.", {},
            true, {
                onSelected = function()
                    local input = {
                        [1] = voltre.fct.input("Nom de l'étage ? ")
                    }

                    if input ~= nil and input[1] ~= nil then
                        if nTable.elevatorCreate['positions'] == nil then
                            nTable.elevatorCreate['positions'] = {}
                        end

                        local playerCoords = GetEntityCoords(PlayerPedId())
                        local newPosition = vector3(playerCoords.x, playerCoords.y, playerCoords.z)
                        table.insert(nTable.elevatorCreate['positions'], {
                            pos = newPosition,
                            heading = GetEntityHeading(PlayerState.ped),
                            label = input[1] or ("Etage %s"):format(#nTable.elevatorCreate['jobs'] + 1)
                        })
                    end
                end
            })

            RageUI.Separator("↓↓ Liste des étages ↓↓")

            if nTable.elevatorCreate['positions'] then
                for k, v in ipairs(nTable.elevatorCreate['positions']) do
                    RageUI.Button(v.label, "Appuyez sur ESPACE + Fleche (Haut/Bas) pour trier les étages.",
                        { LeftBadge = v.locked == true and RageUI.BadgeStyle.Lock, RightLabel = "Retirer" }, true, {
                            onActive = function()
                                if IsControlPressed(0, 22) and IsControlJustPressed(0, 172) then
                                    if k > 1 then
                                        local temp = nTable.elevatorCreate['positions'][k]
                                        nTable.elevatorCreate['positions'][k] = nTable.elevatorCreate
                                            ['positions'][k - 1]
                                        nTable.elevatorCreate['positions'][k - 1] = temp
                                    end
                                elseif IsControlPressed(0, 22) and IsControlJustPressed(0, 173) then
                                    if k < #nTable.elevatorCreate['positions'] then
                                        local temp = nTable.elevatorCreate['positions'][k]
                                        nTable.elevatorCreate['positions'][k] = nTable.elevatorCreate
                                            ['positions'][k + 1]
                                        nTable.elevatorCreate['positions'][k + 1] = temp
                                    end
                                end
                            end,

                            onSelected = function()
                                table.remove(nTable.elevatorCreate['positions'], k)
                            end
                        })
                    DrawMarker(1, v.pos.x, v.pos.y, v.pos.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(v.pos.x, v.pos.y, v.pos.z+0.15, (v.label))
                end
            end
        end)

        RageUI.IsVisible(sub_Server_Companies, function() 
            local Types = {
                ["Farm"] = true, 
                ["Mécano"] = true, 
                ["Police"] = true, 
                ["Ambulance"] = true, 
                ["Bar"] = true, 
                ["Restaurant"] = true
            }

            RageUI.Button("Rechercher une Entreprise", nil, {RightLabel = searchentreprise}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Rechercher une Entreprise (Nom, Setjob, Type)")
                    if input and input ~= "" then
                        searchentreprise = input
                    end
                end
            })
            if searchentreprise ~= nil then    
                RageUI.Button("Annuler la recherche", nil, {}, true, {
                    onSelected = function()
                        searchentreprise = nil
                    end
                })
            end

            RageUI.Checkbox("Ouvrir toutes Collapsibles", nil, nTable.OpenAllEntreprisesCollap, {}, {
                onChecked = function()
                    nTable.OpenAllEntreprisesCollap = true
                    -- RageUI.SetAllCollapsibleStates(false)

                    for k,v in pairs(Types) do 
                        RageUI.SetCollapsibleState("Entreprises "..k, false)
                    end
                end,
                onUnChecked = function()
                    nTable.OpenAllEntreprisesCollap = false
                    -- RageUI.SetAllCollapsibleStates(true)

                    for k,v in pairs(Types) do 
                        RageUI.SetCollapsibleState("Entreprises "..k, true)
                    end
                end
            })

            RageUI.Checkbox("Afficher l'option création d'entreprise", nil, nTable.ShowCreateEntreprise, {}, {
                onChecked = function()
                    nTable.ShowCreateEntreprise = true
                end,
                onUnChecked = function()
                    nTable.ShowCreateEntreprise = false
                end
            })

            local function AmIConcerning(entrepriseType)
                if searchentreprise ~= nil then
                    if Types[entrepriseType] == nil then return end
                    for k,v in pairs(nTable.Entreprises2[entrepriseType]) do
                        if string.find(v.label, searchentreprise) or string.find(v.name, searchentreprise) or string.find(v.type, searchentreprise) then
                            return true
                        end
                    end
                    return false
                else
                    return false
                end
            end

            local function ShowEntrepriseList(entrepriseType, onSelect)
                voltre.DebugPrint(entrepriseType, Types[entrepriseType] == nil)
                if Types[entrepriseType] == nil then return end
                for k,v in pairs(nTable.Entreprises2[entrepriseType]) do
                    if v.type ~= entrepriseType then goto continue end
                    if searchentreprise ~= nil then
                        if string.find(v.label, searchentreprise) or string.find(v.name, searchentreprise) or string.find(v.type, searchentreprise) then
                            RageUI.Button(v.label, nil, {RightLabel=v.type}, true, {
                                onActive = function()
                                    RageUI.Info("Entreprise "..v.label, {"Nom de l'Entreprise : ", "Setjob de l'Entreprise : ","Type de l'Entreprise : "}, {v.label,v.name,v.type})
                                end,
                                onSelected = function()
                                    nTable.SelectedEntreprise = v
                            
                                    ESX.TriggerServerCallback("Voltre:GetMemberOfSociety", function(result) 
                                        nTable.SelectedEntreprise.members = result
                                    end, "staff", nTable.SelectedEntreprise.name)

                                    if onSelect then
                                        onSelect(v)
                                    end
                                end
                            }, sub_Server_Companies_Selected) 
                        end
                    else
                        RageUI.Button(v.label, nil, {RightLabel=v.type}, true, {
                            onActive = function()
                                RageUI.Info("Entreprise "..v.label, {"Nom de l'Entreprise : ", "Setjob de l'Entreprise : ","Type de l'Entreprise : "}, {v.label,v.name,v.type})
                            end,
                            onSelected = function()
                                nTable.SelectedEntreprise = v
                        
                                ESX.TriggerServerCallback("Voltre:GetMemberOfSociety", function(result) 
                                    nTable.SelectedEntreprise.members = result
                                end, "staff", nTable.SelectedEntreprise.name)

                                if onSelect then
                                    onSelect(v)
                                end
                            end
                        }, sub_Server_Companies_Selected) 
                    end
                    ::continue::
                end
            end

            if not searchentreprise or (searchentreprise and AmIConcerning("Farm")) then
                RageUI.Collapsible("Entreprises Farm", nil, not nTable.OpenAllEntreprisesCollap, function()
                    if nTable.ShowCreateEntreprise then
                        RageUI.Button("Créer une Entreprise Farm", nil, {}, true, {
                            onSelected = function()
                                PositionCoffreEntreprise = nil
                                namerecolteitem = nil
                                labelrecolteitem = nil
                                nametraitementitem = nil
                                labeltraitementitem = nil
                                PositionRecolte = nil
                                PositionTraitement = nil
                                PositionVestiaire = nil
                            end
                        }, sub_Server_Companies_Create_Farm)
                    end  
                    ShowEntrepriseList("Farm")
                end)
            end
            if not searchentreprise or (searchentreprise and AmIConcerning("Mécano")) then
                RageUI.Collapsible("Entreprises Mécano", nil, not nTable.OpenAllEntreprisesCollap, function()
                    if nTable.ShowCreateEntreprise then
                        RageUI.Button("Créer une Entreprise Mécano", nil, {}, true, {
                            onSelected = function()
                                PositionCustom1 = nil
                                PositionCustom2 = nil
                                PositionCustom3 = nil
                                PositionCoffre = nil
                                PositionVestiaire = nil
                            end
                        }, sub_Server_Companies_Create_Mecano)
                    end
                    ShowEntrepriseList("Mécano")
                end)
            end
            if not searchentreprise or (searchentreprise and AmIConcerning("Police")) then
                RageUI.Collapsible("Entreprises Police", nil, not nTable.OpenAllEntreprisesCollap, function()
                    if nTable.ShowCreateEntreprise then
                        RageUI.Button("Créer une Entreprise Police", nil, {}, true, {
                            onSelected = function()
                                nTable.Cellule = {}
                            end
                        }, sub_Server_Companies_Create_Police)
                    end
                    ShowEntrepriseList("Police")
                end)
            end
            if not searchentreprise or (searchentreprise and AmIConcerning("Ambulance")) then
                RageUI.Collapsible("Entreprises Ambulance", nil, not nTable.OpenAllEntreprisesCollap, function()
                    if nTable.ShowCreateEntreprise then
                        RageUI.Button("Créer une Entreprise Ambulance", nil, {}, true, {
                            onSelected = function()
                            end
                        }, sub_Server_Companies_Create_Ambulance)
                    end
                    ShowEntrepriseList("Ambulance")
                end)
            end
            if not searchentreprise or (searchentreprise and AmIConcerning("Bar")) then
                RageUI.Collapsible("Entreprises Bar", nil, not nTable.OpenAllEntreprisesCollap, function()
                    if nTable.ShowCreateEntreprise then
                        RageUI.Button("Créer une Entreprise Bar", nil, {}, true, {
                            onSelected = function()
                            end
                        }, sub_Server_Companies_Create_Bar)
                    end
                    ShowEntrepriseList("Bar")
                end)
            end
            if not searchentreprise or (searchentreprise and AmIConcerning("Restaurant")) then
                RageUI.Collapsible("Entreprises Restaurant", nil, not nTable.OpenAllEntreprisesCollap, function()
                    if nTable.ShowCreateEntreprise then
                        RageUI.Button("Créer une Entreprise Restaurant", nil, {}, true, {
                            onSelected = function()
                                nTable.CreateRestaurantCrafts = {}
                                
                                ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
                                    nTable.RestaurantItemCanAdd = items
                                end)
                            end
                        }, sub_Server_Companies_Create_Restaurant)
                    end 
                    ShowEntrepriseList("Restaurant", function(result)
                        if type(result.crafts) == "table" then
                            nTable.CreateRestaurantCrafts = result.crafts
                        else
                            nTable.CreateRestaurantCrafts = json.decode(result.crafts)
                        end
                        ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
                            nTable.RestaurantItemCanAdd = items
                        end)
                    end)
                end) 
            end
        end)
        
        RageUI.IsVisible(sub_Server_Companies_Selected, function()
            while nTable.SelectedEntreprise == nil do
                return RageUI.Separator("Chargement...")
            end

            if nTable.SelectedEntreprise.label ~= nil and nTable.SelectedEntreprise.name ~= nil and nTable.SelectedEntreprise.type ~= nil then
                RageUI.InfoPanel({
                    title = "Entreprise sélectionnée",
                    items = {
                        { label = "Nom", value = nTable.SelectedEntreprise.label },
                        { label = "Type d'entreprise", value = nTable.SelectedEntreprise.type },
                        { label = "Setjob", value = nTable.SelectedEntreprise.name },
                        { label = "Nombre de membre", value = (nTable.SelectedEntreprise.members ~= nil and #nTable.SelectedEntreprise.members or "N/A") },
                    }
                })
            else 
                return RageUI.Separator("Chargement...")
            end

            RageUI.Button("Liste des membres", nil, {Voltre = {id = "staff-plylistsociety", LoadingOnSelect = 300, description = "Chargement de la liste des membres."}}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("Voltre:GetMemberOfSociety", function(result) 
                        nTable.SelectedEntreprise.members = result
                    end, "staff", nTable.SelectedEntreprise.name)
                end
            }, sub_Server_Companies_Selected_Members)

            RageUI.Button("~r~Supprimer l'entreprise légal", false , {}, true , {
                onSelected = function()
                    local result = voltre.fct.confirm("Voulez-vous supprimer cette Entreprise ?")
                    if result == true then
                        local deletedName = nTable.SelectedEntreprise.name
                        local deletedType = nTable.SelectedEntreprise.type
                        if deletedType == "Mécano" then
                            TriggerServerEvent("Voltre:DeleteMecano", deletedName)
                        elseif deletedType == "Bar" then
                            TriggerServerEvent("Voltre:DeleteBars", deletedName)
                        elseif deletedType == "Farm" then
                            TriggerServerEvent("Voltre:DeleteFarms", deletedName)
                        elseif deletedType == "Police" then
                            TriggerServerEvent("Voltre:DeletePolice", deletedName)
                        elseif deletedType == "Ambulance" then
                            TriggerServerEvent("Voltre:DeleteAmbulance", deletedName)
                        elseif deletedType == "Restaurant" then
                            TriggerServerEvent("Voltre:DeleteRestaurant", deletedName)
                        end
                        nTable.Entreprises[deletedName] = nil
                        if nTable.Entreprises2[deletedType] then
                            nTable.Entreprises2[deletedType][deletedName] = nil
                        end
                        nTable.SelectedEntreprise = nil
                        RageUI.GoBack()
                        Citizen.SetTimeout(600, function()
                            ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                                nTable.Entreprises = data
                                nTable.Entreprises2 = data2
                            end)
                        end)
                    end
                end
            })
            if nTable.SelectedEntreprise.type == "Farm" then
                local listeee = {"a la récolte","au traitement","a la vente","au patron","au vestiaire"}
                for i=1, #listeee, 1 do
                    RageUI.Button('Se téléporter '..listeee[i], nil, {}, true, {
                        onSelected = function()
                            if i == 1 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosRecolte.x, nTable.SelectedEntreprise.PosRecolte.y, nTable.SelectedEntreprise.PosRecolte.z)
                            elseif i == 2 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosTraitement.x, nTable.SelectedEntreprise.PosTraitement.y, nTable.SelectedEntreprise.PosTraitement.z)
                            elseif i == 3 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVente.x, nTable.SelectedEntreprise.PosVente.y, nTable.SelectedEntreprise.PosVente.z)
                            elseif i == 4 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBoss.x, nTable.SelectedEntreprise.PosBoss.y, nTable.SelectedEntreprise.PosBoss.z)
                            elseif i == 5 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVestiaire.x, nTable.SelectedEntreprise.PosVestiaire.y, nTable.SelectedEntreprise.PosVestiaire.z)
                            end
                        end
                    })
                end
            elseif nTable.SelectedEntreprise.type == "Mécano" then
                local listeee = {"au point custom 1","au Point custom 2","au Point custom 3","au patron","au vestiaire"}
                for i=1, #listeee, 1 do
                    RageUI.Button('Se téléporter '..listeee[i], nil, {}, true, {
                        onSelected = function()
                            if i == 1 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosCustom.x, nTable.SelectedEntreprise.PosCustom.y, nTable.SelectedEntreprise.PosCustom.z)
                            elseif i == 2 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosCustom2.x, nTable.SelectedEntreprise.PosCustom2.y, nTable.SelectedEntreprise.PosCustom2.z)
                            elseif i == 3 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosCustom3.x, nTable.SelectedEntreprise.PosCustom3.y, nTable.SelectedEntreprise.PosCustom3.z)
                            elseif i == 4 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBoss.x, nTable.SelectedEntreprise.PosBoss.y, nTable.SelectedEntreprise.PosBoss.z)
                            elseif i == 5 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVestiaire.x, nTable.SelectedEntreprise.PosVestiaire.y, nTable.SelectedEntreprise.PosVestiaire.z)
                            end
                        end
                    })
                end
                RageUI.Button("Refresh setjob", "Si il est déjà initialisé ça ne changera rien.", {}, true, {
                    onSelected = function()
                        TriggerServerEvent("Voltre:mecano:refreshSetJob", nTable.SelectedEntreprise.name)
                    end
                })
            elseif nTable.SelectedEntreprise.type == "Bar" then
                local listeee = {"au bar","au coffre","au vestiaire"}
                for i=1, #listeee, 1 do
                    RageUI.Button('Se téléporter '..listeee[i], nil, {}, true, {
                        onSelected = function()
                            if i == 1 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBar.x, nTable.SelectedEntreprise.PosBar.y, nTable.SelectedEntreprise.PosBar.z)
                            elseif i == 2 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBoss.x, nTable.SelectedEntreprise.PosBoss.y, nTable.SelectedEntreprise.PosBoss.z)
                            elseif i == 3 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVestiaire.x, nTable.SelectedEntreprise.PosVestiaire.y, nTable.SelectedEntreprise.PosVestiaire.z)
                            end
                        end
                    })
                end
                RageUI.Button("Refresh setjob", "Si il est déjà initialisé ça ne changera rien.", {}, true, {
                    onSelected = function()
                        TriggerServerEvent("Voltre:bar:refreshSetJob", nTable.SelectedEntreprise.name)
                    end
                })
            elseif nTable.SelectedEntreprise.type == "Restaurant" then
                local listeee = {"au coffre","au vestiaire", "a la cuisine"}
                for i=1, #listeee, 1 do
                    RageUI.Button('Se téléporter '..listeee[i], nil, {}, true, {
                        onSelected = function()
                            if i == 1 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBoss.x, nTable.SelectedEntreprise.PosBoss.y, nTable.SelectedEntreprise.PosBoss.z)
                            elseif i == 2 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVestiaire.x, nTable.SelectedEntreprise.PosVestiaire.y, nTable.SelectedEntreprise.PosVestiaire.z)
                            elseif i == 3 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosRecolte.x, nTable.SelectedEntreprise.PosRecolte.y, nTable.SelectedEntreprise.PosRecolte.z)
                            end
                        end
                    })
                end
                RageUI.Button("Gérer les crafts", nil, {}, true, {
                    onSelected = function()
                        
                    end
                }, sub_Server_Companies_Selected_Crafts)
                RageUI.Button("Gérer les bornes de commande", nil, {}, true, {
                    onSelected = function()
                        -- Handle restaurants created before the order-points update
                        if type(nTable.SelectedEntreprise.orderPoints) ~= "table" then
                            nTable.SelectedEntreprise.orderPoints = {}
                        end
                        nTable.EditRestaurantOrderPoints = {}
                        for i, pos in pairs(nTable.SelectedEntreprise.orderPoints) do
                            table.insert(nTable.EditRestaurantOrderPoints, {
                                x = pos.x or pos[1],
                                y = pos.y or pos[2],
                                z = pos.z or pos[3],
                            })
                        end
                    end
                }, sub_Server_Companies_Selected_Restaurant_OrderPoints)
                RageUI.Button("Refresh le point de Stockage", "Si il est déjà initialisé ça ne changera rien.", {}, true, {
                    onSelected = function()
                        TriggerServerEvent("voltre:addRestaurantFarm", nTable.SelectedEntreprise.name)
                    end
                })
            elseif nTable.SelectedEntreprise.type == "Ambulance" then
                local listeee = {"au coffre","au vestiaire"}
                for i=1, #listeee, 1 do
                    RageUI.Button('Se téléporter '..listeee[i], nil, {}, true, {
                        onSelected = function()
                            if i == 1 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBoss.x, nTable.SelectedEntreprise.PosBoss.y, nTable.SelectedEntreprise.PosBoss.z)
                            elseif i == 2 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVestiaire.x, nTable.SelectedEntreprise.PosVestiaire.y, nTable.SelectedEntreprise.PosVestiaire.z)
                            end
                        end
                    })
                end
            elseif nTable.SelectedEntreprise.type == "Police" then
                local listeee = {"a l'armuries","au coffre","au vestiaire"}
                for i=1, #listeee, 1 do
                    RageUI.Button('Se téléporter '..listeee[i], nil, {}, true, {
                        onSelected = function()
                            if i == 1 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosArmory.x, nTable.SelectedEntreprise.PosArmory.y, nTable.SelectedEntreprise.PosArmory.z)
                            elseif i == 2 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosBoss.x, nTable.SelectedEntreprise.PosBoss.y, nTable.SelectedEntreprise.PosBoss.z)
                            elseif i == 3 then
                                SetEntityCoords(PlayerPedId(), nTable.SelectedEntreprise.PosVestiaire.x, nTable.SelectedEntreprise.PosVestiaire.y, nTable.SelectedEntreprise.PosVestiaire.z)
                            end
                        end
                    })
                end
            end
            RageUI.Line()
            RageUI.Button("Branding (couleur, logo, description)", "Personnalisez l'affichage public de l'entreprise", {}, true, {
                onSelected = function()
                    nTable.EditRestaurantBrandColor = nTable.SelectedEntreprise.brandColor or "#e74c3c"
                    nTable.EditRestaurantBrandLogo = nTable.SelectedEntreprise.logo or ""
                    nTable.EditRestaurantBrandDescription = nTable.SelectedEntreprise.description or ""
                end
            }, sub_Server_Companies_Selected_Restaurant_Brand)
            RageUI.Button('Ouvrir le coffre de l\'entreprise', nil, {}, true, {
                onSelected = function()
                    RageUI.CloseAll()
                    ESX.TriggerServerCallback('voltre:getCoffre', function(data, id)
                        if data then
                            local inventory = data
                            inventory.weight = 0
                            inventory.id = id
                            inventory.maxWeight = 1000
                            inventory.type = "SOCIETY"
                            TriggerEvent("inventory:openTarget",inventory)
                        end
                    end, nTable.SelectedEntreprise.name, "SOCIETY", 1000)
                end
            })
            RageUI.Button("Garage de l'entreprise", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("voltre:staff:getsocietyVeh", function(result1)
                        nTable.SelectedEntreprise.Garage = result1
                    end, nTable.SelectedEntreprise.name)
                end
            }, sub_Server_Companies_Selected_Garage)
            RageUI.Button("Setjob de l'entreprise", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("AdminMenu:getJobsGrades", function(grade)
                        nTable.allGrades = grade
                    end, nTable.SelectedEntreprise.name)
                end
            }, sub_Server_Companies_Selected_SetJob)
        end)

        RageUI.IsVisible(sub_Server_Companies_Selected_Crafts, function()
            RageUI.Separator("Création des crafts du restaurant "..nTable.SelectedEntreprise.label)
            RageUI.Line()
            RageUI.Button('Rechercher un craft', nil, {}, true, {
                onSelected = function() 
                   local input = voltre.fct.input("Que voulez faire rechercher ?")
                   if not input then return end
                   RechercheCraftResto = string.lower(input)
                end
            })
            RageUI.Button('Arreter la recherche', nil, {}, true, {
                onSelected = function() 
                    RechercheCraftResto = nil
                end
            })
            RageUI.Button('Ajouter un craft', nil, {}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemlabel = ""
                    nTable.CreateRestaurantCraftsItemname = ""
                    nTable.CreateRestaurantCraftsItemTime = 2
                    nTable.CreateRestaurantCraftsItemCategory = "Menu"
                    nTable.CreateRestaurantCraftsItemSellPrice = 20
                    nTable.CreateRestaurantCraftsItemOrderable = true
                    ResetCraftMetabolism()
                end
            }, sub_Server_Companies_Selected_Crafts_Create)
            RageUI.Line()
            for k,v in pairs(nTable.CreateRestaurantCrafts) do
                if RechercheCraftResto ~= nil then
                    if string.find(string.lower(v.Item), RechercheCraftResto) or string.find(string.lower(v.Label), RechercheCraftResto) then
                        RageUI.Button(v.Item.." - "..v.Label.." ("..v.Time..")", "Temps: "..v.Time.."\nCategory: "..v.Category.."\nIcon: "..v.Icon, {}, true, {
                            onSelected = function() 
                                local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer ce craft ?")
                                if result == true then
                                    nTable.CreateRestaurantCrafts[k] = nil
                                    TriggerServerEvent('voltre:editRestaurant', nTable.SelectedEntreprise.name, nTable.CreateRestaurantCrafts)
                                end
                            end
                        }) 
                    end
                else
                    RageUI.Button(v.Item.." - "..v.Label.." ("..v.Time..")", "Temps: "..v.Time.."\nCategory: "..v.Category.."\nIcon: "..v.Icon, {}, true, {
                        onSelected = function() 
                            local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer ce craft ?")
                            if result == true then
                                nTable.CreateRestaurantCrafts[k] = nil
                                TriggerServerEvent('voltre:editRestaurant', nTable.SelectedEntreprise.name, nTable.CreateRestaurantCrafts)
                            end
                        end
                    }) 
                end
            end
        end)
        
        
        RageUI.IsVisible(sub_Server_Companies_Selected_Crafts_Create, function()
            RageUI.Button('Nom de l\'item', nil, {RightLabel = nTable.CreateRestaurantCraftsItemname}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemname = voltre.fct.input("Nom de l'item")
                end
            })
            RageUI.Button('Label de l\'item', nil, {RightLabel = nTable.CreateRestaurantCraftsItemlabel}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemlabel = voltre.fct.input("Label de l'item")
                end
            })
            RageUI.Button('Temps de craft', nil, {RightLabel = nTable.CreateRestaurantCraftsItemTime}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemTime = tonumber(voltre.fct.input("Temps de craft en seconde"))
                end
            })
            RageUI.Button('Catégorie (borne)', "Groupe d'affichage dans la borne de commande (ex: Burgers, Boissons, Desserts...)",
                { RightLabel = nTable.CreateRestaurantCraftsItemCategory or "Menu" }, true, {
                onSelected = function()
                    local input = voltre.fct.input("Catégorie de l'item")
                    if input and input ~= "" then
                        nTable.CreateRestaurantCraftsItemCategory = input
                    end
                end
            })
            RageUI.Button('Prix de vente', "Prix facturé au client à la borne.",
                { RightLabel = "$"..tostring(nTable.CreateRestaurantCraftsItemSellPrice or 20) }, true, {
                onSelected = function()
                    local n = tonumber(voltre.fct.input("Prix de vente en $"))
                    if n and n >= 0 then
                        nTable.CreateRestaurantCraftsItemSellPrice = n
                    end
                end
            })
            RageUI.Checkbox('Commandable à la borne', "Décoche pour un craft interne uniquement (non visible par les clients).",
                nTable.CreateRestaurantCraftsItemOrderable == true, {}, {
                onChecked = function() nTable.CreateRestaurantCraftsItemOrderable = true end,
                onUnChecked = function() nTable.CreateRestaurantCraftsItemOrderable = false end,
            })
            RageUI.Button('Items require', nil, {}, true, {
                onSelected = function() 
                    local optionlist = {}
                    for k,v in pairs(nTable.RestaurantItemCanAdd) do
                        table.insert(optionlist, {value=v.name,label=v.name.." - "..v.label, label2 = v.label})
                    end
                    nTable.CreateRestaurantCraftsRequirmements = {}
                    local result2 = voltre.fct.input("Votre choix", true, {
                        {type = 'multi-select', label = 'Qu\'elles items sont require pour votre craft',options=optionlist, searchable = true},})
                    if result2 == nil then return end
                    for k,v in pairs(result2) do
                        local Label = v
                        for x,y in pairs(optionlist) do
                            if y.value == v then
                                Label = y.label2
                                break
                            end
                        end
                        table.insert(nTable.CreateRestaurantCraftsRequirmements, {
                            Label = Label,
                            ItemName = v,
                            Icon = "../../assets/img/foodjobs/"..v..".webp",
                            Amount = tonumber(voltre.fct.input("Nombre de "..Label.." require")),
                        })
                    end
                end
            })

            RenderRestaurantCraftMetabolism()

            RageUI.Button('Confirmer l\'ajout', nil, {}, true, {
                onSelected = function() 
                    EnsureCraftMetabolism()
                    nTable.CreateRestaurantCrafts[nTable.CreateRestaurantCraftsItemname] = {
                        Item = nTable.CreateRestaurantCraftsItemname,
                        Label = nTable.CreateRestaurantCraftsItemlabel,
                        Description = nTable.CreateRestaurantCraftsItemlabel,
                        Category = nTable.CreateRestaurantCraftsItemCategory or "Menu",
                        Icon = "../../assets/img/foodjobs/"..nTable.CreateRestaurantCraftsItemname..".webp",
                        Time = nTable.CreateRestaurantCraftsItemTime,
                        SellPrice = nTable.CreateRestaurantCraftsItemSellPrice or 20,
                        Orderable = nTable.CreateRestaurantCraftsItemOrderable ~= false,
                        Requirements = nTable.CreateRestaurantCraftsRequirmements,
                        Metabolism = nTable.CreateRestaurantCraftsMetabolism,
                    }
                    table.insert(nTable.RestaurantItemCanAdd, {name = nTable.CreateRestaurantCraftsItemname,label = nTable.CreateRestaurantCraftsItemlabel})
                    TriggerServerEvent('voltre:editRestaurant', nTable.SelectedEntreprise.name, nTable.CreateRestaurantCrafts)
                    RageUI.GoBack()
                end
            })
        end)

        -- ── Entreprise: edit branding (all types) ─────────────────────────
        RageUI.IsVisible(sub_Server_Companies_Selected_Restaurant_Brand, function()
            if nTable.SelectedEntreprise == nil then
                return RageUI.Separator("Aucune entreprise sélectionnée")
            end
            RageUI.Separator("~b~Branding : "..(nTable.SelectedEntreprise.label or ""))
            RageUI.Button("Couleur principale", nil, { RightLabel = nTable.EditRestaurantBrandColor or "#e74c3c" }, true, {
                onSelected = function()
                    local input = lib.inputDialog('Couleur de l\'entreprise', {
                        { type = 'color', label = 'Couleur principale (hex)', format = 'hex', default = nTable.EditRestaurantBrandColor or '#e74c3c' }
                    }, { allowCancel = true })
                    if input and input[1] then
                        nTable.EditRestaurantBrandColor = input[1]
                    end
                end
            })
            RageUI.Button("Logo (URL)", nil, { RightLabel = (nTable.EditRestaurantBrandLogo ~= "" and "Définit" or "Aucun") }, true, {
                onSelected = function()
                    local input = lib.inputDialog('Logo du restaurant', {
                        { type = 'input', label = 'URL de l\'image', default = nTable.EditRestaurantBrandLogo or '' }
                    }, { allowCancel = true })
                    if input ~= nil then
                        nTable.EditRestaurantBrandLogo = input[1] or ""
                    end
                end
            })
            RageUI.Button("Description", nil, { RightLabel = (nTable.EditRestaurantBrandDescription ~= "" and "Définie" or "Aucune") }, true, {
                onSelected = function()
                    local input = lib.inputDialog('Description du restaurant', {
                        { type = 'textarea', label = 'Description', default = nTable.EditRestaurantBrandDescription or '', rows = 4 }
                    }, { allowCancel = true })
                    if input ~= nil then
                        nTable.EditRestaurantBrandDescription = input[1] or ""
                    end
                end
            })
            RageUI.Line()
            RageUI.Button("Enregistrer", nil, { Color = { BackgroundColor = { 0, 200, 80, 120 } } }, true, {
                onSelected = function()
                    TriggerServerEvent("voltre:entreprise:updateBrand",
                        nTable.SelectedEntreprise.type,
                        nTable.SelectedEntreprise.name,
                        {
                            brandColor = nTable.EditRestaurantBrandColor or "#e74c3c",
                            logo = nTable.EditRestaurantBrandLogo or "",
                            description = nTable.EditRestaurantBrandDescription or "",
                        }
                    )
                    nTable.SelectedEntreprise.brandColor = nTable.EditRestaurantBrandColor
                    nTable.SelectedEntreprise.logo = nTable.EditRestaurantBrandLogo
                    nTable.SelectedEntreprise.description = nTable.EditRestaurantBrandDescription
                    RageUI.GoBack()
                end
            })
        end)

        -- ── Restaurant: edit order points ─────────────────────────────────
        RageUI.IsVisible(sub_Server_Companies_Selected_Restaurant_OrderPoints, function()
            if nTable.SelectedEntreprise == nil or nTable.SelectedEntreprise.type ~= "Restaurant" then
                return RageUI.Separator("Aucun restaurant sélectionné")
            end
            nTable.EditRestaurantOrderPoints = nTable.EditRestaurantOrderPoints or {}
            RageUI.Separator(("~b~Bornes (%d) : %s"):format(#nTable.EditRestaurantOrderPoints, nTable.SelectedEntreprise.label or ""))
            RageUI.Button("Ajouter ma position actuelle comme borne", nil, { Color = { BackgroundColor = { 0, 150, 220, 120 } } }, true, {
                onSelected = function()
                    local c = GetEntityCoords(PlayerPedId(), true)
                    table.insert(nTable.EditRestaurantOrderPoints, { x = c.x, y = c.y, z = c.z })
                end
            })
            RageUI.Line()
            for i, pos in ipairs(nTable.EditRestaurantOrderPoints) do
                RageUI.Button(("Borne #%d"):format(i),
                    ("X: %.2f | Y: %.2f | Z: %.2f"):format(pos.x, pos.y, pos.z),
                    {}, true, {
                    onSelected = function()
                        SetEntityCoords(PlayerPedId(), pos.x, pos.y, pos.z)
                    end,
                    onActive = function()
                        -- draw a small marker at the position so the admin can see it
                        DrawMarker(1, pos.x, pos.y, pos.z - 1.0, 0,0,0, 0,0,0, 1.0, 1.0, 1.0, 0, 200, 100, 140, false, false, 2, false, nil, nil, false)
                    end
                })
                RageUI.Button(("   ~r~Supprimer borne #%d"):format(i), nil, {}, true, {
                    onSelected = function()
                        local result = voltre.fct.confirm(("Supprimer la borne #%d ?"):format(i))
                        if result == true then
                            table.remove(nTable.EditRestaurantOrderPoints, i)
                        end
                    end
                })
            end
            RageUI.Line()
            RageUI.Button("Enregistrer les bornes", nil, { Color = { BackgroundColor = { 0, 200, 80, 120 } } }, true, {
                onSelected = function()
                    TriggerServerEvent("voltre:restaurant:updateOrderPoints", nTable.SelectedEntreprise.name, nTable.EditRestaurantOrderPoints)
                    nTable.SelectedEntreprise.orderPoints = nTable.EditRestaurantOrderPoints
                    RageUI.GoBack()
                end
            })
        end)

        RageUI.IsVisible(sub_Server_Companies_Selected_Members, function()
            while nTable.SelectedEntreprise.members == nil do
                RageUI.Button('Rechercher', nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom Prenom/Pseudo/Id unique/Identifier a rechercher")
                        if not input then return end
                        RechercheSocietyMembreList = string.lower(input)
                    end
                })
                RageUI.Button('Arreter votre recherche', nil, {}, true, {
                    onSelected = function()
                        RechercheSocietyMembreList = nil
                    end
                })
                RageUI.Line()
                return
            end
            RageUI.Button('Rechercher', nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Nom Prenom/Pseudo/Id unique/Identifier a rechercher")
                    if not input then return end
                    RechercheSocietyMembreList = string.lower(input)
                end
            })
            RageUI.Button('Arreter votre recherche', nil, {}, true, {
                onSelected = function()
                    RechercheSocietyMembreList = nil
                end
            })
            RageUI.Line()
            for k,v in pairs(nTable.SelectedEntreprise.members) do
                if v.firstname == nil or v.lastname == nil or v.lastname == nil or v.name == nil then goto continue end
                if RechercheSocietyMembreList ~= nil then
                    if string.find(string.lower(v.name), RechercheSocietyMembreList) or string.find(v.idunique, RechercheSocietyMembreList) or string.find(string.lower(v.identifier), RechercheSocietyMembreList) or string.find(string.lower(v.lastname), RechercheSocietyMembreList) or string.find(string.lower(v.firstname), RechercheSocietyMembreList) then
                        RageUI.Button(v.firstname.." "..v.lastname.." ("..v.name..", U"..v.idunique..")", "Id unique : "..v.idunique.."\n"..v.identifier, {}, true, {
                            onSelected = function()
                                -- @TODO: Ajoute un sous menu gestion membre companies
                                ESX.ShowNotification("Aucune action disponible sur les membres d'entreprise pour l'instant.") 
                            end
                        })
                    end
                else
                    RageUI.Button(v.firstname.." "..v.lastname.." ("..v.name..", U"..v.idunique..")", "Id unique : "..v.idunique.."\n"..v.identifier, {}, true, {
                        onSelected = function()
                            
                        end
                    })
                end
                ::continue::
            end
        end)
        RageUI.IsVisible(sub_Server_Companies_Selected_SetJob, function()
            if nTable.SelectedEntreprise == nil then
                return RageUI.Separator("Chargement de l'entreprise")
            end
            if nTable.allGrades == nil then
                return RageUI.Separator("Chargement des grades de l'entreprise")
            end

            if nTable.SelectedEntreprise.label ~= nil and nTable.SelectedEntreprise.name ~= nil and nTable.SelectedEntreprise.type ~= nil then
                RageUI.InfoPanel({
                    title = "Entreprise sélectionnée",
                    items = {
                        { label = "Nom", value = nTable.SelectedEntreprise.label },
                        { label = "Type d'entreprise", value = nTable.SelectedEntreprise.type },
                        { label = "Setjob", value = nTable.SelectedEntreprise.name },
                        { label = "Nombre de membre", value = (nTable.SelectedEntreprise.members ~= nil and #nTable.SelectedEntreprise.members or "N/A") },
                    }
                })
            else 
                return RageUI.Separator("Chargement...")
            end

            for k, v in pairs(nTable.allGrades) do
                RageUI.Button(v.gradeLabel, nil, {RightLabel = "~b~Attribuer"}, true, {
                    onSelected = function()
                        ExecuteCommand(("%s %s %s %s"):format(Config.Admin.Commands.setjob, ESX.PlayerData.idunique, nTable.SelectedEntreprise.name, v.gradeJob))
                    end
                })
            end

        end)
        RageUI.IsVisible(sub_Server_Companies_Selected_Garage, function()
            if nTable.SelectedEntreprise.Garage == nil then
                return RageUI.Separator("Chargement du garage")
            end
            RageUI.Button("Attribuer un véhicule", nil, {}, true, {
                onSelected = function()
                    local model = voltre.fct.input("Model du véhicule ?")
                    local type = voltre.fct.input("Type du véhicule ? (car, boat, aircraft)")
                    if model == nil or type == nil then return end
                    TriggerServerEvent("Kayce:AddVehToClient", nTable.SelectedEntreprise.name, model, nil, type, false, true, true)         
                
                    Wait(1000)
                    ESX.TriggerServerCallback("voltre:staff:getsocietyVeh", function(result1)
                        nTable.SelectedEntreprise.Garage = result1
                    end, nTable.SelectedEntreprise.name)
                end
            })
            if RechercheVoltrePlayerGarage == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Plaque/Model/Nom du véhicule")
                        if not input then return end
                        RechercheVoltrePlayerGarage = string.lower(input)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        RechercheVoltrePlayerGarage = nil
                    end
                })
            end
            RageUI.Line()
            for k,x in pairs(nTable.SelectedEntreprise.Garage) do
                    if RechercheVoltrePlayerGarage ~= nil then
                        if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.state == true then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Oui"
                            end
                            if x.state == nil or x.state == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Appuyez sur [ENTRER] pour supprimer le véhicule\n\nPlaque : "..x.plate.."\nFourriere : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    TriggerServerEvent("vAdminMenu:deletegaragevh", x.vehicle.model, x.plate)
                                end
                            })
                        end
                    else
                        local rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                        if x.state == true then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Oui"
                        end
                        if x.state == nil or x.boutique == false then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                        end
                        RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Appuyez sur [ENTRER] pour supprimer le véhicule\n\nPlaque : "..x.plate.."\nFourriere : "..boutiquelabel, rightBadgeBoutique, true, {
                            onSelected = function()
                                TriggerServerEvent("vAdminMenu:deletegaragevh", x.vehicle.model, x.plate)
                            end
                        })
                    end
            end
        end)

        RageUI.IsVisible(sub_Server_Companies_Create_Farm, function()
            RageUI.Button('Nom de l\'Entreprise', nil, {RightLabel = namejob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom du job (setjob) (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namejob = input
                    end
                end 
            })
            RageUI.Button('Label de l\'Entreprise', nil, {RightLabel = labeljob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label ?')
                    if input and input ~= "" then
                        labeljob = input
                    end
                end
            })
            RageUI.Button('Nom de l\'item récolte', nil, {RightLabel = namerecolteitem or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom item récolte (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namerecolteitem = input
                    end
                end
            })
            RageUI.Button('Label de l\'item récolte', nil, {RightLabel = labelrecolteitem or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label item récolte ?')
                    if input and input ~= "" then
                        labelrecolteitem = input
                    end
                end
            })
            RageUI.Button('Nom de l\'item traitement', nil, {RightLabel = nametraitementitem or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Item traitement (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        nametraitementitem = input
                    end
                end
            })
            RageUI.Button('Label de l\'item traitement', nil, {RightLabel = labeltraitementitem or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label Item traitement')
                    if input and input ~= "" then
                        labeltraitementitem = input
                    end
                end
            })                    
            RageUI.List("Position :", postion, PosIndex , nil, {}, true, {
                onListChange = function(Index)
                    PosIndex = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        PositionCoffreEntreprise = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 2 then
                        PositionRecolte = GetEntityCoords(PlayerPedId(), true)  
                    elseif Index == 3 then
                        PositionTraitement = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 4 then
                        PositionVente = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 5 then
                        PositionVestiaire = GetEntityCoords(PlayerPedId(), true)
                    end
                end
            })
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = { 0, 255, 0, 120 } } }, true, {
                onSelected = function() 
                    if namejob == nil or 
                    labeljob == nil or 
                    namerecolteitem == nil or 
                    labelrecolteitem == nil or 
                    PositionRecolte == nil or 
                    nametraitementitem == nil or 
                    labeltraitementitem == nil or 
                    PositionTraitement == nil or 
                    PositionVente == nil or 
                    PositionCoffreEntreprise == nil or 
                    PositionVestiaire == nil then
                        return
                    end
                    TriggerServerEvent('Voltre:CreateFarmEntreprise', namejob, labeljob, namerecolteitem, labelrecolteitem, PositionRecolte, nametraitementitem, labeltraitementitem, PositionTraitement, PositionVente, PositionCoffreEntreprise, PositionVestiaire)
                    RageUI.GoBack()
                    Citizen.SetTimeout(2000, function()
                        ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                            nTable.Entreprises = data
                            nTable.Entreprises2 = data2
                        end)
                    end)
                end
            });
        end)
        RageUI.IsVisible(sub_Server_Companies_Create_Bar, function()
            RageUI.Button('Nom de l\'Entreprise', nil, {RightLabel = namejob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom du job (setjob) (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namejob = input
                    end
                end 
            })
            RageUI.Button('Label de l\'Entreprise', nil, {RightLabel = labeljob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label ?')
                    if input and input ~= "" then
                        labeljob = input
                    end
                end
            })            
            RageUI.List("Position :", {"~b~Vestiaire","~b~Bar~s~","~b~Patron~s~",}, PosIndex , nil, {}, true, {
                onListChange = function(Index)
                    PosIndex = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        PositionVestiaire = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 2 then
                        PositionBar = GetEntityCoords(PlayerPedId(), true)  
                    elseif Index == 3 then
                        PositionBoss = GetEntityCoords(PlayerPedId(), true)
                    end
                end
            })
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = { 0, 255, 0, 120 } } }, true, {
                onSelected = function() 
                    if namejob == nil or 
                    labeljob == nil or 
                    PositionVestiaire == nil or 
                    PositionBar == nil or 
                    PositionBoss == nil then
                        return
                    end
                    TriggerServerEvent('Voltre:createbarbuilder', namejob, labeljob, PositionVestiaire, PositionBar, PositionBoss)
                    RageUI.GoBack()
                    Citizen.SetTimeout(2000, function()
                        ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                            nTable.Entreprises = data
                            nTable.Entreprises2 = data2
                        end)
                    end)
                end
            });
        end)
        
        RageUI.IsVisible(sub_Server_Companies_Create_Restaurant, function()
            nTable.CreateRestaurantBrandColor = nTable.CreateRestaurantBrandColor or "#e74c3c"
            nTable.CreateRestaurantBrandLogo = nTable.CreateRestaurantBrandLogo or ""
            nTable.CreateRestaurantBrandDescription = nTable.CreateRestaurantBrandDescription or ""
            nTable.CreateRestaurantOrderPoints = nTable.CreateRestaurantOrderPoints or {}

            RageUI.Button('Nom de l\'Entreprise', nil, {RightLabel = namejob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom du job (setjob) (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namejob = input
                    end
                end 
            })
            RageUI.Button('Label de l\'Entreprise', nil, {RightLabel = labeljob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label ?')
                    if input and input ~= "" then
                        labeljob = input
                    end
                end
            })
            RageUI.Separator("~b~Branding")
            RageUI.Button('Couleur du restaurant', nil, {RightLabel = nTable.CreateRestaurantBrandColor}, true, {
                onSelected = function()
                    local input = lib.inputDialog('Couleur du restaurant', {
                        { type = 'color', label = 'Couleur principale (hex)', format = 'hex', default = nTable.CreateRestaurantBrandColor or '#e74c3c' }
                    }, { allowCancel = true })
                    if input and input[1] then
                        nTable.CreateRestaurantBrandColor = input[1]
                    end
                end
            })
            RageUI.Button('Logo (URL)', nil, {RightLabel = (nTable.CreateRestaurantBrandLogo ~= "" and "Définit" or "Optionnel")}, true, {
                onSelected = function()
                    local input = lib.inputDialog('Logo du restaurant', {
                        { type = 'input', label = 'URL de l\'image (https://... ou nui://...)', default = nTable.CreateRestaurantBrandLogo or '', placeholder = 'https://...' }
                    }, { allowCancel = true })
                    if input ~= nil then
                        nTable.CreateRestaurantBrandLogo = input[1] or ""
                    end
                end
            })
            RageUI.Button('Description', nil, {RightLabel = (nTable.CreateRestaurantBrandDescription ~= "" and "Définie" or "Optionnel")}, true, {
                onSelected = function()
                    local input = lib.inputDialog('Description du restaurant', {
                        { type = 'textarea', label = 'Description (affichée dans les UI)', default = nTable.CreateRestaurantBrandDescription or '', rows = 4 }
                    }, { allowCancel = true })
                    if input ~= nil then
                        nTable.CreateRestaurantBrandDescription = input[1] or ""
                    end
                end
            })
            RageUI.Separator("~b~Blip & Positions")
            RageUI.Button('Couleur du blips', nil, {RightLabel = blipcolor or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Numero de la couleur du blips (5 par defaut)')
                    local num = tonumber(input)
                    if num then
                        blipcolor = num
                    end
                end
            })            
            RageUI.Button('Numero du blips', nil, {RightLabel = blipsprite or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Numero du blips (59 par defaut)')
                    local num = tonumber(input)
                    if num then
                        blipsprite = num
                    end
                end
            })            
            RageUI.Button('Gérer les crafts', nil, {}, true, {
                onSelected = function() 
                    
                end
            }, sub_Server_Companies_Create_Restaurant_Crafts)
            RageUI.List("Position :", {"Cuisine","Patron~s~","Vestiaire", "Stockage"}, PosIndex , nil, {}, true, {
                onListChange = function(Index)
                    PosIndex = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        PositionRecolte = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 2 then
                        PositionBoss = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 3 then
                        PosVestiaire = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 4 then
                        PosTraitement = GetEntityCoords(PlayerPedId(), true)
                    end
                end
            })
            RageUI.Button(('Ajouter une borne de commande (%d)'):format(#nTable.CreateRestaurantOrderPoints), 'Les clients pourront commander à cette position', {}, true, {
                onSelected = function()
                    table.insert(nTable.CreateRestaurantOrderPoints, GetEntityCoords(PlayerPedId(), true))
                end
            })
            if #nTable.CreateRestaurantOrderPoints > 0 then
                RageUI.Button('Retirer la dernière borne', nil, { Color = { BackgroundColor = { 180, 80, 80, 120 } } }, true, {
                    onSelected = function()
                        table.remove(nTable.CreateRestaurantOrderPoints)
                    end
                })
            end
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = { 0, 255, 0, 120 } } }, true, {
                onSelected = function() 
                    if namejob == nil or 
                    labeljob == nil or 
                    PositionRecolte == nil or 
                    PosTraitement == nil or 
                    PosVestiaire == nil or 
                    blipsprite == nil or 
                    blipcolor == nil or 
                    PositionBoss == nil then
                        return
                    end
                    TriggerServerEvent('voltre:createrestaurant', namejob, labeljob, PositionRecolte, PositionBoss, PosVestiaire, blipsprite, blipcolor, nTable.CreateRestaurantCrafts, PosTraitement, {
                        brandColor = nTable.CreateRestaurantBrandColor or "#e74c3c",
                        logo = nTable.CreateRestaurantBrandLogo or "",
                        description = nTable.CreateRestaurantBrandDescription or "",
                        orderPoints = nTable.CreateRestaurantOrderPoints or {},
                    })
                    nTable.CreateRestaurantBrandColor = "#e74c3c"
                    nTable.CreateRestaurantBrandLogo = ""
                    nTable.CreateRestaurantBrandDescription = ""
                    nTable.CreateRestaurantOrderPoints = {}
                    RageUI.GoBack()
                    Citizen.SetTimeout(2000, function()
                        ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                            nTable.Entreprises = data
                            nTable.Entreprises2 = data2
                        end)
                    end)
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Companies_Create_Restaurant_Crafts, function()
            if labeljob ~= nil then
                RageUI.Separator("Création des crafts du restaurant "..labeljob or "")
            else
                RageUI.Separator("Création des crafts du restaurant ")
            end
            RageUI.Line()
            RageUI.Button('Rechercher un craft', nil, {}, true, {
                onSelected = function() 
                   local input = voltre.fct.input("Que voulez faire rechercher ?")
                   if not input then return end
                   RechercheCraftResto = string.lower(input)
                end
            })
            RageUI.Button('Arreter la recherche', nil, {}, true, {
                onSelected = function() 
                    RechercheCraftResto = nil
                end
            })
            RageUI.Button('Ajouter un craft', nil, {}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemlabel = ""
                    nTable.CreateRestaurantCraftsItemname = ""
                    nTable.CreateRestaurantCraftsItemTime = 2
                    nTable.CreateRestaurantCraftsItemCategory = "Menu"
                    nTable.CreateRestaurantCraftsItemSellPrice = 20
                    nTable.CreateRestaurantCraftsItemOrderable = true
                    ResetCraftMetabolism()
                end
            }, sub_Server_Companies_Create_Restaurant_Crafts_Create)
            RageUI.Line()
            for k,v in pairs(nTable.CreateRestaurantCrafts) do
                if RechercheCraftResto ~= nil then
                    if string.find(string.lower(v.Item), RechercheCraftResto) or string.find(string.lower(v.Label), RechercheCraftResto) then
                        RageUI.Button(v.Item.." - "..v.Label.." ("..v.Time..")", "Temps: "..v.Time.."\nCategory: "..v.Category.."\nIcon: "..v.Icon, {}, true, {
                            onSelected = function() 
                                local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer ce craft ?")
                                if result == true then
                                    nTable.CreateRestaurantCrafts[k] = nil
                                end
                            end
                        }) 
                    end
                else
                    RageUI.Button(v.Item.." - "..v.Label.." ("..v.Time..")", "Temps: "..v.Time.."\nCategory: "..v.Category.."\nIcon: "..v.Icon, {}, true, {
                        onSelected = function() 
                            local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer ce craft ?")
                            if result == true then
                                nTable.CreateRestaurantCrafts[k] = nil
                            end
                        end
                    }) 
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Companies_Create_Restaurant_Crafts_Create, function()
            RageUI.Button('Nom de l\'item', nil, {RightLabel = nTable.CreateRestaurantCraftsItemname}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemname = voltre.fct.input("Nom de l'item")
                end
            })
            RageUI.Button('Label de l\'item', nil, {RightLabel = nTable.CreateRestaurantCraftsItemlabel}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemlabel = voltre.fct.input("Label de l'item")
                end
            })
            RageUI.Button('Temps de craft', nil, {RightLabel = nTable.CreateRestaurantCraftsItemTime}, true, {
                onSelected = function() 
                    nTable.CreateRestaurantCraftsItemTime = tonumber(voltre.fct.input("Temps de craft en seconde"))
                end
            })
            RageUI.Button('Catégorie (borne)', "Groupe d'affichage dans la borne de commande (ex: Burgers, Boissons, Desserts...)",
                { RightLabel = nTable.CreateRestaurantCraftsItemCategory or "Menu" }, true, {
                onSelected = function()
                    local input = voltre.fct.input("Catégorie de l'item")
                    if input and input ~= "" then
                        nTable.CreateRestaurantCraftsItemCategory = input
                    end
                end
            })
            RageUI.Button('Prix de vente', "Prix facturé au client à la borne.",
                { RightLabel = "$"..tostring(nTable.CreateRestaurantCraftsItemSellPrice or 20) }, true, {
                onSelected = function()
                    local n = tonumber(voltre.fct.input("Prix de vente en $"))
                    if n and n >= 0 then
                        nTable.CreateRestaurantCraftsItemSellPrice = n
                    end
                end
            })
            RageUI.Checkbox('Commandable à la borne', "Décoche pour un craft interne uniquement (non visible par les clients).",
                nTable.CreateRestaurantCraftsItemOrderable == true, {}, {
                onChecked = function() nTable.CreateRestaurantCraftsItemOrderable = true end,
                onUnChecked = function() nTable.CreateRestaurantCraftsItemOrderable = false end,
            })
            RageUI.Button('Items require', nil, {}, true, {
                onSelected = function() 
                    local optionlist = {}
                    for k,v in pairs(nTable.RestaurantItemCanAdd) do
                        table.insert(optionlist, {value=v.name,label=v.name.." - "..v.label, label2 = v.label})
                    end
                    nTable.CreateRestaurantCraftsRequirmements = {}
                    local result2 = voltre.fct.input("Votre choix", true, {
                        {type = 'multi-select', label = 'Qu\'elles items sont require pour votre craft',options=optionlist, searchable = true},})
                    if result2 == nil then return end
                    for k,v in pairs(result2) do
                        local Label = v
                        for x,y in pairs(optionlist) do
                            if y.value == v then
                                Label = y.label2
                                break
                            end
                        end
                        table.insert(nTable.CreateRestaurantCraftsRequirmements, {
                            Label = Label,
                            ItemName = v,
                            Icon = "../../assets/img/foodjobs/"..v..".webp",
                            Amount = tonumber(voltre.fct.input("Nombre de "..Label.." require")),
                        })
                    end
                end
            })

            RenderRestaurantCraftMetabolism()

            RageUI.Button('Confirmer l\'ajout', nil, {}, true, {
                onSelected = function() 
                    EnsureCraftMetabolism()
                    nTable.CreateRestaurantCrafts[nTable.CreateRestaurantCraftsItemname] = {
                        Item = nTable.CreateRestaurantCraftsItemname,
                        Label = nTable.CreateRestaurantCraftsItemlabel,
                        Description = nTable.CreateRestaurantCraftsItemlabel,
                        Category = nTable.CreateRestaurantCraftsItemCategory or "Menu",
                        Icon = "../../assets/img/foodjobs/"..nTable.CreateRestaurantCraftsItemname..".webp",
                        Time = nTable.CreateRestaurantCraftsItemTime,
                        SellPrice = nTable.CreateRestaurantCraftsItemSellPrice or 20,
                        Orderable = nTable.CreateRestaurantCraftsItemOrderable ~= false,
                        Requirements = nTable.CreateRestaurantCraftsRequirmements,
                        Metabolism = nTable.CreateRestaurantCraftsMetabolism,
                    }
                    table.insert(nTable.RestaurantItemCanAdd, {name = nTable.CreateRestaurantCraftsItemname,label = nTable.CreateRestaurantCraftsItemlabel})
                    RageUI.GoBack()
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Companies_Create_Mecano, function()
            RageUI.Button('Nom de l\'Entreprise', nil, {RightLabel = namejob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom du job (setjob) (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namejob = input
                    end
                end 
            })
            RageUI.Button('Label de l\'Entreprise', nil, {RightLabel = labeljob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label ?')
                    if input and input ~= "" then
                        labeljob = input
                    end
                end
            })            
            RageUI.List("Position :", postion2, PosIndex , nil, {}, true, {
                onListChange = function(Index)
                    PosIndex = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        PositionCustom1 = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 2 then
                        PositionCustom2 = GetEntityCoords(PlayerPedId(), true)  
                    elseif Index == 3 then
                        PositionCustom3 = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 4 then
                        PositionCoffre = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 5 then
                        PositionVestiaire = GetEntityCoords(PlayerPedId(), true)
                    end
                end
            })
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = { 0, 255, 0, 120 } } }, true, {
                onSelected = function() 
                    if namejob == nil or 
                    labeljob == nil or 
                    PositionCustom1 == nil or 
                    PositionCustom2 == nil or 
                    PositionCustom3 == nil or 
                    PositionVestiaire == nil or 
                    PositionCoffre == nil then
                        return
                    end
                    TriggerServerEvent('Voltre:createmecano', namejob, labeljob, PositionVestiaire, PositionCustom1, PositionCustom2, PositionCustom3, PositionCoffre)
                    RageUI.GoBack()
                    Citizen.SetTimeout(2000, function()
                        ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                            nTable.Entreprises = data
                            nTable.Entreprises2 = data2
                        end)
                    end)
                end
            });
        end)
        RageUI.IsVisible(sub_Server_Companies_Create_Police, function()
            RageUI.Button('Nom de l\'Entreprise', nil, {RightLabel = namejob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom du job (setjob) (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namejob = input
                    end
                end 
            })
            RageUI.Button('Label de l\'Entreprise', nil, {RightLabel = labeljob or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label ?')
                    if input and input ~= "" then
                        labeljob = input
                    end
                end
            })
            RageUI.Button('Couleur du blips', nil, {RightLabel = blipscolor or "Pas définit"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Numero de la couleur du blips (5 par défaut)')
                    local num = tonumber(input)
                    if num then
                        blipscolor = num
                    end
                end
            })            
            RageUI.List("Position :", {"Patron","Vestiaire", "Armurie"}, PosIndex , nil, {}, true, {
                onListChange = function(Index)
                    PosIndex = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        PositionCoffre = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 2 then
                        PositionVestiaire = GetEntityCoords(PlayerPedId(), true)  
                    elseif Index == 3 then
                        PosArmory = GetEntityCoords(PlayerPedId(), true)
                    end
                end
            })
            RageUI.Button(('Ajouter des cellules (%s) position'):format(nTable.Cellule and #nTable.Cellule or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                onActive = function()
                    if IsControlJustPressed(0, 54) then
                        nTable.Cellule[#nTable.Cellule] = nil
                    end

                    if nTable.Cellule then
                        for k,v in pairs(nTable.Cellule) do
                            DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                            voltre.fct.draw.Text3DBar(v.x, v.y, v.z+0.15, ('Cellule'))
                        end
                    end
                end,
                onSelected = function()
                    nTable.Cellule[#nTable.Cellule+1] = GetEntityCoords(PlayerPedId())
                end
            })
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = { 0, 255, 0, 120 } } }, true, {
                onSelected = function() 
                    if namejob == nil or 
                    labeljob == nil or 
                    PositionVestiaire == nil or 
                    PosArmory == nil or 
                    blipscolor == nil or 
                    PositionCoffre == nil then
                        return
                    end
                    TriggerServerEvent('Voltre:createpolice', namejob, labeljob, PositionVestiaire, PosArmory, PositionCoffre, blipscolor, nTable.Cellule)
                    RageUI.GoBack()
                    Citizen.SetTimeout(2000, function()
                        ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                            nTable.Entreprises = data
                            nTable.Entreprises2 = data2
                        end)
                    end)
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Companies_Create_Ambulance, function()
            RageUI.Button('Nom de l\'Entreprise', nil, {RightLabel = namejob or "Pas défini"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Nom du job (setjob) (Pas d\'espace ni majuscule)')
                    if input and input ~= "" then
                        namejob = input
                    end
                end 
            })
            RageUI.Button('Label de l\'Entreprise', nil, {RightLabel = labeljob or "Pas défini"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Label ?')
                    if input and input ~= "" then
                        labeljob = input
                    end
                end
            })
            RageUI.Button('Couleur du blips', nil, {RightLabel = blipscolor or "Pas défini"}, true, {
                onSelected = function() 
                    local input = voltre.fct.input('Numéro de la couleur du blips (5 par défaut)')
                    local num = tonumber(input)
                    if num then
                        blipscolor = num
                    end
                end
            })            
            RageUI.List("Position :", {"Patron","Vestiaire"}, PosIndex , nil, {}, true, {
                onListChange = function(Index)
                    PosIndex = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        PositionCoffre = GetEntityCoords(PlayerPedId(), true)
                    elseif Index == 2 then
                        PositionVestiaire = GetEntityCoords(PlayerPedId(), true)  
                    end
                end
            })
            --[[RageUI.Button(('Ajouter des cellules (%s) position'):format(nTable.Cellule and #nTable.Cellule or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                onActive = function()
                    if IsControlJustPressed(0, 54) then
                        nTable.Cellule[#nTable.Cellule] = nil
                    end

                    if nTable.Cellule then
                        for k,v in pairs(nTable.Cellule) do
                            DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                            voltre.fct.draw.Text3DBar(v.x, v.y, v.z+0.15, ('Cellule'))
                        end
                    end
                end,
                onSelected = function()
                    nTable.Cellule[#nTable.Cellule+1] = GetEntityCoords(PlayerPedId())
                end
            })]]
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = { 0, 255, 0, 120 } } }, true, {
                onSelected = function() 
                    if namejob == nil or 
                    labeljob == nil or 
                    PositionVestiaire == nil or 
                    blipscolor == nil or 
                    PositionCoffre == nil then
                        return
                    end
                    TriggerServerEvent('voltre:createambulancesociety', namejob, labeljob, PositionVestiaire, PositionCoffre, blipscolor)
                    RageUI.GoBack()
                    Citizen.SetTimeout(2000, function()
                        ESX.TriggerServerCallback("AdminMenu:getEntreprise", function(data, data2)
                            nTable.Entreprises = data
                            nTable.Entreprises2 = data2
                        end)
                    end)
                end
            })
        end)
        RageUI.IsVisible(sub_DevTools, function()
            RageUI.Button("Coordonées", nil, {}, true, {}, sub_DevTools_Coords)
            RageUI.Button("Draw Marker", nil, {}, true, {}, sub_DevTools_Markers)
            RageUI.Button("Draw Rect", nil, {}, true, {}, sub_DevTools_DrawRect)
            RageUI.Button("Props", nil, {}, true, {}, sub_DevTools_Props)
            --RageUI.Button("Cutscene", nil, {}, true, {}, sub_DevTools_Cutscenes)
            RageUI.Button("TP Marker", nil, {}, true, {
                onSelected = function()
                    TeleportBlips()
                end
            })
            RageUI.Button("View Json Menu", nil, {}, true, {}, sub_DevTools_JsonConfigs)
        end)
        RageUI.IsVisible(sub_DevTools_Cutscenes, function()
            CutSceneInLive = CutSceneInLive or false
            if cutsceneList then
                for k,v in pairs(cutsceneList) do
                    RageUI.Button(k.." - "..v, nil, {}, true, {
                        onSelected = function()
                            if CutSceneInLive then
                                StopCutscene(false)
                            end
                            CutSceneInLive = true
                            StartCutscene(v)
                        end
                    })
                end
            end
        end)
        RageUI.IsVisible(sub_DevTools_JsonConfigs, function()
            RageUI.Button("Config", nil, {}, true, {}, sub_DevTools_JsonConfigs_Config)
        end)
        RageUI.IsVisible(sub_DevTools_JsonConfigs_Config, function()
            RageUI.Button("Hud", nil, {}, true, {
                onSelected = function()
                    Selected = "Hud"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("Hud2", nil, {}, true, {
                onSelected = function()
                    Selected = "Hud2"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("ListBags", nil, {}, true, {
                onSelected = function()
                    Selected = "ListBags"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("Weather", nil, {}, true, {
                onSelected = function()
                    Selected = "Weather"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("Farming", nil, {}, true, {
                onSelected = function()
                    Selected = "Farming"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("Price", nil, {}, true, {
                onSelected = function()
                    Selected = "Price"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("permWeapon", nil, {}, true, {
                onSelected = function()
                    Selected = "permWeapon"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("JobWithListPolice", nil, {}, true, {
                onSelected = function()
                    Selected = "JobWithListPolice"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("BlockedWeapon", nil, {}, true, {
                onSelected = function()
                    Selected = "BlockedWeapon"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("Consomable", nil, {}, true, {
                onSelected = function()
                    Selected = "Consomable"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("VenteArmeGang", nil, {}, true, {
                onSelected = function()
                    Selected = "VenteArmeGang"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("VenteItemGang", nil, {}, true, {
                onSelected = function()
                    Selected = "VenteItemGang"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("FabArmeGang", nil, {}, true, {
                onSelected = function()
                    Selected = "FabArmeGang"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("ltd", nil, {}, true, {
                onSelected = function()
                    Selected = "ltd"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("store_vetement", nil, {}, true, {
                onSelected = function()
                    Selected = "store_vetement"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("hairshop", nil, {}, true, {
                onSelected = function()
                    Selected = "hairshop"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("bank", nil, {}, true, {
                onSelected = function()
                    Selected = "bank"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("ammunationshop", nil, {}, true, {
                onSelected = function()
                    Selected = "ammunationshop"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("accessoryshop", nil, {}, true, {
                onSelected = function()
                    Selected = "accessoryshop"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("carwash", nil, {}, true, {
                onSelected = function()
                    Selected = "carwash"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("immeuble", nil, {}, true, {
                onSelected = function()
                    Selected = "immeuble"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("Tattoo", nil, {}, true, {
                onSelected = function()
                    Selected = "Tattoo"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
            RageUI.Button("makeup", nil, {}, true, {
                onSelected = function()
                    Selected = "makeup"
                end
            }, sub_DevTools_JsonConfigs_Config_View)
        end)
        RageUI.IsVisible(sub_DevTools_JsonConfigs_Config_View, function()
            while Selected == nil do
                Wait(1)
            end
            RageUI.Button("Selected: Config."..Selected, nil, {}, true, {})
            if type(Config[Selected]) == "table" then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Que voulez faire rechercher ?")
                        if not input then return end
                        TempSearchConfigSubMenu = string.lower(input)
                    end
                })
                RageUI.Button("Arreter la Rechercher", nil, {}, true, {
                    onSelected = function()
                        TempSearchConfigSubMenu = nil
                    end
                })
                RageUI.Line()
                for k,v in pairs(Config[Selected]) do
                    local rightlabelllll = tostring(v)
                    local description = tostring(v)
                    if TempSearchConfigSubMenu ~= nil then
                        if string.find(string.lower(tostring(k)), TempSearchConfigSubMenu) or string.find(string.lower(tostring(v)), TempSearchConfigSubMenu) then
                            if type(v) == "table" then
                                rightlabelllll = tostring(json.encode(v))
                                description = tostring(json.encode(v))
                                if #rightlabelllll > 40 then
                                    rightlabelllll = "Regarder la description"
                                end
                            end
                            RageUI.Button(tostring(k), description, {RightLabel = rightlabelllll}, true , {})
                        end
                    else
                        if type(v) == "table" then
                            rightlabelllll = tostring(json.encode(v))
                            description = tostring(json.encode(v))
                            if #rightlabelllll > 40 then
                                rightlabelllll = "Regarder la description"
                            end
                        end
                        RageUI.Button(tostring(k), description, {RightLabel = rightlabelllll}, true , {})
                    end
                end
            else
                RageUI.Button(tostring(Config[Selected]), false , {RightLabel = nil}, true , {})
            end
        end)
        RageUI.IsVisible(sub_DevTools_Coords, function()
            if GetOffSetType == nil then GetOffSetType = "GetOffsetFromCoordAndHeadingInWorldCoords" end
            if GetOffSetTypeIndex == nil then GetOffSetTypeIndex = 1 end
            RageUI.List("Coordonnées", Config.CoordsList, Config.CoordsList.Index , nil, {}, true, {
                onListChange = function(Index)
                    Config.CoordsList.Index = Index
                end,
                onSelected = function(Index)
                    if Index == 1 then
                        voltre.fct.copy(""..GetEntityCoords(PlayerPedId()))
                    elseif Index == 2 then
                        local coords = GetEntityCoords(PlayerPedId())
                        local heading = GetEntityHeading(PlayerPedId())
                        voltre.fct.copy("vector4("..coords.x..", "..coords.y..", "..coords.z..", "..heading..")")
                    elseif Index == 3 then 
                        voltre.fct.copy(GetEntityCoords(PlayerPedId()).x..", "..GetEntityCoords(PlayerPedId()).y..", "..GetEntityCoords(PlayerPedId()).z)
                    elseif Index == 4 then
                        voltre.fct.copy("{x = "..GetEntityCoords(PlayerPedId()).x..", y = "..GetEntityCoords(PlayerPedId()).y..", z = "..GetEntityCoords(PlayerPedId()).z.."}")
                    elseif Index == 5 then
                        lib.showTextUI(
                            '[E]     - Selectionner le point de départ  \n' ..
                            '[Y]     - Rapprocher le point de vous  \n' ..
                            '[U]     - Eloigner le point de vous  \n'
                        )
                        voltre.DisplayHud(false)
                        local dist = 5.0
                        while true do
                            DisableControlAction(0, 38, true)
                            local start,fin = voltre.fct.game.GetCoordsInFrontOfCam(dist, 5000)
                            if IsControlPressed(0, 246) then
                                dist -= 0.05
                            end
                            if IsControlPressed(0, 303) then
                                dist += 0.05
                            end
                            DrawSphere(start, 0.06, 0, 255, 0, 0.5)
                            if IsDisabledControlJustReleased(0, 38) then
                                lib.hideTextUI()
                                voltre.fct.copy(""..start)
                                break
                            end
                            Wait(0)
                        end
                    end
                end
            })
            RageUI.Button("Heading", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(GetEntityHeading(PlayerPedId()))
                end
            })
            RageUI.Line()   
            local offsetype = {"GetOffsetFromCoordAndHeadingInWorldCoords"}
            RageUI.List("", {"GetOffsetFromCoordAndHeadingInWorldCoords"}, GetOffSetTypeIndex , nil, {}, true, {
                onListChange = function(Index)
                    GetOffSetTypeIndex = Index
                    GetOffSetType = offsetype[index]
                end
            })
            if GetOffSetType == "GetOffsetFromCoordAndHeadingInWorldCoords" then
                if TestFromCoords == nil then TestFromCoords = {} end 
                if TestFromCoords.offset == nil then TestFromCoords.offset = {x = 0.0, y = 0.0, z = 0.0} end 
                RageUI.Button("OffSet X", "- = Gauche\n+ = Droite", {}, true, {
                    onSelected = function()
                        TestFromCoords.offset.x = voltre.fct.input("OffSet X : (exemple: 1.0)")
                    end
                })
                RageUI.Button("OffSet Y", "- = Arriere\n+ = Avant", {}, true, {
                    onSelected = function()
                        TestFromCoords.offset.y = voltre.fct.input("OffSet Y : (exemple: 1.0)")
                    end
                })
                RageUI.Button("OffSet Z", "- = Bas\n+ = Haut", {}, true, {
                    onSelected = function()
                        TestFromCoords.offset.z = voltre.fct.input("OffSet Z : (exemple: 1.0)")
                    end
                })
                RageUI.Button("Coords", "nil = vos coords", {}, true, {
                    onSelected = function()
                        TestFromCoords.coords = {}
                        TestFromCoords.coords.x = voltre.fct.input("X")
                        TestFromCoords.coords.y = voltre.fct.input("X")
                        TestFromCoords.coords.z = voltre.fct.input("X")
                        if TestFromCoords.coords.x == nil or TestFromCoords.coords.y == nil or TestFromCoords.coords.z == nil then
                            TestFromCoords.coords = nil
                        end
                    end
                })
                RageUI.Button("Heading", "nil = votre heading", {}, true, {
                    onSelected = function()
                        TestFromCoords.heading = voltre.fct.input("Votre Heading : ")
                    end
                })
                RageUI.Button("~g~Tester", nil, {}, true, {
                    onSelected = function()
                        local plyCoords = GetEntityCoords(PlayerPedId()) 
                        local coords = TestFromCoords.coords
                        local heading = TestFromCoords.heading
                        if TestFromCoords.coords == nil then
                            coords = {x = plyCoords.x, y = plyCoords.y, z = plyCoords.z-0.98}
                        end
                        if TestFromCoords.heading == nil then
                            heading = GetEntityHeading(PlayerPedId())
                        end
                        if heading then
                            SetEntityHeading(PlayerPedId(), heading)
                        end
                        local newcoords = GetOffsetFromCoordAndHeadingInWorldCoords(coords.x, coords.y, coords.z, heading, TestFromCoords.offset.x, TestFromCoords.offset.y, TestFromCoords.offset.z) 
                        SetEntityCoords(PlayerPedId(), newcoords)
                    end
                })
                RageUI.Button("Copier Function", nil, {}, true, {
                    onSelected = function()
                        local plyCoords = GetEntityCoords(PlayerPedId()) 
                        local coords = TestFromCoords.coords
                        local heading = TestFromCoords.heading
                        if TestFromCoords.coords == nil then
                            coords = {x = plyCoords.x, y = plyCoords.y, z = plyCoords.z-0.98}
                        end
                        if TestFromCoords.heading == nil then
                            heading = GetEntityHeading(PlayerPedId())
                        end
                        if heading then
                            SetEntityHeading(PlayerPedId(), heading)
                        end
                        voltre.fct.copy("GetOffsetFromCoordAndHeadingInWorldCoords("..coords.x..", "..coords.y..", "..coords.z..", "..heading..", "..TestFromCoords.offset.x..", "..TestFromCoords.offset.y..", "..TestFromCoords.offset.z..")")
                    end
                })
                RageUI.Button("Copier Result", nil, {}, true, {
                    onSelected = function()
                        local plyCoords = GetEntityCoords(PlayerPedId()) 
                        local coords = TestFromCoords.coords
                        local heading = TestFromCoords.heading
                        if TestFromCoords.coords == nil then
                            coords = {x = plyCoords.x, y = plyCoords.y, z = plyCoords.z-0.98}
                        end
                        if TestFromCoords.heading == nil then
                            heading = GetEntityHeading(PlayerPedId())
                        end
                        if heading then
                            SetEntityHeading(PlayerPedId(), heading)
                        end
                        local news = GetOffsetFromCoordAndHeadingInWorldCoords(coords.x, coords.y, coords.z, heading, TestFromCoords.offset.x, TestFromCoords.offset.y, TestFromCoords.offset.z)
                        voltre.fct.copy("vector3("..news.x..", "..news.y..", "..news.z..")")
                    end
                })
            end
            RageUI.Line()
        end)
        RageUI.IsVisible(sub_DevTools_Markers, function()
            local Pcoord = GetEntityCoords(PlayerPedId())
            DrawMarker(Config.TypeMarker.Index, Pcoord.x, Pcoord.y+1.0, Pcoord.z - 1.0 + Config.HeightMarker.Index /10.0, 0.0, 0.0, 0.0, RotateX, RotateY, RotateZ, 1.0, 1.0, 1.0, RColor, GColor, BColor, Opacity)
            RageUI.List("Type de Marker", Config.TypeMarker, Config.TypeMarker.Index , nil, {}, true, {
                onListChange = function(Index)
                    Config.TypeMarker.Index = Index
                end
            })
            RageUI.List("Hauteur du Marker", Config.HeightMarker, Config.HeightMarker.Index , nil, {}, true, {
                onListChange = function(Index)
                    Config.HeightMarker.Index = Index
                end
            })
            RageUI.List("Rotation du Marker [X]", Config.RotateMarker, Config.RotateMarker.IndexX , nil, {}, true, {
                onListChange = function(Index)
                    Config.RotateMarker.IndexX = Index
                    if Index > 1 then
                        RotateX = Config.RotateMarker.IndexX * 45.0
                    end
                end
            })
            RageUI.List("Rotation du Marker [Y]", Config.RotateMarker, Config.RotateMarker.IndexY , nil, {}, true, {
                onListChange = function(Index)
                    Config.RotateMarker.IndexY = Index
                    if Index > 1 then
                        RotateY = Config.RotateMarker.IndexY * 45.0
                    end
                end
            })
            RageUI.List("Rotation du Marker [Z]", Config.RotateMarker, Config.RotateMarker.IndexZ , nil, {}, true, {
                onListChange = function(Index)
                    Config.RotateMarker.IndexZ = Index
                    if Index > 1 then
                        RotateZ = Config.RotateMarker.IndexZ * 45.0
                    end
                end
            })
            RageUI.List("Couleur du Marker", Config.ListColor, Config.ListColor.IndexMarker , nil, {}, true, {
                onListChange = function(Index)
                    Config.ListColor.IndexMarker = Index
                end, 
                onSelected = function(Index)
                    if Index == 1 then
                        local RedColor = KeyboardInput("Color", "Rouge / 255", "", 3)
                        if RedColor ~= nil then
                            RedColor = tonumber(RedColor)
                            if type(RedColor) == 'number' then
                                RColor = RedColor
                            end
                        end
                    elseif Index == 2 then
                        local GreenColor = KeyboardInput("Color", "Vert / 255", "", 3)
                        if GreenColor ~= nil then
                            GreenColor = tonumber(GreenColor)
                            if type(GreenColor) == 'number' then
                                GColor = GreenColor
                            end
                        end
                    elseif Index == 3 then
                        local BlueColor = KeyboardInput("Color", "Bleu / 255", "", 3)
                        if BlueColor ~= nil then
                            BlueColor = tonumber(BlueColor)
                            if type(BlueColor) == 'number' then
                                BColor = BlueColor
                            end
                        end
                    elseif Index == 4 then
                        local Alpha = KeyboardInput("Color", "Opacité / 255", "", 3)
                        if Alpha ~= nil then
                            Alpha = tonumber(Alpha)
                            if type(Alpha) == 'number' then
                                Opacity = Alpha
                            end
                        end
                    end
                end
            })
            RageUI.Separator("Couleur du Marker: R: ~r~"..RColor.." ~s~G: ~g~"..GColor.." ~s~B: ~b~"..BColor)
            RageUI.Button('Copier Marker', false, { Color = {HightLightColor = {235, 18, 15, 150}, BackgroundColor = {38, 85, 150, 160 }}}, true, {
                onSelected = function()
                    voltre.fct.copy("DrawMarker("..Config.TypeMarker.Index..", "..Pcoord.x..", "..(Pcoord.y + 1.0 *0.01)..", "..(Pcoord.z - 1.0 + Config.HeightMarker.Index /10.0)..", 0.0, 0.0, 0.0, "..RotateX..", "..RotateY..", "..RotateZ..", 1.0, 1.0, 1.0, "..RColor..", "..GColor..", "..BColor..", "..Opacity..")")
                end
            })
        end)

        RageUI.IsVisible(sub_DevTools_DrawRect, function()
            DrawRect(Config.DrawRectPostion.X, Config.DrawRectPostion.Y, Config.DrawRectWidth, Config.DrawRectHeight, RectRcolor, RectGcolor, RectBcolor, RectOpacity)
            RageUI.Button("Changer position", false, {}, true, {})
            RageUI.Grid(Config.DrawRectPostion.X, Config.DrawRectPostion.Y, 'Haut', 'Bas', 'Gauche', 'Droite', {
                onPositionChange = function(IndexX, IndexY, X, Y)
                    Config.DrawRectPostion.X = IndexX
                    Config.DrawRectPostion.Y = IndexY
                    DrawRectPostionX = IndexX
                    DrawRectPostionY = IndexY 
                end
            }, 1)
            RageUI.Button("Changer largeur", false, {}, true, {})
            RageUI.GridHorizontal(Config.DrawRectWidth, 'Moins large', 'Plus large', {
                onPositionChange = function(IndexX, IndexY, X, Y)
                    Config.DrawRectWidth = IndexX
                end
            }, 2)
            RageUI.Button("Changer hauteur", false, {}, true, {})
            RageUI.GridVertical(Config.DrawRectHeight, 'Plus grand', 'Moins grand', {
                onPositionChange = function(IndexX, IndexY, X, Y)
                    Config.DrawRectHeight = IndexY
                end
            }, 3)
            RageUI.Separator("Couleur du Draw Rect: R: ~r~"..RectRcolor.." ~s~G: ~g~"..RectGcolor.." ~s~B: ~b~"..RectBcolor)
            RageUI.List("Couleur du DrawRect", Config.ListColor, Config.ListColor.IndexRect , nil, {}, true, {
                onListChange = function(Index)
                    Config.ListColor.IndexRect = Index
                end, 
                onSelected = function(Index)
                    if Index == 1 then
                        local RedColor = KeyboardInput("Color", "Rouge / 255", "", 3)
                        if RedColor ~= nil then
                            RedColor = tonumber(RedColor)
                            if type(RedColor) == 'number' then
                                RectRcolor = RedColor
                            end
                        end
                    elseif Index == 2 then
                        local GreenColor = KeyboardInput("Color", "Vert / 255", "", 3)
                        if GreenColor ~= nil then
                            GreenColor = tonumber(GreenColor)
                            if type(GreenColor) == 'number' then
                                RectGcolor = GreenColor
                            end
                        end
                    elseif Index == 3 then
                        local BlueColor = KeyboardInput("Color", "Bleu / 255", "", 3)
                        if BlueColor ~= nil then
                            BlueColor = tonumber(BlueColor)
                            if type(BlueColor) == 'number' then
                                RectBcolor = BlueColor
                            end
                        end
                    elseif Index == 4 then
                        local Alpha = KeyboardInput("Color", "Opacité / 255", "", 3)
                        if Alpha ~= nil then
                            Alpha = tonumber(Alpha)
                            if type(Alpha) == 'number' then
                                RectOpacity = Alpha
                            end
                        end
                    end
                end
            })
            RageUI.Button('Copier Draw Rect', false, { Color = {HightLightColor = {235, 18, 15, 150}, BackgroundColor = {38, 85, 150, 160 }}}, true, {
                onSelected = function()
                    voltre.fct.copy("DrawRect("..Config.DrawRectPostion.X..", "..Config.DrawRectPostion.Y..", "..Config.DrawRectWidth..", "..Config.DrawRectHeight..", "..RectRcolor..", "..RectGcolor..", "..RectBcolor..","..RectOpacity..")")
                end
            })
        end)
        RageUI.IsVisible(sub_DevTools_Props, function()
            RageUI.Button("Get closest props hash", "Retourne le ~y~hash~s~ du props se trouvant le plus proche de vous" , {}, true , {
                onSelected = function() 
                    voltre.fct.copy(GetEntityModel(ESX.Game.GetClosestObject()))
                end
            })
            RageUI.Button("Get closest props model", "Retourne le ~y~model~s~ du props se trouvant le plus proche de vous" , {}, true , {
                onSelected = function() 
                    local playerPosition = GetEntityCoords(PlayerPedId())
                    voltre.fct.copy(GetEntityModel(ESX.Game.GetClosestObjectHash(nil, playerPosition)))
                end
            })
            RageUI.Button("Liste des props", nil, {}, true, {
                onSelected = function()
                    TeleportIPLProps()
                end
            }, sub_DevTools_Props_List)
            RageUI.Button("Spawn props", "Spawn un props" , {}, true , {
                onSelected = function()
                end
            }, sub_DevTools_Props_Spawn)
        end)
        RageUI.IsVisible(sub_DevTools_Props_Spawn, function()
            RageUI.Button("Model du props", false , {RightLabel = model}, true , {
                onSelected = function()
                    local string1 = voltre.fct.input('Model du props', false, 200., "text") 
                    model = string1
                end
            })
            RageUI.Checkbox("Freeze", nil, freeze, {}, {
                onChecked = function()
                    freeze = true
                end,
                onUnChecked = function()
                    freeze = false
                end
            })
            RageUI.Button("Spawn le props", false , {RightLabel = ">"}, true , {
                onSelected = function()
                    if IsModelValid(model) then    
                        local devant = -0.75
                        local coords = GetEntityCoords(GetPlayerPed(-1)) + GetEntityForwardVector(GetPlayerPed(-1)) * - devant
                        local headingJoueur = GetEntityHeading(GetPlayerPed(-1))
                        local prop = CreateObject(GetHashKey(model), coords, true)  
                        local closeprop = GetClosestObjectOfType(GetEntityCoords(GetPlayerPed(-1)), 1.5, GetHashKey(model), 70)
                        SetEntityHeading(closeprop, headingJoueur)
                        PlaceObjectOnGroundProperly(closeprop)
                        if freeze == "1" then
                            FreezeEntityPosition(closeprop, true)
                        end
                    else 
                        ESX.ShowNotification("SYSTEME : Modèle renseigné invalide")
                        return
                    end
                end
            })
        end)
        RageUI.IsVisible(sub_DevTools_Props_List, function()
            if IsControlJustReleased(0,  96) then
                if CamFov > 0 then
                    CamFov = CamFov - 5.0
                    SetCamFov(camera, CamFov)
                end
            elseif IsControlJustReleased(0,  97) then
                if CamFov < 130.0 then
                    CamFov = CamFov + 5.0
                    SetCamFov(camera, CamFov)
                end
            end
            Visual.Subtitle("Appuyez sur [~b~+~s~] / [~b~-~s~] pour Zoom / Dézoom", 1000)
            if ListOfProps and type(ListOfProps) == "table" then
                for k,v in pairs(ListOfProps) do
                    if v and v.name then
                        RageUI.Button(v.name, nil, {}, true, {
                            onSelected = function()
                                SendNUIMessage({
                                    tool = tostring(v.name)
                                })
                            end
                        })
                    end
                end
                sub_DevTools_Props_List.onIndexChange = function(Index)
                    if ListOfProps[Index] and ListOfProps[Index].name then
                        RequestModel(ListOfProps[Index].name)
                        while not HasModelLoaded(ListOfProps[Index].name) do
                            Wait(500)               
                        end
                        Wait(150)
                        DeleteEntity(SpawnProps)
                        SpawnProps = CreateObjectNoOffset(ListOfProps[Index].name, -1266.972, -3013.221, -48.49021, 1, 0, 1)
                        PlaceObjectOnGroundProperly(SpawnProps)
                        FreezeEntityPosition(SpawnProps, true)
                        SetModelAsNoLongerNeeded(SpawnProps)
                    end
                end
            else
                RageUI.Separator("~r~ListOfProps n'est pas défini")
            end
        end)
        RageUI.IsVisible(sub_Server_Territories, function()
            RageUI.Button("Créer un territoire", nil, {}, true, {
                onSelected = function()
                    createTerritoryData.pnj = {}
                end
            }, sub_Server_Territories_create)
            RageUI.Button("Gérer le shop des territoires", "Shop par défaut pour tous les territoires", {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("territories:getTerritoriesShop", function(data)
                        nTable.territoriesShop = data
                        RageUI.Visible(sub_Server_Territories_shop, true)
                    end)
                end
            })
            RageUI.Button("Rénitialiser les territoires", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent("Voltre:resetAllTerritoires")
                    RageUI.GoBack()
                end
            })
            RageUI.Line()
            if searchTerritory ~= nil then
                RageUI.Button("Arrêter la recherche", nil, {}, true, {
                    onSelected = function()
                        searchTerritory = nil
                    end
                })
            else
                RageUI.Button("Rechercher un territoire", nil, {}, true, {
                    onSelected = function()
                        local territoryName = voltre.fct.input("Nom du territoire")
                
                        if territoryName and territoryName ~= '' then
                            searchTerritory = territoryName
                        end
                    end
                })                
            end
            for _, v in pairs(nTable.territories) do
                if searchTerritory == nil then
                    RageUI.Button(("[%s] %s"):format(v.id, v.name), "Nombre de vente aujourd'hui : "..v.maxSell.."/"..Config.Drugs.maxSells, {
                        RightBadge = RageUI.BadgeStyle.RightArrow
                    }, true, {
                        onSelected = function()
                            currentTerritory = v

                            territoryConfigZone = PolyZone:Create(v.points, {
                                name = ("territories_%s"):format(v.name),
                                debugGrid = true
                            })

                            territoryConfigZoneAttack = PolyZone:Create(v.pointsAttack, {
                                name = ("territories_%s"):format(v.name),
                                debugGrid = true,
                                debugColors = {
                                    walls = { 255, 0, 0 }
                                }
                            })

                            RageUI.Visible(sub_Server_Territories_edit, true)
                        end
                    })
                else
                    if string.match(string.lower(v.name), string.lower(searchTerritory)) then
                        RageUI.Button(("[%s] %s"):format(v.id, v.name), "Nombre de vente aujourd'hui : "..v.maxSell.."/"..Config.Drugs.maxSells, {
                            RightBadge = RageUI.BadgeStyle.RightArrow
                        }, true, {
                            onSelected = function()
                                currentTerritory = v

                                territoryConfigZone = PolyZone:Create(v.points, {
                                    name = ("territories_%s"):format(v.name),
                                    debugGrid = true
                                })

                                RageUI.Visible(sub_Server_Territories_edit, true)
                            end
                        })
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Territories_shop, function()
            RageUI.Button("Ajouter un item", nil, {}, true, {}, sub_Server_Territories_shop_add_item)
            RageUI.Button("Ajouter une arme", nil, {}, true, {}, sub_Server_Territories_shop_add_weapon)
            RageUI.Line()
            for k,v in pairs(nTable.territoriesShop) do
                RageUI.Button(("%s (%s)"):format(v.label, v.territories_id == 0 and v.name or "Uniquement pour le territoire "..v.territories_id), v.territories ~= nil and territory ~= nil and ("Territoire: %s"):format(territory) or nil, { RightLabel = ("%s $"):format(ESX.Math.Round(v.price)) }, true, {
                    onSelected = function()
                        currentTerritoryShop = v
                        --RageUI.Visible(territoriesGestionShopEdit, true)
                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                        if result ~= true then return end
                        TriggerServerEvent("voltre:territories:deleteShopItem", v.id)
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Server_Territories_shop_add_item, function()
            RageUI.Button("Ajouter un item", nil, {
                RightBadge = createTerritoryShop.name ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    if #nTable.items == 0 then
                        ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
                            nTable.items = items
                        end, false)
                    end
                    RageUI.Visible(sub_Server_Territories_shop_add_item_list, true)
                end
            })
            RageUI.Button("Uniquement pour le territoire", nil, {
                RightBadge = createTerritoryShop.territories_id ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local idterritoires = voltre.fct.input("ID du territorie (0 pour tous)")
                    print(idterritoires)
                    if idterritoires then
                        createTerritoryShop.territories_id = tonumber(idterritoires)
                    end
                end
            })      
            RageUI.Button("Prix de l'item", nil, {
                RightBadge = createTerritoryShop.price ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local priceInput = voltre.fct.input("Prix de l'objet")
            
                    if priceInput and priceInput ~= '' then
                        createTerritoryShop.price = tonumber(priceInput)
                    end
                end
            })            

            RageUI.Button("Coût en point", "Le nombre de point retirer à l'achat de l'objet", {
                RightBadge = createTerritoryShop.points ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local pointsInput = voltre.fct.input("Coût de l'objet en point")
            
                    if pointsInput and pointsInput ~= '' then
                        createTerritoryShop.points = tonumber(pointsInput)
                    end
                end
            })            

            RageUI.Button("~g~Confirmer", nil, {}, isTerritoryShopValid(createTerritoryShop), {
                onSelected = function()
                    TriggerServerEvent("voltre:territories:addShop", createTerritoryShop)
                    createTerritoryShop = getDefaultTerritoryShopData()
                    ESX.TriggerServerCallback("territories:getTerritoriesShop", function(data)
                        nTable.territoriesShop = data
                        RageUI.GoBack()
                    end)
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Territories_shop_add_item_list, function()
            if nTable.FiltreItem == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom de l'item a rechercher")
                        if input ~= nil and input ~= "" then
                            nTable.FiltreItem = string.lower(input)
                        end
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreItem = nil
                    end
                })
            end
            RageUI.Line()
            for id, items in pairs(nTable.items) do
                if nTable.FiltreItem ~= nil then
                    if string.find(string.lower(items.name), string.lower(nTable.FiltreItem)) or string.find(string.lower(items.label), string.lower(nTable.FiltreItem)) then
                        RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Choisir"}, true, {
                            onSelected = function()
                                createTerritoryShop.name = items.name
                                createTerritoryShop.label = items.label
                                createTerritoryShop.type = "item"
                                RageUI.GoBack()
                            end
                        })
                    end
                else
                    RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Choisir"}, true, {
                        onSelected = function()
                            createTerritoryShop.name = items.name
                            createTerritoryShop.label = items.label
                            createTerritoryShop.type = "item"
                            RageUI.GoBack()
                        end
                    })
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Territories_shop_add_weapon, function()
            RageUI.Button("Ajouter une arme", nil, {
                RightBadge = createTerritoryShop.name ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    if #nTable.weapons == 0 then
                        ESX.TriggerServerCallback("AdminMenu:getWeapon", function(weapons)
                            nTable.weapons = weapons
                        end)
                    end
                    RageUI.Visible(sub_Server_Territories_shop_add_weapon_list, true)
                end
            })
            RageUI.Button("Uniquement pour le territoire", nil, {
                RightBadge = createTerritoryShop.territories_id ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local idterritoires = voltre.fct.input("ID du territorie (0 pour tous)")
            
                    if idterritoires and type(idterritoires) == "number" then
                        createTerritoryShop.territories_id = tonumber(idterritoires)
                    end
                end
            })  
            RageUI.Button("Prix de l'arme", nil, {
                RightBadge = createTerritoryShop.price ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local priceInput = voltre.fct.input("Prix de l'arme")
            
                    if priceInput and priceInput ~= '' then
                        createTerritoryShop.price = tonumber(priceInput)
                    end
                end
            })
            
            RageUI.Button("Coût en point", "Le nombre de point retiré à l'achat de l'objet", {
                RightBadge = createTerritoryShop.points ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local pointsInput = voltre.fct.input("Coût de l'arme en point")
            
                    if pointsInput and pointsInput ~= '' then
                        createTerritoryShop.points = tonumber(pointsInput)
                    end
                end
            })            

            RageUI.Button("~g~Confirmer", nil, {}, isTerritoryShopValid(createTerritoryShop), {
                onSelected = function()
                    TriggerServerEvent("voltre:territories:addShop", createTerritoryShop)
                    createTerritoryShop = getDefaultTerritoryShopData()
                    ESX.TriggerServerCallback("territories:getTerritoriesShop", function(data)
                        nTable.territoriesShop = data
                        RageUI.GoBack()
                    end)
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Territories_shop_add_weapon_list, function()
            if nTable.FiltreItem == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        voltre.fct.inputCb("Nom de l'arme a rechercher",function(data) 
                            if data ~= nil then
                                nTable.FiltreItem = data
                            end
                        end)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreItem = nil
                    end
                })
            end
            RageUI.Line()
            for id, arme in pairs(nTable.weapons) do
                if nTable.FiltreItem ~= nil then
                    if string.find(string.lower(arme.name), string.lower(nTable.FiltreItem)) or string.find(string.lower(arme.label), string.lower(nTable.FiltreItem)) then
                        RageUI.Button(arme.label, nil, {RightLabel = ESX.Config("serverColor").."Choisir"}, true, {
                            onSelected = function()
                                createTerritoryShop.name = arme.name
                                createTerritoryShop.label = arme.label
                                createTerritoryShop.type = "weapon"
                                RageUI.GoBack()
                            end
                        })
                    end
                else
                    RageUI.Button(arme.label, nil, {RightLabel = ESX.Config("serverColor").."Choisir"}, true, {
                        onSelected = function()
                            createTerritoryShop.name = arme.name
                            createTerritoryShop.label = arme.label
                            createTerritoryShop.type = "weapon"
                            RageUI.GoBack()
                        end
                    })
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Territories_create, function()
            RageUI.Button("Nom du territoire", nil, {
                RightBadge = createTerritoryData.name ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local territoryName = voltre.fct.input("Nom du territoire")
            
                    if territoryName and territoryName ~= "" then
                        createTerritoryData.name = territoryName
                    else
                        ESX.ShowNotification("⚠️ Vous devez entrer un nom valide pour le territoire")
                    end
                end
            })            

            RageUI.Button("Position", nil, {
                RightBadge = createTerritoryData.pos ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    createTerritoryData.pos = GetEntityCoords(PlayerPedId())
                end
            })

            --[[RageUI.Button("Nombre de ventes maximales", "Défini un nombre de vente maximale sur ce point", {
                RightBadge = createTerritoryData.maxSells ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    voltre.fct.inputCb('Maximum de ventes', function(data)
                        if data == nil or data == '' then return end
                        
                        createTerritoryData.maxSells = tonumber(data)
                    end)
                end
            })]]

            RageUI.Button("Nombre minimum de policier",
            "Cette option vous permet de définir un nombre minimum de policier en ville pour pouvoir vendre sur ce territoire",
            {
                RightBadge = createTerritoryData.minCops ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local minCopsInput = voltre.fct.input("Nombre minimum de policier")
        
                    if minCopsInput and minCopsInput ~= "" then
                        local minCops = tonumber(minCopsInput)
        
                        if minCops then
                            createTerritoryData.minCops = minCops
                        else
                        end
                    else
                    end
                end
            })        

            RageUI.Button("Nombre maximum de vente avant appel",
            "Cette option vous permet de définir un nombre maximum de vente avant que la police soit appelée", {
                RightBadge = createTerritoryData.maxSellsCops ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local maxSellsInput = voltre.fct.input("Nombre maximum de vente avant appel")
        
                    if maxSellsInput and maxSellsInput ~= "" then
                        local maxSellsCops = tonumber(maxSellsInput)
        
                        if maxSellsCops then
                            createTerritoryData.maxSellsCops = maxSellsCops
                        else
                        end
                    else
                    end
                end
            })        

            --[[if createTerritoryData.maxSellsCops ~= nil then
                RageUI.Button("Retirer le nombre maximum de vente avant appel", nil, {}, true, {
                    onSelected = function()
                        createTerritoryData.maxSellsCops = nil
                    end
                })
            end]]

            --[[RageUI.Checkbox("Active", false, createTerritoryData.active, {}, {
                onChecked = function()
                    createTerritoryData.active = true
                end,
                onUnChecked = function()
                    createTerritoryData.active = false
                end
            })]]

            --[[RageUI.Checkbox("PNJ", false, createTerritoryData.pnj ~= nil and true or false, {}, {
                onChecked = function()
                    createTerritoryData.pnj = {}
                end,
                onUnChecked = function()
                    createTerritoryData.pnj = nil
                end
            })

            if createTerritoryData.pnj ~= nil then
                RageUI.Button("Model du PNJ", nil, {
                    RightBadge = createTerritoryData.pnj.model ~= nil and RageUI.BadgeStyle.Tick or nil
                }, true, {
                    onSelected = function()
                        voltre.fct.inputCb('Model du PNJ', function(model)
                            if model == nil or model == '' then return end
                            
                            if not IsModelValid(GetHashKey(model)) then
                                return ESX.ShowNotification("~r~Le modèle entré n'existe pas")
                            end
                            
                            createTerritoryData.pnj.model = model
                        end)
                    end
                })]]

                RageUI.Button("Position du PNJ", "Ce boutton prend votre position et votre heading", {
                    RightBadge = createTerritoryData.pnj.pos ~= nil and RageUI.BadgeStyle.Tick or nil
                }, true, {
                    onSelected = function()
                        createTerritoryData.pnj.pos = GetEntityCoords(PlayerPedId())
                        createTerritoryData.pnj.heading = GetEntityHeading(PlayerPedId())
                    end
                })
            --end

            RageUI.Button("Ajouter un point de zone de farm", nil, {}, true, {
                onSelected = function()
                    if createTerritoryData.name == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom de la zone")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(createTerritoryData.points, vector2(pos.x, pos.y))

                    if territoryConfigZone == nil then
                        territoryConfigZone = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("territories_%s"):format(createTerritoryData.name),
                            debugGrid = true
                        })
                    else
                        territoryConfigZone.points[#territoryConfigZone.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #createTerritoryData.points > 0 then
                RageUI.Button("Retirer le dernier point de la zone de farm", nil, {}, true, {
                    onSelected = function()
                        createTerritoryData.points[#createTerritoryData.points] = nil

                        if territoryConfigZone ~= nil then
                            territoryConfigZone.points[#territoryConfigZone.points] = nil
                        end

                        if #createTerritoryData.points == 0 then
                            if territoryConfigZone ~= nil then
                                territoryConfigZone:destroy()
                                territoryConfigZone = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de zone de farm", nil, {}, true, {
                    onSelected = function()
                        if territoryConfigZone ~= nil then
                            territoryConfigZone:destroy()
                            territoryConfigZone = nil
                        end

                        createTerritoryData.points = {}
                    end
                })
            end

            RageUI.Line()

            RageUI.Button("Ajouter un point de zone du territoire", nil, {}, true, {
                onSelected = function()
                    if createTerritoryData.name == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom de la zone")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(createTerritoryData.territoryPoints, vector2(pos.x, pos.y))

                    if territoryConfigZoneArea == nil then
                        territoryConfigZoneArea = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("territories_area_%s"):format(createTerritoryData.name),
                            debugGrid = true,
                            debugColors = { walls = { 0, 200, 255 } }
                        })
                    else
                        territoryConfigZoneArea.points[#territoryConfigZoneArea.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #createTerritoryData.territoryPoints > 0 then
                RageUI.Button("Retirer le dernier point de la zone du territoire", nil, {}, true, {
                    onSelected = function()
                        createTerritoryData.territoryPoints[#createTerritoryData.territoryPoints] = nil

                        if territoryConfigZoneArea ~= nil then
                            territoryConfigZoneArea.points[#territoryConfigZoneArea.points] = nil
                        end

                        if #createTerritoryData.territoryPoints == 0 then
                            if territoryConfigZoneArea ~= nil then
                                territoryConfigZoneArea:destroy()
                                territoryConfigZoneArea = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de la zone du territoire", nil, {}, true, {
                    onSelected = function()
                        if territoryConfigZoneArea ~= nil then
                            territoryConfigZoneArea:destroy()
                            territoryConfigZoneArea = nil
                        end

                        createTerritoryData.territoryPoints = {}
                    end
                })
            end

            RageUI.Line()

            --[[RageUI.Button("Ajouter un point de zone d'attaque", nil, {}, true, {
                onSelected = function()
                    if createTerritoryData.name == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom de la zone")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(createTerritoryData.pointsAttack, vector2(pos.x, pos.y))

                    if territoryConfigZoneAttack == nil then
                        territoryConfigZoneAttack = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("territories_%s"):format(createTerritoryData.name),
                            debugGrid = true,
                            debugColors = {
                                walls = { 255, 0, 0 }
                            }
                        })
                    else
                        territoryConfigZoneAttack.points[#territoryConfigZoneAttack.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #createTerritoryData.pointsAttack > 0 then
                RageUI.Button("Retirer le dernier point de la zone d'attaque", nil, {}, true, {
                    onSelected = function()
                        createTerritoryData.pointsAttack[#createTerritoryData.pointsAttack] = nil

                        if territoryConfigZoneAttack ~= nil then
                            territoryConfigZoneAttack.points[#territoryConfigZoneAttack.points] = nil
                        end

                        if #createTerritoryData.pointsAttack == 0 then
                            if territoryConfigZoneAttack ~= nil then
                                territoryConfigZoneAttack:destroy()
                                territoryConfigZoneAttack = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de la zone d'attaque", nil, {}, true, {
                    onSelected = function()
                        if territoryConfigZoneAttack ~= nil then
                            territoryConfigZoneAttack:destroy()
                            territoryConfigZoneAttack = nil
                        end

                        createTerritoryData.pointsAttack = {}
                    end
                })
            end

            RageUI.Button(
                "Position du piratage",
                "Cela permet de configurer correctement la position et le heading du joueur piratant la zone",
                { RightBadge = createTerritoryData.crackData ~= nil and RageUI.BadgeStyle.Tick or nil },
                true, {
                    onActive = function()
                        if not handleTerritoryPreviewCrackActive then
                            handleTerritoryPreviewCrack()
                        end
                    end,
                    onSelected = function()
                        local pos = GetEntityCoords(handleTerritoryPreviewPed)
                        local rot = GetEntityRotation(handleTerritoryPreviewPed)
                        createTerritoryData.crackData = { pos = pos, rot = rot }
                    end
                }
            )]]

            RageUI.Button("~g~Créer le territoire", nil, {}, isTerritoryValid(createTerritoryData), {
                onSelected = function()
                    if territoryConfigZone ~= nil then
                        territoryConfigZone:destroy()
                        territoryConfigZone = nil
                    end

                    if territoryConfigZoneArea ~= nil then
                        territoryConfigZoneArea:destroy()
                        territoryConfigZoneArea = nil
                    end

                    --[[if territoryConfigZoneAttack ~= nil then
                        territoryConfigZoneAttack:destroy()
                        territoryConfigZoneAttack = nil
                    end

                    if handleTerritoryPreviewCrackActive then
                        handleTerritoryPreviewCrackActive = false
                    end]]

                    TriggerServerEvent("voltre:territories:create", createTerritoryData)
                    createTerritoryData = getDefaultTerritoryData()
                    RageUI.CloseAll()
                end
            })
        end)
        
        RageUI.IsVisible(sub_Server_Territories_edit, function()
            if currentTerritory == nil then
                return RageUI.Separator("Chargement en cours...")
            end

            RageUI.Separator(("Nom: %s"):format(currentTerritory.name))

            RageUI.Button("Se téléporter à la zone", nil, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerPedId(), currentTerritory.position.x, currentTerritory.position.y, currentTerritory.position
                        .z, false, false, false, false)
                end
            })

            if currentTerritory.PNJ ~= nil then
                RageUI.Button("Se téléporter au PNJ", nil, {}, true, {
                    onSelected = function()
                        SetEntityCoords(PlayerPedId(), currentTerritory.PNJ.pos.x, currentTerritory.PNJ.pos.y,
                            currentTerritory.PNJ.pos.z, false, false, false, false)
                    end
                })
            end

            --[[RageUI.Button("Modifier le propriétaire de la zone", nil, {}, true, {
                onSelected = function()
                    local name = voltre.fct.input("Nom du job2")
                    if name == nil then
                        return ESX.ShowNotification("~r~Le nom du nouveau propriétaire ne peut pas être nul")
                    end

                    TriggerServerEvent("territories:updateOwner", currentTerritory.id, name)
                end
            })]]

                RageUI.Button("Réinitialiser le territoire", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent("Voltre:resetTerritoires", currentTerritory.id)
                    end
                })

            RageUI.List("Supprimer le territoire", { "~r~Non~s~", "~g~Oui~s~" }, currentTerritoryDeleteIndex, nil, {},
                true, {
                    onListChange = function(index)
                        currentTerritoryDeleteIndex = index
                    end,
                    onSelected = function(Index)
                        if Index == 2 then
                            if territoryConfigZone ~= nil then
                                territoryConfigZone:destroy()
                                territoryConfigZone = nil
                            end

                            if handleTerritoryPreviewCrackActive then
                                handleTerritoryPreviewCrackActive = false
                            end

                            TriggerServerEvent("voltre:territories:delete", currentTerritory.id)
                            RageUI.GoBack()
                        end
                    end
                })

            --[[RageUI.Line()

            RageUI.Button("Nom du territoire", nil, {}, true, {
                onSelected = function()
                    local name = voltre.fct.input("Nom du territoire")
                    if name == nil then
                        return ESX.ShowNotification("~r~Le nom du territoire ne peut pas être nul")
                    end

                    currentTerritory.name = name
                end
            })

            RageUI.Button("Position", nil, {}, true, {
                onSelected = function()
                    currentTerritory.pos = GetEntityCoords(PlayerPedId())
                end
            })

            RageUI.Button("Nombre minimum de policier",
                "Cette option vous permet de définir un nombre minimum de policier en ville pour pouvoir vendre sur ce territoire",
                {
                    RightBadge = currentTerritory.minCops ~= nil and RageUI.BadgeStyle.Tick or nil
                }, true, {
                    onSelected = function()
                        local minCops = ESX.GetNumberInput("Nombre minimum de policier")
                        if minCops == nil then
                            return ESX.ShowNotification("~r~Le nombre minimum de policier ne peut pas être nul")
                        end

                        currentTerritory.minCops = minCops
                    end
                })

            if currentTerritory.minCops ~= nil then
                RageUI.Button("Retirer le nombre minimum de policier", nil, {}, true, {
                    onSelected = function()
                        currentTerritory.minCops = nil
                    end
                })
            end

            RageUI.Button("Nombre maximum de vente avant appel",
                "Cette option vous permet de définir un nombre maximum de vente avant que la police soit appeler", {
                    RightBadge = currentTerritory.maxSellsCops ~= nil and RageUI.BadgeStyle.Tick or nil
                }, true, {
                    onSelected = function()
                        local maxSellsCops = ESX.GetNumberInput("Nombre maximum de vente avant appel")
                        if maxSellsCops == nil then
                            return ESX.ShowNotification(
                                "~r~Le nombre maximum de vente avant appel ne peut pas être nul")
                        end

                        currentTerritory.maxSellsCops = maxSellsCops
                    end
                })

            if currentTerritory.maxSellsCops ~= nil then
                RageUI.Button("Retirer le nombre maximum de vente avant appel", nil, {}, true, {
                    onSelected = function()
                        currentTerritory.maxSellsCops = nil
                    end
                })
            end


                RageUI.Button("Position du PNJ", "Ce boutton prend votre position et votre heading", {
                    RightBadge = currentTerritory.PNJ.pos ~= nil and RageUI.BadgeStyle.Tick or nil
                }, true, {
                    onSelected = function()
                        currentTerritory.PNJ.pos = GetEntityCoords(PlayerPedId())
                        currentTerritory.PNJ.heading = GetEntityHeading(PlayerPedId())
                    end
                })

            RageUI.Button("Ajouter un point de zone de farm", nil, {}, true, {
                onSelected = function()
                    if currentTerritory.name == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom de la zone")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(currentTerritory.points, vector2(pos.x, pos.y))

                    if territoryConfigZone == nil then
                        territoryConfigZone = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("territories_%s"):format(currentTerritory.name),
                            debugGrid = true
                        })
                    else
                        territoryConfigZone.points[#territoryConfigZone.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #currentTerritory.points > 0 then
                RageUI.Button("Retirer le dernier point de la zone de farm", nil, {}, true, {
                    onSelected = function()
                        currentTerritory.points[#currentTerritory.points] = nil

                        if territoryConfigZone ~= nil then
                            territoryConfigZone.points[#territoryConfigZone.points] = nil
                        end

                        if #currentTerritory.points == 0 then
                            if territoryConfigZone ~= nil then
                                territoryConfigZone:destroy()
                                territoryConfigZone = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de zone de farm", nil, {}, true, {
                    onSelected = function()
                        if territoryConfigZone ~= nil then
                            territoryConfigZone:destroy()
                            territoryConfigZone = nil
                        end

                        currentTerritory.points = {}
                    end
                })
            end

            RageUI.Button("~g~Modifier le territoire", nil, {}, isTerritoryValid(currentTerritory), {
                onSelected = function()
                    if territoryConfigZone ~= nil then
                        territoryConfigZone:destroy()
                        territoryConfigZone = nil
                    end

                    if territoryConfigZoneAttack ~= nil then
                        territoryConfigZoneAttack:destroy()
                        territoryConfigZoneAttack = nil
                    end

                    if handleTerritoryPreviewCrackActive then
                        handleTerritoryPreviewCrackActive = false
                    end

                    TriggerServerEvent("territories:update", currentTerritory)
                    RageUI.CloseAll()
                end
            })]]
        end)
        RageUI.IsVisible(sub_Server_Safezones, function()
            while voltre.data.system.safezone.list == nil do 
                Wait(10) 
                RageUI.Separator("Chargement en cours..")
            end
            RageUI.Button('Créer une SafeZone', nil, {}, true, {
                onSelected = function()
                    nTable.CreateZoneSafe = {}
                    safezone_create_zone = nil
                    nTable.CreateZoneSafe.points = {}
                end
            }, sub_Server_Safezones_create)
            RageUI.Line()
            if nTable.FiltreZoneSafe == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local zoneSearch = voltre.fct.input("Nom de la SafeZone")
                
                        if zoneSearch and zoneSearch ~= "" then
                            nTable.FiltreZoneSafe = string.lower(zoneSearch)
                        else
                            ESX.ShowNotification("⚠️ Vous devez entrer un nom de SafeZone valide")
                        end
                    end
                })
                
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreZoneSafe = nil
                    end
                })
            end
            for k,v in pairs(voltre.data.system.safezone.list) do
                if nTable.FiltreZoneSafe == nil then
                    RageUI.Button(v.name, nil, {RightBadge = nil}, true, {
                        onSelected = function()
                            nTable.SelectedSafeZone = v

                            tempZoneSafeSelect = PolyZone:Create(v.points, {
                                name = ("safezone_%s"):format(v.name),
                                debugGrid = true
                            })
                        end
                    }, sub_Server_Safezones_edit)
                else
                    if string.find(string.lower(v.name), nTable.FiltreZoneSafe) then
                        RageUI.Button(v.name, nil, {RightBadge = nil}, true, {
                            onSelected = function()
                                nTable.SelectedSafeZone = v

                                tempZoneSafeSelect = PolyZone:Create(v.points, {
                                    name = ("safezone_%s"):format(v.name),
                                    debugGrid = true
                                })
                            end
                        }, sub_Server_Safezones_edit)
                    end 
                end
            end
        end)
        RageUI.IsVisible(sub_Server_Safezones_edit, function()
            while nTable.SelectedSafeZone == nil do
                Wait(100)
            end
            while nTable.SelectedSafeZone.name == nil do
                Wait(100)
            end

            RageUI.Separator("SafeZone séléctionner : ~g~"..nTable.SelectedSafeZone.name)
            RageUI.Button("Se téléporter à la zone", nil, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerPedId(), nTable.SelectedSafeZone.pos.x, nTable.SelectedSafeZone.pos.y, nTable.SelectedSafeZone.pos.z, false, false, false, false)
                end
            })
            RageUI.Button("Supprimer la SafeZone", nil, { Color = { BackgroundColor = {255, 0, 0, 120} } }, true, {
                onSelected = function()
                    local confirm = voltre.fct.confirm("Êtes-vous sûr de vouloir supprimer cette SafeZone ?")
            
                    if confirm then
                        TriggerServerEvent("voltre:safezone:delete", nTable.SelectedSafeZone.id)
                        RageUI.GoBack() 
                        if tempZoneSafeSelect ~= nil then
                            tempZoneSafeSelect:destroy()
                            tempZoneSafeSelect = nil
                        end
                    else
                        ESX.ShowNotification("⚠️ Suppression annulée")
                    end
                end
            })            
        end)
        RageUI.IsVisible(sub_Server_Safezones_create, function()
            RageUI.Button("Nom de la SafeZone", nil, {
                RightBadge = nTable.CreateZoneSafe.name ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    local zoneName = voltre.fct.input("Nom de la Zone Safe (Pas d'espace ni maj)")
            
                    if zoneName and zoneName ~= "" then
                        nTable.CreateZoneSafe.name = zoneName
                    else
                        ESX.ShowNotification("⚠️ Vous devez entrer un nom valide pour la SafeZone")
                    end
                end
            })            

            RageUI.Button("Position", nil, {
                RightBadge = nTable.CreateZoneSafe.pos ~= nil and RageUI.BadgeStyle.Tick or nil
            }, true, {
                onSelected = function()
                    nTable.CreateZoneSafe.pos = GetEntityCoords(PlayerPedId())
                end
            })

            RageUI.Button("Ajouter un point de SafeZone", nil, {}, true, {
                onSelected = function()
                    if nTable.CreateZoneSafe.name == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom de la zonesafe")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(nTable.CreateZoneSafe.points, vector2(pos.x, pos.y))

                    if safezone_create_zone == nil then
                        safezone_create_zone = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("zonesafe_%s"):format(nTable.CreateZoneSafe.name),
                            debugGrid = true
                        })
                    else
                        safezone_create_zone.points[#safezone_create_zone.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #nTable.CreateZoneSafe.points > 0 then
                RageUI.Button("Retirer le dernier point de SafeZone", nil, {}, true, {
                    onSelected = function()
                        nTable.CreateZoneSafe.points[#nTable.CreateZoneSafe.points] = nil

                        if safezone_create_zone ~= nil then
                            safezone_create_zone.points[#safezone_create_zone.points] = nil
                        end

                        if #nTable.CreateZoneSafe.points == 0 then
                            if safezone_create_zone ~= nil then
                                safezone_create_zone:destroy()
                                safezone_create_zone = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de SafeZone", nil, {}, true, {
                    onSelected = function()
                        if safezone_create_zone ~= nil then
                            safezone_create_zone:destroy()
                            safezone_create_zone = nil
                        end

                        nTable.CreateZoneSafe.points = {}
                    end
                })
            end

            RageUI.Button("~g~Créer la SafeZone", nil, {}, isSafeZoneValid(nTable.CreateZoneSafe), {
                onSelected = function()
                    if safezone_create_zone ~= nil then
                        safezone_create_zone:destroy()
                        safezone_create_zone = nil
                    end

                    TriggerServerEvent("voltre:safezone:create", nTable.CreateZoneSafe)
                    createTerritoryData = {}
                    RageUI.CloseAll()
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Boutique, function()
            if (StaffHasPerm("GESTION_BOUTIQUE")) then
                if not nightMarketActive then
                    RageUI.Button("Lancer un NightMarket", "Lance un NightMarket de 7 jours avec 5 cartes aléatoires à prix réduit", {}, true, {
                        onSelected = function()
                            TriggerServerEvent('voltre:nightmarket:start')
                            Wait(500)
                            ESX.TriggerServerCallback('voltre:nightmarket:isActive', function(active)
                                nightMarketActive = active
                            end)
                        end
                    })
                else
                    RageUI.Button("Arrêter le NightMarket", "Arrête le NightMarket en cours", {}, true, {
                        onSelected = function()
                            TriggerServerEvent('voltre:nightmarket:stop')
                            Wait(500)
                            ESX.TriggerServerCallback('voltre:nightmarket:isActive', function(active)
                                nightMarketActive = active
                            end)
                        end
                    })
                end
                RageUI.Button("Gérer les véhicules Unique", nil, {}, true, {
                    onSelected = function()
                        
                    end
                }, sub_Server_Boutique_UniqueVehicles) 
                RageUI.Button("Historique Boutique", "Vous permet de voir l'historique boutique de quelqu'un", {}, true, {
                    onSelected = function()
                        local id = voltre.fct.input("ID du joueur")
                        if not id or id:match("^%s*$") then
                            ESX.ShowNotification("~r~ID invalide")
                        else
                            ExecuteCommand(("history %s"):format(id))
                        end
                    end
                })                
                RageUI.Button("Give Coins", "Vous permet de give des coins", {RightBadge = RageUI.BadgeStyle.Star}, true, {
                    onSelected = function()
                        local id = voltre.fct.input("ID Temporaire")
                        local nbrCoins = voltre.fct.input("Nombre de coins")
            
                        if id ~= nil and id ~= "" and nbrCoins ~= nil and nbrCoins ~= "" then
                            ExecuteCommand(("addPoints %s %s"):format(id, nbrCoins))
                        end
                    end
                })
            
                RageUI.Button("Give Coins Id Boutique", "Vous permet de give des coins avec l'Id Boutique", {RightBadge = RageUI.BadgeStyle.Star}, true, {
                    onSelected = function()
                        local id = voltre.fct.input("ID Boutique")
                        local nbrCoins = voltre.fct.input("Nombre de coins")
            
                        if id ~= nil and id ~= "" and nbrCoins ~= nil and nbrCoins ~= "" then
                            ExecuteCommand(("addPointsIdBoutique %s %s"):format(id, nbrCoins))
                        end
                    end
                })
            
                RageUI.Button("Give Coins Id Unique", "Vous permet de give des coins avec l'ID Unique du joueur", {RightBadge = RageUI.BadgeStyle.Star}, true, {
                    onSelected = function()
                        local idUnique = voltre.fct.input("ID Unique")
                        local nbrCoins = voltre.fct.input("Nombre de coins")
            
                        if idUnique ~= nil and idUnique ~= "" and nbrCoins ~= nil and nbrCoins ~= "" then
                            ExecuteCommand(("addPointsIdUnique %s %s"):format(idUnique, nbrCoins))
                        end
                    end
                })
            
                RageUI.Button("Remove Coins", "Vous permet d'enlever des coins", {}, true, {
                    onSelected = function()
                        local id = voltre.fct.input("ID")
                        local nbrCoins = voltre.fct.input("Nombre de coins")
            
                        if id ~= nil and id ~= "" and nbrCoins ~= nil and nbrCoins ~= "" then
                            ExecuteCommand(("addPoints %s -%s"):format(id, nbrCoins))
                        end
                    end
                })                  
        
                RageUI.Button("Give Véhicule", "Vous permet de give un véhicule boutique", {}, true, {
                    onSelected = function()
                        local id = voltre.fct.input("ID")
                        local vehicle = voltre.fct.input("Nom du véhicule")
                        local type = voltre.fct.input("Type du véhicule (car, aircraft, boat)")
             
                        if id ~= nil and id ~= "" and vehicle ~= nil and vehicle ~= "" and type ~= nil and type ~= "" then
                            ExecuteCommand(("givevehicule %s %s %s"):format(id, vehicle, type))
                        end
                    end
                })     
                RageUI.Button("Giveaway Points", "Donner des coins à toutes les personnes connectées", {}, true, {
                    onSelected = function()
                        local points = voltre.fct.input("Nombre de coins")
                        if points ~= nil and tonumber(points) and tonumber(points) > 0 then
                            local confirm = voltre.fct.confirm("Êtes-vous sûr de vouloir donner " .. points .. " coins à tout le monde ?")
                            if confirm then
                                ExecuteCommand(("addPointsAll %s"):format(points))
                            end
                        end
                    end
                })
                
                RageUI.Button("Giveaway VIP", "Donner des VIPs à toutes les personnes connectées", {}, true, {
                    onSelected = function()
                        local days = voltre.fct.input("Nombre de jours")
                        if days ~= nil and tonumber(days) and tonumber(days) > 0 then
                            local confirm = voltre.fct.confirm("Êtes-vous sûr de vouloir donner " .. days .. " jours de VIP à tout le monde ?")
                            if confirm then
                                ExecuteCommand(("addVIPAll %s"):format(days))
                            end
                        end
                    end
                })                               
            end
        end)        
        RageUI.IsVisible(sub_Server_Boutique_UniqueVehicles, function()
            RageUI.Button('Ajouter un véhicule Unique', nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Boutique_UniqueVehicles_Create)
            for k,v in pairs(UniqueVehList) do 
                RageUI.Button(v.label.." ("..v.model..") - "..v.stock.." Disponible", nil, {}, true, {
                    onSelected = function()
                        SelectedVeh = v
                    end
                }, sub_Server_Boutique_UniqueVehicles_Edit)
            end
        end)
        RageUI.IsVisible(sub_Server_Boutique_UniqueVehicles_Create, function()
            if uniqueVehData == nil then uniqueVehData = {} end
            RageUI.Button('Model du véhicule unique', nil, {RightLabel = uniqueVehData.model and "Défini" or "Pas défini"}, true, {
                onSelected = function()
                    uniqueVehData.model = voltre.fct.input("Model du véhicule Unique ?")
                end
            })
            RageUI.Button('Stock du véhicule unique', nil, {RightLabel = uniqueVehData.stock and "Défini" or "Pas défini"}, true, {
                onSelected = function()
                    uniqueVehData.stock = voltre.fct.input("Stock du véhicule Unique ? (Exemple: 5, Donc 5 véhicules max)")
                end
            })
            RageUI.Button('Label du véhicule unique', nil, {RightLabel = uniqueVehData.label and "Défini" or "Pas défini"}, true, {
                onSelected = function()
                    uniqueVehData.label = voltre.fct.input("Label du véhicule Unique ?")
                end
            })
            RageUI.Button('Prix du véhicule unique', nil, {RightLabel = uniqueVehData.price and "Défini" or "Pas défini"}, true, {
                onSelected = function()
                    uniqueVehData.price = voltre.fct.input("Prix du véhicule Unique ? (Coin boutique)")
                end
            })
            if areForIdUnique == nil then areForIdUnique = false end
            RageUI.Checkbox('Uniquement pour un joueur (ID Unique)', nil, areForIdUnique, {}, {
                onChecked = function()
                    areForIdUnique = true
                end,
                onUnChecked = function()
                    areForIdUnique = false
                end
            })
            if areForIdUnique then
                RageUI.Button('ID Unique du joueur', nil, {RightLabel = uniqueVehData.idunique and "Défini" or "Pas défini"}, true, {
                    onSelected = function()
                        uniqueVehData.idunique = voltre.fct.input("ID Unique du joueur")
                    end
                })
            end
            local can = false
            if uniqueVehData.price ~= nil and uniqueVehData.label ~= nil and uniqueVehData.stock ~= nil and uniqueVehData.label ~= nil and uniqueVehData.model ~= nil then
                can = true
            end
            RageUI.Button('Confirmer', nil, {}, can, {
                onSelected = function()
                    if not areForIdUnique then
                        uniqueVehData.idunique = nil
                    end
                    TriggerServerEvent("voltre:boutique:staff:UniqueVeh", nil, uniqueVehData)
                    RageUI.GoBack()
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Boutique_UniqueVehicles_Edit, function()
            while SelectedVeh == nil do 
                return RageUI.Separator("Chargement..")
            end
            RageUI.Separator("Stock Disponible: "..SelectedVeh.stock)
            if SelectedVeh.idunique then
                RageUI.Separator("Réservée à : "..tostring(SelectedVeh.idunique))
            end
            RageUI.Button('Changer le model', nil, {}, true, {
                onSelected = function()
                    local newData = voltre.fct.input("Nouveau model ?")
                    if not newData then return end
                    SelectedVeh.model = newData
                    TriggerServerEvent("voltre:boutique:staff:UniqueVeh", SelectedVeh.id, SelectedVeh)
                end
            })
            RageUI.Button('Changer l\'idunique réservée', nil, {}, true, {
                onSelected = function()
                    local newData = voltre.fct.input("Nouveau idunique (0 pour aucune) ?")
                    if not newData then return end
                    if newData == 0 then newData = nil end
                    SelectedVeh.idunique = newData
                    TriggerServerEvent("voltre:boutique:staff:UniqueVeh", SelectedVeh.id, SelectedVeh)
                end
            })
            RageUI.Button('Changer le stock disponible', nil, {}, true, {
                onSelected = function()
                    local newData = voltre.fct.input("Nouveau stock ?")
                    if not newData then return end
                    SelectedVeh.stock = newData
                    TriggerServerEvent("voltre:boutique:staff:UniqueVeh", SelectedVeh.id, SelectedVeh)
                end
            })
            RageUI.Button('Supprimer', nil, {}, true, {
                onSelected = function()
                    local confirm = voltre.fct.confirm("Êtes-vous sur ?")
                    if confirm then
                        TriggerServerEvent("voltre:boutique:staff:UniqueVeh", SelectedVeh.id, nil)
                        RageUI.GoBack()
                        RageUI.GoBack()
                        SelectedVeh = nil
                    end
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Drugs, function()
            RageUI.Button('Creer un circuit', nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Drugs_create)
            RageUI.Button('Gerer les circuits', nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback('voltre:getDrugsItems', function(drugsitemresult)
                        drugsitem = drugsitemresult
                    end)
                end
            }, sub_Server_Drugs_list)
            -- RageUI.Button('Gerer les laboratoires', nil, {}, true, {
            --     onSelected = function()
                    
            --     end
            -- }, sub_Server_Laboratories)
            --[[RageUI.Button('Gérer la vente', nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Drugs_sell)]]
        end)
        RageUI.IsVisible(sub_Server_Drugs_list, function()
            for k,v in pairs(drugsitem) do
                RageUI.Button(('%s (r-%s) (t-%s)'):format(v.label, #v.position['recolte'], #v.position['traitement']), "Circuit séléctioner : "..v.label.." ("..v.name..")\nNombre de récolte(s) : "..#v.position['recolte'].."\nNombre de traitements(s) : "..#v.position['traitement'].."\n", {RightLabel = '>>'}, true, {
                    onSelected = function()
                        nTable.SelectedDrugs = v
                        RageUI.Visible(sub_Server_Drugs_list_edit, true)
                    end
                })
            end
        end)
        
        RageUI.IsVisible(sub_Server_Laboratories_edit, function()
            if json.encode(nTable.SelectedDrugs) ~= '[]' then
                RageUI.Separator(("Informations du laboratoire ~y~%s ~s~(%s)~s~"):format(nTable.SelectedDrugs.name, nTable.SelectedDrugs.type))

                RageUI.Line()

                RageUI.Button('Changer le nom', nil, {}, true, {
                    onSelected = function()
                        ESX.ShowNotification("Soon")
                    end
                })
                RageUI.Button('Changer le type de laboratoire', nil, {}, true, {
                    onSelected = function()
                        ESX.ShowNotification("Soon")
                    end
                })
                RageUI.Button('Changer la position', nil, {}, true, {
                    onSelected = function()
                        ESX.ShowNotification("Soon")
                    end
                })
                RageUI.Button('Supprimer', nil, {Color = {BackgroundColor = {255,0,0,160}}}, true, {
                    onSelected = function()
                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                        if result ~= true then return end
                        TriggerServerEvent('zmain:drugs:labo:delete', nTable.SelectedDrugs.id)
                        RageUI.GoBack()
                        Wait(1000)
                        ESX.ShowNotification("Le laboratoire "..nTable.SelectedDrugs.name.." a bien était supprimer, merci d'attendre le prochain reboot pour que les modifications soient appliquer.")
                        nTable.VoltreLabo.list[nTable.SelectedDrugs.id] = nil
                    end
                })
            end
        end)

        RageUI.IsVisible(sub_Server_Drugs_list_edit, function()
            if json.encode(nTable.SelectedDrugs) ~= '[]' then
                RageUI.Separator(("Informations de la drogue ~y~%s - %s~s~"):format(nTable.SelectedDrugs.name, nTable.SelectedDrugs.label))

                RageUI.Line()

                RageUI.Button('Gérer les positions de recolte', nil, {RightLabel = ('~y~%s~s~'):format(#nTable.SelectedDrugs.position['recolte'])}, true, {
                    onSelected = function()
                        nTable.SelectedDrugsCategorie = 'recolte'
                    end
                }, sub_Server_Drugs_list_edit_pos)
                RageUI.Button('Gérer les positions de traitement', nil, {RightLabel = ('~y~%s~s~'):format(#nTable.SelectedDrugs.position['traitement'])}, true, {
                    onSelected = function()
                        nTable.SelectedDrugsCategorie = 'traitement'
                    end
                }, sub_Server_Drugs_list_edit_pos)
                RageUI.Button('Supprimer ce circuit', nil, {Color = { BackgroundColor = {255, 0, 0, 130} }}, true, {
                    onSelected = function()
                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                        if result ~= true then return end
                        TriggerServerEvent("zmain:drugs:circuit:delete", nTable.SelectedDrugs.name)
                        drugsitem[nTable.SelectedDrugs.name] = nil
                        RageUI.GoBack()
                    end
                })
            end
        end)

        RageUI.IsVisible(sub_Server_Drugs_list_edit_pos, function()
            RageUI.Separator(('Catégorie: ~y~%s~s~'):format(nTable.SelectedDrugsCategorie))
            RageUI.Button('Ajouter une position', nil, {RightLabel = ('~y~%s positions~s~'):format(#nTable.SelectedDrugs.position[nTable.SelectedDrugsCategorie])}, false, {
                onSelected = function()
                    
                end
            })
            RageUI.Line()
            for k,v in pairs(nTable.SelectedDrugs.position[nTable.SelectedDrugsCategorie]) do
                DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                voltre.fct.draw.Text3DBar(v.x, v.y, v.z, (v.x..' '..v.y..' '..v.z.. ' (%s)'):format(nTable.SelectedDrugsCategorie))
                RageUI.Button(('[%s] (%s %s %s)'):format(k, v.x, v.y, v.z), '\n[ENTER] changer la position\n[E] supprimer la positon\n[Y] se téléporter a la position\n', {}, true, {
                    onActive = function()
                        DrawMarker(43, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 0, 0, 255, false, false, 2, false, false, false, false)
                        voltre.fct.draw.Text3DBar(v.x, v.y, v.z, (v.x..' '..v.y..' '..v.z.. ' (%s)'):format(nTable.SelectedDrugsCategorie))

                        if IsControlJustPressed(0, 54) then
                            
                        end
                        if IsControlJustPressed(0, 246) then
                            SetEntityCoords(PlayerPedId(), v.x, v.y, v.z)
                        end
                    end,
                    onSelected = function()
                        local newCoord = GetEntityCoords(PlayerPedId())
                        v.x = newCoord.x
                        v.y = newCoord.y
                        v.z = newCoord.z
                        TriggerServerEvent("zmain:drugs:circuit:update:pos", nTable.SelectedDrugs.name, nTable.SelectedDrugsCategorie, k, {x=newCoord.x,y=newCoord.y,z=newCoord.z})
                    end
                })
            end
        end)

        RageUI.IsVisible(sub_Server_Drugs_create, function()
            RageUI.Separator('Création d\'un circuit de drogue')
            RageUI.Checkbox('Laboratoire', nil, nTable.CreateDrugs.Laboratory.active, {}, {
                onChecked = function()
                    nTable.CreateDrugs.Laboratory.active = true
                end,
                onUnChecked = function()
                    nTable.CreateDrugs.Laboratory.active = false
                end
            })
            if nTable.CreateDrugs.Laboratory.active == false then
                RageUI.Button('Nom de la drogue', nil, {RightLabel = nTable.CreateDrugs.name or '~r~Indéfini~s~'}, true, {
                    onSelected = function()
                        local drugName = voltre.fct.input("Nom de la drogue (name de l'item récolte, pas de majusule ni espace !)")
                
                        if drugName and drugName ~= '' then
                            nTable.CreateDrugs.name = drugName
                        end
                    end
                })                     
                RageUI.Button('Label de la drogue', nil, {RightLabel = nTable.CreateDrugs.label or '~r~Indéfini~s~'}, true, {
                    onSelected = function()
                        local drugLabel = voltre.fct.input("Label de la drogue (item récolte)")
                
                        if drugLabel and drugLabel ~= '' then
                            nTable.CreateDrugs.label = drugLabel
                        end
                    end
                })            
                RageUI.Separator('↓ Récolte ↓~s~')
                RageUI.Button(('Ajouter des positions à la récolte (%s) position'):format(nTable.CreateDrugs.posRecolte and #nTable.CreateDrugs.posRecolte or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                    onActive = function()
                        if IsControlJustPressed(0, 54) then
                            nTable.CreateDrugs.posRecolte[#nTable.CreateDrugs.posRecolte] = nil
                        end

                        if nTable.CreateDrugs.posRecolte then
                            for k,v in pairs(nTable.CreateDrugs.posRecolte) do
                                DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                                voltre.fct.draw.Text3DBar(v.x, v.y, v.z+0.15, ('Récolte'))
                            end
                        end
                    end,
                    onSelected = function()
                        if not nTable.CreateDrugs.posRecolte then
                            nTable.CreateDrugs.posRecolte = {}
                        end

                        nTable.CreateDrugs.posRecolte[#nTable.CreateDrugs.posRecolte+1] = GetEntityCoords(PlayerPedId())
                    end
                })
            RageUI.Separator('↓ Traitement ↓~s~')
            RageUI.Button('Label de la drogue traitée', nil, {RightLabel = nTable.CreateDrugs.label_pooch or '~r~Indéfini~s~'}, true, {
                onSelected = function()
                    local drugLabelPooch = voltre.fct.input("Label de la drogue traitée")
            
                    if drugLabelPooch and drugLabelPooch ~= '' then
                        nTable.CreateDrugs.label_pooch = drugLabelPooch
                    end
                end
            })        
            RageUI.Button(('Ajouter des positions au traitement (%s) position'):format(nTable.CreateDrugs.posTraitement and #nTable.CreateDrugs.posTraitement or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                onActive = function()
                    if IsControlJustPressed(0, 54) then
                        nTable.CreateDrugs.posTraitement[#nTable.CreateDrugs.posTraitement] = nil
                    end

                    if nTable.CreateDrugs.posTraitement then
                        for k,v in pairs(nTable.CreateDrugs.posTraitement) do
                            DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                            voltre.fct.draw.Text3DBar(v.x, v.y, v.z+0.15, ('Traitement'))
                        end
                    end
                end,
                onSelected = function()
                    if not nTable.CreateDrugs.posTraitement then
                        nTable.CreateDrugs.posTraitement = {}
                    end

                    nTable.CreateDrugs.posTraitement[#nTable.CreateDrugs.posTraitement+1] = GetEntityCoords(PlayerPedId())
                end
            })
            else
                RageUI.Separator('↓ Mode laboratoire ↓~s~')
                for k,v in pairs(nTable.CreateDrugs.Laboratory.list) do
                    RageUI.Checkbox(v.label, v.description, nTable.CreateDrugs.Laboratory.list[k].active, {}, {
                        onChecked = function()

                            for k,v in pairs(nTable.CreateDrugs.Laboratory.list) do
                                if v.active == true then
                                    nTable.CreateDrugs.Laboratory.list[k].active = false

                                    nTable.CreateDrugs.Laboratory.pos = nil
                                end
                            end

                            nTable.CreateDrugs.Laboratory.list[k].active = true
                        end,
                        onUnChecked = function()
                            nTable.CreateDrugs.Laboratory.list[k].active = false

                            nTable.CreateDrugs.Laboratory.activeLaboratory = false

                            nTable.CreateDrugs.Laboratory.pos = nil
                        end
                    })
                end

                for k,v in pairs(nTable.CreateDrugs.Laboratory.list) do
                    if v.active == true then
                        nTable.CreateDrugs.Laboratory.activeLaboratory = true
                        nTable.CreateDrugs.Laboratory.activeLaboratoryName = v.name
                    end
                end

                if nTable.CreateDrugs.Laboratory.activeLaboratory then
                    RageUI.Separator('~y~↓ Informations et Paramètres du laboratoire ↓~s~')
                    RageUI.Separator(('%s'):format(nTable.CreateDrugs.Laboratory.list[nTable.CreateDrugs.Laboratory.activeLaboratoryName].label))
                    RageUI.Button('Nom du laboratoire', nil, {RightLabel = not nTable.CreateDrugs.Laboratory.name and '~r~Indéfini~s~' or nTable.CreateDrugs.Laboratory.name}, true, {
                        onSelected = function()
                            local labName = voltre.fct.input("Nom du laboratoire")
                    
                            if labName and labName ~= '' then
                                nTable.CreateDrugs.Laboratory.name = labName
                            end
                        end
                    })                
                    RageUI.Button('Position du laboratoire', nTable.CreateDrugs.Laboratory.pos or '', {RightLabel = not nTable.CreateDrugs.Laboratory.pos and '~r~Indéfini~s~' or '~g~Défini~s~'}, true, {
                        onActive = function()
                            if nTable.CreateDrugs.Laboratory.pos then
                                v = nTable.CreateDrugs.Laboratory.pos
                                DrawMarker(1, v.x, v.y, v.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                                voltre.fct.draw.Text3DBar(v.x, v.y, v.z, (v.x..' '..v.y..' '..v.z.. ' (Position du laboratoire)'))
                            end
                        end,
                        onSelected = function()
                            nTable.CreateDrugs.Laboratory.pos = GetEntityCoords(PlayerPedId())
                        end
                    })
                end
            end
            RageUI.Line()
            RageUI.Button('Confirmer', nil, {Color = {BackgroundColor = {0,255,0,150}}}, true, {
                onSelected = function()

                    local function nop()
                        ESX.ShowNotification("Un champ est invalide !")
                    end

                    if not nTable.CreateDrugs.Laboratory.active then
                        if json.encode(nTable.CreateDrugs) == '[]' then return nop() end
                        if not nTable.CreateDrugs.posTraitement then return nop() end
                        if not nTable.CreateDrugs.posRecolte then return nop() end

                        if #nTable.CreateDrugs.posTraitement < 1 then return nop() end
                        if #nTable.CreateDrugs.posRecolte < 1 then return nop() end

                        if nTable.CreateDrugs.name == nil or nTable.CreateDrugs.label == nil then return nop() end 

                        nTable.CreateDrugs.recolte_marker = true
                        nTable.CreateDrugs.recolte_animtype = "anim"
                        nTable.CreateDrugs.recolte_anim = "machinic_loop_mechandplayer"
                        nTable.CreateDrugs.recolte_animtime = 2000
                        nTable.CreateDrugs.recolte_animdict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@"

                        nTable.CreateDrugs.traitement_marker = true
                        nTable.CreateDrugs.traitement_animtype = "scenario"
                        nTable.CreateDrugs.traitement_anim = nil
                        nTable.CreateDrugs.traitement_animtime = 5000
                        nTable.CreateDrugs.traitement_animdict = "PROP_HUMAN_BUM_BIN"

                        if nTable.CreateDrugs.recolte_animtype == nil or nTable.CreateDrugs.recolte_animdict == nil then return nop() end

                        if nTable.CreateDrugs.traitement_animtype == nil or nTable.CreateDrugs.traitement_animdict == nil then return nop() end

                        nTable.CreateDrugs.name_pooch = nTable.CreateDrugs.name.."traitement"

                        if nTable.CreateDrugs.name_pooch == nil or nTable.CreateDrugs.label_pooch == nil then return nop() end

                        if nTable.CreateDrugs.recolte_animtime == nil then return nop() end
                        if nTable.CreateDrugs.traitement_animtime == nil then return nop() end 

                        if Config.Drugs.Drugs[nTable.CreateDrugs.name] then return ESX.ShowNotification('Cette drogue existe déjà') end

                        TriggerServerEvent('zmain:drugs:create', nTable.CreateDrugs)
                        ESX.ShowNotification("Circuit créer avec succés")
                        RageUI.GoBack()
                    else
                        if not nTable.CreateDrugs.Laboratory.activeLaboratory then return nop() end
                        if nTable.CreateDrugs.Laboratory.name == nil then return nop() end
                        if nTable.CreateDrugs.Laboratory.pos == nil then return nop() end

                        if nTable.CreateDrugs.Laboratory.list[nTable.CreateDrugs.name] then return ESX.ShowNotification('Cette drogue existe déjà') end

                        TriggerServerEvent('zmain:admin:labo:create', nTable.CreateDrugs.Laboratory)
                        ESX.ShowNotification("Laboratoire créer avec succés")
                        RageUI.GoBack()
                    end
                end
            })
        end)
        -- RageUI.IsVisible(subMenuMarkersGestion, function()
        --     RageUI.Button("Créer un marker", nil, {}, true, {
        --         onSelected = function()
                    
        --         end
        --     }, createmarker)
        --     RageUI.Line()
        --     for k, v in pairs(MarkersListe) do
        --         RageUI.Button(v.label, nil, {}, true, {
        --             onSelected = function()
        --                 teleportmarkers = v.position
        --                 savename = v.name
        --             end
        --         }, subMenuMarkersModif)
        --     end
        -- end)
        -- RageUI.IsVisible(subMenuMarkersModif, function()
        --     RageUI.Button("Se téléporter au markers", nil, {}, true, {
        --         onSelected = function()
        --             SetEntityCoords(PlayerPedId(), teleportmarkers)
        --         end
        --     })
        --     RageUI.Button("Supprimer le markers", nil, {}, true, {
        --         onSelected = function()
        --             TriggerServerEvent("voltre:deleteMarkers", savename)
        --             RageUI.GoBack()
        --         end
        --     })
        -- end)
        -- RageUI.IsVisible(createmarker, function()
        --     RageUI.Button("Nom", nTable.markername, {RightLabel = nTable.markername}, true, {
        --         onSelected = function()
        --             nTable.markername = voltre.fct.input("Nom du markers")
        --         end
        --     })
        --     RageUI.Button("Nom (sans espace)", nTable.markernamenoespace, {RightLabel = nTable.markernamenoespace}, true, {
        --         onSelected = function()
        --             nTable.markernamenoespace = voltre.fct.input("Nom du markers")
        --         end
        --     })
        --     RageUI.Button("Position", nTable.markersvector3, {RightLabel = ""}, true, {
        --         onSelected = function()
        --             nTable.markersvector3 = GetEntityCoords(PlayerPedId())
        --         end
        --     })
        --     RageUI.Button("Action", "⚠️  Obligatoire", {}, true, {
        --         onSelected = function()
        --         end,
        --         onActive = function()
        --             if nTable.hasSelected then
        --                 RageUI.Info("Action choisis ~g~Oui~s~", {"~s~Nom de l'action", "~s~Nombre d'arguments"}, {ESX.Config("serverColor")..nTable.actionSelectedLabel,ESX.Config("serverColor")..#nTable.actionSelected, ESX.Config("serverColor")..""})
        --             else
        --                 RageUI.Info("Action choisis ~r~Non~s~", {"~s~Nom de l'action", "~s~Nombre d'arguments"}, {ESX.Config("serverColor").."Aucune",ESX.Config("serverColor").."0"})
        --             end
        --         end
        --     }, actionmarkers)
        --     RageUI.Button("Job", nil, {RightLabel = nTable.markerJob}, true, {
        --         onSelected = function()
        --             ESX.TriggerServerCallback('AdminMenu:getAllJobs', function(allJobs)
        --                 nTable.allJobs = allJobs
        --             end)
        --         end
        --     }, markersjoblist)
        --     if not nTable.markersBlips then
        --         RageUI.Checkbox("Blips", nil, nTable.markersBlips, {}, {
        --             onChecked = function()
        --                 nTable.markersBlips = true
        --             end,
        --             onUnChecked = function()
        --                 nTable.markersBlips = false
        --             end
        --         })
        --     end
        --     if nTable.markersBlips then
        --         RageUI.Line()
        --         RageUI.Checkbox("Blips", nil, nTable.markersBlips, {}, {
        --             onChecked = function()
        --                 nTable.markersBlips = true
        --             end,
        --             onUnChecked = function()
        --                 nTable.markersBlips = false
        --             end
        --         })
        --         RageUI.Button("Nom du blip", "https://docs.fivem.net/docs/game-references/blips/", {RightLabel = nTable.markersBlipsName}, true, {
        --             onSelected = function()
        --                 nTable.markersBlipsName = voltre.fct.input("Nom du blip")
        --             end
        --         })
        --         RageUI.Button("Sprit du blip", "https://docs.fivem.net/docs/game-references/blips/", {RightLabel = nTable.markersBlipsSprit }, true, {
        --             onSelected = function()
        --                 nTable.markersBlipsSprit = voltre.fct.input("Sprit du blip (id)")
                        
        --             end
        --         })
        --         RageUI.Button("Couleur du blips", "https://docs.fivem.net/docs/game-references/blips/", {RightLabel = nTable.markersBlipsCouleur}, true, {
        --             onSelected = function()
        --                 nTable.markersBlipsCouleur = voltre.fct.input("Couleur du blip (id)")
        --             end
        --         })
        --         RageUI.Line()
        --     end
        --     RageUI.Button("Confirmer", "⚠️  Cette action est irréversible", {}, true, {
        --         onSelected = function()
        --             if nTable.hasSelected then
        --                 for k, v in pairs(Config.Admin.ActionList) do
        --                     if v.name == nTable.SelectedAction then
        --                         local args1 = nil
        --                         local args2 = nil
        --                         local args3 = nil
        --                         local args4 = nil
        --                         local args5 = nil
        --                         local FinalSelectedArg = nil
        --                         if v.Arguments ~= nil then
        --                             FinalSelectedArg = v.Arguments 
        --                         else
        --                             FinalSelectedArg = {}
        --                         end
        --                         for k, v in pairs(FinalSelectedArg) do
        --                             if v.type == "vector" or v.type == "text" then
        --                                 if v.pos == "args1" then
        --                                     args1 = v.value
        --                                 elseif v.pos == "args2" then
        --                                     args2 = v.value
        --                                 elseif v.pos == "args3" then
        --                                     args3 = v.value
        --                                 elseif v.pos == "args4" then
        --                                     args4 = v.value
        --                                 elseif v.pos == "args5" then
        --                                     args5 = v.value
        --                                 end
        --                             end
        --                         end

        --                         if nTable.markersBlips then
        --                             TriggerServerEvent("voltre:createMarkers", nTable.markernamenoespace, nTable.markername, nTable.markersvector3, nTable.markerJob, nTable.SelectedAction, args1, args2, args3, args4, args5, nTable.markersBlips, nTable.markersBlipsName, nTable.markersBlipsSprit, nTable.markersBlipsCouleur)
        --                         else
        --                             TriggerServerEvent("voltre:createMarkers", nTable.markernamenoespace, nTable.markername, nTable.markersvector3, nTable.markerJob, nTable.SelectedAction, args1, args2, args3, args4, args5) 
        --                         end
        --                     end
        --                 end
        --                 RageUI.GoBack()
        --             else
        --                 ESX.ShowNotification("Vous n'avez sélectionner d'action")
        --             end
        --         end
        --     })
        -- end)
        -- RageUI.IsVisible(markersjoblist, function()
        --     RageUI.Button("~s~Rechercher un metier", nil, {RightLabel = ""}, true, {
        --         onSelected = function()
        --             jobsearch = voltre.fct.input("Nom du metier")
        --             if jobsearch ~= nil then
        --                 jobsearch = string.lower(jobsearch)
        --             end
        --         end
        --     })
        --     if jobsearch ~= nil then
        --         RageUI.Button("~s~Annuler la recherche", nil, {RightLabel = ""}, true, {
        --             onSelected = function()
        --                 jobsearch = nil
        --             end
        --         })
        --     end
        --     RageUI.Line()
        --     RageUI.Button("~s~Aucun", nil, {RightLabel = ""}, true, {
        --         onSelected = function()
        --             nTable.markerJob = nil
        --         end
        --     })
        --     if jobsearch ~= nil then
        --         for k, v in pairs(nTable.allJobs) do
        --             if string.find(string.lower(v.LabelSociety), jobsearch) then
        --                 RageUI.Button(v.LabelSociety, nil, {RightLabel = ""}, true, {
        --                     onSelected = function()
        --                         nTable.markerJob = v.NameSociety
        --                     end
        --                 })
        --             end
        --         end
        --     else
        --         for k, v in pairs(nTable.allJobs) do
        --             RageUI.Button(v.LabelSociety, nil, {RightLabel = ""}, true, {
        --                 onSelected = function()
        --                     nTable.markerJob = v.NameSociety
        --                 end
        --             })
        --         end
        --     end
        -- end)
        -- RageUI.IsVisible(actionmarkers, function()
        --     for k, v in pairs(Config.Admin.ActionList) do
        --         if v.selected then
        --             RageUI.Button(v.label, nil, {RightLabel = "✅"}, true, {
        --                 onSelected = function()
        --                     if v.Arguments == nil then
        --                         local oui = voltre.fct.input("Oui sur vous voulez annuler votre choix")
        --                         if oui == "Oui" or oui == "oui" then
        --                             nTable.hasSelected = false
        --                             nTable.SelectedAction = ""
        --                             for k, v in pairs(Config.Admin.ActionList) do
        --                                 if v.selected then
        --                                     v.selected = false
        --                                 end
        --                             end
        --                         end
        --                     else
        --                         nTable.actionSelected = v.Arguments
        --                         RageUI.Visible(actionmarkers, false)
        --                         RageUI.Visible(actionmarkers2, true)
        --                     end
        --                     nTable.actionSelectedLabel = v.label
        --                     nTable.actionSelectedSelect = v.selected
        --                 end
        --             })
        --         else
        --             if v.Arguments == nil then
        --                 RageUI.Button(v.label, "Cette action n'a aucun arguments", {}, true, {
        --                     onSelected = function()
        --                         if nTable.hasSelected then
                                    
        --                         else
        --                             nTable.actionSelectedLabel = v.label
        --                             nTable.hasSelected = true
        --                             nTable.SelectedAction = v.name
        --                             v.selected = true
        --                         end
        --                         if v.Arguments == nil then
        --                         else
        --                             nTable.actionSelected = v.Arguments
        --                             RageUI.Visible(actionmarkers, false)
        --                             RageUI.Visible(actionmarkers2, true)
        --                         end
        --                         nTable.actionSelectedSelect = v.selected
        --                     end
        --                 })
        --             else
        --                 RageUI.Button(v.label, nil, {}, true, {
        --                     onSelected = function()
        --                         if nTable.hasSelected then
                                    
        --                         else
        --                             nTable.actionSelectedLabel = v.label
        --                             nTable.hasSelected = true
        --                             nTable.SelectedAction = v.name
        --                             v.selected = true
        --                         end
        --                         if v.Arguments == nil then
        --                         else
        --                             nTable.actionSelected = v.Arguments
        --                             RageUI.Visible(actionmarkers, false)
        --                             RageUI.Visible(actionmarkers2, true)
        --                         end
        --                         nTable.actionSelectedSelect = v.selected
        --                     end
        --                 })
        --             end
        --         end
        --     end
        -- end)
        -- RageUI.IsVisible(actionmarkers2, function()
        --     if nTable.actionSelectedSelect then
        --         RageUI.Button("Annuler votre choix", nil, {}, true, {
        --             onSelected = function()
        --                 nTable.hasSelected = false
        --                 nTable.SelectedAction = ""
        --                 for k, v in pairs(Config.Admin.ActionList) do
        --                     if v.selected then
        --                         v.selected = false
        --                     end
        --                 end
        --                 RageUI.GoBack()
        --             end
        --         })
        --         RageUI.Line()
        --     end
        --     for k, v in pairs(nTable.actionSelected) do
        --         RageUI.Button(v.name, nil, {}, true, {
        --             onSelected = function()
        --                 if v.type == "vector" then
        --                     v.value = GetEntityCoords(PlayerPedId())
        --                     v.value = json.encode(v.value)
        --                     ESX.ShowNotification("Postition définit")
        --                 else
        --                     v.value = voltre.fct.input("Entrez la valeur de cette variable")
        --                     ESX.ShowNotification("Valeur définit")
        --                 end
        --             end
        --         })
        --     end
        -- end)

        RageUI.IsVisible(sub_Server_Factions, function()
            RageUI.Button('Ajoutez un nouveau Groupe Illégal', nil, {}, true, {
                onSelected = function()
                    PosZoneGang = {}
                    RageUI.Visible(sub_Server_Factions_Create, true)
            end})
            RageUI.Button('Modifier/Supprimer un Groupe Illégal', nil, {}, true, {
                onSelected = function()
                    if #GangsList == 0 then
                        TriggerServerEvent('voltre:initGangs')
                    end
            end}, sub_Server_Factions_List)
        end)

        RageUI.IsVisible(sub_Server_Factions_Create, function()
            RageUI.Button('Nom du SetJob', "Aucune majuscule ni espace !", {RightLabel = namegang}, true, {
                onSelected = function()
                    local setJobName = voltre.fct.input("Quel nom veux-tu mettre ?")
            
                    if setJobName and setJobName ~= '' then
                        namegang = setJobName
                    end
                end
            })
            RageUI.Button('Nom Affiché', nil, {RightLabel = labelgang}, true, {
                onSelected = function()
                    local labelName = voltre.fct.input("Quel nom veux-tu mettre ?")
            
                    if labelName and labelName ~= '' then
                        labelgang = labelName
                    end
                end
            })            
            RageUI.Button('Coffre', posCoffre or 'Aucune', {}, true, {
                onSelected = function()
                    posCoffre = GetEntityCoords(PlayerPedId())
            end})

            RageUI.Button('Position Fabrication', posFabCreation or 'Aucune', {}, true, {
                onSelected = function()
                    posFabCreation = GetEntityCoords(PlayerPedId())
            end}) 
            
            
            RageUI.Button("Ajouter un point de zone", nil, {}, true, {
                onSelected = function()
                    if namegang == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom de la zone")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(PosZoneGang, vector2(pos.x, pos.y))

                    if tempZoneGang == nil then
                        tempZoneGang = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("territories_%s"):format(namegang),
                            debugGrid = true
                        })
                    else
                        tempZoneGang.points[#tempZoneGang.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #PosZoneGang > 0 then
                RageUI.Button("Retirer le dernier point de la zone", nil, {}, true, {
                    onSelected = function()
                        PosZoneGang[#PosZoneGang] = nil

                        if tempZoneGang ~= nil then
                            tempZoneGang.points[#tempZoneGang.points] = nil
                        end

                        if #PosZoneGang == 0 then
                            if tempZoneGang ~= nil then
                                tempZoneGang:destroy()
                                tempZoneGang = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de zone", nil, {}, true, {
                    onSelected = function()
                        if tempZoneGang ~= nil then
                            tempZoneGang:destroy()
                            tempZoneGang = nil
                        end

                        PosZoneGang = {}
                    end
                })
            end
            RageUI.List("Type", nTable.TypeGangBuilder, nTable.IndexTypeGangBuilder, nil, {}, true, {
                onListChange = function(Index)
                    nTable.IndexTypeGangBuilder = Index;
                end
            })
            if nTable.TypeGangBuilder[nTable.IndexTypeGangBuilder] ~= nil then
                local Starterpacklabel = ""
                local TheStarter = Config.StarterPack["Illégal"] and Config.StarterPack["Illégal"][nTable.TypeGangBuilder[nTable.IndexTypeGangBuilder]]
                if TheStarter then
                    for i = 1, #TheStarter do
                        v = TheStarter[i]

                        Starterpacklabel = Starterpacklabel.."\n"..v.quantity.."x "..v.name.." ("..v.type..")"
                    end

                    RageUI.Checkbox("Starter Pack", "Starter Pack : "..nTable.TypeGangBuilder[nTable.IndexTypeGangBuilder].."\n"..Starterpacklabel, StarterPack, {}, {
                        onSelected = function(Index)
                            StarterPack = Index
                        end
                    })
                end
            end
            RageUI.Checkbox("Kit Arme", nil, KitArme, {}, {
                onSelected = function(Index)
                    KitArme = Index
                end
            })
            RageUI.Checkbox("Craft Arme", nil, KitArmeFab, {}, {
                onSelected = function(Index)
                    KitArmeFab = Index
                end
            })
            RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = {255,244,79, 120} } }, true, {
                onSelected = function()
                    TriggerServerEvent('voltre:createGang', namegang, labelgang, posCoffre, KitArme, KitArmeFab, PosZoneGang, StarterPack, nTable.TypeGangBuilder[nTable.IndexTypeGangBuilder], posFabCreation)
                    RageUI.GoBack() 
                    if tempZoneGang ~= nil then
                        tempZoneGang:destroy()
                    end
                    KitArme = false
                    KitArmeFab = false
                    Point = 0
                    namegang = 'Aucun'
                    labelgang = 'Aucun'
                    StarterPack = false
                    posFabCreation = 'Aucune'
                    posCoffre = 'Aucune'
            end})
        end)

        RageUI.IsVisible(sub_Server_Factions_List, function()
            RageUI.Button('Rechercher', nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Nom du groupe a rechercher")
                    if not input then return end
                    RechercheGangList = string.lower(input)
                end
            })
            RageUI.Button('Arreter votre recherche', nil, {}, true, {
                onSelected = function()
                    RechercheGangList = nil
                end
            })
            RageUI.Line()
            for k,v in pairs(GangsList) do
                if RechercheGangList ~= nil then
                    if string.find(string.lower(v.name), RechercheGangList) or string.find(string.lower(v.label), RechercheGangList) then
                        RageUI.Button(v.label.." ("..v.name..")", nil, {}, true, {
                            onSelected = function()
                                if TempZoneCreateForEditGang ~= nil then
                                    TempZoneCreateForEditGang:destroy()
                                    if #v.zone > 0 then
                                        TempZoneCreateForEditGang = PolyZone:Create(v.zone, {
                                            name = ("gangtemp_%s"):format(v.name),
                                            debugGrid = true
                                        })
                                    end
                                else
                                    if #v.zone > 0 then
                                        TempZoneCreateForEditGang = PolyZone:Create(v.zone, {
                                            name = ("gangtemp_%s"):format(v.name),
                                            debugGrid = true
                                        })
                                    end
                                end
                                SelectedGang = v
                                NewCoffrePosition = vector3(math.floor(SelectedGang.posCoffre.x), math.floor(SelectedGang.posCoffre.y), math.floor(SelectedGang.posCoffre.z))
                                if SelectedGang.posFabrication then
                                    NewFabricationPosition = vector3(math.floor(SelectedGang.posFabrication.x), math.floor(SelectedGang.posFabrication.y), math.floor(SelectedGang.posFabrication.z))
                                end
                                PositionChanged = false 
                                NbrPointGang = v.Point
                                NbrPointGangSave = v.Point
                                KitArmeGang = false
                                KitArmeFabGang = false
                                PositionChangedCoffre = false
                                FinishKitArmeValue = false
                                if SelectedGang.FabArme == 1 then
                                    KitArmeFabGang = true
                                else
                                    KitArmeFabGang = false
                                end
                                if SelectedGang.KitArme == 1 then
                                    KitArmeGang = true
                                else
                                    KitArmeGang = false
                                end
                        end}, sub_Server_Factions_List_Select)
                    end
                else
                    RageUI.Button(v.label.." ("..v.name..")", nil, {}, true, {
                        onSelected = function()
                            if TempZoneCreateForEditGang ~= nil then
                                TempZoneCreateForEditGang:destroy()
                                if #v.zone > 0 then
                                    TempZoneCreateForEditGang = PolyZone:Create(v.zone, {
                                        name = ("gangtemp_%s"):format(v.name),
                                        debugGrid = true
                                    })
                                end
                            else
                                if #v.zone > 0 then
                                    TempZoneCreateForEditGang = PolyZone:Create(v.zone, {
                                        name = ("gangtemp_%s"):format(v.name),
                                        debugGrid = true
                                    })
                                end
                            end
                            SelectedGang = v
                            NewCoffrePosition = vector3(math.floor(SelectedGang.posCoffre.x), math.floor(SelectedGang.posCoffre.y), math.floor(SelectedGang.posCoffre.z))
                            if SelectedGang.posFabrication then
                                NewFabricationPosition = vector3(math.floor(SelectedGang.posFabrication.x), math.floor(SelectedGang.posFabrication.y), math.floor(SelectedGang.posFabrication.z))
                            end
                            PositionChanged = false
                            NbrPointGang = v.Point
                            NbrPointGangSave = v.Point
                            KitArmeGang = false
                            KitArmeFabGang = false
                            PositionChangedCoffre = false
                            FinishKitArmeValue = false
                            if SelectedGang.FabArme == 1 then
                                KitArmeFabGang = true
                            else
                                KitArmeFabGang = false
                            end
                            if SelectedGang.KitArme == 1 then
                                KitArmeGang = true
                            else
                                KitArmeGang = false
                            end
                    end}, sub_Server_Factions_List_Select)
                end
            end
        end)

        RageUI.IsVisible(sub_Server_Factions_List_Select, function()
            if SelectedGang.name ~= nil then
                RageUI.Separator("Nom du groupe illégal : "..SelectedGang.label)
                RageUI.Separator("setjob2 : "..SelectedGang.name)
                RageUI.Line()
                RageUI.Button('Liste des membres', nil, {Voltre = {id = "staff-plylistgang", LoadingOnSelect = 300, description = "Chargement de la liste des membres."}}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback("Voltre:GetMemberOfGangs", function(result) 
                            SelectedGang.PlyList = result
                        end, "staff", SelectedGang.name)
                    end
                }, sub_Server_Factions_List_Select_Members)
                if (StaffHasPerm("WIPE")) then
                    RageUI.Button('Wipe tous les membres du groupe', nil, {}, true, {
                        onSelected = function()
                            local result = voltre.fct.confirm('Voulez-vous wipe les membres du groupe')
                            if result ~= true then return end
                            TriggerServerEvent("Voltre:wipeallGangMember", SelectedGang.name)
                        end
                    })
                end
                RageUI.Button('~r~Supprimer le groupe illégal~s~', nil, {}, true, {
                    onSelected = function()
                        local result = voltre.fct.confirm('Voulez-vous supprimer ce groupe')
                        if result ~= true then return end
                        TriggerServerEvent('voltre:DeleteGangs', SelectedGang.name)
                        RageUI.GoBack()
                        if TempZoneCreateForEditGang ~= nil then
                            TempZoneCreateForEditGang:destroy()
                        end
                    end
                })
                RageUI.Button('Se téléporter au coffre', nil, {}, true, {
                    onSelected = function()
                        SetEntityCoords(PlayerPedId(), vector3(math.floor(SelectedGang.posCoffre.x), math.floor(SelectedGang.posCoffre.y), math.floor(SelectedGang.posCoffre.z)))
                    end
                })
                RageUI.Line()
                RageUI.Button('Définir la position du coffre', NewCoffrePosition, {}, true, {
                    onSelected = function()
                        NewCoffrePosition = GetEntityCoords(PlayerPedId())
                        SelectedGang.posCoffre.x = NewCoffrePosition.x
                        SelectedGang.posCoffre.y = NewCoffrePosition.y
                        SelectedGang.posCoffre.z = NewCoffrePosition.z
                        PositionChangedCoffre = true
                        TriggerServerEvent('voltre:UpdateGangs', {name = SelectedGang.name, CoffrePos = NewCoffrePosition, FabPos = NewFabricationPosition, KitArme = KitArmeGang, FabArme = KitArmeFabGang, NBRPoint = NbrPointGang})
                    end
                })
                RageUI.Button('Définir la position Fabrication', NewCoffrePosition, {}, true, {
                    onSelected = function()
                        NewFabricationPosition = GetEntityCoords(PlayerPedId())
                        SelectedGang.posCoffre.x = NewFabricationPosition.x
                        SelectedGang.posCoffre.y = NewFabricationPosition.y
                        SelectedGang.posCoffre.z = NewFabricationPosition.z
                        PositionChangedCoffre = true
                        TriggerServerEvent('voltre:UpdateGangs', {name = SelectedGang.name, CoffrePos = NewCoffrePosition, FabPos = NewFabricationPosition, KitArme = KitArmeGang, FabArme = KitArmeFabGang, NBRPoint = NbrPointGang})
                    end
                })
                RageUI.Checkbox("Kit d'arme", "Cette option permet au groupe illégal d'acheter des objets et des armes via le coffre", KitArmeGang, {}, {
                    onSelected = function(Index)
                        KitArmeGang = Index
                        TriggerServerEvent('voltre:UpdateGangs', {name = SelectedGang.name, CoffrePos = NewCoffrePosition, KitArme = KitArmeGang, FabArme = KitArmeFabGang, NBRPoint = NbrPointGang})
                    end
                })
                RageUI.Checkbox("Fabrications Arme", "Cette option permet au groupe illégal de fabriquer des objets et des armes via le coffre", KitArmeFabGang, {}, {
                    onSelected = function(Index)
                        KitArmeFabGang = Index
                        TriggerServerEvent('voltre:UpdateGangs', {name = SelectedGang.name, CoffrePos = NewCoffrePosition, KitArme = KitArmeGang, FabArme = KitArmeFabGang, NBRPoint = NbrPointGang})
                    end
                })
                RageUI.Button('Ouvrir le coffre du groupe illégal', nil, {}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ESX.TriggerServerCallback('voltre:getCoffre', function(data, id)
                            if data then
                                local inventory = data
                                inventory.weight = 0
                                inventory.id = id
                                inventory.maxWeight = 1000
                                inventory.type = "SOCIETY"
                                TriggerEvent("inventory:openTarget",inventory)
                            end
                        end, SelectedGang.name, "SOCIETY", 1000)
                    end
                })
                RageUI.Button('Garage du groupe illégal', nil, {}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback("voltre:staff:getsocietyVeh", function(result1)
                            SelectedGang.Garage = result1
                        end, SelectedGang.name)
                    end
                }, sub_Server_Factions_List_Select_Garage)
                RageUI.Button('Setjob du groupe illégal', nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand("setjob2 "..myidunique.." "..SelectedGang.name.." 0")
                    end
                })
                RageUI.Line()
                RageUI.Button('~y~Tablette / XP / Missions~s~', "Gérer le niveau, l'XP, les missions et les stats du groupe", {Voltre = {id = "staff-gangtablet", LoadingOnSelect = 300, description = "Chargement des données tablette."}}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('voltre:staff:getGangTabletData', function(result)
                            staffGangTabletData = result
                        end, SelectedGang.name)
                    end
                }, sub_Server_Factions_List_Select_Tablet)
                --[[RageUI.Button('Confirmer', nil, { Color = { BackgroundColor = {255,244,79, 120} } }, true, {
                    onSelected = function()
                        if not PositionChangedCoffre then
                            NewCoffrePosition = SelectedGang.posCoffre
                        end
                        TriggerServerEvent('voltre:UpdateGangs', {name = SelectedGang.name, CoffrePos = NewCoffrePosition, KitArme = KitArmeGang, FabArme = KitArmeFabGang, NBRPoint = NbrPointGang})
                        --TriggerServerEvent("voltre:UpdateGangsPoint", {name=SelectedGang.name,NBRPoint = NbrPointGang})
                        if NbrPointGangSave == NbrPointGang then
                        else
                            GangsList[ESX.PlayerData.job2.name].Point = NbrPointGang
                            TriggerServerEvent("Voltre:ChangePointGangs", SelectedGang, NbrPointGang)
                        end
                        RageUI.GoBack()
                    end
                })]]
            end
        end)
        
        RageUI.IsVisible(sub_Server_Factions_List_Select_Members, function()
            RageUI.Button('Rechercher', nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Nom Prenom/Pseudo/Id unique/Identifier a rechercher")
                    if not input then return end
                    RechercheGangMembreList = string.lower(input)
                end
            })
            RageUI.Button('Arreter votre recherche', nil, {}, true, {
                onSelected = function()
                    RechercheGangMembreList = nil
                end
            })
            RageUI.Line()
            for k,v in pairs(SelectedGang.PlyList) do
                if RechercheGangMembreList ~= nil then
                    if string.find(string.lower(v.name), RechercheGangMembreList) or string.find(v.idunique, RechercheGangMembreList) or string.find(string.lower(v.identifier), RechercheGangMembreList) or string.find(string.lower(v.lastname), RechercheGangMembreList) or string.find(string.lower(v.firstname), RechercheGangMembreList) then
                        RageUI.Button(v.firstname.." "..v.lastname.." ("..v.name..", U"..v.idunique..")", "Id unique : "..v.idunique.."\n"..v.identifier, {}, true, {
                            onSelected = function()
                                
                            end
                        })
                    end
                else
                    RageUI.Button(v.firstname.." "..v.lastname.." ("..v.name..", U"..v.idunique..")", "Id unique : "..v.idunique.."\n"..v.identifier, {}, true, {
                        onSelected = function()
                            
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(sub_Server_Factions_List_Select_Garage, function()
            if SelectedGang.Garage == nil then
                return RageUI.Separator("Chargement du garage")
            end
            RageUI.Button("Attribuer un véhicule", nil, {}, true, {
                onSelected = function()
                    local model = voltre.fct.input("Model du véhicule ?")
                    local type = voltre.fct.input("Type du véhicule ? (car, boat, aircraft)")
                    if model == nil or type == nil then return end
                    TriggerServerEvent("Kayce:AddVehToClient", SelectedGang.name, model, nil, type, false, true, true)  
                    Wait(1000)
                    ESX.TriggerServerCallback("voltre:staff:getsocietyVeh", function(result1)
                        SelectedGang.Garage = result1
                    end, SelectedGang.name)       
                end
            })
            if RechercheVoltrePlayerGarage == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Plaque/Model/Nom du véhicule")
                        if not input then return end
                        RechercheVoltrePlayerGarage = string.lower(input)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        RechercheVoltrePlayerGarage = nil
                    end
                })
            end
            RageUI.Line()
            for k,x in pairs(SelectedGang.Garage) do
                if RechercheVoltrePlayerGarage ~= nil then
                    if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                        local rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                        if x.state == true then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Oui"
                        end
                        if x.state == nil or x.state == false then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                        end
                        RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Appuyez sur [ENTRER] pour supprimer le véhicule\n\nPlaque : "..x.plate.."\nFourriere : "..boutiquelabel, rightBadgeBoutique, true, {
                            onSelected = function()
                                TriggerServerEvent("vAdminMenu:deletegaragevh", x.vehicle.model, x.plate)
                                Wait(1000)
                                ESX.TriggerServerCallback("voltre:staff:getsocietyVeh", function(result1)
                                    SelectedGang.Garage = result1
                                end, SelectedGang.name)   
                            end
                        })
                    end
                else
                    local rightBadgeBoutique = {}
                    boutiquelabel = "Non"
                    if x.state == true then
                        rightBadgeBoutique = {}
                        boutiquelabel = "Oui"
                    end
                    if x.state == nil or x.boutique == false then
                        rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                    end
                    RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Appuyez sur [ENTRER] pour supprimer le véhicule\n\nPlaque : "..x.plate.."\nFourriere : "..boutiquelabel, rightBadgeBoutique, true, {
                        onSelected = function()
                            TriggerServerEvent("vAdminMenu:deletegaragevh", x.vehicle.model, x.plate)
                            Wait(1000)
                            ESX.TriggerServerCallback("voltre:staff:getsocietyVeh", function(result1)
                                SelectedGang.Garage = result1
                            end, SelectedGang.name)   
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(sub_Server_Factions_List_Select_Tablet, function()
            if staffGangTabletData == nil then
                return RageUI.Separator("Chargement des données...")
            end
            RageUI.Separator("Groupe : "..staffGangTabletData.label)
            RageUI.Separator("Niveau : "..staffGangTabletData.level.." / "..staffGangTabletData.maxLevel)
            RageUI.Separator("XP : "..staffGangTabletData.xp.." / "..staffGangTabletData.requiredXP)
            RageUI.Separator("Territoires gagnés : "..staffGangTabletData.totalTerritoriesWon)
            RageUI.Line()
            RageUI.Button("Définir le niveau", "Changer le niveau du groupe", {RightLabel = "Niv. "..staffGangTabletData.level}, true, {
                onSelected = function()
                    local input = tonumber(voltre.fct.input("Nouveau niveau (1-"..staffGangTabletData.maxLevel..")"))
                    if input == nil then return end
                    TriggerServerEvent('voltre:staff:setGangLevel', SelectedGang.name, input)
                    Wait(500)
                    ESX.TriggerServerCallback('voltre:staff:getGangTabletData', function(result)
                        staffGangTabletData = result
                    end, SelectedGang.name)
                end
            })
            RageUI.Button("Ajouter de l'XP", "Ajouter de l'expérience au groupe", {}, true, {
                onSelected = function()
                    local input = tonumber(voltre.fct.input("Quantité d'XP à ajouter"))
                    if input == nil or input <= 0 then return end
                    TriggerServerEvent('voltre:staff:addGangXP', SelectedGang.name, input)
                    Wait(500)
                    ESX.TriggerServerCallback('voltre:staff:getGangTabletData', function(result)
                        staffGangTabletData = result
                    end, SelectedGang.name)
                end
            })
            RageUI.Button("~r~Réinitialiser XP & Niveau~s~", "Remet le groupe au niveau 1 avec 0 XP", {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Voulez-vous réinitialiser l'XP et le niveau ?")
                    if result ~= true then return end
                    TriggerServerEvent('voltre:staff:resetGangXP', SelectedGang.name)
                    Wait(500)
                    ESX.TriggerServerCallback('voltre:staff:getGangTabletData', function(result2)
                        staffGangTabletData = result2
                    end, SelectedGang.name)
                end
            })
            RageUI.Line()
            RageUI.Button("~o~Réinitialiser les missions~s~", "Régénère toutes les missions quotidiennes et hebdomadaires", {}, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Voulez-vous réinitialiser les missions ?")
                    if result ~= true then return end
                    TriggerServerEvent('voltre:staff:resetGangMissions', SelectedGang.name)
                    Wait(500)
                    ESX.TriggerServerCallback('voltre:staff:getGangTabletData', function(result2)
                        staffGangTabletData = result2
                    end, SelectedGang.name)
                end
            })
            RageUI.Line()
            RageUI.Button("Gérer les stats du groupe", "Criminalité, Confiance, Honneur, Morale", {}, true, {
                onSelected = function()
                end
            }, sub_Server_Factions_List_Select_Tablet_Stats)
        end)

        RageUI.IsVisible(sub_Server_Factions_List_Select_Tablet_Stats, function()
            if staffGangTabletData == nil or staffGangTabletData.groupStats == nil then
                return RageUI.Separator("Chargement des données...")
            end
            local stats = staffGangTabletData.groupStats
            for _, statInfo in ipairs({
                {key = "criminalité", label = "Criminalité"},
                {key = "confiance", label = "Confiance"},
                {key = "honneur", label = "Honneur"},
                {key = "morale", label = "Morale"},
            }) do
                local val = stats[statInfo.key] or 0
                RageUI.Button(statInfo.label, "Appuyez pour modifier la valeur (0-100)", {RightLabel = string.format("%.0f%%", val)}, true, {
                    onSelected = function()
                        local input = tonumber(voltre.fct.input(statInfo.label.." (0-100), actuellement : "..string.format("%.0f", val)))
                        if input == nil then return end
                        TriggerServerEvent('voltre:staff:setGangStat', SelectedGang.name, statInfo.key, input)
                        Wait(500)
                        ESX.TriggerServerCallback('voltre:staff:getGangTabletData', function(result)
                            staffGangTabletData = result
                        end, SelectedGang.name)
                    end
                })
            end
        end)

        RageUI.IsVisible(sub_Players_ByUID, function()
            if nTable.hasFoundPlayerByUID then
                RageUI.Button("Dernière recherche", nil, {}, true, {}, sub_Player_ByIdUnique)
            end
            RageUI.Button("Recherche une UID", nil, {}, true, {
                onSelected = function()
                    isonlineidunique = false
                    nTable.hasFoundPlayerByUID = false
                    local playerIdUnique = tonumber(voltre.fct.input('ID Unique du joueur'))
                    if type(playerIdUnique) == 'number' then 
                        if playerIdUnique ~= nil and playerIdUnique ~= '' then
                            nTable.selectIdUnique = playerIdUnique
                            TriggerServerEvent("Voltre:staff2:getiduinfo", playerIdUnique)
                            if nPlayer[playerIdUnique] ~= nil then
                                local v = nPlayer[playerIdUnique]
                                isonlineidunique = true
                                nTable.source = v.source
                                nTable.group = v.permission_group
                                if v.permission_group == "fondateur" then
                                    nTable.fonda = true
                                else
                                    nTable.fonda = false
                                end
                                nTable.name = v.name
                                nTable.job = v.job
                                nTable.job2 = v.job2
                                nTable.cash = v.cash
                                nTable.bank = v.bank
                                nTable.black = v.black
                                nTable.idunique = v.idunique
                            end
                            local count = 0
                            while not nTable.hasFoundPlayerByUID do
                                if count > 20 then
                                    break 
                                end
                                Wait(100) 
                                count += 1
                            end
                            if nTable.hasFoundPlayerByUID then
                                --[[ESX.TriggerServerCallback("Voltre:IsInJail", function(result, result2, result3)
                                    nTable.injail = result
                                    nTable.injailtime = result2
                                    nTable.injailraison = result3
                                end, nil,nTable.playerAsBeenSearchIdUnique)]]
                                RageUI.Visible(sub_Player_ByIdUnique, true)
                            end
                        end
                    else
                        ESX.ShowNotification("Veuillez entrer un nombre")
                    end
                end
            })
            
            RageUI.Button("Recherche une Discord ID", nil, {}, false, {
                onSelected = function()
                    isonlineidunique = false
                    nTable.hasFoundPlayerByUID = false
                    local playerIdUnique = tonumber(voltre.fct.input("ID Discord du joueur"))
                    if type(playerIdUnique) == 'number' then 
                        if playerIdUnique ~= nil and playerIdUnique ~= '' then
                            nTable.selectIdUnique = playerIdUnique
                            TriggerServerEvent("Voltre:staff2:getiduinfo", playerIdUnique, "discord")
                            local count = 0
                            while not nTable.hasFoundPlayerByUID do
                                if count > 20 then
                                    break 
                                end
                                Wait(100) 
                                count += 1
                            end
                            if nTable.hasFoundPlayerByUID then
                                --[[ESX.TriggerServerCallback("Voltre:IsInJail", function(result, result2, result3)
                                    nTable.injail = result
                                    nTable.injailtime = result2
                                    nTable.injailraison = result3
                                end, nil,nTable.playerAsBeenSearchIdUnique)]]
                                RageUI.Visible(sub_Player_ByIdUnique, true)
                            end
                        end
                    else
                        ESX.ShowNotification("Veuillez entrer un nombre")
                    end
                end
            })
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique, function()
            if isonlineidunique then
                statut = ESX.Config("serverColor").."En-Ligne"
            else
                statut = ESX.Config("serverColor").."Hors-Ligne"
            end
            RageUI.Info(
                "Pseudo : "..ESX.Config("serverColor")..nTable.name..'~s~', 
                {
                    "~s~ID Unique : ", 
                    "~s~Rang : ", 
                    "~s~Métier : ", 
                    "~s~Organisation/Gang : ", 
                    "~s~Statut : ", 
                    "~s~Joueur en vie :", 
                    "~s~AFK Point : ", 
                    "", 
                    "~s~En jail : "
                }, 
                {
                    ESX.Config("serverColor")..nTable.selectIdUnique,
                    ESX.Config("serverColor")..AdminMenu:rankTable(nTable.playerByIdU.group),
                    ESX.Config("serverColor")..nTable.playerByIdU.job,
                    ESX.Config("serverColor")..nTable.playerByIdU.job2, 
                    statut, 
                    ESX.Config("serverColor")..nTable.playerByIdU.joueurEnVie, 
                    ESX.Config("serverColor")..tostring(nTable.playerByIdU.afk_point), 
                    "", 
                    nTable.playerByIdU.injail and ESX.Config("serverColor").."Oui" or ESX.Config("serverColor").."Non"
                }
            )

            --if nTable.playerByIdU.injail then
                RageUI.Button("Informations Jail", nil, {}, true, {
                    onSelected = function()
                        
                    end
                }, sub_Player_ByIdUnique_jailinfo)
            --end
            RageUI.Button("Informations HRP", nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Player_ByIdUnique_InfoHRP)
            RageUI.Button("Informations RP", nil, {}, true, {
                onSelected = function()
                    
                end
            }, sub_Player_ByIdUnique_InfoRP)
            if (StaffHasPerm("OPEN_INV")) then
                RageUI.Button("Inventaire", nil, {}, true,{
                    onSelected = function()
                        if isonlineidunique then
                            ESX.TriggerServerCallback('voltre:admin:getPlayerInventory', function(inv, loadout)
                                cachedInvData[nTable.selectIdUnique] = { inventory = inv or {}, loadout = loadout or {} }
                            end, nTable.selectIdUnique)
                        end
                    end
                }, sub_Player_ByIdUnique_inventory)
            end
            if (StaffHasPerm("DELETE_WEAPON")) then
                RageUI.Button("Liste des armes", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent("Voltre:staff2:getiduinfo", nTable.selectIdUnique)
                    end
                }, sub_Player_ByIdUnique_inventory_weapons)
            end
            if (StaffHasPerm("OPEN_GARAGE")) then
                RageUI.Button("Garage", nil, {}, true,{
                    onSelected = function()
                        ESX.TriggerServerCallback("voltre:staff:getplayerVehIdUnique", function(result1, result2, result3)
                            nTable.SelectedPlayers.Garage = {result1, result2, result3}
                        end, nTable.playerAsBeenSearchIdUnique, nTable.playerByIdU.job, nTable.playerByIdU.job2)
                    end
                }, sub_Player_ByIdUnique_garage)
            end
            RageUI.Button("Historique des sanctions", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("AdminMenu:getPlayerSanctionIdUnique", function(result)
                        nTable.sanction2 = result
                    end, nTable.playerAsBeenSearchIdUnique)
                end
            }, sub_Player_ByIdUnique_history_sanctions)
            RageUI.Button("Historique connexion/déconnexion", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("voltre:admin:gethistoconnexion", function(result)
                        nTable.historyDecoReco = result
                    end, nTable.selectIdUnique)
                end
            }, sub_Player_ByIdUnique_history_connection)
            if (StaffHasPerm("HISTOBOUTIQUE")) then
                RageUI.Button("Gestion Boutique", nil, {}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback("AdminMenu:getIdUniqueBoutiqueInfo", function(result, result2, result3, result4, result5)
                            NotifiedForBoutique = false 
                            if result ~= nil then
                                nTable.historiqueidu = result
                                nTable.packidu = result2 or {}
                                nTable.IdBoutiqueIdU = result3
                                nTable.boutiquecoinU = result4
                                nTable.boutiquefidU = result5
                            else
                                nTable.historiqueidu = {}
                                nTable.IdBoutiqueIdU = nil
                            end
                        end, nTable.selectIdUnique)
                    end
                }, sub_Player_ByIdUnique_boutique)
            end
            if (StaffHasPerm("GESTION_AFK_POINT")) then
                RageUI.Button("Give Afk Point", nil, {}, true, {
                    onSelected = function()
                        local nbrAfk = tonumber(voltre.fct.input("Nombre de AFK points à ajouter"))
                        if nbrAfk then
                            TriggerServerEvent("voltre:staff:addafkpoint", nTable.selectIdUnique, nbrAfk)
                        end
                    end
                })
                RageUI.Button("Remove Afk Point", nil, {}, true, {
                    onSelected = function()
                        local nbrAfk = tonumber(voltre.fct.input("Nombre de AFK points à enlever"))
                        if nbrAfk then
                            TriggerServerEvent("voltre:staff:removeafkpoint", nTable.selectIdUnique, nbrAfk)
                        end
                    end
                })
            end
    
            if isonlineidunique then
                if (StaffHasPerm("GIVE_ITEM")) then
                    RageUI.Button("Give Items", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getItemOnDtb", function(items)
                                nTable.items = items
                            end)
                        end
                    }, sub_Player_ByIdUnique_give_items)
                end
                if (StaffHasPerm("GIVE_WEAPON")) then
                    RageUI.Button("Give Armes", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getWeapon", function(weapons)
                                nTable.weapons = weapons
                            end)
                        end
                    }, sub_Player_ByIdUnique_give_weapons)
                end
            end
    
            if (StaffHasPerm("BAN")) then
                RageUI.Button("Bannir", "Bannir le joueur", {}, true, {
                    onSelected = function()
                        voltre.fct.confirm("Êtes-vous sûr de vouloir bannir ce joueur ?", function(result)
                            if result then
                                local banTime = tonumber(voltre.fct.input("Temps de ban (Jours) (0 = PERM)"))
                                local banReason = voltre.fct.input("Raison du ban")
                                if banTime and banReason then
                                    ExecuteCommand(("ban %s %s %s"):format(nTable.selectIdUnique, banTime, banReason))
                                    TriggerServerEvent("AdminMenu:addBanSancton", nTable.playerAsBeenSearchIdUnique, banTime, banReason)
                                end
                            else
                                ESX.ShowNotification("~r~Bannissement annulé")
                            end
                        end)
                    end
                })
            end
    
            if (StaffHasPerm("WIPE")) then
                RageUI.Button("Wipe", "Wipe le joueur", {}, true, {
                    onSelected = function()
                        voltre.fct.confirm("Êtes-vous sûr de vouloir wipe ce joueur ?", function(result)
                            if result then
                                TriggerServerEvent("AdminMenu:wipeoffline", nTable.playerAsBeenSearchIdUnique)
                            else
                                ESX.ShowNotification("~r~Wipe annulé")
                            end
                        end)
                    end
                })
            end
    
            if (StaffHasPerm("JAIL")) then
                RageUI.Button("Jail", "Jail le joueur", {}, true, {
                    onSelected = function()
                        local jailTime = tonumber(voltre.fct.input("Temps de jail (minutes)"))
                        local jailReason = voltre.fct.input("Raison du jail")
                        if jailTime and jailReason then
                            ExecuteCommand(("jail %s %s %s"):format(nTable.selectIdUnique, jailTime, jailReason))
                        else
                            ESX.ShowNotification("~r~Veuillez entrer des informations valides")
                        end
                    end
                })
                RageUI.Button("Unjail", "Unjail le joueur", {}, true, {
                    onSelected = function()
                        ExecuteCommand("unjail "..nTable.selectIdUnique)
                    end
                })
            end
        end)    
        RageUI.IsVisible(sub_Player_ByIdUnique_inventory, function()
            if PlayerIdUniqueInventoryRecherche == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom de l'items/armes a rechercher")
                        if not input then return end
                        PlayerIdUniqueInventoryRecherche = string.lower(input)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        PlayerIdUniqueInventoryRecherche = nil
                    end
                })
            end

            if isonlineidunique then
                RageUI.Button("Argent liquide "..ESX.Config("serverColor")..nPlayer[nTable.selectIdUnique].cash.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_MONEY") and nPlayer[nTable.selectIdUnique].cash > 0), {
                    onSelected = function()
                        voltre.fct.inputCb("Combien d'argent liquide voulez vous retirez ?",function(amount) 
                            if amount ~= nil then
                                TriggerServerEvent("voltre:staff:player:removemoney", nTable.source, "cash", amount)
                                
                            else
                                ESX.ShowNotification("Veuiller selectionné un montant valide")
                            end
                        end);
                    end
                })
                RageUI.Button("Argent en banque "..ESX.Config("serverColor")..nPlayer[nTable.selectIdUnique].bank.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_MONEY") and nPlayer[nTable.selectIdUnique].bank > 0), {
                    onSelected = function()
                        voltre.fct.inputCb("Combien d'argent en banque voulez vous retirez ?",function(amount) 
                            if amount ~= nil then
                                TriggerServerEvent("voltre:staff:player:removemoney", nTable.source, "bank", amount)
                                
                            else
                                ESX.ShowNotification("Veuiller selectionné un montant valide")
                            end
                        end);
                    end
                })
                RageUI.Button("Argent sale "..ESX.Config("serverColor")..nPlayer[nTable.selectIdUnique].black.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_MONEY") and nPlayer[nTable.selectIdUnique].black > 0), {
                    onSelected = function()
                        voltre.fct.inputCb("Combien d'argent sale voulez vous retirez ?",function(amount) 
                            if amount ~= nil then
                                TriggerServerEvent("voltre:staff:player:removemoney", nTable.source, "dirtycash", amount)
                                
                            else
                                ESX.ShowNotification("Veuiller selectionné un montant valide")
                            end
                        end);
                    end
                })
                RageUI.Line()
                local invCache = cachedInvData[nTable.selectIdUnique]
                if invCache and invCache.inventory then
                    for i = 1, #invCache.inventory do
                        if invCache.inventory[i].count > 0 then
                            if PlayerIdUniqueInventoryRecherche ~= nil then
                                if string.find(PlayerIdUniqueInventoryRecherche, string.lower(invCache.inventory[i].label)) or string.find(PlayerIdUniqueInventoryRecherche, string.lower(invCache.inventory[i].name)) then
                                    RageUI.Button(ESX.Config("serverColor")..invCache.inventory[i].count.."X"..invCache.inventory[i].label, nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_ITEM")), {
                                        onSelected = function()
                                            voltre.fct.inputCb("Combien voulez vous retirer de "..invCache.inventory[i].label.."",function(amount) 
                                                if amount ~= nil then
                                                    
                                                    TriggerServerEvent("voltre:staff:removeplayeritem", nTable.source, amount, invCache.inventory[i].name, invCache.inventory[i].label)
                                                    
                                                else
                                                    ESX.ShowNotification("Veuiller décrire un montant valide")
                                                end
                                            end);
                                        end
                                    })
                                end
                            else
                                RageUI.Button(ESX.Config("serverColor")..invCache.inventory[i].count.."X"..invCache.inventory[i].label, nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_ITEM")), {
                                    onSelected = function()
                                        voltre.fct.inputCb("Combien voulez vous retirer de "..invCache.inventory[i].label.."",function(amount) 
                                            if amount ~= nil then
                                                
                                                TriggerServerEvent("voltre:staff:removeplayeritem", nTable.source, amount, invCache.inventory[i].name, invCache.inventory[i].label)
                                                
                                            else
                                                ESX.ShowNotification("Veuiller décrire un montant valide")
                                            end
                                        end);
                                    end
                                })
                            end
                        end
                    end
                else
                    RageUI.Separator("Chargement...")
                end
                RageUI.Line()
                if invCache and invCache.loadout then
                    for k,v in pairs(invCache.loadout) do
                        if ESX.GetWeaponLabel(v.name) == nil then
                            v.label = v.name
                        else
                            v.label = ESX.GetWeaponLabel(v.name)
                        end
                        local metadata = ""
                        if v.metadata ~= nil then
                            metadata = json.encode(v.metadata)
                        end
                        if PlayerIdUniqueInventoryRecherche ~= nil then
                            if string.find(PlayerIdUniqueInventoryRecherche, string.lower(v.label)) or string.find(PlayerIdUniqueInventoryRecherche, string.lower(v.name)) then
                                RageUI.Button(ESX.Config("serverColor").."1X ~s~"..v.label.."~s~", "GiveName : "..v.name.."\nMetadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_WEAPON")), {
                                    onSelected = function()
                                        local Options = voltre.fct.input2("Que voulez-vous faire ?", true, {
                                            {
                                                type = 'select', label = 'Que voulez-vous faire ?', default = 1, description="", options = {
                                                    {value = 1, label = "Retirer l'arme"},
                                                    {value = 2, label = "Réparer l'arme"}
                                                }
                                            }
                                        })
                                        if Options or Options[1] == nil then return end
                                        if Options[1] == 1 then
                                            TriggerServerEvent("voltre:staff:removeplayerweapon", nTable.source, v.name, v.label)
                                        elseif Options[1] == 2 then
                                            TriggerServerEvent("voltre:staff:repairweapon", nTable.source, v.name, v.label)
                                        else
                                            TriggerServerEvent("voltre:staff:removeplayerweapon", nTable.source, v.name, v.label)
                                        end
                                    end
                                })
                            end
                        else
                            RageUI.Button(ESX.Config("serverColor").."1X ~s~"..v.label.."~s~", "GiveName : "..v.name.."\nMetadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_WEAPON")), {
                                onSelected = function()
                                    local Options = voltre.fct.input2("Que voulez-vous faire ?", true, {
                                        {
                                            type = 'select', label = 'Que voulez-vous faire ?', default = 1, description="", options = {
                                                {value = 1, label = "Retirer l'arme"},
                                                {value = 2, label = "Réparer l'arme"}
                                            }
                                        }
                                    })
                                    if Options or Options[1] == nil then return end
                                    if Options[1] == 1 then
                                        TriggerServerEvent("voltre:staff:removeplayerweapon", nTable.source, v.name, v.label)
                                    elseif Options[1] == 2 then
                                        TriggerServerEvent("voltre:staff:repairweapon", nTable.source, v.name, v.label)
                                    else
                                        TriggerServerEvent("voltre:staff:removeplayerweapon", nTable.source, v.name, v.label)
                                    end
                                end
                            })
                        end
                    end
                end
            else
                RageUI.Button("Argent liquide "..ESX.Config("serverColor")..nTable.cash.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, StaffHasPerm("DELETE_MONEY"), {
                    onSelected = function()
                        voltre.fct.inputCb("Combien d'argent liquide voulez vous retirez ?",function(amount) 
                            if amount ~= nil then
                                TriggerServerEvent("voltre:staff:player:idunique:removemoney", nTable.idunique, "cash", amount)
                                nTable.cash = nTable.cash - tonumber(amount)
                            else
                                ESX.ShowNotification("Veuiller selectionné un montant valide")
                            end
                        end);
                    end
                })
                RageUI.Button("Argent en banque "..ESX.Config("serverColor")..nTable.bank.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, StaffHasPerm("DELETE_MONEY"), {
                    onSelected = function()
                        voltre.fct.inputCb("Combien d'argent en banque voulez vous retirez ?",function(amount) 
                            if amount ~= nil then
                                TriggerServerEvent("voltre:staff:player:idunique:removemoney", nTable.idunique, "bank", amount)
                                nTable.bank = nTable.bank - tonumber(amount)
                            else
                                ESX.ShowNotification("Veuiller selectionné un montant valide")
                            end
                        end);
                    end
                })
                RageUI.Button("Argent sale "..ESX.Config("serverColor")..nTable.black.."$~s~", nil, {RightLabel = ESX.Config("serverColor").."Retirer"}, StaffHasPerm("DELETE_MONEY"), {
                    onSelected = function()
                        voltre.fct.inputCb("Combien d'argent sale voulez vous retirez ?",function(amount) 
                            if amount ~= nil then
                                TriggerServerEvent("voltre:staff:player:idunique:removemoney", nTable.idunique, "dirtycash", amount)
                                nTable.black = nTable.black - tonumber(amount)
                            else
                                ESX.ShowNotification("Veuiller selectionné un montant valide")
                            end
                        end);
                    end
                })
                RageUI.Line()
                if nTable.playerByIdU.loadout ~= nil then 
                    for k,v in pairs(nTable.playerByIdU.inventory) do
                        if v.count > 0 then
                            if ESX.GetItemLabel(v.name) == nil then
                                v.label = v.name
                            else
                                v.label = ESX.GetItemLabel(v.name)
                            end
                            local metadata = ""
                            if v.metadata ~= nil then
                                metadata = json.encode(v.metadata)
                            end
                            if PlayerIdUniqueInventoryRecherche ~= nil then
                                if string.find(PlayerIdUniqueInventoryRecherche, string.lower(v.label)) or string.find(PlayerIdUniqueInventoryRecherche, string.lower(v.name)) then
                                    RageUI.Button(ESX.Config("serverColor")..v.count.."X"..v.label.." ("..v.name..")", "Metadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_ITEM")), {
                                        onSelected = function()
                                            voltre.fct.inputCb("Combien voulez vous retirer de "..v.label.."",function(amount) 
                                                if amount ~= nil then
                                                    
                                                    if v.count - amount < 1 then
                                                        table.remove(nTable.playerByIdU.inventory, k)
                                                    else
                                                        nTable.playerByIdU.inventory[k].count = v.count - amount
                                                    end
                                                    TriggerServerEvent("voltre:staff:updateinventoryIdUnique:offline", nTable.idunique, nTable.playerByIdU.inventory)
                                                else
                                                    ESX.ShowNotification("Veuiller décrire un montant valide")
                                                end
                                            end);
                                        end
                                    })
                                end
                            else
                                RageUI.Button(ESX.Config("serverColor")..v.count.."X"..v.label.." ("..v.name..")", "Metadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_ITEM")), {
                                    onSelected = function()
                                        voltre.fct.inputCb("Combien voulez vous retirer de "..v.label.."",function(amount) 
                                            if amount ~= nil then
                                                
                                                if v.count - amount < 1 then
                                                    table.remove(nTable.playerByIdU.inventory, k)
                                                else
                                                    nTable.playerByIdU.inventory[k].count = v.count - amount
                                                end
                                                TriggerServerEvent("voltre:staff:updateinventoryIdUnique:offline", nTable.idunique, nTable.playerByIdU.inventory)
                                            else
                                                ESX.ShowNotification("Veuiller décrire un montant valide")
                                            end
                                        end);
                                    end
                                })
                            end
                        end
                    end
                end
                RageUI.Line()
                if nTable.playerByIdU.loadout ~= nil then 
                    for k,v in pairs(nTable.playerByIdU.loadout) do
                        if ESX.GetWeaponLabel(v.name) == nil then
                            v.label = v.name
                        else
                            v.label = ESX.GetWeaponLabel(v.name)
                        end
                        local metadata = ""
                        if v.metadata ~= nil then
                            metadata = json.encode(v.metadata)
                        end
                        if PlayerIdUniqueInventoryRecherche ~= nil then
                            if string.find(PlayerIdUniqueInventoryRecherche, string.lower(v.label)) or string.find(PlayerIdUniqueInventoryRecherche, string.lower(v.name)) then
                                RageUI.Button(ESX.Config("serverColor").."1X ~s~"..v.label.."~s~", "GiveName : "..v.name.."\nMetadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_WEAPON")), {
                                    onSelected = function()
                                        local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer retirer cette item ?")
                                        if result == true then
                                            
                                            table.remove(nTable.playerByIdU.loadout, k)
                                            TriggerServerEvent("voltre:staff:updateloadoutIdUnique:offline", nTable.idunique, nTable.playerByIdU.loadout)
                                        else
                                            return
                                        end
                                    end
                                })
                            end
                        else
                            RageUI.Button(ESX.Config("serverColor").."1X ~s~"..v.label.."~s~", "GiveName : "..v.name.."\nMetadata : "..metadata, {RightLabel = ESX.Config("serverColor").."Retirer"}, (StaffHasPerm("DELETE_WEAPON")), {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Voulez-vous vraiment surpprimer retirer cette item ?")
                                    if result == true then
                                        
                                        table.remove(nTable.playerByIdU.loadout, k)
                                        TriggerServerEvent("voltre:staff:updateloadoutIdUnique:offline", nTable.idunique, nTable.playerByIdU.loadout)
                                    else
                                        return
                                    end
                                end
                            })
                        end
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique_history_connection, function()
            if not searchInHistoCoDeco then
                RageUI.Button("Rechercher une date", nil, {}, true, {
                    onSelected = function()
                        local recherche = voltre.fct.input2("Quelle date voulez-vous chercher", true, {
                            {
                                type = 'date', 
                                returnString = true,
                                format = "YYYY/MM/DD",
                                label = "La date pour votre recherche"
                            }
                        })
                        if recherche and recherche[1] and recherche[1] ~= "Invalid Date" then
                            searchInHistoCoDeco = recherche[1]
                        end
                    end
                })
                RageUI.Button("Rechercher entre deux dates", "Peut ne pas fonctionner", {}, true, {
                    onSelected = function()
                        local recherche = voltre.fct.input2("Quelle date voulez-vous chercher", true, {
                            {
                                type = 'date-range', 
                                returnString = true,
                                format = "YYYY/MM/DD",
                                label = "Les dates pour votre recherche"
                            }
                        })
                        if recherche and recherche[1] and recherche[1] ~= "Invalid Date" then
                            searchInHistoCoDeco = recherche[1]
                        end
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        searchInHistoCoDeco = nil
                    end
                })
            end
            for k,v in ipairs(nTable.historyDecoReco) do
                if searchInHistoCoDeco and type(searchInHistoCoDeco) == "string" then
                    if string.find(searchInHistoCoDeco, v.date:sub(1, 10)) then
                        if v.type == "co" then
                            RageUI.Button("Connection le "..v.date:sub(1, 10).." à "..v.date:sub(13, 16).." heures", "Date : "..v.date:sub(1, 10).."\nHeure : "..v.date:sub(12, 16), {}, true, {
                                onSelected = function()
                                end
                            })
                        elseif v.type == "deco" then
                            RageUI.Button("Déconnection le "..v.date:sub(1, 10).." à "..v.date:sub(13, 16).." heures", "Date : "..v.date:sub(1, 10).."\nHeure : "..v.date:sub(12, 16), {}, true, {
                                onSelected = function()
                                    
                                end
                            })
                        end
                    end
                elseif searchInHistoCoDeco and type(searchInHistoCoDeco) == "table" then
                    local inSpectre = false
                    local day, mouth, year = v.date:sub(9, 11), v.date:sub(6, 7), v.date:sub(1, 4)
                    local day2, mouth2, year2 = searchInHistoCoDeco[1]:sub(9, 11), searchInHistoCoDeco[1]:sub(6, 7), searchInHistoCoDeco[1]:sub(1, 4)
                    local day3, mouth3, year3 = searchInHistoCoDeco[2]:sub(9, 11), searchInHistoCoDeco[2]:sub(6, 7), searchInHistoCoDeco[2]:sub(1, 4)

                    print(searchInHistoCoDeco[1], searchInHistoCoDeco[2])
                    print(day2, mouth2, year2)
                    print(day3, mouth3, year3)
                    print(day, mouth, year)

                    if year >= year2 and year <= year3 then
                        if mouth >= mouth2 and mouth <= mouth3 then
                            if day >= day2 and day <= day3 then
                                inSpectre = true
                            end
                        end
                    end

                    if inSpectre then
                        if v.type == "co" then
                            RageUI.Button("Connection le "..v.date:sub(1, 10).." à "..v.date:sub(13, 16).." heures", "Date : "..v.date:sub(1, 10).."\nHeure : "..v.date:sub(12, 16), {}, true, {
                                onSelected = function()
                                end
                            })
                        elseif v.type == "deco" then
                            RageUI.Button("Déconnection le "..v.date:sub(1, 10).." à "..v.date:sub(13, 16).." heures", "Date : "..v.date:sub(1, 10).."\nHeure : "..v.date:sub(12, 16), {}, true, {
                                onSelected = function()
                                    
                                end
                            })
                        end
                    end
                else
                    if v.type == "co" then
                        RageUI.Button("Connection le "..v.date:sub(1, 10).." à "..v.date:sub(13, 16).." heures", "Date : "..v.date:sub(1, 10).."\nHeure : "..v.date:sub(12, 16), {}, true, {
                            onSelected = function()
                            end
                        })
                    elseif v.type == "deco" then
                        RageUI.Button("Déconnection le "..v.date:sub(1, 10).." à "..v.date:sub(13, 16).." heures", "Date : "..v.date:sub(1, 10).."\nHeure : "..v.date:sub(12, 16), {}, true, {
                            onSelected = function()
                                
                            end
                        })
                    end
                end
            end
        end)

        RageUI.IsVisible(sub_Player_ByIdUnique_give_items, function()
            if nTable.FiltreItem == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nom de l'item a rechercher")
                        if input ~= nil and input ~= "" then
                            nTable.FiltreItem = string.lower(input)
                        end
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreItem = nil
                    end
                })
            end
            RageUI.Line()
            for id, items in pairs(nTable.items) do
                local function VoltreRechercheItem()
                    if nTable.FiltreItem ~= nil then
                        if string.find(items.name, nTable.FiltreItem) or string.find(items.label, nTable.FiltreItem) then
                            RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                                onSelected = function()
                                    voltre.fct.inputCb("Nombre d'item à give",function(amount) 
                                        if amount ~= nil then
                                            
                                            TriggerServerEvent("AdminMenu:giveItem", nTable.source, items.name, items.label, tonumber(amount))
                                        else
                                            ESX.ShowNotification("Montant Invalide")
                                        end
                                    end)
                                end
                            })
                        end
                    else
                        RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                            onSelected = function()
                                voltre.fct.inputCb("Nombre d'item à give",function(amount) 
                                    if amount ~= nil then
                                        
                                        TriggerServerEvent("AdminMenu:giveItem", nTable.source, items.name, items.label, tonumber(amount))
                                    else
                                        ESX.ShowNotification("Montant Invalide")
                                    end
                                end)
                            end
                        })
                    end
                end
                if (StaffHasPerm("GIVE_ITEM_BOUTIQUE")) then
                    VoltreRechercheItem()
                else
                    if ESX.ContribItem(items.name) then
                    else
                        VoltreRechercheItem()
                    end
                end
            end
        end)

        RageUI.IsVisible(sub_Player_ByIdUnique_give_weapons, function()
            if nTable.FiltreItem == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        voltre.fct.inputCb("Nom de l'arme a rechercher",function(data) 
                            if data ~= nil then
                                nTable.FiltreItem = data
                            end
                        end)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.FiltreItem = nil
                    end
                })
            end
            RageUI.Line()
            for id, items in pairs(nTable.weapons) do
                local function VoltreRechercheWeapon()
                    if nTable.FiltreItem ~= nil then
                        if string.find(items.name, nTable.FiltreItem) or string.find(items.label, nTable.FiltreItem) then
                            RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                                onSelected = function()
                                    TriggerServerEvent("AdminMenu:giveWeapon", nTable.source, items.name, 250)
                                end
                            })
                        end
                    else
                        RageUI.Button(items.label, nil, {RightLabel = ESX.Config("serverColor").."Donner"}, true, {
                            onSelected = function()
                                TriggerServerEvent("AdminMenu:giveWeapon", nTable.source, items.name, 250)
                            end
                        })
                    end
                end
                if ESX.ContribWeapon(items.name) and (StaffHasPerm("GIVE_WEAPON_BOUTIQUE")) then
                    VoltreRechercheWeapon()
                elseif not ESX.ContribWeapon(items.name) then
                    VoltreRechercheWeapon()
                end
            end
        end)


        RageUI.IsVisible(sub_Player_ByIdUnique_garage, function()
            if nTable.SelectedPlayers.Garage == nil then
                return RageUI.Separator("Chargement du garage")
            end
            RageUI.List("Filtre(s) :", {'Aucun','Entreprise','Gang/Organisation','Boutique'}, nTable.List, nil, {}, true, {
                onListChange = function(Index)
                    nTable.List = Index;
                end
            })
            if RechercheVoltrePlayerGarage == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Plaque/Model/Nom du véhicule")
                        if not input then return end
                        RechercheVoltrePlayerGarage = string.lower(input)
                    end
                })
            else
                RageUI.Button("Arreter la recherche", nil, {}, true, {
                    onSelected = function()
                        RechercheVoltrePlayerGarage = nil
                    end
                })
            end
            if nTable.List == 1 then
                for k,v in pairs(nTable.SelectedPlayers.Garage) do
                    for i,x in pairs(v) do
                        if RechercheVoltrePlayerGarage ~= nil then
                            if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                                local rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                                if x.boutique == true then
                                    rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                    boutiquelabel = "Oui"
                                end
                                if x.boutique == nil or x.boutique == false then
                                    rightBadgeBoutique = {}
                                    boutiquelabel = "Non"
                                end
                                RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                    onSelected = function()
                                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                                        if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                        nTable.SelectedPlayers.Garage[k][i] = nil
                                    end
                                })
                            end
                        else
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                    end
                end
            elseif nTable.List == 2 then
                for i,x in pairs(nTable.SelectedPlayers.Garage[2]) do
                    if RechercheVoltrePlayerGarage ~= nil then
                        if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                    else
                        local rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                        if x.boutique == true then
                            rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                            boutiquelabel = "Oui"
                        end
                        if x.boutique == nil or x.boutique == false then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                        end
                        RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                            onSelected = function()

                            end
                        })
                    end
                end
            elseif nTable.List == 3 then
                for i,x in pairs(nTable.SelectedPlayers.Garage[3]) do
                    if RechercheVoltrePlayerGarage ~= nil then
                        if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                            local rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                    else
                        local rightBadgeBoutique = {}
                        boutiquelabel = "Non"
                        if x.boutique == true then
                            rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                            boutiquelabel = "Oui"
                        end
                        if x.boutique == nil or x.boutique == false then
                            rightBadgeBoutique = {}
                            boutiquelabel = "Non"
                        end
                        RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                            onSelected = function()

                            end
                        })
                    end
                end
            elseif nTable.List == 4 then
                for k,v in pairs(nTable.SelectedPlayers.Garage) do
                    for i,x in pairs(v) do
                        if RechercheVoltrePlayerGarage ~= nil then
                            if string.find(RechercheVoltrePlayerGarage, string.lower(x.plate)) or  string.find(RechercheVoltrePlayerGarage, string.lower(x.vehicle.model)) or string.find(RechercheVoltrePlayerGarage, string.lower(x.label)) then
                                local rightBadgeBoutique = {}
                                local boutiquelabel = "Non"
                                if x.boutique == true then
                                    rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                    boutiquelabel = "Oui"
                                else
                                    goto continue
                                end
                                if x.boutique == nil or x.boutique == false then
                                    rightBadgeBoutique = {}
                                    boutiquelabel = "Non"
                                    goto continue
                                end
                                RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                    onSelected = function()
                                        local result = voltre.fct.confirm("Êtes-vous sur ?")
                                        if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                        nTable.SelectedPlayers.Garage[k][i] = nil
                                    end
                                })
                            end
                        else
                            local rightBadgeBoutique = {}
                            local boutiquelabel = "Non"
                            if x.boutique == true then
                                rightBadgeBoutique = {RightBadge = RageUI.BadgeStyle.Star}
                                boutiquelabel = "Oui"
                            else
                                goto continue
                            end
                            if x.boutique == nil or x.boutique == false then
                                rightBadgeBoutique = {}
                                boutiquelabel = "Non"
                                goto continue
                            end
                            RageUI.Button('['..GetLabelText(GetDisplayNameFromVehicleModel(x.vehicle.model))..'] - '..x.label.." ("..x.plate..")", "Plaque : "..x.plate.."\nBoutique : "..boutiquelabel, rightBadgeBoutique, true, {
                                onSelected = function()
                                    local result = voltre.fct.confirm("Êtes-vous sur ?")
                                    if result ~= true then return end
                                        TriggerServerEvent("voltre:staff:deleteownedveh:plate", x.plate)
                                    nTable.SelectedPlayers.Garage[k][i] = nil
                                end
                            })
                        end
                        ::continue::
                    end
                end
            end
        end)

        RageUI.IsVisible(sub_Player_ByIdUnique_inventory_weapons, function()
            if nTable.playerByIdU.loadout[1] ~= nil then
                for _, v in ipairs(nTable.playerByIdU.loadout) do
                    local label = ""
                    if v.label ~= nil then
                        label = v.label
                    else
                        label = v.name
                    end
                    local metadata = ""
                    if v.metadata ~= nil then
                        metadata = json.encode(v.metadata)
                    end
                    RageUI.Button(v.name, "label : "..label.."\ncomponents : "..json.encode(v.components).."\nmetadata : "..metadata, {}, true, {
                        onSelected = function()
                            nTable.WeaponLabel = label
                            nTable.WeaponName = v.name
                            nTable.WeaponComponents = v.components
                            nTable.AllWeaponComponents = v.allcomponents
                        end,
                        onActive = function()
                            RageUI.Info(label.."~s~", {'~s~Nom de l\'arme : ', '~s~Hash de l\'arme : '}, {ESX.Config("serverColor")..label,ESX.Config("serverColor")..v.name})
                        end
                    }, sub_Player_ByIdUnique_inventory_weapons_select) 
                end
            else
                RageUI.Separator("~r~Cette personne n'a aucune arme")
            end
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique_inventory_weapons_select, function()
            RageUI.Button("Supprimer l\'arme", nil, {}, true, {
                onSelected = function()
                    for _, v in ipairs(nPlayer) do -- vérifier si la personne est en ligne
                        if nTable.selectIdUnique == v.idunique then
                            nTable.WeaponIsOnline = true
                            TriggerServerEvent("voltre:staff:removeplayerweapon", v.source, nTable.WeaponName, nTable.WeaponLabel)
                            TriggerServerEvent("Voltre:staff2:getiduinfo", nTable.selectIdUnique)
                            RageUI.Visible(sub_Player_ByIdUnique_inventory_weapons_select, false)
                            RageUI.Visible(sub_Player_ByIdUnique_inventory_weapons, true)
                        end
                    end
                    if not nTable.WeaponIsOnline then
                        TriggerServerEvent("voltre:staff:removeplayerweaponOffline", nTable.selectIdUnique, nTable.WeaponName, nTable.WeaponLabel)
                        TriggerServerEvent("Voltre:staff2:getiduinfo", nTable.selectIdUnique)
                        RageUI.Visible(sub_Player_ByIdUnique_inventory_weapons_select, false)
                        RageUI.Visible(sub_Player_ByIdUnique_inventory_weapons, true)
                    end
                end
            })
            RageUI.Line()
            if nTable.WeaponComponents ~= nil and nTable.AllWeaponComponents ~= nil and #nTable.AllWeaponComponents > 0 then
                for k,v in pairs(nTable.AllWeaponComponents) do
                    hasAccessories = false
                    for x, i in pairs(nTable.WeaponComponents) do
                        if i == v.name then
                            hasAccessories = true
                        end
                    end
                    RageUI.Checkbox(("%s (%s)"):format(v.label, v.name), nil, hasAccessories, {}, {
                        onChecked = function()
                            ESX.TriggerServerCallback("voltre:admin:changeweaponacc", function(result)
                                if result then
                                    TriggerServerEvent("Voltre:staff2:getiduinfo", nTable.selectIdUnique)
                                    table.insert(nTable.WeaponComponents, v.name)
                                    hasAccessories = true
                                end
                            end, nTable.selectIdUnique, nTable.WeaponName, v.name, "add")
                        end,
                        onUnChecked = function()
                            ESX.TriggerServerCallback("voltre:admin:changeweaponacc", function(result)
                                if result then
                                    TriggerServerEvent("Voltre:staff2:getiduinfo", nTable.selectIdUnique)
                                    for y,n in pairs(nTable.WeaponComponents) do
                                        if n == v.name then
                                            table.remove(nTable.WeaponComponents, y)
                                            hasAccessories = false
                                        end
                                    end
                                end
                            end, nTable.selectIdUnique, nTable.WeaponName, v.name, "remove")
                        end
                    })
                end
            else
                if nTable.WeaponComponents ~= nil then
                    for k,v in pairs(nTable.WeaponComponents) do
                        RageUI.Checkbox(("%s"):format(v), nil, true, {}, {
                            onChecked = function()
                                
                            end,
                            onUnChecked = function()
                                
                            end
                        })
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique_jailinfo, function()
            if nTable.playerByIdU.injail then
                RageUI.Separator("Status : ~r~En Jail~s~.")
                RageUI.Separator("Temps restant : "..nTable.playerByIdU.injailtime.." seconde(s)")
                RageUI.Separator("Raison : "..nTable.playerByIdU.injailraison.."")
            else
                RageUI.Separator("Status : ~b~Libre~s~.")
            end
            if (StaffHasPerm("JAIL")) then
                RageUI.Button("Jail", "Jail le joueur", {}, true, {
                    onSelected = function()
                        local jailTime = voltre.fct.input("Temps de jail (secondes)")
                        if not jailTime then return end
                        Wait(200)
                        local jailReason = voltre.fct.input("Raison du jail")
                        if not jailReason then return end
                        if jailReason ~= nil and jailTime ~= nil then
                            ExecuteCommand(("jail %s %s %s"):format(nTable.playerByIdU.idunique, tonumber(jailTime), tostring(jailReason)))
                        end
                    end
                })
                RageUI.Button("Unjail", "unjail le joueur", {}, true, {
                    onSelected = function()
                        ESX.ShowNotification("~g~Joueur Unjail avec succès")
                        ExecuteCommand("unjailoffline "..nTable.playerAsBeenSearchIdUnique)
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique_InfoHRP, function()
            RageUI.Button("Pseudo : "..nTable.playerByIdU.name, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.name)
                end
            })
            RageUI.Button("Account Id : "..nTable.playerByIdU.account_info.account_id, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.account_info.account_id)
                end
            })
            RageUI.Button(""..nTable.playerByIdU.account_info.license, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.account_info.license)
                end
            })
            RageUI.Button("Discord : "..nTable.playerByIdU.account_info.discord, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.account_info.discord)
                end
            })
            --[[RageUI.Button("Fivem Id : "..nTable.playerByIdU.account_info.fivem, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.account_info.fivem)
                end
            })
            RageUI.Button("Premiere connexion : "..nTable.playerByIdU.account_info.first_connection, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.account_info.first_connection)
                end
            })]]
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique_InfoRP, function()
            RageUI.Button("Prénom : "..nTable.playerByIdU.firstname, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.firstname)
                end
            })
            RageUI.Button("Nom : "..nTable.playerByIdU.lastname, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.lastname)
                end
            })
            RageUI.Button("Date de naissance : "..nTable.playerByIdU.dateofbirth, nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.dateofbirth)
                end
            })
            if nTable.playerByIdU.height ~= nil then
                RageUI.Button("Taille : "..nTable.playerByIdU.height, nil, {}, true, {
                    onSelected = function()
                        voltre.fct.copy(nTable.playerByIdU.height)
                    end
                })
            end
            RageUI.Button("Job : "..nTable.playerByIdU.job or "unemployed", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.job or "unemployed")
                end
            })
            RageUI.Button("Organisation : "..nTable.playerByIdU.job2 or "unemployed", nil, {}, true, {
                onSelected = function()
                    voltre.fct.copy(nTable.playerByIdU.job2 or "unemployedé")
                end
            })
        end)
        RageUI.IsVisible(sub_Player_ByIdUnique_history_sanctions, function()
                RageUI.List("Filtre(s) : ", nTable.histoSanction, nTable.List, nil, {}, true, {
                    onListChange = function(Index)
                        nTable.List = Index;
                    end
                })
                RageUI.Line()
                if nTable.List == 1 then
                    for i = 1, #nTable.sanction2, 1 do
                        if nTable.sanction2[i].type == "JAIL" then
                            RageUI.Button(nTable.sanction2[i].type, "~y~Raison ~s~: "..nTable.sanction2[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction2[i].staff, {RightLabel = "~b~"..nTable.sanction2[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 2 then
                    for i = 1, #nTable.sanction2, 1 do
                        if nTable.sanction2[i].type == "WARN" then
                            RageUI.Button(nTable.sanction2[i].type, "~y~Raison ~s~: "..nTable.sanction2[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction2[i].staff, {RightLabel = "~b~"..nTable.sanction2[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 3 then
                    for i = 1, #nTable.sanction2, 1 do
                        if nTable.sanction2[i].type == "Kick" then
                            RageUI.Button(nTable.sanction2[i].type, "~y~Raison ~s~: "..nTable.sanction2[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction2[i].staff, {RightLabel = "~b~"..nTable.sanction2[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 4 then
                    for i = 1, #nTable.sanction2, 1 do
                        if nTable.sanction2[i].type == "BAN" then
                            RageUI.Button(nTable.sanction2[i].type, "~y~Raison ~s~: "..nTable.sanction2[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction2[i].staff, {RightLabel = "~b~"..nTable.sanction2[i].date}, true, {})
                        end
                    end
                end
        end)

        RageUI.IsVisible(sub_Player_ByIdUnique_boutique, function()
            if nTable.IdBoutiqueIdU == nil then
                if NotifiedForBoutique ~= nil and not NotifiedForBoutique then
                    NotifiedForBoutique = true
                    ESX.ShowNotification("❌ Cette personne n'a pas lier sont compte CFX.\nSi vous voulez quand même connaitre sont ID Boutique, vérifiez quand il est connecté.")
                end
                RageUI.Separator("Ce joueur n'a pas lier sont compte CFX.")
                return
            end
            RageUI.Separator("ID Boutique: "..ESX.Config("serverColor")..nTable.IdBoutiqueIdU)
            RageUI.Separator("Nombre Coin(s): "..ESX.Config("serverColor")..nTable.boutiquecoinU)
            RageUI.Separator("Total des achats: "..ESX.Config("serverColor")..nTable.boutiquefidU[1].."~s~ coins")
            RageUI.Separator("Progression Fidéliter: "..ESX.Config("serverColor")..nTable.boutiquefidU[2].."/5000")
            RageUI.Button("Ajouter des coins", nil, {RightLabel = ""}, true, {
                onSelected = function()
                    local number = voltre.fct.input("Nombre à ajouter")
                    if number == nil then return end
                    if type(number) ~= "number" then return end
                    if number <= 0 then return end
                    ESX.ShowNotification("⏱ Ajout en cours..")
                    TriggerServerEvent("voltre:staff:boutique:addcoins", nTable.IdBoutiqueIdU, number, nTable.selectIdUnique)
                    Wait(1000)
                    ESX.TriggerServerCallback("AdminMenu:getIdUniqueBoutiqueInfo", function(result, result2, result3, result4, result5)
                        if result ~= nil then
                            nTable.historiqueidu = result
                            nTable.packidu = result2 or {}
                            nTable.IdBoutiqueIdU = result3
                            nTable.boutiquecoinU = result4
                            nTable.boutiquefidU = result5
                        else
                            nTable.historiqueidu = {}
                            nTable.IdBoutiqueIdU = nil
                        end
                    end, nTable.selectIdUnique)
                end
            }) 
            RageUI.Button("Ajouter un Pack", nil, {RightLabel = ""}, nTable.packidu ~= nil and #nTable.packidu == 5 and false or true, {
                onSelected = function()
                    local optionlist = {}
                    local ListePack = {
                        ["entreprise"] = {label="Création d'entreprise"},
                        ["gang"] = {label="Création Gang/Orga"},
                        ["deplacement"] = {label="Déplacement Gang/Orga"},
                        ["bunker"] = {label="Bunker Gang/Orga"},
                        ["veh-unique"] = {label="Véhicule au Choix"},
                    }
                    for k,v in pairs(nTable.packidu) do
                        ListePack[k] = nil
                    end
                    for k,v in pairs(ListePack) do
                        table.insert(optionlist, {value=k,label=v.label})
                    end

                    local PackToAdd = voltre.fct.input("Votre choix", true, {
                        {type = 'select', label = 'Quelle pack voulez vous ajouter',options=optionlist},})
                    if PackToAdd == nil then return end
                    TriggerServerEvent("Voltre:boutique:staff:addpack", nTable.idunique, PackToAdd, nTable.IdBoutiqueIdU)
                    Wait(1000)
                    ESX.TriggerServerCallback("AdminMenu:getIdUniqueBoutiqueInfo", function(result, result2, result3, result4, result5)
                        if result ~= nil then
                            nTable.historiqueidu = result
                            nTable.packidu = result2 or {}
                            nTable.IdBoutiqueIdU = result3
                            nTable.boutiquecoinU = result4
                            nTable.boutiquefidU = result5
                        else
                            nTable.historiqueidu = {}
                            nTable.IdBoutiqueIdU = nil
                        end
                    end, nTable.selectIdUnique)
                end,
                onActive = function()
                    if nTable.packidu == nil then
                        RageUI.Info("Informations Pack de "..nTable.name, {"Création d'entreprise","Création Gang/Orga","Déplacement Gang/Orga","Bunker Gang/Orga ","Véhicule au Choix"}, {"❌","❌","❌","❌","❌",})
                    else
                        RageUI.Info("Informations Pack de "..nTable.name, {"Création d'entreprise","Création Gang/Orga","Déplacement Gang/Orga","Bunker Gang/Orga ","Véhicule au Choix"}, {
                            nTable.packidu["entreprise"] == true and "✅" or "❌",
                            nTable.packidu["gang"] == true and "✅" or "❌",
                            nTable.packidu["deplacement"] == true and "✅" or "❌",
                            nTable.packidu["bunker"] == true and "✅" or "❌",
                            nTable.packidu["veh-unique"] == true and "✅" or "❌",
                        })
                    end
                end
            }) 
            RageUI.Button("Supprimer un Pack", nil, {RightLabel = ""}, nTable.packidu ~= nil and #nTable.packidu == 0 and false or true, {
                onSelected = function()
                    local optionlist = {}
                    local ListePack = {
                        ["entreprise"] = {label="Création d'entreprise"},
                        ["gang"] = {label="Création Gang/Orga"},
                        ["deplacement"] = {label="Déplacement Gang/Orga"},
                        ["bunker"] = {label="Bunker Gang/Orga"},
                        ["veh-unique"] = {label="Véhicule au Choix"},
                    }

                    for k,v in pairs(nTable.packidu) do
                        table.insert(optionlist, {value=k,label=ListePack[k].label})
                    end

                    local PackToDelete = voltre.fct.input("Votre choix", true, {
                        {type = 'select', label = 'Quelle pack voulez vous supprimez',options=optionlist},})
                    if PackToDelete == nil then return end
                    TriggerServerEvent("Voltre:boutique:staff:deletepack", nTable.idunique, PackToDelete)
                    Wait(1000)
                    ESX.TriggerServerCallback("AdminMenu:getIdUniqueBoutiqueInfo", function(result, result2, result3, result4, result5)
                        if result ~= nil then
                            nTable.historiqueidu = result
                            nTable.packidu = result2 or {}
                            nTable.IdBoutiqueIdU = result3
                            nTable.boutiquecoinU = result4
                            nTable.boutiquefidU = result5
                        else
                            nTable.historiqueidu = {}
                            nTable.IdBoutiqueIdU = nil
                        end
                    end, nTable.selectIdUnique)
                end,
                onActive = function()
                    if nTable.packidu == nil then
                        RageUI.Info("Informations Pack de "..nTable.name, {"Création d'entreprise","Création Gang/Orga","Déplacement Gang/Orga","Bunker Gang/Orga ","Véhicule au Choix"}, {"❌","❌","❌","❌","❌",})
                    else
                        RageUI.Info("Informations Pack de "..nTable.name, {"Création d'entreprise","Création Gang/Orga","Déplacement Gang/Orga","Bunker Gang/Orga ","Véhicule au Choix"}, {
                            nTable.packidu["entreprise"] == true and "✅" or "❌",
                            nTable.packidu["gang"] == true and "✅" or "❌",
                            nTable.packidu["deplacement"] == true and "✅" or "❌",
                            nTable.packidu["bunker"] == true and "✅" or "❌",
                            nTable.packidu["veh-unique"] == true and "✅" or "❌",
                        })
                    end
                end
            }) 
            RageUI.Line()
            if RechercheBoutiqueIdU == nil then
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nombre de Points/Nom de votre Recherche")
                        if not input then return end
                        RechercheBoutiqueIdU = string.lower(input)
                    end
                }) 
            else
                RageUI.Button("Arreter votre Recherche", nil, {}, true, {
                    onSelected = function()
                        RechercheBoutiqueIdU = nil
                    end
                }) 
            end
            for _, v in ipairs(nTable.historiqueidu) do
                if RechercheBoutiqueIdU ~= nil then
                    if string.find(string.lower(v.label), RechercheBoutiqueIdU) or string.find(string.lower(v.point), RechercheBoutiqueIdU) then
                        RageUI.Button(v.label, nil, {RightLabel = v.point.." Coins"}, true, {
                            onSelected = function()
                            end
                        }) 
                    end
                else
                    RageUI.Button(v.label, nil, {RightLabel = v.point.." Coins"}, true, {
                        onSelected = function()
                        end
                    }) 
                end
            end
        end)

        RageUI.IsVisible(subMenuEconomie, function()
            RageUI.Button("Information économie", "Argent total : "..nTable.economieTotal.."$\nCash total : "..nTable.economieTotalCash.."$\nBanque total : "..nTable.economieTotalBank.."$\nSale total : "..nTable.economieTotalBlack.."$", {RightLabel = ESX.Config("serverColor").."Voir"}, true, {})
            RageUI.Line()
            for k, v in ipairs(nTable.cashListEconomie) do
                RageUI.Button("C : "..v.cash.."$ S : "..v.black.."$ B : "..v.bank.."~s~", "ID Unique : "..v.idunique.." \nRangs : "..v.permission_group, {RightLabel = "Total : "..v.total.."$"}, true, {
                    onSelected = function()
                        ESX.ShowNotification("~r~EN DEV")
                    end 
                })
            end
        end)

        RageUI.IsVisible(subMenuAnticheat, function()
            if Config.Anticheat.votre_anticheat["WaveShield"] == true then
                RageUI.Button("Bannir avec WaveShield", "Bannir le joueur (ID TEMPORAIRE)", {}, true, {
                    onSelected = function()
                        local idban = tonumber(voltre.fct.input("ID Temporaire du joueur a ban"))
                        local banTime = voltre.fct.input("Temps de ban")
                        local banReason = voltre.fct.input("Raison du ban")
                        
                        TriggerServerEvent("AdminMenu:ban", idban, banTime, banReason, "ws")
                        nTable.banReasonOk = false
                        nTable.banTimeOk = false
                    end
                })
                RageUI.Button("Debannir avec WaveShield", "Debannir le joueur", {}, true, {
                    onSelected = function()
                        local idban = tonumber(voltre.fct.input("ID BAN du joueur"))
                        TriggerServerEvent('AdminMenu:unban',idban, "ws")
                    end
                })
            end
            if Config.Anticheat.votre_anticheat["others"] == true then
                --[[RageUI.Button("Bannir avec VolShield", "Bannir le joueur (ID TEMPORAIRE)", {}, true, {
                    onSelected = function()
                        local idban = tonumber(AdminMenu:input("ID Temporaire du joueur a ban", "", 3, false))
                        local banTime = AdminMenu:input("Temps de ban en jours (-1 = PERM)", "", 3, false)
                        local banReason = AdminMenu:input("Raison du ban", "", 25, false)
                        TriggerServerEvent("AdminMenu:ban", idban, banTime, banReason, "others")
                        nTable.banReasonOk = false
                        nTable.banTimeOk = false
                    end
                })]]
                RageUI.Button("Debannir avec VolShield", "Debannir le joueur", {}, true, {
                    onSelected = function()
                        local idban = tonumber(voltre.fct.input("ID BAN du joueur"))
                        TriggerServerEvent('AdminMenu:unban',idban, "others")
                    end
                })
            end
            --[[if (StaffHasPerm("GESTION_AC")) then
                for _, v in ipairs(nTable.banList) do
                    RageUI.Button("~s~(~b~#"..v.banid.."~s~) "..v.name, nil, {RightLabel = ""}, true, {
                        onSelected = function()
                            nTable.banID = v.banid
                            nTable.banNAME = v.name
                            nTable.banLICENSE = v.license
                            nTable.banRAISON = v.raison
                            nTable.banNOTE = v.note
                        end,
                        onActive = function()
                            RageUI.Info("Ban de "..ESX.Config("serverColor")..v.name.."~s~", {'~s~Raison : ', '~s~License : ', ESX.Config("serverColor")..v.license, "~s~Ban Id : ", "~s~Note : "}, {ESX.Config("serverColor")..v.raison, "","", ""..v.banid, ESX.Config("serverColor")..v.note})
                        end
                    }, subMenuAnticheat2)
                end
            end]]
        end)
        RageUI.IsVisible(subMenuAnticheat2, function()
            if (StaffHasPerm("GESTION_AC")) then
                RageUI.Button("~r~Débannir", nil, {}, true, {
                    onSelected = function()
                        voltre.fct.confirm("Êtes-vous sûr de vouloir débannir ce joueur ?", function(result)
                            if result then
                                ExecuteCommand("funban " .. nTable.banID)
                                RageUI.Visible(subMenuAnticheat2, false)
                                RageUI.Visible(subMenuAnticheat, true)
                            else
                                ESX.ShowNotification("Déban annulé.")
                            end
                        end)
                    end,                    
                    onActive = function()
                        RageUI.Info("Ban de "..ESX.Config("serverColor")..nTable.banNAME.."~s~", {'~s~Raison : ', '~s~License : ', ESX.Config("serverColor")..nTable.banLICENSE, "~s~Ban Id : ", "~s~Note : "}, {ESX.Config("serverColor")..nTable.banRAISON, "","", ""..nTable.banID, ESX.Config("serverColor")..nTable.banNOTE})
                    end
                })
                RageUI.Button("Modifier la note ", nil, {}, true, {
                    onSelected = function()
                        local note = voltre.fct.input("Note a ajouter", nTable.banNOTE.." ")
                        if note ~= nil then
                            TriggerServerEvent("vAdminMenu:addbannote", nTable.banID, note)
                            ESX.TriggerServerCallback("AdminMenu:getBanList", function(result)
                                nTable.banList = result
                            end)
                            for _, v in ipairs(nTable.banList) do
                                if v.banid == nTable.banID then
                                    nTable.banID = v.banid
                                    nTable.banNAME = v.name
                                    nTable.banLICENSE = v.license
                                    nTable.banRAISON = v.raison
                                    nTable.banNOTE = v.note
                                end
                            end
                        end
                    end,
                    onActive = function()
                        RageUI.Info("Ban de "..ESX.Config("serverColor")..nTable.banNAME.."~s~", {'~s~Raison : ', '~s~License : ', ESX.Config("serverColor")..nTable.banLICENSE, "~s~Ban Id : ", "~s~Note : "}, {ESX.Config("serverColor")..nTable.banRAISON, "","", ""..nTable.banID, ESX.Config("serverColor")..nTable.banNOTE})
                    end
                }, subMenuAnticheat)
            end
        end)

        RageUI.IsVisible(sub_Server_OwnedVehicles, function()
            if (StaffHasPerm("DEV")) then
                if platesearch1 == nil then
                    RageUI.Button("~s~Rechercher un véhicule", nil, {RightLabel = ""}, true, {
                        onSelected = function()
                            local input = voltre.fct.input("Plaque/Nom du véhicule")
                            if not input then return end
                            platesearch1 = string.lower(input)
                            --if plate ~= nil then
                            --    TriggerServerEvent("AdminMenu:checkVehiclePlateExist", plate)
                            --end
                        end
                    })                                    
                else
                    RageUI.Button("~s~Annuler la recherche", nil, {RightLabel = ""}, true, {
                        onSelected = function()
                            nTable.searchFindVhPlate = false
                            platesearch1 = nil
                        end
                    })
                end
                RageUI.Line()
                for _, v in ipairs(nTable.vehList) do
                    if platesearch1 ~= nil then
                        recherche = nil
                        if v.label ~= nil then
                            recherche = v.label
                        else
                            recherche = v.model
                        end
                        if string.find(string.lower(v.plate), platesearch1) or string.find(string.lower(recherche), platesearch1) or string.find(string.lower(v.model), platesearch1) then
                            if (v.label ~= nil) and GetLabelText(GetDisplayNameFromVehicleModel(v.model)) == "NULL" or GetLabelText(GetDisplayNameFromVehicleModel(v.model)) == nil then
                                RageUI.Button("~s~"..v.label, nil, {RightLabel = ESX.Config("serverColor")..v.plate}, true, {
                                    onSelected = function()
                                        nTable.vehBoutique = v.boutique
                                        nTable.vehLabel = v.label
                                        nTable.vehState = v.state
                                        nTable.vehType = v.type
                                        nTable.vehModel = v.model
                                        nTable.vehVehicle = v.vehicle
                                        nTable.vehPlate = v.plate
                                        nTable.vehOwner = v.owner
                                    end,
                                    onActive = function()
                                        RageUI.Info("Véhicule : "..ESX.Config("serverColor")..v.label, {
                                            "Nom du véhicule :",
                                            "Type du véhicule :",
                                            "Plaque du véhicule :",
                                            "Véhicule boutique :",
                                            "Véhicule dans une fourriére :",
                                        }, {
                                            ESX.Config("serverColor")..v.label,
                                            ESX.Config("serverColor")..v.type,
                                            ESX.Config("serverColor")..v.plate,
                                            ESX.Config("serverColor")..v.boutique,
                                            ESX.Config("serverColor")..v.state
                                        })
                                    end
                                }, sub_Server_OwnedVehicles_edit)
                            elseif v.label == nil then
                                RageUI.Button("~s~"..GetLabelText(GetDisplayNameFromVehicleModel(v.model)), nil, {RightLabel = ESX.Config("serverColor")..v.plate}, true, {
                                    onSelected = function()
                                        nTable.vehBoutique = v.boutique
                                        nTable.vehLabel = GetLabelText(GetDisplayNameFromVehicleModel(v.model))
                                        nTable.vehState = v.state
                                        nTable.vehType = v.type
                                        nTable.vehModel = v.model
                                        nTable.vehVehicle = v.vehicle
                                        nTable.vehPlate = v.plate
                                        nTable.vehOwner = v.owner
                                    end,
                                    onActive = function()
                                        RageUI.Info("Véhicule : "..ESX.Config("serverColor")..GetLabelText(GetDisplayNameFromVehicleModel(v.model)), {
                                            "Nom du véhicule :",
                                            "Type du véhicule :",
                                            "Plaque du véhicule :",
                                            "Véhicule boutique :",
                                            "Véhicule dans une fourriére :",
                                        }, {
                                            ESX.Config("serverColor")..GetLabelText(GetDisplayNameFromVehicleModel(v.model)),
                                            ESX.Config("serverColor")..v.type,
                                            ESX.Config("serverColor")..v.plate,
                                            ESX.Config("serverColor")..v.boutique,
                                            ESX.Config("serverColor")..v.state
                                        })
                                    end
                                }, sub_Server_OwnedVehicles_edit)
                            else
                                RageUI.Button("~s~"..v.label, nil, {RightLabel = "~b~"}, true, {
                                    onSelected = function()
                                        nTable.vehBoutique = v.boutique
                                        nTable.vehLabel = v.label
                                        nTable.vehState = v.state
                                        nTable.vehType = v.type
                                        nTable.vehModel = v.model
                                        nTable.vehVehicle = v.vehicle
                                        nTable.vehPlate = v.plate
                                        nTable.vehOwner = v.owner
                                    end,
                                    onActive = function()
                                        RageUI.Info("Véhicule : "..ESX.Config("serverColor")..v.label, {
                                            "Nom du véhicule :",
                                            "Type du véhicule :",
                                            "Plaque du véhicule :",
                                            "Véhicule boutique :",
                                            "Véhicule dans une fourriére :",
                                        }, {
                                            ESX.Config("serverColor")..v.label,
                                            ESX.Config("serverColor")..v.type,
                                            ESX.Config("serverColor")..v.plate,
                                            ESX.Config("serverColor")..v.boutique,
                                            ESX.Config("serverColor")..v.state
                                        })
                                    end
                                }, sub_Server_OwnedVehicles_edit)
                            end
                        end
                    else
                        if (v.label ~= nil) and GetLabelText(GetDisplayNameFromVehicleModel(v.model)) == "NULL" or GetLabelText(GetDisplayNameFromVehicleModel(v.model)) == nil and v.label ~= nil then
                            RageUI.Button("~s~"..v.label, nil, {RightLabel = ESX.Config("serverColor")..v.plate}, true, {
                                onSelected = function()
                                    ESX.TriggerServerCallback("AdminMenu:getOwnedVehList", function(result)
                                        nTable.vehList = result
                                    end)
                                    nTable.vehBoutique = v.boutique
                                    nTable.vehLabel = v.label
                                    nTable.vehState = v.state
                                    nTable.vehType = v.type
                                    nTable.vehModel = v.model
                                    nTable.vehVehicle = v.vehicle
                                    nTable.vehPlate = v.plate
                                    nTable.vehOwner = v.owner
                                end,
                                onActive = function()
                                    RageUI.Info("Véhicule : "..ESX.Config("serverColor")..v.label, {
                                        "Nom du véhicule :",
                                        "Type du véhicule :",
                                        "Plaque du véhicule :",
                                        "Véhicule boutique :",
                                        "Véhicule dans une fourriére :",
                                    }, {
                                        ESX.Config("serverColor")..v.label,
                                        ESX.Config("serverColor")..v.type,
                                        ESX.Config("serverColor")..v.plate,
                                        ESX.Config("serverColor")..v.boutique,
                                        ESX.Config("serverColor")..v.state
                                    })
                                end
                            }, sub_Server_OwnedVehicles_edit)
                        elseif v.label == nil then
                            RageUI.Button("~s~"..GetLabelText(GetDisplayNameFromVehicleModel(v.model)), nil, {RightLabel = ESX.Config("serverColor")..v.plate}, true, {
                                onSelected = function()
                                    ESX.TriggerServerCallback("AdminMenu:getOwnedVehList", function(result)
                                        nTable.vehList = result
                                    end)
                                    nTable.vehBoutique = v.boutique
                                    nTable.vehLabel = GetLabelText(GetDisplayNameFromVehicleModel(v.model))
                                    nTable.vehState = v.state
                                    nTable.vehType = v.type
                                    nTable.vehModel = v.model
                                    nTable.vehVehicle = v.vehicle
                                    nTable.vehPlate = v.plate
                                    nTable.vehOwner = v.owner
                                end,
                                onActive = function()
                                    RageUI.Info("Véhicule : "..ESX.Config("serverColor")..GetLabelText(GetDisplayNameFromVehicleModel(v.model)), {
                                        "Nom du véhicule :",
                                        "Type du véhicule :",
                                        "Plaque du véhicule :",
                                        "Véhicule boutique :",
                                        "Véhicule dans une fourriére :",
                                    }, {
                                        ESX.Config("serverColor")..GetLabelText(GetDisplayNameFromVehicleModel(v.model)),
                                        ESX.Config("serverColor")..v.type,
                                        ESX.Config("serverColor")..v.plate,
                                        ESX.Config("serverColor")..v.boutique,
                                        ESX.Config("serverColor")..v.state
                                    })
                                end
                            }, sub_Server_OwnedVehicles_edit)
                        else
                            RageUI.Button("~s~"..GetLabelText(GetDisplayNameFromVehicleModel(v.model)), nil, {RightLabel = ESX.Config("serverColor")..v.plate}, true, {
                                onSelected = function()
                                    ESX.TriggerServerCallback("AdminMenu:getOwnedVehList", function(result)
                                        nTable.vehList = result
                                    end)
                                    nTable.vehBoutique = v.boutique
                                    nTable.vehLabel = v.label
                                    nTable.vehState = v.state
                                    nTable.vehType = v.type
                                    nTable.vehModel = v.model
                                    nTable.vehVehicle = v.vehicle
                                    nTable.vehPlate = v.plate
                                    nTable.vehOwner = v.owner
                                end,
                                onActive = function()
                                    RageUI.Info("Véhicule : "..ESX.Config("serverColor")..GetLabelText(GetDisplayNameFromVehicleModel(v.model)), {
                                        "Nom du véhicule :",
                                        "Type du véhicule :",
                                        "Plaque du véhicule :",
                                        "Véhicule boutique :",
                                        "Véhicule dans une fourriére :",
                                    }, {
                                        ESX.Config("serverColor")..v.label,
                                        ESX.Config("serverColor")..v.type,
                                        ESX.Config("serverColor")..v.plate,
                                        ESX.Config("serverColor")..v.boutique,
                                        ESX.Config("serverColor")..v.state
                                    })
                                end
                            }, sub_Server_OwnedVehicles_edit)
                        end
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Server_OwnedVehicles_edit, function()
            RageUI.Separator("Nom du véhicule : " .. ESX.Config("serverColor") .. nTable.vehLabel)
            RageUI.Separator("Type du véhicule : " .. ESX.Config("serverColor") .. nTable.vehType)
            RageUI.Separator("Plaque du véhicule : " .. ESX.Config("serverColor") .. nTable.vehPlate)
        
            RageUI.Button("~s~Supprimer le véhicule", nil, { RightLabel = "" }, true, {
                onSelected = function()
                    local confirm = voltre.fct.confirm("Voulez-vous vraiment supprimer ce véhicule ?")
        
                    if not confirm then
                        return ESX.ShowNotification("⚠️ Suppression annulée")
                    end
        
                    TriggerServerEvent("vAdminMenu:deletegaragevh", nTable.vehModel, nTable.vehPlate)
                    ESX.TriggerServerCallback("AdminMenu:getOwnedVehList", function(result)
                        nTable.vehList = result
                    end)
        
                    Wait(100)
                    RageUI.GoBack()
                end
            })
        
            RageUI.Line()
        end)        
        RageUI.IsVisible(sub_Event, function()
            if (StaffHasPerm("GESTION_EVENT")) then
                RageUI.Button("Créer un Camion Blinder", nil, {}, true, {
                    onSelected = function()
                    end
                }, sub_Event_Create_Brinks)
                RageUI.Button("Gérer une Course", nil, {}, true, {
                    onSelected = function()
                    end
                }, sub_Event_Tracks)
                RageUI.Button("Créer une Course", nil, {}, true, {
                    onSelected = function()
                    end
                }, sub_Event_Create_Track)
                RageUI.Button("Créer un Event Cadeau Noel", "Un cadeau tombera du traineau du Père noël", {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Voulez-vous utiliser votre Position pour le Cadeau ?", true, {
                            {type = 'checkbox', label = 'Voulez-vous utiliser votre Position pour le Cadeau ?'},}, true)
                        if input then
                            TriggerServerEvent("voltre:staff:noel:start", GetEntityCoords(PlayerPedId()))
                        else
                            TriggerServerEvent("voltre:staff:noel:start", nil)
                        end
                    end
                })
                RageUI.Button("Créer une Chasse au tresor", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer une Chasse a l'homme", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer une Activiter Farm temporaire", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer un Event Squid Game", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer un Event Car Climb", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer un Event Endroit a protéger", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer un Event GF", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
                RageUI.Button("Créer un Event Halloween", "Disponible prochainement", {}, false, {
                    onSelected = function()
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Event_Tracks, function()
            RageUI.Button("Rechercher une course", nil, {}, true, {
                onSelected = function()
                    local input = voltre.fct.input("Rechercher une Course (Nom, Id)")
                    if not input then return end
                    searchTrack = string.lower(input)
                end
            })
            RageUI.Button("Arreter la Recherche", nil, {}, true, {
                onSelected = function()
                    searchTrack = nil
                end
            })
            for k,v in pairs(TrackList) do
                if searchTrack then
                    if string.find(string.lower(v.name), searchTrack) or string.find(string.lower(v.label), searchTrack) or string.find(string.lower(v.id), searchTrack) then
                        RageUI.Button(v.name.." - "..v.label.." ("..v.id..")", nil, {RightLabel = "Type: "..v.type}, true, {
                            onSelected = function()
                                SelectedTrack = v.id
                            end
                        }, sub_Event_Tracks_Edit)
                    end
                else
                    RageUI.Button(v.name.." - "..v.label.." ("..v.id..")", nil, {RightLabel = "Type: "..v.type}, true, {
                        onSelected = function()
                            SelectedTrack = v.id
                        end
                    }, sub_Event_Tracks_Edit)
                end
            end
        end)
        RageUI.IsVisible(sub_Event_Tracks_Edit, function()
            while TrackList[SelectedTrack] == nil do Wait(10) end
            RageUI.Separator(TrackList[SelectedTrack].label.." ("..TrackList[SelectedTrack].name..") - ID: "..TrackList[SelectedTrack].id.."")
            RageUI.Button("Se téléporter au Ped", nil, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerPedId(),vector3(TrackList[SelectedTrack].pedPosition.pos.x, TrackList[SelectedTrack].pedPosition.pos.y, TrackList[SelectedTrack].pedPosition.pos.z))
                end
            })
            RageUI.Button("Supprimer la course", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent("voltre:staff:track:delete", SelectedTrack)
                    RageUI.GoBack()
                end
            })
            RageUI.Line()
            for k,v in pairs(TrackList[SelectedTrack].lobby) do
                RageUI.Button("Salon #"..v.id.." ("..v.nbrPlayers.." Joueurs)", nil, {RightLabel = ""}, true, {
                    onSelected = function()
                        local Options = voltre.fct.input2("Que voulez-vous faire ?", true, {
                            {
                                type = 'select', label = 'Que voulez-vous faire ?', default = 1, description="", options = {
                                    {value = 1, label = "Ajouter un bot (Peut causer des bugs)"},
                                    {value = 2, label = "Faire qu'un bot termine la course (Peut causer des bugs)"},
                                    {value = 3, label = "Supprimer ce Lobby"}
                                }
                            }
                        })

                        if Options[1] == 1 then
                            ExecuteCommand("insertbot "..SelectedTrack.." "..v.id)
                        elseif Options[1] == 2 then
                            local Options2 = voltre.fct.input("Id Unique du bot qui Termine la course")
                            if Options2 then
                                ExecuteCommand("botfinish "..SelectedTrack.." "..v.id..Options2)
                            end
                        elseif Options[1] == 3 then
                            TriggerServerEvent("voltre:staff:track:closelobby",SelectedTrack, v.id)
                        end
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Event_Create_Track, function()
            if trackData == nil then trackData = {} end
            if trackData.drift == nil then trackData.drift = false end
            if trackData.firstperson == nil then trackData.firstperson = true end
            if trackData.speedRestabilisater == nil then trackData.speedRestabilisater = false end
            if trackData.collision == nil then trackData.collision = true end
            if trackData.maxPlayers == nil or type(trackData.maxPlayers) ~= "number" then trackData.maxPlayers = 5 end
            if trackData.minPlayers == nil or type(trackData.minPlayers) ~= "number" then trackData.minPlayers = 2 end
            if trackData.mise == nil or type(trackData.mise) ~= "number" then trackData.mise = 10000 end
            if trackData.zone == nil then trackData.zone = {} end
            if trackData.checkpoint == nil then trackData.checkpoint = {} end
            if trackData.spawn == nil then trackData.spawn = {} end
            if trackData.IndexType == nil then trackData.IndexType = 1 end
            if trackData.maxTime == nil then trackData.maxTime = 300000 end
            if trackData.checkpoint then
                for k,v in pairs(trackData.checkpoint) do
                    DrawMarker(42, v.pos.x, v.pos.y, v.pos.z + (v.size/2),  0.0, 0.0, 0.0,  0.0, 0.0, v.rotation.z,  v.size + 0.000001, v.size + 0.000001, v.size + 0.000001, 255, 255, 255, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(v.pos.x, v.pos.y, v.pos.z+0.15, ('CheckPoint '..k))
                end
            end
            if trackData.finisPos then
                DrawMarker(4, trackData.finisPos.pos.x, trackData.finisPos.pos.y, trackData.finisPos.pos.z+1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 5.0, 5.0, 5.0, 0, 255, 0, 255, false, false, 2, false, false, false, false)
                voltre.fct.draw.Text3DBar(trackData.finisPos.pos.x, trackData.finisPos.pos.y, trackData.finisPos.pos.z+0.15, ('Position de fin'))
            end
            if trackData.pedpos then
                DrawMarker(1, trackData.pedpos.pos.x, trackData.pedpos.pos.y, trackData.pedpos.pos.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 255, 255, 0, 255, false, false, 2, false, false, false, false)
                voltre.fct.draw.Text3DBar(trackData.pedpos.pos.x, trackData.pedpos.pos.y, trackData.pedpos.pos.z+0.15, ('Position du ped'))
            end
            if trackData.spawn then
                for k,v in pairs(trackData.spawn) do
                    if v.rotation == nil then v.rotation = {} v.rotation.z = 0.0 end
                    DrawMarker(26, v.pos.x, v.pos.y, v.pos.z-0.95 , 0.0, 0.0, 0.0, 0.0, 0.0, v.rotation.z, 1.55, 1.55, 1.55, 0, 0, 0, 255, false, false, 2, false, false, false, false)
                    voltre.fct.draw.Text3DBar(v.pos.x, v.pos.y, v.pos.z+0.15, ('Spawn Point '..k))
                end
            end
            for k,v in pairs(trackData.spawn) do
                if v.spawnpreviewveh ~= nil and v.spawnpreviewveh ~= "ecurie" and DoesEntityExist(v.spawnpreviewveh) then
                    local entity = v.spawnpreviewveh
                    SetEntityCoords(entity, v.pos)
                    SetEntityHeading(entity, v.heading)
                    SetVehicleOnGroundProperly(entity)
                else
                    if trackData.vehicules and Config.Event.Track.VehiculePacks[trackData.vehicules] == nil and v.spawnpreviewveh ~= "ecurie" then 
                        trackData.spawn[k].spawnpreviewveh = handlePreviewEventEntity(trackData.vehicules, 'vehicle')
                    end
                end
            end

            RageUI.Button("Nom de la Course", nil, {RightLabel = trackData.name}, true, {
                onSelected = function()
                    trackData.name = voltre.fct.input("Nom de la Course")
                end
            })
            RageUI.Button("Nom Affiché de la Course", nil, {RightLabel = trackData.label}, true, {
                onSelected = function()
                    trackData.label = voltre.fct.input("Label de la Course")
                end
            })
            RageUI.List("Type", {"Contre le temps (Classement Mensuel)", "Contre les joueurs (Inter-Joueur)"}, trackData.IndexType, nil, {}, true, {
                onListChange = function(Index)
                    trackData.IndexType = Index
                    if Index == 1 then
                        trackData.type = "timer"
                    elseif Index == 2 then
                        trackData.type = "players"
                    end
                end
            })
            if trackData.type == "players" then
                if trackData.minPlayers < 2 then trackData.minPlayers = 2 end
                if trackData.maxPlayers < trackData.minPlayers then trackData.maxPlayers = trackData.minPlayers end
                RageUI.Button("Nombre de joueur Minimum", nil, {RightLabel = trackData.minPlayers}, true, {
                    onSelected = function()
                        trackData.minPlayers = tonumber(voltre.fct.input("Nom de joueur minimum (Entre 2 et "..trackData.maxPlayers..")"))
                    end
                })
                RageUI.Button("Nombre de joueur Max", nil, {RightLabel = trackData.maxPlayers}, true, {
                    onSelected = function()
                        trackData.maxPlayers = tonumber(voltre.fct.input("Nom de joueur max"))
                    end
                })
            end
            RageUI.Button("Temps Maximum", nil, {RightLabel = (trackData.maxTime/60000).." Min"}, true, {
                onSelected = function()
                    trackData.maxTime = tonumber(voltre.fct.input("Temps maximum en minutes")) * 60000
                end
            })
            RageUI.Checkbox("Posibiliter de Drift", nil, trackData.drift, {}, {
                onChecked = function()
                    trackData.drift = true
                end,
                onUnChecked = function()
                    trackData.drift = false
                end
            })
            RageUI.Checkbox("Seulement premiere personne", nil, trackData.firstperson, {}, {
                onChecked = function()
                    trackData.firstperson = true
                end,
                onUnChecked = function()
                    trackData.firstperson = false
                end
            })
            if trackData.type == "players" then
                RageUI.Checkbox("Collision Inter-voiture", nil, trackData.collision, {}, {
                    onChecked = function()
                        trackData.collision = true
                    end,
                    onUnChecked = function()
                        trackData.collision = false
                    end
                })
            end
            --[[RageUI.Checkbox("Stabilisateur de vitesse", nil, trackData.speedRestabilisater, {}, {
                onChecked = function()
                    trackData.speedRestabilisater = true
                end,
                onUnChecked = function()
                    trackData.speedRestabilisater = false
                end
            })]]
            if trackData.type == "timer" then
                RageUI.Button("Récompenses", nil, {RightLabel = ">"}, true, {
                    onSelected = function()
                        
                    end
                }, sub_Event_Create_Track_Reward)
            end
            if trackData.type == "players" then
                RageUI.Button("Mise pour Participer", nil, {RightLabel = ESX.Math.GroupDigits(trackData.mise).."$"}, true, {
                    onSelected = function()
                        trackData.mise = tonumber(voltre.fct.input("Mise pour participer a la course"))
                    end
                })
            end
            RageUI.Button("Voiture", nil, {RightLabel = trackData.vehicules or "Aucune"}, true, {
                onSelected = function()
                    local vehicleList = {}
                    for k,v in pairs(Config.Event.Track.VehiculePacks["allEcuries"]) do
                        table.insert(vehicleList, {value = v, label = v..""})
                    end

                    table.insert(vehicleList, {value = "nil", label = "============================"})
                    for k,v in pairs(Config.Event.Track.VehiculePacks) do
                        if k == "allEcuries" then goto continue end
                        table.insert(vehicleList, {value = k, label = "Ecurie : "..k.." (Véhicule aléatoire)"})
                        ::continue::
                    end

                    local Options = voltre.fct.input2("Configuration de la voiture", true, {
                        {type = 'select', label = 'Voiture : ', default = "sultan", description="Veuillez choisir la Voiture/Ecurie pour la course", options=
                            vehicleList}
                    }, false)
                    if Options[1] == nil or Options[1] == "nil" then return end
                    if trackData.vehicules ~= Options[1] and Config.Event.Track.VehiculePacks[Options[1]] == nil then
                        for k,v in pairs(trackData.spawn) do
                            if DoesEntityExist(v.spawnpreviewveh) then
                                DeleteEntity(v.spawnpreviewveh)
                            end
                            trackData.spawn[k].spawnpreviewveh = nil
                        end
                    end
                    trackData.vehicules = Options[1]
                end
            })
            RageUI.Line()
            RageUI.Button("Ajouter un point de zone", nil, {}, true, {
                onSelected = function()
                    if trackData.name == nil then
                        return ESX.ShowNotification("~r~Veuillez d'abord entrer le nom")
                    end

                    local pos = GetEntityCoords(PlayerPedId())
                    table.insert(trackData.zone, vector2(pos.x, pos.y))

                    if zonetrack == nil then
                        zonetrack = PolyZone:Create({
                            vector2(pos.x, pos.y)
                        }, {
                            name = ("trackzone_%s"):format(trackData.name),
                            debugGrid = true
                        })
                    else
                        zonetrack.points[#zonetrack.points + 1] = vector2(pos.x, pos.y)
                    end
                end
            })

            if #trackData.zone > 0 then
                RageUI.Button("Retirer le dernier point de zone", nil, {}, true, {
                    onSelected = function()
                        trackData.zone[#trackData.zone] = nil

                        if zonetrack ~= nil then
                            zonetrack.points[#zonetrack.points] = nil
                        end

                        if #trackData.zone == 0 then
                            if zonetrack ~= nil then
                                zonetrack:destroy()
                                zonetrack = nil
                            end
                        end
                    end
                })

                RageUI.Button("Retirer tous les points de zone", nil, {}, true, {
                    onSelected = function()
                        if zonetrack ~= nil then
                            zonetrack:destroy()
                            zonetrack = nil
                        end

                        trackData.zone = {}
                    end
                })
            end
            RageUI.Line()
            RageUI.Button("Position du Ped", nil, {RightLabel = trackData.pedpos and "Défini" or nil}, true, {
                onSelected = function()
                    trackData.pedpos = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId())}
                end
            })
            RageUI.Button("Position de fin", nil, {RightLabel = trackData.finisPos and "Défini" or nil}, true, {
                onSelected = function()
                    trackData.finisPos = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId())}
                end
            })
            if trackData.type == "players" then
                RageUI.Button(('Ajouter des positions de spawn (%s/'..trackData.maxPlayers..') position'):format(trackData.spawn and #trackData.spawn or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                    onActive = function()
                        if IsControlJustPressed(0, 54) then
                            if DoesEntityExist(trackData.spawn[#trackData.spawn].spawnpreviewveh) then
                                DeleteEntity(trackData.spawn[#trackData.spawn].spawnpreviewveh)
                            end
                            if Config.Event.Track.VehiculePacks[trackData.vehicules] == nil then
                                while DoesEntityExist(trackData.spawn[#trackData.spawn].spawnpreviewveh) do
                                    DeleteEntity(trackData.spawn[#trackData.spawn].spawnpreviewveh)
                                    Wait(100)
                                end
                            end
                            trackData.spawn[#trackData.spawn] = nil
                        end
                    end,
                    onSelected = function()
                        if not trackData.spawn then
                            trackData.spawn = {}
                        end
                        if #trackData.spawn+1 > trackData.maxPlayers then return end
                        trackData.spawn[#trackData.spawn+1] = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId()), rotation = GetEntityRotation(PlayerPedId())}
                    end
                })
            else
                RageUI.Button("Position de spawn", nil, {RightLabel = trackData.spawn and "Défini" or nil}, true, {
                    onSelected = function()
                        trackData.spawn[1] = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId()), rotation = GetEntityRotation(PlayerPedId())}
                    end
                })
            end
            RageUI.Button(('Ajouter des positions de checkpoints (%s) position'):format(trackData.checkpoint and #trackData.checkpoint or 0), '\n[E] pour retirer la dernière position\n', {}, true, {
                onActive = function()
                    if IsControlJustPressed(0, 54) then
                        trackData.checkpoint[#trackData.checkpoint] = nil
                    end
                end,
                onSelected = function()
                    if not trackData.checkpoint then
                        trackData.checkpoint = {}
                    end
                    local Taille = voltre.fct.input("Taille du checkpoint (Entre 2 et 20)")
                    if Taille == nil then return end
                    Taille = tonumber(Taille)
                    if Taille < 2 or Taille > 20 then return end

                    trackData.checkpoint[#trackData.checkpoint+1] = {pos = GetEntityCoords(PlayerPedId()), heading = GetEntityHeading(PlayerPedId()), rotation = GetEntityRotation(PlayerPedId()), size = Taille}
                end
            })
        
            RageUI.Line()
            RageUI.Button("Confirmer la création", nil, {Color = {BackgroundColor = {0, 200, 0, 100}}}, true, {
                onSelected = function()
                    TriggerServerEvent("voltre:staff:createtracks", trackData)
                end
            })

        end)
        
        RageUI.IsVisible(sub_Event_Create_Track_Reward, function()
            if trackData.rewards == nil then trackData.rewards = {} end
            if trackData.rewards["weapons"] == nil then trackData.rewards["weapons"] = {} end
            if trackData.rewards["vehicules"] == nil then trackData.rewards["vehicules"] = {} end
            if trackData.rewards["items"] == nil then trackData.rewards["items"] = {} end
            if trackData.rewards["dirtycash"] == nil then trackData.rewards["dirtycash"] = 0 end
            if trackData.rewards["cash"] == nil then trackData.rewards["cash"] = 0 end
            RageUI.Button("Argent Sale", nil, {RightLabel = trackData.rewards["dirtycash"] == 0 and "Aucun" or ESX.Math.GroupDigits(trackData.rewards["dirtycash"]).."$"}, true, {
                onSelected = function()
                    trackData.rewards["dirtycash"] = tonumber(voltre.fct.input("Montant a donner en Argent Sale ? (0 = Aucun)"))
                end
            })
            RageUI.Button("Argent Propre", nil, {RightLabel = trackData.rewards["cash"] == 0 and "Aucun" or ESX.Math.GroupDigits(trackData.rewards["cash"]).."$"}, true, {
                onSelected = function()
                    trackData.rewards["cash"] = tonumber(voltre.fct.input("Montant a donner en Argent Propre ?"))
                end
            })
            RageUI.Line()
            RageUI.Button("Ajouter une arme", nil, {}, true, {
                onSelected = function()
                    local inputname = string.upper(voltre.fct.input("Nom de l'arme (Exemple: WEAPON_PISTOL)"))
                    if ESX.GetWeaponLabel(inputname) then 
                        table.insert(trackData.rewards["weapons"], {name = inputname, label = ESX.GetWeaponLabel(inputname)})
                    end
                end
            })
            RageUI.Button("Ajouter un véhicule", nil, {}, true, {
                onSelected = function()
                    local inputname = voltre.fct.input("Nom du véhicule (Exemple: sultan)")
                    ExecuteCommand("car "..inputname)
                    Wait(1100)
                    if IsPedInAnyVehicle(PlayerState.ped, false) then 
                        table.insert(trackData.rewards["vehicules"], {name = inputname})
                        ExecuteCommand("dv 2")
                    end
                end
            })
            RageUI.Button("Ajouter un item", nil, {}, true, {
                onSelected = function()
                    local inputname = voltre.fct.input("Nom de l'item (Exemple: bread)")
                    local number = voltre.fct.input("Nombre d'item (Exemple: 1)")
                    if ESX.GetItemLabel(inputname) then
                        table.insert(trackData.rewards["items"], {name = inputname, label = ESX.GetItemLabel(inputname), count = tonumber(number)})
                    end
                end
            })
            RageUI.Line()
            for k,v in pairs(trackData.rewards["weapons"]) do 
                RageUI.Button(v.name.." - "..v.label, nil, {}, true, {
                    onSelected = function()
                        trackData.rewards["weapons"][k] = nil
                    end
                })
            end
            for k,v in pairs(trackData.rewards["items"]) do 
                RageUI.Button(v.count.."X "..v.name.." - "..v.label, nil, {}, true, {
                    onSelected = function()
                        trackData.rewards["items"][k] = nil
                    end
                })
            end
            for k,v in pairs(trackData.rewards["vehicules"]) do 
                RageUI.Button(v.name, nil, {}, true, {
                    onSelected = function()
                        trackData.rewards["vehicules"][k] = nil
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Event_Create_Brinks, function()
            RageUI.Checkbox("Position aléatoire", nil, PostionAleatoire, {}, {
                onChecked = function()
                    PostionAleatoire = true
                end,
                onUnChecked = function()
                    PostionAleatoire = false
                end
            })
            if not PostionAleatoire then
                RageUI.Line()
                if nTable.PosCamionBlinder then 
                    DrawMarker(36, nTable.PosCamionBlinder.x, nTable.PosCamionBlinder.y, nTable.PosCamionBlinder.z-0.40, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, true, false, false, false)
                    voltre.fct.draw.Text3DBar(nTable.PosCamionBlinder.x, nTable.PosCamionBlinder.y, nTable.PosCamionBlinder.z+0.15, "Camion Blinder Spawn")
                end
                RageUI.Button("Position du Camion Blinder", nil, {}, true, {
                    onSelected = function()
                        nTable.PosCamionBlinder = GetEntityCoords(PlayerPedId())
                    end
                })
                RageUI.Separator("Nombre de palette(s) d'argent : "..#nTable.EventCamionProps)
                RageUI.Button("Ajouter une palette d'argent", nil, {}, true, {
                    onSelected = function()
                        table.insert(nTable.EventCamionProps, {pos = GetEntityCoords(PlayerPedId())})
                    end
                })
                if #nTable.EventCamionProps > 0 then
                    for k,v in pairs(nTable.EventCamionProps) do
                        DrawMarker(1, v.pos.x, v.pos.y, v.pos.z-1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.55, 0.55, 0.55, 240, 255, 0, 255, false, false, 2, false, false, false, false)
                        voltre.fct.draw.Text3DBar(v.pos.x, v.pos.y, v.pos.z+0.15, ('Palette id: '..k))
                    end
                    RageUI.Button("Retirer la derniere palette d'argent", nil, {}, true, {
                        onSelected = function()
                            nTable.EventCamionProps[#nTable.EventCamionProps] = nil
                        end
                    })
                    RageUI.Button("Retirer toutes les palettes d'argent", nil, {}, true, {
                        onSelected = function()
                            nTable.EventCamionProps = {}
                        end
                    })
                end
                RageUI.Line()
            end
            RageUI.Button("Commencer l'évenénement", nil, {RightLabel = ""}, true, {
                onSelected = function()
                    if PostionAleatoire then
                        TriggerServerEvent("voltre:startbrinkseventauto")
                    else
                        if nTable.PosCamionBlinder == nil then return end
                        if #nTable.EventCamionProps <= 1 then return end
                        TriggerServerEvent("voltre:startbrinksevent", nTable.PosCamionBlinder, nTable.EventCamionProps)
                    end
                end
            })
        end)
        RageUI.IsVisible(sub_Server_Staffs, function()
            RageUI.Button("Ajouter un staff", nil, {RightLabel = ""}, true, {
                onSelected = function()
                    local id = voltre.fct.input("ID Unique du joueur")
            
                    if id and tonumber(id) then
                        id = tonumber(id)
                        local rank = voltre.fct.input("Le rang (user, helper, mod, admin)")
            
                        if rank and rank ~= "" and (ESX.PlayerData.group == "fondateur" or rank ~= "fondateur" or rank ~= "responsable") then
                            local discord = voltre.fct.input("ID Discord du staff")
            
                            if discord and tonumber(discord) then
                                discord = tonumber(discord)
                                TriggerServerEvent("vAdminMenu:addstaffglobal", id, rank, discord)
                                
                                Wait(500)

                                ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result)
                                    nTable.staffListOffline = result
                                    ESX.ShowNotification("Staff ajouté avec succès")
                                end)
            
                            else
                                ESX.ShowNotification("Veuillez entrer un ID Discord valide")
                            end
                        else
                            ESX.ShowNotification("Veuillez entrer un rang valide")
                        end
                    else
                        ESX.ShowNotification("Veuillez entrer un ID Unique valide")
                    end
                end
            })
                              

            RageUI.Button("Supprimer un staff", nil, {RightLabel = ""}, true, {
                onSelected = function()
                    local idunique = voltre.fct.input("Id Unique de la personne")
            
                    if idunique and tonumber(idunique) then
                        idunique = tonumber(idunique)
            
                        if idunique == 1 then
                            ESX.ShowNotification("Tes qui ?")
                        else
                            TriggerServerEvent("AdminMenu:setRankbyIdUnique", idunique, "user")
                            Wait(100)
                            ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result)
                                nTable.staffListOffline = result
                            end)
                        end
                    else
                        ESX.ShowNotification("Veuiller entrer un nombre valide pour l'ID unique")
                    end
                end
            })            

            RageUI.Button("Gestions Report Staff", nil, {RightLabel = ""}, true, {
                onSelected = function()
                    
                end
            }, sub_Server_Staffs_Reports)
            RageUI.Line()
            for _, v in ipairs(nTable.staffListOffline) do
                if v.online then
                    RageUI.Button("~s~["..AdminMenu:rankTable(v.group).."] "..v.name.." (U"..v.idu..")", nil, {RightLabel = "~g~En-Ligne"}, true, {
                        onSelected = function()
                            nTable.name = v.name
                            nTable.identifier = v.identifier
                            nTable.group = v.group
                            nTable.nbrReportSTAFF = v.nbrReport
                            nTable.groupstaff = v.group
                            nTable.idunique = v.idu

                            ESX.TriggerServerCallback("Voltre:staff:getStaffNotes", function(result) 
                                nTable.AvisStaff = result
                            end, v.idu)
                        end,
                        onActive = function()
                            if v.staffmode then
                                LabelStaffMode111 = "Oui"
                            else
                                LabelStaffMode111 = "Non"
                            end
                            RageUI.Info("Staff : "..ESX.Config("serverColor")..v.name, {
                                "Group du staff :",
                                "Nombre de report pris en charge :",
                                "Mode staff actif :",
                            }, {
                                ESX.Config("serverColor")..v.group,
                                ESX.Config("serverColor")..v.nbrReport,
                                ESX.Config("serverColor")..LabelStaffMode111
                            })
                        end
                    }, sub_Server_Staffs_Select)
                else
                    RageUI.Button("~s~["..AdminMenu:rankTable(v.group).."] "..v.name.." (U"..v.idu..")", nil, {RightLabel = "~r~Hors-Ligne"}, true, {
                        onSelected = function()
                            nTable.name = v.name
                            nTable.identifier = v.identifier
                            nTable.group = v.group
                            nTable.nbrReportSTAFF = v.nbrReport
                            nTable.groupstaff = v.group
                            nTable.idunique = v.idu

                            ESX.TriggerServerCallback("Voltre:staff:getStaffNotes", function(result) 
                                nTable.AvisStaff = result
                            end, v.idu)
                        end,
                        onActive = function()
                            RageUI.Info("Staff : "..ESX.Config("serverColor")..v.name, {
                                "Group du staff :",
                                "Nombre de report pris en charge :",
                            }, {
                                ESX.Config("serverColor")..v.group,
                                ESX.Config("serverColor")..v.nbrReport,
                            })
                        end
                    }, sub_Server_Staffs_Select)
                end
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions, function()
            if nTable.source ~= nil then
                --RageUI.Button("Information sur "..ESX.Config("serverColor")..nTable.name, nil, {}, true, {}, sub_Player_InfoRP)
                RageUI.Checkbox(AdminMenu:colorByState(nTable.in_spectate).."Spectate le joueur", nil, nTable.in_spectate, {}, {
                    onChecked = function()
                        nTable.in_spectate = true
                        local PlayerId = GetPlayerFromServerId(nTable.source)
                        SpectatePlayer(GetPlayerPed(PlayerId))
                    end,
                    onUnChecked = function()
                        nTable.in_spectate = false
                        local PlayerId = GetPlayerFromServerId(nTable.source)
                        SpectatePlayer(GetPlayerPed(PlayerId))
                    end
                })
                RageUI.Line()
                RageUI.Button("Option de téléportation", nil, {}, true, {}, sub_Report_All_PlayerOptions_TP)
                RageUI.Button("Menu sanction", nil, {}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback("AdminMenu:getPlayerSanction", function(result)
                            nTable.sanction = result
                        end, nTable.source)
                    end
                }, sub_Report_All_PlayerOptions_Sanctions)
                RageUI.Line()
                RageUI.Button("Heal", nil, {}, (StaffHasPerm("HEAL")), {
                    onSelected = function()
                        ExecuteCommand(("%s %s"):format(Config.Admin.Commands.heal, nTable.source))
                    end
                })
                RageUI.Button("Revive", nil, {}, (StaffHasPerm("REVIVE")), {
                    onSelected = function()
                        ExecuteCommand("revive "..nTable.idunique)
                    end
                })
                --[[if (StaffHasPerm("KILL")) then
                    RageUI.Button("Tuer", nil, {}, true, {
                        onSelected = function()
                            
                            SetEntityHealth(PlayerPedId(nTable.source), health)
                            --ExecuteCommand(("kill %s"):format(nTable.source))
                            Wait(500)
                            
                        end
                    })
                end]]
                RageUI.Button("Envoyer un message", nil, {}, true, {
                    onSelected = function()
                        local message = voltre.fct.input("Message")
                        if message ~= nil then
                            ExecuteCommand(("msgstaff %s %s"):format(nTable.idunique, message))
                        else
                            ESX.ShowNotification("Veuiller décrire votre message")
                        end
                    end
                })
                RageUI.Button("Screenshot", nil, {}, (StaffHasPerm("SCREEN")), {
                    onSelected = function()
                        
                        TriggerServerEvent("voltre:staff:screenshotplayer", nTable.source)
                    end
                })
                RageUI.Checkbox(AdminMenu:freezeByState(nTable.playerFreeze), nil, nTable.playerFreeze, {}, {
                    onChecked = function()
                        nTable.playerFreeze = true
                        ExecuteCommand(("%s %s"):format(Config.Admin.Commands.freeze, nTable.source))
                    end,
                    onUnChecked = function()
                        nTable.playerFreeze = false
                        ExecuteCommand(("%s %s"):format(Config.Admin.Commands.unfreeze,nTable.source))
                    end
                })
                RageUI.Line()
                if (StaffHasPerm("GIVE_GARAGE_VEH")) then
                    RageUI.Button("Attribuer un véhicule", nil, {}, true, {
                        onSelected = function()
                            local targetPos = GetEntityCoords(PlayerPedId(nTable.source))
                            local veh = voltre.fct.input("Model du véhicule ex : sultan, cyclone")
                            if veh ~= nil then
                                local hash = GetHashKey(veh)
                                if IsModelValid(hash) then
                                    ESX.Game.SpawnVehicle(veh, {x = targetPos.x, y = targetPos.y, z = targetPos.z}, 90.0, function(vehicle)
                                        table.insert(nTable.vehicleSell, vehicle)
                                        TaskWarpPedIntoVehicle(PlayerPedId(nTable.source), vehicle, -1)
                                        SetModelAsNoLongerNeeded(veh)
                                        local plaque = AdminMenu:CreatePlate()
                                        local vehicleProps = ESX.Game.GetVehicleProperties(nTable.vehicleSell[#nTable.vehicleSell])
                                        vehicleProps.plate = plaque
                                        SetVehicleNumberPlateText(nTable.vehicleSell[#nTable.vehicleSell], plaque)
                                        TriggerServerEvent("AdminMenu:giveGarageVeh", vehicleProps, nTable.source, GetDisplayNameFromVehicleModel(veh))
                                    end)
                                else
                                    ESX.ShowNotification("Ce véhicule n'existe pas !")
                                end
                            end
                        end
                    })
                end
                RageUI.List("Give options : ", nTable.giveType, nTable.List, nil, {}, true, {
                    onListChange = function(Index)
                        nTable.List = Index;
                    end,

                    onSelected = function(Index)
                        if Index == 1 then
                            if (StaffHasPerm("GIVE_VEH")) then
                                local veh = voltre.fct.input("Model du véhicule")
                                if veh ~= nil then
                                    local model = GetHashKey(veh)
                                    if IsModelValid(model) then
                                        RequestModel(model)
                                        while not HasModelLoaded(model) do Wait(20) end
                                        
                                        TriggerServerEvent("AdminMenu:giveVeh", nTable.source, model, veh)
                                    else
                                        ESX.ShowNotification("Ce model n'existe pas !")
                                    end
                                else
                                    ESX.ShowNotification("Ce model n'existe pas !")
                                end
                            else
                                ESX.ShowNotification("Vous n'avez pas la permission !")
                            end
                        end

                        if Index == 2 then
                            if (StaffHasPerm("GIVE_MONEY")) then
                                local amount = voltre.fct.input("Montant d'argent en cash à donner")
                                if amount ~= nil then
                                    
                                    TriggerServerEvent("AdminMenu:giveMoneyCash", nTable.source, amount)
                                else
                                    ESX.ShowNotification("Montant Invalide")
                                end
                            else
                                ESX.ShowNotification("Vous n'avez pas la permission !")
                            end
                        end

                        if Index == 3 then
                            if (StaffHasPerm("GIVE_MONEY")) then
                                local amount = voltre.fct.input("Montant d'argent en banque à donner")
                                if amount ~= nil then
                                    
                                    TriggerServerEvent("AdminMenu:giveMoneyBank", nTable.source, amount)
                                else
                                    ESX.ShowNotification("Montant Invalide")
                                end
                            else
                                ESX.ShowNotification("Vous n'avez pas la permission !")
                            end
                        end

                        if Index == 4 then
                            if (StaffHasPerm("GIVE_MONEY")) then
                                local amount = voltre.fct.input("Montant d'argent sale à donner")
                                if amount ~= nil then
                                    
                                    TriggerServerEvent("AdminMenu:giveMoneyBlack", nTable.source, amount)
                                else
                                    ESX.ShowNotification("Montant Invalide")
                                end
                            else
                                ESX.ShowNotification("Vous n'avez pas la permission !")
                            end
                        end

                        if Index == 5 then
                            if (StaffHasPerm("GIVE_WEAPON_LICENSE")) then
                                TriggerServerEvent("AdminMenu:giveLicence", nTable.source, "weapon")
                            else
                                ESX.ShowNotification("Vous n'avez pas la permission !")
                            end
                        end

                        if Index == 6 then
                            if (StaffHasPerm("GIVE_DRIVE_LICENSE")) then
                                TriggerServerEvent("AdminMenu:giveLicence", nTable.source, "drive")
                            else
                                ESX.ShowNotification("Vous n'avez pas la permission !")
                            end
                        end
                    end
                })
                if (StaffHasPerm("WIPE")) then
                    RageUI.List("Wipe option(s) : ", nTable.wipeList, nTable.List2, nil, {}, true, {
                        onListChange = function(Index)
                            nTable.List2 = Index
                        end,
                    
                        onSelected = function(Index)
                            if Index == 1 then
                                voltre.fct.confirm("Êtes-vous sûr de vouloir wipe l'inventaire ?", function(result)
                                    if result then
                                        
                                        TriggerServerEvent("AdminMenu:clearPlayerInv", nTable.source)
                                    end
                                end)
                            elseif Index == 2 then
                                voltre.fct.confirm("Êtes-vous sûr de vouloir wipe ses armes ?", function(result)
                                    if result then
                                        
                                        TriggerServerEvent("AdminMenu:clearPlayerWeapon", nTable.source)
                                    end
                                end)
                            elseif Index == 3 then
                                voltre.fct.confirm("Êtes-vous sûr de vouloir wipe ses véhicules ?", function(result)
                                    if result then
                                        
                                        TriggerServerEvent("AdminMenu:clearPlayerVeh", nTable.source)
                                    end
                                end)
                            elseif Index == 4 then
                                voltre.fct.confirm("Êtes-vous sûr de vouloir wipe complètement ce joueur ?", function(result)
                                    if result then
                                        
                                        TriggerServerEvent("AdminMenu:wipe", nTable.source)
                                    end
                                end)
                            end
                        end
                    })                    
                end
            else
                RageUI.Separator("~r~Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Server_Staffs_Reports, function()
            RageUI.Button(("Rénitialiser les reports de la semaine"), nil, { RightLabel = "⚠" }, true, {
                onSelected = function()
                    local result = voltre.fct.confirm("Êtes-vous sûr ?")

                    if result == true then
                        TriggerServerEvent("voltre:staff:resetReportWeekly")
                    end
            
                    Wait(1000)
                    ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result, result2)
                        nTable.staffListOffline = result
                        nTable.topStaff = result2
                    end)
                end
            })                       
            RageUI.Button(("Top Semaine : %s"):format(nTable.topStaff.name), nil, {}, true, {
                onActive = function()
                    RageUI.Info(("Information sur ~b~%s~s~"):format(nTable.topStaff.name), {
                        "Semaine",
                        "Total",
                    }, {
                        ("Fermé (~b~%s~s~) Pris (~b~%s~s~)"):format(
                            nTable.topStaff.nbrReport_close_week,
                            nTable.topStaff.nbrReport_take_week),
                        ("Fermé (~b~%s~s~)"):format(nTable.topStaff.nbrReport),
                    })
                end,
                onSelected = function()

                end
            })
            RageUI.Line()
            if nTable.searchStaff then
                RageUI.Button("Annuler la recherche", nil, {}, true, {
                    onSelected = function()
                        nTable.searchStaff = nil
                    end
                })
            else
                RageUI.Button("Rechercher", nil, {}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Entrez un UID")
                
                        if not input or input == "" then
                            return ESX.ShowNotification("~r~Erreurs lors de la saisie des données")
                        end
                
                        nTable.searchStaff = input
                    end
                })
                
            end
            for _, v in ipairs(nTable.staffListOffline) do
                if nTable.searchStaff == nil then
                    RageUI.Button(("[%s] %s"):format(v.idu, v.name), nil, {}, true, {
                        onActive = function()
                            RageUI.Info(("Information sur ~b~%s~s~"):format(v.name), {
                                "Semaine",
                                "Total",
                            }, {
                                ("Fermé (~b~%s~s~) Pris (~b~%s~s~)"):format(v.nbrReport_close_week,
                                v.nbrReport_take_week),
                                ("Fermé (~b~%s~s~)"):format(v.nbrReport),
                            })
                        end,
                        onSelected = function()

                        end
                    })
                else
                    if string.match(string.lower(v.idu), string.lower(nTable.searchStaff)) or string.match(string.lower(v.name), string.lower(nTable.searchStaff)) then
                        RageUI.Button(("[%s] %s"):format(v.idu, v.name), nil, {}, true, {
                            onActive = function()
                                RageUI.Info(("Information sur ~b~%s~s~"):format(v.name), {
                                    "Semaine",
                                    "Total",
                                }, {
                                    ("Fermé (~b~%s~s~) Pris (~b~%s~s~)"):format(v.nbrReport_close_week,
                                    v.nbrReport_take_week),
                                    ("Fermé (~b~%s~s~)"):format(v.nbrReport),
                                })
                            end,
                            onSelected = function()

                            end
                        })
                    end
                end
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions_TP, function()
            local EntityLastCoords = GetEntityCoords(PlayerPedId(nTable.source))
            RageUI.Button("Se téléporter au joueur", nil, {RightBadge = RageUI.BadgeStyle.Star}, true, {
                onSelected = function()
                    ExecuteCommand("goto "..nTable.idunique)
                end
            })
            RageUI.Button("Téléporter le joueur à vous", nil, {RightBadge = RageUI.BadgeStyle.Star}, true, {
                onSelected = function()
                    ExecuteCommand("bring "..nTable.idunique)
                end
            })
            RageUI.Line()
            for k, v in pairs(Config.Admin.PlayerTeleportList) do
                RageUI.Button("Téléporter "..ESX.Config("serverColor")..v.label, nil, {RightBadge = RageUI.BadgeStyle.Star}, true, {
                    onSelected = function()
                        EntityLastCoords = GetEntityCoords(PlayerPedId(nTable.source))
                        Wait(1000)
                        TriggerServerEvent("voltre:staff:teleport:playertocoord", nTable.source, v.pos, v.label)
                    end
                })
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions_Ranks, function()
            if nTable.source ~= nil then
                for k, v in pairs(Config.Admin.RankList) do
                    if type(v) == "boolean" then goto continue end
                    if v.rank == "fondateur" or v.rank == "responsable" then
                    else
                        RageUI.Button(v.label, nil, {RightLabel = ESX.Config("serverColor").."Appliquer"}, true, {
                            onSelected = function()
                                
                                TriggerServerEvent("AdminMenu:setRank", nTable.source, v.rank, v.label)
                            end
                        })
                    end
                    ::continue::
                end
            else
                RageUI.Separator("~r~Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {RightBadge = RageUI.BadgeStyle.Alert}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions_Sanctions, function()
            if nTable.source ~= nil then
                if not nTable.sanctionOk then
                    RageUI.Button("Historique des sanctions ("..ESX.Config("serverColor")..#nTable.sanction.."~s~)", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("AdminMenu:getPlayerSanction", function(result)
                                nTable.sanction = result
                            end, nTable.source)
                        end
                    }, sub_Report_All_PlayerOptions_Sanctions_History)
                    RageUI.Line()
                    RageUI.Button("Jail", nil, {}, (StaffHasPerm("JAIL")), {
                        onSelected = function()

                        end
                    }, sub_Report_All_PlayerOptions_Sanctions_Jail)
                    RageUI.Button("Warn", nil, {}, (StaffHasPerm("WARN")), {
                        onSelected = function()
                            local warn = voltre.fct.input("Raison du warn")
                            if warn ~= nil then
                                
                                TriggerServerEvent("AdminMenu:warn", nTable.source, warn)
                                nTable.sanctionOk = true
                            end
                        end
                    })
                    RageUI.Button("Kick", nil, {}, (StaffHasPerm("KICK")), {
                        onSelected = function()
                            local reason = voltre.fct.input("Raison du kick")
                            if reason and reason ~= "" then
                                voltre.fct.confirm("Êtes-vous sûr de vouloir kick ce joueur ?", function(result)
                                    if result then
                                        nTable.sanctionOk = true
                                        
                                        TriggerServerEvent("AdminMenu:kickPlayer", nTable.source, reason)
                                    else
                                    end
                                end)
                            else
                                ESX.ShowNotification("Raison invalide")
                            end
                        end
                    })
                    
                    RageUI.Line()
                    RageUI.Button("Bannir", "Veuillez le faire avec le /ban", {RightBadge = RageUI.BadgeStyle.Alert}, (false), {}, sub_Report_All_PlayerOptions_Sanctions_Ban)
                else
                    RageUI.Separator(ESX.Config("serverColor").."La sanction à bien été appliqué")
                    RageUI.Button("Revinir en arrière", nil, {}, true, {
                        onSelected = function()
                            nTable.sanctionOk = false
                        end
                    }, sub_Players)
                end
            else
                RageUI.Separator(ESX.Config("serverColor").."Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions_Sanctions_Ban, function()
            if nTable.source ~= nil then
                RageUI.Button("Temps de bannissement", nil, {RightLabel = finalBanTime}, true, {
                    onSelected = function()
                        banTime = voltre.fct.input("Temps de ban en jours | 0~s~ = BAN perm")
                        if banTime ~= nil then
                            finalBanTime = ESX.Config("serverColor")..banTime.."~s~ jour(s)"
                            sendbanTime = banTime.." jours"
                            nTable.banTimeOk = true
                        end
                    end
                })
                RageUI.Button("Raison du bannissement", nil, {}, nTable.banTimeOk, {
                    onSelected = function()
                        banReason = voltre.fct.input("Raison du bannissement")
                        if banReason ~= nil then
                            finalBanReason = "~y~Raison :"..banReason
                            nTable.banReasonOk = true
                        end
                    end
                })
                if nTable.banReasonOk then
                    RageUI.Separator(finalBanReason)
                    RageUI.Line()
                    RageUI.Button("Valider le bannissement", ESX.Config("serverColor").."Après cette action vous ne pourrais plus revinir en arrière", {RightBadge = RageUI.BadgeStyle.Alert}, true, {
                        onSelected = function()
                                --print("sqlban "..nTable.source.." "..tonumber(banTime).." "..banReason.."")
                                ExecuteCommand(("ban %s %s %s"):format(nTable.idunique, banTime, banReason))
                                TriggerServerEvent("AdminMenu:ban", nTable.source, banTime, banReason)
                                nTable.banReasonOk = false
                                nTable.banTimeOk = false
                        end
                    })
                end
            else
                RageUI.Separator(ESX.Config("serverColor").."Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions_Sanctions_History, function()
            if nTable.source ~= nil then
                RageUI.List("Filtre(s) : ", nTable.histoSanction, nTable.List, nil, {}, true, {
                    onListChange = function(Index)
                        nTable.List = Index;
                    end
                })
                RageUI.Line()
                if nTable.List == 1 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "JAIL" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 2 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "WARN" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 3 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "Kick" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                elseif nTable.List == 4 then
                    for i = 1, #nTable.sanction, 1 do
                        if nTable.sanction[i].type == "BAN" then
                            RageUI.Button(nTable.sanction[i].type, "~y~Raison ~s~: "..nTable.sanction[i].raison.."\n~o~Auteur de la sanction~s~ : "..nTable.sanction[i].staff, {RightLabel = "~b~"..nTable.sanction[i].date}, true, {})
                        end
                    end
                end
            else
                RageUI.Separator(ESX.Config("serverColor").."Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {RightBadge = RageUI.BadgeStyle.Alert}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Report_All_PlayerOptions_Sanctions_Jail, function()
            if nTable.source ~= nil then
                if not nTable.jailFinish then
                    RageUI.Button("Durée de jail :", nil, {RightLabel = finalJailTime}, true, {
                        onSelected = function()
                            jailTime = voltre.fct.input("Temps en minutes de jail")
                            if jailTime ~= nil then
                                finalJailTime = ESX.Config("serverColor")..jailTime.."~s~ minute(s)"
                                nTable.jailTimeOk = true
                            end
                        end
                    })
                    RageUI.Button("Raison du Jail :", nil, {}, nTable.jailTimeOk, {
                        onSelected = function()
                            jailReason = voltre.fct.input("Raison du jail")
                            if jailReason ~= nil then
                                nTable.jailReasonOk = true
                                finalJailReason = "~y~Raison ~s~: "..jailReason
                            end
                        end
                    })
                    if nTable.jailReasonOk then
                        RageUI.Separator(finalJailReason)
                        RageUI.Line()
                        RageUI.Button("Envoyer le joueur en jail", nil, {RightBadge = RageUI.BadgeStyle.Alert}, true, {
                            onSelected = function()
                                ExecuteCommand(("jail %s %s"):format(nTable.source, jailTime, jailReason))
                                --TriggerServerEvent("AdminMenu:jail", nTable.source, jailTime, jailReason, GetPlayerName(PlayerId()))
                                nTable.jailFinish = true
                            end
                        })
                    end
                else
                    RageUI.Separator(ESX.Config("serverColor").."Le joueur a bien été mis en jail")
                    RageUI.Button("Revinir en arrière", nil, {}, true, {
                        onSelected = function()
                            nTable.jailFinish = false
                            nTable.jailReasonOk = false
                            nTable.jailFinish = false
                            finalJailReason = ""
                            finalJailTime = ""
                        end
                    }, sub_Players)
                end
            else
                RageUI.Separator(ESX.Config("serverColor").."Le joueur n'est plus connecter")
                RageUI.Button("Revinir en arrière", nil, {}, true, {}, sub_Players)
            end
        end)
        RageUI.IsVisible(sub_Server_Staffs_Select, function()
            RageUI.InfoPanel({
                title = "Staff : "..ESX.Config("serverColor")..nTable.name,
                items = {
                    { label = "Pseudo", value = ESX.Config("serverColor")..nTable.name },
                    { label = "ID Unique", value = ESX.Config("serverColor")..nTable.idunique },
                    { label = "Groupe", value = ESX.Config("serverColor")..nTable.groupstaff },
                    { label = "Nombre de report", value = ESX.Config("serverColor")..nTable.nbrReportSTAFF },
                }
            })
            RageUI.Button("Informations sur les Avis", nil, {}, true, {
                onSelected = function()
                    ESX.TriggerServerCallback("Voltre:staff:getStaffNotes", function(result) 
                        nTable.AvisStaff = result
                    end, nTable.idunique)
                end
            }, sub_Server_Staffs_Select_Reviews)    
            if group ~= "fondateur" then
                RageUI.Separator(ESX.Config("serverColor").."Tu ne peux pas demote un fondateur !")
            elseif nTable.idunique == myidunique then
                RageUI.Separator(ESX.Config("serverColor").."Tu ne peux pas changer ton rank !")
            else
                RageUI.Button("Changer le nom du staff", nil, {RightLabel = ESX.Config("serverColor").."Appliquer"}, true, {
                    onSelected = function()
                        local input = voltre.fct.input("Nouveau nom pour le staff")
                
                        if input and input ~= "" then
                            TriggerServerEvent("AdminMenu:setNamebyIdUnique", nTable.idunique, input)
                            Wait(100)
                            ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result, result2)
                                nTable.staffListOffline = result
                            end)
                            Wait(100)
                            for _, v in ipairs(nTable.staffListOffline) do
                                if v.idu == nTable.idunique then
                                    nTable.name = v.name
                                    nTable.identifier = v.identifier
                                    nTable.group = v.group
                                    nTable.nbrReportSTAFF = v.nbrReport
                                    nTable.groupstaff = v.group
                                    nTable.idunique = v.idu
                                end
                            end
                        else
                            print("Erreur : Nom invalide ou vide")
                        end
                    end
                })                    
                RageUI.Button("Supprimer des staffs", nil, {RightLabel = ESX.Config("serverColor").."Appliquer"}, true, {
                    onSelected = function()
                        --TriggerServerEvent("vAdminMenu:deletestaff", nTable.idunique, nTable.name)
                        TriggerServerEvent("AdminMenu:setRankbyIdUnique", nTable.idunique, "user")
                        Wait(100)
                        RageUI.GoBack()
                        ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result)
                            nTable.staffListOffline = result
                        end)
                    end
                })
                RageUI.Line()
                for k, v in pairs(Config.Admin.RankList) do
                    if type(v) == "boolean" then goto continue end
                    RageUI.Button(v.label, nil, {RightLabel = ESX.Config("serverColor").."Appliquer~s~ →"}, v.can, {
                        onSelected = function()
                            --TriggerServerEvent("vAdminMenu:rankstaff", nTable.idunique, v.rank, v.label)
                            --TriggerServerEvent("AdminMenu:setRank", nTable.source, v.rank, v.label)
                            TriggerServerEvent("AdminMenu:setRankbyIdUnique", nTable.idunique, v.rank)
                            Wait(100)
                            ESX.TriggerServerCallback("AdminMenu:getStaffListOffline", function(result)
                                nTable.staffListOffline = result
                            end)
                            Wait(100)
                            for _, v in ipairs(nTable.staffListOffline) do
                                if v.idu == nTable.idunique then
                                    nTable.name = v.name
                                    nTable.identifier = v.identifier
                                    nTable.group = v.group
                                    nTable.nbrReportSTAFF = v.nbrReport
                                    nTable.groupstaff = v.group
                                    nTable.idunique = v.idu
                                end
                            end
                        end
                    }) 
                    ::continue::
                end
            end

        end)

        RageUI.IsVisible(sub_Server_Staffs_Select_Reviews, function()
            while nTable.AvisStaff == nil do 
                return RageUI.Separator("Chargement en cours...")
            end
            local totalNbr = 0
            local totalFakeNbr = 0
            local pourcentageFake = 0
            local moyenneTimeTake = 0
            local moyenneNote = 0
            local totaltake = 0
            local totalNote = 0
            for k,v in pairs(nTable.AvisStaff) do
                totaltake += v.reportInfo.timeBTWCreateAndTake
                if v.playerInfo.note then  
                    totalNote += v.playerInfo.note
                end
                totalNbr += 1
                if v.Verif.pourcentToBeFakeReport > 65 then
                    totalFakeNbr += 1
                end
            end
            if totalNbr > 0 then
                moyenneTimeTake = totaltake / totalNbr
                moyenneNote = totalNote / totalNbr
            end
            pourcentageFake = (totalFakeNbr / totalNbr) * 100

            -- RageUI.Separator("Nombre de report avec un % de faux élevée : ~b~"..totalFakeNbr.."~s~/"..totalNbr.." ("..math.floor(pourcentageFake).."%)")
            -- RageUI.Separator("Temps moyen pour prendre un report : ~b~"..ESX.Math.Round(moyenneTimeTake, 1).."~s~ sec")
            -- RageUI.Separator("Note Moyenne : ~y~"..ESX.Math.Round(moyenneNote, 1).."~s~/5")
            
            RageUI.InfoPanel({
                title = "",
                items = {
                    { label = "Nombre de report", value = ESX.Config("serverColor")..totalNbr },
                    { label = "Nombre de report avec un % de faux élevée", value = ESX.Config("serverColor")..totalFakeNbr.."/"..totalNbr.." ("..math.floor(pourcentageFake).."%)" },
                    { label = "Temps moyen pour prendre un report", value = ESX.Config("serverColor")..ESX.Math.Round(moyenneTimeTake, 1).." sec" },
                    { label = "Note Moyenne", value = ESX.Config("serverColor")..ESX.Math.Round(moyenneNote, 1).."/5" },
                }
            })

            for k,v in pairs(nTable.AvisStaff) do
                if v.playerInfo.note == nil then v.playerInfo.note = 6 end
                RageUI.Button(v.playerInfo.name.." (U"..v.playerInfo.idunique..") - "..v.Verif.pourcentToBeFakeReport.."%", 
                "Description du report: "..v.reportInfo.description.."\nChance d'être un faux report: "..v.Verif.pourcentToBeFakeReport.."%\nNote: "..v.playerInfo.note.."/5\nTemps pour prendre le report: "..v.reportInfo.timeBTWCreateAndTake.." sec" , 
                {RightLabel = Stars[v.playerInfo.note]}, true, {
                    onSelected = function()
                        
                    end
                })
            end
            if totalNbr == 0 then
                RageUI.Separator("Aucun avis ⭐")
            end
        end)
        RageUI.IsVisible(sub_Settings_Other_GiveVehicle, function()
            RageUI.Checkbox('Attribuer a un job', nil, vhForJob, {}, {
                onChecked = function()
                    vhForJob = true
                end,
                onUnChecked = function()
                    vhForJob = false
                    string3 = nil
                end
            })
            RageUI.Checkbox('Plaque Aléatoire', "Recommander !", plateAutomatic, {}, {
                onChecked = function()
                    plateAutomatic = true
                end,
                onUnChecked = function()
                    plateAutomatic = false
                end
            })
            RageUI.Line()
            if not vhForJob then
                RageUI.Button("Joueur seléctionné", "Votre réponse doit être un ID", { RightLabel = defineorNot(string1) }, true, {
                    onSelected = function()
                        string1 = voltre.fct.input('ID Du joueur')
                        put = false
                    end
                })
            else
                RageUI.Button("Job seléctionné", "Votre réponse doit être un setjob", { RightLabel = defineorNot(string1) }, true, {
                    onSelected = function()
                        string1 = voltre.fct.input('Setjob Du job')
                        put = false
                    end
                })
            end
            RageUI.Button("Voiture seléctionné", "Votre réponse doit être un ~HUD_COLOUR_NET_PLAYER22~Model de voiture telle que rmodrs6, adder", { RightLabel = defineorNot(string2) }, true, {
                onSelected = function()
                    string2 = voltre.fct.input('Model de la voiture', false, 20., "small_text")
                    if string2 ~= nil then
                        put2 = false
                    else
                        ESX.ShowHelpNotification("Votre réponse est ~r~incorrect")
                    end
                end
            })
            if not plateAutomatic then
                RageUI.Button("Plaque", nil, { RightLabel = defineorNot(string3) }, true, {
                    onSelected = function()
                        string3 = voltre.fct.input('Plaque de la voiture', false, 20., "small_text")
                        if string3 ~= nil then
                            put3 = false
                        else
                            ESX.ShowHelpNotification("Votre réponse est ~r~incorrect")
                        end
                    end
                })
            end
            RageUI.List("Type de véhicule", Type, INDEXFDP, nil, {}, true, {
                onListChange = function(Index, Item)
                    INDEXFDP = Index;
                    if Item.Value == "car" then
                        select_type = "car"
                    elseif Item.Value == "aircraft" then
                        select_type = "aircraft"
                    elseif Item.Value == "boat" then
                        select_type = "boat"
                    end
                end
            })
            if not vhForJob then
                RageUI.Checkbox('Véhicule boutique', nil, vhBoutique, {}, {
                    onChecked = function()
                        vhBoutique = true
                        vhBoutique2 = 1
                    end,
                    onUnChecked = function()
                        vhBoutique = false
                        vhBoutique2 = 0
                    end
                })
            end
            RageUI.Button("~g~Confirmer", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent("Kayce:AddVehToClient", string1, string2, string3, select_type, vhBoutique2, vhForJob, plateAutomatic)
                    RageUI.CloseAll()
                    string1 = nil
                    string2 = nil
                    string3 = nil
                    vhForJob = false
                end
            })
        end)

        if not RageUI.Visible(sub_Server_World_Vehicles_Create) then
            if worldVehicle['vehicle'] ~= nil and DoesEntityExist(worldVehicle['vehicle']) then
                DeleteEntity(worldVehicle['vehicle'])
            end
        end
        if not RageUI.Visible(sub_Players) and not RageUI.Visible(sub_Player) then
            ClosePedMenuAdmin()
        end
        if not RageUI.Visible(AdminMainMenu) and not
            RageUI.Visible(sub_Players) and not
            RageUI.Visible(sub_Player) and not
            RageUI.Visible(sub_Player_InfoRP) and not
            RageUI.Visible(sub_Player_InfoHRP) and not
            RageUI.Visible(sub_Player_Give_Items) and not
            RageUI.Visible(sub_Player_Inventory) and not
            RageUI.Visible(sub_Player_Instance) and not
            RageUI.Visible(sub_Player_Garage) and not
            RageUI.Visible(subMenu7) and not
            RageUI.Visible(sub_Player_History_Sanctions) and not
            RageUI.Visible(sub_Player_Give_Weapons) and not
            RageUI.Visible(subMenu11) and not
            RageUI.Visible(sub_Player_SetJob) and not
            RageUI.Visible(sub_Player_SetJob_Grades) and not
            RageUI.Visible(sub_Reports) and not
            RageUI.Visible(sub_Settings_Vehicle) and not
            RageUI.Visible(sub_Settings_Other) and not
            RageUI.Visible(sub_Settings_Personal) and not
            RageUI.Visible(sub_Settings_Other_Peds) and not
            RageUI.Visible(sub_Settings_Other_TP) and not
            RageUI.Visible(sub_Report) and not
            RageUI.Visible(sub_Report_PlayerOptions) and not
            RageUI.Visible(sub_Report_All_PlayerOptions) and not
            RageUI.Visible(sub_Report_All_PlayerOptions_TP) and not
            RageUI.Visible(sub_Report_All_PlayerOptions_Ranks) and not
            RageUI.Visible(sub_Report_All_PlayerOptions_Sanctions) and not
            RageUI.Visible(sub_Report_All_PlayerOptions_Sanctions_Ban) and not
            RageUI.Visible(sub_Report_All_PlayerOptions_Sanctions_History) and not
            RageUI.Visible(sub_Report_All_PlayerOptions_Sanctions_Jail) and not
            RageUI.Visible(sub_Server_Streamers) and not
            RageUI.Visible(sub_Server_PlayersInFarming) and not
            RageUI.Visible(sub_Server) and not

            RageUI.Visible(allPlayersMenu) and not
            RageUI.Visible(allPlayersMenuSelect) and not
            
            RageUI.Visible(sub_Server_PlayersATA) and not

            RageUI.Visible(sub_Server_Jobs) and not
            RageUI.Visible(sub_Server_Props) and not
            RageUI.Visible(sub_Server_Props_Selected) and not
            RageUI.Visible(openCoffreListMenu) and not
            RageUI.Visible(openSelectedCoffre) and not
            RageUI.Visible(sub_Server_World_Vehicles) and not
            RageUI.Visible(sub_Server_World_Vehicles_Create) and not
            
            RageUI.Visible(sub_Server_Weather) and not

            RageUI.Visible(sub_Server_Elevators) and not
            RageUI.Visible(sub_Server_Elevators_Create) and not
            RageUI.Visible(sub_Server_Elevators_Create_Points) and not

            RageUI.Visible(sub_Server_Robbery) and not
            RageUI.Visible(sub_Server_Robbery_Brinks_Pendings) and not
            RageUI.Visible(sub_Server_Robbery_Fleeca_Create) and not
            RageUI.Visible(sub_Server_Robbery_Fleecas) and not
            RageUI.Visible(sub_Server_Robbery_Brinks_List) and not
            
            RageUI.Visible(sub_Server_Laboratories) and not
            RageUI.Visible(sub_Server_Announce) and not
            RageUI.Visible(sub_Server_Videos) and not
            RageUI.Visible(sub_Server_Laboratories_list) and not
            RageUI.Visible(sub_Server_Laboratories_list_edit) and not
            RageUI.Visible(sub_Server_Laboratories_create) and not

            RageUI.Visible(sub_Server_Companies) and not
            RageUI.Visible(sub_Server_Companies_Selected) and not
            RageUI.Visible(sub_Server_Companies_Selected_SetJob) and not
            RageUI.Visible(sub_Server_Companies_Selected_Members) and not
            RageUI.Visible(sub_Server_Companies_Selected_Garage) and not
            RageUI.Visible(sub_Server_Companies_Create_Farm) and not
            RageUI.Visible(sub_Server_Companies_Create_Bar) and not
            RageUI.Visible(sub_Server_Companies_Create_Restaurant) and not
            RageUI.Visible(sub_Server_Companies_Selected_Crafts) and not
            RageUI.Visible(sub_Server_Companies_Selected_Crafts_Create) and not
            RageUI.Visible(sub_Server_Companies_Create_Restaurant_Crafts) and not
            RageUI.Visible(sub_Server_Companies_Create_Restaurant_Crafts_Create) and not
            RageUI.Visible(sub_Server_Companies_Selected_Restaurant_Brand) and not
            RageUI.Visible(sub_Server_Companies_Selected_Restaurant_OrderPoints) and not
            RageUI.Visible(sub_Server_Companies_Create_Mecano) and not
            RageUI.Visible(sub_Server_Companies_Create_Police) and not
            RageUI.Visible(sub_Server_Companies_Create_Ambulance) and not

            RageUI.Visible(sub_Server_Garages) and not
            RageUI.Visible(sub_Server_Garages_create) and not
            RageUI.Visible(sub_Server_Garages_delete) and not
            RageUI.Visible(sub_Server_Garages_edit) and not
            RageUI.Visible(sub_Server_Garages_edit_select) and not

            RageUI.Visible(sub_DevTools) and not
            RageUI.Visible(sub_DevTools_Coords) and not
            RageUI.Visible(sub_DevTools_Markers) and not
            RageUI.Visible(sub_DevTools_DrawRect) and not
            RageUI.Visible(sub_DevTools_Props) and not
            RageUI.Visible(sub_DevTools_Props_List) and not
            RageUI.Visible(sub_DevTools_Props_Spawn) and not
            RageUI.Visible(sub_DevTools_JsonConfigs) and not
            RageUI.Visible(sub_DevTools_Cutscenes) and not
            RageUI.Visible(sub_DevTools_JsonConfigs_Config) and not
            RageUI.Visible(sub_DevTools_JsonConfigs_Config_View) and not

            RageUI.Visible(sub_Server_Boutique) and not
            RageUI.Visible(sub_Server_Boutique_UniqueVehicles) and not
            RageUI.Visible(sub_Server_Boutique_UniqueVehicles_Edit) and not
            RageUI.Visible(sub_Server_Boutique_UniqueVehicles_Create) and not
            RageUI.Visible(sub_Server_Properties) and not
            RageUI.Visible(sub_Server_Properties_PlayersIn) and not
            RageUI.Visible(subMenuMarkersGestion) and not
            RageUI.Visible(subMenuMarkersModif) and not
            RageUI.Visible(createmarker) and not
            RageUI.Visible(markersjoblist) and not
            RageUI.Visible(actionmarkers) and not
            RageUI.Visible(actionmarkers2) and not
            RageUI.Visible(sub_Server_GunFightZones) and not
            RageUI.Visible(sub_Server_GunFightZones_Create) and not
            RageUI.Visible(sub_Server_GunFightZones_List) and not
            RageUI.Visible(sub_Server_GunFightZones_List_Select) and not
            RageUI.Visible(subMenuEconomie) and not
            RageUI.Visible(subMenuAnticheat) and not
            RageUI.Visible(subMenuAnticheat2) and not
            RageUI.Visible(sub_Server_Drugs) and not
            RageUI.Visible(sub_Server_Drugs_create) and not
            RageUI.Visible(sub_Server_Drugs_list) and not
            RageUI.Visible(sub_Server_Drugs_list_edit) and not
            RageUI.Visible(sub_Server_Drugs_list_edit_pos) and not
            RageUI.Visible(sub_Server_Drugs_sell) and not
            RageUI.Visible(sub_Server_Territories) and not
            RageUI.Visible(sub_Server_Territories_edit) and not
            RageUI.Visible(sub_Server_Territories_shop) and not
            RageUI.Visible(sub_Server_Territories_shop_add_item) and not
            RageUI.Visible(sub_Server_Territories_shop_add_item_list) and not
            RageUI.Visible(sub_Server_Territories_shop_add_weapon) and not
            RageUI.Visible(sub_Server_Territories_shop_add_weapon_list) and not
            RageUI.Visible(sub_Server_Territories_create) and not
            RageUI.Visible(sub_Server_Safezones) and not
            RageUI.Visible(sub_Server_Safezones_create) and not
            RageUI.Visible(sub_Server_Safezones_edit) and not
            RageUI.Visible(subMenuJailList) and not
            RageUI.Visible(subMenuJailList2) and not
            RageUI.Visible(subMenuTenueList) and not
            RageUI.Visible(subMenuTenueList2) and not
            RageUI.Visible(subMenuAccessoireList) and not
            RageUI.Visible(subMenuAccessoireList2) and not
            RageUI.Visible(sub_Server_OwnedVehicles) and not
            RageUI.Visible(sub_Server_OwnedVehicles_edit) and not
            RageUI.Visible(sub_Players_ByUID) and not
            RageUI.Visible(sub_Player_ByIdUnique) and not
            RageUI.Visible(sub_Player_ByIdUnique_give_items) and not
            RageUI.Visible(sub_Player_ByIdUnique_give_weapons) and not
            RageUI.Visible(sub_Player_ByIdUnique_garage) and not
            RageUI.Visible(sub_Player_ByIdUnique_inventory_weapons) and not
            RageUI.Visible(sub_Player_ByIdUnique_inventory_weapons_select) and not
            RageUI.Visible(sub_Player_ByIdUnique_jailinfo) and not
            RageUI.Visible(sub_Player_ByIdUnique_InfoHRP) and not
            RageUI.Visible(sub_Player_ByIdUnique_InfoRP) and not
            RageUI.Visible(sub_Player_ByIdUnique_inventory) and not
            RageUI.Visible(sub_Player_ByIdUnique_history_connection) and not
            RageUI.Visible(sub_Player_ByIdUnique_history_sanctions) and not
            RageUI.Visible(sub_Player_ByIdUnique_boutique) and not
            RageUI.Visible(sub_Player_ByIdUnique_boutique_packs) and not
            RageUI.Visible(sub_Event) and not
            RageUI.Visible(sub_Event_Create_Brinks) and not
            RageUI.Visible(sub_Event_Create_Track) and not
            RageUI.Visible(sub_Event_Create_Track_Reward) and not
            RageUI.Visible(sub_Event_Tracks) and not
            RageUI.Visible(sub_Event_Tracks_Edit) and not
            RageUI.Visible(sub_Server_Staffs) and not
            RageUI.Visible(sub_Server_Staffs_Select) and not
            RageUI.Visible(sub_Server_Staffs_Select_Reviews) and not
            RageUI.Visible(sub_Settings_Other_GiveVehicle) and 
            not RageUI.Visible(sub_Server_Staffs_Reports) and 
            not RageUI.Visible(sub_Server_Factions) and 
            not RageUI.Visible(sub_Server_Factions_Create) and 
            not RageUI.Visible(sub_Server_Factions_List) and 
            not RageUI.Visible(sub_Server_Factions_List_Select) and 
            not RageUI.Visible(sub_Server_Factions_List_Select_Members) and 
            not RageUI.Visible(sub_Server_Factions_List_Select_Garage) and 
            not RageUI.Visible(sub_Server_Factions_List_Select_Tablet) and 
            not RageUI.Visible(sub_Server_Factions_List_Select_Tablet_Stats) and 
            not RageUI.Visible(sub_Settings_Other_CreateItem) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_1) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_11) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_12) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_2) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_21) and 
            not RageUI.Visible(sub_Settings_Other_AdvancedWipe_sub_22)
        then
            AdminMainMenu = RMenu:DeleteType('AdminMainMenu')
        end
        Wait(1)
    end
end)



RegisterKeyMapping("openAdmin", "Ouvrir le menu d'Administration", "keyboard", "F9")
RegisterCommand("openAdmin", function()
    if ESX.PlayerData.group ~= "user" then
        MenuAdmin(Config.GroupeGrade[mygroup], mygroup)
    end
end, false)


RegisterKeyMapping("tpMarket", "TP Marker (Staff)", "keyboard", Config.Admin.Controls.tpMarker)
RegisterCommand("tpMarket", function()
    if ESX.PlayerData.group ~= "user" then
        if nTable.staffMode then
            local plyPed = PlayerPedId()
            local waypointHandle = GetFirstBlipInfoId(8)
    
            if DoesBlipExist(waypointHandle) then
                CreateThread(function()
                    local waypointCoords = GetBlipInfoIdCoord(waypointHandle)
                    local foundGround, zCoords, zPos = false, -500.0, 0.0
    
                    while not foundGround do
                        zCoords = zCoords + 10.0
                        RequestCollisionAtCoord(waypointCoords.x, waypointCoords.y, zCoords)
                        Wait(0)
                        foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, zCoords)
    
                        if not foundGround and zCoords >= 2000.0 then
                            foundGround = true
                        end
                    end
    
                    SetPedCoordsKeepVehicle(plyPed, waypointCoords.x, waypointCoords.y, zPos)
                    ESX.ShowNotification('~g~Vous avez été téléporté avec succès !')
                end)
            else
                ESX.ShowNotification(ESX.Config("serverColor")..'Aucun~s~ marqueur n\'a été placé')
            end
        end
    end
end, false)


RegisterNetEvent("AdminMenu:Revive")
AddEventHandler("AdminMenu:Revive", function(player)
    local xPlayer = ESX.GetPlayerFromId(player)
    ExecuteCommand("revive "..xPlayer.idunique)
    ESX.ShowNotification(ESX.Config("serverColor").."Vous avez revive :~g~"..player)
end)




function DrawTextOnScreen(text)
   SetTextProportional(0) -- Might not be needed. Play around with it I guess
   SetTextFont(4) -- Font for the text we are drawing
   SetTextOutline()
   SetTextScale(0.4,0.4)
   SetTextColour(255,255,255, 255)
   SetTextEntry("STRING") -- Initiates a new string for our text
   AddTextComponentString(text) -- Sets the text
   DrawText(0.8, 0.85) -- Draws the text (x, y on your screen)
end 

function sendStaffInfo()
    pcall(function()
        ShowInfo("Informations staff", {
            {left = "Joueurs en ligne", leftIcon = "fas fa-users", right = PlayerCount.."/"..voltre.data.server.maxplayers, color = "rgb("..ESX.Config("r")..","..ESX.Config("g")..","..ESX.Config("b")..")"},
            {left = "Reports ouverts / pris", leftIcon = "fas fa-flag", right = ESX.Table.SizeOf(nTable.reportList).." ∕ "..nTable.takenReporttt, color = "rgb("..ESX.Config("r")..","..ESX.Config("g")..","..ESX.Config("b")..")"},
            {left = "Admins en service", leftIcon = "fas fa-shield-alt", right = StaffCount, color = "rgb("..ESX.Config("r")..","..ESX.Config("g")..","..ESX.Config("b")..")"},
        }, "info_dialog_staff")
    end)
end 

function toggleShowReport()
    nTable.adminHud = not nTable.adminHud
    Citizen.CreateThread(function()
        while nTable.adminHud do
            sendStaffInfo()
            Wait(1000)
        end 
        pcall(function()
            HideInfo()
        end)
    end)
end


--[[Citizen.CreateThread(function()
    voltre.fct.waitPlayerLoaded()

    while true do
        loopFrames = 2500

        if ESX.GetPlayerData()['group'] ~= 'user' and nTable.Service then
            for k,v in pairs(PlayersShow) do 
                local playerPos = v.coords
    
                local distance = #(GetEntityCoords(PlayerPedId())-v.coords)
    
                if distance < 20 then
                    if distance < 10 then
                        loopFrames = 0
                        local text = ('Joueur Tué : %s\nDétail du tueur %s\nRaison : %s\nArme : %s'):format(v.killedPlayer, v.playerName, v.reason, v.loadout)
                        ESX.Game.Utils.DrawText3D(v.coords, text, 0.75, 4)
                    end
                end
            end
        end

        Wait(loopFrames)
    end
end)]]

local BlipsJoueursLoin = {}
local CreatedBlipsJoueursLoin = {}
local ActivePlayers = {}

RegisterNetEvent("voltre:staff:recevieBlips")
AddEventHandler("voltre:staff:recevieBlips", function(result)
    for k,v in pairs(ActivePlayers) do
        if result[GetPlayerServerId(v)] ~= nil then
            result[GetPlayerServerId(v)] = nil
        end
    end
    BlipsJoueursLoin = result
    for k,v in pairs(CreatedBlipsJoueursLoin) do
        RemoveBlip(v)
    end
    Wait(500)
    CreatedBlipsJoueursLoin = {}
    for k,v in pairs(BlipsJoueursLoin) do
        CreatedBlipsJoueursLoin[k] = AddBlipForCoord(vector3(v.x, v.y,0))
        SetBlipSprite(CreatedBlipsJoueursLoin[k], 1)
        SetBlipScale(CreatedBlipsJoueursLoin[k], 0.85)
        SetBlipColour(CreatedBlipsJoueursLoin[k], 3)
        SetBlipCategory(CreatedBlipsJoueursLoin[k], 7)
        SetBlipRotation(CreatedBlipsJoueursLoin[k], 0)

        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString("Joueurs (Loins)")
        EndTextCommandSetBlipName(CreatedBlipsJoueursLoin[k])
    end
end)

CreateThread(function()
    while true do
        if isadmin == true then
            if nTable.blipActive then
                ActivePlayers = GetActivePlayers()
                for _, player in pairs(ActivePlayers) do
                    local ped = GetPlayerPed(player)
                    local blip = GetBlipFromEntity( ped )
                    if not DoesBlipExist( blip ) then
                        blip = AddBlipForEntity(ped)
                        SetBlipCategory(blip, 7)
                        SetBlipScale( blip,  0.85 )
                        ShowHeadingIndicatorOnBlip(blip, true)
                        SetBlipSprite(blip, 1)
                        SetBlipColour(blip, 0)
                    end
                    SetBlipNameToPlayerName(blip, player)
                    local veh = GetVehiclePedIsIn(ped, false)
                    local blipSprite = GetBlipSprite(blip)
                    if IsEntityDead(ped) or GetEntityHealth(ped) == 104 then
                        if blipSprite ~= 303 then
                            SetBlipSprite( blip, 303 )
                            SetBlipColour(blip, 1)
                            ShowHeadingIndicatorOnBlip( blip, false )
                        end
                    elseif veh ~= nil then
                        if IsPedInAnyBoat( ped ) then
                            if blipSprite ~= 427 then
                                SetBlipSprite( blip, 427 )
                                SetBlipColour(blip, 0)
                                ShowHeadingIndicatorOnBlip( blip, false )
                            end
                        elseif IsPedInAnyHeli( ped ) then
                            if blipSprite ~= 43 then
                                SetBlipSprite( blip, 43 )
                                SetBlipColour(blip, 0)
                                ShowHeadingIndicatorOnBlip( blip, false )
                            end
                        elseif IsPedInAnyPlane( ped ) then
                            if blipSprite ~= 423 then
                                SetBlipSprite( blip, 423 )
                                SetBlipColour(blip, 0)
                                ShowHeadingIndicatorOnBlip( blip, false )
                            end
                        elseif IsPedInAnyPoliceVehicle( ped ) then
                            if blipSprite ~= 137 then
                                SetBlipSprite( blip, 137 )
                                SetBlipColour(blip, 0)
                                ShowHeadingIndicatorOnBlip( blip, false )
                            end
                        elseif IsPedInAnySub( ped ) then
                            if blipSprite ~= 308 then
                                SetBlipSprite( blip, 308 )
                                SetBlipColour(blip, 0)
                                ShowHeadingIndicatorOnBlip( blip, false )
                            end
                        elseif IsPedInAnyVehicle( ped ) then
                            if blipSprite ~= 225 then
                                SetBlipSprite( blip, 225 )
                                SetBlipColour(blip, 0)
                                ShowHeadingIndicatorOnBlip( blip, false )
                            end
                        else
                            SetBlipSprite( blip, 1 )
                            SetBlipColour(blip, 0)
                            ShowHeadingIndicatorOnBlip( blip, true )
                        end
                    else
                        if blipSprite ~= 1 then
                            SetBlipSprite( blip, 1 )
                            SetBlipColour(blip, 0)
                            ShowHeadingIndicatorOnBlip( blip, true )
                        end
                    end
                    if veh then
                        SetBlipRotation( blip, math.ceil( GetEntityHeading( veh ) ) )
                    else
                        SetBlipRotation( blip, math.ceil( GetEntityHeading( ped ) ) )
                    end
                end
                Wait(1)
            else
                for k,v in pairs(CreatedBlipsJoueursLoin) do
                    RemoveBlip(v)
                    CreatedBlipsJoueursLoin[k] = nil
                end
                for _, player in pairs(GetActivePlayers()) do
                    local blip = GetBlipFromEntity( GetPlayerPed(player) )
                    if blip ~= nil then
                        RemoveBlip(blip)
                    end
                end
                Wait(3000)
            end
        else
            Wait(5000)
        end
    end
end)

local CreatedBlips = {}

function ActiveTirAppel()
    for k,v in pairs(CreatedBlips) do
        Citizen.CreateThread(function()
            local blipId = AddBlipForCoord(v.data.x, v.data.y, v.data.z)
            SetBlipSprite(blipId, 161)
            SetBlipScale(blipId, 0.4)
            SetBlipColour(blipId, 3)
            
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString('Staff: Coup de feu')
            EndTextCommandSetBlipName(blipId)
    
            table.insert(CreatedBlips, {id = blipId, data = data})
            Wait(60 * 1000)
            if DoesBlipExist(blipId) then
                RemoveBlip(blipId)
            end
            for _,x in pairs(CreatedBlips) do if x.id == blipId then table.remove(CreatedBlips, k) end end
        end)
    end
end

function DesactiveTirAppel()
    for k,v in pairs(CreatedBlips) do
        RemoveBlip(v.id)
    end
end

RegisterNetEvent("voltre:staff:recevieAppelTir", function(data)
    if not nTable.tirAppels then return end
    Citizen.CreateThread(function()
        local blipId = AddBlipForCoord(data.x, data.y, data.z)
        SetBlipSprite(blipId, 161)
        SetBlipScale(blipId, 0.4)
        SetBlipColour(blipId, 3)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString('Staff: Coup de feu')
        EndTextCommandSetBlipName(blipId)

        table.insert(CreatedBlips, {id = blipId, data = data})
        Wait(60 * 1000)
        if DoesBlipExist(blipId) then
            RemoveBlip(blipId)
        end
        for _,x in pairs(CreatedBlips) do if x.id == blipId then table.remove(CreatedBlips, k) end end
    end)
end)

RegisterNetEvent("MP:freeze")
AddEventHandler("MP:freeze", function(bool)
    FreezeEntityPosition(PlayerPedId(), bool)
end)

local OldCoords = nil

function SpectatePlayer(targetPed)
    local playerPed = PlayerPedId()

    if targetPed == playerPed then nTable.in_spectate = false return end
        
    if nTable.in_spectate then
        OldCoords = GetEntityCoords(playerPed)
        SetEntityCoords(targetPed, GetEntityCoords(targetPed, false).x, GetEntityCoords(targetPed, false).z , GetEntityCoords(targetPed, false).y)
        SetEntityInvincible(playerPed, true)
        local targetx,targety,targetz = table.unpack(GetEntityCoords(targetPed, false))
        RequestCollisionAtCoord(targetx, targety, targetz)
        NetworkSetInSpectatorMode(true, targetPed)
    else
        SetEntityCoords(targetPed, OldCoords.x, OldCoords.z , OldCoords.y)
        SetEntityInvincible(playerPed, false)
        local targetx,targety,targetz = table.unpack(GetEntityCoords(targetPed, false))
        RequestCollisionAtCoord(targetx, targety, targetz)
        NetworkSetInSpectatorMode(false, targetPed)
    end
end

function godMod(bool)
    CreateThread(function()
        if bool then
            while nTable.invincible do
                SetEntityInvincible(PlayerPedId(), true)
                SetEntityHealth(PlayerPedId(), 200)
                SetEntityMaxHealth(PlayerPedId(), 200)
                Wait(1)
            end
        else
            SetEntityInvincible(PlayerPedId(), false)
        end
    end)
end


function godmodvehicle(bool)
    CreateThread(function()
        if bool then
            if IsPedSittingInAnyVehicle(PlayerPedId()) then
                while nTable.godmodvehicle do
                    local veh = ESX.Game.GetClosestVehicle(PlayerCoords)
                    SetVehicleFixed(veh)
                    SetVehicleDeformationFixed(veh)
                    SetVehicleDirtLevel(veh, 0.0)
                    SetVehicleEngineHealth(veh, 1000.0)
                    Wait(1000)
                end
            else
                ESX.ShowNotification('Vous n\'êtes pas dans un véhicule</C>')
            end
        end
    end)
end


function SpawnCar(bool)
    CreateThread(function()
        if bool then
            while nTable.spawncarr do
                if IsPedShooting(GetPlayerPed(-1)) then
                    local entity = GetPlayerPed(-1)
                    local heading = GetEntityHeading(entity)
                    local coords = GetEntityCoords(entity)
                    local vehiclemodel = "0x1B38E955"
                    local vel = GetEntityVelocity(PlayerPedId())
                    local velmax = vel*100
                    SetPedCanRagdoll(entity, false)
                    ESX.Game.SpawnVehicle("policet", coords, heading, function(vehicle)
                        ClearPedTasksImmediately(PlayerPedId())
                        SetPedCanRagdoll(entity, false)
                        SetVehicleNumberPlateText(vehicle, 'VOLTRE') 
                        SetVehicleEngineOn(vehicle, true, true, false)
                        SetVehicleForwardSpeed(vehicle, 100)
                        SetEntityVelocity(vehicle, velmax)
                    end)
                end
                Wait(1)
            end
        end
    end)
end

function getEntity(player) -- function To Get Entity Player Is Aiming At
    local _, entity = GetEntityPlayerIsFreeAimingAt(player)
    return entity
end

function aimCheck(player)
    return IsPedShooting(player)
end


function setCoords(bool)
    CreateThread(function()
        if bool then
            while nTable.setCoord do
                local pedPos = GetEntityCoords(PlayerPedId())
                local h = GetEntityHeading(PlayerPedId())
                Visual.Subtitle("~r~X: ~s~"..pedPos.x.."~o~ Y: ~s~"..pedPos.y..ESX.Config("serverColor").." Z: "..pedPos.z.."\n~b~H: "..h)
                Wait(1)
            end
        end
    end)
end
RegisterNetEvent("AdminMenu:setCoords")
AddEventHandler("AdminMenu:setCoords", function(coords)
    SetEntityCoords(PlayerPedId(), coords)
    
end)

RegisterNetEvent("AdminMenu:takeScreenShot")
AddEventHandler("AdminMenu:takeScreenShot", function(type)
    exports['voltre-deps']:requestScreenshotUpload(type, 'files[]', function(data)
        local resp = json.decode(data)
    end)
    
end)


local gamerTags = {}
local timerr = 0
local lastRequestGamertagChange = nil

-- ======================================================================
-- Helpers de rendu pour les gamertags staff (overlay screen-space)
-- ======================================================================

-- Dessine une ligne de texte centrée à des coords écran 2D normalisées.
-- La taille reste constante quelle que soit la distance.
local function StaffDrawScreenLine(x, y, text, scale, r, g, b, a)
    SetTextScale(0.0, scale or 0.28)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(r or 220, g or 220, b or 220, a or 230)
    SetTextDropshadow(0, 0, 0, 0, 220)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    DrawText(x, y)
end

-- Dessine un rectangle screen-space pour les blocs de fond (semi-transparent)
local function StaffDrawBlockBg(x, y, w, h, r, g, b, a)
    DrawRect(x, y, w, h, r or 0, g or 0, b or 0, a or 110)
end

-- Couleurs (palette douce, pas flash)
local C = {
    label   = {170, 170, 180},  -- gris léger pour labels
    value   = {230, 230, 230},  -- blanc cassé pour valeurs neutres
    name    = {245, 245, 245},  -- nom RP (presque blanc)
    accent  = {120, 175, 220},  -- bleu doux (IDs / accents)
    vip     = {220, 180, 90},   -- or doux
    vie_ok  = {130, 200, 130},  -- vert doux
    vie_mid = {220, 200, 110},  -- jaune doux
    vie_low = {220, 130, 90},   -- orange doux
    vie_crit= {220, 90, 90},    -- rouge doux
    job     = {180, 200, 220},  -- bleu-gris (légal)
    illegal = {200, 150, 180},  -- mauve doux (illégal)
    new     = {220, 195, 90},   -- jaune doux pour NEW
    pack    = {210, 150, 200},  -- rose doux pour PACK GF
    kill    = {200, 130, 130},  -- rouge doux
    death   = {170, 170, 175},  -- gris
    report  = {210, 175, 110},  -- ambre doux
}

local function HealthColor(percent)
    if percent <= 0 then return C.vie_crit[1], C.vie_crit[2], C.vie_crit[3] end
    if percent > 70 then return C.vie_ok[1], C.vie_ok[2], C.vie_ok[3] end
    if percent > 40 then return C.vie_mid[1], C.vie_mid[2], C.vie_mid[3] end
    if percent > 15 then return C.vie_low[1], C.vie_low[2], C.vie_low[3] end
    return C.vie_crit[1], C.vie_crit[2], C.vie_crit[3]
end

local function FormatPlaytime(secs)
    secs = tonumber(secs) or 0
    if secs <= 0 then return "0m" end

    local d = math.floor(secs / 86400)
    local h = math.floor((secs % 86400) / 3600)
    local m = math.floor((secs % 3600) / 60)

    local parts = {}
    if d > 0 then table.insert(parts, ("%dj"):format(d)) end
    if h > 0 then table.insert(parts, ("%dh"):format(h)) end
    if m > 0 or #parts == 0 then table.insert(parts, ("%dm"):format(m)) end
    return table.concat(parts, " ")
end

--local uniqueid = 0
function showNames(bool)
    local oldBool = isNameShown
    isNameShown = bool
    if not voltre.cooldown and lastRequestGamertagChange ~= bool then
        voltre.fct.cooldown(2500)
        lastRequestGamertagChange = bool
        TriggerServerEvent("voltre:staff:changegamertag", bool, oldBool)
    end
    if isNameShown then
        -- Thread de rendu HUD (60fps) pour l'overlay screen-space au-dessus des gamertags
        CreateThread(function()
            while isNameShown do
                Wait(0)
                local myCoords = PlayerState.coords
                if not myCoords then myCoords = GetEntityCoords(PlayerPedId()) end
                local advanced = nTable.gamerTag2 == true
                local maxDist = advanced and 30.0 or 25.0

                for _, player in ipairs(GetActivePlayers()) do
                    local ped = GetPlayerPed(player)
                    if ped ~= 0 and DoesEntityExist(ped) then
                        local pedCoords = GetEntityCoords(ped, false)
                        local dist = #(myCoords - pedCoords)
                        if dist < maxDist and IsEntityOnScreen(ped) and not IsEntityOccluded(ped) then
                            local fetching = RetrievePlayersDataByID(GetPlayerServerId(player))
                            if fetching and fetching.idunique then
                                local headZ = pedCoords.z + (IsPedInAnyVehicle(ped, false) and 0.55 or 1.0)
                                local anchorZ = headZ + (advanced and 0.0 or 0.30)
                                local onScreen, sx, sy = World3dToScreen2d(pedCoords.x, pedCoords.y, anchorZ)
                                if onScreen then
                                    if not advanced then
                                        -- if fetching.new then
                                        --     StaffDrawScreenLine(sx, sy, "(NEW)", 0.30, C.new[1], C.new[2], C.new[3], 240)
                                        -- elseif fetching.havegfpack then
                                        --     StaffDrawScreenLine(sx, sy, "[PACK GF]", 0.28, C.pack[1], C.pack[2], C.pack[3], 235)
                                        -- elseif fetching.vip then
                                        --     StaffDrawScreenLine(sx, sy, "[VIP]", 0.28, C.vip[1], C.vip[2], C.vip[3], 235)
                                        -- end
                                    else
                                        local lh         = 0.018  -- hauteur d'une ligne
                                        local blockGap   = 0.008  -- espace entre blocs
                                        local mainScale  = 0.30
                                        local subScale   = 0.26
                                        local smallScale = 0.24

                                        local lines = {}
                                        local function pushLine(text, scale, r, g, b)
                                            lines[#lines+1] = {text = text, scale = scale, r = r, g = g, b = b}
                                        end
                                        local function pushGap()
                                            lines[#lines+1] = {gap = true}
                                        end

                                        local maxHp = GetEntityMaxHealth(ped) - 100
                                        local curHp = GetEntityHealth(ped) - 100
                                        if maxHp <= 0 then maxHp = 100 end
                                        if curHp < 0 then curHp = 0 end
                                        local pct = math.floor((curHp / maxHp) * 100)
                                        local hr, hg, hb = HealthColor(pct)
                                        local armor = GetPedArmour(ped) or 0
                                        local vieText
                                        if armor > 0 then
                                            vieText = ("VIE: %d / %d  (+%d arm)"):format(curHp, maxHp, armor)
                                        else
                                            vieText = ("VIE: %d / %d"):format(curHp, maxHp)
                                        end
                                        pushLine(vieText, mainScale, hr, hg, hb)
                                        pushGap()

                                        local nameLine = ""
                                        local hasVip = fetching.vip and true or false
                                        if hasVip then nameLine = "~y~[VIP]~s~ " end
                                        nameLine = nameLine .. ("[%s] "):format(fetching.source or "?")
                                        if fetching.firstname or fetching.lastname then
                                            nameLine = nameLine .. (("%s %s"):format(fetching.firstname or "", fetching.lastname or "")):gsub("^%s+", ""):gsub("%s+$", "")
                                        else
                                            nameLine = nameLine .. (GetPlayerName(player) or "?")
                                        end
                                        pushLine(nameLine, mainScale, C.name[1], C.name[2], C.name[3])

                                        local badgeBits = {}
                                        if fetching.new then badgeBits[#badgeBits+1] = "NEW" end
                                        if fetching.havegfpack then badgeBits[#badgeBits+1] = "PACK GF" end
                                        -- local rankSuffix = Config.Admin.RankListGamerTag[fetching.permission_group]
                                        local rankSuffix = Config.Admin.RankListLabel[fetching.permission_group]
                                        if rankSuffix and rankSuffix ~= "" then
                                            local clean = rankSuffix:gsub("^%s*%-%s*", "")
                                            badgeBits[#badgeBits+1] = clean
                                        end
                                        if #badgeBits > 0 then
                                            pushLine(table.concat(badgeBits, "  ·  "), smallScale, C.new[1], C.new[2], C.new[3])
                                        end
                                        pushGap()

                                        do
                                            local idu = fetching.idunique or "?"
                                            local pt = FormatPlaytime(fetching.playtime)
                                            local txt = ("ID Unique: U%s   |   Temps Jeu: %s"):format(idu, pt)
                                            pushLine(txt, subScale, C.accent[1], C.accent[2], C.accent[3])
                                        end

                                        do
                                            local jobLabel = fetching.job and (fetching.job.label or fetching.job.name) or "Aucun"
                                            local job2Label = fetching.job2 and (fetching.job2.label or fetching.job2.name) or "Aucun"
                                            pushLine(("Metier: %s   |   Illegal: %s"):format(jobLabel, job2Label), subScale, C.job[1], C.job[2], C.job[3])
                                        end
                                        pushGap()

                                        do
                                            local kills = fetching.staffKills or 0
                                            local deaths = fetching.staffDeaths or 0
                                            local rMade = fetching.staffReportsMade or 0
                                            local rActive = fetching.staffReportsActive or 0
                                            local statsLine = ("Kills: %d   |   Morts: %d   |   Reports: %d%s"):format(
                                                kills, deaths, rMade,
                                                rActive > 0 and (" ("..rActive.." actif"..(rActive > 1 and "s" or "")..")") or ""
                                            )
                                            local r, g, b
                                            if kills >= 5 or rActive > 0 then
                                                r, g, b = C.kill[1], C.kill[2], C.kill[3]
                                            else
                                                r, g, b = C.report[1], C.report[2], C.report[3]
                                            end
                                            pushLine(statsLine, subScale, r, g, b)
                                        end

                                        local totalH = 0
                                        for i = 1, #lines do
                                            if lines[i].gap then totalH = totalH + blockGap
                                            else totalH = totalH + lh end
                                        end
                                        local startY = sy - totalH
                                        if startY < 0.02 then startY = 0.02 end

                                        local bgW = 0.24
                                        --StaffDrawBlockBg(sx, startY + totalH/2, bgW, totalH + 0.012, 0, 0, 0, 95)

                                        local cy = startY
                                        for i = 1, #lines do
                                            local L = lines[i]
                                            if L.gap then
                                                cy = cy + blockGap
                                            else
                                                StaffDrawScreenLine(sx, cy, L.text, L.scale, L.r, L.g, L.b, 235)
                                                cy = cy + lh
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)

        CreateThread(function()
            while isNameShown do
                timerr = timerr + 1
                for _, player in pairs(GetActivePlayers()) do
                    local ped = GetPlayerPed(player)
                    if #(PlayerState.coords - GetEntityCoords(ped, false)) < 5000.0 then
                        local fetching = RetrievePlayersDataByID(GetPlayerServerId(player))

                        if nTable.gamerTag2 then
                            if gamerTags[player] then
                                RemoveMpGamerTag(gamerTags[player])
                                gamerTags[player] = nil
                            end
                            goto continue_player
                        end

                        local righttext, ids, names = "N/A", tostring(fetching.idunique), GetPlayerName(player)
                        if fetching.job2 then
                            righttext = fetching.job2.name
                        end

                        local newSuffix = fetching.new and " ~y~(NEW)~s~" or ""
                        gamerTags[player] = CreateFakeMpGamerTag(ped,
                        ("(%s) %s%s%s"):format(
                            ids,
                            names,
                            Config.Admin.RankListGamerTag[fetching.permission_group] or "",
                            newSuffix),
                        false, false, righttext or "N/A", 0)
       
                        -- écrit :
                        --SetMpGamerTagAlpha(gamerTags[player], 16, 255)
                        --SetMpGamerTagVisibility(gamerTags[player], 16, exports['chat']:inChat(player))

                        -- casque (radio) :
                        --SetMpGamerTagAlpha(gamerTags[player], 9, 255)
                        --SetMpGamerTagVisibility(gamerTags[player], 9, true)

                        -- voiture :
                        if IsPedInAnyVehicle(ped, false) and nTable.gamerTag2 then
                            SetMpGamerTagAlpha(gamerTags[player], 8, 255)
                            SetMpGamerTagVisibility(gamerTags[player], 8, true)
                        else
                            SetMpGamerTagVisibility(gamerTags[player], 8, false)
                        end

                        -- base :
                        SetMpGamerTagAlpha(gamerTags[player], 0, 255)
                        SetMpGamerTagAlpha(gamerTags[player], 2, 255)
                        SetMpGamerTagAlpha(gamerTags[player], 4, 255)
                        SetMpGamerTagAlpha(gamerTags[player], 7, 255)
                        SetMpGamerTagVisibility(gamerTags[player], 0, true)
                        SetMpGamerTagVisibility(gamerTags[player], 2, true)
                        SetMpGamerTagVisibility(gamerTags[player], 4, NetworkIsPlayerTalking(player))

                        
                        if fetching.status ~= nil and type(fetching.status) == "table" and nTable.gamerTag3 then
                            --[[local hunger = 0
                            local thirst = 0
                            for k,v in pairs(fetching.status) do
                                if v.name == "hunger" then hunger = v.percent end
                                if v.name == "thirst" then thirst = v.percent end
                            end
                            if timerr < 5 then
                                SetMpGamerTagDisablePlayerHealthSync(gamerTags[player], false)
                                SetMpGamerTagHealthBarColour(gamerTags[player],0)
                            elseif timerr < 10 then
                                SetMpGamerTagDisablePlayerHealthSync(gamerTags[player], true)
                                SetMpGamerTagOverridePlayerHealth(gamerTags[player], ESX.Math.Round(hunger)*2, GetEntityMaxHealth(ped))
                                SetMpGamerTagHealthBarColour(gamerTags[player],18)
                            elseif timerr < 15 then
                                SetMpGamerTagDisablePlayerHealthSync(gamerTags[player], true)
                                SetMpGamerTagOverridePlayerHealth(gamerTags[player], ESX.Math.Round(thirst)*2, GetEntityMaxHealth(ped))
                                SetMpGamerTagHealthBarColour(gamerTags[player],9)
                            elseif timerr < 20 and IsPedInAnyVehicle(ped, false) then 
                                SetMpGamerTagDisablePlayerHealthSync(gamerTags[player], true)
                                local vehHeal = math.floor(GetVehicleEngineHealth(GetVehiclePedIsIn(ped, false)) / 10)
                                SetMpGamerTagOverridePlayerHealth(gamerTags[player], vehHeal * 2, GetEntityMaxHealth(ped))
                                SetMpGamerTagHealthBarColour(gamerTags[player],3)
                            else
                                timerr = 0
                            end]]
                        else
                            SetMpGamerTagDisablePlayerHealthSync(gamerTags[player], false)
                            SetMpGamerTagHealthBarColour(gamerTags[player],0)
                        end

                        if nTable.gamerTag2 == false or (fetching.job2 == nil or fetching.job2.name == nil or fetching.job2.name == 'unemployed2' or fetching.job2.name == 'unemployed') then 
                            SetMpGamerTagVisibility(gamerTags[player], 1, false)
                        else
                            SetMpGamerTagVisibility(gamerTags[player], 1, true)
                        end
                        if fetching.vip and nTable.gamerTag2 then
                            SetMpGamerTagVisibility(gamerTags[player], 14, true)
                            SetMpGamerTagAlpha(gamerTags[player], 14, 255)
                            SetMpGamerTagColour(gamerTags[player], 14, 12)
                        end
                        if fetching.group ~= "user" then
                            local color = 6
                            local always = false
                            local star = false
                            for i,v in pairs(Config.Admin.RankList) do
                                if type(v) ~= "boolean" and v.rank == fetching.group then 
                                    color = v.gamertag_color
                                    always = v.alwayscolored
                                    star = v.star
                                end
                            end
                            if always then
                                if star then
                                    SetMpGamerTagVisibility(gamerTags[player], 7, true)
                                    SetMpGamerTagAlpha(gamerTags[player], 7, 255)
                                    SetMpGamerTagColour(gamerTags[player], 7, 0) 
                                end
                                -- Couleur Volant
                                SetMpGamerTagColour(gamerTags[player], 8, color)
                                -- Couleur Pseudo rouge
                                SetMpGamerTagVisibility(gamerTags[player], 0, true)
                                SetMpGamerTagAlpha(gamerTags[player], 0, 255)
                                SetMpGamerTagColour(gamerTags[player], 0, color) 
                            else
                                if fetching.staffmode then
                                    SetMpGamerTagVisibility(gamerTags[player], 0, true)
                                    SetMpGamerTagAlpha(gamerTags[player], 0, 255)
                                    SetMpGamerTagColour(gamerTags[player], 0, color) 
                                else
                                    SetMpGamerTagVisibility(gamerTags[player], 0, true)
                                    SetMpGamerTagAlpha(gamerTags[player], 0, 255)
                                    SetMpGamerTagColour(gamerTags[player], 0, 0) 
                                end
                            end

                            if fetching.gamertag then
                                SetMpGamerTagVisibility(gamerTags[player], 10, true)
                                SetMpGamerTagAlpha(gamerTags[player], 10, 255)
                                SetMpGamerTagColour(gamerTags[player], 10, 10) 
                            else
                                SetMpGamerTagVisibility(gamerTags[player], 10, false)
                                SetMpGamerTagAlpha(gamerTags[player], 10, 0)
                                SetMpGamerTagColour(gamerTags[player], 10, 10) 
                            end
                        end

                        if NetworkIsPlayerTalking(player) then
                            SetMpGamerTagHealthBarColour(gamerTags[player], 211)
                            SetMpGamerTagColour(gamerTags[player], 4, 211)
                            SetMpGamerTagColour(gamerTags[player], 0, 211)
                            SetMpGamerTagColour(gamerTags[player], 8, 211)
                        elseif fetching.group == "user"then
                            SetMpGamerTagHealthBarColour(gamerTags[player], 0)
                            SetMpGamerTagColour(gamerTags[player], 4, 0)
                            SetMpGamerTagColour(gamerTags[player], 0, 0)
                        end

                        --[[if DecorExistOn(ped, "staffl") then
                            SetMpGamerTagWantedLevel(ped, DecorGetInt(ped, "staffl"))
                        end
                        if mpDebugMode then
                            print(json.encode(DecorExistOn(ped, "staffl")).." - "..json.encode(DecorGetInt(ped, "staffl")))
                        end]]
                    else
                        RemoveMpGamerTag(gamerTags[player])
                        gamerTags[player] = nil
                    end
                    ::continue_player::
                    -- end
                end
                Wait(300)
            end
            for k,v in pairs(gamerTags) do
                RemoveMpGamerTag(v)
            end
            gamerTags = {}
        end)
    end
end

exports("showNames", showNames)

local allBlipsIllegal = {}
function showIllegalBlips()
    if nTable.illegalBlips then
        for k,v in pairs(Config.Admin.IllegalBlips) do
            allBlipsIllegal[k] = AddBlipForCoord(v.pos.x, v.pos.y, v.pos.z)
            SetBlipSprite(allBlipsIllegal[k], 84)
            SetBlipDisplay(allBlipsIllegal[k], 4)
            SetBlipScale(allBlipsIllegal[k], 0.8)
            SetBlipColour(allBlipsIllegal[k], 1)
            SetBlipAsShortRange(allBlipsIllegal[k], true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Illegal Point: "..v.label)
            EndTextCommandSetBlipName(allBlipsIllegal[k])
        end
    else
        for k,v in pairs(allBlipsIllegal) do
            if DoesBlipExist(v) then
                RemoveBlip(v)
            end
        end
    end
end


function SuperJump(bool)
    CreateThread(function()
        if bool then
            while nTable.superjump do
                SetSuperJumpThisFrame(PlayerId())
                Citizen.Wait(waitmax1)
            end
        end
    end)
end

function SuperSprint(bool)
    CreateThread(function()
        if bool then
            while nTable.supersprint do
                SetPedMoveRateOverride(PlayerPedId(), vitessesprint)
                Citizen.Wait(waitmax2)
            end
        end
    end)
end


EventBlips = {
    --{name="Admin blips",color=17, id=0,ZoneBlip = false, Position = vec3(-522.003723, -683.738464, 46.739349)},
}

Citizen.CreateThread(function()
--[[    for k,v in pairs(EventBlips) do
        local blip = AddBlipForCoord(v.Position) 
        SetBlipSprite (blip, v.id)
        SetBlipDisplay(blip, 6)
        SetBlipScale  (blip, 0.7)
        SetBlipColour (blip, v.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING") 
        AddTextComponentString(v.name)
        EndTextCommandSetBlipName(blip)
        if v.ZoneBlip then
            local zoneblip = AddBlipForRadius(v.Position, 800.0)
            SetBlipSprite(zoneblip,1)
            SetBlipColour(zoneblip, v.color)
            SetBlipAlpha(zoneblip,100)
        end
        if v.name == "Bordure" then
            SetBlipScale(blip, 0.0)
        else
            SetBlipScale(blip, 0.8)
        end
    end]]
end)

function RetrievePlayersDataByID(source)
    local player = {};
    for i, v in pairs(nPlayer) do
        if (v.source == source) then
            player = v;
        end
    end
    return player;
end

function RetrievePlayersOnline(idunique)
    local joueuronline = false
    for i, v in pairs(nPlayer) do
        if v.idunique == idunique then
            joueuronline = true
        end
    end
    return joueuronline
end


local loopFrames = 2500
local PlayersShow = {}
local DeathLogTTL = 8 * 60 -- secondes avant disparition d'un marqueur

RegisterNetEvent("voltre:playerDied", function(payload)
    if not payload then return end
    payload._receivedAt = GetGameTimer()
    PlayersShow[payload.playerId] = payload
end)

-- Conservé pour compat éventuelle, non utilisé pour l'overlay screen-space ci-dessous.
local function StaffDrawDeathLine(coords, text, scaleFactor, r, g, b)
    local camCoords = GetGameplayCamCoords()
    local distance = #(coords - camCoords)
    if distance > 25.0 then return end
    local scale = (1.0 / distance) * 2.0
    local fov = (1.0 / GetGameplayCamFov()) * 100
    scale = scale * fov * (scaleFactor or 1.0)

    SetTextScale(0.0 * scale, 0.40 * scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(r or 255, g or 255, b or 255, 235)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

local function FormatElapsed(secondsAgo)
    if secondsAgo < 60 then return ("il y a %ds"):format(secondsAgo) end
    local m = math.floor(secondsAgo / 60)
    local s = secondsAgo % 60
    return ("il y a %dm%02ds"):format(m, s)
end

Citizen.CreateThread(function()
    voltre.fct.waitPlayerLoaded()

    -- Palette locale au death log (taille fixe via screen-space, identique au gamertag)
    local mainScale  = 0.32  -- header
    local subScale   = 0.26  -- lignes principales
    local smallScale = 0.23  -- détails
    local lh         = 0.018 -- hauteur d'une ligne
    local blockGap   = 0.008 -- espace entre blocs

    while true do
        loopFrames = 2500
        if ESX.PlayerData.group ~= 'user' and nTable.staffMode then
            local now = GetGameTimer()
            local myCoords = PlayerState.coords or GetEntityCoords(PlayerPedId(), false)

            for k, v in pairs(PlayersShow) do
                if v._receivedAt and (now - v._receivedAt) > (DeathLogTTL * 1000) then
                    PlayersShow[k] = nil
                else
                    local distance = #(myCoords - v.coords)
                    if distance < 30.0 then
                        loopFrames = 0
                        -- Anchor: au-dessus du corps
                        local anchorZ = v.coords.z + 1.0
                        local onScreen, sx, sy = World3dToScreen2d(v.coords.x, v.coords.y, anchorZ)
                        if onScreen then
                            local lines = {}
                            local function pushLine(text, scale, r, g, b)
                                lines[#lines+1] = {text = text, scale = scale, r = r, g = g, b = b}
                            end
                            local function pushGap()
                                lines[#lines+1] = {gap = true}
                            end

                            -- BLOC 1: Header
                            pushLine("MORT D'UN JOUEUR", mainScale, 240, 90, 90)
                            pushGap()

                            -- BLOC 2: Victime
                            local victim = v.victim or {}
                            do
                                local idu = victim.idu or "?"
                                local src = victim.source or "?"
                                local name = victim.name or v.killedPlayer or "?"
                                pushLine(("Victime: U%s | T%s | %s"):format(idu, src, name), subScale, 235, 235, 235)
                                if victim.firstname or victim.lastname then
                                    pushLine(("(%s %s)"):format(victim.firstname or "", victim.lastname or ""), smallScale, 200, 200, 200)
                                end
                                local vIllegal = victim.job2
                                if vIllegal and vIllegal ~= "" then
                                    pushLine(("Illegal victime: %s"):format(vIllegal), smallScale, C.illegal[1], C.illegal[2], C.illegal[3])
                                end
                            end
                            pushGap()

                            -- BLOC 3: Tueur
                            local killer = v.killer or {}
                            if killer.idu then
                                pushLine(("Tueur: U%s | T%s | %s"):format(killer.idu, killer.source or "?", killer.name or "?"), subScale, 245, 170, 70)
                                if killer.firstname or killer.lastname then
                                    pushLine(("(%s %s)"):format(killer.firstname or "", killer.lastname or ""), smallScale, 220, 200, 170)
                                end
                                local kIllegal = killer.job2
                                if kIllegal and kIllegal ~= "" then
                                    pushLine(("Illegal tueur: %s"):format(kIllegal), smallScale, C.illegal[1], C.illegal[2], C.illegal[3])
                                end
                                if killer.distance then
                                    pushLine(("Distance: %sm"):format(killer.distance), smallScale, 180, 180, 200)
                                end
                            else
                                pushLine("Tueur: Inconnu (PNJ / Suicide / Accident)", subScale, 160, 160, 160)
                            end
                            pushGap()

                            -- BLOC 4: Cause / Arme
                            local hasCause = v.reason and v.reason ~= "" and v.reason ~= "Inconnu~s~"
                            local hasArme  = v.weapon and v.weapon ~= "" and v.weapon ~= "Aucune~s~"
                            if hasCause then
                                pushLine(("Cause: %s"):format(tostring(v.reason)), smallScale, 200, 200, 200)
                            end
                            if hasArme then
                                pushLine(("Arme: %s"):format(tostring(v.weapon)), smallScale, 200, 200, 200)
                            end
                            if hasCause or hasArme then
                                pushGap()
                            end

                            -- BLOC 5: Temps écoulé
                            if v._receivedAt then
                                local secondsAgo = math.floor((now - v._receivedAt) / 1000)
                                pushLine(FormatElapsed(secondsAgo), smallScale, 130, 200, 255)
                            end

                            -- Calcul taille panneau
                            local totalH = 0
                            for i = 1, #lines do
                                if lines[i].gap then totalH = totalH + blockGap
                                else totalH = totalH + lh end
                            end
                            local startY = sy - totalH
                            if startY < 0.02 then startY = 0.02 end

                            -- Rendu lignes
                            local cy = startY
                            for i = 1, #lines do
                                local L = lines[i]
                                if L.gap then
                                    cy = cy + blockGap
                                else
                                    StaffDrawScreenLine(sx, cy, L.text, L.scale, L.r, L.g, L.b, 235)
                                    cy = cy + lh
                                end
                            end
                        end
                    end
                end
            end
        end

        Wait(loopFrames)
    end
end)

RegisterNetEvent("voltre:staff:openreportnote", function(Informations)
    openReport(Informations)
end)

function openReport(Informations)
    RageUI.CloseAll()
    local menu = RageUI.CreateMenu("", "")
    RageUI.Visible(menu, true)
    menu.Closable = false
    Citizen.CreateThread(function()
        local ListIndex = 1
        while menu do
            RageUI.IsVisible(menu, function()
                RageUI.Separator("Noter la qualiter du staff "..Informations.name.." ("..Informations.idu..")")
                RageUI.Separator("Description : "..Informations.description)

                RageUI.List("Notez la qualité du traitement de votre report", {"⭐", "⭐⭐", "⭐⭐⭐", "⭐⭐⭐⭐", "⭐⭐⭐⭐⭐"}, ListIndex, nil, {}, true, {
                    onListChange = function(Index)
                        ListIndex = Index;
                    end
                })
                RageUI.Button("Envoyer votre note", nil, {}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        Informations.Note = ListIndex
                        TriggerServerEvent("voltre:staff:newnotestaff", Informations)
                    end
                })
            end)

            if not RageUI.Visible(menu) then
                menu = RMenu:DeleteType("menu", true)
            end

            Citizen.Wait(0)
        end
    end)
end

RegisterNetEvent("AdminMenu:sendAdminMessage", function(id, name, message, idtemp)
    if ESX.PlayerData.group ~= "user" then
        TriggerEvent("chatMessage", "", {tonumber(ESX.Config("r")), tonumber(ESX.Config("g")), tonumber(ESX.Config("b"))}, "STAFF : "..name.." ["..id.."] ^0| "..message)
    end
end)