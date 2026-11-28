package com.barasteps.bara_health

import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeParseException

/** Calendar days as `yyyy-MM-dd` in the device's current zone (same as Dart's BaraDay). */
internal object Days {
    private val FORMAT: DateTimeFormatter = DateTimeFormatter.ISO_LOCAL_DATE

    fun zone(): ZoneId = ZoneId.systemDefault()

    fun today(zone: ZoneId = zone()): LocalDate = LocalDate.now(zone)

    fun format(date: LocalDate): String = date.format(FORMAT)

    fun parse(day: String): LocalDate =
        try {
            LocalDate.parse(day, FORMAT)
        } catch (e: DateTimeParseException) {
            throw BaraHealthFlutterError(ErrorCodes.BAD_DAY, "Not a yyyy-MM-dd day: $day", null)
        }

    /** Start of [date] in [zone]; handles DST (start may not be 00:00). */
    fun startOf(date: LocalDate, zone: ZoneId = zone()): Instant =
        date.atStartOfDay(zone).toInstant()

    fun endOf(date: LocalDate, zone: ZoneId = zone()): Instant =
        date.plusDays(1).atStartOfDay(zone).toInstant()
}

/** PlatformException codes; must match BaraHealthErrorCodes in Dart. */
internal object ErrorCodes {
    const val HEALTH_LOCKED = "healthLocked"
    const val UNAVAILABLE = "unavailable"
    const val NOT_AUTHORIZED = "notAuthorized"
    const val NO_ACTIVITY = "noActivity"
    const val BAD_DAY = "badDay"
}
