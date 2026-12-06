--[[
    Voltre Core - Compat ESX Legacy
    ------------------------------------------------------------------
    Fonctions de l'API ESX Legacy absentes de voltre-core mais attendues
    par les ressources tierces ESX (okokPhone, etc.).

    Ce fichier n'écrase rien : il ne définit que ce qui n'existe pas.
]]

-- ============================================================================
-- Joueurs
-- ESX.GetPlayers() renvoie des sources ; les scripts tiers attendent souvent
-- les objets xPlayer complets via GetExtendedPlayers().
-- ============================================================================

--- @param key? string  'job', 'job2', 'group' ou n'importe quel champ de xPlayer
--- @param val? any     Valeur à comparer (ignoré si key est nil)
--- @return table[] xPlayers
function ESX.GetExtendedPlayers(key, val)
    local xPlayers = {}

    for _, xPlayer in pairs(ESX.Players) do
        if not key then
            xPlayers[#xPlayers + 1] = xPlayer
        elseif key == 'job' then
            if xPlayer.job and xPlayer.job.name == val then
                xPlayers[#xPlayers + 1] = xPlayer
            end
        elseif key == 'job2' then
            if xPlayer.job2 and xPlayer.job2.name == val then
                xPlayers[#xPlayers + 1] = xPlayer
            end
        elseif key == 'group' then
            if xPlayer.getGroup() == val then
                xPlayers[#xPlayers + 1] = xPlayer
            end
        elseif xPlayer[key] == val then
            xPlayers[#xPlayers + 1] = xPlayer
        end
    end

    return xPlayers
end

exports('GetExtendedPlayers', ESX.GetExtendedPlayers)

-- ============================================================================
-- Métiers
-- ESX.Jobs est peuplé au boot par framework/server/common.lua (tables `jobs`
-- et `job_grades`). GetJobs() est l'accesseur standard côté ESX.
-- ============================================================================

--- @return table<string, table> jobs
function ESX.GetJobs()
    return ESX.Jobs or {}
end

exports('GetJobs', ESX.GetJobs)

-- ============================================================================
-- Coffre entreprise (society)
-- Les fonds vivent dans SocietyCache[job].data.accounts (cash / dirtycash),
-- géré par modules/jobs/society/server/server.lua. Les scripts ESX tiers
-- passent normalement par esx_addonaccount, absent ici : on expose des
-- exports équivalents.
--
-- Le nom d'une society == le nom du métier (pas de préfixe "society_").
-- ============================================================================

--- Retourne la table accounts d'une entreprise en cache, ou nil.
local function getCachedAccounts(name)
    if not name then return nil end
    local entry = SocietyCache and SocietyCache[name]
    if not entry or not entry.data then return nil end
    entry.data.accounts = entry.data.accounts or { cash = 0, dirtycash = 0 }
    return entry.data.accounts
end

--- Fallback DB quand l'entreprise n'est pas (encore) en cache.
--- @return table? accounts, table? data
local function fetchAccountsFromDB(name)
    local raw = MySQL.scalar.await('SELECT data FROM society WHERE name = ? LIMIT 1', { name })
    if not raw then return nil, nil end

    local data = json.decode(raw)
    if type(data) ~= 'table' then return nil, nil end

    data.accounts = data.accounts or { cash = 0, dirtycash = 0 }
    return data.accounts, data
end

--- @param name string Nom du métier / de l'entreprise
--- @param moneyType? string 'cash' (défaut) ou 'dirtycash'
--- @return number
local function GetSocietyMoney(name, moneyType)
    moneyType = moneyType or 'cash'

    local accounts = getCachedAccounts(name)
    if accounts then return accounts[moneyType] or 0 end

    accounts = fetchAccountsFromDB(name)
    return accounts and (accounts[moneyType] or 0) or 0
end

--- @return boolean success
local function AddSocietyMoney(name, amount, moneyType)
    amount = tonumber(amount) or 0
    moneyType = moneyType or 'cash'
    if amount <= 0 then return false end

    local accounts = getCachedAccounts(name)
    if accounts then
        accounts[moneyType] = (accounts[moneyType] or 0) + amount
        if SaveSociety then SaveSociety(name) end
        return true
    end

    -- Pas en cache : écriture directe, aucun risque d'être écrasé par SaveSociety.
    local dbAccounts, data = fetchAccountsFromDB(name)
    if not dbAccounts then return false end

    dbAccounts[moneyType] = (dbAccounts[moneyType] or 0) + amount
    MySQL.update.await('UPDATE society SET data = ? WHERE name = ?', { json.encode(data), name })
    return true
end

--- @return boolean success false si les fonds sont insuffisants
local function RemoveSocietyMoney(name, amount, moneyType)
    amount = tonumber(amount) or 0
    moneyType = moneyType or 'cash'
    if amount <= 0 then return false end

    local accounts = getCachedAccounts(name)
    if accounts then
        if (accounts[moneyType] or 0) < amount then return false end
        accounts[moneyType] = accounts[moneyType] - amount
        if SaveSociety then SaveSociety(name) end
        return true
    end

    local dbAccounts, data = fetchAccountsFromDB(name)
    if not dbAccounts then return false end
    if (dbAccounts[moneyType] or 0) < amount then return false end

    dbAccounts[moneyType] = dbAccounts[moneyType] - amount
    MySQL.update.await('UPDATE society SET data = ? WHERE name = ?', { json.encode(data), name })
    return true
end

exports('GetSocietyMoney', GetSocietyMoney)
exports('AddSocietyMoney', AddSocietyMoney)
exports('RemoveSocietyMoney', RemoveSocietyMoney)

-- ============================================================================
-- Véhicules possédés
-- voltre-core ne stocke PAS les véhicules dans la table `owned_vehicles` :
-- ils vivent dans le cache JSON SaveData.json["owned_vehicles"], indexé par
-- plaque en majuscules. Exposé ici pour les scripts tiers (garage du téléphone).
-- ============================================================================

local function ownedVehicles()
    return SaveData and SaveData.json and SaveData.json['owned_vehicles'] or {}
end

--- @param plate? string Si fourni, retourne uniquement ce véhicule
--- @return table
exports('GetOwnedVehicles', function(plate)
    if not plate then return ownedVehicles() end
    return ownedVehicles()[string.upper(plate)]
end)

--- Filtre côté voltre-core : évite de sérialiser tout le cache véhicules
--- à travers la frontière d'export.
--- @param owner string identifier du joueur, nom de métier ou de groupe
--- @return table[]
exports('GetOwnedVehiclesByOwner', function(owner)
    local matches = {}
    if not owner then return matches end

    for _, vehicle in pairs(ownedVehicles()) do
        if type(vehicle) == 'table' and vehicle.owner == owner then
            matches[#matches + 1] = vehicle
        end
    end

    return matches
end)

--- Sort un véhicule du garage (state = false => véhicule dehors).
--- @return boolean success
exports('SetOwnedVehicleState', function(plate, state)
    local vehicles = SaveData and SaveData.json and SaveData.json['owned_vehicles']
    if not vehicles then return false end

    local vehicle = vehicles[string.upper(plate)]
    if not vehicle then return false end

    vehicle.state = state and true or false
    return true
end)
