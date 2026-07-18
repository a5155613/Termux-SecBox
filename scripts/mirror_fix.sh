#!/data/data/com.termux/files/usr/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[*]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

MIRRORS=(
    "TUNA=https://mirrors.tuna.tsinghua.edu.cn/termux"
    "USTC=https://mirrors.ustc.edu.cn/termux"
    "ALIYUN=https://mirrors.aliyun.com/termux"
    "TENCENT=https://mirrors.cloud.tencent.com/termux"
    "HUAWEI=https://repo.huaweicloud.com/termux"
    "DEFAULT=https://packages.termux.org/apt/termux-main"
)

backup_sources() {
    if [ -f "$PREFIX/etc/apt/sources.list" ]; then
        cp "$PREFIX/etc/apt/sources.list" "$PREFIX/etc/apt/sources.list.bak"
        info "已备份源文件"
    fi
}

restore_sources() {
    if [ -f "$PREFIX/etc/apt/sources.list.bak" ]; then
        cp "$PREFIX/etc/apt/sources.list.bak" "$PREFIX/etc/apt/sources.list"
        info "已恢复默认源"
    else
        warn "未找到备份文件"
    fi
}

detect_current_mirror() {
    if [ -f "$PREFIX/etc/apt/sources.list" ]; then
        local current=$(grep -oP 'deb\s+\K[^ ]+' "$PREFIX/etc/apt/sources.list" | head -1)
        echo "$current"
    else
        echo "未知"
    fi
}

set_mirror() {
    local mirror_url="$1"
    
    cat > "$PREFIX/etc/apt/sources.list" <<EOF
deb $mirror_url stable main
EOF
    
    cat > "$PREFIX/etc/apt/sources.list.d/science.list" <<EOF
deb $mirror_url science stable
EOF
    
    cat > "$PREFIX/etc/apt/sources.list.d/game.list" <<EOF
deb $mirror_url games stable
EOF
    
    info "镜像已切换为: $mirror_url"
}

test_connection() {
    local mirror_url="$1"
    local timeout=3
    
    local code=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout "$timeout" "$mirror_url/dists/stable/main/binary-aarch64/Packages.gz" 2>/dev/null || echo "000")
    
    if [ "$code" = "200" ]; then
        return 0
    else
        return 1
    fi
}

auto_select() {
    info "自动检测最快镜像..."
    
    local best_mirror=""
    local best_time=999999
    
    for mirror in "${MIRRORS[@]}"; do
        local name=$(echo "$mirror" | cut -d'=' -f1)
        local url=$(echo "$mirror" | cut -d'=' -f2)
        
        if [ "$name" = "DEFAULT" ]; then
            continue
        fi
        
        if ! test_connection "$url"; then
            echo "  $name: 不可用"
            continue
        fi
        
        local time=$(curl -s -o /dev/null -w "%{time_total}" --connect-timeout 5 "$url/dists/stable/main/binary-aarch64/Packages.gz" 2>/dev/null || echo "999999")
        
        if (( $(echo "$time < $best_time" | bc -l) )); then
            best_time="$time"
            best_mirror="$url"
        fi
        
        printf "  %-10s: %.2fs\n" "$name" "$time"
    done
    
    if [ -n "$best_mirror" ]; then
        info "最快镜像: $best_mirror (${best_time}s)"
        set_mirror "$best_mirror"
        return 0
    else
        error "所有镜像都不可用，使用默认源"
        set_mirror "https://packages.termux.org/apt/termux-main"
        return 1
    fi
}

fix_mirror_auto() {
    info "自动检测并修复镜像..."
    
    local current=$(detect_current_mirror)
    info "当前镜像: $current"
    
    if ! test_connection "$current"; then
        warn "当前镜像不可用，正在切换..."
        auto_select
    else
        info "当前镜像可用，测试速度..."
        
        local current_time=$(curl -s -o /dev/null -w "%{time_total}" --connect-timeout 5 "$current/dists/stable/main/binary-aarch64/Packages.gz" 2>/dev/null || echo "999999")
        
        if (( $(echo "$current_time > 3" | bc -l) )); then
            warn "当前镜像速度较慢 (${current_time}s)，尝试寻找更快的镜像..."
            auto_select
        else
            info "当前镜像速度良好 (${current_time}s)，无需切换"
        fi
    fi
    
    info "更新软件包列表..."
    apt update -y
    
    info "镜像修复完成!"
}

main() {
    echo "========================================="
    echo "  Termux 镜像自动修复工具"
    echo "========================================="
    echo ""
    
    local current=$(detect_current_mirror)
    echo "当前镜像: $current"
    
    echo ""
    echo "操作选项:"
    echo "1. 清华大学 (TUNA)"
    echo "2. 中国科学技术大学 (USTC)"
    echo "3. 阿里云 (ALIYUN)"
    echo "4. 腾讯云 (TENCENT)"
    echo "5. 华为云 (HUAWEI)"
    echo "6. 官方默认"
    echo "7. 自动检测最快"
    echo "8. 自动修复(推荐)"
    echo "9. 恢复备份"
    echo ""
    
    read -p "输入选择: " choice
    
    backup_sources
    
    case "$choice" in
        1)
            set_mirror "https://mirrors.tuna.tsinghua.edu.cn/termux"
            ;;
        2)
            set_mirror "https://mirrors.ustc.edu.cn/termux"
            ;;
        3)
            set_mirror "https://mirrors.aliyun.com/termux"
            ;;
        4)
            set_mirror "https://mirrors.cloud.tencent.com/termux"
            ;;
        5)
            set_mirror "https://repo.huaweicloud.com/termux"
            ;;
        6)
            set_mirror "https://packages.termux.org/apt/termux-main"
            ;;
        7)
            auto_select
            ;;
        8)
            fix_mirror_auto
            exit 0
            ;;
        9)
            restore_sources
            exit 0
            ;;
        *)
            error "无效选择"
            exit 1
            ;;
    esac
    
    info "更新软件包列表..."
    apt update -y
    
    info "镜像修复完成!"
}

main