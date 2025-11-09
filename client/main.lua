ESX = exports["es_extended"]:getSharedObject()

local alldeliveries = {}
local randomdelivery = 1
local isTaken = 0
local isDelivered = 0
local CurrentAction = nil
local CurrentActionMsg = ''
local truck = 0
local deliveryblip
local finishingDelivery = false



local function DeleteVehicleSafe(ent)
  if ent ~= 0 and DoesEntityExist(ent) then
    local ped = PlayerPedId()
    if IsPedInVehicle(ped, ent, false) then
      TaskLeaveVehicle(ped, ent, 0)
      local waited = 0
      while IsPedInVehicle(ped, ent, false) and waited < 2000 do
        Wait(50)
        waited = waited + 50
      end
    end
    SetEntityAsMissionEntity(ent, true, true)
    local tries = 0
    while not NetworkHasControlOfEntity(ent) and tries < 20 do
      NetworkRequestControlOfEntity(ent)
      Wait(50)
      tries = tries + 1
    end
    SetVehicleEngineOn(ent, false, true, true)
    SetVehicleUndriveable(ent, true)
    DeleteVehicle(ent)
    if DoesEntityExist(ent) then
      DeleteEntity(ent)
    end
  end
end

--

function StartMission()
  lib.callback.await("sm_truckerjob:log") 

  alldeliveries = {}
  local deliveryids = 1
  for k,v in pairs(Config.Delivery) do
    table.insert(alldeliveries, {
        id = deliveryids,
        key = k,
        posx = v.Pos.x,
        posy = v.Pos.y,
        posz = v.Pos.z,
        payment = v.Payment,
    })
    deliveryids = deliveryids + 1  
  end
  randomdelivery = math.random(1,#alldeliveries)

  

  deliveryblip = AddBlipForCoord(alldeliveries[randomdelivery].posx, alldeliveries[randomdelivery].posy, alldeliveries[randomdelivery].posz)
  SetBlipSprite(deliveryblip, 304)
  SetBlipDisplay(deliveryblip, 4)
  SetBlipScale(deliveryblip, 1.0)
  SetBlipColour(deliveryblip, 5)
  SetBlipAsShortRange(deliveryblip, true)
  BeginTextCommandSetBlipName("STRING")
  AddTextComponentString("Delivery point")
  EndTextCommandSetBlipName(deliveryblip)
  
  SetBlipRoute(deliveryblip, true) 
  
  --For delivery blip
  isTaken = 1
  
  --For delivery blip
  isDelivered = 0
end

function SpawnTruck()
  local vehiclehash = GetHashKey(Config.Truck)
  RequestModel(vehiclehash)
  while not HasModelLoaded(vehiclehash) do
    RequestModel(vehiclehash)
    Citizen.Wait(0)
  end
  truck = CreateVehicle(vehiclehash, Config.VehicleSpawnPoint.Pos.x, Config.VehicleSpawnPoint.Pos.y, Config.VehicleSpawnPoint.Pos.z, 272.0, true, false)
  SetEntityAsMissionEntity(truck, true, true) 
  StartMission()
end

function FinishDelivery()
  if finishingDelivery then return end
  if isTaken ~= 1 then return end
  if (GetVehiclePedIsIn(PlayerPedId(), false) == truck) then
    finishingDelivery = true
    CurrentAction = nil

    if deliveryblip then
      RemoveBlip(deliveryblip)
      deliveryblip = nil
    end

    local key = alldeliveries[randomdelivery] and alldeliveries[randomdelivery].key
    local ok = lib.callback.await('sm_truckerjob:checkJob', false, key)
    if not ok then finishingDelivery = false return end
    --For delivery blip
    isTaken = 0

    --For delivery blip
    isDelivered = 1
    StartMission()
    finishingDelivery = false
  else
	  TriggerEvent('esx:showNotification', 'You must be in the truck!')
  end
end

function AbortDelivery()
    ClearAreaOfVehicles(144.124, -3204.016, 5.857, 259.326, false, false, false, false, false)
    if DoesEntityExist(truck) then
      DeleteVehicleSafe(truck)
      truck = 0
    end
    if deliveryblip then
      RemoveBlip(deliveryblip)
      deliveryblip = nil
    end

    --For delivery blip
    isTaken = 0

    --For delivery blip
    isDelivered = 1
	
    TriggerServerEvent('sm_truckerjob:clearActive')
end

function openJobMenu()
  lib.registerContext({
    id = 'trucker:open',
    title = "Select",
    onExit = function()
    end,
    options = {
        {
            title = "Start Job",
            icon = 'fa-solid fa-check',
            onSelect = function(args)              

              lib.progressCircle({
                duration = 2500,
                label = "Starting Job..",
                position = 'bottom',
                useWhileDead = false,
                canCancel = false,
                disable = {
                    car = true,
                },
                anim = {
                  dict = 'misscarsteal4@actor',
                  clip = 'actor_berating_loop'
                },
            })

            local playerPed = PlayerPedId()
            ClearPedBloodDamage(playerPed)
            ResetPedVisibleDamage(playerPed)
            ClearPedLastWeaponDamage(playerPed)

            end,
            event = 'sm_truckerjob:startJob'     
        },

  {
      title = "End Job",
      icon = 'fa-solid fa-x',
      onSelect = function(args)

        lib.progressCircle({
          duration = 2500,
          label = "Ending Job...",
          position = 'bottom',
          useWhileDead = false,
          canCancel = false,
          disable = {
              car = true,
          },
          anim = {
            dict = 'misscarsteal4@actor',
            clip = 'actor_berating_loop'
          },
      })

      end,
      event = 'sm_truckerjob:stopJob'     
  }
}
})
lib.showContext('trucker:open')
end

AddEventHandler('sm_truckerjob:startJob', function(zone)
  SpawnTruck()
end)

-- Key Controls (E)
Citizen.CreateThread(function()
  while true do
    Wait(0)
    if CurrentAction ~= nil then
      if CurrentActionMsg and CurrentActionMsg ~= '' then
        lib.showTextUI(CurrentActionMsg)
      end
      if IsControlJustReleased(0, 38) then -- E
        local action = CurrentAction
        CurrentAction = nil
        lib.hideTextUI()
        if action == 'delivered_menu' then
          FinishDelivery()
        elseif action == 'trucker_menu' then
          SpawnTruck()
        elseif action == 'abort_menu' then
          AbortDelivery()
        end
      end
    end
  end
end)

AddEventHandler('sm_truckerjob:stopJob', function(zone)
  AbortDelivery()
end)

AddEventHandler('esx_truckerjob:hasEnteredMarker', function(zone)
  if actualZone == 'delivered' then
    CurrentAction     = 'delivered_menu'
    CurrentActionMsg  = 'Press [E] for delivery'
  elseif actualZone == 'vehicle_spawner' and isTaken == 0 then
    CurrentAction     = 'trucker_menu'
    CurrentActionMsg  = 'Press [E] to start trucking'
  elseif actualZone == 'mission_abort' and isTaken == 1 then
    CurrentAction     = 'abort_menu'
    CurrentActionMsg  = 'Press [E] to abort job'
  end
end)

AddEventHandler('esx_truckerjob:hasExitedMarker', function(zone)
	CurrentAction = nil
	lib.hideTextUI()
end)

-- Enter / Exit marker events
Citizen.CreateThread(function()
  while true do
    Wait(0)
    local coords      = GetEntityCoords(PlayerPedId())
    local inMarker    = false
    local zone        = nil

    -- Delivery area
    if isTaken == 1 and alldeliveries[randomdelivery] then
      if (GetDistanceBetweenCoords(coords, alldeliveries[randomdelivery].posx, alldeliveries[randomdelivery].posy, alldeliveries[randomdelivery].posz, true) < 3.0) then
        inMarker = true
        zone = 'delivered'
        LastZone = zone
        actualZone = 'delivered'
      end
    end

    -- Vehicle spawner
    local sp = Config.Zones.VehicleSpawner.Pos
    if (GetDistanceBetweenCoords(coords, sp.x, sp.y, sp.z, true) < 2.0) then
      inMarker = true
      zone = 'vehicle_spawner'
      LastZone = zone
      actualZone = 'vehicle_spawner'
    end

    -- Abort zone
    local ab = Config.Zones.MissionAbort.Pos
    if (GetDistanceBetweenCoords(coords, ab.x, ab.y, ab.z, true) < 2.0) then
      inMarker = true
      zone = 'mission_abort'
      LastZone = zone
      actualZone = 'mission_abort'
    end

    if inMarker and not HasAlreadyEnteredMarker then
      HasAlreadyEnteredMarker = true
      TriggerEvent('esx_truckerjob:hasEnteredMarker', zone)
    end
    if not inMarker and HasAlreadyEnteredMarker then
      HasAlreadyEnteredMarker = false
      TriggerEvent('esx_truckerjob:hasExitedMarker', LastZone)
      lib.hideTextUI()
    end
  end
end)

-- Key Controls
Citizen.CreateThread(function()
  while true do
    Citizen.Wait(0)
    if CurrentAction ~= nil then
      SetTextComponentFormat('STRING')
      lib.showTextUI(CurrentActionMsg)
      --AddTextComponentString(CurrentActionMsg)
      DisplayHelpTextFromStringLabel(0, 0, 1, -1)
      if IsControlJustReleased(0, 38) then
        if CurrentAction == 'trucker_menu' then
          SpawnTruck()
        elseif CurrentAction == 'delivered_menu' then
          FinishDelivery()
		    elseif CurrentAction == 'abort_menu' then
		      AbortDelivery()
        end
        CurrentAction = nil
      end
    end
  end
end)


-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
  if GetCurrentResourceName() ~= resourceName then return end
  if deliveryblip then
    RemoveBlip(deliveryblip)
    deliveryblip = nil
  end
  if DoesEntityExist(truck) then
    DeleteVehicleSafe(truck)
    truck = 0
  end
  lib.hideTextUI()
end)

