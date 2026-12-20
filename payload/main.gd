extends Node
## Independent, noncommercial, single-player-only adaptation.
## Resource/seat API identified from VannilaCat's community ai_grace mod.
## No overlays, translation replacements, networking changes or weapon changes.

const NET_PATH := "res://scripts/core/net.gd"
const GAME_PATH := "res://scripts/core/game.gd"
const SUPPLY_PATH := "res://scripts/logistics/supply_net.gd"
const BUILD_PATH := "res://scripts/core/build_stamp.gd"
const SPLIT_PATH := "res://scripts/core/solo_split.gd"
const CAP_PATH := "res://scripts/logistics/men_cap.gd"
const FACILITY_PATH := "res://scripts/logistics/facility.gd"
const FLOOR := 10000.0
const MANUAL_ADD := 10000.0
const MAX_MANUAL := 99999.0
const CHECK_ENV := "DEFILADE_SOLO_PREFLIGHT_FILE"
const TARGET_VERSION := "0.1.256"

var _net: Script
var _panel: PanelContainer
var _open_button: Button
var _supply_btn: Button
var _men_btn: Button
var _auto_supply: CheckButton
var _auto_men: CheckButton
var _instant_training: CheckButton
var _production_kinds: Array[int] = []
var _training_advances := 0
var _cap_badge: Label
var _manpower_note := ""
var _status: Label
var _timer := 0.0
var _world_id := 0
var _message := ""
var _last_seat := Vector2i(-1,-1)
var _split: Script
var _split_suspended := false
var _menu_id := 0
var _cap_script: Script
var _cap_old := -1
var _cap_input: SpinBox
var _cap_btn: Button
var _cap_restore_btn: Button
var _close_button: Button
var _hotkey_latched := false
var _last_shortcut_ms := -10000
var _shortcut_seen := 0
var _shortcut_last := "None"
var _shortcut_label: Label
var _diag_button: Button
var _cap_diag_stage := ""
var _cap_diag_delay := 0.0
var _cap_diag_world := 0
var _ratio_regex := RegEx.new()
var _mouse_latched := false
var _native_open_press := false
var _saved_mouse_mode := -1
var _auto_supply_failures := 0
var _auto_men_failures := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_net = _load_script(NET_PATH)
	_split = _load_script(SPLIT_PATH)
	_cap_script = _load_script(CAP_PATH)
	_load_training_kinds()
	var preflight_path := OS.get_environment(CHECK_ENV)
	if not preflight_path.is_empty():
		_preflight(preflight_path)
		set_process(false)
		set_process_input(false)
		get_tree().quit.call_deferred()
		return
	_build_ui()
	_ratio_regex.compile("^\\s*([0-9]{1,5})\\s*/\\s*([0-9]{1,5})\\s*$")
	var window := get_tree().root
	if window.has_signal("window_input"):
		window.connect("window_input",_on_window_input)
	print("[Solo Trainer beta8 DIAG] window_input=" + ("yes" if window.has_signal("window_input") else "no"))
	print("[Solo Trainer beta8] Loaded. Resources, cap, training; Cmd+Shift+M.")

func _load_script(path: String) -> Script:
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as Script

# Match a method's callable arity, accepting optional trailing arguments.
static func _method_info(entries: Array, method: String, argc: int) -> bool:
	for entry: Dictionary in entries:
		if String(entry.get("name", "")) != method:
			continue
		var args: Array = entry.get("args", [])
		var defaults: Array = entry.get("default_args", [])
		if argc >= args.size() - defaults.size() and argc <= args.size():
			return true
	return false

static func _method(obj: Object, method: String, argc: int) -> bool:
	return is_instance_valid(obj) and obj.has_method(method) and _method_info(obj.get_method_list(), method, argc)

static func _prop(obj: Object, name: String) -> bool:
	if not is_instance_valid(obj):
		return false
	for entry: Dictionary in obj.get_property_list():
		if String(entry.get("name", "")) == name:
			return true
	return false

static func _num(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) >= 0.0

static func _script_method(scr: Script, method: String, argc: int) -> bool:
	var current := scr
	while current != null:
		if _method_info(current.get_script_method_list(), method, argc):
			return true
		current = current.get_base_script()
	return false

