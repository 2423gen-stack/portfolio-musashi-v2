# Stage 1: Astro フロントエンド静的ビルド
FROM node:22-alpine AS frontend-builder
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY astro.config.mjs tailwind.config.mjs tsconfig.json ./
COPY public ./public
COPY src ./src
RUN npm run build

# Stage 2: Fortran バックエンドネイティブコンパイル
FROM alpine:3.21 AS fortran-builder
WORKDIR /build
RUN apk add --no-cache gfortran musl-dev
COPY backend/musashi_api.f90 ./
RUN gfortran -O3 -Wall -Wextra -Werror -o /musashi_api musashi_api.f90

# Stage 3: 超軽量 Nginx + Fortran 1コンテナ統合ランタイム
FROM nginx:alpine
RUN apk add --no-cache fcgiwrap spawn-fcgi libgfortran libquadmath
COPY --from=frontend-builder /app/dist /usr/share/nginx/html
COPY --from=fortran-builder /musashi_api /usr/local/bin/musashi_api
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /usr/local/bin/musashi_api /entrypoint.sh

EXPOSE 80
ENTRYPOINT ["/entrypoint.sh"]
