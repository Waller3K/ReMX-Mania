extends VBoxContainer

@export var parentPanel : Panel

@export var gradeTextures : Array[Texture]

var activeSelectedChartPath : String
var activeResult

func _ready() -> void:
	parentPanel.visible = false

func _onChartListActivated(isActive: bool, activeChartPath: String) -> void:
	
	if !isActive:
		for child in get_children():
			child.queue_free()
		parentPanel.visible = false
		return
	
	
	var resultsDir = DirAccess.open(activeChartPath.get_base_dir())
	
	if !resultsDir.dir_exists(".results"):
		for child in get_children():
			child.queue_free()
		parentPanel.visible = false
		return
	
	resultsDir = DirAccess.open(activeChartPath.get_base_dir().path_join(".results"))
	
	var resultFiles := resultsDir.get_files()
	
	if resultFiles.is_empty():
		for child in get_children():
			child.queue_free()
		parentPanel.visible = false
		return
	
	for file in resultFiles:
		var absolutePath = activeChartPath.get_base_dir().path_join(".results").path_join(file)
		var resultData = Results.loadResult(absolutePath)
		
		var sectionLabel : Label =  Label.new()
		sectionLabel.text = file.capitalize().get_basename()
		sectionLabel.add_theme_font_size_override("font_size", 32)
		add_child(sectionLabel)
		
		for i in resultData.metadata.numOfScores:
			var scoreContainer : HBoxContainer =  HBoxContainer.new()
			
			var dateLabel : Label = Label.new()
			dateLabel.text = Time.get_datetime_string_from_datetime_dict(resultData.scores[i].timestamp, true)
			dateLabel.add_theme_font_size_override("font_size", 24)
			scoreContainer.add_child(dateLabel)
			
			scoreContainer.add_spacer(false)
			
			var scoreLabel : Label = Label.new()
			var result : Results = resultData.scores[i].result
			scoreLabel.text = str("Score: ", result.score)
			scoreLabel.add_theme_font_size_override("font_size", 24)
			scoreContainer.add_child(scoreLabel)
			
			scoreContainer.add_spacer(false)
			
			var grade : TextureRect = TextureRect.new()
			grade.texture = gradeTextures[result.grade]
			grade.expand_mode = TextureRect.EXPAND_FIT_WIDTH
			scoreContainer.add_child(grade)
			
			add_child(scoreContainer)
		
		
	
	parentPanel.visible = true
	
