#!/usr/bin/env python3
import ipaddress

def calculate_subnet(ip, subnet):
    try:
        if '/' in subnet:
            network = ipaddress.IPv4Network(f'{ip}/{subnet}', strict=False)
        else:
            network = ipaddress.IPv4Network(f'{ip}/{subnet}', strict=False)
        
        return {
            'network': str(network.network_address),
            'broadcast': str(network.broadcast_address),
            'netmask': str(network.netmask),
            'cidr': f'/{network.prefixlen}',
            'total_hosts': network.num_addresses,
            'usable_hosts': network.num_addresses - 2,
            'host_range': f'{network.network_address + 1} - {network.broadcast_address - 1}'
        }
    except Exception as e:
        return {'error': str(e)}

def ip_to_decimal(ip):
    try:
        return int(ipaddress.IPv4Address(ip))
    except Exception:
        return None

def decimal_to_ip(decimal):
    try:
        return str(ipaddress.IPv4Address(decimal))
    except Exception:
        return None

def validate_ip(ip):
    try:
        ipaddress.IPv4Address(ip)
        return True
    except ValueError:
        return False

def generate_ip_range(start_ip, end_ip):
    try:
        start = ipaddress.IPv4Address(start_ip)
        end = ipaddress.IPv4Address(end_ip)
        return [str(ipaddress.IPv4Address(i)) for i in range(int(start), int(end) + 1)]
    except Exception:
        return []

def get_ip_info(ip):
    try:
        ip_obj = ipaddress.IPv4Address(ip)
        
        if ip_obj.is_private:
            ip_type = '私有IP'
        elif ip_obj.is_loopback:
            ip_type = '回环IP'
        elif ip_obj.is_link_local:
            ip_type = '链路本地IP'
        elif ip_obj.is_global:
            ip_type = '公网IP'
        else:
            ip_type = '未知'
        
        return {
            'ip': str(ip_obj),
            'type': ip_type,
            'decimal': int(ip_obj),
            'hex': hex(int(ip_obj)),
            'binary': bin(int(ip_obj))
        }
    except Exception as e:
        return {'error': str(e)}