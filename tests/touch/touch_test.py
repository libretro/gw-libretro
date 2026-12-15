#!/usr/bin/env python3
"""Touch and joypad regression test for the converted games.

For every game in games.txt, the published ROM is repacked with the repo's
games/<folder>/main.lua (behind probe.lua), then run headless. The test
fails unless the game boots without a Lua error, uses the system.init{}
table form, and every declared control answers:

- a tap on its button (unzoomed) presses it, and lifting the finger
  after sliding off releases it,
- the same for its zone while zoomed,
- each joypad key it declares presses and releases it.
"""

import argparse
import bz2
import io
import os
import re
import subprocess
import sys
import tempfile
import urllib.parse
import urllib.request
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
BUILDBOT = 'https://buildbot.libretro.com/assets/cores/Handheld%20Electronic%20Game/'

RETRO_ID = {
    'b': 0, 'y': 1, 'select': 2, 'start': 3, 'up': 4, 'down': 5, 'left': 6,
    'right': 7, 'a': 8, 'x': 9, 'l1': 10, 'r1': 11, 'l2': 12, 'r2': 13,
    'l3': 14, 'r3': 15,
}

ZOOM_OUT_RADIUS2 = 2500


def load_games():
    games = []
    with open(os.path.join(HERE, 'games.txt'), encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if line:
                games.append(tuple(line.split('|', 1)))
    return games


def fetch_rom(cache, title):
    path = os.path.join(cache, title + '.zip')
    if not os.path.exists(path):
        url = BUILDBOT + urllib.parse.quote(title + '.zip')
        with urllib.request.urlopen(url, timeout=120) as r:
            data = r.read()
        with open(path + '.tmp', 'wb') as f:
            f.write(data)
        os.replace(path + '.tmp', path)
    with zipfile.ZipFile(path) as z:
        name = [n for n in z.namelist() if n.endswith('.mgw')][0]
        return z.read(name)


def bsenc(lua, source):
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, 'out.bs')
        subprocess.run([lua, os.path.join(ROOT, 'etc', 'bsenc.lua'), source, out], check=True)
        with open(out, 'rb') as f:
            return f.read()


def tar_header(name, size):
    h = bytearray(512)
    h[0:len(name)] = name.encode()
    h[100:108] = b'0000644\0'
    h[108:116] = b'0000000\0'
    h[116:124] = b'0000000\0'
    h[124:136] = b'%011o\0' % size
    h[136:148] = b'00000000000\0'
    h[148:156] = b' ' * 8
    h[156:157] = b'0'
    h[148:156] = b'%06o\0 ' % sum(h)
    return bytes(h)


def repack(mgw, entries):
    """Replaces or adds entries in a gwrom (bzip2'd v7 tar)."""
    data = bz2.decompress(mgw)
    out = io.BytesIO()
    pos = 0
    while pos + 512 <= len(data):
        header = data[pos:pos + 512]
        if header == b'\0' * 512:
            break
        name = header[:100].split(b'\0')[0].decode()
        size = int(header[124:136].split(b'\0')[0].strip() or b'0', 8)
        body = data[pos + 512:pos + 512 + size]
        pos += 512 + (size + 511) // 512 * 512
        if name in entries:
            continue
        out.write(header + body + b'\0' * ((512 - size % 512) % 512))
    for name, body in entries.items():
        out.write(tar_header(name, len(body)) + body + b'\0' * ((512 - len(body) % 512) % 512))
    out.write(b'\0' * 1024)
    return bz2.compress(out.getvalue(), 9)


