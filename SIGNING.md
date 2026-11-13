# macOS 签名指南

## 0. 三样东西先分清

| 文件 | 从哪来 | 作用 | 能否提交 |
|---|---|---|---|
| `mv_addon.py` | Muvyo 开发者页下载（本目录已放好） | 签名脚本 | 不必提交（已 .gitignore） |
| `muvyo-signing.json` | Muvyo「第三方插件 → 开发者」用 GitHub 领取 | 作者证书 + 签名私钥 | **绝对不能** |
| `repo-signing.pem` | 本机首次运行 `./sign.sh` 自动生成 | 仓库索引私钥 | **绝对不能** |

作者证书需要 Muvyo **永久授权**才能领取。命名空间就是你的 GitHub 用户名（小写），插件 ID 必须形如 `你的用户名.xxx`——所以先把 `src/yourname.pt-qb` 目录名和 `manifest.json` 里的 `id`、`author` 改掉。

## 1. 环境（本目录已配好，可跳过）

项目里的 `.venv` 已经装好 `cryptography`。`sign.sh` 会自动优先使用它；`.venv` 不存在时会自己创建并安装依赖。

要手动来一遍：

```bash
cd muvyo-pt-qb
python3 -m venv .venv
.venv/bin/pip install cryptography          # 国内慢可以加：-i https://pypi.tuna.tsinghua.edu.cn/simple
.venv/bin/python -c "import cryptography; print(cryptography.__version__)"
```

**不要用 `sudo pip install`**：macOS 的 Homebrew Python 有 PEP 668 保护，会直接报 `externally-managed-environment`；系统自带的 `/usr/bin/python3` 是 3.9，也不建议往里装包。用 venv 最稳。

只有给插件加图标（`manifest.json` 里的 `icon`）时才需要额外装 `Pillow`。

## 2. 一键签名

```bash
cd /Users/pang/WorkBuddy/2026-10-23-11-56-03/muvyo-pt-qb
# 把 muvyo-signing.json 放到这个目录，然后：
./sign.sh
```

脚本依次做四件事：签名插件 → 生成仓库私钥（仅首次）→ 签名 `index.json` → 验签。

换插件目录名后用参数指定：

```bash
PLUGIN_DIR=./src/alice.pt-qb ./sign.sh
```

## 3. 手动分步（等价于上面）

```bash
# ① 签名插件：产物写到 plugins/<插件ID>/，并更新 index.json
.venv/bin/python mv_addon.py sign ./src/yourname.pt-qb -o .

# ② 检查单个插件签名
.venv/bin/python mv_addon.py verify ./plugins/yourname.pt-qb

# ③ 仓库索引签名（首次必须先建私钥，只做一次）
.venv/bin/python .claude/skills/muvyo-addon-publish/scripts/sign_index.py init-key --key repo-signing.pem
.venv/bin/python .claude/skills/muvyo-addon-publish/scripts/sign_index.py sign --key repo-signing.pem
.venv/bin/python .claude/skills/muvyo-addon-publish/scripts/sign_index.py verify
```

签完的目录长这样（只有这些要提交）：

```
index.json            ← 插件清单，sequence 每次 +1
index.json.sig        ← 索引签名，Base64
plugins/yourname.pt-qb/
  manifest.json       明文，方便用户看权限
  encrypted.json      加密后的代码
  README.md
  signature.json      作者签名
```

**顺序很重要**：`sign_index.py sign` 必须在 `mv_addon.py sign` 之后跑。每次重新签名插件都会让 `sequence` +1 并改动 `index.json`，索引签名就失效了，必须重新跑一次索引签名。

## 4. 本地调试免发布

```bash
.venv/bin/python mv_addon.py sign ./src/yourname.pt-qb --zip
# 产物：dist/yourname.pt-qb-0.2.0.zip
```

到 Muvyo 开发者页「本地调试安装」上传。只有**领证的那台 Muvyo** 能装，装上 7 天后自动停用，重传即可；同版本可反复覆盖。

## 5. 发布到 GitHub

```bash
git init && git config core.hooksPath .githooks   # 启用提交检查，拦住源码/私钥
git add .gitignore .githooks .claude sign.sh README.md SIGNING.md index.json index.json.sig plugins
git commit -m "发布 yourname.pt-qb 0.2.0"
git remote add origin git@github.com:你的用户名/muvyo-addons.git
git push -u origin main
```

仓库必须是公开的，`index.json` 放根目录。然后在 Muvyo「第三方插件 → 插件仓库」填 `https://github.com/你的用户名/muvyo-addons` 即可安装。

钩子会在提交时拦下 `src/`、`muvyo-signing.json`、`*.pem`、插件目录里的多余文件和明文 JS。如果被拦，先 `git status` 看是不是把源码加了进去。

## 6. macOS 常见坑

| 报错 | 原因与处理 |
|---|---|
| `ModuleNotFoundError: No module named 'cryptography'` | 用了别的 Python。统一用 `.venv/bin/python`，或直接跑 `./sign.sh` |
| `externally-managed-environment` | Homebrew Python 禁止全局装包，改用 venv |
| `xcrun: error: invalid active developer path` | 系统 python3 缺 Xcode 命令行工具，`xcode-select --install` |
| `找不到签名凭据 muvyo-signing.json` | 文件没放到仓库根目录，或用 `-c /路径/muvyo-signing.json` 指定 |
| `作者证书不是 Muvyo 签发的` | 凭据被改过/不是官方页面下载的，重新领取 |
| `作者证书已过期` | 重新领取证书，旧证书签过的插件仍有效 |
| `插件 ID 必须以你的命名空间开头` | `id` 改成 `你的GitHub用户名.xxx`，目录名同步改 |
| `这张证书不支持加密` | 旧版证书，在开发者页重新领取一次 |
| `私钥与证书不匹配` | `muvyo-signing.json` 里的私钥和证书不是同一对，重新下载 |
| 带图标报缺 Pillow | `.venv/bin/pip install Pillow` |
| `索引已有仓库公钥，请使用原私钥` | 别重新 init-key，找回原来的 `repo-signing.pem`，或用 `--key` 指过去 |

## 7. 备份（签完立刻做）

- `muvyo-signing.json` → 丢了重新领即可，已发布的插件不受影响
- `repo-signing.pem` → **丢了只能换新仓库地址**（Muvyo 记住的是旧公钥），务必存进密码管理器

两者都已在 `.gitignore` 里，不要 `git add -f`。
