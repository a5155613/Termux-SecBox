const { WechatyBuilder } = require('wechaty');
const qrcode = require('qrcode-terminal');

const SECURITY_ALERTS = {
    'sql注入': '检测到SQL注入攻击特征，建议立即检查参数过滤逻辑',
    'xss': '检测到XSS攻击特征，建议进行HTML实体编码',
    'csrf': '检测到CSRF攻击特征，建议添加Token验证',
    '目录遍历': '检测到目录遍历攻击特征，建议过滤路径参数',
    '敏感信息泄露': '检测到敏感信息泄露风险',
    '弱密码': '检测到弱密码风险，建议使用强密码策略',
    '端口扫描': '检测到端口扫描行为',
    '暴力破解': '检测到暴力破解攻击',
    '0day': '检测到0day漏洞利用尝试',
    'ddos': '检测到DDoS攻击特征'
};

const SECURITY_TIPS = [
    '建议定期更新系统和应用补丁',
    '使用HTTPS加密传输数据',
    '配置WAF防火墙规则',
    '开启日志审计功能',
    '实施最小权限原则',
    '定期备份重要数据',
    '使用多因素认证',
    '禁用不必要的服务和端口'
];

const bot = WechatyBuilder.build();

bot.on('scan', (qrcodeUrl, status) => {
    console.log(`[*] 扫描二维码登录`);
    qrcode.generate(qrcodeUrl, { small: true });
});

bot.on('login', (user) => {
    console.log(`[+] 登录成功: ${user.name()}`);
});

bot.on('message', async (msg) => {
    try {
        const text = msg.text().toLowerCase();
        const from = msg.talker();
        
        if (text.startsWith('安全告警')) {
            const keyword = text.replace('安全告警', '').trim();
            const alert = SECURITY_ALERTS[keyword];
            if (alert) {
                await msg.say(`🚨 ${alert}`);
            } else {
                await msg.say('未找到相关告警信息');
            }
        }
        
        else if (text === '安全提醒' || text === '安全建议') {
            const tip = SECURITY_TIPS[Math.floor(Math.random() * SECURITY_TIPS.length)];
            await msg.say(`💡 ${tip}`);
        }
        
        else if (text === '帮助' || text === '菜单') {
            await msg.say(`📋 安全机器人命令菜单:
安全告警 [关键词] - 查询安全告警
安全提醒 - 获取安全建议
帮助 - 显示帮助信息
ping - 测试连通性`);
        }
        
        else if (text === 'ping') {
            await msg.say('✅ 机器人在线');
        }
        
        else if (text === '漏洞列表') {
            const list = Object.keys(SECURITY_ALERTS).join('\n');
            await msg.say(`📝 支持的漏洞类型:\n${list}`);
        }
    } catch (e) {
        console.error(`[-] 消息处理错误: ${e}`);
    }
});

bot.on('error', (error) => {
    console.error(`[-] 机器人错误: ${error}`);
});

console.log('[*] 启动微信安全机器人...');
bot.start().catch(console.error);