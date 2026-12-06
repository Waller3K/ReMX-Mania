## A Class that stores player scoring info like final score, max combo, grade, etc.
class_name Results

extends Resource

## The current version for saved result files!
const VERSION : int = 1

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

## A bool that is true if the player passed the chart and is false if the player failed
var isPassing : bool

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
		resultFile.store_string("REMX") # Magic number (4 bytes) Start @ Byte 0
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
	
	resultFile.store_8(int(grade))
	
	
	resultFile.close()
