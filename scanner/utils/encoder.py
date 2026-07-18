#!/usr/bin/env python3
import urllib.parse
import base64
import html

class Encoder:
    def url_encode(self, text):
        return urllib.parse.quote(text)
    
    def url_decode(self, text):
        return urllib.parse.unquote(text)
    
    def base64_encode(self, text):
        return base64.b64encode(text.encode('utf-8')).decode('utf-8')
    
    def base64_decode(self, text):
        try:
            return base64.b64decode(text).decode('utf-8')
        except Exception:
            return '解码失败'
    
    def html_encode(self, text):
        return html.escape(text)
    
    def html_decode(self, text):
        return html.unescape(text)
    
    def hex_encode(self, text):
        return text.encode('utf-8').hex()
    
    def hex_decode(self, text):
        try:
            return bytes.fromhex(text).decode('utf-8')
        except Exception:
            return '解码失败'
    
    def ascii_encode(self, text):
        return ' '.join(str(ord(c)) for c in text)
    
    def ascii_decode(self, text):
        try:
            return ''.join(chr(int(c)) for c in text.split())
        except Exception:
            return '解码失败'
    
    def url_double_encode(self, text):
        return self.url_encode(self.url_encode(text))
    
    def url_double_decode(self, text):
        return self.url_decode(self.url_decode(text))

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='编码转换工具')
    parser.add_argument('-t', '--text', required=True, help='待转换文本')
    parser.add_argument('-e', '--encode', choices=['url', 'base64', 'html', 'hex', 'ascii', 'url_double'], help='编码方式')
    parser.add_argument('-d', '--decode', choices=['url', 'base64', 'html', 'hex', 'ascii', 'url_double'], help='解码方式')
    
    args = parser.parse_args()
    
    encoder = Encoder()
    
    if args.encode == 'url':
        print(f'URL编码: {encoder.url_encode(args.text)}')
    elif args.encode == 'base64':
        print(f'Base64编码: {encoder.base64_encode(args.text)}')
    elif args.encode == 'html':
        print(f'HTML编码: {encoder.html_encode(args.text)}')
    elif args.encode == 'hex':
        print(f'HEX编码: {encoder.hex_encode(args.text)}')
    elif args.encode == 'ascii':
        print(f'ASCII编码: {encoder.ascii_encode(args.text)}')
    elif args.encode == 'url_double':
        print(f'URL双重编码: {encoder.url_double_encode(args.text)}')
    elif args.decode == 'url':
        print(f'URL解码: {encoder.url_decode(args.text)}')
    elif args.decode == 'base64':
        print(f'Base64解码: {encoder.base64_decode(args.text)}')
    elif args.decode == 'html':
        print(f'HTML解码: {encoder.html_decode(args.text)}')
    elif args.decode == 'hex':
        print(f'HEX解码: {encoder.hex_decode(args.text)}')
    elif args.decode == 'ascii':
        print(f'ASCII解码: {encoder.ascii_decode(args.text)}')
    elif args.decode == 'url_double':
        print(f'URL双重解码: {encoder.url_double_decode(args.text)}')
    else:
        print('所有编码结果:')
        print(f'  URL编码: {encoder.url_encode(args.text)}')
        print(f'  Base64编码: {encoder.base64_encode(args.text)}')
        print(f'  HTML编码: {encoder.html_encode(args.text)}')
        print(f'  HEX编码: {encoder.hex_encode(args.text)}')
        print(f'  ASCII编码: {encoder.ascii_encode(args.text)}')

if __name__ == '__main__':
    main()