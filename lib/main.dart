import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'password_cubit.dart';

// ─── Entry Point ─────────────────────────────────────────────────────────────

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Toggle Password Exercise',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: BlocProvider(
        create: (_) => PasswordCubit(),
        child: const PasswordScreen(),
      ),
    );
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F3FF),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Title
              const Text(
                'Create Password',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3D3A8F),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Must be 6+ characters, include a number & special character',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 36),

              // ── Password Field
              BlocBuilder<PasswordCubit, PasswordState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        obscureText: state.isObscured,
                        onChanged: context.read<PasswordCubit>().onPasswordChanged,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Enter your password...',
                          prefixIcon: const Icon(Icons.lock_outline),
                          // ── Toggle Icon
                          suffixIcon: IconButton(
                            icon: Icon(
                              state.isObscured
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF6C63FF),
                            ),
                            onPressed: context.read<PasswordCubit>().toggleVisibility,
                          ),
                          // ── Border changes on error
                          errorText: state.errorMessage,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: state.errorMessage != null
                                  ? Colors.red
                                  : Colors.grey.shade400,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: state.errorMessage != null
                                  ? Colors.red
                                  : const Color(0xFF6C63FF),
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ── Live validation hints
                      _ValidationHints(password: state.password),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // ── Submit Button
              BlocBuilder<PasswordCubit, PasswordState>(
                builder: (context, state) {
                  return ElevatedButton(
                    onPressed: state.isValid
                        ? () {
                            context.read<PasswordCubit>().submit();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Password is valid!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF6C63FF),
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Confirm',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Validation Hints Widget ─────────────────────────────────────────────────

class _ValidationHints extends StatelessWidget {
  final String password;

  const _ValidationHints({required this.password});

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final hasLength = password.length >= 6;
    final hasNumber = password.contains(RegExp(r'[0-9]'));
    final hasSpecial = password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=\[\]\\;/]'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HintRow(label: 'At least 6 characters', passed: hasLength),
        _HintRow(label: 'Contains a number', passed: hasNumber),
        _HintRow(label: 'Contains a special character (!@#\$...)', passed: hasSpecial),
      ],
    );
  }
}

class _HintRow extends StatelessWidget {
  final String label;
  final bool passed;

  const _HintRow({required this.label, required this.passed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: passed ? Colors.green : Colors.red.shade300,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: passed ? Colors.green : Colors.red.shade400,
            ),
          ),
        ],
      ),
    );
  }
}
