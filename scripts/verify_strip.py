#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
去注释工具验证脚本
1. 往返一致性: 对每个开发 lua 文件运行 strip_lua(), 与发布文件逐一对比
   (除白名单文件外必须完全一致 → 证明发布包 = 开发包 - 注释, 零代码改动)
2. 边界用例: 直接测试 strip_lua 对 Lua 语法边界的处理
"""
import os
import sys
import glob

# Windows 控制台默认 GBK, 强制 UTF-8 输出 (支持 emoji/中文)
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    sys.stderr.reconfigure(encoding="utf-8", errors="replace")

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from strip_comments import strip_lua

DEV_ROOT = r"e:\steam\steamapps\common\GarrysMod\garrysmod\ultra ulx 开发调试目录\lua"
REL_ROOT = r"E:\steam\steamapps\common\GarrysMod\发布包\Ultra ULX\lua"

# 白名单: 发布时有意修改的文件 (版本/发布模式切换)
WHITELIST = {"ulx/shared/defines.lua"}

def rel(p, root):
    return os.path.relpath(p, root).replace("\\", "/")


# ---------------------------------------------------------------------------
# 独立 Lua 分词器: 提取代码 token 序列 (忽略注释与空白)
# 用于对比 开发版 vs 发布版 —— 若 token 序列完全一致,
# 则证明去注释过程零代码改动 (最强正确性证明)
# ---------------------------------------------------------------------------
def tokenize(src):
    tokens = []
    i, n = 0, len(src)

    def read_long(pos):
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

    while i < n:
        c = src[i]
        c2 = src[i + 1] if i + 1 < n else ""

        # 注释: 跳过
        if c == "-" and c2 == "-":
            lb = read_long(i + 2)
            if lb is not None:
                close = "]" + "=" * lb + "]"
                end = src.find(close, i + 2 + lb + 1)
                i = n if end == -1 else end + len(close)
            else:
                while i < n and src[i] != "\n":
                    i += 1
            continue

        # 长字符串: 原样保留为 token (内容含 -- / ]] 也不影响)
        if c == "[":
            lb = read_long(i)
            if lb is not None:
                close = "]" + "=" * lb + "]"
                end = src.find(close, i + 2 + lb)
                if end != -1:
                    tokens.append(("STR", src[i:end + len(close)]))
                    i = end + len(close)
                    continue

        # 短字符串
        if c in ('"', "'"):
            q = c
            j = i + 1
            while j < n:
                if src[j] == "\\":
                    j += 2
                    continue
                if src[j] == q:
                    j += 1
                    break
                j += 1
            tokens.append(("STR", src[i:j]))
            i = j
            continue

        # 空白: 跳过
        if c.isspace():
            i += 1
            continue

        # 数字
        if c.isdigit() or (c == "." and i + 1 < n and src[i + 1].isdigit()):
            j = i
            while j < n and (src[j].isalnum() or src[j] in "._"):
                j += 1
            tokens.append(("NUM", src[i:j]))
            i = j
            continue

        # 标识符
        if c.isalpha() or c == "_":
            j = i
            while j < n and (src[j].isalnum() or src[j] == "_"):
                j += 1
            tokens.append(("ID", src[i:j]))
            i = j
            continue

        # 运算符/其它单字符
        tokens.append(("OP", c))
        i += 1
    return tokens


def compare_tokens(dev_src, rel_src):
    """比较去注释前后的 token 序列, 返回是否一致与首处差异"""
    dt = tokenize(dev_src)
    rt = tokenize(rel_src)
    if dt == rt:
        return True, None
    for idx, (a, b) in enumerate(zip(dt, rt)):
        if a != b:
            return False, (idx, a, b)
    return False, (len(min(dt, rt, key=len)), dt[len(rt)] if len(dt) > len(rt) else rt[len(dt)], "序列长度不同")

def main():
    dev_files = glob.glob(os.path.join(DEV_ROOT, "**", "*.lua"), recursive=True)
    mismatches = []
    missing = []
    ok = 0
    stripped_total = 0
    for df in dev_files:
        r = rel(df, DEV_ROOT)
        rf = os.path.join(REL_ROOT, r)
        if not os.path.exists(rf):
            missing.append(r)
            continue
        with open(df, "r", encoding="utf-8", errors="replace") as f:
            dev_src = f.read()
        with open(rf, "r", encoding="utf-8", errors="replace") as f:
            rel_src = f.read()
        stripped = strip_lua(dev_src)
        stripped_total += 1
        if stripped == rel_src:
            ok += 1
        else:
            if r in WHITELIST:
                print(f"  [跳过-白名单] {r} (有意修改: 版本/发布模式)")
                ok += 1
            else:
                mismatches.append((r, df, rf))

    print(f"=== 往返一致性校验 ===")
    print(f"  校验文件数: {stripped_total}")
    print(f"  完全一致:   {ok}")
    print(f"  不一致:     {len(mismatches)}")
    print(f"  发布缺失:   {len(missing)}")

    # ---- 最强验证: 独立分词器对比 token 序列 (忽略注释/空白) ----
    print()
    print("=== Token 序列对比 (独立分词器, 忽略注释与空白) ===")
    token_ok = 0
    token_fail = []
    for df in dev_files:
        r = rel(df, DEV_ROOT)
        rf = os.path.join(REL_ROOT, r)
        if not os.path.exists(rf):
            continue
        with open(df, "r", encoding="utf-8", errors="replace") as f:
            dev_src = f.read()
        with open(rf, "r", encoding="utf-8", errors="replace") as f:
            rel_src = f.read()
        same, diff = compare_tokens(dev_src, rel_src)
        if same:
            token_ok += 1
        elif r in WHITELIST:
            token_ok += 1  # 白名单文件有意修改版本/发布模式, token 会不同
        else:
            token_fail.append((r, diff))
    print(f"  Token 完全一致: {token_ok}/{stripped_total}  (白名单跳过: 有意修改)")
    if token_fail:
        print(f"  ❌ Token 不一致文件 ({len(token_fail)}):")
        for r, diff in token_fail:
            print(f"    - {r}: 位置{diff[0]} 开发{diff[1]} vs 发布{diff[2]}")
    else:
        print("  ✅ 全部文件 token 序列一致 → 去注释零代码改动")

    if mismatches:
        print("\n  ❌ 不一致文件:")
        for r, df, rf in mismatches:
            print(f"    - {r}")
    if missing:
        print("\n  ⚠️ 发布包缺失文件:")
        for r in missing:
            print(f"    - {r}")

    # 输出不一致的具体 diff (前 30 行)
    if mismatches:
        print("\n=== 首个不一致文件 diff 片段 ===")
        r, df, rf = mismatches[0]
        with open(df, "r", encoding="utf-8", errors="replace") as f:
            dev_src = f.read()
        with open(rf, "r", encoding="utf-8", errors="replace") as f:
            rel_src = f.read()
        st = strip_lua(dev_src)
        import difflib
        for line in list(difflib.unified_diff(st.splitlines(), rel_src.splitlines(), lineterm=""))[:30]:
            print(line)

    print()
    print("=== 边界用例测试 ===")
    cases = [
        ("行注释", "local a = 1 -- 注释\nlocal b = 2\n", "local a = 1\nlocal b = 2"),
        ("块注释内联(→1空格)", "local a = 1 --[[注释]] + 2\n", "local a = 1   + 2"),
        ("多行块注释", "local a = 1\n--[[\n多行\n注释\n]]\nlocal b = 2\n", "local a = 1\nlocal b = 2"),
        ("字符串含 --", 'local s = "--不是注释"\nlocal t = "a--b"\n', 'local s = "--不是注释"\nlocal t = "a--b"'),
        ("长字符串含 --", 'local s = [[\n-- 这是内容不是注释\n]]\nlocal b = 2\n', 'local s = [[\n-- 这是内容不是注释\n]]\nlocal b = 2'),
        ("长字符串含 ]]", 'local s = [[abc]]def]]\n', 'local s = [[abc]]def]]'),
        ("转义引号", 'local s = "say \\"hello\\" -- x"\nlocal b = 1\n', 'local s = "say \\"hello\\" -- x"\nlocal b = 1'),
        ("=长字符串", 'local s = [==[\n-- 内容\n]==]\nlocal b = 2\n', 'local s = [==[\n-- 内容\n]==]\nlocal b = 2'),
        ("行尾注释+空格清理", "local a = 1   -- 尾注\n", "local a = 1"),
        ("纯注释行+空行清理", "-- 只有注释\n\n\nlocal a = 1\n", "local a = 1"),
    ]
    pass_n = 0
    for name, src, expect in cases:
        got = strip_lua(src)
        status = "✅" if got == expect else "❌"
        if got == expect:
            pass_n += 1
        print(f"  {status} {name}: {'一致' if got == expect else '不一致!'}")
        if got != expect:
            print(f"      期望: {expect!r}")
            print(f"      实际: {got!r}")
    print(f"\n  边界用例: {pass_n}/{len(cases)} 通过")
    return 0 if not mismatches and not missing and pass_n == len(cases) else 1

if __name__ == "__main__":
    sys.exit(main())
