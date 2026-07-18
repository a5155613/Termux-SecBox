#!/data/data/com.termux/files/usr/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[*]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

SECBOX_DIR="$HOME/SecBox"
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

detect_mode() {
    local mem_total=$(free -m | grep Mem | awk '{print $2}')
    if [ "$mem_total" -lt 3000 ]; then
        echo "lite"
    else
        echo "full"
    fi
}

create_project_structure() {
    info "创建项目结构..."
    
    mkdir -p "$SECBOX_DIR"
    mkdir -p "$SECBOX_DIR/scripts"
    mkdir -p "$SECBOX_DIR/scanner"
    mkdir -p "$SECBOX_DIR/scanner/asset_scan"
    mkdir -p "$SECBOX_DIR/scanner/vul_scan"
    mkdir -p "$SECBOX_DIR/scanner/report_build"
    mkdir -p "$SECBOX_DIR/scanner/utils"
    mkdir -p "$SECBOX_DIR/wechat-sec-bot"
    mkdir -p "$SECBOX_DIR/offline-knowledge/owasp-top10"
    mkdir -p "$SECBOX_DIR/offline-knowledge/dvwa-pikachu-notes"
    mkdir -p "$SECBOX_DIR/offline-knowledge/linux-command"
    mkdir -p "$SECBOX_DIR/offline-knowledge/interview-qa"
    mkdir -p "$SECBOX_DIR/docs"
    mkdir -p "$SECBOX_DIR/config"
    mkdir -p "$SECBOX_DIR/data/db"
    mkdir -p "$SECBOX_DIR/tools"
    mkdir -p "$SECBOX_DIR/python"
    
    info "项目结构创建完成"
}

copy_files() {
    info "复制项目文件..."
    
    cp -r "$SCRIPT_DIR/scripts/"* "$SECBOX_DIR/scripts/" 2>/dev/null || warn "scripts 目录为空"
    cp -r "$SCRIPT_DIR/scanner/"* "$SECBOX_DIR/scanner/" 2>/dev/null || warn "scanner 目录为空"
    cp -r "$SCRIPT_DIR/wechat-sec-bot/"* "$SECBOX_DIR/wechat-sec-bot/" 2>/dev/null || warn "wechat-sec-bot 目录为空"
    cp -r "$SCRIPT_DIR/offline-knowledge/"* "$SECBOX_DIR/offline-knowledge/" 2>/dev/null || warn "offline-knowledge 目录为空"
    cp -r "$SCRIPT_DIR/docs/"* "$SECBOX_DIR/docs/" 2>/dev/null || warn "docs 目录为空"
    cp -r "$SCRIPT_DIR/config/"* "$SECBOX_DIR/config/" 2>/dev/null || warn "config 目录为空"
    cp -r "$SCRIPT_DIR/python/"* "$SECBOX_DIR/python/" 2>/dev/null || warn "python 目录为空"
    cp "$SCRIPT_DIR/secbox" "$SECBOX_DIR/" 2>/dev/null || warn "secbox 脚本不存在"
    
    chmod +x "$SECBOX_DIR/scripts/"*.sh 2>/dev/null || true
    chmod +x "$SECBOX_DIR/secbox" 2>/dev/null || true
    
    info "项目文件复制完成"
}

install_security_tools() {
    info "安装安全工具..."
    
    mkdir -p "$SECBOX_DIR/tools"
    
    local tools=(
        "https://github.com/sqlmapproject/sqlmap.git"
        "https://github.com/danielmiessler/SecLists.git"
        "https://github.com/codingo/Interlace.git"
        "https://github.com/s0md3v/Photon.git"
    )
    
    local network_available=1
    timeout 5 git ls-remote --exit-code https://github.com/ 2>/dev/null || network_available=0
    
    if [ "$network_available" -eq 1 ]; then
        for tool_url in "${tools[@]}"; do
            local tool_name=$(basename "$tool_url" .git)
            info "克隆 $tool_name..."
            git clone "$tool_url" "$SECBOX_DIR/tools/$tool_name" 2>/dev/null || warn "$tool_name 已存在"
        done
        info "安全工具安装完成"
    else
        warn "网络不可用，跳过安全工具安装"
        warn "离线模式下，内置扫描引擎仍可正常使用"
        warn "联网后可手动安装: git clone https://github.com/sqlmapproject/sqlmap.git tools/sqlmap"
    fi
}

