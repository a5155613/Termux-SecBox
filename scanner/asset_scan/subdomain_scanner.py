#!/usr/bin/env python3
import requests
import threading
import queue
import os

class SubdomainScanner:
    def __init__(self, threads=3, timeout=5):
        self.threads = threads
        self.timeout = timeout
        self.results = []
        self.lock = threading.Lock()
        self.wordlist = self.load_wordlist()
    
    def load_wordlist(self):
        wordlist_path = os.path.join(os.path.dirname(__file__), '../utils/edu_wordlist.txt')
        if os.path.exists(wordlist_path):
            with open(wordlist_path, 'r') as f:
                return [line.strip() for line in f if line.strip()]
        return [
            'www', 'api', 'admin', 'test', 'mail', 'ftp', 'blog', 'dev', 'web', 'app',
            'jwc', 'lib', 'portal', 'elearning', 'dean', 'graduate', 'admission',
            'student', 'teacher', 'staff', 'bbs', 'news', 'research', 'lab', 'center'
        ]
    
    def scan_subdomain(self, domain, subdomain):
        urls = [
            f'http://{subdomain}.{domain}',
            f'https://{subdomain}.{domain}'
        ]
        
        for url in urls:
            try:
                response = requests.get(url, timeout=self.timeout, allow_redirects=False)
                if response.status_code in [200, 301, 302, 403]:
                    with self.lock:
                        self.results.append({
                            'subdomain': f'{subdomain}.{domain}',
                            'status': response.status_code,
                            'url': url,
                            'protocol': url.split('://')[0]
                        })
                    return
            except Exception:
                pass
    
    def scan(self, domain):
        self.results = []
        
        q = queue.Queue()
        for subdomain in self.wordlist:
            q.put(subdomain)
        
        def worker():
            while not q.empty():
                subdomain = q.get()
                self.scan_subdomain(domain, subdomain)
                q.task_done()
        
        thread_count = min(self.threads, len(self.wordlist))
        for _ in range(thread_count):
            t = threading.Thread(target=worker)
            t.daemon = True
            t.start()
        
        q.join()
        
        unique_results = []
        seen = set()
        for result in self.results:
            key = result['subdomain']
            if key not in seen:
                seen.add(key)
                unique_results.append(result)
        
        return unique_results

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='EDU子域名轻量字典爆破工具')
    parser.add_argument('-d', '--domain', required=True, help='目标域名')
    parser.add_argument('-T', '--threads', type=int, default=3, help='线程数')
    
    args = parser.parse_args()
    
    scanner = SubdomainScanner(threads=args.threads)
    results = scanner.scan(args.domain)
    
    print(f'扫描结果: {args.domain}')
    print(f'发现子域名: {len(results)}')
    for result in results:
        print(f'  {result["subdomain"]} ({result["status"]})')

if __name__ == '__main__':
    main()