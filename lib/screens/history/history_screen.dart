import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/attendance_record.dart';
import '../../services/attendance_service.dart';
import '../../services/auth_services.dart';
import 'widgets/record_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.authServices,
    required this.attendanceService,
  });
  final AuthServices authServices;
  final AttendanceService attendanceService;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  StreamSubscription<List<AttendanceRecord>>? _subscription;
  List<AttendanceRecord> _records = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    final uid = widget.authServices.currentUser?.uid;
    if (uid != null) {
      _subscription = widget.attendanceService
          .getAttendanceRecords(uid)
          .listen(
            (records) {
              records.sort((a, b) => b.checkInTime.compareTo(a.checkInTime));
              setState(() {
                _records = records;
                _error = null;
              });
            },
            onError: (Object error) {
              setState(() => _error = 'Gagal memuat riwayat: $error');
            },
          );
    } else {
      _error = 'Sesi akun tidak ditemukan.';
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat presensi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
            )
          : _records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        size: 36,
                        color: Color(0xFF1759C7),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Belum ada riwayat',
                      style: TextStyle(
                        color: Color(0xFF17345F),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Catatan presensi Anda akan muncul di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF7B8BA3)),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: _records.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) => RecordCard(record: _records[index]),
            ),
    );
  }
}
