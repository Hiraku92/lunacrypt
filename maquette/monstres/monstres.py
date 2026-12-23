"""Monstres, personnages, objets et projectiles : dessins à la main (contour ajouté par outils.py)."""
from outils import Dessin

D = []


def M(nom, monde, pal, *images, **o):
    D.append(Dessin(nom, monde, pal, images, **o))


# ------------------------------------------------------------------ monde 1 : clair de lune
M('loup', 1, 'L:#e4e8f6 g:#a4acc8 d:#636b8e e:#ff3b4f w:#ffffff n:#0d0a12', r'''
..........d.d....
..........gdgL...
g.......LLggggL..
gd...LLLLggegggn.
dgg.LLLggLggggggn
.dggLggggLgggdww.
..ddgggggggdd....
.dgd.ddd..dggg...
dgd.........dgg..
d.............dd.
''', r'''
..........d.d....
..........gdgL...
.....LL.LLggggL..
.g..LLLLLLgegggn.
ggdLLgggLLggggggn
dggggggggLgggdww.
.dggggggggggdd...
..dggdd..dggd....
...dggd.dggd.....
.....dd.dd.......
''')

M('feufollet', 1, 'k:#0a1236 b:#2450c8 B:#4f9bff c:#a9e2ff w:#ffffff n:#0a1236', r'''
.....b..
....bB..
b..bBb.b
bb.BBBbb
bBbBcBBb
bBBcccBb
bBnccnBb
bBwnnwBb
bBcccccB
bBnccnBb
.bBnnBb.
..bbbb..
''', r'''

.b......
.bb...b.
bbBb.bBb
bBBbbBBb
bBBccBBb
bBnccnBb
bBwnnwBb
BccccccB
bBnnnnBb
.bBnnBb.
..bbbb..
''')

# ------------------------------------------------------------------ monde 3 : catacombes
M('araignee', 3, 'k:#12100a b:#f0e8c8 B:#c4b98c d:#80754f e:#4de88a E:#eafff0 n:#12100a l:#b8ac80 m:#857a54', r'''
...l...........m...
..l.l..bbBBB..m.m..
.l...lbbbBBBdm...m.
.l.ll.bBbBdBd.mm.m.
..l..lbbbbBBdm..m..
.l....beEbeEd....m.
.l...lbeebeedm...m.
...ll.dBBnBBd.mm...
..l..l.nbnbn.m..m..
..l..l.n...n.m..m..
''', r'''
.......bbBBB.......
..lll.bbbBBBd.mmm..
.l...lbBbBdBdm...m.
l..ll.bbbbBBd.mm..m
l.l..lbeEbeEdm..m.m
..l...beebeed...m..
...ll.dBBnBBd.mm...
..l..l.nbnbn.m..m..
.l...l.n...n.m...m.
.....l.......m.....
''', nu='lm')

# ------------------------------------------------------------------ monde 4 : jardin des ronces
RON = 'h:#ffc0dc P:#ff5fa2 p:#c22c70 q:#741446 g:#5fb062 G:#2f6b40 R:#a07a52 r:#6b4a34 s:#432c22 w:#fff6e4 n:#1a0612 t:#e8486a'
M('ronceuse', 4, RON, r'''

....PPPPp....
..hPPPPPPpp..
.hPhhPPpPppq.
.PPhPPqqpPpq.
.PPPqpPqpPqq.
.pPPPqqpPpqq.
..pPPPPPpqq..
...pppqqqq...
.g...qqqq..g.
gGg...gG..gGG
.gGgg.gG.gGG.
..RRRrgGrrs..
.RrrRrrrrsrs.
.r.Rr.rrs.rs.
r..r..r.s..s.
''', r'''
...hPPPPPp...
..hPhhPPPppq.
.hPPPPPPPpppq
.Pwpwpwpwpwpq
.nnwnwnwnwnnq
.nnttttttttnn
.nnwnwnwnwnnq
.PwPwPwpwpwpq
..pPPPPPpppq.
...qqqqqqqq..
gGg...gG..gGG
.gGgg.gG.gGG.
..RRRrgGrrs..
.RrrRrrrrsrs.
.r.Rr.rrs.rs.
r..r..r.s..s.
''')

