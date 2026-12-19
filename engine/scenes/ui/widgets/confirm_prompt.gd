class_name ConfirmPrompt
extends CanvasLayer
## A yes or no question in a window at the bottom of the screen, with Yes above No in
## a small window over it. Ask one from any script, and wait for the answer:
##   if await ConfirmPrompt.ask(self, "Delete it?") == ConfirmPrompt.Answer.YES:
## It's a menu for MenuStack, so whatever is underneath waits too.

#region Signals
signal _answered(answer: Answer)
#endregion

#region Enums
## CANCELLED means the player pressed B: they didn't choose.
enum Answer { YES, NO, CANCELLED }
#endregion

#region Constants
const SCENE_PATH: String = "res://engine/scenes/ui/widgets/confirm_prompt.tscn"
#endregion

#region Public Functions
## Asks a question and returns the Answer. asker is the node that wants to know: if it
## goes away, so does the prompt. default_answer is the one selected at first.
static func ask(asker: Node, question: String, default_answer: Answer = Answer.NO) -> Answer:
	var scene: PackedScene = load(SCENE_PATH)
	var prompt: ConfirmPrompt = scene.instantiate()
	asker.add_child(prompt)
	prompt._open(question, default_answer)
	var answer: Answer = await prompt._answered
	MenuStack.pop(prompt)
	prompt.queue_free()
	return answer


## Called by MenuStack while this prompt has focus.
func menu_navigate(direction: Vector2i) -> void:
	%Answers.menu_navigate(direction)


## Called by MenuStack.
func menu_is_busy() -> bool:
	return %Answers.menu_is_busy()


## Called by MenuStack while this prompt has focus.
func menu_confirm() -> void:
	%Answers.menu_confirm()


## Called by MenuStack while this prompt has focus.
func menu_cancel() -> void:
	UiSounds.play(UiSounds.CANCEL)
	_answered.emit(Answer.CANCELLED)
#endregion

#region Private Functions
func _open(question: String, default_answer: Answer) -> void:
	%Question.message = question
	%Yes.chosen.connect(_on_answer_chosen.bind(Answer.YES))
	%No.chosen.connect(_on_answer_chosen.bind(Answer.NO))
	%Answers.host = self
	%Answers.select_at_once(1 if default_answer == Answer.NO else 0)
	MenuStack.push(self)
	UiSounds.play(UiSounds.NOTICE)
#endregion

#region Signal Handlers
func _on_answer_chosen(answer: Answer) -> void:
	# The answer's own sound matters more than what it leads to, such as a screen closing.
	UiSounds.keep_current()
	_answered.emit(answer)
#endregion
