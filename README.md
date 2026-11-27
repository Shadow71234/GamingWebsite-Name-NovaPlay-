# NOVAPLAY 新游月历

**2026 年 11 月游戏发售表 · Linear 风格全栈网站**

技术栈：Next.js 16 · Prisma · SQLite · Tailwind CSS 4 · shadcn/ui · Bun

## 截图预览

| 首页 | 日历视图 |
| :---: | :---: |
| ![首页](docs/screenshot-home.png) | ![日历](docs/screenshot-calendar.png) |

| 详情弹窗 | 移动端 |
| :---: | :---: |
| ![详情弹窗](docs/screenshot-detail.png) | ![移动端](docs/screenshot-mobile.png) |

## 简介

NOVAPLAY 是一个专注「本月新游发售」的游戏发售库网站，按 Linear 暗黑设计语言打造：深色画布、薰衣草蓝主色、负字距排版与细腻的高光描边。

内置 34 款当月游戏种子数据（GTA VI、使命召唤、战神等），支持手动维护、账号注册与心愿单收藏，并提供独立站长后台 `/admin` 与 RAWG API 手动同步能力。

## 功能特性

- **发售列表**：卡片网格 + 搜索 + 平台/类型筛选 + 旗舰精选横排
- **日历视图**：整月网格，每天显示当日发售游戏，点击查看详情
- **动态发售状态**：`已发售` / `今日发售` / `未发售` / `日期待定` 徽章按当天日期实时计算，跨日自动翻转，不存库
- **详情弹窗**：封面、中文名、简介、平台、类型、开发商、标签、发售日期与状态
- **账号系统**：注册 / 登录（scrypt 散列 + HMAC 签名 httpOnly Cookie，30 天）
- **心愿单**：登录用户一键收藏，心愿单角标实时计数
- **站长后台 `/admin`**（前台无任何入口）：
  - 游戏 CRUD：新增、编辑、删除、设为旗舰
  - RAWG 同步：手动拉取当月发售数据（见下文）
  - 站长设置：网页端配置 RAWG key、修改管理密码，无需碰服务器文件
- **手动同步设计**：**没有任何定时任务**，数据只在站长点击「同步」按钮时更新，其余时间完全以数据库中人工维护的数据为准

## 技术栈

| 层 | 技术 |
| :--- | :--- |
| 框架 | Next.js 16（App Router，单路由多视图 + 独立 `/admin` 路由） |
| 数据库 | Prisma ORM + SQLite（一个文件就是整个数据库，零部署成本） |
| 样式 | Tailwind CSS 4 + shadcn/ui + Linear 设计 token |
| 认证 | Node crypto scrypt 散列 + HMAC-SHA256 签名 Cookie |
| 运行时 | Bun（推荐，也兼容 Node.js ≥ 20） |

## 快速开始

**三种方式按需选一种，都是"一条命令 / 双击一下"的事：**

| 你的情况 | 用哪种方式 |
| :--- | :--- |
| 想在自己电脑上跑起来看看 | 方式一：本地一键运行 |
| 有服务器 / NAS / 会用 Docker | 方式二：Docker 一键部署 |
| 想放到公网给所有人访问 | 方式三：云端一键部署（Render） |

### 方式一：本地一键运行（推荐新手）

**macOS / Linux**：下载或克隆本项目，进入项目文件夹，运行一条命令：

```bash
bash start.sh
```

**Windows**：下载解压后，直接**双击 `start-windows.bat`**。

然后什么都不用管——脚本会自动完成全部事情：

1. 电脑上没有 Bun？自动帮你安装
2. 自动创建 `.env` 配置文件
3. 自动安装所有依赖
4. 自动建好数据库并写入 34 款游戏
5. 自动启动网站，提示你打开 http://localhost:3000

> 首次运行约需 2~3 分钟（下载依赖），以后再启动就是秒开。
> 停止网站：macOS/Linux 按 `Ctrl+C`；Windows 直接关掉黑窗口。
> 站长后台：http://localhost:3000/admin ，初始密码 `admin2026`（登录后可在"站长设置"里修改）。

### 方式二：Docker 一键部署（服务器 / NAS）

安装了 Docker 的机器上，进入项目文件夹执行：

```bash
docker compose up -d
```

完事。打开 `http://服务器IP:3000` 即可使用。数据库存在 Docker 卷里，容器删除重建数据不丢；改密码或填 RAWG key 直接编辑 `docker-compose.yml` 里的 environment 部分，然后 `docker compose up -d` 重建即可。

### 方式三：云端一键部署（Render，免费套餐可用）

Fork 本仓库到你自己的 GitHub 账号下，然后点这个按钮（把 `你的用户名` 换成你的 GitHub 用户名）：

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/你的用户名/novaplay)

