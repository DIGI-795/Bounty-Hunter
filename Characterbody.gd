extends CharacterBody2D

@export var walk_speed: float = 300.0
@export_range(0.0, 1.0) var deceleration: float = 0.1
@onready var animated_sprite: AnimatedSprite2D = $animations

var attack: bool = false
var can_attack: bool = true

const ATTACK_COOLDOWN: float = 1

const JUMP_VELOCITY: float = -400.0

const DASH_SPEED: float = 900.0
const DASH_TIME: float = 0.8
const DASH_COOLDOWN: float = 1

const AXE: PackedScene = preload("res://axe.tscn")
const THROW_COOLDOWN: float = 1

var tween: Tween
var dash_velocity: float = 0.0
var dash: bool = false
var can_dash: bool = true

var can_throw: bool = true

func _ready() -> void:
	animated_sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("Atacar") and can_attack and not attack and not dash and is_on_floor():
		attack = true
		animated_sprite.play("Attack")

	if attack:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * deceleration)
		move_and_slide()
		return

	if Input.is_action_just_pressed("Dash") and can_dash and not dash and is_on_floor():
		start_dash()

	if dash:
		var facing: float = -1.0 if animated_sprite.flip_h else 1.0
		velocity.x = facing * dash_velocity
		velocity.y = 0.0
		move_and_slide() 
		return  

	var direccion: float = Input.get_axis("Izquierda", "Derecha")
	if direccion != 0.0:
		velocity.x = direccion * walk_speed
		animated_sprite.flip_h = direccion < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * deceleration)
	

	if Input.is_action_just_pressed("Lanzar") and can_throw and not attack and not dash:
		throw_axe()

	if Input.is_action_just_pressed("Saltar") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	move_and_slide()

	if not is_on_floor():
		animated_sprite.play("Jump")
	elif absf(velocity.x) > 5.0:
		animated_sprite.play("Walk")
	else:
		animated_sprite.play("Idle")

func start_dash() -> void:
	dash = true
	dash_velocity = DASH_SPEED
	animated_sprite.play("Dash")

	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "dash_velocity", 0.0, DASH_TIME).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_on_dash_finished)

func _on_dash_finished() -> void:
	dash = false
	can_dash = false
	await get_tree().create_timer(DASH_COOLDOWN).timeout
	can_dash = true

func _on_animation_finished() -> void:
	if animated_sprite.animation == "Attack":
		attack = false
		can_attack = false
		await get_tree().create_timer(ATTACK_COOLDOWN).timeout
		can_attack = true
	if animated_sprite.animation == "Throw": 
		throw_axe()

func throw_axe() -> void:
		can_throw = false
		var axe := AXE.instantiate()
		var ENFRENTE: float = -1.0 if animated_sprite.flip_h else 1.0
		axe.direction = ENFRENTE
		axe.global_position = global_position + Vector2(20.0 * ENFRENTE, -10.0)
		get_parent().add_child(axe) 
		await get_tree().create_timer(THROW_COOLDOWN).timeout
		can_throw = true
