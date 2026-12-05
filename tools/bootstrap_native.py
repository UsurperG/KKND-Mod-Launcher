"""Download the hash-pinned native toolchain into build/, without system installation."""
import hashlib
import json
import platform
import urllib.request
import zipfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]


def main():
    if platform.system()!='Windows' or platform.machine().lower() not in ('amd64','x86_64'):
        raise RuntimeError('The pinned native toolchain requires Windows x64.')
    lock=json.loads((ROOT/'tools/native-toolchain.json').read_text(encoding='utf-8'))
    out=ROOT/'build/toolchain';cache=out/'downloads';cache.mkdir(parents=True,exist_ok=True)
    for row in lock['downloads']:
        archive=cache/row['filename']
        if not archive.exists():
            with urllib.request.urlopen(row['url'],timeout=120) as source,archive.open('wb') as destination:
                while True:
                    data=source.read(1024*1024)
                    if not data:break
                    destination.write(data)
        if hashlib.sha256(archive.read_bytes()).hexdigest()!=row['sha256']:
            raise ValueError('Toolchain checksum mismatch: '+row['filename'])
        destination=out/('python' if row['name']=='python' else 'packages');destination.mkdir(exist_ok=True)
        with zipfile.ZipFile(archive) as files:
            for entry in files.infolist():
                target=(destination/entry.filename).resolve()
                if not target.is_relative_to(destination.resolve()) or (entry.external_attr>>16)&0o170000==0o120000:
                    raise ValueError('Unsafe toolchain archive entry.')
            files.extractall(destination)
        print('Verified '+row['name']+' '+row['version'])
    # The embedded interpreter uses only its standard library, these wheels and this repository's tools.
    (out/'python/python313._pth').write_text('python313.zip\n.\n../packages\n../../../tools\n',encoding='utf-8')
    print('Native Python: build/toolchain/python/python.exe')


if __name__=='__main__':main()
