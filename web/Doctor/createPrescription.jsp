<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Doctor | New Prescription</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            :root {
                --doctor-purple: #7c3aed;
                --bg-primary: #f8fafc;
                --text-main: #1e293b;
                --border-color: #e2e8f0;
                --primary-blue: #2563eb;
                --primary-blue-hover: #1d4ed8;
            }
            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
                font-family: 'Inter', sans-serif;
            }
            body {
                background: var(--bg-primary);
                color: var(--text-main);
                padding: 40px 24px;
            }
            .form-card {
                background: #ffffff;
                max-width: 600px;
                margin: 0 auto;
                padding: 32px;
                border: 1px solid var(--border-color);
                border-radius: 12px;
                box-shadow: 0 1px 3px rgba(0,0,0,0.05);
            }
            .form-title {
                font-size: 22px;
                font-weight: 700;
                margin-bottom: 24px;
            }
            .form-group {
                display: flex;
                flex-direction: column;
                gap: 8px;
                margin-bottom: 20px;
            }
            .form-group label {
                font-size: 13px;
                font-weight: 600;
            }
            .form-control {
                width: 100%;
                padding: 10px 14px;
                border: 1px solid var(--border-color);
                border-radius: 6px;
                font-size: 14px;
                outline: none;
            }
            .actions-row {
                display: flex;
                gap: 12px;
                justify-content: flex-end;
                margin-top: 28px;
            }
            .btn {
                padding: 10px 20px;
                border-radius: 6px;
                font-size: 14px;
                font-weight: 600;
                cursor: pointer;
                text-decoration: none;
                border: none;
            }
            .btn-cancel {
                background: #f1f5f9;
                color: #475569;
            }
            .btn-submit {
                background: var(--primary-blue);
                color: #ffffff;
            }
            .btn-submit:hover {
                background: var(--primary-blue-hover);
            }
        </style>
    </head>
    <body>

        <div class="form-card">
            <h2 class="form-title">Issue New Medical Prescription</h2>

            <form action="DoctorController" method="POST">
                <input type="hidden" name="action" value="submitNewPrescription">

                <div class="form-group">
                    <label for="userId">Patient Student ID</label>
                    <input type="text" id="userId" name="userId" class="form-control" placeholder="e.g., S44556" required>
                </div>

                <div class="form-group">
                    <label for="medicationId">Select Medication</label>
                    <select id="medicationId" name="medicationId" class="form-control" required>
                        <!-- Populate options dynamically from database or add statics -->
                        <option value="1">Cetirizine 10mg</option>
                        <option value="2">Amoxicillin 500mg</option>
                        <option value="3">Paracetamol 500mg</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="dosage">Dosage Instructions</label>
                    <input type="text" id="dosage" name="dosage" class="form-control" placeholder="e.g., Once daily after food" required>
                </div>

                <div class="form-group">
                    <label for="duration">Duration</label>
                    <input type="text" id="duration" name="duration" class="form-control" placeholder="e.g., 30 days" required>
                </div>

                <div class="actions-row">
                    <a href="DoctorController?view=prescriptions" class="btn btn-cancel">Cancel</a>
                    <button type="submit" class="btn btn-submit">Save Prescription</button>
                </div>
            </form>
        </div>

    </body>
</html>