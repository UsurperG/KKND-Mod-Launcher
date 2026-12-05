# KKND Mod Launcher

English launcher and unit editor for KKND Xtreme. Version 0.9.7.

Place the Portable ZIP contents beside `KKND.exe`. Put each mod in its own
folder under `Mods`. Mods apply from top to bottom.

This version adds map AI behavior and priority settings. Existing original
unit names and translations remain linked to the game's original data.

See [BUILDING.md](BUILDING.md) for public inputs, exact hashes, build commands
and native rebuild limits. The managed build reuses ten native modules from
the matching public release. Four native services can also be rebuilt from
the sources in this repository; the remaining six are preserved.

The Portable ZIP contains the launcher, empty `Mods`, font license and
checksums. It does not include the SDK or original game files. Menu artwork
is read from the installed game, with replacement artwork as a fallback.
