#!/bin/bash

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

PID_FILE="/var/run/prometheus.pid"
LOG_FILE="/var/log/prometheus.log"

# 获取当前 PID
get_pid() {
    if [ -f "$PID_FILE" ]; then
        echo $(cat "$PID_FILE")
    fi
}

# 检查进程是否在运行
is_running() {
    local pid=$(get_pid)
    if [ -n "$pid" ] && ps -p "$pid" > /dev/null; then
        return 0 # 正在运行
    else
        return 1 # 未运行
    fi
}

# 启动服务
start() {
    log_info "正在启动服务"
    if is_running; then
        log_info "$(is_running)"
        log_error "错误：服务正在运行中（PID：$(get_pid)）"
    fi

    # 后台启动
    nohup /usr/local/prometheus/prometheus --config.file=/usr/local/prometheus/prometheus.yml  --web.listen-address=":9990" >"$LOG_FILE" 2>&1 &

    # 保存PID
    echo $! > "$PID_FILE"

    # 等待启动
    sleep 1
    if is_running; then
        log_info "服务成功启动"
        log_info "日志在："$LOG_FILE"下"
    else
        log_error "启动失败，请检查日志文件"$LOG_FILE""
    fi
}

# 停止
stop() {
    local pid=$(get_pid)
    if ! is_running ; then
        log_info "服务未运行"
        rm -rf "$PID_FILE"
        return 0
    fi
    kill "$pid"

    local count=0
    while is_running; do
        sleep 1
        count=$((count +1))
        if [ $count -gt 5 ]; then
            log_warn "进程未响应，强行终止"
            kill -9 "$pid"
            break
        fi
    done
    rm -f "$PID_FILE"
    log_info "成功：服务已经停止"
}

restart() {
    stop
    sleep 1
    start
}

# 查看日志
logs() {
    if [ -f "$LOG_FILE" ]; then
        tail -f "$LOG_FILE"
    else
       log_error "日志文件不存在"
    fi
}

# 状态检查
status() {
    if is_running; then
        log_info "服务正在运行"
    else
        log_warn "服务已停止"
    fi
}

# 主逻辑
case "$1" in
    start)
        start;;
    stop)
        stop;;
    restart)
        restart;;
    logs)
        logs;;
    status)
        status;;
    *)
        log_info "请输入{start|stop|restart|logs|status}来执行"
        exit 1;;
esac
