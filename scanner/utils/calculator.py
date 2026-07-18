#!/usr/bin/env python3
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

try:
    from encoding_utils import *
    from network_utils import *
except ImportError:
    pass

def print_banner():
    print("=========================================")
    print("          网安计算器")
    print("=========================================")
    print("  1. 编码转换")
    print("  2. IP/子网计算")
    print("  3. 退出")
    print("=========================================")

def encoding_menu():
    print("")
    print("-------- 编码转换 --------")
    print("  1. Base64 编码")
    print("  2. Base64 解码")
    print("  3. URL 编码")
    print("  4. URL 解码")
    print("  5. Hex 编码")
    print("  6. Hex 解码")
    print("  7. HTML 编码")
    print("  8. HTML 解码")
    print("  9. Unicode 编码")
    print(" 10. Unicode 解码")
    print(" 11. 返回")
    print("-------------------------")
    
    choice = input("\n请选择操作 (1-11): ")
    text = input("请输入要处理的文本: ")
    
    if choice == '1':
        try:
            import base64
            result = base64.b64encode(text.encode()).decode()
            print(f"\n[+] Base64编码结果: {result}")
        except:
            print("\n[-] Base64编码失败")
    elif choice == '2':
        try:
            import base64
            result = base64.b64decode(text).decode()
            print(f"\n[+] Base64解码结果: {result}")
        except:
            print("\n[-] Base64解码失败")
    elif choice == '3':
        try:
            import urllib.parse
            result = urllib.parse.quote(text)
            print(f"\n[+] URL编码结果: {result}")
        except:
            print("\n[-] URL编码失败")
    elif choice == '4':
        try:
            import urllib.parse
            result = urllib.parse.unquote(text)
            print(f"\n[+] URL解码结果: {result}")
        except:
            print("\n[-] URL解码失败")
    elif choice == '5':
        try:
            result = text.encode('utf-8').hex()
            print(f"\n[+] Hex编码结果: {result}")
        except:
            print("\n[-] Hex编码失败")
    elif choice == '6':
        try:
            result = bytes.fromhex(text).decode('utf-8')
            print(f"\n[+] Hex解码结果: {result}")
        except:
            print("\n[-] Hex解码失败")
    elif choice == '7':
        try:
            html_entities = {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}
            result = ''.join(html_entities.get(c,c) for c in text)
            print(f"\n[+] HTML编码结果: {result}")
        except:
            print("\n[-] HTML编码失败")
    elif choice == '8':
        try:
            html_entities = {'&amp;':'&','&lt;':'<','&gt;':'>','&quot;':'"','&#39;':"'"}
            result = text
            for e,c in html_entities.items():
                result = result.replace(e,c)
            print(f"\n[+] HTML解码结果: {result}")
        except:
            print("\n[-] HTML解码失败")
    elif choice == '9':
        try:
            result = ''.join(f'\\u{ord(c):04x}' for c in text)
            print(f"\n[+] Unicode编码结果: {result}")
        except:
            print("\n[-] Unicode编码失败")
    elif choice == '10':
        try:
            result = text.encode().decode('unicode-escape')
            print(f"\n[+] Unicode解码结果: {result}")
        except:
            print("\n[-] Unicode解码失败")
    elif choice == '11':
        return
    else:
        print("\n[-] 无效选择")
    
    input("\n按回车继续...")

def network_menu():
    print("")
    print("-------- IP/子网计算 --------")
    print("  1. 子网计算")
    print("  2. IP转十进制")
    print("  3. 十进制转IP")
    print("  4. IP信息查询")
    print("  5. IP范围生成")
    print("  6. 返回")
    print("----------------------------")
    
    choice = input("\n请选择操作 (1-6): ")
    
    if choice == '1':
        ip = input("请输入IP地址: ")
        subnet = input("请输入子网掩码或CIDR (如 255.255.255.0 或 24): ")
        try:
            import ipaddress
            if '/' in subnet:
                network = ipaddress.IPv4Network(f'{ip}/{subnet}', strict=False)
            else:
                network = ipaddress.IPv4Network(f'{ip}/{subnet}', strict=False)
            print("\n[+] 子网计算结果:")
            print(f"    网络地址: {network.network_address}")
            print(f"    广播地址: {network.broadcast_address}")
            print(f"    子网掩码: {network.netmask}")
            print(f"    CIDR: /{network.prefixlen}")
            print(f"    总地址数: {network.num_addresses}")
            print(f"    可用主机数: {network.num_addresses - 2}")
            print(f"    主机范围: {network.network_address + 1} - {network.broadcast_address - 1}")
        except Exception as e:
            print(f"\n[-] 错误: {e}")
    
    elif choice == '2':
        ip = input("请输入IP地址: ")
        try:
            import ipaddress
            result = int(ipaddress.IPv4Address(ip))
            print(f"\n[+] 十进制结果: {result}")
        except:
            print("\n[-] IP转十进制失败")
    
    elif choice == '3':
        decimal = input("请输入十进制数: ")
        try:
            import ipaddress
            result = str(ipaddress.IPv4Address(int(decimal)))
            print(f"\n[+] IP地址: {result}")
        except:
            print("\n[-] 十进制转IP失败")
    
    elif choice == '4':
        ip = input("请输入IP地址: ")
        try:
            import ipaddress
            ip_obj = ipaddress.IPv4Address(ip)
            if ip_obj.is_private: ip_type = '私有IP'
            elif ip_obj.is_loopback: ip_type = '回环IP'
            elif ip_obj.is_link_local: ip_type = '链路本地IP'
            elif ip_obj.is_global: ip_type = '公网IP'
            else: ip_type = '未知'
            print("\n[+] IP信息:")
            print(f"    IP地址: {ip_obj}")
            print(f"    类型: {ip_type}")
            print(f"    十进制: {int(ip_obj)}")
            print(f"    十六进制: {hex(int(ip_obj))}")
            print(f"    二进制: {bin(int(ip_obj))}")
        except Exception as e:
            print(f"\n[-] 错误: {e}")
    
    elif choice == '5':
        start_ip = input("请输入起始IP: ")
        end_ip = input("请输入结束IP: ")
        try:
            import ipaddress
            start = ipaddress.IPv4Address(start_ip)
            end = ipaddress.IPv4Address(end_ip)
            result = [str(ipaddress.IPv4Address(i)) for i in range(int(start), int(end) + 1)]
            print(f"\n[+] IP范围 ({len(result)}个):")
            for ip in result[:10]:
                print(f"    {ip}")
            if len(result) > 10:
                print(f"    ... 还有 {len(result) - 10} 个")
        except:
            print("\n[-] IP范围生成失败")
    
    elif choice == '6':
        return
    
    else:
        print("\n[-] 无效选择")
    
    input("\n按回车继续...")

def main():
    while True:
        print_banner()
        choice = input("请选择功能 (1-3): ")
        
        if choice == '1':
            encoding_menu()
        elif choice == '2':
            network_menu()
        elif choice == '3':
            print("\n[*] 退出计算器")
            break
        else:
            print("\n[-] 无效选择")
            input("按回车继续...")

if __name__ == '__main__':
    main()