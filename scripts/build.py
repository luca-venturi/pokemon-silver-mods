#!/usr/bin/env python3
"""Packs mods into dist/, ready to import. usage: scripts/build.py [mod ...]  (default: all)
The version comes from src/manifest.json. An older zip of the same mod is removed.
The same input always gives the same zip."""
import json,os,re,sys,zipfile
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
    for f in os.listdir(ROOT+'/dist'):
        if re.fullmatch(re.escape(name)+r'-v[\d.]+\.zip',f): os.remove(f'{ROOT}/dist/{f}')
    out=f'dist/{name}-v{man["version"]}.zip'
    with zipfile.ZipFile(f'{ROOT}/{out}','w',zipfile.ZIP_DEFLATED) as z:
        for f in sorted(files):
            i=zipfile.ZipInfo(f,(2026,1,1,0,0,0));i.compress_type=zipfile.ZIP_DEFLATED;i.external_attr=0o644<<16
            z.writestr(i,open(files[f],'rb').read())
    print(out,len(files),'files')
if __name__=='__main__':
    os.makedirs(ROOT+'/dist',exist_ok=True)
    # a mod without src/ is still being made
    for n in sys.argv[1:] or sorted(m for m in os.listdir(ROOT+'/mods') if os.path.isdir(f'{ROOT}/mods/{m}/src')): build(n.strip('/').split('/')[-1])
