import json
import pathlib
import re
import tempfile
import unittest

import add_l10n_keys as mod

TEXTS = {
    'testAlpha': {
        'en': 'Alpha text.',
        'ru': 'Альфа текст.',
        'es': 'Alfa texto.',
        'fr': 'Texte alpha.',
        'ja': 'アルファ。',
        'ko': '알파.',
        'zh': '阿尔法。',
    },
    'testBetaLong': {
        'en': 'A deliberately long English sentence that exceeds the inline '
              'width so the generator wraps it onto its own line.',
        'ru': 'Длинная строка, которая превышает ширину, поэтому генератор '
              'переносит её на отдельную строку.',
        'es': 'Una frase larga en español que excede el ancho en línea.',
        'fr': 'Une phrase longue en français qui dépasse la largeur.',
        'ja': '行の幅を超える長い文。',
        'ko': '줄 너비를 초과하는 긴 문장.',
        'zh': '超过行宽的较长句子。',
    },
}

ARBS = {
    'en': '{\n  "anchorKey": "Anchor value",\n  "existing": "Existing"\n}\n',
}
MESSAGES = {
    'en': (
        'class MessageLookup extends MessageLookupByLibrary {\n'
        '  final Map<String, MessageLookup> messages = {\n'
        '    "anchorKey": MessageLookupByLibrary.simpleMessage("Anchor value"),\n'
        '    "existing": MessageLookupByLibrary.simpleMessage("Existing"),\n'
        '  };\n'
        '}\n'
    ),
}
L10N = (
    'class AppLocalizations {\n'
    '\n  /// `Anchor value`\n'
    '  String get anchorKey {\n'
    '    return Intl.message(\n'
    "      'Anchor value',\n"
    "      name: 'anchorKey',\n"
    "      desc: '',\n"
    '      args: [],\n'
    '    );\n'
    '  }\n'
    '\n  /// `Existing`\n'
    '  String get existing {\n'
    '    return Intl.message(\n'
    "      'Existing',\n"
    "      name: 'existing',\n"
    "      desc: '',\n"
    '      args: [],\n'
    '    );\n'
    '  }\n'
    '}\n'
)


class TempTree:
    """A miniature seven-locale tree with the module paths redirected."""

    def __init__(self):
        self.root = pathlib.Path(tempfile.mkdtemp())
        (self.root / 'arb').mkdir()
        (self.root / 'lib' / 'l10n' / 'intl').mkdir(parents=True)
        self.saved = {}
        for locale in mod.LOCALES:
            arb = self.root / 'arb' / f'intl_{locale}.arb'
            arb.write_text(ARBS['en'], encoding='utf-8', newline='')
            msg = (
                self.root / 'lib' / 'l10n' / 'intl' / f'messages_{locale}.dart'
            )
            msg.write_text(MESSAGES['en'], encoding='utf-8', newline='')
            self.saved[('arb', locale)] = mod.ARB_FILES[locale]
            self.saved[('msg', locale)] = mod.MESSAGES_FILES[locale]
            mod.ARB_FILES[locale] = arb
            mod.MESSAGES_FILES[locale] = msg
        self.l10n = self.root / 'lib' / 'l10n' / 'l10n.dart'
        self.l10n.write_text(L10N, encoding='utf-8', newline='')
        self.saved[('l10n', None)] = mod.L10N_FILE
        mod.L10N_FILE = self.l10n

    def restore(self):
        for (kind, locale), path in self.saved.items():
            if kind == 'arb':
                mod.ARB_FILES[locale] = path
            elif kind == 'msg':
                mod.MESSAGES_FILES[locale] = path
            else:
                mod.L10N_FILE = path


class ManifestTests(unittest.TestCase):
    def write_manifest(self, payload) -> pathlib.Path:
        path = pathlib.Path(tempfile.mkdtemp()) / 'manifest.json'
        path.write_text(json.dumps(payload), encoding='utf-8')
        return path

    def test_plain_form(self):
        path = self.write_manifest({'testAlpha': TEXTS['testAlpha']})
        groups, flat = mod.load_manifest(path)
        self.assertEqual(len(groups), 1)
        self.assertIsNone(groups[0][0])
        self.assertEqual(set(flat), {'testAlpha'})

    def test_group_form_with_anchor(self):
        path = self.write_manifest({
            'first': {'testAlpha': TEXTS['testAlpha']},
            '__anchor__': 'anchorKey',
            'second': {'testBetaLong': TEXTS['testBetaLong']},
        })
        groups, flat = mod.load_manifest(path)
        self.assertEqual([a for a, _ in groups], [None, 'anchorKey'])
        self.assertEqual(set(flat), {'testAlpha', 'testBetaLong'})

    def test_missing_locale_rejected(self):
        texts = dict(TEXTS['testAlpha'])
        del texts['ja']
        path = self.write_manifest({'testAlpha': texts})
        with self.assertRaises(mod.L10nError):
            mod.load_manifest(path)

    def test_duplicate_key_rejected(self):
        path = self.write_manifest({
            'a': {'testAlpha': TEXTS['testAlpha']},
            'b': {'testAlpha': TEXTS['testAlpha']},
        })
        with self.assertRaises(mod.L10nError):
            mod.load_manifest(path)


