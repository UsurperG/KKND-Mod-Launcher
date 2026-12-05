# Building the English launcher

Version 0.9.7. Run commands from this repository in PowerShell on Windows x64.
Use Python 3.11 or later for the initial commands. The managed build also
requires Windows PowerShell 5 and the .NET Framework C# compiler at
`%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe`.
Builds use Release optimization and do not start the launcher or game.

## Public reference

Both build paths still need the reference launcher for reviewed game bindings
and the modules listed below. No original game installation is needed for
these paths. `tools/release_inputs.json` pins the release, EXE, ZIP, native
resources and baseline native sources. The scripts reject mismatched inputs.
Git attributes preserve these input bytes across checkout configurations.

- Release: [v0.9.7](https://github.com/UsurperG/KKND-Mod-Launcher/releases/tag/v0.9.7)
- File: [KKND-Mod-Launcher-0.9.7-English-Portable.zip](https://github.com/UsurperG/KKND-Mod-Launcher/releases/download/v0.9.7/KKND-Mod-Launcher-0.9.7-English-Portable.zip)
- ZIP SHA-256: `24e027686dba2b8bf413ef456d4d42454af6346b81636866fbcf0b18239bae0b`
- `KKND Mod Launcher.exe` SHA-256: `8df07f484d5ce4b59455af0701d4a2246314a662bd0cb4e835cb2e2f170e7e3c`

These are different files and hashes. `fetch_reference.py` downloads the ZIP,
checks both hashes, and extracts only the EXE into `build/reference`.
An offline copy can be supplied with `--reference-launcher` to either build
script; its EXE hash must match. The reference is read without executing it.

## Managed launcher and unit editor

```powershell
py -3 -B tools/fetch_reference.py
py -3 -B tools/build_public_en.py
py -3 -B tools/package_portable.py
```

This compiles the public C# source and embeds all ten existing native modules
from the reference. It fails if native source has changed, so editing a native
file cannot silently produce an EXE with the old implementation.

## Rebuild four native services

```powershell
py -3 -B tools/bootstrap_native.py
.\build\toolchain\python\python.exe -B tools/build_native.py
.\build\toolchain\python\python.exe -B tools/build_public_en.py --runtime-dir build/native
.\build\toolchain\python\python.exe -B tools/package_portable.py
```

The bootstrap downloads hash-pinned Python 3.13.9 embedded, llvmlite 0.44.0
and Zig 0.13.0 into `build/toolchain`. It installs nothing system-wide and the
embedded interpreter uses only these packages, its standard library and this
repository's tools. Download URLs and SHA-256 values are in
`tools/native-toolchain.json`. Upstream sources and licenses:
[Python](https://www.python.org/downloads/release/python-3139/),
[llvmlite](https://pypi.org/project/llvmlite/0.44.0/),
[Zig package](https://pypi.org/project/ziglang/0.13.0/).
Downloaded tools and their license files remain in `build/`; they are not
bundled in the Portable ZIP or committed here.

| Module | Public native build |
| --- | --- |
| Extensions | Rebuilt from `native/services/extensions.c` and `.s` |
| Shared options and map HUD | Rebuilt from `options.c`, `options_ko.h`, `map_hud.h` |
| Fog | Rebuilt from `fog.c`, `fog.s`, `fog_edges.h` |
| Map markers | Rebuilt from `markers.c`, `marker-art.h` |
| Core, content, buildings, network, attack-move, overlay | Preserved from the pinned reference EXE |

The four rebuilds use reviewed hook/import bindings from the reference, rather
than regenerating them from a game EXE. Existing exports must remain and new
game imports are rejected. Edits to the other native files fail with a clear
error. For a single supported service, use `build_native.py --only extensions`
(or `shared`, `fog`, `markers`); the other modules are preserved. Build records
in `build/native/native-build.json` pin the native source and output hashes.
`--runtime-dir` rejects stale or subsequently changed outputs.

Outputs are `build/english/KKND Mod Launcher.exe` and
`dist/KKND-Mod-Launcher-0.9.7-English-Portable.zip`. `dist/SHA256SUMS.txt`
hashes the ZIP; the ZIP's `SHA256SUMS.txt` hashes its EXE and font license.
The ZIP contains only those files and an empty `Mods` folder, without the SDK
or README. Source/build documentation stays in the repository. The existing
font license and its author contact are retained.

## Full native rebuild limit

A build of all ten native modules without a reference EXE is **not available**
in this public tree. The remaining sources are provided for review; editing
them does not rebuild the six preserved modules. The original generation
pipeline derives edition profiles, expected hook instructions, lookup adapters
and import bindings by inspecting these reviewed game inputs:

| Input | SHA-256 |
| --- | --- |
| Steam original EXE | `a14d221d823a48510bf0e53c000cce3cd778fb1bdb0c7eee2ce1553bddc6fb89` |
| Steam Korean EXE | `d1661da332a6d85f75820906b79a53338d481e177ba76318f094e5222b9e5d25` |
| Steam Korean voice EXE | `ff3c65300059eadf7911a158af10d5bde266e853429f56092f77cd5c7d3c3df5` |
| Reviewed retail EXE | `03b303248f7b5d395bc68f1c8b63108542ce7d2a83a52c029bd399c05fa6821a` |
| Attack Move seed `attack-move.kmod` | `5029b25a09416a33bf3276c9dfc2efb89ca320d826037206a16cf1aa326ab125` |
| Attack Move seed `attack-move.manifest.json` | `cb3e8ef508551ddc2289066a33b986360841759fcdccd0b837a24b7f8c53748a` |

These inputs and the complete game-profile/adapter generation scripts are not
included. The old pipeline also relies on Capstone and pefile and has not been
made portable or validated here. Supplying the EXEs alone does not make the
public scripts a full native builder. No original game files or new
game-derived artwork are distributed. Existing public fallback artwork is
retained; the launcher reads menu art from the user's installed game.

## Verification

In a separate folder containing only the proposed public source, the pinned
reference and freshly downloaded public tools, all four native rebuilds
matched the completed release's code, symbols and relocations. The resulting
launcher matched all 1,692 managed method bodies and 1,080 field definitions;
all ten native resources matched the completed English 0.9.7 release exactly.
The public fallback artwork is intentionally retained.

A separate test edit added an Extensions export: the rebuilt code and the
embedded Extensions resource changed, while the other nine native resources
remained unchanged. The managed-only path correctly rejected that native
source edit. Rebuilding the managed launcher from the final public reference
also preserved all method bodies and native resources. Whole EXE hashes are
not promised to be reproducible across C# compiler runs.

Before publishing, run the source/package check:

```powershell
py -3 -B tools/audit_public.py --zip dist/KKND-Mod-Launcher-0.9.7-English-Portable.zip --runtime-dir build/native
```

This checks personal-path/email/token patterns, decompressed native resources
and allowed ZIP contents. It supplements manual review of changed inputs and
licenses. Game execution and live multiplayer were not tested in this update.
