extends Node
class_name MissionState

var primary_complete: bool = false
var secondary_fuel: bool = false
var secondary_map: bool = false
var extracted: bool = false

func record_secondary(id: String, success: bool):
	if id == "fuel":
		secondary_fuel = success
	elif id == "map":
		secondary_map = success

func to_text() -> String:
	return "Primary: %s | Fuel: %s | Map: %s" % [primary_complete, secondary_fuel, secondary_map]
