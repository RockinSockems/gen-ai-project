extends CanvasLayer

@onready var hearts: Array[AnimatedSprite2D] = [
	$Hearts/Heart as AnimatedSprite2D,
	$Hearts/Heart2 as AnimatedSprite2D,
	$Hearts/Heart3 as AnimatedSprite2D,
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.health_changed.connect(update_current_hearts)
	update_current_hearts.call_deferred()
	
	Global.score_changed.connect(_on_score_changed)
	_on_score_changed(Global.score)
	#pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float):
	#if Global.game_win == true:
		#for i in range(hearts.size()):
			#hearts[i].visible = false
	pass

func update_current_hearts():
	#if Global.health >= 3:
		#Global.health = 3
		#$Hearts/Heart.play("default")
		#$Hearts/Heart2.play("default")
		#$Hearts/Heart3.play("default")
	#elif Global.health == 2:
		#$Hearts/Heart.play("default")
		#$Hearts/Heart2.play("default")
		#$Hearts/Heart3.play("lost")
	#elif Global.health == 1:
		#$Hearts/Heart.play("default")
		#$Hearts/Heart2.play("lost")
		#$Hearts/Heart3.play("lost")
	#else:
		#$Hearts/Heart.play("lost")
		#$Hearts/Heart2.play("lost")
		#$Hearts/Heart3.play("lost")
	var current_health := clampi(Global.health, 0, hearts.size())
	for i in range(hearts.size()):
		var animation_name := "default" if i < current_health else "lost"
		hearts[i].play(animation_name)

func _on_score_changed(new_score: int) -> void:
	#$Score/ScoreNumber.text = str(new_score)
	$Score/ScoreNumber.text = "Score: %s" % new_score
