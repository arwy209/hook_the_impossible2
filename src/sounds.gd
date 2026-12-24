extends Node
const NOTES={"rage":[168,43,.74],"open":[820,1260,.16],"boss":[48,113,1.5],"victory":[330,1320,1.05],"tap":[530,710,.09],"cast":[660,160,.17],"loss":[370,92,.3],
	"catch":[440,900,.38],"in":[460,660,.14],"out":[320,196,.14],
	"hit":[162,66,.11],"kill":[220,650,.21],"hurt":[191,42,.38],"danger":[140,285,.42]}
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
	for k in NOTES:
		var n=NOTES[k]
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
			var sample=sin(phase)+.26*sin(phase*2)+.12*sin(phase*3)
			if k in ["cast","hit","hurt"]: sample+=randf_range(-.4,.4)
			bytes.encode_s16(i*2,int(sample*minf(t*30,1)*pow(1-t,2)*5800))
		a.data=bytes
		sounds[k]=a
	for i in 6:
		var p=AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
func play(k):
	if muted: return
	var now=Time.get_ticks_msec()
	if now-last_cue.get(k,-1000)<75: return
	last_cue[k]=now
	k={"shield":"tap","splash":"cast","steal":"open","rush":"out","ink":"in","spikes":"danger","wave":"rage","electric":"danger","shell":"hit","bite":"in","snap":"loss"}.get(k,k)
	if not sounds.has(k): return
	var p=players[next]
	next=(next+1)%players.size()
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
