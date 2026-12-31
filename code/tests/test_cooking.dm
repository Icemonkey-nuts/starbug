/datum/cooking/recipe/test_soylent
	container_type = /obj/item/reagent_containers/cooking/pot
	product_type = /obj/item/food/soylentgreen
	steps = list(
		PCWJ_ADD_ITEM(/obj/item/food/meat/human),
		PCWJ_ADD_ITEM(/obj/item/food/meat/human),
		PCWJ_ADD_REAGENT("water", 10),
		PCWJ_USE_STOVE(J_MED, 1 SECONDS),
	)
	appear_in_default_catalog = FALSE

/datum/game_test/room_test/cooking/Run()
	var/datum/test_puppeteer/player = new(src)
	player.puppet.name = "Player"

	// Burger
	var/obj/structure/table/table = player.spawn_obj_nearby(__IMPLIED_TYPE__, SOUTH)
	var/obj/item/reagent_containers/cooking/board/board = player.spawn_obj_nearby(__IMPLIED_TYPE__, SOUTH)
	player.spawn_obj_in_hand(/obj/item/food/bun)
	player.click_on(board)
	TEST_ASSERT_LAST_CHATLOG(player, "You add the bun")
	player.spawn_obj_in_hand(/obj/item/food/meat/patty)
	player.click_on(board)
	TEST_ASSERT_LAST_CHATLOG(player, "You add the patty")
	player.spawn_obj_in_hand(/obj/item/food/grown/lettuce)
	player.click_on(board)
	TEST_ASSERT_LAST_CHATLOG(player, "You finish cooking with the cutting board")
	player.alt_click_on(board)
	TEST_ASSERT(locate(/obj/item/food/burger) in get_turf(board), "could not find completed burger")

	// Soylent
	var/obj/machinery/cooking/stovetop/stove = player.spawn_obj_nearby(__IMPLIED_TYPE__, EAST)
	var/obj/item/reagent_containers/cooking/pot/pot = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	player.click_on(table)
	var/obj/item/food/meat/human/meat = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	player.click_on(pot)
	TEST_ASSERT_LAST_CHATLOG(player, "You add [meat]")
	player.spawn_obj_in_hand(/obj/item/food/meat/human)
	player.click_on(pot)
	var/obj/item/reagent_containers/glass/beaker/beaker = player.spawn_obj_in_hand(__IMPLIED_TYPE__)
	beaker.reagents.add_reagent("water", 10)
	player.click_on(pot)
	player.put_away(beaker)
	player.click_on(pot)
	player.click_on(stove, "icon-x=18&icon-y=18")
	var/surface_idx = stove.clickpos_to_surface(list("icon-x" = 18, "icon-y" = 18))
	var/datum/cooking_surface/surface = stove.surfaces[surface_idx]
	surface.temperature = J_MED
	surface.turn_on(player.puppet)
	var/attempt_count = 10
	while(attempt_count)
		sleep(1 SECONDS)
		if(locate(/obj/item/food/soylentgreen) in pot)
			surface.turn_off(player.puppet)
			return
		attempt_count--

	TEST_FAIL("could not find complete soylent after 10 attempts")

/// Bananas hold potassium and watermelons hold water, which explode when they meet.
/datum/game_test/room_test/fruit_salads/Run()
	var/list/melon_bowl = list(
		/obj/item/food/grown/watermelon,
		/obj/item/food/grown/apple,
		/obj/item/food/grown/ambrosia/vulgaris,
		/obj/item/food/grown/banana,
		/obj/item/food/grown/citrus/orange,
		/obj/item/food/grown/citrus/lemon,
	)
	var/list/jungle_salad = list(
		/obj/item/food/sliced/watermelon,
		/obj/item/food/sliced/watermelon,
		/obj/item/food/grown/apple,
		/obj/item/food/grown/grapes,
		/obj/item/food/grown/banana,
		/obj/item/food/grown/banana,
	)
	check_salad(melon_bowl, /obj/item/food/salad/melonfruitbowl)
	check_salad(jungle_salad, /obj/item/food/salad/jungle)

	// Potassium that somebody pours in themselves still counts.
	var/datum/test_puppeteer/prankster = new(src)
	make_salad(prankster, melon_bowl, /obj/item/food/salad/melonfruitbowl, extra_potassium = 5)
	TEST_ASSERT_ANY_CHATLOG(prankster, "The solution violently explodes.")

	var/datum/test_puppeteer/chemist = new(src)
	var/obj/item/reagent_containers/glass/beaker/beaker = chemist.spawn_obj_in_hand(__IMPLIED_TYPE__)
	beaker.reagents.add_reagent("potassium", 5)
	beaker.reagents.add_reagent("water", 5)
	TEST_ASSERT_ANY_CHATLOG(chemist, "The solution violently explodes.")

/datum/game_test/room_test/fruit_salads/proc/check_salad(list/ingredients, salad_type)
	var/datum/test_puppeteer/cook = new(src)
	var/obj/item/food/salad/salad = make_salad(cook, ingredients, salad_type)
	TEST_ASSERT_NOTNULL(salad, "could not find completed [salad_type]")
	TEST_ASSERT_NOT(cook.any_chatlog_has_text("The solution violently explodes."), "[salad_type] exploded")
	TEST_ASSERT(salad.reagents.has_reagent("water"), "[salad_type] lost the melon's water")
	TEST_ASSERT(salad.reagents.has_reagent("banana"), "[salad_type] lost the banana's juice")
	TEST_ASSERT_NOT(salad.reagents.has_reagent("potassium"), "[salad_type] has potassium in it")

/datum/game_test/room_test/fruit_salads/proc/make_salad(datum/test_puppeteer/cook, list/ingredients, salad_type, extra_potassium = 0)
	var/obj/item/reagent_containers/cooking/bowl/bowl = cook.spawn_obj_nearby(__IMPLIED_TYPE__, SOUTH)
	if(extra_potassium)
		bowl.reagents.add_reagent("potassium", extra_potassium)
	for(var/ingredient_type in ingredients)
		var/obj/item/food/ingredient = cook.spawn_obj_in_hand(ingredient_type)
		if(istype(ingredient, /obj/item/food/sliced/watermelon))
			// What a slice of a well grown melon holds. One that's spawned in is dry.
			ingredient.reagents.add_reagent("water", 2)
		if(istype(ingredient, /obj/item/food/grown/banana) && !ingredient.reagents.has_reagent("potassium"))
			TEST_FAIL("a banana should have potassium in it")
		cook.click_on(bowl)
	return locate(salad_type) in bowl
