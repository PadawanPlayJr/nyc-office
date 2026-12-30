extends SceneTree
## Tira fotos da tela para conferir o visual. Rodar com janela (não headless).
var main: Node
func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_rodar.call_deferred()
func _f(n: int) -> void:
	for i in n:
		await process_frame
func _rodar() -> void:
	await _f(20)
	root.get_texture().get_image().save_png("/tmp/foto_menu.png")
	main.comecar_dia("12_PIU")
	main.jogador.position = Vector2(1000, 1000)
	await _f(90)
	main.npcs["01_NANDO"].falar("🔥 essa promo tá voando!", 10)
	await _f(30)
	root.get_texture().get_image().save_png("/tmp/foto_jogo.png")
	main.jogador.position = Vector2(400, 1100)
	main.jogador.position = Vector2(1344, 900)
	await _f(60)
	root.get_texture().get_image().save_png("/tmp/foto_geral.png")
	quit()
