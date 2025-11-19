import 'package:flutter/material.dart';
import 'package:potfolio_mine/projectdetailed%20page.dart';
import 'data.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const PortfolioApp());

// ----------------------
// THEMES & PALETTES
// ----------------------

// Light (Sage) Palette
class LightColors {
  static const Color background = Color(0xFFFAF9F6);
  static const Color cardBackground = Color(0xFFFFFFFF);

  static const Color accent1 = Color(0xFF87A96B);
  static const Color accent2 = Color(0xFF9CAF88);
  static const Color accent3 = Color(0xFF6B8E53);
  static const Color accent4 = Color(0xFFB8A58A);
  static const Color accent5 = Color(0xFFD4C5B0);

  static const Color primaryText = Color(0xFF2C3E2E);
  static const Color secondaryText = Color(0xFF6B7C6B);
  static const Color divider = Color(0xFFE5E0D8);
}

// Dark (Black + Blue + Gold) Palette
class DarkColors {
  static const Color background = Color(0xFF0D1117);
  static const Color cardBackground = Color(0xFF161B22);

  static const Color accent1 = Color(0xFF1F6FEB);
  static const Color accent2 = Color(0xFF58A6FF);
  static const Color accent3 = Color(0xFF0A84FF);
  static const Color accent4 = Color(0xFFFFD65A);
  static const Color accent5 = Color(0xFFFFC928);

  static const Color primaryText = Color(0xFFE6EDF3);
  static const Color secondaryText = Color(0xFF94A3B8);
  static const Color divider = Color(0xFF21262D);
}

// AppColors picks the right palette dynamically
class AppColors {
  static Color background(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.background : LightColors.background;

  static Color cardBackground(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.cardBackground : LightColors.cardBackground;

  static Color accent1(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.accent1 : LightColors.accent1;

  static Color accent2(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.accent2 : LightColors.accent2;

  static Color accent3(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.accent3 : LightColors.accent3;

  static Color accent4(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.accent4 : LightColors.accent4;

  static Color accent5(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.accent5 : LightColors.accent5;

  static Color primaryText(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.primaryText : LightColors.primaryText;

  static Color secondaryText(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.secondaryText : LightColors.secondaryText;

  static Color divider(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? DarkColors.divider : LightColors.divider;
}

// ----------------------
// THEMES
// ----------------------

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: LightColors.background,
  cardColor: LightColors.cardBackground,
  primaryColor: LightColors.accent1,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: LightColors.primaryText),
    bodyLarge: TextStyle(color: LightColors.primaryText),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: LightColors.accent1,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontWeight: FontWeight.bold),
    ),
  ),
  useMaterial3: false,
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: DarkColors.background,
  cardColor: DarkColors.cardBackground,
  primaryColor: DarkColors.accent1,
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: DarkColors.primaryText),
    bodyLarge: TextStyle(color: DarkColors.primaryText),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: DarkColors.accent1,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontWeight: FontWeight.bold),
    ),
  ),
  appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
  useMaterial3: false,
);

// ----------------------
// RESPONSIVE HELPER
// ----------------------
class R {
  static double w(BuildContext context) => MediaQuery.of(context).size.width;
  static double h(BuildContext context) => MediaQuery.of(context).size.height;

  static bool isMobile(BuildContext context) => w(context) < 650;
  static bool isTablet(BuildContext context) => w(context) >= 650 && w(context) < 1100;
  static bool isDesktop(BuildContext context) => w(context) >= 1100;

  // Scales a desktop font size down on mobile
  static double text(BuildContext context, double desktopSize) =>
      isMobile(context) ? desktopSize * 0.55 : (isTablet(context) ? desktopSize * 0.8 : desktopSize);
}

// ----------------------
// MAIN APP
// ----------------------
class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Surya's Portfolio",
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system, // automatic; change to ThemeMode.light / dark to force
      home: const PortfolioPage(),
    );
  }
}

