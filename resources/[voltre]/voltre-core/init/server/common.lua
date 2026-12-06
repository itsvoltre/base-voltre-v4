local InitCommon = LPH_NO_VIRTUALIZE(function()
    ESX = {}
    ESX.DB = {}
    ESX.Players = {}
    ESX.PlayersByIdentifier = {}
    ESX.PlayersByIdUnique = {}
    ESX.Commands = {}
    ESX.CommandsSuggestions = {}
    ESX.Groups = {}
    ESX.Jobs = {}
    ESX.Items = {}
    ESX.UsableItemsCallbacks = {}
    ESX.ServerCallbacks = {}
    ESX.ServerCallbacksResourceName = {}
    ESX.TimeoutCount = -1
    ESX.CancelledTimeouts = {}
    ESX.Pickups = {}
    ESX.PickupId = 0

    voltre = {}
    -- Namespaces
    voltre.fct = {} -- Functions
    voltre.fct.format = {}
    voltre.fct.math = {}
    voltre.fct.utils = {}
    voltre.fct.instance = {}
    voltre.fct.sql = {} 
    voltre.fct.safe = {}

    voltre.auth = {
        key = nil,
        authorize = nil,
        authorized = nil,
        loaded = false,
        infos = {},
        visual = false,
    }

    voltre.players = {}
    voltre.players.instances = {}
    voltre.players.clothes = {}
    voltre.players.afk = {}

    voltre.loader = {
        resources = {},
    }
end)

InitCommon()


AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= "voltre-core" then
      return
    end

    
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= "voltre-core" then
        return
    end
    if not devmode then
        voltre.stopServer(function()
            ExecuteCommand("quit")
        end)
    else
        voltre.stopServer()
    end
end)


local API = {}
voltre.api = voltre.api or { routes = {} }

function voltre.api.registerRoute(method, path, handler)
    voltre.api.routes[method .. " " .. path] = handler
end
local API_ENDPOINT = ""
local HEARTBEAT_INTERVAL = 60
local HEARTBEAT_FAIL_LIMIT = 3

local heartbeatFailCount = 0
local serverIp = nil
local licenseSecretKey = nil

voltre.resources = {}

local playerLogs = {}

function AuthPrint(...)
    local text = table.concat({...}, " ")
    print("[^2Voltre^7Core - ^1Auth^7] "..text.."^7")
end

local function parse_date_simple(date_str)
    local d = {}
    for v in date_str:gmatch("%d+") do
        table.insert(d, tonumber(v))
    end
    if #d < 3 then return nil end
    return os.time({
        year  = d[1],
        month = d[2],
        day   = d[3],
        hour  = d[4] or 0, 
        min   = d[5] or 0,
        sec   = d[6] or 0
    })
end

local function GetDaysBetween(date1, date2)
	if date2 == nil or date1 == nil then return end
    local diff_in_seconds = os.difftime(date2, date1)
    local diff_in_days = diff_in_seconds / (24 * 60 * 60)
    return diff_in_days
end

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(source, xPlayer)
    table.insert(playerLogs, {
        type = 'connect',
        idunique = xPlayer.idunique,
        name = xPlayer.getName(),
        identifiers = {
            license = xPlayer.identifier,
            steam = xPlayer.steam or nil,
            discord = xPlayer.discord or nil,
            fivem = xPlayer.fivem or nil
        },
        timestamp = os.date('%Y-%m-%d %H:%M:%S')
    })
    voltre.DebugPrint("[PlayerLog] Connexion: " .. xPlayer.getName() .. " (" .. xPlayer.idunique .. ")")
end)

