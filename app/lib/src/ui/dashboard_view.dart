import 'package:flutter/material.dart';
import '../buddy/buddy_state.dart';
import '../buddy/buddy_widget.dart';
import '../models/scan_models.dart';
import '../services/ad_service.dart';
import '../services/native_bridge.dart';
import '../services/preference_service.dart';
import 'items_review_view.dart';
import 'scheduler_view.dart';
import 'settings_view.dart';
import 'widgets/ad_banner_widget.dart';

class DashboardView extends StatefulWidget {
  final BuddyState buddyState;

  const DashboardView({Key? key, required this.buddyState}) : super(key: key);

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late bool _dryRun;
  List<ScannedItem> _currentItems = [];

  @override
  void initState() {
    super.initState();
    _dryRun = PreferenceService.instance.isDryRunDefault;
  }

  void _triggerScan({bool deepScan = false}) async {
    widget.buddyState.startScan();

    final minAge = PreferenceService.instance.minAgeDays;
    final summary = await NativeBridge.instance.scanTargets(
      minAgeDays: minAge,
      deepScan: deepScan,
    );

    if (!mounted) return;

    setState(() {
      _currentItems = summary.candidateItems;
    });

    final totalBytes = summary.candidateItems
        .where((i) => i.isSelected)
        .fold<int>(0, (sum, item) => sum + item.sizeBytes);
    final totalMB = totalBytes / (1024 * 1024);

    widget.buddyState.finishScan(totalMB, summary.candidateItems.length);
  }

  void _triggerClean() async {
    if (_currentItems.isEmpty) return;

    widget.buddyState.startCleaning(isDryRun: _dryRun);

    final freedBytes = await NativeBridge.instance.executeClean(
      _currentItems,
      isDryRun: _dryRun,
    );

    if (!mounted) return;

    final freedMB = freedBytes / (1024 * 1024);

    if (!_dryRun) {
      await PreferenceService.instance.recordCleanSession(freedBytes);
    }

    setState(() {
      _currentItems.clear();
    });

    widget.buddyState.finishCleaning(freedMB);

    // Monetization: Trigger interstitial ad if eligible (frequency capped)
    if (!_dryRun) {
      AdService.instance.showInterstitialIfEligible(onDismissed: () {
        debugPrint("Interstitial dismissed or not shown.");
      });
    }
  }

  void _triggerRewardedTurboScan() {
    AdService.instance.showRewardedAd(
      onEarnedReward: (reward) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("¡Recompensa desbloqueada! Iniciando Escaneo Turbo Profundo..."),
            backgroundColor: Colors.teal,
          ),
        );
        _triggerScan(deepScan: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text("AutoClean Buddy"),
            const SizedBox(width: 8),
            if (PreferenceService.instance.isProUser)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  "PRO",
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.schedule_rounded),
            tooltip: "Mantenimiento Programado",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SchedulerView()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: "Configuración",
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsView(
                    onSettingsChanged: () => setState(() {}),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Companion Animated Mascot
                    BuddyAvatarWidget(state: widget.buddyState),
                    const SizedBox(height: 18),

                    // Reclaimable Storage Card
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(22.0),
                        child: Column(
                          children: [
                            Text(
                              "Espacio Residual Reclamable",
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  widget.buddyState.reclaimableMB > 1024
                                      ? (widget.buddyState.reclaimableMB / 1024).toStringAsFixed(2)
                                      : widget.buddyState.reclaimableMB.toStringAsFixed(1),
                                  style: theme.textTheme.displayMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.buddyState.reclaimableMB > 1024 ? "GB" : "MB",
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Safety Switch (Dry Run)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text("Modo Seguro (Simulación / Dry-Run)"),
                              subtitle: const Text(
                                "Simula la limpieza sin alterar ni borrar físicamente el disco.",
                              ),
                              value: _dryRun,
                              onChanged: widget.buddyState.isBusy
                                  ? null
                                  : (val) => setState(() => _dryRun = val),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Primary Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: widget.buddyState.isBusy ? null : () => _triggerScan(),
                            icon: const Icon(Icons.radar_rounded),
                            label: const Text("Escanear"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: (widget.buddyState.isBusy || _currentItems.isEmpty)
                                ? null
                                : _triggerClean,
                            icon: const Icon(Icons.cleaning_services_rounded),
                            label: Text(_dryRun ? "Simular" : "Limpiar"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Rewarded Deep Scan Button (Monetization Driver)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.teal.shade700,
                      ),
                      onPressed: widget.buddyState.isBusy ? null : _triggerRewardedTurboScan,
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text("Escaneo Turbo Profundo (Desbloquear)"),
                    ),

                    if (_currentItems.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ItemsReviewView(
                                items: _currentItems,
                                onSelectionChanged: (updated) {
                                  setState(() => _currentItems = updated);
                                },
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.list_alt_rounded),
                        label: Text("Examinar ${_currentItems.length} elementos detectados"),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Persistent Banner Ad at Bottom (Google AdMob Monetization)
            const AdBannerWidget(),
          ],
        ),
      ),
    );
  }
}
