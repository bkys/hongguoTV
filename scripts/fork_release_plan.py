#!/usr/bin/env python3
"""每小时同步后决定是否发版：上游或本 fork 有影响安装包的改动就发一版。

版本规则：
- 大版本跟随 kotlin-tv/app/build.gradle.kts 里的 versionName（即代码上游 N3urda 的版本）；
- 同一大版本内的后续改动追加序号：0.16.36 → 0.16.36.1 → 0.16.36.2；
- versionCode = 上游 versionCode * 10000 + 序号，保证升级方向永远递增。

只有 .github/ 与 docs/ 的改动不发版，避免调一次流水线就发一版。
输出写到 GITHUB_OUTPUT：release / version / code / tag。
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GRADLE = ROOT / "kotlin-tv/app/build.gradle.kts"
IGNORED_PREFIXES = (".github/", "docs/")


def fail(message):
    print(f"::error::{message}", file=sys.stderr)
    raise SystemExit(1)


def run(*args):
    return subprocess.check_output([str(a) for a in args], cwd=ROOT, text=True).strip()


def emit(values):
    lines = "".join(f"{key}={value}\n" for key, value in values.items())
    path = os.environ.get("GITHUB_OUTPUT")
    if path:
        with open(path, "a", encoding="utf-8") as out:
            out.write(lines)
    else:
        print(lines, end="")


def source_version():
    text = GRADLE.read_text()
    version = re.search(r'versionName\s*=.*\?:\s*"([^"]+)"', text)
    code = re.search(r'versionCode\s*=.*\?:\s*(\d+)', text)
    if not version or not code:
        fail("无法从 kotlin-tv/app/build.gradle.kts 读取版本号")
    return version.group(1), int(code.group(1))


def repo_name():
    repo = os.environ.get("GITHUB_REPOSITORY")
    if not repo or "/" not in repo:
        fail("缺少 GITHUB_REPOSITORY")
    return repo


def version_key(tag):
    match = re.fullmatch(r"kotlin-v(\d+(?:\.\d+)*)", tag)
    if not match:
        fail(f"无法识别的版本标签：{tag}")
    return tuple(int(part) for part in match.group(1).split("."))


def released_tags(repo):
    items = json.loads(run("gh", "release", "list", "--repo", repo, "--limit", "200",
                           "--json", "tagName,isDraft"))
    return {item["tagName"] for item in items
            if not item["isDraft"] and re.fullmatch(r"kotlin-v\d+(?:\.\d+)*", item["tagName"])}


def latest_released(tags):
    return max(tags, key=version_key) if tags else None


def needs_release(base_tag):
    """上次发布之后是否出现了会影响安装包的改动。"""
    if not base_tag:
        return True
    result = subprocess.run(["git", "diff", "--name-only", f"{base_tag}..HEAD"],
                            cwd=ROOT, capture_output=True, text=True)
    if result.returncode != 0:
        # 比较失败时保守发布：宁可多发一版，也不要漏掉上游修复。
        print(f"无法比较 {base_tag}..HEAD：{result.stderr.strip()}")
        return True
    paths = [line for line in result.stdout.splitlines() if line.strip()]
    if not paths:
        return False
    return any(not path.startswith(IGNORED_PREFIXES) for path in paths)


def next_index(tags, base_version):
    index = 1
    while f"kotlin-v{base_version}.{index}" in tags:
        index += 1
    return index


def main():
    repo = repo_name()
    base_version, base_code = source_version()
    tags = released_tags(repo)
    base_tag = f"kotlin-v{base_version}"
    last = latest_released(tags)
    forced = os.environ.get("FORCE_RELEASE", "").strip().lower() == "true"

    version, index, release = base_version, 0, False
    if not forced and not needs_release(last):
        print(f"跳过发布：{last or '从未发布'} 之后没有影响安装包的改动")
    elif base_tag not in tags:
        release = True
    else:
        index = next_index(tags, base_version)
        version = f"{base_version}.{index}"
        release = f"kotlin-v{version}" not in tags

    code = base_code * 10000 + index
    tag = f"kotlin-v{version}"
    if tag in tags:
        release = False
    emit(dict(release=str(release).lower(), version=version, code=code, tag=tag))
    print(f"计划：{'发布 ' + tag if release else '跳过发布'}（versionName {version} / versionCode {code}）")


if __name__ == "__main__":
    main()