AddEventHandler('playerDropped', function(reason)
	local src = source
	if ESX.Players[src] == nil then return end
    table.insert(playerLogs, {
        type = 'disconnect',
        idunique = ESX.Players[src].idunique,
        name = ESX.Players[src].getName(),
        reason = reason or 'Unknown',
        timestamp = os.date('%Y-%m-%d %H:%M:%S')
    })
    voltre.DebugPrint("[PlayerLog] Déconnexion: " .. ESX.Players[src].getName() .. " (" .. ESX.Players[src].idunique .. ") - Raison: " .. (reason or 'Unknown'))
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if ESX and ESX.SavePlayers then ESX.SavePlayers() end
        if not ESX or not ESX.Players then return end
        for k,v in pairs(ESX.Players) do
			table.insert(playerLogs, {
				type = 'disconnect',
				idunique = v.idunique,
				name = v.getName(),
				reason = reason or 'Unknown',
				timestamp = os.date('%Y-%m-%d %H:%M:%S')
			})
			voltre.DebugPrint("[PlayerLog] Déconnexion: " .. v.getName() .. " (" .. v.idunique .. ") - Raison: Fermeture du serveur")
		end
    end
end)

function StopBase(reason, debugId)
    print("^1═══════════════════════════════════════════════════════════════^7")
    print("^1                    VOLTRE BASE - ARRÊT                        ^7")
    print("^1═══════════════════════════════════════════════════════════════^7")
    print("Raison : ^3"..(reason or "Aucune").."^7")
    print("Code : ^1"..(debugId or "0").."^7")
    print("^1═══════════════════════════════════════════════════════════════^7")
    if not LPH_OBFUSCATED then
        print("^1Arrêt automatique dans 5 secondes... (mode dev)^7")
        return
    end
    print("Arrêt automatique dans 5 secondes...")
    Wait(2500)
    Citizen.CreateThread(function() 
        pcall(function()
            if ESX and ESX.SyncPosition then ESX.SyncPosition() end
            if ESX and ESX.SavePlayers then ESX.SavePlayers() end
            if SaveAllSociety then SaveAllSociety() end
        end)
    end)
    Wait(2500)
    ExecuteCommand('quit '..reason..' '..debugId)
    Wait(1000)
	print("user try to bypass quit system")
	print("force exit... (a save has been done before the force crash, if you don't want to crash add 'add_acl resource.voltre-core command allow' to your server.cfg)")
    Wait(5000)
    -- while true do 
    --     print("force exit")
    -- end

	LPH_CRASH()

	Wait(1000)

    while true do 
        print("force exit")
    end
end

function BaseStopResource(resourceName, reason)
	Citizen.CreateThread(function()
		local try = 0
		while true do 
			local resourceStatus = GetResourceState(resourceName)
			if resourceStatus == "started" then 
				StopResource(resourceName)
				try = try + 1
			end
			if try >= 5 then 
				print("^1Arrêt de la ressource "..resourceName.." impossible.")
				print("^1Forcage par arrêt du serveur...")
				StopBase("Arrêt de la ressource "..resourceName.." impossible ("..reason.."). Forcage par arrêt du serveur.", "1")
				break
			end
			Wait(1000)
		end
	end)
end

exports("stop-resource", BaseStopResource)


local function GetPublicIPs(callback)
    local ipv4, ipv6 = nil, nil
    local completed = 0
    
    PerformHttpRequest("", function(err, responseIP, headers)
        if err == 200 and responseIP then
            ipv4 = responseIP
        end
        completed = completed + 1
    end, 'GET', '', {['Content-Type'] = 'application/json'})
    
    PerformHttpRequest("", function(err, responseIP, headers)
        if err == 200 and responseIP then
            ipv6 = responseIP
        end
        completed = completed + 1
    end, 'GET', '', {['Content-Type'] = 'application/json'})

    while completed < 2 do 
        Wait(100)
    end
    
    callback(ipv4, ipv6)
end