M('corbeau', 4, 'k:#07060c f:#5d5488 F:#9a90ca d:#38305a y:#e0a24a Y:#8a5a2a e:#ff5fa2 E:#ffd0e4', r'''
..FF.............
.dFFF............
..fFFFF..........
.dfFFFFF..FFf....
..dfFFFFFFfffd...
....dfFFFfeEffyy.
f.fd..ffFffffdYyy
dfffffffffffd....
.ddfffffffdd.....
...ddddddd.......
......y..y.......
''', r'''


..........FFf....
.........Ffffd...
......ffffeEffyy.
f.fd.FFFFffffdYyy
dfffFFFFFfffd....
.ddfFFFFfffdd....
...dFFFfkddd.....
...FFFfk.y.......
..FFfFk..........
..Fdfd...........
''')

M('epouvantail', 4, 'k:#0a0a0c h:#6a5a7c H:#4a3c5c D:#2f253e r:#ff5fa2 W:#ffe6f0 S:#dcc08c s:#a98a58 z:#6e5434 n:#140c10 e:#7a3a4a c:#7a4a3a C:#a86a4e d:#4c2c28 y:#e8cc6a Y:#b08a3a p:#8a6a44 P:#5c4430', r'''
.....hhH.....
....hhhHD....
....rrrrr....
.hhhhhHHHDDD.
....SSSss....
...SnnSnnz...
...SneSnez...
...SSSsssz...
...Snsnsnz...
....sszz.....
.CCcccrrccdd.
yYcccrcccddYy
Y.ydcccccdY.Y
y...Cccdd...y
....cccdd....
...Ccccddd...
...c.cpd.d...
...c..p..d...
......pP.....
......pP.....
''', r'''
Y.y.......y.Y
yYy..hhH..yYy
.Cc.hhhHD.cd.
.Cc.rrrrr.cd.
.ChhhhHHHDDd.
..ccSSSssdd..
..CSrrSrrzd..
...SrWSrWz...
...SSSsssz...
...Snnnnnz...
....snnnz....
...cccrrcd...
...cccrccd...
....Cccdd....
....cccdd....
...Ccccddd...
...c.cpd.d...
...c..p..d...
......pP.....
......pP.....
''')

SPO = 'k:#0c0810 V:#c08af0 v:#8a4fc8 D:#552a8a E:#371860 o:#fff0b8 O:#d8c070 C:#f0e6cc c:#c4b490 z:#8a7a5c n:#180e1c e:#ff5fa2 g:#9adf5a'
M('spore', 4, SPO, r'''
...VVvv...
..VVvvvvD.
.VVoovvvvD
.VvoovvooD
VvvvvvvooDE
vooDvvvvvDE
.DDDDDDDEE.
..CCCCcc...
..CenCenz..
..CCCCccz..
..cCnncz...
..cc..zz...
''', r'''


...VVvvv..
.VVoovvvvD
VVvoovvooDE
vvvvvvvooDE
DooDvvvvDDE
.DDDDDDEEE.
..CenCenz..
..CCCCccz..
..cnnnncz..
.ccnnnnzz..
''')

# ------------------------------------------------------------------ monde 5 : opéra englouti
MAS = 'k:#081014 y:#e8c46a Y:#fff0b0 o:#a87a34 W:#ffffff w:#dce8ec g:#a9bec8 n:#101820 t:#58e0d0 T:#2a8a88 r:#d8586a'
M('masque', 5, MAS, r'''
..yYYyyo..
.yWWWWwgo.
yWWWWWwwgo
yWnnWwnngo
ynnnWwnnno
yWWWWwwwgo
yrWWWwwwro
ynWWWwwwno
yWnnnnnngo
.yWnrrngo.
t.yWnngo.T
tT.yyoo.TT
.t..oo..T.
''', r'''
..yYYyyo..
.yWWWWwgo.
yWWnWwnwgo
yWnnWwnngo
ynnnWwnnno
yWtWWwwtgo
yWtWnnwtgo
yWWnnnnwgo
yWnnrrnngo
.ynWWwwno.
.TyWWwgoT.
TT.yyoo.tT
.T..oo..t.
''')

