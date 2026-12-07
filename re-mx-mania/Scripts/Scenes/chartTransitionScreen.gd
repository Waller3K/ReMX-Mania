extends Control

@export var SongTitleLabel : Label
@export var DifficultyLabel : Label
@export var albumCover : TextureRect

func _ready() -> void:
	SongTitleLabel.text = GlobalStates.currentChartData.songName
	DifficultyLabel.text = str(GlobalStates.currentChartData.difficultyName, " - Level: ", GlobalStates.currentChartData.difficulty)
	
	var tranistionTimer = Timer.new()
	tranistionTimer.wait_time = 5.0
	add_child(tranistionTimer)
	tranistionTimer.start()
	
	await tranistionTimer.timeout
	SceneManager.loadChartPlayer()
