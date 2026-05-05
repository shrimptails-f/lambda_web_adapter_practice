FROM golang:1.25.2-bookworm

ARG APP_ROOT

ENV TZ=Asia/Tokyo \
    LANG=ja_JP.UTF-8 \
    LANGUAGE=ja_JP:ja \
    LC_ALL=ja_JP.UTF-8

# 共通パッケージをまとめてインストール
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      awscli \
      bash \
      build-essential \
      ca-certificates \
      curl \
      docker.io \
      git \
      gnupg \
      keychain \
      locales \
      nodejs \
      npm \
      python3 \
      redis-tools \
      ripgrep \
      sudo \
      tzdata \
      unzip \
      vim && \
    ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime && \
    echo "${TZ}" > /etc/timezone && \
    sed -i '/^# *ja_JP.UTF-8 UTF-8/s/^# *//' /etc/locale.gen && \
    locale-gen ja_JP.UTF-8 && \
    update-ca-certificates && \
    arch="$(dpkg --print-architecture)" && \
    case "${arch}" in \
      amd64) task_arch='amd64' ;; \
      arm64) task_arch='arm64' ;; \
      *) echo "unsupported architecture: ${arch}" >&2; exit 1 ;; \
    esac && \
    curl -sL "https://github.com/go-task/task/releases/download/v3.9.0/task_linux_${task_arch}.tar.gz" | tar -xz -C /usr/local/bin task && \
    rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh

RUN arch="$(dpkg --print-architecture)" && \
    case "${arch}" in \
      amd64) sam_arch='x86_64' ;; \
      arm64) sam_arch='arm64' ;; \
      *) echo "unsupported architecture: ${arch}" >&2; exit 1 ;; \
    esac && \
    curl -L "https://github.com/aws/aws-sam-cli/releases/latest/download/aws-sam-cli-linux-${sam_arch}.zip" -o /tmp/aws-sam-cli.zip && \
    unzip -q /tmp/aws-sam-cli.zip -d /tmp/sam-installation && \
    /tmp/sam-installation/install --install-dir /usr/local/aws-sam-cli --bin-dir /usr/local/bin && \
    rm -rf /tmp/aws-sam-cli.zip /tmp/sam-installation

ENV SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
    REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt \
    NO_PROXY=localhost,127.0.0.1,::1,auth.openai.com

# Go ツール (root でインストール -> 全ユーザーで共有)
RUN go install github.com/air-verse/air@latest && \
    go install github.com/go-delve/delve/cmd/dlv@latest && \
    go install honnef.co/go/tools/cmd/staticcheck@latest && \
    go install golang.org/x/tools/gopls@latest && \
    go install github.com/fatih/gomodifytags@latest && \
    go install github.com/rinchsan/gosimports/cmd/gosimports@latest

# 開発ユーザー作成
RUN groupadd --gid 1000 dev && \
    useradd --uid 1000 --gid dev --shell /bin/bash --create-home dev && \
    chown -R dev:dev /home/dev && \
    chown -R dev:dev /go/pkg/

# VS Code Server 用ディレクトリ
# VS Code Server 用のディレクトリを事前に作成して権限を設定
RUN mkdir -p /home/dev/.vscode-server/bin /home/dev/.vscode-server/extensions && \
    chown -R dev:dev /home/dev/.vscode-server
RUN mkdir -p /home/dev/.codex && chown -R dev:dev /home/dev/.codex


WORKDIR $APP_ROOT

USER dev

# dev ユーザー配下に npm グローバルインストール（sudo不要）
ENV NPM_CONFIG_PREFIX=/home/dev/.local
RUN mkdir -p /home/dev/.local && npm i -g @openai/codex@latest

# bashrc 設定
COPY --chown=dev:dev .devcontainer/infra/go/.bashrc /home/dev/.bashrc
COPY --chown=dev:dev .devcontainer/infra/go/config.toml /home/dev/.codex/config.toml

# Claude Code インストール
RUN curl -fsSL https://claude.ai/install.sh | bash && \
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> /home/dev/.bashrc && \
    echo 'eval `keychain --eval --agents ssh id_rsa 2>/dev/null`' >> /home/dev/.bashrc

ENV PATH="/home/dev/.local/bin:${PATH}"
