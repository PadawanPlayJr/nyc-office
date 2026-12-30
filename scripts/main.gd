extends Node2D
## NYC Office - protótipo 1.1
## Escolha qualquer pessoa do elenco e cumpra as missões da função dela num dia de trabalho.

const Pessoa := preload("res://scripts/pessoa.gd")

const MAPA := Vector2(2688, 1512)
const LIMITE := Rect2(30, 430, 2630, 1060)
const VELOCIDADE := 330.0
const VEL_NPC := 150.0
const DIST_ACAO := 115.0
const DURACAO_DIA := 480.0   # segundos reais de 09:00 às 18:00

## Câmera: "inteiro" = escritório todo na tela; "perto" = metade do escritório, seguindo o personagem.
const ZOOM_PERTO := 2.0      # multiplicador sobre o zoom do escritório inteiro (2 = 50% do cenário)
const ZOOM_MAX := 3.2        # o máximo que dá para chegar perto
const ZOOM_PASSO := 1.25     # cada toque em +/-, roda do mouse, L1/R1
const ZONA_MORTA := 0.22     # analógicos: ignora folga do controle
const AJUDA_CONTROLES := "Controles\nTeclado: setas/WASD andar · Shift correr · E/Espaço interagir · Z trocar câmera · +/− ou roda do mouse zoom · Tab missões · H ajuda · Esc menu\nControle Xbox / PlayStation: analógico esquerdo ou direcional andar · A/✕ interagir · B/○ ou gatilhos (LT/RT, L2/R2) correr · X/□ trocar câmera · Y/△ missões · LB/RB (L1/R1) ou analógico direito zoom · R3 trocar câmera · Start/Options ou botão do meio menu · View/Share/touchpad ajuda"

## Lugares do escritório (coordenadas da imagem do cenário, nos pés de quem está lá).
const PONTOS := {
	"porta_rua": Vector2(1380, 1462), "cafe": Vector2(330, 1118), "geladeira": Vector2(230, 1125),
	"bebedouro": Vector2(585, 1125), "doca": Vector2(360, 1470), "portao": Vector2(560, 1466),
	"guarita": Vector2(1130, 1446), "balanca": Vector2(1010, 1470), "recepcao": Vector2(1980, 1480),
	"recepcao_cadeira": Vector2(1952, 1408), "banheiro": Vector2(1620, 1466), "reuniao": Vector2(1690, 525),
	"sala_tv": Vector2(2163, 712), "dormitorio": Vector2(2230, 1170), "quadro": Vector2(295, 575),
	"mesa_redonda": Vector2(1372, 600), "poltronas": Vector2(1215, 1180), "impressora": Vector2(1650, 1248),
	"plantas": Vector2(900, 592), "arcade": Vector2(2480, 580), "lixeiras": Vector2(2268, 1480),
	"chao": Vector2(1150, 700),
	"mesa_1": Vector2(408, 550), "mesa_2": Vector2(732, 682), "mesa_3": Vector2(275, 785),
	"mesa_4": Vector2(880, 900), "mesa_5": Vector2(1305, 862), "mesa_6": Vector2(1800, 795),
	"mesa_7": Vector2(865, 1210), "mesa_8": Vector2(1857, 1100),
}
## Onde e como se senta em cada lugar: [posição dos pés, pose, olhando para a esquerda?].
## Medido no cenário cenario-v5-chao.jpg: cadeira atrás da mesa = de frente para o computador; cadeira ao lado = de lado; cadeira na frente = de costas.
const ASSENTOS := {
	"mesa_1": [[Vector2(408, 550), "16", false]],
	"mesa_2": [[Vector2(732, 682), "16", true]],
	"mesa_3": [[Vector2(275, 785), "16", false]],
	"mesa_4": [[Vector2(880, 900), "17", false]],
	"mesa_5": [[Vector2(1305, 862), "16", false]],
	"mesa_6": [[Vector2(1800, 795), "16", true]],
	"mesa_7": [[Vector2(865, 1210), "16", false]],
	"mesa_8": [[Vector2(1857, 1100), "16", true]],
	"poltronas": [[Vector2(1215, 1180), "4b", false], [Vector2(1250, 1098), "4b", false], [Vector2(1460, 1100), "4b", true], [Vector2(1495, 1180), "4b", true]],
	"mesa_redonda": [[Vector2(1372, 600), "17", false], [Vector2(1268, 580), "4b", false], [Vector2(1475, 585), "4b", true]],
	"sala_tv": [[Vector2(2163, 712), "10", false], [Vector2(2382, 712), "10", false], [Vector2(2030, 705), "4b", false]],
}
const POSES_SENTADO := ["4", "4b", "16", "17", "18", "10", "10b"]
const NOME_LUGAR := {
	"porta_rua": "Porta da rua", "cafe": "Copa (café)", "geladeira": "Geladeira", "bebedouro": "Bebedouro",
	"doca": "Doca", "portao": "Portão da doca", "guarita": "Guarita", "balanca": "Balança",
	"recepcao": "Recepção", "banheiro": "Banheiros", "reuniao": "Sala de reunião", "sala_tv": "Sala da TV",
	"dormitorio": "Dormitório", "quadro": "Quadro branco", "mesa_redonda": "Mesa redonda",
	"poltronas": "Poltronas", "impressora": "Impressora", "plantas": "Plantas", "arcade": "Fliperama",
	"lixeiras": "Lixeiras", "recepcao_cadeira": "Recepção", "chao": "Escritório",
}
const PASSEIOS := ["cafe", "geladeira", "bebedouro", "banheiro", "poltronas", "mesa_redonda", "sala_tv"]

