# The plans of Viridian Forest, the dig under Cinnabar and the old lab, and what turns a plan into blocks.
FOREST='''
##GGG#############
##GGG####f...#####
##GGG###......####
##...s...####.####
##.##.######.....#
#f.##.f#####.###.#
#..###.##....###.#
#.####.####.####.#
#......#.f..#f...#
####.####.######.#
#f...#....###PPP.#
#.##.#.######PPP.#
#.#....###..#PPP.#
#.##.#.###.f#...f#
#.##.#.....######
#....##.####....##
#.#####.#f...##.##
#.#..f..####.##..#
#...####.....###.#
###.#f...###.....#
###.#.######.##f##
###......f.....###
#######.s#########
#######CC#########'''.strip().split('\n')
FOREST=[l.ljust(18,'#') for l in FOREST]
V1='''
##############
##r..###..R.##
##...###..D.##
##..R###r...##
##q..####..###
###.#####..###
###.#####..###
##r...##..R###
##.WW.##...###
##.WW......###
##q....#######
#####.########
#####.########
#####X########
##############'''.strip().split('\n')
V2='''
################
##r..R##r....R##
##.U..##.WWW..##
##...Q##.WWW..##
###.####q....Q##
###.#####.######
###.#####.######
##....r....WW.##
##.WW......WW.##
##.WW...Q....Q##
######..########
######..########
######.D########
################
################'''.strip().split('\n')
def cave(m):
    h,w=len(m),len(m[0]); g=lambda x,y: 0<=x<w and 0<=y<h and m[y][x]!='#'
    wa=lambda x,y: 0<=x<w and 0<=y<h and m[y][x]=='W'
    out=[]
    for y in range(h):
        for x in range(w):
            c=m[y][x]
            if c=='.':b=0x02
            elif c in 'rRqQ':b={'r':0x28,'R':0x2a,'q':0x29,'Q':0x2b}[c]
            elif c=='D':b=0x1f
            elif c=='U':b=0x1b
            elif c=='X':b=0x24
            elif c=='W':
                n,e,ww=not wa(x,y-1),not wa(x+1,y),not wa(x-1,y)
                b=0x3d if n and e else 0x3e if n and ww else 0x27 if n else 0x25 if e else 0x26 if ww else 0x0f
            else:
                N,S,E,W=g(x,y-1),g(x,y+1),g(x+1,y),g(x-1,y)
                if N and m[y-1][x]=='X': b=0x23
                elif N and S or E and W: raise SystemExit(('thin wall',x,y))
                elif N: b=0x04 if W else 0x06 if E else 0x05
                elif S: b=0x0c if W else 0x0e if E else 0x0d
                elif W: b=0x08
                elif E: b=0x0a
                elif g(x+1,y+1): b=0x10
                elif g(x-1,y+1): b=0x11
                else: b=0x09
            out.append(b)
    return w,h,out
def forest(m):
    h,w=len(m),len(m[0]); out=[]
    gate=[[0x1d,0x1e,0x1f],[0x21,0x22,0x23],[0x24,0x26,0x27]]
    wt=lambda x,y:m[y][x]=='P'
    for y in range(h):
        for x in range(w):
            c=m[y][x]
            if c=='G': b=gate[y][x-2]
            elif c=='P':
                n,e,ww=not wt(x,y-1),not wt(x+1,y),not wt(x-1,y)
                b=0x07 if n and ww else 0x0d if n and e else 0x03 if n else 0x0a if ww else 0x0b if e else 0x02
            else: b={'#':5,'.':1,'f':4,'C':0x80,'s':0x13}[c]
            out.append(b)
    return w,h,out
LAB=[
 [0x3c,0x36,0x06,0x06,0x36,0x02,0x02,0x36,0x06,0x06,0x36,0x3d],
 [0x22,0x08,0x07,0x07,0x07,0x12,0x13,0x07,0x07,0x07,0x29,0x37],
 [0x22,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x37],
 [0x3c,0x36,0x36,0x36,0x36,0x07,0x36,0x36,0x36,0x36,0x36,0x3d],
 [0x22,0x07,0x07,0x07,0x07,0x07,0x07,0x08,0x29,0x08,0x07,0x37],
 [0x22,0x07,0x10,0x11,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x37],
 [0x22,0x07,0x14,0x15,0x07,0x07,0x07,0x06,0x06,0x06,0x07,0x37],
 [0x22,0x04,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x07,0x37],
 [0x3e]+[0x34]*10+[0x3f]]
MAPS={'VIRIDIAN_FOREST':('forest',*forest(FOREST)),'CINNABAR_VOLCANO_1F':('cave',*cave(V1)),
 'CINNABAR_VOLCANO_B1F':('cave',*cave(V2)),'CINNABAR_OLD_LAB':('facility',12,9,sum(LAB,[]))}
