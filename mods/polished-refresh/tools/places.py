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
# SHAMOUTI ISLAND. The first twelve columns are the island as it was in 1.0, so that nobody who saved there
# wakes up in a wall; the town to the east of them came with 1.3.
raw('LAIRS_SHAMOUTI_ISLAND','johto','''
71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71 71
71 71 6f 72 73 72 72 72 72 72 72 72 72 72 72 72 72 72 72 72
71 71 69 01 01 01 5c 5d 01 01 35 35 35 01 01 01 01 01 01 05
6c 72 6d 01 04 01 05 05 01 01 01 35 01 18 19 01 18 19 01 05
01 01 01 01 01 01 01 01 04 01 01 01 01 1a 11 78 1a 1b 01 05
01 01 14 15 01 01 78 01 14 15 01 01 01 01 01 01 01 01 01 01
01 01 01 01 01 01 01 01 01 01 01 01 01 01 01 01 01 01 01 01
35 35 01 04 14 15 01 01 04 01 35 35 01 14 15 78 18 19 01 05
35 35 01 01 01 01 01 01 01 01 35 35 01 01 01 01 1a 17 01 05
35 35 35 01 01 01 01 01 35 35 35 35 35 01 01 01 01 01 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35''')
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
71 6f 73 72 72 72 72 72 72 72 73 72 72 72 72 72 72 72 73 72 6e 71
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
# The rest of SHAMOUTI ISLAND, VALENCIA ISLAND and NAVEL ROCK, from 1.3.
raw('LAIRS_BEAUTIFUL_BEACH','johto','''
71 71 71 71 71 71 71 71 71 71 71 71 71 71 71
72 72 72 72 72 72 72 72 72 72 72 73 72 72 72
05 05 01 01 01 04 04 05 05 01 01 01 01 01 35
05 01 01 04 04 04 01 01 01 01 14 15 01 01 35
05 01 01 04 04 01 01 01 01 01 01 01 01 35 35
01 01 01 01 01 01 01 01 01 01 01 01 35 35 35
01 01 01 01 01 01 01 01 01 01 01 35 35 35 35
05 01 01 01 01 01 01 01 01 35 35 35 35 35 35
05 05 01 01 01 01 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35''')
cave('LAIRS_SHAMOUTI_TUNNEL','''
####################
##r......R##r....R##
##........##......##
##...##...........##
##...##....##.....##
##q.......Q##q...Q##
###.############.###
###X############X###
####################''')
raw('LAIRS_WARM_BEACH','johto','''
71 71 71 71 71 71 71 71 71 71 71 71
72 72 72 73 72 72 72 72 72 72 72 72
05 01 01 01 01 01 14 15 01 01 01 05
05 01 01 01 01 01 01 01 01 04 04 05
05 01 03 01 01 01 01 01 01 04 04 05
35 01 01 01 01 01 01 01 01 01 35 35
35 35 01 01 01 01 01 01 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35''')
raw('LAIRS_ROCKY_BEACH','johto','''
71 71 71 71 71 71 71 71 71 71 71 71
72 72 72 72 72 72 72 72 72 72 72 72
35 35 01 01 01 04 04 01 01 01 05 05
35 01 01 01 04 04 04 01 01 01 01 05
35 01 01 01 01 01 01 01 01 01 01 01
35 35 01 01 01 14 15 01 01 01 01 01
35 35 01 01 01 01 01 01 01 01 01 01
35 35 35 01 01 01 01 01 01 35 35 35
35 35 35 35 01 01 01 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35''')
raw('LAIRS_SHAMOUTI_COAST','johto','''
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 6a 70 6b 35 35 35 35 35 35 35 35 35 35 35 35 6a 70 6b 35
35 6c 73 6d 35 35 35 35 35 35 35 35 35 35 35 35 6c 73 6d 35
35 01 01 01 35 35 35 35 35 35 35 35 35 35 35 35 01 01 01 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 6a 70 6b 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 6c 73 6d 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 01 01 01 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35 35''')
cave('LAIRS_FIRE_ISLE','''
############
##r......R##
##........##
##...##...##
##...##...##
##q......Q##
#####.######
#####X######
############''')
ice('LAIRS_ICE_ISLE','''
###########
#a.......c#
#.........#
#.iiiiiii.#
#.iii.iii.#
#.iiiiiii.#
#.ii.iiii.#
#b...X...d#
###########''')
cave('LAIRS_LIGHTNING_ISLE','''
################
##r....R##r...R#
##......##.....#
##..##.........#
##..##..##.....#
##q....Q##q...Q#
####.###########
####X###########
################''')
raw('LAIRS_VALENCIA_ISLAND','johto','''
35 35 35 35 35 35 35 35 35 35 35 35 35 35
35 35 05 05 05 05 05 05 05 05 05 35 35 35
35 05 05 01 18 19 01 01 04 04 05 05 35 35
35 05 01 01 1a 11 78 01 04 04 04 05 35 35
35 05 01 01 01 01 01 01 01 04 04 05 35 35
35 01 01 14 15 01 01 01 01 01 01 01 35 35
35 01 01 01 01 01 01 14 15 01 01 01 35 35
35 35 01 03 03 01 01 01 01 01 01 35 35 35
35 35 01 01 01 01 78 01 01 01 35 35 35 35
35 35 35 35 01 01 01 01 35 35 35 35 35 35
35 35 35 35 35 01 01 35 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35 35 35''')
raw('LAIRS_NAVEL_ROCK','johto','''
35 35 35 35 35 35 35 35 35 35 35 35
35 35 6a 70 70 70 70 70 70 6b 35 35
35 35 68 71 71 71 71 71 71 69 35 35
35 35 68 71 71 71 71 71 71 69 35 35
35 35 6c 72 72 73 72 72 72 6d 35 35
35 35 01 01 01 01 01 01 01 01 35 35
35 35 35 01 01 01 01 01 01 35 35 35
35 35 35 35 01 01 01 35 35 35 35 35
35 35 35 35 35 01 35 35 35 35 35 35
35 35 35 35 35 35 35 35 35 35 35 35''')
cave('LAIRS_NAVEL_CAVE','''
####################
##r....R####r....R##
##.U....####......##
##......####..WW..##
##q....Q####..WW..##
###..#######q....Q##
###..#########..####
##r....R######..####
##..........r....R##
##..##...........###
##q.##.Q####q....Q##
######.#############
######X#############
####################'''.replace('##..##...........###','##..##............##'))
raw('LAIRS_NAVEL_PEAK','kanto','''
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f
0f 3e 3f 3f 3f 3f 3f 3f 3f 3f 3b 0f
0f 28 3e 3f 3b 2c 2c 2c 2c 2c 29 0f
0f 28 24 06 25 2c 2c 2c 2c 2c 29 0f
0f 28 2c 2c 2c 2c 2c 2c 2c 2c 29 0f
0f 28 2c 2c 2c 2c 2c 2c 2c 2c 29 0f
0f 28 2c 2c 2c 2c 2c 2c 2c 2c 29 0f
0f 24 57 57 57 57 57 57 57 57 25 0f
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f''')
# from 1.4: the museum of PEWTER, two floors of SILPH CO., the SAFARI ZONE and the old hideout under CELADON
raw('LAIRS_PEWTER_MUSEUM_1F','facility','''
01 02 01 02 01 01 08 01 1d 01
07 07 07 07 07 07 07 07 07 0e
07 2d 2d 07 07 10 11 07 07 0e
0d 07 07 07 07 14 15 07 07 0e
0d 07 07 0c 07 07 07 07 07 0e''')
raw('LAIRS_PEWTER_MUSEUM_2F','facility','''
01 02 01 06 06 01 02 01 01 01
07 07 07 07 07 07 07 07 07 04
07 07 2d 2d 07 07 07 07 07 0e
0d 07 07 07 07 10 11 07 07 0e
0d 07 07 07 07 14 15 07 07 0e''')
raw('LAIRS_SILPH_2F','facility','''
01 08 01 06 01 01 1d 01
07 07 07 07 07 07 07 04
10 11 07 07 2d 2d 07 0e
14 15 07 07 07 10 11 0e
0d 07 07 07 07 14 15 0e''')
raw('LAIRS_SILPH_3F','facility','''
35 35 1e 01 08 01 01 01
34 34 3f 07 07 07 07 04
07 07 07 07 2d 2d 07 0e
0d 07 10 11 07 07 07 0e
0d 07 14 15 07 07 07 0e''')
raw('LAIRS_SAFARI_HUB','kanto','''
0f 0f 0f 0f 0f 01 01 0f 0f 0f 0f 0f
0f 0b 0b 0b 01 01 01 01 0b 0b 0b 0f
0f 0b 0b 01 01 1d 1e 01 0b 0b 0b 0f
0f 01 01 01 01 65 64 01 01 01 0b 0f
01 01 74 01 01 01 01 01 01 74 01 01
01 01 01 01 02 03 08 01 01 01 01 01
0f 0b 0b 01 01 01 01 01 0b 0b 0b 0f
0f 0b 0b 0b 01 01 01 0b 0b 0b 0b 0f
0f 0f 0b 0b 01 01 08 01 0b 0b 0f 0f
0f 0f 0f 0f 0f 04 0f 0f 0f 0f 0f 0f''')
raw('LAIRS_SAFARI_NORTH','kanto','''
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f
0f 0b 0b 0b 01 01 1d 1f 1f 1e 0b 0f
0f 0b 0b 0b 01 01 65 43 43 64 0b 0f
0f 01 01 01 01 0b 0b 01 01 01 0b 0f
0f 01 0f 0f 01 0b 0b 01 0f 01 01 0f
0f 01 0b 0b 01 01 01 01 0f 0b 0b 0f
0f 0b 0b 0b 0b 01 01 0b 0b 0b 0b 0f
0f 0b 0b 0f 0f 01 01 0f 0b 0b 0b 0f
0f 0f 0b 0b 01 01 01 01 0b 0b 0f 0f
0f 0f 0f 0f 0f 01 01 0f 0f 0f 0f 0f''')
raw('LAIRS_SAFARI_EAST','kanto','''
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f
0f 0b 0b 0b 0b 01 01 0b 0b 0b 0b 0f
0f 0b 0b 01 01 01 01 01 0b 0b 0b 0f
0f 0f 01 01 0b 0b 0b 01 01 0f 0b 0f
01 01 01 01 0b 0b 0b 01 01 01 01 0f
01 01 01 0f 0f 01 01 01 0b 0b 01 0f
0f 0b 01 01 01 01 0b 0b 0b 0b 01 0f
0f 0b 0b 0b 01 01 0b 0b 1d 1e 01 0f
0f 0f 0b 0b 0b 01 01 01 65 64 0f 0f
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f''')
raw('LAIRS_SAFARI_WEST','kanto','''
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f
0f 02 03 01 0f 0b 0b 0b 0b 0b 0b 0f
0f 01 01 01 0f 0b 0b 01 01 0b 0b 0f
0f 0f 0f 01 0f 0f 01 01 01 01 0f 0f
0f 0b 0b 01 01 01 01 0b 0b 01 01 01
0f 0b 0b 0b 0b 01 01 0b 0b 01 01 01
0f 1d 1e 0b 0b 01 01 01 01 01 0b 0f
0f 65 64 01 01 01 0f 0f 0b 0b 0b 0f
0f 0f 01 01 0b 0b 0b 0f 0b 0b 0f 0f
0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f 0f''')
raw('LAIRS_HIDEOUT_B1F','facility','''
3c 36 36 36 02 02 36 36 36 3d
22 05 07 07 07 07 07 07 0e 37
22 07 07 10 11 07 07 07 07 37
22 07 07 14 15 07 07 07 07 37
3c 36 36 36 36 07 36 36 36 3d
22 07 07 07 07 07 07 07 07 37
22 0d 07 07 07 07 07 07 04 37
3e 34 34 34 34 34 34 34 34 3f''')
raw('LAIRS_HIDEOUT_B2F','facility','''
3c 36 02 02 36 36 36 06 06 3d
22 04 07 07 07 07 07 07 07 37
22 07 07 07 07 07 07 07 07 37
22 0d 07 07 10 11 07 07 0e 37
22 0d 07 07 14 15 07 07 0e 37
22 07 07 07 07 07 07 07 07 37
22 07 07 07 07 07 07 07 05 37
3e 34 34 34 34 34 34 34 34 3f''')
raw('LAIRS_HIDEOUT_B3F','facility','''
3c 36 36 06 06 36 02 02 36 3d
22 05 07 07 02 07 07 07 04 37
22 07 07 07 02 07 07 07 07 37
22 07 10 11 02 07 07 07 07 37
22 07 14 15 02 07 07 07 07 37
22 07 07 07 07 07 07 07 07 37
22 0d 07 07 07 07 07 07 0e 37
3e 34 34 34 34 34 34 34 34 3f''')
raw('LAIRS_HIDEOUT_B4F','facility','''
3c 36 02 36 36 36 36 02 36 3d
22 07 07 07 07 07 07 07 05 37
22 07 1b 1b 1b 1b 1b 1b 07 37
22 07 1b 30 30 30 30 1b 07 37
22 07 1b 30 30 30 30 1b 07 37
22 07 1b 1b 1b 1b 1b 1b 07 37
22 0d 07 07 07 07 07 07 0e 37
3e 34 34 34 34 34 34 34 34 3f''')

