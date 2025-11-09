ESX = exports["es_extended"]:getSharedObject()

local MIN_PAY = 1
local MAX_PAY = 7500

lib.callback.register('sm_truckerjob:checkJob', function(deliveryKey)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    local pay = 0
    if type(deliveryKey) == 'string' and Config and Config.Delivery then
        local cfg = Config.Delivery[deliveryKey]
        if cfg and type(cfg.Payment) == 'number' and cfg.Payment > 0 then
            pay = cfg.Payment
        end
    end

    if pay <= 0 then
        pay = math.random(MIN_PAY, MAX_PAY)
    end
    if pay < MIN_PAY then pay = MIN_PAY end
    if pay > MAX_PAY then pay = MAX_PAY end

    local identifier = xPlayer and xPlayer.getIdentifier(-1) or 'unknown'
    local playerName = GetPlayerName(src) or 'unknown'

    local embed = {
        {
            color = 7829367,
            title = "SinceRP.cz - TruckerJob",
            description = ("Player: %s\nIdentification: %s\nAmount: %s"):format(playerName, identifier, pay),
            footer = {
                text = os.date('%H:%M - %d. %m. %Y', os.time()),
                icon_url = "",
            },
        }
    }

    PerformHttpRequest('SET_YOUR_WEBHOOK_HERE', function(err, text, headers) end, 'POST', json.encode({ username = 'SinceRP.cz', embeds = embed }), { ['Content-Type'] = 'application/json' })

    exports.ox_inventory:AddItem(src, "money", pay)
    return true
end)

lib.callback.register('sm_truckerjob:log', function()
    local playerName = GetPlayerName(source) or 'unknown'
    local embed = {
        {
            color = 7829367,
            title = "SinceRP.cz - TruckerJob",
            description = ("Player: %s Start Job"):format(playerName),
            footer = {
                text = os.date('%H:%M - %d. %m. %Y', os.time()),
                icon_url = "",
            },
        }
    }

    PerformHttpRequest('SET_YOUR_WEBHOOK_HERE', function(err, text, headers) end, 'POST', json.encode({ username = 'SinceRP.cz', embeds = embed }), { ['Content-Type'] = 'application/json' })
end)

