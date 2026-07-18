# Termux-SecBox 功能详解

## 一、项目概述

Termux-SecBox 是一个专为安卓手机设计的离线安全渗透工具箱，提供一站式安全测试解决方案。

### 核心特色

1. **一键部署**: 一条命令搞定全部环境
2. **低内存优化**: 针对老旧手机优化
3. **分层工具集**: 扫描引擎 + 安全机器人 + 学习题库
4. **模式切换**: 完整模式/精简模式适配不同设备

---

## 二、部署脚本

### 2.1 install.sh - 主安装脚本

**功能**: 一键部署整个环境

**执行流程**:
1. 检测内存，选择安装模式
2. 配置镜像源
3. 安装核心工具
4. 配置代理
5. 安装安全工具
6. 配置低内存优化

**使用**:
```bash
bash install.sh
```

### 2.2 mirror_fix.sh - 镜像修复工具

**功能**: 自动切换国内镜像源

**支持镜像**:
- 清华大学 (TUNA)
- 中国科学技术大学 (USTC)
- 阿里云 (ALIYUN)
- 官方默认

**使用**:
```bash
bash scripts/mirror_fix.sh
```

### 2.3 env_build.sh - 环境构建工具

**功能**: 安装 Python3、NodeJS、PNPM、Git、MySQL

**支持模式**:
- 完整模式: 安装加密库
- 精简模式: 跳过加密库

**使用**:
```bash
bash scripts/env_build.sh
```

### 2.4 proxy_fix.sh - 代理配置工具

**功能**: 配置 Git、npm、环境变量代理

**使用**:
```bash
bash scripts/proxy_fix.sh
```

### 2.5 memory_opt.sh - 内存优化工具

**功能**: 配置低内存优化参数

**优化项**:
- 设置线程数
- 设置内存限制
- 启用屏幕常亮锁
- 清理进程
- 释放缓存

**使用**:
```bash
bash scripts/memory_opt.sh
```

### 2.6 uninstall.sh - 卸载工具

**功能**: 一键卸载所有组件

**清理内容**:
- 项目文件
- 配置文件
- 软件包
- npm/Python 模块

**使用**:
```bash
bash scripts/uninstall.sh
```

---

## 三、扫描引擎

### 3.1 asset_scan - 资产扫描模块

#### port_scanner.py
**功能**: 端口扫描

**参数**:
- `-t` 目标IP
- `-p` 端口范围
- `-T` 线程数

**使用**:
```bash
python scanner/asset_scan/port_scanner.py -t 192.168.1.1 -p 1-1000
```

#### host_scanner.py
**功能**: 存活主机扫描

**参数**:
- `-n` 网络地址
- `-T` 线程数

**使用**:
```bash
python scanner/asset_scan/host_scanner.py -n 192.168.1.0/24
```

#### subdomain_scanner.py
**功能**: 子域名爆破

**参数**:
- `-d` 目标域名
- `-T` 线程数

**使用**:
```bash
python scanner/asset_scan/subdomain_scanner.py -d example.com
```

### 3.2 vul_scan - 漏洞扫描模块

#### sql_injection.py
**功能**: SQL注入检测

**Payload类型**:
- `' OR 1=1--`
- `' AND '1'='1`
- `' UNION SELECT 1,2,3--`

**使用**:
```bash
python scanner/vul_scan/sql_injection.py -u http://example.com
```

#### xss_scanner.py
**功能**: XSS检测

**Payload类型**:
- `<script>alert(1)</script>`
- `<img src=x onerror=alert(1)>`
- `<svg/onload=alert(1)>`

**使用**:
```bash
python scanner/vul_scan/xss_scanner.py -u http://example.com
```

#### file_upload.py
**功能**: 文件上传漏洞检测

**Payload类型**:
- `test.php`
- `test.php5`
- `test.gif` (包含PHP代码)

**使用**:
```bash
python scanner/vul_scan/file_upload.py -u http://example.com/upload
```

### 3.3 report_build - 报告生成模块

#### report_generator.py
**功能**: 自动生成漏洞报告

**报告格式**: Markdown

**适配**: EDUSRC漏洞报告模板

**使用**:
```bash
python scanner/report_build/report_generator.py -t example.com
```

