FROM --platform=linux/amd64 ubuntu:24.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
        flex bisonc++ g++ make nasm gcc-multilib zip \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /kit
