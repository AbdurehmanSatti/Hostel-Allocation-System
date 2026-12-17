import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/messages.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/common.dart';
import '../admin/admin_dashboard.dart';
import '../student/student_dashboard.dart';

/// FR-01 Login screen with a Student / Admin option.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isAdmin = false;
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _loginIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // Empty fields: show "This field is required" and don't call Supabase.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final profile = await context.read<AuthService>().signIn(
            loginId: _loginIdController.text,
            password: _passwordController.text,
            asAdmin: _isAdmin,
          );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => profile.isAdmin
              ? const AdminDashboard()
              : StudentDashboard(student: profile),
        ),
      );
    } on AppException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (_) {
      if (mounted) showMessage(context, Messages.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white status bar icons
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header: solid primary, ~35% of the screen.
            Container(
              height: screenHeight * 0.35,
              color: AppColors.primary,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bahria University Islamabad',
                      style: AppText.body.copyWith(
                          fontSize: 14, color: AppColors.onPrimaryMuted)),
                  const SizedBox(height: 6),
                  Text('Hostel Allocation System',
                      style: AppText.pageTitle.copyWith(
                          fontSize: 26, color: AppColors.onPrimary)),
                ],
              ),
            ),

            // Form
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Sign in as',
                        style: AppText.small.copyWith(fontSize: 13)),
                    const SizedBox(height: 8),
                    SegmentedButton<bool>(
                      expandedInsets: EdgeInsets.zero,
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: false, label: Text('Student')),
                        ButtonSegment(value: true, label: Text('Admin')),
                      ],
                      selected: {_isAdmin},
                      onSelectionChanged: (selection) {
                        setState(() => _isAdmin = selection.first);
                        _formKey.currentState?.reset(); // clear old errors
                      },
                    ),
                    const SizedBox(height: AppSpacing.section),
                    LabeledField(
                      label: _isAdmin ? 'Username' : 'Registration Number',
                      child: TextFormField(
                        key: const Key('loginIdField'),
                        controller: _loginIdController,
                        style: AppText.body,
                        decoration: InputDecoration(
                          hintText: _isAdmin ? 'admin01' : '01-135232-101',
                        ),
                        validator: validateRequired,
                      ),
                    ),
                    LabeledField(
                      label: 'Password',
                      child: TextFormField(
                        key: const Key('passwordField'),
                        controller: _passwordController,
                        obscureText: _hidePassword,
                        style: AppText.body,
                        decoration: InputDecoration(
                          suffixIcon: IconButton(
                            tooltip: _hidePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _hidePassword = !_hidePassword),
                          ),
                        ),
                        validator: validateRequired,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      key: const Key('loginButton'),
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const ButtonSpinner()
                          : const Text('Login'),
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
}
