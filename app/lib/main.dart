import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const UniTaskApp());

const Color brandBlue = Color(0xFF3979D8);
const Color pageBg = Color(0xFFF5F7FB);
const String _storageKey = 'unitask_assignments_v1';
const String _scheduleStorageKey = 'unitask_schedules_v1';
const String _examStorageKey = 'unitask_exams_v1';

class UniTaskApp extends StatelessWidget {
  const UniTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandBlue,
          brightness: Brightness.light,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        fontFamily: 'Roboto',
        dividerColor: const Color(0xFFE8EDF5),
        splashColor: brandBlue.withOpacity(0.07),
        highlightColor: brandBlue.withOpacity(0.04),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F7FC),
          foregroundColor: Color(0xFF202A3A),
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFD),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE2E8F1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE2E8F1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: brandBlue, width: 1.5),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          side: const BorderSide(color: Color(0xFFB8C5D8), width: 1.4),
          fillColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected) ? brandBlue : null),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 70,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE8F0FF),
          elevation: 8,
          labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? brandBlue : const Color(0xFF7B8798),
          )),
          iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? brandBlue : const Color(0xFF8793A4),
          )),
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class Assignment {
  Assignment({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.description,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  String title;
  String subject;
  DateTime dueDate;
  String description;
  bool isCompleted;
  DateTime? completedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'dueDate': dueDate.toIso8601String(),
        'description': description,
        'isCompleted': isCompleted,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ??
            DateTime.now(),
        description: json['description'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
      );
}


class ScheduleItem {
  ScheduleItem({
    required this.id,
    required this.title,
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
    required this.description,
  });

  final String id;
  String title;
  DateTime date;
  int startMinutes;
  int endMinutes;
  String description;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'description': description,
      };

  factory ScheduleItem.fromJson(Map<String, dynamic> json) => ScheduleItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        date: DateTime.tryParse(json['date'] as String? ?? '') ??
            DateTime.now(),
        startMinutes: json['startMinutes'] as int? ?? 540,
        endMinutes: json['endMinutes'] as int? ?? 600,
        description: json['description'] as String? ?? '',
      );
}


