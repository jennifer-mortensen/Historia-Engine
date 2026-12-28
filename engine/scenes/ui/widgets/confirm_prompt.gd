class_name ConfirmPrompt
extends CanvasLayer
## A yes or no question in a window at the bottom of the screen, with Yes above No in
## a small window over it. Ask one from any script, and wait for the answer:
##   if await ConfirmPrompt.ask(self, "Delete it?") == ConfirmPrompt.Answer.YES:
## Its list of answers goes on MenuStack, so whatever is underneath waits too.
## It draws on UiLayers.PROMPT, over everything else.

#region Signals
signal _answered(answer: Answer)
#endregion

#region Enums
## CANCELLED means the player pressed B: they didn't choose.
enum Answer { YES, NO, CANCELLED }
#endregion

#region Constants
## This prompt's own scene, by uid, so it's still found if the file moves. (A script
## can't preload the scene it belongs to: each would wait for the other to load.)
const SCENE_UID: String = "uid://cf4pr0mpt7yn"
#endregion

#region Engine Callbacks
func _ready() -> void:
	layer = UiLayers.PROMPT
#endregion

#region Public Functions
## Asks a question and returns the Answer. asker is the node that wants to know: if it
## goes away, so does the prompt. default_answer is the one selected at first.
## A blank question isn't shown: it counts as Yes.
static func ask(asker: Node, question: String, default_answer: Answer = Answer.NO) -> Answer:
	if question.strip_edges().is_empty():
		return Answer.YES
	var scene: PackedScene = load(SCENE_UID)
	var prompt: ConfirmPrompt = scene.instantiate()
	asker.add_child(prompt)
	prompt._open(question, default_answer)
	var answer: Answer = await prompt._answered
	prompt._close()
	return answer
#endregion

#region Private Functions
func _open(question: String, default_answer: Answer) -> void:
	%Question.message = question
	%Yes.chosen.connect(_on_answer_chosen.bind(Answer.YES))
	%No.chosen.connect(_on_answer_chosen.bind(Answer.NO))
	%Answers.cancelled.connect(_on_answers_cancelled)
	%Answers.select_at_once(%No if default_answer == Answer.NO else %Yes)
	MenuStack.push(%Answers)
	UiSounds.play(UiSoundBank.NOTICE, UiSoundBank.BUS, UiSoundBank.Priority.PROMPT)


func _close() -> void:
	MenuStack.pop(%Answers)
	queue_free()
#endregion

#region Signal Handlers
## B: the player didn't choose.
func _on_answers_cancelled() -> void:
	UiSounds.play(UiSoundBank.CANCEL, UiSoundBank.BUS, UiSoundBank.Priority.PROMPT)
	_answered.emit(Answer.CANCELLED)


## The answer's own sound matters more than what it leads to, such as a screen closing,
## so it plays again at the prompt's priority.
func _on_answer_chosen(answer: Answer) -> void:
	var option: MenuOption = %Yes if answer == Answer.YES else %No
	if option.chosen_sound != null:
		UiSounds.play(option.chosen_sound, UiSoundBank.BUS, UiSoundBank.Priority.PROMPT)
	_answered.emit(answer)
#endregion
