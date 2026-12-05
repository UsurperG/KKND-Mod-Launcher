"""Compile the English launcher in Release mode using verified public runtime inputs."""
import argparse
import json
import os
import tempfile
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import launcher_compile as build
from fetch_reference import ROOT,metadata,sha
from runtime_seed import extract,RUNTIME


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--reference-launcher',type=Path)
    parser.add_argument('--runtime-dir',type=Path,help='Output of the public build_native.py script.')
    args=parser.parse_args()
    if os.name!='nt' or not build.CSC.is_file():raise RuntimeError('Windows and the .NET Framework C# compiler are required.')
    sources=sorted((ROOT/'src').rglob('*.cs'))
    output=ROOT/'build/english/KKND Mod Launcher.exe';output.parent.mkdir(parents=True,exist_ok=True)
    if args.runtime_dir:
        runtime=args.runtime_dir.resolve();record=json.loads((runtime/'native-build.json').read_text(encoding='utf-8'))
        if record['version']!=metadata()['version'] or record['referenceExeSha256']!=metadata()['exeSha256']:
            raise ValueError('Rebuilt runtime reference does not match this release.')
        if any(sha(runtime/(name+'.bin'))!=record['runtimeSha256'][name] for name in RUNTIME):
            raise ValueError('Rebuilt runtime files changed after compilation.')
        if any(sha(ROOT/name)!=value for name,value in record['sourceHashes'].items()):
            raise ValueError('Native sources changed after the native build.')
        build.compile_cs(output,sources,runtime)
    else:
        changed=[name for name,value in metadata()['nativeSourceSha256'].items() if sha(ROOT/name)!=value]
        if changed:raise ValueError('Native sources changed; rebuild supported services with build_native.py. See BUILDING.md: '+', '.join(changed))
        with tempfile.TemporaryDirectory(prefix='runtime-',dir=output.parent) as tmp:
            extract(tmp,args.reference_launcher);build.compile_cs(output,sources,Path(tmp))
    print('build/english/KKND Mod Launcher.exe  SHA256='+sha(output))


if __name__=='__main__':main()
