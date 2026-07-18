#!/data/data/com.termux/files/usr/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[*]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

SECBOX_DIR="$HOME/SecBox"

detect_mode() {
    local mem_total=$(free -m | grep Mem | awk '{print $2}')
    if [ "$mem_total" -lt 3000 ]; then
        echo "lite"
    else
        echo "full"
    fi
}

configure_npm_mirror() {
    info "配置 npm 国内镜像..."
    
    npm config set registry https://registry.npmmirror.com/
    npm config set disturl https://npmmirror.com/dist/
    
    info "npm 镜像已配置为 npmmirror"
}

install_git() {
    info "安装 Git..."
    
    apt install -y git
    
    info "Git 安装完成"
}

install_python() {
    info "安装 Python3..."
    
    apt install -y python3 python3-pip
    
    pip3 install --upgrade pip
    
    pip3 config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
    
    local base_modules=(
        requests
        ipaddress
        colorama
    )
    
    for module in "${base_modules[@]}"; do
        pip3 install "$module"
    done
    
    info "Python3 安装完成"
}

install_node() {
    info "安装 NodeJS..."
    
    apt install -y nodejs npm
    
    npm install -g npm@latest
    
    npm config set unsafe-perm true
    npm config set user 0
    
    configure_npm_mirror
    
    info "NodeJS 安装完成"
}

install_security_tools() {
    info "安装基础安全工具..."
    
    apt install -y \
        nmap \
        netcat-openbsd \
        whois \
        dnsutils \
        iputils-ping \
        openssl \
        openssh \
        htop \
        nano \
        tsu
    
    info "基础安全工具安装完成"
}

main() {
    echo "========================================="
    echo "  Termux-SecBox 环境构建工具"
    echo "  [轻量化模式 - 适配手机]"
    echo "========================================="
    echo ""
    
    local mode=$(detect_mode)
    
    if [ "$mode" = "lite" ]; then
        warn "检测到低内存环境 (<3GB)，使用精简模式"
    else
        info "检测到充足内存，使用标准模式"
    fi
    
    echo ""
    read -p "确认继续安装? (y/n): " confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        info "安装已取消"
        exit 0
    fi
    
    info "开始构建环境..."
    
    info "步骤1/4: 安装 Git..."
    install_git
    
    info "步骤2/4: 安装 Python3..."
    install_python
    
    info "步骤3/4: 安装 NodeJS..."
    install_node
    
    info "步骤4/4: 安装基础安全工具..."
    install_security_tools
    
    info "环境构建完成!"
    info "运行 'source ~/.bashrc' 加载配置"
}

main