var dados: Dictionary = {}
var poses: Dictionary = {}

var estado := "menu"
var menu_layer: CanvasLayer
var jogo: Node2D
var gente: Node2D
var hud: CanvasLayer
var hud_topo: Label
var hud_missoes: RichTextLabel
var hud_dica: Label
var barra: ProgressBar
var aviso: PanelContainer
var aviso_label: Label
var aviso_t := 0.0
var fim_layer: CanvasLayer
var seta: Polygon2D
var seta_t := 0.0

var jogador: Node2D
var pasta_jogador := ""
var npcs: Dictionary = {}       # pasta -> Pessoa
var npc_estado: Dictionary = {} # pasta -> {alvo, espera, lugar}
var missoes: Array = []        # passos do dia, em ordem (cada um tem "grupo")
var grupos: Array = []         # títulos das missões do dia
var missao_idx := 0
var acao_t := -1.0
var acao_total := 1.0
var cam: Camera2D
var hud_painel: PanelContainer
var modo_cam := "inteiro"
var zoom_mult := 1.0         # 1 = escritório inteiro; ZOOM_PERTO = metade
var atualizador: Atualizador
var atu_status: Label
var atu_botao: Button
var atu_sim: Button
var atu_nao: Button
var atu_procurou_sozinho := false
var hora_t := 0.0


func _ready() -> void:
	randomize()
	dados = JSON.parse_string(FileAccess.get_file_as_string("res://data/personagens.json"))
	poses = JSON.parse_string(FileAccess.get_file_as_string("res://data/poses.json"))
	Input.joy_connection_changed.connect(_controle_mudou)
	mostrar_menu()


func _controle_mudou(dev: int, conectado: bool) -> void:
	if estado == "jogo" and aviso:
		if conectado:
			mostrar_aviso("🎮 Controle conectado: %s\nA/✕ interage · X/□ troca a câmera · View/Share mostra todos os botões" % Input.get_joy_name(dev), 4.0)
		else:
			mostrar_aviso("🎮 Controle desconectado.", 2.5)


# ---------------------------------------------------------------- MENU

func mostrar_menu() -> void:
	estado = "menu"
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var fundo := ColorRect.new()
	fundo.color = Color(0.2, 0.12, 0.4)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(fundo)

	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.add_theme_constant_override("separation", 10)
	menu_layer.add_child(caixa)

	var titulo := Label.new()
	titulo.text = "NYC OFFICE"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 56)
	titulo.add_theme_color_override("font_color", Color(1, 0.82, 0.25))
	caixa.add_child(titulo)
	var sub := Label.new()
	sub.text = "Escolha quem você vai ser hoje. Cada função tem missões diferentes."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 22)
	caixa.add_child(sub)

	var centro := CenterContainer.new()
	centro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caixa.add_child(centro)
	var grade := GridContainer.new()
	grade.columns = 7
	grade.add_theme_constant_override("h_separation", 12)
	grade.add_theme_constant_override("v_separation", 12)
	centro.add_child(grade)

	var chaves: Array = dados.keys()
	chaves.sort()
	for pasta in chaves:
		var info: Dictionary = dados[pasta]
		var b := Button.new()
		b.icon = load("res://assets/personagens/%s/pose5.png" % pasta) if poses[pasta].has("5") else load("res://assets/personagens/%s/pose1.png" % pasta)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.custom_minimum_size = Vector2(196, 330)
		b.text = "%s\n%s" % [info["nome"], info["funcao"]]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 17)
		b.tooltip_text = "%s\n\n%s" % [info["resumo"], _texto_ficha(info)]
		b.pressed.connect(comecar_dia.bind(pasta))
		grade.add_child(b)
	if grade.get_child_count() > 0:
		(grade.get_child(0) as Button).call_deferred("grab_focus")

	var rodape := Label.new()
	rodape.text = "Teclado: setas/WASD andar · Shift correr · E interagir · Z câmera · roda do mouse zoom · H ajuda\nControle Xbox/PlayStation: escolha com o direcional e A/✕ · no jogo, View/Share mostra todos os botões"
	rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rodape.add_theme_font_size_override("font_size", 18)
	caixa.add_child(rodape)
	_linha_atualizacao(caixa)


# ---------------------------------------------------------------- ATUALIZAÇÃO

