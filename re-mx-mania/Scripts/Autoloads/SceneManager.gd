extends Node

# Scene Manager states

enum destinationEnum {
	TO_SONGSELECT,
	TO_STORY_SEGMENT,
	TO_MAIN_MENU
}

var returnDest : destinationEnum = destinationEnum.TO_SONGSELECT

##################################################
# This autoload script will be used to swap
# between scenes in the game with various
# transistions and will handle passing 
# info inbetween scenes and the GlobalStates
# auto load!
##################################################

## Switches to Chart Player screen with the given chart, background info, and more.
func loadChartPlayer() -> void:
	get_tree().change_scene_to_file("res://Scenes/ChartPlayer.tscn")

func transitionToChartPlayer(chartData : Chart) -> void:
	GlobalStates.currentChartData = chartData
	get_tree().change_scene_to_file("res://Scenes/ChartTransitionScreen.tscn")

## Switches from the chart player to the results screen takes in the current chart's results
func loadResultsScreen(chartResults : Results) -> void:
	GlobalStates.currentResults = chartResults
	get_tree().change_scene_to_file("res://Scenes/Results.tscn")

func loadSongSelect():
	GlobalStates.currentChartData = null
	get_tree().change_scene_to_file("res://Scenes/SongSelect.tscn")

func loadSettingsMenu():
	get_tree().change_scene_to_file("res://Scenes/SettingsMenu.tscn")

func loadMainMenu():
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")

func loadStory():
	get_tree().change_scene_to_file("res://Scenes/demo_story.tscn")

## takes in the song position that the chart was paused at in milleseconds.
func pauseChart(_pausedAt : float):
	loadSongSelect()

func quit():
	get_tree().quit()
