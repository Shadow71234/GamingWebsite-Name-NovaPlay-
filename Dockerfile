# NOVAPLAY 一键部署镜像：docker build -t novaplay . && docker run -d -p 3000:3000 -v novaplay-data:/app/db novaplay
FROM oven/bun:1

WORKDIR /app

# 源码 + 依赖一起复制，容器内完成安装与构建
COPY . .
RUN bun install --frozen-lockfile

# 容器内数据库固定放在 /app/db（配合挂载卷持久化）
ENV DATABASE_URL=file:/app/db/custom.db
ENV NODE_ENV=production

RUN bun run build

# 数据库目录作为卷挂载，容器重建后数据不丢
VOLUME /app/db

EXPOSE 3000

# 首次启动自动建库 + 写入种子游戏（upsert 幂等，重复执行无副作用）
CMD ["sh", "-c", "bun run db:push && bun run db:seed && bun run start"]
