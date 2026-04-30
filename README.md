# Defect Detection App

Mobile app that detects building defects (crack, water damage, paint peeling, rust) using a MobileNetV3 classifier with Grad-CAM visualization.

**Stack:** Flutter (frontend) · FastAPI + SQLite (backend) · PyTorch MobileNetV3 (ML)

---

## Backend Setup

**Requirements:** Python 3.10+

```bash
cd backend
python -m venv venv

# Windows
venv\Scripts\activate
# Mac / Linux
source venv/bin/activate

pip install -r requirements.txt
uvicorn main:app --reload
```

The API starts at `http://127.0.0.1:8000`.  
Swagger docs: `http://127.0.0.1:8000/docs`

---

## Frontend Setup

**Requirements:** Flutter 3.11+

Before running, open `frontend/lib/services/api_service.dart` and update the base URL to the IP of the machine running the backend:

```dart
static const String baseUrl = 'http://<BACKEND_MACHINE_IP>:8000';
```

Then:

```bash
cd frontend
flutter pub get
flutter run
```

---

## Project Structure

```
backend/    FastAPI REST API (auth, admin, predict, chat)
frontend/   Flutter mobile app
model/      Trained MobileNetV3 weights (mobilenetv3_defect_4class.pt)
```
