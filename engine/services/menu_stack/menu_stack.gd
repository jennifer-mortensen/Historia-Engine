extends Node
## Which menu has focus, and the input it gets. Menus sit on a stack: opening one
## pushes it, closing it pops it, and only the top menu gets input. This is the
## only place menu input is read: held directions become steady moves (through
## InputRepeater), and A and B are passed on as single presses.
##
## A menu is any node with these methods (each one optional):
##   menu_navigate(direction: Vector2i)   up is (0, -1), down is (0, 1)
##   menu_confirm()                       A
##   menu_cancel()                        B
##   menu_change_tab(direction: int)      the previous tab (-1) or next tab (1) button
##   menu_is_busy() -> bool              true to make a held direction wait
## While any menu is open, direction, A and B input is used up here, so the world
## doesn't also react. With no menu open, this reads nothing.

#region Signals
## The menu with focus changed. menu is the new top menu, or null if none.
signal focus_changed(menu: Node)
#endregion

#region Constants
const DIRECTION_VECTORS: Dictionary[StringName, Vector2i] = {
	InputActions.UP: Vector2i.UP,
	InputActions.DOWN: Vector2i.DOWN,
	InputActions.LEFT: Vector2i.LEFT,
	InputActions.RIGHT: Vector2i.RIGHT,
}
## Every action a menu uses; swallowed while a menu is open.
const MENU_ACTIONS: Array[StringName] = [InputActions.UP, InputActions.DOWN,
	InputActions.LEFT, InputActions.RIGHT, InputActions.CONFIRM, InputActions.CANCEL,
	InputActions.PREVIOUS_TAB, InputActions.NEXT_TAB]
#endregion

#region Variables
var _stack: Array[Node] = []
var _repeater: InputRepeater = InputRepeater.new()
#endregion

#region Engine Callbacks
func _ready() -> void:
	# Menus are used while the game is paused, so this keeps running then too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(UiSounds.new())


func _process(delta: float) -> void:
	var menu: Node = top()
	if menu == null:
		return
	var action: StringName = _repeater.update(delta, InputActions.DIRECTIONS, _is_busy(menu))
	if action != &"" and menu.has_method(&"menu_navigate"):
		menu.menu_navigate(DIRECTION_VECTORS[action])


func _input(event: InputEvent) -> void:
	var menu: Node = top()
	if menu == null:
		return
	if event.is_action_pressed(InputActions.CONFIRM):
		_call_if_present(menu, &"menu_confirm")
	elif event.is_action_pressed(InputActions.CANCEL):
		_call_if_present(menu, &"menu_cancel")
	elif event.is_action_pressed(InputActions.PREVIOUS_TAB):
		_change_tab(menu, -1)
	elif event.is_action_pressed(InputActions.NEXT_TAB):
		_change_tab(menu, 1)
	elif not _is_menu_action(event):
		return
	get_viewport().set_input_as_handled()
#endregion

#region Public Functions
## Gives a menu focus by putting it on top. A menu already on the stack moves to the top.
func push(menu: Node) -> void:
	if _stack.has(menu):
		_stack.erase(menu)
	else:
		# Pop it automatically if it leaves the scene tree, so the stack never holds a dead menu.
		menu.tree_exiting.connect(pop.bind(menu), CONNECT_ONE_SHOT)
	_stack.append(menu)
	_focus_moved()


## Takes a menu off the stack. If it had focus, the menu below gets it.
func pop(menu: Node) -> void:
	if not _stack.has(menu):
		return
	var had_focus: bool = has_focus(menu)
	_stack.erase(menu)
	var on_exiting: Callable = pop.bind(menu)
	if menu.tree_exiting.is_connected(on_exiting):
		menu.tree_exiting.disconnect(on_exiting)
	if had_focus:
		_focus_moved()


## The menu with focus, or null if no menu is open.
func top() -> Node:
	return null if _stack.is_empty() else _stack.back()


func has_focus(menu: Node) -> bool:
	return menu != null and top() == menu


func is_empty() -> bool:
	return _stack.is_empty()
#endregion

#region Private Functions
func _focus_moved() -> void:
	# A fresh repeater, so a half-finished repeat doesn't carry over to the new menu.
	_repeater = InputRepeater.new()
	focus_changed.emit(top())


func _call_if_present(menu: Node, method: StringName) -> void:
	if menu.has_method(method):
		menu.call(method)


func _change_tab(menu: Node, direction: int) -> void:
	if menu.has_method(&"menu_change_tab"):
		menu.menu_change_tab(direction)


## True if the menu is still catching up with the last move.
func _is_busy(menu: Node) -> bool:
	return menu.has_method(&"menu_is_busy") and menu.menu_is_busy()


func _is_menu_action(event: InputEvent) -> bool:
	for action in MENU_ACTIONS:
		if event.is_action(action):
			return true
	return false
#endregion
