import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'scripts'))
from ink import *
b=[]
def g(x,y,sc,inner): return f'<g transform="translate({x},{y}) scale({sc})">{inner}</g>'
# 列：上游 | 输入流 | 推理引擎 | 输出流 | sinks | 下游
COL=[(30,240),(325,200),(595,200),(865,230),(1150,122),(1300,122)]
cx=[x+w/2 for x,w in COL]
R0,RH=56,80
Y,H=210,230
SH=100; IT=Y+22; LY=Y-22; MY=Y+H/2
# 站点侧：覆盖输入流 → sinks
sx0,sx1=cx[0]-120-14,COL[4][0]+COL[4][1]+14
b.append('<g>')
bx0,bx1,by=cx[0]-120,cx[3]+120,R0-16
b+= [f'<polyline points="{bx0},{by+10} {bx0},{by} {bx1},{by} {bx1},{by+10}" fill="none" stroke="{GREY}" stroke-width="1.6" stroke-dasharray="6 5" stroke-linejoin="round"/>']
b+= [f'<rect x="{(bx0+bx1)/2-90}" y="{by-11}" width="180" height="22" fill="#FFFFFF"/>', t((bx0+bx1)/2,by+5,'站点侧（框架之外）',14,SUB,'middle','bold')]
b.append('</g>')
def decl(x,w,title,sub,icon=i_gear):
    r=['<g>']+rbox(x,R0,w,RH)
    r+= [icon(x+16,R0+24), t(x+60,R0+38,title,14,INK,'start','bold')]
    for k,s in enumerate(sub): r.append(t(x+60,R0+58+k*16,s,11,SUB,'start'))
    return r+['</g>']
DW=240
b.append('<g>')
r=rbox(cx[0]-DW/2,R0,DW,RH); b+=r
b+= [i_term(cx[0]-DW/2+14,R0+28), t(cx[0]-DW/2+60,R0+38,'数据准备 prepare.sh',14,INK,'start','bold'), t(cx[0]-DW/2+60,R0+58,'write_manifest',11,SUB,'start')]
b.append('</g>')
b+= decl(cx[1]-DW/2,DW,'输入协议 InputSpec',['InputPipeline · RowRenderer'],i_in)
b+= decl(cx[2]-DW/2,DW,'工作流 Workflow',['stage_workflow() → Stage 图'],i_dag)
b+= decl(cx[3]-DW/2,DW,'输出协议 OutputSpec',['schema · build_row · sinks'],i_out)
# MATT 推理数据（数据列，细框，标题在框下）
x,w=COL[0]
b.append('<g>')
b+= rbox(x,Y,w,H,GREY,'#FFFFFF',dash='7 6',sw=1.5)+[f'<rect x="{cx[0]-70}" y="{Y-10}" width="140" height="20" fill="#FFFFFF"/>', t(cx[0],Y+5,'MATT 推理数据',14,SUB,'middle','bold')]
b+= [i_doclist(cx[0]-13,Y+24), t(cx[0],Y+76,'_manifest.json',11,SUB), t(cx[0],Y+92,'part 清单 · 行数 · data_version',10,SUB)]
b+= [i_db(cx[0]-80,Y+124)]
fc=[cx[0]-22,cx[0]+6,cx[0]+34]
for c in fc: b+= [i_file(c-11,Y+124)]
b+= [t(cx[0]-67,Y+172,'HDFS',10,SUB), t(fc[1],Y+172,'part-0…2.parquet',10,SUB), t(cx[0],Y+204,'源数据当前只支持 parquet',10,SUB)]
b.append('</g>')
# 输入流
x,w=COL[1]
b.append('<g>')
b+= rbox(x,Y,w,H,RED,'#FFFFFF',hatch=True)
b+= [i_doclist(cx[1]-13,IT,RED), t(cx[1],Y+90,'MATT 输入流',16,weight='bold')]
# 迷你流程：manifest → part → RowRenderer → SampleRow
FX=COL[1][0]; FY=Y+128
p1,p2,p3=FX+34,FX+100,FX+166
b+= [g(p1-10,FY,0.78,i_doclist(0,0))]
b+= [g(p2-16,FY+2,0.7,i_file(0,0)), g(p2-6,FY+2,0.7,i_file(0,0)), g(p2+4,FY+2,0.7,i_file(0,0))]
for k,sv in enumerate(['0','1']): b+= [chip(p3-10,FY-2+k*20,sv)]
b+= [arrow([(p1+16,FY+12),(p2-22,FY+12)],INK,1.4), arrow([(p2+24,FY+12),(p3-16,FY+12)],INK,1.4)]
b+= [t(p1,FY+54,'manifest',10,SUB), t(p2,FY+54,'按 part 读',10,SUB), t(p3,FY+54,'SampleRow',10,SUB)]
b+= [t((p2+p3)/2+4,FY-2,'渲染',9,SUB)]
b+= [t(cx[1],Y+206,'RowRenderer 逐行渲染',11,SUB)]
b.append('</g>')
# 推理引擎
x,w=COL[2]
b.append('<g>')
b+= rbox(x,Y,w,H)
b+= [i_gpu(cx[2]-18,IT), t(cx[2],Y+90,'MATT 推理引擎',16,weight='bold'), t(cx[2],Y+118,'逐行跑 Stage 图，乱序完成',12,SUB)]
for k,s in enumerate(['0','1','0','2','1']): b+= [chip(cx[2]-62+k*26,Y+140,s,GREY)]
b+= [t(cx[2],Y+176,'↓',14,SUB)]
for k,s in enumerate(['2','0','1','1','0']): b+= [chip(cx[2]-62+k*26,Y+186,s)]
b.append('</g>')
# 输出流
x,w=COL[3]
b.append('<g>')
b+= rbox(x,Y,w,H,RED,'#FFFFFF',hatch=True)
b+= [i_bins(cx[3]-21,IT+4,RED), t(cx[3],Y+90,'MATT 输出流',16,weight='bold')]
# 迷你流程：行 → 每 part 一个 WAL → 收齐 commit → 账单
OX=COL[3][0]; OY=Y+128
q1,q2,q3,q4=OX+30,OX+86,OX+156,OX+204
for k,sv in enumerate(['2','0']): b+= [chip(q1-10,OY-2+k*20,sv)]
for k in range(3):
    fx=q2-30+k*22
    b+= [g(fx,OY+1,0.68,i_file(0,0)), t(fx+7.5,OY+33,f'P{k}',8,SUB)]
