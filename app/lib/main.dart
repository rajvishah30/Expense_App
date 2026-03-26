import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Main entry point of the Flutter app
void main() {
  runApp(const ExpenseTrackerApp());
}

// Root widget of the application
class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ExpenseTrackerScreen(),
    );
  }
}

// Main screen widget (Stateful since it manages UI state and API calls)
class ExpenseTrackerScreen extends StatefulWidget {
  const ExpenseTrackerScreen({Key? key}) : super(key: key);

  @override
  State<ExpenseTrackerScreen> createState() => _ExpenseTrackerScreenState();
}

class _ExpenseTrackerScreenState extends State<ExpenseTrackerScreen> {
  // ==================== API CONFIGURATION ====================
  // This is the base URL for the Flask backend
  // For Web: use localhost
  // For Android Emulator: use 10.0.2.2 (special alias for host machine)
  // For Physical Device: use your computer's IP address (e.g., 192.168.1.100)
  // For iOS Simulator: use localhost or 127.0.0.1
  static const String baseUrl = 'http://localhost:5000';

  // ==================== STATE VARIABLES ====================

  // Text controllers for user input
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController expenseAmountController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();

  // Display variables (updated from API responses)
  double currentBudget = 0.0;
  double totalExpenses = 0.0;
  double remainingBudget = 0.0;
  bool budgetExceeded = false;
  List<Map<String, dynamic>> expenses = [];
  bool isLoading = false;

  // ==================== LIFECYCLE ====================

  @override
  void initState() {
    super.initState();
    // Load data when app starts
    loadAllData();
  }

