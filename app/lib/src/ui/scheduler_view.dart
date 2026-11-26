import 'package:flutter/material.dart';

class SchedulerView extends StatefulWidget {
  const SchedulerView({Key? key}) : super(key: key);

  @override
  State<SchedulerView> createState() => _SchedulerViewState();
}

class _SchedulerViewState extends State<SchedulerView> {
  bool _enabled = true;
  int _frequencyPerWeek = 2;
  bool _onlyIdle = true;
  bool _onlyCharging = true;
  final TimeOfDay _preferredTime = const TimeOfDay(hour: 3, minute: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mantenimiento Programado"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            title: const Text(
              "Activar Limpieza en Segundo Plano",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              "Buddy realizará inspecciones preventivas silenciosas mientras no usas el equipo.",
            ),
            value: _enabled,
            onChanged: (val) => setState(() => _enabled = val),
          ),
          const Divider(height: 32),

          Text(
            "Frecuencia Semanal",
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text("1 vez / sem")),
              ButtonSegment(value: 2, label: Text("2 veces / sem")),
            ],
            selected: {_frequencyPerWeek},
            onSelectionChanged: _enabled
                ? (set) => setState(() => _frequencyPerWeek = set.first)
                : null,
          ),
          const SizedBox(height: 24),

          Text(
            "Condiciones del Sistema",
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            title: const Text("Solo cuando el equipo esté inactivo"),
            subtitle: const Text("Evita consumir CPU o I/O mientras estás trabajando o jugando."),
            value: _onlyIdle,
            onChanged: _enabled ? (v) => setState(() => _onlyIdle = v ?? true) : null,
          ),
          CheckboxListTile(
            title: const Text("Solo cuando esté conectado a corriente"),
            subtitle: const Text("Protege la batería en laptops y dispositivos móviles."),
            value: _onlyCharging,
            onChanged: _enabled ? (v) => setState(() => _onlyCharging = v ?? true) : null,
          ),
          const SizedBox(height: 24),

          Card(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: theme.colorScheme.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      _frequencyPerWeek == 2
                          ? "Próximas ejecuciones estimadas: Miércoles y Domingos a las ${_preferredTime.format(context)}."
                          : "Próxima ejecución estimada: Domingos a las ${_preferredTime.format(context)}.",
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
