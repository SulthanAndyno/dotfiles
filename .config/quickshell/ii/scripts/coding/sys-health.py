#!/usr/bin/env python3
"""Lightweight accurate Arch system telemetry (matching free/btop/sysfs) for Quickshell."""

from __future__ import annotations

import json
import os
import subprocess
from pathlib import Path


def read_meminfo() -> dict[str, int]:
    info: dict[str, int] = {}
    for line in Path("/proc/meminfo").read_text(encoding="utf-8").splitlines():
        parts = line.split(":")
        if len(parts) == 2:
            val = parts[1].strip().split()[0]
            try:
                info[parts[0]] = int(val)
            except ValueError:
                pass
    return info


def read_swaps() -> tuple[float, float, float, float]:
    zram_used_mb = 0.0
    zram_total_mb = 0.0
    disk_used_mb = 0.0
    disk_total_mb = 0.0
    lines = Path("/proc/swaps").read_text(encoding="utf-8").splitlines()[1:]
    for line in lines:
        cols = line.split()
        if len(cols) < 4:
            continue
        name, size_kb, used_kb = cols[0], int(cols[2]), int(cols[3])
        if "zram" in name:
            zram_total_mb += size_kb / 1024.0
            zram_used_mb += used_kb / 1024.0
        else:
            disk_total_mb += size_kb / 1024.0
            disk_used_mb += used_kb / 1024.0
    return zram_used_mb, zram_total_mb, disk_used_mb, disk_total_mb


def read_cpu_temp() -> int:
    for hwmon in Path("/sys/class/hwmon").glob("hwmon*"):
        name_file = hwmon / "name"
        if name_file.exists() and name_file.read_text(encoding="utf-8").strip() == "k10temp":
            temp_file = hwmon / "temp1_input"
            if temp_file.exists():
                try:
                    return round(int(temp_file.read_text(encoding="utf-8").strip()) / 1000)
                except ValueError:
                    pass
    return 0


def read_d3cold() -> str:
    status_path = Path("/sys/bus/pci/devices/0000:01:00.0/power/runtime_status")
    if status_path.exists():
        return status_path.read_text(encoding="utf-8").strip()
    return "unknown"


def read_power_profile() -> str:
    try:
        res = subprocess.run(["powerprofilesctl", "get"], capture_output=True, text=True, timeout=1, check=False)
        if res.returncode == 0 and res.stdout.strip():
            return res.stdout.strip()
    except Exception:
        pass
    return "unknown"


def main() -> int:
    mem = read_meminfo()
    total_kb = mem.get("MemTotal", 0)
    avail_kb = mem.get("MemAvailable", mem.get("MemFree", 0))
    used_kb = max(0, total_kb - avail_kb)

    zram_used, zram_total, disk_swap_used, disk_swap_total = read_swaps()

    st = os.statvfs("/")
    disk_total_gb = (st.f_blocks * st.f_frsize) / (1024 ** 3)
    disk_avail_gb = (st.f_bavail * st.f_frsize) / (1024 ** 3)
    disk_used_gb = max(0.0, disk_total_gb - disk_avail_gb)
    disk_pct = round((disk_used_gb / disk_total_gb) * 100) if disk_total_gb > 0 else 0

    payload = {
        "memUsedGb": round(used_kb / (1024 ** 2), 1),
        "memTotalGb": round(total_kb / (1024 ** 2), 1),
        "memPct": round((used_kb / total_kb) * 100) if total_kb > 0 else 0,
        "zramUsedGb": round(zram_used / 1024.0, 1),
        "zramTotalGb": round(zram_total / 1024.0, 1),
        "swapFileUsedGb": round(disk_swap_used / 1024.0, 1),
        "swapFileTotalGb": round(disk_swap_total / 1024.0, 1),
        "rootUsedGb": round(disk_used_gb, 1),
        "rootAvailGb": round(disk_avail_gb, 1),
        "rootTotalGb": round(disk_total_gb, 1),
        "rootPct": disk_pct,
        "cpuTemp": read_cpu_temp(),
        "gpuPower": read_d3cold(),
        "powerProfile": read_power_profile(),
    }
    print(json.dumps(payload))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
