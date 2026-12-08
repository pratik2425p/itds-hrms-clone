import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'serverpod_service.dart';

class AttendanceTrackerService extends ChangeNotifier {
  static final AttendanceTrackerService _instance = AttendanceTrackerService._internal();
  factory AttendanceTrackerService() => _instance;
  AttendanceTrackerService._internal();

  bool _isLoading = false;
  bool _isCheckedIn = false;
  bool _isCheckedOut = false;
  bool _isOnBreak = false;
  int _punchOutCount = 0;

  String? _inTime;
  String? _outTime;
  String? _workingHours;
  String _status = 'NOT_STARTED'; // 'NOT_STARTED', 'WORKING', 'ON_BREAK', 'COMPLETED'

  DateTime? _firstPunchInTime;
  DateTime? _latestPunchOutTime;
  DateTime? _activeBreakStartTime;

  int _totalBreakMinutes = 0;
  String _totalBreakFormatted = '00h 00m';

  int _netWorkingMinutes = 0;
  int _remainingMinutes = 480; // 8 hours target (480 mins)
  String _remainingDurationStr = '08h 00m';
  String _elapsedDurationStr = '00:00:00';
  String _currentBreakElapsedStr = '00:00:00';

  List<Map<String, dynamic>> _breaks = [];
  List<Map<String, dynamic>> _events = [];

  Timer? _tickerTimer;

  bool get isLoading => _isLoading;
  bool get isCheckedIn => _isCheckedIn;
  bool get isCheckedOut => _isCheckedOut;
  bool get isOnBreak => _isOnBreak;
  int get punchOutCount => _punchOutCount;

  String? get inTime => _inTime;
  String? get outTime => _outTime;
  String? get workingHours => _workingHours;
  String get status => _status;

  DateTime? get firstPunchInTime => _firstPunchInTime;
  DateTime? get latestPunchOutTime => _latestPunchOutTime;
  DateTime? get activeBreakStartTime => _activeBreakStartTime;

  int get totalBreakMinutes => _totalBreakMinutes;
  String get totalBreakFormatted => _totalBreakFormatted;

  int get netWorkingMinutes => _netWorkingMinutes;
  int get remainingMinutes => _remainingMinutes;
  String get remainingDurationStr => _remainingDurationStr;
  String get elapsedDurationStr => _elapsedDurationStr;
  String get currentBreakElapsedStr => _currentBreakElapsedStr;

  List<Map<String, dynamic>> get breaks => List.unmodifiable(_breaks);
  List<Map<String, dynamic>> get events => List.unmodifiable(_events);

  /// Target progress fraction (0.0 to 1.0) towards 8 hours
  double get targetProgress => (_netWorkingMinutes / 480.0).clamp(0.0, 1.0);

  /// Load today's comprehensive attendance state from Serverpod backend
  Future<void> initTodayAttendance(String employeeCode) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final dateStr = DateFormat('yyyy-MM-dd').format(now);
      final altDateStr = DateFormat('dd-MM-yyyy').format(now);

      var summary = await ServerpodService().getAttendanceSummary(
        employeeCode: employeeCode,
        dateStr: dateStr,
      );

      // Fallback check alternative date format if empty
      if (summary['firstPunchIn'] == null && summary['status'] == 'NOT_STARTED') {
        final altSummary = await ServerpodService().getAttendanceSummary(
          employeeCode: employeeCode,
          dateStr: altDateStr,
        );
        if (altSummary['firstPunchIn'] != null) {
          summary = altSummary;
        }
      }

      _parseSummary(summary);

