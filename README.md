[![ko-fi](https://img.shields.io/badge/Ko--fi-Donate%20-hotpink?logo=kofi&logoColor=white&style=for-the-badge)](https://ko-fi.com/protocol1903)  [![](https://img.shields.io/badge/dynamic/json?color=orange&label=Factorio&query=downloads_count&suffix=%20downloads&url=https%3A%2F%2Fmods.factorio.com%2Fapi%2Fmods%2F0-aai-no-bullshit&style=for-the-badge)](https://mods.factorio.com/mod/0-aai-no-bullshit) [![](https://img.shields.io/badge/Discord-Community-blue?style=for-the-badge)](https://discord.gg/K3fXMGVc4z) [![](https://img.shields.io/badge/Github-Source-green?style=for-the-badge)](https://github.com/protocol-1903/0-aai-no-bullshit) [![](https://img.shields.io/badge/Github-Bugreports-red?style=for-the-badge)](https://github.com/protocol-1903/bugreports)

Turns off the scripting used in AAI Loader's lubricated mode to improve performance and make (some) mods work better with it. Includes a slow poll option to make alerts for loaders missing lubricant. Not garunteed to be fully compatible, but attempts have been made to make it work from the ground up.

Mod authors: if your mod uses temp-based fluids as lubricant (i.e. steam) by default this mod will use the fluid `max_temperature` when calculating consumption. You can specify a `max_temperature` value when creating the loader and the energy source will use that as the maximum valid temperature, anything above that temp will reduce fluid usage.

For licensing concerns:
This mod was not made with the intention to replace AAI Loaders. It does not contain any of the graphics used in the original mod. The only code borrowed from the original is the code that creates lubricant recipes if they don't already exist that was in data-updates.lua of AAI Loaders. This is required for the mod to function seamlessly because the mentioned code is not ran due to mod settings being different. This mod does not function without AAI Loaders enabled.
If you have any other concerns regarding the license, please contact me.

My mods are made 100% by humans, with no computer generated code or graphics.
If you have a mod idea, let me know and I can look into it.