func _linha_atualizacao(caixa: VBoxContainer) -> void:
	if atualizador == null:
		atualizador = Atualizador.new()
		add_child(atualizador)
		atualizador.procurou.connect(_atu_procurou)
		atualizador.progresso.connect(func(f): if atu_status: atu_status.text = "Baixando atualização... %d%%" % int(f * 100))
		atualizador.baixou.connect(_atu_baixou)
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 12)
	caixa.add_child(linha)
	atu_status = Label.new()
	atu_status.text = "Versão %s" % Atualizador.versao_atual()
	atu_status.add_theme_font_size_override("font_size", 17)
	atu_status.add_theme_color_override("font_color", Color(0.8, 0.78, 0.95))
	linha.add_child(atu_status)
	atu_botao = Button.new()
	atu_botao.text = "🔄 Verificar atualização"
	atu_botao.pressed.connect(_atu_procurar)
	linha.add_child(atu_botao)
	atu_sim = Button.new()
	atu_sim.text = "⬇ Sim, atualizar"
	atu_sim.visible = false
	atu_sim.pressed.connect(_atu_baixar)
	linha.add_child(atu_sim)
	atu_nao = Button.new()
	atu_nao.text = "Agora não"
	atu_nao.visible = false
	atu_nao.pressed.connect(func():
		atu_sim.visible = false
		atu_nao.visible = false
		atu_botao.visible = true
		atu_status.text = "Versão %s" % Atualizador.versao_atual())
	linha.add_child(atu_nao)
	var margem := Control.new()
	margem.custom_minimum_size = Vector2(0, 8)
	caixa.add_child(margem)
	# ao abrir o jogo, procura sozinho uma vez (sem incomodar se não tiver nada)
	if not atu_procurou_sozinho and Atualizador.repositorio() != "":
		atu_procurou_sozinho = true
		atualizador.procurar.call_deferred()


func _atu_procurar() -> void:
	atu_procurou_sozinho = true
	atu_status.text = "Procurando atualização..."
	atu_botao.disabled = true
	atualizador.procurar()


func _atu_procurou(tem_nova: bool, versao: String, erro: String) -> void:
	if atu_status == null or not is_instance_valid(atu_status):
		return
	atu_botao.disabled = false
	if tem_nova:
		atu_status.text = "Nova versão %s disponível (você tem a %s). Deseja atualizar?" % [versao, Atualizador.versao_atual()]
		atu_botao.visible = false
		atu_sim.visible = true
		atu_nao.visible = true
		atu_sim.grab_focus()
	elif erro != "":
		atu_status.text = "Versão %s · %s" % [Atualizador.versao_atual(), erro]
	else:
		atu_status.text = "Versão %s · você já está com a versão mais nova." % Atualizador.versao_atual()


func _atu_baixar() -> void:
	atu_sim.disabled = true
	atu_nao.visible = false
	atu_status.text = "Baixando atualização..."
	atualizador.baixar()


func _atu_baixou(ok: bool, erro: String) -> void:
	if atu_status == null or not is_instance_valid(atu_status):
		return
	atu_sim.disabled = false
	if not ok:
		atu_status.text = erro
		atu_sim.visible = false
		atu_botao.visible = true
		return
	atu_status.text = "Atualização %s baixada! O jogo vai reiniciar para usar a versão nova." % atualizador.versao_nova
	atu_sim.text = "↻ Reiniciar agora"
	atu_sim.pressed.disconnect(_atu_baixar)
	atu_sim.pressed.connect(func():
		OS.set_restart_on_exit(true)
		get_tree().quit())
	atu_sim.grab_focus()


func _texto_ficha(info: Dictionary) -> String:
	var f: Dictionary = info.get("ficha", {})
	if f.is_empty():
		return ""
	return "%s, %s anos, de %s.\n\"%s\"" % [f.get("tipo", ""), str(f.get("idade", "")), f.get("origem", ""), f.get("lema", "")]


# ---------------------------------------------------------------- DIA

