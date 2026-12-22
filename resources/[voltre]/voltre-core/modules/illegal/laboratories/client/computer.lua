-- ============================================================================
-- ORDINATEUR DU LABORATOIRE
-- Remplace la ressource externe cuchi_computer : menus ox_lib (voltre-deps),
-- branchés sur les callbacks de laboratories/server/main.lua.
-- ============================================================================

local MENU = "voltre_labo_computer"
local openMain, openUpgrades, openTypes, openEmployees, openEmployee, openDelivery, openMembers, openMember, openMarket, openBilling

local function money(value)
    return ESX.Math.GroupDigits(math.floor(tonumber(value) or 0)) .. "$"
end

local function getLab(id)
    return voltre.data.illegals.laboratories.list[id]
end

local function show(suffix, title, options, parent)
    local menuId = MENU .. suffix
    if #options == 0 then
        options[1] = { title = "Rien à afficher", disabled = true }
    end
    lib.registerContext({ id = menuId, title = title, menu = parent and (MENU .. parent) or nil, options = options })
    lib.showContext(menuId)
end

local function confirm(title, content)
    return lib.alertDialog({
        header = title,
        content = content,
        centered = true,
        cancel = true,
        labels = { confirm = "Confirmer", cancel = "Annuler" },
    }) == "confirm"
end

-- Appelle le serveur, affiche sa réponse, puis rouvre le menu à jour
local function request(name, reopen, ...)
    ESX.TriggerServerCallback("voltre:labo:" .. name, function(success, message)
        if message then ESX.ShowNotification(message) end
        Wait(300) -- laisse arriver voltre:labo:edit
        if reopen then reopen() end
    end, ...)
end

