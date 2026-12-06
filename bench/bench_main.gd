extends Node

# 受け側ディスパッチ計測ドライバ。
# 最初のフレームで計測を開始し、120 フレーム経過後に BENCH_MS を
# 出力して終了する。子ノードは MoonBenchNode x1000。

var frames := 0
var start_msec := 0


func _process(_delta: float) -> void:
	frames += 1
	if frames == 1:
		start_msec = Time.get_ticks_msec()
	elif frames == 121:
		var elapsed := Time.get_ticks_msec() - start_msec
		print("BENCH_MS ", elapsed)
		get_tree().quit()
