#!/usr/bin/env python3
import subprocess
import threading
import queue
import ipaddress

class HostScanner:
    def __init__(self, threads=5):
        self.threads = threads
        self.results = []
        self.lock = threading.Lock()
    
    def ping_host(self, host):
        try:
            result = subprocess.run(
                ['ping', '-c', '1', '-W', '1', str(host)],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE
            )
            if result.returncode == 0:
                with self.lock:
                    self.results.append({
                        'ip': str(host),
                        'status': 'up'
                    })
        except Exception:
            pass
    
    def scan(self, network):
        self.results = []
        
        try:
            network_obj = ipaddress.IPv4Network(network, strict=False)
        except ValueError:
            print(f'[-] 无效的网络地址: {network}')
            return []
        
        hosts = list(network_obj.hosts())
        
        q = queue.Queue()
        for host in hosts:
            q.put(host)
        
        def worker():
            while not q.empty():
                host = q.get()
                self.ping_host(host)
                q.task_done()
        
        thread_count = min(self.threads, len(hosts))
        for _ in range(thread_count):
            t = threading.Thread(target=worker)
            t.daemon = True
            t.start()
        
        q.join()
        return self.results

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='存活主机扫描工具')
    parser.add_argument('-n', '--network', required=True, help='网络地址 (如 192.168.1.0/24)')
    parser.add_argument('-T', '--threads', type=int, default=5, help='线程数')
    
    args = parser.parse_args()
    
    scanner = HostScanner(threads=args.threads)
    results = scanner.scan(args.network)
    
    print(f'扫描结果: {args.network}')
    print(f'存活主机数: {len(results)}')
    for result in results:
        print(f'  {result["ip"]}')

if __name__ == '__main__':
    main()