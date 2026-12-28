package servlet;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Arrays;
import java.util.Locale;

final class BookingRules {
    private static final DateTimeFormatter TIME =
            DateTimeFormatter.ofPattern("h:mm a", Locale.US);

    static boolean validPriority(String priority) {
        return Arrays.asList("Low", "Medium", "High").contains(priority);
    }

    static boolean availableSlot(String slots, String time, LocalDate date, LocalDateTime now) {
        if (slots == null || time == null || date == null || date.isBefore(now.toLocalDate())) return false;
        boolean listed = Arrays.stream(slots.split(",")).map(String::trim).anyMatch(time::equals);
        if (!listed) return false;
        try {
            LocalTime parsed = LocalTime.parse(time, TIME);
            return LocalDateTime.of(date, parsed).isAfter(now);
        } catch (DateTimeParseException e) {
            return false;
        }
    }
}
