import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/attendance_record.dart';
import '../../home/widgets/photo_viewer.dart';

class RecordCard extends StatelessWidget {
  const RecordCard({super.key, required this.record});
  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat("EEEE, d MMMM yyyy", 'id_ID').format(record.date);
    final time = DateFormat('HH:mm', 'id_ID');
    final checkout = record.checkOutTime;
    String duration = '';
    if (record.totalHours != null) {
      final hours = record.totalHours!.inHours;
      final minutes = record.totalHours!.inMinutes.remainder(60);
      duration = '$hours jam ${minutes.toString().padLeft(2, '0')} menit';
    }

    Widget thumbnail = Container(
      height: 68,
      width: 68,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.photo_outlined, color: Color(0xFF1759C7)),
    );
    if (record.checkInPhotoPath != null &&
        File(record.checkInPhotoPath!).existsSync()) {
      thumbnail = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(
          File(record.checkInPhotoPath!),
          height: 68,
          width: 68,
          fit: BoxFit.cover,
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => PhotoViewer.open(context, record.checkInPhotoPath),
              child: thumbnail,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date,
                    style: const TextStyle(
                      color: Color(0xFF17345F),
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 9),
                  _TimeLine(
                    label: 'Masuk',
                    value: time.format(record.checkInTime),
                  ),
                  const SizedBox(height: 5),
                  _TimeLine(
                    label: 'Pulang',
                    value: checkout == null
                        ? 'Belum pulang'
                        : time.format(checkout),
                  ),
                  if (duration.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        duration,
                        style: const TextStyle(
                          color: Color(0xFF1759C7),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeLine extends StatelessWidget {
  const _TimeLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 48,
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFF7B8BA3), fontSize: 11),
        ),
      ),
      Text(
        value,
        style: const TextStyle(
          color: Color(0xFF344B6B),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
