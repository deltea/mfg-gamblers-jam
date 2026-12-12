@abstract class_name LogicPiece extends Node

## Emitted when the internal state of the LogicPiece changes
signal state_changed 

## Any other logic pieces referenced by conditions.
@export var components:Array[LogicPiece]

var state:bool:
	set(to):
		state_changed.emit()
		state = to
		_on_state_changed()

## Ran when the state changes, for animations or other things.
func _on_state_changed() -> void: pass

func _ready() -> void:
	
	# Recalculate the state of this logic piece.
	_recalculate()
	
	# Recalculate the value whenever a component's value changed.
	for component in components:
		if component == self: continue
		component.state_changed.connect(call_deferred.bind("_recalculate"))

## Recalculate any important values.
func _recalculate() -> void:
	
	recalculate()
	
	state = calculate_state()

## Recalculate any conditions going on.
func recalculate() -> void: pass
## Recalculate the internal state.
@abstract func calculate_state() -> bool

## Whether any given term (string) is true).
func _is_valid(a) -> bool:
	
	if a == "": return true
	
	## Try by name first.
	for piece in components:
		if piece.name == a:
			return piece.value
	
	## Then default to index. If nothing's found this'll default to 0.
	var index := int(a)
	if components.size() > index: # Make sure there's actually a component for this index.
		print("Asked by ", self)
		
		print('\tret ', components[index].state)
		return components[index].state
	
	return false

## Consts for operator symbols.
const AND_SYMBOLS := ["AND", "&"]
const OR_SYMBOLS  := ["OR", "|"]
const NOT_SYMBOLS := ["NOT", "!"]

## Calculate a complex condition with a given condition code and a callable
## for whether a given term is true.
static func calculate(code:String, pass_condition:Callable) -> bool:
	#print("CALCULATING ", code)
	return _subcalculate(code, pass_condition)["value"]

## Calculate a complex condition, with support for parenthesis.
static func _subcalculate(code:String, pass_condition:Callable) -> Dictionary[String, Variant]:
	
	var _value:bool
	
	var sublength := 0
	
	var index := 0
	while index < code.length():
		var character := code[index]
		
		match character:
			"(": ## Calculate a new group starting from after this parenthesis.
				var data := _subcalculate(code.right(-index - 1), pass_condition)
				
				var replace := ("true" if data["value"] else "false")
				
				code = code.erase(index, data["length"] + 1)
				code = code.insert(index, replace)
				
				sublength += data["length"]
				
			")": ## Closing this group, cancel early. (This can't happen if not inside the group).
				
				_value = _calculate_single(code.left(index), pass_condition)
				
				return {
					"value": _value,
					"length": index + 1 + sublength
				}
		
		index += 1
	
	_value = _calculate_single(code.left(index), pass_condition)
	
	return {"value": _value}

## Calculates a single condition. No parenthesis support at this stage.
static func _calculate_single(code:String, pass_condition) -> bool:
	
	var terms:PackedStringArray = code.split(" ")
	var valid_terms:PackedInt32Array
	
	for i in terms.size():
		var term := terms[i].to_upper()
		
		## Operator terms. Invalid.
		if (AND_SYMBOLS + OR_SYMBOLS + NOT_SYMBOLS).has(term): continue
		
		## Valid, add index to array.
		valid_terms.append(i)
	
	var current_value:bool
	
	for index in valid_terms:
		
		## Figure out the value of just this term
		
		var term := terms[index]
		var this_value:bool
		
		# Parse it into a value.
		match term.to_upper():
			"TRUE": this_value = true
			"": this_value = true
			"FALSE": this_value = false
			_: this_value = pass_condition.call(term)
		
		# Check for NOT operators behind this, and apply them.
		var back_index := 1
		while NOT_SYMBOLS.has(terms[index - back_index].to_upper()):
			this_value = !this_value
			back_index += 1
		
		if valid_terms.find(index) == 0:
			## First term, don't try to do AND/ORing.
			current_value = this_value
			continue
		
		## Not first term. Search back to figure out what the operation is.
		var operation := terms[index - back_index].to_upper()
		
		if   AND_SYMBOLS.has(operation):
			current_value = current_value and this_value
		elif OR_SYMBOLS.has(operation):
			current_value = current_value or this_value
	
	return current_value