func comecar_dia(pasta: String) -> void:
	if menu_layer:
		menu_layer.queue_free()
		menu_layer = null
	atu_status = null
	if fim_layer:
		fim_layer.queue_free()
		fim_layer = null
	if jogo:
		jogo.queue_free()
	if hud:
		hud.queue_free()
	npcs.clear()
	npc_estado.clear()

	pasta_jogador = pasta
	_montar_dia(dados[pasta])
	missao_idx = 0
	acao_t = -1.0
	hora_t = 0.0

	jogo = Node2D.new()
	add_child(jogo)
	var fundo := Sprite2D.new()
	fundo.texture = load("res://assets/cenarios/escritorio.jpg")
	fundo.centered = false
	jogo.add_child(fundo)

	gente = Node2D.new()
	gente.y_sort_enabled = true
	jogo.add_child(gente)

	# o balcão da recepção é recortado do cenário e entra no y-sort: quem senta atrás dele (SOL) fica escondida da cintura para baixo
	var balcao := Node2D.new()
	balcao.position = Vector2(1870, 1452)
	var bs := Sprite2D.new()
	bs.texture = load("res://assets/cenarios/balcao_recepcao.png")
	bs.centered = false
	bs.position = Vector2(0, -122)
	balcao.add_child(bs)
	gente.add_child(balcao)

	# mesas com a cadeira atrás: o tampo recortado fica na frente de quem senta nelas
	var moveis: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/moveis.json"))
	for nome in moveis:
		var mv: Dictionary = moveis[nome]
		var no := Node2D.new()
		no.position = Vector2(float(mv["x"]), float(mv["base"]))
		var sp := Sprite2D.new()
		sp.texture = load("res://assets/cenarios/movel_%s.png" % nome)
		sp.centered = false
		sp.position = Vector2(0, float(mv["y"]) - float(mv["base"]))
		no.add_child(sp)
		gente.add_child(no)

	for p in dados.keys():
		var pessoa: Node2D = Pessoa.new()
		pessoa.configurar(p, dados[p], poses[p])
		gente.add_child(pessoa)
		var posto: String = dados[p]["posto"]
		if p == pasta:
			jogador = pessoa
			pessoa.position = PONTOS["porta_rua"] + Vector2(0, -40)
		else:
			npcs[p] = pessoa
			npc_estado[p] = {"alvo": PONTOS[posto], "espera": randf_range(4, 25), "lugar": posto, "em_casa": true}
			if ASSENTOS.has(posto):
				var a: Array = _assento_livre(posto, p)
				npc_estado[p]["alvo"] = a[0]
				npc_estado[p]["assento"] = a
				pessoa.position = a[0]
				pessoa.pose_parado = str(a[1])
			else:
				pessoa.position = PONTOS[posto] + Vector2(randf_range(-15, 15), 0)
				pessoa.pose_parado = _pose_no_lugar(p, posto)

	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(MAPA.x)
	cam.limit_bottom = int(MAPA.y)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	zoom_mult = 1.0 if modo_cam == "inteiro" else ZOOM_PERTO
	cam.zoom = Vector2.ONE * _zoom_base() * zoom_mult
	jogador.add_child(cam)
	cam.make_current()
	cam.reset_smoothing()

	seta = Polygon2D.new()
	seta.polygon = PackedVector2Array([Vector2(-22, -30), Vector2(22, -30), Vector2(0, 0)])
	seta.color = Color(1, 0.8, 0.1)
	seta.z_index = 100
	jogo.add_child(seta)

	_criar_hud()
	estado = "jogo"
	var info: Dictionary = dados[pasta]
	mostrar_aviso("Bom dia, %s! Hoje você é: %s.\n%s" % [info["nome"], info["funcao"], info["resumo"]], 5.0)
	_atualizar_hud()


## Monta a lista de passos do dia.
## Quem tem "rotina" (office boy): rotina fixa + 2 a 4 missões de rua sorteadas, intercaladas.
## Os outros: cada item de "missoes" é uma missão de um passo.
func _montar_dia(info: Dictionary) -> void:
	missoes = []
	grupos = []
	var lista: Array = []
	if info.has("rotina"):
		var rotina: Array = info["rotina"]
		var rua: Array = info["rua"].duplicate()
		rua.shuffle()
		var faixa: Array = info.get("rua_por_dia", [2, 4])
		var n := randi_range(int(faixa[0]), int(faixa[1]))
		var sorteadas := rua.slice(0, n)
		# a última rotina (lixo) fica no fim; as de rua entram entre as outras
		for i in rotina.size():
			if i == rotina.size() - 1:
				lista.append_array(sorteadas)
			lista.append(rotina[i])
			if i >= 1 and i < rotina.size() - 1 and not sorteadas.is_empty() and i % 2 == 1:
				lista.append(sorteadas.pop_front())
	else:
		for m in info["missoes"]:
			lista.append({"titulo": m["txt"], "passos": [m]})
	for g in lista.size():
		grupos.append(lista[g]["titulo"])
		for passo in lista[g]["passos"]:
			var d: Dictionary = passo.duplicate()
			d["grupo"] = g
			missoes.append(d)


func _grupo_atual() -> int:
	if missao_idx >= missoes.size():
		return grupos.size()
	return int(missoes[missao_idx]["grupo"])


func _pose_no_lugar(pasta: String, lugar: String) -> String:
	if pasta == "15_ZEZE" and not lugar in ["cafe", "bebedouro", "geladeira", "banheiro"]:
		return "28|29" if randf() < 0.6 else "39"   # varrendo ou apoiada na vassoura ouvindo
	if pasta == "16_SOL" and lugar == "recepcao_cadeira":
		return ["16", "16", "41", "42", "43"][randi() % 5]   # digitando, telefone, chorando ou rindo do nada
	if pasta == "14_MANECO" and lugar in ["doca", "portao", "porta_rua", "guarita"]:
		return "19"   # encostado fumando
	if lugar.begins_with("mesa_") and lugar != "mesa_redonda":
		return str(ASSENTOS[lugar][0][1])
	match lugar:
		"cafe", "bebedouro":
			return "8"
		"geladeira":
			return "7"
		"arcade":
			return "1"
		"dormitorio":
			return "11"
	return "1"


