extends CharacterBody2D

enum skeleton_state {walk, dead}
@onready var hitbox: Area2D = $HitBox
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var walldetector: RayCast2D = $WallDetector
@onready var ground_detector: RayCast2D = $GroundDetector

const SPEED = 30.0
const JUMP_VELOCITY = -400.0

var status: skeleton_state
var direction = 1

func _ready() -> void:
	go_to_walk_state()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	match status:
		skeleton_state.walk:
			walk_state(delta)
		skeleton_state.dead:
			dead_state(delta)

	move_and_slide()
	
func go_to_walk_state():
	status = skeleton_state.walk
	anim.play("walk")

	

func go_to_dead_state():
	status = skeleton_state.dead
	anim.play("dead")
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	velocity = Vector2.ZERO
	
func walk_state(delta):
	velocity.x = SPEED * direction
	if walldetector.is_colliding():
		scale.x *= -1
		direction *= -1
	if not ground_detector.is_colliding():
		scale.x *= -1
		direction *= -1
	
func dead_state(_delta):
	pass
	
func take_damage():
	go_to_dead_state()
