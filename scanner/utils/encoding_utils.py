#!/usr/bin/env python3
import base64
import urllib.parse

def base64_encode(text):
    try:
        return base64.b64encode(text.encode()).decode()
    except Exception:
        return None

def base64_decode(text):
    try:
        return base64.b64decode(text).decode()
    except Exception:
        return None

def url_encode(text):
    try:
        return urllib.parse.quote(text)
    except Exception:
        return None

def url_decode(text):
    try:
        return urllib.parse.unquote(text)
    except Exception:
        return None

def hex_encode(text):
    try:
        return text.encode('utf-8').hex()
    except Exception:
        return None

def hex_decode(text):
    try:
        return bytes.fromhex(text).decode('utf-8')
    except Exception:
        return None

def html_encode(text):
    try:
        html_entities = {
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#39;'
        }
        return ''.join(html_entities.get(c, c) for c in text)
    except Exception:
        return None

def html_decode(text):
    try:
        html_entities = {
            '&amp;': '&',
            '&lt;': '<',
            '&gt;': '>',
            '&quot;': '"',
            '&#39;': "'"
        }
        for entity, char in html_entities.items():
            text = text.replace(entity, char)
        return text
    except Exception:
        return None

def unicode_encode(text):
    try:
        return ''.join(f'\\u{ord(c):04x}' for c in text)
    except Exception:
        return None

def unicode_decode(text):
    try:
        return text.encode().decode('unicode-escape')
    except Exception:
        return None