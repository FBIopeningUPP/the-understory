class_name Hurtbox
extends Area2D

signal hurt(amount: int, from: Vector2)

func hit(amount: int, from: Vector2) -> void:
	hurt.emit(amount, from)
