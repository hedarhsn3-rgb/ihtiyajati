
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const IhtiyajatiApp());
}

const Color ink = Color(0xFF123D2D);
const Color muted = Color(0xFF718078);
const Color emerald = Color(0xFFC49A45);
const Color bg = Color(0xFFF7F5EC);
const Color emerald = Color(0xFF064E3B);
const Color gold = Color(0xFFC49A45);
const Color ivory = Color(0xFFF7F5EC);

final Dio dio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
  ),
);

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
        colorScheme: ColorScheme.fromSeed(
  seedColor: emerald,
  primary: emerald,
  secondary: gold,
  surface: ivory,
),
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
  final searchController = TextEditingController();

  TimeOfDay? taskTime;
  final List<StudyTask> tasks = [];
  final List<String> favorites = [];

  int selectedSurah = 1;
  String selectedReciter = 'مشاري العفاسي';
  String selectedTafsirType = 'عام';
  String selectedTafsirEdition = 'ar.muyassar';
  final AudioPlayer quranPlayer = AudioPlayer();
  bool isDownloadingAudio = false;
  String? playingAudioPath;
  Future<Map<String, dynamic>>? tafsirFuture;

  final Map<String, String> reciterEditions = {
    'عبدالباسط عبدالصمد': 'ar.abdulbasitmurattal',
    'مشاري العفاسي': 'ar.alafasy',
    'ماهر المعيقلي': 'ar.mahermuaiqly',
    'ياسر الدوسري': 'ar.yasseraldosari',
    'محمود خليل الحصري': 'ar.husary',
    'محمد صديق المنشاوي': 'ar.minshawi',
  };
  String selectedSubject = 'الرياضيات';

  Future<List<dynamic>>? surahsFuture;
  Future<Map<String, dynamic>>? surahFuture;

  final List<String> reciters = [
    'عبدالباسط عبدالصمد',
    'مشاري العفاسي',
    'ماهر المعيقلي',
    'ياسر الدوسري',
    'سعد الغامدي',
    'محمود خليل الحصري',
    'محمد صديق المنشاوي',
  ];

  final List<String> primarySubjects = [
    'اللغة العربية',
    'اللغة الإنكليزية',
    'الرياضيات',
    'العلوم',
    'الاجتماعيات',
    'التربية الإسلامية',
  ];

  final List<String> middleSubjects = [
    'اللغة العربية',
    'اللغة الإنكليزية',
    'الرياضيات',
    'الأحياء',
    'الكيمياء',
    'الفيزياء',
    'الاجتماعيات',
    'التربية الإسلامية',
  ];

  final List<String> prepSubjects = [
    'اللغة العربية',
    'اللغة الإنكليزية',
    'الرياضيات',
    'الأحياء',
    'الكيمياء',
    'الفيزياء',
    'الاجتماعيات',
    'التربية الإسلامية',
  ];

  final List<Map<String, String>> sections = [
    {'title': 'الكتب المنهجية', 'page': 'books'},
    {'title': 'القرآن الكريم', 'page': 'quran'},
    {'title': 'معاني وتفسير', 'page': 'tafsir'},
    {'title': 'شروحات المدرسين', 'page': 'videos'},
    {'title': 'جدولك اليومي', 'page': 'schedule'},
  ];

  @override
  void initState() {
    super.initState();
    loadSurahs();
  }

  void loadSurahs() {
    surahsFuture = dio
        .get('https://api.alquran.cloud/v1/surah')
        .then((response) {
      return response.data['data'] as List<dynamic>;
    });
  }

  void loadSurah(int number) {
    setState(() {
      selectedSurah = number;
      surahFuture = dio
          .get('https://api.alquran.cloud/v1/surah/$number/quran-uthmani')
          .then((response) {
        return response.data['data'] as Map<String, dynamic>;
      });
      page = 'surah';
    });
  }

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

  Future<void> openLink(String url) async {
    final uri = Uri.parse(url);
    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) showMessage('تعذر فتح الرابط');
    } catch (_) {
      showMessage('حدث خطأ أثناء فتح الرابط');
    }
  }

  Future<void> openBooksSource() async {
    String url = '';

    if (year == '2024') {
      showMessage('مصدر كتب هذه السنة غير متوفر حالياً');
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
        showMessage('كتب هذا الصف غير منشورة رسمياً ضمن المصادر المتاحة');
        return;
      }
    }

    await openLink(url);
  }

  Future<String> _getRecitationUrl() async {
    final edition = reciterEditions[selectedReciter] ?? 'ar.alafasy';
    final response = await dio.get(
      'https://api.alquran.cloud/v1/surah/$selectedSurah/$edition',
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final audio = data['audio']?.toString();
    if (audio == null || audio.isEmpty || audio == 'null') {
      throw Exception('الصوت غير متوفر لهذا القارئ');
    }
    return audio;
  }

  Future<void> playRecitation() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final localFile = File(
        '${directory.path}/quran_audio_${selectedSurah}_${reciterEditions[selectedReciter]}.mp3',
      );
      if (await localFile.exists()) {
        playingAudioPath = localFile.path;
        await quranPlayer.setFilePath(localFile.path);
      } else {
        playingAudioPath = null;
        final url = await _getRecitationUrl();
        await quranPlayer.setUrl(url);
      }
      await quranPlayer.play();
    } catch (e) {
      showMessage('تعذر تشغيل التلاوة. تحقق من الإنترنت أو جرّب قارئاً آخر.');
    }
  }

  Future<void> downloadRecitation() async {
    if (isDownloadingAudio) return;
    setState(() => isDownloadingAudio = true);
    try {
      final url = await _getRecitationUrl();
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/quran_audio_${selectedSurah}_${reciterEditions[selectedReciter]}.mp3',
      );
      await dio.download(url, file.path);
      showMessage('تم تنزيل التلاوة، وتشتغل بدون إنترنت');
    } catch (e) {
      showMessage('فشل تنزيل التلاوة. تحقق من اتصال الإنترنت.');
    } finally {
      if (mounted) setState(() => isDownloadingAudio = false);
    }
  }

  Future<void> loadTafsir() async {
    if (selectedTafsirType == 'شيعي') {
      setState(() => tafsirFuture = null);
      return;
    }
    selectedTafsirEdition =
        selectedTafsirType == 'سني' ? 'ar.qurtubi' : 'ar.muyassar';
    setState(() {
      tafsirFuture = dio
          .get('https://api.alquran.cloud/v1/surah/$selectedSurah/$selectedTafsirEdition')
          .then((response) => response.data['data'] as Map<String, dynamic>);
    });
  }

  Future<void> openTafsir() async {
    await loadTafsir();
    openPage('tafsir');
  }

  Future<void> openTeacherSearch(String subject, int number) async {
    final stageText = stage == 'primary'
        ? 'ابتدائي'
        : stage == 'middle'
            ? 'متوسط'
            : 'اعدادي';

    final query = Uri.encodeComponent(
      'شرح $subject الصف $grade $stageText العراق الدرس $number',
    );

    await openLink('https://www.youtube.com/results?search_query=$query');
  }

  String get stageName {
    if (stage == 'primary') return 'الابتدائية';
    if (stage == 'middle') return 'المتوسطة';
    return 'الإعدادية';
  }

  List<String> get currentSubjects {
    if (stage == 'primary') return primarySubjects;
    if (stage == 'middle') return middleSubjects;
    return prepSubjects;
  }

  @override
  void dispose() {
    taskController.dispose();
    searchController.dispose();
    quranPlayer.dispose();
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
  Color(0xFFFFFEFA),
  Color(0xFFF7F5EC),
  Color(0xFFE8F0E9),
  Color(0xFFF7F5EC),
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
            color: Color(0x22064E3B),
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
      color: const Color(0xFFF7F5EC),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: action,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: emerald, size: 23),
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
      case 'surah':
        return surahPage();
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
          colors: const [Color(0xFFB8D7C5), Color(0xFF6D9C80)],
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
                  Expanded(child: stageTile('الابتدائية', '🧒', 'primary')),
                  const SizedBox(width: 8),
                  Expanded(child: stageTile('المتوسطة', '📘', 'middle')),
                  const SizedBox(width: 8),
                  Expanded(child: stageTile('الإعدادية', '🎓', 'prep')),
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
            color: Color(0x22064E3B),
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
                Text(art, style: const TextStyle(fontSize: 65)),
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
                color: Color(0x15064E3B),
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
          color: Color(0x15064E3B),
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
                {for (final g in grades) g: 'الصف ${gradeName(g)}'},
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
                    backgroundColor: Color(0xFFE8F0E9),
                    child: Icon(Icons.school, color: emerald),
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
              borderSide: const BorderSide(color: Color(0xFFD7E2D8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFD7E2D8)),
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
              const Icon(Icons.menu_book_rounded, size: 70, color: emerald),
              const SizedBox(height: 8),
              const Text(
                'القرآن الكريم',
                style: TextStyle(
                  color: ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'اختر السورة لقراءة آياتها',
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 15),
              FutureBuilder<List<dynamic>>(
                future: surahsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(15),
                      child: CircularProgressIndicator(color: emerald),
                    );
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return Column(
                      children: [
                        const Text(
                          'تعذر تحميل قائمة السور. تحقق من الإنترنت.',
                          style: TextStyle(color: muted),
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() => loadSurahs());
                          },
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    );
                  }

                  final surahs = snapshot.data!;
                  return Column(
                    children: surahs.map((item) {
                      final number = item['number'] as int;
                      final name = item['name'].toString();
                      final englishName = item['englishName'].toString();
                      final ayahs = item['numberOfAyahs'].toString();

                      return Card(
                        color: Colors.white,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFE8F0E9),
                            child: Text(
                              '$number',
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          subtitle: Text('$englishName • $ayahs آية'),
                          trailing: const Icon(
                            Icons.arrow_back_ios_new,
                            color: emerald,
                            size: 17,
                          ),
                          onTap: () => loadSurah(number),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'التلاوات القرآنية',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              dropdownField(
                'اختر القارئ',
                selectedReciter,
                {for (final name in reciters) name: name},
                (value) => setState(() => selectedReciter = value!),
              ),
              const SizedBox(height: 12),
              primaryButton(
                'تشغيل سورة رقم $selectedSurah',
                Icons.play_circle_fill,
                playRecitation,
              ),
              const SizedBox(height: 8),
              primaryButton(
                isDownloadingAudio ? 'جارٍ التنزيل...' : 'تنزيل التلاوة للاستماع دون إنترنت',
                Icons.download_rounded,
                downloadRecitation,
              ),
              const SizedBox(height: 8),
              StreamBuilder<PlayerState>(
                stream: quranPlayer.playerStateStream,
                builder: (context, snapshot) {
                  final playing = snapshot.data?.playing ?? false;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => playing ? quranPlayer.pause() : quranPlayer.play(),
                        icon: Icon(playing ? Icons.pause_circle : Icons.play_circle),
                        color: emerald,
                        iconSize: 38,
                      ),
                      const Text('مشغل التلاوة داخل التطبيق', style: TextStyle(color: muted)),
                    ],
                  );
                },
              ),
              const Text(
                'التنزيل متاح لكل سورة على حدة. بعد التنزيل تعمل دون إنترنت.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
        panel(
          Column(
            children: [
              const Text(
                'معاني وتفسير القرآن',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'انتقل إلى تفسير السورة التي تختارها من مصدر قرآني.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 12),
              primaryButton(
                'فتح قسم التفسير',
                Icons.auto_stories,
                () => openPage('tafsir'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget surahPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('قراءة القرآن', '📖'),
        panel(
          FutureBuilder<Map<String, dynamic>>(
            future: surahFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(
                    child: CircularProgressIndicator(color: emerald),
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Column(
                  children: [
                    const Text(
                      'تعذر تحميل السورة. تحقق من اتصال الإنترنت.',
                      style: TextStyle(color: muted),
                    ),
                    TextButton(
                      onPressed: () => loadSurah(selectedSurah),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                );
              }

              final data = snapshot.data!;
              final ayahs = data['ayahs'] as List<dynamic>;

              return Column(
                children: [
                  Text(
                    data['name'].toString(),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${ayahs.length} آية',
                    style: const TextStyle(color: muted),
                  ),
                  const Divider(height: 28),
                  if (selectedSurah != 1 && selectedSurah != 9)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 15),
                      child: Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          height: 2,
                        ),
                      ),
                    ),
                  ...ayahs.map((ayah) {
                    final number = ayah['numberInSurah'];
                    final text = ayah['text'].toString();

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Column(
                        children: [
                          Text(
                            text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ink,
                              fontSize: fontSize + 5,
                              height: 2.1,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '﴿ $number ﴾',
                            style: const TextStyle(
                              color: emerald,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  primaryButton(
                    'تفسير هذه السورة',
                    Icons.menu_book,
                    openTafsir,
                  ),
                ],
              );
            },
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.auto_stories_rounded, color: emerald, size: 60),
              const SizedBox(height: 10),
              const Text(
                'اختيار نوع التفسير',
                textAlign: TextAlign.center,
                style: TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 20),
              ),
              const SizedBox(height: 12),
              dropdownField(
                'نوع التفسير',
                selectedTafsirType,
                const {'شيعي': 'شيعي', 'سني': 'سني', 'عام': 'عام'},
                (value) {
                  setState(() {
                    selectedTafsirType = value!;
                    tafsirFuture = null;
                  });
                  loadTafsir();
                },
              ),
              const SizedBox(height: 10),
              Text(
                'السورة المحددة: $selectedSurah',
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 10),
              if (selectedTafsirType == 'شيعي')
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'مصدر التفسير الشيعي لم يُربط بعد. لن نعرض تفسيراً سنياً أو عاماً على أنه شيعي. نضيفه عند توفير مصدر موثوق يسمح بعرض النص داخل التطبيق.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, height: 1.8),
                  ),
                )
              else
                FutureBuilder<Map<String, dynamic>>(
                  future: tafsirFuture,
                  builder: (context, snapshot) {
                    if (tafsirFuture == null) {
                      return primaryButton(
                        'تحميل التفسير',
                        Icons.download,
                        loadTafsir,
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator(color: emerald)),
                      );
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const Text(
                        'تعذر تحميل التفسير. تحقق من الإنترنت.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted),
                      );
                    }
                    final data = snapshot.data!;
                    final ayahs = (data['ayahs'] as List<dynamic>? ?? []);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          selectedTafsirType == 'سني'
                              ? 'تفسير القرطبي'
                              : 'التفسير الميسر',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: ink, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ...ayahs.map((ayah) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'الآية ${ayah['numberInSurah']}\\n${ayah['text']}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: ink, height: 1.8),
                          ),
                        )),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 8),
              primaryButton(
                'اختيار سورة من القرآن',
                Icons.menu_book,
                () => openPage('quran'),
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
                'اختَر المرحلة والصف والمادة',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              dropdownField(
                'المرحلة الدراسية',
                stage,
                const {
                  'primary': 'الابتدائية',
                  'middle': 'المتوسطة',
                  'prep': 'الإعدادية',
                },
                (value) {
                  setState(() {
                    stage = value!;
                    grade = value == 'prep' ? '4' : '1';
                    selectedSubject = currentSubjects.first;
                  });
                },
              ),
              const SizedBox(height: 12),
              dropdownField(
                'الصف الدراسي',
                grade,
                {
                  for (final g in (stage == 'primary'
                      ? ['1', '2', '3', '4', '5', '6']
                      : stage == 'middle'
                          ? ['1', '2', '3']
                          : ['4', '5', '6']))
                    g: 'الصف ${gradeName(g)}',
                },
                (value) => setState(() => grade = value!),
              ),
              const SizedBox(height: 12),
              dropdownField(
                'المادة الدراسية',
                currentSubjects.contains(selectedSubject)
                    ? selectedSubject
                    : currentSubjects.first,
                {for (final subject in currentSubjects) subject: subject},
                (value) => setState(() => selectedSubject = value!),
              ),
            ],
          ),
        ),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'الشروحات المتاحة للبحث',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                '$stageName - الصف ${gradeName(grade)} - $selectedSubject',
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 12),
              for (int i = 1; i <= 3; i++)
                Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE8F0E9),
                      child: Text(
                        '$i',
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      'شرح $selectedSubject - الدرس $i',
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: const Text('البحث عن فيديو تعليمي'),
                    trailing: const Icon(
                      Icons.play_circle_fill,
                      color: emerald,
                      size: 29,
                    ),
                    onTap: () => openTeacherSearch(selectedSubject, i),
                  ),
                ),
              const SizedBox(height: 5),
              const Text(
                'هذه روابط بحث وليست فيديوهات مختارة أو معتمدة من مدرس محدد.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 11),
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
              primaryButton('إضافة للجدول', Icons.add, addTask),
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
                      const Icon(Icons.event_note, color: emerald),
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
                color: emerald,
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

                  title: Text(
                    item['title']!,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: const Text('اضغط للإضافة أو الإزالة'),
                  trailing: Icon(
                    favorites.contains(item['title'])
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: emerald,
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
    final results = sections
        .where((item) =>
            item['title']!.contains(query) || query.isEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('البحث', '⌕'),
        panel(
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'ابحث عن قسم...',
              prefixIcon: const Icon(Icons.search, color: emerald),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        panel(
          Column(
            children: results
                .map(
                  (item) => ListTile(
                    title: Text(
                      item['title']!,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_back_ios_new,
                      color: emerald,
                      size: 16,
                    ),
                    onTap: () => openPage(item['page']!),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget settingsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pageHeading('الإعدادات', '⚙️'),
        panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'حجم الخط',
                style: TextStyle(
                  color: ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Slider(
                value: fontSize.toDouble(),
                min: 14,
                max: 25,
                divisions: 11,
                activeColor: emerald,
                label: '$fontSize',
                onChanged: (value) {
                  setState(() => fontSize = value.round());
                },
              ),
              Text(
                'حجم الخط الحالي: $fontSize',
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        panel(
          const Column(
            children: [
              Icon(Icons.school_rounded, color: emerald, size: 48),
              SizedBox(height: 8),
              Text(
                'احتياجاتي',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              Text(
                'منصة تجمع احتياجاتك الدراسية والقرآنية.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget primaryButton(
    String label,
    IconData icon,
    VoidCallback action,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: emerald,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }

  Widget bottomBar() {
    final items = [
      {'page': 'home', 'label': 'الرئيسية', 'icon': Icons.home_rounded},
      {'page': 'books', 'label': 'الدراسة', 'icon': Icons.menu_book_rounded},
      {'page': 'quran', 'label': 'القرآن', 'icon': Icons.mosque_rounded},
      {'page': 'search', 'label': 'بحث', 'icon': Icons.search_rounded},
      {'page': 'schedule', 'label': 'جدولي', 'icon': Icons.calendar_month_rounded},
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22064E3B),
            blurRadius: 20,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final selected = page == item['page'];
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => openPage(item['page'] as String),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: selected ? emerald : muted,
                      size: 22,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item['label'] as String,
                      style: TextStyle(
                        color: selected ? emerald : muted,
                        fontSize: 10,
                        fontWeight:
                            selected ? FontWeight.w900 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
