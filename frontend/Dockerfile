# Stage 1: Build Vite React frontend
FROM node:20-alpine AS builder
WORKDIR /app

ARG VITE_API_URL=/api
ENV VITE_API_URL=$VITE_API_URL

COPY package.json package-lock.json* ./
RUN npm install

COPY index.html tsconfig.json vite.config.ts tailwind.config.js postcss.config.js ./
COPY src ./src
RUN npm run build

# Stage 2: Nginx static server + /api reverse proxy
FROM nginx:1.27-alpine AS runner

ENV PORT=80
ENV API_UPSTREAM=http://backend:4000
ENV NGINX_ENVSUBST_FILTER=^(PORT|API_UPSTREAM)$

COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80
