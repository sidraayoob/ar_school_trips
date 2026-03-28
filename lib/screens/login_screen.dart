import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../core/mock_data.dart';
import '../core/widgets.dart';
import '../core/main_scaffold.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  bool _obscure      = true;
  bool _loading      = false;
  String? _error;

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final ok = await context.read<AppProvider>().login(
      _emailCtrl.text.trim(), _passCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScaffold()),
      );
    } else {
      setState(() { _error = 'Incorrect email or password. Please try again.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 52),

                // ── Header ───────────────────────────────────────────────
                Center(
                  child: Column(children: [
                    // Logo
                    Container(
                      width: 88, height: 88,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: AppColors.primaryMid, width: 1.5),
                      ),
                      child: const Center(child: Text('🏛️', style: TextStyle(fontSize: 44))),
                    ),
                    const SizedBox(height: 18),
                    RichText(
                      text: const TextSpan(children: [
                        TextSpan(text: 'Gesht',
                            style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 34,
                                fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        TextSpan(text: 'AR',
                            style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 34,
                                fontWeight: FontWeight.w700, color: AppColors.primary)),
                      ]),
                    ),
                    const SizedBox(height: 6),
                    Text('Welcome back!',
                        style: Theme.of(context).textTheme.bodyMedium!
                            .copyWith(color: AppColors.textSecondary)),
                  ]),
                ),

                const SizedBox(height: 40),

                // ── Form title ────────────────────────────────────────────
                Text('Log In', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 4),
                Text('Sign in to access your AR packages',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 28),

                // ── Email ─────────────────────────────────────────────────
                AppTextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email address';
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // ── Password ──────────────────────────────────────────────
                AppTextField(
                  controller: _passCtrl,
                  label: 'Password',
                  hint: 'Enter your password',
                  obscureText: _obscure,
                  prefixIcon: Icons.lock_outline,
                  textInputAction: TextInputAction.done,
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 20, color: AppColors.textHint),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),

                // ── Forgot password link ──────────────────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                    child: const Text('Forgot password?'),
                  ),
                ),

                // ── Error ────────────────────────────────────────────────
                if (_error != null) ...[
                  const SizedBox(height: 4),
                  ErrorBanner(message: _error!),
                  const SizedBox(height: 16),
                ],

                // ── Demo hint ─────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accentSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline, color: AppColors.accent, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Demo: user@geshtar.com / any6chars\nAdmin: admin@geshtar.com / admin123',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.5),
                      ),
                    ),
                  ]),
                ),

                const SizedBox(height: 24),

                // ── Login button ─────────────────────────────────────────
                PrimaryButton(
                  onPressed: _login,
                  loading: _loading,
                  label: 'Log In',
                ),

                const SizedBox(height: 24),

                // ── Sign up ───────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?",
                        style: Theme.of(context).textTheme.bodyMedium!
                            .copyWith(color: AppColors.textSecondary)),
                    TextButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      child: const Text('Sign Up'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
