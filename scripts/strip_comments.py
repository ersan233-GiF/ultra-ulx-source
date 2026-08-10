#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Lua 注释剥离器（比 strip_comments.ps1 更健壮）
- 支持行注释 --、块注释 --[[ ]] / --[=[ ]=]
- 支持普通字符串 "..." '...'（含转义）
- 支持长字符串 [[ ]] / [=[ ]=]（含内部 --，多行按行保留）
- 删除纯注释行与空行，去除行尾空白
用法: python strip_comments.py <文件或目录>
"""
import os
import sys


def strip_lua(src: str) -> str:
    lines = []
    buf = []
    i, n = 0, len(src)

    def flush():
        line = "".join(buf).rstrip()
        if line.strip():
            lines.append(line)
        buf.clear()

    while i < n:
        c = src[i]
        c2 = src[i + 1] if i + 1 < n else ""

        # ---- comments ----
        if c == "-" and c2 == "-":
            j = i + 2
            if j < n and src[j] == "[":
                k = j + 1
                eq = 0
                while k < n and src[k] == "=":
                    eq += 1
                    k += 1
                if k < n and src[k] == "[":
                    close = "]" + "=" * eq + "]"
                    end = src.find(close, k + 1)
                    if end == -1:  # unterminated block comment: skip rest
                        seg = src[i:]
                        nl = seg.count("\n")
                        flush()
                        for _ in range(nl):
                            flush()
                        i = n
                        continue
                    seg = src[i:end + len(close)]
                    nl = seg.count("\n")
                    if nl:
                        flush()
                        for _ in range(nl):
                            flush()
                        buf.append(" ")
                    else:
                        buf.append(" ")
                    i = end + len(close)
                    continue
            # line comment: skip to newline
            while i < n and src[i] != "\n":
                i += 1
            continue

        # ---- quoted strings ----
        if c in ('"', "'"):
            q = c
            buf.append(c)
            i += 1
            while i < n:
                ch = src[i]
                buf.append(ch)
                if ch == "\\":
                    if i + 1 < n:
                        buf.append(src[i + 1])
                        i += 2
                        continue
                    i += 1
                    continue
                if ch == q:
                    i += 1
                    break
                if ch == "\n":
                    i += 1
                    break
                i += 1
            continue

        # ---- long strings ----
        if c == "[":
            k = i + 1
            eq = 0
            while k < n and src[k] == "=":
                eq += 1
                k += 1
            if k < n and src[k] == "[":
                close = "]" + "=" * eq + "]"
                end = src.find(close, k + 1)
                if end != -1:
                    seg = src[i:end + len(close)]
                    parts = seg.split("\n")
                    buf.append(parts[0])
                    for p in parts[1:]:
                        flush()
                        buf.append(p)
                    i = end + len(close)
                    continue

        # ---- newline ----
        if c == "\n":
            flush()
            i += 1
            continue

        buf.append(c)
        i += 1

    flush()
    return "\n".join(lines)


def process(path: str):
    if os.path.isfile(path):
        if not path.endswith(".lua"):
            return
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            src = f.read()
        out = strip_lua(src)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(out)
        print(f"  {path}: {src.count(chr(10))} -> {out.count(chr(10))} lines")
    elif os.path.isdir(path):
        count = 0
        for root, _, files in os.walk(path):
            for name in files:
                if name.endswith(".lua"):
                    fp = os.path.join(root, name)
                    with open(fp, "r", encoding="utf-8", errors="replace") as f:
                        src = f.read()
                    out = strip_lua(src)
                    with open(fp, "w", encoding="utf-8", newline="\n") as f:
                        f.write(out)
                    count += 1
        print(f"Done! Processed {count} files.")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("用法: python strip_comments.py <文件或目录>")
        sys.exit(1)
    process(sys.argv[1])
