# KKND Mod Launcher

English launcher and unit editor for KKND Xtreme. Version 0.9.2.

## Build

Requires Windows, Python 3.9+, Windows PowerShell 5.1, the .NET Framework
C# compiler, and the English 0.9.2 launcher as a local runtime reference.

```powershell
py -3 -B tools/build_public_en.py --reference-launcher "C:\path\to\KKND Mod Launcher.exe"
```

Output: `build/english/KKND Mod Launcher.exe`.

This Release build compiles the C# sources and copies ten native runtime
bundles from the reference EXE without executing it. Native sources are
included, but this build does not recompile them.

Required reference SHA-256:

```text
21d9259f25e1c2a5e46cc63e9b3df34671f0930e6fb5cb48f97b33098b728c45
```

## Run

Place the launcher beside `KKND.exe` in a supported game installation.
Put each mod in its own folder under `Mods`, then select and launch.
Mods apply from top to bottom.

Game files and external tools are not included. The launcher reads menu
artwork from the game beside it, with replacement artwork as a fallback.
The embedded font license is in
`assets/options-ko-font-license.txt`.
