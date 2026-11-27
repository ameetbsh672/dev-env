# syntax=docker/dockerfile:1
# Angular build -> static files served by nginx with SPA fallback.
# BuildKit cache mount keeps the npm cache between builds.
ARG NODE_IMAGE=node:26-alpine
FROM ${NODE_IMAGE} AS build
WORKDIR /src
COPY package*.json ./
RUN --mount=type=cache,target=/root/.npm npm ci --no-audit --no-fund --prefer-offline
COPY . .
RUN npx ng build --configuration production && mkdir /out && cp -r dist/*/browser/. /out/

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /out /usr/share/nginx/html
EXPOSE 80
