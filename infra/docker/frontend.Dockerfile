FROM node:22-alpine AS build
WORKDIR /app

RUN corepack enable

COPY frontend/package.json frontend/pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

COPY frontend/index.html frontend/env.d.ts frontend/tsconfig.json frontend/tsconfig.app.json frontend/tsconfig.node.json frontend/vite.config.ts ./
COPY frontend/public ./public
COPY frontend/src ./src

ARG VITE_API_BASE_URL=
ARG VITE_ENCRYPTION_SECRET=oauth2-sso-demo-aes-256-secret-key-for-sensitive-data
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL \
    VITE_ENCRYPTION_SECRET=$VITE_ENCRYPTION_SECRET

RUN pnpm run build

FROM nginx:1.27-alpine
COPY infra/docker/frontend-nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
