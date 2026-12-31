extends Node
const NOTES={"rage":[168,43,.74],"open":[820,1260,.16],"boss":[48,113,1.5],"victory":[330,1320,1.05],"tap":[530,710,.09],"cast":[660,160,.17],"loss":[370,92,.3],
	"catch":[440,900,.38],"in":[460,660,.14],"out":[320,196,.14],
	"hit":[162,66,.11],"kill":[220,650,.21],"hurt":[191,42,.38],"danger":[140,285,.42]}
const FX={
	"crack":[320,54,.27,.48,1],
	"ratchet":[580,240,.055,.7,1],"strain":[460,1040,.19,.16,2],"snap":[980,65,.27,.68,2],
	"chomp":[220,46,.18,.57,2],"gulp":[420,75,.38,.12,3],"splash":[220,65,.52,.9,4],
	"record":[580,1050,.57,.02,3],"lockon":[890,1070,.14,.08,1],"steal":[190,1180,.56,.17,3],
	"breakwater":[270,35,.51,.69,3],"sigil":[760,320,.1,.07,1],"bite":[310,780,.23,.18,2],
	"shield":[540,268,.25,.17,2],"rush":[210,60,.32,.72,1],"ink":[148,61,.38,.45,4],
	"spikes":[680,280,.29,.45,5],"wave":[112,42,.73,.77,2],"electric":[150,590,.42,.35,7],
	"shell":[185,85,.26,.38,2],"hurt":[173,38,.51,.43,2],"kill":[231,47,.32,.58,3],
	"hit":[190,56,.128,.33,1],"catch":[310,710,.34,.29,2],"rage":[95,58,.92,.35,3]
}
var duck=0.
var muted=false
var sounds={}
var players=[]
var next=0
func _ready():
	add_child(sea_slot)
	add_child(music_slot)
	if DisplayServer.get_name()=="headless": return
	sea_slot.stream=get_track("sea")
	sea_slot.volume_db=-28
	if sea_slot.stream: sea_slot.play()
	var bank=NOTES.duplicate()
	bank.merge(FX,true)
	bank.merge({"glass":[1390.,435.,.24,.19,3],"dive":[244.,43.,.72,.38,4],"trophy":[322.,923.,.85,.1,3]},true)
	for lord in 6:
		bank["abyss"+str(lord)]=[149.+lord*14,44.+lord*4,2.1,.29,2+lord]
	var r=RandomNumberGenerator.new()
	r.seed=554
	for k in bank:
		var n=bank[k]
		var foam=0.
		var bass=0.
		var wet=k in ["cast","splash","wave","gulp","breakwater","bite","catch","ink","rush"]
		var rings=k in ["steal","record","lockon","sigil","shield"]
		var tooth=k in ["strain","ratchet","chomp","shell","crack","hit","kill","hurt"]
		var a=AudioStreamWAV.new()
		a.format=AudioStreamWAV.FORMAT_16_BITS
		a.mix_rate=22050
		var bytes=PackedByteArray()
		var count=int(a.mix_rate*n[2])
		bytes.resize(count*2)
		var phase=0.0
		for i in count:
			var t=float(i)/count
			phase+=TAU*lerpf(n[0],n[1],t)/a.mix_rate
			var noise=n[3] if n.size()>3 else 0.
			var repeats=n[4] if n.size()>3 else 1
			var local_time=fmod(t*repeats,1.)
			foam=foam*.71+r.randf_range(-.29,.29)
			var body=.65*sin(phase)+.22*sin(phase*2.016)+.12*sin(phase*3.1)
			var grit=foam*2.3+r.randf_range(-.18,.18)
			var sample=lerpf(body,grit,noise)
			var envelope=minf(t*90,1.)*pow(1.-t,1.35)*(.44+.56*pow(1-local_time,3))
			if k in ["hurt","kill","hit","rage"]:sample+=.35*sin(phase*.54)
			var sec=i/22050.
			bass=bass*.915+.085*foam
			if k.begins_with("abyss"):
				var growl=sin(phase*.5+sin(phase*.067)*2.1)
				sample=.38*growl+.24*sin(phase*1.005)+.3*sin(phase*.241)+bass*5.+grit*.14
				envelope=minf(1,sec*6)*pow(1.-t,.65)*(.76+.24*cos(TAU*t*repeats))
			elif wet:
				var drop=380. if k in ["bite","catch"] else (130. if k=="gulp" else 85.)
				var b=fmod(sec,.093)
				var wave=sin(TAU*b*drop*(1.+3.*b)*(1.+fmod(floor(sec/.093)*.37,.7)))
				var depth=.21 if k in ["wave","splash","rush","cast","breakwater"] else .78
				sample=wave*depth*minf(1,b*490)*exp(-b*33)+bass*3.3+grit*.28
				envelope=pow(1.-t,1.8)*minf(1,t*19)*(.84+.16*sin(phase*.023))
			elif rings:
				var hz=388. if k=="steal" else (636. if k=="lockon" else 524.)
				var ring=.48*sin(TAU*hz*sec)+.23*sin(TAU*hz*2.715*sec)*exp(-sec*8)+.18*sin(TAU*hz*1.012*sec)
				sample=ring+grit*exp(-sec*60)*.48
				if k=="steal":sample+=sin(phase*.5)*.33+foam*(1-t)
				envelope=minf(1,sec*225)*pow(1.-t,1.7)
			elif tooth:
				var beat=fmod(sec,.029 if k=="ratchet" else .067)
				var tap=sin(beat*3680)*.39+sin(beat*7150)*.19+grit*.58
				var low=sin(TAU*sec*(64+66*exp(-sec*18)))*.65+bass*1.9
				sample=tap*exp(-beat*146)+(.13 if k=="ratchet" else .85)*low
				if k=="strain":sample+=sin(phase*.76)*.39
				if k=="crack":sample=.78*low+grit*.6*exp(-sec*46)+sin(phase*1.8)*.29
				if k=="hurt":sample+=.33*sin(phase*.77)+.25*grit
				envelope=minf(sec*950,1.)*pow(1.-t,1.55)
			bytes.encode_s16(i*2,int(clampf(sample*envelope,-1.,1.)*(3500 if k in ["ratchet","sigil"] else 10900)))
		if wet:
			for j in (7 if k in ["bite","gulp"] else 39):
				var start=r.randi_range(0,int(count*.78))
				var freq=r.randf_range(480,2100)
				for m in mini(count-start,890):
					var u=m/22050.
					var amp=sin(TAU*freq*u*(1+u*7))*exp(-u*125)
					var idx=(start+m)*2
					bytes.encode_s16(idx,clampi(bytes.decode_s16(idx)+int(amp*1700),-24000,24000))
		a.data=bytes
		sounds[k]=a
	for i in 10:
		var p=AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
