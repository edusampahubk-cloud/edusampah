# Build from the repo root: docker buildx build -f frontend/Dockerfile .
# (the frontend imports backend/labels.json). Output is static, so build natively.
FROM --platform=$BUILDPLATFORM node:22-alpine AS build
WORKDIR /src/frontend
COPY frontend/package.json frontend/package-lock.json frontend/.npmrc ./
RUN npm ci
COPY backend/labels.json /src/backend/labels.json
COPY frontend/ ./
RUN npm run build

FROM nginxinc/nginx-unprivileged:alpine
COPY frontend/nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/frontend/build /usr/share/nginx/html
EXPOSE 8080
