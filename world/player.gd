extends CharacterBody2D

func _ready() -> void:
	add_to_group("PLAYER")


func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("left", "right", "up", "down")
	velocity += dir * 20
	velocity = velocity.move_toward(Vector2.ZERO, 10)
	move_and_slide()
