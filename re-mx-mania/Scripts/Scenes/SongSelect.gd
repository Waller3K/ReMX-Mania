extends Control

@export var buttonScene : PackedScene
@export var chartListScene : PackedScene
@export var previewPlayer : AudioStreamPlayer

var activeChartList : Node

## A signal that is emitted when a song's entry on the song select screen is selected.
## It passes the activated chart's path (if applicable) and whether or not this is an activation
## or deactivation
signal chartListActivated(isActive : bool, activeChartPath : String)

## A helperfunction that is used to load the correct AudioStream type depending on the file type!
## Supports : .Ogg, .Mp3, and .wav
func loadRawAudio(path : String) -> AudioStream:
	# Returns the file extension in all lowercase so if it was OGG or Ogg it would 
	# resolve down to ogg
	var extension = path.get_extension().to_lower()
	var audioStream : AudioStream
	
	if extension == "mp3":
		audioStream = AudioStreamMP3.load_from_file(path)
	elif extension == "ogg":
		audioStream = AudioStreamOggVorbis.load_from_file(path)
	elif extension == "wav":
		audioStream = AudioStreamWAV.load_from_file(path)
	else:
		push_error("Error unsuported audio type: " + path)
		return null
	
	return audioStream

func _ready() -> void:
	loadCharts()

func loadCharts() -> void:
	# Iterates through the chart directories (Specified in the options menu)
	for chartDir : String in GlobalStates.chartDirectories:
		
		# Opens the file directory
		var openDir := DirAccess.open(chartDir)
		
		if !openDir:
			push_error("Error: Directory invalid - " + chartDir)
			continue
		
		var chartFolders : PackedStringArray = openDir.get_directories()
		
		for songFolder in chartFolders:
			var songPath := chartDir.path_join(songFolder)
			var openChartFolder := DirAccess.open(songPath)
			
			print(songPath)
			
			# Puts the chart.json files in an array
			var difficultyFiles = Array(openChartFolder.get_files()).filter(func(f): return f.get_extension() == "json")
			
			if difficultyFiles.is_empty():
				continue
			
			var songCharts : Array[Chart] = []
			
			for difficultyFile in difficultyFiles:
				var chart : Chart = Chart.new()
				if chart.load(songPath.path_join(difficultyFile)):
					songCharts.append(chart)
			
			if songCharts.is_empty():
				continue
			
			var songEntry = buttonScene.instantiate()
			songEntry.setSongInfo(songCharts[0].songName, songCharts[0].songArtist)
			add_child(songEntry)
			
			
			var chartList = chartListScene.instantiate()
			chartList.init(songCharts)
			add_child(chartList)
			
			songEntry.pressed.connect(toggleCharts.bind(chartList, songCharts[0]))
			

## Takes in the chart's path, and the given relative path, and returns the final joined path.
func getAbsolutePath(chartPath: String, relativePath: String) -> String:
	var baseDir : String = chartPath.get_base_dir()
	var finalPath = baseDir.path_join(relativePath)
	return finalPath.simplify_path()

## This function toggles the visibility of a given chartList node and starts playing 
## the chart's song from the preview point.
func toggleCharts(chartList : Node, chartData: Chart):
	
	if activeChartList == null:
		activeChartList = chartList
	elif activeChartList != chartList:
		activeChartList.toggle()
		previewPlayer.stop()
		chartListActivated.emit(false, "")
		activeChartList = chartList
	
	chartList.toggle()
	
	var syncStream := AudioStreamSynchronized.new()
	
	syncStream.stream_count = 6
	
	if chartList.getIsOpen() == true:
		for i in range(4):
			var streamPath = getAbsolutePath(chartData.getPath(), chartData.trackPaths[i])
			syncStream.set_sync_stream(i, loadRawAudio(streamPath))
			syncStream.set_sync_stream_volume(i, GlobalStates.musicVolumeDB - GlobalStates.streamDBOffset)
		
		
		syncStream.set_sync_stream(4, loadRawAudio(getAbsolutePath(chartData.getPath(), chartData.BGMPath)))
		syncStream.set_sync_stream_volume(4, GlobalStates.musicVolumeDB - GlobalStates.streamDBOffset)
		
		syncStream.set_sync_stream(5, loadRawAudio(getAbsolutePath(chartData.getPath(), chartData.scratchTrackPath)))
		syncStream.set_sync_stream_volume(5, GlobalStates.musicVolumeDB - GlobalStates.streamDBOffset)
		
		previewPlayer.stream = syncStream
		previewPlayer.play(chartData.previewTimestamp)
		
		chartListActivated.emit(true, chartData.getPath())
		
	else:
		previewPlayer.stop()
		activeChartList = null
		
		chartListActivated.emit(false, "")
