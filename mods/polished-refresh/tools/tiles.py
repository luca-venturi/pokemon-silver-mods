# Draws blocks of Silver's tilesets, read from a pokegold checkout: POKEGOLD=/path/to/pokegold
import os
from PIL import Image, ImageDraw
G=os.environ['POKEGOLD'].rstrip('/')+'/'
def ts(n):
    im=Image.open(G+f'gfx/tilesets/{n}.png').convert('L')
    m='cave' if n=='dark_cave' else n
    b=open(G+f'data/tilesets/{m}_metatiles.bin','rb').read()
    out=[]
    for i in range(len(b)//16):
        o=Image.new('L',(32,32))
        for k in range(16):
            t=b[i*16+k]; 
            if t>=0x80: t-=0x20
            p=im.crop((t%16*8,t//16*8,t%16*8+8,t//16*8+8)); o.paste(p,(k%4*8,k//4*8))
        out.append(o)
    return out
def coll(n):
    m='cave' if n=='dark_cave' else n
    return [[x.strip() for x in l.split('tilecoll')[1].split(';')[0].split(',')] for l in open(G+f'data/tilesets/{m}_collision.asm') if 'tilecoll' in l]
def draw(blocks,w,n,ids=True,s=2,grid=True):
    T=ts(n);h=len(blocks)//w;im=Image.new('L',(w*32,h*32))
    for i,b in enumerate(blocks): im.paste(T[b],(i%w*32,i//w*32))
    im=im.resize((w*32*s,h*32*s),0).convert('RGB');d=ImageDraw.Draw(im)
    for i,b in enumerate(blocks):
        x,y=i%w*32*s,i//w*32*s
        if grid:d.rectangle((x,y,x+32*s,y+32*s),outline=(255,90,90))
        if ids:
            d.rectangle((x+1,y+1,x+14,y+11),fill=(255,255,0));d.text((x+2,y),f'{b:02x}',fill=(200,0,0))
    return im
