FROM ubuntu:24.04 AS toolchain

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV DEBIAN_FRONTEND=noninteractive

RUN export DEBIAN_FRONTEND=noninteractive && \
    apt-get -q update && \
    apt-get -q install -y \
    binutils \
    git \
    rsync \
    unzip \
    zip \
    gnupg2 \
    libc6-dev \
    libcurl4-openssl-dev \
    libicu-dev \
    libedit2 \
    libgcc-13-dev \
    libpython3-dev \
    libsqlite3-0 \
    libstdc++-13-dev \
    libxml2-dev \
    libncurses-dev \
    libz3-dev \
    pkg-config \
    tzdata \
    zlib1g-dev \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN curl -O https://download.swift.org/swiftly/linux/swiftly-$(uname -m).tar.gz && \
    tar zxf swiftly-$(uname -m).tar.gz && \
    ./swiftly init --quiet-shell-followup --assume-yes --skip-install && \
    rm swiftly-$(uname -m).tar.gz

ENV SWIFTLY_HOME_DIR=/root/.local/share/swiftly
ENV PATH="${SWIFTLY_HOME_DIR}/bin:${PATH}"

RUN . "${SWIFTLY_HOME_DIR}/env.sh" && swiftly install 6.3.1
RUN . "${SWIFTLY_HOME_DIR}/env.sh" && swiftly use 6.3.1

RUN git clone --depth 1 --branch 0.58.5 https://github.com/nicklockwood/SwiftFormat && \
    cd SwiftFormat && swift build -c release && \
    cp .build/release/swiftformat /usr/local/bin/ && \
    cd .. && rm -rf SwiftFormat/

WORKDIR /workspace
CMD ["bash"]