class ExamItem {
  ExamItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
    required this.description,
    this.isCompleted = false,
  });

  final String id;
  String title;
  String subject;
  DateTime date;
  int startMinutes;
  int endMinutes;
  String description;
  bool isCompleted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'date': date.toIso8601String(),
        'startMinutes': startMinutes,
        'endMinutes': endMinutes,
        'description': description,
        'isCompleted': isCompleted,
      };

  factory ExamItem.fromJson(Map<String, dynamic> json) => ExamItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        startMinutes: json['startMinutes'] as int? ?? 540,
        endMinutes: json['endMinutes'] as int? ?? 600,
        description: json['description'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 1;
  List<Assignment> assignments = [];
  List<ScheduleItem> schedules = [];
  List<ExamItem> exams = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final savedAssignments = prefs.getString(_storageKey);
      if (savedAssignments != null) {
        final decoded = jsonDecode(savedAssignments) as List<dynamic>;
        assignments = decoded
            .map((item) =>
                Assignment.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
      }
      // 완료 후 7일이 지난 과제는 목록에서 자동 정리합니다.
      final now = DateTime.now();
      assignments.removeWhere((item) {
        final completed = item.completedAt;
        return item.isCompleted &&
            completed != null &&
            now.difference(completed).inDays >= 7;
      });
      await _saveAssignments();
    } catch (_) {
      assignments = [];
    }

    try {
      final savedSchedules = prefs.getString(_scheduleStorageKey);
      if (savedSchedules != null) {
        final decoded = jsonDecode(savedSchedules) as List<dynamic>;
        schedules = decoded
            .map((item) =>
                ScheduleItem.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
      }
    } catch (_) {
      schedules = [];
    }

    try {
      final savedExams = prefs.getString(_examStorageKey);
      if (savedExams != null) {
        final decoded = jsonDecode(savedExams) as List<dynamic>;
        exams = decoded
            .map((item) =>
                ExamItem.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
      }
    } catch (_) {
      exams = [];
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _saveAssignments() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(assignments.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _addAssignment(Assignment assignment) async {
    setState(() => assignments.add(assignment));
    await _saveAssignments();
  }

  Future<void> _updateAssignment(Assignment updated) async {
    final index = assignments.indexWhere((item) => item.id == updated.id);
    if (index == -1) return;
    setState(() => assignments[index] = updated);
    await _saveAssignments();
  }

  Future<void> _deleteAssignment(String id) async {
    setState(() => assignments.removeWhere((item) => item.id == id));
    await _saveAssignments();
  }

  Future<void> _toggleAssignment(Assignment item) async {
    final updated = Assignment(
      id: item.id,
      title: item.title,
      subject: item.subject,
      dueDate: item.dueDate,
      description: item.description,
      isCompleted: !item.isCompleted,
      completedAt: !item.isCompleted ? DateTime.now() : null,
    );
    await _updateAssignment(updated);
  }

  Future<void> _saveSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scheduleStorageKey,
      jsonEncode(schedules.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _addSchedule(ScheduleItem schedule) async {
    setState(() => schedules.add(schedule));
    await _saveSchedules();
  }

  Future<void> _updateSchedule(ScheduleItem updated) async {
    final index = schedules.indexWhere((item) => item.id == updated.id);
    if (index == -1) return;
    setState(() => schedules[index] = updated);
    await _saveSchedules();
  }

  Future<void> _deleteSchedule(String id) async {
    setState(() => schedules.removeWhere((item) => item.id == id));
    await _saveSchedules();
  }

  Future<void> _saveExams() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _examStorageKey,
      jsonEncode(exams.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _addExam(ExamItem exam) async {
    setState(() => exams.add(exam));
    await _saveExams();
  }

  Future<void> _updateExam(ExamItem updated) async {
    final index = exams.indexWhere((item) => item.id == updated.id);
    if (index == -1) return;
    setState(() => exams[index] = updated);
    await _saveExams();
  }

  Future<void> _deleteExam(String id) async {
    setState(() => exams.removeWhere((item) => item.id == id));
    await _saveExams();
  }

  Future<void> _toggleExam(ExamItem exam) async {
    final updated = ExamItem(
      id: exam.id,
      title: exam.title,
      subject: exam.subject,
      date: exam.date,
      startMinutes: exam.startMinutes,
      endMinutes: exam.endMinutes,
      description: exam.description,
      isCompleted: !exam.isCompleted,
    );
    await _updateExam(updated);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final pages = [
      SchedulePage(
        schedules: schedules,
        assignments: assignments,
        exams: exams,
        onAdd: _addSchedule,
        onUpdate: _updateSchedule,
        onDelete: _deleteSchedule,
      ),
      HomePage(
        assignments: assignments,
        schedules: schedules,
        exams: exams,
        onNavigate: (index) => setState(() => selectedIndex = index),
      ),
      AssignmentPage(
        assignments: assignments,
        onAdd: _addAssignment,
        onUpdate: _updateAssignment,
        onDelete: _deleteAssignment,
        onToggle: _toggleAssignment,
      ),
      ExamPage(
        exams: exams,
        onAdd: _addExam,
        onUpdate: _updateExam,
        onDelete: _deleteExam,
        onToggle: _toggleExam,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // 실제 휴대폰에서는 화면 너비를 그대로 사용하고,
            // 태블릿·PC 미리보기에서는 콘텐츠가 과도하게 늘어나지 않게 합니다.
            constraints: const BoxConstraints(maxWidth: 640),
            child: pages[selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) =>
            setState(() => selectedIndex = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: '일정',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '홈',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: '과제',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: '시험',
          ),
        ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    required this.assignments,
    required this.schedules,
    required this.exams,
    required this.onNavigate,
    super.key,
  });

  final List<Assignment> assignments;
  final List<ScheduleItem> schedules;
  final List<ExamItem> exams;
  final ValueChanged<int> onNavigate;

  List<ScheduleItem> get _todaySchedules {
    final today = _dateOnly(DateTime.now());
    return schedules
        .where((item) => _dateOnly(item.date) == today)
        .toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
  }

  List<Assignment> get _pendingAssignments => assignments
      .where((item) => !item.isCompleted)
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<ExamItem> get _upcomingExams => exams
      .where((item) => !item.isCompleted &&
          !_dateOnly(item.date).isBefore(_dateOnly(DateTime.now())))
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = _dateOnly(now);
    final completedCount = assignments.where((item) => item.isCompleted).length;
    final totalAssignments = assignments.length;
    final progress = totalAssignments == 0
        ? 0.0
        : completedCount / totalAssignments;
    final overdue = _pendingAssignments
        .where((item) => _dateOnly(item.dueDate).isBefore(today))
        .length;
    final urgent = _pendingAssignments.where((item) {
      final days = _dateOnly(item.dueDate).difference(today).inDays;
      return days <= 3;
    }).take(4).toList();
    final weekday = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'][now.weekday - 1];
    final greeting = now.hour < 11 ? '좋은 아침이에요' : now.hour < 18 ? '오늘도 힘내봐요' : '오늘 하루도 수고했어요';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('UniTask', style: TextStyle(fontSize: 15, color: brandBlue, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                  const SizedBox(height: 8),
                  Text(greeting, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 5),
                  Text('${now.year}년 ${now.month}월 ${now.day}일 · $weekday', style: const TextStyle(color: Colors.black54, fontSize: 13)),
                ],
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.school_rounded, color: brandBlue, size: 25),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF3979D8), Color(0xFF2456AE)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: brandBlue.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('이번 학기, 차근차근 완성해요', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Text('완료한 과제 $completedCount개', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white.withOpacity(0.22), valueColor: const AlwaysStoppedAnimation<Color>(Colors.white)),
              ),
              const SizedBox(height: 8),
              Text(totalAssignments == 0 ? '과제를 등록하면 진행 상황을 여기서 확인할 수 있어요.' : '전체 $totalAssignments개 중 ${(progress * 100).round()}% 완료', style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _DashboardMetric(icon: Icons.event_available_rounded, label: '오늘 일정', value: '${_todaySchedules.length}개', tint: const Color(0xFFEAF1FF), iconColor: brandBlue)),
            const SizedBox(width: 10),
            Expanded(child: _DashboardMetric(icon: Icons.assignment_outlined, label: '남은 과제', value: '${_pendingAssignments.length}개', tint: const Color(0xFFFFF3E7), iconColor: const Color(0xFFE58A2B))),
            const SizedBox(width: 10),
            Expanded(child: _DashboardMetric(icon: Icons.timer_outlined, label: '마감 지남', value: '${overdue}개', tint: const Color(0xFFFFECEE), iconColor: const Color(0xFFE45D6A))),
          ],
        ),
        const SizedBox(height: 24),
        _DashboardSectionHeader(title: '오늘의 일정', actionLabel: '일정 관리', onTap: () => onNavigate(0)),
        const SizedBox(height: 10),
        _DashboardCard(
          child: _todaySchedules.isEmpty
              ? const _DashboardEmpty(icon: Icons.event_note_outlined, message: '오늘 등록된 일정이 없어요.', subMessage: '일정을 추가하면 이곳에서 확인할 수 있어요.')
              : Column(
                  children: _todaySchedules.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(children: [
                      Container(width: 4, height: 38, decoration: BoxDecoration(color: brandBlue, borderRadius: BorderRadius.circular(8))),
                      const SizedBox(width: 12),
                      SizedBox(width: 94, child: Text(_timeLabel(item.startMinutes), style: const TextStyle(color: brandBlue, fontWeight: FontWeight.w700, fontSize: 13))),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)), const SizedBox(height: 3), Text('${_timeLabel(item.startMinutes)} – ${_timeLabel(item.endMinutes)}', style: const TextStyle(color: Colors.black45, fontSize: 11))])),
                    ]),
                  )).toList(),
                ),
        ),
        const SizedBox(height: 22),
        _DashboardSectionHeader(title: '마감이 가까운 과제', actionLabel: '과제 관리', onTap: () => onNavigate(2)),
        const SizedBox(height: 10),
        _DashboardCard(
          child: urgent.isEmpty
              ? const _DashboardEmpty(icon: Icons.task_alt_rounded, message: '급하게 처리할 과제가 없어요.', subMessage: '여유 있게 다음 과제를 준비해 보세요.')
              : Column(children: urgent.map((item) {
                  final days = _dateOnly(item.dueDate).difference(today).inDays;
                  final dueText = days < 0 ? '기한 지남' : days == 0 ? '오늘 마감' : 'D-$days';
                  final urgentColor = days < 0 || days == 0 ? const Color(0xFFD94B5B) : const Color(0xFFE58A2B);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      const Icon(Icons.assignment_outlined, color: Colors.black45, size: 19),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)), const SizedBox(height: 3), Text('${item.subject} · ${_formatDate(item.dueDate)}', style: const TextStyle(color: Colors.black45, fontSize: 11))])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: urgentColor.withOpacity(0.10), borderRadius: BorderRadius.circular(20)), child: Text(dueText, style: TextStyle(color: urgentColor, fontSize: 11, fontWeight: FontWeight.w800))),
                    ]),
                  );
                }).toList()),
        ),
        const SizedBox(height: 22),
        _DashboardSectionHeader(title: '다가오는 시험', actionLabel: '시험 관리', onTap: () => onNavigate(3)),
        const SizedBox(height: 10),
        _DashboardCard(
          child: _upcomingExams.isEmpty
              ? const _DashboardEmpty(icon: Icons.school_outlined, message: '예정된 시험이 없어요.', subMessage: '시험 일정을 등록하고 미리 준비해 보세요.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(builder: (context) {
                      final exam = _upcomingExams.first;
                      final days = _dateOnly(exam.date).difference(today).inDays;
                      final dday = days == 0 ? 'D-DAY' : 'D-$days';
                      final examTime = '${_timeLabel(exam.startMinutes)} – ${_timeLabel(exam.endMinutes)}';
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEAF1FF), Color(0xFFF4F7FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFDCE7FB)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 54,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('${exam.date.month}월', style: const TextStyle(color: brandBlue, fontSize: 11, fontWeight: FontWeight.w700)),
                                  Text('${exam.date.day}', style: const TextStyle(color: brandBlue, fontSize: 22, fontWeight: FontWeight.w800, height: 1.15)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('가장 가까운 시험', style: TextStyle(color: brandBlue, fontSize: 11, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(exam.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  Text('${exam.subject} · $examTime', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 11)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(color: brandBlue, borderRadius: BorderRadius.circular(20)),
                              child: Text(dday, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      );
                    }),
                    if (_upcomingExams.length > 1) ...[
                      const SizedBox(height: 9),
                      ..._upcomingExams.skip(1).take(2).map((exam) {
                        final days = _dateOnly(exam.date).difference(today).inDays;
                        final dday = days == 0 ? 'D-Day' : 'D-$days';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.menu_book_outlined, color: Colors.black45, size: 19),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(exam.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    const SizedBox(height: 3),
                                    Text('${exam.subject} · ${_formatDate(exam.date)}', style: const TextStyle(color: Colors.black45, fontSize: 11)),
                                  ],
                                ),
                              ),
                              Text(dday, style: const TextStyle(color: brandBlue, fontSize: 12, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 18),
        const Center(child: Text('나의 일정과 학업을 한곳에서 관리해 보세요.', style: TextStyle(color: Colors.black38, fontSize: 11))),
      ],
    );
  }
}

