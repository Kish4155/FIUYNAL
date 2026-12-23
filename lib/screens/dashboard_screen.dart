import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/mjpeg_viewer.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_chip.dart';
import '../models/camera_model.dart';
import '../models/alert_model.dart';
import 'enrollment_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int? _selectedCameraId;
  bool _showViolations = true;

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppStateProvider>(context);
    final stats = state.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stats.unresolvedAlerts > 0) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppTheme.alertGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "${stats.unresolvedAlerts} Security Alert(s) Require Immediate Attention!",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],

          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 1000
                  ? 5
                  : constraints.maxWidth > 700
                      ? 3
                      : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.3,
                children: [
                  StatCard(
                    title: "Active Students",
                    value: "${stats.totalStudents}",
                    subtext: "Enrolled: ${stats.enrolledStudents}",
                    icon: Icons.school_rounded,
                    iconColor: AppTheme.cyanPrimary,
                  ),
                  StatCard(
                    title: "Active Cameras",
                    value: "${stats.activeCameras}/${stats.totalCameras}",
                    subtext: "Live Feeds Online",
                    icon: Icons.videocam_rounded,
                    iconColor: AppTheme.accentNeon,
                  ),
                  StatCard(
                    title: "Present Today",
                    value: "${stats.presentToday}",
                    subtext: "Unique Facial Scans",
                    icon: Icons.how_to_reg_rounded,
                    iconColor: AppTheme.blueSecondary,
                  ),
                  StatCard(
                    title: "Attendance Rate",
                    value: "${stats.attendanceRate}%",
                    subtext: "Campus Coverage",
                    icon: Icons.pie_chart_rounded,
                    iconColor: AppTheme.purpleAccent,
                  ),
                  StatCard(
                    title: "Unresolved Alerts",
                    value: "${stats.unresolvedAlerts}",
                    subtext: "Security Events",
                    icon: Icons.notifications_active_rounded,
                    iconColor: AppTheme.alertRed,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildLiveSurveillanceSection(state)),
                    const SizedBox(width: 20),
                    Expanded(flex: 2, child: _buildRecentActivitySection(context, state)),
                  ],
                );
              }
              return Column(
                children: [
                  _buildLiveSurveillanceSection(state),
                  const SizedBox(height: 20),
                  _buildRecentActivitySection(context, state),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLiveSurveillanceSection(AppStateProvider state) {
    final allCameras = state.cameras;
    final activeCameras = allCameras.where((c) => c.status == "Active").toList();
    final primary = AppTheme.primaryOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final textMuted = AppTheme.textMutedOf(context);
    final surfaceLight = AppTheme.surfaceLightOf(context);
    final cardBorder = AppTheme.cardBorderOf(context);
    final alertColor = AppTheme.alertOf(context);
    final accent = AppTheme.accentOf(context);

    CameraModel? displayCam;
    if (_selectedCameraId != null) {
      displayCam = allCameras.where((c) => c.id == _selectedCameraId).firstOrNull;
    }
    displayCam ??= activeCameras.isNotEmpty ? activeCameras.first : allCameras.firstOrNull;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.live_tv_rounded, color: primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "PRIMARY SECURITY FEED",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary),
                  ),
                ],
              ),
              if (allCameras.isNotEmpty)
                DropdownButton<int>(
                  value: displayCam?.id,
                  dropdownColor: surfaceLight,
                  style: TextStyle(color: primary, fontSize: 11, fontWeight: FontWeight.bold),
                  underline: const SizedBox.shrink(),
                  items: allCameras.map((c) {
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Text("${c.name} (${c.status})"),
                    );
                  }).toList(),
                  onChanged: (newId) {
                    if (newId != null) setState(() => _selectedCameraId = newId);
                  },
                )
              else
                StatusChip.inactive(),
            ],
          ),
          const SizedBox(height: 16),
          if (displayCam != null && displayCam.status == "Active")
            MjpegViewer(cameraId: displayCam.id, height: 320)
          else if (displayCam != null)
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cardBorder),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.videocam_off_outlined, color: alertColor, size: 36),
                    const SizedBox(height: 8),
                    Text(
                      "${displayCam.name.toUpperCase()} IS INACTIVE",
                      style: TextStyle(color: textSecondary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => state.toggleCamera(displayCam!.id),
                      child: Text("Activate Feed", style: TextStyle(color: accent)),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              height: 260,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cardBorder),
              ),
              child: Center(
                child: Text(
                  "No Cameras Configured In System",
                  style: TextStyle(color: textMuted, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentActivitySection(BuildContext context, AppStateProvider state) {
    final recentLogs = state.attendance.take(5).toList();
    final recentAlerts = state.alerts.take(6).toList();
    final primary = AppTheme.primaryOf(context);
    final accent = AppTheme.accentOf(context);
    final alertColor = AppTheme.alertOf(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textMuted = AppTheme.textMutedOf(context);
    final surfaceLight = AppTheme.surfaceLightOf(context);
    final cardBorder = AppTheme.cardBorderOf(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _showViolations ? Icons.warning_amber_rounded : Icons.history_rounded,
                color: _showViolations ? alertColor : accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _showViolations ? "VIOLATION SNAPSHOTS" : "RECENT FACIAL SCANS",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!_showViolations)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EnrollmentScreen()),
                    );
                  },
                  child: Text("+ Enroll", style: TextStyle(color: primary, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: surfaceLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _showViolations = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: _showViolations ? alertColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          "Violations (${state.alerts.length})",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _showViolations ? Colors.white : textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _showViolations = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: !_showViolations ? primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          "Facial Scans (${state.attendance.length})",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: !_showViolations
                                ? (AppTheme.isDark(context) ? Colors.black : Colors.white)
                                : textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_showViolations)
            recentAlerts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text("No violation snapshots recorded yet.", style: TextStyle(color: textMuted)),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentAlerts.length,
                    separatorBuilder: (context, index) => Divider(color: cardBorder, height: 1),
                    itemBuilder: (context, index) {
                      final alert = recentAlerts[index];
                      final snapshotUrl = alert.snapshotPath != null ? ApiConfig.fullImageUrl(alert.snapshotPath) : "";
                      final hasSnapshot = snapshotUrl.isNotEmpty;

                      return InkWell(
                        onTap: hasSnapshot ? () => _showSnapshotDialog(context, alert, snapshotUrl) : null,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 68,
                                height: 50,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: surfaceLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: alert.isResolved ? cardBorder : alertColor.withOpacity(0.7),
                                  ),
                                ),
                                child: hasSnapshot
                                    ? Image.network(
                                        snapshotUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.broken_image_outlined,
                                          color: alert.isResolved ? textMuted : alertColor,
                                          size: 22,
                                        ),
                                      )
                                    : Icon(
                                        Icons.security_rounded,
                                        color: alert.isResolved ? textMuted : alertColor,
                                        size: 22,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      alert.alertType,
                                      style: TextStyle(
                                        color: alert.isResolved ? textMuted : alertColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "${alert.cameraName} • ${alert.timestamp}",
                                      style: TextStyle(color: textMuted, fontSize: 10),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (hasSnapshot)
                                Icon(Icons.zoom_in_rounded, color: textMuted, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
                  )
          else if (recentLogs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text("No facial attendance recorded yet today.", style: TextStyle(color: textMuted)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentLogs.length,
              separatorBuilder: (context, index) => Divider(color: cardBorder, height: 1),
              itemBuilder: (context, index) {
                final log = recentLogs[index];
                final photoUrl = log.photoPath != null ? ApiConfig.fullImageUrl(log.photoPath) : "";
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: surfaceLight,
                    backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                    child: photoUrl.isEmpty ? Icon(Icons.person, color: AppTheme.textSecondaryOf(context)) : null,
                  ),
                  title: Text(
                    log.studentName,
                    style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: Text(
                    "${log.rollNo} • ${log.cameraLocation}",
                    style: TextStyle(color: textMuted, fontSize: 11),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "${(log.confidence * 100).toStringAsFixed(1)}%",
                      style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showSnapshotDialog(BuildContext context, AlertModel alert, String imageUrl) {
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
                      alert.alertType.toUpperCase(),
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
              Text(alert.description, style: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text("${alert.cameraName} (${alert.cameraLocation}) • ${alert.timestamp}", style: TextStyle(color: textMuted, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
