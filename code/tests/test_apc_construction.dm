/datum/game_test/test_apc_construction/Run()
	var/datum/test_puppeteer/player = new(src)
	var/turf/wall = player.change_turf_nearby(/turf/simulated/wall, NORTH)
	// Allow APC construction.
	var/area/test_area = get_area(player.puppet)
	test_area.requires_power = TRUE
	// First we build the APC
	var/obj/crowbar = player.spawn_obj_in_hand(/obj/item/crowbar)
	var/player_floor = player.puppet.loc
	player.click_on(player_floor)
	player.put_away(crowbar)
	player.spawn_obj_in_hand(/obj/item/mounted/frame/apc_frame)
	player.click_on(wall)
	var/obj/machinery/power/apc/apc_frame = player.find_nearby(/obj/machinery/power/apc)
	// Make this not take 5 billion years.
	apc_frame.apc_frame_welding_time = 0
	apc_frame.apc_terminal_wiring_time = 0

	var/obj/the_electronics = player.spawn_obj_in_hand(/obj/item/apc_electronics/)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You install [the_electronics] into [apc_frame].")
	player.spawn_obj_in_hand(/obj/item/stack/cable_coil/ten)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You add cables to [apc_frame].")
	var/obj/the_cell = player.spawn_obj_in_hand(/obj/item/stock_parts/cell)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You insert [the_cell] into [apc_frame]")
	player.retrieve(crowbar)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You close the cover of [apc_frame].")

	// Now we dismantle it again.
	apc_frame.cover_locked = FALSE
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You open the cover of [apc_frame].")
	player.put_away(crowbar)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You remove [the_cell].")
	player.put_away(the_cell)
	var/obj/wirecutters = player.spawn_fast_tool(/obj/item/wirecutters)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You cut the cables and dismantle the power terminal.")
	player.put_away(wirecutters)
	player.retrieve(crowbar)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You remove the APC electronics.")
	player.put_away(crowbar)
	var/obj/welder = player.spawn_obj_in_hand(/obj/item/weldingtool)
	player.click_on(welder)
	player.click_on(apc_frame)
	TEST_ASSERT_LAST_CHATLOG(player, "You cut the APC frame from the wall.")
	test_area.requires_power = FALSE

/// Damage to a floor doesn't cut the wire under it, so an APC there has to stay connected.
/datum/game_test/room_test/apc_damaged_floor/Run()
	check_floor(EAST, "cracked")
	check_floor(NORTH, "burnt")

/datum/game_test/room_test/apc_damaged_floor/proc/check_floor(direction, damage)
	var/datum/test_puppeteer/player = new(src, /mob/living/carbon/human, bottom_left.loc)
	var/turf/simulated/floor/floor = player.change_turf_nearby(/turf/simulated/floor/plating, direction)
	var/obj/machinery/power/apc/apc = allocate(/obj/machinery/power/apc, floor)
	var/obj/structure/grille/grille = allocate(/obj/structure/grille, floor)
	var/obj/item/stack/cable_coil/coil = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	var/obj/structure/cable/knot = coil.place_turf(floor, player.puppet, EAST)

	TEST_ASSERT_NOTNULL(apc.terminal.powernet, "an APC on a good floor isn't connected to its wire")
	knot.powernet.available_power = 10000
	TEST_ASSERT(grille.shock(player.puppet, 100), "a grille on a good floor with a live wire doesn't shock")
	player.rejuvenate()

	if(damage == "burnt")
		floor.burn_tile()
	else
		floor.break_tile()
	// Cutting or laying wire anywhere on a network rebuilds all of it.
	propagate_network(knot, new /datum/regional_powernet())
	TEST_ASSERT_NOTNULL(apc.terminal.powernet, "an APC on a [damage] floor isn't connected to its wire")
	TEST_ASSERT_EQUAL(apc.terminal.powernet, knot.powernet, "an APC on a [damage] floor is connected to something else")

	knot.powernet.available_power = 10000
	TEST_ASSERT_NOT(grille.shock(player.puppet, 100), "a grille on a [damage] floor shocks")
	TEST_ASSERT_NULL(coil.place_turf(floor, player.puppet, WEST), "new wire can be laid on a [damage] floor")

	knot.powernet.available_power = 0
	qdel(grille)
	player.put_away(coil)
	player.spawn_fast_tool(/obj/item/wirecutters)
	player.click_on(knot)
	TEST_ASSERT(QDELETED(knot), "the wire on a [damage] floor wasn't cut")
	TEST_ASSERT_NULL(apc.terminal.powernet, "an APC on a [damage] floor is still connected after its wire was cut")
