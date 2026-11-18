local item_sounds = require("__base__.prototypes.item_sounds")

local sprite_shift = {0, -0.15}
local shadow_shift = {0.4, 0.15}
local graphics_path = "__aai-loaders__/graphics/"
local dark_suffix = "_dark"

local heating_energy = data.raw["assembling-machine"]["assembling-machine-1"] and data.raw["assembling-machine"]["assembling-machine-1"].heating_energy or nil

local pipecovers = pipecoverspictures()
pipecovers.north = util.empty_sprite()

local function get_fluid(input)
  return input.fluid or "lubricant"
end

local function get_consumption(input)
  return math.ceil(math.max(0.1, input.fluid_per_minute or 1) * 100) / 100
end

local function make_number(energy)
  if not energy then return 1000 end
  local mult = energy:sub(tonumber(energy:sub(1,-2)) and -1 or -2, tonumber(energy:sub(1,-2)) and -1 or -2)
  return (tonumber(energy:sub(1,-2)) or tonumber(energy:sub(1,-3))) / (energy:sub(-1) == "W" and 60 or 1) * 10^(
    mult == "k" and 3 or mult == "M" and 6 or
    mult == "G" and 9 or mult == "T" and 12 or
    mult == "P" and 15 or mult == "E" and 18 or
    mult == "Z" and 21 or mult == "Y" and 24 or
    mult == "R" and 27 or mult == "Q" and 30 or 1
  )
end


