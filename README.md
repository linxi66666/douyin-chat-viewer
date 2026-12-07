# 群聊查询页（抖音私信导出 · 单页离线查看器）

一个纯静态页面：把导出的 JSON 拖进去就能查——谁说过话、谁一句没说、每个人说过什么、某个词被谁提过。

没有后端、没有构建步骤，数据只在你自己的浏览器里解析。

## 打开方式

**在线（GitHub Pages）**：直接开仓库 Pages 地址即可。页面会自动读取 `datasets.json` 里列的第一个数据集。

**本地**：双击 `index.html`。`file://` 下浏览器会拦截 `datasets.json` 的自动读取，所以本地用拖拽 / 选文件即可。

**带参数**：`index.html?d=data/7715062526441947706.json`

## 换数据

三种都行，页面会当场重算，**不需要重新生成页面**：

1. 点右上「换数据」→ 拖入新的导出 JSON（`{"meta":...,"messages":[...]}` 原始格式就行，页面自己聚合）。
2. 把新 JSON 丢进 `data/`，改 `datasets.json`，下拉框切换。
3. URL 加 `?d=<文件路径>`。

另外可以再拖一个 `roster.json`：它只用来补"没说过话"名单（成员名单 + 管理员 + 旧昵称别名）。不拖也能用，只是"没说过话"只剩系统消息里出现过的人。

## 功能

- **发言人**：按条数 / 字数 / 首末发言 / 昵称排序，每人显示类型构成、占比、首次与最后发言；点进去看他全部发言（按日期分段），可复制 / 导出单人 TXT。
- **没说过话**：名单里一条没说的，管理员单独标出，并注明"名单外"发言人（说过话但不在名单）。
- **消息流**：类型筛选、日期区间、关键词高亮（正文 / 人名 / 引用内容一起搜）、分批加载。
- 搜索时发言人榜自动按命中条数重排，每人挂"命中 N"。

## 目录

```
index.html                 页面本体（自带解析器，无依赖）
datasets.json              站内数据集清单
data/<会话ID>.json          压缩后的数据（约 1.6 MB / 2.7 万条）
```

## 部署到 GitHub Pages

### A. 网页上传（浏览器已登录，不用令牌）

1. 打开 https://github.com/new ，仓库名填 `douyin-chat-viewer`，选 Public，Create repository。
2. 在新仓库页点 **uploading an existing file**，把本目录里的 `index.html`、`datasets.json`、`README.md`、`.nojekyll` 拖进去；再把 `data` 文件夹整体拖进去，Commit changes。
3. 仓库 **Settings → Pages** → Source 选 *Deploy from a branch* → Branch `main` / `/ (root)` → Save。
4. 等 1 分钟左右，打开 `https://<你的用户名>.github.io/douyin-chat-viewer/`。

### B. 命令行（需要 Personal Access Token，勾 `repo` 权限）

```powershell
.\push.ps1 -Token ghp_xxxxxxxxxxxxxxxx
```

脚本会校验令牌、建仓库、推送、开 Pages，最后打印网址。仓库已存在时会直接推。

## 注意

`data/` 里的文件是**完整聊天记录原文**。仓库公开 = 任何人拿到网址都能读。要只公开页面、不公开数据：

```bash
git rm -r --cached data && echo "data/" >> .gitignore && git commit -m "keep data out" && git push
```

页面会退回"拖入 JSON 才能看"的模式，功能不变。
