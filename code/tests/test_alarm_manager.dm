/area/game_test/alarm_room
	name = "Alarm Test Room"
	there_can_be_many = TRUE

/// Alerts are filed by room name, and more than one room can have the same name.
/datum/game_test/room_test/alarm_manager
	/// The turfs that were moved into a room of their own, and the area each one came from.
	var/list/borrowed_turfs = list()
	var/datum/test_puppeteer/player

/datum/game_test/room_test/alarm_manager/Run()
	player = new(src, /mob/living/carbon/human, bottom_left.loc)
	var/turf/left_turf = make_room(EAST)
	var/obj/machinery/firealarm/left_fire = allocate(/obj/machinery/firealarm, left_turf)
	var/obj/machinery/alarm/left_air_one = allocate(/obj/machinery/alarm, left_turf)
	var/obj/machinery/alarm/left_air_two = allocate(/obj/machinery/alarm, left_turf)
	var/turf/right_turf = make_room(NORTH)
	var/obj/machinery/firealarm/right_fire = allocate(/obj/machinery/firealarm, right_turf)
	var/obj/machinery/alarm/right_air = allocate(/obj/machinery/alarm, right_turf)

	// The box that ends an alert needn't be the one that raised it.
	left_fire.alarm()
	TEST_ASSERT(is_listed("Fire"), "a fire alarm didn't raise a fire alert")
	press(left_air_one, "set_fire_alarm")
	if(is_listed("Fire"))
		TEST_FAIL("a fire alert stayed after an air alarm in the room reset it")
	press(left_air_one, "set_fire_alarm")
	TEST_ASSERT(is_listed("Fire"), "an air alarm didn't raise a fire alert")
	left_fire.reset()
	if(is_listed("Fire"))
		TEST_FAIL("a fire alert stayed after a fire alarm in the room reset it")
	press(left_air_one, "atmos_alarm")
	TEST_ASSERT(is_listed("Atmosphere"), "an air alarm didn't raise an air alert")
	press(left_air_two, "atmos_reset")
	if(is_listed("Atmosphere"))
		TEST_FAIL("an air alert stayed after another air alarm in the room reset it")

	// A reset leaves the other room of the same name alone.
	left_fire.alarm()
	right_fire.alarm()
	left_fire.reset()
	TEST_ASSERT(is_listed("Fire"), "resetting one room's fire alert cleared the other's")
	right_fire.reset()
	TEST_ASSERT_NOT(is_listed("Fire"), "a fire alert stayed after both rooms were reset")
	press(left_air_one, "atmos_alarm")
	press(right_air, "atmos_alarm")
	press(left_air_one, "atmos_reset")
	TEST_ASSERT(is_listed("Atmosphere"), "resetting one room's air alert cleared the other's")
	press(right_air, "atmos_reset")
	TEST_ASSERT_NOT(is_listed("Atmosphere"), "an air alert stayed after both rooms were reset")

	// Even when the alarm that raised it has burnt out.
	left_fire.alarm()
	right_fire.alarm()
	qdel(right_fire)
	left_fire.reset()
	TEST_ASSERT(is_listed("Fire"), "resetting one room cleared the other's after its alarm was destroyed")
	press(right_air, "set_fire_alarm")
	TEST_ASSERT_NOT(is_listed("Fire"), "a fire alert stayed because the alarm that raised it was destroyed")

	// Every other kind of alert only clears the box it came from.
	var/area/left_room = get_area(left_turf)
	for(var/class in list("Power", "Burglar", "Motion", "Tracking"))
		GLOB.alarm_manager.trigger_alarm(class, left_room, list(), left_air_one)
		GLOB.alarm_manager.trigger_alarm(class, left_room, list(), left_air_two)
		GLOB.alarm_manager.cancel_alarm(class, left_room, left_air_one)
		TEST_ASSERT(is_listed(class), "[class] alert from one box was cleared by another")
		GLOB.alarm_manager.cancel_alarm(class, left_room, left_air_two)
		TEST_ASSERT_NOT(is_listed(class), "[class] alert stayed after both of its boxes cleared it")

/datum/game_test/room_test/alarm_manager/Destroy()
	. = ..()
	for(var/turf/borrowed_turf as anything in borrowed_turfs)
		var/area/home = borrowed_turfs[borrowed_turf]
		home.contents += borrowed_turf

/// Turns the turf on this side of the player into a room of its own.
/datum/game_test/room_test/alarm_manager/proc/make_room(direction)
	var/turf/room_turf = get_step(player.puppet, direction)
	borrowed_turfs[room_turf] = get_area(room_turf)
	var/area/game_test/alarm_room/room = new()
	room.contents += room_turf
	return room_turf

/// Presses a button in an air alarm's window.
/datum/game_test/room_test/alarm_manager/proc/press(obj/machinery/alarm/air_alarm, button)
	air_alarm.ui_act(button, list(), new /datum/tgui(player.puppet, air_alarm, "AirAlarm"))

/datum/game_test/room_test/alarm_manager/proc/is_listed(class)
	return ("Alarm Test Room" in GLOB.alarm_manager.alarms[class])
