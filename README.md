# KKND Mod Launcher

English launcher and unit editor for KKND Xtreme. Version 0.9.5.

Registered buildings can declare multiplayer support. Original unit names
and translations remain linked to the game's original data.

## Build

Requires Windows, Python 3.9+, Windows PowerShell 5.1, the .NET Framework
C# compiler, and the English 0.9.5 launcher as a local runtime reference.

```powershell
py -3 -B tools/build_public_en.py --reference-launcher "C:\path\to\KKND Mod Launcher.exe"
```

Output: `build/english/KKND Mod Launcher.exe`.

This Release build compiles the C# sources and copies ten native runtime
bundles from the reference EXE without executing it. Native sources are
included, but this build does not recompile them.

The public portable EXE is accepted as the reference:

```text
a7349d7e20bb79727763182cb568feab8631021dab2233d3a9d9e496ab2d1061
```

The full English 0.9.5 release is also accepted; its SHA-256 is listed in
`tools/build_public_en.py`.

## Run

Place the launcher beside `KKND.exe` in a supported game installation.
Put each mod in its own folder under `Mods`, then select and launch.
Mods apply from top to bottom.

The portable download does not include the SDK.

Game files and external tools are not included. The launcher reads menu
artwork from the game beside it, with replacement artwork as a fallback.
The embedded font license is in
`assets/options-ko-font-license.txt`.
