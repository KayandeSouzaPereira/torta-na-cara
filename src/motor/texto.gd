class_name Texto
extends RefCounted
## Normalização para comparar palavras.

const _ACENTOS := {
	"á": "a", "à": "a", "â": "a", "ã": "a", "ä": "a", "é": "e", "è": "e", "ê": "e",
	"ë": "e", "í": "i", "ì": "i", "î": "i", "ï": "i", "ó": "o", "ò": "o", "ô": "o",
	"õ": "o", "ö": "o", "ú": "u", "ù": "u", "û": "u", "ü": "u", "ç": "c",
}


## Minúsculas, sem acento, só palavras separadas por um espaço.
static func normalizar(texto: String) -> String:
	var saida := ""
	var separar := false
	for letra in texto.to_lower():
		var c: String = _ACENTOS.get(letra, letra)
		var codigo := c.unicode_at(0)
		# Acentos soltos (forma decomposta) são ignorados.
		if codigo >= 0x300 and codigo <= 0x36F:
			continue
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			if separar and not saida.is_empty():
				saida += " "
			saida += c
			separar = false
		else:
			separar = true
	return saida
