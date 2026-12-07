extends Node3D

@export var padding 		: float 	= 0.1

# The max amount of time a judgement texture will be shown (In seconds)
@export var coolDownLength : float = 1.0

var mainTrackNode : MeshInstance3D
var FXButtonNode : MeshInstance3D
var scratchTrackNode : MeshInstance3D

var trackDividerNodes: Array[MeshInstance3D]
var trackButtonsNodes: Array[MeshInstance3D]

var keybindLabels : Array[Label3D]

var trackCount : int

func initTrackButtons() -> void:
	# Start with initializing the FX Button Mesh
	FXButtonNode.global_position.x = mainTrackNode.global_position.x
	FXButtonNode.global_position.z = trackButtonsNodes[0].position.z - trackButtonsNodes[0].mesh.size.z - padding
	
	var fxKeybindLabel : Label3D = Label3D.new()
	fxKeybindLabel.text = getKeybindString("BTN FX")
	fxKeybindLabel.global_position = Vector3(FXButtonNode.global_position.x - (FXButtonNode.mesh.size.x / 2), 0.55, FXButtonNode.global_position.z)
	fxKeybindLabel.rotation_degrees = Vector3(-90.0, 180.0, 0.0)
	keybindLabels.push_back(fxKeybindLabel)
	add_child(fxKeybindLabel)
	
	var FXMesh := FXButtonNode.mesh as Mesh
	var MainTrackMesh := mainTrackNode.mesh as Mesh
	
	FXMesh.size.x = MainTrackMesh.size.x
	
	# Set global track X pos
	GlobalStates.mainTrackXPos[GlobalEnums.trackIDs.TRACKFX] = FXButtonNode.global_position.x
	
	# Main track Buttons
	var leftEdge = mainTrackNode.global_position.x + MainTrackMesh.size.x / 2
	
	
	
	for i in trackButtonsNodes.size():
		var button = trackButtonsNodes[i]
		button.mesh.size.x = (MainTrackMesh.size.x / trackCount) - padding
		button.global_position.x = leftEdge - (button.mesh.size.x/2) - ((button.mesh.size.x + padding) * i) 
		GlobalStates.mainTrackXPos[i + GlobalEnums.trackIDs.TRACK1] = button.global_position.x
		
		var mainKeyLabel : Label3D = Label3D.new()
		mainKeyLabel.text = getKeybindString("", i)
		mainKeyLabel.global_position = Vector3(button.global_position.x - (button.mesh.size.x / 2), 0.55, button.global_position.z)
		mainKeyLabel.rotation_degrees = Vector3(-90.0, 180.0, 0.0)
		keybindLabels.push_back(mainKeyLabel)
		add_child(mainKeyLabel)
		
	
	# Track Dividers
	var halfButtonSize = trackButtonsNodes[0].mesh.size.x/2
	
	for i in trackDividerNodes.size():
		var divider = trackDividerNodes[i]
		divider.mesh.size.x = padding
		divider.global_position.x = GlobalStates.mainTrackXPos[i + GlobalEnums.trackIDs.TRACK1] - halfButtonSize
		
		#Init global width floats
		GlobalStates.mainNoteWidth = trackButtonsNodes[0].mesh.size.x
		GlobalStates.scratchNoteWidth = scratchTrackNode.mesh.size.x

func _onChartCreated(chart: Chart) -> void:
	# Get original nodes
	mainTrackNode 	= get_parent()
	FXButtonNode  	= get_node("FXButtonMesh")
	
	scratchTrackNode= get_node("../../ScratchTrack")
	GlobalStates.mainTrackXPos[GlobalEnums.trackIDs.SCRATCH_TRACK] = scratchTrackNode.global_position.x
	
	var mainButtonNode	:= get_node("MainButtonMesh_1") as MeshInstance3D
	var TrackDivider  	:= get_node("TrackDivider_1") as MeshInstance3D
	
	# Add them to their Arrays
	trackButtonsNodes.append(mainButtonNode)
	trackDividerNodes.append(TrackDivider)
	
	# Creates the rest of the buttons and tracks
	for i in chart.trackCount - 1: # -1 because we already did the first one.
		var newButton := trackButtonsNodes[0].duplicate() as MeshInstance3D
		newButton.name = "MainButtonMesh_" + str(i+2)
		newButton.mesh = newButton.mesh.duplicate()
		trackButtonsNodes.append(newButton)
		add_child(newButton)
	
	for i in chart.trackCount - 2:
		var newDivider := trackDividerNodes[0].duplicate() as MeshInstance3D
		newDivider.name = "TrackDivider_" + str(i+2)
		trackDividerNodes.append(newDivider)
		add_child(newDivider)
	
	trackCount = chart.trackCount
	
	initTrackButtons()

## Basic helper function that returns the string name of the keybind 
## associated with the given action.
func getKeybindString(actionName : String, buttonIndex : int = -1) -> String:
	if buttonIndex != -1:
		var mainAction : String
		
		match buttonIndex:
			0:
				mainAction = "BTN 1"
			1:
				mainAction = "BTN 2"
			2:
				mainAction = "BTN 3"
			3:
				mainAction = "BTN 4"
		
		var mainEvents := InputMap.action_get_events(mainAction)
		var altEvents := InputMap.action_get_events(str(mainAction, " ALT"))
		
		var mainKey : String
		if mainEvents.is_empty():
			mainKey = "N/A"
		else:
			mainKey = mainEvents[0].as_text().trim_suffix("- Physical")
		
		var altKey : String
		if altEvents.is_empty():
			altKey = "N/A"
		else:
			altKey = altEvents[0].as_text().trim_suffix("- Physical")
		
		return str(mainKey, " | ", altKey)
	
	var events := InputMap.action_get_events(actionName)
	if events.is_empty():
		return "N/A"
	
	return events[0].as_text().trim_suffix("- Physical")


func _onBTN_1(_inputTimestamp: float, isDown: bool) -> void:
	get_node("MainButtonMesh_1")._onBTN(isDown)


func _onBTN_2(_inputTimestamp: float, isDown: bool) -> void:
	get_node("MainButtonMesh_2")._onBTN(isDown)


func _onBTN_3(_inputTimestamp: float, isDown: bool) -> void:
	if trackCount > 2:
		get_node("MainButtonMesh_3")._onBTN(isDown)



func _onBTN_4(_inputTimestamp: float, isDown: bool) -> void:
	if trackCount > 3:
		get_node("MainButtonMesh_4")._onBTN(isDown)


func _onBTN_FX(_inputTimestamp: float, isDown: bool) -> void:
	get_node("FXButtonMesh")._onBTN(isDown)


func _onPresongeEnded() -> void:
	for label : Label3D in keybindLabels:
		label.visible = false
