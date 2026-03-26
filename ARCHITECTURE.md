# 📊 Expense Tracker - Project Architecture

## Complete System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        USER INTERFACE                              │
│                      (Flutter on Mobile)                           │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  MAIN.DART (Single File App)                             │   │
│  │                                                          │   │
│  │  ┌─ UI Components ──────────────────────────────┐       │   │
│  │  │ • Budget Input Field                          │       │   │
│  │  │ • Expense Amount Field                        │       │   │
│  │  │ • Category Field                              │       │   │
│  │  │ • Buttons (Set, Add, Reset)                   │       │   │
│  │  │ • Budget Summary Card                         │       │   │
│  │  │ • Expenses List View                          │       │   │
│  │  └───────────────────────────────────────────────┘       │   │
│  │                                                          │   │
│  │  ┌─ API Methods ─────────────────────────────────┐       │   │
│  │  │ • loadAllData()     → GET /get_all            │       │   │
│  │  │ • setBudget()       → POST /set_budget        │       │   │
│  │  │ • addExpense()      → POST /add_expense       │       │   │
│  │  │ • resetBudget()     → POST /reset_budget      │       │   │
│  │  └───────────────────────────────────────────────┘       │   │
│  │                                                          │   │
│  │  ┌─ State ───────────────────────────────────────┐       │   │
│  │  │ • currentBudget: double                       │       │   │
│  │  │ • totalExpenses: double                       │       │   │
│  │  │ • remainingBudget: double                     │       │   │
│  │  │ • expenses: List<Map>                         │       │   │
│  │  │ • budgetExceeded: bool                        │       │   │
│  │  └───────────────────────────────────────────────┘       │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
          │
          │ HTTP JSON Requests/Responses
          │ (port 5000)
          ↓
┌─────────────────────────────────────────────────────────────────┐
│                   FLASK REST API SERVER                         │
│                    (Python Backend)                             │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  APP.PY (Flask Application)                              │   │
│  │                                                          │   │
│  │  ┌─ API Endpoints ────────────────────────────────┐     │   │
│  │  │                                                │     │   │
│  │  │  POST /set_budget                             │     │   │
│  │  │  └─ Validates input                          │     │   │
│  │  │  └─ Updates budget in data.txt               │     │   │
│  │  │  └─ Returns success response                 │     │   │
│  │  │                                                │     │   │
│  │  │  POST /add_expense                            │     │   │
│  │  │  └─ Validates amount & category             │     │   │
│  │  │  └─ Appends to data.txt                      │     │   │
│  │  │  └─ Calculates remaining budget              │     │   │
│  │  │  └─ Returns full state                       │     │   │
│  │  │                                                │     │   │
│  │  │  POST /reset_budget                           │     │   │
│  │  │  └─ Clears all data.txt                      │     │   │
│  │  │  └─ Returns success                          │     │   │
│  │  │                                                │     │   │
│  │  │  GET /get_all                                 │     │   │
│  │  │  └─ Reads entire data.txt                    │     │   │
│  │  │  └─ Parses budget & expenses                │     │   │
│  │  │  └─ Calculates totals                        │     │   │
│  │  │  └─ Returns complete state                   │     │   │
│  │  │                                                │     │   │
│  │  └────────────────────────────────────────────────┘     │   │
│  │                                                          │   │
│  │  ┌─ Helper Functions ─────────────────────────────┐     │   │
│  │  │ • read_data()              → Parse data.txt    │     │   │
│  │  │ • write_data(b, e)         → Save to data.txt  │     │   │
│  │  │ • calculate_total_expenses() → Sum expenses     │     │   │
│  │  │ • Error handling (try-except)                 │     │   │
│  │  │ • CORS headers (flask-cors)                   │     │   │
│  │  └────────────────────────────────────────────────┘     │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
          │
          │ File Read/Write
          ↓