# The installer pins the complete Steam executable fingerprint and checks the
# original app's signature, then records the observed build stamp.
static func _build_matches(version: String, stamp: String) -> bool:
	return version == TARGET_VERSION and not stamp.strip_edges().is_empty()

func _preflight(path: String) -> void:
	var problems := PackedStringArray()
	var game := _load_script(GAME_PATH)
	var supply := _load_script(SUPPLY_PATH)
	var stamp := _load_script(BUILD_PATH)
	var notes := PackedStringArray()
	if not _cap_supported():
		notes.append("WARN: Population cap interface unavailable.")
	else:
		notes.append("PASS: Population cap interface found.")
	if _production_kinds.is_empty():
		notes.append("WARN: Instant training facility kinds unavailable; feature disabled.")
	else:
		notes.append("PASS: Production facility kinds found; real queue checks still required.")
	var actual_version := "" if stamp == null else str(stamp.get_script_constant_map().get("VERSION",""))
	var actual_stamp := "" if stamp == null else str(stamp.get_script_constant_map().get("STAMP",""))
	notes.append("VERSION=" + actual_version + "\nSTAMP=" + actual_stamp)
	if not _build_matches(actual_version,actual_stamp):
		problems.append("Unexpected game version or missing build stamp; no installation.")
	if _net == null or not _net.get("role") is int:
		problems.append("Network role script unavailable or changed; no installation.")
	if _split == null or not _split.get("on") is bool or not _split.get("is_child") is bool:
		notes.append("WARN: Local skirmish process setting not detected; split-process skirmish may not support the trainer.")
	if game == null or not _script_method(game, "human_team", 1) or not _has_script_name(game, "net_build_match"):
		problems.append("Current game script does not expose the expected player-seat methods.")
	if supply == null:
		problems.append("Supply script could not be loaded.")
	else:
		for pair: Array in [["split",1],["forces_of",1],["balance",2],["credit",3]]:
			if not _script_method(supply, String(pair[0]), int(pair[1])):
				problems.append("Missing or changed supply method: " + String(pair[0]))
		for pair: Array in [["manpower_enabled",0],["men",2],["men_max",2],["credit_men",3]]:
			if not _script_method(supply, String(pair[0]), int(pair[1])):
				notes.append("WARN: Manpower method unavailable: " + String(pair[0]))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("[Solo Trainer] Could not write preflight result.")
		return
	if problems.is_empty():
		file.store_string("PASS\nSolo trainer script loaded for game " + TARGET_VERSION + ". Supply method signatures found.\nReal matches still require runtime checks.\n" + "\n".join(notes) + "\n")
	else:
		file.store_string("FAIL\n" + "\n".join(problems) + "\n" + "\n".join(notes) + "\n")
	file.close()

static func _has_script_name(scr: Script, method: String) -> bool:
	var current := scr
	while current != null:
		for info: Dictionary in current.get_script_method_list():
			if String(info.get("name", "")) == method:
				return true
		current = current.get_base_script()
	return false

# Retail skirmish may use a second local simulation process. As in
# ai_grace, only before the stock single-player Play action, use its existing
# local-simulation setting. Never modify Net.role or multiplayer permissions.
func _bind_solo_menu() -> void:
	if not _offline():
		_restore_split()
		return
	var game := get_tree().current_scene
	if not is_instance_valid(game) or not _prop(game,"tester_menu"):
		return
	var menu := game.get("tester_menu") as CanvasLayer
	if not is_instance_valid(menu) or menu.get_instance_id() == _menu_id:
		return
	if not menu.has_signal("play_pressed") or not menu.is_connected("play_pressed",Callable(game,"_on_tester_play")):
		return
	_restore_split()
	if menu.connect("play_pressed",_prepare_solo.bind(game,menu)) == OK:
		_menu_id = menu.get_instance_id()

func _prepare_solo(_map: Variant, game: Node, menu: CanvasLayer) -> void:
	if not _offline() or game != get_tree().current_scene or not is_instance_valid(menu):
		return
	if not _prop(menu,"spectate") or menu.get("spectate") != false:
		return
	if _split != null and _split.get("on") == true and _split.get("is_child") == false:
		_split.set("on",false)
		_split_suspended = true
		print("[Solo Trainer] Selected offline skirmish uses local simulation.")

