#!/usr/bin/env python3
import sys
import argparse
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from scanner import AssetScanner, VulnerabilityScanner

def main():
    parser = argparse.ArgumentParser(description='Termux-SecBox 渗透扫描模块')
    parser.add_argument('-t', '--target', help='目标IP地址或域名')
    parser.add_argument('-f', '--file', help='目标列表文件')
    parser.add_argument('-p', '--ports', default='1-65535', help='端口范围')
    parser.add_argument('-s', '--scan', choices=['port', 'asset', 'vuln'], required=True, help='扫描类型')
    parser.add_argument('-o', '--output', help='输出文件')
    parser.add_argument('-T', '--threads', type=int, default=10, help='线程数')
    
    args = parser.parse_args()
    
    if not args.target and not args.file:
        print('[-] 请指定目标或目标文件')
        sys.exit(1)
    
    targets = []
    if args.target:
        targets.append(args.target)
    if args.file:
        with open(args.file, 'r') as f:
            targets.extend([line.strip() for line in f if line.strip()])
    
    if args.scan == 'port' or args.scan == 'asset':
        scanner = AssetScanner(threads=args.threads)
        for target in targets:
            print(f'[*] 扫描目标: {target}')
            results = scanner.scan(target, args.ports)
            for result in results:
                print(f'[+] {result}')
    
    elif args.scan == 'vuln':
        scanner = VulnerabilityScanner(threads=args.threads)
        for target in targets:
            print(f'[*] 漏洞扫描目标: {target}')
            results = scanner.scan(target)
            for result in results:
                print(f'[!] {result}')

if __name__ == '__main__':
    main()