install_node_modules() {
    info "安装 NodeJS 模块..."
    
    local network_available=1
    timeout 5 npm view wechaty version 2>/dev/null || network_available=0
    
    if [ "$network_available" -eq 1 ]; then
        npm install -g wechaty 2>/dev/null || warn "wechaty 安装失败"
        npm install -g qrcode-terminal 2>/dev/null || warn "qrcode-terminal 安装失败"
        info "NodeJS 模块安装完成"
    else
        warn "网络不可用，跳过 NodeJS 模块安装"
        warn "离线模式下，机器人功能不可用"
        warn "联网后可手动安装: npm install -g wechaty qrcode-terminal"
    fi
}

setup_bashrc() {
    info "配置 bashrc..."
    
    if ! grep -q "Termux-SecBox" "$HOME/.bashrc"; then
        echo "" >> "$HOME/.bashrc"
        echo "# Termux-SecBox 配置" >> "$HOME/.bashrc"
        echo "export PATH=\"$SECBOX_DIR:\$PATH\"" >> "$HOME/.bashrc"
        echo "alias secbox='$SECBOX_DIR/secbox'" >> "$HOME/.bashrc"
        info "bashrc 配置完成"
    else
        warn "bashrc 已配置"
    fi
}

main() {
    clear
    echo "========================================="
    echo "  Termux-SecBox 一键部署脚本"
    echo "  安卓离线安全渗透工具箱"
    echo "========================================="
    
    local mode=$(detect_mode)
    echo ""
    if [ "$mode" = "lite" ]; then
        warn "检测到低内存环境 (<3GB)，将使用精简模式"
    else
        info "检测到充足内存 (>=3GB)，将使用完整模式"
    fi
    
    echo ""
    read -p "确认继续安装? (y/n): " confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
        info "安装已取消"
        exit 0
    fi
    
    info "开始部署..."
    
    create_project_structure
    copy_files
    
    info "步骤1/5: 配置镜像源..."
    if [ -f "$SECBOX_DIR/scripts/mirror_fix.sh" ]; then
        bash "$SECBOX_DIR/scripts/mirror_fix.sh" <<EOF
1
EOF
    else
        warn "镜像源脚本不存在，跳过"
    fi
    
    info "步骤2/5: 构建基础环境..."
    if [ -f "$SECBOX_DIR/scripts/env_build.sh" ]; then
        bash "$SECBOX_DIR/scripts/env_build.sh" <<EOF
y
EOF
    else
        warn "环境构建脚本不存在，跳过"
    fi
    
    info "步骤3/5: 配置代理..."
    if [ -f "$SECBOX_DIR/scripts/proxy_fix.sh" ]; then
        bash "$SECBOX_DIR/scripts/proxy_fix.sh" <<EOF
1
EOF
    else
        warn "代理配置脚本不存在，跳过"
    fi
    
    info "步骤4/5: 安装安全工具..."
    install_security_tools
    install_node_modules
    
    info "步骤5/5: 配置内存优化..."
    if [ -f "$SECBOX_DIR/scripts/memory_opt.sh" ]; then
        if [ "$mode" = "lite" ]; then
            bash "$SECBOX_DIR/scripts/memory_opt.sh" <<EOF
2
EOF
        else
            bash "$SECBOX_DIR/scripts/memory_opt.sh" <<EOF
3
EOF
        fi
    else
        warn "内存优化脚本不存在，跳过"
    fi
    
    setup_bashrc
    
    echo ""
    echo "========================================="
    echo "  部署完成!"
    echo "========================================="
    echo ""
    info "项目目录: $SECBOX_DIR"
    info "安装模式: $mode"
    info ""
    info "使用方法:"
    info "  1. 运行 'source ~/.bashrc' 加载配置"
    info "  2. 运行 'secbox' 启动工具箱"
    info ""
    info "工具箱命令:"
    info "  secbox scan      - 启动渗透扫描"
    info "  secbox robot     - 启动微信安全机器人"
    info "  secbox calc      - 启动网安计算器"
    info "  secbox quiz      - 启动学习题库"
    info "  secbox mode      - 切换运行模式"
    info ""
    info "文档位置: $SECBOX_DIR/docs/"
    info "排错手册: $SECBOX_DIR/docs/TROUBLESHOOTING.md"
}

main