func _restore_split() -> void:
	if _split_suspended and _split != null:
		_split.set("on",true)
	_split_suspended = false

func _exit_tree() -> void:
	_restore_split()
	_restore_cap()
	_restore_mouse()

func _offline() -> bool:
	if _net == null:
		return false
	var role: Variant = _net.get("role")
	if not role is int or role != 0:
		return false
	var peer := multiplayer.multiplayer_peer
	return peer == null or peer is OfflineMultiplayerPeer

# Every operation revalidates current player, match state and API.
# Empty map means no modification permitted.
func _context() -> Dictionary:
	if not _offline():
		return {}
	var game := get_tree().current_scene
	if not is_instance_valid(game) or not game.has_method("net_build_match"):
		return {}
	for key: String in ["cfg","match_over","command","supply"]:
		if not _prop(game,key):
			return {}
	if game.get("match_over") != false:
		return {}
	var cfg: Variant = game.get("cfg")
	if not cfg is Object or not _prop(cfg,"tutorial") or not _prop(cfg,"backdrop"):
		return {}
	if cfg.get("tutorial") != false or cfg.get("backdrop") != false:
		return {}
	var command := game.get("command") as Node
	var supply := game.get("supply") as Node
	if not is_instance_valid(command) or not is_instance_valid(supply):
		return {}
	for key: String in ["spectating","out_watching","team","force"]:
		if not _prop(command,key):
			return {}
	if command.get("spectating") != false or command.get("out_watching") != false:
		return {}
	var team: Variant = command.get("team")
	var force: Variant = command.get("force")
	if not team is int or not force is int or team < 0 or force < 0:
		return {}
	if not _method(game,"human_team",1) or game.call("human_team",team) != true:
		return {}
	if not _method(supply,"split",1) or not _method(supply,"forces_of",1):
		return {}
	var split: Variant = supply.call("split",team)
	if not split is bool:
		return {}
	if split:
		var forces: Variant = supply.call("forces_of",team)
		if not forces is int or force >= forces:
			return {}
	if not _method(supply,"balance",2) or not _method(supply,"credit",3):
		return {}
	var balance: Variant = supply.call("balance",team,force)
	if not _num(balance):
		return {}
	return {"world":game.get_instance_id(),"supply":supply,"team":team,"force":force,"split":split,"balance":float(balance)}

func _manpower(c: Dictionary) -> Dictionary:
	_manpower_note = "Waiting for player manpower data."
	if c.is_empty():
		return {}
	var supply: Node = c.supply
	for pair: Array in [["manpower_enabled",0],["men",2],["men_max",2],["credit_men",3]]:
		if not _method(supply,String(pair[0]),int(pair[1])):
			_manpower_note = "Manpower API unavailable: " + String(pair[0])
			return {}
	if supply.call("manpower_enabled") != true:
		_manpower_note = "Manpower rules not enabled/ready."
		return {}
	var cur: Variant = supply.call("men",c.team,c.force)
	var cap: Variant = supply.call("men_max",c.team,c.force)
	if not _num(cur) or not _num(cap) or cap <= 0:
		_manpower_note = "Waiting for positive manpower capacity."
		return {}
	_manpower_note = "At or above refill target." if cur >= cap else "Ready."
	return {"cur":float(cur),"cap":float(cap)}

func _credit_supply(c: Dictionary, amount: float) -> bool:
	if c.is_empty() or get_tree().paused or not _offline() or not is_finite(amount) or amount <= 0.01:
		return false
	var supply: Node = c.supply
	if not is_instance_valid(supply):
		return false
	supply.call("credit",c.team,amount,c.force)
	var after: Variant = supply.call("balance",c.team,c.force)
	return _num(after) and float(after) > float(c.balance) + 0.01

func _credit_men(c: Dictionary, m: Dictionary) -> bool:
	if c.is_empty() or m.is_empty() or get_tree().paused or not _offline():
		return false
	var missing: float = m.cap - m.cur
	if missing <= 0.01:
		return false
	var supply: Node = c.supply
	if not is_instance_valid(supply):
		return false
	supply.call("credit_men",c.team,missing,c.force)
	var after: Variant = supply.call("men",c.team,c.force)
	return _num(after) and float(after) > float(m.cur) + 0.01

