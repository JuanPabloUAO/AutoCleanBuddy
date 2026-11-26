import 'package:flutter/material.dart';
import '../legal/terms_and_privacy.dart';
import '../services/ad_service.dart';
import '../services/preference_service.dart';

class SettingsView extends StatefulWidget {
  final VoidCallback onSettingsChanged;

  const SettingsView({Key? key, required this.onSettingsChanged}) : super(key: key);

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late bool _isPro;
  late int _minAgeDays;
  late bool _dryRunDefault;

  @override
  void initState() {
    super.initState();
    _isPro = PreferenceService.instance.isProUser;
    _minAgeDays = PreferenceService.instance.minAgeDays;
    _dryRunDefault = PreferenceService.instance.isDryRunDefault;
  }

  void _showDocumentSheet(String title, String content) {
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
              Text(title, style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const Divider(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Text(content, style: Theme.of(ctx).textTheme.bodySmall?.copyWith(height: 1.5)),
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
    final lifetimeGB = (PreferenceService.instance.totalBytesReclaimedLifetime / (1024 * 1024 * 1024)).toStringAsFixed(2);
    final totalSessions = PreferenceService.instance.totalCleanSessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Configuración y Cuenta"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PRO UPGRADE CARD
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: _isPro ? Colors.amber : theme.colorScheme.primary.withOpacity(0.4)),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: _isPro
                      ? [Colors.amber.shade50, Colors.orange.shade50]
                      : [theme.colorScheme.primaryContainer.withOpacity(0.3), theme.colorScheme.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isPro ? Icons.star_rounded : Icons.star_border_rounded,
                        color: _isPro ? Colors.amber.shade800 : theme.colorScheme.primary,
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _isPro ? "AutoClean Buddy PRO Activo" : "Actualizar a Buddy PRO",
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isPro
                        ? "Disfrutas de una experiencia 100% libre de anuncios y acceso ilimitado a escaneos turbo en segundo plano."
                        : "Elimina todos los anuncios y desbloquea escaneos profundos programados sin límites.",
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonal(
                    onPressed: () async {
                      final newVal = !_isPro;
                      await PreferenceService.instance.setProUser(newVal);
                      AdService.instance.setProUser(newVal);
                      setState(() => _isPro = newVal);
                      widget.onSettingsChanged();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(newVal ? "¡Bienvenido a Buddy PRO!" : "Modo gratuito restaurado."),
                        ),
                      );
                    },
                    child: Text(_isPro ? "Desactivar Modo PRO (Modo Pruebas)" : "Obtener Buddy PRO (Sin Anuncios)"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // LIFETIME STATS
          Text("Estadísticas de Uso", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text("$lifetimeGB GB", style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                      const SizedBox(height: 4),
                      const Text("Liberados de por vida", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  Container(height: 40, width: 1, color: theme.colorScheme.outlineVariant),
                  Column(
                    children: [
                      Text("$totalSessions", style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.secondary)),
                      const SizedBox(height: 4),
                      const Text("Sesiones de limpieza", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // SAFETY ENGINE CONFIGURATION
          Text("Motor Heurístico y Seguridad", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ListTile(
            title: const Text("Antigüedad mínima de archivos temporales"),
            subtitle: Text("Solo se consideran candidatos los archivos con más de $_minAgeDays días de inactividad."),
            trailing: Text("$_minAgeDays d", style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Slider(
            min: 3,
            max: 30,
            divisions: 27,
            value: _minAgeDays.toDouble(),
            label: "$_minAgeDays días",
            onChanged: (val) async {
              final days = val.toInt();
              setState(() => _minAgeDays = days);
              await PreferenceService.instance.setMinAgeDays(days);
              widget.onSettingsChanged();
            },
          ),
          SwitchListTile(
            title: const Text("Modo seguro (Dry-Run) por defecto"),
            subtitle: const Text("Requiere siempre una confirmación previa antes de modificar la papelera."),
            value: _dryRunDefault,
            onChanged: (val) async {
              setState(() => _dryRunDefault = val);
              await PreferenceService.instance.setDryRunDefault(val);
              widget.onSettingsChanged();
            },
          ),
          const Divider(height: 32),

          // LEGAL & ABOUT
          Text("Información Legal", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text("Contrato de Licencia (EULA) y Exención"),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _showDocumentSheet("Términos y EULA", LegalTexts.eulaAndTerms),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text("Política de Privacidad"),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _showDocumentSheet("Política de Privacidad", LegalTexts.privacyPolicy),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text("Acerca de AutoClean Buddy"),
            subtitle: const Text("Versión 1.0.0 (Release Candidate Comercial)"),
          ),
        ],
      ),
    );
  }
}
