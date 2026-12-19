# Independent Trainer policy prototype

This directory is original, standalone GDScript. It does not include or load Defilade or the community loader. The policy calculates proposals for an explicitly verified offline match, supply increase, refill-to-target, and population cap. It rejects incomplete or contradictory match context, invalid inputs, and mismatched readback. It does not execute any real game changes.

Run from the repository root using Godot 4.x (locally tested with 4.8):
`godot --headless --path prototype --script res://test_policy.gd`

A future game adapter must use an explicitly permitted integration mechanism, independently validate the actual build and match state at every action, verify before/after values, stop automation when it cannot prove success, and restore any temporary population cap on leaving the session. The example limit of 999 is a prototype bound, not a claim about the real game's permitted population limit. The synthetic test suite is not evidence of real-game compatibility.