func _add_supply() -> void:
	var c := _context()
	if c.is_empty():
		_message = "Unavailable in this match."
		return
	var amount := minf(MANUAL_ADD,MAX_MANUAL - float(c.balance))
	var changed := _credit_supply(c,amount)
	var after: Variant = c.supply.call("balance",c.team,c.force)
	_message = "Supply: %d → %d%s" % [roundi(c.balance),roundi(float(after)), "" if changed else " (no increase)"] if _num(after) else "Supply readback unavailable."
	print("[Solo Trainer beta8] ",_message)

func _refill_men() -> void:
	var c := _context()
	var m := _manpower(c)
	if c.is_empty() or m.is_empty():
		_message = _manpower_note
		return
	var changed := _credit_men(c,m)
	var after: Variant = c.supply.call("men",c.team,c.force)
	_message = "Manpower: %d → %d%s" % [roundi(m.cur),roundi(float(after)), "" if changed else " (unchanged)"] if _num(after) else "Manpower readback unavailable."
	print("[Solo Trainer beta8] ",_message)

# Original EA.3.8 source: VannilaCat, ai_grace/reinforcements.gd
# Adapt only the local factory queue timer concept. Do not spawn units or
# bypass purchases, prerequisites, population constraints, or online checks.
func _load_training_kinds() -> void:
	var script := _load_script(FACILITY_PATH)
	if script == null:
		return
	var kinds: Variant = script.get_script_constant_map().get("Kind")
	if not kinds is Dictionary:
		return
	for name: String in ["BARRACKS", "FACTORY", "HELIPAD", "MEDIC_TENT"]:
		var value: Variant = kinds.get(name)
		if value is int and not _production_kinds.has(value):
			_production_kinds.append(value)

func _training_available(c: Dictionary) -> bool:
	return not c.is_empty() and not _production_kinds.is_empty() and _prop(c.supply,"facilities") and c.supply.get("facilities") is Array

func _advance_training(c: Dictionary) -> int:
	if not _offline() or get_tree().paused or not _training_available(c):
		return 0
	var advanced := 0
	for node: Variant in c.supply.get("facilities"):
		if not node is Node or not is_instance_valid(node):
			continue
		var valid := true
		for key: String in ["team","force","built","hp","auto","kind","queue","queue_force","_cycle_t"]:
			if not _prop(node,key):
				valid = false
				break
		if not valid or not node.get("team") is int or node.get("team") != c.team or node.get("built") != true or node.get("auto") != false:
			continue
		if not _num(node.get("hp")) or node.get("hp") <= 0 or not _production_kinds.has(node.get("kind")):
			continue
		var queue: Variant = node.get("queue")
		var owners: Variant = node.get("queue_force")
		if not queue is Array or queue.is_empty() or not (owners is PackedInt32Array or owners is Array):
			continue
		var buyer: Variant = owners[0] if not owners.is_empty() else node.get("force")
		if buyer is int and buyer < 0:
			buyer = node.get("force")
		# Even in a shared-team economy, reject known nonplayer owners.
		if not buyer is int:
			continue
		if buyer != c.force:
			if buyer >= 0 or c.split or c.supply.call("forces_of",c.team) != 1:
				continue
		if not _method(node,"supplied",0) or node.call("supplied") != true or not _method(node,"cycle_time",0):
			continue
		var duration: Variant = node.call("cycle_time")
		var elapsed: Variant = node.get("_cycle_t")
		if not _num(duration) or not _num(elapsed) or duration <= 0 or elapsed >= duration:
			continue
		node.set("_cycle_t",float(duration))
		var after: Variant = node.get("_cycle_t")
		if _num(after) and float(after) >= float(duration):
			advanced += 1
	return advanced

func _count_army(c: Dictionary) -> String:
	if c.is_empty() or _cap_script == null or not _cap_script.has_method("_count") or not _script_method(_cap_script,"_count",2):
		return ""
	var count: Variant = _cap_script.call("_count",c.supply,c.team)
	return str(count) if count is int and count >= 0 else ""

