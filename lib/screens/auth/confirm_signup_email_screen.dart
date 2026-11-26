import 'dart:async';

import 'package:flutter/material.dart';

import '../../controller/controller.cadastrar.dart';
import '../../controller/controller.login.dart';
import '../../frontend/pages/personalizarPerfil_page.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ConfirmSignupEmailScreen extends StatefulWidget {
  const ConfirmSignupEmailScreen({
    super.key,
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  State<ConfirmSignupEmailScreen> createState() =>
      _ConfirmSignupEmailScreenState();
}

class _ConfirmSignupEmailScreenState extends State<ConfirmSignupEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tokenController = TextEditingController();
  final _cadastroController = CadastroController();

  bool _isLoading = false;
  bool _isResending = false;
  int _resendCountdown = 30;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown <= 1) {
        timer.cancel();
        setState(() => _resendCountdown = 0);
      } else {
        setState(() => _resendCountdown--);
      }
    });
  }

  Future<void> _resendCode() async {
    if (_isResending || _resendCountdown > 0) return;

    setState(() => _isResending = true);
    try {
      await _cadastroController.reenviarCodigo(widget.email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Novo código enviado para seu e-mail.'),
          ),
        );
        setState(() => _resendCountdown = 30);
        _startResendTimer();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  Future<void> _confirmEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _cadastroController.confirmarCadastro(
        email: widget.email,
        token: _tokenController.text,
      );
      await LoginController().entrar(
        login: widget.email,
        senha: widget.password,
      );
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const personalizarPerfilPage(),
          ),
          (_) => false,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(
            Icons.arrow_back_ios,
            size: 20,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 408),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Confirme seu e-mail',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Enviamos um código de seis dígitos para ${widget.email}. '
                      'Digite-o abaixo para confirmar seu e-mail e criar sua conta. '
                      'O código expira em 15 minutos.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: _tokenController,
                      label: 'Código de confirmação',
                      hint: '000000',
                      prefixIcon: Icons.pin_outlined,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      validator: (value) => value == null ||
                              !RegExp(r'^\d{6}$').hasMatch(value.trim())
                          ? 'Digite o código de 6 dígitos'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'Confirmar e criar conta',
                      isLoading: _isLoading,
                      onPressed: _confirmEmail,
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: _resendCountdown > 0
                          ? 'Reenviar código em $_resendCountdown s'
                          : 'Reenviar código',
                      isLoading: _isResending,
                      isEnabled: _resendCountdown == 0,
                      isOutlined: true,
                      icon: Icons.refresh,
                      onPressed: _resendCode,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
