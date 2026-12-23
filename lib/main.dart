import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const IhtiyajatiApp());
}

const Color ink = Color(0xFF171747);
const Color muted = Color(0xFF77779B);
const Color purple = Color(0xFFA98DF4);
const Color bg = Color(0xFFE8E4FF);

class IhtiyajatiApp extends StatelessWidget {
  const IhtiyajatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'احتياجاتي',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Cairo',
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
      ),
      home: const HomePage(),
    );
  }
}

class StudyTask {
  final String title;
  final TimeOfDay? time;

  StudyTask(this.title, this.time);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String page = 'home';
  String stage = 'primary';
  String grade = '1';
  String year = '2025';

  int fontSize = 17;

  final taskController = TextEditingController();
  TimeOfDay? taskTime;

  final List<StudyTask> tasks = [];
  final List<String> favorites = [];

  final searchController = TextEditingController();

  final List<Map<String, String>> sections = [
    {'title': 'الكتب المنهجية', 'page': 'books'},
    {'title': 'القرآن الكريم', 'page': 'quran'},
    {'title': 'معاني وتفسير', 'page': 'tafsir'},
    {'title': 'شروحات المدرسين', 'page': 'videos'},
    {'title': 'جدولك اليومي', 'page': 'schedule'},
  ];

  void openPage(String value) {
    setState(() => page = value);
  }

  void goHome() {
    setState(() => page = 'home');
  }

  void toggleFavorite(String value) {
    setState(() {
      if (favorites.contains(value)) {
        favorites.remove(value);
      } else {
        favorites.add(value);
      }
    });
  }

