#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
lb.luna.blue (GMOD BunnyHop 排行榜) 数据爬虫

可抓取三类数据：
  1. 全量记录  /api/records          (约 19787 条, 分页 limit=100)
  2. 单图数据  /api/maps/{map}       (地图摘要 + 各样式排行)
  3. 单玩家    /api/players/{uid}    (玩家摘要 + 最多 250 行记录)

用法示例：
  python scrape_lb.py --records                 # 只爬全量记录
  python scrape_lb.py --all                     # 全量记录 + 所有地图 + 所有玩家
  python scrape_lb.py --maps bhop_lemon         # 爬单张地图
  python scrape_lb.py --player STEAM_0:1:174688037   # 爬单个玩家
  python scrape_lb.py --delay 0.3 --resume      # 自定义间隔 + 断点续爬

输出目录（默认 data/）：
  records_all.json / records_all.csv            全量记录
  maps_raw/{map}.json                           每张地图
  players_raw/{uid_safe}.json                   每个玩家
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import re
import sys
import time
from datetime import datetime
from typing import Any, Iterable

import requests

BASE = "https://lb.luna.blue"
HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    ),
    "Accept": "application/json, text/plain, */*",
    "Accept-Language": "zh-CN,zh;q=0.9,en;q=0.8",
}

RECORD_FIELDS = [
    "uid", "player", "map", "style", "styleName",
    "time", "timeDisplay", "points", "pointsDisplay", "date", "dateTimestamp",
]


def log(msg: str) -> None:
    ts = datetime.now().strftime("%H:%M:%S")
    print(f"[{ts}] {msg}", flush=True)


def fetch_json(session: requests.Session, url: str, retries: int = 6, delay: float = 0.3) -> dict:
    """带重试与退避的 JSON 抓取。遇到 429/5xx 自动重试。"""
    for attempt in range(1, retries + 1):
        try:
            r = session.get(url, headers=HEADERS, timeout=30)
            if r.status_code == 200:
                j = r.json()
                if isinstance(j, dict) and j.get("ok") is False:
                    raise RuntimeError(f"API 返回 ok=false: {j}")
                return j.get("data", j)
            if r.status_code in (429, 500, 502, 503, 504):
                wait = delay * attempt * 2
                log(f"  服务器状态 {r.status_code}，{wait:.1f}s 后重试 ({attempt}/{retries})")
                time.sleep(wait)
                continue
            r.raise_for_status()
        except (requests.RequestException, ValueError) as exc:
            if attempt == retries:
                raise RuntimeError(f"抓取失败 {url}: {exc}") from exc
            wait = delay * attempt * 2
            log(f"  请求异常 {exc}，{wait:.1f}s 后重试 ({attempt}/{retries})")
            time.sleep(wait)
    raise RuntimeError(f"重试耗尽: {url}")


# ---------------------------------------------------------------- records
def crawl_records(session: requests.Session, data_dir: str, delay: float, resume: bool,
                  limit: int = 100) -> list[dict]:
    raw_dir = os.path.join(data_dir, "records_raw")
    os.makedirs(raw_dir, exist_ok=True)

    first = fetch_json(session, f"{BASE}/api/records?page=1&limit={limit}")
    total = first["total"]
    page_count = first["pageCount"]
    log(f"[records] 总量 {total}，共 {page_count} 页（每页 {limit}）")

    records: list[dict] = []
    for page in range(1, page_count + 1):
        fp = os.path.join(raw_dir, f"records_p{page}.json")
        if resume and os.path.exists(fp):
            with open(fp, "r", encoding="utf-8") as f:
                batch = json.load(f)
            records.extend(batch)
            log(f"[records] 第 {page}/{page_count} 页（缓存）")
            continue
        data = fetch_json(session, f"{BASE}/api/records?page={page}&limit={limit}")
        batch = data["records"]
        with open(fp, "w", encoding="utf-8") as f:
            json.dump(batch, f, ensure_ascii=False)
        records.extend(batch)
        log(f"[records] 第 {page}/{page_count} 页抓取 {len(batch)} 条")
        if delay:
            time.sleep(delay)

    # 去重（同一记录可能出现在多页？稳妥起见按关键字段去重）
    seen: set[tuple] = set()
    uniq: list[dict] = []
    for rec in records:
        key = (rec["uid"], rec["map"], rec["styleName"], rec["time"], rec["dateTimestamp"])
        if key not in seen:
            seen.add(key)
            uniq.append(rec)
    if len(uniq) != len(records):
        log(f"[records] 去重 {len(records)} -> {len(uniq)}")

    merged = {"total": len(uniq), "updated": datetime.now().isoformat(timespec="seconds"), "records": uniq}
    with open(os.path.join(data_dir, "records_all.json"), "w", encoding="utf-8") as f:
        json.dump(merged, f, ensure_ascii=False, indent=1)
    export_csv(uniq, os.path.join(data_dir, "records_all.csv"))
    log(f"[records] 已保存 records_all.json / records_all.csv（共 {len(uniq)} 条）")
    return uniq