      // Also load event history
      try {
        final evts = await ServerpodService().getAttendanceEvents(
          employeeCode: employeeCode,
          dateStr: dateStr,
        );
        _events = evts;
      } catch (_) {}
    } catch (e) {
      debugPrint('Error loading today attendance summary: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _parseSummary(Map<String, dynamic> summary) {
    _status = summary['status']?.toString() ?? 'NOT_STARTED';
    _isOnBreak = summary['isOnBreak'] == true;
    _punchOutCount = int.tryParse(summary['punchOutCount']?.toString() ?? '0') ?? 0;

    final inRaw = summary['firstPunchIn'];
    _firstPunchInTime = inRaw != null ? DateTime.tryParse(inRaw.toString())?.toLocal() : null;
    _inTime = summary['firstPunchInFormatted']?.toString();

    final outRaw = summary['latestPunchOut'];
    _latestPunchOutTime = outRaw != null ? DateTime.tryParse(outRaw.toString())?.toLocal() : null;
    _outTime = summary['latestPunchOutFormatted']?.toString();

    final breakStartRaw = summary['activeBreakStartTime'];
    _activeBreakStartTime = breakStartRaw != null ? DateTime.tryParse(breakStartRaw.toString())?.toLocal() : null;

    _totalBreakMinutes = int.tryParse(summary['totalBreakMinutes']?.toString() ?? '0') ?? 0;
    _totalBreakFormatted = summary['totalBreakFormatted']?.toString() ?? '00h 00m';

    _netWorkingMinutes = int.tryParse(summary['netWorkingMinutes']?.toString() ?? '0') ?? 0;
    _workingHours = summary['netWorkingHours']?.toString() ?? '00h 00m';

    _remainingMinutes = int.tryParse(summary['remainingMinutes']?.toString() ?? '480') ?? 480;
    _remainingDurationStr = summary['remainingFormatted']?.toString() ?? '08h 00m';

    if (summary['breaks'] is List) {
      _breaks = (summary['breaks'] as List).map((b) => b as Map<String, dynamic>).toList();
    } else {
      _breaks = [];
    }

    _isCheckedIn = _firstPunchInTime != null;
    _isCheckedOut = _status == 'COMPLETED';

    if (_status == 'WORKING' || _status == 'ON_BREAK') {
      _startTimer();
    } else {
      _stopTimer();
      _formatCompletedElapsed();
    }
  }

  /// Mark Punch In with actual date & timestamp
  Future<Map<String, dynamic>> punchIn({
    required String employeeCode,
    required String dateStr,
    DateTime? checkInDateTime,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final punchTime = checkInDateTime ?? DateTime.now();
      final res = await ServerpodService().recordPunchIn(
        employeeCode: employeeCode,
        timestamp: punchTime,
        dateStr: dateStr,
      );

      await initTodayAttendance(employeeCode);
      return res;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias for punchIn
  Future<Map<String, dynamic>> checkIn({
    required String employeeCode,
    String? inTime,
    required String dateStr,
    DateTime? checkInDateTime,
  }) async {
    return await punchIn(
      employeeCode: employeeCode,
      dateStr: dateStr,
      checkInDateTime: checkInDateTime,
    );
  }

  /// Mark Punch Out (supports multiple punch outs; latest is final punch out)
  Future<Map<String, dynamic>> punchOut({
    required String employeeCode,
    required String dateStr,
    DateTime? checkOutDateTime,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final punchTime = checkOutDateTime ?? DateTime.now();
      final res = await ServerpodService().recordPunchOut(
        employeeCode: employeeCode,
        timestamp: punchTime,
        dateStr: dateStr,
      );

      await initTodayAttendance(employeeCode);
      return res;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Start Break
  Future<Map<String, dynamic>> startBreak({
    required String employeeCode,
    required String dateStr,
    DateTime? breakStartTime,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = breakStartTime ?? DateTime.now();
      final res = await ServerpodService().recordBreakStart(
        employeeCode: employeeCode,
        timestamp: now,
        dateStr: dateStr,
      );

      await initTodayAttendance(employeeCode);
      return res;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// End Break
  Future<Map<String, dynamic>> endBreak({
    required String employeeCode,
    required String dateStr,
    DateTime? breakEndTime,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final now = breakEndTime ?? DateTime.now();
      final res = await ServerpodService().recordBreakEnd(
        employeeCode: employeeCode,
        timestamp: now,
        dateStr: dateStr,
      );

      await initTodayAttendance(employeeCode);
      return res;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startTimer() {
    _stopTimer();
    _updateLiveElapsed();
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateLiveElapsed();
    });
  }

  void _stopTimer() {
    _tickerTimer?.cancel();
    _tickerTimer = null;
  }

  void _formatCompletedElapsed() {
    final hours = (_netWorkingMinutes ~/ 60).toString().padLeft(2, '0');
    final mins = (_netWorkingMinutes % 60).toString().padLeft(2, '0');
    _elapsedDurationStr = '$hours:$mins:00';
    _currentBreakElapsedStr = '00:00:00';
  }

  void _updateLiveElapsed() {
    if (_firstPunchInTime == null) {
      _elapsedDurationStr = '00:00:00';
      _currentBreakElapsedStr = '00:00:00';
      notifyListeners();
      return;
    }

    final now = DateTime.now();

    if (_isOnBreak && _activeBreakStartTime != null) {
      // Break duration ticking
      final breakDiff = now.difference(_activeBreakStartTime!);
      final bH = breakDiff.inHours.toString().padLeft(2, '0');
      final bM = (breakDiff.inMinutes % 60).toString().padLeft(2, '0');
      final bS = (breakDiff.inSeconds % 60).toString().padLeft(2, '0');
      _currentBreakElapsedStr = '$bH:$bM:$bS';

      // Net work elapsed is paused during break
      final gross = now.difference(_firstPunchInTime!);
      final netSeconds = (gross.inSeconds - (_totalBreakMinutes * 60 + breakDiff.inSeconds)).clamp(0, 86400);
      final wH = (netSeconds ~/ 3600).toString().padLeft(2, '0');
      final wM = ((netSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
      final wS = (netSeconds % 60).toString().padLeft(2, '0');
      _elapsedDurationStr = '$wH:$wM:$wS';
    } else {
      // Working timer ticking
      final gross = now.difference(_firstPunchInTime!);
      final netSeconds = (gross.inSeconds - (_totalBreakMinutes * 60)).clamp(0, 86400);
      final wH = (netSeconds ~/ 3600).toString().padLeft(2, '0');
      final wM = ((netSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
      final wS = (netSeconds % 60).toString().padLeft(2, '0');
      _elapsedDurationStr = '$wH:$wM:$wS';
      _currentBreakElapsedStr = '00:00:00';

      // Update net working minutes and remaining time live
      _netWorkingMinutes = netSeconds ~/ 60;
      _remainingMinutes = (480 - _netWorkingMinutes).clamp(0, 480);
      final remH = (_remainingMinutes ~/ 60).toString().padLeft(2, '0');
      final remM = (_remainingMinutes % 60).toString().padLeft(2, '0');
      _remainingDurationStr = _remainingMinutes == 0 ? '00h 00m (Target Met)' : '${remH}h ${remM}m';
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
