#!/usr/bin/env python3
import requests
import threading
import queue
import os

class DirectoryScanner:
    def __init__(self, threads=3, timeout=5):
        self.threads = threads
        self.timeout = timeout
        self.results = []
        self.lock = threading.Lock()
        self.wordlist = self.load_wordlist()
    
    def load_wordlist(self):
        wordlist_path = os.path.join(os.path.dirname(__file__), '../utils/dir_wordlist.txt')
        if os.path.exists(wordlist_path):
            with open(wordlist_path, 'r') as f:
                return [line.strip() for line in f if line.strip()]
        return [
            'admin', 'login', 'manage', 'backend', 'api',
            'upload', 'download', 'backup', 'config', 'test',
            'robots.txt', '.git', '.svn', 'phpinfo.php',
            'shell.php', 'webshell.php', 'cmd.php', 'index.php'
        ]
    
    def scan_directory(self, base_url, path):
        url = f'{base_url}/{path}'
        try:
            response = requests.get(url, timeout=self.timeout, allow_redirects=False)
            if response.status_code in [200, 301, 302, 403]:
                with self.lock:
                    self.results.append({
                        'path': path,
                        'status': response.status_code,
                        'url': url
                    })
        except Exception:
            pass
    
    def scan(self, url):
        self.results = []
        
        q = queue.Queue()
        for path in self.wordlist:
            q.put(path)
        
        def worker():
            while not q.empty():
                path = q.get()
                self.scan_directory(url, path)
                q.task_done()
        
        thread_count = min(self.threads, len(self.wordlist))
        for _ in range(thread_count):
            t = threading.Thread(target=worker)
            t.daemon = True
            t.start()
        
        q.join()
        return self.results

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='网站后台目录扫描工具')
    parser.add_argument('-u', '--url', required=True, help='目标URL')
    parser.add_argument('-T', '--threads', type=int, default=3, help='线程数')
    
    args = parser.parse_args()
    
    scanner = DirectoryScanner(threads=args.threads)
    results = scanner.scan(args.url)
    
    print(f'扫描结果: {args.url}')
    print(f'发现目录: {len(results)}')
    for result in results:
        print(f'  {result["status"]} - {result["path"]}')

if __name__ == '__main__':
    main()