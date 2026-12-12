#!/usr/bin/env bash
# 将上游仓库合并到当前分支。发生冲突时一律以上游（theirs）版本为准；
# 合并完成后统一执行 scripts/apply_fork_patches.sh，把本 fork 的应用名、品牌图标、
# 更新仓库地址等自有改动重新打上，保证自动化合并后行为与发布渠道不变。
set -euo pipefail

upstream="${UPSTREAM_REPO:-N3urda/hongguoTV}"
fork="${FORK_REPO:?需要设置 FORK_REPO，例如 bkys/hongguoTV}"

updates_file="kotlin-tv/core/src/main/kotlin/com/hongguotv/core/AppUpdates.kt"
updates_test="kotlin-tv/core/src/test/kotlin/com/hongguotv/core/AppUpdatesTest.kt"

git fetch --no-tags "https://github.com/${upstream}.git" "main:refs/remotes/upstream/main"

merged_clean=false
if git merge --no-edit upstream/main; then
  echo "上游合并完成：无冲突"
  merged_clean=true
else
  conflicts="$(git diff --name-only --diff-filter=U)"
  if [ -z "$conflicts" ]; then
    echo "::error::上游合并失败，且没有可自动处理的冲突文件"
    git merge --abort || true
    exit 1
  fi
  echo "冲突文件（全部采用上游版本）："
  echo "$conflicts"

  was_conflicted() {
    printf '%s\n' "$conflicts" | grep -Fxq -- "$1"
  }

  for file in $conflicts; do
    if git cat-file -e ":3:$file" 2>/dev/null; then
      git checkout --theirs -- "$file"
      git add -- "$file"
      echo "采用上游版本：$file"
    else
      # 上游删除了该文件，跟随上游删除。
      git rm -f -- "$file"
      echo "跟随上游删除：$file"
    fi
  done

  if was_conflicted "$updates_file"; then
    # 取上游版本后重新应用本 fork 的更新仓库地址。
    sed -i -E "s|const val REPOSITORY = \"[^\"]*\"|const val REPOSITORY = \"${fork}\"|" "$updates_file"
    if ! grep -q "const val REPOSITORY = \"${fork}\"" "$updates_file"; then
      echo "::error::无法在上游新版本中重新应用更新仓库地址"
      git merge --abort || true
      exit 1
    fi
    if ! grep -q "UPSTREAM_REPOSITORY = \"${upstream}\"" "$updates_file"; then
      perl -0pi -e "s|( *)const val REPOSITORY = \"${fork}\"|\$1private const val UPSTREAM_REPOSITORY = \"${upstream}\"\n\$1@Suppress(\"unused\")\n\$1const val REPOSITORY = \"${fork}\"|" "$updates_file"
    fi
    git add -- "$updates_file"
  fi

  if was_conflicted "$updates_test"; then
    # 测试断言改为引用 AppUpdate.RELEASES，避免再次跟随仓库地址变化。
    perl -0pi -e 's|assertEquals\("https://github\.com/[^"]*/releases/download/|assertEquals("\$\{AppUpdate.RELEASES\}/download/|' "$updates_test"
    if ! grep -q 'AppUpdate.RELEASES}/download/' "$updates_test"; then
      echo "::error::无法重新应用更新地址测试断言"
      git merge --abort || true
      exit 1
    fi
    git add -- "$updates_test"
  fi

  git commit --no-edit
  echo "上游合并完成：冲突已按上游版本解决"
fi

bash "$(dirname "$0")/apply_fork_patches.sh"

if ! git diff --quiet; then
  git add -A
  if [ "$merged_clean" = "true" ]; then
    git commit -m "chore(brand): 合并上游后重新应用 bkysHGTV 自有改动"
  else
    # 冲突合并刚生成过提交，把补丁并入同一个合并提交。
    git commit --amend --no-edit
  fi
  echo "已重新应用本 fork 的自有改动"
else
  echo "本 fork 自有改动无需调整"
fi