func play(k):
	if muted: return
	var now=Time.get_ticks_msec()
	if now-last_cue.get(k,-1000)<75: return
	last_cue[k]=now
	if k in ["hurt","bite","steal","record","lockon","rage"]:duck=.44
	if not sounds.has(k): return
	var priority=["hurt","lockon","bite","steal"].find(k)
	var p=players[6+priority] if priority>=0 else players[next]
	next=(next+1)%6
	p.pitch_scale=[.93,1.,1.09][next%3] if k in ["hit","ratchet","chomp","kill"] else 1.
	p.volume_db=linear_to_db(maxf(.0001,levels.get("fx",85)*.008))
	p.stream=sounds[k]
	p.play()
var music_slot=AudioStreamPlayer.new()
var sea_slot=AudioStreamPlayer.new()
var tracks={}
var current=""
var levels={}
var last_cue={}

func get_track(k):
	if tracks.has(k): return tracks[k]
	var path="res://art/audio/"+k+".wav"
	if not ResourceLoader.exists(path): return null
	var a=load(path)
	a.loop_mode=AudioStreamWAV.LOOP_FORWARD
	a.loop_end=int(a.get_length()*a.mix_rate)
	tracks[k]=a
	return a

func mix_for(state,game,options,delta):
	if DisplayServer.get_name()=="headless": return
	levels=options
	var name_key="end" if state=="ending" else "port"
	if game:
		var s=game.s
		name_key="sail" if s.sea==0 else "sea"+str(s.sea)
		if game.dark(): name_key="night"
		if game.room.foes:
			var lead=game.room.foes[0]
			name_key=("boss" if lead.id==54 else "king"+str(s.sea)) if lead.king else "fight"
		elif game.fish and game.fish.stage=="broken": name_key=current
	var mus=linear_to_db(maxf(.0001,options.music*.005))
	duck=maxf(0,duck-delta)
	mus-=minf(1,duck*6)*8.
	if muted: mus=-80.0
	if current!=name_key:
		music_slot.volume_db=move_toward(music_slot.volume_db,-60,delta*72)
		if music_slot.volume_db<=-58 or not music_slot.playing:
			current=name_key
			music_slot.stream=get_track(current)
			music_slot.volume_db=-38
			if music_slot.stream: music_slot.play()
	else:
		music_slot.volume_db=move_toward(music_slot.volume_db,mus,delta*38)
	sea_slot.volume_db=-80 if muted else linear_to_db(maxf(.0001,options.env*.004))
