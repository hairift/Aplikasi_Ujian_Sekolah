from pathlib import Path
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

device = sys.argv[1]
pkg = 'id.jagaujian.jagaujian'
out = Path('build/distribusi')
out.mkdir(parents=True, exist_ok=True)

def adb(*args, timeout=60):
    return subprocess.check_output(('adb', '-s', device, *args), timeout=timeout)

def tree():
    adb('shell', 'uiautomator', 'dump', '/sdcard/jagaujian-smoke.xml')
    return ET.fromstring(adb('exec-out', 'cat', '/sdcard/jagaujian-smoke.xml'))

def node(label, retries=7):
    for _ in range(retries):
        try:
            root = tree()
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired, ET.ParseError):
            continue
        for item in root.iter('node'):
            labels = (item.get('text', ''), item.get('content-desc', ''))
            if any(label in value for value in labels):
                return item
        time.sleep(0.7)
    print(ET.tostring(root, encoding='unicode') if 'root' in locals() else 'No UI hierarchy')
    raise RuntimeError(f'UI tidak ditemukan: {label}')

def touch(label):
    item = node(label)
    left, top, right, bottom = map(int, re.findall(r'\d+', item.attrib['bounds']))
    adb('shell', 'input', 'tap', str((left + right)//2), str((top+bottom)//2))

def shot(name):
    (out / name).write_bytes(adb('exec-out', 'screencap', '-p'))

adb('shell', 'input', 'keyevent', 'KEYCODE_WAKEUP')
adb('shell', 'wm', 'dismiss-keyguard')
adb('shell', 'am', 'force-stop', pkg)
log_start = adb('shell', 'date "+%m-%d %H:%M:%S.000"').decode().strip()
adb('shell', 'am', 'start', '-W', '-n', pkg + '/.MainActivity')
node('Portal ujian')
shot('portal-android.png')
print('Portal APK terbuka', flush=True)
touch('Masuk akun sekolah')
node('Tampilkan kata sandi')
shot('masuk-android.png')
adb('shell', 'input', 'keyevent', 'KEYCODE_BACK')
touch('Jelajahi demo')
try:
    touch('Dimas Mahendra')
except RuntimeError:
    adb('shell', 'input', 'swipe', '190', '670', '190', '360', '270')
    touch('Dimas Mahendra')
node('Jadwal ujian')
shot('jadwal-android.png')
touch('Periksa perangkat')
node('Kesiapan ujian')
shot('pemeriksaan-android.png')
pid = adb('shell', 'pidof', pkg).decode().strip()
assert pid, 'Proses JagaUjian berhenti'
log = adb('logcat', '-d', '-T', log_start,'-b','crash').decode(errors='replace')
assert ('Process: '+pkg) not in log, log
print('LULUS: Portal Ã¢â€ â€™ formulir sekolah Ã¢â€ â€™ akun demo siswa Ã¢â€ â€™ jadwal Ã¢â€ â€™ pemeriksaan perangkat', flush=True)
