extends Control

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")
	
func _on_how_to_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/how_to_play.tscn")

func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/credits.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
