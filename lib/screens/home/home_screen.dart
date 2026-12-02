import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/attendance_record.dart';
import '../../services/attendance_service.dart';
import '../../services/auth_services.dart';
import '../../services/storage_services.dart';
import '../history/history_screen.dart';
import 'widgets/attendance_card.dart';
import 'widgets/camera_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.authServices,
    this.attendanceService,
    this.photoStorage,
  });

  final AuthServices authServices;
  final AttendanceService? attendanceService;
  final PhotoStorage? photoStorage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final AttendanceService _attendance;
  late final PhotoStorage _photos;
  StreamSubscription<AttendanceRecord?>? _subscription;
  AttendanceRecord? _today;
  bool _loading = false;
  String? _streamError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _attendance = widget.attendanceService ?? AttendanceService();
    _photos = widget.photoStorage ?? StorageServices();
    _listen();
  }

  void _listen() {
    _subscription?.cancel();
    final uid = widget.authServices.currentUser?.uid;
    if (uid == null) {
      setState(
        () => _streamError = 'Sesi akun tidak ditemukan. Masuk kembali.',
      );
      return;
    }
    _subscription = _attendance
        .getTodayRecordStream(uid)
        .listen(
          (record) {
            if (!mounted) return;
            setState(() {
              _today = record;
              _streamError = null;
            });
          },
          onError: (Object error) {
            if (!mounted) return;
            setState(() => _streamError = 'Gagal memuat presensi: $error');
          },
        );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _listen();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _checkIn(String sourcePath) async {
    final uid = widget.authServices.currentUser?.uid;
    if (uid == null) {
      _snack('Sesi akun tidak ditemukan. Masuk kembali.');
      await widget.authServices.signOut();
      return;
    }
    setState(() => _loading = true);
    try {
      final photoPath = await _photos.savePhoto(sourcePath, 'checkin');
      final now = DateTime.now();
      final date = DateTime(now.year, now.month, now.day);
      final record = AttendanceRecord(
        id: now.microsecondsSinceEpoch.toString(),
        userId: uid,
        checkInTime: now,
        date: date,
        checkInPhotoPath: photoPath,
      );
      await _attendance.createAttendanceRecord(record);
      _snack('Presensi masuk berhasil disimpan');
    } catch (error) {
      _snack('Gagal menyimpan presensi masuk: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _checkOut(String sourcePath) async {
    final uid = widget.authServices.currentUser?.uid;
    if (uid == null) {
      _snack('Sesi akun tidak ditemukan. Masuk kembali.');
      await widget.authServices.signOut();
      return;
    }
    if (_today == null || _today!.checkOutTime != null) return;
    setState(() => _loading = true);
    try {
      final photoPath = await _photos.savePhoto(sourcePath, 'checkout');
      final updated = _today!.copyWith(
        checkOutTime: DateTime.now(),
        checkOutPhotoPath: photoPath,
      );
      await _attendance.updateAttendanceRecord(updated);
      _snack('Presensi pulang berhasil disimpan');
    } catch (error) {
      _snack('Gagal menyimpan presensi pulang: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm == true) await widget.authServices.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.authServices.currentUser?.email ?? '';
    final now = DateTime.now();
    final dateLabel = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 20, 18, 22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF164CA8), Color(0xFF2876E8)],
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1759C7).withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.fact_check_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'PRESENSI DIGITAL',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _logout,
                        tooltip: 'Keluar',
                        icon: const Icon(Icons.logout_rounded),
                        color: Colors.white,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(
                    dateLabel.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 11,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    DateFormat('HH:mm').format(now),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.account_circle_outlined,
                        size: 16,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          email,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _SectionHeading(
              title: 'Presensi hari ini',
              subtitle: 'Pantau waktu masuk dan pulang Anda',
            ),
            const SizedBox(height: 12),
            if (_streamError != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_streamError!),
                ),
              ),
            AttendanceCard(record: _today),
            const SizedBox(height: 16),
            if (_today == null)
              CameraButton(
                label: 'Masuk',
                loading: _loading,
                onCaptured: _checkIn,
              )
            else if (_today!.checkOutTime == null)
              CameraButton(
                label: 'Pulang',
                loading: _loading,
                onCaptured: _checkOut,
              ),
            const SizedBox(height: 14),
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HistoryScreen(
                      authServices: widget.authServices,
                      attendanceService: _attendance,
                    ),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(18),
                  child: Row(
                    children: [
                      _HistoryIcon(),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Riwayat presensi',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Lihat catatan kehadiran sebelumnya',
                              style: TextStyle(
                                color: Color(0xFF77859B),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: Color(0xFF77859B),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Color(0xFF17345F),
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        style: const TextStyle(color: Color(0xFF7B8BA3), fontSize: 12),
      ),
    ],
  );
}

class _HistoryIcon extends StatelessWidget {
  const _HistoryIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: const Color(0xFFEAF2FF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Icon(Icons.history_rounded, color: Color(0xFF1759C7)),
  );
}
