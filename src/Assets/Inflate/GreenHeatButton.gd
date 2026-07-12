class_name GreenHeatButton extends Button

func _enter_tree() -> void:
	InflateGame.instance.GREENHEAT_BUTTONS.append(self) 

func _exit_tree() -> void:
	InflateGame.instance.GREENHEAT_BUTTONS.erase(self) 

func green_pressed(cursor: Cursor) -> void:
	print('Pump Button Press')
	pass
