extends Node3D

var pikmin_color := Color.WHITE


func _ready() -> void:
	$Spirit.modulate = pikmin_color.lightened(0.45)
	$Puff.emitting = true
	# This effect belongs to the level, so deleting the Pikmin won't cut it off.
	var tween := create_tween().set_parallel(true)
	tween.tween_property($Spirit, "position:y", 2.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property($Spirit, "modulate:a", 0.0, 0.5).set_delay(0.8)
	tween.finished.connect(queue_free)
