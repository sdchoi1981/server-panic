extends RefCounted
const MAX_LEVEL: int=5
# Five real variants per equipment type. Level 1 preserves the previous balance.
const PRICE=[1.0,2.2,3.8,6.0,9.0]
const POWER=[1.0,1.5,2.0,2.5,3.0]
const UPKEEP=[1.0,1.5,2.1,2.8,3.6]
const REQUIRED_GRID=[5,5,7,9,11]
const COLORS=["#d5dfdb","#65d9a4","#64b9f4","#cb9cf3","#ffd778"]
static func stats(item: Dictionary, watts: int, level: int) -> Dictionary:
	var l: int=clampi(level,1,MAX_LEVEL)
	return {"level":l,"strength":l,"cost":roundi(float(item.cost)*float(PRICE[l-1])),"upkeep":roundi(float(item.upkeep)*float(UPKEEP[l-1])),"watts":roundi(float(watts)*float(POWER[l-1]))}
static func unlocked(grid: int, founder_active: bool, founder_stage: int) -> int:
	if founder_active and founder_stage<2:
		return 1
	var result: int=1
	for level in range(2,MAX_LEVEL+1):
		if grid>=int(REQUIRED_GRID[level-1]):
			result=level
	return result
static func catalog(equipment: Dictionary, watts: Dictionary) -> Array:
	var result: Array=[]
	for key in equipment:
		for level in range(1,MAX_LEVEL+1):
			var row: Dictionary=stats(equipment[key],int(watts[key]),level)
			row["key"]=key
			row["id"]="%s-l%d" % [key,level]
			result.append(row)
	return result
