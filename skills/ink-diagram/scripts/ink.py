import math
INK='#1F1F1F'; SUB='#4B4B4B'; RED='#C8473B'; GREY='#9A9A9A'
def t(x,y,s,size=14,fill=INK,anchor='middle',weight='normal'):
    return f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}">{s}</text>'
def rbox(x,y,w,h,stroke=INK,fill='#FFFFFF',hatch=False,dash=None,sw=2):
    da=f' stroke-dasharray="{dash}"' if dash else ''
    r=[f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="14" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{da}/>']
    if hatch:
        ix,iy,iw,ih=x+7,y+7,w-14,h-14
        s=-ih
        while s<iw:
            x1,y1,x2,y2=ix+s,iy+ih,ix+s+ih,iy
            if x1<ix: y1-=ix-x1; x1=ix
            if x2>ix+iw: y2+=x2-(ix+iw); x2=ix+iw
            r.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{stroke}" stroke-opacity="0.35" stroke-width="1"/>')
            s+=11
    if not dash:
        r.append(f'<rect x="{x+1.5}" y="{y-1.2}" width="{w-2}" height="{h+1.5}" rx="16" fill="none" stroke="{stroke}" stroke-width="1.1" stroke-opacity="0.7"/>')
    return r
def label_bg(x,y,w,h=18):
    return f'<rect x="{x-w/2}" y="{y-h+4}" width="{w}" height="{h}" fill="#FFFFFF" stroke="none"/>'
def _head(x1,y1,x2,y2,c,sw):
    a=math.atan2(y2-y1,x2-x1); L=11
    p=lambda d:(x2-L*math.cos(a+d),y2-L*math.sin(a+d))
    (ax,ay),(bx,by)=p(0.45),p(-0.45)
    return f'<polyline points="{ax:.1f},{ay:.1f} {x2},{y2} {bx:.1f},{by:.1f}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>'
def arrow(pts,c=INK,sw=1.8,dash=None):
    da=f' stroke-dasharray="{dash}"' if dash else ''
    d=' '.join(f'{x},{y}' for x,y in pts)
    return f'<polyline points="{d}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"{da}/>'+_head(*pts[-2],*pts[-1],c,sw)
def curve(x1,y1,x2,y2,bend=10,c=INK,sw=1.8,dash=None):
    mx,my=(x1+x2)/2,(y1+y2)/2; dx,dy=x2-x1,y2-y1; n=math.hypot(dx,dy) or 1
    cx,cy=mx-dy/n*bend,my+dx/n*bend
    da=f' stroke-dasharray="{dash}"' if dash else ''
    tx,ty=x2-(x2-cx)*0.2,y2-(y2-cy)*0.2
    return f'<path d="M{x1} {y1} Q{cx:.1f} {cy:.1f} {x2} {y2}" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round"{da}/>'+_head(tx,ty,x2,y2,c,sw)
S='fill="none" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"'
def i_file(x,y,c=INK,w=22,h=28):
    f=7
    return f'<path d="M{x} {y} H{x+w-f} L{x+w} {y+f} V{y+h} H{x} Z M{x+w-f} {y} V{y+f} H{x+w}" stroke="{c}" {S}/>'
def i_doclist(x,y,c=INK):
    r=i_file(x,y,c,26,32)
    for k in range(3): r+=f'<line x1="{x+5}" y1="{y+12+k*6}" x2="{x+19}" y2="{y+12+k*6}" stroke="{c}" stroke-width="1.6" stroke-linecap="round"/>'
    return r
def i_term(x,y,c=INK):
    return (f'<rect x="{x}" y="{y}" width="34" height="24" rx="3" stroke="{c}" {S}/>'
            f'<line x1="{x}" y1="{y+6}" x2="{x+34}" y2="{y+6}" stroke="{c}" stroke-width="1.4"/>'
            f'<polyline points="{x+6},{y+11} {x+11},{y+15} {x+6},{y+19}" stroke="{c}" {S}/><line x1="{x+14}" y1="{y+19}" x2="{x+22}" y2="{y+19}" stroke="{c}" stroke-width="1.8" stroke-linecap="round"/>')
def i_gpu(x,y,c=INK):
    r=f'<rect x="{x+5}" y="{y+5}" width="26" height="26" rx="3" stroke="{c}" {S}/><rect x="{x+12}" y="{y+12}" width="12" height="12" stroke="{c}" {S}/>'
    for k in range(3):
        o=x+11+k*7
        r+=f'<line x1="{o}" y1="{y}" x2="{o}" y2="{y+5}" stroke="{c}" stroke-width="1.6"/><line x1="{o}" y1="{y+31}" x2="{o}" y2="{y+36}" stroke="{c}" stroke-width="1.6"/>'
        o=y+11+k*7
        r+=f'<line x1="{x}" y1="{o}" x2="{x+5}" y2="{o}" stroke="{c}" stroke-width="1.6"/><line x1="{x+31}" y1="{o}" x2="{x+36}" y2="{o}" stroke="{c}" stroke-width="1.6"/>'
    return r
def i_gear(x,y,c=INK):
    cx,cy=x+16,y+16; r=f'<circle cx="{cx}" cy="{cy}" r="9" stroke="{c}" {S}/><circle cx="{cx}" cy="{cy}" r="3.5" stroke="{c}" {S}/>'
    for k in range(8):
        a=k*math.pi/4
        r+=f'<line x1="{cx+9*math.cos(a):.1f}" y1="{cy+9*math.sin(a):.1f}" x2="{cx+14*math.cos(a):.1f}" y2="{cy+14*math.sin(a):.1f}" stroke="{c}" stroke-width="2.4" stroke-linecap="round"/>'
    return r
def i_bins(x,y,c=INK):
    r=''
    for k in range(3):
        bx=x+k*15
        r+=f'<polyline points="{bx},{y+6} {bx},{y+26} {bx+12},{y+26} {bx+12},{y+6}" stroke="{c}" {S}/>'
        r+=f'<line x1="{bx+3}" y1="{y+21-k*4}" x2="{bx+9}" y2="{y+21-k*4}" stroke="{c}" stroke-width="1.6"/>'
    return r
def i_bolt(x,y,c=INK):
    return f'<polygon points="{x+14},{y} {x+3},{y+17} {x+11},{y+17} {x+8},{y+30} {x+20},{y+11} {x+12},{y+11}" stroke="{c}" {S}/>'
def i_chart(x,y,c=INK):
    r=f'<polyline points="{x},{y} {x},{y+26} {x+30},{y+26}" stroke="{c}" {S}/>'
    for k,h in enumerate([10,18,13]): r+=f'<rect x="{x+5+k*8}" y="{y+26-h}" width="5" height="{h}" stroke="{c}" {S}/>'
    return r
def i_user(x,y,c=INK):
    return f'<circle cx="{x+14}" cy="{y+8}" r="7" stroke="{c}" {S}/><path d="M{x+1} {y+30} Q{x+1} {y+17} {x+14} {y+17} Q{x+27} {y+17} {x+27} {y+30} Z" stroke="{c}" {S}/>'
def chip(x,y,s,c=INK):
    return f'<rect x="{x}" y="{y}" width="20" height="16" rx="3" fill="#FFFFFF" stroke="{c}" stroke-width="1.4"/>'+t(x+10,y+12,s,10,c)
def svg(w,h,b):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" font-family="Noto Sans SC"><rect width="{w}" height="{h}" fill="#FFFFFF"/>'+''.join(b)+'</svg>'
def i_db(x,y,c=INK,w=26,h=30):
    ry=5
    r=f'<ellipse cx="{x+w/2}" cy="{y+ry}" rx="{w/2}" ry="{ry}" stroke="{c}" {S}/>'
    r+=f'<line x1="{x}" y1="{y+ry}" x2="{x}" y2="{y+h-ry}" stroke="{c}" stroke-width="1.8"/><line x1="{x+w}" y1="{y+ry}" x2="{x+w}" y2="{y+h-ry}" stroke="{c}" stroke-width="1.8"/>'
    r+=f'<polyline points="{x},{y+h-ry} {x+4},{y+h-1.5} {x+w/2},{y+h} {x+w-4},{y+h-1.5} {x+w},{y+h-ry}" stroke="{c}" {S}/>'
    r+=f'<polyline points="{x},{y+h/2} {x+4},{y+h/2+3.5} {x+w/2},{y+h/2+5} {x+w-4},{y+h/2+3.5} {x+w},{y+h/2}" stroke="{c}" {S}/>'
    return r
def i_folder(x,y,c=INK):
    return f'<path d="M{x} {y+4} H{x+11} L{x+14} {y+8} H{x+32} V{y+26} H{x} Z" stroke="{c}" {S}/>'
def _tray(x,y,c):
    return f'<polyline points="{x},{y+18} {x},{y+30} {x+32},{y+30} {x+32},{y+18}" stroke="{c}" {S}/><polyline points="{x+8},{y+22} {x+24},{y+22}" stroke="{c}" {S}/>'
def i_in(x,y,c=INK):
    return _tray(x,y,c)+f'<line x1="{x+16}" y1="{y}" x2="{x+16}" y2="{y+16}" stroke="{c}" stroke-width="1.8" stroke-linecap="round"/><polyline points="{x+10},{y+10} {x+16},{y+16} {x+22},{y+10}" stroke="{c}" {S}/>'
def i_out(x,y,c=INK):
    return _tray(x,y,c)+f'<line x1="{x+16}" y1="{y+16}" x2="{x+16}" y2="{y}" stroke="{c}" stroke-width="1.8" stroke-linecap="round"/><polyline points="{x+10},{y+6} {x+16},{y} {x+22},{y+6}" stroke="{c}" {S}/>'
def i_dag(x,y,c=INK):
    pts=[(x+3,y+16),(x+17,y+5),(x+17,y+27),(x+31,y+16)]
    r=''
    for a,b2 in [(0,1),(0,2),(1,3),(2,3)]:
        r+=f'<line x1="{pts[a][0]}" y1="{pts[a][1]}" x2="{pts[b2][0]}" y2="{pts[b2][1]}" stroke="{c}" stroke-width="1.6"/>'
    for px,py in pts: r+=f'<circle cx="{px}" cy="{py}" r="4.5" fill="#FFFFFF" stroke="{c}" stroke-width="1.8"/>'
    return r
def i_host(x,y,c=INK):
    return (f'<rect x="{x}" y="{y}" width="24" height="9" rx="2" stroke="{c}" {S}/><rect x="{x}" y="{y+11}" width="24" height="9" rx="2" stroke="{c}" {S}/>'
            f'<circle cx="{x+19}" cy="{y+4.5}" r="1.2" fill="{c}"/><circle cx="{x+19}" cy="{y+15.5}" r="1.2" fill="{c}"/>')
