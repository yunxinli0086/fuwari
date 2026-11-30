# 多阶段构建：Node 环境编译 → Nginx 托管静态文件
# 在项目根目录执行：docker build -t fuwari-blog -f deploy/Dockerfile .

FROM node:22-alpine AS builder
WORKDIR /app
RUN corepack enable && corepack prepare pnpm@9.14.4 --activate
COPY . .
RUN pnpm config set registry https://registry.npmmirror.com \
    && pnpm install --frozen-lockfile \
    && pnpm build

FROM nginx:1.27-alpine
COPY --from=builder /app/dist /usr/share/nginx/html
COPY deploy/nginx-docker.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
