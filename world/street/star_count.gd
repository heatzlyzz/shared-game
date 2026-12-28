class_name StarCount
extends Control
## How many of the three stars of a house you have.

var earned := 0


func _init() -> void:
	custom_minimum_size = Vector2(110, 32)


func _draw() -> void:
	for i in 3:
		var middle := Vector2(size.x / 2.0 + (i - 1) * 34.0, 16)
		StarRow.star(self, middle, 15, UiLook.CREAM if i < earned else UiLook.INK)
		StarRow.star(self, middle, 12, UiLook.SUN if i < earned else Color("37427a"))
