#!/usr/bin/env bash
# 一键把 christmas-tree-v17.6 部署到 GitHub Pages
#
# 用法：
#   GH_TOKEN=ghp_xxx ./deploy.sh                 # 默认仓库名 christmas-tree-v17.6
#   GH_TOKEN=ghp_xxx ./deploy.sh my-tree-name    # 自定义仓库名
#
# Token 需要 classic PAT 的 repo 权限（或 fine-grained 的 Contents + Pages 读写）。

set -euo pipefail

TOKEN="${GH_TOKEN:-${1:-}}"
if [ -z "$TOKEN" ]; then
  echo "缺少 Token：请用 GH_TOKEN=ghp_xxx ./deploy.sh 运行" >&2
  exit 1
fi

REPO_NAME="${2:-christmas-tree-v17.6}"
API="https://api.github.com"
AUTH="Authorization: Bearer $TOKEN"

OWNER=$(curl -sf -H "$AUTH" "$API/user" | python3 -c 'import sys,json;print(json.load(sys.stdin)["login"])') || {
  echo "Token 无效或已过期。" >&2; exit 1;
}
echo "账号：$OWNER   仓库：$REPO_NAME"

# 1) 创建仓库（已存在则跳过）
CODE=$(curl -s -o /tmp/gh_repo.json -w '%{http_code}' -X POST "$API/user/repos" \
  -H "$AUTH" -H "Accept: application/vnd.github+json" \
  -d "{\"name\":\"$REPO_NAME\",\"description\":\"Particle Christmas tree · single-file HTML\",\"private\":false,\"has_issues\":false,\"has_wiki\":false}")
if [ "$CODE" = "201" ]; then
  echo "已创建仓库 $OWNER/$REPO_NAME"
elif [ "$CODE" = "422" ]; then
  echo "仓库已存在，继续推送"
else
  echo "创建仓库失败（HTTP $CODE）："; cat /tmp/gh_repo.json; exit 1
fi

# 2) 推送代码
cd "$(dirname "$0")"
git init -q 2>/dev/null || true
git add -A
git -c user.name="${GIT_AUTHOR_NAME:-$OWNER}" -c user.email="${GIT_AUTHOR_EMAIL:-$OWNER@users.noreply.github.com}" \
  commit -qm "christmas-tree-v17.6" 2>/dev/null || echo "没有新改动，直接推送"
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin "https://x-access-token:$TOKEN@github.com/$OWNER/$REPO_NAME.git"
git push -q -f origin main
echo "已推送 main 分支"

# 3) 开启 GitHub Pages（main / root）
PCODE=$(curl -s -o /tmp/gh_pages.json -w '%{http_code}' -X POST "$API/repos/$OWNER/$REPO_NAME/pages" \
  -H "$AUTH" -H "Accept: application/vnd.github+json" \
  -d '{"source":{"branch":"main","path":"/"}}')
if [ "$PCODE" = "201" ] || [ "$PCODE" = "409" ]; then
  echo "GitHub Pages 已开启"
else
  echo "自动开启 Pages 失败（HTTP $PCODE），请在仓库 Settings → Pages 选择 main / root"
  cat /tmp/gh_pages.json
fi

echo
echo "仓库：https://github.com/$OWNER/$REPO_NAME"
echo "网站：https://$OWNER.github.io/$REPO_NAME/   （首次构建约需 1 分钟）"
