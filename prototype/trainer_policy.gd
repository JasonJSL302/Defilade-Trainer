extends RefCounted
## Original, game-independent policy. Returns proposals; does not mutate a game.
## A future authorized adapter must independently verify session/seat and apply
## transactions with readback. This prototype has no Defilade API or loader.

const MAX_RESOURCE: float = 100000000.0
const MAX_REQUEST: float = 1000000.0
const MAX_CAP: int = 999

static func permitted(context: Dictionary) -> bool:
	# Missing evidence is not evidence of an offline match.
	for key: String in ["offline", "active_match", "local_player"]:
		if not context.has(key) or context[key] is not bool or not context[key]:
			return false
	for key: String in ["paused", "spectating", "network_connected"]:
		if not context.has(key) or context[key] is not bool or context[key]:
			return false
	var session: Variant = context.get("session")
	return session is String and not session.is_empty()

static func _amount(value: Variant, maximum: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) >= 0.0 and float(value) <= maximum

static func propose_supply(context: Dictionary, current: Variant, increase: Variant) -> Dictionary:
	if not permitted(context) or not _amount(current, MAX_RESOURCE) or not _amount(increase, MAX_REQUEST):
		return {}
	var new_value := minf(float(current) + float(increase), MAX_RESOURCE)
	return {"session": context["session"], "delta": new_value - float(current), "target": new_value}

static func propose_refill(context: Dictionary, current: Variant, target: Variant) -> Dictionary:
	if not permitted(context) or not _amount(current, MAX_RESOURCE) or not _amount(target, MAX_RESOURCE):
		return {}
	return {"session": context["session"], "delta": maxf(0.0, float(target) - float(current))}

static func propose_cap(context: Dictionary, requested: Variant) -> Dictionary:
	if not permitted(context) or requested is not int or requested < 1 or requested > MAX_CAP:
		return {}
	return {"session": context["session"], "requested_cap": requested}

static func confirm_readback(proposal: Dictionary, current_context: Dictionary, before: Variant, after: Variant) -> bool:
	if not permitted(current_context) or proposal.get("session") != current_context.get("session"):
		return false
	if not proposal.has("delta") or not _amount(proposal["delta"], MAX_RESOURCE):
		return false
	if not _amount(before, MAX_RESOURCE) or not _amount(after, MAX_RESOURCE):
		return false
	var delta := float(proposal["delta"])
	return delta > 0.0 and is_equal_approx(float(after), float(before) + delta)
