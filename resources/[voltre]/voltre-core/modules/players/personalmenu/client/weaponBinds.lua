
Citizen.CreateThread(function()
    voltre.fct.waitPlayerLoaded()
    
    Wait(10000)
    -- On relit et on reecrit sous la meme cle (v.id) : l'ancienne version
    -- lisait sous 'one'..'five' mais reecrivait sous l'index numerique, si
    -- bien que rien n'etait jamais restaure au demarrage.
    for _, v in ipairs(Config.WeaponsBinds) do
        local saved = getWeaponKeybind(v.id)
        if saved.weapon == nil or saved.label == nil then
            setWeaponKeybind(v.id, 'WEAPON_UNARMED', v.weaponLabel or 'Aucun', 'weapon')
        else
            setWeaponKeybind(v.id, saved.weapon, saved.label, saved.kind)
        end
    end
end)

exports('setWeaponKeybind', function(name, weaponHash, weaponLabel, kind)
    return setWeaponKeybind(name, weaponHash, weaponLabel, kind)
end)

exports('getWeaponKeybind', function(name)
    return getWeaponKeybind(name)
end)

-- Etat complet des 5 raccourcis, pour repeupler l'inventaire a son ouverture.
exports('getWeaponKeybinds', function()
    local binds = {}
    for _, v in ipairs(Config.WeaponsBinds) do
        binds[v.id] = getWeaponKeybind(v.id)
    end
    return binds
end)


-- `kind` distingue une arme d'un item consommable : les deux peuvent occuper
-- un raccourci, mais la touche ne fait pas la meme chose.
function setWeaponKeybind(name, weaponHash, weaponLabel, kind)
    if name == nil or weaponHash == nil or weaponLabel == nil then return end
    kind = kind or 'weapon'
    SetResourceKvp(ESX.Config("serverName")..':weaponKeybinds'..name, weaponHash)
    SetResourceKvp(ESX.Config("serverName")..':weaponKeybinds'..name..':label', weaponLabel)
    SetResourceKvp(ESX.Config("serverName")..':weaponKeybinds'..name..':kind', kind)
    TriggerEvent("ZgegFramework:changeShortCut", name, weaponHash, nil, kind)
    return {weapon = weaponHash, label = weaponLabel, kind = kind}
end

function getWeaponKeybind(name)
    local value = GetResourceKvpString(ESX.Config("serverName")..':weaponKeybinds'..name)
    local value2 = GetResourceKvpString(ESX.Config("serverName")..':weaponKeybinds'..name..':label')
    local kind = GetResourceKvpString(ESX.Config("serverName")..':weaponKeybinds'..name..':kind')
    return {weapon = value, label = value2, kind = kind or 'weapon'}
end

for i = 1, #Config.WeaponsBinds do
    RegisterCommand('weaponKeyBinds'..Config.WeaponsBinds[i].id, function()
        local success, isInInventory = pcall(function()
            return VoltreInventory.isOpen
        end)
        if success and isInInventory then
            local Data = Config.WeaponsBinds[i]            
        else
            if IsControlPressed(0, 62) then
                voltre.DebugPrint("Control 62 pressed")
                return
            end
            local keyboardData = getWeaponKeybind(Config.WeaponsBinds[i].id)

            -- Raccourci sur un item consommable : on l'utilise s'il est en poche.
            if keyboardData.kind == 'item' then
                if not keyboardData.weapon then return end
                local owned = 0
                for _, item in pairs(ESX.PlayerData.inventory or {}) do
                    if item.name == keyboardData.weapon then
                        owned = item.count or 0
                        break
                    end
                end
                if owned <= 0 then
                    voltre.DebugPrint("Shortcut item not in inventory: "..tostring(keyboardData.weapon))
                    return
                end
                UseItem(keyboardData.weapon, 1)
                return
            end

            -- Le slot vide est stocke tantot en clair, tantot en hash.
            if keyboardData.weapon == nil
                or keyboardData.weapon == 'WEAPON_UNARMED'
                or tonumber(keyboardData.weapon) == `WEAPON_UNARMED` then
                voltre.DebugPrint("Weapon is unarmed")
                return
            end
            if #ESX.PlayerData.loadout <= 0 then 
                voltre.DebugPrint("No weapons in loadout")
                return 
            end
    
            BlockWeaponWheelThisFrame()
            HudWeaponWheelIgnoreSelection()
            HudWeaponWheelIgnoreControlInput()
            
            local gameTimer = GetGameTimer()
    
            Citizen.CreateThread(function ()
                while GetGameTimer() - gameTimer < 1000 do
                    Citizen.Wait(1)
                    BlockWeaponWheelThisFrame()
                    HudWeaponWheelIgnoreSelection()
                    HudWeaponWheelIgnoreControlInput()
                    HideHudComponentThisFrame(19)
                end
            end)
    
            Wait(200)
    
            local loadout = ESX.PlayerData.loadout
            for k,v in pairs(ESX.PlayerData.loadout) do
                if v.name == keyboardData.weapon then
                    if v.metadata ~= nil and v.metadata.restricted == true then
                        voltre.DebugPrint("Weapon is restricted")
                        return 
                    end
                    if Config.AmmunationShop.repairSysteme and v.durability ~= nil and v.durability >= 95.0 then 
                        voltre.DebugPrint("Weapon is already at full durability")
                        return 
                    end
                    if GetSelectedPedWeapon(PlayerPedId()) == GetHashKey(v.name) then
                        local _, weaponData = ESX.GetWeapon(v.name)
                        SetCurrentPedWeapon(PlayerPedId(), `WEAPON_UNARMED`, true)
                        PlayerState.weapon = GetSelectedPedWeapon(PlayerPedId())
                    else
                        SetCurrentPedWeapon(PlayerPedId(), v.name, true)
                        PlayerState.weapon = GetSelectedPedWeapon(PlayerPedId())
                    end
                end
            end 
        end
    end)
    RegisterKeyMapping('weaponKeyBinds'..Config.WeaponsBinds[i].id, ('%s'):format(Config.WeaponsBinds[i].label), 'keyboard', Config.WeaponsBinds[i].bind)
end