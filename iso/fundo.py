import math,random
W,H=2560,1600
random.seed(11)
s=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}"><defs><linearGradient id="c" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#14213a"/><stop offset=".45" stop-color="#3d4a74"/><stop offset=".68" stop-color="#b27f86"/><stop offset=".8" stop-color="#e9b48c"/></linearGradient><radialGradient id="s"><stop offset="0" stop-color="#ffe9c9" stop-opacity=".95"/><stop offset=".22" stop-color="#ffdcae" stop-opacity=".45"/><stop offset="1" stop-color="#ffcf9a" stop-opacity="0"/></radialGradient></defs><rect width="{W}" height="{H}" fill="url(#c)"/>']
for _ in range(110):
    y=random.random()**1.6*H*.42; s.append(f'<circle cx="{random.random()*W:.0f}" cy="{y:.0f}" r="{random.uniform(.8,2.1):.1f}" fill="#fff" opacity="{random.uniform(.2,.75)*(1-y/(H*.5)):.2f}"/>')
s.append(f'<circle cx="{W*.68}" cy="{H*.66}" r="620" fill="url(#s)"/><circle cx="{W*.68}" cy="{H*.66}" r="62" fill="#fff1da"/>')
cols=['#a8798c','#7b6588','#55537c','#37416a','#212d4f','#121b33']
for i,c in enumerate(cols):
    b=H*(.665+.058*i); a=95-6*i; p=[random.uniform(0,6.28) for _ in range(4)]
    pts=[]
    for x in range(0,W+20,20):
        t=x/W*6.283
        y=b-a*(.55*math.sin(t*(1.1+.25*i)+p[0])+.3*math.sin(t*(2.7+.3*i)+p[1])+.13*math.sin(t*6.1+p[2])+.05*math.sin(t*13+p[3]))
        pts.append(f'{x},{y:.1f}')
    s.append(f'<polygon points="0,{H} '+' '.join(pts)+f' {W},{H}" fill="{c}"/>')
s.append('</svg>'); open('fundo.svg','w').write('\n'.join(s))