class _DashboardMetric extends StatelessWidget {
  const _DashboardMetric({required this.icon, required this.label, required this.value, required this.tint, required this.iconColor});
  final IconData icon;
  final String label;
  final String value;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFECEFF4))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 32, height: 32, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
      const SizedBox(height: 10),
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54), maxLines: 1, overflow: TextOverflow.ellipsis),
    ]),
  );
}

class _DashboardSectionHeader extends StatelessWidget {
  const _DashboardSectionHeader({required this.title, required this.actionLabel, required this.onTap});
  final String title;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
    TextButton(onPressed: onTap, style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 5)), child: Text(actionLabel, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
  ]);
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFECEFF4))),
    child: child,
  );
}

class _DashboardEmpty extends StatelessWidget {
  const _DashboardEmpty({required this.icon, required this.message, required this.subMessage});
  final IconData icon;
  final String message;
  final String subMessage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 15),
    child: Column(children: [
      Icon(icon, color: Colors.black26, size: 27),
      const SizedBox(height: 8),
      Text(message, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(subMessage, style: const TextStyle(fontSize: 11, color: Colors.black45)),
    ]),
  );
}

class SchedulePage extends StatefulWidget {
  const SchedulePage({
    required this.schedules,
    required this.assignments,
    required this.exams,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
    super.key,
  });

