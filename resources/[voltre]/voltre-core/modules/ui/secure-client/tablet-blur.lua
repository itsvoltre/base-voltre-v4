local blurOwners = {}
local isBlurred = false

local function hasBlurOwner()
    return next(blurOwners) ~= nil
end

local function applyBlur()
    local wanted = hasBlurOwner()
    if wanted == isBlurred then return end
    isBlurred = wanted
    if wanted then
        TriggerScreenblurFadeIn(250)
    else
        TriggerScreenblurFadeOut(250)
    end
end

RegisterNUICallback('vt:tabletBlur', function(data, cb)
    local id = tostring(data and data.id or 'tablet')
    if data and data.active then
        blurOwners[id] = true
    else
        blurOwners[id] = nil
    end
    applyBlur()
    cb('ok')
end)

CreateThread(function()
    local unfocusedChecks = 0
    while true do
        if isBlurred then
            if IsNuiFocused() then
                unfocusedChecks = 0
            else
                unfocusedChecks = unfocusedChecks + 1
                if unfocusedChecks >= 3 then
                    unfocusedChecks = 0
                    blurOwners = {}
                    applyBlur()
                end
            end
            Wait(500)
        else
            unfocusedChecks = 0
            Wait(1000)
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() or not isBlurred then return end
    TriggerScreenblurFadeOut(0)
end)
