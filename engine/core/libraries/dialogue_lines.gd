@abstract
class_name DialogueLines
extends Object
## Questions about Dialogue Manager lines that the addon doesn't answer itself.
##
## DIALOGUE MANAGER INTERNALS: this file reads the addon's resource data and the format
## of its next_id strings, which aren't a public interface. Written against Dialogue
## Manager 4.2.0. See "Updating Dialogue Manager" in Obsidian/Engine/Architecture/UI Review.md.

#region Config Parameters
## How many jumps to follow before giving up and saying "no".
const MAX_JUMPS: int = 10
#endregion

#region Public Functions
## True if the dialogue ends after this line. Dialogue Manager gives next_id as
## "resource@id", so this strips that and follows any jumps ("=> END" is one) to see
## where they lead. If it can't tell (a jump into another file, or back to a caller), it
## says no.
static func is_last_line(resource: DialogueResource, line: DialogueLine) -> bool:
	var next_id: String = line.next_id
	for step in MAX_JUMPS:
		if next_id.contains("|"):
			return false  # There's a place to return to.
		if next_id.contains("@"):
			next_id = next_id.split("@")[1]
		if next_id in [DMConstants.ID_NULL, DMConstants.ID_END, DMConstants.ID_END_CONVERSATION]:
			return true
		var data: Dictionary = resource.lines.get(next_id, {})
		if data.get(&"type") != DMConstants.TYPE_GOTO and data.get(&"type") != DMConstants.TYPE_CUE:
			return false
		if data.get(&"is_snippet", false):
			return false
		next_id = data.next_id
	return false
#endregion
