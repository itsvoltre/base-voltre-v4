while not _G.VoltreInventoryClientLoaded do
    Wait(0)
end
 
local pedSceneHandle = nil

local timeoutPedPoly = false

function TimeoutPoly()
    timeoutPedPoly = true
    SetTimeout(1000, function()
        timeoutPedPoly = false
    end)
end

local InventoryPedConfig = {
    screenX = 0.50,
    screenY = 0.76,
    depth = 4.0,
    bgWidth = 1.4,
    bgHeight = 2.5,
    zOffset = -0.05,
    rotationOffset = 180.0,
    polyOffsetY = -0.4,
    lightRange = 4.0,
    lightIntensity = 2.0,
    lightOffset = vector3(0.0, 1.0, 1.5),
    fadeDuration = 150.0,
    bgColor = { r = 12, g = 12, b = 14 },
    targetAlpha = 235,
    -- Plus de panneau derrière le ped : il apparaît nu entre les colonnes de slots.
    drawBackground = false,
    lightColor = { r = 195, g = 255, b = 209 },
    cameraTilt = true,
    cameraTiltConfig = {
        downThreshold = -30,
        downScreenYDelta = -0.05,
        downDepth = 5.0,
        upThreshold = 30,
        upScreenYDelta = 0,
        upDepth = 4.0,
    },
    isOpenFn = function() return VoltreInventory.isOpen end,
    nuiAction = 'newInventory',
    timeoutPolyFn = function() return timeoutPedPoly end,
}

function CreateInventoryPed()
    -- Always clean up old handle to prevent stale state
    if pedSceneHandle then
        if not pedSceneHandle.destroyed then
            PedScene.Destroy(pedSceneHandle)
        end
        pedSceneHandle = nil
    end
    pedSceneHandle = PedScene.Create(InventoryPedConfig)
end

function DestroyInventoryPed()
    if pedSceneHandle then
        PedScene.Destroy(pedSceneHandle)
        pedSceneHandle = nil
    end
end

-- Le reclonage du ped attend 250 ms entre la destruction et la recreation.
-- Cette attente bloquait l'appelant : equiper un vetement immobilisait
-- l'inventaire le temps que le mannequin se refasse. Elle part donc dans son
-- propre fil, et les demandes qui arrivent pendant sont regroupees en une.
local pedRefreshBusy = false
local pedRefreshAgain = false

function RefreshInventoryPed()
    if not VoltreInventory.isOpen then return end

    local useClonePed = exports["voltre-core"]:getPreference("cloneped")
    if not useClonePed then return end

    if not pedSceneHandle then return end

    if pedRefreshBusy then
        pedRefreshAgain = true
        return
    end
    pedRefreshBusy = true

    CreateThread(function()
        repeat
            pedRefreshAgain = false
            -- La peau vient d'etre appliquee sur le vrai ped : on la laisse
            -- se poser avant de recloner, sinon le mannequin garde l'ancienne.
            Wait(100)
            pedSceneHandle = PedScene.Refresh(pedSceneHandle)
        until not pedRefreshAgain or not pedSceneHandle

        pedRefreshBusy = false
    end)
end

-- ============================================================================
-- PEDS DU DON RAPIDE — les joueurs a portee, en grille dans la colonne droite
-- Chaque cible a sa scene. L'UI mesure la case qui lui revient et nous renvoie
-- son rectangle : le ped se place dedans et sa taille en decoule, si bien que
-- la grille et les peds restent proportionnes a toute resolution.
-- ============================================================================

local givePedScenes = {}    -- [id] = handle de scene
local givePedTargets = {}   -- [id] = ped source a cloner
local givePlacements = {}   -- [id] = { x, y, depth } en coordonnees ecran

