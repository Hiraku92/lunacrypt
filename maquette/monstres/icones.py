"""Icônes des dons, fusions, armes, pouvoirs et menus : affichées x2 sur fond presque noir, sans contour."""
from outils import Dessin, grille

D = []


def I(nom, pal, image):
    D.append(Dessin(nom, 9, pal, [image], contour=None))


def F(nom, fond, pal, image):
    """Fusion : motif 11x11 posé sur un médaillon sombre à bord doré (13x13)."""
    g = grille(nom, image)
    assert len(g) == 11 and len(g[0]) == 11, (nom, len(g), len(g[0]))
    t = [['0'] * 13 for _ in range(13)]
    for y, l in enumerate(g):
        for x, c in enumerate(l):
            if c != '.':
                t[y + 1][x + 1] = c
    for i in range(13):
        t[0][i] = t[i][0] = '1'
        t[12][i] = t[i][12] = '2'
    for a, b in ((0, 0), (12, 0), (0, 12), (12, 12)):
        t[b][a] = '.'
    for a, b in ((1, 1), (11, 1), (1, 11), (11, 11)):
        t[b][a] = '3'
    p = 'g' if False else ''
    D.append(Dessin(nom, 9, '0:%s 1:#ffd98a 2:#b07a2e 3:#e3b44c %s' % (fond, pal + p), ['\n'.join(''.join(l) for l in t)], contour=None))