func _criar_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)

	var painel := PanelContainer.new()
	var est := StyleBoxFlat.new()
	est.bg_color = Color(0.08, 0.06, 0.18, 0.82)
	est.set_corner_radius_all(12)
	est.content_margin_left = 16
	est.content_margin_right = 16
	est.content_margin_top = 10
	est.content_margin_bottom = 10
	painel.add_theme_stylebox_override("panel", est)
	painel.position = Vector2(16, 16)
	hud.add_child(painel)
	hud_painel = painel
	var v := VBoxContainer.new()
	painel.add_child(v)
	hud_topo = Label.new()
	hud_topo.add_theme_font_size_override("font_size", 22)
	hud_topo.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	v.add_child(hud_topo)
	hud_missoes = RichTextLabel.new()
	hud_missoes.bbcode_enabled = true
	hud_missoes.fit_content = true
	hud_missoes.scroll_active = false
	hud_missoes.custom_minimum_size = Vector2(470, 0)
	hud_missoes.add_theme_font_size_override("normal_font_size", 18)
	v.add_child(hud_missoes)

	hud_dica = Label.new()
	hud_dica.add_theme_font_size_override("font_size", 18)
	hud_dica.add_theme_color_override("font_outline_color", Color.BLACK)
	hud_dica.add_theme_constant_override("outline_size", 6)
	hud_dica.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hud_dica.position = Vector2(-400, -50)
	hud_dica.size = Vector2(800, 30)
	hud_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(hud_dica)

	barra = ProgressBar.new()
	barra.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	barra.position = Vector2(-160, -100)
	barra.size = Vector2(320, 26)
	barra.show_percentage = false
	barra.visible = false
	hud.add_child(barra)

	aviso = PanelContainer.new()
	var est2 := est.duplicate()
	est2.bg_color = Color(1, 1, 1, 0.95)
	est2.border_color = Color(0.2, 0.12, 0.4)
	est2.set_border_width_all(4)
	aviso.add_theme_stylebox_override("panel", est2)
	aviso_label = Label.new()
	aviso_label.custom_minimum_size = Vector2(620, 0)
	aviso_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso_label.add_theme_font_size_override("font_size", 20)
	aviso_label.add_theme_color_override("font_color", Color(0.1, 0.08, 0.2))
	aviso.add_child(aviso_label)
	aviso.visible = false
	hud.add_child(aviso)


func mostrar_aviso(texto: String, segundos: float = 3.0) -> void:
	aviso_label.text = texto
	aviso.visible = true
	aviso.reset_size()
	aviso.position = Vector2((get_viewport_rect().size.x - aviso.size.x) * 0.5, 24)
	aviso_t = segundos


func _hora_texto() -> String:
	var minutos := int(9 * 60 + hora_t / DURACAO_DIA * 9 * 60)
	return "%02d:%02d" % [minutos / 60, minutos % 60]


func _atualizar_hud() -> void:
	var info: Dictionary = dados[pasta_jogador]
	hud_topo.text = "%s   %s · %s" % [_hora_texto(), info["nome"], info["funcao"]]
	var t := ""
	var atual := _grupo_atual()
	for g in grupos.size():
		var rua := _grupo_na_rua(g)
		var icone := "🗽 " if rua else ""
		if g < atual:
			t += "[color=#7ddc8a]✓ %s%s[/color]\n" % [icone, grupos[g]]
		elif g == atual:
			t += "[b][color=#ffffff]▶ %s%s[/color][/b]\n" % [icone, grupos[g]]
			if missao_idx < missoes.size() and str(missoes[missao_idx]["txt"]) != str(grupos[g]):
				t += "[color=#ffd54a]      → %s[/color]\n" % missoes[missao_idx]["txt"]
		else:
			t += "[color=#9a94b8]○ %s%s[/color]\n" % [icone, grupos[g]]
	hud_missoes.text = t.strip_edges()


func _grupo_na_rua(g: int) -> bool:
	for m in missoes:
		if int(m["grupo"]) == g and m.has("rua"):
			return true
	return false


func _alvo_missao() -> Vector2:
	if missao_idx >= missoes.size():
		return Vector2.INF
	var ponto: String = missoes[missao_idx]["ponto"]
	if ponto.begins_with("npc:"):
		var quem := ponto.substr(4)
		if npcs.has(quem):
			return npcs[quem].position
		return Vector2.INF
	return PONTOS.get(ponto, Vector2.INF)


func _nome_alvo() -> String:
	var ponto: String = missoes[missao_idx]["ponto"]
	if ponto.begins_with("npc:"):
		return dados.get(ponto.substr(4), {}).get("nome", "")
	if ponto.begins_with("mesa_"):
		return "Mesa " + ponto.substr(5)
	return NOME_LUGAR.get(ponto, ponto)


# ---------------------------------------------------------------- LOOP

