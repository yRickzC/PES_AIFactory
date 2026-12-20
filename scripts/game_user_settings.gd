extends RefCounted

const PATH := "user://pes_aifactory_settings.cfg"
const DEFAULTS := {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"ui_scale": 1.0,
	"stick_sensitivity": 1.0,
	"touch_button_scale": 1.0,
}


static func default_values() -> Dictionary:
	return DEFAULTS.duplicate(true)


static func load_values() -> Dictionary:
	var values := default_values()
	var config := ConfigFile.new()
	if config.load(PATH) == OK:
		for key in ["master_volume", "music_volume", "sfx_volume"]:
			values[key] = clampf(float(config.get_value("audio", key, values[key])), 0.0, 1.0)
		values["ui_scale"] = clampf(float(config.get_value("interface", "ui_scale", values["ui_scale"])), 0.9, 1.4)
		values["stick_sensitivity"] = clampf(float(config.get_value("controls", "stick_sensitivity", values["stick_sensitivity"])), 0.5, 1.5)
		values["touch_button_scale"] = clampf(float(config.get_value("controls", "touch_button_scale", values["touch_button_scale"])), 0.8, 1.25)
	ensure_audio_buses()
	apply_audio(values)
	return values


static func save_values(values: Dictionary) -> void:
	var config := ConfigFile.new()
	for key in ["master_volume", "music_volume", "sfx_volume"]:
		config.set_value("audio", key, clampf(float(values.get(key, DEFAULTS[key])), 0.0, 1.0))
	config.set_value("interface", "ui_scale", clampf(float(values.get("ui_scale", DEFAULTS.ui_scale)), 0.9, 1.4))
	config.set_value("controls", "stick_sensitivity", clampf(float(values.get("stick_sensitivity", DEFAULTS.stick_sensitivity)), 0.5, 1.5))
	config.set_value("controls", "touch_button_scale", clampf(float(values.get("touch_button_scale", DEFAULTS.touch_button_scale)), 0.8, 1.25))
	config.save(PATH)
	ensure_audio_buses()
	apply_audio(values)


static func ensure_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		var bus_index := AudioServer.get_bus_index(bus_name)
		if bus_index < 0:
			AudioServer.add_bus()
			bus_index = AudioServer.bus_count - 1
			AudioServer.set_bus_name(bus_index, bus_name)
		AudioServer.set_bus_send(bus_index, "Master")


static func apply_audio(values: Dictionary) -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index >= 0:
		AudioServer.set_bus_volume_db(master_index, _volume_db(float(values.get("master_volume", 1.0))))
	var music_index := AudioServer.get_bus_index("Music")
	if music_index >= 0:
		AudioServer.set_bus_volume_db(music_index, _volume_db(float(values.get("music_volume", 0.8))))
	var sfx_index := AudioServer.get_bus_index("SFX")
	if sfx_index >= 0:
		AudioServer.set_bus_volume_db(sfx_index, _volume_db(float(values.get("sfx_volume", 1.0)), -13.0))


static func _volume_db(value: float, offset_db := 0.0) -> float:
	return -80.0 if value <= 0.001 else linear_to_db(value) + offset_db
