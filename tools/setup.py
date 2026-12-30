#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
"""Castlevania Chronicles' program (PlayStation, US, SLUS-01384), from the player's own disc, translated to C++:
setup.py DISC.bin OUT      (OUT/gen: the code; nothing of it is for a repository)
The disc's eleven pieces of code that come in later all lie in DRACULA.PAC and all go to 0x80100000: the program's own tables say where
each starts (0x8004EC28, sectors) and how long it is (0x8004EE2C). 0 is the exe's own row, 1 to 8 the stages, 9 the menus, 10 the map
after a stage, 11 the ending."""
import hashlib, json, os, struct, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXE = '0ce1115221b6d70be08c0d98d3ae388685ba4ad75bd1c6d4f68fc0e15371fd59'
ENTRY = [0x801021F4, 0x8010154C, 0x80101BCC, 0x80101794, 0x8010148C, 0x80101A04, 0x80102254, 0x801026BC, 0x8010C7E4, 0x80100FE0, 0x801008D4]
def main(disc, out):
    os.makedirs(out, exist_ok=True)
    exe = os.path.join(out, 'exe.bin')
    if subprocess.call([sys.executable, os.path.join(ROOT, 'tools', 'disc_exe.py'), disc, exe, 'SLUS_013.84']): sys.exit('That is not Castlevania Chronicles\' US disc (SLUS-01384), as a .bin of 2352 bytes a sector.')
    raw = open(exe, 'rb').read()
    if hashlib.sha256(raw).hexdigest() != EXE: sys.exit('Its program is not the one this was made for (another pressing, or a changed one).')
    body = raw[2048:]; f = open(disc, 'rb')
    def sector(l): f.seek(l * 2352 + 24); return f.read(2048)
    at = struct.unpack_from('<12I', body, 0x8004EC28 - 0x80010000); n = struct.unpack_from('<12H', body, 0x8004EE2C - 0x80010000)
    table, data, o = [], b'', 1
    for i in range(1, 12): table += [o, n[i] * 2048]; data += b''.join(sector(at[i] + k) for k in range(n[i])); o += n[i]
    open(os.path.join(out, 'ovl.bin'), 'wb').write(struct.pack('<22I', *table).ljust(2048, b'\0') + data)
    code = {'program': 'exe.bin', 'base': '0x80010000', 'entry': '0x8003A810', 'code': ['0x80010020', '0x8004EB98'], 'waits': ['0x8003AABC', '0x8003AB50'], 'also': [],
            'overlays': {'file': 'ovl.bin', 'count': 11, 'at': ['0x80100000'] * 11, 'also': {str(i): ['0x%X' % e] for i, e in enumerate(ENTRY)}}}
    json.dump(code, open(os.path.join(out, 'code.json'), 'w'), indent=1)
    subprocess.check_call([sys.executable, os.path.join(ROOT, 'tools', 'recomp_mips.py'), os.path.join(out, 'code.json'), os.path.join(out, 'gen')])
main(*sys.argv[1:3])
