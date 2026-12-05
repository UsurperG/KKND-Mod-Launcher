"""Check public source, Portable contents and optional commit metadata before publishing."""
import argparse
import base64
import gzip
import json
import re
import zipfile
from pathlib import Path
from fetch_reference import ROOT,metadata

EMAIL=re.compile(r'(?<![A-Za-z0-9_.+%-])[A-Za-z0-9_.+%-]{1,64}@[A-Za-z0-9-]{1,63}(?:\.[A-Za-z0-9-]{1,63}){1,5}')
PRIVATE_PATH=re.compile(r'(?i)(?:[A-Z]:[\\/]+(?:Users|Documents and Settings)[\\/]+|/(?:home|Users)/)[^\s"\']+')
SECRET=re.compile(r'(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|(?:AKIA|ASIA)[A-Z0-9]{16})')
PUBLIC_EMAILS={'noreply@users.noreply.github.com'}
LEGAL_CONTACTS={'project-neodgm@dalgona.dev'}  # Retained font license contact.


def problems(data,markers=()):
    findings=set()
    for text in (data.decode('utf-8','ignore'),data.decode('utf-16-le','ignore')):
        if PRIVATE_PATH.search(text):findings.add('local user path')
        if SECRET.search(text):findings.add('credential-like token')
        if any(marker and marker.lower() in text.lower() for marker in markers):findings.add('private marker')
        if any(value not in PUBLIC_EMAILS|LEGAL_CONTACTS for value in EMAIL.findall(text)):findings.add('personal email')
    return sorted(findings)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--zip',type=Path)
    parser.add_argument('--runtime-dir',type=Path)
    parser.add_argument('--commit-metadata',type=Path)
    parser.add_argument('--private-marker',action='append',default=[])
    args=parser.parse_args();failures=[];count=0;modules=0
    def check(label,data):
        nonlocal count
        count+=1
        for reason in problems(data,args.private_marker):failures.append(label+': '+reason)
    for name in ('.gitattributes','.gitignore','README.md','BUILDING.md'):
        path=ROOT/name
        if path.is_file():check(name,path.read_bytes())
    for folder in ('src','native','assets','tools'):
        for path in (ROOT/folder).rglob('*'):
            if not path.is_file() or '__pycache__' in path.parts:continue
            if path.suffix.lower() in ('.exe','.dll','.kmod','.zip','.bin','.pdb'):
                failures.append(path.relative_to(ROOT).as_posix()+': unexpected binary input');continue
            check(path.relative_to(ROOT).as_posix(),path.read_bytes())
    if args.zip:
        with zipfile.ZipFile(args.zip) as archive:
            if set(archive.namelist())!={'KKND Mod Launcher.exe','Mods/','FONT_LICENSE.txt','SHA256SUMS.txt'}:
                failures.append('Portable ZIP: unexpected members')
            for entry in archive.infolist():check('ZIP/'+entry.filename,archive.read(entry))
    if args.runtime_dir:
        for path in args.runtime_dir.glob('*.bin'):
            data=gzip.decompress(path.read_bytes());check('runtime/'+path.name,data);modules+=1
            def walk(value):
                if isinstance(value,dict):
                    for key,item in value.items():
                        if key=='code' and isinstance(item,str):check('runtime/'+path.name+'/code',base64.b64decode(item))
                        else:walk(item)
                elif isinstance(value,list):
                    for item in value:walk(item)
            walk(json.loads(data))
    if args.commit_metadata:
        commit=json.loads(args.commit_metadata.read_text(encoding='utf-8'))
        check('commit metadata',json.dumps(commit).encode('utf-8'))
        for key in ('author','committer'):
            if commit[key]['email'] not in PUBLIC_EMAILS:failures.append('commit '+key+': email is not a project noreply address')
    result=dict(passed=not failures,checkedItems=count,nativeModules=modules,failures=failures)
    print(json.dumps(result))
    if failures:raise SystemExit(1)


if __name__=='__main__':main()