  final List<ScheduleItem> schedules;
  final List<Assignment> assignments;
  final List<ExamItem> exams;
  final Future<void> Function(ScheduleItem) onAdd;
  final Future<void> Function(ScheduleItem) onUpdate;
  final Future<void> Function(String) onDelete;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _CalendarEntry {
  const _CalendarEntry({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.kind,
    this.startMinutes,
    this.isCompleted = false,
    this.schedule,
  });

  final DateTime date;
  final String title;
  final String subtitle;
  final String kind;
  final int? startMinutes;
  final bool isCompleted;
  final ScheduleItem? schedule;
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime currentMonth;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = _dateOnly(DateTime.now());
    currentMonth = DateTime(selectedDate.year, selectedDate.month);
  }

  List<_CalendarEntry> get _entries {
    final entries = <_CalendarEntry>[
      ...widget.schedules.map((item) => _CalendarEntry(
            date: _dateOnly(item.date),
            title: item.title,
            subtitle:
                '${_timeLabel(item.startMinutes)} – ${_timeLabel(item.endMinutes)}',
            kind: '일정',
            startMinutes: item.startMinutes,
            schedule: item,
          )),
      ...widget.assignments.map((item) => _CalendarEntry(
            date: _dateOnly(item.dueDate),
            title: item.title,
            subtitle: '${item.subject} · 과제 마감',
            kind: '과제',
            isCompleted: item.isCompleted,
          )),
      ...widget.exams.map((item) => _CalendarEntry(
            date: _dateOnly(item.date),
            title: item.title,
            subtitle:
                '${item.subject} · ${_timeLabel(item.startMinutes)} 시험',
            kind: '시험',
            startMinutes: item.startMinutes,
            isCompleted: item.isCompleted,
          )),
    ];
    entries.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;
      return (a.startMinutes ?? 1440).compareTo(b.startMinutes ?? 1440);
    });
    return entries;
  }

  Color _kindColor(String kind) {
    switch (kind) {
      case '과제':
        return const Color(0xFFD88732);
      case '시험':
        return const Color(0xFF8065B5);
      default:
        return brandBlue;
    }
  }

  List<_CalendarEntry> _entriesFor(DateTime date) => _entries
      .where((entry) => entry.date == _dateOnly(date))
      .toList();

  void _changeMonth(int amount) {
    setState(() {
      final nextMonth = DateTime(currentMonth.year, currentMonth.month + amount);
      final lastDay = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      currentMonth = nextMonth;
      selectedDate = DateTime(
        nextMonth.year,
        nextMonth.month,
        selectedDate.day > lastDay ? lastDay : selectedDate.day,
      );
    });
  }

  Future<void> _showEditor({ScheduleItem? schedule, DateTime? initialDate}) async {
    final titleController =
        TextEditingController(text: schedule?.title ?? '');
    final descriptionController =
        TextEditingController(text: schedule?.description ?? '');
    DateTime selected = _dateOnly(schedule?.date ?? initialDate ?? selectedDate);
    TimeOfDay startTime = _minutesToTime(schedule?.startMinutes ?? 540);
    TimeOfDay endTime = _minutesToTime(schedule?.endMinutes ?? 600);

    final result = await showDialog<ScheduleItem>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(schedule == null ? '일정 등록' : '일정 수정'),
          content: SizedBox(
            width: MediaQuery.sizeOf(dialogContext).width * 0.82,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: '일정명',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selected,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => selected = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '날짜',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      child: Text(_formatDate(selected)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setDialogState(() => startTime = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: '시작 시간',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(startTime.format(context)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setDialogState(() => endTime = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: '종료 시간',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(endTime.format(context)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '메모 (선택)',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final startMinutes =
                    startTime.hour * 60 + startTime.minute;
                final endMinutes = endTime.hour * 60 + endTime.minute;
                if (title.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('일정명을 입력해 주세요.')),
                  );
                  return;
                }
                if (endMinutes <= startMinutes) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('종료 시간은 시작 시간보다 늦어야 합니다.')),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  ScheduleItem(
                    id: schedule?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title,
                    date: _dateOnly(selected),
                    startMinutes: startMinutes,
                    endMinutes: endMinutes,
                    description: descriptionController.text.trim(),
                  ),
                );
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    descriptionController.dispose();

    if (result == null) return;
    if (schedule == null) {
      await widget.onAdd(result);
    } else {
      await widget.onUpdate(result);
    }
  }

  Future<void> _confirmDelete(ScheduleItem schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('일정 삭제'),
        content: Text('"${schedule.title}" 일정을 삭제할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.onDelete(schedule.id);
  }

  bool calendarExpanded = false;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(currentMonth.year, currentMonth.month, 1);
    final gridStart = firstDay.subtract(Duration(days: firstDay.weekday - 1));
    final monthEntries = _entries
        .where((entry) =>
            entry.date.year == currentMonth.year &&
            entry.date.month == currentMonth.month)
        .toList();
    final weekDates =
        List.generate(7, (index) => selectedDate.add(Duration(days: index)));
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 28),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('나의 일정',
                      style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF202A3A))),
                  SizedBox(height: 4),
                  Text('오늘부터 7일간의 일정을 확인해 보세요.',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
            IconButton(
              tooltip: calendarExpanded ? '캘린더 닫기' : '캘린더 열기',
              onPressed: () => setState(() => calendarExpanded = !calendarExpanded),
              icon: Icon(
                calendarExpanded
                    ? Icons.calendar_month
                    : Icons.calendar_month_outlined,
                color: brandBlue,
                size: 27,
              ),
            ),
            const SizedBox(width: 4),
            FilledButton.icon(
              onPressed: () => _showEditor(initialDate: selectedDate),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('일정 추가'),
              style: FilledButton.styleFrom(
                  backgroundColor: brandBlue, foregroundColor: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (calendarExpanded) ...[
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE9EDF4)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: '이전 달',
                      onPressed: () => _changeMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          '${currentMonth.year}년 ${currentMonth.month}월',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '다음 달',
                      onPressed: () => _changeMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                    TextButton(
                      onPressed: () {
                        final today = _dateOnly(DateTime.now());
                        setState(() {
                          selectedDate = today;
                          currentMonth = DateTime(today.year, today.month);
                        });
                      },
                      child: const Text('오늘'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final day in weekdays)
                      Expanded(
                        child: Center(
                          child: Text(day,
                              style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 42,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisExtent: 62,
                  ),
                  itemBuilder: (context, index) {
                    final date = gridStart.add(Duration(days: index));
                    final isCurrentMonth = date.month == currentMonth.month;
                    final isSelected = _dateOnly(date) == selectedDate;
                    final isToday =
                        _dateOnly(date) == _dateOnly(DateTime.now());
                    final entries = _entriesFor(date);
                    final kinds = entries.map((entry) => entry.kind).toSet();
                    final visibleKinds = ['일정', '과제', '시험']
                        .where((kind) => kinds.contains(kind))
                        .toList();

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          selectedDate = _dateOnly(date);
                          currentMonth = DateTime(date.year, date.month);
                          calendarExpanded = false;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFE4EEFF)
                              : entries.isNotEmpty
                                  ? const Color(0xFFF4F7FC)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? brandBlue
                                : isToday
                                    ? const Color(0xFF8AADE8)
                                    : Colors.transparent,
                            width: isSelected ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: !isCurrentMonth
                                    ? Colors.black26
                                    : isSelected
                                        ? brandBlue
                                        : Colors.black87,
                              ),
                            ),
                            if (visibleKinds.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: Row(
                                  children: [
                                    for (final kind in visibleKinds)
                                      Expanded(
                                        child: Container(
                                          height: 5,
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          decoration: BoxDecoration(
                                            color: _kindColor(kind),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    _calendarLegend('일정', brandBlue),
                    _calendarLegend('과제', const Color(0xFFD88732)),
                    _calendarLegend('시험', const Color(0xFF8065B5)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF4FD),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE7F6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedDate == _dateOnly(DateTime.now())
                          ? '오늘부터 7일'
                          : '선택한 날짜부터 7일',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_formatDate(weekDates.first)} ~ ${_formatDate(weekDates.last)}',
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '이전 7일',
                onPressed: () => setState(() {
                  selectedDate = selectedDate.subtract(const Duration(days: 7));
                  currentMonth =
                      DateTime(selectedDate.year, selectedDate.month);
                }),
                icon: const Icon(Icons.chevron_left),
              ),
              TextButton(
                onPressed: () => setState(() {
                  selectedDate = _dateOnly(DateTime.now());
                  currentMonth =
                      DateTime(selectedDate.year, selectedDate.month);
                }),
                child: const Text('오늘'),
              ),
              IconButton(
                tooltip: '다음 7일',
                onPressed: () => setState(() {
                  selectedDate = selectedDate.add(const Duration(days: 7));
                  currentMonth =
                      DateTime(selectedDate.year, selectedDate.month);
                }),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final date in weekDates) ...[
          Builder(builder: (context) {
            final dayEntries = _entriesFor(date);
            final isToday = date == _dateOnly(DateTime.now());
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isToday ? const Color(0xFFCADCF8) : const Color(0xFFE7ECF3),
                  width: isToday ? 1.3 : 1,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x080F2744), blurRadius: 12, offset: Offset(0, 3)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 4, height: 25,
                          decoration: BoxDecoration(
                            color: isToday ? brandBlue : const Color(0xFFD5DCE7),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text('${date.month}월 ${date.day}일', style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800,
                          color: isToday ? const Color(0xFF245FB4) : const Color(0xFF263246),
                        )),
                        const SizedBox(width: 6),
                        Text(weekdays[date.weekday - 1], style: const TextStyle(
                          fontSize: 13, color: Color(0xFF7B8798), fontWeight: FontWeight.w600,
                        )),
                        if (isToday) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFFE8F0FF), borderRadius: BorderRadius.circular(20)),
                            child: const Text('오늘', style: TextStyle(
                              color: Color(0xFF245FB4), fontSize: 10, fontWeight: FontWeight.w800,
                            )),
                          ),
                        ],
                        const Spacer(),
                        Text('${dayEntries.length}개', style: const TextStyle(
                          color: Color(0xFF7B8798), fontSize: 12, fontWeight: FontWeight.w600,
                        )),
                        if (dayEntries.isEmpty) ...[
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: () => _showEditor(initialDate: date),
                            child: const Text('추가', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (dayEntries.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
                      margin: const EdgeInsets.only(bottom: 5),
                      decoration: BoxDecoration(color: const Color(0xFFF7F9FC), borderRadius: BorderRadius.circular(12)),
                      child: const Row(children: [
                        Icon(Icons.event_available_outlined, size: 17, color: Color(0xFF9AA6B5)),
                        SizedBox(width: 8),
                        Text('등록된 일정이 없습니다.', style: TextStyle(color: Color(0xFF8491A2), fontSize: 12)),
                      ]),
                    )
                  else
                    for (final entry in dayEntries) _entryCard(entry),
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: 8),
        const Center(
          child: Text(
            '과제와 시험은 각각의 관리 화면에서 수정·삭제할 수 있습니다.',
            style: TextStyle(color: Colors.black45, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _entryCard(_CalendarEntry entry) {
    final accent = _kindColor(entry.kind);
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFDFE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDF1F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(width: 5, height: 48, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(5))),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: accent.withOpacity(0.12), borderRadius: BorderRadius.circular(7)),
                    child: Text(entry.kind, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                  if (entry.isCompleted) ...[
                    const SizedBox(width: 7),
                    const Icon(Icons.check_circle, size: 13, color: Color(0xFF32966B)),
                    const SizedBox(width: 3),
                    const Text('완료', style: TextStyle(color: Color(0xFF32966B), fontSize: 10, fontWeight: FontWeight.w700)),
                  ],
                ]),
                const SizedBox(height: 7),
                Text(entry.title, style: TextStyle(
                  fontSize: 14, height: 1.25, fontWeight: FontWeight.w700,
                  decoration: entry.isCompleted ? TextDecoration.lineThrough : null,
                  color: entry.isCompleted ? const Color(0xFF8B95A3) : const Color(0xFF253247),
                )),
                const SizedBox(height: 4),
                Text(entry.subtitle, style: const TextStyle(color: Color(0xFF778497), fontSize: 12, height: 1.3)),
                if (entry.schedule?.description.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(entry.schedule!.description, style: const TextStyle(color: Color(0xFF8A96A6), fontSize: 11, height: 1.3)),
                ],
              ],
            ),
          ),
          if (entry.schedule != null)
            PopupMenuButton<String>(
              tooltip: '일정 관리',
              icon: const Icon(Icons.more_vert, color: Color(0xFF8995A5), size: 20),
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditor(schedule: entry.schedule);
                } else if (value == 'delete') {
                  _confirmDelete(entry.schedule!);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('수정')),
                PopupMenuItem(value: 'delete', child: Text('삭제')),
              ],
            ),
        ],
      ),
    );
  }

  Widget _calendarLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(color: Colors.black54, fontSize: 11)),
      ],
    );
  }
}


