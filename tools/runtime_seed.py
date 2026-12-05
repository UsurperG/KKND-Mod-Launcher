"""Read the ten pinned native resources; never start the reference launcher."""
import json
import os
import subprocess
from pathlib import Path
from fetch_reference import ROOT,metadata,ensure_reference,sha

RUNTIME={'core':'Core','content':'Content','buildings':'Buildings','shared':'Shared','extensions':'Extensions',
         'network':'Network','markers':'Markers','fog':'Fog','attack-move':'AttackMove','overlay':'Overlay'}
PS=r"""
$ErrorActionPreference='Stop'
$assembly=[Reflection.Assembly]::ReflectionOnlyLoadFrom($env:KKND_REFERENCE)
if ($assembly.GetName().Version.ToString() -ne $env:KKND_VERSION) { throw 'Reference assembly version mismatch.' }
foreach($item in ($env:KKND_RESOURCES -split ';')) {
 $pair=$item.Split('=')
 $input=$assembly.GetManifestResourceStream('KKND.'+$pair[1])
 if($null -eq $input -or $input.Length -eq 0){throw 'Missing native resource.'}
 $output=[IO.File]::Create([IO.Path]::Combine($env:KKND_RUNTIME,$pair[0]+'.bin'))
 try{$input.CopyTo($output)}finally{$output.Dispose();$input.Dispose()}
}
"""


def extract(destination,reference=None):
    if os.name!='nt':raise RuntimeError('This build requires Windows.')
    reference=ensure_reference(reference);destination=Path(destination).resolve();destination.mkdir(parents=True,exist_ok=True)
    shell=Path(os.environ.get('SystemRoot',r'C:\Windows'))/'System32/WindowsPowerShell/v1.0/powershell.exe'
    subprocess.run([str(shell),'-NoProfile','-NonInteractive','-Command',PS],check=True,timeout=60,
        env=dict(os.environ,KKND_REFERENCE=str(reference),KKND_RUNTIME=str(destination),
                 KKND_VERSION=metadata()['version']+'.0',KKND_RESOURCES=';'.join(k+'='+v for k,v in RUNTIME.items())))
    hashes={name:sha(destination/(name+'.bin')) for name in RUNTIME}
    if hashes!=metadata()['runtimeSha256']:raise ValueError('Reference native resources differ from release_inputs.json.')
    return hashes
