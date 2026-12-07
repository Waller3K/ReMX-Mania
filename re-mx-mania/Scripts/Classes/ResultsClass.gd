## A Class that stores player scoring info like final score, max combo, grade, etc.
class_name Results

extends Resource

## The current version for saved result files!
const VERSION : int = 1

## The magic numbers that let the result file loader know 
## that the rest of the file is properly formatted
const MAGIC_NUMBER : String = "REMX"

## The current weighted score the player has recived
var score : int = 0

## The current technical score the player recived (No combo multiplier)
var techScore : int = 0

## The current highest combo the player has hit!
var maxCombo : int = 0

## The grade recived from the chart (From F to SSS+) has to be from GlobalEnums.GradeEnum
var grade : GlobalEnums.gradeEnum = GlobalEnums.gradeEnum.F

## An array containing the number of and types of hits the player did. Indexed with the judgement enum
var hitBreakdown : Array[int] = [0,0,0,0,0,0,0,0]

### A bool that is true if the player passed the chart and is false if the player failed
#var isPassing : bool

## A function that takes in the maximum possible weighted score for a given chart, and 
## calculates the player's final grade based on what percentage of the notes were
## hit, whether or not the play was a full combo, and other factors 
func calculateGrade(_maxWScore : int) -> GlobalEnums.gradeEnum:
	# If the play was a full combo
	if hitBreakdown[GlobalEnums.judgementEnum.MISS] == 0:
		var noAlmostPerfect : bool = (
			hitBreakdown[GlobalEnums.judgementEnum.PERFECTEARLY] == 0 and 
			hitBreakdown[GlobalEnums.judgementEnum.PERFECTLATE] == 0
		)
		var noGood : bool = (
			hitBreakdown[GlobalEnums.judgementEnum.GOODEARLY] == 0 and 
			hitBreakdown[GlobalEnums.judgementEnum.GOODLATE] == 0
		)
		var noOK : bool = (
			hitBreakdown[GlobalEnums.judgementEnum.OKEARLY] == 0 and 
			hitBreakdown[GlobalEnums.judgementEnum.OKLATE] == 0
		)
		# If it was a pure perfect full combo:
		if noAlmostPerfect and noGood and noOK:
			grade = GlobalEnums.gradeEnum.SSS_PLUS
		# If it was a perfect full combo:
		elif noGood and noOK:
			grade = GlobalEnums.gradeEnum.SSS
		# If it was a good full combo:
		elif noOK:
			grade = GlobalEnums.gradeEnum.SS
		# If it was just a regular full combo:
		else:
			grade = GlobalEnums.gradeEnum.S
		
		return grade
	
	# If the play wasn't an FC:
	var scoreRatio : float = float(techScore) / float(GlobalStates.MAXIMUM_SCORE)
	
	grade = GlobalEnums.gradeEnum.F
	for gradeThreshold in GlobalStates.gradeThresholds:
		if scoreRatio < gradeThreshold:
			return grade
			
		@warning_ignore("int_as_enum_without_cast")
		grade += 1
	
	return grade

## Takes in [param chartPath] and saves the current results to a file in the chart's [i] .results [/i] folder
func save(chartPath : String):
	var saveDirectory = chartPath.get_base_dir()
	var difficultyName = chartPath.get_file().get_basename().capitalize()
	
	var dir = DirAccess.open(saveDirectory)
	
	if !dir.dir_exists(".results"):
		dir.make_dir(".results")
	
	dir = DirAccess.open(saveDirectory.path_join(".results"))
	
	var resultFile : FileAccess
	
	if !dir.file_exists(difficultyName + ".remx"):
		resultFile = FileAccess.open(dir.get_current_dir().path_join(difficultyName + ".remx"), FileAccess.WRITE)
		# Create header for binary file
		resultFile.store_string(MAGIC_NUMBER) # Magic number (4 bytes) Start @ Byte 0
		resultFile.store_16(VERSION) # Version number (2 byte) Start @ Byte 4
		resultFile.store_32(0) # Number of scores in file (4 bytes) Set to one by default Start @ Byte 6
		
		resultFile.close()
	
	resultFile = FileAccess.open(dir.get_current_dir().path_join(difficultyName + ".remx"), FileAccess.READ_WRITE)
	
	resultFile.seek(6) #Seek to number of scores
	
	var currentNumOfScores : int = resultFile.get_32() # Pushes cursor forward by 4 bytes
	
	resultFile.seek(6) #Seek to number of scores
	
	resultFile.store_32(currentNumOfScores+1) # Increments the number of scores by 1
	
	resultFile.seek_end()
	
	var now : Dictionary = Time.get_datetime_dict_from_system()
	
	# Storing the date and time of current score 
	resultFile.store_16(now.year)
	resultFile.store_8(now.month)
	resultFile.store_8(now.day)
	resultFile.store_8(now.hour)
	resultFile.store_8(now.minute)
	resultFile.store_8(now.second)
	
	resultFile.store_32(score)
	resultFile.store_32(techScore)
	resultFile.store_32(maxCombo)
	
	for i in 8: # runs 8 times because there are exactly 8 entries in the hitBreakdown array!
		resultFile.store_32(hitBreakdown[i])
	
	resultFile.store_8(int(grade))
	
	
	resultFile.close()


