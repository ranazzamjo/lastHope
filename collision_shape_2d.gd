# coin.gd
extends Area2D

# تعريف إشارة جديدة. سنستخدمها لإخبار مدير المستوى أنه تم جمع هذه العملة.
signal coin_collected

func _on_body_entered(body):
	# نتأكد أن من دخل هو اللاعب
	if body.is_in_group("player"):
		# نرسل الإشارة
		emit_signal("coin_collected")
		# نجعل العملة تختفي
		queue_free()
