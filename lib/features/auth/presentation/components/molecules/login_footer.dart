import 'package:flutter/material.dart';

class LoginFooter extends StatelessWidget {
  final VoidCallback? onCreateAccount;
  final VoidCallback? onForgotPassword;

  const LoginFooter({super.key, this.onCreateAccount, this.onForgotPassword});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        // Links de ação
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: onCreateAccount,
              child: Text(
                'Criar conta',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              width: 1,
              height: 14,
              color: scheme.outline,
              margin: const EdgeInsets.symmetric(horizontal: 8),
            ),
            TextButton(
              onPressed: onForgotPassword,
              child: Text(
                'Esqueci a senha',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Termos
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
              children: [
                const TextSpan(text: 'Ao continuar, você concorda com nossos '),
                TextSpan(
                  text: 'termos de Uso',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const TextSpan(text: '\ne '),
                TextSpan(
                  text: 'Política de Privacidade',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
