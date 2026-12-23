import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/status_chip.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppStateProvider>(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textMuted = AppTheme.textMutedOf(context);
    final surfaceLight = AppTheme.surfaceLightOf(context);
    final cardBorder = AppTheme.cardBorderOf(context);
    final primary = AppTheme.primaryOf(context);
    final alertColor = AppTheme.alertOf(context);
    final accent = AppTheme.accentOf(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "SECURITY ALERTS & INTRUSION AUDIT",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    Text(
                      "${state.alerts.where((a) => !a.isResolved).length} Active Unresolved Alerts",
                      style: TextStyle(fontSize: 12, color: alertColor, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: primary),
                  onPressed: () => state.fetchAlerts(),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (state.alerts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text("No security threat alerts logged.", style: TextStyle(color: textMuted)),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.alerts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final alert = state.alerts[index];
                  final snapshotUrl = alert.snapshotPath != null ? ApiConfig.fullImageUrl(alert.snapshotPath) : "";
                  final hasSnapshot = snapshotUrl.isNotEmpty;

                  return GlassCard(
                    padding: const EdgeInsets.all(16),
                    borderColor: alert.isResolved ? cardBorder : alertColor.withOpacity(0.5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: hasSnapshot
                              ? () => _showSnapshotDialog(context, alert.alertType, alert.description, alert.cameraName, alert.timestamp, snapshotUrl)
                              : null,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 92,
                            height: 80,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: surfaceLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: alert.isResolved ? cardBorder : alertColor),
                            ),
                            child: hasSnapshot
                                ? Image.network(
                                    snapshotUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Icon(
                                      Icons.broken_image_outlined,
                                      color: alert.isResolved ? textMuted : alertColor,
                                      size: 32,
                                    ),
                                  )
                                : Icon(Icons.security, color: alert.isResolved ? textMuted : alertColor, size: 36),
                          ),
                        ),
                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    alert.alertType.toUpperCase(),
                                    style: TextStyle(
                                      color: alert.isResolved ? textMuted : alertColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  alert.isResolved ? StatusChip.inactive() : StatusChip.alert(),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                alert.description,
                                style: TextStyle(color: textPrimary, fontWeight: FontWeight.w500, fontSize: 14),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Location: ${alert.cameraName} (${alert.cameraLocation}) • ${alert.timestamp}",
                                style: TextStyle(color: textMuted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),

                        if (!alert.isResolved)
                          ElevatedButton.icon(
                            onPressed: () => state.resolveAlert(alert.id),
                            icon: const Icon(Icons.check, size: 16),
                            label: const Text("Resolve"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: AppTheme.isDark(context) ? Colors.black : Colors.white,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showSnapshotDialog(
    BuildContext context,
    String title,
    String description,
    String cameraName,
    String timestamp,
    String imageUrl,
  ) {
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textMuted = AppTheme.textMutedOf(context);
    final alertColor = AppTheme.alertOf(context);
    final surfaceLight = AppTheme.surfaceLightOf(context);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 680),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: TextStyle(color: alertColor, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: textMuted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: Container(
                    width: double.infinity,
                    color: surfaceLight,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Padding(
                        padding: const EdgeInsets.all(40),
                        child: Icon(Icons.broken_image_outlined, color: textMuted, size: 48),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(description, style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text("$cameraName • $timestamp", style: TextStyle(color: textMuted, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
