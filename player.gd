# ============================================================================
#  Player Controller Script (player.gd)
#  النسخة النهائية الكاملة - مع نظام الموت عند السقوط المعتمد على الكود
# ============================================================================
extends CharacterBody2D

# ----------------------------------------------------------------------------
#  1. المتغيرات الأساسية (يمكن تعديلها من المحرر)
# ----------------------------------------------------------------------------
@export var speed: float = 200.0
@export var jump_velocity: float = -500.0
@export var gravity: float = 980.0

# "ارتفاع الموت": إذا نزل اللاعب عن هذا الارتفاع، يموت.
# قم بتعديل هذا الرقم من الـ Inspector أو هنا مباشرة.
@export var death_y_position: float = 1140.0

# ----------------------------------------------------------------------------
#  2. مراجع العقد (Node References)
# ----------------------------------------------------------------------------
# @onready تضمن أن العقدة جاهزة قبل استخدامها
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# ============================================================================
#  3. المعالجة الفيزيائية (Physics Loop)
# ============================================================================
# هذه الدالة هي قلب حركة اللاعب، وتُستدعى كل إطار فيزيائي
func _physics_process(delta: float) -> void:
	# ---------------------------------
	# أ. تطبيق الجاذبية
	# ---------------------------------
	if not is_on_floor():
		velocity.y += gravity * delta

	# ---------------------------------
	# ب. التعامل مع القفز
	# ---------------------------------
	# "ui_accept" هي عادةً زر المسافة (Space) أو Enter
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity

	# ---------------------------------
	# ج. التعامل مع الحركة الأفقية
	# ---------------------------------
	var direction: float = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * speed
	
	# ---------------------------------
	# د. تحديث الأنيميشن
	# ---------------------------------
	update_animation()
	
	# ---------------------------------
	# هـ. التحقق من السقوط والموت
	# ---------------------------------
	# إذا نزل اللاعب عن الارتفاع المحدد، نستدعي دالة الموت
	if self.position.y > death_y_position:
		self.die()
	
	# ---------------------------------
	# و. تحريك الشخصية
	# ---------------------------------
	# هذه الدالة يجب أن تكون في النهاية دائمًا
	move_and_slide()

# ============================================================================
#  4. الدوال المساعدة (Helper Functions)
# ============================================================================

# دالة لتحديث الأنيميشن بناءً على السرعة الفعلية
func update_animation() -> void:
	# قلب اتجاه الصورة حسب اتجاه السرعة
	if velocity.x > 0:
		animated_sprite.flip_h = false
	elif velocity.x < 0:
		animated_sprite.flip_h = true

	# اختيار الأنيميشن المناسب
	if not is_on_floor():
		animated_sprite.play("jump")
	else:
		# التحقق من السرعة الأفقية لتحديد الركض أو الوقوف
		if velocity.x != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")

# دالة الموت (تعيد تحميل المشهد الحالي)
func die() -> void:
	print("Player has died! Reloading current scene.")
	get_tree().reload_current_scene()

# ============================================================================
#  5. دوال الاستجابة لإشارات البوابات (Signal Responders)
# ============================================================================
# هذه الدوال يجب أن تكون متصلة بإشارة "body_entered" من كل بوابة

func _on_portal_to_map_1_body_entered(body: Node2D) -> void:
	if body == self:
		get_tree().change_scene_to_file("res://map1.tscn")

func _on_portal_to_map_2_body_entered(body: Node2D) -> void:
	if body == self:
		get_tree().change_scene_to_file("res://map2 .tscn")

func _on_portal_to_map_3_body_entered(body: Node2D) -> void:
	if body == self:
		get_tree().change_scene_to_file("res://maps/map3.tscn")

func _on_portal_kill_body_entered(body: Node2D) -> void:
	if body == self:
		self.die()
