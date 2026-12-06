import pathlib
import re
import unittest
from flclashz_sync_components import (
    SOURCES, merge_bytes, ps_value, require_catalog_review, semver,
    stable_semver, update_engine,
)

REPO = pathlib.Path(__file__).resolve().parents[1]


class SyncTests(unittest.TestCase):
    def test_semver(self):
        self.assertLess(semver("v1.9.9"), semver("1.10.0"))
        # The pin the tree carries is a pre-release, so it has to be orderable
        # against the stable tag it advances to; what stays rejected is a
        # pre-release *release* being pinned.
        self.assertLess(semver("2.0.0-rc2"), semver("2.0.0"))
        self.assertEqual(stable_semver("2.0.0"), (2, 0, 0, 0))
        with self.assertRaises(ValueError):
            stable_semver("v1.2.3-rc1")
        with self.assertRaises(ValueError):
            semver("2.0")

    def test_merge_preserves_independent_local_patch(self):
        self.assertEqual(merge_bytes(
            b"a\nb\nc\nd\ne\n", b"local\nb\nc\nd\ne\n",
            b"a\nb\nc\nd\nupstream\n", "strategy.lua"),
            b"local\nb\nc\nd\nupstream\n")

    def test_conflict_is_not_overwritten(self):
        with self.assertRaises(ValueError):
            merge_bytes(b"old\n", b"local\n", b"upstream\n", "strategy.lua")
        with self.assertRaises(ValueError):
            merge_bytes(b"old\n", b"local\n", None, "strategy.lua")

    def test_new_and_removed_files(self):
        self.assertEqual(merge_bytes(None, None, b"new", "new.lua"), b"new")
        self.assertIsNone(merge_bytes(b"old", b"old", None, "old.lua"))

    def test_existing_lua_changes_do_not_require_catalog_rewrite(self):
        require_catalog_review(
            {"zapret-lib.lua": b"old", "imported/kinlay0/README.md": b"old"},
            {"zapret-lib.lua": b"new", "imported/kinlay0/README.md": b"new"},
        )

    def test_catalog_must_match_updated_bat_sources(self):
        path = "imported/kinlay0/example.bat"
        for old, new in [
            ({path: b"old"}, {path: b"new"}),
            ({}, {path: b"new"}),
            ({path: b"old"}, {}),
            ({"imported/kinlay0/translate.py": b"old"},
             {"imported/kinlay0/translate.py": b"new"}),
        ]:
            with self.subTest(old=old, new=new):
                with self.assertRaisesRegex(ValueError, "catalog requires adaptation"):
                    require_catalog_review(old, new)

    def test_added_or_removed_lua_requires_catalog_review(self):
        path = "zapret-new.lua"
        for old, new in [({}, {path: b"new"}), ({path: b"old"}, {})]:
            with self.assertRaises(ValueError):
                require_catalog_review(old, new)

    def test_release_pin(self):
        old = ('$FlowsealUrl = "https://github.com/Flowseal/zapret-discord-youtube/releases/download/2.0.0-rc2/zapret-discord-youtube-2.0.0-rc2.zip"\n'
               '$FlowsealSha256 = "' + 'a' * 64 + '"\n'
               'Get-PinnedArchive -Url $FlowsealUrl -Label "Flowseal 2.0.0-rc2"\n')
        versions = "  'Flowseal 2': '2.0.0-rc2',\n"
        release = {"tag_name": "2.0.0", "draft": False, "prerelease": False,
                   "assets": [{"name": "zapret-discord-youtube-2.0.0.zip", "size": 10,
                               "digest": "sha256:" + "b" * 64,
                               "browser_download_url": "https://github.com/Flowseal/zapret-discord-youtube/releases/download/2.0.0/zapret-discord-youtube-2.0.0.zip"}]}
        setup, new, _ = update_engine(old, versions, "Flowseal", release)
        self.assertIn("2.0.0.zip", setup)
        self.assertIn("b" * 64, setup)
        self.assertIn('-Label "Flowseal 2.0.0"', setup)
        self.assertIn("'Flowseal 2': '2.0.0',", new)
        release["assets"][0]["digest"] = None
        with self.assertRaises(ValueError):
            update_engine(old, versions, "Flowseal", release)

    def test_same_version_changed_digest_blocks(self):
        old = ('$FlowsealUrl = "https://github.com/Flowseal/zapret-discord-youtube/releases/download/1.10.4/zapret-discord-youtube-1.10.4.zip"\n'
               '$FlowsealSha256 = "' + 'a' * 64 + '"\n')
        versions = "  'Flowseal 2': '1.10.4',\n"
        release = {"tag_name": "1.10.4", "assets": [{"name": "zapret-discord-youtube-1.10.4.zip",
                   "size": 10, "digest": "sha256:" + "b" * 64,
                   "browser_download_url": "https://github.com/Flowseal/zapret-discord-youtube/releases/download/1.10.4/zapret-discord-youtube-1.10.4.zip"}]}
        with self.assertRaises(ValueError):
            update_engine(old, versions, "Flowseal", release)

    def test_the_tool_reads_the_pins_the_tree_actually_has(self):
        """`059d747f` renamed the pins and left one engine.

        The tool still listed a `Zapret2` engine with `$Zapret2Url`/
        `$Zapret2Sha256` pins the setup script no longer defines and looked for
        a `'Flowseal'` version key the metadata does not carry, so every run of
        `flclashz-upstream-sync.yml` reported BLOCKED for both components
        instead of advancing either. This reads the real tree so the next
        rename cannot strand the tool again.
        """
        setup = (REPO / "scripts/setup_zapret.ps1").read_text(encoding="utf-8")
        versions = (REPO / "lib/providers/zapret_components.dart").read_text(
            encoding="utf-8"
        )
        self.assertEqual(list(SOURCES), ["Flowseal"])
        for source in SOURCES.values():
            self.assertNotIn("Zapret2", source["repo"])
            self.assertRegex(ps_value(setup, source["sha256"]), r"^[0-9a-f]{64}$")
            url = ps_value(setup, source["url"])
            self.assertEqual(len(re.findall(source["staged"], setup)), 1)
            current = re.findall(
                rf"(?m)^  '{re.escape(source['version'])}': '([^']+)',$", versions
            )
            self.assertEqual(len(current), 1)
            # The staged URL, the displayed version and the version shown to
            # the user are one fact written in three places.
            self.assertIn(f"/releases/download/{current[0]}/", url)
            semver(current[0])


if __name__ == "__main__":
    unittest.main()
