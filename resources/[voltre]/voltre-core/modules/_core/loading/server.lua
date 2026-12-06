local enterPositions = {}

RegisterNetEvent("voltre:loading:playerInEnter", function(lastpos)
    enterPositions[source] = lastpos or true
end)

RegisterNetEvent("voltre:loading:playerLoaded", function()
    enterPositions[source] = nil
end)

AddEventHandler("playerDropped", function()
    enterPositions[source] = nil
end)

loadingEvent = {}
loadingEvent.onLogout = function(xPlayer)
    if xPlayer == nil then return end
    local pos = enterPositions[xPlayer.source]
    if pos == nil or pos == true then return end
    xPlayer.setLastPosition(pos)
end