func _update_cap_badge(c: Dictionary, cap: int) -> void:
	if c.is_empty() or _cap_old < 0 or cap <= 0:
		_cap_badge.hide()
		return
	var counted := _count_army(c)
	_cap_badge.text = "Army: %s / %d*" % [counted,cap] if not counted.is_empty() else "Cap API: %d*" % cap
	_cap_badge.show()

# Limited, read-only observations of possible stock HUD ratio labels.
# Some HUDs draw directly, so no candidate is not proof the HUD is absent.
func _hud_ratios() -> String:
	var scene := get_tree().current_scene
	if not is_instance_valid(scene):
		return "no-scene"
	var work: Array[Node] = [scene]
	var index := 0
	var found := PackedStringArray()
	while index < work.size() and index < 3000 and found.size() < 12:
		var node := work[index]
		index += 1
		if not is_instance_valid(node) or node == self:
			continue
		if node is Label:
			var hit := _ratio_regex.search(node.text)
			if hit != null:
				found.append("%s/%s:%s" % [hit.get_string(1),hit.get_string(2),"visible" if node.is_visible_in_tree() else "hidden"])
		if node is Node3D and node != scene:
			continue
		for child: Node in node.get_children():
			if work.size() >= 3000:
				break
			work.append(child)
	return ",".join(found) if not found.is_empty() else "no-ratio-label-found"

func _diag_cap(stage: String, c: Dictionary) -> void:
	if c.is_empty() or not _offline():
		return
	var count := _count_army(c)
	print("[Solo Trainer beta8 DIAG] cap ",stage," api=",_current_cap()," saved=",_cap_old," team_count=",count if not count.is_empty() else "unavailable"," ratio_candidates=",_hud_ratios())

func _schedule_cap_diag(stage: String, c: Dictionary) -> void:
	_cap_diag_stage = stage
	_cap_diag_delay = 0.7
	_cap_diag_world = c.world

func _export_diag() -> void:
	var c := _context()
	if c.is_empty():
		_message = "Diagnostics available during an offline match."
		return
	_diag_cap("manual",c)
	print("[Solo Trainer beta8 DIAG] shortcuts count=",_shortcut_seen," last=",_shortcut_last)
	_message = "Diagnostic saved to local runtime log. Use export command after match."

# The original community mod uses the game's global per-team cap. Never
# apply outside an eligible local offline match. Restore original value on exit.
func _cap_supported() -> bool:
	return _cap_script != null and _cap_script.has_method("limit") and _cap_script.has_method("set_limit") and _script_method(_cap_script,"limit",0) and _script_method(_cap_script,"set_limit",1)

func _current_cap() -> int:
	if not _cap_supported():
		return -1
	var value: Variant = _cap_script.call("limit")
	return int(value) if value is int and value >= 0 else -1

func _restore_cap() -> bool:
	if _cap_old < 0:
		return true
	if not _cap_supported():
		return false
	var original := _cap_old
	_cap_script.call("set_limit",original)
	if _current_cap() != original:
		return false
	_cap_old = -1
	return true

func _reset_cap() -> void:
	var c := _context()
	if c.is_empty() or get_tree().paused:
		_message = "Cap unavailable in this match."
		return
	var before := _current_cap()
	_diag_cap("before-restore",c)
	var ok := _restore_cap()
	var after := _current_cap()
	_message = "Population cap: %d → %d%s" % [before,after,"" if ok else " (restore failed)"]
	_schedule_cap_diag("after-restore",c)
	print("[Solo Trainer beta8] ",_message)

func _apply_cap() -> void:
	var c := _context()
	if c.is_empty() or get_tree().paused or not _cap_supported():
		_message = "Cap unavailable in this match."
		return
	var wanted := clampi(roundi(_cap_input.value),0,999)
	if wanted == 0:
		_reset_cap()
		return
	var before := _current_cap()
	if before < 0:
		_message = "No valid population cap readback."
		return
	_diag_cap("before-apply",c)
	if _cap_old < 0:
		_cap_old = before
	_cap_script.call("set_limit",wanted)
	var after := _current_cap()
	if after != wanted:
		var restored := _restore_cap()
		_message = "Cap rejected. Original restored." if restored else "Cap rejected; restore failed. Leave match."
	else:
		_message = "Cap API: %d → %d (HUD/enforcement unverified)" % [before,after]
	_schedule_cap_diag("after-apply",c)
	print("[Solo Trainer beta8] ",_message)

