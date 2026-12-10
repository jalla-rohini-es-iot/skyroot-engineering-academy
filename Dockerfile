# ---- stage 1: build the React client ----
FROM node:20-bookworm-slim AS client-build
WORKDIR /app/client
COPY client/package*.json ./
RUN npm ci
COPY client/ ./
RUN npm run build

# ---- stage 2: runtime (Node + gcc for the real C compiler lab) ----
FROM node:20-bookworm-slim AS runtime
ENV NODE_ENV=production \
    PORT=8080 \
    DATA_DIR=/data \
    NPM_CONFIG_UPDATE_NOTIFIER=false

# gcc + libc headers are required by the C Programming Lab
RUN apt-get update \
    && apt-get install -y --no-install-recommends gcc libc6-dev ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app/server
COPY server/package*.json ./
RUN npm ci --omit=dev
COPY server/ ./
COPY --from=client-build /app/client/dist /app/client/dist

# Run as a non-root user: only /app and the data volume are writable.
RUN groupadd --system app && useradd --system --gid app --home /app app \
    && mkdir -p /data /app/server/uploads \
    && chown -R app:app /app /data
USER app

EXPOSE 8080

# Reports unhealthy (and lets the platform restart the container) if the API or SQLite stops working.
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+(process.env.PORT||8080)+'/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "index.js"]