DAN = 'k:#0a1014 h:#5a3450 H:#8a5478 s:#fbe8dc S:#d8a898 e:#17303a r:#ef7f8c y:#e8c46a Y:#fff0b0 o:#a87a34 t:#58e0d0 T:#d2fff6 d:#2a8f8c D:#1a5a60'
M('danseuse', 5, DAN, r'''
.....Hh......
....oyyo.....
...HHHhhh....
...HsssSh....
...sesesS....
...srsrsS....
....ssS......
s...Yyo...yy.
sSosYyoSoyo.y
.ssSYyooyyo.y
...TYyyod.yy.
.TTTtttdddD..
TtTtTtdtddDD.
.d.TddtD.dD..
....s.S......
....y.o......
....s.S......
....r.r......
''', r'''
....ssSS.....
...o.Hh.o....
..s.oyyo.S...
..sHHHhhhS...
..sHsssShS...
...sesesS....
...srsrsS....
.yy.ssS......
y.oyYyo......
y.oyYyo......
.yyTYyyod....
TTtTtttdtddDD
.TtTTtdtddDD.
..d.sSddSd...
....sSSo.....
....yo.......
.....s.......
.....r.......
''')

CHO = 'k:#0a2026 h:#2f7f86 H:#5fc0bc w:#f2fffb t:#b4f0e6 T:#74ccc4 d:#3f8f94 n:#0b2a32 y:#e8c46a Y:#fff3c0 o:#a87a34 r:#d8506a'
M('choriste', 5, CHO, r'''
....HHh....
...HHhhh...
..HHwwthh..
..HnwwnTh..
..HnwwnTh..
.HHwwwwThh.
.HhwnnwThh.
.Hh.wwT.hh.
.h.twttT.h.
.twyyoyyTd.
.wwYYoYYwd.
.twyYoYyTd.
..twwttTd..
..wtwttTd..
.wwtwtTtTd.
.wt.wtT.Td.
.t...t...d.
''', r'''
.H..HHh..h.
HHhHHhhh.hh
.hHHwwthhh.
..HnwwnTh..
.HHnwwnThh.
HHhwnnwThhh
.h.nrrnT.h.
...nrrnT...
..twnntT...
.twyyoyyTd.
.wwYYoYYwd.
.twyYoYyTd.
..twwttTd..
..wtwttTd..
..wtwtTtTd.
.wwt.wtT.Td
.t..t...d..
''')

NOY = 'k:#081014 h:#234a44 H:#3a7a60 s:#a8d8b8 S:#d8f4dc z:#6a9c88 n:#0a1a1e E:#8ffff0 c:#3e4468 C:#666e9c d:#262a46 w:#e8f0ee g:#b8c8cc r:#e8c46a a:#4aa05c A:#2f6b40 t:#58e0d0 T:#2a8a88 u:#1c5a62'
M('noye', 5, NOY, r'''
....HHHh.....
...HHhhhha...
...hSSssha...
...SSssszAa..
...nnSnnz.a..
...nESEnz....
...SSsssz.a..
...zsnnsz....
..CCwsgcca...
.CCcwrrgccd..
CCaccwgcAcdd.
CcAacgcaacdd.
tttTTtttTTttT
.uTTuutTTuTu.
''', r'''
....HHHh.....
...HHhhhha...
s..hSSssha..s
SsSSSssszAa.s
.CcnnSnnz.asz
.CcnESEnz.cd.
.CcSsssza.cd.
.CcznnnnzCcd.
..CcznnzcCd..
..Cccrrgcc...
..cacwgcAc...
..AacgcaAd...
tTtttTTttTttT
.uTTutTtTuTu.
''', nu='tTu')

M('noyeEau', 5, NOY, r'''
....HhHh...
..tnEnnEnt.
tTTthhhhTTt
.uTTtttTuu.
''', r'''
...........
..tHhHhHht.
tTTnEnnEtTt
.uuTttTTTu.
''', nu='tTu')

