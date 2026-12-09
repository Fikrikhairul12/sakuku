import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

const _green = Color(0xFF11594D);
const _gold = Color(0xFFF5B53B);
const _cream = Color(0xFFF8F5EB);
const _ink = Color(0xFF142420);

class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final step = controller.step;
      final busy = controller.busy;
      final message = controller.message;
      final hasError = controller.hasError;
      final title = switch (step) {
        AuthStep.signIn => 'Masuk ke SakuKu',
        AuthStep.register => 'Buat akun SakuKu',
        AuthStep.verify => 'Verifikasi email',
      };

      return PopScope(
        canPop: !busy,
        child: Scaffold(
          backgroundColor: _green,
          appBar: AppBar(
            backgroundColor: _green,
            foregroundColor: Colors.white,
            title: const Text('SakuKu'),
            automaticallyImplyLeading: !busy,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Card(
                    color: _cream,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (message.isNotEmpty) ...[
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  message,
                                  style: TextStyle(
                                    color: hasError
                                        ? const Color(0xFF9C2626)
                                        : _green,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            if (step == AuthStep.signIn ||
                                step == AuthStep.register)
                              _CredentialsForm(
                                key: ValueKey(step),
                                controller: controller,
                                register: step == AuthStep.register,
                                busy: busy,
                              )
                            else ...[
                              Text(
                                'Buka link verifikasi untuk ${controller.accountEmail}, lalu kembali dan tekan tombol di bawah. Cek juga folder spam.',
                              ),
                              const SizedBox(height: 20),

                              _PrimaryButton(
                                label: 'Saya sudah verifikasi',
                                onPressed: busy
                                    ? null
                                    : controller.checkVerification,
                              ),
                              TextButton(
                                onPressed: busy ? null : controller.resendEmail,
                                child: const Text('Kirim ulang email'),
                              ),
                              TextButton(
                                onPressed: busy ? null : controller.signOut,
                                child: const Text('Gunakan akun lain'),
                              ),
                            ],
                            if (busy)
                              const Padding(
                                padding: EdgeInsets.only(top: 12),
                                child: LinearProgressIndicator(
                                  semanticsLabel: 'Sedang memproses',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _CredentialsForm extends StatefulWidget {
  const _CredentialsForm({
    super.key,
    required this.controller,
    required this.register,
    required this.busy,
  });

  final AuthController controller;
  final bool register;
  final bool busy;

  @override
  State<_CredentialsForm> createState() => _CredentialsFormState();
}

class _CredentialsFormState extends State<_CredentialsForm> {
  final _formKey = GlobalKey<FormState>();
  bool _showPassword = false;

  void _submit() {
    if (widget.busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.controller.submit();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final register = widget.register;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: controller.email,
            enabled: !widget.busy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final address = value?.trim() ?? '';
              return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)
                  ? null
                  : 'Masukkan alamat email yang valid.';
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: controller.password,
            enabled: !widget.busy,
            obscureText: !_showPassword,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: register
                ? TextInputAction.next
                : TextInputAction.done,
            autofillHints: [
              register ? AutofillHints.newPassword : AutofillHints.password,
            ],
            decoration: InputDecoration(
              labelText: 'Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _showPassword = !_showPassword),
                tooltip: _showPassword
                    ? 'Sembunyikan password'
                    : 'Tampilkan password',
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return 'Masukkan password.';
              if (register && value.length < 6) return 'Minimal 6 karakter.';
              return null;
            },
            onFieldSubmitted: register ? null : (_) => _submit(),
          ),
          if (register) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.confirmation,
              enabled: !widget.busy,
              obscureText: !_showPassword,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Ulangi password',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == controller.password.text
                  ? null
                  : 'Password tidak sama.',
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
          const SizedBox(height: 24),
          _PrimaryButton(
            label: register ? 'Daftar' : 'Masuk',
            onPressed: widget.busy ? null : _submit,
          ),
          TextButton(
            onPressed: widget.busy ? null : controller.switchForm,
            child: Text(
              register ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar',
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: _ink,
      minimumSize: const Size.fromHeight(48),
    ),
    child: Text(label),
  );
}
