import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../../core/app_export.dart';
import '../../../services/supabase_service.dart';

class LoginFormWidget extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final Function(String) onLoginError;
  final bool startInSignUpMode;

  const LoginFormWidget({
    Key? key,
    required this.onLoginSuccess,
    required this.onLoginError,
    this.startInSignUpMode = false,
  }) : super(key: key);

  @override
  State<LoginFormWidget> createState() => _LoginFormWidgetState();
}

class _LoginFormWidgetState extends State<LoginFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isSignUpMode = false;

  @override
  void initState() {
    super.initState();
    _isSignUpMode = widget.startInSignUpMode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => _isLoading = true);

      final email = _emailController.text.trim().toLowerCase();
      final password = _passwordController.text;
      final prefs = await SharedPreferences.getInstance();
      final supabaseService = SupabaseService();

      if (_isSignUpMode) {
        final fullName = _nameController.text.trim();
        final response = await supabaseService.signUp(
          email: email,
          password: password,
          fullName: fullName,
        );
        await _cacheProfile(prefs, {
          'full_name': fullName,
          'email': email,
          'phone': 'Not provided',
          'risk_profile': null,
        });
        await prefs.setString('auth_current_user_email', email);
        if (!mounted) return;
        if (response.session == null) {
          _showMessage(
            'Account created. Please verify your email, then sign in.',
            isError: false,
          );
          setState(() => _isSignUpMode = false);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.riskProfiling);
        }
      } else {
        await supabaseService.signIn(email: email, password: password);
        final profile = await supabaseService.getUserProfile();
        if (profile != null) {
          await _cacheProfile(prefs, profile);
        }
        await prefs.setString('auth_current_user_email', email);
        if (!mounted) return;
        widget.onLoginSuccess();
      }
    } catch (e) {
      if (!mounted) return;
      widget.onLoginError('Unexpected error: ${_readableError(e)}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _cacheProfile(
    SharedPreferences prefs,
    Map<String, dynamic> profile,
  ) async {
    await prefs.setString('user_profile', jsonEncode(profile));
  }

  String _readableError(Object e) {
    final s = e.toString();
    return s.length > 160 ? s.substring(0, 160) + '…' : s;
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? AppTheme.lightTheme.colorScheme.error
            : AppTheme.lightTheme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Name field (only in sign-up mode)
          if (_isSignUpMode) ...[
            _buildTextField(
              controller: _nameController,
              label: 'Full Name',
              icon: 'person',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your full name';
                }
                return null;
              },
            ),
            SizedBox(height: 2.h),
          ],

          // Email field
          _buildTextField(
            controller: _emailController,
            label: 'Email',
            icon: 'email',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(
                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
              ).hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          SizedBox(height: 2.h),

          // Password field
          _buildTextField(
            controller: _passwordController,
            label: 'Password',
            icon: 'lock',
            obscureText: !_isPasswordVisible,
            suffixIcon: IconButton(
              icon: CustomIconWidget(
                iconName: _isPasswordVisible ? 'visibility' : 'visibility_off',
                color: AppTheme.lightTheme.colorScheme.onSurface.withValues(
                  alpha: 0.5,
                ),
                size: 5.w,
              ),
              onPressed: () {
                setState(() => _isPasswordVisible = !_isPasswordVisible);
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              if (_isSignUpMode && value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),

          // Forgot password (only in login mode)
          if (!_isSignUpMode) ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                child: Text(
                  'Forgot Password?',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],

          SizedBox(height: _isSignUpMode ? 3.h : 1.h),

          // Auth button
          SizedBox(
            width: double.infinity,
            height: 6.h,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleAuth,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2.w),
                ),
                elevation: 2,
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 5.w,
                      height: 5.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : Text(
                      _isSignUpMode ? 'Sign Up' : 'Sign In',
                      style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.onPrimary,
                      ),
                    ),
            ),
          ),

          SizedBox(height: 2.h),

          // Toggle between sign in and sign up
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isSignUpMode
                    ? 'Already have an account? '
                    : 'Don\'t have an account? ',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isSignUpMode = !_isSignUpMode;
                    _formKey.currentState?.reset();
                  });
                },
                child: Text(
                  _isSignUpMode ? 'Sign In' : 'Sign Up',
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTheme.lightTheme.textTheme.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Padding(
          padding: EdgeInsets.all(3.w),
          child: CustomIconWidget(
            iconName: icon,
            color: AppTheme.lightTheme.colorScheme.onSurface.withValues(
              alpha: 0.5,
            ),
            size: 5.w,
          ),
        ),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2.w),
          borderSide: BorderSide(
            color: AppTheme.lightTheme.colorScheme.outline.withValues(
              alpha: 0.3,
            ),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2.w),
          borderSide: BorderSide(
            color: AppTheme.lightTheme.colorScheme.outline.withValues(
              alpha: 0.3,
            ),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2.w),
          borderSide: BorderSide(
            color: AppTheme.lightTheme.colorScheme.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2.w),
          borderSide: BorderSide(color: AppTheme.lightTheme.colorScheme.error),
        ),
        filled: true,
        fillColor: AppTheme.lightTheme.colorScheme.surface,
      ),
    );
  }
}