// ----------------------
// PORTFOLIO PAGE
// ----------------------
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> with SingleTickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  late AnimationController _animationController;

  final homeKey = GlobalKey();
  final skillKey = GlobalKey();
  final projectKey = GlobalKey();
  final certificateKey = GlobalKey();
  final cvKey = GlobalKey();
  final contactKey = GlobalKey();

  late final Map<String, GlobalKey> navItems;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    navItems = {
      "Home": homeKey,
      "Skills": skillKey,
      "Projects": projectKey,
      "Certificates": certificateKey,
      "CV": cvKey,
      "Contact": contactKey,
    };
  }

  @override
  void dispose() {
    _animationController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void scrollTo(GlobalKey key) {
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 700),
        curve: Curves.fastOutSlowIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.background(context);
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70.0),
        child: CustomAppBar(title: "Surya's Portfolio", navItems: navItems, onNavigate: scrollTo),
      ),
      body: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: [
            // HOME SECTION with Gradient
            Container(
              key: homeKey,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  tileMode: TileMode.clamp,
                  colors: [
                    bg,
                    AppColors.accent1(context).withOpacity(0.30),
                  ],
                ),
              ),
              child: Section(
                title: "Welcome",
                showTitle: false,
                child: SizedBox(
                  width: R.isDesktop(context) ? 900 : R.isTablet(context) ? R.w(context) * 0.85 : R.w(context) * 0.92,
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent1(context).withOpacity(0.35),
                                  blurRadius: 10 + (6 * _animationController.value),
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: R.isMobile(context) ? 60 : 90,
                              backgroundColor: Colors.transparent,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.accent1(context),
                                      AppColors.accent2(context),
                                      AppColors.accent3(context),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "C",
                                    style: TextStyle(
                                      fontSize: R.text(context, 56),
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: R.isMobile(context) ? 24 : 40),
                      // Title - use Shader but scaled text
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [AppColors.accent1(context), AppColors.accent3(context)],
                        ).createShader(bounds),
                        child: Text(
                          "Hi, I'm Suryanarayanan B",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: R.text(context, 48),
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: R.isMobile(context) ? 8 : 10),
                      Text(
                        "(Catalys)",
                        style: TextStyle(
                          color: AppColors.secondaryText(context),
                          fontSize: R.text(context, 20),
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: R.isMobile(context) ? 8 : 20),
                      Text(
                        "Flutter Developer • AI Enthusiast • Python Developer • Biochemistry Graduate",
                        style: TextStyle(
                          color: AppColors.primaryText(context),
                          fontSize: R.text(context, 16),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: R.isMobile(context) ? 16 : 30),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: R.isMobile(context) ? 14 : 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.accent1(context).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppColors.accent1(context).withOpacity(0.25), width: 1.8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.location_pin, color: AppColors.accent1(context), size: R.isMobile(context) ? 20 : 28),
                            SizedBox(width: 10),
                            Text(
                              "Kerala, India",
                              style: TextStyle(
                                color: AppColors.primaryText(context),
                                fontSize: R.text(context, 16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: R.isMobile(context) ? 24 : 40),
                    ],
                  ),
                ),
              ),
            ),

            // SKILLS SECTION
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  tileMode: TileMode.clamp,
                  colors: [
                    AppColors.background(context),
                    AppColors.accent4(context).withOpacity(0.06),
                  ],
                ),
              ),
              child: Section(
                key: skillKey,
                title: "🛠️ Skills & Proficiency",
                child: SkillsGrid(skills: skills),
              ),
            ),

            // PROJECTS SECTION
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  tileMode: TileMode.clamp,
                  colors: [
                    AppColors.background(context),
                    AppColors.accent1(context).withOpacity(0.20),
                  ],
                ),
              ),
              child: Section(
                key: projectKey,
                title: "💡 Projects Showcase",
                child: ProjectsGrid(items: projectsData),
              ),
            ),

            // CERTIFICATES SECTION
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  tileMode: TileMode.clamp,
                  colors: [
                    AppColors.background(context),
                    AppColors.accent5(context).withOpacity(0.08),
                  ],
                ),
              ),
              child: Section(
                key: certificateKey,
                title: "🏆 Certificates",
                child: CertificateGrid(
                  items: certificates,
                  onTapView: (cert) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CertificateViewer(title: cert['title']!, imageUrl: cert['image']!),
                      ),
                    );
                  },
                ),
              ),
            ),

            // CV SECTION
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accent1(context).withOpacity(0.06),
                    AppColors.accent2(context).withOpacity(0.06),
                  ],
                ),
              ),
              child: Section(
                key: cvKey,
                title: "📄 Curriculum Vitae",
                child: SizedBox(
                  width: R.isDesktop(context) ? 600 : (R.isTablet(context) ? R.w(context) * 0.85 : R.w(context) * 0.92),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.accent1(context).withOpacity(0.18), width: 1.6),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent1(context).withOpacity(0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(R.isMobile(context) ? 24 : 40),
                        child: Icon(
                          Icons.picture_as_pdf,
                          size: R.isMobile(context) ? 56 : 80,
                          color: AppColors.accent1(context),
                        ),
                      ),
                      SizedBox(height: R.isMobile(context) ? 18 : 30),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final url = myCV["pdf"]!;
                          if (await canLaunchUrl(Uri.parse(url))) {
                            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                          }
                        },
                        icon: Icon(Icons.download, size: R.isMobile(context) ? 18 : 24),
                        label: const Text("Download/Open CV"),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: R.isMobile(context) ? 20 : 32, vertical: R.isMobile(context) ? 12 : 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // CONTACT SECTION
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  tileMode: TileMode.clamp,
                  colors: [
                    AppColors.background(context),
                    AppColors.accent1(context).withOpacity(0.08),
                  ],
                ),
              ),
              child: Section(
                key: contactKey,
                title: "📧 Get In Touch",
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ContactInfo(
                      icon: Icons.email,
                      text: "snsuryanrayanan7979@gmail.com",
                      url: "mailto:snsuryanrayanan7979@gmail.com",
                      color: AppColors.accent1(context),
                    ),
                    ContactInfo(
                      icon: Icons.link,
                      text: "linkedin.com/in/suryanarayanan-b-catalys",
                      url: "https://www.linkedin.com/in/suryanarayanan-b-catalys-702a31249/",
                      color: AppColors.accent3(context),
                    ),
                    ContactInfo(
                      icon: Icons.code,
                      text: "github.com/Catalys-Tech",
                      url: "https://github.com/Catalys-Tech",
                      color: AppColors.accent2(context),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.all(20.0),
              color: AppColors.accent1(context).withOpacity(0.02),
              child: Text(
                "© 2025 Catalys (Suryanarayanan). Built with Flutter 💚",
                style: TextStyle(
                  color: AppColors.secondaryText(context),
                  fontSize: R.text(context, 14),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// ----------------------
// CONTACT INFO WIDGET
// ----------------------
class ContactInfo extends StatelessWidget {
  final IconData icon;
  final String text;
  final String url;
  final Color color;

  const ContactInfo({super.key, required this.icon, required this.text, required this.url, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: R.isMobile(context) ? 10 : 15),
      child: InkWell(
        onTap: () async {
          if (await canLaunchUrl(Uri.parse(url))) {
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(R.isMobile(context) ? 12 : 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.22), width: 1.6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(R.isMobile(context) ? 8 : 10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: R.isMobile(context) ? 20 : 28),
              ),
              SizedBox(width: R.isMobile(context) ? 12 : 20),
              Text(
                text,
                style: TextStyle(
                  color: AppColors.primaryText(context),
                  fontSize: R.text(context, 16),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------
// APP BAR
// ----------------------
class CustomAppBar extends StatelessWidget {
  final String title;
  final Map<String, GlobalKey> navItems;
  final Function(GlobalKey) onNavigate;

  const CustomAppBar({super.key, required this.title, required this.navItems, required this.onNavigate});

  Widget _navButton(BuildContext context, String text, GlobalKey key) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: () => onNavigate(key),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.accent1(context),
            fontWeight: FontWeight.bold,
            fontSize: R.text(context, 14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.cardBackground(context), AppColors.background(context)]),
        boxShadow: [
          BoxShadow(color: AppColors.accent1(context).withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(colors: [AppColors.accent1(context), AppColors.accent3(context)]).createShader(bounds),
          child: Text(
            title,
            style: TextStyle(
              fontSize: R.text(context, 20),
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        centerTitle: false,
        actions: isMobile
            ? [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu, color: AppColors.accent1(context), size: R.isMobile(context) ? 20 : 28),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          )
        ]
            : navItems.entries.map((entry) => _navButton(context, entry.key, entry.value)).toList(),
      ),
    );
  }
}

// ----------------------
// SECTION
// ----------------------
class Section extends StatelessWidget {
  final Widget child;
  final String title;
  final bool showTitle;

  const Section({super.key, required this.child, required this.title, this.showTitle = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: R.isMobile(context) ? 40 : 80, horizontal: 20),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1400),
        child: Column(
          children: [
            if (showTitle)
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [AppColors.accent1(context), AppColors.accent2(context), AppColors.accent3(context)],
                ).createShader(bounds),
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: R.text(context, 36),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            if (showTitle) SizedBox(height: R.isMobile(context) ? 20 : 50),
            child,
          ],
        ),
      ),
    );
  }
}

// ----------------------
// SKILLS GRID
// ----------------------
class SkillsGrid extends StatelessWidget {
  final List<Map<String, dynamic>> skills;
  const SkillsGrid({super.key, required this.skills});

  @override
  Widget build(BuildContext context) {
    final double cardWidth = R.isMobile(context) ? R.w(context) * 0.9 : 200;
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: skills.map((skill) {
        final Color skillColor = skill["color"] as Color;
        return Container(
          width: cardWidth,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardBackground(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: skillColor.withOpacity(0.18), width: 1.5),
            boxShadow: [
              BoxShadow(color: skillColor.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: skillColor.withOpacity(0.08), shape: BoxShape.circle),
                child: Icon(skill["icon"], size: R.isMobile(context) ? 34 : 50, color: skillColor),
              ),
              SizedBox(height: R.isMobile(context) ? 12 : 20),
              Text(
                skill["name"],
                style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.bold, fontSize: R.text(context, 16)),
              ),
              SizedBox(height: R.isMobile(context) ? 8 : 15),
              Text(
                "${(skill["level"] * 100).toInt()}%",
                style: TextStyle(color: skillColor, fontWeight: FontWeight.bold, fontSize: R.text(context, 16)),
              ),
              SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(color: AppColors.divider(context), borderRadius: BorderRadius.circular(10)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: skill["level"],
                    child: Container(
                      decoration: BoxDecoration(color: skillColor, borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ----------------------
// MINIMAL PROJECTS GRID
// ----------------------
class ProjectsGrid extends StatelessWidget {
  final List<ProjectDetail> items;
  const ProjectsGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final double cardWidth = R.isMobile(context) ? R.w(context) * 0.9 : 300;
    final double imageHeight = R.isMobile(context) ? 150 : 180;
    final Color accent = AppColors.accent1(context);

    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: items.asMap().entries.map((entry) {
        final project = entry.value;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProjectDetailPage(project: project)),
            );
          },
          child: Container(
            width: cardWidth,
            decoration: BoxDecoration(
              color: AppColors.cardBackground(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withOpacity(0.15), width: 1.3),
              boxShadow: [
                BoxShadow(
                  color: accent.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Column(
              children: [
                // PROJECT IMAGE
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: Container(
                    height: imageHeight,
                    width: double.infinity,
                    color: accent.withOpacity(0.05),
                    child: project.sections.isNotEmpty
                        ? Image.network(project.sections.first.image, fit: BoxFit.cover)
                        : const SizedBox.shrink(),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(R.isMobile(context) ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PROJECT TITLE
                      Text(
                        project.title,
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w700,
                          fontSize: R.text(context, 18),
                        ),
                      ),

                      SizedBox(height: 10),

                      // GITHUB BUTTON (optional)
                      if (project.github.isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextButton.icon(
                              onPressed: () async {
                                final url = Uri.parse(project.github);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url, mode: LaunchMode.externalApplication);
                                }
                              },
                              icon: Icon(Icons.code, color: accent, size: R.text(context, 14)),
                              label: Text(
                                "View Code",
                                style: TextStyle(
                                  color: accent,
                                  fontSize: R.text(context, 13),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ----------------------
// CERTIFICATES GRID
// ----------------------
class CertificateGrid extends StatelessWidget {
  final List<Map<String, String>> items;
  final Function(Map<String, String>) onTapView;

  const CertificateGrid({super.key, required this.items, required this.onTapView});

  @override
  Widget build(BuildContext context) {
    final double cardWidth = R.isMobile(context) ? R.w(context) * 0.9 : 340;
    final List<Color> colors = [
      AppColors.accent1(context),
      AppColors.accent2(context),
      AppColors.accent3(context),
      AppColors.accent4(context),
      AppColors.accent5(context),
    ];

    return Wrap(
      spacing: 20,
      runSpacing: 20,
      alignment: WrapAlignment.center,
      children: items.asMap().entries.map((entry) {
        final int index = entry.key;
        final Map<String, String> cert = entry.value;
        final Color color = colors[index % colors.length];

        return GestureDetector(
          onTap: () => onTapView(cert),
          child: Container(
            width: cardWidth,
            decoration: BoxDecoration(
              color: AppColors.cardBackground(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.12), width: 1.4),
              boxShadow: [BoxShadow(color: color.withOpacity(0.04), blurRadius: 14, offset: const Offset(0, 8))],
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                  child: Image.network(cert["image"]!, height: R.isMobile(context) ? 140 : 180, fit: BoxFit.cover, width: double.infinity),
                ),
                Padding(
                  padding: EdgeInsets.all(R.isMobile(context) ? 14 : 20),
                  child: Column(
                    children: [
                      Text(
                        cert["title"]!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.primaryText(context), fontWeight: FontWeight.bold, fontSize: R.text(context, 16)),
                      ),
                      SizedBox(height: R.isMobile(context) ? 10 : 16),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(0.16))),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.touch_app, color: color, size: 16),
                            const SizedBox(width: 8),
                            Text("Tap to view", style: TextStyle(color: color, fontSize: R.text(context, 12), fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ----------------------
// CERTIFICATE VIEWER
// ----------------------
class CertificateViewer extends StatelessWidget {
  final String title;
  final String imageUrl;

  const CertificateViewer({super.key, required this.title, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: TextStyle(color: AppColors.primaryText(context))),
        backgroundColor: AppColors.cardBackground(context),
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.accent1(context).withOpacity(0.12), AppColors.accent2(context).withOpacity(0.08)]),
          ),
        ),
        iconTheme: IconThemeData(color: AppColors.primaryText(context)),
      ),
      backgroundColor: AppColors.background(context),
      body: Center(
        child: InteractiveViewer(minScale: 0.1, maxScale: 4.0, child: Image.network(imageUrl, fit: BoxFit.contain)),
      ),
    );
  }
}

// ----------------------
// Responsive Layout (optional use)
// ----------------------
class ResponsiveLayout extends StatelessWidget {
  final Widget desktop;
  final Widget tablet;
  final Widget mobile;

  const ResponsiveLayout({super.key, required this.desktop, required this.tablet, required this.mobile});

  static bool isMobile(BuildContext context) => MediaQuery.of(context).size.width < 600;
  static bool isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1200;
  static bool isDesktop(BuildContext context) => MediaQuery.of(context).size.width >= 1200;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth >= 1200) {
        return desktop;
      } else if (constraints.maxWidth >= 600) {
        return tablet;
      } else {
        return mobile;
      }
    });
  }
}
