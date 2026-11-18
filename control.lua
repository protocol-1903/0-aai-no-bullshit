---@namespace AAISimple

---Removes the first instance of an item in a given array.
---@param array any[] Array to remove item from
---@param item any Item to remove
local function remove_from_array(array, item)
  for i, _item in pairs(array) do
    if item == _item then
      table.remove(array, i)
      return
    end
  end
end

event_filters = {{filter="type", type="loader-1x1"}}

---@type table<string, LoaderConfig>
local configurations = {}

---@class LoaderConfig
---@field rate integer fluid consumption per minute
---@field interval integer

for name, prototype in pairs(prototypes.get_entity_filtered({{filter = "type", type = "loader-1x1"}})) do
  ---@cast prototype LuaEntityPrototype
  if name:sub(1,4) == "aai-" then
    local rate = prototype.fluidbox_prototypes[1].volume - 100
    local interval = rate < 1 and math.floor(3600 / rate) or 3600
  
    configurations[name] = {
      rate = math.max(1, rate) --[[@as int]],
      interval = interval
    }
  end
end

---@class storage
---@field loaders table<uint, LoaderType>
---@field dry_loaders LoaderType[]
---@field wet_loaders table<uint, LoaderType>
storage = storage --[[@as storage]]

---@class LoaderType
---@field loader LuaEntity Loader entity
---@field unit_number uint Loader unit number
---@field wet boolean Whether loader is wet (active) or dry (inactive)
---@field alert LuaRenderObject? the alert icon
---@field next_wet_check uint? Tick when the loader will be checked again (when wet)

script.on_init(function()
  storage.loaders = {}
  storage.dry_loaders = {}
  storage.wet_loaders = {}
end)

---Draws a fluid alert sprite for a given `LoaderType`. Loader entity _must_ be valid.
---@param metadata LoaderType Loader data
local function draw_alert(metadata)
  metadata.alert = rendering.draw_sprite{
    surface = metadata.loader.surface,
    target = metadata.loader,
    forces = {metadata.loader.force},
    sprite = "fluid-icon-red",
    x_scale = 0.33,
    y_scale = 0.33,
  }
end

---Checks a given loader to see if it should be wet or dry.
---@param metadata LoaderType Loader data
local function check(metadata)
  -- Exit if loader entity is no longer valid
  if not metadata.loader.valid then
    storage.loaders[metadata.unit_number] = nil
    return
  end

  local wet = false
  local fluid = metadata.loader.get_fluid(1)

  local configuration = configurations[metadata.loader.name]

  if fluid and fluid.amount > configuration.rate then
    metadata.loader.remove_fluid({name = fluid.name, amount = configuration.rate})
    metadata.loader.force.get_fluid_production_statistics(metadata.loader.surface).on_flow(
      fluid.name,
      -configuration.rate  --[[@as float]]
    )
    wet = true
  end

  metadata.next_wet_check = nil
  if wet then
    metadata.loader.active = true
    if not metadata.wet then
      -- If loader was previously dry, destroy the alert and remove it from dry loaders table
      if metadata.alert and metadata.alert.valid then metadata.alert.destroy() end
      metadata.alert = nil
      remove_from_array(storage.dry_loaders, metadata)
    end

    -- Schedule next check for this wet loader
    local next_check = (game.tick) + configuration.interval
    storage.wet_loaders[next_check] = storage.wet_loaders[next_check] or {}
    storage.wet_loaders[next_check][metadata.loader.unit_number] = metadata
    metadata.next_wet_check = next_check
  else
    metadata.loader.active = false
    if metadata.wet then
      draw_alert(metadata)
      storage.dry_loaders[#storage.dry_loaders+1] = storage.loaders[metadata.unit_number]
    end
  end

  -- Update internal `LoaderType` status
  metadata.wet = wet
end

---@param event EventData.on_built_entity|EventData.on_robot_built_entity|EventData.script_raised_built|EventData.script_raised_revive|EventData.on_space_platform_built_entity|EventData.on_entity_cloned
local function on_built(event)
  local entity = event.entity or event.destination
  if entity.name:sub(1,4) ~= "aai-" then return end

  entity.active = false

  local unit_number = entity.unit_number --[[@as uint]]

  local loader = {
    unit_number = unit_number,
    surface_index = entity.surface.index,
    loader = entity,
    wet = false
  }

  draw_alert(loader)

  storage.loaders[unit_number] = loader
  storage.dry_loaders[#storage.dry_loaders+1] = loader
end

script.on_event(defines.events.on_built_entity, on_built, event_filters)
script.on_event(defines.events.on_robot_built_entity, on_built, event_filters)
script.on_event(defines.events.script_raised_built, on_built, event_filters)
script.on_event(defines.events.script_raised_revive, on_built, event_filters)
script.on_event(defines.events.on_space_platform_built_entity, on_built, event_filters)
script.on_event(defines.events.on_entity_cloned, on_built, event_filters)

---@param event EventData.on_player_mined_entity|EventData.on_robot_mined_entity|EventData.script_raised_destroy|EventData.on_entity_died|EventData.on_space_platform_mined_entity
local function on_destroyed(event)
  -- Exit if _not_ an AAI loader
  if event.entity.name:sub(1,4) ~= "aai-" then return end

  storage.loaders[event.entity.unit_number] = nil
end

script.on_event(defines.events.on_player_mined_entity, on_destroyed, event_filters)
script.on_event(defines.events.on_robot_mined_entity, on_destroyed, event_filters)
script.on_event(defines.events.script_raised_destroy, on_destroyed, event_filters)
script.on_event(defines.events.on_entity_died, on_destroyed, event_filters)
script.on_event(defines.events.on_space_platform_mined_entity, on_destroyed, event_filters)  

script.on_event(defines.events.on_tick, function()
  -- Iterate over wet loaders scheduled to be checked in this tick
  for _, loader in pairs(storage.wet_loaders[game.tick] or {}) do
    check(loader)
  end
  storage.wet_loaders[game.tick] = nil

  -- Iterate over a maximum of 10 dry loaders to see if they can be activated
  for _ = 1, 10 do
    local loader = storage.dry_loaders[storage.dry_loaders_next or 1]
    if loader then check(loader) end

    storage.dry_loaders_next = (storage.dry_loaders_next or 1) + 1
    if storage.dry_loaders_next > #storage.dry_loaders then
      storage.dry_loaders_next = 1
      break
    end
  end
end)
