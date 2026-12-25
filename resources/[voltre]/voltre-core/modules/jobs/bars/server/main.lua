local BarBuilderCounter = 0
BarList = {}

while SaveData.json == nil do Wait(10) end
while SaveData.json["entreprises"] == nil do Wait(10) end

RegisterNetEvent('Voltre:createbarbuilder', function(namejob, labeljob, PosVestiaire, PosBar, PosBoss)
    local xPlayer = ESX.GetPlayerFromId(source)
    if Config.GroupeHighPerm[xPlayer.getGroup()] ~= nil then
        if SaveData.json["entreprises"]["Bar"][namejob] ~= nil then 
            return xPlayer.showNotification("Cette Entreprise Bar Existe déjà")
        end
        voltre.fct.sql.CheckJobAndCreate(namejob, labeljob)
        voltre.fct.sql.CheckSocietyAndCreate(namejob, labeljob)
        voltre.fct.sql.CheckJobGradeAndCreate(namejob, "PDG", "boss", 2)
        voltre.fct.sql.CheckJobGradeAndCreate(namejob, "Responsable", "responsable", 1)
        voltre.fct.sql.CheckJobGradeAndCreate(namejob, "Employer", "employer", 0)
        MySQL.Async.fetchAll('SELECT * FROM `addon_account` WHERE `name` = @name', {
			['@name'] = 'society_'..namejob,
		}, function(result)
			if result[1] == nil then 
                MySQL.Async.execute("INSERT INTO `addon_account` (`name`, `label`, `shared`) VALUES (@name, @label, @shared) ", {
                    ['@name'] = 'society_'..namejob,
                    ['@label'] = labeljob,
                    ['@shared'] = 1
                })
            end
        end)
        MySQL.Async.fetchAll('SELECT * FROM `addon_inventory` WHERE `name` = @name', {
			['@name'] = 'society_'..namejob,
		}, function(result)
			if result[1] == nil then 
                MySQL.Async.execute("INSERT INTO `addon_inventory` (`name`, `label`, `shared`) VALUES (@name, @label, @shared) ", {
                    ['@name'] = 'society_'..namejob,
                    ['@label'] = labeljob,
                    ['@shared'] = 1
                })
            end
        end)

        BarBuilderCounter = BarBuilderCounter +1
        SaveData.json["entreprises"]["Bar"][namejob] = {}
        SaveData.json["entreprises"]["Bar"][namejob].type = "Bar"
        SaveData.json["entreprises"]["Bar"][namejob].name = namejob
        SaveData.json["entreprises"]["Bar"][namejob].label = labeljob
        SaveData.json["entreprises"]["Bar"][namejob].PosVestiaire = PosVestiaire
        SaveData.json["entreprises"]["Bar"][namejob].PosBar = PosBar
        SaveData.json["entreprises"]["Bar"][namejob].PosBoss = PosBoss
        

        Cache.SaveOne('entreprises')
        TriggerClientEvent('esx:showNotification', source, 'Le Job à été crée avec succès.')
        Wait(1000)
        ExecuteCommand('refreshGlobalsInformations')
        InitSociety2(namejob)
        TriggerClientEvent('Voltre:receiveBarBuilder', -1, SaveData.json["entreprises"]["Bar"])
    else
        BanUnlessStaff(source, "Tentative de triche creation barbuilder (0)")
    end
end)