func _process(delta: float) -> void:
	if estado != "jogo":
		return
	hora_t += delta
	if aviso_t > 0.0:
		aviso_t -= delta
		if aviso_t <= 0.0:
			aviso.visible = false

	_mover_jogador(delta)
	_camera(delta)
	_npcs(delta)
	_acao(delta)

	var alvo := _alvo_missao()
	seta_t += delta
	if alvo != Vector2.INF:
		seta.visible = true
		var alt := 190.0
		seta.position = alvo + Vector2(0, -alt - 20 - absf(sin(seta_t * 4.0)) * 18.0)
		var perto := jogador.position.distance_to(alvo) < DIST_ACAO
		hud_dica.text = ("Aperte E para: " + str(missoes[missao_idx]["txt"])) if perto else ("Vá até: " + _nome_alvo())
	else:
		seta.visible = false
	_atualizar_hud()

	if missao_idx >= missoes.size() or hora_t >= DURACAO_DIA:
		_fim_do_dia()


func _mover_jogador(delta: float) -> void:
	if acao_t >= 0.0:
		jogador.animar(delta, false, 0.0)
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or _botao(JOY_BUTTON_DPAD_LEFT):
		dir.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D) or _botao(JOY_BUTTON_DPAD_RIGHT):
		dir.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W) or _botao(JOY_BUTTON_DPAD_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S) or _botao(JOY_BUTTON_DPAD_DOWN):
		dir.y += 1
	if dir != Vector2.ZERO:
		dir = dir.normalized()
	else:
		# analógico esquerdo: quanto mais empurra, mais rápido anda
		dir = Vector2(_eixo(JOY_AXIS_LEFT_X), _eixo(JOY_AXIS_LEFT_Y)).limit_length(1.0)
	var correr := Input.is_key_pressed(KEY_SHIFT) or _botao(JOY_BUTTON_B) or _botao(JOY_BUTTON_LEFT_STICK) \
		or _eixo(JOY_AXIS_TRIGGER_LEFT) > 0.4 or _eixo(JOY_AXIS_TRIGGER_RIGHT) > 0.4
	var vel := VELOCIDADE * (1.6 if correr else 1.0)
	if dir != Vector2.ZERO:
		jogador.position += dir * vel * delta
		jogador.position.x = clampf(jogador.position.x, LIMITE.position.x, LIMITE.end.x)
		jogador.position.y = clampf(jogador.position.y, LIMITE.position.y, LIMITE.end.y)
	jogador.animar(delta, dir != Vector2.ZERO, dir.x)


