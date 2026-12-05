"""Rebuild four public native services using reviewed bindings from the public release."""
import argparse
import base64
import copy
import gzip
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import llvmlite
import ziglang
from native_object import assemble,object_data
from runtime_seed import extract,RUNTIME
from fetch_reference import ROOT,metadata,sha

SERVICES={
    'extensions':('extensions.c','extensions.s',False,[]),
    'shared':('options.c',None,True,[]),
    'fog':('fog.c','fog.s',True,['-Wall','-Wextra','-Werror','-Wno-sign-compare']),
    'markers':('markers.c',None,False,['-Wall','-Wextra','-Werror'])}
SUPPORTED={'native/services/'+name for name in ('extensions.c','extensions.s','options.c','options_ko.h','map_hud.h',
    'fog.c','fog.s','fog_edges.h','markers.c','marker-art.h')}


def normalize(raw,indirect):
    lines=[]
    for line in raw.splitlines():
        text=line.strip()
        if text.startswith(('.file','.ident','.addrsig','.local')):continue
        if text.startswith('.section'):
            if '.note.GNU-stack' in text:continue
            if '.rodata' not in text:raise ValueError('Unsupported section: '+text)
            line='.text'
        if text in ('.bss','.data'):line='.text'
        if text.startswith('.comm'):
            name,size,alignment=text[5:].strip().split(',');line=f'.balign {alignment}\n{name}: .zero {size}'
        if re.match(r'push\s+offset\s+',text):
            symbol=re.sub(r'^push\s+offset\s+','',text);line=f'push eax\nmov eax, offset {symbol}\nxchg eax, [esp]'
        if indirect and re.match(r'call\s+dword ptr \[host_',text):
            operand=re.sub(r'^call\s+','',text);line=f'mov eax, {operand}\ncall eax'
        lines.append(line)
    return '\n'.join(lines)+'\n'


def rebuild(name,output,compiler):
    source,glue,indirect,extra=SERVICES[name]
    path=ROOT/'native/services'/source;raw=output/(name+'.raw.s')
    subprocess.run([str(compiler),'clang','-cc1','-triple','i386-pc-linux-gnu','-S','-O2','-ffreestanding','-fno-builtin',
        '-fno-jump-tables','-mrelocation-model','static','-mframe-pointer=all',*extra,'-x','c','-mllvm','-x86-asm-syntax=intel',
        str(path),'-o',str(raw)],check=True)
    assembly=normalize(raw.read_text(encoding='utf-8'),indirect)
    if glue:assembly+='\n'+(ROOT/'native/services'/glue).read_text(encoding='utf-8')
    code,symbols,links=object_data(assemble(assembly))
    target=output/(name+'.bin');baseline=target.read_bytes();original=json.loads(gzip.decompress(baseline))
    updated=copy.deepcopy(original);module=updated['module'] if name=='fog' else updated
    before=original['module'] if name=='fog' else original
    if not set(before['symbols'])<=set(symbols):raise ValueError('An existing native symbol was removed: '+name)
    imports={r['importName'] for r in before['links'] if r['importName']}
    if any(r['importName'] and r['importName'] not in imports for r in links):
        raise ValueError('New game imports require separately reviewed bindings: '+name)
    replacement=dict(code=base64.b64encode(code).decode('ascii'),symbols=symbols,links=links)
    matched=all(before[key]==value for key,value in replacement.items())
    module.update(replacement)
    if not matched:
        if name=='fog':
            encoded=gzip.compress(json.dumps(module,separators=(',',':')).encode('utf-8'),mtime=0)
            updated['manifest']['moduleSha256']=hashlib.sha256(encoded).hexdigest()
        target.write_bytes(gzip.compress(json.dumps(updated,separators=(',',':')).encode('utf-8'),mtime=0))
    # Preserve exact release bytes when code, symbols and relocations match the baseline.
    return dict(module=name,baselineCodeMatched=matched,bytes=len(code),sha256=sha(target),symbols=len(symbols))


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--reference-launcher',type=Path)
    parser.add_argument('--only',choices=tuple(SERVICES),action='append')
    parser.add_argument('--output',type=Path,default=ROOT/'build/native')
    args=parser.parse_args()
    changed=[name for name,value in metadata()['nativeSourceSha256'].items() if name not in SUPPORTED and sha(ROOT/name)!=value]
    if changed:raise ValueError('These native sources require the full private-input toolchain; see BUILDING.md: '+', '.join(changed))
    if llvmlite.__version__!='0.44.0':raise RuntimeError('Use the pinned llvmlite 0.44.0 toolchain.')
    compiler=Path(ziglang.__file__).parent/'zig.exe'
    if subprocess.check_output([str(compiler),'version'],text=True).strip()!='0.13.0':raise RuntimeError('Use Zig 0.13.0.')
    out=args.output.resolve();out.mkdir(parents=True,exist_ok=True)
    extract(out,args.reference_launcher)
    results=[rebuild(name,out,compiler) for name in (args.only or SERVICES)]
    inputs=[ROOT/name for name in metadata()['nativeSourceSha256']]
    record=dict(version=metadata()['version'],referenceExeSha256=metadata()['exeSha256'],
        rebuilt=results,reused=[x for x in RUNTIME if x not in {r['module'] for r in results}],
        runtimeSha256={name:sha(out/(name+'.bin')) for name in RUNTIME},
        sourceHashes={p.relative_to(ROOT).as_posix():sha(p) for p in inputs},gameExecuted=False)
    (out/'native-build.json').write_text(json.dumps(record,indent=2),encoding='utf-8')
    print(json.dumps(record))


if __name__=='__main__':main()
