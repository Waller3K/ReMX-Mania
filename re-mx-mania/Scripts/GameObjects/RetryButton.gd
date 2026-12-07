extends Button

func _onPressed() -> void:
	SceneManager.transitionToChartPlayer(GlobalStates.currentChartData)