def export_csv(records: Iterable[dict], path: str) -> None:
    rows = [{k: r.get(k, "") for k in RECORD_FIELDS} for r in records]
    with open(path, "w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=RECORD_FIELDS)
        writer.writeheader()
        writer.writerows(rows)


# ---------------------------------------------------------------- maps
def crawl_map(session: requests.Session, data_dir: str, map_name: str, delay: float) -> dict:
    raw_dir = os.path.join(data_dir, "maps_raw")
    os.makedirs(raw_dir, exist_ok=True)
    fp = os.path.join(raw_dir, f"{map_name}.json")
    if os.path.exists(fp):
        with open(fp, "r", encoding="utf-8") as f:
            return json.load(f)
    data = fetch_json(session, f"{BASE}/api/maps/{map_name}")
    with open(fp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    if delay:
        time.sleep(delay)
    return data


def crawl_all_maps(session: requests.Session, data_dir: str, records: list[dict], delay: float,
                   resume: bool) -> None:
    maps = sorted({r["map"] for r in records})
    log(f"[maps] 共 {len(maps)} 张地图开始抓取")
    done = 0
    for i, m in enumerate(maps, 1):
        fp = os.path.join(data_dir, "maps_raw", f"{m}.json")
        if resume and os.path.exists(fp):
            done += 1
            continue
        crawl_map(session, data_dir, m, 0)
        done += 1
        if i % 50 == 0 or i == len(maps):
            log(f"[maps] {i}/{len(maps)}")
        if delay:
            time.sleep(delay)
    log(f"[maps] 完成 {done}/{len(maps)}")


# ---------------------------------------------------------------- players
def safe_uid(uid: str) -> str:
    return re.sub(r"[^0-9A-Za-z_]", "_", uid)


def crawl_player(session: requests.Session, data_dir: str, uid: str, delay: float) -> dict:
    raw_dir = os.path.join(data_dir, "players_raw")
    os.makedirs(raw_dir, exist_ok=True)
    fp = os.path.join(raw_dir, f"{safe_uid(uid)}.json")
    if os.path.exists(fp):
        with open(fp, "r", encoding="utf-8") as f:
            return json.load(f)
    data = fetch_json(session, f"{BASE}/api/players/{uid}")
    with open(fp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    if delay:
        time.sleep(delay)
    return data


def crawl_all_players(session: requests.Session, data_dir: str, records: list[dict], delay: float,
                      resume: bool) -> None:
    uids = sorted({r["uid"] for r in records})
    log(f"[players] 共 {len(uids)} 名玩家开始抓取")
    done = 0
    for i, uid in enumerate(uids, 1):
        fp = os.path.join(data_dir, "players_raw", f"{safe_uid(uid)}.json")
        if resume and os.path.exists(fp):
            done += 1
            continue
        crawl_player(session, data_dir, uid, 0)
        done += 1
        if i % 50 == 0 or i == len(uids):
            log(f"[players] {i}/{len(uids)}")
        if delay:
            time.sleep(delay)
    log(f"[players] 完成 {done}/{len(uids)}")


# ---------------------------------------------------------------- main
def load_records(data_dir: str) -> list[dict]:
    fp = os.path.join(data_dir, "records_all.json")
    if not os.path.exists(fp):
        raise SystemExit(f"未找到 {fp}，请先运行：python scrape_lb.py --records")
    with open(fp, "r", encoding="utf-8") as f:
        return json.load(f)["records"]


def main() -> None:
    parser = argparse.ArgumentParser(description="lb.luna.blue GMOD BunnyHop 数据爬虫")
    parser.add_argument("--records", action="store_true", help="爬取全量记录")
    parser.add_argument("--maps", nargs="?", const="all", metavar="MAP", help="爬取地图（--maps 全部，--maps bhop_lemon 单图）")
    parser.add_argument("--player", nargs="?", const="all", metavar="UID", help="爬取玩家（--player 全部，--player STEAM_x 单个）")
    parser.add_argument("--all", action="store_true", help="等价于 --records --maps --player")
    parser.add_argument("--delay", type=float, default=0.3, help="请求间隔秒数（默认 0.3）")
    parser.add_argument("--resume", action="store_true", help="断点续爬（跳过已存在的文件）")
    parser.add_argument("--out", default="data", help="输出目录（默认 data）")
    args = parser.parse_args()

    if not (args.records or args.maps or args.player or args.all):
        parser.print_help()
        raise SystemExit(1)

    data_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), args.out)
    os.makedirs(data_dir, exist_ok=True)

    session = requests.Session()
    records: list[dict] = []

    if args.all:
        args.records = args.maps = args.player = True

    if args.records:
        records = crawl_records(session, data_dir, args.delay, args.resume)
    else:
        records = load_records(data_dir)

    if args.maps:
        if args.maps == "all":
            crawl_all_maps(session, data_dir, records, args.delay, args.resume)
        else:
            data = crawl_map(session, data_dir, args.maps, args.delay)
            log(f"[maps] {args.maps}: 记录 {data['summary']['records']} 条, "
                f"最快 {data['summary']['bestTimeDisplay']}")

    if args.player:
        if args.player == "all":
            crawl_all_players(session, data_dir, records, args.delay, args.resume)
        else:
            data = crawl_player(session, data_dir, args.player, args.delay)
            log(f"[players] {data['player']} ({data['uid']}): 记录 {data['records']} 条, "
                f"{data['maps']} 张地图, {data['pointsDisplay']} 分")

    log("全部完成 ✔")


if __name__ == "__main__":
    main()
