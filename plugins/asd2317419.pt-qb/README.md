# PT 站点搜索（Muvyo 第三方插件）

在 Muvyo 里搜索 **观众 / PTer / OurBits / TTG / 憨憨 / 春天** 这 6 个 NexusPHP 站点，按 Muvyo 的「种子文件」能力返回 `.torrent` 下载描述：Muvyo 取回原始种子、校验后交给已配置的 **qBittorrent / aria2** 下载，完成后再走 Muvyo 自己的网盘上传流程。

插件不连下载器、不写文件、不需要中转程序，只做「搜索 + 给出种子地址和取种子要用的请求头」。

## 设置页：一行一个站点

「站点与 Cookie」两列：**左边开关、右边该站的 Cookie 框**，一行一个站点。

```
[✓] 观众        Cookie [ 留空 → 用 CookieCloud ]
[✓] PTer        Cookie [                          ]
[✓] OurBits     Cookie [                          ]
[✓] TTG         Cookie [                          ]
[✓] 憨憨        Cookie [                          ]
[✓] 春天        Cookie [                          ]
```

- **开关**：要不要搜这个站，默认全开。
- **Cookie**：这个站自己的 Cookie，**留空就用 CookieCloud** 里该域名的。两者都在时以手填为准。
- 一行只有两格，所以「一个站点 = 开关 + Cookie」正好占满一行；两个站挤一行会放不下 Cookie 框。
- 站点域名：观众 `audiences.me`、PTer `pterclub.net`、OurBits `ourbits.club`、TTG `totheglory.im`、憨憨 `hhanclub.net`、春天 `springsunday.net`。

## Cookie 从哪来

**① CookieCloud（推荐，Cookie 那列留空）**

1. 自建 CookieCloud 服务（例：`docker run -p 8088:8088 easychen/cookiecloud`）；
2. 浏览器装 CookieCloud 插件，服务器填这个地址、设一个密码，**逐个登录这 6 个站**并点一次同步；
3. 插件里：「CookieCloud」组填地址（顶部「服务地址」）、UUID、密码，打开「从 CookieCloud 同步 Cookie」。

插件每轮搜索前拉一次，在本地用 AES-128-CBC 解密（密钥 = `md5(密码 + UUID)`），再按域名分给各站点。

**② 站点那行手填**

不想用 CookieCloud，就把该站的 Cookie 粘到它那行右边的框里。两者都在时**以手填为准**。

## 用之前：Muvyo 这边要准备好

1. **启用 BT 下载器**（qBittorrent 或 aria2），打开它的「资源搜索接入」；用订阅再开「订阅接入」；
2. 目标网盘（115 等）配置可上传、非根目录的保存目录。

插件不需要下载器地址与账号。

## 为什么给种子文件，而不是磁力

磁力只有一个 infohash，下载器必须再通过 tracker 把元数据要回来；而 qB 的 UA 是编译期写死的（没有任何设置项），遇到按 UA 拦下载器的站点就会永远停在「获取元数据」。种子文件自带元数据，而且由 **Muvyo** 用插件给的浏览器 UA + Cookie 去取，不受这个限制。

## 每轮都会打印的日志（不需要开调试）

```
[CookieCloud] 已同步 4 个域名、21 条 Cookie，覆盖 4/6 个站点；缺 ourbits.club、springsunday.net
[站点] 共 6 个：观众(CookieCloud/6 条)、PTer(CookieCloud/5 条)、OurBits(无)、TTG(CookieCloud/4 条)、憨憨(无)、春天(无)
[站点] 观众：cookie=CookieCloud/6 条 → 12 条
[站点] PTer：cookie=CookieCloud/5 条 → 5 条
[站点] OurBits：cookie=无 → 失败：没有 ourbits.club 的 Cookie：在「OurBits」那行右边填一次…
[搜索] 「老虎出更」link_types=115/torrent → 观众 12 / PTer 5，合计 17 条（免费 3）；站点 成功 2 / 失败 1 / 跳过 0
[搜索] 前几条：观众：老虎出更 2160p DV [27.9GB] / PTer：Tiger.on.the.Beat.1988.2160p…
[搜索] 返回 17 条
```

| 日志 | 说明 |
|---|---|
| `[CookieCloud] … 覆盖 4/6 个站点；缺 …` | 同步到几个域名/几条 Cookie，还缺哪些站 |
| `[站点] 共 N 个：名字(来源/条数)` | 来源是 `CookieCloud` / `手填` / `无` |
| `[站点] 名字：cookie=… → N 条` | 该站结果；0 条会注明「没搜到，可能真没有」 |
| `[站点] 名字：cookie=… → 失败：原因` | 单站失败不影响其它站 |
| `[搜索] … 站点 成功 X / 失败 Y / 跳过 Z` | 跳过＝剩余时间不够 |

## 配置项

| 分组 | 配置项 | 说明 |
|---|---|---|
| 站点与 Cookie | 6 行：站点开关（左）+ 该站 Cookie（右） | 开关决定搜不搜；Cookie 留空就走 CookieCloud |
| CookieCloud | 同步开关 / UUID / 密码 | 地址填在顶部「服务地址」 |
| 搜索条件 | 搜索范围、关键词匹配、条数上限、只免费 | 各站同一套查询参数 |
| 高级 | 浏览器 UA、调试日志 | UA 要和你浏览器一致，CookieCloud 里的 `cf_clearance` 才对得上 |

## 搜不到 / 没反应？

| 日志 | 原因 |
|---|---|
| `[种子] 这次 Muvyo 只收 115/magnet，不含 torrent…` | Muvyo 侧没启用 BT 下载器或没开接入（订阅还要开「订阅接入」） |
| `[站点] XX：cookie=无 → 失败：没有 xx 的 Cookie` | 该站没 Cookie：在它那行右边填一次，或去浏览器登录该站后同步 CookieCloud |
| `[站点] XX：… → 失败：XX 被 Cloudflare 拦截…` | Cookie 里缺 `cf_clearance` 或 UA 和浏览器不一致：重新同步 CookieCloud，并把「浏览器 UA」改成你浏览器的真实 UA |
| `[站点] XX：… → 失败：XX 返回 403/521` | 站点风控或维护 |
| 各站都成功但 `合计 0 条` | 站点真没有这个资源（看后面的 `[诊断]`） |
| 各站成功、`返回 N 条`，Muvyo 仍 `title_matched=0` | 条目被 Muvyo 丢了（类型或请求头不被接受） |

## 权限说明

- 联网域名：`audiences.me`、`pterclub.net`、`ourbits.club`、`totheglory.im`、`hhanclub.net`、`springsunday.net`（各含 `*.` 子域）
- 服务地址：你自建的 CookieCloud
- 不接触下载器、网盘与本机文件

## 已知限制

- 只支持 NexusPHP 结构（`torrents.php?search=` + `download.php?id=`）。
- 站点固定为内置这 6 个；再加站点要同时改插件的联网白名单和代码里的站点表。
- 搜索页为 HTML 解析，站点改版后可能需要更新版本。
