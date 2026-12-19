@abstract
class_name InputActions
extends Object
## The names of the game's input actions, as set up in Project Settings > Input Map.
## Code uses these constants instead of typing an action's name, so a typo is an
## error instead of a key that silently does nothing.

#region Constants
const UP: StringName = &"up"
const DOWN: StringName = &"down"
const LEFT: StringName = &"left"
const RIGHT: StringName = &"right"
const CONFIRM: StringName = &"confirm"
const CANCEL: StringName = &"cancel"
const MENU: StringName = &"menu"
## Shortcuts for menus with tabs. No menu may need them, because the Classic preset has no
## Previous Tab.
const PREVIOUS_TAB: StringName = &"previous_tab"
const NEXT_TAB: StringName = &"next_tab"

## Development only.
const TOGGLE_TIME: StringName = &"toggle_time"
const DEBUG: StringName = &"DEBUG"

## The four directions, for code that checks them all.
const DIRECTIONS: Array[StringName] = [UP, DOWN, LEFT, RIGHT]
#endregion
