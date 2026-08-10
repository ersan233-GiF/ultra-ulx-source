#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Lua 注释方式审计脚本
- 对每个开发 lua 文件做完整词法分析
- 分类统计: 行注释 / 块注释(各级) / 长字符串(各级) / 短字符串
- 标记风险区域: 长字符串内含 -- 或 ]] (易被去注释工具误伤)
- 检测未闭合的字符串/注释 (语法风险)
用法: python scripts/audit_comments.py
"""
import os
import sys
import glob

DEV_ROOT = r"e:\steam\steamapps\common\GarrysMod\garrysmod\ultra ulx 开发调试目录\lua"


def analyze(src):
    """返回注释/字符串统计与风险信息"""
    stats = {
        "line_comment": 0,       # -- 行注释
        "block_comment_0": 0,    # --[[ ]] 级0
        "block_comment_n": 0,    # --[=[ ]=] 级N
        "long_string_0": 0,      # [[ ]] 级0 (代码内长字符串)
        "long_string_n": 0,      # [=[ ]=] 级N
        "short_string": 0,       # "..." / '...'
        "unterminated": [],      # 未闭合列表
        "risk_longstr_comment": 0,  # 长字符串内含 -- 的行数
        "risk_longstr_close": 0,    # 长字符串内含 ]] 的行数
        "risk_comment_blocks": 0,   # 块注释数量 (去注释工具关键处理对象)
        "max_level": 0,
    }
    i, n = 0, len(src)
    # 逐字符状态机
    while i < n:
        c = src[i]
        c2 = src[i + 1] if i + 1 < n else ""

        # ---- 长括号读取 (返回 (level, close_len) 或 None) ----
        def read_long_bracket(pos):
            if pos >= n or src[pos] != "[":
                return None
            k = pos + 1
            eq = 0
            while k < n and src[k] == "=":
                eq += 1
                k += 1
            if k < n and src[k] == "[":
                return eq
            return None

        # ---- 行注释 ----
        if c == "-" and c2 == "-":
            lb = read_long_bracket(i + 2)
            if lb is not None:
                # 块注释
                close = "]" + "=" * lb + "]"
                end = src.find(close, i + 2 + lb + 1)
                if end == -1:
                    stats["unterminated"].append(f"L{i}: 块注释未闭合 (级{lb})")
                    i = n
                    break
                if lb == 0:
                    stats["block_comment_0"] += 1
                else:
                    stats["block_comment_n"] += 1
                stats["risk_comment_blocks"] += 1
                stats["max_level"] = max(stats["max_level"], lb)
                i = end + len(close)
            else:
                # 行注释
                stats["line_comment"] += 1
                while i < n and src[i] != "\n":
                    i += 1
            continue

        # ---- 长字符串 ----
        if c == "[":
            lb = read_long_bracket(i)
            if lb is not None:
                close = "]" + "=" * lb + "]"
                end = src.find(close, i + 2 + lb)
                if end == -1:
                    stats["unterminated"].append(f"L{i}: 长字符串未闭合 (级{lb})")
                    i = n
                    break
                seg = src[i:end + len(close)]
                if "--" in seg:
                    stats["risk_longstr_comment"] += 1
                if "]]" in seg:
                    stats["risk_longstr_close"] += 1
                if lb == 0:
                    stats["long_string_0"] += 1
                else:
                    stats["long_string_n"] += 1
                stats["max_level"] = max(stats["max_level"], lb)
                i = end + len(close)
                continue

        # ---- 短字符串 ----
        if c in ('"', "'"):
            q = c
            stats["short_string"] += 1
            i += 1
            closed = False
            while i < n:
                ch = src[i]
                if ch == "\\":
                    i += 2
                    continue
                if ch == q:
                    i += 1
                    closed = True
                    break
                if ch == "\n":
                    break
                i += 1
            if not closed:
                stats["unterminated"].append(f"L{i}: 短字符串未闭合 ({q})")
            continue

        i += 1
    return stats


def main():
    files = sorted(glob.glob(os.path.join(DEV_ROOT, "**", "*.lua"), recursive=True))
    totals = {k: 0 for k in analyze("").keys()}
    totals["max_level"] = 0
    totals["unterminated"] = []

    print(f"{'文件':<50} {'行注':>4} {'块注0':>5} {'块注N':>5} {'长串0':>5} {'长串N':>5} {'短串':>5} {'风险--':>5} {'风险]]':>5}")
    print("-" * 100)
    risky_files = []
    for fp in files:
        rel = os.path.relpath(fp, DEV_ROOT).replace("\\", "/")
        with open(fp, "r", encoding="utf-8", errors="replace") as f:
            src = f.read()
        s = analyze(src)
        if s["unterminated"]:
            print(f"\n  ⚠️ {rel} 存在未闭合:")
            for u in s["unterminated"]:
                print(f"      {u}")
        risky = s["risk_longstr_comment"] + s["risk_longstr_close"] + len(s["unterminated"])
        if risky:
            risky_files.append((rel, s))
        for k in ("line_comment", "block_comment_0", "block_comment_n",
                  "long_string_0", "long_string_n", "short_string",
                  "risk_longstr_comment", "risk_longstr_close"):
            totals[k] += s[k]
        totals["max_level"] = max(totals["max_level"], s["max_level"])
        print(f"{rel:<50} {s['line_comment']:>4} {s['block_comment_0']:>5} {s['block_comment_n']:>5} {s['long_string_0']:>5} {s['long_string_n']:>5} {s['short_string']:>5} {s['risk_longstr_comment']:>5} {s['risk_longstr_close']:>5}")

    print("-" * 100)
    print(f"{'TOTAL':<50} {totals['line_comment']:>4} {totals['block_comment_0']:>5} {totals['block_comment_n']:>5} {totals['long_string_0']:>5} {totals['long_string_n']:>5} {totals['short_string']:>5} {totals['risk_longstr_comment']:>5} {totals['risk_longstr_close']:>5}")
    print(f"\n最大长括号层级: {totals['max_level']}")
    print(f"未闭合构造总数: {len(totals['unterminated'])}")

    if risky_files:
        print("\n=== 风险文件清单 (长字符串含 -- 或 ]] 或未闭合) ===")
        for rel, s in risky_files:
            print(f"  {rel}: 长串含--={s['risk_longstr_comment']} 长串含]]={s['risk_longstr_close']} 未闭合={len(s['unterminated'])}")
    else:
        print("\n✅ 无风险文件: 没有长字符串内含 --/]] 或未闭合构造")

    return 1 if totals["unterminated"] else 0


if __name__ == "__main__":
    sys.exit(main())
