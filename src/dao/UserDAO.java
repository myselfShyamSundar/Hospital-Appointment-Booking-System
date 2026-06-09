package dao;

import model.Patient;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UserDAO {

    public boolean registerPatient(Patient patient) {
        String sql = "INSERT INTO patients (name, age, gender, email, password) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, patient.getName());
            stmt.setInt(2, patient.getAge());
            stmt.setString(3, patient.getGender());
            stmt.setString(4, patient.getEmail());
            
            // Hash password
            String hashedPassword = org.mindrot.jbcrypt.BCrypt.hashpw(patient.getPassword(), org.mindrot.jbcrypt.BCrypt.gensalt());
            stmt.setString(5, hashedPassword);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public Patient authenticatePatient(String email, String password) {
        String sql = "SELECT * FROM patients WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, email);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("password");
                    boolean passwordMatches = false;
                    
                    // Support legacy plain text passwords from seed data
                    if (storedHash.startsWith("$2a$")) {
                        passwordMatches = org.mindrot.jbcrypt.BCrypt.checkpw(password, storedHash);
                    } else {
                        passwordMatches = storedHash.equals(password);
                    }
                    
                    if (passwordMatches) {
                        Patient patient = new Patient();
                        patient.setId(rs.getInt("id"));
                        patient.setName(rs.getString("name"));
                        patient.setAge(rs.getInt("age"));
                        patient.setGender(rs.getString("gender"));
                        patient.setEmail(rs.getString("email"));
                        return patient;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}