# ------------------------------------------------------------------ dons
I('sillage', 'B:#c08a58 b:#8a5a2a k:#4a2e18 g:#6ab84a G:#3f7a34 t:#f4e6b8', '''
.......BBb..
.......Bbb..
.......Bbb..
.......Bbbb.
..t....BBbbb
..g..t.kkkkk
.ggg.g......
gg.gggg..t..
gG..GGgg.g.t
.t....GggggG
......t.GGt.
''')
I('elan', 'a:#2c3f86 b:#5f86e8 W:#ffffff', '''
aa.bb.WW....
.aa.bb.WW...
..aa.bb.WW..
...aa.bb.WW.
....aa.bb.WW
...aa.bb.WW.
..aa.bb.WW..
.aa.bb.WW...
aa.bb.WW....
''')
I('reflet', 'h:#f2f0fa H:#b0a8d0 s:#f0d2bc e:#d0303f c:#4a62b8 C:#2c3c74 r:#c0303f p:#3a2c60 v:#5a43b0 V:#a48cf4 W:#ffffff', '''
.......VVVV.
.hhhh.VvvvvV
hhhhhHVvvvvV
hssssHVWvvWV
hesseHVvvvvV
.ssss..VvvV.
cCrrCcVvvvvV
cCrrCcVvvvvV
cCppCcVvvvvV
cCppCcVvvvvV
rCppCr.VvvV.
.p..p..V..V.
''')
I('boomerang', 'w:#dfe6ff W:#ffffff g:#e3b44c b:#8a5a2a a:#7fffb0', '''
..w....aaa..
..W...a...a.
.wWw.......a
..W........a
..W........a
..W...a...a.
.ggg.aa..a..
..b.aaaaa...
..b..aa.....
..g...a.....
''')
I('aimant', 'r:#e0303f R:#ff8a8a d:#8e1b2a w:#eef2ff g:#a7b0c8 b:#3a6aff B:#7fb4ff W:#ffffff', '''
.....b.....
....bBb....
....BWB....
ww...B...ww
wg.......wg
Rr..b.b..rd
Rr...b...rd
Rrr.....rrd
.Rrr...rrd.
..Rrrrrrd..
...rrrdd...
''')
I('mareeHaute', 'y:#fbf0c8 Y:#ffffff w:#ffffff B:#7fd4ff b:#3a8aff d:#2450c8', '''
....yYy.....
...yYy......
...yy.......
...yyy...y..
....yyyyy...
.....yyy....
............
..ww....ww..
.wBBw..wBBw.
wBbbBwwBbbBw
BbbbbbbbbbbB
bbdddbbbdddb
''')
I('souffle', 'o:#ff6a2a y:#ffc24a Y:#fff0b8 r:#c0202f R:#ff8a8a', '''
.....o.....
....oo.....
.o..oyo..o.
.oo.oyyo.o.
ooyoyYyoyoo
oyrryyrryyo
oyRrrrrryyo
oyrrrrrryyo
.oyrrrryyo.
.ooyrryyoo.
..ooyyyoo..
...ooooo...
''')
I('bourreau', 'b:#b07a42 B:#8a5a2a w:#9aa3b5 W:#dfe6ff X:#ffffff r:#e0303f g:#e3b44c', '''
...g........
...b..wWX...
..wbwwwWWX..
..wbwwwwWWX.
..wbwwwwWWX.
..wbwwwwWWX.
..wbwwwWWr..
...b..wWrr..
...b.....r..
...b........
...b.....r..
...B........
...B........
''')
I('geants', 'W:#ffffff b:#e9e2c8 B:#b0a67e k:#14120c r:#ff4a4a', '''
..WWWkbbb..
.WWbbkbbbB.
WWbbkbbbbbB
Wbbbkkbbbbb
bkkkbkbkkkB
bkrkbkbkrkB
bkkkbbbkkkB
bbbbbkbbbBB
.bbbkkkbBB.
..bbbbbbB..
..bkbkbkB..
..bkbkbkB..
''')
I('premierSang', 'r:#e0303f R:#ffb0b0 d:#8e1b2a y:#ffd27a', '''
...r.....yy
...r.....yy
..rrr....yy
..rrr....yy
.rrrrr...yy
.rRrrd...yy
rrRrrrd..yy
rRrrrrd....
rrrrrrd..yy
.rrrrd...yy
..ddd......
''')
I('avarice', 'L:#c08a52 l:#8a5a2a d:#5a3818 g:#ffd27a b:#3a6aff B:#7fb4ff W:#ffffff', '''
.....B.....
..B.BWB.B..
.BWB.B.BWB.
..B.b.b.B..
...LlLld...
...ggggg...
..LLllllld.
.LLllBlllld
LLllBWBllld
LllllBllldd
.lllllllldd
..ddddddd..
''')
I('miroir', 'G:#ffe08a g:#d8a23c o:#8e6220 a:#3a5a9a A:#7fb4ff W:#ffffff', '''
..GGGgg..
.GaaaAAg.
GaaaAAWag
GaaAAWaag
GaAAWaaag
GAAWaaaag
GAWaaaaAg
.gaaaaAg.
..ggggo..
...gg....
...Go....
...Go....
..Gggo...
''')
I('froid', 'w:#7fd4ff W:#ffffff b:#3a7ac8', '''
.....W.....
.W..www..W.
..Wwb.bwW..
..w.....w..
.wb..W..bw.
Ww..WWW..wW
.wb..W..bw.
..w.....w..
..Wwb.bwW..
.W..www..W.
.....W.....
''')
I('tourbillon', 'w:#a9bbe6 W:#ffffff g:#e3b44c b:#a8683a a:#4a72e0 A:#8fb0ff', '''
....AAAAA....
..AA.....AA..
.A..W......A.
A...W...g..A.
A...W...b.AAA
A...W..ggg.A.
....w...w....
.a.ggg..W...a
aaa.b...W...a
.a..g...W...a
.a......W..a.
..aa.....aa..
....aaaaa....
''')

