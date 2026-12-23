extends Node
## Which menu has focus, and the input it gets. Menus sit on a stack: opening one
## pushes it, closing it pops it, and only the top menu gets input. This is the
## only place menu input is read: held directions become steady moves (through
## InputRepeater), and A and B are passed on as single presses.
##
## What goes on the stack is whatever reads the input itself: a widget such as a
## ScrollList or SectionTabs, or a screen with nothing inside to move between (the
## credits, a cutscene). Nothing on the stack passes input on to something else. A window
## made of widgets pushes the one that should have focus, moves focus between them with
## swap(), and connects to their signals to decide what the results mean.
##
## A menu is any node with these methods (each one optional):
##   menu_navigate(direction: Vector2i)   up is (0, -1), down is (0, 1)
##   menu_confirm()                       A
##   menu_cancel()                        B
##   menu_is_busy() -> bool              true to make a held direction wait
##   menu_reads_all_input() -> bool      true to read every key and button itself, such
##                                        as a prompt waiting for a key to bind; this
##                                        then leaves all input to it
## While any menu is open, direction, A and B input is used up here, so the world
## doesn't also react. With no menu open, this reads nothing. The Previous Tab and Next
## Tab buttons are left for windows to read: changing section means something to the
## window, not to the widget that has focus.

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
	InputActions.LEFT, InputActions.RIGHT, InputActions.CONFIRM, InputActions.CANCEL]
#endregion

#region Variables
## How long a held direction waits before it starts repeating, in seconds: the player's
## Repeat Delay setting.
var repeat_delay: float:
	get:
		return Settings.get_value(Settings.REPEAT_DELAY)
## How long between repeats of a held direction, in seconds: the player's Repeat Speed
## setting. Lists scroll one row in this time, so scrolling matches holding a direction.
var repeat_interval: float:
	get:
		return Settings.get_value(Settings.REPEAT_INTERVAL)

var _stack: Array[Node] = []
var _repeater: InputRepeater = InputRepeater.new()
#endregion

#region Engine Callbacks
func _ready() -> void:
	# Menus are used while the game is paused, so this keeps running then too.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	var menu: Node = top()
	if menu == null:
		return
	var action: StringName = _repeater.update(delta, InputActions.DIRECTIONS, repeat_delay,
		repeat_interval, _is_busy(menu))
	if action != &"" and menu.has_method(&"menu_navigate"):
		menu.menu_navigate(DIRECTION_VECTORS[action])


func _input(event: InputEvent) -> void:
	var menu: Node = top()
	if menu == null or _reads_all_input(menu):
		return
	if event.is_action_pressed(InputActions.CONFIRM):
		_call_if_present(menu, &"menu_confirm")
	elif event.is_action_pressed(InputActions.CANCEL):
		_call_if_present(menu, &"menu_cancel")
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
		_watch(menu)
	_stack.append(menu)
	_focus_moved()


## Takes a menu off the stack. If it had focus, the menu below gets it.
func pop(menu: Node) -> void:
	if not _stack.has(menu):
		return
	var had_focus: bool = has_focus(menu)
	_stack.erase(menu)
	_forget(menu)
	if had_focus:
		_focus_moved()


## Puts new_menu in old_menu's place on the stack: moves focus between the widgets of one
## window, such as from a screen's tabs to its list. Does nothing if old_menu isn't on
## the stack.
func swap(old_menu: Node, new_menu: Node) -> void:
	if old_menu == new_menu or not _stack.has(old_menu):
		return
	if _stack.has(new_menu):
		_stack.erase(new_menu)
		_forget(new_menu)
	_stack[_stack.find(old_menu)] = new_menu
	_forget(old_menu)
	_watch(new_menu)
	_focus_moved()


## The menu with focus, or null if no menu is open.
func top() -> Node:
	return null if _stack.is_empty() else _stack.back()


func has_focus(menu: Node) -> bool:
	return menu != null and top() == menu


## True if the menu is anywhere on the stack: with focus, or waiting under another.
func has(menu: Node) -> bool:
	return _stack.has(menu)


func is_empty() -> bool:
	return _stack.is_empty()
#endregion

#region Private Functions
func _focus_moved() -> void:
	# A fresh repeater, so a half-finished repeat doesn't carry over to the new menu. A
	# direction still held from before only repeats after the usual delay.
	_repeater = InputRepeater.new()
	_repeater.hold_current(InputActions.DIRECTIONS, repeat_delay)
	focus_changed.emit(top())


## Pops a menu automatically if it leaves the scene tree, so the stack never holds a dead one.
func _watch(menu: Node) -> void:
	menu.tree_exiting.connect(pop.bind(menu), CONNECT_ONE_SHOT)


func _forget(menu: Node) -> void:
	var on_exiting: Callable = pop.bind(menu)
	if menu.tree_exiting.is_connected(on_exiting):
		menu.tree_exiting.disconnect(on_exiting)


func _call_if_present(menu: Node, method: StringName) -> void:
	if menu.has_method(method):
		menu.call(method)



## True if the menu is still catching up with the last move.
func _is_busy(menu: Node) -> bool:
	return menu.has_method(&"menu_is_busy") and menu.menu_is_busy()


func _reads_all_input(menu: Node) -> bool:
	return menu.has_method(&"menu_reads_all_input") and menu.menu_reads_all_input()


func _is_menu_action(event: InputEvent) -> bool:
	for action in MENU_ACTIONS:
		if event.is_action(action):
			return true
	return false
#endregion
