extends Node2D

func _ready() -> void:
	print("[sample] GDScript ready")
	var m = MoonMover.new()
	add_child(m)
	print("[sample] MoonMover added")
