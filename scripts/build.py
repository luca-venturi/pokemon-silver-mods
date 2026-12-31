#!/usr/bin/env python3
"""Packs mods into dist/, ready to import. usage: scripts/build.py [mod ...]  (default: all)
The zip is dist/<mod>.zip, without a version in its name, and replaces the older one.
The same input always gives the same zip."""
import json,os,sys,zipfile
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NEVER=('.gb','.gbc','.gba','.sav','.srm')
def build(name):
    src=f'{ROOT}/mods/{name}/src';man=json.load(open(src+'/manifest.json'))
    files={'README.md':f'{ROOT}/mods/{name}/README.md'}
    for d,_,fs in os.walk(src):
        for f in fs:
            p=os.path.join(d,f);files[os.path.relpath(p,src).replace(os.sep,'/')]=p
    bad=[f for f in files if f.lower().endswith(NEVER)]
    if bad: sys.exit(f'{name}: game files in src: {bad}')
    out=f'dist/{name}.zip'
    with zipfile.ZipFile(f'{ROOT}/{out}','w',zipfile.ZIP_DEFLATED) as z:
        for f in sorted(files):
            i=zipfile.ZipInfo(f,(2026,1,1,0,0,0));i.compress_type=zipfile.ZIP_DEFLATED;i.external_attr=0o644<<16
            z.writestr(i,open(files[f],'rb').read())
    print(out,man['version'],len(files),'files')
if __name__=='__main__':
    os.makedirs(ROOT+'/dist',exist_ok=True)
    # a mod without src/ is still being made
    for n in sys.argv[1:] or sorted(m for m in os.listdir(ROOT+'/mods') if os.path.isdir(f'{ROOT}/mods/{m}/src')): build(n.strip('/').split('/')[-1])