RegisterNetEvent('Voltre:bar:refreshSetJob', function(namejob)
    local xPlayer = ESX.GetPlayerFromId(source)
    if Config.GroupeHighPerm[xPlayer.getGroup()] ~= nil then
        if SaveData.json["entreprises"]["Bar"][namejob] == nil then 
            return 
        end
        local labeljob = SaveData.json["entreprises"]["Bar"][namejob].label
        voltre.fct.sql.CheckJobAndCreate(namejob, labeljob)
        voltre.fct.sql.CheckSocietyAndCreate(namejob, labeljob)
        voltre.fct.sql.CheckJobGradeAndCreate(namejob, "PDG", "boss", 2)
        voltre.fct.sql.CheckJobGradeAndCreate(namejob, "Responsable", "responsable", 1)
        voltre.fct.sql.CheckJobGradeAndCreate(namejob, "Employer", "employer", 0)
        
        MySQL.Async.fetchAll('SELECT * FROM `addon_account` WHERE `name` = @name', {
			['@name'] = 'society_'..namejob,
		}, function(result)
			if result[1] == nil then 
                MySQL.Async.execute("INSERT INTO `addon_account` (`name`, `label`, `shared`) VALUES (@name, @label, @shared) ", {
                    ['@name'] = 'society_'..namejob,
                    ['@label'] = labeljob,
                    ['@shared'] = 1
                })
            end
        end)
        MySQL.Async.fetchAll('SELECT * FROM `addon_inventory` WHERE `name` = @name', {
			['@name'] = 'society_'..namejob,
		}, function(result)
			if result[1] == nil then 
                MySQL.Async.execute("INSERT INTO `addon_inventory` (`name`, `label`, `shared`) VALUES (@name, @label, @shared) ", {
                    ['@name'] = 'society_'..namejob,
                    ['@label'] = labeljob,
                    ['@shared'] = 1
                })
            end
        end)

        Wait(3000)
        ExecuteCommand('refreshGlobalsInformations')
        InitSociety2(namejob)
    else
        BanUnlessStaff(source, "Tentative de triche creation barbuilder (0)")
    end
end)

RegisterNetEvent('Voltre:DeleteBars', function(value)
	local xPlayer = ESX.GetPlayerFromId(source)
	if Config.GroupeHighPerm[xPlayer.getGroup()] ~= nil then
		if SaveData.json["entreprises"]["Bar"][value] then
			SaveData.json["entreprises"]["Bar"][value] = nil
            BarBuilderCounter = BarBuilderCounter - 1
            Cache.SaveOne('entreprises')
            TriggerClientEvent('Voltre:receiveBarBuilder', -1, SaveData.json["entreprises"]["Bar"])
		end
	end
end)

RegisterNetEvent('Voltre:initBarBuilder', function()
	TriggerClientEvent('Voltre:receiveBarBuilder', source, SaveData.json["entreprises"]["Bar"], BarBuilderCounter)
end)

RegisterCommand('createbar', function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if Config.GroupeHighPerm[xPlayer.getGroup()] ~= nil then
		TriggerClientEvent('Voltre:createbarbuildermenu', source)
	end
end)

RegisterNetEvent("Voltre:bar:take", function(societyName, name, quantity)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.job.name == societyName then
        TriggerEvent('Voltre:esx_addoninventory:getSharedInventory', 'society_'..societyName, function(inventory)
            inventory.removeItem(name, quantity)
            xPlayer.addInventoryItem(name, quantity)
            xPlayer.showNotification("Vous avez pris : "..name.." "..quantity.."X")
            exports["voltre-core"]:SendLogs("Logs","Le joueur : "..xPlayer.getName().." (T"..source.." U"..xPlayer.getIdunique()..") a récuperer "..name.." "..quantity.."X dans le Bar ("..societyName..")","society", {idunique_auteur = xPlayer.getIdunique(), name = xPlayer.getName()})
        end)
    end
end)

ESX.RegisterServerCallback('Voltre:getStockItemsBar', function(source, cb, societyName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.job.name == societyName then
        TriggerEvent('Voltre:esx_addoninventory:getSharedInventory', 'society_'..societyName, function(inventory)
            local finalinv = {}
            if inventory ~= nil then
                for k,v in pairs(inventory.items) do
                    if ESX.GetItem(v.name) == nil then
                        print("MERCI DE CREER L'ITEM : "..v.name.." POUR LE BAR : "..xPlayer.getJob().label)
                    else
                        table.insert(finalinv, {name=v.name,count=v.count,label=ESX.GetItemLabel(v.name)})
                    end
                end
            end
            cb(finalinv)
        end)
    else
        -- Refus sans ban : le menu reste ouvert chez un employé qui vient de perdre son job
        xPlayer.showNotification("~r~Vous n'avez pas le métier requis.")
        cb({})
    end
end)