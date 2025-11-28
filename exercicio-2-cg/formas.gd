extends Node2D

# Texturas para os padrões
var listras_texture: Texture2D
var pontos_texture: Texture2D
var current_texture: Texture2D

# Configurações de tiling
var tiles_x: float = 1.0
var tiles_y: float = 1.0

# Referências aos polígonos
var triangulo: Polygon2D
var hexagono: Polygon2D
var estrela: Polygon2D

func _ready():
	# Aguarda o primeiro frame para garantir que a viewport está carregada
	await get_tree().process_frame
	
	# Carrega as texturas
	carregar_texturas()
	
	# Obtém referências aos polígonos
	triangulo = $Triangulo
	hexagono = $Hexagono
	estrela = $Estrela
	
	# Configura os polígonos
	setup_triangulo()
	setup_hexagono()
	setup_estrela()
	
	# Aplica a textura inicial (listras)
	aplicar_textura_listras()
	
	# Exibe instruções
	print("Instruções:")
	print("Tecla 1 - Textura de Listras")
	print("Tecla 2 - Textura de Pontos")
	print("Teclas Q/A - Aumentar/Diminuir tiles_x")
	print("Teclas W/S - Aumentar/Diminuir tiles_y")
	print("Tecla R - Resetar tiling")

func carregar_texturas():
	# Tenta carregar as texturas, se não existir, cria texturas procedurais
	listras_texture = load("res://listras.png")
	if not listras_texture:
		listras_texture = criar_textura_listras()
	
	pontos_texture = load("res://pontos.png")
	if not pontos_texture:
		pontos_texture = criar_textura_pontos()

func setup_triangulo():
	# Define os pontos do triângulo
	var pontos_triangulo = PackedVector2Array([
		Vector2(0, -100),
		Vector2(100, 100),
		Vector2(-100, 100)
	])
	triangulo.polygon = pontos_triangulo
	
	# Configura cores dos vértices (interpolação)
	triangulo.vertex_colors = PackedColorArray([
		Color.RED,
		Color.GREEN,
		Color.BLUE
	])
	
	# Adiciona contorno
	add_contorno(triangulo, pontos_triangulo, Color.WHITE)
	
	# POSICIONAMENTO CENTRALIZADO - 1ª coluna
	var viewport_size = get_viewport_rect().size
	triangulo.position = Vector2(viewport_size.x * 0.25, viewport_size.y * 0.5)
	
	# Adiciona área de colisão para detecção de clique
	add_area_colisao(triangulo, "triangulo")

func setup_hexagono():
	# Define os pontos do hexágono
	var pontos_hexagono = PackedVector2Array()
	var raio = 80
	var lados = 6
	
	for i in range(lados):
		var angulo = i * (2 * PI / lados)
		var ponto = Vector2(cos(angulo) * raio, sin(angulo) * raio)
		pontos_hexagono.append(ponto)
	
	hexagono.polygon = pontos_hexagono
	
	# Configura cores dos vértices
	hexagono.vertex_colors = PackedColorArray([
		Color.CYAN,
		Color.MAGENTA,
		Color.YELLOW,
		Color.ORANGE,
		Color.PURPLE,
		Color.PINK
	])
	
	# Adiciona contorno
	add_contorno(hexagono, pontos_hexagono, Color.WHITE)
	
	# POSICIONAMENTO CENTRALIZADO - 2ª coluna (centro)
	var viewport_size = get_viewport_rect().size
	hexagono.position = Vector2(viewport_size.x * 0.5, viewport_size.y * 0.5)
	
	# Adiciona área de colisão para detecção de clique
	add_area_colisao(hexagono, "hexagono")

func setup_estrela():
	# Define os pontos da estrela
	var pontos_estrela = PackedVector2Array()
	var raio_externo = 100
	var raio_interno = 40
	var pontas = 5
	
	for i in range(pontas * 2):
		var angulo = i * (PI / pontas)
		var raio = raio_externo if i % 2 == 0 else raio_interno
		var ponto = Vector2(cos(angulo) * raio, sin(angulo) * raio)
		pontos_estrela.append(ponto)
	
	estrela.polygon = pontos_estrela
	
	# Configura cores dos vértices
	var cores_estrela = PackedColorArray()
	for i in range(pontas * 2):
		var t = float(i) / (pontas * 2)
		cores_estrela.append(Color.from_hsv(t, 0.8, 1.0))
	
	estrela.vertex_colors = cores_estrela
	
	# Adiciona contorno
	add_contorno(estrela, pontos_estrela, Color.WHITE)
	
	# POSICIONAMENTO CENTRALIZADO - 3ª coluna
	var viewport_size = get_viewport_rect().size
	estrela.position = Vector2(viewport_size.x * 0.75, viewport_size.y * 0.5)
	
	# Adiciona área de colisão para detecção de clique
	add_area_colisao(estrela, "estrela")

