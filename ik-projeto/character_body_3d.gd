extends CharacterBody3D

@export var left_leg : SpringArm3D
@export var right_leg : SpringArm3D

const SPEED = 7.5
const turn_speed = 2.5
var walk_timer := .0

func _physics_process(delta: float) -> void:
	if is_inside_tree():
		velocity += get_gravity() * delta

		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			rotate(Vector3.UP, turn_speed * delta)
		if  Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			rotate(Vector3.UP, -turn_speed * delta)
		
		var input_dir := Input.get_vector("ui_right", "ui_left", "ui_down","ui_up")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
		
		#if Input.is_action_pressed("Interact"):
			#velocity.x = move_toward(velocity.x, 0, SPEED)
			#velocity.z = move_toward(velocity.z, 0, SPEED)

		move_and_slide()
