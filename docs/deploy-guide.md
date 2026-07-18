# Termux-SecBox GitHub 部署指南

## 一、环境准备

### 1.1 安装 Git

**Windows**:
```powershell
# 下载安装: https://git-scm.com/download/win
# 或使用 winget
winget install Git.Git
```

**Linux/macOS**:
```bash
# Debian/Ubuntu
sudo apt install git -y

# macOS
brew install git
```

**Termux**:
```bash
pkg install git -y
```

### 1.2 安装 GitHub CLI（推荐）

**Windows**:
```powershell
winget install GitHub.cli
```

**Linux**:
```bash
# Debian/Ubuntu
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update && sudo apt install gh -y
```

**macOS**:
```bash
brew install gh
```

### 1.3 配置 Git 用户信息

```bash
git config --global user.name "你的GitHub用户名"
git config --global user.email "你的GitHub邮箱"
```

---

## 二、部署步骤

### 2.1 初始化 Git 仓库

```bash
cd /path/to/Termux-SecBox
git init
```

### 2.2 添加文件并提交

```bash
# 添加所有文件（.gitignore 会自动忽略不需要的文件）
git add .

# 提交
git commit -m "feat: 初始化 Termux-SecBox 项目

包含:
- 轻量化渗透扫描引擎（端口扫描、主机扫描、子域名扫描、漏洞检测）
- 微信安全机器人（告警推送、漏洞查询）
- 离线知识库（OWASP Top10、DVWA/Pikachu笔记、Linux命令、网络协议题库）
- 低内存优化脚本
- 报错解决方案文档
- 安全合规声明"
```

### 2.3 创建远程仓库

**方法一: 使用 GitHub CLI（推荐）**

```bash
# 登录 GitHub
gh auth login

# 创建仓库
gh repo create Termux-SecBox \
    --description "安卓离线安全渗透工具箱 - 让闲置旧手机变身随身渗透学习环境" \
    --public \
    --license MIT
```

**方法二: 手动创建**

1. 访问 https://github.com/new
2. 仓库名: `Termux-SecBox`
3. 描述: `安卓离线安全渗透工具箱 - 让闲置旧手机变身随身渗透学习环境`
4. 选择 Public
5. 选择 MIT 许可证
6. 点击 Create repository

### 2.4 配置远程仓库并推送

```bash
# 替换为你的用户名
git remote add origin https://github.com/你的用户名/Termux-SecBox.git

# 重命名主分支
git branch -M main

# 推送
git push -u origin main
```

---

## 三、后续更新

```bash
# 添加更改
git add .

# 提交
git commit -m "描述你的更新内容"

# 推送
git push origin main
```

---

## 四、Windows 环境部署脚本

创建 `deploy.bat` 文件：

```bat
@echo off
chcp 65001 >nul
echo ==========================================
echo     Termux-SecBox GitHub 部署脚本
echo ==========================================
echo.

set /p GIT_USER_NAME=请输入 GitHub 用户名: 
set /p GIT_USER_EMAIL=请输入 GitHub 邮箱: 

echo.
echo [+] 配置 Git 用户信息...
git config --global user.name "%GIT_USER_NAME%"
git config --global user.email "%GIT_USER_EMAIL%"

echo [+] 初始化 Git 仓库...
git init

echo [+] 添加文件...
git add .

echo [+] 提交文件...
git commit -m "feat: 初始化 Termux-SecBox 项目"

echo [+] 配置远程仓库...
git remote add origin https://github.com/%GIT_USER_NAME%/Termux-SecBox.git

echo [+] 重命名分支...
git branch -M main

echo [+] 推送到 GitHub...
git push -u origin main

echo.
echo ==========================================
echo         部署完成!
echo ==========================================
echo 仓库地址: https://github.com/%GIT_USER_NAME%/Termux-SecBox
pause
```

**使用方式**:
```cmd
deploy.bat
```

---

## 五、Termux 环境部署脚本

使用已创建的部署脚本：

```bash
cd ~/Termux-SecBox
bash scripts/deploy_github.sh
```

---

## 六、常见问题

### Q1: 推送失败 - 认证问题

```bash
# 使用 HTTPS 认证
git push -u origin main
# 会提示输入用户名和密码

# 或使用 SSH 密钥
ssh-keygen -t ed25519 -C "your_email@example.com"
# 将 ~/.ssh/id_ed25519.pub 添加到 GitHub SSH keys
```

### Q2: 推送失败 - 网络问题

```bash
# 配置代理
git config --global http.proxy http://127.0.0.1:8080
git config --global https.proxy http://127.0.0.1:8080

# 或使用 ghproxy 镜像
git config --global url."https://ghproxy.com/https://github.com/".insteadOf "https://github.com/"
```

### Q3: 推送失败 - 仓库已存在

```bash
# 检查远程仓库
git remote -v

# 删除旧远程仓库
git remote remove origin

# 添加新远程仓库
git remote add origin https://github.com/你的用户名/Termux-SecBox.git
```

### Q4: GitHub CLI 登录失败

```bash
# 使用浏览器登录
gh auth login --web

# 或使用 Token
gh auth login --with-token < token.txt
```

---

## 七、部署检查清单

- [ ] 安装 Git 并配置用户信息
- [ ] 创建 `.gitignore` 文件
- [ ] 初始化 Git 仓库
- [ ] 添加并提交文件
- [ ] 在 GitHub 创建远程仓库
- [ ] 配置远程仓库 URL
- [ ] 推送到 GitHub
- [ ] 验证仓库内容

---

## 八、仓库结构预览

```
Termux-SecBox/
├── .gitignore
├── README.md
├── LICENSE
├── install.sh
├── secbox
├── scripts/
│   ├── mirror_fix.sh
│   ├── env_build.sh
│   ├── proxy_fix.sh
│   ├── memory_opt.sh
│   ├── uninstall.sh
│   └── deploy_github.sh
├── scanner/
│   ├── main.py
│   ├── asset_scan/
│   ├── vul_scan/
│   ├── report_build/
│   └── utils/
├── wechat-sec-bot/
│   ├── bot_core.js
│   ├── cmd_list.txt
│   ├── package.json
│   └── start_bot.sh
├── offline-knowledge/
│   ├── owasp-top10/
│   ├── dvwa-pikachu-notes/
│   ├── linux-command/
│   ├── network-protocol/
│   └── interview-qa/
└── docs/
    ├── quick-start.md
    ├── TROUBLESHOOTING.md
    ├── function-intro.md
    ├── legal-notice.md
    └── deploy-guide.md
```

---

**最后更新**: 2026年7月