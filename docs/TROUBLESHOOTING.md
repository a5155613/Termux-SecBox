# Termux-SecBox 报错解决方案文档

> 汇总实操中遇到的所有问题及解决方案，打造核心竞争力排障手册

---

## 一、安装问题

### 1.1 pnpm 安装失败

**问题描述**:
```
curl -fsSL https://get.pnpm.io/install.sh | sh
# 报错: curl: (7) Failed to connect to get.pnpm.io port 443: Connection timed out
```

**原因分析**:
- 网络连接问题
- 国内镜像源访问受限
- Termux 环境权限不足

**解决方案**:

**方法一: 使用 npm 安装**
```bash
npm install -g pnpm@8.15.0
```

**方法二: 手动下载二进制**
```bash
# 下载 ARM64 版本
curl -fsSL https://github.com/pnpm/pnpm/releases/download/v8.15.0/pnpm-linux-arm64 -o ~/pnpm

# 添加执行权限
chmod +x ~/pnpm

# 移动到 PATH
mv ~/pnpm $PREFIX/bin/pnpm
```

**方法三: 使用国内镜像**
```bash
export PNPM_REGISTRY=https://registry.npmmirror.com
curl -fsSL https://get.pnpm.io/install.sh | PNPM_REGISTRY=https://registry.npmmirror.com sh
```

**方法四: 离线安装**
```bash
# 在有网络的电脑上下载
# https://github.com/pnpm/pnpm/releases/download/v8.15.0/pnpm-linux-arm64

# 通过 adb 传输到手机
adb push pnpm-linux-arm64 /data/data/com.termux/files/home/

# 在 Termux 中
chmod +x ~/pnpm-linux-arm64
mv ~/pnpm-linux-arm64 $PREFIX/bin/pnpm
```

**验证**:
```bash
pnpm --version
# 输出: 8.15.0
```

---

### 1.2 Git 代理连接超时

**问题描述**:
```
git clone https://github.com/xxx/xxx.git
# 报错: fatal: unable to access 'https://github.com/xxx/xxx.git/': 
#        Failed to connect to github.com port 443: Connection timed out
```

**原因分析**:
- GitHub 访问受限
- 代理配置错误或失效
- DNS 解析问题

**解决方案**:

**方法一: 配置 ghproxy 镜像**
```bash
git config --global url."https://ghproxy.com/https://github.com/".insteadOf "https://github.com/"
git config --global url."https://ghproxy.com/https://raw.githubusercontent.com/".insteadOf "https://raw.githubusercontent.com/"
```

**方法二: 使用 SSH 协议**
```bash
# 生成 SSH 密钥
ssh-keygen -t ed25519 -C "your_email@example.com"

# 查看公钥
cat ~/.ssh/id_ed25519.pub

# 添加到 GitHub: https://github.com/settings/keys

# 配置使用 SSH
git config --global url."git@github.com:".insteadOf "https://github.com/"
```

**方法三: 配置代理**
```bash
# SOCKS5 代理
git config --global http.proxy socks5://127.0.0.1:1080
git config --global https.proxy socks5://127.0.0.1:1080

# HTTP 代理
git config --global http.proxy http://127.0.0.1:8080
git config --global https.proxy http://127.0.0.1:8080

# 取消代理
git config --global --unset http.proxy
git config --global --unset https.proxy
```

**方法四: 修改 hosts**
```bash
echo "140.82.113.4 github.com" >> $PREFIX/etc/hosts
echo "185.199.108.153 assets-cdn.github.com" >> $PREFIX/etc/hosts
```

**验证**:
```bash
git clone https://github.com/yourusername/Termux-SecBox.git
# 成功克隆
```

---

### 1.3 matrix-sdk-crypto Android ARM 不支持

**问题描述**:
```bash
pnpm install matrix-sdk-crypto-node
# 报错: Unsupported platform: android-arm64
#        or Error: Cannot find module './native/index.node'
```

**原因分析**:
- matrix-sdk-crypto 依赖 Rust 原生编译
- Android ARM64 架构缺少预编译二进制
- node-gyp 编译环境不完整

**解决方案**:

**方法一: 使用精简模式跳过**
```bash
# 切换到精简模式，自动跳过不兼容模块
python scripts/switch_mode.py lite
```

**方法二: 使用纯 JavaScript 替代方案**
```bash
# 卸载 matrix-sdk-crypto-node
pnpm remove matrix-sdk-crypto-node

# 安装纯 JS 版本或替代库
pnpm add @matrix-org/matrix-js-sdk
```

**方法三: 手动编译（高级）**
```bash
# 安装 Rust 工具链
pkg install rustc cargo -y

# 设置环境变量
export ANDROID_NDK_HOME=$PREFIX/lib/android-ndk
export PATH=$PATH:$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin

# 设置目标架构
export CARGO_TARGET_ARMV7_LINUX_ANDROIDEABI_LINKER=armv7a-linux-androideabi28-clang

# 重新安装
pnpm install matrix-sdk-crypto-node --unsafe-perm
```