# ------------------------------------------------------------------ fusions
F('brasier', '#2a0a10', 'r:#d8341f o:#ff8a2a y:#ffd05a Y:#fff6d0', '''
.....r.....
.r..rr...r.
....rorr...
.r.rroor.r.
.rrroyor.rr
.rorryyorr.
rroryYyyorr
rooyYYYyoor
royyYYYYyor
.ryyYYYyyr.
..rroyyorr.
''')
F('tempete', '#0c1836', 'w:#7fd4ff W:#ffffff y:#ffe08a Y:#fffbe0', '''
...w......y
w..w..w..yy
.w.w.w..yY.
..wWw..yY..
wwWWWwyYyyy
..wWw....yY
.w.w.w..yY.
w..w..wyY..
...w...yy..
......yy...
......y....
''')
F('peste', '#0a1c10', 'h:#5a5290 H:#8f86c8 b:#f0e8cc B:#b0a67e e:#3fd44a E:#c8ffb8 n:#14120c g:#4ccf4c', '''
....HHhh...
...HHhhh...
...HHhhh...
.HHHhhhhhh.
..nnbbbbB..
..hbEebbbb.
..hbeebbbbb
..hbbbbBBbb
.HhhbBB..Bb
.HhhhB.g..b
HhhhhhB..g.
''')
F('couronne', '#1c0c2a', 'w:#8f9cc8 W:#ffffff g:#ffd27a G:#c88a30 r:#e0303f', '''
.....W.....
....WWw....
....WWw....
.W..WWw..W.
WWw.WWw.WWw
WWw.WWw.WWw
WWw.WWw.WWw
ggggggggggG
grgggrgggrG
gGGGGGGGGGG
...........
''')
F('meute', '#140a24', 'p:#7a4aa8 P:#b07ae0 b:#f0e8cc B:#b8ac84 k:#140a18 r:#ff4a5e', '''
P.........P
PP.......Pp
pPP.bbb.PPp
pPPbbbbBPpp
ppPbkbkBppp
ppPbrbrBppp
pp.bbkbB.pp
p...bbb...p
....kbk....
....b.B....
...........
''')
F('danse', '#0c1a2c', 'w:#8fa4d8 W:#ffffff g:#ffd27a b:#c8803a a:#58e0d0 A:#1f7a78', '''
W...aaa...W
WW.A...A.WW
.WW.....Ww.
..WW...Ww..
A..WW.Ww..A
a...WWw...a
a...wWW...a
.g.Ww.WW.g.
.ggw...Wgg.
..gg...gg..
.b.ggAgg.b.
''')
F('vampire', '#1a0610', 'r:#c0202f R:#ff6a7a d:#6a0f1e w:#ffffff W:#d8dcf0 n:#0a0206 s:#ff3b4f', '''
...........
..RRr.RRr..
.RrrrrrrrdR
rrnnnnnnnrd
rnwwnwnwwnd
rnwWnnnwWnd
.rwWnnnwWd.
.dnw.d.wnd.
..dsdddsd..
...s...s...
.......s...
''')
F('forteresse', '#0e1826', 'g:#ffd27a R:#e0404e r:#8e1b2a W:#ffffff w:#a9b8dc', '''
W....W....w
.W..WWw..w.
..ggggggg..
..gRRWRrg..
WWgRRWRrgww
..gWWWWWg..
..gRRWrrg..
WWgRRWrrgww
...gRWrg...
.W..gWg..w.
W....g....w
''')
F('jugement', '#261c08', 'Y:#fffbe0 y:#d8a23c w:#a9b8dc W:#ffffff g:#ffd27a b:#b0703a', '''
..b..b..b..
..b..b..b..
.ggg.b.ggg.
..W.ggg.W..
..W..W..W..
..W..W..W..
..w..W..w..
.....W.....
y..y.W.y..y
.yyYYWYYyy.
..yyYYYyy..
''')

