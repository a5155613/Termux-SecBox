#!/data/data/com.termux/files/usr/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[*]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

PROXY_HOST="127.0.0.1"
PROXY_PORT="1080"
PROXY_TYPE="socks5"

show_current_proxy() {
    echo "当前代理配置:"
    echo ""
    echo "Git 代理:"
    git config --global --get http.proxy 2>/dev/null || echo "  未设置"
    git config --global --get https.proxy 2>/dev/null || echo "  未设置"
    echo ""
    echo "npm 代理:"
    npm config get proxy 2>/dev/null || echo "  未设置"
    npm config get https-proxy 2>/dev/null || echo "  未设置"
    echo ""
    echo "pnpm 代理:"
    pnpm config get proxy 2>/dev/null || echo "  未设置"
    echo ""
    echo "环境变量:"
    echo "  HTTP_PROXY: ${HTTP_PROXY:-未设置}"
    echo "  HTTPS_PROXY: ${HTTPS_PROXY:-未设置}"
    echo "  ALL_PROXY: ${ALL_PROXY:-未设置}"
}

set_git_proxy() {
    info "配置 Git 代理..."
    
    git config --global http.proxy "${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    git config --global https.proxy "${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    
    git config --global url."https://ghproxy.com/https://github.com/".insteadOf "https://github.com/"
    git config --global url."https://github.com/".insteadOf "git://github.com/"
    
    info "Git 代理配置完成"
}

clear_git_proxy() {
    info "清除 Git 代理..."
    
    git config --global --unset http.proxy
    git config --global --unset https.proxy
    git config --global --unset url."https://ghproxy.com/https://github.com/".insteadOf
    git config --global --unset url."https://github.com/".insteadOf
    
    info "Git 代理已清除"
}

set_npm_proxy() {
    info "配置 npm 代理..."
    
    npm config set proxy "${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    npm config set https-proxy "${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    
    info "npm 代理配置完成"
}

clear_npm_proxy() {
    info "清除 npm 代理..."
    
    npm config delete proxy
    npm config delete https-proxy
    
    info "npm 代理已清除"
}

set_pnpm_proxy() {
    info "配置 pnpm 代理..."
    
    pnpm config set proxy "${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    
    info "pnpm 代理配置完成"
}

clear_pnpm_proxy() {
    info "清除 pnpm 代理..."
    
    pnpm config delete proxy
    
    info "pnpm 代理已清除"
}

set_env_proxy() {
    info "配置环境变量代理..."
    
    clear_env_proxy
    
    echo "export HTTP_PROXY=${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}" >> "$HOME/.bashrc"
    echo "export HTTPS_PROXY=${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}" >> "$HOME/.bashrc"
    echo "export ALL_PROXY=${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}" >> "$HOME/.bashrc"
    echo "export NO_PROXY=localhost,127.0.0.1,::1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12" >> "$HOME/.bashrc"
    
    info "环境变量代理配置完成"
    info "运行 'source ~/.bashrc' 生效"
}

clear_env_proxy() {
    info "清除环境变量代理..."
    
    sed -i '/HTTP_PROXY/d' "$HOME/.bashrc"
    sed -i '/HTTPS_PROXY/d' "$HOME/.bashrc"
    sed -i '/ALL_PROXY/d' "$HOME/.bashrc"
    sed -i '/NO_PROXY/d' "$HOME/.bashrc"
    
    info "环境变量代理已清除"
}

set_custom_proxy() {
    echo ""
    read -p "代理类型 (http/socks5): " PROXY_TYPE
    read -p "代理主机: " PROXY_HOST
    read -p "代理端口: " PROXY_PORT
    
    info "使用自定义代理: ${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    
    set_git_proxy
    set_npm_proxy
    set_pnpm_proxy
    set_env_proxy
}

test_connection() {
    info "测试 GitHub 连接..."
    
    local result=$(curl -s --connect-timeout 5 -w "%{http_code}" -o /dev/null "https://github.com")
    
    if [ "$result" = "200" ]; then
        echo -e "${GREEN}连接成功${NC}"
    else
        echo -e "${RED}连接失败 (HTTP状态码: ${result})，请检查代理配置${NC}"
    fi
    
    info "测试 npm 镜像..."
    local npm_result=$(curl -s --connect-timeout 5 -w "%{http_code}" -o /dev/null "https://registry.npmmirror.com")
    
    if [ "$npm_result" = "200" ]; then
        echo -e "${GREEN}npm 镜像连接成功${NC}"
    else
        echo -e "${RED}npm 镜像连接失败${NC}"
    fi
}

auto_config_proxy() {
    info "自动配置代理..."
    
    if [ -n "$HTTP_PROXY" ]; then
        local proxy_url=$(echo "$HTTP_PROXY" | sed 's/http:\/\///;s/https:\/\///')
        PROXY_TYPE=$(echo "$HTTP_PROXY" | cut -d':' -f1)
        PROXY_HOST=$(echo "$proxy_url" | cut -d':' -f1)
        PROXY_PORT=$(echo "$proxy_url" | cut -d':' -f2)
        
        info "检测到环境变量代理: ${PROXY_TYPE}://${PROXY_HOST}:${PROXY_PORT}"
    else
        info "未检测到环境变量代理，使用默认配置"
    fi
    
    set_git_proxy
    set_npm_proxy
    set_pnpm_proxy
    
    info "自动配置完成"
}

main() {
    echo "========================================="
    echo "  Termux-SecBox 代理配置工具"
    echo "========================================="
    echo ""
    
    show_current_proxy
    
    echo ""
    echo "操作选项:"
    echo "1. 设置默认代理 (127.0.0.1:1080)"
    echo "2. 设置自定义代理"
    echo "3. 清除所有代理"
    echo "4. 只设置 Git 代理"
    echo "5. 只设置 npm 代理"
    echo "6. 只设置 pnpm 代理"
    echo "7. 只设置环境变量代理"
    echo "8. 只清除 Git 代理"
    echo "9. 只清除 npm 代理"
    echo "10. 自动配置代理"
    echo "11. 测试连接"
    echo ""
    
    read -p "输入选择: " choice
    
    case "$choice" in
        1)
            set_git_proxy
            set_npm_proxy
            set_pnpm_proxy
            set_env_proxy
            ;;
        2)
            set_custom_proxy
            ;;
        3)
            clear_git_proxy
            clear_npm_proxy
            clear_pnpm_proxy
            clear_env_proxy
            ;;
        4)
            set_git_proxy
            ;;
        5)
            set_npm_proxy
            ;;
        6)
            set_pnpm_proxy
            ;;
        7)
            set_env_proxy
            ;;
        8)
            clear_git_proxy
            ;;
        9)
            clear_npm_proxy
            ;;
        10)
            auto_config_proxy
            ;;
        11)
            test_connection
            ;;
        *)
            error "无效选择"
            exit 1
            ;;
    esac
    
    info "操作完成!"
}

main