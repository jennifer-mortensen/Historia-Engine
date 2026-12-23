@tool
@abstract
class_name UiSoundBank
extends Object
## The menus' sounds, by name. Play one with UiSounds.play(UiSoundBank.TICK). They live
## here, not in UiSounds, because UiSounds is an autoload, and the editor has no autoloads
## for the menu scripts that run in it.

#region Enums
## How much a sound matters, when one press asks for several. The highest plays; between
## equals, the last one asked for.
## MOVE: the selection moved. NORMAL: most sounds, such as a setting changing or an option
## being chosen. SCREEN: a screen or window opened or closed, which says more than the
## press that caused it. PROMPT: a question appeared, or was answered: the answer matters
## more than what it leads to, such as the screen closing.
enum Priority { MOVE, NORMAL, SCREEN, PROMPT }
#endregion

#region Constants
const BUS: StringName = &"UI Sounds"

## A new screen opened, such as the settings.
const WINDOW_OPEN: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_open.wav")
## The player left a screen.
const WINDOW_CLOSE: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_close.wav")
## A setting changed.
const TICK: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_move.wav")
## Another tab opened.
const TAB: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_tab.wav")
## A scale, such as a volume, went up. For now, up and down sound the same.
const SLIDER: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_slider.wav")
## A scale went down.
const SLIDER_DOWN: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_slider.wav")
## The selection moved in a menu list.
const MOVE: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_hover.wav")
## The arrow moved between answers.
const SELECT_SOFT: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_select.wav")
## The player confirmed something.
const SELECT: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_confirm.wav")
## A question appeared.
const NOTICE: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_notify.wav")
## The player backed out of something.
const CANCEL: AudioStream = preload("res://assets/audio/sfx/ui/ui_soft_cancel.wav")
#endregion
