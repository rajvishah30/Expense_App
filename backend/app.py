# Flask Backend for Expense Tracker
# Handles all API endpoints and file-based data storage

from flask import Flask, request, jsonify
from flask_cors import CORS
import os

# Initialize Flask app
app = Flask(__name__)
# Enable CORS (Cross-Origin Resource Sharing) for Flutter frontend
CORS(app)

# Path to the data file
DATA_FILE = "data.txt"

# ==================== HELPER FUNCTIONS ====================

def read_data():
    """Read budget and expenses from file"""
    budget = 0
    expenses = []
    
    # Check if file exists
    if not os.path.exists(DATA_FILE):
        return budget, expenses
    
    try:
        with open(DATA_FILE, 'r') as f:
            lines = f.readlines()
        
        # Read budget from first line
        if len(lines) > 0:
            first_line = lines[0].strip()
            try:
                # Parse "BUDGET=number" format
                if first_line.startswith("BUDGET="):
                    budget = float(first_line.split("=")[1])
            except (ValueError, IndexError):
                # Handle corrupted budget line
                budget = 0
        
        # Read expenses from remaining lines
        for line in lines[1:]:
            line = line.strip()
            if line and "," in line:
                try:
                    # Parse "amount,category" format
                    parts = line.split(",", 1)  # Split only on first comma
                    amount = float(parts[0])
                    category = parts[1].strip()
                    expenses.append({"amount": amount, "category": category})
                except (ValueError, IndexError):
                    # Skip corrupted lines silently
                    continue
    
    except Exception as e:
        # If any error reading file, return empty data
        print(f"Error reading file: {e}")
        return 0, []
    
    return budget, expenses

def write_data(budget, expenses):
    """Write budget and expenses to file"""
    try:
        with open(DATA_FILE, 'w') as f:
            # Write budget in format: BUDGET=number
            f.write(f"BUDGET={budget}\n")
            
            # Write each expense in format: amount,category
            for expense in expenses:
                f.write(f"{expense['amount']},{expense['category']}\n")
    except Exception as e:
        print(f"Error writing file: {e}")
        return False
    return True

def calculate_total_expenses(expenses):
    """Calculate sum of all expenses"""
    return sum(expense['amount'] for expense in expenses)

# ==================== API ENDPOINTS ====================

@app.route('/set_budget', methods=['POST'])
def set_budget():
    """
    Set/update the monthly budget
    Expected JSON: {"budget": 1000}
    """
    try:
        data = request.json
        
        # Validate input
        if not data or 'budget' not in data:
            return jsonify({"error": "Missing 'budget' field"}), 400
        
        try:
            budget = float(data['budget'])
            if budget < 0:
                return jsonify({"error": "Budget cannot be negative"}), 400
        except ValueError:
            return jsonify({"error": "Budget must be a number"}), 400
        
        # Read existing expenses (keep them)
        _, expenses = read_data()
        
        # Write new budget with existing expenses
        write_data(budget, expenses)
        
        return jsonify({
            "success": True,
            "message": f"Budget set to {budget}",
            "budget": budget
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/add_expense', methods=['POST'])
def add_expense():
    """
    Add a new expense
    Expected JSON: {"amount": 50, "category": "Food"}
    """
    try:
        data = request.json
        
        # Validate input
        if not data or 'amount' not in data or 'category' not in data:
            return jsonify({"error": "Missing 'amount' or 'category' field"}), 400
        
        try:
            amount = float(data['amount'])
            if amount <= 0:
                return jsonify({"error": "Amount must be greater than 0"}), 400
        except ValueError:
            return jsonify({"error": "Amount must be a number"}), 400
        
        category = str(data['category']).strip()
        if not category:
            return jsonify({"error": "Category cannot be empty"}), 400
        
        # Read existing data
        budget, expenses = read_data()
        
        # Add new expense
        expenses.append({"amount": amount, "category": category})
        
        # Write updated data
        write_data(budget, expenses)
        
        total_expenses = calculate_total_expenses(expenses)
        exceeded = total_expenses > budget
        
        return jsonify({
            "success": True,
            "message": "Expense added",
            "amount": amount,
            "category": category,
            "total_expenses": total_expenses,
            "budget": budget,
            "budget_exceeded": exceeded,
            "remaining": budget - total_expenses
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/reset_budget', methods=['POST'])
def reset_budget():
    """
    Reset everything - clear all budget and expenses
    """
    try:
        # Overwrite with empty data
        write_data(0, [])
        
        return jsonify({
            "success": True,
            "message": "All data has been reset",
            "budget": 0,
            "expenses": []
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/get_all', methods=['GET'])
def get_all():
    """
    Get all data: budget and all expenses
    Returns: budget amount, list of expenses, and calculations
    """
    try:
        budget, expenses = read_data()
        total_expenses = calculate_total_expenses(expenses)
        remaining = budget - total_expenses
        exceeded = total_expenses > budget
        
        return jsonify({
            "success": True,
            "budget": budget,
            "expenses": expenses,
            "total_expenses": total_expenses,
            "remaining": remaining,
            "budget_exceeded": exceeded
        }), 200
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# ==================== DEBUG ENDPOINT (Optional) ====================

@app.route('/debug', methods=['GET'])
def debug():
    """Debug endpoint to check raw file contents"""
    try:
        if os.path.exists(DATA_FILE):
            with open(DATA_FILE, 'r') as f:
                content = f.read()
            return jsonify({"raw_content": content}), 200
        else:
            return jsonify({"raw_content": "File does not exist yet"}), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500

# ==================== MAIN ====================

if __name__ == '__main__':
    print("Starting Expense Tracker Flask Server...")
    print("Server running on http://0.0.0.0:5000")
    print("Endpoints:")
    print("  POST /set_budget")
    print("  POST /add_expense")
    print("  POST /reset_budget")
    print("  GET /get_all")
    
    # Run server on 0.0.0.0:5000 to accept connections from all interfaces
    # This allows Flutter emulator or physical device to connect
    app.run(host="0.0.0.0", port=5000, debug=True)