# ---- 1.5: GOLDENROD HARBOR, the MAGNET TUNNEL and CHERRYGROVE BAY ----
def harbor():
    W=0x0a; g=[[W]*22 for _ in range(18)]
    for x in range(1,21): g[0][x]=0x24
    g[0][0]=0x22; g[0][21]=0x23
    for y in range(1,18): g[y][0]=0x02
    for y in range(1,5): g[y][21]=0x03
    g[1][15]=0x0e
    for y in range(2,5): g[y][14],g[y][15],g[y][16]=0x0b,0x26,0x09      # the north pier
    for x in range(11,22): g[5][x]=0x0c
    g[5][15]=0x26
    for y in range(6,11):
        g[y][11]=0x13
        for x in range(12,22): g[y][x]=0x26
    for x in range(3,11): g[7][x]=0x0e; g[8][x]=0x26                      # the long pier
    g[8][11]=0x26
    for x in range(12,22): g[11][x]=0x06
    g[11][13],g[11][14]=0x20,0x05                                         # down to the boat
    for y in (12,13): g[y][13],g[y][14]=0x13,0x09
    g[14][11:16]=[0x0e,0x0e,0x17,0x0d,0x0e]
    g[15][12:16]=[0x18,0x19,0x1a,0x1b]; g[16][12:16]=[0x1c,0x1d,0x1e,0x1f]
    g[7][20]=0x32                                                          # a capstan with a notice
    for y in (6,7):
        for x in (17,18,19): g[y][x]=0x31                                  # the market square
    g[3][4],g[3][5]=0x31,0x31                                              # a mooring platform out in the water
    P['LAIRS_GOLDENROD_HARBOR']=('port',22,18,sum(g,[]))