func _unhandled_input(event: InputEvent) -> void:
	# roda do mouse / trackpad: zoom
	if event is InputEventMouseButton and event.pressed and estado == "jogo":
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_passo(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_passo(-1)
		return
	if event is InputEventMagnifyGesture and estado == "jogo":
		_definir_zoom(zoom_mult * event.factor)
		return
	# controle (Xbox, PlayStation e outros que o Godot reconhece pelo SDL)
	if event is InputEventJoypadButton and event.pressed:
		_botao_controle(event.button_index)
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k: Key = event.keycode
	if k == KEY_ESCAPE and estado != "menu":
		_voltar_menu()
		return
	if estado != "jogo":
		return
	if (k == KEY_E or k == KEY_SPACE) and acao_t < 0.0:
		_interagir()
	elif k == KEY_Z or k == KEY_C:
		_trocar_camera()
	elif k == KEY_EQUAL or k == KEY_PLUS or k == KEY_KP_ADD:
		_zoom_passo(1)
	elif k == KEY_MINUS or k == KEY_KP_SUBTRACT:
		_zoom_passo(-1)
	elif k == KEY_TAB:
		hud_painel.visible = not hud_painel.visible
	elif k == KEY_H:
		mostrar_aviso(AJUDA_CONTROLES, 9.0)


## Botões do controle. O Godot usa o padrão SDL, igual para Xbox e PlayStation:
## A = ✕, B = ○, X = □, Y = △, LB/RB = L1/R1, View/Share = BACK, Start/Options = START, botão do meio = GUIDE.
func _botao_controle(b: int) -> void:
	if estado == "menu":
		return   # no menu o direcional e A/✕ já navegam pelos botões (ui_* padrão do Godot)
	if estado == "fim":
		if b == JOY_BUTTON_START or b == JOY_BUTTON_GUIDE:
			_voltar_menu()
		return
	match b:
		JOY_BUTTON_A:
			if acao_t < 0.0:
				_interagir()
		JOY_BUTTON_X, JOY_BUTTON_RIGHT_STICK:
			_trocar_camera()
		JOY_BUTTON_Y:
			hud_painel.visible = not hud_painel.visible
		JOY_BUTTON_LEFT_SHOULDER:
			_zoom_passo(-1)
		JOY_BUTTON_RIGHT_SHOULDER:
			_zoom_passo(1)
		JOY_BUTTON_BACK, JOY_BUTTON_TOUCHPAD, JOY_BUTTON_MISC1:
			mostrar_aviso(AJUDA_CONTROLES, 9.0)
		JOY_BUTTON_START, JOY_BUTTON_GUIDE:
			_voltar_menu()


## Botão apertado em qualquer controle conectado.
func _botao(b: int) -> bool:
	for dev in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(dev, b):
			return true
	return false


## Eixo analógico (o maior entre os controles conectados), já sem a zona morta.
func _eixo(e: int) -> float:
	var melhor := 0.0
	for dev in Input.get_connected_joypads():
		var v := Input.get_joy_axis(dev, e)
		if absf(v) > absf(melhor):
			melhor = v
	if absf(melhor) < ZONA_MORTA:
		return 0.0
	return signf(melhor) * (absf(melhor) - ZONA_MORTA) / (1.0 - ZONA_MORTA)


# ---------------------------------------------------------------- CÂMERA

## Zoom em que o escritório inteiro cabe na tela (sem sobrar borda).
func _zoom_base() -> float:
	var tela := get_viewport_rect().size
	return maxf(tela.x / MAPA.x, tela.y / MAPA.y)


func _trocar_camera() -> void:
	if zoom_mult < (1.0 + ZOOM_PERTO) * 0.5:
		modo_cam = "perto"
		_definir_zoom(ZOOM_PERTO)
		mostrar_aviso("📷 Câmera de perto: ela acompanha você pelo escritório.", 2.0)
	else:
		modo_cam = "inteiro"
		_definir_zoom(1.0)
		mostrar_aviso("📷 Escritório inteiro.", 2.0)


func _zoom_passo(sentido: int) -> void:
	_definir_zoom(zoom_mult * (ZOOM_PASSO if sentido > 0 else 1.0 / ZOOM_PASSO))


func _definir_zoom(m: float) -> void:
	zoom_mult = clampf(m, 1.0, ZOOM_MAX)
	modo_cam = "inteiro" if zoom_mult <= 1.01 else "perto"


## Aproxima/afasta suavemente; analógico direito (para cima/baixo) dá zoom contínuo.
func _camera(delta: float) -> void:
	if cam == null:
		return
	var y := _eixo(JOY_AXIS_RIGHT_Y)
	if y != 0.0:
		_definir_zoom(zoom_mult * exp(-y * 1.5 * delta))
	var alvo := Vector2.ONE * _zoom_base() * zoom_mult
	cam.zoom = cam.zoom.lerp(alvo, 1.0 - exp(-8.0 * delta))


func _interagir() -> void:
	var alvo := _alvo_missao()
	if alvo != Vector2.INF and jogador.position.distance_to(alvo) < DIST_ACAO:
		var m: Dictionary = missoes[missao_idx]
		acao_total = float(m.get("seg", 2.0))
		acao_t = 0.0
		jogador.pose_parado = str(m.get("pose", "5"))
		if ASSENTOS.has(m["ponto"]) and jogador.pose_parado in POSES_SENTADO:
			var a: Array = ASSENTOS[m["ponto"]][0]
			jogador.position = a[0]
			jogador.pose_parado = str(a[1]) if str(m["ponto"]).begins_with("mesa_") else jogador.pose_parado
			jogador.olhando_esq = bool(a[2])
		if pasta_jogador == "16_SOL" and m["ponto"] == "recepcao" and jogador.pose_parado in ["16", "41", "42", "43", "44"]:
			jogador.position = PONTOS["recepcao_cadeira"]   # senta atrás do balcão
		barra.visible = true
		if m.has("rua"):
			jogador.visible = false
			mostrar_aviso("🗽 " + str(m["rua"]), acao_total + 0.5)
		var ponto: String = m["ponto"]
		if ponto.begins_with("npc:") and npcs.has(ponto.substr(4)):
			var outro: Node2D = npcs[ponto.substr(4)]
			outro.olhando_esq = jogador.position.x < outro.position.x
			npc_estado[ponto.substr(4)]["espera"] += acao_total + 2.0
		return
	# sem missão aqui: puxa conversa com quem estiver perto
	for p in npcs:
		var n: Node2D = npcs[p]
		if jogador.position.distance_to(n.position) < DIST_ACAO:
			n.falar(n.frase("ocioso"))
			jogador.olhando_esq = n.position.x < jogador.position.x
			return


func _acao(delta: float) -> void:
	if acao_t < 0.0:
		return
	acao_t += delta
	barra.value = acao_t / acao_total * 100.0
	if acao_t < acao_total:
		return
	acao_t = -1.0
	barra.visible = false
	var m: Dictionary = missoes[missao_idx]
	if m.has("fala"):
		jogador.falar(str(m["fala"]))
		var ponto: String = m["ponto"]
		if ponto.begins_with("npc:") and npcs.has(ponto.substr(4)):
			var outro: Node2D = npcs[ponto.substr(4)]
			var ref: WeakRef = weakref(outro)
			get_tree().create_timer(1.6).timeout.connect(func():
				var o = ref.get_ref()
				if o:
					o.falar(o.frase("chamado")))
	jogador.pose_carrega = str(m["leva"]) if m.has("leva") else ""
	jogador.pose_parado = jogador.pose_carrega if jogador.pose_carrega != "" else "1"
	if m.has("rua"):
		# por enquanto a rua é só uma passagem de tempo; a cidade jogável chega no protótipo 2
		jogador.visible = true
		hora_t += DURACAO_DIA * float(m.get("minutos", 40)) / 540.0
		mostrar_aviso("De volta ao escritório! (+%d min na rua)" % int(m.get("minutos", 40)), 2.5)
	elif str(m["txt"]).begins_with("NYC"):
		mostrar_aviso("🗽 " + str(m["txt"]).substr(5) + "\nAs aventuras em Nova York chegam no protótipo 2!", 4.0)
	var grupo_antes := int(m["grupo"])
	missao_idx += 1
	if _grupo_atual() != grupo_antes and _grupo_atual() < grupos.size():
		jogador.pose_carrega = ""
		jogador.pose_parado = "1"


func _npcs(delta: float) -> void:
	for p in npcs:
		var n: Node2D = npcs[p]
		var e: Dictionary = npc_estado[p]
		var alvo: Vector2 = e["alvo"]
		var falta := alvo - n.position
		if falta.length() > 6.0:
			var passo := falta.normalized() * VEL_NPC * delta
			if passo.length() > falta.length():
				passo = falta
			n.position += passo
			n.animar(delta, true, passo.x)
			continue
		if e.has("assento"):
			n.olhando_esq = bool(e["assento"][2])
		n.animar(delta, false, 0.0)
		e["espera"] -= delta
		if randf() < delta / 30.0 and not n.balao.visible:
			n.falar(n.frase("ocioso"))
		if e["espera"] > 0.0:
			continue
		# decide o próximo lugar
		var posto: String = dados[p]["posto"]
		var lugar: String
		if e["em_casa"]:
			lugar = PASSEIOS[randi() % PASSEIOS.size()]
			e["em_casa"] = false
			e["espera"] = randf_range(5, 10)
			var tipo := {"cafe": "sede", "bebedouro": "sede", "geladeira": "fome", "banheiro": "banheiro1"}
			n.falar(n.frase(tipo.get(lugar, "ocioso")))
		else:
			lugar = posto
			e["em_casa"] = true
			e["espera"] = randf_range(20, 45)
			n.falar(n.frase("aliviado" if e["lugar"] == "banheiro" else "satisfeito"))
		e["lugar"] = lugar
		e.erase("assento")
		if ASSENTOS.has(lugar):
			var a: Array = _assento_livre(lugar, p)
			e["alvo"] = a[0]
			e["assento"] = a
			n.pose_parado = str(a[1])
		else:
			e["alvo"] = PONTOS[lugar] + Vector2(randf_range(-30, 30), randf_range(-8, 8))
			# ao chegar, assume a pose do lugar (café na copa, varrendo...)
			n.pose_parado = "1" if lugar == "banheiro" else _pose_no_lugar(p, lugar)


## Um assento do lugar que ninguém esteja usando (se todos ocupados, o primeiro).
func _assento_livre(lugar: String, quem: String) -> Array:
	var lista: Array = ASSENTOS[lugar]
	var ordem := range(lista.size())
	ordem.shuffle()
	for i in ordem:
		var ocupado := false
		for q in npc_estado:
			if q != quem and npc_estado[q].has("assento") and npc_estado[q]["assento"] == lista[i]:
				ocupado = true
		if not ocupado:
			return lista[i]
	return lista[0]


# ---------------------------------------------------------------- FIM

func _fim_do_dia() -> void:
	estado = "fim"
	seta.visible = false
	barra.visible = false
	fim_layer = CanvasLayer.new()
	fim_layer.layer = 10
	add_child(fim_layer)
	var escuro := ColorRect.new()
	escuro.color = Color(0, 0, 0, 0.55)
	escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fim_layer.add_child(escuro)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fim_layer.add_child(centro)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	centro.add_child(v)
	var t := Label.new()
	var feitas := _grupo_atual()
	var total := grupos.size()
	t.text = "Fim do expediente! (%s)\n%d de %d missões cumpridas." % [_hora_texto(), feitas, total]
	if feitas == total:
		t.text += "\nDia perfeito! 🎉"
		jogador.pose_parado = "12"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 34)
	v.add_child(t)
	var b := Button.new()
	b.text = "Jogar com outra pessoa do elenco"
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(_voltar_menu)
	v.add_child(b)
	b.call_deferred("grab_focus")
	var b2 := Button.new()
	b2.text = "Repetir o dia"
	b2.add_theme_font_size_override("font_size", 24)
	b2.pressed.connect(comecar_dia.bind(pasta_jogador))
	v.add_child(b2)


func _voltar_menu() -> void:
	if fim_layer:
		fim_layer.queue_free()
		fim_layer = null
	if jogo:
		jogo.queue_free()
		jogo = null
	if hud:
		hud.queue_free()
		hud = null
	cam = null
	npcs.clear()
	npc_estado.clear()
	if menu_layer == null:
		mostrar_menu()
