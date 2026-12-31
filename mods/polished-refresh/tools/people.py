# Draws the people Silver does not have: walking pictures (3 tones, 6 poses) and a battle portrait.
# usage: tools/people.py   writes src/art/*.png
import os
from PIL import Image, ImageDraw, ImageFilter
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src','art')
TONE={'.':255,'o':170,'x':85,'#':0}
def sheet(name,poses):
    im=Image.new('L',(16,96),255)
    for i,p in enumerate(poses):
        rows=p.strip('\n').split('\n'); assert len(rows)==16,(name,i,len(rows))
        for y,r in enumerate(rows):
            assert len(r)==16,(name,i,y,len(r))
            for x,c in enumerate(r): im.putpixel((x,i*16+y),TONE[c])
    im.save(f'{OUT}/{name}.png')
DOWN='''
.....######.....
...##oooooo##...
..#oooooooooo#..
..#oooooooooo#..
..#xxxxxxxxxx#..
.#oooooooooooo#.
.##############.
#xx#oooooooo#xx#
#xx#o#oooo#o#xx#
#xx#o#oooo#o#xx#
.##.#oooooo#.##.
...##xxxxxx##...
..#o#x#xx#x#o#..
..###xxxxxx###..
....#xx##xx#....
....####.###....'''
UP='''
.....######.....
...##oooooo##...
..#oooooooooo#..
..#oooooooooo#..
..#xxxxxxxxxx#..
.#oooooooooooo#.
.##############.
#xx#xxxxxxxx#xx#
#xx#xxxxxxxx#xx#
#xx##xxxxxx##xx#
.##.#oooooo#.##.
...##xxxxxx##...
..#o#xx##xx#o#..
..###xxxxxx###..
....#xx##xx#....
....####.###....'''
LEFT='''
.....######.....
...##oooooo##...
..#oooooooooo#..
..#oooooooooo#..
..#xxxxxxxxxx#..
.#ooooooooooo#..
.############...
..#ooooo#xxx##..
..#o#ooo##xxxx#.
..#o#oooo#xxxx#.
...#oooo#.#xx#..
....###xx#.##...
....#xo#x#......
....#x##x#......
....#xxxx#......
.....####.......'''
MAGNET='''
................
..###......###..
.#ooo#....#ooo#.
.#ooo#....#ooo#.
.#xxx#....#xxx#.
.#xxx#....#xxx#.
.#xxx######xxx#.
.#xxxxxxxxxxxx#.
..#xxxxxxxxxx#..
...##########...
.##############.
.#oooooooooooo#.
.#o##oooooo##o#.
.#oooooooooooo#.
.##############.
..##........##..
'''
# A magnet crane of the MAGNET TUNNEL: the same picture from every side.
sheet('magnet',[MAGNET]*6)
EGG='''
................
................
......####......
.....#oooo#.....
....#oooooo#....
....#ooxxoo#....
...#oooxxooo#...
...#oooooooo#...
...#oxxooooo#...
...#oxxoooxo#...
...#ooooooxo#...
....#oooooo#....
....#oooooo#....
.....######.....
................
................
'''
# The EGG on the MYSTRI STAGE.
sheet('egg',[EGG]*6)
def lift(p,feet):
    r=p.strip('\n').split('\n'); return '\n'.join(r[:14]+feet)
sheet('lyra',[DOWN,UP,LEFT,
  lift(DOWN,['....#xx#xxx#....','....###.###.....']),
  lift(UP,['....#xx#xxx#....','....###.###.....']),
  lift(LEFT,['...#xx##xx#.....','...###..###.....'])])
# YELLOW: a wide straw hat and a pony tail
YD='''
.....######.....
....#oooooo#....
...#oooooooo#...
..#xxxxxxxxxx#..
.#oooooooooooo#.
#oooooooooooooo#
.##############.
...#xoooooox#...
...#o#oooo#o#...
...#o#oooo#o#...
....#oooooo#....
...##xxxxxx##...
..#o#xxxxxx#o#..
..###xxxxxx###..
....#oo##oo#....
....####.###....'''
YU='''
.....######.....
....#oooooo#....
...#oooooooo#...
..#xxxxxxxxxx#..
.#oooooooooooo#.
#oooooooooooooo#
.##############.
...#xxxxxxxx#...
...#xxx##xxx#...
....#x#xx#x#....
....##xxxx##....
...##x#xx#x##...
..#o#x#xx#x#o#..
..###xx##xx###..
....#oo##oo#....
....####.###....'''
YL='''
.....######.....
....#oooooo#....
...#oooooooo#...
..#xxxxxxxxxx#..
.#oooooooooooo#.
#ooooooooooooo#.
.#############..
..#ooooo#xxx#...
..#o#ooo##xxx#..
..#o#oooo#xx#x#.
...#oooo##.#x#..
....###xx#.#x#..
....#xo#x#..#...
....#x##x#......
....#oooo#......
.....####.......'''
sheet('yellow',[YD,YU,YL,
  lift(YD,['....#oo#ooo#....','....###.###.....']),
  lift(YU,['....#oo#ooo#....','....###.###.....']),
  lift(YL,['...#oo##oo#.....','...###..###.....'])])

# LYRA in battle, 56 x 56, drawn large and brought down to size.
K=16
INK,SKIN,SHADE,HAIR,HAIRD,RED,REDD,WHITE,GREY,BLUE,BLUED=[(24,24,32),(255,214,176),(232,168,128),(168,104,64),(120,72,48),
  (224,64,64),(168,40,56),(255,255,255),(200,208,224),(72,104,184),(48,64,136)]
