const http = require('http');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

const SECBOX_DIR = process.env.SECBOX_DIR || '/data/data/com.termux/files/home/SecBox';
const SCANNER_DIR = path.join(SECBOX_DIR, 'scanner');
const KNOWLEDGE_DIR = path.join(SECBOX_DIR, 'offline-knowledge');

let botStatus = 'running';
let scanResults = [];
let scheduledAlerts = [];

function loadKnowledge(basePath) {
    const knowledge = {};
    
    function walk(dir) {
        try {
            const entries = fs.readdirSync(dir);
            entries.forEach(entry => {
                const fullPath = path.join(dir, entry);
                const stat = fs.statSync(fullPath);
                if (stat.isDirectory()) {
                    walk(fullPath);
                } else if (entry.endsWith('.md')) {
                    const content = fs.readFileSync(fullPath, 'utf-8');
                    const key = path.basename(entry, '.md').toLowerCase();
                    knowledge[key] = content;
                }
            });
        } catch (e) {
            console.error('[-] 读取目录失败:', dir, e);
        }
    }
    
    walk(basePath);
    return knowledge;
}

function searchKnowledge(query) {
    const knowledge = loadKnowledge(KNOWLEDGE_DIR);
    const queryLower = query.toLowerCase();
    
    for (const [key, content] of Object.entries(knowledge)) {
        if (key.includes(queryLower) || content.toLowerCase().includes(queryLower)) {
            return content.substring(0, 2000);
        }
    }
    
    return '未找到相关知识，尝试其他关键词';
}

function parseCommand(text) {
    const parts = text.trim().split(/\s+/);
    const cmd = parts[0].toLowerCase();
    const args = parts.slice(1);
    return { cmd, args };
}

function executeScan(url) {
    return new Promise((resolve) => {
        const scanCmd = `cd ${SCANNER_DIR} && python3 main.py -s vuln -u "${url}" -o reports`;
        console.log(`[*] 执行扫描: ${scanCmd}`);
        
        exec(scanCmd, { timeout: 300000 }, (error, stdout, stderr) => {
            if (error) {
                const result = { success: false, message: `扫描失败: ${error.message}`, url, timestamp: new Date().toISOString() };
                scanResults.push(result);
                resolve(result);
            } else {
                const reportFiles = [];
                try {
                    const entries = fs.readdirSync(path.join(SCANNER_DIR, 'reports'));
                    entries.forEach(entry => {
                        const fullPath = path.join(SCANNER_DIR, 'reports', entry);
                        const stat = fs.statSync(fullPath);
                        if (stat.isFile() && entry.endsWith('.md')) {
                            reportFiles.push(entry);
                        }
                    });
                    reportFiles.sort().reverse();
                } catch (e) {
                    console.error('[-] 读取报告目录失败:', e);
                }
                
                let reportContent = '';
                let reportPath = '';
                if (reportFiles.length > 0) {
                    reportPath = path.join(SCANNER_DIR, 'reports', reportFiles[0]);
                    try {
                        reportContent = fs.readFileSync(reportPath, 'utf-8');
                    } catch (e) {
                        console.error('[-] 读取报告失败:', e);
                    }
                }
                
                const result = {
                    success: true,
                    message: stdout.trim(),
                    url,
                    report: reportContent.substring(0, 3000),
                    reportPath,
                    timestamp: new Date().toISOString()
                };
                scanResults.push(result);
                
                if (result.success && result.report) {
                    const alert = {
                        type: 'scan_completed',
                        url,
                        message: `扫描完成: ${url}`,
                        report: result.report.substring(0, 500),
                        timestamp: new Date().toISOString()
                    };
                    scheduledAlerts.push(alert);
                    console.log('[*] 扫描报告已推送:', alert);
                    
                    const alertFile = path.join(BOT_DIR, 'latest_alert.json');
                    fs.writeFileSync(alertFile, JSON.stringify(alert, null, 2));
                }
                
                resolve(result);
            }
        });
    });
}

function getAssetList() {
    try {
        const reportsDir = path.join(SCANNER_DIR, 'reports');
        const files = fs.readdirSync(reportsDir, { withFileTypes: true })
            .filter(dirent => dirent.isFile() && dirent.name.endsWith('.md'))
            .map(dirent => {
                const stat = fs.statSync(path.join(reportsDir, dirent.name));
                return {
                    name: dirent.name,
                    time: stat.mtime.toLocaleString()
                };
            })
            .sort((a, b) => b.time.localeCompare(a.time));
        
        return files.slice(0, 20);
    } catch (e) {
        return [];
    }
}

function startAlertScheduler() {
    setInterval(() => {
        const now = new Date();
        scheduledAlerts.forEach(alert => {
            if (!alert.sent && now >= new Date(alert.time)) {
                console.log(`[*] 定时预警: ${alert.message}`);
                alert.sent = true;
            }
        });
    }, 60000);
}

