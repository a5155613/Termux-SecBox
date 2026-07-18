#!/usr/bin/env python3
import ipaddress

class IPSubnetCalculator:
    def calculate(self, ip_with_mask):
        try:
            network = ipaddress.IPv4Network(ip_with_mask, strict=False)
            
            return {
                'network_address': str(network.network_address),
                'broadcast_address': str(network.broadcast_address),
                'subnet_mask': str(network.netmask),
                'wildcard_mask': str(network.hostmask),
                'cidr': network.prefixlen,
                'total_hosts': network.num_addresses,
                'usable_hosts': network.num_addresses - 2,
                'first_usable': str(list(network.hosts())[0]),
                'last_usable': str(list(network.hosts())[-1]),
                'ip_class': self.get_ip_class(network.network_address)
            }
        except ValueError as e:
            return {'error': str(e)}
    
    def get_ip_class(self, ip):
        first_octet = int(str(ip).split('.')[0])
        
        if first_octet >= 1 and first_octet <= 126:
            return 'A类'
        elif first_octet >= 128 and first_octet <= 191:
            return 'B类'
        elif first_octet >= 192 and first_octet <= 223:
            return 'C类'
        elif first_octet >= 224 and first_octet <= 239:
            return 'D类(组播)'
        elif first_octet >= 240 and first_octet <= 255:
            return 'E类(保留)'
        return '未知'
    
    def mask_to_cidr(self, mask):
        try:
            return sum([bin(int(x)).count('1') for x in mask.split('.')])
        except Exception:
            return None
    
    def cidr_to_mask(self, cidr):
        try:
            return str(ipaddress.IPv4Network(f'0.0.0.0/{cidr}', strict=False).netmask)
        except Exception:
            return None

def main():
    import argparse
    
    parser = argparse.ArgumentParser(description='IP子网计算器')
    parser.add_argument('-i', '--ip', help='IP地址/子网 (如 192.168.1.100/24)')
    parser.add_argument('-m', '--mask', help='子网掩码 (如 255.255.255.0)')
    parser.add_argument('-c', '--cidr', type=int, help='CIDR (如 24)')
    
    args = parser.parse_args()
    
    calculator = IPSubnetCalculator()
    
    if args.ip:
        result = calculator.calculate(args.ip)
        if 'error' in result:
            print(f'错误: {result["error"]}')
        else:
            print('IP子网计算结果:')
            print(f'  网络地址: {result["network_address"]}')
            print(f'  广播地址: {result["broadcast_address"]}')
            print(f'  子网掩码: {result["subnet_mask"]}')
            print(f'  通配符掩码: {result["wildcard_mask"]}')
            print(f'  CIDR: /{result["cidr"]}')
            print(f'  IP类别: {result["ip_class"]}')
            print(f'  总地址数: {result["total_hosts"]}')
            print(f'  可用主机数: {result["usable_hosts"]}')
            print(f'  第一个可用IP: {result["first_usable"]}')
            print(f'  最后一个可用IP: {result["last_usable"]}')
    
    if args.mask:
        cidr = calculator.mask_to_cidr(args.mask)
        if cidr is not None:
            print(f'\n子网掩码 {args.mask} = /{cidr}')
    
    if args.cidr:
        mask = calculator.cidr_to_mask(args.cidr)
        if mask is not None:
            print(f'\n/{args.cidr} = {mask}')

if __name__ == '__main__':
    main()