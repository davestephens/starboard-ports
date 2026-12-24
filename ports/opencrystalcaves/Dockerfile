FROM --platform=linux/arm64 debian:bookworm-slim

RUN apt-get update -qq && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        g++ cmake ninja-build libsdl2-dev libsdl2-mixer-dev libfmt-dev && \
    rm -rf /var/lib/apt/lists/*