harbor()
def sea(n,t):
    """A coast in the johto tileset: ~ water with its own shores, . sand, , ground, g tall grass, T trees, R rock,
    B/b water with buoys on the right/left, two hex digits in brackets for anything else."""
    rows=[]
    for l in S(t):
        row=[];i=0
        while i<len(l):
            if l[i]=='[': row.append(int(l[i+1:i+3],16)); i+=4
            else: row.append(l[i]); i+=1
        rows.append(row)
    h,w=len(rows),len(rows[0]); assert all(len(q)==w for q in rows),(n,[len(q) for q in rows])
    wet=lambda x,y: not (0<=x<w and 0<=y<h) or rows[y][x] in ('~','B','b')
    out=[]
    for y in range(h):
        for x in range(w):
            c=rows[y][x]
            if isinstance(c,int): b=c
            elif c=='~':
                N,W_,E=not wet(x,y-1),not wet(x-1,y),not wet(x+1,y)
                b=0x54 if N and W_ else 0x55 if N and E else 0x76 if N else 0x58 if W_ else 0x59 if E else 0x35
            else: b={'.':1,',':2,'g':3,'T':5,'R':0x0a,'B':0x36,'b':0x34}[c]
            out.append(b)
    P[n]=('johto',w,h,out)
sea('LAIRS_CHERRYGROVE_BAY','''
TTTTTTTTTTTTTTT
TTT,,ggTT.,.TTT
TT,,ggg,.....TT
TT,.gg,.[45]....TT
TT......~~~..TT
T....~~~~~~~~~~
~~~~~~~~~~~~~~~
R~~~~~~~~~~~~RR
~~~~~~~~~~~~~~B
~~~~~~R~~~~~~~B
~~~~~~~~~~~~~~B
~~~~~~~~~~~R~~B
~~~~~~~~~~~~~~B
~~~~[6a][70][70][70][70][6b]~~~~B
~~~~[68][71][71][71][71][69]~~~~B
~~~~[6c][72][73][72][72][6d]~~~~B
~~~..,[67],.,..~~B
~~~.,g,,.,g.~~B
~~~~.gg,..,~~~B
~~R~~...~~~~~RB
~~~~~~~~~~~~~~B
~~~~~~~~~~~~~~B
~R~~~~~~~~~~~~B
~~~~~~~~~R~~~~B
~~~~~~~~~~~~~~B
~~~~~~~~~~~~~~B''')
cave('LAIRS_BAY_HOLLOW','''
############
##r......R##
##...WW...##
##...WW...##
##q......Q##
#####.######
#####X######
############''')
raw('LAIRS_MAGNET_WEST','johto_modern','''
69 05 05 05 05 05 05 05 05
69 05 05 05 05 05 05 05 05
69 05 05 05 05 05 05 05 05
69 05 05 05 05 05 05 05 05
6d 05 05 05 05 05 05 05 05
49 49 49 49 49 49 49 49 49
7e 7e 7e 7e 7e 7e 7e 7e 7e
41 41 41 41 41 41 41 05 05
06 06 06 06 06 01 02 05 05
70 6b 01 06 01 02 03 03 05
71 69 02 06 02 03 03 03 05
71 69 01 06 6a 70 70 6b 05
71 69 01 06 6c 73 72 6d 05
71 69 02 01 01 01 02 03 05
71 69 03 03 02 45 02 03 05
71 69 03 03 03 02 03 03 05
72 6d 05 05 05 05 05 05 05''')
cave('LAIRS_MAGNET_TUNNEL','''
#######################
#####r...R#####r....R##
#####.....#####......##
#####q...Q#####q....Q##
#######.#########.#####
#######.#########.#####
#######.#########.#####
#####r.....R##r.....R##
#####................##
#####.....Q###q.....Q##
####..#########.#######
#####.#########.#######
#####.####r.....R##r.R#
####r..R##............#
####....##q.....Q##...#
####q..Q###########q.Q#
#####X##############X##
#######################''')
raw('LAIRS_MAGNET_EAST','johto','''
05 05 05 05 05 05 05 05 05 0a
05 05 05 05 05 05 05 05 54 76
05 6a 70 70 6b 05 03 03 58 35
05 68 71 71 69 03 03 02 05 05
05 6c 73 72 6d 02 02 01 05 05
05 01 01 01 01 01 01 01 01 01
05 02 03 03 02 45 02 03 03 05
05 03 03 03 02 02 03 03 03 05
05 05 03 03 03 02 02 03 05 05
05 05 05 05 05 05 05 05 05 05''')
# ---- from 1.6: the Rugged Road, Snowtop Mountain, the Sinjoh Ruins and the Embedded Tower
def snow(n,t):
    """Ice and snow in the ice_path tileset: # boulders, . grey ground, _ snow, i ice, X way out at the bottom,
    C a cave mouth, U/D ladders, a b c d ground with one rock."""
    m=S(t); h,w=len(m),len(m[0]); out=[]
    for y in range(h):
        assert len(m[y])==w,(n,y,len(m[y]))
        for x in range(w): out.append({'#':0x19,'.':0x02,'_':0x09,'i':0x1f,'X':0x29,'C':0x13,'D':0x07,'U':0x03,'a':0x20,'b':0x21,'c':0x22,'d':0x23}[m[y][x]])
    P[n]=('ice_path',w,h,out)
