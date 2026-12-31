# Plans of the places of the legendaries. Writes src/land.lua for all new places and checks that every
# door in them can be reached. usage: POKEGOLD=/path/to/pokegold tools/places.py [folder for pictures]
import os, sys
import tiles as r, dig as land
S=lambda t:[l for l in t.strip('\n').split('\n')]
P={}
def cave(n,t): P[n]=('cave',*land.cave(S(t)))
def forest(n,t):
    m=S(t); h,w=len(m),len(m[0]); g=[(x,y) for y in range(h) for x in range(w) if m[y][x]=='G']
    gx=min([x for x,_ in g],default=0); gy=min([y for _,y in g],default=0)
    gate=[[0x1d,0x1e,0x1f],[0x21,0x22,0x23],[0x24,0x26,0x27]]; out=[]
    wt=lambda x,y:m[y][x]=='P'
    SH={'1':SHR[0],'2':SHR[1],'3':SHR[2],'4':SHR[3]}
    for y in range(h):
        assert len(m[y])==w,(n,y)
        for x in range(w):
            c=m[y][x]
            if c=='G': b=gate[y-gy][x-gx]
            elif c in SH: b=SH[c]
            elif c=='P':
                N,E,W=not wt(x,y-1),not wt(x+1,y),not wt(x-1,y)
                b=0x07 if N and W else 0x0d if N and E else 0x03 if N else 0x0a if W else 0x0b if E else 0x02
            else: b={'#':5,'.':1,'f':4,'C':0x80,'s':0x13}[c]
            out.append(b)
    P[n]=('forest',w,h,out)
def ice(n,t):
    m=S(t); h,w=len(m),len(m[0]); out=[]
    for y in range(h):
        assert len(m[y])==w,(n,y)
        for x in range(w): out.append({'#':0x19,'.':0x02,'i':0x1f,'X':0x29,'D':0x07,'U':0x03,'a':0x20,'b':0x21,'c':0x22,'d':0x23}[m[y][x]])
    P[n]=('ice_path',w,h,out)
def raw(n,ts,t):
    m=[[int(v,16) for v in l.split()] for l in S(t)]; assert len({len(q) for q in m})==1,(n,[len(q) for q in m])
    P[n]=(ts,len(m[0]),len(m),sum(m,[]))
