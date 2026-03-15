#/:://////////////////////////////////////////////
#/:: Stats
#/:///////////////////////////////////////////////
#	 Defines combatant statistics.
#/::///////////////////////////////////////////////

class_name Stats
extends Node

#//////////////////////////////////////////////////////////////////////
# CONSTANT DEFINITIONS
#//////////////////////////////////////////////////////////////////////

enum DamageType { Bludgeoning, 
				  Piercing,
				  Slashing,
				  Cold,
				  Electric,
				  Fire }

enum Gender { None, 
			  Male, 
			  Female } 

enum Stat { Accuracy,       # +Critical Hit%
			Agility,        # +Initiative, +Dodge%
			Strength,       # +Attack Damage
			Resilience,     # +Status Effect Resist
			Piety,          # +Healing%
			Sorcery,        # +Spell Damage, +Status Effect Success Rate
			HitPoints,     
			MagicPoints	}
