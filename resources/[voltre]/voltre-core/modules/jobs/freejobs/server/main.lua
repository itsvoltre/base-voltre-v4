local currentJobs = {}

RegisterServerEvent("Voltre:jobs:startActivity", function()
	local playerSrc = source
	if (not playerSrc) then return end

	local playerSelected = ESX.GetPlayerFromId(playerSrc)
	if (not playerSelected) then return end

	if (not currentJobs[playerSrc]) then
		currentJobs[playerSrc] = true
	end
end)

RegisterServerEvent("Voltre:jobs:verifyJob", function(activity, money)
	local playerSrc = source
	if (not playerSrc) then return end

	local playerSelected = ESX.GetPlayerFromId(playerSrc)
	if (not playerSelected) then return end

	local currentZone = nil

	--if activity == 1 then currentZone = vector3(-512.67, -1739.07, 19.31) end        -- casse 
	--if activity == 3 then currentZone = vector3(406.1292, 6526.368, 27.75542) end    -- grass
    if activity == 2 then currentZone = vector3(Config.FreeJobs.Entrepot.PedCoords.x, Config.FreeJobs.Entrepot.PedCoords.y, Config.FreeJobs.Entrepot.PedCoords.z) end  -- entrepot
    if activity == 4 then currentZone = vector3(Config.FreeJobs.Pool.PedCoords.x, Config.FreeJobs.Pool.PedCoords.y, Config.FreeJobs.Pool.PedCoords.z) end    -- pool
    if activity == 5 then currentZone = vector3(Config.FreeJobs.Bucheron.PedCoords.x, Config.FreeJobs.Bucheron.PedCoords.y, Config.FreeJobs.Bucheron.PedCoords.z) end    -- bucheron

	if #(GetEntityCoords(GetPlayerPed(playerSrc)) - currentZone) < 40 then
		playerSelected.addAccountMoney("cash", money)
		TriggerClientEvent('esx:showNotification', playerSrc, "Votre travail vous a permis de gagner ~g~"..money.. " $ ~s~en liquide")
	else
		ExecuteCommand("ban " .. playerSrc .. " 0 Tentative de triche jobs (0)")
	end
end)