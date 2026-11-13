#!/bin/sh
# Muvyo 插件一键签名（macOS / Linux）
# 用法：./sign.sh
# 前置：muvyo-signing.json 放在本目录（或用 -c 参数传给 mv_addon.py）
set -e
cd "$(dirname "$0")"

PLUGIN_DIR="${PLUGIN_DIR:-./src/asd2317419.pt-qb}"
REPO_KEY="${REPO_KEY:-repo-signing.pem}"
INDEX_TOOL=".claude/skills/muvyo-addon-publish/scripts/sign_index.py"

# 1. 找 Python：优先用项目虚拟环境
if [ -x ".venv/bin/python" ]; then
  PY=".venv/bin/python"
else
  PY="python3"
  echo "→ 未找到 .venv，使用系统 python3（$($PY -V 2>&1)）"
  if ! $PY -c "import cryptography" 2>/dev/null; then
    echo "→ 缺少 cryptography，正在创建虚拟环境并安装依赖…"
    $PY -m venv .venv
    PY=".venv/bin/python"
    $PY -m pip install --quiet --upgrade pip
    $PY -m pip install --quiet cryptography
  fi
fi

# 2. 检查签名凭据
if [ ! -f "muvyo-signing.json" ]; then
  echo "✗ 找不到 muvyo-signing.json"
  echo "  在 Muvyo「第三方插件 → 开发者」用 GitHub 领取证书，把下载的文件放到：$(pwd)"
  exit 1
fi

# 3. 检查插件目录
if [ ! -f "$PLUGIN_DIR/manifest.json" ]; then
  echo "✗ 找不到 $PLUGIN_DIR/manifest.json"
  echo "  确认 PLUGIN_DIR 是否指向正确的源码目录，例如：PLUGIN_DIR=./src/alice.pt-qb ./sign.sh"
  exit 1
fi

echo "→ 签名插件：$PLUGIN_DIR"
$PY mv_addon.py sign "$PLUGIN_DIR" -o .

# 4. 仓库索引签名（首次会自动生成私钥并写入 public_key）
if [ ! -f "$REPO_KEY" ]; then
  echo "→ 首次发布：生成仓库签名私钥 $REPO_KEY"
  $PY "$INDEX_TOOL" init-key --key "$REPO_KEY"
  echo "  ⚠️  请立刻备份 $REPO_KEY 到密码管理器；丢了以后只能换新仓库地址"
fi

echo "→ 签名仓库索引 index.json"
$PY "$INDEX_TOOL" sign --key "$REPO_KEY"
$PY "$INDEX_TOOL" verify

echo
echo "✓ 完成。接下来提交（只提交签名产物）："
echo "    git add index.json index.json.sig plugins"
echo "    git commit -m \"发布插件\" && git push"
echo "  凭据与私钥已在 .gitignore 里，不要提交。"
