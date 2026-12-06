-- ============================================================================
-- INVENTORY SLOTS - Disposition des items dans la grille, par personnage
-- La disposition est une simple table { ["cle_item"] = index_de_slot }
-- produite par l'UI React. Elle est purement cosmétique : elle ne donne aucun
-- droit sur les items, on peut donc la sauvegarder telle quelle après contrôle.
-- ============================================================================

while not _G.InventoryClothesLoaded do
    Wait(0)
end

local Slots = {}

local SlotCache = {}   -- [identifier] = { ["cle"] = index }
local SlotDirty = {}   -- [identifier] = true si modifié depuis la dernière écriture

-- Disposition des coffres : elle appartient au coffre (clé de cache), pas au
-- joueur, pour que tous ceux qui l'ouvrent voient le même rangement.
local StorageCache = {}
local StorageDirty = {}

-- Garde-fous : une disposition légitime reste petite
local MAX_ENTRIES = 400
local MAX_KEY_LENGTH = 96
local MAX_SLOT_INDEX = 255
local MAX_CACHE_KEY_LENGTH = 120
local SAVE_INTERVAL = 20000 -- ms entre deux passes d'écriture

MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `vinventory_slots` (
            `identifier` VARCHAR(60) NOT NULL,
            `layout` LONGTEXT NOT NULL,
            `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], {})

    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `vinventory_slots_storage` (
            `cache_key` VARCHAR(120) NOT NULL,
            `layout` LONGTEXT NOT NULL,
            `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`cache_key`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], {})
end)

-- Ne conserve que des paires (chaîne courte → index de slot entier).
-- Retourne la table nettoyée, ou nil si l'entrée n'a rien d'exploitable.
local function SanitizeLayout(layout)
    if type(layout) ~= "table" then return nil end

    local clean, count = {}, 0
    for key, index in pairs(layout) do
        if type(key) == "string" and #key > 0 and #key <= MAX_KEY_LENGTH then
            local slot = tonumber(index)
            if slot and slot == math.floor(slot) and slot >= 0 and slot <= MAX_SLOT_INDEX then
                if count >= MAX_ENTRIES then break end
                clean[key] = slot
                count = count + 1
            end
        end
    end

    return clean
end

function Slots.Load(identifier, cb)
    if SlotCache[identifier] then
        return cb(SlotCache[identifier])
    end

    MySQL.Async.fetchScalar('SELECT layout FROM vinventory_slots WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(raw)
        local layout = {}
        if raw and raw ~= "" then
            local ok, decoded = pcall(json.decode, raw)
            if ok then
                layout = SanitizeLayout(decoded) or {}
            end
        end
        SlotCache[identifier] = layout
        cb(layout)
    end)
end

function Slots.Set(identifier, layout)
    local clean = SanitizeLayout(layout)
    if not clean then return false end

    SlotCache[identifier] = clean
    SlotDirty[identifier] = true
    return true
end

function Slots.Save(identifier)
    local layout = SlotCache[identifier]
    if not layout or not SlotDirty[identifier] then return end

    SlotDirty[identifier] = nil

    MySQL.Async.execute(
        'INSERT INTO vinventory_slots (identifier, layout) VALUES (@identifier, @layout) ' ..
        'ON DUPLICATE KEY UPDATE layout = @layout',
        {
            ['@identifier'] = identifier,
            -- json.encode d'une table vide donne "[]" : on force un objet
            ['@layout'] = next(layout) and json.encode(layout) or "{}"
        }
    )
end

function Slots.SaveAll()
    for identifier in pairs(SlotDirty) do
        Slots.Save(identifier)
    end
end

-- ============================================================================
-- DISPOSITION DES COFFRES
-- ============================================================================

local function IsValidCacheKey(cacheKey)
    return type(cacheKey) == "string"
        and #cacheKey > 0
        and #cacheKey <= MAX_CACHE_KEY_LENGTH
end

-- Le joueur ne peut ranger que le coffre qu'il a réellement ouvert : le cache
-- d'inventaire tient la liste de ceux qui l'ont ouvert.
local function HasStorageOpen(playerId, cacheKey)
    local cache = _G.InventoryCache
    if not cache then return false end

    local cached = cache.Get(cacheKey)
    return cached ~= nil and cached.openedBy[playerId] == true
end

function Slots.LoadStorage(cacheKey, cb)
    if StorageCache[cacheKey] then
        return cb(StorageCache[cacheKey])
    end

    MySQL.Async.fetchScalar('SELECT layout FROM vinventory_slots_storage WHERE cache_key = @key', {
        ['@key'] = cacheKey
    }, function(raw)
        local layout = {}
        if raw and raw ~= "" then
            local ok, decoded = pcall(json.decode, raw)
            if ok then
                layout = SanitizeLayout(decoded) or {}
            end
        end
        StorageCache[cacheKey] = layout
        cb(layout)
    end)
end

function Slots.SetStorage(cacheKey, layout)
    local clean = SanitizeLayout(layout)
    if not clean then return false end

    StorageCache[cacheKey] = clean
    StorageDirty[cacheKey] = true
    return true
end

function Slots.SaveStorage(cacheKey)
    local layout = StorageCache[cacheKey]
    if not layout or not StorageDirty[cacheKey] then return end

    StorageDirty[cacheKey] = nil

    MySQL.Async.execute(
        'INSERT INTO vinventory_slots_storage (cache_key, layout) VALUES (@key, @layout) ' ..
        'ON DUPLICATE KEY UPDATE layout = @layout',
        {
            ['@key'] = cacheKey,
            ['@layout'] = next(layout) and json.encode(layout) or "{}"
        }
    )
end

function Slots.SaveAllStorage()
    for cacheKey in pairs(StorageDirty) do
        Slots.SaveStorage(cacheKey)
    end
end

-- ============================================================================
-- BRIDGES
-- ============================================================================

ESX.RegisterServerCallback('voltre:inventory:slots:get', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({}) end

    Slots.Load(xPlayer.identifier, cb)
end)

RegisterNetEvent('voltre:inventory:slots:save', function(layout)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    Slots.Set(xPlayer.identifier, layout)
end)

ESX.RegisterServerCallback('voltre:inventory:slots:getStorage', function(source, cb, cacheKey)
    if not IsValidCacheKey(cacheKey) then return cb({}) end

    Slots.LoadStorage(cacheKey, cb)
end)

RegisterNetEvent('voltre:inventory:slots:saveStorage', function(cacheKey, layout)
    local playerId = source
    if not IsValidCacheKey(cacheKey) then return end
    if not HasStorageOpen(playerId, cacheKey) then return end

    Slots.SetStorage(cacheKey, layout)
end)

-- Écriture différée : le joueur peut réarranger sa grille sans marteler la DB
CreateThread(function()
    while true do
        Wait(SAVE_INTERVAL)
        Slots.SaveAll()
        Slots.SaveAllStorage()
    end
end)

AddEventHandler("esx:playerDropped", function(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return end

    Slots.Save(xPlayer.identifier)
    SlotCache[xPlayer.identifier] = nil
    SlotDirty[xPlayer.identifier] = nil
end)

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    Slots.SaveAll()
    Slots.SaveAllStorage()
end)

_G.InventorySlots = Slots