# ------------------------------------------------------------------ monde 6 : crypte de la Lune
OEI = 'k:#0b0a18 S:#b4bade s:#7d84b0 d:#535880 D:#363a5c w:#fffdf0 W:#cfc8dc v:#9a7bff V:#5e40c0 p:#160c2e y:#fff4a0 o:#ffb05a'
M('oeil', 6, OEI, r'''
....SSss....
..SSSssssd..
.SSSsssdssd.
.SsskkkkkdsD
Sskkwwwwkkdd
SkwwvvvwWWkD
skwwvppvwWkD
skwwvppvWWkD
sdkWWvvvWkdD
.sdkkkkkkdD.
..sdsdddDD..
....dDDD....
''', r'''
....SSss....
..SSSssssd..
.SSkkkkkkkd.
.SkwwwwwwwkD
SkwwvvvvvwWk
SkwvvoyyovWk
skwvoywyyvWk
skwvoyyyovWk
sdkwvvoovWkD
.skWWvvvWkD.
..dkkkkkkD..
....dDDD....
''')

COM = 'k:#0b0a18 S:#d0d4ee s:#8a90ba d:#5a5f8a D:#3a3d60 n:#120c22 w:#ffffff m:#fbf4d4 v:#9a7bff V:#5e40c0 l:#cdbcff'
M('comete', 6, COM, r'''
V..v.........
.v..vv.......
..vv.vll.v...
V..vllmmml...
.v.vlmmSSSss.
..vllmSSssssd
.v.lmSnnssnnd
..vlmSwnnsnwd
V..vlSssssssD
..v.lsnwnwnwD
.....ssnnnnD.
.......sdDD..
''', r'''
.V..V........
..v..v..v....
V.vv..ll.....
.v.vllmmml...
..vvlmmSSSss.
v..llmSSssssd
..vlmSnnssnnd
.v.lmSwnnsnwd
v.vvlSsnwnwnD
.v..lsnnnnnnD
..V..ssnwnwD.
.......sdDD..
''', nu='vlmV')

ACO = 'k:#0b0a18 V:#9484d0 v:#64519e d:#43336f D:#2b204f n:#07050e y:#d8cfae Y:#fbf4d4 g:#cdbcff W:#ffffff o:#e8d8b0'
M('acolyte', 6, ACO, r'''
......VVv.......
.....VVvvvd.....
....VVdddvvd....
....VdnnnnDd....
....VnnnnnnD....
....VnnnnnnD....
....vdnnnnDd....
...VVvdDDDvdd...
..VVvvYYyvvddD..
..VvvYYvvvvvdD..
..VvvYYvvvvvdD..
..VdvYYvvvvDdD..
..vVdvYYyvdDdD..
..dVvdnnnndvDD..
...VvvdvvddDd...
..VVvdvvvdddDd..
..dddDddddDDDD..
''', r'''
.WW...VVv...WW..
gWWg.VVvvvdgWWg.
.gg.VVdddvvd.gg.
.VvkVdnnnnDdkvd.
.VvkVnnnnnnDkvd.
.VvvknnnnnnkvdD.
..VvvdnnnnDvddD.
..VVvvdDDDvddD..
...VvvYYyvvdD...
...VvYYvvvvdD...
...VvYYvvvvdD...
...VvYYvvvvdD...
...VvvYYyvdDd...
...VvvdvvddDd...
...VvvdvvddDd...
..VVvdvvvdddDd..
..dddDddddDDDD..
''', nu='gW')
GOL = 'k:#0b0a18 S:#c6cbe8 s:#8d93bc d:#5c618c D:#3b3f63 l:#fffbe0 v:#b9a0ff V:#7a5ae0 n:#120c22'
M('golem', 6, GOL, r'''
.....SSSSss.....
....SSssssdd....
....SssssddD....
....SnlnnlnD....
..SSsssssddDsd..
.SSSsdDDDDDSssd.
SSSssSSslVssssdd
SSssdSssvlVsdsdD
SssdkSsVlvssksdD
SsvdkssslvVdkvdD
.slD.dsvlsdD.lD.
SSvd..dVddD.Svdd
SssdD.SsdD..ssdD
SsdDD.SsddD.sddD
.dDD.SSsDSsd.DD.
.....SsvDsvdD...
....SSsdDsddD...
....dddDDdDDD...
''', r'''
.SSs.......SSs..
SSssd.SSSs.SssdD
SssdDSSsssdsssdD
SsdDDSssssDssddD
.svDDSnlnlDsvdD.
.SlsdSssddDslvD.
.SSssdDDDDSssdD.
..SSsSSslVssdD..
...SssSsvlVdD...
...sdSsVlvsD....
.....ssslvVD....
.....dsvlsdD....
......dVddD.....
......SsdD......
.....SSsddD.....
.....SsvdSvdD...
....SSsdDsddD...
....dddDDdDDD...
''')

