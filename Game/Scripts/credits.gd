extends Control

func _ready() -> void:
	$VBoxContainer/CreditsText.meta_clicked.connect(_on_link_clicked)

func _on_link_clicked(meta) -> void:
	OS.shell_open(str(meta))
