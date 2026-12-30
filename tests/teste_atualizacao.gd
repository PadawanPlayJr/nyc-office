extends SceneTree
## Teste da atualização: comparação de versões, download do .pck e carga na próxima abertura.
## Rodar: godot --headless --path . -s res://tests/teste_atualizacao.gd -- <url_do_pck> <etapa>
## etapa "baixar": baixa e grava em user://atualizacao/ · etapa "abrir": abre pelo boot e confere a versão

var falhas := 0

func _confere(nome: String, ok: bool) -> void:
	print("%s %s" % ["OK " if ok else "FALHOU", nome])
	if not ok:
		falhas += 1

func _initialize() -> void:
	_rodar.call_deferred()

func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	var etapa := args[1] if args.size() > 1 else "baixar"
	if etapa == "baixar":
		_confere("0.2.10 > 0.2.9", Atualizador.mais_nova("0.2.10", "0.2.9"))
		_confere("v1.0 > 0.9.9", Atualizador.mais_nova("v1.0", "0.9.9"))
		_confere("0.2.0 não é > 0.2.0", not Atualizador.mais_nova("0.2.0", "0.2.0"))
		var a := Atualizador.new()
		root.add_child(a)
		a.procurar()
		var r = await a.procurou
		_confere("sem repositório avisa (%s)" % r[2], r[0] == false and r[2] != "")
		a.url_pck = args[0]
		a.versao_nova = "0.9.0"
		a.baixar()
		var b = await a.baixou
		_confere("baixou o pck (%s)" % b[1], b[0] and FileAccess.file_exists("user://atualizacao/jogo.pck"))
	else:
		var boot = load("res://scenes/boot.tscn").instantiate()
		root.add_child(boot)
		for i in 10:
			await process_frame
		_confere("ao abrir, roda a versão nova (%s)" % Atualizador.versao_atual(), Atualizador.versao_atual() == "0.9.0")
		_confere("o jogo abriu no menu", current_scene != null and current_scene.name == "Main" or root.get_node_or_null("Main") != null)
	print("FALHAS: ", falhas)
	quit(1 if falhas > 0 else 0)
