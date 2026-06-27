package com.model;

public class Report {

    private int id;
    private String reportType;
    private String generatedBy;
    private String dateCreated;
    private String content;
    private String pdfFile; // Property to handle direct static file references

    public Report() {
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    // FIXED: Corrected the assignment assignment logic to eliminate compilation breaks
    public void setId(int id) {
        this.id = id;
    }

    public String getReportType() {
        return reportType;
    }

    public void setReportType(String reportType) {
        this.reportType = reportType;
    }

    public String getGeneratedBy() {
        return generatedBy;
    }

    public void setGeneratedBy(String generatedBy) {
        this.generatedBy = generatedBy;
    }

    public String getDateCreated() {
        return dateCreated;
    }

    public void setDateCreated(String dateCreated) {
        this.dateCreated = dateCreated;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getPdfFile() {
        return pdfFile;
    }

    public void setPdfFile(String pdfFile) {
        this.pdfFile = pdfFile;
    }
}
