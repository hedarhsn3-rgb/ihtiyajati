import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const IhtiyajatiApp());

const emerald = Color(0xFF075B45);
const deepGreen = Color(0xFF063D30);
const gold = Color(0xFFC49A45);
const cream = Color(0xFFF8F6EF);
const ink = Color(0xFF1D3029);
const muted = Color(0xFF718078);

final dio = Dio(BaseOptions(
  connectTimeout: const Duration(seconds: 18),
  receiveTimeout: const Duration(seconds: 30),
  headers: {'Accept': 'application/json'},
));

class IhtiyajatiApp extends StatelessWidget {
  const IhtiyajatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'احتياجاتي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: emerald,
          primary: emerald,
          secondary: gold,
          surface: cream,
        ),
        fontFamily: 'serif',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;

  void goTo(int index) => setState(() => tab = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigate: goTo),
      const QuranScreen(),
      const StudyScreen(),
      const SettingsScreen(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: IndexedStack(index: tab, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: goTo,
          backgroundColor: deepGreen,
          indicatorColor: gold.withOpacity(.22),
          labelTextStyle: WidgetStateProperty.resolveWith((states) =>
              TextStyle(
                color: states.contains(WidgetState.selected)
                    ? gold
                    : Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              )),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.home_rounded, color: gold),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.menu_book_rounded, color: gold),
              label: 'القرآن',
            ),
            NavigationDestination(
              icon: Icon(Icons.school_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.school_rounded, color: gold),
              label: 'الدراسة',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.settings_rounded, color: gold),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}


