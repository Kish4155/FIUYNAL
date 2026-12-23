import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/api_config.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/status_chip.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppStateProvider>(context);
    final textPrimary = AppTheme.textPrimaryOf(context);
    final textMuted = AppTheme.textMutedOf(context);
    final textSecondary = AppTheme.textSecondaryOf(context);
    final surfaceLight = AppTheme.surfaceLightOf(context);
    final cardBorder = AppTheme.cardBorderOf(context);
    final primary = AppTheme.primaryOf(context);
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
                      "ATTENDANCE LEDGER & AUDIT TRAIL",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    Text(
                      "${state.attendance.length} Total Verification Logs",
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    final exportUrl = ApiConfig.exportAttendanceUrl;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Export URL: $exportUrl")),
                    );
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text("Export CSV Ledger"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: AppTheme.isDark(context) ? Colors.black : Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.filter_list, color: primary),
                  const SizedBox(width: 12),
                  Text("Filter Department: ", style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: const [
                      "All Departments",
                      "Computer Science",
                      "Electrical Eng",
                      "Mechanical Eng",
                      "Business Admin"
                    ].contains(state.selectedDepartment)
                        ? state.selectedDepartment
                        : "All Departments",
                    dropdownColor: surfaceLight,
                    underline: const SizedBox.shrink(),
                    style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                    items: const [
                      DropdownMenuItem(value: "All Departments", child: Text("All Departments")),
                      DropdownMenuItem(value: "Computer Science", child: Text("Computer Science")),
                      DropdownMenuItem(value: "Electrical Eng", child: Text("Electrical Eng")),
                      DropdownMenuItem(value: "Mechanical Eng", child: Text("Mechanical Eng")),
                      DropdownMenuItem(value: "Business Admin", child: Text("Business Admin")),
                    ],
                    onChanged: (val) {
                      if (val != null) state.setSelectedDepartment(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            if (state.attendance.isEmpty)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text("No attendance records found.", style: TextStyle(color: textMuted)),
                ),
              )
            else
              GlassCard(
                padding: EdgeInsets.zero,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.attendance.length,
                  separatorBuilder: (context, index) => Divider(color: cardBorder, height: 1),
                  itemBuilder: (context, index) {
                    final log = state.attendance[index];
                    final photoUrl = log.photoPath != null ? ApiConfig.fullImageUrl(log.photoPath) : null;
                    final confPercent = (log.confidence * 100).toStringAsFixed(1);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: surfaceLight,
                        backgroundImage: photoUrl != null && photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                        child: photoUrl == null || photoUrl.isEmpty ? Icon(Icons.person, color: textSecondary) : null,
                      ),
                      title: Row(
                        children: [
                          Text(log.studentName, style: TextStyle(fontWeight: FontWeight.bold, color: textPrimary)),
                          const SizedBox(width: 8),
                          Text("(${log.rollNo})", style: const TextStyle(color: AppTheme.blueSecondary, fontSize: 12)),
                        ],
                      ),
                      subtitle: Text(
                        "${log.department} • ${log.cameraName} (${log.cameraLocation}) • ${log.timestamp}",
                        style: TextStyle(color: textMuted, fontSize: 11),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text("$confPercent% Match", style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 12)),
                              Text(log.method, style: TextStyle(color: textMuted, fontSize: 10)),
                            ],
                          ),
                          const SizedBox(width: 16),
                          StatusChip.present(),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