func _disarm() -> void:
	_auto_supply.set_pressed_no_signal(false)
	_auto_men.set_pressed_no_signal(false)
	_instant_training.set_pressed_no_signal(false)
	_training_advances = 0
	_auto_supply_failures = 0
	_auto_men_failures = 0

func _process(delta: float) -> void:
	_poll_shortcuts()
	_bind_solo_menu()
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = 0.25
	var c := _context()
	if c.is_empty():
		_restore_cap()
		_world_id = 0
		_last_seat = Vector2i(-1,-1)
		_disarm()
		_open_button.hide()
		_cap_badge.hide()
		_cap_diag_stage = ""
		_diag_button.disabled = true
		_instant_training.disabled = true
		_supply_btn.disabled = true
		_men_btn.disabled = true
		_auto_supply.disabled = true
		_auto_men.disabled = true
		_cap_btn.disabled = true
		_cap_restore_btn.disabled = true
		_cap_input.editable = false
		_status.text = "Enter an unpaused offline match with a player seat."
		if not _offline():
			_close_panel()
		return
	_diag_button.disabled = false
	if not _cap_diag_stage.is_empty():
		_cap_diag_delay -= 0.25
		if c.world != _cap_diag_world:
			_cap_diag_stage = ""
		elif _cap_diag_delay <= 0.0:
			_diag_cap(_cap_diag_stage,c)
			_cap_diag_stage = ""
	var seat := Vector2i(c.team,c.force)
	if _world_id != int(c.world) or seat != _last_seat:
		_restore_cap()
		_disarm()
		_world_id = int(c.world)
		_last_seat = seat
		_message = ""
	_open_button.show()
	var m := _manpower(c)
	var paused := get_tree().paused
	_supply_btn.disabled = paused
	_men_btn.disabled = paused or m.is_empty()
	_auto_supply.disabled = paused
	_auto_men.disabled = paused
	_instant_training.disabled = paused or not _training_available(c)
	var cap := _current_cap()
	_cap_btn.disabled = paused or cap < 0
	_cap_restore_btn.disabled = _cap_btn.disabled or _cap_old < 0
	_cap_input.editable = not _cap_btn.disabled
	_update_cap_badge(c, cap)
	if not paused:
		if _instant_training.button_pressed and not _instant_training.disabled:
			_training_advances += _advance_training(c)
		if _auto_supply.button_pressed and float(c.balance) < FLOOR - 0.01:
			if _credit_supply(c,maxf(0.0,FLOOR-float(c.balance))):
				_auto_supply_failures = 0
			else:
				_auto_supply_failures += 1
				if _auto_supply_failures >= 3:
					_auto_supply.set_pressed_no_signal(false)
					_auto_supply_failures = 0
					_message = "Auto supply stopped: no increase after 3 attempts."
		else:
			_auto_supply_failures = 0
		if _auto_men.button_pressed and not m.is_empty() and float(m.cap) - float(m.cur) > 0.01:
			if _credit_men(c,m):
				_auto_men_failures = 0
			else:
				_auto_men_failures += 1
				if _auto_men_failures >= 3:
					_auto_men.set_pressed_no_signal(false)
					_auto_men_failures = 0
					_message = "Auto manpower stopped: no increase after 3 attempts."
		else:
			_auto_men_failures = 0
	var mp := "Waiting" if m.is_empty() else "%d / %d" % [roundi(m.cur),roundi(m.cap)]
	var cap_text := "N/A" if cap < 0 else ("0 (no positive limit reported)" if cap == 0 else str(cap))
	var training := "Unavailable" if _instant_training.disabled else ("%d queue timer advances" % _training_advances if _instant_training.button_pressed else "Off")
	_status.text = ("Paused | " if paused else "") + "Supply: %d    Manpower: %s\n%s\nCap API (all teams): %s\nTraining: %s\n%s" % [roundi(c.balance),mp,_manpower_note,cap_text,training,_message]

func _restore_mouse() -> void:
	if _saved_mouse_mode >= 0:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = _saved_mouse_mode
		_saved_mouse_mode = -1