## Takes in a path to a result file [param resultFilePath] and returns a 
## [b]Dictionary[/b] containing the scores, and their timestamps. [br]
## The outputted dictionary contains 2 sections: [br]
## - [param metadata] which contains all of the result metadata [br]
## - [param scores] which contains an array of Result files and their corresponding timestamps [br]
## Examples on how to use it!
## [codeblock lang=gdscript]
## func test() -> void:
## 	var results := Results.loadResult(path)
## 	for i in results.metadata.numOfScores:
##		var date : Dictionary = results.scores[i].timestamp #Returns the timestamp dictionary
##		var result : Results = results.scores[i].result #Returns the Results data
## [/codeblock]
static func loadResult(resultFilePath : String) -> Dictionary:
	var resultFile := FileAccess.open(resultFilePath, FileAccess.READ)
	
	# ---Parcing Metadata!---
	
	var resultMetadata : Dictionary  = {}
	
	if resultFile == null:
		push_error("Invalid result file: No file loaded! Tried path: '", resultFilePath, "'. Returned empty dictionary")
		return {}
	
	resultMetadata.magicNumber = resultFile.get_buffer(4).get_string_from_utf8()
	
	if resultMetadata.magicNumber != MAGIC_NUMBER:
		push_error("Invalid result file: Magic number check failed! Returned empty dictionary")
		resultFile.close()
		return {}
	
	resultMetadata.fileVersion = resultFile.get_16()
	
	if resultMetadata.fileVersion != VERSION:
		push_error("Invalid result file: File version incompatable! Expected: '", VERSION, "' Recived: '", resultMetadata.fileVersion, "' Returned empty dictionary")
		resultFile.close()
		return {}
	
	resultMetadata.numOfScores = resultFile.get_32()
	
	if resultMetadata.numOfScores < 1:
		print("No scores to load, returning empty dictionary")
		resultFile.close()
		return {}
	
	var scoreArray : Array[Dictionary] = []
	
	for i in resultMetadata.numOfScores:
		var scoreData : Dictionary
		# Retrieve score's date and time
		scoreData.timestamp = {}
		scoreData.timestamp.year = resultFile.get_16()
		scoreData.timestamp.month = resultFile.get_8()
		scoreData.timestamp.day = resultFile.get_8()
		scoreData.timestamp.hour = resultFile.get_8()
		scoreData.timestamp.minute = resultFile.get_8()
		scoreData.timestamp.second = resultFile.get_8()
		
		#  Retrive Results data!
		scoreData.result = Results.new()
		
		scoreData.result.score = resultFile.get_32()
		scoreData.result.techScore = resultFile.get_32()
		scoreData.result.maxCombo = resultFile.get_32()
		
		# Loading the hitBreakdown from the file
		for j in 8:
			scoreData.result.hitBreakdown[j] = resultFile.get_32()
		
		scoreData.result.grade = resultFile.get_8() as GlobalEnums.gradeEnum
		
		scoreArray.push_back(scoreData)
	
	var output := {}
	
	output.metadata = resultMetadata
	
	output.scores = scoreArray
	
	resultFile.close()
	return output
