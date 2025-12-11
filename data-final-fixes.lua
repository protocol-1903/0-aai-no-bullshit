-- update pymod loader recipes from scratch, since it should be 2x instead of the aai calculated 16x
if mods["pypostprocessing"] then
  for _, trifecta in pairs {
    {loader = "aai-loader", inserter = "inserter", belt = "transport-belt"},
    {loader = "aai-fast-loader", inserter = "fast-inserter", belt = "fast-transport-belt"},
    {loader = "aai-express-loader", inserter = "bulk-inserter", belt = "express-transport-belt"}
  } do
    data.raw.recipe[trifecta.loader].ingredients = table.deepcopy(data.raw.recipe[trifecta.inserter].ingredients)
    for _, ingredient in pairs(data.raw.recipe[trifecta.loader].ingredients) do
      ingredient.amount = ingredient.amount * 2
    end
    table.insert(data.raw.recipe[trifecta.loader].ingredients, 1, {type = "item", name = trifecta.belt, amount = 1})
  end
end
