// lib/supabase_main.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:potfolio_mine/pages/cred_page.dart';
import 'package:potfolio_mine/pages/supbase_utilities.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

// ---------------- MODELS ----------------
class Project {
  String id;
  String title;
  String overview;
  String description;
  List<String> toolsUsed;
  String githubLink;
  String imageUrl;
  DateTime createdAt;

  Project({
    required this.id,
    required this.title,
    required this.overview,
    required this.description,
    required this.toolsUsed,
    required this.githubLink,
    required this.imageUrl,
    required this.createdAt,
  });

  factory Project.fromMap(Map<String, dynamic> m) {
    return Project(
      id: (m['id'] ?? m['id']?.toString() ?? '').toString(),
      title: m['title'] ?? '',
      overview: m['overview'] ?? '',
      description: m['description'] ?? '',
      toolsUsed: (m['tools_used'] as List?)?.map((e) => e.toString()).toList() ??
          (m['toolsUsed'] as List?)?.map((e) => e.toString()).toList() ??
          [],
      githubLink: m['github_link'] ?? m['githubLink'] ?? '',
      imageUrl: m['image_url'] ?? m['imageUrl'] ?? '',
      createdAt: DateTime.tryParse(m['created_at']?.toString() ?? '') ??
          DateTime.tryParse(m['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class Certificate {
  String id;
  String title;
  String issuer;
  String verificationUrl;
  String imageUrl;
  DateTime createdAt;

  Certificate({
    required this.id,
    required this.title,
    required this.issuer,
    required this.verificationUrl,
    required this.imageUrl,
    required this.createdAt,
  });

  factory Certificate.fromMap(Map<String, dynamic> m) {
    return Certificate(
      id: (m['id'] ?? '').toString(),
      title: m['title'] ?? '',
      issuer: m['issuer'] ?? '',
      verificationUrl: m['verification_url'] ?? m['verificationUrl'] ?? '',
      imageUrl: m['image_url'] ?? m['imageUrl'] ?? '',
      createdAt: DateTime.tryParse(m['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

// ---------------- MAIN ----------------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://rcdckiqwntqollpzpkzq.supabase.co',
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJjZGNraXF3bnRxb2xscHpwa3pxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwNzQ2MzYsImV4cCI6MjA3OTY1MDYzNn0.fMNnzukAQDzI2hHqzcdU0UyGWoswXsxHcQB0QzzQoas',
    debug: true,
  );

  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Portfolio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        // Adjusted for a cleaner, modern dark theme
        scaffoldBackgroundColor: const Color(0xFF0D1117), // GitHub dark background
        cardColor: const Color(0xFF161B22), // Slightly lighter card color
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF58A6FF), // A vibrant blue
          brightness: Brightness.dark,
          primary: const Color(0xFF58A6FF),
        ),
      ),
      home: const PortfolioHomePage(),
      routes: {
        // Assuming AdminPanelSupabase is correctly defined in cred_page.dart
        '/admin': (_) => const AdminPanelSupabase(),
      },
    );
  }
}

// ---------------- Utilities ----------------

void _showSnack(BuildContext context, String msg, {bool error = false}) {
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }
}

Future<void> _launchUrl(BuildContext context, String url) async {
  if (url.isEmpty) {
    _showSnack(context, "URL is empty");
    return;
  }

  // Ensure URL is valid
  Uri uri;
  try {
    uri = Uri.parse(url.startsWith("http") ? url : "https://$url");
  } catch (e) {
    _showSnack(context, "Invalid URL");
    return;
  }

  try {
    final bool launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication, // IMPORTANT
    );

    if (!launched) {
      _showSnack(context, "Could not launch URL");
    }
  } catch (e) {
    _showSnack(context, "Launch error: $e");
  }
}

/// Minimal popup that displays the image in an InteractiveViewer
Future<void> showImagePopup(BuildContext context, String imageUrl) async {
  if (imageUrl.isEmpty) {
    _showSnack(context, 'Image not available');
    return;
  }

  await showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        insetPadding: const EdgeInsets.all(12),
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: Colors.black,
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 0.5,
                maxScale: 4.0,
                child: _buildImageWidget(imageUrl, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// Improved image widget for cleaner loading/error states
Widget _buildImageWidget(String urlOrPath, {BoxFit fit = BoxFit.cover}) {
  if (urlOrPath.isEmpty) {
    return Container(
      color: Colors.grey.shade900,
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported, size: 40),
    );
  }
  final isNetwork = urlOrPath.startsWith('http');
  if (isNetwork) {
    return Image.network(
      urlOrPath,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, prog) {
        if (prog == null) return child;
        return Center(
            child: CircularProgressIndicator(
                value: prog.expectedTotalBytes != null
                    ? prog.cumulativeBytesLoaded / (prog.expectedTotalBytes ?? 1)
                    : null));
      },
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey.shade900,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image, size: 40),
      ),
    );
  } else {
    // Handling local file path (less common in web portfolio, but preserved)
    final file = File(urlOrPath);
    if (!file.existsSync()) {
      return Container(
        color: Colors.grey.shade900,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image, size: 40),
      );
    }
    return Image.file(file, fit: fit, width: double.infinity, height: double.infinity);
  }
}