**方法四: 使用预编译版本**
```bash
# 下载预编译的 native 模块
# 从 https://github.com/matrix-org/matrix-sdk-crypto-node/releases

# 解压到 node_modules
tar -xzvf matrix-sdk-crypto-node-android-arm64.tar.gz -C node_modules/
```

**验证**:
```bash
node -e "require('@matrix-org/matrix-js-sdk'); console.log('OK')"
# 输出: OK
```

---

## 二、运行问题

### 2.1 Termux 内存不足程序闪退

**问题描述**:
```bash
python scanner/main.py -t 192.168.1.0/24 -s host
# 运行一段时间后程序自动退出，无错误提示
```

**原因分析**:
- Android 低内存设备（2GB/3GB）
- 扫描并发线程过多
- Python 内存泄漏
- 系统内存回收机制

**解决方案**:

**方法一: 切换到精简模式**
```bash
python scripts/switch_mode.py lite
```

**方法二: 限制线程数**
```bash
# 默认线程数改为 3（原默认 5）
python scanner/main.py -t 192.168.1.0/24 -s host --threads 3

# 修改配置文件
echo "threads=3" > config/thread-limit.conf
```

**方法三: 设置内存限制**
```bash
# 限制进程最大内存为 512MB
ulimit -v 524288

# 设置 Python 内存限制
python -c "import resource; resource.setrlimit(resource.RLIMIT_AS, (524288000, 524288000))"

# 使用内存优化脚本
bash scripts/memory_opt.sh
```

**方法四: 分批扫描**
```bash
# 将大任务拆分为小任务
python scanner/main.py -t 192.168.1.1-127 -s host --threads 3
python scanner/main.py -t 192.168.1.128-254 -s host --threads 3
```

**方法五: 使用低内存模式运行**
```bash
# 使用 nice 降低进程优先级
nice -n 19 python scanner/main.py -t 192.168.1.0/24 -s host

# 使用 ionice 限制 I/O 优先级
ionice -c 3 python scanner/main.py -t 192.168.1.0/24 -s host
```

**验证**:
```bash
free -m
# 查看内存使用情况，确保不会耗尽
```

---

### 2.2 端口扫描被手机系统限制

**问题描述**:
```bash
python scanner/main.py -t 192.168.1.1 -s port -p 1-65535
# 扫描结果显示所有端口都关闭，或扫描速度极慢
```

**原因分析**:
- Android 网络安全限制
- Termux 用户权限不足
- SELinux 策略限制
- 手机厂商定制限制

**解决方案**:

**方法一: 使用 root 权限**
```bash
# 安装 tsu
pkg install tsu -y

# 使用 root 运行
tsu
python scanner/main.py -t 192.168.1.1 -s port -p 1-65535
```

**方法二: 修改 SELinux 策略**
```bash
# 查看 SELinux 状态
getenforce

# 设置为宽容模式（需 root）
setenforce 0

# 永久修改
sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
```

**方法三: 使用 TCP 连接扫描替代 SYN 扫描**
```bash
# 修改扫描方式为全连接扫描
python scanner/main.py -t 192.168.1.1 -s port -p 1-1000 --scan-type tcp
```

**方法四: 减少扫描端口范围**
```bash
# 只扫描常用端口
python scanner/main.py -t 192.168.1.1 -s port -p 21,22,23,25,80,443,3306,3389

# 或使用自定义端口列表
python scanner/main.py -t 192.168.1.1 -s port -p 1-1000
```

**方法五: 使用外部工具**
```bash
# 使用 nmap（需 root）
tsu
nmap -sT -p 1-1000 192.168.1.1

# 使用 masscan（更快但更占资源）
masscan 192.168.1.1 -p 1-1000 --rate 100
```

**验证**:
```bash
python scanner/main.py -t 127.0.0.1 -s port -p 8080
# 扫描本地端口，验证扫描功能正常
```

---

## 三、编译问题

### 3.1 node-gyp 编译失败

**问题描述**:
```bash
npm install sqlite3
# 报错: gyp: configure error
#        Error: Undefined variable android_ndk_path
```

**原因分析**:
- Android NDK 路径未配置
- 缺少 clang/make 编译工具
- Python 版本不兼容

**解决方案**:
```bash
# 安装构建工具
pkg install clang make cmake python3 -y

# 设置环境变量
export ANDROID_NDK_HOME=$PREFIX/lib/android-ndk
export PATH=$PATH:$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin

# 设置 npm 配置
npm config set unsafe-perm true
npm config set python python3

# 重新安装
npm install sqlite3 --build-from-source
```

---

### 3.2 Python cryptography 安装失败

**问题描述**:
```bash
pip install cryptography
# 报错: error: command 'clang' failed with exit code 1
```

**原因分析**:
- 缺少 libssl-dev 和 libffi-dev
- 编译环境不完整

**解决方案**:
```bash
# 安装依赖
pkg install libssl-dev libffi-dev -y

# 使用预编译版本
pip install cryptography --no-build-isolation

# 或使用精简模式跳过
python scripts/switch_mode.py lite
```

---

## 四、网络问题

### 4.1 DNS 解析失败

