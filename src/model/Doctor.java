package model;

public class Doctor {
    private int id;
    private String name;
    private String specialization;
    private int experience;
    private String email;
    private String password;
    private String availableSlots;

    public Doctor() {}

    public Doctor(int id, String name, String specialization, int experience, String email, String password, String availableSlots) {
        this.id = id;
        this.name = name;
        this.specialization = specialization;
        this.experience = experience;
        this.email = email;
        this.password = password;
        this.availableSlots = availableSlots;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getSpecialization() { return specialization; }
    public void setSpecialization(String specialization) { this.specialization = specialization; }
    public int getExperience() { return experience; }
    public void setExperience(int experience) { this.experience = experience; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getAvailableSlots() { return availableSlots; }
    public void setAvailableSlots(String availableSlots) { this.availableSlots = availableSlots; }
}
