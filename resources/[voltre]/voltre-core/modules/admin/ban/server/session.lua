-- La commande /ban attend un ID unique. Les contrôles anti-triche, eux, n'ont que
-- l'ID de session (source) : ils doivent passer par ces fonctions, jamais par
-- ExecuteCommand("ban " .. source), qui bannirait un autre joueur.

--- Bannit un joueur connecté à partir de son ID de session.
--- Lit les identifiants FiveM directement : marche aussi avant le chargement de xPlayer.
---@param playerSrc number ID de session
---@param reason string
---@param days number|nil durée en jours (nil ou 0 = permanent)
---@return boolean
function BanPlayerBySource(playerSrc, reason, days)
	playerSrc = tonumber(playerSrc)
	days = tonumber(days) or 0
	reason = (reason and reason ~= "") and tostring(reason) or Text.noreason

	local playerName = playerSrc and playerSrc > 0 and GetPlayerName(playerSrc)
	if not playerName then
		print(("[^1BAN^7] ID de session %s introuvable, ban ignoré (%s)"):format(tostring(playerSrc), reason))
		return false
	end

	local ids = {}
	for _, identifier in ipairs(GetPlayerIdentifiers(playerSrc)) do
		local kind = identifier:match("^(%w+):")
		if kind then ids[kind] = identifier end
	end

	local permanent = days <= 0
	voltre.logs.send("Logs", "Le joueur Console\nA ban le joueur "..playerName, "ban")
	ban(0, ids.license, ids.steam, ids.live, ids.xbl, ids.discord, ids.ip, playerName, "Console", permanent and 0 or days, reason, permanent and 1 or 0)
	DropPlayer(playerSrc, (permanent and Text.yourpermban or Text.yourban) .. reason)
	return true
end

--- Action réservée à Config.GroupeHighPerm : un joueur normal est banni, mais un staff
--- de rang inférieur, qui voit le bouton dans le menu admin, est seulement refusé.
---@param playerSrc number ID de session
---@param reason string
function BanUnlessStaff(playerSrc, reason)
	local xPlayer = ESX.GetPlayerFromId(playerSrc)
	if xPlayer and xPlayer.getGroup() ~= "user" then
		xPlayer.showNotification("~r~Votre rang ne permet pas cette action.")
		return
	end
	BanPlayerBySource(playerSrc, reason)
end
