extends Node
## Primeira cena do jogo: se já foi baixada uma atualização (user://atualizacao/jogo.pck)
## mais nova que a versão instalada, carrega ela por cima e só então abre o jogo.
## Assim a atualização funciona igual no Mac e no Windows, sem trocar o executável.

const PASTA := "user://atualizacao/"

func _ready() -> void:
	var instalada := Atualizador.versao_instalada()
	var baixada := FileAccess.get_file_as_string(PASTA + "versao.txt").strip_edges()
	if baixada != "" and Atualizador.mais_nova(baixada, instalada) and FileAccess.file_exists(PASTA + "jogo.pck"):
		if ProjectSettings.load_resource_pack(PASTA + "jogo.pck", true):
			print("Atualização carregada: ", baixada)
		else:
			push_warning("Não deu para carregar a atualização %s; abrindo a versão instalada." % baixada)
	get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
