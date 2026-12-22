
import 'package:flutter/material.dart';

void main() {
  runApp(const IhtiyajatiApp());
}

const Color purple = Color(0xFF7668D8);
const Color dark = Color(0xFF252044);

class IhtiyajatiApp extends StatelessWidget {
  const IhtiyajatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'احتياجاتي',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF1EDFF),
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 4;

  void openPage(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SectionPage(title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFDCD3FF),
                Color(0xFFF5F1FF),
                Color(0xFFE9E3FF),
              ],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(
                  children: [
                    circleButton(
                      Icons.notifications_none,
                      () => openPage('الإشعارات'),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.school, color: purple),
                            SizedBox(width: 8),
                            Text(
                              'احتياجاتي',
                              style: TextStyle(
                                color: dark,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    circleButton(
                      Icons.person_outline,
                      () => openPage('حسابي'),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                const Text(
                  'أهلاً بك',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'كل ما تحتاجه لدراستك في مكان واحد',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: featureCard(
                        'الدراسة',
                        'كتبك وموادك الدراسية',
                        Icons.auto_stories,
                        const [Color(0xFF8F9AF5), Color(0xFF7668D8)],
                        () => openPage('الدراسة'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: featureCard(
                        'القرآن الكريم',
                        'تلاوة وتفسير ومعاني',
                        Icons.mosque,
                        const [Color(0xFF343A72), Color(0xFF20264F)],
                        () => openPage('القرآن الكريم'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'خدماتك التعليمية',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: tile(
                        'الكتب المنهجية',
                        Icons.menu_book,
                        () => openPage('الكتب المنهجية'),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: tile(
                        'جدولك اليومي',
                        Icons.calendar_month,
                        () => openPage('جدولك اليومي'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Row(
                  children: [
                    Expanded(
                      child: tile(
                        'معاني وتفسير',
                        Icons.auto_stories_outlined,
                        () => openPage('معاني وتفسير'),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: tile(
                        'شروحات المدرسين',
                        Icons.ondemand_video,
                        () => openPage('شروحات المدرسين'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'اختر مرحلتك الدراسية',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    stage('الابتدائية', '1 - 6'),
                    const SizedBox(width: 9),
                    stage('المتوسطة', '1 - 3'),
                    const SizedBox(width: 9),
                    stage('الإعدادية', '4 - 6'),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedTab,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: purple,
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            setState(() => selectedTab = index);
            if (index != 4) {
              openPage([
                'الإعدادات',
                'المفضلة',
                'البحث',
                'الأقسام',
                'الرئيسية',
              ][index]);
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              label: 'الإعدادات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              label: 'المفضلة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'البحث',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view),
              label: 'الأقسام',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
          ],
        ),
      ),
    );
  }

  Widget circleButton(IconData icon, VoidCallback action) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: action,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Icon(icon, color: purple),
        ),
      ),
    );
  }

  Widget featureCard(
    String title,
    String subtitle,
    IconData icon,
    List<Color> colors,
    VoidCallback action,
  ) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        height: 158,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 34),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget tile(String title, IconData icon, VoidCallback action) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 94,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: purple, size: 27),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: dark,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget stage(String title, String grades) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: dark,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'الصفوف $grades',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionPage extends StatelessWidget {
  final String title;

  const SectionPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F0FF),
        appBar: AppBar(
          title: Text(title),
          backgroundColor: const Color(0xFFF3F0FF),
        ),
        body: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ),
      ),
    );
  }
}