local function GetStaticServerData()
    local data = {}
    
    data.maxClients = GetConvarInt("sv_maxclients", 48)
    data.hostname = GetConvar("sv_hostname", "Default FXServer")
    data.gametype = GetConvar("gametype", "Freeroam")
    data.mapname = GetConvar("mapname", "San Andreas")
    data.projectName = GetConvar("sv_projectName", "")
    data.projectDesc = GetConvar("sv_projectDesc", "")
    data.banner_connecting = GetConvar("banner_connecting", "")
    data.banner_detail = GetConvar("banner_detail", "")
    
    local resources = {}
    local resourceCount = GetNumResources()
    for i = 0, resourceCount - 1 do
        local name = GetResourceByFindIndex(i)
        if GetResourceState(name) == "started" then
            table.insert(resources, {
                name = name,
                version = GetResourceMetadata(name, 'version', 0) or '1.0.0',
                author = GetResourceMetadata(name, 'author', 0) or 'Unknown',
                description = GetResourceMetadata(name, 'description', 0) or 'No description'
            })
        end
    end
    data.resources = resources
    
    while SaveData == nil or SaveData.Players == nil or SaveData.Players.Offline == nil or SaveData.Players.Offline.Load == false or SaveData.Admin.Staffs.Load == false do 
        Wait(100)
    end

    while SaveData.gangs == nil or IllegalGroupsLoaded == nil or IllegalGroupsLoaded == false do 
        Wait(100)
    end

    data.staffs = SaveData.Admin.Staffs.List
    data.entreprises =  SaveData.json["entreprises"]
    data.illegals = {
        groups = SaveData.gangs,
        territories = SaveData.json["territories"] or {},
    }

    local totalCash = 0
    local totalBank = 0
    local totalDirty = 0
    
    for idunique, player in pairs(SaveData.Players.Offline.List) do
        if player.accounts then
            local accountsData = player.accounts
            
            -- Parser le JSON si c'est une string
            if type(accountsData) == "string" then
                local success, parsed = pcall(json.decode, accountsData)
                if success and parsed then
                    accountsData = parsed
                end
            end
            
            -- Additionner les montants
            if type(accountsData) == "table" then
                for _, account in pairs(accountsData) do
                    if account.name == "cash" then
                        totalCash = totalCash + (account.money or 0)
                    elseif account.name == "bank" then
                        totalBank = totalBank + (account.money or 0)
                    elseif account.name == "dirtycash" then
                        totalDirty = totalDirty + (account.money or 0)
                    end
                end
            end
        end
    end
    
    data.economy = {
        totalCash = totalCash,
        totalBank = totalBank,
        totalDirty = totalDirty,
        totalMoney = totalCash + totalBank + totalDirty
    }

    return data
end
 
local function GetDynamicServerData()
    local data = {}
    
    data.uptime = GetGameTimer()
    
    if ESX then
        local xPlayers = ESX.Players or {}

        local staff = {}
        local jobs = {}
        local illegal = {} 
        -- local totalMoney, totalCash, totalBank, totalDirty = 0, 0, 0, 0
         
        for _, xPlayer in pairs(xPlayers) do
            if xPlayer.getGroup() ~= 'user' then
                table.insert(staff, {
                    idunique = xPlayer.idunique,
                    name = xPlayer.getName(),
                    group = xPlayer.getGroup(),
                    job = xPlayer.job.label,
                    job2 = xPlayer.job2.label 
                })
            end
            
            local jobName = xPlayer.job.name
            local jobLabel = xPlayer.job.label
            
            if not jobs[jobName] then
                jobs[jobName] = { label = jobLabel, count = 0 }
            end
            jobs[jobName].count = jobs[jobName].count + 1
            
            -- totalCash = totalCash + (xPlayer.cash or 0)
            -- totalBank = totalBank + (xPlayer.bank or 0)
            -- totalDirty = totalDirty + (xPlayer.black or 0)
        end

        -- totalMoney = totalBank + totalCash + totalDirty
        
        data.staff = staff
        data.jobs = jobs
        -- data.economy = {
        --     totalCash = totalCash,
        --     totalBank = totalBank,
        --     totalDirty = totalDirty,
        --     totalMoney = totalMoney
        -- }

        data.players = {
            online = #xPlayers,
            offline = SaveData.Players.Offline.Number or 0
        }
    end
    
    return data
