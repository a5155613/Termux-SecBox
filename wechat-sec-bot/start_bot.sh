#!/data/data/com.termux/files/usr/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[*]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

SECBOX_DIR="$HOME/SecBox"
BOT_DIR="$SECBOX_DIR/wechat-sec-bot"
LOG_FILE="$BOT_DIR/bot.log"
PORT=${BOT_PORT:-8787}

cd "$BOT_DIR"

kill_bot() {
    info "停止机器人..."
    pkill -f "node bot_core.js" 2>/dev/null || true
    sleep 2
    info "机器人已停止"
}

start_bot() {
    info "启动微信安全机器人..."
    
    if command -v node &>/dev/null; then
        info "NodeJS 已安装"
    else
        warn "NodeJS 未安装，正在安装..."
        apt install -y nodejs npm
        npm config set registry https://registry.npmmirror.com/
    fi
    
    export SECBOX_DIR="$SECBOX_DIR"
    export BOT_PORT="$PORT"
    
    nohup node bot_core.js > "$LOG_FILE" 2>&1 &
    
    sleep 3
    
    if pgrep -f "node bot_core.js" &>/dev/null; then
        info "机器人启动成功!"
        info "监听端口: http://localhost:$PORT"
        info "日志文件: $LOG_FILE"
        info ""
        info "可用命令:"
        info "  curl -X POST http://localhost:$PORT/command -H 'Content-Type: application/json' -d '{\"text\": \"help\"}'"
        info ""
        info "查看日志: tail -f $LOG_FILE"
    else
        error "机器人启动失败!"
        error "查看日志: cat $LOG_FILE"
        exit 1
    fi
}

case "$1" in
    start)
        start_bot
        ;;
    stop)
        kill_bot
        ;;
    restart)
        kill_bot
        sleep 2
        start_bot
        ;;
    status)
        if pgrep -f "node bot_core.js" &>/dev/null; then
            info "机器人运行中"
            info "监听端口: $PORT"
        else
            warn "机器人未运行"
        fi
        ;;
    log)
        tail -f "$LOG_FILE"
        ;;
    *)
        echo "用法: $0 {start|stop|restart|status|log}"
        echo ""
        echo "命令说明:"
        echo "  start   - 启动机器人"
        echo "  stop    - 停止机器人"
        echo "  restart - 重启机器人"
        echo "  status  - 查看机器人状态"
        echo "  log     - 查看日志"
        echo ""
        echo "⚠️ 注意: 由于安卓ARM架构限制，本机器人使用HTTP API模式"
        echo "需配合HTTP客户端使用，无法直接登录微信"
        ;;
esac