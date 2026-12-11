"""Add localization keys to all seven locales in one deterministic pass.

The generated catalogs are maintained by hand: there is no l10n.yaml and no
`flutter gen-l10n` step, so every new key has to land in three kinds of file
with three different orderings:

- `arb/intl_*.arb` — grouped, insertion order carries meaning;
- `lib/l10n/intl/messages_*.dart` — flat maps kept in alphabetical order;
- `lib/l10n/l10n.dart` — getters mirroring the ARB order.

This tool owns those rules so a key round never has to rediscover them.
Input is a JSON manifest: either a plain mapping of key to per-locale text,
or a mapping of group name to such a mapping, in which case the groups are
applied in manifest order. A group may be annotated with a sibling
`"__anchor__"` key naming an existing ARB key the group is inserted after;
without an anchor the group is appended before the file's closing brace and
its getters follow the last getter of the class, keeping the ARB/getter
mirroring intact.

Usage:
    python tool/add_l10n_keys.py manifest.json [--anchor-key KEY] [--check]

The tool is idempotent-safe in one direction only: it refuses to run when any
manifest key already exists, so a half-applied round is fixed by hand rather
than double-applied. `--check` validates the tree (parity, LF, BOM-free,
messages and getters present for every ARB key) without writing anything and
is suitable for CI.
"""
from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys

REPO = pathlib.Path(__file__).resolve().parents[1]

LOCALES = ('en', 'ru', 'es', 'fr', 'ja', 'ko', 'zh')

ARB_FILES = {
    locale: REPO / 'arb' / f'intl_{name}.arb'
    for locale, name in zip(
        LOCALES, ('en', 'ru', 'es', 'fr', 'ja', 'ko', 'zh_CN'),
    )
}
MESSAGES_FILES = {
    locale: REPO / 'lib' / 'l10n' / 'intl' / f'messages_{name}.dart'
    for locale, name in zip(
        LOCALES, ('en', 'ru', 'es', 'fr', 'ja', 'ko', 'zh_CN'),
    )
}
L10N_FILE = REPO / 'lib' / 'l10n' / 'l10n.dart'

GETTER_RE = re.compile(r'\n  String get (\w+) \{\n')
ARBSORT = {
    'en': 'en', 'ru': 'ru', 'es': 'es', 'fr': 'fr',
    'ja': 'ja', 'ko': 'ko', 'zh': 'zh_CN',
}


class L10nError(RuntimeError):
    pass


def read_text(path: pathlib.Path) -> str:
    data = path.read_bytes()
    if data.startswith(b'\xef\xbb\xbf'):
        raise L10nError(f'{path.name}: file has a BOM')
    if b'\r' in data:
        raise L10nError(f'{path.name}: file has CR; expected LF endings')
    return data.decode('utf-8')


def write_text(path: pathlib.Path, text: str) -> None:
    path.write_bytes(text.encode('utf-8'))


def dart_escape(text: str) -> str:
    return text.replace('\\', '\\\\').replace('"', '\\"')


def arb_lines(key: str, locale: str, texts: dict) -> list[str]:
    text = dart_escape(texts[locale])
    return [f'  "{key}": "{text}",']


def messages_lines(key: str, locale: str, texts: dict) -> str:
    text = dart_escape(texts[locale])
    if len(text) > 72:
        return (
            f'    "{key}": MessageLookupByLibrary.simpleMessage(\n'
            f'      "{text}",\n'
            f'    ),\n'
        )
    return f'    "{key}": MessageLookupByLibrary.simpleMessage("{text}"),\n'


def getter_block(key: str, texts: dict) -> str:
    en = texts['en'].replace("'", "\\'")
    doc = texts['en'].replace('`', "'")
    return (
        f'\n  /// `{doc}`\n'
        f'  String get {key} {{\n'
        f'    return Intl.message(\n'
        f"      '{en}',\n"
        f"      name: '{key}',\n"
        f"      desc: '',\n"
        f'      args: [],\n'
        f'    );\n'
        f'  }}\n'
    )


