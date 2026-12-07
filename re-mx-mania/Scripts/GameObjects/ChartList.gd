extends Control

const placeholderTexture : Texture = preload("res://Assets/Textures/SSS+.png")

var isOpen : bool = false

func init(charts : Array[Chart]):
	for chart in charts:
		addDifficulty(chart)
	visible = false

func toggle():
	visible = !visible
	isOpen = !isOpen

## Returns whether or not the ChartList is open and active
func getIsOpen() -> bool:
	return isOpen

func openChart(chartData: Chart) -> void:
	SceneManager.transitionToChartPlayer(chartData)

func addDifficulty(chartData : Chart):
	var difficultyContainer : HBoxContainer = HBoxContainer.new()
	var difficultyResult : TextureRect = TextureRect.new()
	var difficultyButton : Button = Button.new()
	
	difficultyButton.text = chartData.difficultyName
	difficultyButton.pressed.connect(openChart.bind(chartData))
	
	# TODO Change this based on if there is a score related to this chart
	difficultyResult.texture = placeholderTexture
	difficultyResult.expand_mode = TextureRect.EXPAND_FIT_WIDTH
	
	difficultyContainer.add_child(difficultyButton)
	difficultyContainer.add_spacer(false)
	difficultyContainer.add_child(difficultyResult)
	
	add_child(difficultyContainer)
