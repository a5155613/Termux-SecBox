#!/data/data/com.termux/files/usr/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[*]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

SECBOX_DIR="$HOME/SecBox"

confirm_uninstall() {
    echo "========================================="
    echo "  Termux-SecBox 一键卸载工具"
    echo "========================================="
    echo ""
    warn "警告: 此操作将删除以下内容:"
    echo "  - $SECBOX_DIR 目录"
    echo "  - 相关配置文件 (.bashrc, .gitconfig)"
    echo "  - 安装的软件包 (git, python3, nodejs, mysql, nmap, etc.)"
    echo "  - npm/PNPM 模块和缓存"
    echo "  - Python 模块和缓存"
    echo "  - 定时任务 (crontab)"
    echo "  - 恢复默认镜像源"
    echo ""
    
    read -p "确认卸载? (yes/no): " confirm
    if [ "$confirm" != "yes" ]; then
        info "卸载已取消"
        exit 0
    fi
    
    echo ""
    read -p "再次确认，输入 YES 继续: " confirm2
    if [ "$confirm2" != "YES" ]; then
        info "卸载已取消"
        exit 0
    fi
}

stop_services() {
    info "停止相关服务..."
    
    pkill -f "node.*robot" 2>/dev/null || true
    pkill -f "python.*scan" 2>/dev/null || true
    pkill -f "mysqld" 2>/dev/null || true
    pkill -f "masscan" 2>/dev/null || true
    
    info "相关服务已停止"
}

remove_cron_jobs() {
    info "清理定时任务..."
    
    crontab -r 2>/dev/null || true
    
    info "定时任务已清理"
}

remove_files() {
    info "删除项目文件..."
    
    rm -rf "$SECBOX_DIR"
    
    info "项目文件已删除"
}

remove_config() {
    info "清理配置文件..."
    
    sed -i '/SecBox/d' "$HOME/.bashrc"
    sed -i '/lowmem.conf/d' "$HOME/.bashrc"
    sed -i '/pnpm-store/d' "$HOME/.bashrc"
    sed -i '/npm-global/d' "$HOME/.bashrc"
    sed -i '/SECBOX/d' "$HOME/.bashrc"
    sed -i '/renice/d' "$HOME/.bashrc"
    sed -i '/ulimit -v/d' "$HOME/.bashrc"
    
    rm -f "$HOME/.gitconfig"
    rm -f "$HOME/.npmrc"
    
    info "配置文件已清理"
}

remove_packages() {
    info "卸载安装的软件包..."
    
    apt remove -y \
        python3 \
        python3-dev \
        python3-pip \
        nodejs \
        npm \
        git \
        mysql \
        nmap \
        masscan \
        netcat-openbsd \
        tcpdump \
        whois \
        dnsutils \
        iputils-ping \
        traceroute \
        openssl \
        openssh \
        htop \
        iftop \
        nano \
        tsu \
        clang \
        make \
        cmake \
        libssl-dev \
        libffi-dev \
        zlib-dev \
        ncurses-dev \
        libsqlite-dev \
        cronie \
        bc
    
    apt autoremove -y
    apt autoclean -y
    
    info "软件包已卸载"
}

remove_npm_modules() {
    info "清理 npm/PNPM 模块..."
    
    rm -rf "$HOME/.npm-global"
    rm -rf "$HOME/.pnpm-store"
    rm -rf "$HOME/.npm"
    rm -rf "$HOME/.cache/pnpm"
    
    info "npm/PNPM 模块已清理"
}

remove_python_modules() {
    info "清理 Python 模块..."
    
    rm -rf "$HOME/.local/lib/python*/site-packages"
    rm -rf "$HOME/.cache/pip"
    
    info "Python 模块已清理"
}

remove_caches() {
    info "清理缓存文件..."
    
    rm -rf "$HOME/.cache/"*
    rm -rf "$PREFIX/var/log/"*
    rm -rf "$PREFIX/tmp/"*
    
    info "缓存文件已清理"
}

restore_mirror() {
    info "恢复默认镜像..."
    
    if [ -f "$PREFIX/etc/apt/sources.list.bak" ]; then
        cp "$PREFIX/etc/apt/sources.list.bak" "$PREFIX/etc/apt/sources.list"
        info "已恢复备份的源文件"
    else
        cat > "$PREFIX/etc/apt/sources.list" <<EOF
deb https://packages.termux.org/apt/termux-main stable main
EOF
        info "已恢复默认源"
    fi
    
    rm -f "$PREFIX/etc/apt/sources.list.d/science.list"
    rm -f "$PREFIX/etc/apt/sources.list.d/game.list"
    
    apt update -y
    
    info "镜像已恢复"
}

remove_tools() {
    info "清理安全工具..."
    
    rm -rf "$HOME/tools"
    rm -rf "$SECBOX_DIR/tools"
    
    info "安全工具已清理"
}

main() {
    confirm_uninstall
    
    info "开始卸载..."
    
    info "步骤1/8: 停止相关服务..."
    stop_services
    
    info "步骤2/8: 清理定时任务..."
    remove_cron_jobs
    
    info "步骤3/8: 删除项目文件..."
    remove_files
    
    info "步骤4/8: 清理配置文件..."
    remove_config
    
    info "步骤5/8: 卸载软件包..."
    remove_packages
    
    info "步骤6/8: 清理模块和缓存..."
    remove_npm_modules
    remove_python_modules
    remove_caches
    
    info "步骤7/8: 清理安全工具..."
    remove_tools
    
    info "步骤8/8: 恢复默认镜像..."
    restore_mirror
    
    echo ""
    echo "========================================="
    echo "  卸载完成!"
    echo "========================================="
    echo ""
    info "建议重启 Termux 以完成清理"
    info "运行 'source ~/.bashrc' 刷新配置"
}

main