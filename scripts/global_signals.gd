extends Node

signal scored_in_classic(to_player:int)
signal scored_in_time(to_player:int)
signal scored_in_set(to_player:int)
signal scored_in_multiball(to_player:int,scored_ball:CharacterBody2D)
signal scored_in_speed_mode(to_player:int)
signal game_over
signal collision_happened
