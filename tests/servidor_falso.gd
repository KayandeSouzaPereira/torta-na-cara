extends Node
## Servidor HTTP em 127.0.0.1 com respostas roteirizadas.

var respostas: Array = []  # [código, corpo]
var pedidos: Array[String] = []
var porta: int = 0

var _tcp := TCPServer.new()
var _conexoes: Array = []  # [StreamPeerTCP, PackedByteArray, respondida]


func _ready() -> void:
	for tentativa in range(18200, 18300):
		if _tcp.listen(tentativa, "127.0.0.1") == OK:
			porta = tentativa
			return


func url() -> String:
	return "http://127.0.0.1:%d/v1" % porta


func _exit_tree() -> void:
	_tcp.stop()


func _process(_delta: float) -> void:
	if _tcp.is_connection_available():
		_conexoes.append([_tcp.take_connection(), PackedByteArray(), false])
	for c: Array in _conexoes:
		var par: StreamPeerTCP = c[0]
		par.poll()
		if c[2] or par.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			continue
		var n := par.get_available_bytes()
		if n > 0:
			c[1] = c[1] + par.get_data(n)[1]
		var texto: String = c[1].get_string_from_utf8()
		if not _completo(texto, c[1]):
			continue
		c[2] = true
		pedidos.append(texto)
		if respostas.is_empty():
			continue  # sem resposta: simula serviço travado
		var r: Array = respostas.pop_front()
		var corpo: PackedByteArray = (r[1] as String).to_utf8_buffer()
		var cabecalho := "HTTP/1.1 %d X\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % [r[0], corpo.size()]
		par.put_data(cabecalho.to_utf8_buffer() + corpo)
		par.disconnect_from_host()


func _completo(texto: String, bytes: PackedByteArray) -> bool:
	var fim := texto.find("\r\n\r\n")
	if fim < 0:
		return false
	var achado := RegEx.create_from_string("(?i)content-length: *(\\d+)").search(texto)
	var tamanho := int(achado.get_string(1)) if achado else 0
	return bytes.size() >= texto.left(fim + 4).to_utf8_buffer().size() + tamanho
