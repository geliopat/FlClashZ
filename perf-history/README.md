# Performance history

One honest reference point per entry: every file pair here is a single run of
`scripts/windows_perf_sample.ps1` against one installed build of FlClashZ,
recorded on one machine. Nothing here is a promise about other machines; the
comparison tool refuses runs taken under different machine profiles.

## Files

Each run is a pair:

- `<version>-<scenario>-<date>.csv` — one row per sample: version, commit,
  GUI sha256, scenario, workload id, sample index, elapsed seconds, component,
  pid, process start ticks, path-verification flag, CPU percent of the whole
  machine, working set and private bytes. Numbers are invariant-culture from
  the first row, so a ru-RU reader never sees `3,8141` where the parser wants
  `3.8141`.
- `<version>-<scenario>-<date>.csv.metadata.json` — the run's provenance:
  version, commit, GUI sha256 and file version, bundle path, `pidBinding`
  (`launched-by-script` when `-Launch` started the GUI, so the pid-to-
  executable link is proven by construction), machine profile (logical
  processors, memory bytes, OS build), duration, sample count, read failures
  and the list of components actually sampled.

## Recording a run

From the repository root, against an installed bundle, with the GUI started by
the sampler itself:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/windows_perf_sample.ps1 `
  -Version '1.3.2-dev' `
  -Commit '<40-hex commit of the installed build>' `
  -Scenario 'idle-launch' `
  -Output 'perf-history\v1.3.2-dev-idle-launch-<yyyy-MM-dd>.csv' `
  -Seconds 120 -IntervalMs 1000 `
  -BundleDir 'C:\Program Files\FlClashZ' -Launch
```

The app must be closed before the run: the sampler needs the data-directory
lock, and `-Launch` starts the GUI itself so the sampled pid is bound to the
hashed executable.

## Comparing runs

```powershell
python scripts/perf_compare.py <baseline>.csv.metadata.json <current>.csv.metadata.json
```

The tool accepts both naming conventions for the metadata path: the sampler's
`<output>.csv.metadata.json` (CSV beside it, same base) and a plain
`<base>.metadata.json` (CSV at `<base>.csv`). Recorded thresholds:

- **CPU** — regression when the current mean exceeds the baseline mean by more
  than `max(20% of the baseline mean, 0.5 percentage points of machine CPU)`.
  The absolute floor keeps a near-zero idle baseline from flagging scheduler
  noise.
- **Memory** — regression when the current mean working set exceeds the
  baseline mean by more than 15% **and** by more than 20 MiB absolute.

Exit codes: `0` no regression, `1` regression found, `2` runs not comparable
(different machine profile). Keep the scenario and the component coverage
identical between the two runs of a comparison; the metadata's `components`
list says what a run actually covers.

## Entries

### v1.3.2-dev idle-launch, 2026-12-07

The first entry, and the reference point for everything that follows.

- Build: `1.3.2-dev+2026120501`, tag commit `38cfd7b27a90c17d42132a16b263b084afa50716`,
  installed at `C:\Program Files\FlClashZ`, GUI sha256
  `954A1B2756CD2E73F8A54AFD074F1BD57B857295BAE1C19D28DF57FD719DE845`.
- Run: `-Launch`, pid 9096 bound by construction (`processPathVerified: true`,
  `pidBinding: launched-by-script`), 120 s at 1 s intervals, 119 samples,
  zero read failures.
- GUI component: CPU mean 0.624% of the machine, peak 8.11% (the launch spike
  in the first seconds); working set 4.9 MiB at the first row, 175.3 MiB peak,
  167 MiB mean once the UI settled.
- Coverage caveat, recorded honestly: the run carries the **GUI component
  only**. The freshly launched GUI did not bring up Mihomo, the Helper service
  or Zapret inside the sampling window, and the sampler listed them as not
  sampled. A future run meant to be compared against this one must either keep
  the same GUI-only coverage or re-record the baseline with the full component
  set; mixing the two coverages would compare different things.
- Machine profile (comparisons are valid only under this profile): AMD Ryzen 5
  7600X 6-Core, 12 logical processors, 33944973312 memory bytes, Windows 11
  Pro Insider Preview, OS build 26340.