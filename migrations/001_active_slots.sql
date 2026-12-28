-- Back up the database and resolve duplicates and NULL slot fields before applying.
-- Inspect duplicates using the following query.
-- SELECT doctor_id, date, time, COUNT(*) FROM appointments
-- WHERE status <> 'Cancelled' GROUP BY doctor_id, date, time HAVING COUNT(*) > 1;
ALTER TABLE appointments
    MODIFY patient_id INT NOT NULL,
    MODIFY doctor_id INT NOT NULL,
    MODIFY date DATE NOT NULL,
    MODIFY time VARCHAR(20) NOT NULL,
    MODIFY status VARCHAR(20) NOT NULL,
    ADD COLUMN active_slot TINYINT GENERATED ALWAYS AS
        (CASE WHEN status = 'Cancelled' THEN NULL ELSE 1 END) STORED,
    ADD UNIQUE KEY uq_active_slot (doctor_id, date, time, active_slot);
