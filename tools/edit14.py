import numpy as np,wave,glob,re,subprocess
ff=glob.glob('clip_deps/**/ffmpeg*.exe',recursive=True)[0]
def audio(fn):
 w=wave.open(fn,'rb'); arr=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float).reshape(-1,w.getnchannels())/32768
 if w.getframerate()!=48000:
  t=np.arange(len(arr)*48000//w.getframerate())*w.getframerate()/48000
  arr=np.stack([np.interp(t,np.arange(len(arr)),c) for c in arr.T],1)
 return arr

# native footage, 30 fps. (source frame, source length, horizontal focus, width, edit length)
cuts=[
("我把这条鱼放了",[(380,22,305,180,22),(402,22,310,180,22)]),
("它把我电了",[(424,16,311,150,33),(438,5,265,150,11)]),
("怪我。",[(112,22,235,180,22)]),
("我用了会放电的虾当饵",[(163,22,242,180,22),(194,24,248,150,22),(256,34,331,216,22)]),
("它吃了",[(290,13,332,216,22),(303,19,366,150,22)]),
("它也会了",[(364,22,316,180,22),(386,22,317,180,22)]),
("",[(409,22,309,180,22),(431,9,311,150,22)]),
("能把电钓回来吗？",[(439,13,285,216,33),(452,17,280,216,33)]),
("现在是我的了",[(477,22,265,216,22),(499,11,261,150,22),(510,25,256,180,22)]),
("换个选法，这次不松线",[(2050,35,310,180,22),(2120,22,310,180,22),(2175,22,280,180,22)]),
("直接拿鱼打",[(2197,18,385,270,22),(2215,13,430,216,22),(2228,20,455,180,22)]),
("换我的血当饵呢？",[(570,37,335,216,22),(607,23,319,216,22),(729,16,248,270,22)]),
("…有点大",[(745,22,226,216,22),(767,21,245,270,22),(810,22,365,270,22)]),
("后期，整片海都在放电",[(990,22,370,360,22),(1012,14,360,360,22),(1026,22,308,360,22)]),
("还有个东西想试试",[(1129,32,335,216,22),(1161,22,338,216,22),(1320,18,307,180,22)]),
("月亮的倒影",[(1338,22,310,180,22),(1360,33,302,150,44)]),
("",[(1507,32,285,180,22),(1539,22,282,180,44)]),
("好吧，天黑了",[(1561,36,274,270,33),(1597,26,270,270,22)]),
("还多了个钩",[(1624,9,270,360,11),(1633,4,270,360,33),(1652,8,268,270,22)]),
("Hook the Impossible",[(1370,55,305,180,55)])]
N=sum(shot[-1] for _,shots in cuts for shot in shots)
events=re.findall(r'SFX (\d+) (\w+)',open('show14.log',encoding='utf-8-sig').read())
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
for j,(title,shots) in enumerate(cuts):
 marks.append(start)
 for a,count,x,w,duration in shots:
  refs.extend(['-threads','1','-framerate','30','-start_number',str(a),'-t',str(count/30),'-i','take14/demo%04d.png'])
  h={150:200,180:240,216:240,270:244,360:272}[w]
  top={150:88,180:66,216:65,270:66,360:42}[w]
  if a in [2215,2228]:h=200;top=109
  if a==810:top=49
  if a==1633:top=44
  scale=1080/w
  height=round(h*scale/2)*2
  layers.append(f'[{ix}:v]trim=end_frame={count},crop={w}:{h}:{x-w//2}:{top},scale=1080:{height}:flags=neighbor,pad=1080:1440:0:(oh-ih)/2:color=0x07192a,settb=1/3000,setpts=N*100*{duration}/{count},tpad=stop_mode=clone:stop_duration=0.5,fps=30,trim=end_frame={duration},setpts=PTS-STARTPTS[v{ix}]')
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
 caption(marks[-1],start,300 if j!=13 else 178,91 if len(title)<10 else 73,title,'88D7FF' if j in [1,5,8,10,15,18] else 'F0FBFF',0)
caption(marks[-1],N,1110,48,'钓鱼肉鸽  /  开发日常 01','A4F0E5')
open('tide14.ass','w',encoding='utf-8-sig').write(ass)
track=audio('music-144s-edafb86663c3.wav')
# Change instrumentation on the grab and lunar lift. Cut on a two-beat grid.
for a,b,offset in [(0,7,0),(7,14,48.08),(14,16,12.02),(16,20,26.4)]:
 start=marks[a]*1600;stop=marks[b]*1600 if b<len(marks) else len(m)
 t=offset*48000+np.arange(stop-start)*(60/162)/(11/30)
 bg=np.stack([np.interp(t,np.arange(len(track)),c) for c in track.T],1)
 bg=bg*.115/max(.01,bg.std())
 bg[:850]*=np.linspace(.1,1,850)[:,None];bg[-7900:]*=np.linspace(1,0,7900)[:,None]
 m[start:stop]+=bg
# Thin the score for the instant before a reversal.
for k in [7,14,16]:
 i=marks[k]*1600
 m[i-11200:i]*=np.linspace(.95,.05,11200)[:,None]
m[-21000:]*=np.linspace(1,0,21000)[:,None]
with wave.open('tide14.wav','wb') as file:
 file.setparams((2,2,48000,0,'NONE',''));file.writeframes((np.tanh(m*1.65)*29900).astype('<i2').tobytes())
layers.append(''.join('[v%d]'%i for i in range(ix))+f"concat=n={ix}:v=1:a=0,ass=tide14.ass[v]")
out='Hook-Diary-01.mp4'
subprocess.run([ff,'-loglevel','warning','-filter_complex_threads','3','-y',*refs,'-i','tide14.wav','-filter_complex',';'.join(layers),'-map','[v]','-map',str(ix)+':a','-c:v','libx264','-threads','5','-preset','veryfast','-crf','15','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k','-movflags','+faststart',out],check=True)
print(N,N/30)
