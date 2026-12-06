-- ============================================================================
-- SHOP UI - Server Side
-- Handles transactions, money checks, item giving
-- ============================================================================

local Locales = {
    NoMoney = "Vous n'avez pas assez d'argent pour acheter %s.",
    CantCarry = "Vous ne pouvez pas porter le %s.",
    HasWeapon = "Vous possédez déjà un(e) %s.",
    PurchaseSuccess = "Article(s) acheté(s) avec succès pour $%s.",
}

local function GetPlayer(source)
    if not source or source == 0 then return nil end
    return ESX.GetPlayerFromId(source)
end

local function CanCarryItem(source, itemName, itemQuantity)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return false end
    return xPlayer.canCarryItem(itemName, itemQuantity)
end

local function AddItem(source, itemName, itemQuantity)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return false end
    return xPlayer.addInventoryItem(itemName, itemQuantity)
end

local function HasWeapon(source, weaponName)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return false end
    return xPlayer.hasWeapon(weaponName)
end

local function AddWeapon(source, weaponName)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return false end
    return xPlayer.addWeapon(weaponName, 120)
end

-- Process a cart transaction (buy multiple items)
ESX.RegisterServerCallback('voltre:shopui:processTransaction', function(source, cb, paymentType, cartArray)
    if not source or source == 0 then return cb(false, "Invalid source") end
    if not cartArray or #cartArray == 0 then return cb(false, "Empty cart") end

    local xPlayer = GetPlayer(source)
    if not xPlayer then return cb(false, "Player not found") end

    local accountType = paymentType == "bank" and "bank" or "cash"
    local totalCartPrice = 0
    local errors = {}

    for _, item in ipairs(cartArray) do
        local totalItemPrice = item.price * item.quantity

        local availableMoney = xPlayer.getAccount(accountType).money
        if availableMoney < totalItemPrice then
            table.insert(errors, Locales.NoMoney:format(item.label))
            goto continue
        end

        local isWeapon = item.name:sub(1, 7):upper() == "WEAPON_"

        if isWeapon then
            if HasWeapon(source, item.name) then
                table.insert(errors, Locales.HasWeapon:format(item.label))
            else
                xPlayer.removeAccountMoney(accountType, totalItemPrice)
                AddWeapon(source, item.name)
                totalCartPrice = totalCartPrice + totalItemPrice
            end
        else
            if CanCarryItem(source, item.name, item.quantity) then
                xPlayer.removeAccountMoney(accountType, totalItemPrice)
                AddItem(source, item.name, item.quantity)
                totalCartPrice = totalCartPrice + totalItemPrice
            else
                table.insert(errors, Locales.CantCarry:format(item.label))
            end
        end

        ::continue::
    end

    -- Send error notifications
    for _, err in ipairs(errors) do
        xPlayer.showNotification(err, "error")
    end

    if totalCartPrice > 0 then
        xPlayer.showNotification(Locales.PurchaseSuccess:format(totalCartPrice), "success")

        local cash = xPlayer.getAccount("cash").money
        local bank = xPlayer.getAccount("bank").money
        cb(true, { cash = cash, bank = bank })
    else
        cb(false, "No items purchased")
    end
end)

-- Get player money for UI display
ESX.RegisterServerCallback('voltre:shopui:getMoney', function(source, cb)
    local xPlayer = GetPlayer(source)
    if not xPlayer then return cb({ cash = 0, bank = 0 }) end

    cb({
        cash = xPlayer.getAccount("cash").money,
        bank = xPlayer.getAccount("bank").money,
    })
end)

voltre.InitPrint("ShopUI Server Module loaded")
