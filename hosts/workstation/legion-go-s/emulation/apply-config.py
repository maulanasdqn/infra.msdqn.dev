"""Merge the declared emulator settings into the files the emulators own.

Usage: apply-config.py SPEC.json [--links-only]

Only declared keys are written. Everything else in a target file (window
geometry, recent games, logins) is left as the emulator wrote it.
"""

import json
import os
import re
import shutil
import sys
import tempfile
from xml.sax.saxutils import quoteattr

import yaml


def write(path, text):
    old = None
    if os.path.exists(path):
        with open(path, encoding="utf-8-sig") as f:
            old = f.read()
    if old == text:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path))
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)
    print(f"emulation: updated {path}")


def read(path):
    if not os.path.exists(path):
        return ""
    with open(path, encoding="utf-8-sig") as f:
        return f.read()


def parse_sections(text):
    """Keep lines verbatim: keys may repeat, and values are opaque."""
    sections = {"": []}
    current = ""
    for line in text.splitlines():
        stripped = line.strip()
        if stripped.startswith("[") and stripped.endswith("]"):
            current = stripped[1:-1]
            sections.setdefault(current, [])
        elif stripped:
            sections[current].append(stripped)
    return sections


def key_of(line):
    if line[0] in ";#" or "=" not in line:
        return None
    return line.split("=", 1)[0].strip()


def merge_sections(current, declared):
    have, want = parse_sections(current), parse_sections(declared)
    for name, lines in want.items():
        keys = {key_of(line) for line in lines}
        kept = [line for line in have.get(name, []) if key_of(line) not in keys]
        have[name] = lines + kept
    out = []
    for name, lines in have.items():
        if name:
            out.append(f"[{name}]")
        elif not lines:
            continue
        out += lines + [""]
    return "\n".join(out).rstrip("\n") + "\n"


def deep_merge(have, want):
    if isinstance(have, dict) and isinstance(want, dict):
        return {**have, **{k: deep_merge(have.get(k), v) for k, v in want.items()}}
    return want


def merge_json(current, declared):
    have = json.loads(current) if current.strip() else {}
    return json.dumps(deep_merge(have, json.loads(declared)), indent=2, ensure_ascii=False) + "\n"


def merge_yaml(current, declared):
    """Scalars stay strings: YAML 1.1 would read RPCS3's 16:9 as 969."""
    have = yaml.load(current, yaml.BaseLoader) or {}
    merged = deep_merge(have, yaml.load(declared, yaml.BaseLoader))
    return yaml.safe_dump(merged, sort_keys=False, allow_unicode=True, width=1000)


def merge_esde(current, declared):
    """ES-DE settings: one <type name= value= /> element per line."""
    element = re.compile(r'<(\w+) name="([^"]+)" value="([^"]*)"\s*/>')
    have = {name: (kind, value) for kind, name, value in element.findall(current)}
    for name, value in json.loads(declared).items():
        have[name] = ("bool" if value in ("true", "false") else "string", value)
    lines = [
        f"<{kind} name={quoteattr(name)} value=\"{value}\" />"
        for name, (kind, value) in sorted(have.items())
    ]
    return '<?xml version="1.0"?>\n' + "\n".join(lines) + "\n"


MERGE = {
    "sections": merge_sections,
    "json": merge_json,
    "yaml": merge_yaml,
    "esde": merge_esde,
    "replace": lambda current, declared: declared,
}


def link(path, target):
    if os.path.islink(path):
        if os.readlink(path) == target:
            return
        os.unlink(path)
    elif os.path.exists(path):
        backup = path + ".before-nix"
        if os.path.exists(backup):
            raise SystemExit(f"emulation: {path} and {backup} both exist")
        shutil.move(path, backup)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    os.symlink(target, path)
    print(f"emulation: linked {path}")


def main():
    with open(sys.argv[1]) as f:
        spec = json.load(f)
    failed = False
    links_only = "--links-only" in sys.argv[2:]
    for item in [] if links_only else spec["files"]:
        try:
            declared = read(item["source"])
            for name, value in spec["substitutions"].items():
                declared = declared.replace(f"@{name}@", value)
            write(item["target"], MERGE[item["format"]](read(item["target"]), declared))
        except (OSError, ValueError, yaml.YAMLError) as error:
            failed = True
            print(f"emulation: {item['target']}: {error}", file=sys.stderr)
    root = spec["substitutions"]["emulation"]
    if os.path.isdir(root):
        for directory in spec["directories"]:
            os.makedirs(os.path.join(root, directory), exist_ok=True)
        for path, target in spec["links"].items():
            link(os.path.join(root, path), target)
    else:
        print(f"emulation: {root} is not mounted yet, its links wait for the mount", file=sys.stderr)
    if failed:
        raise SystemExit("emulation: some settings were not applied")


if __name__ == "__main__":
    main()
