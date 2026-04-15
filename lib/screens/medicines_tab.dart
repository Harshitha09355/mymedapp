import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/medicine_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import 'add_medicine_screen.dart';

class MedicinesTab extends StatefulWidget {
  const MedicinesTab({super.key});

  @override
  State<MedicinesTab> createState() => _MedicinesTabState();
}

class _MedicinesTabState extends State<MedicinesTab> {
  final _firestoreService = FirestoreService();
  final _notifService = NotificationService();

  final List<Color> _pillColors = const [
    Color(0xFF16A34A),
    Color(0xFF059669),
    Color(0xFF0891B2),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
    Color(0xFFCA8A04),
  ];

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      final dt = DateTime(0, 0, 0, int.parse(parts[0]), int.parse(parts[1]));
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return time;
    }
  }

  Future<void> _toggleTaken(Medicine med) async {
    final newVal = !med.taken;
    await _firestoreService.updateMedicineTaken(med.id, newVal, med);

    if (newVal) {
      _notifService.cancelNotification(med.id.hashCode);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${med.name} marked as taken!',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } else {
      await _notifService.scheduleNotification(
        id: med.id.hashCode,
        medicineName: med.name,
        dosage: med.dosage,
        time: med.time,
      );
    }
  }

  Future<void> _deleteMedicine(Medicine med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Medicine', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Remove "${med.name}" from your schedule?',
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF64748B))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins(color: const Color(0xFF64748B))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: GoogleFonts.poppins(color: const Color(0xFFEF4444), fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _firestoreService.deleteMedicine(med.id, med);
      _notifService.cancelNotification(med.id.hashCode);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🗑️ ${med.name} removed',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            backgroundColor: const Color(0xFF64748B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<List<Medicine>>(
      stream: _firestoreService.getMedicinesStream(uid),
      builder: (context, snapshot) {
        final medicines = snapshot.data ?? [];
        final takenCount = medicines.where((m) => m.taken).length;
        final pendingCount = medicines.where((m) => !m.taken).length;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    Row(
                      children: [
                        _summaryCard('Total', medicines.length.toString(), const Color(0xFF16A34A), Icons.medication_rounded),
                        const SizedBox(width: 10),
                        _summaryCard('Taken', takenCount.toString(), const Color(0xFF059669), Icons.check_circle_rounded),
                        const SizedBox(width: 10),
                        _summaryCard('Pending', pendingCount.toString(), const Color(0xFFF59E0B), Icons.pending_actions_rounded),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Add Medicine Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const AddMedicineScreen())),
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text('Add New Medicine'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Today label
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Today's Schedule",
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                        Text(
                          DateFormat('EEE, dd MMM').format(DateTime.now()),
                          style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            if (snapshot.connectionState == ConnectionState.waiting)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: Color(0xFF16A34A))),
              )
            else if (medicines.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _emptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _medicineCard(medicines[i], i),
                    ),
                    childCount: medicines.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _summaryCard(String label, String count, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [BoxShadow(color: color.withOpacity(.07), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(count, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: color, height: 1)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _medicineCard(Medicine med, int index) {
    final color = _pillColors[index % _pillColors.length];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: med.taken ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Opacity(
        opacity: med.taken ? 0.7 : 1.0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Pill Icon
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.medication_rounded, color: color, size: 26),
              ),
              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(med.name,
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${med.dosage}  ·  ${med.frequency}',
                        style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B))),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Time badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_formatTime(med.time),
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF16A34A))),
              ),
              const SizedBox(width: 8),

              // Actions
              Column(
                children: [
                  _iconBtn(
                    icon: med.taken ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                    color: med.taken ? const Color(0xFF16A34A) : const Color(0xFF16A34A),
                    bg: med.taken ? const Color(0xFFDCFCE7) : const Color(0xFFF0FDF4),
                    onTap: () => _toggleTaken(med),
                    tooltip: med.taken ? 'Mark pending' : 'Mark taken',
                  ),
                  const SizedBox(height: 6),
                  _iconBtn(
                    icon: Icons.delete_outline_rounded,
                    color: const Color(0xFFEF4444),
                    bg: const Color(0xFFFEE2E2),
                    onTap: () => _deleteMedicine(med),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBtn({required IconData icon, required Color color, required Color bg, required VoidCallback onTap, String? tooltip}) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: tooltip ?? '',
        child: Container(
          width: 34, height: 34,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.medication_rounded, size: 48, color: Color(0xFF16A34A)),
            ),
            const SizedBox(height: 20),
            Text('No medicines added yet',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A))),
            const SizedBox(height: 8),
            Text('Tap the button above to add your first medicine reminder',
                style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B)),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