func _close_panel() -> void:
	if is_instance_valid(_panel):
		_panel.hide()
	_restore_mouse()

func _toggle() -> void:
	if _offline():
		if _panel.visible:
			_close_panel()
		else:
			_panel.show()
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
				_saved_mouse_mode = int(Input.mouse_mode)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			print("[Solo Trainer beta8] Panel opened.")
	else:
		_close_panel()

func _request_shortcut(source: String, chord: String) -> void:
	if chord != "Cmd+Shift+M" or _context().is_empty():
		return
	var now := Time.get_ticks_msec()
	# Window input, node input and polling can see the same press.
	if now - _last_shortcut_ms < 300:
		return
	_last_shortcut_ms = now
	_shortcut_seen += 1
	_shortcut_last = chord + " via " + source
	_shortcut_label.text = "Shortcut: " + _shortcut_last
	_toggle()
	print("[Solo Trainer beta8 DIAG] shortcut ",_shortcut_last," panel=", "open" if _panel.visible else "closed")

func _hotkey_edge(down: bool, chord := "Cmd+Shift+M") -> void:
	if down and not _hotkey_latched:
		_request_shortcut("poll",chord)
	_hotkey_latched = down

func _event_chord(event: InputEventKey) -> String:
	var m := event.keycode == KEY_M or event.physical_keycode == KEY_M
	if m and event.meta_pressed and event.shift_pressed:
		return "Cmd+Shift+M"
	return ""

func _handle_shortcut(event: InputEvent, source: String) -> bool:
	if not event is InputEventKey or not event.pressed or event.echo:
		return false
	var chord := _event_chord(event)
	if chord.is_empty() or _context().is_empty():
		return false
	_request_shortcut(source,chord)
	return true

func _on_window_input(event: InputEvent) -> void:
	_handle_shortcut(event,"window")

func _shortcut_input(event: InputEvent) -> void:
	if _handle_shortcut(event,"shortcut-input"):
		get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if _handle_shortcut(event,"unhandled-key"):
		get_viewport().set_input_as_handled()

func _on_open_button() -> void:
	_on_panel_action(_toggle)

func _on_panel_action(action: Callable) -> void:
	if not _native_open_press:
		_native_open_press = true
		action.call()

func _button_hit(button: Button) -> bool:
	return is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled and button.get_global_rect().has_point(button.get_global_mouse_position())

# Fallback for a mouse event consumed by the game's world input handler.
# All handled buttons use press-mode and share the latch, so the action
# is not run twice when the normal GUI signal is also delivered.
func _poll_mouse_action() -> void:
	if _button_hit(_open_button):
		_on_panel_action(_toggle)
	elif _panel.visible:
		for entry: Array in [[_supply_btn,_add_supply],[_men_btn,_refill_men],[_cap_btn,_apply_cap],[_cap_restore_btn,_reset_cap],[_diag_button,_export_diag],[_close_button,_close_panel]]:
			if _button_hit(entry[0]):
				_on_panel_action(entry[1])
				return

# Poll the actual keyboard state as a fallback when the game consumes input
# events before this autoload receives them. Edge latch prevents repeats.
func _poll_shortcuts() -> void:
	var m := Input.is_key_pressed(KEY_M) or Input.is_physical_key_pressed(KEY_M)
	var meta := Input.is_key_pressed(KEY_META) or Input.is_physical_key_pressed(KEY_META)
	var shift := Input.is_key_pressed(KEY_SHIFT) or Input.is_physical_key_pressed(KEY_SHIFT)
	var chord := "Cmd+Shift+M" if meta and shift and m else ""
	_hotkey_edge(not chord.is_empty(),chord)
	var mouse := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if mouse and not _mouse_latched and not _native_open_press:
		_poll_mouse_action()
	if not mouse:
		_native_open_press = false
	_mouse_latched = mouse