def to_pointer(v, size):
    """Libretro pointer value the core maps back to pixel v of size."""
    for p in range(v * 65534 // size - 32767 - 2, v * 65534 // size - 32767 + 3):
        if (p + 32767) * size // 65534 == v:
            return p
    raise ValueError((v, size))


def run(args, rom, script):
    with tempfile.TemporaryDirectory() as tmp:
        sp = os.path.join(tmp, 'script.txt')
        with open(sp, 'w') as f:
            f.write(script)
        r = subprocess.run([args.harness, args.core, rom, sp], capture_output=True, timeout=600)
        return r.stderr.decode('utf-8', 'replace'), r.returncode


def parse_rect(s):
    return None if s == '-' else dict(zip(('left', 'top', 'width', 'height'), map(int, s.split(','))))


def events_between(log, start, end):
    m = re.search(r'^MARK %s$(.*?)^MARK %s$' % (re.escape(start), re.escape(end)), log, re.S | re.M)
    if not m:
        return None
    return re.findall(r'^PROBE (onkey|onbutton) (\S+) (true|false)$', m.group(1), re.M)


def expected(i, control, pressed):
    state = 'true' if pressed else 'false'
    if control['xkeys']:
        return [('onkey', k, state) for k in control['xkeys']]
    return [('onbutton', str(i), state)]


def same(got, want):
    return sorted(got) == sorted(want)


def test_game(args, folder, title, tmp):
    errors = []
    main = os.path.join(ROOT, 'games', folder, 'main.lua')
    rom = os.path.join(tmp, folder + '.mgw')
    entries = {'main.bs': bsenc(args.lua, os.path.join(HERE, 'probe.lua')),
               'realmain.bs': bsenc(args.lua, main)}
    with open(rom, 'wb') as f:
        f.write(repack(fetch_rom(args.cache, title), entries))

    log, rc = run(args, rom, 'R 30 0 0 0 0\nM boot\n')
    if '==============================' in log or rc != 0:
        return ['boot failed:\n' + log[-2000:]]
    if 'PROBE compat' in log:
        return ['main.lua still uses the compatibility system.init()']

    bw, bh = map(int, re.search(r'^PROBE background (\d+) (\d+)$', log, re.M).groups())
    zoom = parse_rect(re.search(r'^PROBE zoom (\S+)$', log, re.M).group(1))
    fw, fh = max(bw, 480), bh
    xpad = (fw - bw) // 2

    controls = []
    for m in re.finditer(r'^PROBE control (\d+) (\S+) (\S+) (\S+) (\S+) (\S+)$', log, re.M):
        controls.append({
            'index': int(m.group(1)), 'button': parse_rect(m.group(2)), 'zone': parse_rect(m.group(3)),
            'keys': [] if m.group(4) == '-' else m.group(4).split(','),
            'xkeys': [] if m.group(5) == '-' else m.group(5).split(','),
            'label': m.group(6),
        })
    if not controls:
        return ['no controls declared']

    script = ['R 30 0 0 0 0']
    checks = []

    def tap(tag, x, y, w, h, x0=0, y0=0, slide=False):
        # With slide, the finger leaves the control before lifting; the
        # release must still reach the control that took the press
        px, py = to_pointer(x - x0, w), to_pointer(y - y0, h)
        rx, ry = (-32767, -32767) if slide else (px, py)
        script.extend(['M %s down' % tag, 'R 4 0 %d %d 1' % (px, py), 'R 2 0 %d %d 1' % (rx, ry),
                       'M %s up' % tag, 'R 4 0 %d %d 0' % (rx, ry), 'M %s end' % tag, 'R 2 0 0 0 0'])

    # Buttons, unzoomed: the pointer is in framebuffer space
    for c in controls:
        b = c['button']
        if b:
            tag = 'button%d' % c['index']
            tap(tag, b['left'] + b['width'] // 2 + xpad, b['top'] + b['height'] // 2, fw, fh, slide=True)
            checks.append((tag, [c], 'button %s' % c['label']))

    # Zones, zoomed: pointer is relative to the zoom rectangle
    zoned = [c for c in controls if c['zone']]
    if zoned:
        if not zoom:
            return ['controls have zones but the game has no zoom']
        zx, zy = zoom['left'] + zoom['width'] // 2, zoom['top'] + zoom['height'] // 2
        tap('zoomin', zx, zy, fw, fh)
        script.append('R 2 0 0 0 0')
        for c in zoned:
            z = c['zone']
            # Pick the zone point farthest from the zoom-out circle
            best = None
            for y in range(z['top'] + 1, z['top'] + z['height'] - 1):
                for x in range(z['left'] + 1, z['left'] + z['width'] - 1):
                    d = (x - zx) ** 2 + (y - zy) ** 2
                    if best is None or d > best[0]:
                        best = (d, x, y)
            if best is None or best[0] <= ZOOM_OUT_RADIUS2:
                errors.append('zone %s lies inside the zoom-out circle' % c['label'])
                continue
            tag = 'zone%d' % c['index']
            tap(tag, best[1], best[2], zoom['width'], zoom['height'], zoom['left'], zoom['top'], slide=True)
            checks.append((tag, [c], 'zone %s' % c['label']))

    # Joypad keys: a key presses every control that declares it
    bykey = {}
    for c in controls:
        for key in c['keys']:
            bykey.setdefault(key, []).append(c)
    for key, owners in sorted(bykey.items()):
        if key not in RETRO_ID:
            errors.append('unknown joypad key %s' % key)
            continue
        tag = 'key_%s' % key
        mask = 1 << RETRO_ID[key]
        script.extend(['M %s down' % tag, 'R 4 %x 0 0 0' % mask, 'M %s up' % tag,
                       'R 4 0 0 0 0', 'M %s end' % tag, 'R 2 0 0 0 0'])
        checks.append((tag, owners, 'joypad %s' % key))

    log, rc = run(args, rom, '\n'.join(script) + '\n')
    if '==============================' in log or rc != 0:
        return errors + ['error while testing:\n' + log[-2000:]]

    for tag, owners, what in checks:
        down = events_between(log, tag + ' down', tag + ' up')
        up = events_between(log, tag + ' up', tag + ' end')
        if down is None or up is None:
            errors.append('%s: markers missing' % what)
            continue
        want_down = [e for c in owners for e in expected(c['index'], c, True)]
        want_up = [e for c in owners for e in expected(c['index'], c, False)]
        if not same(down, want_down):
            errors.append('%s: press sent %s, expected %s' % (what, down, want_down))
        if not same(up, want_up):
            errors.append('%s: release sent %s, expected %s' % (what, up, want_up))

    return errors


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--core', required=True)
    ap.add_argument('--harness', required=True)
    ap.add_argument('--lua', required=True)
    ap.add_argument('--cache', required=True)
    ap.add_argument('games', nargs='*')
    args = ap.parse_args()
    os.makedirs(args.cache, exist_ok=True)

    failed = 0
    with tempfile.TemporaryDirectory() as tmp:
        for folder, title in load_games():
            if args.games and folder not in args.games:
                continue
            errors = test_game(args, folder, title, tmp)
            if errors:
                failed += 1
                print('FAIL %s' % folder)
                for e in errors:
                    print('  ' + e.replace('\n', '\n  '))
            else:
                print('ok   %s' % folder)
            sys.stdout.flush()

    print('%d failed' % failed)
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