# ------------------------------------------------------------------ armes
I('armeDagues', 'w:#9fb0d8 W:#ffffff g:#e3b44c b:#a8683a r:#e0303f', '''
W.........W
WW.......WW
.WW.....Ww.
..WW...Ww..
...WW.Ww...
....WWw....
....wWW....
.g.Ww.WW.g.
.ggw...Wgg.
..gg...gg..
.b.gg.gg.b.
b.........b
''')
I('armeArbalete', 'b:#b07a42 B:#7a4a24 w:#dfe6ff W:#ffffff c:#8a94b8 g:#e3b44c', '''
......W......
.....WWw.....
..ggg.w.ggg..
.gg...w...gg.
gg....w....gg
g.c...w...c.g
g..c..w..c..g
....c.w.c....
.....cwc.....
.....bbB.....
.....bbB.....
.....bbB.....
....gbbBg....
''')
I('armeFaux', 'b:#b07a42 B:#7a4a24 w:#9fb0d8 W:#ffffff v:#5a78d8 g:#e3b44c', '''
...WWWWWWWgb.
.WWWWWWwwwgB.
WWWwwvv..bB..
WWwv.....bB..
WWv......bB..
Wv......bB...
W.......bB...
......ggbB...
.......bB....
.......bB....
......bB.....
......bB.....
......bB.....
''')
I('armeOrbe', 'v:#7a5ae0 V:#b9a0ff W:#ffffff d:#4a3690 g:#e3b44c G:#ffe08a o:#8e6220', '''
...VVVvv...
..VWWVvvd..
.VWWVvvvvd.
.VWVvvVvvd.
.VVvvVWvvd.
.vvvvvVvdd.
.vvvvvvvdd.
G.vvvddddg.
Gg.dddd..gg
.Gg.....gg.
..Gggggggo.
....ggo....
...Gggoo...
''')

# ------------------------------------------------------------------ pouvoirs de lune
I('pvCroissant', 'W:#ffffff y:#fbf0c8 o:#e0c070 v:#7a5ae0 V:#b9a0ff', '''
.VyyyW.......
....yyyWW....
v.....yyyWW..
.vv....yyyWW.
........yyyW.
vvv.....oyyWW
...vvv...yyWW
vvv.....oyyWW
........yyyW.
.vv....yyyWW.
v.....yyyWW..
....yyyWW....
.VyyyW.......
''')
I('pvEclipse', 'k:#120a20 K:#2a1a44 y:#ffd27a Y:#fff6d0 o:#ff8a3a', '''
......o......
.o....y....o.
..y.yYYYy.y..
...YYkkkYY...
..yYkkkkkYy..
..YkkkkkKkY..
oyYkkkkkKkYyo
..YkkkkkKkY..
..yYkkKKkYy..
...YYkkkYY...
..y.yYYYy.y..
.o....y....o.
......o......
''')
I('pvMaree', 'w:#ffffff B:#9fe0ff b:#3a8aff d:#2450c8 D:#162f86', '''
....wwwww....
..wwBBBBBww..
.wBBbbbbbBBw.
.BbbbdddwBBBw
wBbbd....wBBw
Bbbd......ww.
Bbd........w.
bbd..........
bbdd......w..
bbbdd...wwBw.
bbbbdddwBBbBw
dbbbbbbBBbbbB
Dddbbddddbbdd
''')
I('pvRousse', 'R:#ffb090 r:#e8603a d:#a83420 D:#6e1c18 s:#ff3040', '''
...RRRrr...
..RRrrrrrd.
.RRrdrrrrrd
.RrddrrRrrd
RRrrrrrrrdd
RrrrRrrdrdd
rrrrrrddddD
rrdrrrrddD.
.rrrrrdddD.
..sdddsDs..
..s...s.s..
..s...s....
......s....
''')

# ------------------------------------------------------------------ talents
I('chance', 'g:#4cbf5a G:#9af08a d:#2a7a40 b:#a8c84a', '''
.GGg...GGg.
GGgggdGGggd
GggggdGgggd
.gggd.gggd.
...ddbdd...
.GGg.b.GGg.
GGgggbGGggd
GggggbGgggd
.gggdb.ggd.
.....b.....
......bb...
''')
I('lune', 'W:#ffffff y:#fbf0c8 o:#d8c488', '''
...WWWy....
..WWyyo....
.WWyy......
.Wyyo......
WWyy.......
WWyy.......
WWyyo......
.Wyyyo...o.
.WWyyyyyyy.
..Wyyyyyo..
....yyoo...
''')
I('sangfroid', 'W:#ffffff B:#c8f0ff b:#7fd4ff d:#3a8ad8 D:#2456a8', '''
.BBB...bbb.
BWWBb.bbbbd
BWBbbBbbbbd
BBbbBbbbWbd
BbbBbbbWbbd
.bBbbbbbbd.
..bbbdbbd..
..dbdbbdd..
...dbbdd...
....dd.D...
....d...d..
.....d.....
''')

