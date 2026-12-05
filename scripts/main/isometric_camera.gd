extends Camera3D
## Kamera isometrik ortografik tetap: pan (drag/dua jari), zoom (wheel/pinch), batas area.
## Tidak ada rotasi 360 derajat (locked architecture).

const PAN_SPEED := 24.0
const ZOOM_STEP := 0.6
const MIN_SIZE := 8.0
const MAX_SIZE := 40.0
const BOUND := 96.0

var _dragging := false
var _last := Vector2.ZERO

func _ready() -> void:
    projection = Camera3D.PROJECTION_ORTHOGONAL
    size = 18.0
    rotation_degrees = Vector3(-35.264, 45.0, 0.0)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
            _zoom(-ZOOM_STEP)
        elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
            _zoom(ZOOM_STEP)
        elif mb.button_index == MOUSE_BUTTON_MIDDLE or mb.button_index == MOUSE_BUTTON_RIGHT:
            _dragging = mb.pressed
            _last = mb.position
    elif event is InputEventMouseMotion and _dragging:
        var mm := event as InputEventMouseMotion
        var delta := mm.position - _last
        _last = mm.position
        var right := -global_transform.basis.x
        var fwd := Vector3(global_transform.basis.z.x, 0, global_transform.basis.z.z).normalized()
        global_position += (right * delta.x + fwd * delta.y) * PAN_SPEED * 0.05
        _clamp_position()
    elif event is InputEventScreenDrag:
        var sd := event as InputEventScreenDrag
        var right := -global_transform.basis.x
        var fwd := Vector3(global_transform.basis.z.x, 0, global_transform.basis.z.z).normalized()
        global_position += (right * sd.relative.x + fwd * sd.relative.y) * PAN_SPEED * 0.05
        _clamp_position()

func _zoom(step: float) -> void:
    size = clamp(size + step, MIN_SIZE, MAX_SIZE)

func _clamp_position() -> void:
    global_position = Vector3(clamp(global_position.x, -BOUND, BOUND), global_position.y, clamp(global_position.z, -BOUND, BOUND))
