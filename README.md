# Termux-SecBox 📱🔒

> 安卓离线安全渗透工具箱 - 让闲置旧手机变身随身渗透学习环境

![GitHub Stars](https://img.shields.io/github/stars/yourusername/Termux-SecBox?style=flat-square)
![GitHub Forks](https://img.shields.io/github/forks/yourusername/Termux-SecBox?style=flat-square)
![GitHub Issues](https://img.shields.io/github/issues/yourusername/Termux-SecBox?style=flat-square)
![GitHub License](https://img.shields.io/github/license/yourusername/Termux-SecBox?style=flat-square)
![Python Version](https://img.shields.io/badge/python-3.8%2B-blue?style=flat-square)
![Node.js Version](https://img.shields.io/badge/node-18%2B-green?style=flat-square)

---

## 🌟 项目特色

### 🔧 一键全自动部署
一条命令搞定全部环境，整合所有踩坑解决方案：
- Git 代理配置与镜像加速
- PNPM 安装与版本管理
- 国内镜像源自动切换
- ARM 架构兼容处理

### 📱 低内存优化适配
专门针对 2G/3G 老旧安卓手机优化：
- 默认线程数降至 3，防止内存溢出
- 进程优先级自动降低，避免后台被杀
- 定时清理缓存，释放内存空间
- 自动检测内存选择运行模式

### 🎯 分层工具集
离线渗透工具 + 安全机器人 + 网安学习题库三合一：
- **扫描引擎**: 端口扫描、存活主机、子域名爆破、漏洞检测
- **安全机器人**: 微信告警推送、安全建议、漏洞查询
- **学习题库**: OWASP Top 10、DVWA/Pikachu笔记、Linux命令、面试题

### ⚙️ 兼容模式
| 模式 | 适用设备 | 功能特点 |
|------|----------|----------|
| **完整模式** | 4GB+内存设备 | 包含全部功能和加密库 |
| **精简模式** | 2GB/3GB内存设备 | 舍弃不兼容加密库，保留全部扫描功能 |

---

## 📁 项目结构

```
Termux-SecBox/
├── install.sh              # 一键安装脚本
├── secbox                  # 工具箱主入口
├── scripts/                # 自动化脚本合集
│   ├── mirror_fix.sh       # 镜像源修复
│   ├── env_build.sh        # 环境构建
│   ├── proxy_fix.sh        # 代理配置
│   ├── memory_opt.sh       # 内存优化
│   └── uninstall.sh        # 一键卸载
├── scanner/                # 轻量化渗透扫描引擎
│   ├── asset_scan/         # 资产扫描 (端口/主机/子域名)
│   ├── vul_scan/           # 漏洞扫描 (SQL注入/XSS/文件上传)
│   ├── report_build/       # 报告生成
│   └── utils/              # 工具模块
├── wechat-sec-bot/         # 微信安全机器人
│   ├── bot_core.js         # 机器人核心
│   └── cmd_list.txt        # 命令列表
├── offline-knowledge/      # 离线知识库
│   ├── owasp-top10/        # OWASP Top 10 详解
│   ├── dvwa-pikachu-notes/ # 漏洞靶场笔记
│   ├── linux-command/      # Linux命令速查
│   └── interview-qa/       # 面试题库
├── docs/                   # 文档
│   ├── quick-start.md      # 快速上手
│   ├── TROUBLESHOOTING.md  # 报错解决方案
│   ├── function-intro.md   # 功能详解
│   └── legal-notice.md     # 安全合规声明
└── config/                 # 配置文件
    ├── thread-limit.conf   # 线程限制 (默认3)
    └── bot-config-demo.json # 机器人配置
```

---

## 🚀 快速开始

### 环境要求
- Android 7.0+
- Termux (推荐从 F-Droid 安装)
- 建议 2GB+ 内存

### 安装步骤

```bash
# 1. 安装 Termux
# F-Droid: https://f-droid.org/packages/com.termux/

# 2. 更新系统
pkg update && pkg upgrade -y

# 3. 安装基础工具
pkg install -y git curl wget

# 4. 配置存储权限
termux-setup-storage

# 5. 克隆项目 (使用镜像加速)
git config --global url."https://ghproxy.com/https://github.com/".insteadOf "https://github.com/"
git clone https://github.com/yourusername/Termux-SecBox.git
cd Termux-SecBox

# 6. 一键安装
bash install.sh
```

### 部署演示

```
[+] 检测设备内存...
[+] 2GB 内存，使用精简模式
[+] 配置国内镜像源...
[+] 安装 Python3、NodeJS、PNPM...
[+] 配置 Git 代理...
[+] 安装安全工具...
[+] 配置低内存优化...
[+] 安装完成!
[+] 启动命令: secbox
```

### 使用方法

```bash
# 启动工具箱
secbox

# 子命令
secbox scan      # 启动渗透扫描
secbox robot     # 启动微信安全机器人
secbox calc      # 启动网安计算器
secbox quiz      # 启动学习题库
secbox tools     # 查看已安装工具
secbox mode      # 切换运行模式
secbox status    # 查看系统状态
```

---

## 🔍 扫描引擎

### 资产扫描

```bash
# 端口扫描 (默认3线程)
python scanner/main.py -t 192.168.1.1 -s port -p 1-1000

# 存活主机扫描
python scanner/main.py -n 192.168.1.0/24 -s host

# 子域名扫描
python scanner/main.py -d example.com -s subdomain
```

### 漏洞扫描

```bash
# SQL注入检测
python scanner/vul_scan/sql_injection.py -u http://example.com

# XSS检测
python scanner/vul_scan/xss_scanner.py -u http://example.com

# 文件上传检测
python scanner/vul_scan/file_upload.py -u http://example.com/upload

# 综合漏洞扫描
python scanner/main.py -t http://example.com -s vuln -o ./reports
```

### 扫描结果示例

```
[+] 端口扫描完成
[+] 开放端口:
    - 22/tcp  open  ssh
    - 80/tcp  open  http
    - 443/tcp open  https
    - 3306/tcp open mysql

[+] 漏洞扫描完成
[+] 发现漏洞:
    - [高危] SQL注入: http://example.com?id=1'
    - [中危] XSS反射型: http://example.com/search?q=<script>
    - [低危] 目录遍历: http://example.com/../../etc/passwd
```

---

## 💬 微信安全机器人

```bash
cd wechat-sec-bot
node bot_core.js
```

**微信命令**:
- `scan url=xxx` - 启动目标站点漏洞扫描
- `asset list` - 查看已扫描资产
- `owasp [关键词]` - 查询漏洞原理与防御方案
- `help` - 显示帮助信息

---

## 📚 离线知识库

### 内容概览

| 模块 | 内容 | 文件路径 |
|------|------|----------|
| OWASP Top 10 | A01-A10完整攻防+面试考点 | `offline-knowledge/owasp-top10/` |
| DVWA笔记 | SQL注入、XSS、命令执行、文件上传通关 | `offline-knowledge/dvwa-pikachu-notes/dvwa.md` |
| Pikachu笔记 | 宽字节注入、XSS盲打、反序列化通关 | `offline-knowledge/dvwa-pikachu-notes/pikachu.md` |
| Linux命令 | 渗透常用命令速查表 | `offline-knowledge/linux-command/` |
| 网络协议 | ARP、IP分片、子网计算、APT、DDoS题库 | `offline-knowledge/network-protocol/` |
| 面试题库 | 选择题、简答题、综合题 | `offline-knowledge/interview-qa/` |

### 查看方式

```bash
# 查看DVWA笔记
cat offline-knowledge/dvwa-pikachu-notes/dvwa.md

# 分页查看OWASP Top10
less offline-knowledge/owasp-top10/owasp-top10.md

# 搜索特定漏洞
grep -n "SQL注入" offline-knowledge/dvwa-pikachu-notes/dvwa.md
```

---

## 📊 功能介绍

### 核心功能

1. **资产收集**
   - ICMP存活主机探测
   - 自定义端口范围扫描
   - EDU子域名轻量字典爆破
   - 网站后台目录扫描

2. **漏洞检测**
   - GET/POST参数SQL注入检测（布尔/报错/时间盲注）
   - XSS反射型漏洞检测
   - 文件上传后缀绕过检测

3. **辅助工具**
   - IP子网计算器
   - 编码转换工具（Base64/URL/Hex）
   - 哈希计算工具（MD5/SHA1/SHA256）
   - Payload生成器

4. **报告生成**
   - 自动输出Markdown格式报告
   - 包含漏洞地址、风险等级、修复建议

5. **微信机器人**
   - 扫描完成推送漏洞报告
   - 漏洞定时预警
   - 查询离线题库

---

## 📈 更新计划

### 当前版本 (v2.0)

- ✅ 基础扫描引擎完成
- ✅ 离线知识库完善
- ✅ 微信机器人核心功能
- ✅ 低内存优化适配
- ✅ 报错解决方案文档

### 计划更新

| 版本 | 时间 | 功能 |
|------|------|------|
| v2.1 | 2026年8月 | 添加被动信息收集模块 |
| v2.2 | 2026年9月 | 添加目录爆破工具 |
| v2.3 | 2026年10月 | 添加Webshell管理功能 |
| v3.0 | 2026年12月 | 重构扫描引擎，支持插件化 |
| v3.1 | 2027年1月 | 添加移动端Web界面 |

---

## 🤝 贡献指南

### 如何贡献

1. **Fork 项目**
   ```bash
   git fork https://github.com/yourusername/Termux-SecBox.git
   ```

2. **创建分支**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **提交更改**
   ```bash
   git add .
   git commit -m "feat: 添加新功能描述"
   ```

4. **推送到分支**
   ```bash
   git push origin feature/your-feature-name
   ```

5. **创建 Pull Request**

### 贡献类型

- 🐛 **Bug修复**: 修复已知问题
- ✨ **新功能**: 添加新的扫描模块或工具
- 📝 **文档改进**: 完善文档和教程
- 🔧 **代码优化**: 优化性能和代码质量
- 🎨 **UI改进**: 改进界面和交互

### 代码规范

- Python代码遵循 PEP 8 规范
- JavaScript代码遵循 ESLint 规范
- 提交信息使用 Conventional Commits 格式
- 每个功能模块添加单元测试

### 开发环境

```bash
# 克隆项目
git clone https://github.com/yourusername/Termux-SecBox.git
cd Termux-SecBox

# 安装依赖
pip install -r requirements.txt
pnpm install

# 运行测试
python -m pytest tests/
```

---

## ⚠️ 安全合规声明

**本工具仅用于合法的安全测试和学习目的**。在使用前，请确保你已获得目标系统所有者的**书面授权**。

未经授权的渗透测试可能违反法律法规，请遵守《中华人民共和国网络安全法》等相关法律。

详细信息请查看 [安全合规声明](docs/legal-notice.md)

---

## 📖 文档

| 文档 | 描述 |
|------|------|
| [快速上手](docs/quick-start.md) | 安装和使用教程 |
| [报错解决方案](docs/TROUBLESHOOTING.md) | 常见问题和解决方案 |
| [功能详解](docs/function-intro.md) | 各模块功能详细介绍 |
| [安全合规声明](docs/legal-notice.md) | 法律声明和使用规范 |

---

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE)

---

## 📞 联系方式

- GitHub Issues: [https://github.com/yourusername/Termux-SecBox/issues](https://github.com/yourusername/Termux-SecBox/issues)
- 邮件: security@example.com

---

**让安全学习随时随地** 📱🔒

---

> **提示**: 本项目已针对低内存安卓设备优化，默认线程数为3，如有需要可通过 `--threads` 参数调整。