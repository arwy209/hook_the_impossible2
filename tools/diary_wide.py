import numpy as np,wave,glob,re,subprocess
ff=glob.glob('clip_deps/**/ffmpeg*.exe',recursive=True)[0]
def audio(fn):
 w=wave.open(fn,'rb'); arr=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float).reshape(-1,w.getnchannels())/32768
 if w.getframerate()!=48000:
  t=np.arange(len(arr)*48000//w.getframerate())*w.getframerate()/48000
  arr=np.stack([np.interp(t,np.arange(len(arr)),c) for c in arr.T],1)
 return arr

import sys
mobile='mobile' in sys.argv
name='Hook-XHS-'+('Portrait' if mobile else 'Wide')
# Source start, frames, edit frames, insert crop (x, y, width, height).
cuts=[
('我把鱼放了',[(370,54,44,207,125,200,126)]),
('鱼没放过我',[(424,22,44,213,125,200,126)]),
('它本来不会放电',[(120,58,44,110,120,250,158),(193,40,44,110,120,250,158)]),
('我拿了只雷虾当饵',[(241,63,66,193,118,250,158)]),
('它吃完就学会了',[(304,73,66,206,115,250,158)]),
('松线，它就来打我',[(377,70,66,200,115,250,158)]),
('那我把电钓回来呢？',[(447,42,66,185,105,250,158)]),
('这回轮到我了',[(489,66,66,140,105,250,158)]),
('同一条鱼，换个选法',[(2040,93,66,193,115,250,158)]),
('拉上船，挂到链子上打',[(2133,65,44,162,115,250,158),(2198,69,66,195,80,400,252)]),
('还可以拿自己的血当饵',[(575,60,44,185,112,250,158),(726,87,66,20,45,400,252)]),
('重开三次，海图长这样',[(a,45,44,121,65,350,220) for a in (2300,2495,2690)]),
('开局三选一，这次选哪件？',[(a,42,33,145,42,350,220) for a in (2345,2540,2735)]),
('燕尾叉，往两边射出飞刺',[(2405,78,66,185,83,350,220)]),
('鲸枪，一钩穿一排',[(2600,76,66,198,85,350,220)]),
('爆珠，收钩时炸开',[(2795,89,66,189,83,350,220)]),
('再把夺来的电接到钩上',[(979,86,66,99,44,421,265)]),
('第二片海，钓上来的是它',[(3367,56,44,206,57,300,189),(3423,100,66,126,42,420,265)]),
('第六片海……',[(3584,56,44,200,60,300,189),(3640,112,88,102,42,430,270)]),
('我还试着钓了下月亮的倒影',[(1132,60,44,198,100,250,158),(1333,83,66,175,100,250,158)]),
('月亮真被我钓走了',[(1490,76,66,166,70,250,158)]),
('海黑了，鱼钩却多了一把',[(1566,56,44,116,90,300,189),(1622,78,66,50,65,432,272)]),
('下一局，装备得重新攒',[(2495,44,33,121,65,350,220),(2540,48,44,145,42,350,220)]),
('钓上船的鱼，水族馆里还留着',[(3173,54,44,45,57,365,230),(3227,51,44,48,60,365,230)]),
('剩下的问号，下一局再钓',[(3278,75,77,230,57,365,230)])]
N=sum(shot[2] for _,shots in cuts for shot in shots)
events=re.findall(r'SFX (\d+) (\w+)',''.join(open(log,encoding='utf-8-sig').read() for log in ['show14.log','wide.log']))
m=np.zeros((N*1600,2));start=0;last={};layers=[];refs=[];ix=0
def time(n):
 t=round(n*100/30);return f'0:{t//6000:02}:{(t//100)%60:02}.{t%100:02}'
ass="""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1440
[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Line,Microsoft YaHei,65,&H00E7F5FF,&H00FFFFFF,&H00142431,&H00000000,-1,0,0,0,100,100,3,0,1,1,0,5,0,0,0,1
[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""

def caption(a,b,y,size,txt,col='F1F7FF',fade=75):
 global ass
 if txt:
  ass+=f'Dialogue: 0,{time(a)},{time(b)},Line,,0,0,0,,'+r'{\pos(540,'+str(y)+r')\fad('+str(fade)+r',25)\fscx88\fscy88\t(0,85,\fscx104\fscy104)\t(85,150,\fscx100\fscy100)\bord6\shad5\fs'+str(size)+r'\c&H'+col+'&}'+txt+'\n'
marks=[]
if not mobile:ass=ass.replace("1080","1920").replace("1440","1080")
for j,(title,shots) in enumerate(cuts):
 marks.append(start)
 for a,count,duration,x,y,w,h in shots:
  refs.extend(['-threads','1','-framerate','30','-start_number',str(a),'-t',str(count/30),'-i','take14/demo%04d.png'])
  vf=f'[{ix}:v]trim=end_frame={count},settb=1/3000,setpts=N*100*{duration}/{count},tpad=stop_mode=clone:stop_duration=0.5,fps=30,trim=end_frame={duration},setpts=PTS-STARTPTS'
  if mobile:
   vf+=f',split=2[detail{ix}][wide{ix}];[detail{ix}]crop={w}:{h}:{x}:{y},scale=1080:680:flags=neighbor,pad=1080:832:0:0:color=0x0b2333[d{ix}];[wide{ix}]scale=1080:608:flags=neighbor[b{ix}];[d{ix}][b{ix}]vstack'
  else:vf+=',scale=1920:1080:flags=neighbor'
  layers.append(vf+f'[v{ix}]')
  ix+=1
  for idx,k in events:
   t=int(idx)
   if not a<=t<a+count:continue
   frame=start+round((t-a)*duration/count)
   if frame-last.get(k,-100)<4:continue
   last[k]=frame
   sound=audio('clipfx/'+k+'.wav')
   i=1600*frame;L=min(len(sound),len(m)-i)
   vol={'ratchet':.15,'hit':.35,'hurt':.38,'electric':.47,'kill':.48,'steal':1.,'record':.8,'glass':.39}.get(k,.64)
   m[i:i+L]+=.65*vol*sound[:L]
  start+=duration
 print(time(marks[-1]),title)
 caption(marks[-1],start,754 if mobile else (1010 if j in [17,18,23,24] else (794 if j in [11,22] else 875)),min(74,1040//len(title)) if mobile else 66,title,'88D7FF' if j in [1,4,7,9,13,14,15,20,24] else 'F0FBFF',0)
if not mobile:ass=ass.replace('pos(540,','pos(960,')
open('wide14.ass','w',encoding='utf-8-sig').write(ass)
track=audio('music-144s-edafb86663c3.wav')
# Change instrumentation on the grab and lunar lift. Cut on a two-beat grid.
for a,b,offset in [(0,6,0),(6,11,48.08),(11,13,12.02),(13,19,61.42),(19,22,26.4),(22,25,3.0)]:
 start=marks[a]*1600;stop=marks[b]*1600 if b<len(marks) else len(m)
 t=offset*48000+np.arange(stop-start)*(60/162)/(11/30)
 bg=np.stack([np.interp(t,np.arange(len(track)),c) for c in track.T],1)
 bg=bg*.105/max(.01,bg.std())
 bg[:850]*=np.linspace(.1,1,850)[:,None];bg[-7900:]*=np.linspace(1,0,7900)[:,None]
 m[start:stop]+=bg
# Thin the score for the instant before a reversal.
for k in [6,11,13,19,22]:
 i=marks[k]*1600
 m[i-11200:i]*=np.linspace(.95,.05,11200)[:,None]
m[-21000:]*=np.linspace(1,0,21000)[:,None]
with wave.open('wide14.wav','wb') as file:
 file.setparams((2,2,48000,0,'NONE',''));file.writeframes((np.tanh(m*1.65)*29900).astype('<i2').tobytes())
layers.append(''.join('[v%d]'%i for i in range(ix))+f"concat=n={ix}:v=1:a=0,ass=wide14.ass[v]")
out=name+'.mp4'
subprocess.run([ff,'-loglevel','warning','-filter_complex_threads','3','-y',*refs,'-i','wide14.wav','-filter_complex',';'.join(layers),'-map','[v]','-map',str(ix)+':a','-c:v','libx264','-threads','5','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',out],check=True)
print(N,N/30)
