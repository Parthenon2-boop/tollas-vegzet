extends Node
signal uzenet(adat: Dictionary)
signal allapot_valtozott(allapot: String)
const PROTOKOLL: = 4      # 1.7: aláírt vendéglépések (Alairas) – a régi változattal nem keverhető
const ALAP_URL: = "wss://gxvepswtairfqvosdcpb.supabase.co/realtime/v1/websocket"
const ANON_KULCS: = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd4dmVwc3d0YWlyZnF2b3NkY3BiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk4MzQyMzYsImV4cCI6MjEwNTQxMDIzNn0.9A86POfj49aRynE3rerz4nMbfds7xny6GLuRePpgSSI"
const BETUK: = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
var url: = ALAP_URL
var kod: = ""
var aktiv: = false
var bent: = false
var _ws: WebSocketPeer = null
var _ref: = 0
var _sziv: = 0.0
var _be_kuldve: = false
var _varakozik: = 0.0
var _kuldott_token: = ""
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--jelzo="):
			url = a.trim_prefix("--jelzo=")
static func uj_kod() -> String:
	var s: = ""
	for i in 6:
		s += BETUK[randi() % BETUK.length()]
	return s
func csatlakozik(szobakod: String) -> void:
	bezar()
	kod = szobakod.to_upper().replace("-", "").strip_edges()
	aktiv = true
	_ws = WebSocketPeer.new()
	_ws.inbound_buffer_size = 1 << 20
	_ws.outbound_buffer_size = 1 << 20
	_be_kuldve = false
	_varakozik = 0.0
	if _ws.connect_to_url(url + "?apikey=" + ANON_KULCS + "&vsn=1.0.0") != OK:
		_hiba("hiba")
func bezar() -> void:
	if _ws != null:
		_ws.close()
	_ws = null
	aktiv = false
	bent = false
func kuld(adat: Dictionary) -> void:
	if bent:
		_kuld_nyers("broadcast", { "type": "broadcast", "event": "tv", "payload": adat })
func _kuld_nyers(esemeny: String, payload: Dictionary, tema: = "") -> void:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	_ref += 1
	_ws.send_text(JSON.stringify({ "topic": tema if tema != "" else "realtime:tv-" + kod,
		"event": esemeny, "payload": payload, "ref": str(_ref), "join_ref": "1" }))
func _hiba(mi: String) -> void:
	bezar()
	allapot_valtozott.emit(mi)
func _process(delta: float) -> void:
	if _ws == null:
		return
	_ws.poll()
	var st: = _ws.get_ready_state()
	if st == WebSocketPeer.STATE_CLOSED:
		_hiba("bontva" if bent else "hiba")
		return
	if not bent:
		_varakozik += delta
		if _varakozik > 12.0:
			_hiba("hiba")
			return
	if st != WebSocketPeer.STATE_OPEN:
		return
	if not _be_kuldve:
		_be_kuldve = true
		var be: = { "config": { "broadcast": { "self": false, "ack": false },
			"presence": { "key": "" }, "private": true } }
		_kuldott_token = Fiok.token
		if _kuldott_token != "":
			be["access_token"] = _kuldott_token
		_kuld_nyers("phx_join", be)
	if bent and Fiok.token != "" and Fiok.token != _kuldott_token:
		_kuldott_token = Fiok.token
		_kuld_nyers("access_token", { "access_token": _kuldott_token })
	_sziv += delta
	if _sziv > 25.0:
		_sziv = 0.0
		_kuld_nyers("heartbeat", { }, "phoenix")
	while _ws != null and _ws.get_available_packet_count() > 0:
		var m: Variant = JSON.parse_string(_ws.get_packet().get_string_from_utf8())
		if not m is Dictionary or m.get("topic", "") != "realtime:tv-" + kod:
			continue
		var p: Variant = m.get("payload", { })
		match str(m.get("event", "")):
			"phx_reply":
				if not bent and p is Dictionary:
					if p.get("status", "") == "ok":
						bent = true
						allapot_valtozott.emit("kesz")
					else:
						_hiba("hiba")
						return
			"phx_error", "phx_close":
				_hiba("bontva" if bent else "hiba")
				return
			"broadcast":
				if p is Dictionary and p.get("payload") is Dictionary:
					uzenet.emit(p["payload"])
