#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
本地查询/筛选工具 —— 基于已抓取的 records_all.json

用法示例：
  # 查询玩家 schweiziske 的 Normal 记录（时间 21~22 秒）
  python query_records.py --player schweiziske --style Normal --min-time 21 --max-time 22

  # 只查某个 SteamID
  python query_records.py --uid STEAM_0:1:174688037 --style Normal

  # 导出为 CSV
  python query_records.py --player schweiziske --style Normal --min-time 21 --max-time 22 --csv out.csv

  # 列出全部样式名
  python query_records.py --list-styles

说明：
  --min-time / --max-time 单位为秒；支持 mm:ss.xxx 格式（如 1:30.5）
  匹配玩家名时不区分大小写、支持部分匹配。
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import sys
from typing import Optional

RECORD_FIELDS = [
    "uid", "player", "map", "style", "styleName",
    "time", "timeDisplay", "points", "pointsDisplay", "date", "dateTimestamp",
]


def load_records(data_dir: str) -> list[dict]:
    fp = os.path.join(data_dir, "records_all.json")
    if not os.path.exists(fp):
        raise SystemExit(f"未找到 {fp}。请先运行: python scrape_lb.py --records")
    with open(fp, "r", encoding="utf-8") as f:
        return json.load(f)["records"]


def parse_time(raw: str) -> Optional[float]:
    """解析 '21.125' / '21.125s' / '1:30.5' -> 秒"""
    raw = raw.strip().lower()
    if raw.endswith("s"):
        raw = raw[:-1]
    if ":" in raw:
        m, s = raw.split(":", 1)
        try:
            return int(m) * 60 + float(s)
        except ValueError:
            return None
    try:
        return float(raw)
    except ValueError:
        return None


def match_time(secs: float, min_t: Optional[float], max_t: Optional[float]) -> bool:
    if min_t is not None and secs < min_t:
        return False
    if max_t is not None and secs > max_t:
        return False
    return True


def query(records: list[dict], args) -> list[dict]:
    results = []
    for r in records:
        if args.uid and r["uid"] != args.uid:
            continue
        if args.player and args.player.lower() not in r["player"].lower():
            continue
        if args.style and r["styleName"].lower() != args.style.lower():
            continue
        if args.map and r["map"].lower() != args.map.lower():
            continue
        if (args.min_time is not None or args.max_time is not None):
            secs = r["time"]
            if not match_time(secs, args.min_time, args.max_time):
                continue
        results.append(r)
    return results


def print_table(results: list[dict], limit: Optional[int] = 100) -> None:
    shown = results[:limit] if limit else results
    header = f"{'排名':<5}{'玩家':<22}{'地图':<26}{'样式':<10}{'时间':<12}{'积分':<10}{'日期'}"
    print(header)
    print("-" * len(header))
    for i, r in enumerate(shown, 1):
        print(f"{i:<5}{r['player'][:20]:<22}{r['map']:<26}{r['styleName']:<10}"
              f"{r['timeDisplay']:<12}{r['pointsDisplay']:<10}{r['date']}")
    if len(results) > len(shown):
        print(f"... 共 {len(results)} 条，仅显示前 {len(shown)} 条（加 --all 显示全部）")


def export_csv(results: list[dict], path: str) -> None:
    rows = [{k: r.get(k, "") for k in RECORD_FIELDS} for r in results]
    with open(path, "w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=RECORD_FIELDS)
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    parser = argparse.ArgumentParser(description="本地查询 lb.luna.blue 记录")
    parser.add_argument("--uid", help="精确 SteamID，如 STEAM_0:1:174688037")
    parser.add_argument("--player", help="玩家名（不区分大小写，支持部分匹配）")
    parser.add_argument("--style", help="样式名，如 Normal / Legit / Stamina / Scroll")
    parser.add_argument("--map", help="地图名，如 bhop_lemon")
    parser.add_argument("--min-time", type=parse_time, help="最小时间（秒或 mm:ss.xxx）")
    parser.add_argument("--max-time", type=parse_time, help="最大时间（秒或 mm:ss.xxx）")
    parser.add_argument("--csv", help="导出到 CSV 文件路径")
    parser.add_argument("--all", action="store_true", help="显示全部结果（默认最多 100 条）")
    parser.add_argument("--list-styles", action="store_true", help="列出所有样式名")
    parser.add_argument("--list-maps", action="store_true", help="列出所有地图名")
    parser.add_argument("--out", default="data", help="数据目录（默认 data）")
    args = parser.parse_args()

    data_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), args.out)
    records = load_records(data_dir)

    if args.list_styles:
        styles = sorted({r["styleName"] for r in records})
        print("样式:", ", ".join(styles))
        return
    if args.list_maps:
        maps = sorted({r["map"] for r in records})
        print(f"地图（共 {len(maps)} 张）:")
        for m in maps:
            print(" ", m)
        return

    results = query(records, args)
    if args.csv:
        export_csv(results, args.csv)
        print(f"已导出 {len(results)} 条 -> {args.csv}")
    else:
        print(f"命中 {len(results)} 条记录：")
        print_table(results, None if args.all else 100)


if __name__ == "__main__":
    main()