# ------------------------------------------------------------------ personnages et objets
COL = 'k:#0d0a12 B:#b98652 b:#8a5c36 z:#5e3c26 Z:#3e2619 C:#5f8a6a c:#3f6450 d:#294438 D:#1a2c28 s:#f0c8a0 S:#c08a68 e:#ffe08a n:#140c10 w:#ffffff y:#ffd27a Y:#fff6c8 o:#b07a2e r:#d0404e m:#7fb4ff g:#cfd8e6 p:#8a5a2a'
M('colporteur', 0, COL, r'''
...g...........
...gg..r.......
..oBBbor.......
.BBBbbbbz......
BBBbbbbbzCCc...
BmBbbbbzCCccc..
BBBbybbzCcdddc.
BbbbybzCcdnnnd.
BbbbbbzCcnenen.
bbgbbbzCdssssn.
bbbgbbzcdswwws.
bbbbrbzCcdsssd.
zbbrrzCCccddd..
zbbbzCCccccdsS.
.zzzCCccccpd.o.
.ZZCCcccccpdyyo
...CccdcccpdYyo
..CCcdcccpddyYo
..CcddccddDDoo.
...pp...pp.....
''', r'''
...............
...g...........
...gg..r.......
..oBBbor.......
.BBBbbbbz......
BBBbbbbbzCCc...
BmBbbbbzCCccc..
BBBbybbzCcdddc.
BbbbybzCcdnnnd.
BbbbbbzCcnenen.
bbgbbbzCdssssn.
bbbgbbzcdswwws.
bbbbrbzCcdsssd.
zbbrrzCCcccdsS.
zbbbzCCccccd.o.
.zzzCCccccpdyyo
.ZZCccdcccpdyYo
..CCcdcccpddYyo
..CcddccddDDoo.
...pp...pp.....
''')

AUT = 'k:#0a0710 S:#7a739a s:#4e476e d:#2e294a D:#1e1a34 r:#e03a50 R:#a02032 q:#5a0f1a y:#ffd27a Y:#fff6d0 o:#ff8a3a g:#a8762e G:#e3b44c b:#ff4a5e v:#9a7bff'
M('autelMaudit', 0, AUT, r'''
...Y............Y...
..oyo..........oyo..
...y..bbrbrbr..y...
..rRq.GbrrrrbG.rRq..
..rRq.gGGGGggg.rRq..
..rRq..gGgggg..rRq..
..rRqr...gg...rrRq..
.SSSSSrSSSSSSSSSSss.
SSssssrsssssrsssssdd
sddddrrddddrrdddddDD
.kSssdRssssssdkssdk.
.SsvsdkssvvssdksvdD.
.SvvvdksvssvsdkvvvD.
.SsvsdksvssvsdksvdD.
.SssddkssvvsddkssdD.
SSsssssssssssssssddD
sdddddddddddddddddDD
''')