class AssignmentPage extends StatefulWidget {
  const AssignmentPage({
    required this.assignments,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
    required this.onToggle,
    super.key,
  });

  final List<Assignment> assignments;
  final Future<void> Function(Assignment) onAdd;
  final Future<void> Function(Assignment) onUpdate;
  final Future<void> Function(String) onDelete;
  final Future<void> Function(Assignment) onToggle;

  @override
  State<AssignmentPage> createState() => _AssignmentPageState();
}

class _AssignmentPageState extends State<AssignmentPage> {
  String filter = '미완료';

  List<Assignment> get visible {
    final result = widget.assignments.where((item) {
      if (filter == '완료') return item.isCompleted;
      return !item.isCompleted;
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return a.dueDate.compareTo(b.dueDate);
      });
    return result;
  }

  Future<void> _showEditor({Assignment? assignment}) async {
    final titleController =
        TextEditingController(text: assignment?.title ?? '');
    final subjectController =
        TextEditingController(text: assignment?.subject ?? '');
    final descriptionController =
        TextEditingController(text: assignment?.description ?? '');
    DateTime selectedDate =
        assignment?.dueDate ?? _dateOnly(DateTime.now()).add(const Duration(days: 7));

    final result = await showDialog<Assignment>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(assignment == null ? '과제 등록' : '과제 수정'),
          content: SizedBox(
            width: MediaQuery.sizeOf(dialogContext).width * 0.82,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: '과제명',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: '과목명',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '마감일',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      child: Text(_formatDate(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '과제 내용 (선택)',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final subject = subjectController.text.trim();
                if (title.isEmpty || subject.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('과제명과 과목명을 입력해 주세요.')),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  Assignment(
                    id: assignment?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title,
                    subject: subject,
                    dueDate: _dateOnly(selectedDate),
                    description: descriptionController.text.trim(),
                    isCompleted: assignment?.isCompleted ?? false,
                    completedAt: assignment?.completedAt,
                  ),
                );
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    subjectController.dispose();
    descriptionController.dispose();

    if (result == null) return;
    if (assignment == null) {
      await widget.onAdd(result);
    } else {
      await widget.onUpdate(result);
    }
  }

  Future<void> _confirmDelete(Assignment item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('과제 삭제'),
        content: Text('"${item.title}" 과제를 삭제할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.onDelete(item.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('과제', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF202A3A))),
                  const SizedBox(height: 4),
                  Text('해야 할 과제를 정리하고 완료 여부를 관리해요.', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500)),
                ],
              ),
            ),
            IconButton(
              tooltip: '과제 추가',
              onPressed: () => _showEditor(),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: '미완료', label: Text('미완료')),
            ButtonSegment(value: '완료', label: Text('완료')),
          ],
          selected: {filter},
          onSelectionChanged: (value) => setState(() => filter = value.first),
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFE8EDF5)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(filter == '완료'
                    ? '완료한 과제가 아직 없습니다.'
                    : '미완료 과제가 없습니다. + 버튼으로 과제를 추가해 보세요.'),
              ),
            ),
          ),
        for (final item in visible)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
              side: const BorderSide(color: Color(0xFFE8EDF5)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              leading: Checkbox(
                value: item.isCompleted,
                onChanged: (_) => widget.onToggle(item),
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  decoration:
                      item.isCompleted ? TextDecoration.lineThrough : null,
                  color: item.isCompleted ? Colors.black54 : null,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${item.subject} · ${_formatDate(item.dueDate)}'
                '${item.description.isEmpty ? '' : '\n${item.description}'}',
              ),
              isThreeLine: item.description.isNotEmpty,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _showEditor(assignment: item);
                  if (value == 'delete') _confirmDelete(item);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('수정')),
                  PopupMenuItem(value: 'delete', child: Text('삭제')),
                ],
              ),
            ),
          ),
        const Text(
          '과제 데이터는 현재 사용 중인 브라우저 또는 기기의 로컬 저장소에 보관됩니다.',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }
}


