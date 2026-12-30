extends SceneTree
## Teste da câmera (inteiro/perto/zoom) e dos botões do controle.
## Rodar: godot --headless --path . -s res://tests/teste_camera_controle.gd

var main: Node
var falhas := 0

func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_rodar.call_deferred()

func _esperar(n: int) -> void:
	for i in n:
		await process_frame

func _botao(b: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = b
	ev.pressed = true
	Input.parse_input_event(ev)
	await _esperar(2)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	Input.parse_input_event(ev2)
	await _esperar(2)

func _confere(nome: String, ok: bool) -> void:
	print("%s %s" % ["OK " if ok else "FALHOU", nome])
	if not ok:
		falhas += 1

func _rodar() -> void:
	await _esperar(5)
	main.comecar_dia("12_PIU")
	await _esperar(5)
	var base: float = main._zoom_base()
	_confere("começa com o escritório inteiro (zoom %.3f)" % main.cam.zoom.x, absf(main.cam.zoom.x - base) < 0.01)
	await _botao(JOY_BUTTON_X)
	await _esperar(90)
	_confere("X/□ aproxima para 50%% (zoom %.3f)" % main.cam.zoom.x, absf(main.cam.zoom.x - base * main.ZOOM_PERTO) < 0.02)
	var tela: Vector2 = main.get_viewport().get_visible_rect().size
	var area_inteiro: Vector2 = tela / base
	var area_perto: Vector2 = tela / main.cam.zoom
	_confere("de perto mostra metade da área (%.0f x %.0f de %.0f x %.0f)" % [area_perto.x, area_perto.y, area_inteiro.x, area_inteiro.y], absf(area_perto.x / area_inteiro.x - 0.5) < 0.03)
	await _botao(JOY_BUTTON_RIGHT_SHOULDER)
	_confere("R1/RB aproxima mais", main.zoom_mult > main.ZOOM_PERTO)
	for i in 10:
		await _botao(JOY_BUTTON_RIGHT_SHOULDER)
	_confere("zoom para no máximo", absf(main.zoom_mult - main.ZOOM_MAX) < 0.001)
	for i in 10:
		await _botao(JOY_BUTTON_LEFT_SHOULDER)
	_confere("L1/LB afasta até o escritório inteiro", absf(main.zoom_mult - 1.0) < 0.001 and main.modo_cam == "inteiro")
	await _botao(JOY_BUTTON_Y)
	_confere("Y/△ esconde as missões", not main.hud_painel.visible)
	await _botao(JOY_BUTTON_Y)
	_confere("Y/△ mostra as missões", main.hud_painel.visible)
	await _botao(JOY_BUTTON_BACK)
	_confere("View/Share mostra a ajuda", main.aviso.visible and "Controles" in main.aviso_label.text)
	# interagir com A/✕ perto do alvo
	var alvo: Vector2 = main._alvo_missao()
	main.jogador.position = alvo + Vector2(10, 0)
	var antes: int = main.missao_idx
	await _botao(JOY_BUTTON_A)
	_confere("A/✕ interage", main.acao_t >= 0.0)
	var t := 0
	while main.acao_t >= 0.0 and t < 2000:
		t += 1
		await process_frame
	_confere("missão avança com A/✕", main.missao_idx == antes + 1)
	# teclado
	var k := InputEventKey.new()
	k.keycode = KEY_Z
	k.pressed = true
	Input.parse_input_event(k)
	await _esperar(3)
	_confere("Z no teclado troca para perto", main.modo_cam == "perto")
	await _botao(JOY_BUTTON_START)
	await _esperar(3)
	_confere("Start/Options volta ao menu", main.estado == "menu")
	print("FALHAS: ", falhas)
	quit(1 if falhas > 0 else 0)
