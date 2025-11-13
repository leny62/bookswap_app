import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/custom_button.dart';
import 'home_navigation_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  Timer? _timer;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    // Start checking for verification
    _startVerificationCheck();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startVerificationCheck() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (_isChecking) return;
      
      setState(() {
        _isChecking = true;
      });

      final authProvider = context.read<AuthProvider>();
      final isVerified = await authProvider.checkEmailVerified();

      if (!mounted) return;

      if (isVerified) {
        _timer?.cancel();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeNavigationScreen()),
        );
      }

      setState(() {
        _isChecking = false;
      });
    });
  }

  Future<void> _resendVerification() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.sendEmailVerification();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Verification email sent!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userEmail = authProvider.user?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Verification'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: AppTheme.accentYellow.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.email,
                  size: 60,
                  color: AppTheme.accentYellow,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Verify Your Email',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'We\'ve sent a verification email to:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textGray,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                userEmail,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.accentYellow,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(
                'Please check your email and click the verification link to continue.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textGray,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (_isChecking)
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.accentYellow,
                  ),
                )
              else
                Column(
                  children: [
                    CustomButton(
                      text: 'Resend Verification Email',
                      onPressed: _resendVerification,
                      isOutlined: true,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        _timer?.cancel();
                        authProvider.signOut();
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      child: const Text('Back to Sign In'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
