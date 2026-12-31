#!/usr/bin/env python3
"""Looks for files that must not be public, in the tree and inside dist/*.zip. Run before every push."""
import io,os,re,subprocess,sys,zipfile
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAMES=re.compile(r'\.(gb|gbc|gba|sav|srm|bps|ips|ups|blk|bin)$|(^|/)(trainers\.png|trainers_at\.lua|hoenn[^/]*|ts\.json|maps\.json|pal\.json|options\.lua)$',re.I)
LOGO=bytes.fromhex('ceed6666cc0d000b03730083000c000d')      # in every Game Boy ROM
GBA=bytes.fromhex('24ffae51699aa2213d84820a84e409ad')       # in every Game Boy Advance ROM
MAIL=re.compile(rb'[\w.+-]+@[\w-]+\.[a-z]{2,}',re.I)
# our own drawings outside src/sprites/, made by mods/polished-refresh/tools/people.py
PICTURES={f'mods/polished-refresh/src/art/{n}.png' for n in ('lyra','lyra_battle','lyra_battle_color','yellow','magnet','egg')}
bad=[]
def look(name,data,inside=''):
    full=inside+name
    if NAMES.search(name): bad.append(f'{full}: this kind of file stays out')
    if LOGO in data or GBA in data: bad.append(f'{full}: contains a ROM header')
    if len(data)>2_000_000: bad.append(f'{full}: over 2 MB, look at it first')
    if not name.endswith('.png'):
        for m in MAIL.findall(data):
            if not m.endswith((b'noreply.github.com',b'noreply@anthropic.com')): bad.append(f'{full}: e-mail address')
        if re.search(rb'/(home|Users)/[a-z]',data): bad.append(f'{full}: a path from somebody\'s computer')
    elif not inside and name not in PICTURES and '/src/sprites/' not in name:
        bad.append(f'{full}: new picture. Only our own drawings may be here; add it to PICTURES if it is one')
files=subprocess.run(['git','ls-files','-co','--exclude-standard'],cwd=ROOT,capture_output=True,text=True,check=True).stdout.split('\n')
for f in filter(None,files):
    p=os.path.join(ROOT,f)
    if not os.path.isfile(p) or f=='scripts/check.py': continue
    if 'sapphire-look' in f: bad.append(f'{f}: Sapphire Look stays out of this repository')
    data=open(p,'rb').read();look(f,data)
    if f.endswith('.zip'):
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            for n in z.namelist(): look(n,z.read(n),f+' > ')
print('\n'.join(bad) or f'OK, {len(files)-1} files');sys.exit(bool(bad))
