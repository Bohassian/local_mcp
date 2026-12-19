# Debian slim, not alpine: sqlite-vec's prebuilt extension targets glibc.
# Pinned by version and digest (multi-arch index), so a rebuild can't pull a
# different Node or Debian packages. Dependabot proposes updates; keep the Node
# version in step with ci.yml. Both FROM lines must match.
# Node 24.23.0 released 2026-11-30; this digest published 2026-12-01.
# No compilers or apt packages: better-sqlite3 (13+) and sqlite-vec ship their
# native binaries inside their npm packages, and Node brings its own CA store.
FROM node:24.23.0-trixie-slim@sha256:83079001d4ca6bf276035aa1c7b819b9542fc87a858a4fdc52ccc014bbf92143 AS base
WORKDIR /app
# The image's bundled npm, so the build doesn't download a package manager.
# `npm ci` installs exactly package-lock.json; .npmrc turns off dependency
# install scripts (see the file).
COPY package.json package-lock.json .npmrc ./

FROM base AS deps
RUN npm ci --omit=dev

FROM base AS build
RUN npm ci
COPY tsconfig.json ./
COPY src ./src
RUN npm run build

FROM node:24.23.0-trixie-slim@sha256:83079001d4ca6bf276035aa1c7b819b9542fc87a858a4fdc52ccc014bbf92143
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY package.json ./
EXPOSE 3939
CMD ["node", "dist/server.js"]
