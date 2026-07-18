#!/usr/bin/env python3
import os
import datetime

class ReportGenerator:
    def __init__(self, output_dir='reports'):
        self.output_dir = output_dir
        os.makedirs(output_dir, exist_ok=True)
    
    def generate_report(self, target, vulnerabilities):
        timestamp = datetime.datetime.now().strftime('%Y%m%d_%H%M%S')
        filename = f'{target.replace("://", "_").replace("/", "_").replace(".", "_")}_{timestamp}.md'
        filepath = os.path.join(self.output_dir, filename)
        
        report = self.build_report(target, vulnerabilities)
        
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(report)
        
        return filepath
    
    def build_report(self, target, vulnerabilities):
        high_count = sum(1 for v in vulnerabilities if v['severity'] == '高危')
        medium_count = sum(1 for v in vulnerabilities if v['severity'] == '中危')
        low_count = sum(1 for v in vulnerabilities if v['severity'] == '低危')
        
        report = f"""# 渗透测试报告

## 基本信息

| 项目 | 内容 |
|------|------|
| 目标 | {target} |
| 扫描时间 | {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')} |
| 扫描工具 | Termux-SecBox |

## 漏洞统计

| 级别 | 数量 |
|------|------|
| 高危 | {high_count} |
| 中危 | {medium_count} |
| 低危 | {low_count} |

"""
        
        if vulnerabilities:
            report += "## 漏洞详情\n\n"
            
            for i, vuln in enumerate(vulnerabilities, 1):
                report += f"### {i}. {vuln['type']}\n\n"
                report += f"**风险等级**: {vuln['severity']}\n\n"
                report += f"**漏洞地址**: {vuln.get('url', target)}\n\n"
                
                if 'payload' in vuln:
                    report += f"**测试Payload**:\n\n```\n{vuln['payload']}\n```\n\n"
                
                if 'method' in vuln:
                    report += f"**请求方式**: {vuln['method']}\n\n"
                
                report += f"**漏洞描述**: {self.get_description(vuln['type'])}\n\n"
                report += f"**修复建议**: {self.get_fix(vuln['type'])}\n\n"
                report += "---\n\n"
        
        report += """## 附录

### 报告说明

本报告由 Termux-SecBox 自动生成，仅供安全研究与学习使用。

### 合规声明

使用本工具进行安全测试时，请确保已获得目标系统的合法授权。未经授权的测试可能违反法律法规。

---

*报告生成时间: {}*
""".format(datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S'))
        
        return report
    
    def get_description(self, vuln_type):
        descriptions = {
            'SQL注入(GET)': '攻击者通过在GET请求参数中注入SQL语句，可绕过认证、获取敏感数据或执行任意SQL命令。',
            'SQL注入(POST)': '攻击者通过在POST请求参数中注入SQL语句，可绕过认证、获取敏感数据或执行任意SQL命令。',
            'XSS反射型(GET)': '攻击者通过构造恶意URL，将恶意脚本注入到网页中，当用户点击链接时执行恶意代码。',
            'XSS反射型(POST)': '攻击者通过在POST请求中注入恶意脚本，当页面渲染时执行恶意代码。',
            '文件上传漏洞': '攻击者通过绕过文件上传限制，上传恶意脚本文件到服务器，从而获得服务器控制权。'
        }
        return descriptions.get(vuln_type, '该漏洞可能导致系统安全受到威胁。')
    
    def get_fix(self, vuln_type):
        fixes = {
            'SQL注入(GET)': '1. 使用参数化查询(Prepared Statement)；2. 对用户输入进行严格过滤和验证；3. 使用ORM框架；4. 最小化数据库用户权限。',
            'SQL注入(POST)': '1. 使用参数化查询(Prepared Statement)；2. 对用户输入进行严格过滤和验证；3. 使用ORM框架；4. 最小化数据库用户权限。',
            'XSS反射型(GET)': '1. 对用户输入进行HTML实体编码；2. 设置合适的Content-Security-Policy；3. 使用安全的输出函数；4. 验证和过滤用户输入。',
            'XSS反射型(POST)': '1. 对用户输入进行HTML实体编码；2. 设置合适的Content-Security-Policy；3. 使用安全的输出函数；4. 验证和过滤用户输入。',
            '文件上传漏洞': '1. 严格验证文件类型(白名单)；2. 验证文件内容(Magic Number)；3. 修改上传文件的文件名；4. 将上传目录设置为不可执行；5. 使用Web应用防火墙。'
        }
        return fixes.get(vuln_type, '请及时更新相关组件并进行安全加固。')

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='漏洞报告生成工具')
    parser.add_argument('-t', '--target', required=True, help='目标')
    parser.add_argument('-o', '--output', default='reports', help='输出目录')
    
    args = parser.parse_args()
    
    generator = ReportGenerator(output_dir=args.output)
    vulnerabilities = [
        {
            'type': 'SQL注入(GET)',
            'url': f'{args.target}?id=1',
            'payload': "' OR 1=1--",
            'severity': '高危',
            'method': 'GET'
        }
    ]
    
    report_path = generator.generate_report(args.target, vulnerabilities)
    print(f'报告已生成: {report_path}')

if __name__ == '__main__':
    main()