-- Un ped occupe a l'ecran environ 38 % de sa hauteur en largeur.
local PED_ASPECT = 0.38
-- Hauteur apparente x distance ~ constante. Calibre sur le ped de l'inventaire
-- (distance 4.0 pour un personnage couvrant ~65 % de la hauteur d'ecran) :
-- baisser cette valeur eloigne donc rapetisse tous les peds du don.
local PED_DEPTH_K = 2.6
-- Part de la hauteur de la case occupee par le ped (tete -> pieds) : le reste
-- fait la marge, repartie egalement en haut et en bas.
local GIVE_PED_FILL = 0.68

-- Convertit la case mesuree par l'UI en placement de ped. La hauteur du ped est
-- bornee par les deux cotes de la case : une case etroite le rapetisse autant
-- qu'une case basse, il ne deborde donc jamais sur ses voisins.
local function PlacementFromCell(cell)
    local screenW, screenH = GetActiveScreenResolution()
    local aspect = (screenW or 1920) / (screenH or 1080)

    -- cell.w est normalise par la largeur, cell.h par la hauteur : on ramene la
    -- contrainte de largeur en hauteur avant de comparer.
    local heightFromWidth = (cell.w * aspect) / PED_ASPECT
    local pedHeight = math.min(cell.h, heightFromWidth)
    if pedHeight < 0.02 then pedHeight = 0.02 end

    return {
        x = cell.x + cell.w / 2,
        -- La scene ancre le ped par les pieds : bas du ped centre dans la case.
        y = cell.y + cell.h / 2 + pedHeight / 2,
        depth = PED_DEPTH_K / pedHeight,
        -- Cible du cadrage : la scene recale le ped sur le centre de la case
        -- (la case « Donner ») et sur cette hauteur, quelle que soit sa place
        -- a l'ecran.
        cx = cell.x + cell.w / 2,
        cy = cell.y + cell.h / 2,
        h = pedHeight * GIVE_PED_FILL,
    }
end

local function GivePedConfigFor(id)
    return {
        -- Valeurs de repli : l'UI envoie le vrai placement des la premiere frame.
        screenX = 0.80,
        screenY = 0.74,
        depth = 7.0,
        zOffset = -0.05,
        rotationOffset = 180.0,
        polyOffsetY = -0.4,
        lightRange = 3.0,
        lightIntensity = 1.6,
        lightOffset = vector3(0.0, 1.0, 1.5),
        fadeDuration = 150.0,
        targetAlpha = 235,
        drawBackground = false,
        lightColor = { r = 195, g = 255, b = 209 },
        -- Pas d'inclinaison camera ici : elle imposerait sa propre distance et
        -- casserait la taille calculee depuis la case.
        cameraTilt = false,
        isOpenFn = function()
            return VoltreInventory.isOpen and givePedTargets[id] ~= nil
        end,
        sourcePedFn = function() return givePedTargets[id] end,
        placementFn = function() return givePlacements[id] end,
    }
end

local function DestroyGivePedScene(id)
    local handle = givePedScenes[id]
    if handle then
        PedScene.Destroy(handle)
    end
    givePedScenes[id] = nil
end

-- Une scene n'est creee qu'une fois sa case connue : sans cela les peds
-- apparaitraient une poignee de frames empiles sur le placement de repli, le
-- temps que l'UI mesure sa grille.
local function EnsureGivePedScenes()
    if not exports["voltre-core"]:getPreference("cloneped") then
        -- Meme preference que le ped du joueur. Les cases de depot restent
        -- affichees, seuls les mannequins manquent.
        return
    end

    for id, ped in pairs(givePedTargets) do
        if givePlacements[id] and not givePedScenes[id] then
            givePedScenes[id] = PedScene.Create(GivePedConfigFor(id))
        end
    end
end

function DestroyGivePeds()
    for _, handle in pairs(givePedScenes) do
        PedScene.Destroy(handle)
    end
    givePedScenes = {}
    givePedTargets = {}
    givePlacements = {}
end

-- `targets` : liste de { id, ped }. Les scenes absentes sont creees, celles qui
-- ne sont plus dans la liste sont detruites, les autres restent en place.
function SyncGivePeds(targets)
    local wanted = {}

    for _, target in ipairs(targets or {}) do
        if target.ped and target.ped ~= 0 and DoesEntityExist(target.ped) then
            wanted[target.id] = target.ped
        end
    end

    -- Cibles disparues : scene, ped source et case s'en vont ensemble.
    for id in pairs(givePedTargets) do
        if not wanted[id] then
            DestroyGivePedScene(id)
            givePedTargets[id] = nil
            givePlacements[id] = nil
        end
    end

    -- Meme cible mais nouveau ped (une reapparition, par exemple) : seule la
    -- scene est refaite, la case mesuree reste valable.
    for id, ped in pairs(wanted) do
        if givePedTargets[id] ~= ped then
            DestroyGivePedScene(id)
            givePedTargets[id] = ped
        end
    end

    EnsureGivePedScenes()
end

-- Rectangles des cases mesures par l'UI, normalises (0-1).
function SetGivePedLayout(cells)
    -- Liste vide : l'UI a retire ses cases (onglet « Donner » quitte). Les
    -- mannequins partent, les cibles restent : ils reviennent avec les
    -- prochaines mesures.
    if type(cells) ~= "table" or next(cells) == nil then
        for id in pairs(givePedScenes) do
            DestroyGivePedScene(id)
        end
        givePlacements = {}
        return
    end

    for _, cell in ipairs(cells) do
        if cell.id and cell.w and cell.h then
            givePlacements[cell.id] = PlacementFromCell(cell)
        end
    end

    EnsureGivePedScenes()
end

FormatInventoryForUI = LPH_JIT(function(inventoryData)
    local formatted = {}
    
    if inventoryData.cash and inventoryData.cash > 0 then
        table.insert(formatted, {
            type = "cash",
            count = inventoryData.cash,
            name = "cash",
            label = "Argent",
        })
    end
    
    if inventoryData.dirtycash and inventoryData.dirtycash > 0 then
        table.insert(formatted, {
            type = "dirtycash",
            count = inventoryData.dirtycash,
            name = "dirtycash",
            label = "Argent Sale",
        })
    end
    
    local itemList = (ESX.GetItemList and ESX.GetItemList()) or {}
    
    for i, item in ipairs(inventoryData.items or {}) do
        local canMove = not ESX.ContribItem(item.name)
        local itemWeight = item.weight
        if not itemWeight then
            local cfg = itemList[item.name]
            itemWeight = (cfg and cfg.weight) or 1
        end
        
        table.insert(formatted, {
            type = "item",
            id = i,
            count = item.count,
            name = item.name,
            label = item.label,
            weight = itemWeight,
            canMove = canMove,
            metadata = item.metadata,
            extra = item.extra,
            unique = item.unique,
        })
    end
    
    for i, weapon in ipairs(inventoryData.loadout or {}) do
        local canMove = not ESX.ContribWeapon(weapon.name) and not weapon.permanent
        local label = weapon.label
        
        if weapon.metadata and weapon.metadata.label then
            label = weapon.metadata.label
        end
        
        local weaponWeight = weapon.weight
            or (ESX.GetWeaponWeight and ESX.GetWeaponWeight(weapon.name))
            or Config.WeaponDefaultWeight
            or 5
        
        table.insert(formatted, {
            type = "weapon",
            id = i,
            count = 1,
            name = weapon.name,
            label = label,
            weight = weaponWeight,
            canMove = canMove,
            metadata = weapon.metadata,
            isHovered = true,
            hoveredData = {},
            durability = Config.AmmunationShop.repairSysteme and weapon.durability or 0,
            permanent = weapon.permanent,
            serialnumber = weapon.serialnumber,
        })
    end
    
    return formatted
end)

_G.formatInventory = FormatInventoryForUI

-- Poids d'un inventaire déjà passé par FormatInventoryForUI : les entrées
-- portent leur poids résolu, et l'argent n'en a pas (il ne pèse rien, ni ici
-- ni côté serveur).
function ComputeInventoryWeight(formatted)
    local weight = 0
    for _, entry in ipairs(formatted or {}) do
        -- Les armes de contribution et permanentes ne comptent pas, comme côté
        -- serveur ; FormatInventoryForUI les marque déjà canMove = false.
        local skip = entry.type == "weapon" and entry.canMove == false
        if entry.weight and not skip then
            weight = weight + (entry.weight * (entry.count or 1))
        end
    end
    return weight
end

-- Nombre de cases affichées par un inventaire secondaire. L'appelant peut
-- l'imposer (les véhicules le calculent par classe/modèle) ; sinon on prend
-- la valeur du type, puis un repli générique.
function ResolveInventorySlots(target)
    if target.maxSlots and target.maxSlots > 0 then return target.maxSlots end
    local slots = Config.Inventory.DefaultSlots and Config.Inventory.DefaultSlots[target.type]
    return slots or Config.Inventory.MaxSlots or 40
end

RegisterNetEvent("inventory:openTarget", function(target)
    if not target then return end
    
    --print("[DEBUG] inventory:openTarget - target.cacheKey:", target.cacheKey)
    --print("[DEBUG] inventory:openTarget - target.type:", target.type)
    --print("[DEBUG] inventory:openTarget - target.id:", target.id)
    
    local rightInventory = FormatInventoryForUI(target)

    -- Le poids se calcule sur la liste déjà formatée : elle a résolu le poids
    -- de chaque item via la config ESX, exactement comme le fait le serveur
    -- (InventoryCache.CalculateWeight). L'ancien calcul lisait target.items
    -- brut, où le poids est absent, et comptait donc 1 kg par unité — l'argent
    -- inclus, ce qui faisait paraître pleins des coffres qui ne l'étaient pas.
    local weight = ComputeInventoryWeight(rightInventory)

    local secondInventory = {
        name = target.type,
        title = target.title or Config.Inventory.TypeNames[target.type] or "Inventaire",
        weight = weight,
        maxWeight = target.maxWeight or 1000,
        maxSlots = ResolveInventorySlots(target),
        inventory = rightInventory,
        data = { id = target.id, type = target.type },
        literal = target,
        cacheKey = target.cacheKey,
    }
    
    --print("[DEBUG] inventory:openTarget - secondInventory.cacheKey:", secondInventory.cacheKey)
    
    VoltreInventory.Open(secondInventory)
end)

RegisterNetEvent("inventory:openSearch", function(target, canMove, cash, dirtycash)
    if not target then return end
    
    target.cash = cash
    target.dirtycash = dirtycash
    
    local weight = 0
    for _, item in pairs(target.items or {}) do
        weight = weight + ((item.weight or 1) * (item.count or 1))
    end
    for _, weapon in pairs(target.loadout or {}) do
        weight = weight + 5
    end
    
    local rightInventory = FormatInventoryForUI(target)
    
    local secondInventory = {
        name = target.type,
        title = Config.Inventory.TypeNames[target.type] or "Fouille",
        weight = weight,
        maxWeight = target.maxWeight or 999999,
        inventory = rightInventory,
        data = {
            id = target.id,
            identifier = target.identifier,
            type = target.type,
            canMove = canMove,
            isSearch = true,
        },
        literal = target,
    }
    
    VoltreInventory.Open(secondInventory)
end)

RegisterNetEvent("inventory:update", function(data, inventory)
    TriggerEvent("inventory:left:changeWeight", ESX.GetCurrentWeight())
    
    if not VoltreInventory.currentChest then return end
    
    if inventory.id == VoltreInventory.currentChest.data.id then
        VoltreInventory.currentChest.data = data
        VoltreInventory.currentChest.weight = inventory.weight
        
        TriggerEvent("inventory:right:changeWeight", inventory.weight)
        
        local rightInventory = FormatInventoryForUI(data)
        TriggerEvent("esx:refreshRightInventory", rightInventory)
    end
end)

UpdateInventoryStats = LPH_JIT(function()
    if not VoltreInventory.isOpen then return end
    
    local ped = PlayerPedId()
    local health = math.max(0, (GetEntityHealth(ped) - 100))
    local stamina = GetPlayerStamina(PlayerId())
    local oxygen = GetPlayerUnderwaterTimeRemaining(PlayerId()) * 10
    
    local stats = {
        health = health,
        stamina = stamina,
        oxygen = oxygen,
    }
    
    pcall(function()
        stats.hunger = exports["voltre-core"]:getStatus("hunger") / 10000
        stats.thirst = exports["voltre-core"]:getStatus("thirst") / 10000
        stats.alcohol = exports["voltre-core"]:getStatus("drunk") / 10000
        stats.drug = exports["voltre-core"]:getStatus("drug") / 10000
    end)
    
    SendNUIMessage({
        type = "inventory:updateStats",
        data = stats
    })
end)

RegisterNUICallback("inventory:searchFocus", function(data, cb)
    pcall(function()
        exports["voltre-core"]:setChatCanOpen(false)
    end)
    exports["voltre-core"]:ActiveFrontend(true)
    cb({})
end)

RegisterNUICallback("inventory:searchBlur", function(data, cb)
    exports["voltre-core"]:ActiveFrontend(false)
    pcall(function()
        exports["voltre-core"]:setChatCanOpen(true)
    end)
    cb({})
end)

RegisterNUICallback("inventory:destroyPreviewPed", function(data, cb)
    DestroyInventoryPed()
    TimeoutPoly()
    cb({})
end)

AddEventHandler("voltre:inventory:createClonePed", function()
    SetTimeout(120, CreateInventoryPed)
end)

AddEventHandler("voltre:inventory:destroyClonePed", function()
    DestroyInventoryPed()
    DestroyGivePeds()
end)

AddEventHandler("voltre:inventory:syncGivePeds", function(targets)
    SyncGivePeds(targets)
end)

AddEventHandler("voltre:inventory:destroyGivePeds", function()
    DestroyGivePeds()
end)

AddEventHandler("voltre:inventory:setGivePedLayout", function(cells)
    SetGivePedLayout(cells)
end)

AddEventHandler("voltre:inventory:refreshClonePed", function()
    RefreshInventoryPed()
end)

exports('CreateInventoryPed', CreateInventoryPed)
exports('DestroyInventoryPed', DestroyInventoryPed)
exports('SyncGivePeds', SyncGivePeds)
exports('DestroyGivePeds', DestroyGivePeds)
exports('SetGivePedLayout', SetGivePedLayout)
exports('RefreshInventoryPed', RefreshInventoryPed)
exports('FormatInventoryForUI', FormatInventoryForUI)

_G.VoltreInventoryUILoaded = true