COF = 'k:#0d0a12 B:#a8683a b:#7a4526 d:#54301c D:#341c14 G:#ffe08a g:#d8a23c o:#8e6220 n:#0a0608 y:#fff6d0 l:#7fb4ff w:#ffffff r:#d0404e'
COFFRE = r'''




..GggggggggG..
.GBBGBBBBGBbg.
gBBbgBbbbgbbdo
gBbbgbbbbgbddo
gGGGgGGGGgGggo
gggggGynogggoo
gBBbggonogbbdo
gbbbggGgogbddo
gbddgbbbbgdddo
gooogoooogoooo
.D.D......D.D.
'''
COFFRE_OUVERT = r'''
..GggggggggG..
.GddgddddgddD.
gdDDgDDDDgDDDo
gdDDgDDDDgDDDo
gGggggggggGggo
gnnnnnnnnnnnno
gnnnyGwnnnGnno
gnGyGgGyllyGno
gyGgyrGgwlGgyo
GggggGynogggoo
gBBbggonogbbdo
gbbbggGgogbddo
gbddgbbbbgdddo
gooogoooogoooo
.D.D......D.D.
'''
D.append(Dessin('coffre', 0, COF, [COFFRE, COFFRE_OUVERT], noms=['coffre', 'coffreOuvert'], ensemble=False))

# ------------------------------------------------------------------ projectiles (lumineux, sans contour)

M('petale', 4, 'h:#ffe0ee P:#ff8abc p:#ff5fa2 q:#b0286a', '''
...hP
.hhPP
hhPPp
hPPpq
.ppq.
''', contour=None)
M('note', 5, 'Y:#fffbe0 y:#ffd86a o:#c8923a', '''
...Yy.
...yyy
...y.y
...y.o
...y..
.Yyy..
Yyyo..
.yo...
''', contour=None)
M('plume', 4, 'W:#f0e6ff f:#b8a8e8 d:#7a68b8 e:#ff8abc', '''
.W.
.Wf
WWd
Wfd
.Wd
Wf.
.f.
.e.
''', contour=None)
M('croissantTir', 6, 'W:#ffffff y:#fbf0c8 v:#b9a0ff V:#7a5ae0', '''
.VvyW....
...vyWW..
....vyWW.
....VvyWW
.....vyWW
....VvyWW
....vyWW.
...vyWW..
.VvyW....
''', contour=None)
M('toile', 3, 'W:#ffffff w:#dfe8dc g:#8aa08e', '''
w.WWW.w
.WWgWW.
WWgWgWw
WgWWWgw
WWgWgww
.WWgww.
w.www.w
''', contour=None)
M('eclat', 6, 'W:#ffffff l:#cfd6ff s:#8f98d8 v:#b9a0ff', '''
..W..
.WWl.
WWlls
.lls.
..v..
''', contour=None)
M('carreau', 1, 'W:#ffffff w:#dfe6ff a:#9aa3b5 b:#b07a42 r:#e0404e', '''
.W.
WWw
w.a
.b.
.b.
.b.
.b.
rbr
r.r
''', contour=None)
M('arcFaux', 1, 'W:#ffffff w:#dfe6ff b:#8fb0ff v:#5a78d8', '''
......wWWWWWw......
...wWWWWWWWWWWWw...
..wWWwwwbbbwwwWWw..
.wWwwbb.....bbwwWw.
wWwb...........bwWw
Wwb.............bwW
Wb...............bW
wv...............vw
b.................b
v.................v
''', contour=None)
M('orbeLune', 6, 'W:#ffffff y:#fbf4d4 g:#d8cfae v:#a890f0', '''
.vyyyv.
vyWWyyv
yWWygyy
yWyyyyg
yygyygg
vyyyggv
.vyggv.
''', contour=None)
M('grandCroissant', 6, 'W:#ffffff y:#fbf0c8 o:#e8d49a v:#b9a0ff V:#7a5ae0', '''
.VvvyyWW.......
....VvyyyWW....
......VvyyyWW..
.......VvyyyWW.
........VvyyyW.
........VvyyyWW
.........vyyyWW
.........VvyyWW
.........vyyyWW
........VvyyyWW
........VvyyyW.
.......VvyyyWW.
......VvyyyWW..
....VvyyyWW....
.VvvyyWW.......
''', contour=None)
