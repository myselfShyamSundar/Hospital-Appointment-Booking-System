package dao;

import model.Appointment;
import util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class AppointmentDAO {

    public enum BookingResult { BOOKED, SLOT_TAKEN, INVALID_SLOT, DATABASE_ERROR }

    public List<String> getBookedTimes(int doctorId, Date date) throws SQLException {
        List<String> times = new ArrayList<>();
        String sql = "SELECT time FROM appointments WHERE doctor_id = ? AND date = ? AND status <> 'Cancelled'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, doctorId);
            stmt.setDate(2, date);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) times.add(rs.getString("time"));
            }
        }
        return times;
    }

    public BookingResult createBooking(Appointment appointment) {
        // Serialize bookings for the same doctor while checking and inserting.
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String slots;
                try (PreparedStatement stmt = conn.prepareStatement("SELECT available_slots FROM doctors WHERE id = ? FOR UPDATE")) {
                    stmt.setInt(1, appointment.getDoctorId());
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return BookingResult.INVALID_SLOT;
                        }
                        slots = rs.getString("available_slots");
                    }
                }
                boolean validSlot = false;
                if (slots != null) {
                    for (String slot : slots.split(",")) {
                        if (slot.trim().equals(appointment.getTime())) validSlot = true;
                    }
                }
                if (!validSlot) {
                    conn.rollback();
                    return BookingResult.INVALID_SLOT;
                }
                try (PreparedStatement stmt = conn.prepareStatement("SELECT id FROM appointments WHERE doctor_id = ? AND date = ? AND time = ? AND status <> 'Cancelled' FOR UPDATE")) {
                    stmt.setInt(1, appointment.getDoctorId());
                    stmt.setDate(2, appointment.getDate());
                    stmt.setString(3, appointment.getTime());
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (rs.next()) {
                            conn.rollback();
                            return BookingResult.SLOT_TAKEN;
                        }
                    }
                }
                try (PreparedStatement stmt = conn.prepareStatement("INSERT INTO appointments (patient_id, doctor_id, date, time, status, priority) VALUES (?, ?, ?, ?, ?, ?)")) {
                    stmt.setInt(1, appointment.getPatientId());
                    stmt.setInt(2, appointment.getDoctorId());
                    stmt.setDate(3, appointment.getDate());
                    stmt.setString(4, appointment.getTime());
                    stmt.setString(5, "Booked");
                    stmt.setString(6, appointment.getPriority());
                    stmt.executeUpdate();
                }
                conn.commit();
                return BookingResult.BOOKED;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException | RuntimeException e) {
            e.printStackTrace();
            return BookingResult.DATABASE_ERROR;
        }
    }

    public List<Appointment> getAppointmentsByPatient(int patientId) {
        List<Appointment> appointments = new ArrayList<>();
        String sql = "SELECT a.*, d.name AS doctor_name, d.specialization AS doctor_specialization " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.id " +
                     "WHERE a.patient_id = ? " +
                     "ORDER BY a.date DESC, a.time DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, patientId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Appointment appt = new Appointment();
                    appt.setId(rs.getInt("id"));
                    appt.setPatientId(rs.getInt("patient_id"));
                    appt.setDoctorId(rs.getInt("doctor_id"));
                    appt.setDate(rs.getDate("date"));
                    appt.setTime(rs.getString("time"));
                    appt.setStatus(rs.getString("status"));
                    appt.setPriority(rs.getString("priority"));
                    appt.setDoctorName(rs.getString("doctor_name"));
                    appt.setDoctorSpecialization(rs.getString("doctor_specialization"));
                    appt.setPrescription(rs.getString("prescription"));
                    appointments.add(appt);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return appointments;
    }

    public List<Appointment> getAppointmentsByDoctor(int doctorId) {
        List<Appointment> appointments = new ArrayList<>();
        String sql = "SELECT a.*, p.name AS patient_name, p.age AS patient_age, p.gender AS patient_gender, p.email AS patient_email " +
                     "FROM appointments a " +
                     "JOIN patients p ON a.patient_id = p.id " +
                     "WHERE a.doctor_id = ? " +
                     "ORDER BY FIELD(a.priority, 'High', 'Medium', 'Low'), a.date DESC, a.time DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, doctorId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Appointment appt = new Appointment();
                    appt.setId(rs.getInt("id"));
                    appt.setPatientId(rs.getInt("patient_id"));
                    appt.setDoctorId(rs.getInt("doctor_id"));
                    appt.setDate(rs.getDate("date"));
                    appt.setTime(rs.getString("time"));
                    appt.setStatus(rs.getString("status"));
                    appt.setPriority(rs.getString("priority"));
                    appt.setPatientName(rs.getString("patient_name"));
                    appt.setPatientAge(rs.getInt("patient_age"));
                    appt.setPatientGender(rs.getString("patient_gender"));
                    appt.setPatientEmail(rs.getString("patient_email"));
                    appt.setPrescription(rs.getString("prescription"));
                    appointments.add(appt);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return appointments;
    }

    public boolean updateAppointmentStatusAndPrescription(int appointmentId, int doctorId, String status, String prescription) {
        String sql = "UPDATE appointments SET status = ?, prescription = ? WHERE id = ? AND doctor_id = ? AND status IN ('Booked', 'Approved')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setString(2, prescription);
            stmt.setInt(3, appointmentId);
            stmt.setInt(4, doctorId);
            
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Appointment getAppointmentById(int appointmentId) {
        String sql = "SELECT a.*, d.name AS doctor_name, d.specialization AS doctor_specialization, " +
                     "p.name AS patient_name, p.age AS patient_age, p.gender AS patient_gender, p.email AS patient_email " +
                     "FROM appointments a " +
                     "JOIN doctors d ON a.doctor_id = d.id " +
                     "JOIN patients p ON a.patient_id = p.id " +
                     "WHERE a.id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, appointmentId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Appointment appt = new Appointment();
                    appt.setId(rs.getInt("id"));
                    appt.setPatientId(rs.getInt("patient_id"));
                    appt.setDoctorId(rs.getInt("doctor_id"));
                    appt.setDate(rs.getDate("date"));
                    appt.setTime(rs.getString("time"));
                    appt.setStatus(rs.getString("status"));
                    appt.setPriority(rs.getString("priority"));
                    appt.setPrescription(rs.getString("prescription"));
                    appt.setDoctorName(rs.getString("doctor_name"));
                    appt.setDoctorSpecialization(rs.getString("doctor_specialization"));
                    appt.setPatientName(rs.getString("patient_name"));
                    appt.setPatientAge(rs.getInt("patient_age"));
                    appt.setPatientGender(rs.getString("patient_gender"));
                    appt.setPatientEmail(rs.getString("patient_email"));
                    return appt;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean cancelAppointment(int appointmentId, int patientId) {
        String sql = "UPDATE appointments SET status = 'Cancelled' WHERE id = ? AND patient_id = ? AND status IN ('Booked', 'Approved')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, appointmentId);
            stmt.setInt(2, patientId);
            
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
