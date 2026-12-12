FROM mcr.microsoft.com/devcontainers/base:ubuntu

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       qemu-system-x86 qemu-utils ovmf novnc websockify swtpm \
       ca-certificates procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspaces/carsonsvm
