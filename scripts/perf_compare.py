#!/usr/bin/env python3
"""Compare two perf-sampling runs produced by scripts/windows_perf_sample.ps1.

Each run is named by its `<output>.metadata.json`; the CSV beside it carries
the per-sample rows. The comparison is only valid between runs taken on the
same machine profile (logical processors, memory, OS build); anything else
exits 2 instead of pretending the numbers mean something.

Thresholds, recorded so a reader can audit the verdict:
  * CPU  — regression when the current mean exceeds the baseline mean by more
           than max(20% of the baseline mean, 0.5 percentage points of machine
           CPU). The absolute floor keeps a ~0% baseline from flagging noise.
  * Memory — regression when the current mean working set exceeds the baseline
           mean by more than 15% and by more than 20 MiB absolute.

Exit codes: 0 no regression, 1 regression found, 2 runs not comparable.
"""

from __future__ import annotations

import csv
import json
import sys
from pathlib import Path
from typing import Dict, List, Optional

CPU_RELATIVE = 0.20
CPU_ABSOLUTE_FLOOR_PP = 0.5
MEM_RELATIVE = 0.15
MEM_ABSOLUTE_FLOOR_MIB = 20.0
MIB = 1024.0 * 1024.0


def load_run(metadata_path: Path) -> Dict[str, object]:
    """Read one run: its metadata and the per-component aggregates of its CSV."""
    if not metadata_path.is_file():
        raise SystemExit(f"missing metadata file: {metadata_path}")
    metadata = json.loads(metadata_path.read_text(encoding="utf-8-sig"))
    # The sampler names the metadata file <output>.metadata.json, and the CSV
    # beside it is the -Output path itself, which already ends in .csv. A run
    # recorded under an output name without the extension must still find its
    # CSV, so append .csv only when the stripped base does not carry it.
    base = metadata_path.name[: -len(".metadata.json")]
    csv_path = metadata_path.with_name(base if base.endswith(".csv") else base + ".csv")
    if not csv_path.is_file():
        raise SystemExit(f"missing CSV beside metadata: {csv_path}")

    components: Dict[str, List[Dict[str, float]]] = {}
    with csv_path.open(newline="", encoding="utf-8-sig") as handle:
        for row in csv.DictReader(handle):
            bucket = components.setdefault(row["component"], [])
            bucket.append(row)

    aggregates: Dict[str, Dict[str, float]] = {}
    for name, rows in components.items():
        cpu = [float(r["cpuPercentOfMachine"]) for r in rows if r["cpuPercentOfMachine"]]
        working = [float(r["workingSetBytes"]) for r in rows if r["workingSetBytes"]]
        private = [float(r["privateBytes"]) for r in rows if r["privateBytes"]]
        aggregates[name] = {
            "cpuMean": sum(cpu) / len(cpu) if cpu else float("nan"),
            "cpuMax": max(cpu) if cpu else float("nan"),
            "workingMean": sum(working) / len(working) if working else float("nan"),
            "workingPeak": max(working) if working else float("nan"),
            "privateMean": sum(private) / len(private) if private else float("nan"),
            "privatePeak": max(private) if private else float("nan"),
            "samples": len(rows),
        }
    return {"metadata": metadata, "aggregates": aggregates, "csv": csv_path}


def machine_profile(run: Dict[str, object]) -> Dict[str, object]:
    metadata = run["metadata"]  # type: ignore[index]
    return {
        "logicalProcessors": metadata.get("logicalProcessors"),
        "memoryBytes": metadata.get("memoryBytes"),
        "osBuild": metadata.get("osBuild"),
    }


def fmt(value: float, unit: str = "") -> str:
    if value != value:  # NaN
        return "n/a"
    return f"{value:.3g}{unit}"


def compare(baseline: Dict[str, object], current: Dict[str, object]) -> int:
    """Print the verdict table; return 0 clean, 1 regression, 2 not comparable."""
    base_meta = baseline["metadata"]  # type: ignore[index]
    cur_meta = current["metadata"]  # type: ignore[index]

    if machine_profile(baseline) != machine_profile(current):
        print("NOT COMPARABLE: machine profile differs between the runs")
        print(f"  baseline: {machine_profile(baseline)}")
        print(f"  current:  {machine_profile(current)}")
        return 2

    if base_meta.get("guiSha256") == cur_meta.get("guiSha256"):
        print("WARNING: both runs hash the same GUI executable; the comparison "
              "carries no version signal")

    print(f"baseline: {base_meta.get('version')} ({base_meta.get('commit', '')[:12]}) "
          f"scenario={base_meta.get('scenario')} binding={base_meta.get('pidBinding', 'unknown')}")
    print(f"current:  {cur_meta.get('version')} ({cur_meta.get('commit', '')[:12]}) "
          f"scenario={cur_meta.get('scenario')} binding={cur_meta.get('pidBinding', 'unknown')}")
    print()

    base_agg = baseline["aggregates"]  # type: ignore[index]
    cur_agg = current["aggregates"]  # type: ignore[index]
    order = ["GUI", "Mihomo", "Helper", "Zapret"]
    names = [n for n in order if n in base_agg or n in cur_agg]
    regressions: List[str] = []

    header = f"{'component':<10} {'cpu mean %':>18} {'cpu max %':>16} {'working set MiB':>22}"
    print(header)
    print("-" * len(header))
    for name in names:
        base = base_agg.get(name)
        cur = cur_agg.get(name)
        if base is None or cur is None:
            print(f"{name:<10} {'only in ' + ('baseline' if cur is None else 'current')!s:>18}")
            continue
        print(f"{name:<10} "
              f"{fmt(base['cpuMean']) + ' -> ' + fmt(cur['cpuMean']):>18} "
              f"{fmt(base['cpuMax']) + ' -> ' + fmt(cur['cpuMax']):>16} "
              f"{fmt(base['workingMean'] / MIB) + ' -> ' + fmt(cur['workingMean'] / MIB) + ' MiB':>22}")

        # CPU: relative to the baseline, with an absolute floor so a ~0% idle
        # baseline does not flag scheduler noise as a regression.
        base_cpu = base["cpuMean"]
        cur_cpu = cur["cpuMean"]
        if base_cpu == base_cpu and cur_cpu == cur_cpu:  # both real numbers
            threshold = max(CPU_RELATIVE * base_cpu, CPU_ABSOLUTE_FLOOR_PP)
            if cur_cpu > base_cpu + threshold:
                regressions.append(
                    f"{name} CPU mean {fmt(base_cpu)}% -> {fmt(cur_cpu)}% "
                    f"(> +{threshold:.2g} pp)")

        # Memory: relative and absolute floor together.
        base_mem = base["workingMean"]
        cur_mem = cur["workingMean"]
        if base_mem == base_mem and cur_mem == cur_mem:
            if cur_mem > base_mem * (1 + MEM_RELATIVE) and \
                    cur_mem - base_mem > MEM_ABSOLUTE_FLOOR_MIB * MIB:
                regressions.append(
                    f"{name} working set {fmt(base_mem / MIB)} MiB -> "
                    f"{fmt(cur_mem / MIB)} MiB (> +{MEM_RELATIVE:.0%})")

    print()
    if regressions:
        print("REGRESSIONS:")
        for line in regressions:
            print(f"  - {line}")
        return 1
    print("No regression against the recorded thresholds.")
    return 0


def main(argv: List[str]) -> int:
    if len(argv) != 3:
        print(__doc__)
        return 2
    baseline = load_run(Path(argv[1]))
    current = load_run(Path(argv[2]))
    return compare(baseline, current)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
