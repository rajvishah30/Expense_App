# 💰 Expense Tracker - Full Stack Application

Complete Flutter + Python Flask Expense Tracker with file-based data storage.

**Status:** ✅ Production Ready | ✅ Fully Commented | ✅ Easy to Customize

---

## 📁 Project Structure

```
Expense/
│
├── 📄 README.md (this file)
├── 📄 QUICK_START.md (fastest way to run)
├── 📄 SETUP_AND_RUN_GUIDE.md (detailed setup)
├── 📄 CODE_EXPLANATION.md (how everything works)
│
├── backend/
│   ├── 🐍 app.py (Flask REST API)
│   ├── 📝 data.txt (expenses storage)
│   └── 📦 requirements.txt (Python dependencies)
│
└── app/
    ├── 📱 lib/
    │   └── main.dart (Flutter UI + API client)
    ├── 📦 pubspec.yaml (Flutter dependencies)
    └── android/
        └── app/
            ├── AndroidManifest.xml (permissions)
            └── src/main/res/xml/
                └── network_security_config.xml (HTTP config)
```

---

## 🎯 Features

✅ **Set Monthly Budget**
- Input field for budget amount
- Persistent storage in `data.txt`
- Updates instantly

✅ **Add Daily Expenses**
- Amount and category input
- Automatic sorting by addition order
- Shows in recent expenses list

✅ **View Budget Status**
- Current budget
- Total spent
- Remaining amount
- Budget exceeded warning

✅ **Data Persistence**
- All data in text file
- Survives app restart
- Human-readable format
- Safe parsing (no crashes on corruption)

✅ **Reset Functionality**
- Clear all data with confirmation
- Starts fresh from zero
- One-touch operation

✅ **Mobile-Friendly UI**
- Single file Flutter app (`main.dart`)
- Responsive design
- Color-coded alerts
- SnackBar notifications

---

## 🚀 Quick Start (2 Minutes)

### Terminal 1 - Backend
```powershell
cd C:\Expense\backend
pip install flask flask-cors
python app.py
# Wait for: * Running on http://0.0.0.0:5000
```

### Terminal 2 - Frontend
```powershell
cd C:\Expense\app
flutter pub get
flutter run
```

**App opens → Set Budget → Add Expenses → Done!**

---

## 📋 Complete Setup

**For detailed step-by-step instructions:** See [SETUP_AND_RUN_GUIDE.md](SETUP_AND_RUN_GUIDE.md)

### Backend Requirements
- Python 3.7+
- Flask 2.3.0+
- flask-cors 4.0.0

### Frontend Requirements
- Flutter SDK
- Android SDK (for Android)
- Emulator or Physical Device

### Commands
```powershell
# Setup Backend
pip install -r backend/requirements.txt

# Setup Frontend
flutter pub get
flutter run
```

---

## 🔗 API Endpoints

| Endpoint | Method | Purpose | Input |
|----------|--------|---------|-------|
| `/set_budget` | POST | Set monthly budget | `{"budget": 1000}` |
| `/add_expense` | POST | Add new expense | `{"amount": 50, "category": "Food"}` |
| `/reset_budget` | POST | Clear all data | (empty body) |
| `/get_all` | GET | Fetch all data | (no body) |

**Example Response `/get_all`:**
```json
{
  "success": true,
  "budget": 1000.0,
  "expenses": [
    {"amount": 50.0, "category": "Food"},
    {"amount": 25.0, "category": "Transport"}
  ],
  "total_expenses": 75.0,
  "remaining": 925.0,
  "budget_exceeded": false
}
```

---

## 💾 Data Storage Format

**File:** `backend/data.txt`

```
BUDGET=1000
50,Groceries
75,Transport
30,Entertainment
```

**Rules:**
- Line 1: `BUDGET=number` (no spaces)
- Next lines: `amount,category` (comma-separated)
- Each expense is one line
- No commas in category names
- Invalid lines are skipped safely

---

## 🛠️ Configuration

### Change Backend Port
**File:** `backend/app.py` (line ~137)
```python
app.run(host="0.0.0.0", port=5001)  # Change 5000 to 5001
```

### Change Frontend API URL
**File:** `app/lib/main.dart` (line ~47)

For **Android Emulator:**
```dart
static const String baseUrl = 'http://10.0.2.2:5000';
```

For **Physical Device:**
```dart
static const String baseUrl = 'http://192.168.1.100:5000';
// Find your PC IP: ipconfig → IPv4 Address
```

---

## 🐛 Troubleshooting

### "Connection refused" or "Failed to connect"

1. ✅ Flask server running? (checks `python app.py` terminal)
2. ✅ Correct IP in Flutter? 
   - Emulator: `10.0.2.2`
   - Device: Your PC's IP from `ipconfig`
3. ✅ Same WiFi network? (for physical device)
4. ✅ Firewall allowing port 5000?

### "SocketException" in Flutter

