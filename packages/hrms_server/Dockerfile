# Stage 1: Build Serverpod backend
FROM dart:3.9.2 AS build

WORKDIR /app

# Copy pubspec files and resolve dependencies
COPY packages/hrms_server/pubspec.* ./packages/hrms_server/
WORKDIR /app/packages/hrms_server
RUN dart pub get

# Copy server source code
COPY packages/hrms_server/ ./

# Compile AOT binary for fast startup and low memory on Render Free Tier
RUN dart compile exe bin/main.dart -o bin/server

# Stage 2: Minimal runtime image
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=build /app/packages/hrms_server/bin/server /app/bin/server
COPY --from=build /app/packages/hrms_server/config/ /app/config/
COPY --from=build /app/packages/hrms_server/web/ /app/web/

# Render injects $PORT dynamically (default 10000)
ENV PORT=8080

EXPOSE 8080

CMD ["/bin/sh", "-c", "export SERVERPOD_API_SERVER_PORT=$PORT && exec /app/bin/server --mode=production --server-id=default --logging=normal --role=monolith --apply-migrations"]
