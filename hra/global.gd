extends Node

var all_cave_tiles: Array[Vector2i]
var ground_tiles: Array[Vector2i]
var roof_tiles: Array[Vector2i]
var crystal_tiles: Array[Vector2i]
var fragile_tiles: Array[Vector2i]
var ladder_tiles: Array[Vector2i]
var oxygen_plants: Array[Vector2i]
var roof_plants: Array[Vector2i]
var ground_plants: Array[Vector2i]

var black_tile: Vector2i = Vector2i(3, 1)
var oxyore_tile:Vector2i = Vector2i(0,0)
var obsidian_tile:Vector2i = Vector2i(0,30)

var no_tiles: Array[Vector2i] = [Vector2i(-1, -1)]

var background_tiles: Array[Vector2i]
