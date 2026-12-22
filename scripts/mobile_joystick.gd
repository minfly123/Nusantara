extends Control

signal vector_changed(value: Vector2)

var finger_id := -1
var value := Vector2.ZERO
var knob_position := Vector2.ZERO
var active := false
const RADIUS := 62.0

func _ready() -> void:
    custom_minimum_size = Vector2(164, 164)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, RADIUS + 8.0, Color(0.02, 0.04, 0.07, 0.22))
    draw_circle(center, RADIUS, Color(0.08, 0.12, 0.17, 0.48))
    draw_arc(center, RADIUS, 0.0, TAU, 64, Color(0.82, 0.9, 0.96, 0.48), 2.0, true)
    var knob := center + knob_position
    draw_circle(knob, 28.0, Color(0.78, 0.87, 0.95, 0.88))
    draw_arc(knob, 28.0, 0.0, TAU, 48, Color.WHITE, 2.0, true)

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and finger_id == -1:
            finger_id = event.index
            active = true
            _update_value(event.position)
            accept_event()
        elif not event.pressed and event.index == finger_id:
            finger_id = -1
            active = false
            value = Vector2.ZERO
            knob_position = Vector2.ZERO
            vector_changed.emit(value)
            queue_redraw()
            accept_event()
    elif event is InputEventScreenDrag and event.index == finger_id:
        _update_value(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            active = true
            _update_value(event.position)
        else:
            active = false
            value = Vector2.ZERO
            knob_position = Vector2.ZERO
            vector_changed.emit(value)
            queue_redraw()
    elif event is InputEventMouseMotion and active:
        _update_value(event.position)

func _update_value(point: Vector2) -> void:
    var delta := point - size * 0.5
    knob_position = delta.limit_length(RADIUS)
    value = Vector2(knob_position.x / RADIUS, knob_position.y / RADIUS)
    vector_changed.emit(value)
    queue_redraw()