  void addTask() {
    final text = taskController.text.trim();

    if (text.isEmpty) {
      showMessage('اكتب اسم المادة أولاً');
      return;
    }

    setState(() {
      tasks.add(StudyTask(text, taskTime));
      taskController.clear();
      taskTime = null;
    });

    showMessage('تمت إضافة المهمة');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
      ),
    );
  }

  Future<void> openBooksSource() async {
    String url = '';

    if (year == '2024') {
      showMessage('كتب هذه السنة لم نعثر لها على مصدر موثوق بعد');
      return;
    }

    if (year == '2025') {
      url = stage == 'primary'
          ? 'https://manahj.edu.iq/index.php?name=Pages&op=page&pid=159'
          : stage == 'middle'
              ? 'https://manahj.edu.iq/index.php?name=Pages&op=page&pid=160'
              : 'https://manahj.edu.iq/index.php?name=Pages&op=page&pid=161';
    }

    if (year == '2026') {
      if (stage == 'primary' && grade == '1') {
        url = 'https://manahj.edu.iq/index.php?name=Pages&op=page&pid=164';
      } else if (stage == 'prep' && grade == '4') {
        url = 'https://manahj.edu.iq/index.php?name=Pages&op=page&pid=165';
      } else {
        showMessage('محتوى هذا الصف غير متوفر رسمياً حالياً');
        return;
      }
    }

    final uri = Uri.parse(url);

    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      showMessage('تعذر فتح صفحة الكتب');
    }
  }

  @override
  void dispose() {
    taskController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        extendBody: true,
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topLeft,
              radius: 1.3,
              colors: [
                Colors.white,
                Color(0xFFE7E1FF),
                Color(0xFFD8DCFF),
                Color(0xFFF1E5FF),
              ],
              stops: [0, 0.28, 0.68, 1],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                topBar(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.035),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: SingleChildScrollView(
                      key: ValueKey(page),
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 115),
                      child: pageContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: bottomBar(),
      ),
    );
  }

  Widget topBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        border: Border.all(color: Colors.white, width: 1.5),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2252439A),
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          roundButton(Icons.settings_outlined, () => openPage('settings')),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'احتياجاتي 🎓',
                  style: TextStyle(
                    color: ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'كل ما تحتاجه في مكان واحد',
                  style: TextStyle(
                    color: ink.withValues(alpha: 0.75),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          roundButton(Icons.favorite_border, () => openPage('favorites')),
        ],
      ),
    );
  }

  Widget roundButton(IconData icon, VoidCallback action) {
    return Material(
      color: const Color(0xFFF9F8FF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: action,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: purple, size: 23),
        ),
      ),
    );
  }

  Widget pageContent() {
    switch (page) {
      case 'books':
        return booksPage();
      case 'quran':
        return quranPage();
      case 'tafsir':
        return tafsirPage();
      case 'videos':
        return videosPage();
      case 'schedule':
        return schedulePage();
      case 'favorites':
        return favoritesPage();
      case 'search':
        return searchPage();
      case 'settings':
        return settingsPage();
      default:
        return homePage();
    }
  }

  Widget homePage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          'أهلاً بك',
          style: TextStyle(
            fontSize: fontSize + 9,
            fontWeight: FontWeight.w900,
            color: ink,
          ),
        ),
        const Text(
          'كل ما تحتاجه لدراستك في مكان واحد',
          style: TextStyle(color: muted, fontSize: 14),
        ),
        const SizedBox(height: 13),
        featureCard(
          title: 'الدراسة',
          subtitle: 'تعلّم · تطوّر · تحقق أحلامك',
          art: '📚',
          colors: const [Color(0xFFD7C9FF), Color(0xFF8CA9DF)],
          textColor: ink,
          action: () => openPage('books'),
        ),
        featureCard(
          title: 'القرآن الكريم',
          subtitle: 'نور حياتك وطمأنينتك',
          art: '🕌',
          colors: const [Color(0xFF142D66), Color(0xFF274B7C)],
          textColor: Colors.white,
          action: () => openPage('quran'),
        ),
        const SizedBox(height: 12),
        const Text(
          'خدماتك التعليمية',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: ink,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.08,
          children: [
            serviceTile('الكتب المنهجية', 'لجميع المراحل', '📚',
                () => openPage('books')),
            serviceTile('جدولك اليومي', 'نظّم وقتك بذكاء', '🗓️',
                () => openPage('schedule')),
            serviceTile('معاني وتفسير', 'تدبّر القرآن الكريم', '📗',
                () => openPage('tafsir')),
            serviceTile('شروحات المدرسين', 'شرح المواد الدراسية', '🎬',
                () => openPage('videos')),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: glassDecoration(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'مراحل الدراسة 🎓',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  TextButton(
                    onPressed: () => openPage('books'),
                    child: const Text('عرض الكل'),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: stageTile('الابتدائية', '🧒', 'primary'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: stageTile('المتوسطة', '📘', 'middle'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: stageTile('الإعدادية', '🎓', 'prep'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: glassDecoration(23),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'احتياجاتي',
                style: TextStyle(
                  color: ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'منصة تعليمية تجمع الكتب والقرآن والجدول والشروحات في مكان واحد.',
                style: TextStyle(color: muted, height: 1.8),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget featureCard({
    required String title,
    required String subtitle,
    required String art,
    required List<Color> colors,
    required Color textColor,
    required VoidCallback action,
  }) {
    return Container(
      height: 190,
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2252439A),
            blurRadius: 24,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: action,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: textColor.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 19,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Text(
                          'ابدأ الآن  ‹',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  art,
                  style: const TextStyle(fontSize: 65),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget serviceTile(
    String title,
    String subtitle,
    String emoji,
    VoidCallback action,
  ) {
    return Material(
      color: Colors.white.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: action,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1552439A),
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 39)),
              const SizedBox(height: 7),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget stageTile(String title, String emoji, String value) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () {
          setState(() {
            stage = value;
            grade = value == 'prep' ? '4' : '1';
            page = 'books';
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 3),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 27)),
              const SizedBox(height: 5),
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration glassDecoration(double radius) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white, width: 1.5),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1552439A),
          blurRadius: 20,
          offset: Offset(0, 7),
        ),
      ],
    );
  }

  Widget pageHeading(String title, String emoji) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 7),
      child: Row(
        children: [
          InkWell(
            onTap: goHome,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: glassDecoration(15),
              child: const Text(
                'رجوع',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$title $emoji',
              style: const TextStyle(
                color: ink,
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget panel(Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: glassDecoration(25),
      child: child,
    );
  }

  Widget booksPage() {
    final grades = stage == 'primary'
        ? ['1', '2', '3', '4', '5', '6']
        : stage == 'middle'
            ? ['1', '2', '3']
            : ['4', '5', '6'];

    final stageName = stage == 'primary'
        ? 'الابتدائية'
        : stage == 'middle'
            ? 'المتوسطة'
            : 'الإعدادية';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('الكتب المنهجية', '📚'),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'اختَر مرحلتك وصفك الدراسي',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 15),
              dropdownField(
                'المرحلة الدراسية',
                stage,
                const {
                  'primary': 'المرحلة الابتدائية',
                  'middle': 'المرحلة المتوسطة',
                  'prep': 'المرحلة الإعدادية',
                },
                (value) {
                  setState(() {
                    stage = value!;
                    grade = value == 'prep' ? '4' : '1';
                  });
                },
              ),
              const SizedBox(height: 12),
              dropdownField(
                'الصف الدراسي',
                grade,
                {
                  for (final g in grades) g: 'الصف ${gradeName(g)}',
                },
                (value) => setState(() => grade = value!),
              ),
              const SizedBox(height: 12),
              dropdownField(
                'السنة الدراسية',
                year,
                const {
                  '2024': '2024 - 2025',
                  '2025': '2025 - 2026',
                  '2026': '2026 - 2027',
                },
                (value) => setState(() => year = value!),
              ),
              const SizedBox(height: 17),
              primaryButton(
                'عرض كتب $stageName',
                Icons.menu_book,
                openBooksSource,
              ),
            ],
          ),
        ),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'المراحل الدراسية',
                style: TextStyle(
                  color: ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              ...[
                ['الابتدائية', '1 - 6', 'primary'],
                ['المتوسطة', '1 - 3', 'middle'],
                ['الإعدادية', '4 - 6', 'prep'],
              ].map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFECE5FF),
                    child: Icon(Icons.school, color: purple),
                  ),
                  title: Text(
                    item[0],
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text('الصفوف ${item[1]}'),
                  trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
                  onTap: () {
                    setState(() {
                      stage = item[2];
                      grade = item[2] == 'prep' ? '4' : '1';
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String gradeName(String value) {
    const names = {
      '1': 'الأول',
      '2': 'الثاني',
      '3': 'الثالث',
      '4': 'الرابع',
      '5': 'الخامس',
      '6': 'السادس',
    };
    return names[value] ?? value;
  }

  Widget dropdownField(
    String label,
    String value,
    Map<String, String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD9D4F4)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD9D4F4)),
            ),
          ),
          items: options.entries
              .map(
                (e) => DropdownMenuItem(
                  value: e.key,
                  child: Text(e.value),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget quranPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('القرآن الكريم', '🕌'),
        panel(
          Column(
            children: [
              const Text(
                'القرآن الكريم',
                style: TextStyle(
                  color: ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'السور والآيات والتلاوات القرآنية',
                style: TextStyle(color: muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              const Icon(
                Icons.menu_book_rounded,
                size: 75,
                color: purple,
              ),
              const SizedBox(height: 12),
              const Text(
                'قسم القرآن الكريم قيد ربط النصوص والتلاوات الصوتية.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.8),
              ),
              const SizedBox(height: 15),
              primaryButton(
                'عرض معاني وتفسير',
                Icons.auto_stories,
                () => openPage('tafsir'),
              ),
            ],
          ),
        ),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'القراء',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'عبدالباسط عبدالصمد\n'
                'مشاري العفاسي\n'
                'ماهر المعيقلي\n'
                'ياسر الدوسري\n'
                'سعد الغامدي\n'
                'محمود خليل الحصري\n'
                'محمد صديق المنشاوي',
                style: TextStyle(
                  color: ink,
                  height: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget tafsirPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('معاني وتفسير', '📗'),
        panel(
          Column(
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                color: purple,
                size: 65,
              ),
              const SizedBox(height: 12),
              const Text(
                'تفسير القرآن الكريم',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'سيحتوي هذا القسم على نص الآيات وأرقامها ومعانيها والتفسير الميسّر.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.9),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget videosPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('شروحات المدرسين', '🎬'),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'شروحات المواد الدراسية',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'سيتم ترتيب الشروحات حسب المرحلة والصف والمادة، مع تخصيص ثلاثة فيديوهات لكل مادة عند توفر مصادر موثوقة.',
                style: TextStyle(color: muted, height: 1.9),
              ),
              const SizedBox(height: 15),
              const Icon(
                Icons.ondemand_video_rounded,
                color: purple,
                size: 65,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget schedulePage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('جدولك اليومي', '🗓️'),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'أضف مهمة جديدة',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 13),
              TextField(
                controller: taskController,
                decoration: InputDecoration(
                  hintText: 'اكتب المادة أو المهمة',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (selected != null) {
                    setState(() => taskTime = selected);
                  }
                },
                icon: const Icon(Icons.access_time),
                label: Text(
                  taskTime == null
                      ? 'اختيار الوقت'
                      : taskTime!.format(context),
                ),
              ),
              const SizedBox(height: 10),
              primaryButton(
                'إضافة للجدول',
                Icons.add,
                addTask,
              ),
            ],
          ),
        ),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'مهامك اليومية',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              if (tasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(15),
                  child: Text(
                    'جدولك فارغ. أضف أول مهمة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted),
                  ),
                ),
              ...tasks.asMap().entries.map((entry) {
                final index = entry.key;
                final task = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_note, color: purple),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              task.time?.format(context) ?? 'بدون وقت محدد',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => tasks.removeAt(index));
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget favoritesPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('المفضلة', '♡'),
        panel(
          Column(
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: purple,
                size: 55,
              ),
              const SizedBox(height: 10),
              const Text(
                'العناصر المحفوظة',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 12),
              if (favorites.isEmpty)
                const Text(
                  'ما عندك عناصر بالمفضلة حالياً.',
                  style: TextStyle(color: muted),
                ),
              ...favorites.map(
                (item) => ListTile(
                  title: Text(
                    item,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: IconButton(
                    onPressed: () => toggleFavorite(item),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              ),
            ],
          ),
        ),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'أضف قسماً للمفضلة',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              ...sections.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item['title']!),
                  trailing: Icon(
                    favorites.contains(item['title'])
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: purple,
                  ),
                  onTap: () => toggleFavorite(item['title']!),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget searchPage() {
    final query = searchController.text.trim();

    final results = sections.where((item) {
      return item['title']!.contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('البحث', '⌕'),
        panel(
          Column(
            children: [
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'ابحث عن قسم...',
                  prefixIcon: const Icon(Icons.search, color: purple),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (query.isEmpty)
                const Text(
                  'اكتب اسم القسم الذي تريد البحث عنه.',
                  style: TextStyle(color: muted),
                ),
              if (query.isNotEmpty && results.isEmpty)
                const Text(
                  'لا توجد نتائج.',
                  style: TextStyle(color: muted),
                ),
              ...results.map(
                (item) => ListTile(
                  title: Text(
                    item['title']!,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_back_ios, size: 16),
                  onTap: () => openPage(item['page']!),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget settingsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('الإعدادات', '⚙'),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'حجم الخط',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'عدّل حجم النص حتى يكون مريحاً للقراءة.',
                style: TextStyle(color: muted),
              ),
              Slider(
                value: fontSize.toDouble(),
                min: 15,
                max: 21,
                divisions: 6,
                activeColor: purple,
                onChanged: (value) {
                  setState(() => fontSize = value.round());
                },
              ),
              Text(
                'الحجم الحالي: $fontSize',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        panel(
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'عن التطبيق',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'احتياجاتي — منصة تعليمية عربية تجمع احتياجات الطالب في مكان واحد.',
                style: TextStyle(color: muted, height: 1.9),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget primaryButton(
    String text,
    IconData icon,
    VoidCallback action,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: action,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8068D8),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget bottomBar() {
    final items = [
      {'title': 'الإعدادات', 'icon': 'settings', 'page': 'settings'},
      {'title': 'المفضلة', 'icon': 'favorite', 'page': 'favorites'},
      {'title': 'البحث', 'icon': 'search', 'page': 'search'},
      {'title': 'الأقسام', 'icon': 'grid', 'page': 'books'},
      {'title': 'الرئيسية', 'icon': 'home', 'page': 'home'},
    ];

    final icons = [
      Icons.settings_outlined,
      Icons.favorite_border,
      Icons.search,
      Icons.grid_view_rounded,
      Icons.home_rounded,
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 9),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25343064),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final active = page == items[index]['page'];

          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () => openPage(items[index]['page']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFD8C8FF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icons[index],
                      color: active
                          ? const Color(0xFF5C37BD)
                          : const Color(0xFF393966),
                      size: 23,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[index]['title']!,
                      style: TextStyle(
                        color: active
                            ? const Color(0xFF5C37BD)
                            : const Color(0xFF393966),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