func _input(event: InputEvent) -> void:
	if _handle_shortcut(event,"node-input"):
		get_viewport().set_input_as_handled()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 1000
	add_child(layer)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_open_button = Button.new()
	_open_button.text = "Trainer"
	_open_button.tooltip_text = "Open the Trainer panel (Cmd+Shift+M)."
	root.add_child(_open_button)
	_open_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_open_button.offset_left = -170
	_open_button.offset_right = -25
	_open_button.offset_top = 80
	_open_button.offset_bottom = 112
	_open_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_open_button.pressed.connect(_on_open_button)
	_open_button.hide()
	_cap_badge = Label.new()
	_cap_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cap_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_cap_badge.add_theme_color_override("font_outline_color",Color.BLACK)
	_cap_badge.add_theme_constant_override("outline_size",6)
	root.add_child(_cap_badge)
	_cap_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_cap_badge.offset_left = -435
	_cap_badge.offset_right = -178
	_cap_badge.offset_top = 80
	_cap_badge.offset_bottom = 112
	_cap_badge.hide()
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size.x = 430
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#19212bf8")
	style.border_color = Color("#738897")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel",style)
	center.add_child(_panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	_panel.add_child(stack)
	var title := Label.new()
	title.text = "Solo Resource Trainer  •  beta8"
	title.add_theme_font_size_override("font_size",23)
	stack.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Offline only  •  Cmd+Shift+M"
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(subtitle)
	_shortcut_label = Label.new()
	_shortcut_label.text = "Shortcut: none detected"
	_shortcut_label.add_theme_font_size_override("font_size",12)
	stack.add_child(_shortcut_label)
	stack.add_child(HSeparator.new())
	_auto_supply = CheckButton.new()
	_auto_supply.text = "Keep supply at 10,000 minimum"
	stack.add_child(_auto_supply)
	_auto_men = CheckButton.new()
	_auto_men.text = "Auto-refill manpower (wait if not ready)"
	stack.add_child(_auto_men)
	_supply_btn = Button.new()
	_supply_btn.text = "Add 10,000 supply (max 99,999)"
	_supply_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_supply_btn.pressed.connect(_on_panel_action.bind(_add_supply))
	stack.add_child(_supply_btn)
	_men_btn = Button.new()
	_men_btn.text = "Refill manpower"
	_men_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_men_btn.pressed.connect(_on_panel_action.bind(_refill_men))
	stack.add_child(_men_btn)
	_instant_training = CheckButton.new()
	_instant_training.text = "Instant training (owned queued units)"
	_instant_training.tooltip_text = "Accelerates valid local production queues. Normal purchase and deployment rules remain."
	stack.add_child(_instant_training)
	stack.add_child(HSeparator.new())
	var cap_label := Label.new()
	cap_label.text = "Population cap (experimental)"
	stack.add_child(cap_label)
	var cap_note := Label.new()
	cap_note.text = "May hide stock HUD. Global; *API readback only. 0 = restore."
	cap_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(cap_note)
	var cap_row := HBoxContainer.new()
	stack.add_child(cap_row)
	_cap_input = SpinBox.new()
	_cap_input.min_value = 0
	_cap_input.max_value = 999
	_cap_input.step = 1
	_cap_input.value = 200
	_cap_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap_row.add_child(_cap_input)
	_cap_btn = Button.new()
	_cap_btn.text = "Apply cap"
	_cap_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_cap_btn.pressed.connect(_on_panel_action.bind(_apply_cap))
	cap_row.add_child(_cap_btn)
	_cap_restore_btn = Button.new()
	_cap_restore_btn.text = "Restore"
	_cap_restore_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_cap_restore_btn.pressed.connect(_on_panel_action.bind(_reset_cap))
	cap_row.add_child(_cap_restore_btn)
	_status = Label.new()
	_status.text = "Checking match..."
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size.y = 110
	stack.add_child(_status)
	_diag_button = Button.new()
	_diag_button.text = "Save diagnostic"
	_diag_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_diag_button.pressed.connect(_on_panel_action.bind(_export_diag))
	_diag_button.disabled = true
	stack.add_child(_diag_button)
	_close_button = Button.new()
	_close_button.text = "Close"
	_close_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_close_button.pressed.connect(_on_panel_action.bind(_close_panel))
	stack.add_child(_close_button)
	_supply_btn.disabled = true
	_men_btn.disabled = true
	_auto_supply.disabled = true
	_auto_men.disabled = true
	_instant_training.disabled = true
	_cap_btn.disabled = true
	_cap_restore_btn.disabled = true
	_cap_input.editable = false
	_panel.hide()