// legacy buildImage name is preserved but marked as deprecated style
@Deprecated('Use _buildImageWidget with a fixed height wrapped in a SizedBox instead.')
Widget buildImage(String urlOrPath, double height) {
  return SizedBox(
    height: height,
    width: double.infinity,
    child: _buildImageWidget(urlOrPath, fit: BoxFit.cover),
  );
}

// ---------------- Home / UI ----------------

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});
  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {
    'Skills': GlobalKey(),
    'Projects': GlobalKey(),
    'Certificates': GlobalKey(),
    'CV': GlobalKey(),
    'Contact': GlobalKey(),
  };

  void _scrollTo(String key) {
    final target = _sectionKeys[key];
    if (target?.currentContext != null) {
      Scrollable.ensureVisible(
        target!.currentContext!,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _topAppBar() {
    final keys = _sectionKeys.keys.toList();
    // Check if screen is large enough for inline navigation
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return AppBar(
      title: Text("Surya's Portfolio", style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
      backgroundColor: Theme.of(context).cardColor.withOpacity(0.95),
      elevation: 4,
      actions: [
        if (isDesktop)
          ...keys
              .map((k) => TextButton(
            onPressed: () => _scrollTo(k),
            child: Text(
              k,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
            ),
          ))
              ,

      ],
    );
  }

  // Custom Drawer for mobile navigation
  Widget _buildDrawer(BuildContext context) {
    final keys = _sectionKeys.keys.toList();
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
            child: const Text('Navigation', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          ...keys.map((k) => ListTile(
            title: Text(k),
            leading: Icon(Icons.arrow_right, color: Theme.of(context).colorScheme.primary),
            onTap: () {
              Navigator.pop(context); // Close the drawer
              _scrollTo(k);
            },
          )),
          const Divider(),
          ListTile(
            title: const Text('Admin Panel'),
            leading: const Icon(Icons.shield),
            onTap: () => Navigator.pushNamed(context, '/admin'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: _topAppBar(),
      ),
      drawer: isDesktop ? null : _buildDrawer(context), // Use drawer on mobile
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/admin'),
        tooltip: 'Admin Login',
        child: const Icon(Icons.shield),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const IntroductionSection(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const OverviewSection(),
                  const SizedBox(height: 30),
                  const QuoteCard(
                    quote: "Programs must be written for people to read, and only incidentally for machines to execute.",
                    author: "Harold Abelson",
                  ),
                  const SizedBox(height: 50),
                  SectionWrapper(
                      key: _sectionKeys['Skills'],
                      title: 'Technical Skills 🛠️',
                      quote: 'Skill is the unified force of experience, intellect and passion.',
                      child: const SkillsList(),
                    ),

                  const SizedBox(height: 50),
                  const QuoteCard(
                    quote: "Live as if you were to die tomorrow. Learn as if you were to live forever.",
                    author: "Mahatma Gandhi",
                  ),
                  const SizedBox(height: 50),
                   SectionWrapper(
                      key: _sectionKeys['Projects'],
                      title: 'Personal Projects 💼',
                      quote: 'Projects speak louder than promises.',
                      child: const ProjectsGrid(),
                    ),

                  const SizedBox(height: 50),
                  const QuoteCard(
                    quote: "It always seems impossible until it's done.",
                    author: "Nelson Mandela",
                  ),
                  const SizedBox(height: 50),
                   SectionWrapper(
                      key: _sectionKeys['Certificates'],
                      title: 'Certificates 🎓',
                      quote: 'Every certificate is proof of dedication.',
                      child: const CertificatesGrid(),
                    ),

                  const SizedBox(height: 50),
                  const QuoteCard(
                    quote: "The future depends on what you do today.",
                    author: "Mahatma Gandhi",
                  ),
                  const SizedBox(height: 50),
                   SectionWrapper(
                      key: _sectionKeys['CV'],
                      title: 'Curriculum Vitae 📄',
                      quote: 'Your CV narrates who you are before you even speak.',
                      child: const CVCard(),
                    ),

                  const SizedBox(height: 50),
                  const QuoteCard(
                    quote: "The currency of real networking is not greed but generosity.",
                    author: "Keith Ferrazzi",
                  ),
                  const SizedBox(height: 50),
                   SectionWrapper(
                      key: _sectionKeys['Contact'],
                      title: 'Contact & Connect 📧',
                      quote: 'Connections build opportunities.',
                      child: const ContactCard(),
                    ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- UI Components ----------------

class SectionWrapper extends StatelessWidget {
  final String title;
  final String quote;
  final Widget child;

  const SectionWrapper({super.key, required this.title, required this.child, required this.quote});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          quote,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white70,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }
}

class IntroductionSection extends StatelessWidget {
  const IntroductionSection({super.key});

  @override
  Widget build(BuildContext context) {
    // Version B — SN only, no popup
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0D0B1A),
            Theme.of(context).colorScheme.primary.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // PROFILE circle with SN (no popup)
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 4,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            child: const CircleAvatar(
              radius: 70,
              backgroundColor: Colors.transparent,
              child: Text(
                "SN",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Suryanarayanan B',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '|Flutter Developer |BSC Biochemistry|\n|AI/Python Developer| ',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OverviewSection extends StatelessWidget {
  const OverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // More rounded
      child: Padding(
        padding: const EdgeInsets.all(24.0), // More padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('About Me',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith( // Slightly larger header
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                )),
            const SizedBox(height: 12),
            Text(
              'Passionate Flutter developer with experience in building beautiful, '
                  'performant mobile applications. I love creating user-friendly interfaces '
                  'and solving complex problems with elegant solutions.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
class QuoteCard extends StatelessWidget {
  final String quote;
  final String author;

  const QuoteCard({super.key, required this.quote, required this.author});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF3A0CA3), // Deep Purple
            Color(0xFF240046), // Dark Purple
            Color(0xFF000000), // Black Fade
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.35),
            blurRadius: 14,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.format_quote,
              size: 32,
              color: Colors.purpleAccent.withOpacity(0.9),
            ),
            const SizedBox(height: 12),

            // Quote Text
            Text(
              quote,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: Colors.white.withOpacity(0.9),
                height: 1.4,
              ),
            ),

            const SizedBox(height: 12),

            // Author
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "— $author",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class ContactCard extends StatelessWidget {
  const ContactCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [

            InkWell(
              child: ListTile(
                leading: Icon(Icons.email, color: Theme.of(context).colorScheme.secondary),
                title: const Text('Email'),
                subtitle: const Text('snsuryanaryanan7979@gmail.com'),
              ),
            ),

            InkWell(
              onTap: () => _launchUrl(context, 'tel:8921252500'),
              child: ListTile(
                leading: Icon(Icons.phone, color: Theme.of(context).colorScheme.secondary),
                title: const Text('Phone'),
                subtitle: const Text('8921252500'),
              ),
            ),

            InkWell(
              onTap: () => _launchUrl(context, 'https://github.com/Catalys-Tech'),
              child: ListTile(
                leading: Icon(Icons.code, color: Theme.of(context).colorScheme.secondary),
                title: const Text('GitHub'),
                subtitle: const Text('github.com/Catalys-Tech'),
              ),
            ),

            InkWell(
              onTap: () => _launchUrl(context, 'https://www.linkedin.com/in/suryanarayanan-b-catalys-702a31249/'),
              child: ListTile(
                leading: Icon(Icons.work, color: Theme.of(context).colorScheme.secondary),
                title: const Text('LinkedIn'),
                subtitle: const Text('linkedin.com/in/suryanarayanan-b'),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

// ------------------- Data widgets (Supabase streams) -------------------

class SkillsList extends StatelessWidget {
  const SkillsList({super.key});

  // Helper function for a visually appealing skill pill
  Widget _buildSkillPill(BuildContext context, String skillName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
      ),
      child: Text(
        skillName,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stream = supabase.from('skills').stream(primaryKey: ['id']).order('created_at', ascending: false);
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return const Text(
            'No skills added yet',
            style: TextStyle(color: Colors.white70),
          );
        }
        final rows = snap.data!;
        final skills = rows.map((r) => r['name'].toString()).toList();

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: skills.map((s) => _buildSkillPill(context, s)).toList(),
        );
      },
    );
  }
}

class ProjectsGrid extends StatelessWidget {
  const ProjectsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final stream = supabase.from('projects').stream(primaryKey: ['id']).order('created_at', ascending: false);
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final rows = snap.data!;
        if (rows.isEmpty) {
          return const Text(
            'No projects added yet',
            style: TextStyle(color: Colors.white70),
          );
        }
        final projects = rows.map((r) => Project.fromMap(r)).toList();
        return LayoutBuilder(
          builder: (context, constraints) {
            final cross = constraints.maxWidth > 900
                ? 3
                : constraints.maxWidth > 600
                ? 2
                : 1;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: projects.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cross,
                crossAxisSpacing: 20, // Increased spacing
                mainAxisSpacing: 20, // Increased spacing
                childAspectRatio: 0.9,
              ),
              itemBuilder: (context, i) => ProjectCard(project: projects[i]),
            );
          },
        );
      },
    );
  }
}

class ProjectCard extends StatelessWidget {
  final Project project;

  const ProjectCard({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.15), width: 1),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProjectDetailPage(project: project),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            GestureDetector(
              onTap: () => showImagePopup(context, project.imageUrl),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: _buildImageWidget(project.imageUrl, fit: BoxFit.cover),
              ),
            ),
            Expanded( // Use Expanded to control vertical space
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.overview,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    // Tools (Chips)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: project.toolsUsed
                          .take(3)
                          .map(
                            (tool) => Chip(
                          label: Text(tool, style: const TextStyle(fontSize: 11)),
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                          labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectDetailPage extends StatelessWidget {
  final Project project;

  const ProjectDetailPage({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(project.title),
        actions: [
          if (project.githubLink.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.code),
              onPressed: () => _launchUrl(context, project.githubLink),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => showImagePopup(context, project.imageUrl),
              child: SizedBox(
                height: 320,
                width: double.infinity,
                child: _buildImageWidget(project.imageUrl, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    project.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Technologies Used:',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: project.toolsUsed
                        .map((tool) => Chip(
                      label: Text(tool),
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CertificatesGrid extends StatelessWidget {
  const CertificatesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final stream = supabase.from('certificates').stream(primaryKey: ['id']).order('created_at', ascending: false);
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final rows = snap.data!;
        if (rows.isEmpty) {
          return const Text(
            'No certificates added yet',
            style: TextStyle(color: Colors.white70),
          );
        }
        final certs = rows.map((r) => Certificate.fromMap(r)).toList();
        final cross = MediaQuery.of(context).size.width > 1200
            ? 5
            : MediaQuery.of(context).size.width > 800
            ? 4
            : MediaQuery.of(context).size.width > 600
            ? 3
            : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: certs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cross,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.70,
          ),
          itemBuilder: (context, i) => CertificateTile(certificate: certs[i]),
        );
      },
    );
  }
}
class CertificateTile extends StatelessWidget {
  final Certificate certificate;

  const CertificateTile({super.key, required this.certificate});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CertificateDetail(certificate: certificate),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => showImagePopup(context, certificate.imageUrl),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: _buildImageWidget(
                  certificate.imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    certificate.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    certificate.issuer,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class CertificateDetail extends StatelessWidget {
  final Certificate certificate;

  const CertificateDetail({super.key, required this.certificate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(certificate.title),
        actions: [
          if (certificate.verificationUrl.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.verified),
              tooltip: 'Verify Certificate',
              onPressed: () => _launchUrl(context, certificate.verificationUrl),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => showImagePopup(context, certificate.imageUrl),
              child: SizedBox(
                height: 360,
                width: double.infinity,
                child: _buildImageWidget(
                  certificate.imageUrl,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    certificate.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Issued by:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    certificate.issuer,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),

                  const SizedBox(height: 16),

                  if (certificate.verificationUrl.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.verified_user),
                        label: const Text('View Verification Link'),
                        onPressed: () =>
                            _launchUrl(context, certificate.verificationUrl),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class CVCard extends StatelessWidget {
  const CVCard({super.key});

  Future<Map<String, dynamic>?> _fetchCV() async {
    try {
      final res = await supabase
          .from('cv')
          .select()
          .eq('id', 'main_cv_file')
          .maybeSingle();
      return res;
    } catch (e) {
      print("CV Fetch Error: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _fetchCV(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snap.hasData || snap.data == null) {
          return const Text('CV not uploaded yet',
              style: TextStyle(color: Colors.white70));
        }

        final cvUrl = snap.data!['cv_url'] ?? '';
        final imageUrl = snap.data!['image_url'] ?? '';

        return Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: Card(
              elevation: 8,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // --- Image block ---
                  SizedBox(
                    width: double.infinity,
                    height: 180,
                    child: imageUrl.isNotEmpty
                        ? GestureDetector(
                      onTap: () => showImagePopup(context, imageUrl),
                      child: _buildImageWidget(
                        imageUrl,
                        fit: BoxFit.cover,
                      ),
                    )
                        : Container(
                      color: Colors.black87,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.picture_as_pdf,
                        size: 60,
                        color: Colors.white54,
                      ),
                    ),
                  ),

                  // --- Button block ---
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Download My CV',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color:
                            Theme.of(context).colorScheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          icon: const Icon(Icons.download),
                          label: const Text("Download"),
                          onPressed: cvUrl.isNotEmpty
                              ? () => _launchUrl(context, cvUrl)
                              : null,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 40),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
