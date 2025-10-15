// In lib/src/features/auth/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../application/login_cubit.dart';
import '../../application/login_state.dart';
import '../widgets/custom_input_field.dart';
// Importa los otros archivos que crearás a continuación

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Login'),
        ),
        body: const LoginForm(),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordObscured = true;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<LoginCubit>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final double logoSize = isLandscape ? 180.0 : 300.0;

    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Acceso correcto!')),
          );
          _emailController.clear();
          _passwordController.clear();
          // TODO: Navegar a la pantalla principal
        } else if (state is LoginError) {
          _passwordController.clear();
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 24),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Error de Autenticación',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: Text(state.message),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Aceptar'),
                ),
              ],
            ),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Logo responsive
          Align(
            alignment: Alignment.center,
            child: SizedBox(
              height: logoSize,
              width: logoSize,
              child: Image.asset('assets/images/logo_app.png'),
            ),
          ),
          const SizedBox(height: 16),
          // Formulario
          Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                BlocBuilder<LoginCubit, LoginState>(
                  buildWhen: (prev, curr) => (prev is LoginLoading) != (curr is LoginLoading),
                  builder: (context, state) {
                    final isLoading = state is LoginLoading;
                    return Column(
                      children: [
                        CustomInputField(
                          label: 'Email Address',
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_passwordFocusNode);
                          },
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            final reg = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                            if (text.isEmpty) return 'Email is required';
                            if (!reg.hasMatch(text)) return 'Please enter a valid email';
                            return null;
                          },
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        CustomInputField(
                          label: 'Password',
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submitForm(),
                          obscureText: _isPasswordObscured,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordObscured ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: isLoading
                                ? null
                                : () {
                                    setState(() {
                                      _isPasswordObscured = !_isPasswordObscured;
                                    });
                                  },
                          ),
                          validator: (value) {
                            final text = value ?? '';
                            if (text.isEmpty) return 'Password is required';
                            if (text.length < 6) return 'Password must be at least 6 characters';
                            final hasLetter = RegExp(r'[A-Za-z]').hasMatch(text);
                            final hasDigit = RegExp(r'\d').hasMatch(text);
                            if (!(hasLetter && hasDigit)) {
                              return 'Use letters and numbers';
                            }
                            return null;
                          },
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        CheckboxListTile(
                          title: const Text('Remember Me'),
                          value: context.read<LoginCubit>().state.isRememberMeChecked,
                          onChanged: isLoading
                              ? null
                              : (newValue) {
                                  context.read<LoginCubit>().toggleRememberMe(newValue ?? false);
                                },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 24),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isLoading
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.transparent,
                                  width: isLoading ? 3 : 0,
                                ),
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  shape: const StadiumBorder(),
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                ),
                                onPressed: isLoading ? null : _submitForm,
                                child: isLoading
                                    ? const Text('')
                                    : const Text('Login'),
                              ),
                            ),
                            if (isLoading)
                              Positioned.fill(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: SizedBox(
                                    height: 4,
                                    child: LinearProgressIndicator(
                                      color: Theme.of(context).colorScheme.primary,
                                      backgroundColor: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (isLoading)
                          const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text('Procesando...', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}
