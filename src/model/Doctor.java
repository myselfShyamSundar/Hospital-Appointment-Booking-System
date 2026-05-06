package model;

public class Doctor {
    private int id;
    private String name;
    private String specialization;
    private int experience;
    private String availableSlots;

    public Doctor() {}

    public Doctor(int id, String name, String specialization, int experience, String availableSlots) {
        this.id = id;
        this.name = name;
        this.specialization = specialization;
        this.experience = experience;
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
    public String getAvailableSlots() { return availableSlots; }
    public void setAvailableSlots(String availableSlots) { this.availableSlots = availableSlots; }
}