**问题描述**:
```bash
ping github.com
# 报错: ping: unknown host github.com
```

**解决方案**:
```bash
# 修改 DNS
echo "nameserver 8.8.8.8" > $PREFIX/etc/resolv.conf
echo "nameserver 1.1.1.1" >> $PREFIX/etc/resolv.conf

# 测试解析
nslookup github.com
```

---

### 4.2 镜像源更新失败

**问题描述**:
```bash
pkg update
# 报错: Failed to fetch ... Connection timed out
```

**解决方案**:
```bash
# 使用清华镜像
echo "deb https://mirrors.tuna.tsinghua.edu.cn/termux stable main" > $PREFIX/etc/apt/sources.list

# 使用中科大镜像
echo "deb https://mirrors.ustc.edu.cn/termux stable main" > $PREFIX/etc/apt/sources.list

# 使用阿里镜像
echo "deb https://mirrors.aliyun.com/termux stable main" > $PREFIX/etc/apt/sources.list

# 更新
pkg update && pkg upgrade -y
```

---

## 五、权限问题

### 5.1 无法绑定端口 80/443

**问题描述**:
```bash
python -m http.server 80
# 报错: OSError: [Errno 13] Permission denied
```

**解决方案**:
```bash
# 使用 root 权限
tsu
python -m http.server 80

# 或使用端口转发（需 root）
iptables -t nat -A PREROUTING -p tcp --dport 80 -j REDIRECT --to-port 8080
```

---

### 5.2 文件权限不足

**问题描述**:
```bash
bash install.sh
# 报错: Permission denied
```

**解决方案**:
```bash
chmod +x install.sh
chmod +x secbox
chmod -R +x scripts/
```

---

## 六、微信机器人问题

### 6.1 二维码无法显示

**解决方案**:
```bash
# 安装 qrcode-terminal
npm install -g qrcode-terminal

# 使用备用方式
node bot_core.js | head -20
```

---

### 6.2 登录失败

**解决方案**:
```bash
# 清理缓存
rm -rf ~/.wechaty

# 重新登录
node bot_core.js
```

---

## 七、常用排错命令

```bash
# 查看日志
cat $HOME/SecBox/install.log

# 检查内存使用
free -m
htop

# 检查进程
ps aux | grep python

# 检查端口占用
ss -tlnp

# 检查磁盘空间
df -h

# 查看系统信息
uname -a
termux-info

# 查看环境变量
printenv

# 测试网络连接
ping -c 4 8.8.8.8
curl -I https://www.google.com

# 检查 Python 版本
python3 --version

# 检查 Node.js 版本
node --version

# 检查 npm/pnpm 版本
npm --version
pnpm --version
```

---

## 八、问题反馈模板

如遇到无法解决的问题，请提供以下信息:

```markdown
## 问题描述
[详细描述问题现象]

## 复现步骤
1. [步骤1]
2. [步骤2]
3. [步骤3]

## 错误日志
```
[粘贴完整错误日志]
```

## 环境信息
- 设备型号: [如: Redmi Note 8]
- Android 版本: [如: Android 10]
- Termux 版本: [运行 termux-info 获取]
- 内存大小: [运行 free -m 获取]
- CPU 架构: [运行 uname -m 获取]
- 网络环境: [WiFi/移动网络]
- 安装模式: [完整模式/精简模式]

## 已尝试的解决方案
- [方案1]
- [方案2]
```

---

## 九、快速修复脚本

```bash
#!/data/data/com.termux/files/usr/bin/bash
# 一键修复脚本

echo "[+] 修复 pnpm..."
npm install -g pnpm@8.15.0 2>/dev/null || true

echo "[+] 修复 Git 代理..."
git config --global url."https://ghproxy.com/https://github.com/".insteadOf "https://github.com/"

echo "[+] 修复 DNS..."
echo "nameserver 8.8.8.8" > $PREFIX/etc/resolv.conf

echo "[+] 修复镜像源..."
echo "deb https://mirrors.tuna.tsinghua.edu.cn/termux stable main" > $PREFIX/etc/apt/sources.list

echo "[+] 修复内存优化..."
python scripts/switch_mode.py lite

echo "[+] 修复完成!"
```

---

## 十、常见错误码速查

| 错误码 | 含义 | 解决方案 |
|--------|------|----------|
| ECONNREFUSED | 连接被拒绝 | 检查目标端口是否开放 |
| ECONNRESET | 连接被重置 | 检查网络连接和防火墙 |
| ETIMEDOUT | 连接超时 | 检查网络和目标可达性 |
| ENOMEM | 内存不足 | 切换精简模式或减少线程 |
| EPERM | 权限不足 | 使用 root 权限或修改权限 |
| ENOENT | 文件不存在 | 检查文件路径是否正确 |
| EACCES | 访问被拒绝 | 修改文件权限或使用 root |
| EBUSY | 资源忙 | 等待或终止占用进程 |
| EADDRINUSE | 端口已占用 | 释放端口或更换端口 |
| ENOSPC | 磁盘空间不足 | 清理空间或更换存储 |

---

**最后更新**: 2026年7月
**版本**: v2.0