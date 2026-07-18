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

show_memory_info() {
    echo "当前内存状态:"
    echo ""
    free -m
    echo ""
    echo "内存使用排行 (前10个进程):"
    ps aux --sort=-%mem | head -10
    echo ""
    echo "CPU使用:"
    top -bn1 | head -15
}

optimize_lite_mode() {
    info "应用精简模式内存优化..."
    
    cat > "$SECBOX_DIR/.lowmem.conf" <<EOF
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export VECLIB_MAXIMUM_THREADS=1
export NUMEXPR_NUM_THREADS=1
export MALLOC_TRIM_THRESHOLD_=100000
export MALLOC_TOP_PAD_=100000
export MALLOC_MMAP_THRESHOLD_=131072
export MALLOC_MMAP_MAX_=67108864
export SECBOX_MODE=lite
export SECBOX_THREADS=5
export SECBOX_TIMEOUT=1
export NODE_OPTIONS="--max-old-space-size=256"
export PYTHONOPTIMIZE=2
EOF
    
    sed -i '/\.lowmem\.conf/d' "$HOME/.bashrc"
    echo "source $SECBOX_DIR/.lowmem.conf" >> "$HOME/.bashrc"
    
    info "精简模式内存优化已应用"
}

optimize_full_mode() {
    info "应用完整模式内存优化..."
    
    cat > "$SECBOX_DIR/.lowmem.conf" <<EOF
export OMP_NUM_THREADS=4
export OPENBLAS_NUM_THREADS=4
export MKL_NUM_THREADS=4
export VECLIB_MAXIMUM_THREADS=4
export NUMEXPR_NUM_THREADS=4
export SECBOX_MODE=full
export SECBOX_THREADS=20
export SECBOX_TIMEOUT=5
export NODE_OPTIONS="--max-old-space-size=512"
export PYTHONOPTIMIZE=1
EOF
    
    sed -i '/\.lowmem\.conf/d' "$HOME/.bashrc"
    echo "source $SECBOX_DIR/.lowmem.conf" >> "$HOME/.bashrc"
    
    info "完整模式内存优化已应用"
}

set_thread_limit() {
    echo ""
    read -p "设置扫描线程数: " threads
    
    sed -i "/SECBOX_THREADS/d" "$SECBOX_DIR/.lowmem.conf"
    echo "export SECBOX_THREADS=$threads" >> "$SECBOX_DIR/.lowmem.conf"
    
    info "线程数已设置为: $threads"
}

set_memory_limit() {
    echo ""
    read -p "设置最大内存限制(MB): " mem_limit
    
    ulimit -v $((mem_limit * 1024))
    
    echo "ulimit -v $((mem_limit * 1024))" >> "$HOME/.bashrc"
    
    info "内存限制已设置为: ${mem_limit}MB"
}

enable_wake_lock() {
    info "启用屏幕常亮锁..."
    termux-wake-lock
    info "屏幕常亮锁已启用"
}

disable_wake_lock() {
    info "禁用屏幕常亮锁..."
    termux-wake-unlock
    info "屏幕常亮锁已禁用"
}

lower_process_priority() {
    info "降低进程优先级..."
    
    echo "renice -n 19 $$" >> "$HOME/.bashrc"
    
    info "进程优先级已降低 (nice值: 19)"
}

kill_unnecessary_processes() {
    info "清理不必要的进程..."
    
    pkill -f "node.*robot" 2>/dev/null || true
    pkill -f "python.*scan" 2>/dev/null || true
    pkill -f "mysqld" 2>/dev/null || true
    pkill -f "masscan" 2>/dev/null || true
    pkill -f "nmap" 2>/dev/null || true
    
    info "已清理不必要的进程"
}

free_memory() {
    info "释放缓存内存..."
    
    sync
    echo 3 > /proc/sys/vm/drop_caches 2>/dev/null || true
    
    info "缓存已释放"
}

clear_logs() {
    info "清理临时日志..."
    
    rm -rf "$SECBOX_DIR/logs/"* 2>/dev/null || true
    rm -rf "$HOME/.cache/"* 2>/dev/null || true
    rm -rf "$PREFIX/var/log/"* 2>/dev/null || true
    
    info "临时日志已清理"
}

stop_unnecessary_services() {
    info "关闭不必要的后台服务..."
    
    pkill -f "termux-job-scheduler" 2>/dev/null || true
    pkill -f "termux-media-scan" 2>/dev/null || true
    pkill -f "termux-boot" 2>/dev/null || true
    
    info "已关闭不必要的后台服务"
}

create_cron_job() {
    info "创建定时清理任务..."
    
    (crontab -l 2>/dev/null; echo "0 */2 * * * bash $SECBOX_DIR/scripts/memory_opt.sh --cron") | crontab -
    
    info "定时清理任务已创建 (每2小时执行一次)"
}

run_cron_cleanup() {
    info "执行定时清理..."
    
    kill_unnecessary_processes
    free_memory
    clear_logs
    
    info "定时清理完成"
}

