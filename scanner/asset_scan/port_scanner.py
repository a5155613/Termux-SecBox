#!/usr/bin/env python3
import socket
import threading
import queue
import os

class PortScanner:
    def __init__(self, threads=5, timeout=2):
        self.threads = threads
        self.timeout = timeout
        self.results = []
        self.lock = threading.Lock()
    
    def scan_port(self, target, port):
        try:
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            sock.settimeout(self.timeout)
            result = sock.connect_ex((target, port))
            sock.close()
            if result == 0:
                service = self.get_service(port)
                with self.lock:
                    self.results.append({
                        'port': port,
                        'status': 'open',
                        'service': service
                    })
        except Exception:
            pass
    
    def get_service(self, port):
        services = {
            21: 'FTP',
            22: 'SSH',
            23: 'Telnet',
            25: 'SMTP',
            53: 'DNS',
            80: 'HTTP',
            110: 'POP3',
            143: 'IMAP',
            443: 'HTTPS',
            3306: 'MySQL',
            3389: 'RDP',
            5432: 'PostgreSQL',
            6379: 'Redis',
            8080: 'HTTP Proxy',
            8443: 'HTTPS Proxy',
            9200: 'Elasticsearch',
            27017: 'MongoDB'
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
        
        thread_count = min(self.threads, len(port_list))
        for _ in range(thread_count):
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

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='端口扫描工具')
    parser.add_argument('-t', '--target', required=True, help='目标IP')
    parser.add_argument('-p', '--ports', default='1-1000', help='端口范围')
    parser.add_argument('-T', '--threads', type=int, default=5, help='线程数')
    
    args = parser.parse_args()
    
    scanner = PortScanner(threads=args.threads)
    results = scanner.scan(args.target, args.ports)
    
    print(f'扫描结果: {args.target}')
    for result in results:
        print(f'  {result["port"]}/tcp - {result["service"]}')

if __name__ == '__main__':
    main()