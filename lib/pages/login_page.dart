import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobx/mobx.dart';
import 'package:sbccapp/assets.dart';
import 'package:sbccapp/core/service_locator.dart';
import 'package:sbccapp/shared_widgets/theme_button.dart';
import 'package:sbccapp/shared_widgets/theme_text_field.dart';
import 'package:sbccapp/stores/user.store.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _userStore = locator<UserStore>();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    reaction<bool>((_) => _userStore.isLoggedIn, (isLoggedIn) {
      if (isLoggedIn) {
        if (_userStore.isApprovalRequired) {
          context.go('/confirmation');
        } else {
          context.go('/home');
        }
      }
    });
    _emailController.text = 'staff@test.com';
    _passwordController.text = '123456';
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null; // Clear any previous error
      });

      try {
        await _userStore.login(email: _emailController.text, password: _passwordController.text);
      } catch (e) {
        if (mounted) {
          setState(() {
            _errorMessage = e.toString();
          });
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(Images.sbcLogo.assetName, width: 150, height: 100),
              const SizedBox(height: 32),
              ThemeEmailField(
                controller: _emailController,
                onChanged: (value) {
                  // Clear error when user starts typing
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              ThemePasswordField(
                controller: _passwordController,
                onChanged: (value) {
                  // Clear error when user starts typing
                  if (_errorMessage != null) {
                    setState(() {
                      _errorMessage = null;
                    });
                  }
                },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade600, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade700, fontSize: 14))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ThemeButton(
                text: 'Login',
                onPressed: _isLoading ? null : _handleLogin,
                isLoading: _isLoading,
                leadingIcon: Icons.login,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
