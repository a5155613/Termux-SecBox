#!/data/data/com.termux/files/usr/bin/bash

echo "=========================================="
echo "     Termux-SecBox GitHub 部署脚本"
echo "=========================================="
echo ""

check_git() {
    if ! command -v git &> /dev/null; then
        echo "[!] Git 未安装，正在安装..."
        pkg install git -y || { echo "[!] Git 安装失败"; exit 1; }
    fi
    echo "[+] Git 版本: $(git --version)"
}

check_gh() {
    if command -v gh &> /dev/null; then
        echo "[+] GitHub CLI 已安装: $(gh --version)"
        return 0
    else
        echo "[!] GitHub CLI 未安装"
        return 1
    fi
}

setup_git_config() {
    echo "[+] 配置 Git 用户信息..."
    
    if [ -z "$GIT_USER_NAME" ]; then
        read -p "请输入 GitHub 用户名: " GIT_USER_NAME
        export GIT_USER_NAME
    fi
    
    if [ -z "$GIT_USER_EMAIL" ]; then
        read -p "请输入 GitHub 邮箱: " GIT_USER_EMAIL
        export GIT_USER_EMAIL
    fi
    
    git config --global user.name "$GIT_USER_NAME"
    git config --global user.email "$GIT_USER_EMAIL"
    
    echo "[+] Git 用户配置完成"
}

init_repo() {
    echo "[+] 初始化 Git 仓库..."
    
    if [ -d ".git" ]; then
        echo "[!] 仓库已存在，跳过初始化"
        return 0
    fi
    
    git init || { echo "[!] 初始化失败"; exit 1; }
    echo "[+] Git 仓库初始化完成"
}

create_remote_repo() {
    local repo_name=$1
    
    if check_gh; then
        echo "[+] 使用 GitHub CLI 创建远程仓库..."
        
        if gh repo view "$GIT_USER_NAME/$repo_name" &> /dev/null; then
            echo "[!] 仓库 $repo_name 已存在"
            return 0
        fi
        
        echo "[+] 创建仓库: $repo_name"
        gh repo create "$repo_name" \
            --description "安卓离线安全渗透工具箱 - 让闲置旧手机变身随身渗透学习环境" \
            --public \
            --license MIT \
            || { echo "[!] 创建仓库失败"; return 1; }
        
        echo "[+] 远程仓库创建成功"
        return 0
    else
        echo "[!] GitHub CLI 未安装，请手动创建远程仓库"
        echo "[!] 访问: https://github.com/new"
        echo "[!] 仓库名: $repo_name"
        return 1
    fi
}

add_and_commit() {
    echo "[+] 添加文件..."
    git add . || { echo "[!] 添加文件失败"; exit 1; }
    
    echo "[+] 提交文件..."
    git commit -m "feat: 初始化 Termux-SecBox 项目

包含:
- 轻量化渗透扫描引擎（端口扫描、主机扫描、子域名扫描、漏洞检测）
- 微信安全机器人（告警推送、漏洞查询）
- 离线知识库（OWASP Top10、DVWA/Pikachu笔记、Linux命令、网络协议题库）
- 低内存优化脚本
- 报错解决方案文档
- 安全合规声明" || { echo "[!] 提交失败"; exit 1; }
    
    echo "[+] 文件提交完成"
}

setup_remote() {
    local repo_name=$1
    
    echo "[+] 配置远程仓库..."
    
    if git remote get-url origin &> /dev/null; then
        echo "[!] 远程仓库已配置"
        return 0
    fi
    
    local remote_url="https://github.com/$GIT_USER_NAME/$repo_name.git"
    
    if [ -n "$GH_TOKEN" ]; then
        remote_url="https://$GH_TOKEN@github.com/$GIT_USER_NAME/$repo_name.git"
    fi
    
    git remote add origin "$remote_url" || { echo "[!] 添加远程仓库失败"; return 1; }
    echo "[+] 远程仓库配置完成: $remote_url"
}

push_to_github() {
    echo "[+] 推送到 GitHub..."
    
    git branch -M main || { echo "[!] 创建主分支失败"; exit 1; }
    
    git push -u origin main || {
        echo "[!] 推送失败"
        echo "[!] 请检查网络连接或手动推送:"
        echo "    git push -u origin main"
        exit 1
    }
    
    echo "[+] 推送成功!"
}

main() {
    check_git
    setup_git_config
    init_repo
    add_and_commit
    
    local repo_name="Termux-SecBox"
    create_remote_repo "$repo_name"
    
    setup_remote "$repo_name"
    push_to_github
    
    echo ""
    echo "=========================================="
    echo "         部署完成!"
    echo "=========================================="
    echo "仓库地址: https://github.com/$GIT_USER_NAME/Termux-SecBox"
    echo ""
    echo "后续更新命令:"
    echo "  git add ."
    echo "  git commit -m '更新描述'"
    echo "  git push origin main"
}

main "$@"