const server = http.createServer((req, res) => {
    res.setHeader('Content-Type', 'application/json; charset=utf-8');
    res.setHeader('Access-Control-Allow-Origin', '*');
    
    const { method, url } = req;
    
    if (method === 'GET') {
        if (url === '/status') {
            res.end(JSON.stringify({ status: botStatus, timestamp: new Date().toISOString() }));
        } else if (url === '/assets') {
            const assets = getAssetList();
            res.end(JSON.stringify({ assets }));
        } else if (url.startsWith('/knowledge')) {
            const query = new URL(req.url, `http://${req.headers.host}`).searchParams.get('q');
            const content = searchKnowledge(query || '');
            res.end(JSON.stringify({ content }));
        } else if (url === '/scan-results') {
            res.end(JSON.stringify({ results: scanResults.slice(-10) }));
        } else if (url === '/latest-report') {
            const latestAlert = scheduledAlerts[scheduledAlerts.length - 1];
            if (latestAlert) {
                res.end(JSON.stringify(latestAlert));
            } else {
                res.end(JSON.stringify({ error: '暂无扫描报告' }));
            }
        } else if (url === '/alerts') {
            res.end(JSON.stringify({ alerts: scheduledAlerts.slice(-20) }));
        } else {
            res.statusCode = 404;
            res.end(JSON.stringify({ error: 'Not found' }));
        }
    } else if (method === 'POST') {
        let body = '';
        req.on('data', chunk => body += chunk);
        req.on('end', async () => {
            try {
                const data = JSON.parse(body);
                
                if (url === '/command') {
                    const { text } = data;
                    const { cmd, args } = parseCommand(text);
                    
                    let response = '';
                    
                    switch (cmd) {
                        case 'scan':
                            const urlMatch = text.match(/url=(\S+)/);
                            if (urlMatch) {
                                const targetUrl = urlMatch[1];
                                response = `� 开始扫描: ${targetUrl}\n请稍候，扫描完成后会推送报告...`;
                                executeScan(targetUrl).then(result => {
                                    console.log('[*] 扫描完成:', result);
                                    if (result.success && result.report) {
                                        console.log('[*] 漏洞报告:', result.report);
                                    }
                                });
                            } else {
                                response = '❌ 参数错误，正确格式: scan url=http://example.com';
                            }
                            break;
                            
                        case 'asset':
                            if (args[0] === 'list') {
                                const assets = getAssetList();
                                if (assets.length === 0) {
                                    response = '� 暂无扫描记录';
                                } else {
                                    response = '� 已扫描资产列表:\n\n';
                                    assets.forEach((asset, i) => {
                                        response += `${i + 1}. ${asset.name}\n   时间: ${asset.time}\n\n`;
                                    });
                                }
                            } else {
                                response = '❌ 未知命令，使用 asset list 查看资产';
                            }
                            break;
                            
                        case 'owasp':
                            if (args.length > 0) {
                                const query = args.join(' ');
                                const content = searchKnowledge(query);
                                response = `� ${query}\n\n${content}`;
                            } else {
                                response = '❌ 参数错误，正确格式: owasp sql注入';
                            }
                            break;
                            
                        case 'help':
                        case '菜单':
                            response = `📋 微信安全机器人命令菜单:\n\n` +
                                `🔍 扫描命令:\n` +
                                `  scan url=xxx - 启动目标站点漏洞扫描\n` +
                                `  asset list - 查看已扫描资产\n\n` +
                                `📚 知识查询:\n` +
                                `  owasp [关键词] - 查询OWASP漏洞原理与防御方案\n` +
                                `  owasp sql注入\n` +
                                `  owasp xss\n\n` +
                                `💡 其他:\n` +
                                `  help/菜单 - 显示帮助信息\n` +
                                `  ping - 测试机器人状态\n\n` +
                                `⚠️ 注意: 由于安卓ARM架构限制，本机器人使用HTTP API模式，需配合HTTP客户端使用`;
                            break;
                            
                        case 'ping':
                            response = '✅ 机器人在线';
                            break;
                            
                        default:
                            response = `❌ 未知命令: ${cmd}\n使用 help 查看可用命令`;
                    }
                    
                    res.end(JSON.stringify({ response }));
                } else {
                    res.statusCode = 404;
                    res.end(JSON.stringify({ error: 'Not found' }));
                }
            } catch (e) {
                res.statusCode = 500;
                res.end(JSON.stringify({ error: e.message }));
            }
        });
    } else {
        res.statusCode = 405;
        res.end(JSON.stringify({ error: 'Method not allowed' }));
    }
});

const PORT = process.env.BOT_PORT || 8787;

server.listen(PORT, () => {
    console.log(`=========================================`);
    console.log(`  Termux-SecBox 微信安全机器人`);
    console.log(`  [HTTP API模式 - 适配安卓ARM]`);
    console.log(`=========================================`);
    console.log(`[*] 监听端口: http://localhost:${PORT}`);
    console.log(`[*] 启动时间: ${new Date().toLocaleString()}`);
    console.log(`[*] 可用接口:`);
    console.log(`    GET  /status         - 检查机器人状态`);
    console.log(`    GET  /assets         - 获取资产列表`);
    console.log(`    GET  /knowledge?q=xxx - 查询知识库`);
    console.log(`    GET  /scan-results   - 获取扫描历史`);
    console.log(`    GET  /latest-report  - 获取最新报告`);
    console.log(`    GET  /alerts         - 获取预警列表`);
    console.log(`    POST /command        - 执行命令`);
    console.log(`[*] 支持命令:`);
    console.log(`    scan url=xxx         - 漏洞扫描`);
    console.log(`    asset list           - 资产列表`);
    console.log(`    owasp [关键词]       - 知识查询`);
    console.log(`    help                 - 帮助信息`);
    console.log(`[*] 保活机制:`);
    console.log(`    - 扫描完成自动推送报告`);
    console.log(`    - 支持定时预警功能`);
    console.log(`    - 配合memory_opt.sh延长后台运行时间`);
    console.log(`=========================================`);
    
    startAlertScheduler();
});