class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  static const Color green = Color(0xFF075B45);
  static const Color gold = Color(0xFFC49A45);
  static const Color white = Color(0xFFFAFAF6);
  static const Color dark = Color(0xFF183C30);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: white,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: gold,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'احتياجاتي',
                      style: TextStyle(
                        color: dark,
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      'مساحتك للعلم والمعرفة',
                      style: TextStyle(
                        color: Color(0xFF829087),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _homeCircle(
                Icons.settings_rounded,
                () => onNavigate(3),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Container(
            height: 205,
            padding: const EdgeInsets.all(23),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color(0xFF0B7655),
                  Color(0xFF03402F),
                  Color(0xFF02291F),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: green.withOpacity(.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: -25,
                  bottom: -45,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: gold.withOpacity(.18),
                        width: 25,
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: gold.withOpacity(.18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'أهلاً بك',
                        style: TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'ابدأ رحلتك\\nنحو المعرفة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        height: 1.35,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'الدين والدراسة في مكان واحد',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const Positioned(
                  left: 8,
                  top: 35,
                  child: Icon(
                    Icons.auto_stories_rounded,
                    color: gold,
                    size: 65,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          Row(
            children: [
              const Text(
                'اكتشف الأقسام',
                style: TextStyle(
                  color: dark,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(
                width: 35,
                height: 4,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _homeFeature(
            icon: Icons.menu_book_rounded,
            title: 'القرآن الكريم',
            subtitle: 'السور والآيات والتلاوات',
            number: '01',
            onTap: () => onNavigate(1),
          ),

          _homeFeature(
            icon: Icons.school_rounded,
            title: 'المكتبة الدراسية',
            subtitle: 'الكتب والمواد والشروحات',
            number: '02',
            onTap: () => onNavigate(2),
          ),

          _homeFeature(
            icon: Icons.headphones_rounded,
            title: 'التلاوات القرآنية',
            subtitle: 'استمع إلى القراء',
            number: '03',
            onTap: () => onNavigate(1),
          ),

          _homeFeature(
            icon: Icons.settings_suggest_rounded,
            title: 'إعدادات التطبيق',
            subtitle: 'إدارة وتخصيص تجربتك',
            number: '04',
            onTap: () => onNavigate(3),
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: const Color(0xFFEDEFE8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: gold.withOpacity(.45),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: green,
                  size: 27,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'المعرفة تبدأ بخطوة صغيرة كل يوم',
                    style: TextStyle(
                      color: dark,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _homeCircle(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: const Color(0xFFE9EFEA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: green),
      ),
    );
  }

  static Widget _homeFeature({
    required IconData icon,
    required String title,
    required String subtitle,
    required String number,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8EAE4)),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(.045),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1EC),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, color: green, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: dark,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF89938C),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                number,
                style: const TextStyle(
                  color: gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: green,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

  static void _showComing(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('قسم المفضلة قيد التجهيز')),
    );
  }
}

class _GreenPage extends StatelessWidget {
  final Widget child;
  const _GreenPage({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF064B37), Color(0xFF021E17)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -75,
              left: -65,
              child: _GlowCircle(size: 190),
            ),
            Positioned(
              bottom: -90,
              right: -70,
              child: _GlowCircle(size: 220),
            ),
            child,
          ],
        ),
      );
}

class _GlowCircle extends StatelessWidget {
  final double size;
  const _GlowCircle({required this.size});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [gold.withOpacity(.13), Colors.transparent],
          ),
        ),
      );
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundAction({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: gold.withOpacity(.12),
        shape: const CircleBorder(side: BorderSide(color: gold)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: gold, size: 22),
          ),
        ),
      );
}

class _HomeFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _HomeFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF06402F),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: gold.withOpacity(.8), width: 1.1),
              gradient: const LinearGradient(
                colors: [Color(0xFF0A5A41), Color(0xFF03291F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: gold, size: 35),
                const SizedBox(height: 9),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
          ),
        ),
      );
}

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});
  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late Future<List<dynamic>> surahsFuture;
  Map<String, dynamic>? selected;
  bool loadingSurah = false;
  String? error;
  int page = 0;
  int fontSize = 25;
  String reciter = 'ar.alafasy';
  String tafsirType = 'عام';
  final player = AudioPlayer();
  bool downloading = false;
  bool playing = false;
  static const reciters = <String, String>{
    'مشاري العفاسي': 'ar.alafasy',
    'عبدالباسط عبدالصمد': 'ar.abdulbasitmurattal',
    'ماهر المعيقلي': 'ar.mahermuaiqly',
    'محمود خليل الحصري': 'ar.husary',
    'محمد صديق المنشاوي': 'ar.minshawi',
    'ياسر الدوسري': 'ar.yasseraldosari',
  };

  @override
  void initState() {
    super.initState();
    surahsFuture = _loadSurahs();
    player.playerStateStream.listen((s) {
      if (mounted) setState(() => playing = s.playing);
    });
  }

  Future<List<dynamic>> _loadSurahs() async {
    final cached = await _readCache('surah_list.json');
    if (cached != null) return jsonDecode(cached) as List<dynamic>;
    final response = await dio.get('https://api.alquran.cloud/v1/surah');
    final list = response.data['data'] as List<dynamic>;
    await _writeCache('surah_list.json', jsonEncode(list));
    return list;
  }

  Future<String?> _readCache(String name) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');
    if (await file.exists()) return file.readAsString();
    return null;
  }

  Future<void> _writeCache(String name, String value) async {
    final dir = await getApplicationDocumentsDirectory();
    await File('${dir.path}/$name').writeAsString(value, flush: true);
  }

  Future<void> _openSurah(int number) async {
    setState(() { loadingSurah = true; error = null; page = 0; selected = null; });
    try {
      final cacheName = 'surah_$number.json';
      final cached = await _readCache(cacheName);
      Map<String, dynamic> data;
      if (cached != null) {
        data = jsonDecode(cached) as Map<String, dynamic>;
      } else {
        final response = await dio.get('https://api.alquran.cloud/v1/surah/$number/quran-uthmani');
        data = response.data['data'] as Map<String, dynamic>;
        await _writeCache(cacheName, jsonEncode(data));
      }
      if (!mounted) return;
      setState(() { selected = data; loadingSurah = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { loadingSurah = false; error = 'ما قدرنا نحمل السورة. افحص الاتصال وحاول مرة ثانية.'; });
    }
  }

  Future<List<String>> _audioUrls() async {
    final number = selected?['number'] as int?;
    if (number == null) throw Exception('اختَر سورة أولاً');
    final response = await dio.get('https://api.alquran.cloud/v1/surah/$number/$reciter');
    final data = response.data['data'] as Map<String, dynamic>;
    final ayahs = data['ayahs'] as List<dynamic>? ?? [];
    final urls = ayahs.map((a) => a['audio']?.toString() ?? '')
        .where((u) => u.startsWith('https://') || u.startsWith('http://')).toList();
    if (urls.isEmpty) throw Exception('روابط الصوت غير متوفرة');
    return urls;
  }

  Future<Directory> _audioDir() async {
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/recitations');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  String _audioName(int surah, int ayah) => 's${surah}_${reciter.replaceAll('.', '_')}_a$ayah.mp3';

  Future<void> _play() async {
    try {
      final urls = await _audioUrls();
      final surah = selected!['number'] as int;
      final dir = await _audioDir();
      final sources = <AudioSource>[];
      for (var i = 0; i < urls.length; i++) {
        final file = File('${dir.path}/${_audioName(surah, i + 1)}');
        sources.add(file.existsSync()
          ? AudioSource.uri(Uri.file(file.path))
          : AudioSource.uri(Uri.parse(urls[i])));
      }
      await player.setAudioSource(ConcatenatingAudioSource(children: sources));
      await player.play();
    } catch (_) {
      _message('تعذر تشغيل التلاوة. جرّب الاتصال أو قارئاً آخر.');
    }
  }

  Future<void> _downloadAudio() async {
    if (downloading || selected == null) return;
    setState(() => downloading = true);
    try {
      final urls = await _audioUrls();
      final surah = selected!['number'] as int;
      final dir = await _audioDir();
      for (var i = 0; i < urls.length; i++) {
        final file = File('${dir.path}/${_audioName(surah, i + 1)}');
        if (!await file.exists()) {
          await dio.download(urls[i], file.path);
        }
      }
      _message('اكتمل تنزيل التلاوة لهذه السورة.');
    } catch (_) {
      _message('فشل التنزيل. افحص الاتصال والمساحة المتوفرة.');
    } finally {
      if (mounted) setState(() => downloading = false);
    }
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value), backgroundColor: deepGreen));
  }

  Future<void> _showTafsir() async {
    if (selected == null) return;
    if (tafsirType == 'شيعي') {
      _message('مصدر التفسير الشيعي لم يُعتمد بعد؛ لن نعرض تفسيراً آخر باسمه.');
      return;
    }
    final edition = tafsirType == 'سني' ? 'ar.qurtubi' : 'ar.muyassar';
    try {
      final number = selected!['number'];
      final response = await dio.get('https://api.alquran.cloud/v1/surah/$number/$edition');
      final ayahs = response.data['data']['ayahs'] as List<dynamic>;
      if (!mounted) return;
      showModalBottomSheet(
        context: context, isScrollControlled: true, backgroundColor: cream,
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            expand: false, initialChildSize: .8,
            builder: (context, controller) => ListView(
              controller: controller, padding: const EdgeInsets.all(18),
              children: [
                Text(tafsirType == 'سني' ? 'تفسير القرطبي' : 'التفسير الميسر',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: deepGreen)),
                const SizedBox(height: 12),
                ...ayahs.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('الآية ${a['numberInSurah']}\n${a['text']}',
                    style: const TextStyle(fontSize: 16, height: 1.8, color: ink)),
                )),
              ],
            ),
          ),
        ),
      );
    } catch (_) { _message('تعذر تحميل التفسير حالياً.'); }
  }

  @override
  void dispose() { player.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final ayahs = selected?['ayahs'] as List<dynamic>? ?? [];
    final pages = (ayahs.length / 20).ceil();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true, backgroundColor: cream, title: const Text('القرآن الكريم'),
            actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () => setState(() => surahsFuture = _loadSurahs()))],
          ),
          if (selected == null) ...[
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 14),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: deepGreen, borderRadius: BorderRadius.circular(24)),
                child: const Text('اقرأ بتأنٍ وطمأنينة', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
              ),
            )),
            FutureBuilder<List<dynamic>>(
              future: surahsFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) return const SliverFillRemaining(child: Center(child: CircularProgressIndicator()));
                if (snap.hasError) return SliverFillRemaining(child: Center(child: TextButton(onPressed: () => setState(() => surahsFuture = _loadSurahs()), child: const Text('تعذر تحميل السور — إعادة المحاولة'))));
                final list = snap.data ?? [];
                return SliverList(delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final s = list[i] as Map;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      color: Colors.white, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: const Color(0xFFE8F0E9), child: Text('${s['number']}', style: const TextStyle(color: emerald))),
                        title: Text('${s['name']}', style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
                        subtitle: Text('${s['numberOfAyahs']} آية • ${s['revelationType'] == 'Meccan' ? 'مكية' : 'مدنية'}'),
                        trailing: const Icon(Icons.chevron_left, color: gold),
                        onTap: () => _openSurah(s['number'] as int),
                      ),
                    );
                  }, childCount: list.length,
                ));
              },
            ),
          ] else ...[
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  IconButton(onPressed: () => setState(() => selected = null), icon: const Icon(Icons.arrow_forward)),
                  Expanded(child: Text('${selected!['name']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: deepGreen))),
                  IconButton(onPressed: () => setState(() => fontSize = fontSize <= 21 ? 29 : 22), icon: const Icon(Icons.text_fields)),
                ]),
                Text('${ayahs.length} آية', style: const TextStyle(color: muted)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                  DropdownButton<String>(value: reciter, items: reciters.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(), onChanged: (v) => setState(() => reciter = v ?? reciter)),
                  FilledButton.icon(onPressed: _play, icon: Icon(playing ? Icons.pause : Icons.play_arrow), label: Text(playing ? 'تشغيل' : 'استماع')),
                  OutlinedButton.icon(onPressed: downloading ? null : _downloadAudio, icon: const Icon(Icons.download), label: Text(downloading ? 'جارٍ التنزيل' : 'تنزيل الصوت')),
                ]),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('التفسير: '),
                  DropdownButton<String>(value: tafsirType, items: const [
                    DropdownMenuItem(value: 'شيعي', child: Text('شيعي')),
                    DropdownMenuItem(value: 'سني', child: Text('سني')),
                    DropdownMenuItem(value: 'عام', child: Text('عام')),
                  ], onChanged: (v) => setState(() => tafsirType = v ?? tafsirType)),
                  TextButton(onPressed: _showTafsir, child: const Text('عرض')),
                ]),
              ]),
            )),
            if (loadingSurah) const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (error != null) SliverFillRemaining(child: Center(child: Text(error!)))
            else SliverList(delegate: SliverChildBuilderDelegate(
              (context, i) {
                final a = ayahs[page * 20 + i] as Map;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                  child: Column(children: [
                    Text('${a['text']}', textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'serif', fontSize: fontSize.toDouble(), height: 2.0, color: ink)),
                    const SizedBox(height: 8),
                    Text('۞ ${a['numberInSurah']} ۞', style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
                  ]),
                );
              },
              childCount: (ayahs.length - page * 20).clamp(0, 20).toInt(),
            )),
            if (pages > 1) SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                TextButton(onPressed: page > 0 ? () => setState(() => page--) : null, child: const Text('السابق')),
                Text('${page + 1} من $pages', style: const TextStyle(color: muted)),
                TextButton(onPressed: page + 1 < pages ? () => setState(() => page++) : null, child: const Text('التالي')),
              ]),
            )),
          ],
          if (loadingSurah && selected == null) const SliverToBoxAdapter(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});
  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  String stage = 'المتوسطة';
  String grade = 'الثاني متوسط';
  String section = 'المواد';

  final Map<String, List<String>> grades = const {
    'الابتدائية': [
      'الأول ابتدائي', 'الثاني ابتدائي', 'الثالث ابتدائي',
      'الرابع ابتدائي', 'الخامس ابتدائي', 'السادس ابتدائي'
    ],
    'المتوسطة': ['الأول متوسط', 'الثاني متوسط', 'الثالث متوسط'],
    'الإعدادية': ['الرابع إعدادي', 'الخامس إعدادي', 'السادس إعدادي'],
  };

  final List<Map<String, dynamic>> subjects = const [
    {'name': 'اللغة العربية', 'detail': 'قواعد وقراءة وأدب', 'icon': Icons.menu_book_rounded, 'color': Color(0xFFB94D68)},
    {'name': 'الرياضيات', 'detail': 'قوانين وتمارين', 'icon': Icons.calculate_rounded, 'color': Color(0xFF287BC0)},
    {'name': 'الكيمياء', 'detail': 'ملاحظات وشروحات', 'icon': Icons.science_rounded, 'color': Color(0xFF8050A8)},
    {'name': 'الفيزياء', 'detail': 'شرح ومراجعة', 'icon': Icons.bolt_rounded, 'color': Color(0xFF287A9A)},
    {'name': 'اللغة الإنكليزية', 'detail': 'قواعد ومفردات', 'icon': Icons.abc_rounded, 'color': Color(0xFFD18A22)},
    {'name': 'الأحياء', 'detail': 'ملخصات ومراجعة', 'icon': Icons.biotech_rounded, 'color': Color(0xFF39865C)},
    {'name': 'الاجتماعيات', 'detail': 'تاريخ وجغرافية', 'icon': Icons.public_rounded, 'color': Color(0xFF99733A)},
    {'name': 'التربية الإسلامية', 'detail': 'شرح ومراجعة', 'icon': Icons.mosque_rounded, 'color': Color(0xFF26745A)},
  ];

  @override
  Widget build(BuildContext context) {
    final currentGrades = grades[stage]!;
    if (!currentGrades.contains(grade)) grade = currentGrades.first;

    return _GreenPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          const Text('الدراسة',
              style: TextStyle(color: gold, fontSize: 27, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text('اختَر صفك حتى نوصلّك لموادك',
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 18),
          _SectionTitle('المرحلة الدراسية'),
          const SizedBox(height: 9),
          Row(
            children: grades.keys.map((s) {
              final selected = stage == s;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _GoldChoice(
                    label: s,
                    selected: selected,
                    onTap: () => setState(() {
                      stage = s;
                      grade = grades[s]!.first;
                    }),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _SectionTitle('اختَر الصف'),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: currentGrades.map((g) => _GoldChoice(
              label: g,
              selected: grade == g,
              onTap: () => setState(() => grade = g),
            )).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _SectionTitle('مواد $grade')),
              _SmallPill(label: 'المنهج العراقي'),
            ],
          ),
          const SizedBox(height: 10),
          ...subjects.map((subject) => _SubjectTile(
                name: subject['name'] as String,
                detail: subject['detail'] as String,
                icon: subject['icon'] as IconData,
                color: subject['color'] as Color,
                onTap: () => _openSubject(context, subject['name'] as String),
              )),
          const SizedBox(height: 12),
          const Text(
            'ملاحظة: هذه واجهة تنظيم الصفوف والمواد. روابط الكتب والدروس تحتاج اعتماد مصادر موثوقة قبل عرضها.',
            style: TextStyle(color: Colors.white60, height: 1.6, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _openSubject(BuildContext context, String subject) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _SubjectResourcesPage(
        grade: grade,
        subject: subject,
      ),
    ));
  }
}

class _SubjectResourcesPage extends StatelessWidget {
  final String grade;
  final String subject;
  const _SubjectResourcesPage({required this.grade, required this.subject});

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: _GreenPage(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              children: [
                Row(
                  children: [
                    _RoundAction(
                      icon: Icons.arrow_forward,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(subject,
                          style: const TextStyle(
                              color: gold,
                              fontSize: 23,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(grade,
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 22),
                _ResourceTile(
                  icon: Icons.menu_book_rounded,
                  title: 'الكتاب المنهجي',
                  subtitle: 'سيظهر هنا رابط الكتاب بعد اعتماد مصدره',
                ),
                _ResourceTile(
                  icon: Icons.ondemand_video_rounded,
                  title: 'شروحات المدرسين',
                  subtitle: 'ستُرتّب الدروس حسب الفصول بعد ربط المصادر',
                ),
                _ResourceTile(
                  icon: Icons.description_rounded,
                  title: 'ملخصات ومراجعات',
                  subtitle: 'المحتوى قيد التجهيز',
                ),
              ],
            ),
          ),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  final String value;
  const _SectionTitle(this.value);
  @override
  Widget build(BuildContext context) => Text(value,
      style: const TextStyle(
          color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold));
}

class _GoldChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _GoldChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: selected ? gold : const Color(0xFF06402F),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: gold.withOpacity(.8)),
            ),
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: selected ? deepGreen : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ),
        ),
      );
}

