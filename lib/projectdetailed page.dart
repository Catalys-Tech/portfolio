import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data.dart';
import 'main.dart'; // uses AppColors and R from your main file

class ProjectDetailPage extends StatefulWidget {
  final ProjectDetail project;

  const ProjectDetailPage({super.key, required this.project});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getGradientStart(BuildContext c) => AppColors.accent1(c);
  Color _getGradientEnd(BuildContext c) => AppColors.accent3(c);

  @override
  Widget build(BuildContext context) {
    final bool isMobile = R.isMobile(context);
    final bg = AppColors.background(context);
    final cardBg = AppColors.cardBackground(context);
    final accent = AppColors.accent1(context);
    final textColor = AppColors.primaryText(context);

    return Scaffold(
      backgroundColor: bg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [cardBg.withOpacity(0.98), bg.withOpacity(0.02)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(colors: [_getGradientStart(context), _getGradientEnd(context)]).createShader(bounds),
          child: Text(
            widget.project.title,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: R.text(context, 18)),
          ),
        ),
        iconTheme: IconThemeData(color: accent),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, R.isMobile(context) ? 90 : 120, 16, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER CARD
                  Container(
                    padding: EdgeInsets.all(isMobile ? 18 : 30),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.withOpacity(0.12), width: 1.6),
                      boxShadow: [
                        BoxShadow(color: accent.withOpacity(0.04), blurRadius: 18, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with gradient shader
                        ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(colors: [_getGradientStart(context), _getGradientEnd(context)]).createShader(bounds),
                          child: Text(
                            widget.project.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: R.text(context, 32),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        SizedBox(height: isMobile ? 12 : 16),
                        // Overview box
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(isMobile ? 12 : 20),
                          decoration: BoxDecoration(
                            color: AppColors.accent1(context).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.project.overview,
                            style: TextStyle(
                              color: textColor,
                              fontSize: R.text(context, 16),
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isMobile ? 18 : 28),

                  // Sections (image + description)
                  ...widget.project.sections.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final section = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(bottom: isMobile ? 18 : 28),
                      child: ProjectSectionWidget(
                        section: section,
                        index: idx,
                        key: ValueKey('section_$idx'),
                      ),
                    );
                  }).toList(),

                  SizedBox(height: isMobile ? 12 : 20),

                  // Technologies used
                  Container(
                    padding: EdgeInsets.all(isMobile ? 14 : 20),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.accent3(context).withOpacity(0.08), width: 1.4),
                      boxShadow: [BoxShadow(color: AppColors.accent3(context).withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 6))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(isMobile ? 8 : 10),
                              decoration: BoxDecoration(
                                color: AppColors.accent3(context).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.code, color: AppColors.accent3(context), size: isMobile ? 18 : 22),
                            ),
                            SizedBox(width: 12),
                            Text(
                              "Technologies Used",
                              style: TextStyle(color: textColor, fontSize: R.text(context, 18), fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: isMobile ? 12 : 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: widget.project.tech.asMap().entries.map((e) {
                            final tIndex = e.key;
                            final tech = e.value;
                            // pick colors from the app palette in rotation
                            final List<Color> techColors = [
                              AppColors.accent1(context),
                              AppColors.accent2(context),
                              AppColors.accent3(context),
                              AppColors.accent4(context),
                              AppColors.accent5(context),
                            ];
                            final techColor = techColors[tIndex % techColors.length];

                            return Container(
                              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: techColor.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: techColor.withOpacity(0.16), width: 1.4),
                              ),
                              child: Text(
                                tech,
                                style: TextStyle(color: techColor, fontWeight: FontWeight.w600, fontSize: R.text(context, 14)),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isMobile ? 18 : 28),

                  // Action buttons (GitHub / Live)
                  Center(
                    child: Wrap(
                      spacing: isMobile ? 10 : 18,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        if (widget.project.github.isNotEmpty)
                          _buildActionButton(
                            icon: Icons.code,
                            label: "View on GitHub",
                            start: AppColors.accent1(context),
                            end: AppColors.accent2(context),
                            onPressed: () async {
                              final uri = Uri.parse(widget.project.github);
                              if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
                            },
                          ),
                        if (widget.project.live.isNotEmpty)
                          _buildActionButton(
                            icon: Icons.launch,
                            label: "View Live Demo",
                            start: AppColors.accent3(context),
                            end: AppColors.accent4(context),
                            onPressed: () async {
                              final uri = Uri.parse(widget.project.live);
                              if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
                            },
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: isMobile ? 24 : 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color start,
    required Color end,
    required VoidCallback onPressed,
  }) {
    final bool isMobile = R.isMobile(context);
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: isMobile ? 16 : 20),
      label: Text(label, style: TextStyle(fontSize: R.text(context, 16), fontWeight: FontWeight.w700)),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 26, vertical: isMobile ? 10 : 16),
        backgroundColor: start,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
        shadowColor: start.withOpacity(0.22),
      ),
    );
  }
}

// ----------------------
// Project Section Widget (responsive & themed)
// ----------------------
class ProjectSectionWidget extends StatefulWidget {
  final ProjectSection section;
  final int index;

  const ProjectSectionWidget({super.key, required this.section, required this.index});

  @override
  State<ProjectSectionWidget> createState() => _ProjectSectionWidgetState();
}

class _ProjectSectionWidgetState extends State<ProjectSectionWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.index * 120), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = R.isMobile(context);
    final cardBg = AppColors.cardBackground(context);
    final accentStart = AppColors.accent1(context);
    final accentEnd = AppColors.accent3(context);
    final textColor = AppColors.primaryText(context);

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _controller,
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accentStart.withOpacity(0.10), width: 1.2),
            boxShadow: [BoxShadow(color: accentStart.withOpacity(0.03), blurRadius: 12, offset: const Offset(0, 8))],
          ),
          child: isMobile
              ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.section.image.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    color: accentStart.withOpacity(0.04),
                    child: Image.network(widget.section.image, fit: BoxFit.cover),
                  ),
                ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.accent1(context).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.section.description,
                  style: TextStyle(color: textColor, fontSize: R.text(context, 15), height: 1.6),
                ),
              ),
            ],
          )
              : Row(
            children: [
              Expanded(
                flex: 6,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 260,
                    color: accentStart.withOpacity(0.04),
                    child: widget.section.image.isNotEmpty
                        ? Image.network(widget.section.image, fit: BoxFit.cover, width: double.infinity)
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              SizedBox(width: 24),
              Expanded(
                flex: 5,
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent1(context).withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.section.description,
                    style: TextStyle(color: textColor, fontSize: R.text(context, 16), height: 1.6),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
