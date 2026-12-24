# The game is written in Zig, which no Debian release packages, so build.sh fetches the
# compiler. gcc builds the SDL3 library.
FROM --platform=linux/arm64 debian:bookworm-slim

RUN apt-get update -qq && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        gcc libc6-dev make cmake patch unzip && \
    rm -rf /var/lib/apt/lists/*
