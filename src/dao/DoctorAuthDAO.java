package dao;

import model.Doctor;
import util.DBConnection;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DoctorAuthDAO {

    public Doctor authenticateDoctor(String email, String password) {
        String sql = "SELECT * FROM doctors WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, email);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("password");
                    // In a real app we'd use BCrypt.checkpw, but our seed data has plain 'doc123'. 
                    // To handle both smooth transition:
                    boolean passwordMatches = false;
                    if (storedHash.startsWith("$2a$")) {
                        passwordMatches = BCrypt.checkpw(password, storedHash);
                    } else {
                        passwordMatches = storedHash.equals(password);
                    }
                    
                    if (passwordMatches) {
                        Doctor doc = new Doctor();
                        doc.setId(rs.getInt("id"));
                        doc.setName(rs.getString("name"));
                        doc.setSpecialization(rs.getString("specialization"));
                        doc.setExperience(rs.getInt("experience"));
                        doc.setEmail(rs.getString("email"));
                        doc.setAvailableSlots(rs.getString("available_slots"));
                        return doc;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}
