@abstract
class_name UiLayers
extends Object
## The CanvasLayer each kind of UI draws on, from the bottom up. Every CanvasLayer in
## the UI takes its layer from here, so the order is decided once: a Yes/No prompt
## always shows over the dialogue balloon, whichever opened first.

#region Constants
## Always-on displays over the world, such as the time of day.
const HUD: int = 1
## The dialogue balloon and cutscenes.
const DIALOGUE: int = 10
## Menus opened over the world, such as the Game menu.
const MENU: int = 20
## Full screens, such as the settings and the credits.
const SCREEN: int = 30
## Questions that wait for an answer: ConfirmPrompt and BindPrompt.
const PROMPT: int = 40
#endregion
