GLOBAL_DATUM_INIT(alarm_manager, /datum/alarm_manager, new())

/datum/alarm_manager
	var/list/alarms = list(
		"Motion" = list(),
		"Fire" = list(),
		"Atmosphere" = list(),
		"Power" = list(),
		"Burglar" = list(),
		"Tracking" = list()
	)

/**
 *Adds an alarm to the alarm managers list
 *
 * - Arguments:
 * * class - what class should this alert go to, eg. Power, Fire, ...
 * * A - area where this alert is happening
 * * O - a list of cameras at the area of the alarm
 * * alarmsource - source of the alarm, eg. APC, air alarm, ...
 */
/datum/alarm_manager/proc/trigger_alarm(class, area/A, list/O, obj/alarmsource)
	var/list/L = alarms[class]
	for(var/I in L)
		if(I == A.name)
			var/list/alarm = L[I]
			var/list/sources = alarm[3]
			sources[alarmsource.UID()] = A
			return TRUE
	var/list/new_sources = list()
	new_sources[alarmsource.UID()] = A
	L[A.name] = list(get_area_name(A, TRUE), O, new_sources)
	SEND_SIGNAL(GLOB.alarm_manager, COMSIG_TRIGGERED_ALARM, class, A, O, alarmsource)
	return TRUE

/datum/alarm_manager/proc/cancel_alarm(class, area/A, obj/origin)
	var/list/L = alarms[class]
	var/cleared = FALSE
	for(var/I in L)
		if(I == A.name)
			var/list/alarm = L[I]
			var/list/srcs  = alarm[3]
			srcs -= origin.UID()
			// A fire or air reset covers the whole room, so forget every alarm that raised it from in there
			if(class == "Fire" || class == "Atmosphere")
				for(var/source_uid in srcs)
					if(srcs[source_uid] == A)
						srcs -= source_uid
			if(!length(srcs))
				cleared = TRUE
				L -= I

	SEND_SIGNAL(GLOB.alarm_manager, COMSIG_CANCELLED_ALARM, class, A, origin, cleared)