  @override
  void dispose() {
    // Clean up controllers when widget is disposed
    budgetController.dispose();
    expenseAmountController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  // ==================== API METHODS ====================

  /// Fetch all data from backend (budget, expenses, calculations)
  Future<void> loadAllData() async {
    setState(() => isLoading = true);

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/get_all'),
            // Set timeout to avoid hanging
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        // Parse JSON response
        final data = jsonDecode(response.body);

        // Update UI state with fetched data
        setState(() {
          currentBudget = (data['budget'] ?? 0).toDouble();
          totalExpenses = (data['total_expenses'] ?? 0).toDouble();
          remainingBudget = (data['remaining'] ?? 0).toDouble();
          budgetExceeded = data['budget_exceeded'] ?? false;
          // Convert expenses list to proper format
          expenses = List<Map<String, dynamic>>.from(data['expenses'] ?? []);
        });
      } else {
        _showError('Failed to load data');
      }
    } catch (e) {
      // Show error if network request fails
      _showError('Connection error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Set budget on the backend
  Future<void> setBudget() async {
    // Validate input
    if (budgetController.text.isEmpty) {
      _showError('Please enter a budget amount');
      return;
    }

    try {
      final budget = double.parse(budgetController.text);

      if (budget < 0) {
        _showError('Budget cannot be negative');
        return;
      }

      setState(() => isLoading = true);

      // Make POST request to backend
      final response = await http
          .post(
            Uri.parse('$baseUrl/set_budget'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'budget': budget}),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        // Clear input field
        budgetController.clear();
        // Show success message
        _showSuccess('Budget set to ₹${budget.toStringAsFixed(2)}');
        // Refresh all data from server
        await loadAllData();
      } else {
        _showError('Failed to set budget');
      }
    } on FormatException {
      _showError('Please enter a valid number');
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Add an expense to the backend
  Future<void> addExpense() async {
    // Validate inputs
    if (expenseAmountController.text.isEmpty) {
      _showError('Please enter expense amount');
      return;
    }

    if (categoryController.text.isEmpty) {
      _showError('Please enter category');
      return;
    }

    try {
      final amount = double.parse(expenseAmountController.text);
      final category = categoryController.text.trim();

      if (amount <= 0) {
        _showError('Expense amount must be greater than 0');
        return;
      }

      setState(() => isLoading = true);

      // Make POST request to backend
      final response = await http
          .post(
            Uri.parse('$baseUrl/add_expense'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'amount': amount,
              'category': category,
            }),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Show warning if budget exceeded
        if (data['budget_exceeded'] == true) {
          _showWarning('⚠️ Budget Exceeded!\n'
              'Remaining: -₹${(data['total_expenses'] - data['budget']).toStringAsFixed(2)}');
        } else {
          _showSuccess(
              'Expense added! Remaining: ₹${data['remaining'].toStringAsFixed(2)}');
        }

        // Clear input fields
        expenseAmountController.clear();
        categoryController.clear();

        // Refresh all data from server
        await loadAllData();
      } else {
        _showError('Failed to add expense');
      }
    } on FormatException {
      _showError('Please enter a valid amount');
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Reset all data (budget and expenses) on the backend
  Future<void> resetBudget() async {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Data'),
        content: const Text(
            'Are you sure you want to delete all budget and expenses?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              setState(() => isLoading = true);

              try {
                // Make POST request to backend
                final response = await http
                    .post(
                      Uri.parse('$baseUrl/reset_budget'),
                    )
                    .timeout(const Duration(seconds: 5));

                if (response.statusCode == 200) {
                  _showSuccess('All data has been reset');
                  // Refresh all data from server
                  await loadAllData();
                } else {
                  _showError('Failed to reset data');
                }
              } catch (e) {
                _showError('Error: $e');
              } finally {
                setState(() => isLoading = false);
              }
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ==================== HELPER METHODS ====================

  /// Show error message using SnackBar
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show success message using SnackBar
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show warning message using SnackBar
  void _showWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ==================== BUILD UI ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ==================== BUDGET DISPLAY SECTION ====================
                  _buildBudgetCard(),
                  const SizedBox(height: 24),

                  // ==================== SET BUDGET SECTION ====================
                  _buildSetBudgetSection(),
                  const SizedBox(height: 24),

                  // ==================== ADD EXPENSE SECTION ====================
                  _buildAddExpenseSection(),
                  const SizedBox(height: 24),

                  // ==================== EXPENSES LIST SECTION ====================
                  _buildExpensesList(),
                  const SizedBox(height: 16),

                  // ==================== RESET BUTTON ====================
                  ElevatedButton.icon(
                    onPressed: resetBudget,
                    icon: const Icon(Icons.delete_sweep),
                    label: const Text('Reset All Data'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// Build the budget summary card at the top
  Widget _buildBudgetCard() {
    // Color code based on budget status
    Color cardColor = Colors.blue;
    if (budgetExceeded) {
      cardColor = Colors.red;
    } else if (remainingBudget < currentBudget * 0.2 && currentBudget > 0) {
      // Yellow if less than 20% remaining
      cardColor = Colors.orange;
    }

    return Card(
      color: cardColor.withOpacity(0.1),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Budget Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBudgetStat(
                    'Budget', '₹${currentBudget.toStringAsFixed(2)}'),
                _buildBudgetStat(
                    'Spent', '₹${totalExpenses.toStringAsFixed(2)}'),
                _buildBudgetStat(
                  'Remaining',
                  '₹${remainingBudget.toStringAsFixed(2)}',
                  color: budgetExceeded ? Colors.red : Colors.green,
                ),
              ],
            ),
            if (budgetExceeded)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Budget Exceeded!',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Helper to build individual budget stat
  Widget _buildBudgetStat(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Build the set budget input section
  Widget _buildSetBudgetSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Monthly Budget',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: budgetController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Enter budget amount',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: setBudget,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              child: const Text('Set'),
            ),
          ],
        ),
      ],
    );
  }

  /// Build the add expense input section
  Widget _buildAddExpenseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Add Expense',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        // Amount input
        TextField(
          controller: expenseAmountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Expense amount',
            prefixText: '₹ ',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Category input
        TextField(
          controller: categoryController,
          decoration: InputDecoration(
            hintText: 'Category (e.g., Food, Transport)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Add button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: addExpense,
            icon: const Icon(Icons.add),
            label: const Text('Add Expense'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  /// Build the list of expenses
  Widget _buildExpensesList() {
    if (expenses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'No expenses yet',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Expenses',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: expenses.length,
          itemBuilder: (context, index) {
            final expense = expenses[index];
            final amount = (expense['amount'] ?? 0).toDouble();
            final category = expense['category'] ?? 'Unknown';

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.withOpacity(0.3),
                  child: Text(
                    category.isNotEmpty ? category[0].toUpperCase() : '?',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(category),
                trailing: Text(
                  '₹${amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