local function make_loader_entity(input)
  local suffix = input.dark and dark_suffix or ""
  local structure = input.structure or "loader"
  local localised_description = {"entity-description.aai-loader-lubricated-shared", tostring(get_consumption(input)), tostring(get_fluid(input))}
  local fluid = data.raw.fluid[get_fluid(input)]
  local consumption = get_consumption(input)
  -- local fluid_per_item = consumption / 60 / (input.speed or input.transport_belt.speed)
  -- local heat_capacity = make_number(fluid.heat_capacity)
  -- local fuel_value = make_number(fluid.fuel_value)
  -- local energy_per_item = (fuel_value > 0 and fuel_value or heat_capacity * (fluid.default_temperature or 15)) * fluid_per_item

  data:extend{{
    name = input.name,
    type = "loader-1x1",
    icons = {
      {
        icon = graphics_path .. "icons/" .. (input.icon or "loader") .. suffix .. ".png",
        icon_size = 64
      },
      {
        icon = graphics_path .. "icons/" .. (input.icon or "loader") .. "_mask" .. suffix .. ".png",
        icon_size = 64,
        tint = input.color
      }
    },
    localised_name = input.localised_name,
    localised_description = localised_description,
    icon_size = 64,
    flags = {"placeable-neutral", "player-creation"},
    minable = {
      mining_time = 0.25, -- too fast?
      result = input.name
    },
    max_health = 300,
    filter_count = 5,
    corpse = "small-remnants",
    dying_explosion = input.transport_belt.dying_explosion,
    resistances = {
      {
        type = "fire",
        percent = 90
      }
    },
    collision_box = { {-0.4, -0.45}	, {0.4, 0.45} },
    selection_box = { {-0.5, -0.5}	, {0.5, 0.5} 	},
    drawing_box = { {-0.4, -0.4}	, {0.4, 0.4} 	},
    animation_speed_coefficient = 32,
    container_distance = 0.75,
    belt_length = 0.5,
    structure_render_layer = "object",
    belt_animation_set = input.transport_belt.belt_animation_set,
    fast_replaceable_group = input.fast_replaceable_group or "transport-belt",
    next_upgrade = input.next_upgrade or input.upgrade,
    speed = input.speed or input.transport_belt.speed,
    se_allow_in_space = input.se_allow_in_space,
    integration_patch_render_layer = "decals",
    integration_patch = {
      north = util.empty_sprite(),
      east = util.empty_sprite(),
      south = util.empty_sprite(),
      west = util.empty_sprite(),
    },
    heating_energy = heating_energy,
    energy_per_item = "0J", -- todo use tostring(energy_per_item) .. "J"
    energy_source = {
      type = "fluid",
      fluid_box = {
        volume = 100 + consumption,
        pipe_covers = table.deepcopy(pipecovers),
        pipe_connections = {
          {position={0, 0}, direction=defines.direction.east},
          {position={0, 0}, direction=defines.direction.west}
        },
        filter = fluid.name
      },
      scale_fluid_usage = true
    },
    circuit_connector =  circuit_connector_definitions.create_vector(
      universal_connector_template,
      {
        { variation = 4, main_offset = util.by_pixel(3, 2), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
        { variation = 2, main_offset = util.by_pixel(-11, -5), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
        { variation = 0, main_offset = util.by_pixel(-3, -23), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
        { variation = 6, main_offset = util.by_pixel(10, -17), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },

        { variation = 0, main_offset = util.by_pixel(-3, -23), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
        { variation = 6, main_offset = util.by_pixel(10, -17), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
        { variation = 4, main_offset = util.by_pixel(3, 2), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
        { variation = 2, main_offset = util.by_pixel(-11, -5), shadow_offset = util.by_pixel(7.5, 7.5), show_shadow = false },
      }
    ),
    circuit_wire_max_distance = transport_belt_circuit_wire_max_distance,
    structure = {
      direction_in = {
        sheets = {
           {
            filename = graphics_path .. "entity/loader/" .. structure .. "_shadows.png",
            priority = "extra-high",
            shift = shadow_shift,
            width = 138,
            height = 79,
            scale = 0.5,
            draw_as_shadow = true
          },
          {
            filename = graphics_path .. "entity/loader/" .. structure .. suffix .. ".png",
            priority = "extra-high",
            shift = sprite_shift,
            width = 99,
            height = 117,
            scale = 0.5
          },
          {
            filename = graphics_path .. "entity/loader/" .. structure .. "_tint" .. suffix .. ".png",
            priority = "extra-high",
            shift = sprite_shift,
            width = 99,
            height = 117,
            scale = 0.5,
            tint = input.color
          },
        }
      },
      direction_out = {
        sheets = {
          {
            filename = graphics_path .. "entity/loader/" .. structure .. "_shadows.png",
            priority = "extra-high",
            shift = shadow_shift,
            width = 138,
            height = 79,
            y = 79,
            scale = 0.5,
            draw_as_shadow = true,
          },
          {
            filename = graphics_path .. "entity/loader/" .. structure .. suffix .. ".png",
            priority = "extra-high",
            shift = sprite_shift,
            width = 99,
            height = 117,
            y = 117,
            scale = 0.5
          },
          {
            filename = graphics_path .. "entity/loader/" .. structure .. "_tint" .. suffix .. ".png",
            priority = "extra-high",
            shift = sprite_shift,
            width = 99,
            height = 117,
            y = 117,
            scale = 0.5,
            tint = input.color
          }
        }
      },
      frozen_patch_in = {
        sheet = {
          filename = graphics_path .. "entity/loader/frozen/" .. structure .. ".png",
          priority = "extra-high",
          shift = sprite_shift,
          width = 99,
          height = 117,
          scale = 0.5
        }
      },
      frozen_patch_out = {
        sheet = {
          filename = graphics_path .. "entity/loader/frozen/" .. structure .. ".png",
          priority = "extra-high",
          shift = sprite_shift,
          width = 99,
          height = 117,
          y = 117,
          scale = 0.5
        }
      },
    }
  }}

  return data.raw['loader-1x1'][input.name]
end

local function make_loader_recipe(input)
  if not input.recipe then return end

  local recipe_template = table.deepcopy(input.recipe)

  data:extend{{
    name = recipe_template.name or input.name,
    type = "recipe",
    category = recipe_template.crafting_category,
    order = input.order or string.format("d[loader]-a%02d[%s]", input.count, input.name),
    localised_name = input.localised_name,
    ingredients = recipe_template.ingredients or {},
    enabled = false,
    energy_required = recipe_template.energy_required,
    results = {{type = "item", name = input.name, amount = 1}}
  }}

  return data.raw.recipe[recipe_template.name or input.name]
end

local function make_loader_tech(input)
  local suffix = input.dark and dark_suffix or ""
  local name = input.technology and input.technology.name or input.name

  if not data.raw.technology[name] and input.technology then
    local localised_description = {"technology-description.aai-loader-lubricated-shared", tostring(get_consumption(input)), tostring(get_fluid(input))}

    local tech = {
      name = name,
      type = "technology",
      icons = {
        {
          icon = graphics_path .. "technology/loader-tech-icon" .. suffix .. ".png" ,
          icon_size = 256
        },
        {
          icon = graphics_path .. "technology/loader-tech-icon_mask" .. suffix .. ".png",
          icon_size = 256, tint = input.color}
      },
      order = input.order or string.format("d[loader]-a%02d[%s]", input.count, input.name),
      localised_name = input.localised_name,
      localised_description = localised_description
    }

    tech.unit = input.technology.unit
    tech.upgrade = false
    tech.prerequisites = input.technology.prerequisites or {}

    if input.fluid_technology_prerequisites then
      for _, prereq in pairs(input.fluid_technology_prerequisites) do
        tech.prerequisites = tech.prerequisites or { }
        table.insert(tech.prerequisites, prereq)
      end
    end

    data:extend{tech}

    return data.raw.technology[name]
  else
    return data.raw.technology[name]
  end
end

local function make_loader_item(input)
  local suffix = input.dark and dark_suffix or ""
  local localised_description = {"entity-description.aai-loader-lubricated-shared", tostring(get_consumption(input)), tostring(get_fluid(input))}

  data:extend{{
    name = input.name,
    type = "item",
    icons = {
      {
        icon = graphics_path .. "icons/" .. (input.icon or "loader") .. suffix .. ".png",
        icon_size = 64
      },
      {
        icon = graphics_path .. "icons/" .. (input.icon or "loader") .. "_mask" .. suffix .. ".png",
        icon_size = 64,
        tint = input.color
      }
    },
    localised_name = input.localised_name,
    localised_description = localised_description,
    stack_size = 50,
    default_import_location = input.default_import_location,
    subgroup = input.subgroup or "loader",
    order = input.order or string.format("d[loader]-a%02d[%s]", input.count, input.name),
    place_result = input.name,
    pick_sound = item_sounds.mechanical_inventory_pickup,
    drop_sound = item_sounds.mechanical_inventory_move,
    inventory_move_sound = item_sounds.mechanical_inventory_move,
    color_hint = data.raw.item[input.transport_belt.name].color_hint,
  }}

  return data.raw.item[input.name]
end

AAILoaders = setmetatable({loader_count = 0}, {
  __newindex = function(self)
    rawset(self, "make_tier", function(input)
      if not input.name then
        error("Simple AAI Loader Error: name field is required.")
        return
      end

      log("Beginning to create Simple AAI Loader: " .. input.name)

      if input.name == "" then
        -- Basic loader will get this name
        input.name = "aai-loader"
      else
        input.name = "aai-" .. input.name .. "-loader"
      end

      if not input.transport_belt then
        error("Error: no transport belt name provided; `transport_belt` field is required.")
        return
      elseif not data.raw['transport-belt'][input.transport_belt] then
        error("Error: bad transport belt name provided; `transport_belt` field is required.")
        return
      end
      input.transport_belt = data.raw['transport-belt'][input.transport_belt]

      if not input.recipe then
        error("Error: `recipe` field is required.")
        return
      end

      if not input.speed then
        log("No speed input provided: using value from transport belt.")
      end

      if not input.color then
        log("No color input provided: using default color.")
        input.color = { r = 1.0, g = 1.0, b = 1.0 }
      end

      if not input.technology then
        if not data.raw.technology[input.name] then
          log("No technology input provided: loaders won't be avaivable to unlock.")
        else
          log(string.format("No `technology` field provided: loaders will be added to existing tecnology: %s.", input.name))
        end
      end

      if input.localise then
        input.localised_name = {
          "aai-loader.loader-name",
          input.transport_belt.localised_name or {"entity-name." .. input.transport_belt.name}
        }
      end
      --refine the escape clauses some more? add validation to the input beyond it's existance?

      AAILoaders.loader_count = AAILoaders.loader_count + 1
      input.count = AAILoaders.loader_count

      local entity = make_loader_entity(input)
      local item = make_loader_item(input)
      local recipe = make_loader_recipe(input)
      local tech = make_loader_tech(input)

      if tech and recipe then
        tech.effects = tech.effects or {}
        table.insert(tech.effects, {type="unlock-recipe", recipe=recipe.name})
      end

      return {loader=entity, item=item, recipe=recipe, technology=tech}
    end)
    setmetatable(AAILoaders, nil)
  end
})
