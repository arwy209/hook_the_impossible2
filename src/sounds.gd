extends Node
const NOTES={"rage":[168,43,.74],"open":[820,1260,.16],"boss":[48,113,1.5],"victory":[330,1320,1.05],"tap":[530,710,.09],"cast":[660,160,.17],"loss":[370,92,.3],
	"catch":[440,900,.38],"in":[460,660,.14],"out":[320,196,.14],
	"hit":[162,66,.11],"kill":[220,650,.21],"hurt":[191,42,.38],"danger":[140,285,.42]}
var muted=false
var sounds={}
var players=[]
var next=0
func _ready():
	if DisplayServer.get_name()=="headless": return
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
	if muted or not sounds.has(k): return
	var p=players[next]
	next=(next+1)%players.size()
	p.stream=sounds[k]
	p.play()
