"""Compile the English launcher from this source tree using a known local runtime seed."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile
import launcher_compile as build

REFERENCE_SHA = '32d53468774566362adc83144b54083e70cad9aeb38259643c18ecaeda78cb8d'
REFERENCE_SHAS = {REFERENCE_SHA, 'a7349d7e20bb79727763182cb568feab8631021dab2233d3a9d9e496ab2d1061'}
RUNTIME = {
    'core': 'Core', 'content': 'Content', 'buildings': 'Buildings',
    'shared': 'Shared', 'extensions': 'Extensions', 'network': 'Network',
    'markers': 'Markers', 'fog': 'Fog', 'attack-move': 'AttackMove', 'overlay': 'Overlay',
}
PS = r"""
$ErrorActionPreference = 'Stop'
$a = [Reflection.Assembly]::ReflectionOnlyLoadFrom($env:KKND_PUBLIC_REFERENCE)
foreach ($line in ($env:KKND_PUBLIC_RESOURCES -split ';')) {
    $pair = $line.Split('=')
    $stream = $a.GetManifestResourceStream('KKND.' + $pair[1])
    if ($null -eq $stream -or $stream.Length -eq 0) { throw ('Missing runtime ' + $pair[1]) }
    $target = [IO.File]::Create([IO.Path]::Combine($env:KKND_PUBLIC_RUNTIME, $pair[0] + '.bin'))
    try { $stream.CopyTo($target) } finally { $target.Dispose(); $stream.Dispose() }
}
"""

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--reference-launcher', type=Path, required=True)
    args = parser.parse_args()
    if os.name != 'nt':
        parser.error('This build requires Windows.')
    reference = args.reference_launcher.resolve(strict=True)
    if hashlib.sha256(reference.read_bytes()).hexdigest() not in REFERENCE_SHAS:
        parser.error('Reference SHA-256 differs from the English 0.9.5 release.')
    sources = sorted((build.ROOT / 'src').rglob('*.cs'))
    if not sources or not build.CSC.is_file():
        parser.error('Visual C# .NET Framework compiler or launcher sources unavailable.')
    output = build.ROOT / 'build/english/KKND Mod Launcher.exe'
    output.parent.mkdir(parents=True, exist_ok=True)
    ps = Path(os.environ.get('SystemRoot', r'C:\Windows')) / 'System32/WindowsPowerShell/v1.0/powershell.exe'
    with tempfile.TemporaryDirectory(prefix='runtime-', dir=output.parent) as tmp:
        runtime = Path(tmp)
        subprocess.run([str(ps), '-NoProfile', '-NonInteractive', '-Command', PS], check=True, timeout=60,
                       env=dict(os.environ, KKND_PUBLIC_REFERENCE=str(reference), KKND_PUBLIC_RUNTIME=tmp,
                                KKND_PUBLIC_RESOURCES=';'.join(f'{k}={v}' for k,v in RUNTIME.items())))
        english = output.parent / output.name
        build.compile_cs(english, sources, runtime)
    print(f"{output}  SHA256={hashlib.sha256(output.read_bytes()).hexdigest()}")

if __name__ == '__main__':
    main()
