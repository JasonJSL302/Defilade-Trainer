extends SceneTree

const Policy = preload("res://trainer_policy.gd")
var failed := 0
var count := 0

func expect(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed += 1
		print("FAIL: ", label)
	else:
		print("PASS: ", label)

func _initialize() -> void:
	var context := {"offline": true, "active_match": true, "local_player": true,
		"paused": false, "spectating": false, "network_connected": false,
		"session": "synthetic-match"}
	expect(Policy.permitted(context), "offline match")
	var supply := Policy.propose_supply(context, 500, 10000)
	expect(supply.get("target") == 10500.0, "manual supply")
	expect(Policy.propose_refill(context, 2, 20).get("delta") == 18.0, "refill to target")
	expect(Policy.propose_refill(context, 30, 20).get("delta") == 0.0, "no resource removal")
	expect(Policy.propose_cap(context, 500).get("requested_cap") == 500, "population proposal")
	expect(Policy.propose_cap(context, 1000).is_empty(), "cap out of bounds")
	expect(Policy.propose_cap(context, 500.0).is_empty(), "cap must be integer")
	expect(Policy.propose_supply(context, -1, 5).is_empty(), "invalid balance")
	expect(Policy.propose_supply(context, 1, INF).is_empty(), "nonfinite request")
	expect(Policy.confirm_readback(supply, context, 500, 10500), "exact readback")
	expect(not Policy.confirm_readback(supply, context, 500, 500), "no false success on no change")
	var other := context.duplicate()
	other["session"] = "different-match"
	expect(not Policy.confirm_readback(supply, other, 500, 10500), "no cross-match confirmation")
	for key: String in ["offline", "active_match", "local_player", "paused", "spectating", "network_connected"]:
		var incomplete := context.duplicate()
		incomplete.erase(key)
		expect(Policy.propose_supply(incomplete, 500, 100).is_empty(), "missing " + key)
		var denied := context.duplicate()
		denied[key] = not context[key]
		expect(Policy.propose_cap(denied, 500).is_empty(), "denied " + key)
	var wrong_type := context.duplicate()
	wrong_type["offline"] = 1
	expect(not Policy.permitted(wrong_type), "no truthy coercion")
	print("Policy tests: %d/%d passed" % [count - failed, count])
	quit(1 if failed else 0)
