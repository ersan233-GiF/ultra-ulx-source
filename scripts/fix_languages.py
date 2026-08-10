"""
Ultra ULX Language Pack Fixer
Fixes en.lua, lzh.lua, ru.lua by cross-referencing with zh-cn.lua (most complete)
"""
import re, os, sys

# Add the scripts directory to path to import lang_data
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lang_data import EN_TRANSLATIONS, S2T_MAP, s2t
from lang_extended import auto_translate_en
from lang_lzh import LZH_TRANSLATIONS, to_classical
from lang_ru import RU_TRANSLATIONS, translate_ru

# Build Traditional→Simplified detection map
T2S_MAP = {}
for s, t in S2T_MAP.items():
    if t not in T2S_MAP:
        T2S_MAP[t] = s

def has_traditional(text):
    """Check if text contains Traditional Chinese characters."""
    for ch in text:
        if ch in T2S_MAP:
            return True
    return False

def is_corrupted(text):
    """Check if a Lua string value has corrupted backslash escaping or old Lua % format."""
    # Corrupted: \\n instead of \n, \\t instead of \t, etc.
    if '\\\\n' in text or '\\\\t' in text or '\\\\\"' in text:
        return True
    # Old Lua % format specifiers (should now be ULX # format)
    if '%s' in text or '%d' in text or '%i' in text or '%g' in text:
        return True
    return False

BASE = r"e:\steam\steamapps\common\GarrysMod\garrysmod\ultra ulx 开发调试目录\lua\ulx\language"

def parse_lang(path):
    """Parse a language file, preserving order and structure."""
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()

    lines = content.split('\n')

    # Find header end (first T["..."] = "...")
    header_end = 0
    for i, line in enumerate(lines):
        if re.match(r'^\s*T\[".*"\]\s*=', line):
            header_end = i
            break

    header_lines = lines[:header_end]

    # Parse body: preserve order, extract keys
    body_entries = []  # List of (line_text, key, value) or (line_text, None, None) for non-key lines
    seen_keys = set()

    for line in lines[header_end:]:
        m = re.match(r'^\s*T\["([^"]+)"\]\s*=\s*"((?:[^"\\]|\\.)*)"\s*$', line)
        if m:
            key = m.group(1)
            value = m.group(2)
            body_entries.append((line, key, value))
            seen_keys.add(key)
        else:
            # Non-key line (comment, blank, etc.)
            body_entries.append((line, None, None))

    return header_lines, body_entries, seen_keys

def escape_lua(s):
    """Escape a string for Lua source code.
    Only escape double-quotes and backslashes that would break the Lua string format.
    IMPORTANT: Do NOT escape backslashes that are part of valid Lua escape sequences (\n, \t, etc.)
    as these are already properly formatted from the source zh-cn.lua file.
    """
    # First, temporarily protect valid Lua escape sequences
    s = s.replace('\\n', '\x00n')   # protect \n
    s = s.replace('\\t', '\x00t')   # protect \t
    s = s.replace('\\"', '\x00q')   # protect \"
    # Now escape any remaining bare backslashes
    s = s.replace('\\', '\\\\')
    # Escape double quotes
    s = s.replace('"', '\\"')
    # Restore protected sequences
    s = s.replace('\x00n', '\\n')
    s = s.replace('\x00t', '\\t')
    s = s.replace('\x00q', '\\"')
    return s

def translate_en(key, zh_value):
    """Translate a zh-cn key/value to English."""
    # First check manual translations from lang_data
    if key in EN_TRANSLATIONS:
        return EN_TRANSLATIONS[key]

    # Try extended auto-translation
    result = auto_translate_en(key, zh_value)
    if result is not None and not result.startswith('[TODO]'):
        return result

    # Last fallback
    return f"[TODO] {zh_value}"

def translate_lzh(key, zh_value):
    """Convert Simplified Chinese to Classical Chinese (文言文) in Simplified characters."""
    # First check hand-crafted Classical Chinese translations
    if key in LZH_TRANSLATIONS:
        return LZH_TRANSLATIONS[key]

    # Use automatic Classical Chinese conversion
    result = to_classical(zh_value)
    if result and result != zh_value:
        return result

    # Fall back to Simplified Chinese (keep original, NO s2t conversion)
    return zh_value

