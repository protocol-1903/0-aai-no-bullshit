-- make our edits
require "loaders-updates"

-- delete existing data, it must be recreated from scratch
for _, thing in pairs{
  "aai-loader",
  "aai-fast-loader",
  "aai-express-loader",
  "aai-turbo-loader",
  "aai-kr-advanced-loader",
  "aai-kr-superior-loader",
  "aai-se-space-loader",
  "aai-se-deep-space-black",
  "aai-se-deep-space-blue",
  "aai-se-deep-space-cyan",
  "aai-se-deep-space-green",
  "aai-se-deep-space-magenta",
  "aai-se-deep-space-red",
  "aai-se-deep-space-white",
  "aai-se-deep-space-yellow"
} do for _, prototype in pairs{
  "loader-1x1",
  "item",
  "recipe",
  "technology"
} do
  data.raw[prototype][thing] = nil
end end

-- these files are ran after aai's variations, so they're just required modifications to the original files
if mods["IndustrialRevolution3"] or mods["IndustrialRevolution"] then
  require("__aai-loaders__/prototypes/loader-sets/industrial-revolution")
elseif mods["aai-industry"] then
  require("__aai-loaders__/prototypes/loader-sets/aai-industry")
  if mods["space-age"] then
    require("__aai-loaders__/prototypes/loader-sets/space-age")
  end
else -- Vanilla
  require("__aai-loaders__/prototypes/loader-sets/base")
  if mods["space-age"] then
    require("__aai-loaders__/prototypes/loader-sets/space-age")
  end
end
