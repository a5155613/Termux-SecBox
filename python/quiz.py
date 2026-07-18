#!/usr/bin/env python3
import random
import json

QUESTIONS = [
    {
        'question': 'SQL注入攻击的主要目的是什么?',
        'options': ['获取数据库敏感信息', '破坏服务器硬件', '加密用户数据', '增加网络带宽'],
        'answer': 0,
        'category': 'Web安全'
    },
    {
        'question': '以下哪种不是常见的XSS攻击类型?',
        'options': ['存储型XSS', '反射型XSS', 'DOM型XSS', '加密型XSS'],
        'answer': 3,
        'category': 'Web安全'
    },
    {
        'question': 'CSRF攻击需要利用什么来实施?',
        'options': ['用户的session', '服务器的IP地址', '数据库密码', '防火墙规则'],
        'answer': 0,
        'category': 'Web安全'
    },
    {
        'question': 'SSH服务默认使用哪个端口?',
        'options': ['22', '21', '80', '443'],
        'answer': 0,
        'category': '网络基础'
    },
    {
        'question': 'HTTPS默认使用哪个端口?',
        'options': ['443', '80', '8080', '3000'],
        'answer': 0,
        'category': '网络基础'
    },
    {
        'question': 'TCP三次握手的正确顺序是?',
        'options': ['SYN -> SYN+ACK -> ACK', 'ACK -> SYN -> SYN+ACK', 'SYN+ACK -> SYN -> ACK', 'SYN -> ACK -> SYN+ACK'],
        'answer': 0,
        'category': '网络基础'
    },
    {
        'question': '以下哪种加密算法是对称加密?',
        'options': ['AES', 'RSA', 'ECC', 'SHA256'],
        'answer': 0,
        'category': '密码学'
    },
    {
        'question': '以下哪种加密算法是非对称加密?',
        'options': ['RSA', 'DES', 'AES', 'RC4'],
        'answer': 0,
        'category': '密码学'
    },
    {
        'question': 'MD5的输出长度是多少位?',
        'options': ['128', '256', '512', '64'],
        'answer': 0,
        'category': '密码学'
    },
    {
        'question': 'Nmap中哪个参数用于全端口扫描?',
        'options': ['-p-', '-p 1-65535', '-all', '-full'],
        'answer': 0,
        'category': '工具使用'
    },
    {
        'question': 'SQLMap中哪个参数用于指定目标URL?',
        'options': ['-u', '-t', '-target', '-url'],
        'answer': 0,
        'category': '工具使用'
    },
    {
        'question': 'Burp Suite的主要功能是什么?',
        'options': ['Web应用安全测试', '网络流量监控', '操作系统管理', '数据库备份'],
        'answer': 0,
        'category': '工具使用'
    },
    {
        'question': '什么是社会工程学攻击?',
        'options': ['通过欺骗获取信息', '利用硬件漏洞', '加密破解', '拒绝服务攻击'],
        'answer': 0,
        'category': '安全概念'
    },
    {
        'question': '零日漏洞(0day)指的是什么?',
        'options': ['未被发现或未修补的漏洞', '存在100天的漏洞', '已公开10天的漏洞', '每天出现的新漏洞'],
        'answer': 0,
        'category': '安全概念'
    },
    {
        'question': '防火墙的主要作用是什么?',
        'options': ['过滤网络流量', '加速网络连接', '存储数据', '备份文件'],
        'answer': 0,
        'category': '安全概念'
    }
]

def get_category_questions(category):
    return [q for q in QUESTIONS if q['category'] == category]

def run_quiz():
    print('=' * 40)
    print('    网安学习题库')
    print('=' * 40)
    print()
    
    categories = sorted(set(q['category'] for q in QUESTIONS))
    
    print('选择题目类型:')
    for i, cat in enumerate(categories):
        print(f'{i+1}. {cat}')
    print(f'{len(categories)+1}. 随机混合')
    
    choice = int(input('\n输入选择: ')) - 1
    
    if choice == len(categories):
        questions = random.sample(QUESTIONS, min(5, len(QUESTIONS)))
    else:
        cat_questions = get_category_questions(categories[choice])
        questions = random.sample(cat_questions, min(5, len(cat_questions)))
    
    score = 0
    
    for i, q in enumerate(questions, 1):
        print(f'\n第 {i} 题: {q["question"]}')
        for j, opt in enumerate(q['options']):
            print(f'  {j+1}. {opt}')
        
        answer = int(input('你的答案: ')) - 1
        
        if answer == q['answer']:
            print('✅ 正确!')
            score += 1
        else:
            print(f'❌ 错误! 正确答案是: {q["options"][q["answer"]]}')
    
    print(f'\n得分: {score}/{len(questions)}')
    print(f'正确率: {score/len(questions)*100:.1f}%')
    
    if score == len(questions):
        print('🎉 完美!')
    elif score >= len(questions) * 0.6:
        print('👍 不错!')
    else:
        print('💪 继续加油!')

if __name__ == '__main__':
    run_quiz()