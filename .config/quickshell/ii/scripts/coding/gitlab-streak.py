#!/usr/bin/env python3
"""Fetch GitLab contribution calendar and compute streak statistics."""

from __future__ import annotations

import datetime
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path


def resolve_default_username() -> str:
    try:
        res = subprocess.run(
            ["glab", "api", "user", "--jq", ".username"],
            capture_output=True,
            text=True,
            timeout=4,
            check=False,
        )
        name = res.stdout.strip()
        if res.returncode == 0 and name:
            return name
    except Exception:
        pass
    try:
        res = subprocess.run(
            ["git", "config", "--global", "user.name"],
            capture_output=True,
            text=True,
            timeout=2,
            check=False,
        )
        name = res.stdout.strip()
        if name:
            return name
    except Exception:
        pass
    return "SulthanAndyno"


def level_for_count(count: int, max_count: int) -> int:
    if count <= 0:
        return 0
    if max_count <= 4:
        return min(4, count)
    ratio = count / max_count
    if ratio <= 0.25:
        return 1
    if ratio <= 0.50:
        return 2
    if ratio <= 0.75:
        return 3
    return 4


def build_weeks_from_counts(day_counts: dict[datetime.date, int]) -> tuple[int, list[list[dict]]]:
    today = datetime.date.today()
    start_raw = today - datetime.timedelta(days=364)
    # Align grid start to Sunday (weekday() == 6) to match Sun..Sat rows
    days_since_sunday = (start_raw.weekday() + 1) % 7
    grid_start = start_raw - datetime.timedelta(days=days_since_sunday)

    max_count = max((c for d, c in day_counts.items() if d >= start_raw and c > 0), default=0)
    total_year = sum(c for d, c in day_counts.items() if start_raw <= d <= today)

    weeks: list[list[dict]] = []
    current_week: list[dict] = []
    cursor = grid_start
    while cursor <= today:
        count = day_counts.get(cursor, 0)
        current_week.append(
            {
                "date": cursor.isoformat(),
                "count": count,
                "level": level_for_count(count, max_count),
            }
        )
        if len(current_week) == 7:
            weeks.append(current_week)
            current_week = []
        cursor += datetime.timedelta(days=1)

    if current_week:
        weeks.append(current_week)

    return total_year, weeks


def fetch_via_glab(username: str) -> tuple[str, int, list[list[dict]]] | None:
    """Fetch authenticated user events via glab CLI (includes private repos)."""
    today = datetime.date.today()
    after_date = (today - datetime.timedelta(days=370)).isoformat()
    day_counts: dict[datetime.date, int] = {}
    resolved_user = username

    try:
        # Confirm authenticated user matches or resolve actual username
        u_res = subprocess.run(
            ["glab", "api", "user"],
            capture_output=True,
            text=True,
            timeout=6,
            check=False,
        )
        if u_res.returncode != 0 or not u_res.stdout.strip():
            return None
        user_info = json.loads(u_res.stdout)
        auth_username = user_info.get("username") or username
        if username.lower() != auth_username.lower():
            # Different username requested; let public calendar handle it
            return None
        resolved_user = auth_username

        for page in range(1, 15):
            res = subprocess.run(
                ["glab", "api", f"events?after={after_date}&per_page=100&page={page}"],
                capture_output=True,
                text=True,
                timeout=10,
                check=False,
            )
            if res.returncode != 0 or not res.stdout.strip():
                break
            events = json.loads(res.stdout)
            if not isinstance(events, list) or not events:
                break
            for ev in events:
                created_at = ev.get("created_at")
                if not created_at:
                    continue
                try:
                    dt_utc = datetime.datetime.fromisoformat(created_at.replace("Z", "+00:00"))
                    local_day = dt_utc.astimezone().date()
                except ValueError:
                    continue
                # Count push commits when available, else 1 contribution per event
                push_data = ev.get("push_data")
                weight = int(push_data.get("commit_count", 1)) if isinstance(push_data, dict) else 1
                day_counts[local_day] = day_counts.get(local_day, 0) + max(1, weight)
            if len(events) < 100:
                break
    except Exception:
        return None

    total_year, weeks = build_weeks_from_counts(day_counts)
    return resolved_user, total_year, weeks