# ------------------------------------------------------------------ divers
I('livre', 'r:#a02032 R:#d84a58 d:#5a0f1a g:#ffd27a b:#f0e8cc B:#b0a67e k:#1a0a10', '''
.gRRRRRRRg.
dRrrrrrrrrb
drrrbbbrrrb
drrbbbbbrrB
drrbkbkbrrb
drrbkbkbrrB
drrrbkbrrrb
drrrbbbrrrB
drrrrrrrrrb
dgrrrrrrrgB
dbbbbbbbbbb
.dddddddddd
''')
I('serment', 'r:#c8283a R:#ff8a8a d:#7a1020 D:#5a0a18 y:#ffc2b0 b:#e3b44c B:#8e6220', '''
...RRrrr...
.RRrrrrrrd.
.RrDDDDDrd.
RrDDyyDDDrd
RrDyyDDDDrd
rrDyyDDDDrd
rrDyyyDyDrd
rrDDyyyDDrd
.rrDDDDDdd.
bbdrrrrdddb
bbBbdddbBbb
bB.bB.bB.bB
b...B.b...B
''')
I('fiole', 'c:#a8703c w:#dfe6ff W:#ffffff r:#e0303f R:#ff9a9a d:#8e1b2a', '''
...ccc...
...ccc...
..wWWww..
...w.w...
...w.w...
..w...w..
.w.....w.
wRRrrrrrw
wRrrrrrdw
wrrrRrrdw
wrrrrrddw
.wrrdddw.
..wwwww..
''')
I('ame3', 'b:#3a6aff B:#7fb4ff W:#ffffff', '''
.....b.....
....bBb....
...bBWBb...
....bBb....
.....b.....
..b.....b..
.bBb...bBb.
bBWBb.bBWBb
.bBb...bBb.
..b.....b..
''')
I('nuit', 'w:#e8e4f4 v:#7a5ae0 k:#120a20 r:#ff3b4f', '''
r............
.r..wwwww....
..rwwvvvww...
.wwrvvkkvww..
wwvvrkkkvvww.
wwvvkrkkvvwww
.wwvkkrkvww..
..wwvvvrww...
....wwwwwr...
..........r..
...........r.
''')
I('hate', 'g:#e3b44c G:#ffe08a o:#8e6220 w:#cfe6ff y:#ffd27a Y:#fff0b8', '''
GGggggggo
.w.....w.
.wYyyyyw.
.wYyyyyw.
..wYyyw..
...wyw...
....y....
...wyw...
..w.y.w..
.w..y..w.
.w.Yyy.w.
.wYyyyyw.
GGggggggo
''')
# main vue de dos : le pouce de la main gauche est à droite ; la main droite est son miroir
MAIN = grille('main', """
...LL......
...Ls.LL...
LL.Ls.Ls...
Ls.Ls.Ls...
Ls.Ls.Ls.LL
Ls.Ls.Ls.Ls
LssssssdLsd
Lsssssssssd
Lssssssssd.
.sssssssd..
..sssssd...
..gGGGgo...
..CccccD...
""")
PAL_MAIN = 'L:#ffffff s:#dfe0f2 d:#8f8ab8 g:#d8a23c G:#ffe08a o:#8e6220 C:#3b4f94 c:#2c3c74 D:#1c2750'
I('gauche', PAL_MAIN, '\n'.join(MAIN))
I('droite', PAL_MAIN, '\n'.join(l[::-1] for l in MAIN))
