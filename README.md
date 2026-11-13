# PT 站点搜索（Muvyo 第三方插件）

在 Muvyo 里搜索 **观众 / PTer / OurBits / TTG / 憨憨 / 春天** 这 6 个 NexusPHP 站点，按 Muvyo 的**种子文件**能力返回 `.torrent` 下载描述：**Muvyo 取回原始种子并交给已配置的 qBittorrent / aria2 下载，完成后自动上传到目标网盘**。

插件只做搜索与「给出种子地址 + 取种子用的请求头」，不连下载器、不写文件、不需要中转程序。

## 安装

1. Muvyo →「第三方插件」→「插件仓库」→ 添加本仓库地址：`https://github.com/<用户名>/<仓库名>`（Muvyo 会自动读取默认分支根目录的 `index.json`）；
2. 在仓库列表里找到「PT 站点搜索」→ 安装；
3. 之后本仓库有新版本时会显示「可更新」。

> 「本地调试安装」上传的 zip 只有 7 天有效期且绑定那一台机器，重新上传才能继续用；正式使用请从插件仓库安装。

## 工作原理

```
手动搜索 / 订阅 ──> search()：逐站（开关打开的内置站点）请求 torrents.php，解析种子列表
                    每条结果返回：
                      link_type = "torrent"
                      torrent = { url: download.php?id=…&https=1,
                                  headers: { User-Agent, Cookie, Referer } }

Muvyo ──> 用上面的地址与请求头取回 .torrent（≤4 MiB、v1/混合种子）
        ──> 原始字节交给已配置的 BT 下载器（qBittorrent / aria2）
        ──> 下载完成后走 Muvyo 自己的网盘上传流程
```

每站的 Cookie：优先用该站那行手填的，留空则用 CookieCloud 里该域名的（本地 AES-128-CBC 解密）。

## 设置页：一行一个站点

| 分组 | 配置项 | 说明 |
|---|---|---|
| **站点与 Cookie** | 6 组：`site_*` 站点开关（左）+ `cookie_*` Cookie（右） | 开关决定搜不搜；Cookie 留空即走 CookieCloud |
| **CookieCloud** | `cc_enable` / `cc_uuid` / `cc_password` | 地址填顶部「服务地址」；每组搜索前同步一次 |
| **搜索条件** | `search_area` / `search_mode` / `max_items` / `free_only` | 各站同一套 NexusPHP 查询参数 |
| **高级** | `ua` / `debug` | UA 要和你浏览器一致，`cf_clearance` 才对得上；debug 打更多日志 |

没有「主站地址 / 主站 Cookie / 更多站点 / FlareSolverr」这些选项了——站点是内置固定的 6 个，CF 靠 CookieCloud 同步下来的 `cf_clearance` 过。

## 用之前（Muvyo 侧）

1. 启用 **BT 下载器**（qBittorrent / aria2），打开「资源搜索接入」；用订阅再开「订阅接入」；
2. 目标网盘（115 等）配置可上传、非根目录的保存目录；
3. 插件里填 CookieCloud（或在该站那行右边手填 Cookie）。

## 每轮固定输出的诊断日志

```
[CookieCloud] 已同步 4 个域名、21 条 Cookie，覆盖 4/6 个站点；缺 ourbits.club、springsunday.net
[站点] 共 6 个：观众(CookieCloud/6 条)、PTer(CookieCloud/5 条)、OurBits(无)…
[站点] 观众：cookie=CookieCloud/6 条 → 12 条
[站点] OurBits：cookie=无 → 失败：没有 ourbits.club 的 Cookie…
[搜索] 「老虎出更」link_types=115/torrent → 观众 12 / PTer 5，合计 17 条（免费 3）；站点 成功 2 / 失败 1 / 跳过 0
```

## 版本

- **0.11.4**：站点与 Cookie 回到「一行一个站点」——左开关 / 右 Cookie 框，两个控件都不带说明文字（行高最小）；Cookie 留空即走 CookieCloud。
- 0.11.1–0.11.3：界面微调（去掉顶部跳转链接、CookieCloud 分组排版、站点区压缩试验）。
- 0.11.0：界面重排为「一行一个站点」，去掉主站地址、主站 Cookie、更多站点与 FlareSolverr。
- 0.10.x：多站点（`extra_sites` 文本行）、CookieCloud 同步、逐站诊断日志。
- 0.9.x：接入 CookieCloud（AES-128-CBC 本地解密）。
- 0.7–0.8：改用 Muvyo 的 `torrent` 能力，移除本地中转与 qB 直连。
- 0.6 及更早：自行下载种子、算 infohash、直连 qB WebUI（已废弃）。

## 签名 / 发布

```sh
./sign.sh
python3 mv_addon.py verify ./plugins/asd2317419.pt-qb
```

本地调试安装用 `dist/asd2317419.pt-qb-<版本>.zip`（7 天有效、绑机器）；正式发布走本仓库：签名后 `git push`，Muvyo 端会看到「可更新」。