class _SmallPill extends StatelessWidget {
  final String label;
  const _SmallPill({required this.label});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: gold.withOpacity(.16),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: gold.withOpacity(.6)),
        ),
        child: Text(label,
            style: const TextStyle(color: gold, fontSize: 11)),
      );
}

class _SubjectTile extends StatelessWidget {
  final String name;
  final String detail;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _SubjectTile({
    required this.name,
    required this.detail,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        decoration: BoxDecoration(
          color: cream,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: gold, width: 1),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 2))
          ],
        ),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 29),
          ),
          title: Text(name,
              style: const TextStyle(
                  color: deepGreen, fontWeight: FontWeight.w900)),
          subtitle: Text(detail,
              style: const TextStyle(color: muted, fontSize: 12)),
          trailing: const Icon(Icons.chevron_left_rounded, color: deepGreen),
        ),
      );
}

class _ResourceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _ResourceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF06402F),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gold.withOpacity(.75)),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Icon(icon, color: gold, size: 31),
          title: Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle,
              style: const TextStyle(color: Colors.white60, height: 1.5)),
        ),
      );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool darkMode = true;
  String language = 'العربية';

  @override
  Widget build(BuildContext context) => _GreenPage(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            const Text('الإعدادات',
                style: TextStyle(
                    color: gold, fontSize: 27, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('خصّص تجربتك داخل احتياجاتي',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            _SettingsTile(
              icon: Icons.download_for_offline_rounded,
              title: 'تحميل المحتوى بالكامل',
              subtitle: 'إدارة تنزيلات القرآن والمواد عند توفر مصادرها',
              onTap: () => _message(context,
                  'التنزيل الشامل سيُفعّل بعد ربط مصادر المحتوى'),
            ),
            _SettingsTile(
              icon: Icons.menu_book_rounded,
              title: 'اختيار نوع التفسير',
              subtitle: 'شيعي / سني / عام',
              onTap: () => _message(context,
                  'اختيار التفسير متوفر داخل صفحة القرآن'),
            ),
            SwitchListTile(
              value: notifications,
              onChanged: (v) => setState(() => notifications = v),
              activeColor: gold,
              tileColor: const Color(0xFF06402F),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: gold.withOpacity(.55))),
              secondary: const Icon(Icons.notifications_active, color: gold),
              title: const Text('تفعيل الإشعارات',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.language_rounded,
              title: 'اللغة',
              subtitle: language,
              onTap: () => setState(() =>
                  language = language == 'العربية' ? 'English' : 'العربية'),
            ),
            SwitchListTile(
              value: darkMode,
              onChanged: (v) => setState(() => darkMode = v),
              activeColor: gold,
              tileColor: const Color(0xFF06402F),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: gold.withOpacity(.55))),
              secondary: const Icon(Icons.dark_mode_rounded, color: gold),
              title: const Text('المظهر الداكن',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            _SettingsTile(
              icon: Icons.cleaning_services_rounded,
              title: 'مسح الملفات المؤقتة',
              subtitle: 'لا يحذف ملفات التلاوات المحمّلة',
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                if (context.mounted) {
                  _message(context, 'تم مسح الإعدادات المؤقتة');
                }
              },
            ),
            _SettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'حول التطبيق',
              subtitle: 'احتياجاتي • الإصدار 1.0.0',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'احتياجاتي',
                applicationVersion: '1.0.0',
                applicationLegalese: 'رفيقك في الدين والدراسة',
              ),
            ),
          ],
        ),
      );

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF06402F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: gold.withOpacity(.55),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: gold),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: gold,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
