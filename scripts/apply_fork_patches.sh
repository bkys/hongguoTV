#!/usr/bin/env bash
# 本 fork 对上游文件的所有自有改动都集中在这里，保持幂等：
# 同步合并（scripts/fork_sync.sh）与 CI 校验都会执行一遍，合并冲突时跟随上游也不会丢掉本 fork 的行为。
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

fork="${FORK_REPO:-bkys/hongguoTV}"
upstream="${UPSTREAM_REPO:-N3urda/hongguoTV}"
app_label="bkysHGTV"

gradle_file="kotlin-tv/app/build.gradle.kts"
main_activity="kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/MainActivity.kt"
catalog_shell="kotlin-tv/app/src/main/kotlin/com/hongguotv/nativeapp/CatalogShell.kt"
playback_test="kotlin-tv/app/src/test/kotlin/com/hongguotv/nativeapp/PlaybackQueueTest.kt"

# 1. 应用名：安装后桌面/设置里显示 bkysHGTV，而不是上游的 hongguoTV。
sed -i -E "s|(manifestPlaceholders\[\"appLabel\"\] = \")[^\"]*\"|\1${app_label}\"|g" "$gradle_file"
if ! grep -q "manifestPlaceholders\[\"appLabel\"\] = \"${app_label}\"" "$gradle_file"; then
  echo "::error::${gradle_file} 中找不到 appLabel 占位符，请更新 scripts/apply_fork_patches.sh"
  exit 1
fi

# 2. 设置页“关于”入口与项目链接指向本 fork。
sed -i "s|关于hongguoTV|关于${app_label}|g" "$main_activity"
sed -i "s|项目：https://github.com/${upstream}|项目：https://github.com/${fork}|g" "$main_activity"
if ! grep -q "关于${app_label}" "$main_activity"; then
  echo "::error::${main_activity} 中找不到“关于hongguoTV”，请更新 scripts/apply_fork_patches.sh"
  exit 1
fi

# 3. 侧边栏品牌图标：使用本 fork 的 bz.png。
sed -i "s|R\.drawable\.brand_mark|R.drawable.bz|g" "$catalog_shell"
sed -i "s|contentDescription = \"hongguoTV\"|contentDescription = \"${app_label}\"|g" "$catalog_shell"

# 4. 单集取源只发一次元数据请求。上游 0.16.36 调整了预取逻辑，本 fork 早期把断言改成 2，
#    现在必须跟回上游的 1；只在该用例里替换，避免影响其它断言。
python3 - "$playback_test" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()
anchor = "fun aSlowPrefetchLeavesTimeForForegroundPlayback()"
if anchor not in text:
    print("未找到单集预取用例，跳过元数据请求断言对齐")
    raise SystemExit(0)
start = text.index(anchor)
end = text.find("@Test", start)
block = text[start:] if end == -1 else text[start:end]
fixed = re.sub(r"assertEquals\(2, metadataRequests\.get\(\)\)",
               "assertEquals(1, metadataRequests.get())", block)
if fixed != block:
    text = text[:start] + fixed + ("" if end == -1 else text[end:])
    path.write_text(text)
    print("已把单集预取用例的元数据请求断言对齐上游（1 次）")
PY

echo "fork 补丁已应用"
