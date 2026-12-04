"""Translate UI string tokens while preserving code and comments."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOKENS = re.compile(r'//[^\r\n]*|/\*[\s\S]*?\*/|@"(?:[^"]|"")*"|"(?:[^"\\]|\\[\s\S])*"|\'(?:[^\'\\]|\\.)*\'')
HANGUL = re.compile('[\uac00-\ud7a3\u3130-\u318f]')


def translate(source, translations, strict=True):
    def replace(match):
        token = match[0]
        if not token.startswith('"'):
            if strict and token.startswith('@"') and HANGUL.search(token):
                raise ValueError('Untranslated verbatim UI text: ' + token)
            return token
        if not HANGUL.search(token) and token != '"Malgun Gothic"':
            return token
        value = json.loads(token)
        if value not in translations:
            if strict:
                raise ValueError('Missing English translation: ' + value)
            return token
        text = translations[value]
        if HANGUL.search(text):
            raise ValueError('English translation contains Korean: ' + value)
        return json.dumps(text, ensure_ascii=True)
    return TOKENS.sub(replace, source)


def prepare(path, output):
    path = Path(path).resolve()
    translations = json.loads((ROOT/'assets/launcher.en.json').read_text(encoding='utf-8'))
    # Preserve source paths to avoid collisions between files with the same name.
    relative = path.relative_to(ROOT) if path.is_relative_to(ROOT) else Path('external')/path.parent.name/path.name
    target = ROOT/'artifacts/english-sources'/Path(output).parent.name/relative
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(translate(path.read_text(encoding='utf-8'), translations, path.is_relative_to(ROOT/'src')), encoding='utf-8')
    return target
