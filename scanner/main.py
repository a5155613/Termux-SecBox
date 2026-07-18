#!/usr/bin/env python3
import argparse
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from asset_scan.host_scanner import HostScanner
from asset_scan.port_scanner import PortScanner
from asset_scan.subdomain_scanner import SubdomainScanner
from asset_scan.directory_scanner import DirectoryScanner
from vul_scan.sql_injection import SQLInjectionScanner
from vul_scan.xss_scanner import XSSScanner
from vul_scan.file_upload import FileUploadScanner
from report_build.report_generator import ReportGenerator

def main():
    parser = argparse.ArgumentParser(description='Termux-SecBox 轻量化渗透扫描引擎')
    parser.add_argument('-t', '--target', help='目标IP地址或域名')
    parser.add_argument('-n', '--network', help='网络地址 (如 192.168.1.0/24)')
    parser.add_argument('-d', '--domain', help='目标域名')
    parser.add_argument('-p', '--ports', default='1-1000', help='端口范围')
    parser.add_argument('-s', '--scan', choices=['port', 'host', 'subdomain', 'dir', 'vuln', 'all'], required=True, help='扫描类型')
    parser.add_argument('-o', '--output', help='输出报告目录')
    parser.add_argument('-T', '--threads', type=int, default=3, help='线程数 (默认3，适配低内存设备)')
    parser.add_argument('-u', '--url', help='目标URL')
    
    args = parser.parse_args()
    
    all_vulns = []
    
    if args.scan == 'port' or args.scan == 'all':
        if not args.target:
            print('[-] 请指定目标 -t')
            sys.exit(1)
        scanner = PortScanner(threads=args.threads)
        results = scanner.scan(args.target, args.ports)
        print(f'\n[+] 端口扫描结果: {args.target}')
        for result in results:
            print(f'  {result["port"]}/tcp - {result["service"]}')
    
    if args.scan == 'host' or args.scan == 'all':
        if not args.network:
            print('[-] 请指定网络 -n')
            sys.exit(1)
        scanner = HostScanner(threads=args.threads)
        results = scanner.scan(args.network)
        print(f'\n[+] 存活主机扫描结果: {args.network}')
        print(f'存活主机数: {len(results)}')
        for result in results:
            print(f'  {result["ip"]}')
    
    if args.scan == 'subdomain' or args.scan == 'all':
        if not args.domain:
            print('[-] 请指定域名 -d')
            sys.exit(1)
        scanner = SubdomainScanner(threads=args.threads)
        results = scanner.scan(args.domain)
        print(f'\n[+] 子域名扫描结果: {args.domain}')
        print(f'发现子域名: {len(results)}')
        for result in results:
            print(f'  {result["subdomain"]}')
    
    if args.scan == 'dir' or args.scan == 'all':
        if not args.url:
            print('[-] 请指定URL -u')
            sys.exit(1)
        scanner = DirectoryScanner(threads=args.threads)
        results = scanner.scan(args.url)
        print(f'\n[+] 目录扫描结果: {args.url}')
        print(f'发现目录: {len(results)}')
        for result in results:
            print(f'  {result["status"]} - {result["path"]}')
    
    if args.scan == 'vuln' or args.scan == 'all':
        if not args.url:
            print('[-] 请指定URL -u')
            sys.exit(1)
        
        print(f'\n[+] 漏洞扫描: {args.url}')
        
        sql_scanner = SQLInjectionScanner()
        xss_scanner = XSSScanner()
        upload_scanner = FileUploadScanner()
        
        sql_results = sql_scanner.scan(args.url)
        xss_results = xss_scanner.scan(args.url)
        upload_results = upload_scanner.scan(args.url)
        
        all_vulns = sql_results + xss_results + upload_results
        
        if all_vulns:
            for vuln in all_vulns:
                print(f'  [{vuln["severity"]}] {vuln["type"]}: {vuln["url"]}')
        else:
            print('  未发现漏洞')
    
    if args.output and all_vulns:
        generator = ReportGenerator(output_dir=args.output)
        report_path = generator.generate_report(args.url or args.target, all_vulns)
        print(f'\n[+] 报告已生成: {report_path}')

if __name__ == '__main__':
    main()