local function sortedKeys(list, sorter)
    local keys = {}
    for k in pairs(list or {}) do keys[#keys + 1] = k end
    table.sort(keys, sorter or function(a, b) return tostring(a) < tostring(b) end)
    return keys
end

function openUpgrades(id)
    local lab = getLab(id)
    if not lab then return end
    local config, options = Config.laboratoire.upgrades, {}

    for _, key in ipairs(sortedKeys(config, function(a, b) return config[a].index < config[b].index end)) do
        local upgrade = config[key]
        if upgrade.type == "all" or upgrade.type == lab.type then
            local owned = lab.upgrades[key] == true
            local description = upgrade.description
            for label, cost in pairs(upgrade.prices.consommation or {}) do
                description = description .. "\n" .. label .. " : " .. money(cost) .. " / mois"
            end
            options[#options + 1] = {
                title = upgrade.label .. (owned and " (installé)" or " - " .. money(upgrade.prices.oneTime)),
                description = description,
                icon = owned and "check" or "cart-shopping",
                disabled = owned,
                onSelect = function()
                    if confirm(upgrade.label, "Acheter pour " .. money(upgrade.prices.oneTime) .. " (banque) ?") then
                        request("purchaseUpgrade", function() openUpgrades(id) end, key, id)
                    else
                        openUpgrades(id)
                    end
                end,
            }
        end
    end
    show("_upgrades", "Améliorations", options, "")
end

function openTypes(id)
    local lab = getLab(id)
    if not lab then return end
    local options = {}

    for _, key in ipairs({ "weed", "meth" }) do -- seuls types ayant une production
        local labType = Config.laboratoire.type[key]
        local current = lab.type == key
        options[#options + 1] = {
            title = labType.label .. (current and " (actuel)" or " - " .. money(labType.price)),
            icon = "flask",
            disabled = current,
            onSelect = function()
                local warning = lab.type == "weed" and "\n\nToutes les plantes en place seront détruites." or ""
                if confirm("Changer de production", "Passer en " .. labType.label .. " pour " .. money(labType.price) .. " (banque) ?" .. warning) then
                    request("purchaseLabType", function() openMain(id) end, key, id)
                else
                    openTypes(id)
                end
            end,
        }
    end
    show("_types", "Type de production", options, "")
end

function openEmployee(id, key)
    local config = Config.laboratoire.employees[key]
    local function back() openEmployees(id) end
    show("_employee", config.name, {
        {
            title = "Payer le salaire - " .. money(config.prices.daily),
            icon = "money-bill",
            onSelect = function() request("payEmployee", back, key, id) end,
        },
        {
            title = "Renvoyer",
            icon = "user-xmark",
            onSelect = function()
                if confirm("Renvoyer " .. config.name, "Cette action est définitive.") then
                    request("fireEmployee", back, key, id)
                else
                    back()
                end
            end,
        },
    }, "_employees")
end

function openEmployees(id)
    local lab = getLab(id)
    if not lab then return end
    local options = {}

    for _, key in ipairs(sortedKeys(Config.laboratoire.employees)) do
        local employee = Config.laboratoire.employees[key]
        if employee.labType == nil or employee.labType == lab.type then
            local hired = lab.employees and lab.employees[key]
            local status = " - " .. money(employee.prices.onetime)
            if hired then status = hired.getPayed and " (embauché)" or " (salaire à payer)" end
            options[#options + 1] = {
                title = employee.name .. status,
                description = employee.description .. "\nSalaire : " .. money(employee.prices.daily) .. " / jour",
                icon = hired and "user-check" or "user-plus",
                onSelect = function()
                    if hired then
                        openEmployee(id, key)
                    elseif confirm("Embaucher " .. employee.name, "Payer " .. money(employee.prices.onetime) .. " (banque) ?") then
                        request("hireEmployee", function() openEmployees(id) end, key, id)
                    else
                        openEmployees(id)
                    end
                end,
            }
        end
    end
    show("_employees", "Employés", options, "")
end

function openDelivery(id)
    local lab = getLab(id)
    if not lab then return end
    local config, products, rows = Config.laboratoire.delivery, {}, {}

    for _, product in ipairs(config.items) do
        if product.type == "all" or product.type == lab.type then
            products[#products + 1] = product
            rows[#rows + 1] = {
                type = "number",
                label = product.label .. " - " .. money(product.price),
                default = 0,
                min = 0,
                max = config.maxQuantity,
            }
        end
    end

    local input = lib.inputDialog("Delivery-Service", rows)
    if not input then return openMain(id) end

    local cart, total = {}, 0
    for i, product in ipairs(products) do
        local quantity = math.floor(tonumber(input[i]) or 0)
        if quantity > 0 then
            cart[#cart + 1] = { name = product.name, quantity = quantity }
            total = total + quantity * product.price
        end
    end
    if #cart == 0 then return openMain(id) end

    if confirm("Valider la commande", "Total : " .. money(total) .. " (banque).\n\nLivraison dans votre Drop-box.") then
        request("placeDeliveryOrder", function() openMain(id) end, cart, id)
    else
        openMain(id)
    end
end

function openMember(id, key)
    local lab = getLab(id)
    local member = lab and lab.members and lab.members[key]
    if not member then return openMembers(id) end

    show("_member", member.name or ("ID " .. key), {
        {
            title = "Permissions",
            icon = "key",
            onSelect = function()
                local current, choices = {}, {}
                for k, v in pairs(member.permissions or {}) do
                    current[#current + 1] = type(k) == "number" and v or k
                end
                for _, perm in ipairs(sortedKeys(Config.laboratoire.Permissions)) do
                    choices[#choices + 1] = { value = perm, label = Config.laboratoire.Permissions[perm].label }
                end
                local input = lib.inputDialog("Permissions", {
                    { type = "multi-select", label = member.name, options = choices, default = current },
                })
                if not input then return openMember(id, key) end
                request("updateMemberPermissions", function() openMember(id, key) end, key, id, input[1] or {})
            end,
        },
        {
            title = "Retirer du laboratoire",
            icon = "user-xmark",
            onSelect = function() request("removeMember", function() openMembers(id) end, key, id) end,
        },
    }, "_members")
end

function openMembers(id)
    local lab = getLab(id)
    if not lab then return end
    local options = {
        {
            title = "Inviter un joueur",
            icon = "user-plus",
            onSelect = function()
                local input = lib.inputDialog("Inviter un joueur", { { type = "number", label = "ID unique", required = true, min = 1 } })
                if not input then return openMembers(id) end
                request("inviteMember", function() openMembers(id) end, input[1], id)
            end,
        },
    }
    for _, key in ipairs(sortedKeys(lab.members)) do
        options[#options + 1] = {
            title = lab.members[key].name or ("ID " .. key),
            description = "ID unique : " .. key,
            icon = "user",
            onSelect = function() openMember(id, key) end,
        }
    end
    if lab.ownerType == "ind" then
        options[#options + 1] = {
            title = "Transférer la propriété",
            icon = "right-left",
            onSelect = function()
                local input = lib.inputDialog("Transférer la propriété", { { type = "number", label = "ID unique du nouveau propriétaire", required = true, min = 1 } })
                if input and confirm("Transférer la propriété", "Vous ne serez plus propriétaire du laboratoire.") then
                    request("transferOwnership", nil, input[1], id)
                else
                    openMembers(id)
                end
            end,
        }
    end
    show("_members", "Membres", options, "")
end

function openMarket(id)
    ESX.TriggerServerCallback("voltre:labo:getMarket", function(market)
        local last, options = market and market[#market], {}
        for _, key in ipairs(sortedKeys(last and last.drugs)) do
            local config, drug = Config.DrugsMarket.market[key], last.drugs[key]
            if config and not config.hide then
                options[#options + 1] = {
                    title = config.label .. " - " .. money(drug.price) .. " / pochon",
                    description = "Demande : " .. ESX.Math.GroupDigits(drug.request) .. "\nVendus : " .. ESX.Math.GroupDigits(drug.totalSell),
                    icon = "chart-line",
                }
            end
        end
        show("_market", "Étude de marché", options, "")
    end, id)
end

function openBilling(id)
    ESX.TriggerServerCallback("voltre:labo:getBillingInfo", function(info)
        if not info then return end
        local function days(date)
            return math.max(0, math.ceil((date - GetCloudTimeAsInt()) / 86400)) .. " jour(s)"
        end
        local options = {
            {
                title = "Estimation mensuelle : " .. money(info.monthlyEstimate),
                description = info.nextBillDate and ("Prochaine facture dans " .. days(info.nextBillDate)) or nil,
                icon = "calendar",
            },
        }
        if (info.currentBill or 0) > 0 then
            options[#options + 1] = {
                title = "Payer la facture - " .. money(info.currentBill),
                description = info.billDeadline and ("Échéance dans " .. days(info.billDeadline)) or nil,
                icon = "file-invoice-dollar",
                onSelect = function() request("payBill", function() openBilling(id) end, id) end,
            }
        else
            options[#options + 1] = { title = "Aucune facture en attente", icon = "check", disabled = true }
        end
        show("_billing", "Factures", options, "")
    end, id)
end

function openMain(id)
    local lab = getLab(id)
    if not lab then return end
    local labType = Config.laboratoire.type[lab.type]
    local hasMarket = lab.upgrades["market-study"] == true

    show("", "Laboratoire", {
        { title = "Production : " .. (labType and labType.label or lab.type), icon = "flask", arrow = true, onSelect = function() openTypes(id) end },
        { title = "Améliorations", icon = "screwdriver-wrench", arrow = true, onSelect = function() openUpgrades(id) end },
        { title = "Employés", icon = "users", arrow = true, onSelect = function() openEmployees(id) end },
        { title = "Delivery-Service", description = "Commander du matériel", icon = "truck", arrow = true, onSelect = function() openDelivery(id) end },
        { title = "Membres", icon = "id-card", arrow = true, onSelect = function() openMembers(id) end },
        {
            title = "Étude de marché",
            description = not hasMarket and "Amélioration requise" or nil,
            icon = "chart-line",
            arrow = hasMarket,
            disabled = not hasMarket,
            onSelect = function() openMarket(id) end,
        },
        { title = "Factures", icon = "file-invoice-dollar", arrow = true, onSelect = function() openBilling(id) end },
    })
end

function OpenLaboComputer(id)
    openMain(id)
end
