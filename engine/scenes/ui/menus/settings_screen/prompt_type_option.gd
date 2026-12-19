@tool
class_name PromptTypeOption
extends SettingOption
## The Prompt Type row in Keybinds. It does nothing while Button Prompts is off, and that
## setting is in another section, so changing this offers to turn it on.

#region Constants
const ENABLE_QUESTION: String = "Button Prompts are off. Turn them on?"
#endregion

#region Private Functions
func _pick(index: int) -> void:
	if not Settings.get_value(Settings.BUTTON_PROMPTS):
		var answer: ConfirmPrompt.Answer = await ConfirmPrompt.ask(self, ENABLE_QUESTION, ConfirmPrompt.Answer.YES)
		if answer != ConfirmPrompt.Answer.YES:
			return
		Settings.set_value(Settings.BUTTON_PROMPTS, true)
	super(index)
#endregion
