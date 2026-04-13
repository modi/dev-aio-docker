# docker build . -t modidh/dev-aio

FROM modidh/ubuntu:24.04

ARG MIRROR_BASE_URL="http://10.1.2.17:81/mirrors"

# - tools

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        man-db \
        wget \
        # for .xz decompression
        xz-utils \
        # db clients
        mysql-client-8.0 \
        # fonts
        fontconfig \
        fonts-noto-cjk \
        # ping
        iputils-ping \
        # shell completion
        bash-completion \
        # data
        jq \
        vim \
    ; \
    fc-cache -fv; \
    rm -rf /var/lib/apt/lists/*

# - extra

RUN set -eux; \
    wget -O /usr/local/bin/mkcert "$MIRROR_BASE_URL/mkcert/mkcert-v1.4.4-linux-amd64"; \
    chmod +x /usr/local/bin/mkcert

# - python

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libreadline8t64 \
        libsqlite3-0 \
    ; \
    rm -rf /var/lib/apt/lists/*

ARG OPENSSL_PATH=/opt/z/openssl
ARG PYTHON_311_PATH=/opt/z/python-3.11
ARG PYTHON_310_PATH=/opt/z/python-3.10

COPY --from=modidh/python:multi-ubuntu24.04 $OPENSSL_PATH $OPENSSL_PATH
COPY --from=modidh/python:multi-ubuntu24.04 $PYTHON_311_PATH $PYTHON_311_PATH
COPY --from=modidh/python:multi-ubuntu24.04 $PYTHON_310_PATH $PYTHON_310_PATH

ENV PATH="$PYTHON_311_PATH/python/bin:$PYTHON_310_PATH/python/bin:$PATH"

RUN set -eux; \
    echo "$PYTHON_311_PATH/python/lib" > /etc/ld.so.conf.d/z-python-3.11.conf; \
    echo "$PYTHON_310_PATH/python/lib" > /etc/ld.so.conf.d/z-python-3.10.conf; \
    ldconfig; \
    pip3.11 config --global set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple; \
    pip3.11 config --global set install.trusted-host pypi.tuna.tsinghua.edu.cn

RUN set -eux; \
    python3.11 -m venv /venv0; \
    /venv0/bin/pip install --no-cache-dir \
        ruff==0.15.1 \
    ; \
    ln -s /venv0/bin/ruff /usr/local/bin/ruff

# - java

ARG TEMURIN_VERSION=21.0.10+7
ARG MAVEN_VERSION=3.9.12

RUN set -eux; \
    TEMURIN_VERSION_FOR_DL=$(echo "$TEMURIN_VERSION" | sed 's/+/_/g'); \
    wget -nv -O- $MIRROR_BASE_URL/temurin/OpenJDK21U-jdk_x64_linux_hotspot_${TEMURIN_VERSION_FOR_DL}.tar.gz | tar -xz -C /opt/z; \
    wget -nv -O- $MIRROR_BASE_URL/maven/apache-maven-${MAVEN_VERSION}-bin.tar.gz | tar -xz -C /opt/z; \
    sed -i "/<\/mirrors>/i \
    <mirror>\n\
        <id>aliyunmaven</id>\n\
        <mirrorOf>central,public</mirrorOf>\n\
        <name>阿里云公共仓库</name>\n\
        <url>https://maven.aliyun.com/repository/public</url>\
    </mirror>" /opt/z/apache-maven-${MAVEN_VERSION}/conf/settings.xml

ENV PATH="/opt/z/jdk-${TEMURIN_VERSION}/bin:$PATH"
ENV PATH="/opt/z/apache-maven-${MAVEN_VERSION}/bin:$PATH"

# - nodejs

ARG NODEJS_VERSION=22.22.0

RUN set -eux; \
    wget -nv -O- $MIRROR_BASE_URL/nodejs/node-v${NODEJS_VERSION}-linux-x64.tar.xz | tar -xJ -C /opt/z

ENV PATH="/opt/z/node-v${NODEJS_VERSION}-linux-x64/bin:$PATH"

RUN set -eux; \
    npm config set --global registry https://registry.npmmirror.com; \
    npm install --global --no-cache yarn; \
    yarn config set --global registry https://registry.npmmirror.com

RUN set -eux; \
    npm install --global --no-cache \
        @anthropic-ai/claude-code@2.1.104 \
        jscpd

COPY init-home.sh /usr/local/bin/init-home.sh

RUN chmod +x /usr/local/bin/init-home.sh
