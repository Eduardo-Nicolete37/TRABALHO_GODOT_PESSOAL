extends CharacterBody2D

enum PlayerState { Idle, Walking, jump, duck, fall, slide, dead }

@onready var anim: AnimatedSprite2D = $Sprites
@onready var colisao: CollisionShape2D = $Colisao
@onready var HitBox: Area2D = $HitBox



@export var SPEED = 80.0
@export var acce = 1000 
@export var dece = 1000
@export var max_count = 2
@export var slide_dece = 100 

var count = 0 
const JUMP_VELOCITY = -300.0
var direction = 0
var status: PlayerState

func _ready() -> void:
	go_to_idle_state()

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	

	match status:
		PlayerState.Idle: idle_state(delta)
		PlayerState.Walking: walk_state(delta)
		PlayerState.jump: jump_state(delta)
		PlayerState.duck: duck_state(delta)
		PlayerState.fall: fall_state(delta)
		PlayerState.slide: slide_state(delta)
		PlayerState.dead: dead_state(delta)
			
	move_and_slide()
	
	
	if status != PlayerState.slide:
		colisao.rotation = 0



func apply_movement(delta):
	direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * SPEED, acce * delta)
		if direction != 0:
			anim.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, dece * delta)



func idle_state(delta):
	apply_movement(delta)
	if velocity.x != 0:
		go_to_walk_state()
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
	if Input.is_action_just_pressed("duck") and is_on_floor():
		go_to_duck_state()
	if not is_on_floor():
		go_to_fall_state()

func walk_state(delta):
	apply_movement(delta)
	if velocity.x == 0:
		go_to_idle_state()
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
	if not is_on_floor():
		go_to_fall_state()
	if Input.is_action_just_pressed("duck"):
		go_to_slide_state() 

func jump_state(delta):
	apply_movement(delta)
	if Input.is_action_just_pressed("jump") and can_jump():
		go_to_jump_state()
	if velocity.y > 0:
		go_to_fall_state()

func fall_state(delta):
	apply_movement(delta)
	if is_on_floor():
		count = 0
		go_to_idle_state()
	elif Input.is_action_just_pressed("jump") and can_jump():
		go_to_jump_state()

func duck_state(_delta):
	velocity.x = move_toward(velocity.x, 0, dece * _delta)
	if Input.is_action_just_released("duck"):
		exit_from_duck_state()
		go_to_idle_state()
		
func slide_state(delta):
	velocity.x = move_toward(velocity.x, 0, slide_dece * delta)
	
	if abs(velocity.x) < 1:
		exit_slide_state()
		go_to_idle_state()
	
	
func dead_state(_delta):
	pass



func go_to_idle_state():
	status = PlayerState.Idle
	anim.play("Idle")

func go_to_walk_state():
	status = PlayerState.Walking
	anim.play("Walking")

func go_to_jump_state():
	status = PlayerState.jump
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	count += 1

func go_to_fall_state():
	status = PlayerState.fall
	anim.play("fall")

func go_to_duck_state():
	status = PlayerState.duck
	anim.play("duck")
	
	if colisao.shape is CapsuleShape2D:
		colisao.shape.height = 24
		colisao.position.y = 3.5
		

func go_to_dead_state():
	status = PlayerState.dead
	velocity = Vector2.ZERO
	anim.play("dead")
	

func exit_from_duck_state():
	if colisao.shape is CapsuleShape2D:
		colisao.shape.height = 29
		colisao.position.y = 0
		
func go_to_slide_state(): 
	status = PlayerState.slide
	anim.play("slide")
	colisao.rotation = deg_to_rad(90) 
	HitBox.rotation = deg_to_rad(90) 

	
func exit_slide_state():
	colisao.rotation = 0
	HitBox.rotation = 0
	

func can_jump() -> bool:
	return count < max_count


func _on_hit_box_area_entered(area: Area2D) -> void:
	if status == PlayerState.dead:  
		return
	if velocity.y > 0:
		if area.get_parent().has_method("take_damage"):  
			area.get_parent().take_damage()
			velocity.y = JUMP_VELOCITY   
		else:
			go_to_dead_state()

# Video 28 minuto 14:05