class Pic:
    def __init__(s): s.im=Image.new('RGBA',(56*K,56*K),(0,0,0,0))
    def part(s,shapes,shade=()):
        # one body part: its outline first, then its colours
        mask=Image.new('L',s.im.size,0); d=ImageDraw.Draw(mask)
        for kind,pts,_ in shapes: s.one(d,kind,pts,255)
        big=mask.resize((56*4,56*4)).filter(ImageFilter.MaxFilter(9)).resize(s.im.size)
        s.im.paste(INK+(255,),(0,0),big)
        d=ImageDraw.Draw(s.im)
        for kind,pts,c in shapes: s.one(d,kind,pts,c+(255,))
        over=Image.new('RGBA',s.im.size,(0,0,0,0)); d=ImageDraw.Draw(over)
        for kind,pts,c in shade: s.one(d,kind,pts,c+(255,))
        keep=Image.new('RGBA',s.im.size,(0,0,0,0)); keep.paste(over,(0,0),mask); s.im.alpha_composite(keep)
    @staticmethod
    def one(d,kind,p,c):
        p=[v*K for v in p]
        if kind=='o': d.ellipse(p,fill=c)
        elif kind=='p': d.polygon(list(zip(p[::2],p[1::2])),fill=c)
        elif kind=='r': d.rounded_rectangle(p[:4],radius=p[4],fill=c)
    def save(s,name):
        # every small pixel takes the colour that covers most of it
        out=Image.new('RGBA',(56,56),(0,0,0,0)); px=s.im.load()
        for y in range(56):
            for x in range(56):
                n={}
                for j in range(2,K,4):
                    for i in range(2,K,4):
                        c=px[x*K+i,y*K+j]; n[c]=n.get(c,0)+(1.35 if c[:3]==INK and c[3] else 1)
                c=max(n,key=n.get); out.putpixel((x,y),c if c[3]>127 else (0,0,0,0))
        out.save(f'{OUT}/{name}.png')
p=Pic()
# far pigtail, legs, body, arms, head, near pigtail, hat
p.part([('p',(13,19,18,20,17,29,12,33,9,30,10,23),HAIR)],[('p',(13,26,17,27,12,33,9,30),HAIRD)])
p.part([('p',(38,19,43,20,46,24,47,30,43,33,39,29),HAIR)],[('p',(39,27,47,28,47,30,43,33,39,30),HAIRD)])
p.part([('p',(23,43,27,43,26,52,22,52),SKIN),('p',(22,46,27,46,26,53,21,53),WHITE),('r',(18,51,26,55,1.6),RED)],[('p',(18,53,26,53,26,55,18,55),REDD)])
p.part([('p',(30,43,34,43,35,52,31,52),SKIN),('p',(30,46,35,46,36,53,31,53),WHITE),('r',(31,51,39,55,1.6),RED)],[('p',(31,53,39,53,39,55,31,55),REDD)])
p.part([('p',(19,33,15,37,11,34,10,37,15,42,22,37),RED),('o',(7,31,12,36),SKIN)],[('p',(15,40,22,35,22,38,15,42),REDD)])
p.part([('p',(37,33,42,38,39,43,42,45,46,38,39,32),RED),('o',(37,42,42,47),SKIN)],[('p',(42,38,39,43,42,45,45,39),REDD)])
p.part([('p',(20,31,37,31,37,36,20,36),RED),('p',(21,36,36,36,38,44,19,44),BLUE),('p',(23,31,25,31,26,37,23,37),BLUE),('p',(32,31,34,31,34,37,31,37),BLUE)],
  [('p',(33,37,36,37,38,44,34,44),BLUED),('p',(20,42,38,42,38,44,19,44),BLUED),('o',(23.4,36,25.4,38),WHITE),('o',(31.6,36,33.6,38),WHITE)])
p.part([('o',(18,14,39,33),SKIN)],[('p',(18,14,39,14,39,22,35,24,34,20,30,23,28,19,24,23,22,20,19,25),HAIR),('o',(18,24,20,30),HAIR),('o',(37,24,39,30),HAIR)])
p.part([('o',(12,3,45,21),WHITE),('r',(11,15,46,20,2.4),WHITE)],[('p',(34,3,46,8,46,20,38,20,42,12),GREY),('p',(12,18.6,46,18.6,46,20,12,20),GREY),
  ('p',(12,12,45,12,46,15.4,11,15.4),RED),('p',(38,12,46,12,46,15.4,40,15.4),REDD)])
p.part([('p',(37,10,43,7,43,13,37,13),RED),('p',(37,13,43,19,45,14,38,12),RED)])
p.save('lyra_battle')
im=Image.open(f'{OUT}/lyra_battle.png')
def dots(c,*at):
    for x,y in at: im.putpixel((x,y),c+(255,))
# face
for x in (24,32): dots(INK,(x,24),(x,25),(x,26),(x,27),(x+1,24),(x+1,25),(x+1,26),(x+1,27)); dots(WHITE,(x+1,24)); dots(HAIRD,(x,23),(x+1,23))
dots((240,136,136),(22,28),(23,28),(34,28),(35,28))
dots(REDD,(27,30),(28,30),(29,30),(30,30)); dots((240,136,136),(28,31),(29,31)); dots(SHADE,(29,28))
im.save(f'{OUT}/lyra_battle.png')
