extends CharacterBody3D

@export var max_speed: float = 7.5
@export var acceleration: float = 42.0
@export var gravity: float = 22.0
@export var look_sensitivity: float = 0.0035
@export var touch_move_radius: float = 115.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var _move_touch_id: int = -1
var _look_touch_id: int = -1
var _move_origin: Vector2 = Vector2.ZERO
var _move_current: Vector2 = Vector2.ZERO
var _mouse_look_active := false
var _move_vector := Vector2.ZERO
var _pitch := 0.0

signal movement_stick_changed(origin: Vector2, current: Vector2, visible: bool)

func _ready() -> void:
    floor_snap_length = 0.25
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        _handle_screen_touch(event)
    elif event is InputEventScreenDrag:
        _handle_screen_drag(event)
    elif event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            _mouse_look_active = event.pressed
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _apply_look(event.relative)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _handle_screen_touch(event: InputEventScreenTouch) -> void:
    if event.pressed:
        var screen_width := get_viewport().get_visible_rect().size.x
        if event.position.x < screen_width * 0.5 and _move_touch_id == -1:
            _move_touch_id = event.index
            _move_origin = event.position
            _move_current = event.position
            _update_touch_move()
        elif event.position.x >= screen_width * 0.5 and _look_touch_id == -1:
            _look_touch_id = event.index
    else:
        if event.index == _move_touch_id:
            _move_touch_id = -1
            _move_vector = Vector2.ZERO
            movement_stick_changed.emit(Vector2.ZERO, Vector2.ZERO, false)
        elif event.index == _look_touch_id:
            _look_touch_id = -1

func _handle_screen_drag(event: InputEventScreenDrag) -> void:
    if event.index == _move_touch_id:
        _move_current = event.position
        _update_touch_move()
    elif event.index == _look_touch_id:
        _apply_look(event.relative)

func _update_touch_move() -> void:
    var drag := _move_current - _move_origin
    var strength := clampf(drag.length() / touch_move_radius, 0.0, 1.0)
    _move_vector = drag.normalized() * strength if drag.length() > 0.001 else Vector2.ZERO
    movement_stick_changed.emit(_move_origin, _move_current, true)

func _apply_look(relative: Vector2) -> void:
    rotate_y(-relative.x * look_sensitivity)
    _pitch = clampf(_pitch - relative.y * look_sensitivity, deg_to_rad(-85.0), deg_to_rad(85.0))
    head.rotation.x = _pitch

func _physics_process(delta: float) -> void:
    var input_vector := _get_movement_input()
    var direction := (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var target_velocity := direction * max_speed * input_vector.length()
    velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif velocity.y < 0.0:
        velocity.y = 0.0

    move_and_slide()

func _get_movement_input() -> Vector2:
    if _move_touch_id != -1:
        return _move_vector

    var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    return keys

func set_touch_move_radius(value: float) -> void:
    touch_move_radius = maxf(value, 1.0)