def translate_ru_fallback(key, zh_value, en_value=None):
    """For Russian: use lang_ru module with English as intermediate."""
    return translate_ru(key, en_value if en_value else zh_value)

def build_output(header_lines, body_entries, translation_map, target_lang):
    """Build the output file content."""
    output_lines = list(header_lines)

    for line, key, value in body_entries:
        if key is not None:
            # This is a translation line
            if key in translation_map:
                new_value = translation_map[key]
                output_lines.append(f'T["{key}"] = "{escape_lua(new_value)}"')
            else:
                output_lines.append(line)  # Keep as-is
        else:
            output_lines.append(line)  # Comment/blank line

    return '\n'.join(output_lines)

def add_missing_keys(existing_body, missing_keys, translations, insert_before_key=None):
    """Add missing translation keys to the body, inserting before a specific section."""
    if not missing_keys:
        return existing_body

    new_lines = []
    new_lines.append("")
    new_lines.append(f"-- ===== Auto-generated missing keys ({len(missing_keys)} entries) =====")
    new_lines.append("")

    for key in sorted(missing_keys):
        value = translations.get(key, key)
        new_lines.append(f'T["{key}"] = "{escape_lua(value)}"')

    new_lines.append("")

    # Append to end of body
    result = list(existing_body)
    for line in new_lines:
        result.append((line, None, None))

    return result

# =============================================
# Main processing
# =============================================
print("=" * 60)
print("Ultra ULX Language Pack Fixer")
print("=" * 60)

# Parse all files
print("\n[1/4] Parsing language files...")
zhcn_header, zhcn_body, zhcn_keys = parse_lang(f"{BASE}/zh-cn.lua")
en_header, en_body, en_keys = parse_lang(f"{BASE}/en.lua")
lzh_header, lzh_body, lzh_keys = parse_lang(f"{BASE}/lzh.lua")
ru_header, ru_body, ru_keys = parse_lang(f"{BASE}/ru.lua")

print(f"  zh-cn: {len(zhcn_keys)} keys")
print(f"  en:    {len(en_keys)} keys")
print(f"  lzh:   {len(lzh_keys)} keys")
print(f"  ru:    {len(ru_keys)} keys")

# Build zh-cn lookup
zhcn_values = {}
for line, key, value in zhcn_body:
    if key:
        zhcn_values[key] = value

# Find missing keys
en_missing = zhcn_keys - en_keys
lzh_missing = zhcn_keys - lzh_keys
ru_missing = zhcn_keys - ru_keys

print(f"\n[2/4] Missing keys analysis:")
print(f"  en  missing: {len(en_missing)}")
print(f"  lzh missing: {len(lzh_missing)}")
print(f"  ru  missing: {len(ru_missing)}")

# =============================================
# Fix en.lua
# =============================================
print("\n[3/4] Generating fixed language files...")

# Build English translation map
en_translations = {}
for key in zhcn_keys:
    zh_val = zhcn_values.get(key, key)
    existing_val = None
    if key in en_keys:
        for line, k, v in en_body:
            if k == key:
                existing_val = v
                break
    # Only keep existing translation if it's not a placeholder AND not corrupted (excessive backslashes)
    if existing_val and not existing_val.startswith('[EN]') and not existing_val.startswith('[TODO]') and not is_corrupted(existing_val):
        en_translations[key] = existing_val
    else:
        # Generate new translation
        en_translations[key] = translate_en(key, zh_val)

# Build lzh translation map
lzh_translations = {}
for key in zhcn_keys:
    zh_val = zhcn_values.get(key, key)
    existing_val = None
    if key in lzh_keys:
        for line, k, v in lzh_body:
            if k == key:
                existing_val = v
                break
    if existing_val and not existing_val.startswith('[EN]') and not existing_val.startswith('[TODO]') and not is_corrupted(existing_val) and not has_traditional(existing_val):
        lzh_translations[key] = existing_val
    else:
        lzh_translations[key] = translate_lzh(key, zh_val)

