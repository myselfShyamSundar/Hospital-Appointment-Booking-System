package servlet;

import org.junit.Test;
import java.time.LocalDate;
import java.time.LocalDateTime;
import static org.junit.Assert.*;

public class BookingRulesTest {
    private final LocalDateTime now = LocalDateTime.of(2026, 1, 10, 10, 0);

    @Test public void validatesPriority() {
        assertTrue(BookingRules.validPriority("High"));
        assertFalse(BookingRules.validPriority("Unknown"));
        assertFalse(BookingRules.validPriority(null));
    }

    @Test public void checksListedFutureSlots() {
        LocalDate today = now.toLocalDate();
        assertTrue(BookingRules.availableSlot("10:00 AM, 11:00 AM", "11:00 AM", today, now));
        assertFalse(BookingRules.availableSlot("10:00 AM, 11:00 AM", "10:00 AM", today, now));
        assertFalse(BookingRules.availableSlot("11:00 AM", "12:00 PM", today, now));
        assertFalse(BookingRules.availableSlot("invalid", "invalid", today, now));
        assertFalse(BookingRules.availableSlot("11:00 AM", "11:00 AM", today.minusDays(1), now));
    }
}
