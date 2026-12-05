"""Package the English Release EXE, empty Mods, license and checksums."""
import hashlib
import json
import os
import subprocess
import sys
import zipfile
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from fetch_reference import ROOT,metadata


def main():
    version=metadata()['version'];output=ROOT/'dist'/('KKND-Mod-Launcher-'+version+'-English-Portable.zip')
    exe=ROOT/'build/english/KKND Mod Launcher.exe'
    if not exe.is_file():raise FileNotFoundError('Build the English launcher first.')
    shell=Path(os.environ.get('SystemRoot',r'C:\Windows'))/'System32/WindowsPowerShell/v1.0/powershell.exe'
    subprocess.run([str(shell),'-NoProfile','-NonInteractive','-Command',
        "$a=[Reflection.Assembly]::ReflectionOnlyLoadFrom($env:KKND_PACKAGE_EXE); if($a.GetName().Version.ToString() -ne $env:KKND_PACKAGE_VERSION){throw 'Package version mismatch.'}"],
        check=True,timeout=30,env=dict(os.environ,KKND_PACKAGE_EXE=str(exe),KKND_PACKAGE_VERSION=version+'.0'))
    files={'KKND Mod Launcher.exe':exe.read_bytes(),'Mods/':b'',
           'FONT_LICENSE.txt':(ROOT/'assets/options-ko-font-license.txt').read_bytes()}
    files['SHA256SUMS.txt']=''.join(hashlib.sha256(data).hexdigest()+'  '+name+'\n'
        for name,data in sorted(files.items()) if not name.endswith('/')).encode('utf-8')
    output.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        for name,data in files.items():archive.writestr(name,data)
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None:raise ValueError('ZIP integrity check failed.')
        for line in archive.read('SHA256SUMS.txt').decode('utf-8').splitlines():
            value,name=line.split('  ',1)
            if hashlib.sha256(archive.read(name)).hexdigest()!=value:raise ValueError('Packaged checksum mismatch.')
    result=dict(version=version,zip=output.name,zipSha256=hashlib.sha256(output.read_bytes()).hexdigest(),
                exeSha256=hashlib.sha256(files['KKND Mod Launcher.exe']).hexdigest(),members=list(files),sdkIncluded=False)
    (output.parent/'package.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
    (output.parent/'SHA256SUMS.txt').write_text(result['zipSha256']+'  '+output.name+'\n',encoding='utf-8')
    print(json.dumps(result))


if __name__=='__main__':main()
