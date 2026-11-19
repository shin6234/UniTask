import 'package:flutter/material.dart';

void main() => runApp(const UniTaskApp());

const Color brandBlue = Color(0xFF3979D8);
const Color pageBg = Color(0xFFF5F7FB);

class UniTaskApp extends StatelessWidget {
  const UniTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandBlue),
        scaffoldBackgroundColor: pageBg,
        fontFamily: 'Roboto',
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 1;

  final pages = const [
    SchedulePage(),
    HomePage(),
    AssignmentPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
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
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('UniTask',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            ),
            IconButton(
              tooltip: '설정',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('설정 화면은 추후 구현 예정입니다.')),
              ),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionCard(
          title: '오늘의 일정',
          icon: Icons.calendar_today,
          child: Column(
            children: [
              ScheduleRow(time: '09:00', title: '앱 프로그래밍'),
              ScheduleRow(time: '13:00', title: '인공지능'),
              ScheduleRow(time: '16:00', title: '자료구조'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SectionCard(
          title: '마감 임박 과제',
          icon: Icons.priority_high,
          tint: Color(0xFFFFF0F1),
          child: Column(
            children: [
              DeadlineRow(title: '앱 프로그래밍 기획서', due: 'D-2'),
              DeadlineRow(title: '인공지능 과제', due: 'D-3'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SectionCard(
          title: '시험까지 남은 기간',
          icon: Icons.school_outlined,
          tint: Color(0xFFEEF3FF),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('앱 프로그래밍 · 11월 20일 시험'),
              SizedBox(height: 8),
              Text('D-11',
                  style: TextStyle(
                      fontSize: 30,
                      color: brandBlue,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '화면 확인용 예시 데이터입니다. 실제 일정과 연동되지 않습니다.',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }
}

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  bool nextWeek = false;

  @override
  Widget build(BuildContext context) {
    final days = nextWeek
        ? const ['월 11/16', '화 11/17', '수 11/18', '목 11/19', '금 11/20']
        : const ['월 11/9', '화 11/10', '수 11/11', '목 11/12', '금 11/13'];
    final subjects = const [
      '앱 프로그래밍',
      '인공지능',
      '자료구조',
      '운영체제',
      '데이터베이스'
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('전체 일정',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('오늘부터 7일')),
            ButtonSegment(value: true, label: Text('다음 7일')),
          ],
          selected: {nextWeek},
          onSelectionChanged: (value) =>
              setState(() => nextWeek = value.first),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < days.length; i++)
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month, color: brandBlue),
              title: Text(subjects[i]),
              subtitle: Text(days[i]),
              trailing: Text(i.isEven ? '09:00–10:50' : '13:00–14:50'),
            ),
          ),
        const Text(
          '화면 확인용 예시 일정입니다. 실제 시간표 데이터는 연결되지 않았습니다.',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }
}

class AssignmentPage extends StatefulWidget {
  const AssignmentPage({super.key});

  @override
  State<AssignmentPage> createState() => _AssignmentPageState();
}

class _AssignmentPageState extends State<AssignmentPage> {
  String filter = '전체';

  final assignments = const [
    ('앱 프로그래밍 기획서', '앱 프로그래밍', '11월 11일', 'D-2', '진행 중'),
    ('인공지능 과제', '인공지능', '11월 12일', 'D-3', '진행 중'),
    ('자료구조 과제', '자료구조', '11월 17일', '예정', '진행 중'),
    ('데이터베이스 과제', '데이터베이스', '11월 20일', '예정', '완료'),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = assignments
        .where((item) => filter == '전체' || item.$5 == filter)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('과제 관리',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            ),
            IconButton(
              tooltip: '과제 추가',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('과제 등록 기능은 다음 개발 단계에서 구현합니다.')),
              ),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: '전체', label: Text('전체')),
            ButtonSegment(value: '진행 중', label: Text('진행 중')),
            ButtonSegment(value: '완료', label: Text('완료')),
          ],
          selected: {filter},
          onSelectionChanged: (value) =>
              setState(() => filter = value.first),
        ),
        const SizedBox(height: 12),
        for (final item in visible)
          Card(
            child: ListTile(
              title: Text(item.$1),
              subtitle: Text('${item.$2} · ${item.$3}'),
              trailing: Text(
                item.$4,
                style: TextStyle(
                  color: item.$4.startsWith('D-')
                      ? Colors.redAccent
                      : Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        const Text(
          '화면 확인용 예시 데이터입니다. 등록·수정·완료 처리 및 저장 기능은 아직 구현되지 않았습니다.',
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
