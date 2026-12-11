extends MeshInstance3D

var noise_macro: FastNoiseLite
var noise_mid: FastNoiseLite
var noise_micro: FastNoiseLite

var map_size = 800.0 
var village_center = Vector2(0, 0)
var castle_center = Vector2(250, -200)

func _ready(): # If there's no seed yet, generate a random one and save it
	if GameState.world_seed == 0:
		GameState.world_seed = randi()

	noise_macro = FastNoiseLite.new()
	noise_macro.seed = GameState.world_seed
	noise_macro.frequency = 0.003 
	noise_macro.fractal_octaves = 3

	noise_mid = FastNoiseLite.new()
	noise_mid.seed = GameState.world_seed + 1
	noise_mid.frequency = 0.015
	
	noise_micro = FastNoiseLite.new()
	noise_micro.seed = GameState.world_seed + 2
	noise_micro.frequency = 0.08
	
	generate_terrain()

# Helper to find distance from a point to a line segment (for the trail)
func _dist_to_trail(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab = b - a
	var ap = p - a
	var t = clampf(ap.dot(ab) / ab.length_squared(), 0.0, 1.0)
	var closest = a + ab * t
	return p.distance_to(closest)

func _calculate_height(x: float, z: float) -> float:
	var h = noise_macro.get_noise_2d(x, z) * 50.0
	h += noise_mid.get_noise_2d(x, z) * 10.0
	h += noise_micro.get_noise_2d(x, z) * 2.0
	
	# Flatten the Village (Radius 25 is perfectly flat, blends out to 60)
	var dist_v = Vector2(x, z).distance_to(village_center)
	var v_blend = smoothstep(25.0, 60.0, dist_v)
	h = 0.0 + (h - 0.0) * v_blend
	
	var dist_c = Vector2(x, z).distance_to(castle_center)
	var c_blend = smoothstep(60.0, 120.0, dist_c)
	var castle_height = 15.0
	h = castle_height + (h - castle_height) * c_blend
	
	var edge = maxf(absf(x), absf(z))
	if edge > 350.0:
		h += pow((edge - 350.0) / 50.0, 2.0) * 60.0
		
	return h

# This is the new "Trail" function
func get_height_at(x: float, z: float) -> float:
	var base_h = _calculate_height(x, z)
	
	# Trail from Village to Castle
	var trail_dist = _dist_to_trail(Vector2(x, z), village_center, castle_center)
	if trail_dist < 15.0:
		# Flatten the trail smoothly
		var trail_h = noise_macro.get_noise_2d(x, z) * 50.0 # Follow macro hills
		var blend = smoothstep(15.0, 0.0, trail_dist) # 0 at edge, 1 at center
		base_h = lerpf(base_h, trail_h, blend)
		
	return base_h

func is_on_trail(x: float, z: float) -> bool:
	return _dist_to_trail(Vector2(x, z), village_center, castle_center) < 8.0

func generate_terrain():
	var res = 200
	var step = map_size / res 
	var verts = PackedVector3Array()
	var indices = PackedInt32Array()

	for j in range(res + 1):
		for i in range(res + 1):
			var x = (i - res/2.0) * step
			var z = (j - res/2.0) * step
			var y = get_height_at(x, z)
			verts.append(Vector3(x, y, z))

	for j in range(res):
		for i in range(res):
			var a = j * (res + 1) + i
			var b = a + 1
			var c = a + (res + 1)
			var d = c + 1
			indices.append(a); indices.append(b); indices.append(c)
			indices.append(b); indices.append(d); indices.append(c)

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	for idx in indices:
		st.set_smooth_group(-1)
		var v = verts[idx]
		
		# Color logic
		var c = Color(0.35, 0.65, 0.25) # Default Grass
		if is_on_trail(v.x, v.z):
			c = Color(0.45, 0.35, 0.25) # Dirt brown
		elif v.y > 35.0: c = Color(0.85, 0.85, 0.85) # Snow
		elif v.y > 20.0: c = Color(0.5, 0.5, 0.5) # Rock
		elif v.y > 8.0: c = Color(0.4, 0.55, 0.25) # Dry grass
			
		st.set_color(c)
		st.add_vertex(v)
		
	st.generate_normals()
	self.mesh = st.commit()

	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	self.material_override = mat

	var shape = ConcavePolygonShape3D.new()
	var faces = PackedVector3Array()
	for idx in indices:
		faces.append(verts[idx])
	shape.set_faces(faces)
	
	var col = CollisionShape3D.new()
	col.shape = shape
	var body = StaticBody3D.new()
	body.add_child(col)
	add_child(body)
