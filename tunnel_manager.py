#!/usr/bin/env python3
"""نفق SSH عام - يشغل السيرفر المحلي + رابط عام"""
import subprocess, os, sys, time, re, signal, threading, json

BACKEND_DIR = os.path.join(os.path.dirname(__file__), "backend")
URL_FILE = os.path.join(os.path.dirname(__file__), "public_url.txt")

def start_server():
    """تشغيل سيرفر Django"""
    proc = subprocess.Popen(
        [sys.executable, "manage.py", "runserver", "0.0.0.0:8000"],
        cwd=BACKEND_DIR,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        creationflags=subprocess.CREATE_NO_WINDOW
    )
    print(f"[✅] سيرفر Django يعمل (PID: {proc.pid})")
    return proc

def start_pinggy():
    """تشغيل نفق Pinggy.io"""
    out_lines = []
    def capture():
        proc = subprocess.Popen(
            ["ssh", "-p", "443", "-R", "0:localhost:8000",
             "-o", "StrictHostKeyChecking=no",
             "-o", "ServerAliveInterval=30",
             "-o", "ExitOnForwardFailure=yes",
             "a.pinggy.io"],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            creationflags=subprocess.CREATE_NO_WINDOW
        )
        for line in iter(proc.stdout.readline, b''):
            text = line.decode('utf-8', errors='replace').strip()
            if text:
                out_lines.append(text)
                print(f"  {text}")
                m = re.search(r'(https?://[a-zA-Z0-9.-]+\.pinggy\.io[^\s]*)', text)
                if m:
                    url = m.group(1).rstrip('.')
                    with open(URL_FILE, 'w') as f:
                        f.write(url)
                    print(f"\n[🎉] الرابط العام: {url}")
                    print(f"[💾] محفوظ في: {URL_FILE}")
                    return url
        return None
    
    t = threading.Thread(target=capture, daemon=True)
    t.start()
    time.sleep(12)
    
    if os.path.exists(URL_FILE):
        with open(URL_FILE) as f:
            return f.read().strip()
    return None

def start_serveo():
    """تشغيل نفق Serveo.net"""
    out_lines = []
    def capture():
        proc = subprocess.Popen(
            ["ssh", "-o", "StrictHostKeyChecking=no",
             "-o", "ServerAliveInterval=30",
             "-R", "80:localhost:8000", "serveo.net"],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            creationflags=subprocess.CREATE_NO_WINDOW
        )
        for line in iter(proc.stdout.readline, b''):
            text = line.decode('utf-8', errors='replace').strip()
            if text:
                out_lines.append(text)
                m = re.search(r'(https?://[^\s]+serveousercontent[^\s]*)', text)
                if m:
                    url = m.group(1).rstrip('.')
                    with open(URL_FILE, 'w') as f:
                        f.write(url)
                    print(f"\n[🎉] الرابط العام: {url}")
                    return url
        return None
    
    t = threading.Thread(target=capture, daemon=True)
    t.start()
    time.sleep(8)
    
    if os.path.exists(URL_FILE):
        with open(URL_FILE) as f:
            return f.read().strip()
    return None

def test_url(url):
    """اختبار الرابط"""
    import urllib.request
    try:
        r = urllib.request.urlopen(url, timeout=10)
        print(f"[✅] الرابط يعمل: {r.status}")
        return True
    except Exception as e:
        print(f"[⚠️] فشل اختبار الرابط: {e}")
        return False

if __name__ == "__main__":
    print("=" * 50)
    print("  ⚖️  الميزان القانوني - النفق العام")
    print("=" * 50)
    
    # 1. شغل السيرفر
    server = start_server()
    time.sleep(3)
    
    # 2. جرب الأنفاق بالترتيب
    url = None
    print("\n[1/2] جرب Serveo.net...")
    url = start_serveo()
    
    if not url:
        print("\n[2/2] جرب Pinggy.io...")
        url = start_pinggy()
    
    if url:
        print(f"\n{'='*50}")
        print(f"  🎉  الرابط العام: {url}")
        print(f"  💾  محفوظ في: {URL_FILE}")
        print(f"{'='*50}")
        print(f"\n  Admin: {url}/admin/")
        print(f"  API:   {url}/api/v1/")
        print(f"\n  ✨ أرسل هذا الرابط لعملائك!")
        test_url(url)
    else:
        print("\n[❌] فشل إنشاء النفق العام")
        print("الحل: استخدم الرابط المحلي:")
        print("  http://localhost:8000/")
    
    # ابق شغال
    print("\n[ℹ️]  اضغط Ctrl+C للإيقاف")
    try:
        signal.pause()
    except:
        pass
