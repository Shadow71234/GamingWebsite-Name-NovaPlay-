<div align="center">

# NOVAPLAY 新游月历

**2026 年 11 月游戏发售表 · Linear 风格全栈网站**

Next.js 16 · Prisma · SQLite · Tailwind CSS 4 · shadcn/ui

</div>

<div align="center">

| 首页 | 日历 |
| --- | --- |
| ![首页](docs/screenshot-home.png) | ![日历](docs/screenshot-calendar.png) |

| 详情弹窗 | 移动端 |
| --- | --- |
| ![详情](docs/screenshot-detail.png) | ![移动端](docs/screenshot-mobile.png) |

</div>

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
| --- | --- |
| 框架 | Next.js 16（App Router，单路由多视图 + 独立 `/admin` 路由） |
| 数据库 | Prisma ORM + SQLite（零部署成本） |
| 样式 | Tailwind CSS 4 + shadcn/ui + Linear 设计 token |
| 认证 | Node crypto scrypt 散列 + HMAC-SHA256 签名 Cookie |
| 运行时 | Bun（Node.js 亦可） |

## 快速开始

### 环境要求

- Bun ≥ 1.1（或 Node.js ≥ 20 + npm/pnpm）
- 一个 SQLite 数据库目录（仓库已含 `db/`）

### 安装步骤

```bash
# 1. 克隆
git clone https://github.com/你的用户名/novaplay.git
cd novaplay

# 2. 安装依赖
bun install        # 或 npm install

# 3. 配置环境变量
cp .env.example .env
#    编辑 .env：设置 DATABASE_URL，按需填写 ADMIN_PASSWORD / RAWG_API_KEY

# 4. 初始化数据库并写入 34 款种子游戏
bun run db:push
bun run db:seed

# 5. 启动开发服务器
bun run dev
```

打开 http://localhost:3000 即可访问；站长后台在 http://localhost:3000/admin。

### 生产构建

```bash
bun run build
bun run start
```

## RAWG 手动同步

1. 到 [rawg.io/apidocs](https://rawg.io/apidocs) 免费申请 API key
2. 进入 `/admin` → 站长设置 → 粘贴 key → 保存（key 只写入服务器端 `.env`，浏览器与数据库中均不落盘）
3. 点击「同步本月发售数据」：拉取当月 RAWG 发售表，新游戏以 `rawg-` 前缀 slug 入库，已收录游戏只更新日期 / 平台 / 封面，**不覆盖人工维护的中文名、简介与标签**
4. 同步只在这一步发生——没有任何 cron 或前端轮询，不点按钮数据永不变化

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
├── docs/                         # 截图
└── db/                           # SQLite 数据文件（不入库）
```

## 安全说明

- `.env` 已被 `.gitignore` 排除，**永远不会**提交到仓库；仓库只含 `.env.example` 模板
- RAWG key 仅存在于服务端 `process.env`，所有相关 API 只回传「已配置」布尔值与尾号 4 位
- 管理密码默认 `admin2026`，仅用于本地开发；部署到公网前请务必在 `/admin` 站长设置中修改
- Cookie 采用 HMAC-SHA256 签名的 httpOnly Cookie，有效期 30 天

## License

[MIT](LICENSE)
