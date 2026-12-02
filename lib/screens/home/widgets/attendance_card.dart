import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/attendance_record.dart';
import 'photo_viewer.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, required this.record});
  final AttendanceRecord? record;

  String _duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '$hours jam ${minutes.toString().padLeft(2, '0')} menit';
  }

  @override
  Widget build(BuildContext context) {
    if (record == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: Color(0xFF1759C7),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum ada presensi',
                      style: TextStyle(
                        color: Color(0xFF17345F),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ambil foto untuk mencatat waktu masuk.',
                      style: TextStyle(color: Color(0xFF7B8BA3), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final time = DateFormat('HH:mm', 'id_ID');
    final checkout = record!.checkOutTime;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    checkout == null
                        ? 'Aktivitas hari ini'
                        : 'Presensi selesai',
                    style: const TextStyle(
                      color: Color(0xFF17345F),
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: checkout == null
                        ? const Color(0xFFE8F7EF)
                        : const Color(0xFFEAF2FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    checkout == null ? 'Berlangsung' : 'Lengkap',
                    style: TextStyle(
                      color: checkout == null
                          ? const Color(0xFF21834B)
                          : const Color(0xFF1759C7),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _AttendanceTime(
              icon: Icons.login_rounded,
              label: 'Waktu masuk',
              value: time.format(record!.checkInTime),
              color: const Color(0xFF22A06B),
              photo: record!.checkInPhotoPath,
              onTap: () => PhotoViewer.open(context, record!.checkInPhotoPath),
            ),
            if (checkout != null) ...[
              const Padding(
                padding: EdgeInsets.only(left: 20),
                child: SizedBox(
                  height: 18,
                  child: VerticalDivider(width: 1, color: Color(0xFFDCE6F2)),
                ),
              ),
              _AttendanceTime(
                icon: Icons.logout_rounded,
                label: 'Waktu pulang',
                value: time.format(checkout),
                color: const Color(0xFFEF9B2D),
                photo: record!.checkOutPhotoPath,
                onTap: () =>
                    PhotoViewer.open(context, record!.checkOutPhotoPath),
              ),
            ],
            if (record!.totalHours != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F7FC),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timelapse_rounded,
                        size: 18,
                        color: Color(0xFF1759C7),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Total durasi',
                        style: TextStyle(
                          color: Colors.blueGrey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _duration(record!.totalHours!),
                        style: const TextStyle(
                          color: Color(0xFF17345F),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceTime extends StatelessWidget {
  const _AttendanceTime({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.photo,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 19, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Color(0xFF7B8BA3), fontSize: 11),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF17345F),
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: _attendancePhoto(photo),
        ),
      ),
    ],
  );
}

Widget _attendancePhoto(String? path) {
  if (path == null || !File(path).existsSync()) {
    return Container(
      width: 54,
      height: 54,
      color: const Color(0xFFF1F5FA),
      child: const Icon(Icons.image_outlined, color: Color(0xFF9AA9BD)),
    );
  }
  return Image.file(File(path), height: 54, width: 54, fit: BoxFit.cover);
}
