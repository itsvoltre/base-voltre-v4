

AddEventHandler('esx:playerLoaded', function(source, xPlayer)
	xPlayer.set('cuffState', {isCuffed = false, cuffMethod = nil})
end)

RegisterServerEvent('voltre:handcuff:handcuff')
AddEventHandler('voltre:handcuff:handcuff', function(target, wannacuff, method)
	if target == -1 then
		BanPlayerBySource(source, "Tentative de triche handcuff (0)")
		return
	end

	local xPlayer = ESX.GetPlayerFromId(source)
	local xPlayerTarget = ESX.GetPlayerFromId(target)
	if not xPlayer or not xPlayerTarget then return end -- cible déconnectée entre-temps
	local targetCuff = xPlayerTarget.get('cuffState')
	if targetCuff == nil then
		targetCuff = {isCuffed = false, cuffMethod = nil}
		xPlayerTarget.set('cuffState', targetCuff)
	end
	local dist = #(xPlayer.getCoords(true) - xPlayerTarget.getCoords(true))

	if dist < 30 then
		if wannacuff then
			if not targetCuff.isCuffed then
				if method == 'policecuff' then
					TriggerClientEvent('voltre:handcuff:arresting', xPlayer.source)
					TriggerClientEvent('voltre:handcuff:thecuff', target, true, xPlayer.source)
					xPlayerTarget.set('cuffState', {isCuffed = true, cuffMethod = method})
				elseif method == 'basiccuff' then
					TriggerClientEvent('voltre:handcuff:arresting', xPlayer.source)
					TriggerClientEvent('voltre:handcuff:thecuff', target, true, xPlayer.source)
					xPlayerTarget.set('cuffState', {isCuffed = true, cuffMethod = method})
				end
			end
		elseif not wannacuff then
			if targetCuff.isCuffed then
				if (method == targetCuff.cuffMethod) or (method == 'all') then
					TriggerClientEvent('voltre:handcuff:unarresting', xPlayer.source)
					TriggerClientEvent('voltre:handcuff:thecuff', target, false)
					xPlayerTarget.set('cuffState', {isCuffed = false, cuffMethod = nil})
				else
					TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous ne pouvez démenottez cette personne')
				end
			else
				TriggerClientEvent('esx:showNotification', xPlayer.source, 'Vous ne pouvez démenottez cette personne')
			end
		end
	else
		BanPlayerBySource(source, "Tentative de triche handcuff (1)")
	end
end)

ESX.RegisterUsableItem('basic_cuff', function(source)
	TriggerClientEvent('voltre:handcuff:cbClosestPlayerID', source, true, 'basiccuff')
end)

ESX.RegisterUsableItem('basic_key', function(source)
	TriggerClientEvent('voltre:handcuff:cbClosestPlayerID', source, false, 'basiccuff')
end)

ESX.RegisterUsableItem('police_cuff', function(source)
	TriggerClientEvent('voltre:handcuff:cbClosestPlayerID', source, true, 'policecuff')
end)

ESX.RegisterUsableItem('police_key', function(source)
	TriggerClientEvent('voltre:handcuff:cbClosestPlayerID', source, false, 'policecuff')
end)

ESX.RegisterUsableItem('lockpick', function(source)
	TriggerClientEvent('voltre:handcuff:cbClosestPlayerID', source, false, 'all')
end)

-- Unhandcuff
ESX.AddGroupCommand('demenotter', "admin", function(source, args, user)
	local xPlayer

	if args[1] then
		xPlayer = ESX.GetPlayerFromId(args[1])
	else
		xPlayer = ESX.GetPlayerFromId(source)
	end

	if xPlayer then
		xPlayer.triggerEvent('voltre:handcuff:thecuff', false)
		xPlayer.set('cuffState', {isCuffed = false, cuffMethod = nil})
	else
		ESX.ChatMessage(source, 'Player not online.')
	end
end, {help = "Se démenotter en urgence", params = { {name = "userid", help = "The ID of the player"}, {name = "reason", help = "The reason as to why you kick this player"} }})