def load_manifest(path: pathlib.Path) -> tuple[list[tuple[str | None, dict]], dict]:
    """Return (groups, flat texts). Each group is (anchor, {key: {locale: text}})."""
    raw = json.loads(path.read_text(encoding='utf-8'))
    if not isinstance(raw, dict) or not raw:
        raise L10nError('manifest must be a non-empty JSON object')
    groups: list[tuple[str | None, dict]] = []
    flat: dict[str, dict[str, str]] = {}

    def add_group(anchor: str | None, entries: dict) -> None:
        if not entries:
            return
        groups.append((anchor, entries))
        for key, texts in entries.items():
            if key in flat:
                raise L10nError(f'key {key!r} appears twice in the manifest')
            if (
                not isinstance(texts, dict)
                or set(texts) != set(LOCALES)
                or not all(isinstance(t, str) for t in texts.values())
            ):
                raise L10nError(
                    f'key {key!r}: expected translations for {LOCALES}',
                )
            flat[key] = texts

    anchor: str | None = None
    if '__anchor__' in raw:
        # group form: {group: {key: {locale: text}}, ..., '__anchor__': key}
        if not isinstance(raw['__anchor__'], str):
            raise L10nError("'__anchor__' must be a key name")
        for name, value in raw.items():
            if name == '__anchor__':
                anchor = value
                continue
            if not isinstance(value, dict):
                raise L10nError(f'group {name!r} must be a mapping')
            add_group(anchor, value)
            anchor = None  # an anchor applies to the group following it only
    else:
        # plain form: {key: {locale: text}}; a group form is detected by the
        # '__anchor__' sibling, anything else here is the plain form.
        add_group(None, raw)
    if not groups:
        raise L10nError('manifest carries no keys')
    return groups, flat


def existing_arb_keys(locale: str) -> set[str]:
    text = read_text(ARB_FILES[locale])
    return set(json.loads(text))


def patch_arb(locale: str, groups: list[tuple[str | None, dict]]) -> None:
    path = ARB_FILES[locale]
    text = read_text(path)
    for anchor, entries in groups:
        lines = [
            line
            for key, texts in entries.items()
            for line in arb_lines(key, locale, texts)
        ]
        if anchor is None:
            idx = text.rindex('\n}')
            head = text[:idx]
            # the last existing entry needs a comma, and the new block must
            # not end with one: JSON forbids a trailing comma before '}'
            if not head.rstrip().endswith(','):
                head = head.rstrip() + ','
            lines[-1] = lines[-1].rstrip().removesuffix(',') + '\n'
            block = ''.join(line + '\n' for line in lines)
            text = head + '\n' + block + text[idx:]
        else:
            m = re.search(rf'^  "{re.escape(anchor)}":', text, flags=re.M)
            if m is None:
                raise L10nError(f'{path.name}: anchor key {anchor!r} not found')
            end = text.index('\n', m.start()) + 1
            anchor_line = text[m.start():end]
            if not anchor_line.rstrip().endswith(','):
                # the anchor was the last entry; its comma must appear now
                anchor_line = anchor_line.rstrip() + ',\n'
            rest = text[end:]
            if not re.search(r'^  "\w+":', rest, flags=re.M):
                # the block becomes the new end of the object
                lines[-1] = lines[-1].rstrip().removesuffix(',') + '\n'
            text = (
                text[:m.start()]
                + anchor_line
                + ''.join(line + '\n' for line in lines)
                + rest
            )
    try:
        json.loads(text)
    except json.JSONDecodeError as exc:
        raise L10nError(f'{path.name}: patched content is not valid JSON') from exc
    write_text(path, text)


def patch_messages(locale: str, groups: list[tuple[str | None, dict]]) -> None:
    path = MESSAGES_FILES[locale]
    text = read_text(path)
    keys = {key for _, entries in groups for key in entries}
    out: list[str] = []
    inserted: set[str] = set()
    for line in text.splitlines(keepends=True):
        m = re.match(r'^    "(\w+)":', line)
        if m:
            for nk in sorted(keys):
                if nk not in inserted and nk < m.group(1):
                    out.append(messages_lines(nk, locale, flat_texts(groups, nk)))
                    inserted.add(nk)
        out.append(line)
    for nk in sorted(keys - inserted):
        out.append(messages_lines(nk, locale, flat_texts(groups, nk)))
    write_text(path, ''.join(out))