def fetch_via_calendar_json(username: str) -> tuple[str, int, list[list[dict]]] | None:
    """Fallback public GitLab calendar JSON endpoint."""
    url = f"https://gitlab.com/users/{username}/calendar.json"
    req = urllib.request.Request(url, headers={"User-Agent": "quickshell-gitlab-streak/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=12) as resp:
            raw = resp.read().decode("utf-8", errors="replace")
        data = json.loads(raw)
        if not isinstance(data, dict) or not data:
            return None
    except (urllib.error.URLError, TimeoutError, OSError, json.JSONDecodeError):
        return None

    day_counts: dict[datetime.date, int] = {}
    for date_str, count in data.items():
        try:
            day_counts[datetime.date.fromisoformat(date_str)] = int(count)
        except (ValueError, TypeError):
            continue

    total_year, weeks = build_weeks_from_counts(day_counts)
    return username, total_year, weeks


def compute_stats(weeks: list[list[dict]], weeks_shown: int) -> dict:
    today = datetime.date.today()
    today_iso = today.isoformat()

    day_map: dict[datetime.date, int] = {}
    for week in weeks:
        for day in week:
            dt = datetime.date.fromisoformat(day["date"])
            if dt <= today:
                day_map[dt] = int(day.get("count", 0))

    today_count = day_map.get(today, 0)

    longest_streak = 0
    running = 0
    for dt in sorted(day_map.keys()):
        if day_map[dt] > 0:
            running += 1
            if running > longest_streak:
                longest_streak = running
        else:
            running = 0

    cursor = today if today_count > 0 else (today - datetime.timedelta(days=1))
    current_streak = 0
    while day_map.get(cursor, 0) > 0:
        current_streak += 1
        cursor -= datetime.timedelta(days=1)

    sliced_weeks = weeks[-weeks_shown:] if len(weeks) > weeks_shown else weeks

    month_labels: list[str] = []
    prev_month = ""
    for idx, week in enumerate(sliced_weeks):
        if not week:
            month_labels.append("")
            continue
        dt = datetime.date.fromisoformat(week[0]["date"])
        month_name = dt.strftime("%b")
        if month_name != prev_month and (idx > 0 or dt.day <= 7):
            month_labels.append(month_name)
            prev_month = month_name
        else:
            if not prev_month:
                prev_month = month_name
            month_labels.append("")

    return {
        "todayDate": today_iso,
        "todayCount": today_count,
        "todayDone": today_count > 0,
        "currentStreak": current_streak,
        "longestStreak": longest_streak,
        "weeks": sliced_weeks,
        "monthLabels": month_labels,
    }


def main() -> int:
    username = sys.argv[1].strip() if len(sys.argv) > 1 and sys.argv[1].strip() else resolve_default_username()
    try:
        weeks_shown = max(4, min(52, int(sys.argv[2]))) if len(sys.argv) > 2 else 20
    except ValueError:
        weeks_shown = 20

    cache_dir = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "quickshell"
    cache_dir.mkdir(parents=True, exist_ok=True)
    safe_user = re.sub(r"[^A-Za-z0-9._-]", "_", username)
    cache_file = cache_dir / f"gitlab-streak-{safe_user}.json"

    fetched = fetch_via_glab(username) or fetch_via_calendar_json(username)
    now_str = datetime.datetime.now().strftime("%H:%M")

    if fetched is not None:
        resolved_user, total_year, all_weeks = fetched
        raw_payload = {
            "username": resolved_user,
            "totalYear": total_year,
            "allWeeks": all_weeks,
            "updatedAt": now_str,
        }
        try:
            cache_file.write_text(json.dumps(raw_payload), encoding="utf-8")
        except OSError:
            pass
        stats = compute_stats(all_weeks, weeks_shown)
        output = {
            "username": resolved_user,
            "totalYear": total_year,
            "updatedAt": now_str,
            "cached": False,
            **stats,
        }
        print(json.dumps(output))
        return 0

    if cache_file.exists():
        try:
            cached = json.loads(cache_file.read_text(encoding="utf-8"))
            all_weeks = cached.get("allWeeks", [])
            stats = compute_stats(all_weeks, weeks_shown)
            output = {
                "username": cached.get("username", username),
                "totalYear": int(cached.get("totalYear", 0)),
                "updatedAt": cached.get("updatedAt", "--:--"),
                "cached": True,
                **stats,
            }
            print(json.dumps(output))
            return 0
        except Exception:
            pass

    print(json.dumps({"username": username, "error": "Unable to fetch GitLab contributions", "weeks": []}))
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
