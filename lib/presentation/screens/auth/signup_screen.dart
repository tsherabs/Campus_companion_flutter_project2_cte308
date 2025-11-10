import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/themes/colors.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onSignUpSuccess;
  final VoidCallback onBackToLogin;

  const SignUpScreen({
    super.key,
    required this.onSignUpSuccess,
    required this.onBackToLogin,
  });

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _fullNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  String _selectedDepartment = '';
  String _selectedYear = '';
  String _selectedSemester = '';

  final List<String> _departments = [
    'Civil Engineering',
    'Information Technology',
    'Architecture'
  ];

  final List<String> _years = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    '5th Year'
  ];

  final List<String> _semesters = [
    'Autumn',
    'Summer'
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _studentIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidInput() {
    return _fullNameController.text.length >= 2 &&
        _studentIdController.text.length >= 3 &&
        _passwordController.text.length >= 6 &&
        _passwordController.text == _confirmPasswordController.text &&
        _selectedDepartment.isNotEmpty &&
        _selectedYear.isNotEmpty &&
        _selectedSemester.isNotEmpty;
  }

  void _signUp() {
    if (_isValidInput()) {
      final email = '${_studentIdController.text.trim()}.cst@rub.edu.bt';

      if (!email.endsWith('.cst@rub.edu.bt')) {
        // TODO: Show error snackbar
        print('You must use a college email!');
        return;
      }

      context.read<AuthProvider>().signUp(
        email: email,
        password: _passwordController.text,
        studentId: _studentIdController.text.trim(),
        fullName: _fullNameController.text.trim(),
        department: _selectedDepartment,
        year: _selectedYear,
        semester: _selectedSemester,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final signUpState = authProvider.authState;

    // Handle signup success
    if (authProvider.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onSignUpSuccess();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.primaryTeal, // FIXED
      body: Stack(
        children: [
          // Main Content
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 60),

                // Back Button and Title
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: widget.onBackToLogin,
                        icon: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Create Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Sign Up Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Title
                        Text(
                          'Join Campus Companion',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create your student account',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Full Name Field
                        TextField(
                          controller: _fullNameController,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            errorText: _fullNameController.text.isNotEmpty &&
                                _fullNameController.text.length < 2
                                ? 'Name must be at least 2 characters'
                                : null,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 16),

                        // Student ID Field
                        TextField(
                          controller: _studentIdController,
                          decoration: InputDecoration(
                            labelText: 'Student ID',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            errorText: _studentIdController.text.isNotEmpty &&
                                _studentIdController.text.length < 3
                                ? 'Student ID must be at least 3 characters'
                                : null,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 16),

                        // Department Dropdown
                        DropdownButtonFormField<String>(
                          value: _selectedDepartment.isEmpty ? null : _selectedDepartment,
                          decoration: InputDecoration(
                            labelText: 'Department',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          items: _departments.map((String department) {
                            return DropdownMenuItem(
                              value: department,
                              child: Text(department),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedDepartment = newValue ?? '';
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a department';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Year Dropdown
                        DropdownButtonFormField<String>(
                          value: _selectedYear.isEmpty ? null : _selectedYear,
                          decoration: InputDecoration(
                            labelText: 'Year',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          items: _years.map((String year) {
                            return DropdownMenuItem(
                              value: year,
                              child: Text(year),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedYear = newValue ?? '';
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Semester Dropdown
                        DropdownButtonFormField<String>(
                          value: _selectedSemester.isEmpty ? null : _selectedSemester,
                          decoration: InputDecoration(
                            labelText: 'Semester',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          items: _semesters.map((String semester) {
                            return DropdownMenuItem(
                              value: semester,
                              child: Text(semester),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedSemester = newValue ?? '';
                            });
                          },
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _passwordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _passwordVisible = !_passwordVisible;
                                });
                              },
                            ),
                            errorText: _passwordController.text.isNotEmpty &&
                                _passwordController.text.length < 6
                                ? 'Password must be at least 6 characters'
                                : null,
                          ),
                          obscureText: !_passwordVisible,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password Field
                        TextField(
                          controller: _confirmPasswordController,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _confirmPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _confirmPasswordVisible = !_confirmPasswordVisible;
                                });
                              },
                            ),
                            errorText: _confirmPasswordController.text.isNotEmpty &&
                                _passwordController.text != _confirmPasswordController.text
                                ? 'Passwords do not match'
                                : null,
                          ),
                          obscureText: !_confirmPasswordVisible,
                          onChanged: (_) => setState(() {}),
                        ),

                        const SizedBox(height: 16),

                        // Required fields validation
                        if ((_selectedDepartment.isEmpty || _selectedYear.isEmpty || _selectedSemester.isEmpty) &&
                            (_fullNameController.text.isNotEmpty || _studentIdController.text.isNotEmpty || _passwordController.text.isNotEmpty))
                          Text(
                            'Please select department, year, and semester',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),

                        const SizedBox(height: 16),

                        // Error Message
                        if (signUpState.error != null)
                          Text(
                            signUpState.error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),

                        const SizedBox(height: 24),

                        // Create Account Button
                        ElevatedButton(
                          onPressed: (!_isValidInput() || signUpState.isLoading) ? null : _signUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal, // FIXED
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: signUpState.isLoading
                              ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Back to Login
                        TextButton(
                          onPressed: widget.onBackToLogin,
                          child: Text(
                            'Already have an account? Sign In',
                            style: TextStyle(
                              color: AppColors.primaryTeal, // FIXED
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}