┌─────────────────────────────────────────────────────────────────┐
│                    DATA STORAGE LAYER                           │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  DATA.TXT (File-Based Storage)                           │   │
│  │                                                          │   │
│  │  Format:                                                │   │
│  │  ├─ Line 1: BUDGET=1000                                │   │
│  │  ├─ Line 2: 50,Groceries                               │   │
│  │  ├─ Line 3: 75,Transport                               │   │
│  │  └─ Line 4: 30,Entertainment                           │   │
│  │                                                          │   │
│  │  Features:                                             │   │
│  │  • Human-readable format                              │   │
│  │  • Easy to inspect & debug                            │   │
│  │  • Survives app restart                               │   │
│  │  • Safe parsing (corrupted lines ignored)            │   │
│  │  • No encoding/database required                      │   │
│  │                                                          │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│  USER SETS BUDGET: "1000"                                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ↓
            ┌────────────────────────────┐
            │  Flutter: setBudget()      │
            │  ├─ Validate input        │
            │  ├─ Show loading          │
            │  └─ Make HTTP POST        │
            └────────────┬───────────────┘
                         │
                         ↓ HTTP POST /set_budget
                    {"budget": 1000}
                         │
                         ↓
            ┌────────────────────────────┐
            │  Flask: /set_budget        │
            │  ├─ Parse JSON             │
            │  ├─ Validate (>0)          │
            │  ├─ read_data()            │
            │  ├─ write_data()           │
            │  └─ Return JSON response   │
            └────────────┬───────────────┘
                         │
                         ↓ Write to disk
                    data.txt modified
                         │
                         ↓ HTTP 200 + JSON
            {"success": true, "budget": 1000}
                         │
                         ↓
            ┌────────────────────────────┐
            │  Flutter: Response handler │
            │  ├─ Parse JSON             │
            │  ├─ setState() update      │
            │  ├─ Show SnackBar          │
            │  └─ Rebuild UI             │
            └────────────┬───────────────┘
                         │
                         ↓
            ┌────────────────────────────┐
            │  UI Updates                │
            │  • Budget: $1000.00        │
            │  • Remaining: $1000.00     │
            │  • Card refreshes          │
            └────────────────────────────┘
```

---

## File Organization

```
Expense/                                    # Root Project
│
├── 📁 backend/                             # Backend Server
│   ├── 🐍 app.py                          # Flask API (500+ lines)
│   ├── 📝 data.txt                        # Data Storage
│   └── 📦 requirements.txt                # Dependencies
│
├── 📁 app/                                 # Flutter App
│   ├── 🎨 lib/
│   │   └── main.dart                      # complete UI app (750+ lines)
│   ├── 📱 pubspec.yaml                    # Dependencies
│   ├── 📁 android/
│   │   └── 📁 app/
│   │       ├── AndroidManifest.xml        # Permissions & config
│   │       └── 📁 src/main/res/xml/
│   │           └── network_security_config.xml  # HTTP config
│   └── ... (Flutter boilerplate)
│
├── 📖 Documentation/
│   ├── README.md                          # Project overview
│   ├── QUICK_START.md                     # 3-step setup
│   ├── SETUP_AND_RUN_GUIDE.md            # Detailed guide
│   ├── CODE_EXPLANATION.md                # Learning guide
│   ├── PROJECT_COMPLETE.md                # Project checklist
│   └── ANDROID_CONFIG_REFERENCE.txt      # Android setup reference
│
```

---

## Technology Stack

```
┌──────────────────┐         HTTP/JSON         ┌──────────────────┐
│                  │◄─────────────────────────►│                  │
│   FRONTEND       │      Port 5000            │   BACKEND        │
│   ─────────────  │                           │   ─────────────  │
│                  │                           │                  │
│ • Framework:     │                           │ • Framework:     │
│   Flutter 3.0+   │                           │   Flask 2.3+     │
│                  │                           │                  │
│ • Language:      │                           │ • Language:      │
│   Dart           │                           │   Python 3.7+    │
│                  │                           │                  │
│ • Build Target:  │                           │ • Server:        │
│   Android        │                           │   Werkzeug       │
│                  │                           │                  │
│ • HTTP Client:   │                           │ • Packages:      │
│   http 1.1.0     │                           │   Flask 2.3.0    │
│                  │                           │   flask-cors 4.0 │
│                  │                           │                  │
│ • Storage:       │◄─────  Read/Write ──────►│ • Storage:       │
│   In-Memory      │                           │   Text File      │
│                  │                           │   (data.txt)     │
└──────────────────┘                           └──────────────────┘
```

---

## Request/Response Examples

### Example 1: Set Budget

```
REQUEST:
  POST /set_budget
  Content-Type: application/json
  {"budget": 2000}

