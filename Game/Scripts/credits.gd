# Ce script hérite de Control, le type de base de tous les nœuds d'interface (UI).
# Il est attaché à la racine de la scène des crédits.
extends Control

# _ready() est appelée automatiquement une seule fois,
# quand la scène des crédits s'affiche.
# -> void signifie que la fonction ne renvoie rien.
func _ready() -> void:
	# On récupère le RichTextLabel « CreditsText » (rangé dans le VBoxContainer)
	# et on relie son signal « meta_clicked » à la fonction _on_link_clicked.
	# meta_clicked est envoyé quand on clique sur un lien [url=…] du texte.
	$VBoxContainer/CreditsText.meta_clicked.connect(_on_link_clicked)

# Fonction appelée quand on clique sur un lien des crédits.
# meta contient l'adresse écrite dans la balise [url=…] du lien cliqué.
func _on_link_clicked(meta) -> void:
	# str() convertit meta en texte (au cas où ce ne serait pas déjà du texte),
	# puis OS.shell_open() ouvre cette adresse dans le navigateur de l'ordinateur.
	OS.shell_open(str(meta))
