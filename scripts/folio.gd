extends RefCounted
# 美术可以逐个替换 res://assets 下的同名透明 PNG。
var cache={}
func get_art(id):
	if not cache.has(id): cache[id]=load("res://assets/"+id+".png")
	return cache[id]