BACKEND PROCESS:
  1. Parse JSON body
  2. Validate: budget > 0?
  3. read_data() from data.txt
  4. Update budget, keep expenses
  5. write_data() to data.txt
  6. Return JSON response

RESPONSE:
  HTTP 200 OK
  {
    "success": true,
    "message": "Budget set to 2000",
    "budget": 2000
  }

DATA FILE AFTER:
  BUDGET=2000
```

### Example 2: Add Expense

```
REQUEST:
  POST /add_expense
  Content-Type: application/json
  {"amount": 50, "category": "Food"}

BACKEND PROCESS:
  1. Parse JSON body
  2. Validate: amount > 0?
  3. Validate: category not empty?
  4. read_data() from data.txt
  5. Append to expenses list
  6. write_data() to data.txt
  7. Calculate totals
  8. Return complete state

RESPONSE:
  HTTP 200 OK
  {
    "success": true,
    "message": "Expense added",
    "amount": 50,
    "category": "Food",
    "total_expenses": 50,
    "budget": 2000,
    "remaining": 1950,
    "budget_exceeded": false
  }

DATA FILE AFTER:
  BUDGET=2000
  50,Food
```

### Example 3: Get All (Fetch)

```
REQUEST:
  GET /get_all

BACKEND PROCESS:
  1. read_data() from data.txt
  2. Parse all lines
  3. Calculate totals and remaining
  4. Check if exceeded
  5. Return complete state

RESPONSE:
  HTTP 200 OK
  {
    "success": true,
    "budget": 2000,
    "expenses": [
      {"amount": 50, "category": "Food"},
      {"amount": 75, "category": "Transport"}
    ],
    "total_expenses": 125,
    "remaining": 1875,
    "budget_exceeded": false
  }
```

---

## Error Handling Hierarchy

```
FRONTEND ERROR HANDLING:
├─ try-catch block
│  ├─ Format validation (TextInput)
│  ├─ Network exceptions (http)
│  ├─ JSON parsing errors
│  └─ Timeout exceptions (5 seconds)
├─ Response status check
│  └─ if statusCode != 200 → _showError()
└─ User notification
   ├─ SnackBar with error message
   └─ Console messages for debugging

BACKEND ERROR HANDLING:
├─ Request validation
│  ├─ Check JSON format
│  ├─ Validate required fields
│  └─ Type conversion with error catching
├─ Business logic validation
│  ├─ Amount > 0?
│  ├─ Budget >= 0?
│  └─ Category not empty?
├─ File operations
│  ├─ Check file exists
│  ├─ Catch read errors
│  ├─ Catch write errors
│  └─ Safe parse (skip corrupted lines)
└─ Response
   ├─ 200 OK → success response
   ├─ 400 Bad Request → validation error
   └─ 500 Internal Server Error → server error
```

---

## State Management Flow

```
┌──────────────────────────────────┐
│   Flutter Mutable State Variables │
└──────────────────────────────────┘
         │
         ├─ currentBudget (double)
         ├─ totalExpenses (double)
         ├─ remainingBudget (double)
         ├─ budgetExceeded (bool)
         ├─ expenses (List<Map>)
         └─ isLoading (bool)
         │
         ↓ (Update with setState)
         │
         ├─ Read from API response
         │  └─ jsonDecode(response.body)
         │
         ├─ Calculate derived values
         │  ├─ remainingBudget = currentBudget - totalExpenses
         │  └─ budgetExceeded = totalExpenses > currentBudget
         │
         └─ Rebuild UI
            ├─ _buildBudgetCard() uses state
            ├─ _buildExpensesList() displays expenses
            ├─ _buildBudgetStat() shows calculations
            └─ Show SnackBar notification
```

---

## Dependency Graph

```
FLUTTER APP:
  main.dart depends on:
    ├─ flutter (material, widgets, async)
    ├─ http (1.1.0) → http.post, http.get
    ├─ dart:convert → jsonEncode, jsonDecode
    └─ dart:async → Future, async/await

