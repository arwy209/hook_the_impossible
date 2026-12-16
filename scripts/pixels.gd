extends RefCounted
# 手绘点阵。a 主色 b 暗面 h 高光 k 墨线 w 象牙白 g 金 r 珊瑚红。边缘自动补墨。
const PATTERNS=[
"""       r
     rrrr
   haaaabb    r
  whhabaab  rr
 wawkaaaaabbrr
 abkkwabbbbrr
  rwwwwwwb   rr
    rrr bb    r
       r""",
"""       g
   g   w   g
    gaaaahg
  ahhhagaaab
g ahaagaaagbab g
 aagawkaawkaab
  aaawrrrwwbbb
g bwwwwwwwwwb g
   bwwwwwwbb
  g  bbbbb  g
       g""",
"""      gg  g
   hhhaggg    hh
  haaaaabb   haaa
 haakgaaaab hab ba    g
 aaawwwbbab ha  ba   ag
 bkkkkkb babha  ba  ag
  wwwww   babb   baaab
           bb     bbb""",
"""gg     ggg     gg
rag  hhaaaah  gar
raa  aaaahaa  aar
 bbr babbbaab rbb
   rbkwwbwwkbr
 rr abwkbkwba rr
r  raaaaaaaaar  r
  r bbrrrrrbb r
 r   r     r   r""",
"""     hhhh
   hhaaaaaa
  hhahaaaaab
  haaaaaaaab
  aawkbbkwab
   bawrrwab
   bbbbbbbb
  ababbabbaba
 ab ab ba ba ba
 ab ab ba ba b
  a  b  a  a""",
"""      hh
    hwwhhh
  hwhhaahhaa
 hwhhhaaaahaa
 hhaaaawaaaaa
aaagaagaaagaab
 bbbbbbbbbbbb
   h b  a  h
   a  b a  a
  a   b  a  a
  h  h   h  h""",
"""          aa
         aaa
       aaaab     a
   hhaaaaaabb   aa
 hhhaaaaabaabbaaab
aarkaaabbabbbbbbb
 wwwwbbbwwwwb  ba
  kwkwkwaw      aa
   rrrr  ab       a
          ab""",
"""       g
      gah
      haa
     haaab
ghhaaagaaaahhhg
 aaaawkawkaaaa
   baaagaabb
     ababa
    aa   aa
   ag     ga""",
"""         r  r
      hh rrr
     hhha r  g
    hhaabaagg
  hhaaabbabhh
 hhhaabbaahhab
 haaabbbbababb
aaaabbaabbabbbb
bbbbbbbbbbbbbbb
  bbbbbbbbbb""",
"""      gg
    ggwwg
  ghwaaaagg
 ghhhaababag
gahaabbabbabg
bbbbbbbbbbbbb""",
"""  w     w
  wwgggww
  wgwwwgw
  wkwrwkw
  wwwwwww
   aaaaa aaa
   wggww
gghhhhhhhhhhhgg
 aarararaaraa
 bbbbbbbbbbb
   rrrrrrr""",
"""      g
  r   r    r
  r raa   rr
g arr a  ar
a  a  a  a  g
 aba  a ar aa
  baabaa  aa
    babaaa
   bbbbbb""",
""" aa      a
 haa   aaah
 hhaa aaaah
  haaaababb
  aaaabbbb
   abbbbb
    bbb""",
"""    g    g
    g   gg
r   rr ggr
ar  ra rr
 aaraa r
   aaa ra
    aaaa
    bbb"""]
const MAIN=["88c9d5","ffb740","47eac6","dc6042","b379d2","73c9fc","628ab6","ff785d","537882","c47d46","dc6942","fc8061","ea7150","57b79a"]
const SHADE=["36607c","c76336","186788","8f3540","633d91","5366a6","294266","9c3a53","263f54","784253","803f37","ad4950","9b3449","226860"]
var cache={}
func sprite(i,dim=false,step=0):
	var id=i*10+int(dim)*4+step
	if cache.has(id): return cache[id]
	var rows=PATTERNS[i].split("\n")
	var w=0
	for row in rows: w=maxi(w,row.length())
	var img=Image.create_empty(w+4,rows.size()+4,false,Image.FORMAT_RGBA8)
	var pal={"a":Color(MAIN[i]),"b":Color(SHADE[i]),"k":Color("0c2035"),"h":Color(MAIN[i]).lightened(.48),"w":Color("fff2cf"),"g":Color("ffd06d"),"r":Color("ff6749")}
	for border in [true,false]:
		for y in rows.size():
			for x in rows[y].length():
				var ch=rows[y][x]
				if ch==" ": continue
				var a=x+2
				var b=y+2
				if i in [0,2,6] and x>w*.65: b+=step-1
				if i in [4,5] and y>6: a+=step-1
				if i==3 and (x<3 or x>w-4): b+=step-1
				if i==10 and step==0 and ch=="k": ch="b"
				if border:
					for v in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]: img.set_pixel(a+v.x,b+v.y,pal.k)
				else:
					var c=pal[ch]
					if dim: c=c.lerp(Color("44546a"),.62)
					img.set_pixel(a,b,c)
	cache[id]=ImageTexture.create_from_image(img)
	return cache[id]