### 3.4 utils - 工具模块

#### network_utils.py
**功能**: 网络工具

**功能列表**:
- 子网计算
- IP格式转换
- IP验证
- IP范围生成

#### encoding_utils.py
**功能**: 编码解码工具

**功能列表**:
- Base64编码解码
- URL编码解码
- Hex编码解码
- HTML编码解码
- Unicode编码解码

---

## 四、微信安全机器人

### 4.1 bot_core.js

**功能**: 微信安全告警推送

**命令列表**:
- `帮助` - 显示帮助信息
- `安全告警 [关键词]` - 查询安全告警
- `安全提醒` - 获取安全建议
- `漏洞列表` - 列出漏洞类型
- `scan` - 查看扫描工具
- `calc` - 查看计算器功能
- `quiz` - 查看题库

**支持的告警类型**:
- SQL注入
- XSS
- CSRF
- 目录遍历
- 文件上传
- SSRF
- 命令注入
- 反序列化
- 暴力破解
- DDoS

**使用**:
```bash
cd wechat-sec-bot
node bot_core.js
```

### 4.2 cmd_list.txt

**功能**: 命令列表文档

---

## 五、离线知识库

### 5.1 owasp-top10

**内容**: OWASP Top 10 安全风险详解

**包含**:
- A01:2021 - 失效的访问控制
- A02:2021 - 加密机制失效
- A03:2021 - 注入
- A04:2021 - 不安全设计
- A05:2021 - 安全配置错误
- A06:2021 - 敏感数据暴露
- A07:2021 - 身份认证失效
- A08:2021 - 软件完整性失效
- A09:2021 - 安全日志失效
- A10:2021 - SSRF

### 5.2 dvwa-pikachu-notes

**内容**: DVWA 和 Pikachu 漏洞学习笔记

**包含**:
- SQL注入
- XSS
- CSRF
- 命令执行
- 文件上传
- 文件包含
- 暴力破解

### 5.3 linux-command

**内容**: Linux 常用命令速查

**分类**:
- 文件操作
- 系统信息
- 网络命令
- 用户管理
- 搜索命令
- 压缩解压
- 文本处理
- 安全相关

### 5.4 interview-qa

**内容**: 网安面试题库

**题型**:
- 选择题 (Web安全、网络基础、密码学)
- 简答题 (Web安全、网络基础、密码学)
- 综合题
- 安全意识

---

## 六、配置文件

### 6.1 config.json

**内容**: 全局配置

**配置项**:
- `mode`: 运行模式 (auto/lite/full)
- `threads`: 线程限制
- `timeout`: 超时设置
- `output`: 输出配置
- `database`: 数据库配置
- `wechat`: 微信机器人配置
- `memory`: 内存配置

### 6.2 thread-limit.conf

**内容**: 扫描线程限制

**格式**:
```
PORT_SCAN_THREADS=10
VULN_SCAN_THREADS=5
ASSET_SCAN_THREADS=15
```

### 6.3 bot-config-demo.json

**内容**: 机器人配置模板

**配置项**:
- `enabled`: 是否启用
- `auto_reply`: 是否自动回复
- `alert_keywords`: 告警关键词

---

## 七、工具箱入口

### 7.1 secbox 命令

**功能**: 工具箱主入口

**子命令**:
- `scan`: 启动渗透扫描
- `robot`: 启动微信机器人
- `calc`: 启动网安计算器
- `quiz`: 启动学习题库
- `tools`: 查看已安装工具
- `mode`: 切换模式
- `status`: 查看系统状态
- `help`: 显示帮助

**使用**:
```bash
secbox scan
secbox robot
secbox calc
secbox quiz
```

---

## 八、模式说明

### 8.1 完整模式 (full)

**适用**: 4GB以上内存设备

**特点**:
- 安装加密库 (cryptography, pycryptodome)
- 支持更多漏洞检测
- 更高线程数

### 8.2 精简模式 (lite)

**适用**: 2GB/3GB内存设备

**特点**:
- 跳过加密库
- 保留全部扫描功能
- 更低线程数
- 内存优化

### 8.3 切换方式

```bash
bash scripts/switch_mode.py lite
bash scripts/switch_mode.py full
bash scripts/switch_mode.py auto
```