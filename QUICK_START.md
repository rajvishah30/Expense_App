# 🚀 QUICK START - Expense Tracker

## Step 1: Start the Backend (Terminal 1)

```powershell
cd C:\Expense\backend
pip install flask flask-cors
python app.py
```

Wait for: `* Running on http://0.0.0.0:5000`

## Step 2: Start the Frontend (Terminal 2)

```powershell
cd C:\Expense\app
flutter pub get
flutter run
```

Wait for app to appear on device/emulator

## Step 3: Use the App

✅ Set Budget
✅ Add Expenses
✅ View Summary
✅ Reset Data

## ⚙️ If Connection Fails

1. **Android Emulator:** baseUrl should be `http://10.0.2.2:5000`
2. **Physical Device:** 
   - Find your PC IP: `ipconfig` → look for IPv4 Address
   - Update baseUrl in `app/lib/main.dart` (line 47)
   - Example: `http://192.168.1.100:5000`

## 📁 Where is My Data?

All expenses stored in: `C:\Expense\backend\data.txt`

Format:
```
BUDGET=1000
50,Food
25,Transport
```

---

**For detailed guide:** See `SETUP_AND_RUN_GUIDE.md`