b+= [f'<circle cx="{q3}" cy="{OY+12}" r="11" fill="none" stroke="{INK}" stroke-width="1.8"/>',
     f'<polyline points="{q3-5},{OY+12} {q3-1},{OY+16} {q3+6},{OY+7}" fill="none" stroke="{INK}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>']
b+= [g(q4-10,OY,0.78,i_doclist(0,0))]
b+= [arrow([(q1+14,OY+12),(q2-34,OY+12)],INK,1.4), arrow([(q2+36,OY+12),(q3-15,OY+12)],INK,1.4), arrow([(q3+13,OY+12),(q4-14,OY+12)],INK,1.4)]
b+= [t(q1,OY+54,'逐行',10,SUB), t(q2,OY+54,'按 part 写 WAL',10,SUB), t(q3,OY+54,'收齐 commit',10,SUB), t(q4,OY+54,'账单',10,SUB)]
b+= [t(cx[3],Y+206,'全部 sink 成功才入账',11,SUB)]
b.append('</g>')
# sinks / 下游
ys=[Y,Y+H-SH]; mid=[y+SH/2 for y in ys]
x,w=COL[4]
b.append('<g>')
b+= rbox(x,ys[0],w,SH); b+= [g(cx[4]-8,ys[0]+16,0.72,i_file(0,0)), t(cx[4],ys[0]+60,'ParquetSink',12,weight='bold'), t(cx[4],ys[0]+78,'HDFS · result-*',9,SUB)]
b+= rbox(x,ys[1],w,SH); b+= [g(cx[4]-7,ys[1]+16,0.72,i_bolt(0,0)), t(cx[4],ys[1]+60,'RedisSink',12,weight='bold'), t(cx[4],ys[1]+78,'只写 ok 行',9,SUB)]
b.append('</g>')
x,w=COL[5]
b.append('<g>')
b+= rbox(x,ys[0],w,SH); b+= [g(cx[5]-11,ys[0]+18,0.72,i_chart(0,0)), t(cx[5],ys[0]+60,'离线任务',12,weight='bold'), t(cx[5],ys[0]+78,'RL 取样 · 分析',9,SUB)]
b+= rbox(x,ys[1],w,SH); b+= [g(cx[5]-10,ys[1]+16,0.72,i_user(0,0)), t(cx[5],ys[1]+60,'线上服务',12,weight='bold'), t(cx[5],ys[1]+78,'读 Redis',9,SUB)]
b.append('</g>')
# 竖向：声明 → 组件
b.append('<g>'); b+= [arrow([(cx[0],R0+RH),(cx[0],Y-12)],INK,1.4,'5 4'), t(cx[0]+8,LY,'执行',11,SUB,'start')]; b.append('</g>')
for i,lab in [(1,'声明'),(2,'每行按 Stage 图执行'),(3,'定义 output schema')]:
    b.append('<g>'); b+= [arrow([(cx[i],R0+RH),(cx[i],Y-6)],INK,1.4,'5 4'), t(cx[i]+8,LY,lab,11,SUB,'start')]; b.append('</g>')
b.append('<g>'); b+= [arrow([(cx[3]+DW/2,R0+RH/2),(cx[4],R0+RH/2),(cx[4],Y-6)],INK,1.4,'5 4'), t(cx[4]+8,LY,'声明 sinks',11,SUB,'start')]; b.append('</g>')
# 横向
def gap(i): return COL[i][0]+COL[i][1]+4, COL[i+1][0]-4
b.append('<g>'); a,c=gap(0); b+= [curve(a,MY,c,MY,-5), t((a+c)/2,MY-12,'manifest',11,SUB), t((a+c)/2,MY+22,'+ part',11,SUB)]; b.append('</g>')
b.append('<g>'); a,c=gap(1); b+= [curve(a,MY,c,MY,-5), t((a+c)/2,MY-12,'SampleRow',11,SUB)]; b.append('</g>')
b.append('<g>'); a,c=gap(2); b+= [curve(a,MY,c,MY,-5), t((a+c)/2,MY-12,'逐行结果',11,SUB)]; b.append('</g>')
b.append('<g>'); a,c=gap(3); b+= [curve(a,mid[0],c,mid[0],-5), t((a+c)/2,mid[0]-12,'commit',11,SUB), curve(a,mid[1],c,mid[1],-5), t((a+c)/2,mid[1]-12,'commit',11,SUB)]; b.append('</g>')
b.append('<g>'); a,c=gap(4); b+= [curve(a,mid[0],c,mid[0],-5), curve(a,mid[1],c,mid[1],-5)]; b.append('</g>')
# 产出标题（与推理数据对称）
W=COL[5][0]+COL[5][1]+20
open('matt_io_overview.svg','w').write(svg(W,Y+H+20,b)); print(W,Y+H+20)