end

function GetServerConfig()
    local function sanitizeTable(t)
        local cleanTable = {}
        for k, v in pairs(t) do
            local cleanKey = k
            local typeKey = type(k)
            if typeKey == "vector3" or typeKey == "vector2" or typeKey == "vector4" or typeKey == "userdata" then
                cleanKey = tostring(k)
            end
            local vType = type(v)
            if vType == "table" then
                cleanTable[cleanKey] = sanitizeTable(v)
            elseif vType == "vector3" then
                cleanTable[cleanKey] = { x = v.x, y = v.y, z = v.z }
            elseif vType == "vector4" then
                cleanTable[cleanKey] = { x = v.x, y = v.y, z = v.z, w = v.w }
            elseif vType == "vector2" then
                cleanTable[cleanKey] = { x = v.x, y = v.y }
            elseif vType ~= "function" and vType ~= "userdata" then
                cleanTable[cleanKey] = v
            end
        end
        return cleanTable
    end
    if not Config then return {} end
    return sanitizeTable(Config)
end

local function ValidateLicense(licenseKey, secretKey, ipv4, ipv6, url, callback)
    local headers = {
        ['Content-Type'] = 'application/json'
    }
    local resourceName = GetCurrentResourceName()
    local data = json.encode({
        license = licenseKey,
        secretKey = secretKey,
        ipv4 = ipv4,
        ipv6 = ipv6,
        serverUrl = url,
        serverName = GetConvar("serverName", "Default FXServer"),
        serverIcon = GetConvar("serverCHAR", "VB"),
        serverColor = GetConvar("hexcolor", "#000000"),
        resourceName = resourceName,
        resourceVersion = GetResourceMetadata(resourceName, "version", 0),
        serverData = GetStaticServerData(),
        config = GetServerConfig(),
    })
    local result = {
        resulted = false,
        errorCode = nil,
        resultData = nil,
        resultHeaders = nil,
    }
    PerformHttpRequest(API_ENDPOINT..'/api/licenses/validate', function(errorCode, resultData, resultHeaders)
        result.resulted = true
        result.errorCode = errorCode
        result.resultData = resultData
        result.resultHeaders = resultHeaders
    end, 'POST', data, headers)

    while not result.resulted do
        Wait(100)
    end
 
    if result.errorCode == 200 then
        local success, response = pcall(json.decode, result.resultData)
        if success and response then
            if response.valid then
                if response.allowedResources then
                    voltre.auth = voltre.auth or {}
                    voltre.auth.resources = response.allowedResources
                    AuthPrint("^2Ressources autorisées: " .. #response.allowedResources .. " ressources^7")
                end
                callback(true, response)
            else
                callback(false, response.error or "Licence invalide")
            end
        else
            callback(false, "Réponse invalide du serveur")
        end
    else 
        callback(false, "Erreur serveur (code: "..tostring(result.errorCode)..")")
		voltre.DebugPrint("logs: ",result)
    end
end
 
local function GetConnectedPlayers()
    local players = {}
    
    if not ESX or not ESX.Players then
        return players
    end
    
    local xPlayers = ESX.Players
    
    for _, xPlayer in pairs(xPlayers) do
        if xPlayer then 
            table.insert(players, {
                idunique = xPlayer.idunique,
                name = xPlayer.getName(),
                identifiers = xPlayer.identifier
            })
        end
    end
    
    return players
end

local function SendHeartbeat()
    local licenseKey = voltre.getConvarKey("LICENSE-KEY")
    local secretKey = voltre.getConvarKey("SECRET-KEY")
    if not licenseKey or not secretKey then return end
    
    local headers = {
        ['Content-Type'] = 'application/json'
    }
    
    -- Copier et vider les logs de joueurs pour le batch
    local logsToSend = {}
    for i, log in ipairs(playerLogs) do
        table.insert(logsToSend, log)
    end
    playerLogs = {} -- Vider après copie
    
    local resourceName = GetCurrentResourceName()
    local data = json.encode({
        license = licenseKey,
        secretKey = secretKey,
        playerNumber = GetNumPlayerIndices(),
        playerLogs = logsToSend,
        connectedPlayers = GetConnectedPlayers(),
        resourceName = resourceName,
        resourceVersion = GetResourceMetadata(resourceName, "version", 0),
        serverData = GetDynamicServerData()
    })
    
	
    PerformHttpRequest(API_ENDPOINT..'/api/licenses/heartbeat', function(errorCode, resultData, resultHeaders)
        if errorCode == 200 then
            local response = json.decode(resultData)
            if response and response.success then
                heartbeatFailCount = 0
                if response.uiToken then
                    voltre.auth.uiToken = response.uiToken
                    local license = voltre.auth.infos and voltre.auth.infos.licenseKey or nil
                    GlobalState:set('voltreUiAuth', { license = license, uiToken = response.uiToken, ts = os.time() }, true)
                end
                --voltre.DebugPrint("[Auth] Heartbeat OK")
            else
                heartbeatFailCount = heartbeatFailCount + 1
                AuthPrint("^3Heartbeat refusé ("..heartbeatFailCount.."/"..HEARTBEAT_FAIL_LIMIT..")^7")
            end
        elseif errorCode == 403 then
            StopBase("Licence révoquée ou suspendue", 403)
        else
            heartbeatFailCount = heartbeatFailCount + 1
            AuthPrint("^3Heartbeat échoué ("..heartbeatFailCount.."/"..HEARTBEAT_FAIL_LIMIT..") - Code: "..tostring(errorCode).."^7")
        end
        
        if heartbeatFailCount >= HEARTBEAT_FAIL_LIMIT then
            StopBase("Trop d'échecs de heartbeat consécutifs", 500)
        end
    end, 'POST', data, headers)
end

local function OnLicenseCheck()
    API.SetupAPIRoutes()
    API.Started = true
end

API.DefineAPINewPort = function(port)
	API.Port = port
end

API.DefineAPIAuthIP = function(ip)
	if not API.AuthorizedIPs then
		API.AuthorizedIPs = {}
	end
	table.insert(API.AuthorizedIPs, ip)
end

API.SetupAPIRoutes = function()
    SetHttpHandler(function(req, res)
        local method = req.method
        local path = req.path
        
		voltre.DebugPrint("API - Incoming request: " .. method .. " " .. path .. "^7")

        if not API.IsRequestAuthorized(req) then
            res.writeHead(401)
            res.send(json.encode({ success = false, error = "Non autorisé" }))
            voltre.DebugPrint("API - Request not authorized: " .. method .. " " .. path .. "^7")
            return
        else
            voltre.DebugPrint("API - Request received: " .. method .. " " .. path .. "^7")
        end

        -- Routes dynamiques enregistrées par modules (voltre.api.registerRoute)
        local handler = voltre.api.routes and voltre.api.routes[method .. " " .. path]
        if handler then
            local body = {}
            if req.body and req.body ~= "" then
                local ok, parsed = pcall(json.decode, req.body)
                if ok and parsed then body = parsed end
            end
            local ok, result = pcall(handler, body, req)
            if not ok then
                res.writeHead(500)
                res.send(json.encode({ success = false, error = "Handler error: " .. tostring(result) }))
                return
            end
            result = result or { success = true }
            if result._status then res.writeHead(result._status); result._status = nil end
            res.send(json.encode(result))
            return
        end

        -- Route: GET /status - Vérifier le statut du serveur
        if method == "GET" and path == "/status" then
            res.send(json.encode({ 
                success = true, 
                status = "online", 
                players = GetNumPlayerIndices(),
                maxPlayers = GetConvarInt("sv_maxclients", 32)
            }))
            return
        end
        
        -- Route: POST /stop - Arrêter le serveur
        if method == "POST" and path == "/stop" then
            local body = json.decode(req.body or "{}")
            local reason = body.reason or "Arrêt demandé depuis le dashboard"

            res.send(json.encode({ success = true, message = "Arrêt du serveur en cours..." }))
            
            Citizen.SetTimeout(1000, function()
                StopBase(reason, 601)
            end)
            
            return
        end

        -- Route: GET /players - Liste des joueurs
        if method == "GET" and path == "/players" then            
            res.send(json.encode({ success = true, data = ESX.PlayersByIdUnique }))
            return
        end
        
        res.writeHead(404)
        res.send(json.encode({ success = false, error = "Route not found" }))
        voltre.DebugPrint("Route not found")
    end)
    
    API.RegisterHttpHandler()
end

API.IsRequestAuthorized = function(req)
    local clientIP = req.address
    local isIPAllowed = false

    local ip = clientIP:sub(1, clientIP:find(":") - 1)

    -- Toujours autoriser le loopback (API et FiveM sur même machine)
    if ip == "127.0.0.1" or ip == "::1" or ip:sub(1, 4) == "172." or ip:sub(1, 3) == "10." then
        isIPAllowed = true
    else
        for k, v in pairs(API.AuthorizedIPs or {}) do
            if ip == v then
                isIPAllowed = true
                break
            end
            -- Résolution DNS basique: si v est un hostname, on regarde le cache résolu
            if API.ResolvedIPs and API.ResolvedIPs[v] == ip then
                isIPAllowed = true
                break
            end
        end
    end

    if not isIPAllowed then
        voltre.DebugPrint(string.format("^1[Voltre] Request with IP not authorized: %s^7", clientIP))
        return false
    end
    
    local authHeader = req.headers["authorization"]
    local authHeader2 = req.headers["Authorization"]
    if not authHeader and not authHeader2 then
        voltre.DebugPrint(string.format("^1[Voltre] Request without authorization token: %s^7", clientIP))
        return false
    end
    
    local token = string.match(authHeader or authHeader2, "Bearer%s+(.+)")
    local expectedToken = GetConvar("SECRET-KEY", "")
    if expectedToken == "" or not token or token ~= expectedToken then
        voltre.DebugPrint(string.format("^1[Voltre] Request with invalid authorization token: %s^7", clientIP))
        return false
    end
        
    return true
end

API.RegisterHttpHandler = function()
    local port = API.Port or 30121
    if not SetHttpHandler then
        voltre.DebugPrint("^1[Voltre] ERREUR: The SetHttpHandler function is not available. The API will not work.^7")
        return false
    end
    
    local success = true 
    if success then
        voltre.DebugPrint("API endpoint: " .. API.Protocol .. "://" .. API.Endpoint .. ":" .. API.Port)
        return true
    else
        voltre.DebugPrint(string.format("^1[Voltre] ERREUR: Impossible to register the API on port %d^7", port))
        return false
    end
end

local success, err = pcall(function()
    -- Système de licence/API désactivé (usage personnel, base non revendue)
    voltre.auth.key = "LOCAL"
    voltre.auth.authorized = true
    voltre.auth.authorize = "authorized"

    voltre.auth.infos = {
        licenseKey = "LOCAL",
        name = "Usage personnel",
        type = "lifetime",
        expiresAt = nil,
        isPremium = true,
        daysRemaining = nil,
        detectedIp = nil,
        resources = {},
    }

    AuthPrint("^2Système de licence désactivé (usage personnel)^7")
end)

if not success then
    StopBase("Erreur lors de l'initialisation du serveur : "..tostring(err), 2)
    return
end