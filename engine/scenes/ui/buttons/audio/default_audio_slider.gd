class_name DefaultAudioSlider
extends Control
## Universal Audio slider for volume control of specific bus

#region Exports
@export var bus_name: String
@export var bus_index: int
#endregion

#region Dependencies
## CHILDREN NODES
@onready var volume_slider: HSlider = $ButtonContainer/SliderContainer/VolumeSlider
@onready var volume_amount: Label = $ButtonContainer/VolumeAmount
#endregion

#region Engine Callbacks
func _ready() -> void:
	# Find bus index based on bus name
	bus_index = AudioServer.get_bus_index(bus_name)

	# Connect bus with volume slider
	volume_slider.value_changed.connect(_on_value_changed)

	# Find currently set volume and set the slider to value
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus_index))

	# Display initial slider value as a float
	volume_amount.set_text(value_to_string(volume_slider.value))
#endregion

#region Public Functions
## Convert slider value to string and limit decimals to 2
func value_to_string(value: float) -> String:
	var string: String = str(value*100).pad_decimals(2)
	return string
#endregion

#region Signal Handlers
## Change bus volume based on slider value and adjust displayed value
func _on_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
	volume_amount.set_text(value_to_string(value))
#endregion