Render 会自动读取仓库里的 `render.yaml`：构建、建库、写种子数据、启动，全程零操作，部署完给你一个 `xxx.onrender.com` 的公网地址。

> 免费套餐在重新部署时会重置数据。需要数据长期保存，把 `render.yaml` 里的 `plan` 改为 `starter` 并取消 `disk` 部分的注释（约 $7/月），或改用方式二 Docker 自托管。

## RAWG 手动同步

1. 到 [rawg.io/apidocs](https://rawg.io/apidocs) 免费申请 API key
2. 进入 `/admin` → 站长设置 → 粘贴 key → 保存（key 只写入服务器端 `.env`，浏览器与数据库中均不落盘）
3. 点击「同步本月发售数据」：拉取当月 RAWG 发售表，新游戏以 `rawg-` 前缀 slug 入库，已收录游戏只更新日期 / 平台 / 封面，**不覆盖人工维护的中文名、简介与标签**
4. 同步只在这一步发生——没有任何 cron 或前端轮询，不点按钮数据永不变化

## 手动安装（想了解每一步在做什么再看）

<details>
<summary><b>点开查看分步安装</b></summary>

**第 0 步：安装 Bun**

```powershell
# Windows（PowerShell）
powershell -c "irm bun.sh/install.ps1 | iex"
```

```bash
# macOS / Linux
curl -fsSL https://bun.sh/install | bash
```

装完重开终端，`bun --version` 能打印版本号即成功。

> 也可用 Node.js 20+（nodejs.org 下载），把 `bun` 换成 `npm run`，种子命令换成 `npx tsx scripts/seed.ts`。

**第 1 步：下载项目**

```bash
git clone https://github.com/你的用户名/novaplay.git
cd novaplay
```

或网页上点绿色 Code 按钮 → Download ZIP → 解压。

**第 2 步：安装依赖**

```bash
bun install        # 看到 827 packages installed 即成功
```

**第 3 步：创建 .env 配置文件**

```bash
cp .env.example .env            # macOS / Linux
copy .env.example .env          # Windows
```

默认内容不改也能直接运行。三个配置项：

| 配置项 | 要不要改 | 说明 |
| :--- | :--- | :--- |
| `DATABASE_URL` | 不用改 | 数据库文件位置，保持默认 |
| `ADMIN_PASSWORD` | 建议改 | 后台登录密码，留空则默认 `admin2026`，至少 6 位 |
| `RAWG_API_KEY` | 可以留空 | 之后随时在网页后台填 |

**第 4 步：初始化数据库**

```bash
bun run db:push    # 看到 Your database is now in sync ✅
bun run db:seed    # 看到 done, 34 games in db ✅
```

**第 5 步：启动**

```bash
bun run dev        # 看到 Ready in xxx ms 后打开 http://localhost:3000
```

按 `Ctrl + C` 停止。

</details>

### 常见问题

| 问题 | 解决办法 |
| :--- | :--- |
| `command not found: bun` | 没装成功，或装完没重开终端 |
| 提示 3000 端口被占用 | 换端口启动：`bunx next dev -p 3001`，然后访问 localhost:3001 |
| `bun run db:seed` 报错 | 先确认 `.env` 已创建，且 `db:push` 已成功 |
| 页面能开但没有游戏数据 | `db:seed` 没跑成功，重新执行一次 |

## 项目结构

```
novaplay/
├── src/
│   ├── app/
│   │   ├── page.tsx              # 前台首页（列表 / 日历 / 详情 / 心愿单）
│   │   ├── admin/page.tsx        # 站长后台（前台无入口，直接访问 /admin）
│   │   └── api/                  # auth · games · wishlist · sync · admin/settings
│   ├── components/hub/           # admin-view · calendar-view · game-card · auth-dialog · shared
│   └── lib/                      # db · auth · types · games(种子数据) · serialize
├── prisma/schema.prisma          # User / Game / WishlistItem（级联删除）
├── scripts/seed.ts               # 34 款种子游戏 upsert
├── start.sh / start-windows.bat  # 本地一键启动脚本
├── Dockerfile / docker-compose.yml / render.yaml  # Docker 与云端一键部署
├── docs/                         # README 引用的 4 张截图
└── db/                           # SQLite 数据文件（运行后生成，不入库）
```

## 安全说明

- `.env` 已被 `.gitignore` 排除，**永远不会**提交到仓库；仓库只含 `.env.example` 模板
- RAWG key 仅存在于服务端 `process.env`，所有相关 API 只回传「已配置」布尔值与尾号 4 位
- 管理密码默认 `admin2026`，仅用于本地开发；部署到公网前请务必在 `/admin` 站长设置中修改
- Cookie 采用 HMAC-SHA256 签名的 httpOnly Cookie，有效期 30 天

## License

[MIT](LICENSE)
