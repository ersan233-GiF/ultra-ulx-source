#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
从 Steam 创意工坊搜索并下载 GMod (appid=4000) 地图预览图

用法：
  python workshop_images.py --maps bhop_fade bhop_sima          # 直接给地图名
  python workshop_images.py --csv ../data/schweiziske_normal_21_22s.csv   # 从爬取 CSV 读地图
  python workshop_images.py --all-maps                          # 全部爬取到的地图
  python workshop_images.py --resume                            # 跳过已下载
  python workshop_images.py --size 512                          # 下载尺寸（默认 288）

输出：
  data/workshop_images/{map}.jpg              预览图
  data/workshop_report.json                   每个地图的工坊条目信息
  data/workshop_report.csv                    汇总
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import re
import sys
import time
import urllib.parse
import urllib3
from datetime import datetime

import requests

urllib3.disable_warnings()  # 本地 Python 缺少 CA 证书，跳过证书校验

BASE = "https://steamcommunity.com"
APPID = 4000  # Garry's Mod
HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    ),
    "Accept-Language": "en-US,en;q=0.9",
}

# 匹配新版工坊 UI：<a href="...filedetails/?id=ID" class="..."><img src="..." alt="标题" ...>
ITEM_RE = re.compile(
    r'<a href="https://steamcommunity\.com/sharedfiles/filedetails/\?id=(\d+)"[^>]*>'
    r'<img src="([^"]+)" alt="([^"]*)"',
    re.S,
)


def log(msg: str) -> None:
    print(f"[{datetime.now().strftime('%H:%M:%S')}] {msg}", flush=True)


def search_workshop(map_name: str, session: requests.Session, timeout: int = 30) -> list[dict]:
    """搜索工坊，返回 [{id, title, img}]"""
    url = (
        f"{BASE}/workshop/browse/?appid={APPID}"
        f"&searchtext={urllib.parse.quote(map_name)}"
        f"&browsesort=textsearch&section=readytouseitems&actualsort=textsearch&p=1"
    )
    r = session.get(url, headers=HEADERS, timeout=timeout, verify=False)
    r.raise_for_status()
    items = []
    for m in ITEM_RE.finditer(r.text):
        items.append({"id": int(m.group(1)), "title": m.group(3).strip(), "img": m.group(2)})
    # 去重保序
    seen = set()
    uniq = []
    for it in items:
        if it["id"] not in seen:
            seen.add(it["id"])
            uniq.append(it)
    return uniq


def pick_best(items: list[dict], map_name: str) -> dict | None:
    """
    挑选与地图名高置信匹配的工坊条目。
    只接受：标题包含完整地图名，或标题以 bhop/bh 开头且含核心名。
    否则返回 None（宁可标记未找到，也不下错误的图）。
    """
    if not items:
        return None
    name = map_name.lower()
    core = name.replace("bhop_", "").replace("bh_", "").lower()
    # 1. 标题精确等于地图名
    for it in items:
        if it["title"].strip().lower() == name:
            return it
    # 2. 标题包含完整地图名（如 "bhop_rippcpie" 出现在 "bhop_rippcpie (by pcpie)"）
    for it in items:
        if name in it["title"].lower():
            return it
    # 3. 标题以 bhop/bh 开头且包含核心名（确保是 bhop 地图而非无关条目）
    if core:
        for it in items:
            low = it["title"].lower()
            if low.startswith(("bhop", "bh ")) and core in low:
                return it
    return None


def highres(img_url: str, size: int) -> str:
    """把预览图 URL 换成指定尺寸"""
    # 新版 URL 形如 ...?ima=fit&impolicy=...&imw=288&imh=288&letterbox=true
    u = re.sub(r"imw=\d+", f"imw={size}", img_url)
    u = re.sub(r"imh=\d+", f"imh={size}", u)
    if "ima=" not in u and "?" not in u:
        u += f"?imw={size}&imh={size}"
    return u


def download_image(url: str, path: str, session: requests.Session) -> bool:
    try:
        r = session.get(url, headers=HEADERS, timeout=40, verify=False)
        r.raise_for_status()
        with open(path, "wb") as f:
            f.write(r.content)
        return True
    except Exception:
        return False


