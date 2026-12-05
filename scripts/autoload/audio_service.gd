extends Node
## AudioService: stub sederhana (sfx bgm via AudioStreamPlayer). Path dari data, bukan hardcode.

var _bgm: AudioStreamPlayer

func play_bgm(path: String) -> void:
    if _bgm == null:
        _bgm = AudioStreamPlayer.new()
        add_child(_bgm)
    var stream: AudioStream = load(path) if path != "" else null
    if stream:
        _bgm.stream = stream
        _bgm.play()

func stop_bgm() -> void:
    if _bgm:
        _bgm.stop()
