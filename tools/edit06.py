import numpy as np,wave,glob,re,subprocess
ff=glob.glob('clip_deps/**/ffmpeg*.exe',recursive=True)[0]
cuts=[
("我放了它，它却|电我？",[(415,486)]),
("原来它吃了我的|雷虾",[(118,145),(202,235),(235,264)]),
("用雷虾当饵，|猎物也会放电",[(291,344),(376,401)]),
("出水前弃竿，|只赔掉鱼饵",[(2660,2749)]),
("破水后放线，|它就调头反扑",[(385,462)]),
("等它收招，|把电夺回来",[(462,550)]),
("换个选择，|把它拉上船",[(2272,2301),(2356,2395)]),
("挂上鱼链，|让它替你打",[(2395,2455)]),
("想钓大家伙？|拿两格血当饵",[(567,630),(702,736)]),
("这一竿，钓出了|6.55 米的皇带鱼",[(827,897)]),
("钓鱼肉鸽  |  每局海图重排",[(2483,2508),(2536,2561),(2589,2614)]),
("随机装备，|开局三选一",[(2455,2483),(2508,2536),(2561,2589)]),
("海里还有什么|能钓走？",[(1117,1169),(1273,1301)]),
("钓走月亮，|整片海陷入黑暗",[(1421,1505)]),
("钓走漩涡，|海水不再拉你",[(2785,2830),(2967,2997),(3136,3184)]),
("现在轮到你|把敌人卷过来",[(3184,3262)]),
("六片海，|六位海主",[(1520,1554),(1601,1625),(1717,1760),(1844,1883)]),
("碎棘追敌，|电弧连锁",[(977,1059)]),
("镜鳞 × 失月  |  碎棘镜射",[(3632,3718)]),
("",[(3750,3827)]),
("刷新纪录，|填满水族馆",[(3319,3428)]),
("",[(3428,3544)])]
def audio(fn):
 w=wave.open(fn,'rb'); arr=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float).reshape(-1,w.getnchannels())/32768
 if w.getframerate()!=48000:
  t=np.arange(len(arr)*48000//w.getframerate())*w.getframerate()/48000
  arr=np.stack([np.interp(t,np.arange(len(arr)),c) for c in arr.T],1)
 return arr

N=sum(b-a for _,ranges in cuts for a,b in ranges)
events=re.findall(r'SFX (\d+) (\w+)',open('show06.log',encoding='utf-8-sig').read())
m=np.zeros((N*1600,2));start=0;last={};layers=[];refs=[];ix=0
def time(n):
 t=round(n*100/30);return f'0:{t//6000:02}:{(t//100)%60:02}.{t%100:02}'
ass="""[Script Info]
ScriptType: v4.00+
PlayResX: 1920
PlayResY: 1080
[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Line,Microsoft YaHei,65,&H00E7F5FF,&H00FFFFFF,&H00142431,&H00000000,-1,0,0,0,100,100,3,0,1,1,0,5,0,0,0,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
marks=[]
for title,parts in cuts:
 marks.append(start)
 print(time(start),title)
 for a,b in parts:
  refs.extend(['-framerate','30','-start_number',str(a),'-t',str((b-a)/30),'-i','take06/demo%04d.png'])
  zoom=a in [415,118,202,376,462,2272,702,2483,2536,2589,2455,2508,2561,1273,2785,2967,3184,1520,1601,1717]
  pre='crop=480:270:80:38,' if zoom else ''
  layers.append(f'[{ix}:v]trim=end_frame={b-a},{pre}scale=1920:1080:flags=neighbor,setpts=PTS-STARTPTS[v{ix}]')
  ix+=1
  for idx,k in events:
   t=int(idx)
   if not a<=t<b:continue
   frame=start+t-a
   if frame-last.get(k,-100)<4:continue
   last[k]=frame
   sound=audio('clipfx/'+k+'.wav')
   i=1600*frame;L=min(len(sound),len(m)-i)
   vol={'ratchet':.22,'hit':.4,'hurt':.33,'electric':.49,'kill':.6,'steal':1.32,'record':.94,'glass':.39}.get(k,.75)
   m[i:i+L]+=vol*sound[:L]
  start+=b-a
 if title:
  bits=title.split('|');sub=bits[0]+r'{\c&H76D4FF&}'+bits[1]+r'{\c&HE7F5FF&}'+''.join(bits[2:])
  ass+=f'Dialogue: 0,{time(marks[-1])},{time(start)},Line,,0,0,0,,'+r'{\pos(960,1010)\fad(90,80)}'+sub+'\n'
open("lines.ass",'w',encoding='utf-8-sig').write(ass)
for k,end,name in [(0,6,'fight'),(6,12,'sea1'),(12,16,'night'),(16,20,'boss'),(20,22,'end')]:
 start=marks[k]*1600;stop=marks[end]*1600 if end<len(marks) else len(m)
 bg=audio('reelproj/art/audio/'+name+'.wav');bg=np.tile(bg,(3,1))[:stop-start]
 bg=bg*.085/max(.01,bg.std())
 bg[:4500]*=np.linspace(.1,1,4500)[:,None];bg[-15000:]*=np.linspace(1,0,15000)[:,None]
 m[start:stop]+=bg
m[:1000]*=np.linspace(0,1,1000)[:,None];m[-10240:]*=np.linspace(1,0,10240)[:,None]
with wave.open('mix06.wav','wb') as w:
 w.setparams((2,2,48000,0,'NONE',''));w.writeframes((np.tanh(m*1.7)*30100).astype('<i2').tobytes())

layers.append(''.join('[v%d]'%i for i in range(ix))+f"concat=n={ix}:v=1:a=0,drawbox=x=545:y=948:w=880:h=132:color=0x091728:t=fill:enable='lt(n,{marks[19]})+between(n,{marks[20]},{marks[21]-1})',drawbox=x=0:y=948:w=1920:h=132:color=0x091728:t=fill:enable='lt(n,{marks[7]})+between(n,{marks[8]},{marks[17]-1})+between(n,{marks[20]},{marks[21]-1})',ass=lines.ass[v]")
out='Hook-the-Impossible-Trailer.mp4'
subprocess.run([ff,'-loglevel','warning','-filter_complex_threads','3','-y',*refs,'-i','mix06.wav','-filter_complex',';'.join(layers),'-map','[v]','-map',str(ix)+':a','-c:v','libx264','-threads','5','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',out],check=True)
print(N,N/30)