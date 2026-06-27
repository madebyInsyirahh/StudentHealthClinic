package com.model;

public class Prescription {

    private int id;
    private String doctorId;
    private String patientName;
    private String medicationName;
    private String dosage;
    private String duration;
    private String datePrescribed;
    private String status;

    public Prescription() {
    }

    public Prescription(int id, String doctorId, String patientName,
            String medicationName, String dosage,
            String duration, String datePrescribed,
            String status) {

        this.id = id;
        this.doctorId = doctorId;
        this.patientName = patientName;
        this.medicationName = medicationName;
        this.dosage = dosage;
        this.duration = duration;
        this.datePrescribed = datePrescribed;
        this.status = status;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getDoctorId() {
        return doctorId;
    }

    public void setDoctorId(String doctorId) {
        this.doctorId = doctorId;
    }

    public String getPatientName() {
        return patientName;
    }

    public void setPatientName(String patientName) {
        this.patientName = patientName;
    }

    public String getMedicationName() {
        return medicationName;
    }

    public void setMedicationName(String medicationName) {
        this.medicationName = medicationName;
    }

    public String getDosage() {
        return dosage;
    }

    public void setDosage(String dosage) {
        this.dosage = dosage;
    }

    public String getDuration() {
        return duration;
    }

    public void setDuration(String duration) {
        this.duration = duration;
    }

    public String getDatePrescribed() {
        return datePrescribed;
    }

    public void setDatePrescribed(String datePrescribed) {
        this.datePrescribed = datePrescribed;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
