import 'package:flutter/material.dart';
import 'student_dashboard_screen.dart';
import 'admin_dashboard_screen.dart';
import '../widgets/app_scope.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isRegistering = false;
  bool _obscureLoginPassword = true;
  bool _obscureRegPassword = true;
  bool _obscureRegConfirmPassword = true;

  // Single Master Admin Credentials (Fixed - No Admin Registration Allowed)
  static const String masterAdminEmail = 'admin@lab.com';
  static const String masterAdminPassword = '123456';

  // Login Form Controllers & Key
  final _loginFormKey = GlobalKey<FormState>();
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  String _loginRole = 'Student';

  // Student Registration Form Controllers & Key
  final _regFormKey = GlobalKey<FormState>();
  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regConfirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_loginFormKey.currentState!.validate()) {
      final email = _loginEmailController.text.trim().toLowerCase();
      final password = _loginPasswordController.text;
      final role = _loginRole;
      final labData = LabScope.of(context);

      // ---------------- 1. ADMIN LOGIN VERIFICATION ----------------
      if (role.contains('Admin') || role.contains('Faculty')) {
        if (email == masterAdminEmail.toLowerCase() && password == masterAdminPassword) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Admin Login Successful! Welcome Master Admin.'),
              backgroundColor: Colors.lightBlue,
              duration: Duration(seconds: 2),
            ),
          );
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => AdminDashboardScreen(username: email),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.security, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(child: Text('Invalid Admin Credentials! Use email "admin@lab.com" and password "123456".')),
                ],
              ),
              backgroundColor: Colors.red[800],
              duration: const Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      // ---------------- 2. STUDENT LOGIN VERIFICATION ----------------
      if (!labData.isStudentRegistered(email)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Student "$email" is NOT registered! Please click "Register here" below.')),
              ],
            ),
            backgroundColor: Colors.red[800],
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }

      if (!labData.validateStudent(email, password)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.lock_outline, color: Colors.white),
                SizedBox(width: 8),
                Text('Incorrect Student password! Please check password and try again.'),
              ],
            ),
            backgroundColor: Colors.red[800],
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }

      // Student Login Success
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Student Login Successful! Welcome $email.'),
          backgroundColor: Colors.green[700],
          duration: const Duration(seconds: 2),
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => StudentDashboardScreen(username: email),
        ),
      );
    }
  }

  void _handleStudentRegistration() async {
    if (_regFormKey.currentState!.validate()) {
      final email = _regEmailController.text.trim().toLowerCase();
      final password = _regPasswordController.text;
      final labData = LabScope.of(context);

      // Prevent registering already existing student email
      if (labData.isStudentRegistered(email)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Student Email "$email" is ALREADY registered! Registration is once only. Please log in.')),
              ],
            ),
            backgroundColor: Colors.orange[800],
          ),
        );
        setState(() => _isRegistering = false);
        _loginEmailController.text = email;
        _loginRole = 'Student';
        return;
      }

      // Save Student to Permanent Storage
      await labData.registerStudent(email, password);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Registration completed for ${_regNameController.text.trim()}! Please log in.')),
              ],
            ),
            backgroundColor: Colors.green[700],
            duration: const Duration(seconds: 4),
          ),
        );

        // Return to Login Form with pre-filled email
        setState(() {
          _isRegistering = false;
          _loginEmailController.text = email;
          _loginPasswordController.clear();
          _loginRole = 'Student';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const amberThemeColor = Color(0xFF0288D1);
    final labData = LabScope.of(context);

    // Auto-fill last registered student email if empty
    if (_loginEmailController.text.isEmpty && labData.lastRegisteredStudentEmail != null) {
      _loginEmailController.text = labData.lastRegisteredStudentEmail!;
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Column(
        children: [
          // ---------------- TOP AMBER HEADER BAR ----------------
          Container(
            height: 56,
            width: double.infinity,
            color: amberThemeColor,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.science, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Chemistry Laboratory',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.home, color: Colors.white),
                  tooltip: 'Home',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // ---------------- MAIN BACKGROUND & FLOATING CARD ----------------
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    'https://images.unsplash.com/photo-1532187863486-abf9dbad1b69?w=1600',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1E293B)),
                  ),
                ),
                Positioned.fill(
                  child: Container(color: Colors.black.withValues(alpha: 0.35)),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Card(
                        color: Colors.white,
                        surfaceTintColor: Colors.white,
                        elevation: 12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 34.0),
                          child: _isRegistering
                              ? _buildStudentRegistrationForm(amberThemeColor)
                              : _buildLoginForm(amberThemeColor, labData),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- LAB LOGIN FORM ----------------
  Widget _buildLoginForm(Color amberColor, LabData labData) {
    return Form(
      key: _loginFormKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lab Login',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: amberColor,
            ),
          ),
          const SizedBox(height: 22),

          // Role Selector (Student vs Admin)
          DropdownButtonFormField<String>(
            initialValue: _loginRole,
            dropdownColor: Colors.white,
            decoration: InputDecoration(
              labelText: 'Role',
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            items: ['Student', 'Faculty / Admin']
                .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _loginRole = val);
            },
          ),
          const SizedBox(height: 16),

          // Email Field
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _loginEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: _loginRole == 'Student' ? 'apollo@gmail.com' : 'admin@lab.com',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF0288D1)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: amberColor, width: 2),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter your email';
                  if (!val.contains('@') || !val.contains('.')) return 'Please enter a valid email';
                  return null;
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Password Field
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _loginPasswordController,
                obscureText: _obscureLoginPassword,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF0288D1)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureLoginPassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () => setState(() => _obscureLoginPassword = !_obscureLoginPassword),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: amberColor, width: 2),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Please enter your password';
                  if (val.length < 6) return 'Password must be at least 6 characters';
                  return null;
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _handleLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: amberColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 2,
            ),
            child: const Text(
              'Login',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Not registered? ', style: TextStyle(fontSize: 13, color: Colors.grey)),
              GestureDetector(
                onTap: () => setState(() => _isRegistering = true),
                child: const Text(
                  'Student Register here',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- STUDENT REGISTRATION FORM (STUDENTS ONLY) ----------------
  Widget _buildStudentRegistrationForm(Color amberColor) {
    return Form(
      key: _regFormKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Student Registration',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: amberColor,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Registration is for Students only. Master Admin login is fixed.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 20),

          // Full Name
          TextFormField(
            controller: _regNameController,
            decoration: InputDecoration(
              labelText: 'Student Full Name',
              hintText: 'John Doe',
              prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF0288D1)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Please enter your full name';
              if (val.trim().length < 3) return 'Name must be at least 3 characters';
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Student Email Address
          TextFormField(
            controller: _regEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Student Email Address',
              hintText: 'apollo@gmail.com',
              prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF0288D1)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Please enter student email';
              if (!val.contains('@') || !val.contains('.')) return 'Please enter a valid email address';
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Create Password
          TextFormField(
            controller: _regPasswordController,
            obscureText: _obscureRegPassword,
            decoration: InputDecoration(
              labelText: 'Create Password',
              hintText: 'Min 6 characters',
              prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF0288D1)),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureRegPassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Please create a password';
              if (val.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Confirm Password
          TextFormField(
            controller: _regConfirmPasswordController,
            obscureText: _obscureRegConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              hintText: 'Re-enter password',
              prefixIcon: const Icon(Icons.lock_reset, color: Color(0xFF0288D1)),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureRegConfirmPassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _obscureRegConfirmPassword = !_obscureRegConfirmPassword),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Please confirm your password';
              if (val != _regPasswordController.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _handleStudentRegistration,
            style: ElevatedButton.styleFrom(
              backgroundColor: amberColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 2,
            ),
            child: const Text(
              'Register Student Account',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Already registered? ', style: TextStyle(fontSize: 13, color: Colors.grey)),
              GestureDetector(
                onTap: () => setState(() => _isRegistering = false),
                child: const Text(
                  'Login here',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}