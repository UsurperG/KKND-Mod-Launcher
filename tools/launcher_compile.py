"""Compile the public English launcher in Release mode."""
import os
from pathlib import Path
import subprocess
ROOT = Path(__file__).resolve().parents[1]
CSC = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "Microsoft.NET/Framework64/v4.0.30319/csc.exe"

def compile_cs(output, sources, runtime_root):
    from localize_english import prepare
    sources = [prepare(path, output) for path in sources]
    runtime_root = Path(runtime_root)
    refs = ['System.dll', 'System.Core.dll', 'System.Web.Extensions.dll',
            'System.Windows.Forms.dll', 'System.Drawing.dll']
    command = [str(CSC), '/nologo', '/langversion:5', '/optimize+', '/debug-',
               '/define:RELEASE', '/platform:anycpu', '/codepage:65001', '/warnaserror+',
               '/target:winexe', '/main:KKND.Mods.Program', '/out:' + str(output)]
    command += ['/reference:' + ref for ref in refs] + [str(p) for p in sources]
    command += ['/define:ENGLISH', '/define:UNIT_EDITOR',
                '/resource:' + str(ROOT/'assets/options-ko-font-license.txt') + ',KKND.OptionsFontLicense',
                '/define:CONTENT_API']
    for filename, resource in (
            ('content', 'Content'), ('buildings', 'Buildings'), ('shared', 'Shared'),
            ('extensions', 'Extensions'), ('network', 'Network'), ('markers', 'Markers'),
            ('fog', 'Fog'), ('attack-move', 'AttackMove')):
        command.append('/resource:' + str(runtime_root/(filename + '.bin')) + ',KKND.' + resource)
    command += ['/define:MOD_PLATFORM',
                '/resource:' + str(runtime_root/'overlay.bin') + ',KKND.Overlay',
                '/resource:' + str(ROOT/'assets/unit-terms.en.json') + ',KKND.UnitTerms']
    command.append('/resource:' + str(runtime_root/'core.bin') + ',KKND.Core')
    command += ['/resource:' + str(ROOT / 'assets/menu-brand.png') + ',KKND.Brand',
                '/resource:' + str(ROOT / 'assets/battle-art.png') + ',KKND.Battle',
                '/win32manifest:' + str(ROOT / 'assets/launcher-content.manifest'),
                '/win32icon:' + str(ROOT / 'assets/launcher.ico')]
    result = subprocess.run(command, capture_output=True)
    if result.returncode:
        raise RuntimeError((result.stdout + result.stderr).decode('utf-8', 'replace'))