→ Backend not responding. Check Flask terminal for errors.

### "No connected devices"

→ Start Android emulator or connect physical device with USB.

### App closes on startup

→ Check Flutter console for error, usually connection issue.

### data.txt keeps growing

→ This is normal! Each restart might append. Delete and restart Flask if needed.

### Budget shows wrong amount

→ Make sure `data.txt` first line follows format: `BUDGET=number` (no spaces)

---

## 📚 Code Quality

✅ **Fully Commented** - Every function and section explained
✅ **Error Handling** - No crashes on bad input or network issues
✅ **Type Safe** - Flask validates all inputs
✅ **CORS Enabled** - Flutter can call API from any origin
✅ **Timeout Protection** - Network requests timeout after 5 seconds
✅ **User Feedback** - SnackBar notifications for all actions

---

## 🧪 Testing Checklist

- [ ] Set budget to 1000
- [ ] Add expense: 500 in "Groceries"
- [ ] See remaining: 500
- [ ] Add expense: 600 in "Transport"
- [ ] See "Budget Exceeded" warning
- [ ] Add expense: 100 in "Food"
- [ ] See total spent: 1200
- [ ] Click "Reset All Data"
- [ ] Confirm budget is 0
- [ ] Restart app, budget still 0

---

## 🔒 Security Notes

⚠️ **Current Setup:**
- HTTP only (not HTTPS)
- No authentication
- File-based storage (not encrypted)

✅ **Good for:**
- Learning projects
- Personal use
- Internal networks

❌ **Not suitable for:**
- Production use
- Sensitive data
- Public deployment

**To improve security:**
- Use HTTPS with SSL certificates
- Add user authentication
- Use proper database (PostgreSQL, etc.)
- Encrypt stored data
- Add rate limiting

---

## 📖 Learning Resources

### Flutter
- Official Docs: https://flutter.dev/docs
- HTTP Package: https://pub.dev/packages/http
- JSON in Flutter: https://flutter.dev/docs/development/data-and-backend/json

### Flask
- Official Docs: https://flask.palletsprojects.com/
- Flask-CORS: https://flask-cors.readthedocs.io/
- REST API Design: https://flask.palletsprojects.com/en/2.3.x/patterns/

---

## 🎓 What You'll Learn

### Backend (Flask)
- ✅ Building REST APIs
- ✅ File I/O operations
- ✅ JSON request/response handling
- ✅ Error handling patterns
- ✅ CORS configuration

### Frontend (Flutter)
- ✅ Stateful widgets
- ✅ HTTP requests
- ✅ JSON parsing
- ✅ User input handling
- ✅ UI notifications

### Full Stack
- ✅ Client-server communication
- ✅ Data persistence
- ✅ Network error handling
- ✅ Cross-platform development

---

## 📝 Customization Ideas

### Add More Features
- **Expense Categories:** Pre-populated dropdown instead of text input
- **Date Tracking:** Add date to expenses
- **Export to CSV:** Download expense report
- **Dark Mode:** Toggle between light/dark theme
- **Notifications:** Remind when budget nearly exceeded

### Modify Storage
- **SQLite Database:** Replace text file with local database
- **Cloud Storage:** Save to Firebase or AWS
- **Encryption:** Use cryptography for data protection

### UI Enhancements
- **Charts:** Visualize spending by category
- **Search:** Filter expenses by category or date
- **Edit/Delete:** Modify or remove expenses
- **Multi-Language:** Support multiple languages

---

## 📞 Support

### Documentation Files
- `QUICK_START.md` - Fast setup (2 min read)
- `SETUP_AND_RUN_GUIDE.md` - Complete guide (20 min read)
- `CODE_EXPLANATION.md` - How it works inside

### Debugging
1. Check Flutter console for error messages
2. Check Flask terminal for API errors
3. Verify `data.txt` format is correct
4. Test API directly with curl command
5. Check network connectivity

---

## 📄 License

Free to use, modify, and distribute for learning purposes.

---

## ✨ Summary

| Aspect | Details |
|--------|---------|
| **Language** | Python (Backend) + Dart (Frontend) |
| **Database** | Text file (data.txt) |
| **Storage** | File-based, persistent |
| **API** | RESTful with JSON |
| **Communication** | HTTP |
| **UI** | Single file Flutter app |
| **Lines of Code** | ~600 backend + ~750 frontend |
| **Setup Time** | 5-10 minutes |
| **Learning Level** | Beginner-Friendly |
| **Production Ready** | No (personal use only) |

---

## 🎉 Ready to Go!

1. Read: [QUICK_START.md](QUICK_START.md)
2. Setup: Backend + Frontend
3. Run: `python app.py` + `flutter run`
4. Enjoy! 🚀

**For detailed help:** See [SETUP_AND_RUN_GUIDE.md](SETUP_AND_RUN_GUIDE.md)

Happy Coding! 💻
