# Expense Tracker - Complete Setup and Run Guide

## 📋 Project Overview

This is a complete expense tracking application with:
- **Backend**: Python Flask REST API with file-based data storage
- **Frontend**: Flutter mobile app for iOS and Android
- **Communication**: HTTP-based API between frontend and backend

### Project Structure
```
Expense/
├── backend/
│   ├── app.py           # Flask backend (all API endpoints)
│   └── data.txt         # File-based data storage
└── app/
    ├── lib/
    │   └── main.dart    # Flutter UI and API client (single file)
    ├── pubspec.yaml     # Flutter dependencies
    └── android/
        └── app/
            ├── AndroidManifest.xml  # Android permissions
            └── src/main/res/xml/
                └── network_security_config.xml  # Allow HTTP traffic
```

---

## 🚀 BACKEND SETUP (Python Flask)

### Prerequisites
- **Python 3.7+** installed
- pip package manager

### Step 1: Install Flask and Required Packages

Open PowerShell/Terminal and navigate to the project directory:

```powershell
cd C:\Expense\backend
```

Install Flask and Flask-CORS:

```powershell
pip install flask flask-cors
```

**What these packages do:**
- `flask` - Web framework for building the REST API
- `flask-cors` - Handles Cross-Origin Resource Sharing (allows Flutter to talk to Python server)

### Step 2: Run the Flask Server

```powershell
python app.py
```

**Expected Output:**
```
Starting Expense Tracker Flask Server...
Server running on http://0.0.0.0:5000
Endpoints:
  POST /set_budget
  POST /add_expense
  POST /reset_budget
  GET /get_all
 * Running on http://0.0.0.0:5000
 * Debug mode: on
```

### Step 3: Test Backend Endpoints (Optional)

Keep the Flask server running and open a NEW PowerShell/Terminal:

```powershell
# Test setting budget
curl -X POST http://localhost:5000/set_budget -H "Content-Type: application/json" -d '{"budget": 1000}'

# Test adding expense
curl -X POST http://localhost:5000/add_expense -H "Content-Type: application/json" -d '{"amount": 50, "category": "Food"}'

# Test getting all data
curl -X GET http://localhost:5000/get_all
```

**Data Storage:**
- All data is stored in `backend/data.txt`
- Format: First line has `BUDGET=number`, then each expense as `amount,category`
- The server creates/manages this file automatically

### Backend API Endpoints Reference

| Endpoint | Method | Input | Output |
|----------|--------|-------|--------|
| `/set_budget` | POST | `{"budget": number}` | Budget updated response |
| `/add_expense` | POST | `{"amount": number, "category": "string"}` | Expense added + remaining budget |
| `/reset_budget` | POST | None | All data cleared |
| `/get_all` | GET | None | Current budget, all expenses, calculations |

---

## 📱 FRONTEND SETUP (Flutter)

