#!/usr/bin/env bash
# NOVAPLAY 一键启动脚本（macOS / Linux）
# 用法：进入项目文件夹，运行  bash start.sh
# 脚本会自动：安装 Bun(如缺失) → 创建 .env → 安装依赖 → 初始化数据库 → 启动网站
set -e
cd "$(dirname "$0")"

echo "=============================="
echo "  NOVAPLAY 新游月历 一键启动"
echo "=============================="

# 1. 检测并自动安装 Bun
if ! command -v bun >/dev/null 2>&1; then
  echo "[1/5] 未检测到 Bun，正在自动安装（约 10 秒）..."
  curl -fsSL https://bun.sh/install | bash
  export PATH="$HOME/.bun/bin:$PATH"
else
  echo "[1/5] Bun 已安装 ✓"
fi
echo "      Bun 版本: $(bun --version)"

# 2. 创建 .env 配置文件（已存在则跳过，不会覆盖你的配置）
if [ ! -f .env ]; then
  cp .env.example .env
  echo "[2/5] 已创建 .env 配置文件（默认密码 admin2026，可在后台修改）"
else
  echo "[2/5] .env 已存在，保留你的配置 ✓"
fi

# 3. 安装依赖
echo "[3/5] 安装依赖（首次约 1~2 分钟，之后秒级完成）..."
bun install

# 4. 初始化数据库 + 写入 34 款种子游戏（幂等，可重复执行）
echo "[4/5] 初始化数据库..."
bun run db:push
bun run db:seed

# 5. 启动网站
echo "[5/5] 启动网站..."
echo ""
echo "  ★ 启动完成后，浏览器打开 http://localhost:3000"
echo "  ★ 站长后台     http://localhost:3000/admin （密码 admin2026）"
echo "  ★ 停止网站：按 Ctrl+C"
echo ""
bun run dev