-- Display markers
Citizen.CreateThread(function()
  while true do
    Wait(0)
    local coords = GetEntityCoords(PlayerPedId())
    for k,v in pairs(Config.Zones) do
      if (v.Type ~= -1 and GetDistanceBetweenCoords(coords, v.Pos.x, v.Pos.y, v.Pos.z, true) < Config.DrawDistance) then
        DrawMarker(v.Type, v.Pos.x, v.Pos.y, v.Pos.z, 0.0, 0.0, 0.0, 0, 0.0, 0.0, v.Size.x, v.Size.y, v.Size.z, v.Color.r, v.Color.g, v.Color.b, 100, false, true, 2, false, false, false, false)
      end
    end
  end
end)


Citizen.CreateThread(function()
  while true do
    Wait(0)
    if CurrentAction ~= nil then
      if CurrentActionMsg and CurrentActionMsg ~= '' then
        lib.showTextUI(CurrentActionMsg)
      end
      if IsControlJustReleased(0, 38) then -- E
        local action = CurrentAction
        CurrentAction = nil
        lib.hideTextUI()
        if action == 'delivered_menu' then
          FinishDelivery()
        elseif action == 'trucker_menu' then
          SpawnTruck()
        elseif action == 'abort_menu' then
          AbortDelivery()
        end
      end
    end
  end
end)
Citizen.CreateThread(function()
  while true do
    Wait(0)
    if isTaken == 1 and isDelivered == 0 and alldeliveries[randomdelivery] then
      local coords = GetEntityCoords(PlayerPedId())
      local v = alldeliveries[randomdelivery]
      if (GetDistanceBetweenCoords(coords, v.posx, v.posy, v.posz, true) < Config.DrawDistance) then
        DrawMarker(1, v.posx, v.posy, v.posz, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 5.0, 5.0, 1.0, 204, 204, 0, 100, false, false, 2, false, false, false, false)
        local dist = GetDistanceBetweenCoords(coords, v.posx, v.posy, v.posz, true)
        if dist < 3.0 then
          if CurrentAction ~= 'delivered_menu' then
            CurrentAction = 'delivered_menu'
            CurrentActionMsg = 'Press [E] for delivery'
          end
        elseif CurrentAction == 'delivered_menu' then
          CurrentAction = nil
          lib.hideTextUI()
        end
      end
    end
  end
end)

-- Create Blips for Truck Spawner
Citizen.CreateThread(function()
    info = Config.Zones.VehicleSpawner
    info.blip = AddBlipForCoord(info.Pos.x, info.Pos.y, info.Pos.z)
    SetBlipSprite(info.blip, info.Id)
    SetBlipDisplay(info.blip, 4)
    SetBlipScale(info.blip, 0.7)
    SetBlipColour(info.blip, info.Colour)
    SetBlipAsShortRange(info.blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(info.Title)
    EndTextCommandSetBlipName(info.blip)
end)


function SpawnPed(model, coords, options)
  lib.requestModel(model, 2000)
  local ped = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
  SetEntityInvincible(ped, true)
  FreezeEntityPosition(ped, true)
  SetBlockingOfNonTemporaryEvents(ped, true)
  if options ~= nil then
      exports.ox_target:addLocalEntity(ped, options)
  end
  return ped
end

SpawnPed(`ig_siemonyetarian`, vector4(153.2537689209,-3210.51953125, 5.9191570281982,88.047698974609), {
  {
      icon = 'fa-solid fa-bars',
      label = "Open Job Menu",
      name = 'truckerjob',
      onSelect = function()
        openJobMenu()
      end
  }
})






