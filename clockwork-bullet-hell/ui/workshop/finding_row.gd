class_name FindingRow
extends Control
## One thing the tower knows, in the report of the pin barrel (BarrelPanel): the sentence, its
## proof, and in debug builds the buttons "That's me" and "That's not me" (TowerMemory.mark).

var _finding: TowerFinding

@onready var _sentence: Label = $Texts/Sentence
@onready var _proof: Label = $Texts/Proof
@onready var _me: Button = $Marks/Me
@onready var _not_me: Button = $Marks/NotMe


func _ready() -> void:
	_me.pressed.connect(_mark.bind(true))
	_not_me.pressed.connect(_mark.bind(false))


## Null hides the row. Call it again after a language switch.
func show_finding(finding: TowerFinding) -> void:
	_finding = finding
	visible = finding != null
	if finding:
		_sentence.text = TowerWords.sentence(finding)
		_proof.text = TowerWords.proof(finding)
		_show_mark()


func remove_marks() -> void:
	$Marks.free()


func _mark(is_me: bool) -> void:
	TowerMemory.mark(_finding.id, is_me)
	_show_mark()


## A mark is about one sentence: when that changes, it has to be judged again.
func _show_mark() -> void:
	if not has_node(^"Marks"):
		return
	var mark: Dictionary = TowerMemory.marks.get(String(_finding.id), {})
	var is_marked: bool = mark.get("sentence") == TowerWords.in_english(_finding)[0]
	_me.set_pressed_no_signal(is_marked and mark.get("is_me") == true)
	_not_me.set_pressed_no_signal(is_marked and mark.get("is_me") == false)
