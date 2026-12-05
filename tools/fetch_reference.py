"""Fetch and verify the public runtime reference without executing it."""
import hashlib
import json
import urllib.request
import zipfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]


def metadata():
    return json.loads((ROOT/'tools/release_inputs.json').read_text(encoding='utf-8'))


def sha(path):
    with path.open('rb') as stream:return hashlib.file_digest(stream,'sha256').hexdigest()


def ensure_reference(path=None):
    info=metadata()
    target=Path(path).resolve() if path else ROOT/'build/reference/KKND Mod Launcher.exe'
    if target.is_file():
        if sha(target)!=info['exeSha256']:raise ValueError('Reference EXE SHA-256 does not match release_inputs.json.')
        return target
    if path:raise FileNotFoundError('The reference EXE does not exist.')
    output=ROOT/'build/reference';output.mkdir(parents=True,exist_ok=True)
    archive=output/info['asset']
    if not archive.exists():
        with urllib.request.urlopen(info['url'],timeout=60) as source,archive.open('wb') as destination:
            while True:
                block=source.read(1024*1024)
                if not block:break
                destination.write(block)
    if sha(archive)!=info['zipSha256']:raise ValueError('Reference ZIP SHA-256 does not match release_inputs.json.')
    with zipfile.ZipFile(archive) as package:
        entry=package.getinfo('KKND Mod Launcher.exe')
        if not 4096<=entry.file_size<=16*1024*1024:raise ValueError('Unexpected reference EXE size.')
        data=package.read(entry)
    if hashlib.sha256(data).hexdigest()!=info['exeSha256']:raise ValueError('Extracted reference EXE SHA-256 mismatch.')
    target.write_bytes(data)
    return target


if __name__=='__main__':
    target=ensure_reference();print(str(target.relative_to(ROOT))+'  SHA256='+sha(target))
