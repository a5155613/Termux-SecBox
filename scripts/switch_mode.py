#!/usr/bin/env python3
import os
import sys

SECBOX_DIR = os.path.expanduser('~/SecBox')
CONFIG_FILE = os.path.join(SECBOX_DIR, 'config', 'mode.conf')

def get_current_mode():
    if os.path.exists(CONFIG_FILE):
        with open(CONFIG_FILE, 'r') as f:
            return f.read().strip()
    return 'auto'

def detect_memory():
    try:
        with open('/proc/meminfo', 'r') as f:
            for line in f:
                if line.startswith('MemTotal:'):
                    mem_total = int(line.split()[1]) // 1024
                    return mem_total
    except:
        pass
    return 4096

def switch_mode(mode):
    os.makedirs(os.path.dirname(CONFIG_FILE), exist_ok=True)
    
    with open(CONFIG_FILE, 'w') as f:
        f.write(mode)
    
    lowmem_conf = os.path.join(SECBOX_DIR, '.lowmem.conf')
    
    if mode == 'lite':
        print('[*] 切换到精简模式')
        config_content = """export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
export VECLIB_MAXIMUM_THREADS=1
export NUMEXPR_NUM_THREADS=1
export MALLOC_TRIM_THRESHOLD_=100000
export MALLOC_TOP_PAD_=100000
export MALLOC_MMAP_THRESHOLD_=131072
export MALLOC_MMAP_MAX_=67108864
export SECBOX_MODE=lite
"""
    else:
        print('[*] 切换到完整模式')
        config_content = """export OMP_NUM_THREADS=4
export OPENBLAS_NUM_THREADS=4
export MKL_NUM_THREADS=4
export VECLIB_MAXIMUM_THREADS=4
export NUMEXPR_NUM_THREADS=4
export SECBOX_MODE=full
"""
    
    with open(lowmem_conf, 'w') as f:
        f.write(config_content)
    
    print('[+] 模式切换完成，重启终端生效')

def main():
    current_mode = get_current_mode()
    mem_total = detect_memory()
    
    print(f'当前模式: {current_mode}')
    print(f'内存总量: {mem_total} MB')
    
    if len(sys.argv) > 1:
        mode = sys.argv[1]
        if mode in ['lite', 'full', 'auto']:
            switch_mode(mode)
        else:
            print('[-] 无效模式，可选: lite, full, auto')
    else:
        print()
        print('请选择模式:')
        print('1. lite   - 精简模式 (适合2G/3G内存)')
        print('2. full   - 完整模式 (适合4G以上内存)')
        print('3. auto   - 自动检测')
        print()
        
        choice = input('输入选择 (1/2/3): ')
        
        mode_map = {'1': 'lite', '2': 'full', '3': 'auto'}
        mode = mode_map.get(choice)
        
        if mode == 'auto':
            mode = 'lite' if mem_total < 3000 else 'full'
        
        if mode:
            switch_mode(mode)
        else:
            print('[-] 无效选择')

if __name__ == '__main__':
    main()