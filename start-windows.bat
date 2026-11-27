@echo off
rem NOVAPLAY 一键启动脚本（Windows）
rem 用法：解压项目后，直接双击本文件即可

cd /d "%~dp0"
title NOVAPLAY 新游月历

echo ==============================
echo   NOVAPLAY 新游月历 一键启动
echo ==============================

rem 1. 检测并自动安装 Bun
where bun >nul 2>nul
if %errorlevel% neq 0 (
  echo [1/5] 未检测到 Bun，正在自动安装（约 10 秒）...
  powershell -c "irm bun.sh/install.ps1 | iex"
  set "PATH=%USERPROFILE%\.bun\bin;%PATH%"
) else (
  echo [1/5] Bun 已安装 ✓
)
bun --version

rem 2. 创建 .env 配置文件（已存在则跳过，不会覆盖你的配置）
if not exist .env (
  copy .env.example .env >nul
  echo [2/5] 已创建 .env 配置文件（默认密码 admin2026，可在后台修改）
) else (
  echo [2/5] .env 已存在，保留你的配置 ✓
)

rem 3. 安装依赖
echo [3/5] 安装依赖（首次约 1~2 分钟，之后秒级完成）...
call bun install
if %errorlevel% neq 0 (
  echo 安装依赖失败！请确认已联网，然后重新双击本文件。
  pause
  exit /b 1
)

rem 4. 初始化数据库 + 写入 34 款种子游戏
echo [4/5] 初始化数据库...
call bun run db:push
call bun run db:seed

rem 5. 启动网站
echo [5/5] 启动网站...
echo.
echo   ★ 启动完成后，浏览器打开 http://localhost:3000
echo   ★ 站长后台     http://localhost:3000/admin （密码 admin2026）
echo   ★ 停止网站：直接关闭本窗口
echo.
call bun run dev
pause
