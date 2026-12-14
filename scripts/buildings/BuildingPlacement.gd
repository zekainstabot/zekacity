
extends Reference

# ZekaCity - BuildingPlacement.gd
# Godot 3.6
# بررسی امکان ساخت ساختمان
# دسترسی به جاده مانع ساخت ساختمان نمی‌شود.


func can_place_building(
	building_id,
	origin,
	grid_size,
	placed_buildings,
	footprints,
	land_system,
	road_system,
	mountain_system = null,
	forest_system = null
):
	if (
		footprints == null
		or land_system == null
		or str(building_id).strip_edges() == ""
	):
		return false

	if not footprints.fits_inside_map(
		building_id,
		origin,
		grid_size
	):
		return false

	var new_tiles = footprints.get_occupied_tiles(
		building_id,
		origin
	)

	for tile in new_tiles:
		if not land_system.is_owned(tile):
			return false

		if road_system != null and road_system.has_road(tile):
			return false

		for building in placed_buildings:
			if typeof(building) != TYPE_DICTIONARY:
				continue

			var existing_id = str(building.get("id", ""))
			var existing_grid = building.get("grid", Vector2(-1, -1))
			var existing_tiles = footprints.get_occupied_tiles(
				existing_id,
				existing_grid
			)

			if tile in existing_tiles:
				return false

	return true


func get_placement_error(
	building_id,
	origin,
	grid_size,
	placed_buildings,
	footprints,
	land_system,
	road_system
):
	if (
		footprints == null
		or land_system == null
		or str(building_id).strip_edges() == ""
	):
		return "INVALID_INPUT"

	if not footprints.fits_inside_map(
		building_id,
		origin,
		grid_size
	):
		return "OUTSIDE_MAP"

	var new_tiles = footprints.get_occupied_tiles(
		building_id,
		origin
	)

	for tile in new_tiles:
		if not land_system.is_owned(tile):
			return "LAND_NOT_OWNED"

		if road_system != null and road_system.has_road(tile):
			return "ROAD_OCCUPIED"

		for building in placed_buildings:
			if typeof(building) != TYPE_DICTIONARY:
				continue

			var existing_id = str(building.get("id", ""))
			var existing_grid = building.get("grid", Vector2(-1, -1))
			var existing_tiles = footprints.get_occupied_tiles(
				existing_id,
				existing_grid
			)

			if tile in existing_tiles:
				return "BUILDING_OCCUPIED"

	# Terrain checks run after the common footprint, land, road, and overlap
	# checks to preserve the existing placement-error priority.
	for tile in new_tiles:
		if mountain_system != null and mountain_system.is_grid_blocked(tile):
			return "MOUNTAIN_OCCUPIED"

		if forest_system != null and forest_system.is_grid_blocked(tile):
			return "FOREST_OCCUPIED"

	return "OK"
