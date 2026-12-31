#!/usr/bin/env python3
"""Writes src/texts.lua: where the texts named in notelist.lua are in English Silver.
usage: tools/texts.py pokesilver.sym   (made by building github.com/pret/pokegold)"""
import os,re,sys
SRC=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'src')
sym=dict(reversed(l.split()) for l in open(sys.argv[1]) if re.match(r'\w\w:\w{4} \S+$',l))
names=[n for s in re.findall(r'^\s+\{ "([\w ]+)", "[^"]{17,}"',open(SRC+'/notelist.lua',encoding='utf-8').read(),re.M) for n in s.split()]
missing=[n for n in names if n not in sym]
if missing: sys.exit('not in the symbol file: '+' '.join(missing))
twice={n for n in names if names.count(n)>1}
if twice: sys.exit('in two notes: '+' '.join(twice))
with open(SRC+'/texts.lua','w') as f:
    f.write('-- Where the texts named in notelist.lua are in English Silver, as bank:address.\n-- Made by tools/texts.py.\nreturn {\n')
    for n in names: f.write(f'  {n} = "{sym[n].lower()}",\n')
    f.write('}\n')
print(len(names),'texts')
