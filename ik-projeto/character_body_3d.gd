extends CharacterBody3D

@export var left_leg : SpringArm3D
@export var right_leg : SpringArm3D
@export var interact_area : Area3D
@export var hand_marker : Marker3D
@export var look_at_mod : LookAtModifier3D
@onready var animation: AnimationPlayer = $AnimationPlayer

var interactable
var interacting = false

const SPEED = 7.5
const turn_speed = 2.5
var walk_timer := .0

func _physics_process(delta: float) -> void:
	if is_inside_tree():
		#if left_leg and right_leg:
			#print('Left Leg - ' + str(left_leg.get_hit_length()))
			#print('Right Leg - ' + str(right_leg.get_hit_length()))
			#if left_leg.get_hit_length() < 0.9 and right_leg.get_hit_length() < 0.9:
				#global_position.y =  left_leg.get_child(0).global_position.y
			#if global_position.y > left_leg.get_child(0).global_position.y and global_position.y > right_leg.get_child(0).global_position.y:
				#velocity += get_gravity() * delta

		if !interacting:
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				rotate(Vector3.UP, turn_speed * delta)
			if  Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
				rotate(Vector3.UP, -turn_speed * delta)
			
			
			var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
			if direction:
				velocity.x = direction.x * SPEED
				velocity.z = direction.z * SPEED
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				velocity.z = move_toward(velocity.z, 0, SPEED)
			
				
			if interact_area:
				if Input.is_action_just_pressed("interact"):
					if interactable:
							interacting = true
							print('Grabing')
							velocity.x = move_toward(velocity.x, 0, SPEED)
							velocity.z = move_toward(velocity.z, 0, SPEED)
							var begin_position = hand_marker.global_position
							var tween : Tween = create_tween()
							tween.tween_property(hand_marker, "global_position", interactable.global_position, 0.3).set_ease(Tween.EASE_IN_OUT)
							tween.tween_property(hand_marker, "global_position", begin_position, 0.3).set_ease(Tween.EASE_OUT_IN)
							await tween.step_finished
							animation.play("pickup", -1, 3.0)
							interactable.get_parent().queue_free()
							await tween.finished
							tween.kill()
							interacting = false
		move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	print(body.name + " Entered")
	if body.is_in_group('interact'):
		interactable = body
		look_at_mod.target_node = interactable.get_path()
		body.get_parent().get_child(0).set_visible(true)


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group('interact'):
		interactable = null
		look_at_mod.target_node = ""
		body.get_parent().get_child(0).set_visible(false)
