extends Control
## Vector medal with a distinct centre mark for each achievement.
const METALS := [Color("be885f"), Color("adc8de"), Color("e9bb58"), Color("7fdfce")]
const TIERS := ["Bronze", "Silver", "Gold", "Platinum"]
var rank := 0
var unlocked := false
var symbol := 0


func configure(index: int, earned: bool, tier: int) -> void:
	symbol = index
	unlocked = earned
	rank = tier
	custom_minimum_size = Vector2(48, 44)
	tooltip_text = TIERS[tier] + (" · unlocked" if earned else " · locked")
	queue_redraw()


func _draw() -> void:
	var center := Vector2(size.x * 0.5, 17)
	var ink := Color("111c27")
	var metal: Color = METALS[rank] if unlocked else Color("628099")
	for side in [-1, 1]:
		var tail := PackedVector2Array()
		for p in [Vector2(1, 10), Vector2(11, 7), Vector2(16, 24), Vector2(9, 21), Vector2(5, 26)]:
			tail.append(center + Vector2(p.x * side, p.y))
		draw_colored_polygon(tail, Color("378b93") if unlocked else Color("304456"))
	draw_circle(center, 16, metal, true, -1, true)
	draw_circle(center, 13, ink, true, -1, true)
	draw_arc(center, 11, 0, TAU, 36, metal, 1.0, true)
	var points := PackedVector2Array()
	var sides := 4 + symbol % 4
	for i in sides * 2:
		var ray := Vector2.UP.rotated(i * PI / sides)
		points.append(center + ray * (9 if i % 2 == 0 else 4))
	draw_colored_polygon(points, metal)
	draw_circle(center, 2.5, ink if symbol < 4 else metal)
