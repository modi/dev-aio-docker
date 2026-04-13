# dev-aio-docker

All-In-One 开发环境 Docker 镜像，集成多种编程语言和常用开发工具。

## 镜像信息

- **镜像名称**: `modidh/dev-aio`
- **基础镜像**: `modidh/ubuntu:24.04`
- **支持平台**: linux/amd64

## 包含内容

### 基础工具

| 工具 | 说明 |
|------|------|
| `curl` / `wget` | 网络请求工具 |
| `git` | 版本控制 |
| `vim` | 文本编辑器 |
| `jq` | JSON 处理工具 |
| `mkcert` | 本地 HTTPS 证书生成 |
| `just` | 命令运行器 |
| `bash-completion` | Bash 自动补全 |
| `iputils-ping` | 网络诊断工具 |
| `mysql-client` | MySQL 客户端 |
| `xz-utils` | .xz 格式解压 |

### Python 环境

- **Python 3.11** (默认) - 位于 `/opt/z/python-3.11`
- **Python 3.10** - 位于 `/opt/z/python-3.10`
- **OpenSSL** - 位于 `/opt/z/openssl`
- **pip 镜像**: 已配置清华大学镜像源
- **全局工具**:
  - `ruff` - Python linter/formatter

预置虚拟环境 `/venv0` 已安装 ruff，并链接到 `/usr/local/bin/ruff`。

### Java 环境

- **OpenJDK 21** (Temurin) - 位于 `/opt/z/jdk-21.0.10+7`
- **Maven 3.9.12** - 位于 `/opt/z/apache-maven-3.9.12`
- **Maven 镜像**: 已配置阿里云公共仓库

### Node.js 环境

- **Node.js 22.x** - 位于 `/opt/z/node-v22.22.0-linux-x64`
- **npm 镜像**: 已配置 npmmirror (淘宝镜像)
- **Yarn**: 已全局安装
- **全局 npm 包**:
  - `@anthropic-ai/claude-code` - Claude Code CLI
  - `jscpd` - 代码重复检测工具

### 其他

- **中文字体**: Noto CJK 字体，支持中文显示
- **用户初始化**: `init-home.sh` 脚本用于初始化用户主目录

## 环境变量

### 用户配置

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `X_HOME` | `/home/ubuntu` | 用户主目录路径 |
| `X_UID` | `1000` | 用户 UID |
| `X_GID` | `1000` | 用户 GID |

### 构建参数

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `MIRROR_BASE_URL` | `http://10.1.2.17:81/mirrors` | 依赖下载镜像地址 |
| `TEMURIN_VERSION` | `21.0.10+7` | OpenJDK 版本 |
| `MAVEN_VERSION` | `3.9.12` | Maven 版本 |
| `NODEJS_VERSION` | `22.22.0` | Node.js 版本 |

## 构建镜像

```bash
docker build . -t modidh/dev-aio
```

## 使用示例

```bash
docker run -it --rm modidh/dev-aio bash
```

## init-home.sh

初始化脚本 `init-home.sh` 用于容器启动时从 `/etc/skel/` 复制默认配置文件到用户主目录，并设置正确的文件所有权。可作为容器的 entrypoint 使用。