# Build ru translation map
ru_translations = {}
for key in zhcn_keys:
    zh_val = zhcn_values.get(key, key)
    existing_val = None
    if key in ru_keys:
        for line, k, v in ru_body:
            if k == key:
                existing_val = v
                break
    if existing_val and not existing_val.startswith('[EN]') and not existing_val.startswith('[TODO]') and not is_corrupted(existing_val):
        # Check if existing value is just English (not real Russian)
        # Simple heuristic: if value has Cyrillic, keep it; otherwise regenerate
        has_cyrillic = any('А' <= ch <= 'я' or ch in 'Ёё' for ch in existing_val)
        if has_cyrillic:
            ru_translations[key] = existing_val
        else:
            en_val = en_translations.get(key, zh_val)
            ru_translations[key] = translate_ru_fallback(key, zh_val, en_val)
    else:
        en_val = en_translations.get(key, zh_val)
        ru_translations[key] = translate_ru_fallback(key, zh_val, en_val)

# Build new body for each language, using zh-cn body as template
# but filling in translated values
def build_new_body(template_body, translations):
    """Build body using zh-cn template structure but translated values."""
    result = []
    current_section = []

    for line, key, value in template_body:
        if key is not None:
            translated = translations.get(key, value)
            result.append((f'T["{key}"] = "{escape_lua(translated)}"', key, translated))
        else:
            result.append((line, None, None))

    return result

# Actually, we should preserve the original file structure of each language
# The zh-cn structure might differ from en/lzh/ru structure
# Better approach: reconstruct each file from its own structure, adding missing keys

def reconstruct_file(header_lines, original_body, original_keys, translations, all_keys):
    """Reconstruct a language file, preserving original structure, adding missing keys."""
    result_lines = list(header_lines)

    # Track which keys we've written
    written_keys = set()

    # Write original body (with updated translations)
    for line, key, value in original_body:
        if key is not None:
            translated = translations.get(key, value)
            # Only re-escape if the value actually changed
            if translated != value:
                result_lines.append(f'T["{key}"] = "{escape_lua(translated)}"')
            else:
                # Keep original line as-is to preserve existing Lua escaping
                result_lines.append(line)
            written_keys.add(key)
        else:
            result_lines.append(line)

    # Add missing keys at the end
    still_missing = all_keys - written_keys
    if still_missing:
        result_lines.append("")
        result_lines.append(f"-- ===== Auto-added missing translations ({len(still_missing)} entries) =====")
        result_lines.append("")
        for key in sorted(still_missing):
            translated = translations.get(key, key)
            result_lines.append(f'T["{key}"] = "{escape_lua(translated)}"')

    return '\n'.join(result_lines)

# Generate fixed files
all_keys = zhcn_keys

en_output = reconstruct_file(en_header, en_body, en_keys, en_translations, all_keys)
lzh_output = reconstruct_file(lzh_header, lzh_body, lzh_keys, lzh_translations, all_keys)
ru_output = reconstruct_file(ru_header, ru_body, ru_keys, ru_translations, all_keys)

# Write files
print("  Writing en.lua...")
with open(f"{BASE}/en.lua", 'w', encoding='utf-8') as f:
    f.write(en_output)

print("  Writing lzh.lua...")
with open(f"{BASE}/lzh.lua", 'w', encoding='utf-8') as f:
    f.write(lzh_output)

print("  Writing ru.lua...")
with open(f"{BASE}/ru.lua", 'w', encoding='utf-8') as f:
    f.write(ru_output)

# =============================================
# Verify
# =============================================
print("\n[4/4] Verifying fixed files...")
for name in ['en', 'lzh', 'ru']:
    _, _, keys = parse_lang(f"{BASE}/{name}.lua")
    missing = zhcn_keys - keys
    extra = keys - zhcn_keys
    print(f"  {name}.lua: {len(keys)} keys (missing from zh-cn: {len(missing)}, extra: {len(extra)})")

print("\nDone! Language packs fixed.")
