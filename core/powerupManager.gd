class_name PowerupManager
extends RefCounted
const SpeedBoostPowerup = preload("res://core/powerups/speedBoost.gd")
const DoubleUpPowerup = preload("res://core/powerups/doubleUp.gd")
const MagnetPowerup = preload("res://core/powerups/magnet.gd")
const PowerupPrefab = preload("res://core/powerup.gd")

var powerups: Dictionary = {}


func _init() -> void:
	register_powerup("speedBoost", SpeedBoostPowerup.new())
	register_powerup("doubleUp", DoubleUpPowerup.new())
	register_powerup("magnet", MagnetPowerup.new())


func register_powerup(id: String, powerup: PowerupPrefab) -> void:
	powerups[id] = powerup


func get_random_powerup(rand: RandomNumberGenerator) -> String:
	var keys = powerups.keys()
	var index = rand.randi_range(0, keys.size() - 1)
	return keys[index]
