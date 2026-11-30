import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/user_provider.dart';
import '../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscureText = true;
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  String _getCleanErrorMessage(dynamic e) {
    String error = e.toString();
    if (error.contains('invalid-credential') || error.contains('user-not-found') || error.contains('wrong-password')) {
      return 'Incorrect email or password.';
    } else if (error.contains('network-request-failed')) {
      return 'Please check your internet connection.';
    } else if (error.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    }
    return error.replaceAll(RegExp(r'\[.*?\]\s*'), '').replaceFirst('Exception: ', '');
  }

  void _login() async {
    HapticFeedback.lightImpact();
    if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMsg = "Please enter your email address and password");
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() { _isLoading = true; _errorMsg = null; });
      try {
        await Provider.of<UserProvider>(context, listen: false).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
        if (mounted) {
          var user = Provider.of<UserProvider>(context, listen: false).user;
          if (user != null && user.monthlyIncome > 0) {
            Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
          } else {
            Navigator.pushNamedAndRemoveUntil(context, '/onboarding', (route) => false);
          }
        }
      } catch (e) {
        if (mounted) setState(() => _errorMsg = _getCleanErrorMessage(e));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _loginWithGoogle() async {
    HapticFeedback.lightImpact();
    setState(() { _isLoading = true; _errorMsg = null; });
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.signInWithGoogle();
      var user = userProvider.user;
      if (user != null) {
        if (!mounted) return;
        if (user.monthlyIncome > 0) {
          Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
        } else {
          Navigator.pushNamedAndRemoveUntil(context, '/onboarding', (route) => false);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _errorMsg = _getCleanErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _loginWithApple() async {
    HapticFeedback.lightImpact();
    setState(() { _isLoading = true; _errorMsg = null; });
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.signInWithApple();
      var user = userProvider.user;
      if (user != null) {
        if (!mounted) return;
        if (user.monthlyIncome > 0) {
          Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
        } else {
          Navigator.pushNamedAndRemoveUntil(context, '/onboarding', (route) => false);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _errorMsg = _getCleanErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. Brand Consistency Header
                const Icon(
                  Icons.show_chart_rounded,
                  size: 64,
                  color: Color(0xFF1A3C34),
                ),
                const SizedBox(height: 16),
                Text(
                  'FinAdvisor',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: const Color(0xFF1A3C34),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Welcome back to your wealth journey',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFA0AEC0),
                  ),
                ),
                const SizedBox(height: 40),

                // 5. Form Wrapper (No Background Card)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (_errorMsg != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _errorMsg!,
                                    style: TextStyle(color: Colors.red.shade700, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // 2. Premium Input Fields
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            labelStyle: TextStyle(color: const Color(0xFF1A3C34).withOpacity(0.6)),
                            filled: false,
                            border: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1A3C34), width: 2),
                            ),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Please enter email' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscureText,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(color: const Color(0xFF1A3C34).withOpacity(0.6)),
                            filled: false,
                            border: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF1A3C34), width: 2),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off, color: Theme.of(context).hintColor),
                              onPressed: () => setState(() => _obscureText = !_obscureText),
                            ),
                          ),
                          validator: (val) => val == null || val.isEmpty ? 'Please enter password' : null,
                        ),
                        
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              if (_emailController.text.trim().isEmpty) {
                                setState(() => _errorMsg = "Please enter your email to reset password");
                                return;
                              }
                              try {
                                await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text.trim());
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset email sent')));
                              } catch (e) { if (mounted) setState(() => _errorMsg = e.toString().replaceFirst(RegExp(r'\[.*\] '), ''));
                              }
                            },
                            style: TextButton.styleFrom(
                              minimumSize: const Size(120, 48),
                              foregroundColor: Theme.of(context).colorScheme.primary,
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                              child: Text('Forgot Password?'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // 3. Interactive Loading Button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            backgroundColor: const Color(0xFF1A3C34),
                            disabledBackgroundColor: const Color(0xFF1A3C34).withOpacity(0.7),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Text(
                                  'Sign In',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                        
                        const SizedBox(height: 24),
                        Row(
                          children: const [
                            Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('OR', style: TextStyle(color: Color(0xFFA0AEC0), fontSize: 12)),
                            ),
                            Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                          ],
                        ),
                        const SizedBox(height: 24),



                        // 4. Social Login Options
                        OutlinedButton.icon(
                          onPressed: _isLoading ? null : _loginWithGoogle,
                          icon: Icon(Icons.g_mobiledata, size: 28, color: Theme.of(context).textTheme.bodyMedium?.color),
                          label: Text('Continue with Google', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            side: BorderSide(color: Theme.of(context).dividerColor),
                            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _isLoading ? null : _loginWithApple,
                          icon: Icon(Icons.apple, size: 24, color: Theme.of(context).textTheme.bodyMedium?.color),
                          label: Text('Continue with Apple', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 56),
                            side: BorderSide(color: Theme.of(context).dividerColor),
                            shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pushReplacementNamed(context, '/signup'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF718096)),
                  child: RichText(
                    text: TextSpan(
                      text: "Don't have an account? ",
                      style: const TextStyle(color: Color(0xFF718096)),
                      children: [
                        TextSpan(
                          text: "Sign Up",
                          style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
