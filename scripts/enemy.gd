extends CharacterBody3D

var health: int = 100

func take_damage(amount: int):
	health -= amount
	print("Enemy HP: ", health)
	if health <= 0:
		queue_free()
