class_name Atualizador
extends Node
## Procura versão nova nas Releases do GitHub e baixa a atualização (nyc_office.pck).
## A versão e o repositório ficam em res://data/versao.json.

signal procurou(tem_nova: bool, versao: String, erro: String)
signal progresso(fracao: float)
signal baixou(ok: bool, erro: String)

const PASTA := "user://atualizacao/"
const ARQUIVO_PCK := "nyc_office.pck"

var http: HTTPRequest
var versao_nova := ""
var url_pck := ""
var pagina := ""
var _baixando := false


static func _config() -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/versao.json"))
	return d if d is Dictionary else {}


static func versao_instalada() -> String:
	return str(_config().get("versao", "0.0.0"))


static func repositorio() -> String:
	return str(_config().get("repositorio", "")).strip_edges()


## "0.2.10" é mais nova que "0.2.9"?
static func mais_nova(a: String, b: String) -> bool:
	var pa := a.trim_prefix("v").split(".")
	var pb := b.trim_prefix("v").split(".")
	for i in maxi(pa.size(), pb.size()):
		var x := int(pa[i]) if i < pa.size() else 0
		var y := int(pb[i]) if i < pb.size() else 0
		if x != y:
			return x > y
	return false


func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 20.0
	add_child(http)
	http.request_completed.connect(_respondeu)


func _process(_delta: float) -> void:
	if _baixando and http.get_body_size() > 0:
		progresso.emit(float(http.get_downloaded_bytes()) / float(http.get_body_size()))


func procurar() -> void:
	var repo := repositorio()
	if repo == "":
		procurou.emit.call_deferred(false, "", "O repositório de atualizações ainda não foi configurado.")
		return
	_baixando = false
	http.download_file = ""
	var cab := ["User-Agent: NYC-Office-Jogo", "Accept: application/vnd.github+json"]
	var e := http.request("https://api.github.com/repos/%s/releases/latest" % repo, cab)
	if e != OK:
		procurou.emit.call_deferred(false, "", "Sem conexão (erro %d)." % e)


func baixar() -> void:
	if url_pck == "":
		# versão que precisa ser baixada inteira (ex.: mudou o Godot): abre a página
		OS.shell_open(pagina)
		baixou.emit.call_deferred(false, "Essa versão precisa ser baixada inteira. Abri a página no navegador.")
		return
	DirAccess.make_dir_recursive_absolute(PASTA)
	_baixando = true
	http.download_file = PASTA + "baixando.pck"
	var e := http.request(url_pck, ["User-Agent: NYC-Office-Jogo"])
	if e != OK:
		_baixando = false
		baixou.emit.call_deferred(false, "Não deu para começar o download (erro %d)." % e)


func _respondeu(result: int, codigo: int, _cab: PackedStringArray, corpo: PackedByteArray) -> void:
	if _baixando:
		_baixando = false
		if result != HTTPRequest.RESULT_SUCCESS or codigo != 200:
			baixou.emit(false, "O download falhou (código %d)." % codigo)
			return
		var dir := DirAccess.open(PASTA)
		if dir.file_exists("jogo.pck"):
			dir.remove("jogo.pck")
		dir.rename("baixando.pck", "jogo.pck")
		var f := FileAccess.open(PASTA + "versao.txt", FileAccess.WRITE)
		f.store_string(versao_nova)
		f.close()
		baixou.emit(true, "")
		return
	if result != HTTPRequest.RESULT_SUCCESS:
		procurou.emit(false, "", "Sem conexão com a internet.")
		return
	if codigo == 404:
		procurou.emit(false, "", "Ainda não há versões publicadas no repositório.")
		return
	if codigo != 200:
		procurou.emit(false, "", "O repositório respondeu com erro %d." % codigo)
		return
	var r = JSON.parse_string(corpo.get_string_from_utf8())
	if not (r is Dictionary):
		procurou.emit(false, "", "Resposta estranha do repositório.")
		return
	versao_nova = str(r.get("tag_name", "")).trim_prefix("v")
	pagina = str(r.get("html_url", ""))
	url_pck = ""
	for a in r.get("assets", []):
		if str(a.get("name", "")) == ARQUIVO_PCK:
			url_pck = str(a.get("browser_download_url", ""))
	var atual := versao_atual()
	procurou.emit(mais_nova(versao_nova, atual), versao_nova, "")


## Versão que está rodando agora (a instalada ou a atualização já carregada).
static func versao_atual() -> String:
	return versao_instalada()
