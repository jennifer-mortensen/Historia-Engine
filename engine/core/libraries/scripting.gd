@abstract
class_name Scripting
extends Object
## Runs executed scripts: scripts with a static main() entry point, such as an
## entity's On Action. See script_templates/executed_script.gd for the format.

#region Public Functions
## Runs the script's main() with the given object as object_self. Await it to
## wait for scripts that pause partway through (for example, to play a cutscene).
## Scripts that don't pause return immediately, so awaiting is always safe.
static func execute(object_self: Node, script: Script) -> Variant:
	if script == null:
		return null
	return await script.main(object_self)

## Runs the script's main() with the given object as object_self, passing args.
## See script_templates/executed_script_args.gd for the format.
static func execute_with_args(object_self: Node, script: Script, args: Array) -> Variant:
	if script == null:
		return null
	return await script.main(object_self, args)
#endregion
