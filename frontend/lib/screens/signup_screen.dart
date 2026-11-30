import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  bool _obscureText = true;
  bool _isLoading = false;
  String? _errorMsg;
  bool _agreeTerms = false;
  bool _agreeData = false;

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
  String _getCleanErrorMessage(dynamic e) {
    String error = e.toString();
    if (error.contains('email-already-in-use')) {
      return 'This email is already registered.';
    } else if (error.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    } else if (error.contains('weak-password')) {
      return 'Password is too weak. Please use a stronger one.';
    } else if (error.contains('network-request-failed')) {
      return 'Please check your internet connection.';
    }
    return error.replaceAll(RegExp(r'\[.*?\]\s*'), '').replaceFirst('Exception: ', '');
  }

  void _nextPage() {
    if (_currentPage == 0 && _emailController.text.isEmpty) {
      setState(() => _errorMsg = 'Please enter an email address');
      return;
    }
    if (_currentPage == 1 && _passwordController.text.length < 8) {
      setState(() => _errorMsg = 'Password must be at least 8 characters');
      return;
    }
    if (_currentPage == 2 && _nameController.text.isEmpty) {
      setState(() => _errorMsg = 'Please enter your name');
      return;
    }
    if (_currentPage == 3 && (!_agreeTerms || !_agreeData)) {
      setState(() => _errorMsg = 'You must agree to all terms to proceed');
      return;
    }

    setState(() => _errorMsg = null);
    FocusScope.of(context).unfocus();

    if (_currentPage < 3) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOutCubic);
      setState(() => _currentPage++);
    } else {
      _signup();
    }
  }

  void _prevPage() {
    setState(() => _errorMsg = null);
    FocusScope.of(context).unfocus();
    if (_currentPage > 0) {
      _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOutCubic);
      setState(() => _currentPage--);
    } else {
      Navigator.pop(context);
    }
  }

  void _signup() async {
    HapticFeedback.lightImpact();
    setState(() { _isLoading = true; _errorMsg = null; });
    try {
      await Provider.of<UserProvider>(context, listen: false).signup(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/verify-email');
      }
    } catch (e) {
      if (mounted) setState(() => _errorMsg = _getCleanErrorMessage(e));
      _pageController.jumpToPage(0);
      setState(() => _currentPage = 0);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _prevPage,
        ),
        title: Text('Step ${_currentPage + 1} of 4', style: const TextStyle(fontSize: 16)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: const Color(0xFFF8F7F4),
              color: const Color(0xFF1A3C34),
            ),
            if (_errorMsg != null)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                color: Colors.red.shade50,
                child: Text(_errorMsg!, style: TextStyle(color: Colors.red.shade700)),
              ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildEmailStep(),
                  _buildPasswordStep(),
                  _buildNameStep(),
                  _buildTermsStep(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("What's your email?", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("We'll use this to keep your account secure.", style: TextStyle(color: Color(0xFF757575), fontSize: 16)),
          const SizedBox(height: 32),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "you@example.com", 
              border: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1A3C34), width: 2)),
            ),
            onSubmitted: (_) => _nextPage(),
          ),
          const Spacer(),
          _buildNextButton("Continue"),
        ],
      ),
    );
  }

  Widget _buildPasswordStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Create a password", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Make it at least 8 characters long.", style: TextStyle(color: Color(0xFF757575), fontSize: 16)),
          const SizedBox(height: 32),
          TextField(
            controller: _passwordController,
            obscureText: _obscureText,
            autofocus: true,
            decoration: InputDecoration(
              hintText: "Password",
              border: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1A3C34), width: 2)),
              suffixIcon: IconButton(
                icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off, color: const Color(0xFF1A3C34)),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              )
            ),
            onSubmitted: (_) => _nextPage(),
          ),
          const Spacer(),
          _buildNextButton("Continue"),
        ],
      ),
    );
  }

  Widget _buildNameStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("What should we call you?", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("This helps us personalize your experience.", style: TextStyle(color: Color(0xFF757575), fontSize: 16)),
          const SizedBox(height: 32),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "First Name", 
              border: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E8F0))),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF1A3C34), width: 2)),
            ),
            onSubmitted: (_) => _nextPage(),
          ),
          const Spacer(),
          _buildNextButton("Continue"),
        ],
      ),
    );
  }

  Widget _buildTermsStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Almost there!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Review and accept our terms to create your account.", style: TextStyle(color: Color(0xFF757575), fontSize: 16)),
          const SizedBox(height: 32),
          
          CheckboxListTile(
            value: _agreeTerms,
            onChanged: (val) => setState(() => _agreeTerms = val ?? false),
            title: const Text('I agree to the Terms of Service and Privacy Policy.'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            value: _agreeData,
            onChanged: (val) => setState(() => _agreeData = val ?? false),
            title: const Text('I explicitly consent to FinAdvisor processing my financial data to provide personalized AI insights, as per the DPDP Act.'),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),

          const Spacer(),
          _buildNextButton("Create Account", isLoading: _isLoading),
        ],
      ),
    );
  }

  Widget _buildNextButton(String text, {bool isLoading = false}) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : _nextPage,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A3C34), 
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        child: isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
