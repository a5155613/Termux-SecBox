# Termux-SecBox 官方排错手册

## 一、安装问题

### 1.1 镜像更新失败

**问题**: `apt update` 失败，连接超时

**解决方案**:
```bash
bash scripts/mirror_fix.sh
```

**手动修复**:
```bash
echo "deb https://mirrors.tuna.tsinghua.edu.cn/termux stable main" > $PREFIX/etc/apt/sources.list
apt update
```

---

### 1.2 Python 安装失败

**问题**: `package not found`

**解决方案**:
```bash
apt update && apt upgrade -y
apt install python3 python3-dev python3-pip
```

---

### 1.3 NodeJS 安装失败

**问题**: npm 命令无法使用

**解决方案**:
```bash
apt remove nodejs npm -y
apt install nodejs npm -y
npm install -g npm@latest
```

---

### 1.4 PNPM 安装失败

**问题**: 脚本执行失败

**解决方案**:
```bash
npm install -g pnpm
```

---

### 1.5 Git 克隆慢

**问题**: GitHub 仓库克隆速度极慢

**解决方案**:
```bash
bash scripts/proxy_fix.sh
```

---

## 二、编译问题

### 2.1 node-gyp 编译失败

**问题**: `node-gyp configure` 错误

**解决方案**:
```bash
apt install clang make cmake python3 -y
npm install --unsafe-perm
```

---

### 2.2 cryptography 安装失败

**问题**: 编译失败，ARM 架构不兼容

**解决方案**:
```bash
# 精简模式下跳过此库
bash scripts/switch_mode.py lite

# 或使用预编译版本
pip install cryptography --no-build-isolation
```

---

### 2.3 MySQL 无法启动

**问题**: MySQL 服务启动失败

**解决方案**:
```bash
mysql_install_db --user=root --datadir=$HOME/SecBox/data/db
mysqld_safe --datadir=$HOME/SecBox/data/db &
```

---

## 三、内存问题

### 3.1 扫描工具闪退

**问题**: 内存不足被系统杀死

**解决方案**:
```bash
bash scripts/memory_opt.sh
python scanner/main.py -t 192.168.1.1 -s port -T 5
```

---

### 3.2 后台进程被杀

**问题**: Termux 后台运行时进程被回收

**解决方案**:
```bash
termux-wake-lock
nohup python scanner/main.py -t 192.168.1.1 -s port > scan.log 2>&1 &
```

---

## 四、权限问题

### 4.1 无法绑定端口 80/443

**问题**: 普通用户无法绑定低端口

**解决方案**:
```bash
tsu
python scanner/main.py -t 192.168.1.1 -s port
```

---

### 4.2 文件权限不足

**问题**: 无法写入文件

**解决方案**:
```bash
chmod +x install.sh
chown -R $USER:$USER $HOME/SecBox
```

---

## 五、网络问题

### 5.1 无法访问目标

**问题**: 扫描时无法连接

**解决方案**:
```bash
ping 192.168.1.1
ifconfig
route -n
```

---

### 5.2 DNS 解析失败

**问题**: 无法解析域名

**解决方案**:
```bash
echo "nameserver 8.8.8.8" > $PREFIX/etc/resolv.conf
nslookup github.com
```

---

## 六、微信机器人问题

### 6.1 二维码无法显示

**问题**: 二维码无法生成

**解决方案**:
```bash
npm install -g qrcode-terminal
node wechat-sec-bot/bot_core.js
```

---

### 6.2 登录失败

**问题**: 扫描二维码后登录失败

**解决方案**:
```bash
rm -rf ~/.wechaty
node wechat-sec-bot/bot_core.js
```

---

## 七、模式切换问题

### 7.1 模式切换不生效

**问题**: 切换模式后配置未更新

**解决方案**:
```bash
source ~/.bashrc
cat $HOME/SecBox/config/mode.conf
```

---

## 八、常用排错命令

```bash
# 查看日志
cat $HOME/SecBox/install.log

# 检查内存
free -m
htop

# 检查进程
ps aux | grep python

# 检查端口
netstat -tlnp

# 检查磁盘
df -h

# 系统信息
uname -a
termux-info
```

---

## 九、联系支持

提供以下信息：
1. 设备型号和 Android 版本
2. Termux 版本 (`termux-info`)
3. 完整错误日志
4. 内存大小 (`free -m`)
5. 网络环境