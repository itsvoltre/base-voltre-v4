local API_ENDPOINT = ""

local Figlet = require('lib/figlet')
local typeWidth = 25

local function CompareVersions(current, latest)
    if not current or not latest then return 0 end
    
    local function parseVersion(v)
        local parts = {}
        for num in string.gmatch(tostring(v), "(%d+)") do
            table.insert(parts, tonumber(num))
        end
        return parts
    end
    
    local c = parseVersion(current)
    local l = parseVersion(latest)
    
    for i = 1, math.max(#c, #l) do
        local cv = c[i] or 0
        local lv = l[i] or 0
        if cv < lv then return -1 end
        if cv > lv then return 1 end
    end
    return 0
end

local function CheckResourceUpdates(apiResources)
    local updates = {}
    local upToDate = 0
    local outdated = 0
    
    for _, resource in ipairs(apiResources) do
        local resourceName = resource.slug or resource.name
        local latestVersion = resource.latestVersion
        
        if resourceName and latestVersion then
            local currentVersion = GetResourceMetadata(resourceName, 'version', 0)
            
            if currentVersion then
                local comparison = CompareVersions(currentVersion, latestVersion)
                if comparison < 0 then
                    table.insert(updates, {
                        name = resourceName,
                        current = currentVersion,
                        latest = latestVersion,
                        isCore = resource.isCore or false
                    })
                    outdated = outdated + 1
                else
                    upToDate = upToDate + 1
                end
            end
        end
    end
    
    return updates, upToDate, outdated
end

local function padRight(str, width)
    return str .. string.rep(" ", math.max(0, width - #str))
end

local function printStat(count, typeStr, success)
    local typePadded = padRight(typeStr, typeWidth)
    local result = success and "^2succès^0" or "^1échec^0"
    print(string.format("     [^3STATS^0] %4d %s %s", count, typePadded, result))
end

local function PrintServer()
    local fontPath = GetResourcePath(GetCurrentResourceName()) .. "/lib/fonts/Big.flf"
    Figlet.readfont(fontPath)
    local asciiArt = Figlet.getString(string.upper(voltre.getConvarKey("serverName")), true, true)
    print("")
    print("")
    print("")
    print(voltre.getConvarKey("jsColor")..asciiArt.."^7") -- Affiche dans la console serveur
    print("")
    print("     [^5AUTHOR^7] Base developped by Nykz and Voltre")
    print("     [^5DISCORD^7] discord.gg/WNSxPDC8cb ^7")

    if voltre.auth.infos.type ~= "lifetime" then
        print("     [^6LICENSE^7] Jours restant : ^1"..math.floor(voltre.auth.infos.daysRemaining).."^7 | Expiration : ^2"..os.date("%d/%m/%Y", voltre.auth.infos.expiresAt).."^7")
    else
        print("     [^6LICENSE^7] Expiration : ^2Aucune^7")
    end
	if voltre.auth.infos.isPremium then
		print("     [^3LICENSE^7] Premium : ^2Oui^7")
	else
		print("     [^3LICENSE^7] Premium : ^1Non^7")
	end
    if voltre.auth.infos.resources and #voltre.auth.infos.resources > 0 then
        local updates, upToDate, outdated = CheckResourceUpdates(voltre.auth.infos.resources)
        print("     [^1RESOURCES^7] ^2"..upToDate.."^7 à jour, ^3"..outdated.."^7 mise(s) à jour disponible(s)")
        if #updates > 0 then
            for _, update in ipairs(updates) do
                local coreTag = update.isCore and "^5[CORE]^7 " or ""
                print("       → "..coreTag.."^4"..update.name.."^7: ^1"..update.current.."^7 → ^2"..update.latest.."^7")
            end
        end
    end
    print("")
    print("")
    printStat(ESX.Table.SizeOf(SaveData.Players.Offline.List), "Joueur(s)", SaveData.Players.Offline.Loaded ~= false)
    printStat(ESX.Table.SizeOf(SaveData.Admin.Staffs.List), "Staff(s)", SaveData.Admin.Staffs.Load ~= false)
    printStat(ESX.Table.SizeOf(SaveData.SafeZone.List), "SafeZone(s)", SaveData.SafeZone.Load ~= false)
    printStat(ESX.Table.SizeOf(SaveData.World.Props), "Prop(s) (Monde)", SaveData.World.Props ~= nil)
    printStat(ESX.Table.SizeOf(SaveData.World.Vehicles), "Vehicule(s) (Monde)", SaveData.World.Vehicles ~= nil)
    printStat(ESX.Table.SizeOf(SaveData.json.owned_vehicles), "Vehicule(s) (Garage)", SaveData.json.owned_vehicles ~= nil)
    print("")
    print("")
    voltre.auth.visual = true
end

exports("showLicense", function()
    while (not voltre.auth.authorized) do Wait(10) end
    if not voltre.auth.authorized then return end

    voltre.auth.visual = false

    local success, err = pcall(function()
        PrintServer()
    end)
    if not success then
        voltre.DebugPrint("[Auth] Error while printing server info: "..tostring(err))
        return false
    end
    return true
end)