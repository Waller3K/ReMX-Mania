extends VBoxContainer

@export var parentPanel : Panel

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
	
	#var index = 0
	for file in resultFiles:
		
		var result := FileAccess.open(activeChartPath.get_base_dir().path_join(".results").path_join(file), FileAccess.READ)
		
		result.seek(6) #Seeking to number of scores which is a 32 bit int
		
		var numOfScores = result.get_32()
		
		var sectionLabel : Label = Label.new()
		
		sectionLabel.text = file.get_basename()
		
		add_child(sectionLabel)
		
		#var scoreTextArray : Array[Label] = []
		
		for i in numOfScores:
			result.seek(result.get_position() + 7) # Skip to score section
			var newScoreLabel : Label = Label.new()
			
			newScoreLabel.text = str(result.get_32())
			
			result.seek(result.get_position() + 1) # Skip the grade byte
			
			add_child(newScoreLabel)
		
		
		
		#index += 1
		
	# TODO read from the active chart's '.results' folder and create text labels based on them!
	
	parentPanel.visible = true
	
