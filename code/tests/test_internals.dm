/// What somebody breathes when they have an air tank open.
/datum/game_test/room_test/internals
	var/datum/test_puppeteer/player

/datum/game_test/room_test/internals/Run()
	player = new(src)
	var/mob/living/carbon/human/puppet = player.puppet
	var/obj/item/clothing/mask/breath/mask = new(puppet)
	puppet.equip_to_slot_or_del(mask, ITEM_SLOT_MASK)
	TEST_ASSERT_NOT(chokes(), "choked on good air with no tank open")

	var/obj/item/tank/internals/emergency_oxygen/empty/empty_tank = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	empty_tank.toggle_internals(puppet)
	TEST_ASSERT_EQUAL(puppet.internal, empty_tank, "couldn't open an empty tank")
	TEST_ASSERT(chokes(), "an empty tank gave out the room's air")

	// Every way of stopping using the tank puts them back on the room's air.
	empty_tank.toggle_internals(puppet)
	TEST_ASSERT_NOT(chokes(), "choked after closing an empty tank")
	empty_tank.toggle_internals(puppet)
	puppet.drop_item_to_ground(mask)
	TEST_ASSERT_NOT(chokes(), "choked after taking the mask off")
	puppet.equip_to_slot_if_possible(mask, ITEM_SLOT_MASK)
	empty_tank.toggle_internals(puppet)
	TEST_ASSERT(chokes(), "an empty tank gave out the room's air the second time")
	puppet.drop_item_to_ground(empty_tank)
	TEST_ASSERT_NOT(chokes(), "choked after dropping an empty tank")

	var/obj/item/tank/internals/emergency_oxygen/full_tank = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	var/oxygen_before = full_tank.air_contents.oxygen()
	full_tank.toggle_internals(puppet)
	TEST_ASSERT_NOT(chokes(), "choked on a full tank")
	TEST_ASSERT(full_tank.air_contents.oxygen() < oxygen_before, "didn't breathe from a full tank")

	// These two still have gas in them, and give none out.
	full_tank.distribute_pressure = 0
	TEST_ASSERT_NOT(chokes(), "choked on a full tank with its release pressure at 0")
	player.put_away(full_tank)
	var/obj/item/tank/jetpack/carbondioxide/jetpack = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	jetpack.toggle_internals(puppet)
	TEST_ASSERT_EQUAL(puppet.internal, jetpack, "couldn't open a carbon dioxide jetpack")
	TEST_ASSERT_NOT(chokes(), "choked on a carbon dioxide jetpack")

/// Takes one breath in a room of good air, and says whether they choked on it.
/datum/game_test/room_test/internals/proc/chokes()
	var/datum/gas_mixture/room_air = new()
	room_air.set_oxygen(MOLES_O2STANDARD)
	room_air.set_nitrogen(MOLES_N2STANDARD)
	room_air.set_temperature(T20C)
	player.puppet.breathe(room_air)
	return ("not_enough_oxy" in player.puppet.alerts)