func add_contorno(polygon_node: Polygon2D, pontos: PackedVector2Array, cor: Color):
	var line2d = Line2D.new()
	line2d.points = pontos
	line2d.closed = true
	line2d.width = 3.0
	line2d.default_color = cor
	line2d.z_index = 1
	
	polygon_node.add_child(line2d)

func add_area_colisao(polygon_node: Polygon2D, nome: String):
	var area = Area2D.new()
	var collision = CollisionPolygon2D.new()
	
	# Usa o mesmo polígono para a colisão
	collision.polygon = polygon_node.polygon
	
	area.add_child(collision)
	area.name = "Area_" + nome
	polygon_node.add_child(area)
	
	# Conecta o sinal de input
	area.input_event.connect(_on_polygon_input.bind(polygon_node))

func _on_polygon_input(viewport, event, shape_idx, polygon_node: Polygon2D):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			mudar_cores_polygon(polygon_node)

func mudar_cores_polygon(polygon: Polygon2D):
	var novas_cores = PackedColorArray()
	for i in range(polygon.vertex_colors.size()):
		novas_cores.append(Color.from_hsv(randf(), 0.8, 1.0))
	polygon.vertex_colors = novas_cores
	
	# Efeito visual de feedback
	polygon.modulate = Color(1.2, 1.2, 1.2)
	var tween = create_tween()
	tween.tween_property(polygon, "modulate", Color.WHITE, 0.2)

func _input(event):
	# Alternar texturas com teclas 1 e 2
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				aplicar_textura_listras()
			KEY_2:
				aplicar_textura_pontos()
			KEY_Q:
				ajustar_tiles_x(0.5)
			KEY_A:
				ajustar_tiles_x(-0.5)
			KEY_W:
				ajustar_tiles_y(0.5)
			KEY_S:
				ajustar_tiles_y(-0.5)
			KEY_R:
				resetar_tiling()

func aplicar_textura_listras():
	current_texture = listras_texture
	aplicar_textura_a_todos()
	print("Textura: Listras")

func aplicar_textura_pontos():
	current_texture = pontos_texture
	aplicar_textura_a_todos()
	print("Textura: Pontos")

func aplicar_textura_a_todos():
	for polygon in [triangulo, hexagono, estrela]:
		if polygon:
			polygon.texture = current_texture
			polygon.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			# Aplica o tiling atual
			aplicar_tiling(polygon)

func aplicar_tiling(polygon: Polygon2D):
	polygon.texture_scale = Vector2(tiles_x, tiles_y)

func ajustar_tiles_x(valor: float):
	tiles_x += valor
	tiles_x = max(0.1, tiles_x)  # Evita valores negativos ou zero
	aplicar_textura_a_todos()
	print("Tiles X: ", tiles_x)

func ajustar_tiles_y(valor: float):
	tiles_y += valor
	tiles_y = max(0.1, tiles_y)  # Evita valores negativos ou zero
	aplicar_textura_a_todos()
	print("Tiles Y: ", tiles_y)

func resetar_tiling():
	tiles_x = 1.0
	tiles_y = 1.0
	aplicar_textura_a_todos()
	print("Tiling resetado: X=", tiles_x, " Y=", tiles_y)

# Função para criar textura de listras proceduralmente
func criar_textura_listras() -> Texture2D:
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	
	for x in range(64):
		for y in range(64):
			var color = Color.WHITE
			# Cria listras verticais
			if x % 16 < 8:
				color = Color.BLACK
			
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar textura de pontos proceduralmente
func criar_textura_pontos() -> Texture2D:
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	
	# Preenche com cor de fundo
	image.fill(Color.WHITE)
	
	# Adiciona pontos
	for x in range(0, 64, 8):
		for y in range(0, 64, 8):
			# Desenha um ponto 4x4
			for dx in range(4):
				for dy in range(4):
					var px = x + dx
					var py = y + dy
					if px < 64 and py < 64:
						image.set_pixel(px, py, Color.BLACK)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para redimensionar quando a janela for redimensionada
func _notification(what):
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_WM_SIZE_CHANGED:
		# Recalcula as posições quando a janela mudar de tamanho
		await get_tree().process_frame
		var viewport_size = get_viewport_rect().size
		triangulo.position = Vector2(viewport_size.x * 0.25, viewport_size.y * 0.5)
		hexagono.position = Vector2(viewport_size.x * 0.5, viewport_size.y * 0.5)
		estrela.position = Vector2(viewport_size.x * 0.75, viewport_size.y * 0.5)
