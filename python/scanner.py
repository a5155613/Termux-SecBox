#!/usr/bin/env python3
import socket
import threading
import queue
import requests
import re
from urllib.parse import urlparse

class AssetScanner:
    def __init__(self, threads=10):
        self.threads = threads
        self.results = []
        self.lock = threading.Lock()
    
    def scan_port(self, target, port):
        try:
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.settimeout(1)
            result = sock.connect_ex((target, port))
            sock.close()
            if result == 0:
                service = self.get_service(target, port)
                with self.lock:
                    self.results.append(f'{target}:{port} - {service}')
        except:
            pass
    
    def get_service(self, target, port):
        services = {
            21: 'FTP',
            22: 'SSH',
            23: 'Telnet',
            25: 'SMTP',
            53: 'DNS',
            80: 'HTTP',
            443: 'HTTPS',
            3306: 'MySQL',
            3389: 'RDP',
            5432: 'PostgreSQL',
            8080: 'HTTP Proxy',
            8443: 'HTTPS Proxy'
        }
        return services.get(port, 'Unknown')
    
    def scan(self, target, ports='1-65535'):
        self.results = []
        port_list = self.parse_ports(ports)
        
        q = queue.Queue()
        for port in port_list:
            q.put((target, port))
        
        def worker():
            while not q.empty():
                target, port = q.get()
                self.scan_port(target, port)
                q.task_done()
        
        for _ in range(min(self.threads, len(port_list))):
            t = threading.Thread(target=worker)
            t.daemon = True
            t.start()
        
        q.join()
        return self.results
    
    def parse_ports(self, port_str):
        ports = []
        parts = port_str.split(',')
        for part in parts:
            if '-' in part:
                start, end = part.split('-')
                ports.extend(range(int(start), int(end) + 1))
            else:
                ports.append(int(part))
        return ports

class VulnerabilityScanner:
    def __init__(self, threads=10):
        self.threads = threads
        self.results = []
        self.lock = threading.Lock()
    
    def check_sql_injection(self, url):
        payloads = ["'", "' OR 1=1--", "' AND '1'='1", "\" OR 1=1--"]
        for payload in payloads:
            try:
                response = requests.get(f'{url}?id={payload}', timeout=5)
                if 'SQL syntax' in response.text or 'mysql_fetch' in response.text:
                    with self.lock:
                        self.results.append(f'SQL注入漏洞: {url}?id={payload}')
                    break
            except:
                pass
    
    def check_xss(self, url):
        payloads = ['<script>alert(1)</script>', '<img src=x onerror=alert(1)>']
        for payload in payloads:
            try:
                response = requests.get(f'{url}?q={payload}', timeout=5)
                if payload in response.text:
                    with self.lock:
                        self.results.append(f'XSS漏洞: {url}?q={payload}')
                    break
            except:
                pass
    
    def check_directory_traversal(self, url):
        payloads = ['../etc/passwd', '../../etc/passwd', '..%2Fetc%2Fpasswd']
        for payload in payloads:
            try:
                response = requests.get(f'{url}/{payload}', timeout=5)
                if 'root:' in response.text or 'bin/bash' in response.text:
                    with self.lock:
                        self.results.append(f'目录遍历漏洞: {url}/{payload}')
                    break
            except:
                pass
    
    def check_ssrf(self, url):
        payloads = ['http://127.0.0.1', 'http://localhost', 'http://169.254.169.254']
        for payload in payloads:
            try:
                response = requests.get(f'{url}?url={payload}', timeout=5)
                if response.status_code == 200:
                    with self.lock:
                        self.results.append(f'SSRF漏洞: {url}?url={payload}')
                    break
            except:
                pass
    
    def scan(self, target):
        self.results = []
        
        if not target.startswith('http'):
            target = f'http://{target}'
        
        try:
            response = requests.get(target, timeout=5)
            if response.status_code == 200:
                self.check_sql_injection(target)
                self.check_xss(target)
                self.check_directory_traversal(target)
                self.check_ssrf(target)
        except:
            pass
        
        return self.results