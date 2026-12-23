import csv
import random
import uuid
from datetime import datetime
from pathlib import Path

# Base directory
BASE_DIR = Path(__file__).resolve().parent

# Create directories
medical_dir = BASE_DIR / "medical"
report_dir = BASE_DIR / "report"

medical_dir.mkdir(exist_ok=True)
report_dir.mkdir(exist_ok=True)

# Current timestamp
timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")

# File names
medical_file = medical_dir / f"medical_data_{timestamp}.csv"
report_file = report_dir / f"report_data_{timestamp}.csv"

# Sample data
patient_names = [
    "Rahul", "Amit", "Priya", "Neha",
    "Manoj", "Rohit", "Anjali", "Simran"
]

departments = [
    "Cardiology", "Neurology",
    "Orthopedics", "General Medicine"
]

test_types = [
    "Blood Test", "X-Ray", "MRI",
    "CT Scan", "ECG"
]

# Generate medical data
medical_records = []

for i in range(10):
    medical_records.append({
        "patient_id": str(uuid.uuid4()),
        "patient_name": random.choice(patient_names),
        "age": random.randint(18, 80),
        "department": random.choice(departments),
        "visit_date": datetime.now().strftime("%Y-%m-%d"),
        "consultation_fee": random.randint(500, 3000)
    })

# Write medical CSV
with open(medical_file, "w", newline="") as file:
    writer = csv.DictWriter(
        file,
        fieldnames=medical_records[0].keys()
    )

    writer.writeheader()
    writer.writerows(medical_records)

# Generate report data
report_records = []

for patient in medical_records:
    report_records.append({
        "report_id": str(uuid.uuid4()),
        "patient_id": patient["patient_id"],
        "test_type": random.choice(test_types),
        "test_result": random.choice(
            ["Normal", "Abnormal", "Pending"]
        ),
        "report_date": datetime.now().strftime("%Y-%m-%d"),
        "test_cost": random.randint(300, 5000)
    })

# Write report CSV
with open(report_file, "w", newline="") as file:
    writer = csv.DictWriter(
        file,
        fieldnames=report_records[0].keys()
    )

    writer.writeheader()
    writer.writerows(report_records)

print("CSV files generated successfully!")
print(f"Medical file: {medical_file}")
print(f"Report file: {report_file}")
print("Total medical records: 10")
print("Total report records: 10")