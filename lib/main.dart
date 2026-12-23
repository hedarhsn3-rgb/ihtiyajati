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
  final pages = const [HomeScreen(), QuranScreen(), StudyScreen(), SettingsScreen()];
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(child: IndexedStack(index: tab, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE4EFE8),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'القرآن'),
            NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'الدراسة'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const SizedBox(height: 12),
      const Text('احتياجاتي', style: TextStyle(fontSize: 31, fontWeight: FontWeight.w900, color: deepGreen)),
      const Text('دراستك وقراءتك في مكان واحد', style: TextStyle(color: muted, fontSize: 15)),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [deepGreen, emerald]),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.auto_stories_rounded, color: gold, size: 36),
          SizedBox(height: 18),
          Text('القرآن الكريم', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('قراءة مريحة وتلاوات قابلة للتنزيل', style: TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 18),
      const _HomeTile(icon: Icons.menu_book, title: 'قارئ القرآن', subtitle: 'السور والآيات والتلاوات'),
      const _HomeTile(icon: Icons.school, title: 'الدراسة', subtitle: 'مساحة للكتب والشروحات'),
      const _HomeTile(icon: Icons.download_for_offline, title: 'العمل دون إنترنت', subtitle: 'نزّل السورة والصوت لاستخدامهما لاحقاً'),
    ],
  );
}

class _HomeTile extends StatelessWidget {
  final IconData icon; final String title; final String subtitle;
  const _HomeTile({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: const Color(0xFFEAF1EB), child: Icon(icon, color: emerald)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
      subtitle: Text(subtitle, style: const TextStyle(color: muted)),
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

class StudyScreen extends StatelessWidget {
  const StudyScreen({super.key});
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: ListView(padding: const EdgeInsets.all(20), children: const [
      Text('الدراسة', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: deepGreen)),
      SizedBox(height: 12),
      _HomeTile(icon: Icons.menu_book, title: 'الكتب المنهجية', subtitle: 'سيتم ربط مصادر الكتب الرسمية في المرحلة التالية'),
      _HomeTile(icon: Icons.ondemand_video, title: 'شروحات المدرسين', subtitle: 'سيتم إضافة دروس موثوقة حسب الصف والمادة'),
      _HomeTile(icon: Icons.event_note, title: 'جدول الدراسة', subtitle: 'قيد الإضافة'),
    ]),
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int cacheCount = 0;
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('الإعدادات', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: deepGreen)),
      const SizedBox(height: 12),
      Card(color: Colors.white, elevation: 0, child: ListTile(
        leading: const Icon(Icons.delete_sweep, color: emerald),
        title: const Text('مسح الملفات المؤقتة'),
        subtitle: const Text('لا يحذف السور أو التلاوات التي نزلتها'),
        onTap: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم مسح الإعدادات المؤقتة')));
        },
      )),
      const Card(color: Colors.white, elevation: 0, child: Padding(
        padding: EdgeInsets.all(16),
        child: Text('ملاحظة: السور التي فتحتها تُحفظ محلياً تلقائياً. تنزيل التلاوة يتم من داخل صفحة السورة. تنزيل كل المحتوى دفعة واحدة سيضاف بعد تحديد مصادره وأحجامه.', style: TextStyle(height: 1.7, color: muted)),
      )),
    ]),
  );
}