enable_bot_keepalive() {
    info "配置机器人后台保活..."
    
    enable_wake_lock
    
    info "设置低内存时不杀死机器人..."
    echo 'export ANDROID_ALLOW_HEAP_GROWTH=true' >> "$HOME/.bashrc"
    
    info "创建机器人自动重启脚本..."
    cat > "$SECBOX_DIR/scripts/bot_watchdog.sh" <<EOF
#!/data/data/com.termux/files/usr/bin/bash

while true; do
    if ! pgrep -f "node bot_core.js" &>/dev/null; then
        echo "[$(date)] 机器人已停止，重启中..." >> "$SECBOX_DIR/wechat-sec-bot/bot.log"
        cd "$SECBOX_DIR/wechat-sec-bot"
        nohup node bot_core.js >> bot.log 2>&1 &
    fi
    sleep 60
done
EOF
    chmod +x "$SECBOX_DIR/scripts/bot_watchdog.sh"
    
    info "启动看门狗进程..."
    nohup bash "$SECBOX_DIR/scripts/bot_watchdog.sh" >> "$SECBOX_DIR/wechat-sec-bot/watchdog.log" 2>&1 &
    
    info "机器人后台保活已配置"
    info "看门狗进程已启动，每分钟检查一次机器人状态"
}

check_bot_status() {
    info "检查机器人状态..."
    
    if pgrep -f "node bot_core.js" &>/dev/null; then
        info "✅ 机器人运行中"
        info "进程ID: $(pgrep -f "node bot_core.js")"
    else
        warn "❌ 机器人未运行"
        info "建议执行: bash $SECBOX_DIR/wechat-sec-bot/start_bot.sh start"
    fi
    
    if pgrep -f "bot_watchdog.sh" &>/dev/null; then
        info "✅ 看门狗进程运行中"
    else
        warn "❌ 看门狗进程未运行"
        info "建议执行: nohup bash $SECBOX_DIR/scripts/bot_watchdog.sh &"
    fi
}

auto_optimize() {
    info "自动检测并优化..."
    
    local mem_total=$(free -m | grep Mem | awk '{print $2}')
    local mem_free=$(free -m | grep Mem | awk '{print $4}')
    
    info "内存总量: ${mem_total}MB"
    info "可用内存: ${mem_free}MB"
    
    if [ "$mem_total" -lt 2000 ]; then
        warn "检测到低内存 (<2GB)，应用深度优化"
        optimize_lite_mode
        set_memory_limit 512
        enable_wake_lock
        lower_process_priority
        kill_unnecessary_processes
        free_memory
        clear_logs
        stop_unnecessary_services
        create_cron_job
        enable_bot_keepalive
    elif [ "$mem_total" -lt 3000 ]; then
        warn "检测到中低内存 (2-3GB)，应用标准优化"
        optimize_lite_mode
        enable_wake_lock
        lower_process_priority
        free_memory
        create_cron_job
        enable_bot_keepalive
    else
        info "检测到充足内存 (>=3GB)，应用完整优化"
        optimize_full_mode
    fi
    
    info "自动优化完成"
}

main() {
    if [ "$1" = "--cron" ]; then
        run_cron_cleanup
        exit 0
    fi
    
    echo "========================================="
    echo "  Termux-SecBox 内存优化工具"
    echo "========================================="
    echo ""
    
    show_memory_info
    
    echo ""
    echo "优化选项:"
    echo "1. 自动优化 (根据内存自动选择)"
    echo "2. 精简模式优化 (2GB以下手机)"
    echo "3. 完整模式优化 (4GB以上手机)"
    echo "4. 设置线程限制"
    echo "5. 设置内存限制"
    echo "6. 启用屏幕常亮锁"
    echo "7. 禁用屏幕常亮锁"
    echo "8. 降低进程优先级"
    echo "9. 清理不必要进程"
    echo "10. 释放缓存内存"
    echo "11. 清理临时日志"
    echo "12. 关闭后台服务"
    echo "13. 创建定时清理任务"
    echo "14. 配置机器人后台保活"
    echo "15. 检查机器人状态"
    echo ""
    
    read -p "输入选择: " choice
    
    case "$choice" in
        1)
            auto_optimize
            ;;
        2)
            optimize_lite_mode
            ;;
        3)
            optimize_full_mode
            ;;
        4)
            set_thread_limit
            ;;
        5)
            set_memory_limit
            ;;
        6)
            enable_wake_lock
            ;;
        7)
            disable_wake_lock
            ;;
        8)
            lower_process_priority
            ;;
        9)
            kill_unnecessary_processes
            ;;
        10)
            free_memory
            ;;
        11)
            clear_logs
            ;;
        12)
            stop_unnecessary_services
            ;;
        13)
            create_cron_job
            ;;
        14)
            enable_bot_keepalive
            ;;
        15)
            check_bot_status
            ;;
        *)
            error "无效选择"
            exit 1
            ;;
    esac
    
    info "操作完成!"
    info "运行 'source ~/.bashrc' 使配置生效"
}

main "$@"