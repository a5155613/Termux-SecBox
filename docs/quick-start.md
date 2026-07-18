# Termux-SecBox 快速上手教程

## 一、环境准备

### 1.1 安装 Termux

在 Android 手机上安装 Termux：
- F-Droid: https://f-droid.org/packages/com.termux/
- Google Play: https://play.google.com/store/apps/details?id=com.termux

### 1.2 基础配置

```bash
# 更新系统
pkg update && pkg upgrade -y

# 安装基础工具
pkg install -y git curl wget

# 配置存储权限
termux-setup-storage
```

---

## 二、一键安装

### 2.1 获取项目

```bash
git clone https://github.com/yourusername/Termux-SecBox.git
cd Termux-SecBox
```

### 2.2 执行安装脚本

```bash
bash install.sh
```

### 2.3 安装过程说明

安装脚本会自动完成以下步骤：
1. 检测设备内存，选择安装模式（完整模式/精简模式）
2. 配置国内镜像源
3. 安装核心工具链（Python3、NodeJS、PNPM、Git、MySQL）
4. 配置 Git 和 npm 代理
5. 安装安全工具
6. 配置低内存优化

---

## 三、快速开始

### 3.1 启动工具箱

```bash
secbox
```

### 3.2 子命令使用

```bash
# 渗透扫描
secbox scan

# 微信安全机器人
secbox robot

# 网安计算器
secbox calc

# 学习题库
secbox quiz

# 查看工具
secbox tools

# 模式切换
secbox mode

# 系统状态
secbox status
```

---

## 四、渗透扫描

### 4.1 端口扫描

```bash
# 扫描目标端口
python scanner/main.py -t 192.168.1.1 -s port -p 1-1000

# 指定线程数
python scanner/main.py -t 192.168.1.1 -s port -T 20
```

### 4.2 主机扫描

```bash
# 扫描整个网段
python scanner/main.py -n 192.168.1.0/24 -s host
```

### 4.3 子域名扫描

```bash
# 扫描域名的子域名
python scanner/main.py -d example.com -s subdomain
```

### 4.4 漏洞扫描

```bash
# 扫描目标漏洞
python scanner/main.py -t http://example.com -s vuln

# 生成报告
python scanner/main.py -t http://example.com -s vuln -o ./reports
```

---

## 五、微信安全机器人

### 5.1 启动机器人

```bash
cd wechat-sec-bot
node bot_core.js
```

### 5.2 使用命令

在微信中发送以下命令：
- `帮助` - 显示帮助信息
- `安全告警 sql注入` - 查询安全告警
- `安全提醒` - 获取安全建议
- `漏洞列表` - 列出漏洞类型

---

## 六、网安计算器

### 6.1 启动计算器

```bash
python python/calculator.py
```

### 6.2 功能列表

1. 子网计算器
2. 哈希计算器
3. 编码/解码工具
4. Payload生成器
5. IP格式转换
6. 端口范围计算器

---

## 七、学习题库

### 7.1 启动题库

```bash
python python/quiz.py
```

### 7.2 题目分类

- Web安全
- 网络基础
- 密码学
- 工具使用
- 安全概念

---

## 八、常见问题

### Q1: 安装失败怎么办？

```bash
# 查看排错文档
cat docs/TROUBLESHOOTING.md

# 手动运行各个脚本
bash scripts/mirror_fix.sh
bash scripts/env_build.sh
bash scripts/proxy_fix.sh
bash scripts/memory_opt.sh
```

### Q2: 扫描工具闪退？

```bash
# 切换到精简模式
secbox mode

# 减少线程数
python scanner/main.py -t 192.168.1.1 -s port -T 5
```

### Q3: 如何卸载？

```bash
bash scripts/uninstall.sh
```

---

## 九、相关链接

- GitHub仓库: https://github.com/yourusername/Termux-SecBox
- 官方文档: docs/
- 排错手册: docs/TROUBLESHOOTING.md