sea('LAIRS_RUGGED_SOUTH','''
RRRRRRR...RRRRRRR
RR..g......gg..RR
RR.gg.RRRR.gg..RR
RR.....RR......RR
RRRR.......RRR.RR
R....RRR..RRR...R
R.gg..RR........R
R.gg......RR.gg.R
RRR..RR...RR.gg.R
RR...RR.........R
RR.......RRRR..RR
R..gg..RRRR....RR
R..gg.........RRR
RR....RR..gg...RR
RRR...RR..gg...RR
RR.............RR
RRR....,,[47]...RRRR
RRRRRR.,,.RRRRRRR
RRRRRRR[0c][0d]RRRRRRRR''')
sea('LAIRS_RUGGED_NORTH','''
RRRRRRRRRRRRRRRRR
RRRR[6a][70][6b]RRRRRRRRRR
RR..[6c][73][6d]...gg...RR
R..........gg...R
R.RR...RR.......R
R.RR.g.RR..RR.,.R
R....g.....RR...R
RR.....RR......RR
RRRRRRR...RRRRRRR''')
snow('LAIRS_SNOWTOP_INSIDE','''
##################
####...........U.#
####.a.......b...#
##########.#######
#####iiiiiii######
######iiiiiii#####
#####iiiiii#i#####
#####ii#iiiii#####
#####iiiii#ii#####
#####iiiiiiii#####
###..........c..##
###.####..####..##
#...####..####...#
#.d.#........#.a.#
#...#........#...#
#####..X.....#####
##################''')
snow('LAIRS_SNOWTOP_SUMMIT','''
################
################
###C######C#####
##____________##
##__a_____ii__##
#_________ii___#
#___ii_________#
#___ii____b____#
#______________#
##____##______##
##____##___c__##
###__________###
###__________###
####________####
#####______#####
################
################''')
snow('LAIRS_SINJOH_RUINS','''
#########
###C#####
#_______#
#_#___#_#
#___i___#
#_#_i_#_#
#_______#
#_#___#C#
#_______#
##_____##
#########''')
raw('LAIRS_MYSTRI_STAGE','tower','''
04 05 22 05 21 05 06
08 09 09 09 09 09 0a
08 1a 09 09 09 19 0a
08 09 09 09 09 09 0a
08 1a 09 09 09 19 0a
08 09 09 09 09 09 0a
08 1a 09 09 09 19 0a
08 09 09 09 09 09 0a
08 09 09 09 09 09 0a
05 05 22 26 21 05 05''')
raw('LAIRS_EMBEDDED_TOWER','tower','''
04 05 22 05 21 05 06
08 09 09 09 09 09 0a
08 09 1a 09 19 09 0a
08 09 09 09 09 09 0a
08 1a 09 09 09 19 0a
08 09 09 09 09 09 0a
08 09 1a 09 19 09 0a
08 09 09 09 09 09 0a
08 1a 09 09 09 19 0a
08 09 09 09 09 09 0a
08 09 09 09 09 09 0a
05 05 22 26 21 05 05''')
# 1.7: Celadon University (mansion tileset: 03 carpet, 04 wall, 17 wall with a door in its top-right cell,
# 06 stairs in the top-right cell, 0e exit mat, 2b bookshelves, 10 table, 08 white wall, 11/12/18 furniture).
raw('LAIRS_UNI_1F','mansion','''
00 00 00 00 00 00 04 17 04 00 00 00 00 00 00
00 00 00 00 00 00 03 03 03 00 00 00 00 00 00
04 17 04 04 17 04 03 03 03 04 17 04 04 17 04
03 03 03 03 03 03 03 03 03 03 03 03 03 03 03
03 03 10 03 03 03 03 03 03 03 03 03 10 03 03
03 03 03 03 03 03 03 03 03 03 03 03 03 03 03
04 17 04 04 03 03 03 03 03 03 17 04 06 2b 04
03 03 03 03 03 03 03 03 03 03 03 03 03 03 03
03 03 10 03 03 03 03 03 03 03 03 03 10 03 03
03 03 03 03 03 03 03 0e 03 03 03 03 03 03 03''')
raw('LAIRS_UNI_2F','mansion','''
04 04 04 17 04 04 17 04 04 04 17 04 04
03 03 03 03 03 03 03 03 03 03 03 03 03
03 03 03 03 03 03 03 03 03 03 03 03 03
03 03 03 03 03 03 03 03 03 03 03 03 03
04 17 04 17 04 03 03 03 04 17 04 06 04
03 03 03 03 03 03 03 03 03 03 03 03 03
03 03 03 03 03 03 10 03 03 03 03 03 03''')
raw('LAIRS_UNI_LIBRARY_1F','mansion','''
04 04 04 06 04 04 04
2b 2b 2b 03 03 2b 2b
03 03 03 03 03 03 03
2b 2b 2b 03 03 10 03
03 03 03 03 03 03 03
03 03 03 0e 03 03 03''')
raw('LAIRS_UNI_LIBRARY_2F','mansion','''
04 04 04 06 04 04 04
2b 2b 2b 03 2b 2b 2b
03 03 03 03 03 03 03
10 03 10 03 2b 2b 2b
03 03 03 03 03 03 03
10 03 10 03 03 03 03''')
raw('LAIRS_UNI_PRINCIPAL','mansion','''
18 08 11
03 03 03
03 03 03
03 0e 03''')
raw('LAIRS_UNI_WESTWOOD','mansion','''
11 08 2b
03 03 03
03 0e 03''')
raw('LAIRS_UNI_WILLOW','mansion','''
08 2b 12
03 03 03
03 0e 03''')
raw('LAIRS_UNI_NURSE','mansion','''
08 08 11 08
03 03 03 03
03 0e 03 03''')
raw('LAIRS_UNI_LOUNGE','mansion','''
08 08 08 11
03 03 03 03
03 10 10 03
03 03 03 03
03 10 03 2b
03 03 0e 03''')
raw('LAIRS_UNI_CAFETERIA','mansion','''
08 08 08 08 08 08 08 08
03 10 03 10 10 03 10 03
03 03 03 03 03 03 03 03
03 10 03 10 03 03 0e 03''')
raw('LAIRS_UNI_TEST','mansion','''
08 12 2b 2b
03 03 03 03
10 03 03 10
03 03 03 03
10 03 03 10
03 0e 03 03''')
# Battle Tower. Outside in the johto tileset; inside in the pokecenter tileset: 04 floor, 13 wall, 0a/15 wall
# with a door in the top-right cell, 30 counter, 10/12 stairs in the bottom-left cell, 11+27 exit mat.
sea('LAIRS_TOWER_OUTSIDE','''
TTTT[08][09]TTTT
TTTT[7e][7f]TTTT
TT,,[7e][7f],,TT
T,,,[7e][7f],,,T
T,..[1a][11]..,T
T,....[47].,T
T,......,T
T,,....,,T
TT,....,TT
TT,,..,,TT
TTT,..,TTT
TTTT..TTTT
TTTT[0c][0d]TTTT''')
raw('LAIRS_TOWER_1F','pokecenter','''
13 13 13 13 13 0a 13 13 13 13 13
04 04 04 04 04 04 04 04 04 04 04
04 04 04 04 04 04 04 04 04 04 04
10 04 04 04 30 30 30 04 30 30 04
04 04 04 04 04 04 04 04 04 04 04
04 04 2d 04 04 04 04 04 2d 04 04
04 04 04 04 04 04 04 04 04 04 04
04 04 04 04 11 27 04 04 04 04 04''')
raw('LAIRS_TOWER_2F','pokecenter','''
13 13 08 13 13 13 13 13 08 13 13
12 04 04 04 04 04 04 04 04 04 04
04 04 2d 04 04 2e 2f 04 04 2d 04
04 04 04 04 04 04 04 04 04 04 04
04 04 2d 04 04 04 04 04 2d 04 04''')
raw('LAIRS_TOWER_HALLWAY','pokecenter','''
13 13 0a 0a 0a 15 0a 0a 13 13 13
04 04 04 04 04 04 04 04 04 04 04''')
# Battle Factory in the facility tileset: 07 floor, 01 wall, 1d stairs in the top-right cell, 31 counter,
# 0c exit mat, 02 machines, 0d/0e plants.
raw('LAIRS_FACTORY_1F','facility','''
01 01 01 01 01 01 1d 01 01 01 01 01 01
07 07 07 07 07 07 07 07 07 07 07 07 07
0d 07 07 07 07 31 31 31 07 31 31 07 0e
07 07 07 07 07 07 07 07 07 07 07 07 07
07 07 07 07 07 07 07 07 07 07 07 07 07
07 07 07 07 07 07 0c 07 07 07 07 07 07''')
raw('LAIRS_FACTORY_HALLWAY','facility','''
01 01 1d 01 01
02 07 07 07 02
07 07 07 07 07
02 07 07 07 02
07 07 07 07 07
02 07 07 07 02
07 07 0c 07 07''')
P.update(land.MAPS)
FREE={'FLOOR','WATER','LADDER','WARP_CARPET_DOWN','DOOR','CAVE','STAIRCASE','ICE','TALL_GRASS'}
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
        m=grid(n); sp=[(x,y,m[y][x]) for y in range(h*2) for x in range(w*2) if m[y][x] in SPECIAL and not (t=='port' and m[y][x]=='LADDER')]
        fl=[(x,y) for y in range(h*2) for x in range(w*2) if m[y][x] in FREE]
        best=walk(n,(sp[0][0],sp[0][1])) if sp else walk(n,fl[len(fl)//2])
        print(n,w,h,t,'warps',[(x,y,k[:4],'' if (x,y) in best else 'UNREACHED') for x,y,k in sp],'reach',len(best),'/',len(fl))
