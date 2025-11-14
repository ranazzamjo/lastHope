# GDScript: أرفق هذا الكود إلى عقدة الـ TileMap
extends TileMap

# --- الإعدادات ---
# أضف إحداثيات كل البلاطات التي تريدها أن تكون صلبة في هذه القائمة
# Atlas Coords: (العمود, الصف)
const SOLID_TILES = [
	Vector2i(0, 1),  # مثال: بلاطة جدار
	Vector2i(1, 1),  # مثال: بلاطة صندوق
	Vector2i(2, 1)   # مثال: بلاطة عمود
]

# رقم الطبقة التي تحتوي على البلاط (عادة 0)
const TILE_LAYER = 0
# -----------------


func _ready():
	# استدعاء الدالة التي تبني الأجسام الفيزيائية
	var created_bodies_count = add_collisions_to_map()
	# طباعة رسالة للتأكيد بعد انتهاء العملية
	print("تمت إضافة ", created_bodies_count, " جسم فيزيائي إلى الخريطة.")


# دالة لإضافة أجسام التصادم بناءً على قائمة البلاطات الصلبة
func add_collisions_to_map() -> int:
	var used_cells = get_used_cells(TILE_LAYER)
	var body_count = 0

	# المرور على كل خلية (بلاطة) مستخدمة في الخريطة
	for cell in used_cells:
		# تحقق مما إذا كانت هذه البلاطة موجودة في قائمة البلاطات الصلبة
		if get_cell_atlas_coords(TILE_LAYER, cell) in SOLID_TILES:
			# حساب الموقع النهائي هنا بدلاً من الدالة المساعدة
			var tile_size_vec2 = Vector2(self.tile_set.tile_size)
			var final_position = map_to_local(cell) + (tile_size_vec2 / 2)
			
			# تمرير الموقع وحجم البلاطة جاهزين
			create_static_body_at(final_position, tile_size_vec2)
			body_count += 1
	
	return body_count


# --- تم تعديل الدالة هنا ---
# تم تغيير اسم المعامل "position" إلى "body_position" لتجنب التعارض
func create_static_body_at(body_position: Vector2, body_size: Vector2):
	var static_body = StaticBody2D.new()
	var collision_shape = CollisionShape2D.new()

	var rectangle_shape = RectangleShape2D.new()
	rectangle_shape.size = body_size
	
	collision_shape.shape = rectangle_shape
	
	static_body.add_child(collision_shape)
	
	# استخدام الاسم الجديد للمعامل
	static_body.position = body_position
	
	add_child(static_body)