def main() -> None:
    parser = argparse.ArgumentParser(description="Steam 创意工坊 GMod 地图预览图下载")
    parser.add_argument("--maps", nargs="*", help="地图名列表")
    parser.add_argument("--csv", help="从爬虫 CSV 读取地图名（取 map 列）")
    parser.add_argument("--all-maps", action="store_true", help="使用全量记录中的所有地图")
    parser.add_argument("--resume", action="store_true", help="跳过已下载图片")
    parser.add_argument("--delay", type=float, default=0.5, help="请求间隔秒数（默认 0.5）")
    parser.add_argument("--size", type=int, default=512, help="预览图尺寸（默认 512）")
    parser.add_argument("--out", default="data", help="数据目录（默认 data）")
    args = parser.parse_args()

    base_dir = os.path.dirname(os.path.abspath(__file__))
    data_dir = os.path.join(base_dir, args.out)
    img_dir = os.path.join(data_dir, "workshop_images")
    os.makedirs(img_dir, exist_ok=True)

    # ---------- 收集地图名 ----------
    maps: list[str] = []
    if args.all_maps:
        fp = os.path.join(data_dir, "records_all.json")
        if not os.path.exists(fp):
            raise SystemExit(f"未找到 {fp}，请先运行 scrape_lb.py --records")
        with open(fp, "r", encoding="utf-8") as f:
            maps = sorted({r["map"] for r in json.load(f)["records"]})
    elif args.csv:
        with open(args.csv, "r", encoding="utf-8-sig") as f:
            reader = csv.DictReader(f)
            maps = list(dict.fromkeys(row["map"] for row in reader))
    elif args.maps:
        maps = list(dict.fromkeys(args.maps))
    else:
        parser.print_help()
        raise SystemExit(1)

    log(f"共 {len(maps)} 张地图")

    # ---------- 已下载记录（断点续爬） ----------
    report_path = os.path.join(data_dir, "workshop_report.json")
    report: dict[str, dict] = {}
    if os.path.exists(report_path):
        with open(report_path, "r", encoding="utf-8") as f:
            report = json.load(f)

    session = requests.Session()
    ok = fail = skip = 0
    for i, m in enumerate(maps, 1):
        img_path = os.path.join(img_dir, f"{m}.jpg")
        if args.resume and os.path.exists(img_path) and m in report:
            skip += 1
            continue

        try:
            items = search_workshop(m, session)
            best = pick_best(items, m)
        except Exception as exc:
            log(f"[{i}/{len(maps)}] {m} 搜索失败: {exc}")
            report[m] = {"map": m, "error": str(exc)}
            fail += 1
            continue

        if best is None:
            log(f"[{i}/{len(maps)}] {m} 未在工坊找到")
            report[m] = {"map": m, "error": "not found"}
            fail += 1
            continue

        url = highres(best["img"], args.size)
        downloaded = download_image(url, img_path, session)
        report[m] = {
            "map": m,
            "workshop_id": best["id"],
            "workshop_url": f"https://steamcommunity.com/sharedfiles/filedetails/?id={best['id']}",
            "title": best["title"],
            "image": os.path.relpath(img_path, data_dir),
            "downloaded": downloaded,
        }
        if downloaded:
            ok += 1
            log(f"[{i}/{len(maps)}] {m} -> {best['title']} (id={best['id']})")
        else:
            fail += 1
            log(f"[{i}/{len(maps)}] {m} 图片下载失败 (id={best['id']})")

        with open(report_path, "w", encoding="utf-8") as f:
            json.dump(report, f, ensure_ascii=False, indent=1)
        if args.delay:
            time.sleep(args.delay)

    # ---------- CSV 汇总 ----------
    csv_path = os.path.join(data_dir, "workshop_report.csv")
    with open(csv_path, "w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=["map", "title", "workshop_id", "workshop_url", "image", "downloaded", "error"])
        writer.writeheader()
        for m in maps:
            row = report.get(m, {})
            writer.writerow({
                "map": m,
                "title": row.get("title", ""),
                "workshop_id": row.get("workshop_id", ""),
                "workshop_url": row.get("workshop_url", ""),
                "image": row.get("image", ""),
                "downloaded": row.get("downloaded", ""),
                "error": row.get("error", ""),
            })
    log(f"完成: 成功 {ok}，失败 {fail}，跳过 {skip} → {csv_path}")


if __name__ == "__main__":
    main()
