# lb.luna.blue GMOD BunnyHop 数据爬虫

基于网站公开 JSON API 的 Python 爬虫与本地查询工具。

## 已确认的 API

| 接口 | 说明 |
|---|---|
| `/api/records?page=N&limit=100` | 全量记录，共 198 页 / 19787 条，limit 上限 100 |
| `/api/maps/{map}` | 单张地图：摘要 + 各样式排行 + 记录 |
| `/api/players/{uid}` | 单个玩家：摘要 + 最多 250 行记录 |

> 注意：无地图/玩家列表接口；`/api/records` 的 `uid/style/map` 参数不生效，需本地过滤。
> 玩家接口只返回 250 行，完整记录需从全量 records 中按 uid 过滤。

## 使用

```bash
# 1. 安装依赖
pip install -r requirements.txt

# 2. 爬取全量记录（约 2 分钟，含断点续爬）
python scrape_lb.py --records --delay 0.2

# 3. 可选：爬取所有地图 / 所有玩家
python scrape_lb.py --maps --player --resume

# 4. 本地查询
python query_records.py --player schweiziske --style Normal --min-time 21 --max-time 22
python query_records.py --uid STEAM_0:1:174688037 --style Normal --min-time 21 --max-time 22 --csv out.csv

# 5. 从创意工坊下载地图预览图（appid=4000）
python workshop_images.py --csv data/schweiziske_normal_21_22s.csv   # 从 CSV 读地图
python workshop_images.py --all-maps                                  # 全部爬取到的地图
```

## 创意工坊图片（workshop_images.py）

- 搜索 Steam 创意工坊 GMod 地图，**只接受高置信匹配**（标题含完整地图名或以 bhop 开头），避免下错图
- 输出 `data/workshop_images/{map}.jpg` + `data/workshop_report.json/csv`
- 注意：很多经典老图（klassno、koculor、sima 等）**未发布在工坊**，会标记为 not found

## 输出

- `data/records_all.json` / `records_all.csv` — 全量记录
- `data/records_raw/` — 每页原始 JSON（断点续爬用）
- `data/maps_raw/` — 每张地图
- `data/players_raw/` — 每个玩家

## 常用查询参数（query_records.py）

- `--uid` 精确 SteamID
- `--player` 玩家名（不区分大小写、部分匹配）
- `--style` 样式：Normal / Legit / Stamina / Scroll / W-Only / Sideways / A-Only / D-Only / Bonus
- `--map` 地图名
- `--min-time` / `--max-time` 时间范围（秒或 `mm:ss.xxx`）
- `--csv` 导出 CSV
- `--all` 显示全部（默认前 100 条）
- `--list-styles` / `--list-maps` 列出样式/地图