SHR=(1,1,1,1)
cave('LAIRS_ROCK_TUNNEL_2F','''
################
##...####r...R##
##.D.####..U..##
##...####.....##
##q..r##..R...##
###......######
'''.replace('###......######','####..########').replace('##q..r##..R...##','##q..R##..R..q##') if False else '''
################
##r..#####...R##
##.D.#####.U..##
##.........R..##
##q...........##
#####..#######
'''.replace('#####..#######','################'))
raw('LAIRS_ROCK_TUNNEL_ROOF','kanto','''
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f
0f 3e 3f 3f 3f 3f 3f 3f 3b 0f
0f 28 3e 3f 3b 2c 2c 2c 29 0f
0f 28 24 06 25 2c 2c 2c 29 0f
0f 28 2c 2c 2c 2c 2c 2c 29 0f
0f 28 2c 2c 2c 2c 2c 2c 29 0f
0f 24 57 57 57 57 57 57 25 0f
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f''')
ice('LAIRS_SEAFOAM_1F','''
###########
#a..#..d###
#.....#...#
#..#..#.D.#
#.b#..#..##
####..#..##
#d....#..##
#..X.....##
###########''')
ice('LAIRS_SEAFOAM_B1F','''
###########
#..U#a...c#
#...#..ii.#
#.b.#..ii.#
#.........#
##.d###..##
#..####..##
#.D.###.b##
###########''')
ice('LAIRS_SEAFOAM_B2F','''
###########
#a.....#..#
#.U.ii...c#
#...ii....#
#d..##..###
####a...###
####.D..###
###########''')
ice('LAIRS_SEAFOAM_LAIR','''
#############
#a.........c#
#...iiiii...#
#..ii...ii..#
#..i..a..i..#
#..ii...ii..#
#...ii.ii...#
#b.........d#
#####...#####
#####.U.#####
#############''')
cave('LAIRS_VOLCANO_1F','''
##############
##r...R#######
##.WW..####r.R##
'''.replace('\n','\n') if False else '''
################
##r....#####..R#
##.WW..#####.D.#
##.WW...........
'''if False else '''
################
##r...###r..R###
##.WW.###.D..###
##.WW.........##
##............##
##q..###.WWW..##
###..###.WWW.Q##
###..###......##
###.X###q....Q##
################''')
cave('LAIRS_VOLCANO_LAIR','''
################
##r..R##r....R##
##.U..##.WWWW.##
##....##.WWWW.##
##q......WWWW.##
#####.........##
#####.WWW..WWW##
#####.WWW..WWW##
#####q.......Q##
################''')
raw('LAIRS_MANSION_1F','facility','''
3c 36 36 06 06 36 3d
22 04 07 07 07 0d 37
22 08 07 07 07 07 37
22 07 07 10 11 07 37
22 0d 07 14 15 05 37
22 07 07 07 07 07 37
3e 34 34 0c 34 34 3f''')
raw('LAIRS_MANSION_B1F','facility','''
3c 36 02 02 02 36 06 36 3d
22 04 07 07 07 07 07 07 37
22 07 07 08 29 08 07 07 37
3c 36 36 36 36 07 36 36 3d
22 07 0d 07 07 07 07 07 37
22 07 10 11 07 07 08 07 37
22 07 14 15 07 07 07 0e 37
3e 34 34 34 34 34 34 34 3f''')
cave('LAIRS_CERULEAN_CAVE_1F','''
####################
##r..R####.....R####
##...#####.WW...####
##.U.#####.WW..R####
##....####.....#####
##q...####...#######
###..#####...#######
###..#####.....#####
##....####...U.#####
##.D..####q....#####
##...R#####X########
####################''')
cave('LAIRS_CERULEAN_CAVE_2F','''
################
##r....###...R##
##.D...###.WW.##
##.....###.WW.##
##..Q.........##
###...........##
###..#####....##
###..#####...Q##
##....####..D.##
##q...####....##
################''')
cave('LAIRS_CERULEAN_LAIR','''
################
##r.WWWWWWWW.R##
##..WWWWWWWW..##
##..WW....WW..##
##..WW....WW..##
##..WWW..WWW..##
##............##
##r..........R##
#####....#######
#####.U..#######
################''')
forest('LAIRS_NOISY_FOREST','''
##############
#.....GGG....#
#.PPP.GGG.##.#
#.PPP.GGG.##.#
#.###..f..##.#
#.....###....#
###f#.###.####
#f..#.....#f.#
#.#.###.#.#..#
#.#.....#....#
#.#####.###..#
#......s.....#
####.C.#######'''.replace('####.C.#######','#####C########'))
G=None
SHR=(0x20,0x04,0x04,0x01)
forest('LAIRS_SHRINE_RUINS','''
############
##f......f##
#....1....##
#..#...#..##
#.f......f##
#..#...#..##
#.........##
##f.....f.##
####...#####
####.C.#####'''.replace('####.C.#####','#####C######'))
raw('LAIRS_SHAMOUTI_ISLAND','johto','''
71 71 71 71 71 71 71 71 71 71 71 71
71 71 6f 72 73 72 72 72 6d 35 35 35
35 71 69 01 01 01 5c 5d 01 01 35 35
35 6f 6d 01 04 01 05 05 01 01 01 35
35 01 01 01 01 01 01 01 04 01 01 35
35 01 14 15 01 01 78 01 14 15 01 35
35 01 01 01 01 01 01 01 01 01 01 35
35 35 01 04 14 15 01 01 04 01 35 35
35 35 01 01 01 01 01 01 01 01 35 35
35 35 35 01 01 01 01 01 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35''')
raw('LAIRS_FARAWAY_ISLAND','johto','''
05 05 05 05 05 05 05 05 05 05
05 05 6f 72 73 72 6d 05 05 05
35 05 69 02 02 02 02 05 05 35
35 05 02 02 04 02 47 02 05 35
35 01 01 02 02 02 02 04 01 35
35 35 01 01 01 01 01 01 01 35
35 35 35 01 01 01 01 01 35 35
35 35 35 35 01 01 35 35 35 35
35 35 35 35 35 35 35 35 35 35''')
forest('LAIRS_FARAWAY_JUNGLE','''
##############
##f...##....##
#..#.....##.##
#.##.f##..#..#
#..#..##.f...#
##.....##.##.#
##.##.....##.#
#..##.##.....#
#f....##.##f.#
####.....#####
####.#C#.#####'''.replace('####.#C#.#####','######C#######'))
forest('X','#') ; del P['X']
cave('LAIRS_GIOVANNI_CAVE','''
##############
##r........R##
##..WW..WW..##
##..WW..WW..##
##..........##
##q........Q##
#####.X.######
##############''')
raw('LAIRS_PAST_LAB','facility','''
3c 36 06 06 36 02 02 36 06 06 36 3d
22 08 07 07 07 12 13 07 07 07 29 37
22 07 07 07 07 07 07 07 07 07 07 37
22 07 07 07 07 07 07 07 07 07 07 37
22 07 07 07 07 07 07 07 07 07 07 37
22 07 10 11 07 07 07 08 29 08 07 37
22 07 14 15 07 07 07 07 07 07 07 37
3e 34 34 34 34 34 34 34 34 34 34 3f''')
# Beyond CIANWOOD CITY: one cave with two ways through it, two routes and the forest of the PIKACHU.
cave('LAIRS_CLIFF_CAVE','''
####################
##r.....R#r....R####
##.......##......###
##..###..##......###
##..###..##..WW..###
##q.....Q##q....Q###
###.##.#####.##.####
###X##X#####X##X####
####################'''.replace('##r.....R#r....R####','##r.....R##r...R####'))
raw('LAIRS_ROUTE_47','johto','''
71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71
71 6f 73 72 72 72 72 72 72 72 72 72 72 72 72 72 72 72 73 72 6e 71
71 69 01 01 01 02 03 03 01 01 01 02 5d 02 01 01 01 02 01 01 68 71
71 69 01 05 01 01 03 03 02 01 05 01 01 01 03 03 01 01 01 47 68 71
71 69 35 35 01 01 01 02 01 01 01 01 05 01 03 03 02 35 35 35 68 71
71 69 35 35 35 35 01 01 01 35 35 35 35 01 01 01 35 35 35 35 68 71
71 69 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 68 71
71 69 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 68 71''')
raw('LAIRS_ROUTE_48','johto','''
05 05 05 05 05 05 05 05 05 05 68 71 69 05 05
05 05 05 05 14 15 05 05 05 05 6c 73 6d 05 05
05 02 02 03 01 01 02 02 05 02 01 01 01 02 05
05 02 03 03 02 01 02 5c 02 02 01 01 02 02 05
05 03 03 03 02 01 01 01 01 01 01 02 02 05 05
05 02 03 02 02 02 5d 02 02 03 03 03 02 02 05
05 02 02 04 02 02 02 02 47 03 03 03 02 04 05
05 05 05 02 02 04 05 05 05 02 02 02 05 05 05
05 05 05 05 05 05 05 05 05 05 05 05 05 05 05''')
forest('LAIRS_YELLOW_FOREST','''
####################
####...###....#f...#
#f.#.#.###.##.#.##.#
#..#.#.....##...##.#
#.##.####.####f.##.#
#......##.#PP#...#.#
####.#.##.#PP###.#.#
#f.#.#....#PP#f..#.#
#..#.####.##.#.###.#
#.##....#....#.#...#
#....##.####.#.#.###
##.####....#.....f.#
##.#..f###.####.##.#
#..##.####......##.#
#.###......####.f..#
#.....####.s.##.####
##########.f.#######
###########C########'''.replace('##########.f.#######','##########...#######'))
# The upper floor of the mansion, and LYRA's room.
raw('LAIRS_MANSION_2F','facility','''
3c 36 06 06 36 36 06 06 36 3d
22 07 05 07 07 07 08 07 0d 37
22 07 07 07 10 11 07 07 07 37
22 08 07 07 14 15 07 29 07 37
3c 36 36 07 36 36 36 36 07 3d
22 0d 07 07 07 07 07 07 07 37
22 07 07 08 29 08 07 07 0e 37
3e 34 34 34 34 34 34 34 34 3f''')
raw('LAIRS_LYRAS_ROOM','players_room','''
04 01 03 02
1d 05 05 05
20 05 07 05''')
# Under UNION CAVE: four chambers where the fossils lie.
cave('LAIRS_FOSSIL_DIG','''
######################
##r....R#####r.....R##
##.U....#####.......##
##......#####.......##
##q....Q#####q.....Q##
###..##########..#####
###..##########..#####
##r....R#####r.....R##
##..................##
##......#####.......##
##q....Q#####q.....Q##
######################''')
P.update(land.MAPS)
FREE={'FLOOR','LADDER','WARP_CARPET_DOWN','DOOR','CAVE','STAIRCASE','ICE','TALL_GRASS'}
def grid(n):
    t,w,h,b=P[n];C=r.coll(t)+[None]*200
    if t=='forest': C[0x80]=['FLOOR','FLOOR','WARP_CARPET_DOWN','WARP_CARPET_DOWN']
    return [[C[b[y//2*w+x//2]][y%2*2+x%2] for x in range(w*2)] for y in range(h*2)]
def walk(n,s,block=()):
    m=grid(n);H=len(m);W=len(m[0]);ok=lambda x,y:0<=x<W and 0<=y<H and (x,y) not in block and m[y][x] in FREE
    if not ok(*s): print('BAD START',n,s); return set()
    seen={s};q=[s];stop={s}
    for x,y in q:
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            a,b=x+dx,y+dy
            if not ok(a,b): continue
            while m[b][a]=='ICE' and ok(a+dx,b+dy): a+=dx;b+=dy
            if (a,b) not in seen: seen.add((a,b));q.append((a,b))
    return seen
SPECIAL={'LADDER','WARP_CARPET_DOWN','DOOR','CAVE','STAIRCASE'}
if __name__=='__main__':
    from PIL import ImageDraw
    out=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src','land.lua')
    with open(out,'w') as f:
        f.write('-- The ground of the new places, made from plans by tools/places.py.\nreturn {\n')
        for n,(t,w,h,b) in sorted(P.items()): f.write(f'  {n} = {{ width = {w}, height = {h}, blocks = {{ {", ".join(map(str,b))} }} }},\n')
        f.write('}\n')
    for n,(t,w,h,b) in P.items():
        if len(sys.argv)>1:
         im=r.draw([1 if t=='forest' and x==0x80 else x for x in b],w,t,ids=False,grid=False,s=1);d=ImageDraw.Draw(im)
         for x in range(w*2): d.text((x*16+1,0),str(x),fill=(255,0,0))
         for y in range(h*2): d.text((0,y*16+2),str(y),fill=(255,0,0))
         im.save(f'{sys.argv[1]}/{n}.png')
        m=grid(n); sp=[(x,y,m[y][x]) for y in range(h*2) for x in range(w*2) if m[y][x] in SPECIAL]
        fl=[(x,y) for y in range(h*2) for x in range(w*2) if m[y][x] in FREE]
        best=walk(n,(sp[0][0],sp[0][1])) if sp else walk(n,fl[len(fl)//2])
        print(n,w,h,t,'warps',[(x,y,k[:4],'' if (x,y) in best else 'UNREACHED') for x,y,k in sp],'reach',len(best),'/',len(fl))