class PatchTests(unittest.TestCase):
    def setUp(self):
        self.tree = TempTree()

    def tearDown(self):
        self.tree.restore()

    def apply(self, groups):
        for locale in mod.LOCALES:
            mod.patch_arb(locale, groups)
            mod.patch_messages(locale, groups)
        mod.patch_l10n(groups)

    def test_anchored_insertion(self):
        self.apply([('anchorKey', {'testAlpha': TEXTS['testAlpha']})])
        arb = (self.tree.root / 'arb' / 'intl_en.arb').read_text(encoding='utf-8')
        self.assertIn('"anchorKey"', arb)
        lines = arb.splitlines()
        anchor_at = next(i for i, l in enumerate(lines) if '"anchorKey"' in l)
        self.assertIn('testAlpha', lines[anchor_at + 1])
        msg = (self.tree.root / 'lib' / 'l10n' / 'intl' / 'messages_en.dart').read_text(encoding='utf-8')
        self.assertIn('"testAlpha"', msg)
        l10n = self.tree.l10n.read_text(encoding='utf-8')
        self.assertLess(l10n.index('String get anchorKey'), l10n.index('String get testAlpha'))
        self.assertEqual(mod.check_tree(), [])

    def test_unanchored_append_keeps_mirror(self):
        self.apply([(None, {'testAlpha': TEXTS['testAlpha'], 'testBetaLong': TEXTS['testBetaLong']})])
        arb = (self.tree.root / 'arb' / 'intl_en.arb').read_text(encoding='utf-8')
        self.assertTrue(arb.rstrip().endswith('}'))
        json.loads(arb)  # still valid
        msg = (self.tree.root / 'lib' / 'l10n' / 'intl' / 'messages_en.dart').read_text(encoding='utf-8')
        beta = msg.index('"testBetaLong"')
        alpha = msg.index('"testAlpha"')
        existing = msg.index('"existing"')
        self.assertGreater(alpha, existing)  # inserted in alphabetical slots
        self.assertGreater(beta, alpha)
        l10n = self.tree.l10n.read_text(encoding='utf-8')
        # getters follow the ARB append: after the last existing getter
        self.assertGreater(l10n.index('String get testAlpha'), l10n.index('String get existing'))
        self.assertEqual(mod.check_tree(), [])

    def test_messages_alphabetical_and_wrapped(self):
        self.apply([(None, {'testBetaLong': TEXTS['testBetaLong'], 'testAlpha': TEXTS['testAlpha']})])
        msg = (self.tree.root / 'lib' / 'l10n' / 'intl' / 'messages_en.dart').read_text(encoding='utf-8')
        self.assertLess(msg.index('"testAlpha"'), msg.index('"testBetaLong"'))
        # the long text wraps onto its own line
        self.assertIn('\n      "A deliberately long English sentence', msg)

    def test_existing_key_refused(self):
        with self.assertRaises(mod.L10nError):
            mod.guard_existing({'existing': TEXTS['testAlpha']})

    def test_crlf_tree_rejected(self):
        arb = self.tree.root / 'arb' / 'intl_en.arb'
        arb.write_bytes(arb.read_bytes().replace(b'\n', b'\r\n'))
        with self.assertRaises(mod.L10nError):
            mod.read_text(arb)

    def test_bom_rejected(self):
        arb = self.tree.root / 'arb' / 'intl_en.arb'
        arb.write_bytes(b'\xef\xbb\xbf' + arb.read_bytes())
        with self.assertRaises(mod.L10nError):
            mod.read_text(arb)

    def test_parity_break_detected(self):
        arb = self.tree.root / 'arb' / 'intl_es.arb'
        obj = json.loads(arb.read_text(encoding='utf-8'))
        del obj['existing']
        arb.write_text(json.dumps(obj), encoding='utf-8', newline='')
        problems = mod.check_tree()
        self.assertTrue(any('parity' in p for p in problems))


class RealTreeTests(unittest.TestCase):
    def test_real_tree_is_consistent(self):
        self.assertEqual(mod.check_tree(), [])

    def test_real_tree_getters_are_a_subset_of_arb(self):
        keys = set(json.loads(mod.read_text(mod.ARB_FILES['en'])))
        l10n = mod.read_text(mod.L10N_FILE)
        getters = set(mod.GETTER_RE.findall(l10n))
        # no dangling getter may point at a key the catalog does not carry
        self.assertTrue(getters <= keys, sorted(getters - keys)[:5])
        # and every generated messages map covers the whole catalog
        for locale in mod.LOCALES:
            msg = mod.read_text(mod.MESSAGES_FILES[locale])
            msg_keys = set(re.findall(r'^    "(\w+)":', msg, flags=re.M))
            self.assertEqual(msg_keys, keys, locale)


if __name__ == '__main__':
    unittest.main()