extends Node

func _ready() -> void:
	print("[demo] GDScript ready")
	var p = MoonPlayer.new()
	add_child(p)
	print("[demo] greet: ", p.greet("Maya"))
	p.set_speed(200.0)
	print("[demo] speed via property: ", p.speed)
	p.speed = 250.0
	print("[demo] speed after property set: ", p.get_speed())
	p.moved.connect(func(new_x: float) -> void: print("[demo] moved signal received: ", new_x))