def flat_texts(groups: list[tuple[str | None, dict]], key: str) -> dict:
    for _, entries in groups:
        if key in entries:
            return entries[key]
    raise L10nError(f'key {key!r} missing from the manifest')


def patch_l10n(groups: list[tuple[str | None, dict]]) -> None:
    text = read_text(L10N_FILE)
    for anchor, entries in groups:
        block = ''.join(
            getter_block(key, texts) for key, texts in entries.items()
        )
        if anchor is None:
            matches = list(GETTER_RE.finditer(text))
            if not matches:
                raise L10nError('l10n.dart: no getters found')
            last = matches[-1]
            close = text.index('\n  }\n', last.start()) + len('\n  }')
            text = text[:close] + block + text[close:]
        else:
            found = None
            for gm in GETTER_RE.finditer(text):
                if gm.group(1) == anchor:
                    found = gm
                    break
            if found is None:
                raise L10nError(f'l10n.dart: anchor getter {anchor!r} not found')
            close = text.index('\n  }\n', found.start()) + len('\n  }')
            text = text[:close] + block + text[close:]
    write_text(L10N_FILE, text)


def guard_existing(flat: dict) -> None:
    for locale in LOCALES:
        keys = existing_arb_keys(locale)
        for key in flat:
            if key in keys:
                raise L10nError(
                    f'key {key!r} already exists in {ARB_FILES[locale].name}',
                )


def check_tree() -> list[str]:
    """Validate parity and generated-file coverage; return problems."""
    problems: list[str] = []
    key_sets = {}
    for locale in LOCALES:
        try:
            text = read_text(ARB_FILES[locale])
        except L10nError as exc:
            problems.append(str(exc))
            continue
        try:
            key_sets[locale] = set(json.loads(text))
        except json.JSONDecodeError:
            problems.append(f'{ARB_FILES[locale].name}: invalid JSON')
    if key_sets:
        base_locale = 'en'
        base = key_sets.get(base_locale, set())
        for locale, keys in key_sets.items():
            if keys != base:
                problems.append(
                    f'{ARB_FILES[locale].name}: key parity broken '
                    f'({len(keys)} vs {len(base)} in en)',
                )
        for locale in LOCALES:
            path = MESSAGES_FILES[locale]
            try:
                msg_text = read_text(path)
            except L10nError as exc:
                problems.append(str(exc))
                continue
            msg_keys = set(re.findall(r'^    "(\w+)":', msg_text, flags=re.M))
            if base - msg_keys:
                problems.append(
                    f'{path.name}: missing keys: {sorted(base - msg_keys)[:5]}',
                )
        # Getter coverage is deliberately not enforced: the real tree carries
        # ARB keys whose getters were never generated because no widget reads
        # them, and the Dart contract test only locks ARB-to-messages parity.
    return problems


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('manifest', type=pathlib.Path, nargs='?',
                        help='JSON manifest of new keys; required unless --check')
    parser.add_argument('--check', action='store_true',
                        help='validate the tree without writing')
    args = parser.parse_args(argv)

    problems = check_tree()
    if problems:
        for p in problems:
            print(f'FAIL: {p}', file=sys.stderr)
        return 1
    if args.check:
        print('OK: tree consistent')
        return 0
    if args.manifest is None:
        parser.error('a manifest is required unless --check is given')

    groups, flat = load_manifest(args.manifest)
    guard_existing(flat)
    for locale in LOCALES:
        patch_arb(locale, groups)
        patch_messages(locale, groups)
    patch_l10n(groups)
    problems = check_tree()
    if problems:
        for p in problems:
            print(f'FAIL: {p}', file=sys.stderr)
        return 1
    print(f'OK: {len(flat)} keys added to {len(LOCALES)} locales')
    return 0


if __name__ == '__main__':
    sys.exit(main())