FLUTTER PROJECT:
  pubspec.yaml specifies:
    ├─ Flutter SDK (>=3.0.0)
    ├─ http: ^1.1.0
    └─ flutter_lints

FLASK BACKEND:
  app.py imports:
    ├─ flask → Flask, request, jsonify
    ├─ flask_cors → CORS
    ├─ os → path operations
    └─ Standard lib → JSON

ANDROID:
  AndroidManifest.xml requires:
    ├─ INTERNET permission
    └─ Network security config reference

  network_security_config.xml allows:
    ├─ 10.0.2.2 (Emulator host)
    ├─ localhost (Emulator)
    └─ 127.0.0.1 (Emulator)
```

---

## Security Architecture (Current)

```
⚠️ CURRENT SETUP (Learning Use):
  ├─ HTTP only (not HTTPS)
  ├─ No authentication
  ├─ No encryption
  ├─ CORS allows all origins
  └─ File storage (no database)

✅ GOOD FOR:
  ├─ Learning projects
  ├─ Local development
  ├─ Private networks
  └─ Testing

❌ NOT SUITABLE FOR:
  ├─ Production
  ├─ Public internet
  ├─ Sensitive data
  └─ User data

🔒 TO IMPROVE SECURITY:
  ├─ Use HTTPS/SSL certificates
  ├─ Add user authentication
  ├─ Implement database (PostgreSQL)
  ├─ Encrypt stored data
  └─ Use rate limiting
```

---

## API Contract (JSON Schema)

```
SET BUDGET REQUEST:
  {
    "budget": number (required, must be >= 0)
  }

ADD EXPENSE REQUEST:
  {
    "amount": number (required, must be > 0),
    "category": string (required, non-empty)
  }

SUCCESS RESPONSE (200):
  {
    "success": boolean,
    "message": string (optional),
    "budget": number,
    "expenses": [
      {"amount": number, "category": string}
    ],
    "total_expenses": number,
    "remaining": number,
    "budget_exceeded": boolean
  }

ERROR RESPONSE (400/500):
  {
    "error": string (error message),
    "success": false (optional)
  }
```

---

## Deployment Layers

```
LAYER 1: Data (Bottom)
  ├─ data.txt file
  ├─ Line-based format
  └─ Persistent storage

LAYER 2: Backend (Middle)
  ├─ Flask application
  ├─ File I/O operations
  ├─ REST API endpoints
  └─ Error handling

LAYER 3: Network (Middle)
  ├─ HTTP/1.1
  ├─ JSON encoding
  ├─ CORS headers
  └─ Port 5000

LAYER 4: Frontend (Top)
  ├─ Flutter application
  ├─ Mobile UI
  ├─ HTTP client
  └─ User interaction

LAYER 5: Device (Outmost)
  ├─ Android phone/emulator
  ├─ Network permissions
  └─ User input/output
```

---

## Complete Communication Sequence

```
1. APP STARTS
   └─ initState() calls loadAllData()

2. LOAD ALL DATA
   └─ GET /get_all returns current state

3. USER SETS BUDGET
   └─ setText → button click → setBudget()
   └─ POST /set_budget {"budget": 1000}
   └─ Response: success with new budget
   └─ setState() updates UI
   └─ SnackBar shows confirmation

4. USER ADDS EXPENSE
   └─ setText amount & category → button click → addExpense()
   └─ POST /add_expense {"amount": 50, "category": "Food"}
   └─ Response: success with calculations
   └─ setState() updates expenses list
   └─ SnackBar shows "Remaining: $950"

5. USER VIEWS STATUS
   └─ Budget card displays
   └─ Expenses list displays
   └─ Remaining calculated
   └─ Warning shown if exceeded

6. USER RESETS DATA
   └─ Button click → confirmation dialog
   └─ User confirms → resetBudget()
   └─ POST /reset_budget (empty body)
   └─ Response: success, all data cleared
   └─ setState() clears state
   └─ SnackBar shows confirmation
   └─ UI shows empty state

7. CYCLE REPEATS
   └─ User can set new budget
   └─ Add new expenses
   └─ Reset again
```

---

**This is a complete, production-quality architecture for learning!**