class ExamPage extends StatefulWidget {
  const ExamPage({
    required this.exams,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
    required this.onToggle,
    super.key,
  });

  final List<ExamItem> exams;
  final Future<void> Function(ExamItem) onAdd;
  final Future<void> Function(ExamItem) onUpdate;
  final Future<void> Function(String) onDelete;
  final Future<void> Function(ExamItem) onToggle;

  @override
  State<ExamPage> createState() => _ExamPageState();
}

class _ExamPageState extends State<ExamPage> {
  String filter = '미완료';

  List<ExamItem> get visible {
    final items = widget.exams
        .where((item) => filter == '완료' ? item.isCompleted : !item.isCompleted)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return items;
  }

  Future<void> _showEditor({ExamItem? exam}) async {
    final titleController = TextEditingController(text: exam?.title ?? '');
    final subjectController = TextEditingController(text: exam?.subject ?? '');
    final descriptionController =
        TextEditingController(text: exam?.description ?? '');
    DateTime selectedDate =
        exam?.date ?? _dateOnly(DateTime.now()).add(const Duration(days: 7));
    TimeOfDay startTime = _minutesToTime(exam?.startMinutes ?? 540);
    TimeOfDay endTime = _minutesToTime(exam?.endMinutes ?? 600);

    final result = await showDialog<ExamItem>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(exam == null ? '시험 등록' : '시험 수정'),
          content: SizedBox(
            width: MediaQuery.sizeOf(dialogContext).width * 0.82,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: '시험명 (예: 중간고사)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: '과목명',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '시험 날짜',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      child: Text(_formatDate(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setDialogState(() => startTime = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: '시작 시간',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(startTime.format(context)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setDialogState(() => endTime = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: '종료 시간',
                              border: OutlineInputBorder(),
                            ),
                            child: Text(endTime.format(context)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '메모 (선택)',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final subject = subjectController.text.trim();
                final startMinutes = startTime.hour * 60 + startTime.minute;
                final endMinutes = endTime.hour * 60 + endTime.minute;
                if (title.isEmpty || subject.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('시험명과 과목명을 입력해 주세요.')),
                  );
                  return;
                }
                if (endMinutes <= startMinutes) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('종료 시간은 시작 시간보다 늦어야 합니다.')),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  ExamItem(
                    id: exam?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title,
                    subject: subject,
                    date: _dateOnly(selectedDate),
                    startMinutes: startMinutes,
                    endMinutes: endMinutes,
                    description: descriptionController.text.trim(),
                    isCompleted: exam?.isCompleted ?? false,
                  ),
                );
              },
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    subjectController.dispose();
    descriptionController.dispose();

    if (result == null) return;
    if (exam == null) {
      await widget.onAdd(result);
    } else {
      await widget.onUpdate(result);
    }
  }

  Future<void> _confirmDelete(ExamItem exam) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('시험 기록 삭제'),
        content: Text('"${exam.title}" 시험 정보를 삭제할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.onDelete(exam.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('시험', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Color(0xFF202A3A))),
                  const SizedBox(height: 4),
                  Text('다가오는 시험과 준비 상태를 관리해요.', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500)),
                ],
              ),
            ),
            IconButton(
              tooltip: '시험 추가',
              onPressed: () => _showEditor(),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: '미완료', label: Text('미완료')),
            ButtonSegment(value: '완료', label: Text('완료')),
          ],
          selected: {filter},
          onSelectionChanged: (value) => setState(() => filter = value.first),
        ),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFE8EDF5)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(filter == '완료'
                    ? '완료한 시험이 아직 없습니다.'
                    : '미완료 시험이 없습니다. + 버튼으로 시험을 추가해 보세요.'),
              ),
            ),
          ),
        for (final exam in visible)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
              side: const BorderSide(color: Color(0xFFE8EDF5)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              leading: Checkbox(
                value: exam.isCompleted,
                onChanged: (_) => widget.onToggle(exam),
              ),
              title: Text(
                exam.title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: exam.isCompleted ? TextDecoration.lineThrough : null,
                  color: exam.isCompleted ? Colors.black54 : null,
                ),
              ),
              subtitle: Text(
                '${exam.subject} · ${_formatDate(exam.date)}'
                '\n${_timeLabel(exam.startMinutes)}–${_timeLabel(exam.endMinutes)}'
                '${exam.description.isEmpty ? '' : '\n${exam.description}'}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _showEditor(exam: exam);
                  if (value == 'delete') _confirmDelete(exam);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('수정')),
                  const PopupMenuItem(value: 'delete', child: Text('삭제')),
                ],
              ),
            ),
          ),
        const Text(
          '체크박스를 선택하면 시험이 완료 탭으로 이동합니다. 완료 탭에서 체크를 해제하면 미완료로 돌아옵니다.',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.tint = Colors.white,
    super.key,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: tint,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: brandBlue),
                const SizedBox(width: 8),
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class ScheduleRow extends StatelessWidget {
  const ScheduleRow({required this.time, required this.title, super.key});
  final String time;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(time,
              style: const TextStyle(
                  color: brandBlue, fontWeight: FontWeight.bold)),
          const SizedBox(width: 14),
          Text(title),
        ],
      ),
    );
  }
}

class DeadlineRow extends StatelessWidget {
  const DeadlineRow({required this.title, required this.due, super.key});
  final String title;
  final String due;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFDDE1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Text(due,
                  style: const TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

DateTime _dateOnly(DateTime date) =>
    DateTime(date.year, date.month, date.day);

String _formatDate(DateTime date) =>
    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';

TimeOfDay _minutesToTime(int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

String _timeLabel(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

String _dueLabel(DateTime date) {
  final days = _dateOnly(date).difference(_dateOnly(DateTime.now())).inDays;
  if (days == 0) return 'D-Day';
  if (days > 0) return 'D-$days';
  return 'D+${days.abs()}';
}