### Prerequisites
- **Flutter SDK** installed (https://flutter.dev/docs/get-started/install)
- **Android SDK** (for Android development)
- **Visual Studio Code** or **Android Studio**
- An Android emulator or physical device

### Step 1: Verify Flutter Installation

```powershell
flutter --version
```

### Step 2: Create Flutter Project Structure

The Flutter project already exists in `c:\Expense\app\`. Navigate to it:

```powershell
cd C:\Expense\app
```

### Step 3: Get Flutter Dependencies

```powershell
flutter pub get
```

This installs the `http` package specified in `pubspec.yaml`.

### Step 4: Configure Android for HTTP Traffic

Make sure the file `android/app/src/main/res/xml/network_security_config.xml` exists.

Also, update `android/app/AndroidManifest.xml` to reference this config. Find the `<application>` tag and add:

```xml
android:networkSecurityConfig="@xml/network_security_config"
```

So the `<application>` tag looks like:
```xml
<application
    android:label="Expense Tracker"
    android:name="${applicationName}"
    android:icon="@mipmap/ic_launcher"
    android:networkSecurityConfig="@xml/network_security_config">
```

### Step 5: Connect Android Device or Start Emulator

**Option A: Using Android Emulator**

1. Open Android Studio
2. Click "AVD Manager"
3. Select an emulator and click "Play"
4. Wait for emulator to fully load (shows home screen)

**Option B: Using Physical Android Device**

1. Enable Developer Mode: Settings → About Phone → tap Build Number 7 times
2. Enable USB Debugging: Settings → Developer Options → USB Debugging
3. Connect via USB
4. Allow computer access when prompted on device

### Step 6: Verify Device Connection

```powershell
flutter devices
```

You should see your emulator or device listed.

### Step 7: Update API URL in main.dart (IMPORTANT)

**For Android Emulator:**
- Use `http://10.0.2.2:5000`
- This special URL points to the host machine (your computer)

**For Physical Device:**
- Find your computer's local IP: `ipconfig` in PowerShell, look for "IPv4 Address"
- Example: `http://192.168.1.100:5000`
- Update the `baseUrl` variable in `main.dart` line 47

**Step to update:**
1. Open `app/lib/main.dart`
2. Find line: `static const String baseUrl = 'http://10.0.2.2:5000';`
3. Change if needed based on your setup
4. Save the file

### Step 8: Run Flutter App

```powershell
cd C:\Expense\app
flutter run
```

**First run might take 2-3 minutes** - it's compiling the app

**Expected Output:**
```
Launching lib\main.dart on [device name] in debug mode...
...
✓ Built build/app/outputs/flutter-apk/app-debug.apk.
√ Connected to device
```

The app should open on your device/emulator.

---

## ✅ TESTING THE COMPLETE WORKFLOW

### Test Scenario 1: Set Budget and Add Expense

1. **Backend:** Flask server running in PowerShell (port 5000)
2. **Frontend:** Flutter app running on emulator/device
3. **In Flutter App:**
   - Enter budget amount: `2000`
   - Click "Set Budget"
   - Should see: "Budget set to $2000.00" ✓
   - Summary card shows: Budget: $2000.00, Spent: $0.00, Remaining: $2000.00

### Test Scenario 2: Add Expense

1. **In Flutter App:**
   - Expense Amount: `150`
   - Category: `Groceries`
   - Click "Add Expense"
   - Should see: "Expense added! Remaining: $1850.00" ✓
   - Recent Expenses list shows: "Groceries $150.00"
   - "Spent" increases to $150.00

### Test Scenario 3: Budget Warning

1. **In Flutter App:**
   - Set Budget: `200`
   - Add Expense: `150` (Groceries)
   - Add Expense: `75` (Transport)
   - Should see: "⚠️ Budget Exceeded!" warning ✓
   - Remaining: -$25.00

### Test Scenario 4: Reset Data

1. **In Flutter App:**
   - Click "Reset All Data"
   - Click "Reset" in confirmation dialog
   - Everything should be cleared
   - Budget: $0.00, Spent: $0.00, Remaining: $0.00 ✓

---

## 🔧 TROUBLESHOOTING

### Issue: "Connection refused" or "Failed to connect to server"

**Solution:**
1. Ensure Flask server is running in terminal
2. Check Flask output shows: `* Running on http://0.0.0.0:5000`
3. For Android Emulator: use `10.0.2.2` not `localhost`
4. For Physical Device: use your computer's IP address (`ipconfig`)
5. Ensure both devices are on same WiFi network

### Issue: "SocketException: Connection refused"

**Solution:**
1. Flask server not running - start it: `python app.py`
2. Firewall blocking port 5000 - allow Python through Windows Firewall
3. Wrong IP address in `baseUrl` variable

### Issue: App shows "Connection error" after clicking button

**Solution:**
1. Check Flutter console for error message
2. Verify Flask server is running and responding
3. Check `baseUrl` matches your setup (emulator vs device)

### Issue: Flutter commands not found

**Solution:**
1. Add Flutter to PATH: https://flutter.dev/docs/get-started/install
2. Restart PowerShell after installing Flutter
3. Verify: `flutter --version`

### Issue: "No connected devices found"

**Solution:**
1. Start Android emulator or connect physical device with USB
2. Enable USB Debugging on device if using physical phone
3. Run: `flutter devices` to see list
4. Check device appears in Android Studio's Device Manager

### Issue: data.txt file not found or corrupted

**Solution:**
1. The Flask server creates `data.txt` automatically on first request
2. To reset: Delete `backend/data.txt` and restart Flask
3. Flask will create a fresh one on next request

---

## 📚 EXAMPLE DATA.TXT FORMAT

After running the app and adding expenses, `backend/data.txt` looks like:

```
BUDGET=2000
150,Groceries
75,Transport
50,Entertainment
```

**Format:**
- Line 1: `BUDGET=number` (no spaces)
- Next lines: `amount,category` (comma-separated)
- No commas in categories
- Each line is one expense

---

## 🎯 KEY FEATURES EXPLAINED

### Backend (Flask)

**Safe Parsing:**
- Line with invalid format → skipped silently (no crash)
- Missing budget → defaults to 0
- Empty file → creates new file automatically

**Data Persistence:**
- All data in `data.txt`
- Survives app restart
- Can edit directly (but keep format consistent)

**CORS Enabled:**
- Flutter can call API from any device
- Security: In production, restrict to specific domains

### Frontend (Flutter)

**Single File Architecture:**
- All UI, logic, and API calls in `lib/main.dart`
- Easy to understand and modify
- No complex project structure

**User Experience:**
- SnackBar notifications (success/error/warning)
- Loading indicator during API calls
- Confirmation dialog before reset
- Real-time budget calculations

**Error Handling:**
- Try-catch blocks prevent crashes
- User-friendly error messages
- Network timeout after 5 seconds
- Invalid input validation

---

## 🎨 CUSTOMIZATION

### Change Colors

In `main.dart`, search for `Colors.blue`, `Colors.red`, etc. and change to your preference.

### Change Budget Warning Threshold

Find line with "less than 20% remaining" and modify the percentage.

### Add More Categories

Modify the `categoryController` hint text to suggest more options.

### Change Backend Port

1. Only if port 5000 doesn't work
2. In `app.py`, change: `app.run(host="0.0.0.0", port=5001)`
3. In `main.dart`, update: `baseUrl = 'http://10.0.2.2:5001'`

---

## 📱 ANDROID MANIFEST PERMISSIONS

The following is already in `AndroidManifest.xml`:

```xml
<!-- Internet permission to call backend API -->
<uses-permission android:name="android.permission.INTERNET" />
```

No other permissions needed for this app.

---

## ✨ SUMMARY

1. **Run Backend:** `python app.py` (from `backend/` folder)
2. **Run Frontend:** `flutter run` (from `app/` folder)
3. **Connect:** Both on same network, correct IP in `baseUrl`
4. **Test:** Set budget → Add expenses → See calculations
5. **Check Data:** Look at `backend/data.txt` to verify storage

All code is beginner-friendly with extensive comments explaining each section!

---

## 📞 QUICK REFERENCE COMMANDS

```powershell
# Backend Setup
pip install flask flask-cors
python app.py

# Frontend Setup
cd C:\Expense\app
flutter pub get
flutter devices
flutter run

# Test API (while server running)
curl -X GET http://localhost:5000/get_all
```

---

## 🎓 LEARNING POINTS

### For Backend:
- Flask routing with `@app.route`
- JSON request parsing
- File I/O operations
- CORS configuration

### For Frontend:
- Flutter widgets (TextField, Card, ListView)
- HTTP requests with `http` package
- State management with `setState`
- Error handling patterns

**Enjoy building! 🚀**
