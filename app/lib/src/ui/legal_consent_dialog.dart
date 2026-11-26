import 'package:flutter/material.dart';
import '../legal/terms_and_privacy.dart';

class LegalConsentDialog extends StatefulWidget {
  final VoidCallback onAccepted;

  const LegalConsentDialog({Key? key, required this.onAccepted}) : super(key: key);

  @override
  State<LegalConsentDialog> createState() => _LegalConsentDialogState();
}

class _LegalConsentDialogState extends State<LegalConsentDialog> {
  bool _acceptedEula = false;
  bool _acceptedPrivacy = false;

  void _showDocumentSheet(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                title,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Divider(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Text(
                    content,
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Icon(Icons.verified_user_rounded, color: theme.colorScheme.primary, size: 28),
          const SizedBox(width: 12),
          const Expanded(child: Text("Bienvenido a AutoClean Buddy")),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Antes de que Buddy comience a ayudarte a optimizar tu equipo, por favor revisa y acepta nuestras condiciones de uso y política de privacidad:",
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _acceptedEula,
              onChanged: (val) => setState(() => _acceptedEula = val ?? false),
              title: InkWell(
                onTap: () => _showDocumentSheet(context, "Términos y EULA", LegalTexts.eulaAndTerms),
                child: const Text(
                  "Acepto el Contrato de Licencia (EULA) y Exención de Garantía",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _acceptedPrivacy,
              onChanged: (val) => setState(() => _acceptedPrivacy = val ?? false),
              title: InkWell(
                onTap: () => _showDocumentSheet(context, "Política de Privacidad", LegalTexts.privacyPolicy),
                child: const Text(
                  "Acepto la Política de Privacidad (procesamiento local sin lectura de contenido)",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_outlined, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      "Buddy utiliza el borrado blando (Papelera) y nunca elimina archivos del sistema operativo.",
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: (_acceptedEula && _acceptedPrivacy) ? widget.onAccepted : null,
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text("Continuar"),
        ),
      ],
    );
  }
}
