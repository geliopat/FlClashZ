# FlClashZ 1.3.2-dev — Windows acceptance checklist (2026-12-06)

Base: published Stable `1.2.1`. Target: `1.3.2-dev` (pubspec `1.3.2-dev+2026120501`), already installed on this machine. This branch is for the next Dev version only; Stable requires separate approval. Kernel baseline: Z6 is inherited unchanged, no kernel change, rebuild or test is in scope.

The previous round's 179-item record was written to this path and is preserved in git history at commit `1d530926`; this document starts from scratch on the installed `v1.3.2-dev`.

## Mandatory acceptance principle
Before acceptance, audit current client APIs and Windows behavior; remove obsolete and duplicate controls/code, retain minimal safe legacy-input compatibility, place supported new functions in their proper sections, and verify actual effective configuration. Run only the smallest targeted tests that directly cover changed client code. Run Go/Rust tests only if those sources are changed. Do not build or publish a Dev release without authorization.
Follow the permanent [obsolete-functionality and UI integration principles](core-integration-plan.md#permanent-development-principles--obsolete-functionality-user-approved).

## Status vocabulary
- `implementation` — yes / partial / no.
- `targeted CI` — passed / partial / not confirmed / not run. A green is confirmed by job name and step names, never by run status alone. A skipped or missing job is not a pass.
- `manual Windows` — checked-and-accepted / checked, defect confirmed / recheck required / not confirmed / N/A.
- Silence is not acceptance. Items are appended at the end; renumbering is not allowed. No SHA, run id, digest, job name or step name is written here unless it was read back from the host or the working tree.

## Round baseline, measured 2026-12-06
- Branch `fix/interface-settings`, remote tip `e863b252f8c909a6461c0d6cd27a7842486605e9`. `pubspec.yaml` line 4: `version: 1.3.2-dev+2026120501`.
- Published prerelease `v1.3.2-dev`: release id `470592173`, tag target `38cfd7b27a90c17d42132a16b263b084afa50716` (tag object type `commit`, same SHA), `draft: false`, `prerelease: true`, author `geliopat`, published `2026-12-05T19:18:11Z`, five assets, uploader `geliopat`: `FlClashZ-windows-amd64.zip` `873c1c5c9fb2315442e9742ca00fceccbfa135843c54874645bf6838b527a2ef`, `FlClashZ-windows-amd64-setup.exe` `1c55de9271dc1162cae0f52e916f7a828bbeec3bdd6b568c689f6db3f8a049cd`, `FlClashZ-windows-amd64.zip.sha256` `9ed57a4bd991ee8a2143d741f4f82bb1df641bbf45ba3433c5063c14fc2ffd61`, `FlClashZ-windows-amd64-setup.exe.sha256` `1bbf37dc2a7d0482898ca92c8d00e144a7b5ce427bc8bf8df551efac11dbe4a7`, `manifest.json` `6af912e718ce139c2776cc42917c431fe7ef9354561d8c22c762db77a750615c`.
- Candidate chain: run `47552788031` at `38cfd7b27a90c17d42132a16b263b084afa50716`, artifact `FlClashZ-1.3.2-dev-Windows-amd64-candidate` id `15946369188`, digest `cc51d1fb26453658906ec88a3b831d4f3ad77edf07fbebcf3c04c25a9ca15c92`, 109388290 bytes. Preflight run `47554470946` at `e1f08b7870c53db4b7d31925827ca47335188a6d`: job `manifest` success, job `authenticode` failure, which is the standing unsigned-PE policy the publisher asserts; signed manifest artifact `15946948386`, digest `ef941f57c6ed51784f79dcd4479a8899a4ff72cf3c43b6b0a2262278abb7aff7`.
- Publisher run `47558757622` at `e863b252f8c909a6461c0d6cd27a7842486605e9`, job `publish`, steps `Confirm exact successful candidate and signed manifest job`, `Download original candidate and already signed manifest`, `Independently verify signed assets and unchanged Z6`, `Create immutable Dev prerelease draft`, `Check draft and publish without changing Latest`, `Confirm published Dev and preserved Stable` all green.
- Latest release is still Stable `v1.2.1`, id `463888900`, `draft: false`, `prerelease: false`.
- Installed build `C:\Program Files\FlClashZ`: `FlClashZ.exe` FileVersion and ProductVersion `1.3.2-dev+2026120501`; `FlClashCore.exe` 71412224 bytes, sha256 `011696b9b9d13bf6eda352036859f63fb81d7558aecd2ef21b67bd0e8c607563`, equal to the pinned `CORE_SHA` in `.github/workflows/dev-windows-candidate.yml:62`.
- Your acceptance statement (2026-12-06): the installed `v1.3.2-dev` works completely. That closes the manual Windows row for everything this version carries.

## Items

- [x] **CLOSED** — Release chain for `v1.3.2-dev`. Status: implementation yes — candidate, preflight and publisher are all pinned to this round's provenance and the publisher names the API answer it gets instead of dying in silence; targeted CI passed — run `47558757622`, job `publish`, the six steps listed in the baseline above, with the earlier credential refusals recorded in `dev-release-publish.yml` comments; manual Windows checked-and-accepted — the build is installed and reported working.

- [ ] **OPEN** — Installed-build identity is not recorded by the app. Nothing on the machine ties an installation to a release: the check has to be done by hand every round (FileVersion versus `pubspec.yaml`, core sha256 versus pinned `CORE_SHA`). Status: implementation no; targeted CI not run; manual Windows checked — measured 2026-12-06 with the values in the baseline, and accepted for this round.

- [ ] **OPEN** — Inline bilingual labels bypass the localization catalog. `lib/views/zapret_logs.dart`, `lib/views/traffic_statistics.dart`, `lib/views/theme.dart`, `lib/views/tools.dart` and `lib/providers/app_diagnostics.dart` paint strings with inline `languageCode == 'ru' ? … : …` ternaries, so those strings are absent from `arb/intl_*.arb` and from the seven generated `l10n/intl/messages_*.dart`; `test/l10n/localization_contract_test.dart` only compares catalog keys across locales and cannot see them. Status: implementation no; targeted CI not run; manual Windows not confirmed.

- [ ] **OPEN** — Clear control exists only on the live log tab. `lib/views/zapret_logs.dart:388` guards the clear icon button with `if (_tab == 0)`, so the journal tab offers refresh, folder and copy but no clear; whether that is intended per tab has not been decided. Status: implementation no; targeted CI not run; manual Windows not confirmed.

- [ ] **OPEN** — Core-side ordering is not re-verified on this branch. No Go or Rust job runs on `fix/interface-settings`, so any group or provider order claim in shipped Dart rests on the inherited kernel behaviour alone. Status: implementation no; targeted CI not run; manual Windows not confirmed.

- [ ] **OPEN** — No real-machine render or performance evidence. `scripts/windows_perf_sample.ps1` needs a live GUI PID and nothing has been sampled; visual fit at the installed DPI and display scale is accepted only by your overall statement, not by measurement. Status: implementation partial — the sampler exists; targeted CI not run; manual Windows not confirmed.

## New reports append below this line
