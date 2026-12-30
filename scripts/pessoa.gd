extends Node2D
## Um personagem do escritório (jogador ou colega).
## A posição do nó é a dos PÉS; o sprite é desenhado para cima a partir dela.

const ESCALA := 0.52
const TEMPO_PASSO := 0.17
const TEMPO_QUADRO := 0.35   # troca de quadro das poses animadas (varrer, passar pano)

var pasta := ""
var info: Dictionary = {}
var poses: Dictionary = {}
var pose_atual := ""
var pose_parado := "1"
var pose_carrega := ""   # pose usada andando quando leva algo (caixa, café)

var sprite: Sprite2D
var nome_label: Label
var balao: PanelContainer
var balao_label: Label
var balao_t := 0.0
var passo_t := 0.0
var passo_lado := false
var olhando_esq := false


func configurar(p_pasta: String, p_info: Dictionary, p_poses: Dictionary) -> void:
	pasta = p_pasta
	info = p_info
	poses = p_poses
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2(ESCALA, ESCALA)
	add_child(sprite)

	nome_label = Label.new()
	nome_label.text = info.get("nome", pasta)
	nome_label.add_theme_font_size_override("font_size", 18)
	nome_label.add_theme_color_override("font_color", Color.WHITE)
	nome_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	nome_label.add_theme_constant_override("outline_size", 6)
	nome_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome_label.size = Vector2(160, 24)
	nome_label.position = Vector2(-80, 4)
	add_child(nome_label)

	balao = PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(1, 1, 1, 0.96)
	estilo.border_color = Color(0.1, 0.1, 0.1)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(14)
	estilo.content_margin_left = 12
	estilo.content_margin_right = 12
	estilo.content_margin_top = 6
	estilo.content_margin_bottom = 6
	balao.add_theme_stylebox_override("panel", estilo)
	balao_label = Label.new()
	balao_label.add_theme_color_override("font_color", Color(0.1, 0.1, 0.1))
	balao_label.add_theme_font_size_override("font_size", 17)
	balao_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	balao_label.custom_minimum_size = Vector2(230, 0)
	balao.add_child(balao_label)
	balao.visible = false
	balao.z_index = 50
	add_child(balao)

	mudar_pose("1")


func tem_pose(k: String) -> bool:
	return poses.has(k)


## Troca a pose; se o personagem não tiver essa pose, usa uma parecida.
func mudar_pose(k: String) -> void:
	var escolha := k
	if not tem_pose(escolha):
		var reserva := {"16": "4", "4": "16", "17": "16", "18": "16", "4b": "16", "7": "8", "10": "16", "10b": "10", "13": "12", "9": "2", "15": "1", "14": "1"}
		escolha = reserva.get(k, "5")
		if not tem_pose(escolha):
			escolha = "5" if tem_pose("5") else "1"
	if escolha == pose_atual:
		return
	pose_atual = escolha
	var tex: Texture2D = load("res://assets/personagens/%s/pose%s.png" % [pasta, escolha])
	sprite.texture = tex
	var p: Dictionary = poses[escolha]
	var w: float = p["w"]
	var pe: float = p["pe"]
	sprite.position = Vector2(-w * 0.5 * ESCALA, -pe * ESCALA)
	sprite.flip_h = olhando_esq


func altura() -> float:
	var p: Dictionary = poses.get(pose_atual, {"pe": 359, "topo": 24})
	return (float(p["pe"]) - float(p["topo"])) * ESCALA


## Chamado todo quadro: anima a caminhada (alterna pose 2 e 3) ou mostra a pose parada.
func animar(delta: float, andando: bool, dx: float) -> void:
	if dx < -0.1:
		olhando_esq = true
	elif dx > 0.1:
		olhando_esq = false
	sprite.flip_h = olhando_esq
	if andando:
		if pose_carrega != "":
			# carregando algo: mantém a pose e balança de leve
			mudar_pose(pose_carrega)
			passo_t += delta
			sprite.position.y = -float(poses[pose_atual]["pe"]) * ESCALA - absf(sin(passo_t * 12.0)) * 5.0
		else:
			passo_t += delta
			if passo_t >= TEMPO_PASSO:
				passo_t = 0.0
				passo_lado = not passo_lado
			mudar_pose("2" if passo_lado else "3")
	elif "|" in pose_parado:
		# pose com dois quadros (ex.: "28|29" varrendo): alterna devagar
		passo_t += delta
		if passo_t >= TEMPO_QUADRO:
			passo_t = 0.0
			passo_lado = not passo_lado
		var quadros := pose_parado.split("|")
		mudar_pose(quadros[1] if passo_lado else quadros[0])
	else:
		mudar_pose(pose_parado)
	sprite.flip_h = olhando_esq

	if balao.visible:
		balao_t -= delta
		balao.position = Vector2(-balao.size.x * 0.5, -altura() - balao.size.y - 12)
		if balao_t <= 0.0:
			balao.visible = false


func falar(texto: String, segundos: float = 3.5) -> void:
	if texto == "":
		return
	balao_label.text = texto
	balao.visible = true
	balao.reset_size()
	balao_t = segundos


func frase(tipo: String) -> String:
	var fr: Dictionary = info.get("frases", {})
	var lista: Array = fr.get(tipo, [])
	if lista.is_empty():
		lista = fr.get("ocioso", [])
	if lista.is_empty():
		return ""
	return str(lista[randi() % lista.size()])
