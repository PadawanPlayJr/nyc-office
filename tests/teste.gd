extends SceneTree
## Teste automático: joga o dia de cada personagem teletransportando até cada missão.
## Rodar: godot --headless --path . -s res://tests/teste.gd

var main: Node

func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_rodar.call_deferred()

func _esperar(n: int) -> void:
	for i in n:
		await process_frame

func _rodar() -> void:
	await _esperar(5)
	var falhas := 0
	for pasta in main.dados.keys() + ["16_SOL", "16_SOL", "15_ZEZE", "15_ZEZE"]:
		main.comecar_dia(pasta)
		await _esperar(3)
		var total: int = main.missoes.size()
		var guarda := 0
		while main.estado == "jogo" and guarda < 40:
			guarda += 1
			var alvo: Vector2 = main._alvo_missao()
			if alvo == Vector2.INF:
				break
			main.jogador.position = alvo + Vector2(10, 0)
			main._interagir()
			# espera a ação terminar
			var t := 0
			while main.acao_t >= 0.0 and t < 2000:
				t += 1
				await process_frame
			await _esperar(2)
		var ok: bool = main.missao_idx == total and main.estado == "fim"
		print("%s %s: %d/%d passos, %d missões %s %s" % [pasta, main.dados[pasta]["funcao"], main.missao_idx, total, main.grupos.size(), "OK" if ok else "FALHOU", main._hora_texto()])
		if pasta in ["12_PIU", "14_MANECO", "15_ZEZE", "16_SOL"]:
			print("   dia: ", main.grupos)
		if not ok:
			falhas += 1
		main._voltar_menu()
		await _esperar(3)
	# NPCs andando por um tempo
	main.comecar_dia("01_NANDO")
	for i in 600:
		await process_frame
	print("NPCs ok, hora ", main._hora_texto())
	main._voltar_menu()
	await _esperar(3)
	print("FALHAS: ", falhas)
	quit(1 if falhas > 0 else 0)
