#!/bin/bash

# ==============================================================================
# script_name: template_script.sh
# author: jiuqi
# description: 一个包含错误处理、彩色输出和日志记录的脚本模板
# usage: sh template_script.sh [选项]
# ==============================================================================

# 遇到错误立即退出 (Exit on error)
# -e: 任何命令返回非零状态码时退出
# -u: 使用未定义的变量时退出
# -o pipefail: 管道中任何一个命令失败，整个管道返回失败
set -euo pipefail

# 定义颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (重置颜色)

# 打印信息 (蓝色)
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# 打印成功 (绿色)
success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# 打印警告 (黄色)
warn() {
    echo -e "${YELLOW}[WARN]${NC} $1" >&2 # 警告输出到 stderr
}

# 打印错误并退出 (红色)
error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
    exit 1
}
