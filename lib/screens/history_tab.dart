import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/history_model.dart';
import '../services/firestore_service.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('dd MMM yyyy, h:mm a').format(dt);
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      final dt = DateTime(0, 0, 0, int.parse(parts[0]), int.parse(parts[1]));
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return time;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'taken': return const Color(0xFF16A34A);
      case 'missed': return const Color(0xFFEF4444);
      case 'added': return const Color(0xFF0891B2);
      case 'deleted': return const Color(0xFF94A3B8);
      case 'pending': return const Color(0xFFF59E0B);
      default: return const Color(0xFF64748B);
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'taken': return const Color(0xFFDCFCE7);
      case 'missed': return const Color(0xFFFEE2E2);
      case 'added': return const Color(0xFFE0F2FE);
      case 'deleted': return const Color(0xFFF1F5F9);
      case 'pending': return const Color(0xFFFEF3C7);
      default: return const Color(0xFFF1F5F9);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'taken': return Icons.check_circle_rounded;
      case 'missed': return Icons.cancel_rounded;
      case 'added': return Icons.add_circle_rounded;
      case 'deleted': return Icons.delete_rounded;
      case 'pending': return Icons.pending_rounded;
      default: return Icons.info_rounded;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'taken': return 'Taken';
      case 'missed': return 'Missed';
      case 'added': return 'Added';
      case 'deleted': return 'Deleted';
      case 'pending': return 'Pending';
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final firestoreService = FirestoreService();

    return StreamBuilder<List<MedHistory>>(
      stream: firestoreService.getHistoryStream(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF16A34A)));
        }

        final allHistory = snapshot.data ?? [];
        // Show only taken, missed, pending for history (exclude internal added/deleted)
        final history = allHistory.where((h) => ['taken', 'missed', 'pending'].contains(h.status)).toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats row
                    Row(
                      children: [
                        _statCard(
                          'Taken',
                          allHistory.where((h) => h.status == 'taken').length.toString(),
                          const Color(0xFF16A34A),
                          Icons.check_circle_rounded,
                        ),
                        const SizedBox(width: 10),
                        _statCard(
                          'Missed',
                          allHistory.where((h) => h.status == 'missed').length.toString(),
                          const Color(0xFFEF4444),
                          Icons.cancel_rounded,
                        ),
                        const SizedBox(width: 10),
                        _statCard(
                          'Total',
                          history.length.toString(),
                          const Color(0xFF0891B2),
                          Icons.history_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    Text('Medication History',
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Track your medication intake over time',
                        style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B))),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),

            if (history.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _emptyState(),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final h = history[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _historyCard(h),
                      );
                    },
                    childCount: history.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _statCard(String label, String count, Color color, IconData icon) {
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
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 5),
            Text(count, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: color, height: 1)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _historyCard(MedHistory h) {
    final color = _statusColor(h.status);
    final bg = _statusBg(h.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(.03), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(_statusIcon(h.status), color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h.name,
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  '${h.dosage}${h.time.isNotEmpty ? "  ·  ${_formatTime(h.time)}" : ""}',
                  style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B)),
                ),
                if (h.timestamp != null) ...[
                  const SizedBox(height: 2),
                  Text(_formatDate(h.timestamp),
                      style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF94A3B8))),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
            child: Text(_statusLabel(h.status),
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ),
        ],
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
              child: const Icon(Icons.history_rounded, size: 48, color: Color(0xFF16A34A)),
            ),
            const SizedBox(height: 20),
            Text('No history yet',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A))),
            const SizedBox(height: 8),
            Text('Your taken and missed medicine records will appear here',
                style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B)),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
