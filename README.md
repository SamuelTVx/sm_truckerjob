# sm_truckerjob

Simple ESX trucker job using ox_lib UI, ox_target for interaction, and payouts via ox_inventory. The script spawns a truck, picks a random delivery from `Config.Delivery`, creates a blip + route, and pays out upon delivery. Start/finish logs are posted to a Discord webhook.

## Features
- Random destination picked from `Config.Delivery`
- Blip + route guidance to the delivery point
- Custom truck model (`Config.Truck`, default `benson`)
- Payout via ox_inventory (item `money`) based on `Payment` in config (fallback random 1–7500)
- Discord webhook logs (start + payout)
- ox_target ped to open an ox_lib context menu + textUI/progress usage

## Dependencies
- es_extended (ESX Legacy)
- ox_lib
- ox_target
- ox_inventory (uses `money` item)


## Usage
- Interact with the ped (ox_target) to open the ox_lib menu and start/stop the job.
- Markers:
  - Depot: [E] start
  - Delivery: [E] confirm
  - Abort zone: [E] stop

## Events
- Client: `sm_truckerjob:startJob` — start job (spawns truck, sets target)
- Client: `sm_truckerjob:stopJob` — abort job (cleans up)

## Notes
- Requires `money` item in ox_inventory (or adjust payout to your economy).
- Texts are inline in code; adjust to your language/locale.
