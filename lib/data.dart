import 'package:flutter/material.dart';

// ===================================
//              SKILLS
// ===================================
final List<Map<String, dynamic>> skills = [
  {
    "name": "Flutter",
    "icon": Icons.flutter_dash,
    "color": Colors.blue,
    "level": 0.8,
  },
  {
    "name": "Dart",
    "icon": Icons.code,
    "color": Colors.cyanAccent,
    "level": 0.8,
  },
  {"name": "Python", "icon": Icons.memory, "color": Colors.amber, "level": 0.7},
  {
    "name": "AI/ML",
    "icon": Icons.analytics,
    "color": Colors.deepPurple,
    "level": 0.5,
  },
  {
    "name": "Firebase",
    "icon": Icons.cloud,
    "color": Colors.orange,
    "level": 0.4,
  },
  {
    "name": "Biochemistry",
    "icon": Icons.science,
    "color": Colors.greenAccent,
    "level": 0.9,
  },
];

// ===================================
//             PROJECTS
// ===================================

class ProjectSection {
  final String image;
  final String description;

  ProjectSection({required this.image, required this.description});
}

class ProjectDetail {
  final String title;
  final String overview; // Short description
  final List<ProjectSection> sections; // Images & detailed descriptions
  final List<String> tech; // Technologies used
  final String github; // GitHub URL
  final String live; // Live demo URL (optional)

  ProjectDetail({
    required this.title,
    required this.overview,
    required this.sections,
    this.tech = const [],
    this.github = "",
    this.live = "",
  });
}

final List<ProjectDetail> projectsData = [
  ProjectDetail(
    title: "Fit Buddy",
    overview:
        "A fitness tracking app with personalized workouts and real-time analytics.",
    sections: [
      ProjectSection(
        image: "assets/fit buddy/fitbuddy1st.jpg",
        description:
            "The IcinPage is a simple, visually engaging entry screen that displays a fingerprint icon which users can tap to enter the app. It does not use biometric authentication; the fingerprint acts purely as an interactive UI element to transition into the Login Page. The design creates a modern and welcoming first impression.",
      ),
      ProjectSection(
        image: "assets/fit buddy/fitbuddysecond.jpg",
        description:
            "The Login Page provides secure access using Firebase Authentication. It includes clean input fields for email and password, along with proper validation and error handling. The layout focuses on simplicity and accessibility, ensuring a smooth sign-in experience for users.",
      ),
      ProjectSection(
        image: "assets/fit buddy/fitbuddy third.jpg",
        description:
            "The Main Page features a bottom navigation bar with three core sections: Workouts, Progress, and Profile. It allows users to easily switch between exercise routines, track fitness progress, and manage personal information. The interface is designed to be intuitive, responsive, and optimized for everyday use.",
      ),
    ],
    tech: ["Flutter", "Dart", "Firebase"],
    github: "https://github.com/Catalys-Tech/Fit-buddy",
    live: "",
  ),
  ProjectDetail(
    title: "Learn Fun",
    overview:
        "An interactive language learning app for kids with Recording features.",
    sections: [
      ProjectSection(
        image: "assets/learn fun/learn fun.jpg",
        description:
            "Main page with colorful navigation and intuitive interface.",
      ),
      ProjectSection(
        image: "assets/learn fun/learn fun page.jpg",
        description: "Voice recording and playback for pronunciation practice.",
      ),
      ProjectSection(
        image: "assets/learn fun/learn fun recordings.jpg",
        description: "Progress tracking and achievement badges for engagement.",
      ),
      ProjectSection(
        image: "assets/learn fun/learn fun achevemnts.jpg",
        description:
            "Animations and gamified learning features for fun experience.",
      ),
      ProjectSection(
        image: "assets/learn fun/learn fun prograss.jpg",
        description:
            "Animations and gamified learning features for fun experience.",
      ),
    ],
    tech: ["Flutter", "Dart"],
    github: "https://github.com/username/learn-fun",
    live: "",
  ),
];

// ===================================
//           CERTIFICATES
// ===================================

final List<Map<String, String>> certificates = [
  {
    "title": "FLUTTER DEVELOPMENT INTERNSHIP",
    "image": "assets/certificates/no image.jpg",
  },
  {
    "title": " CERTIFICATE IN ARTIFICIAL INTELLIGENCE",
    "image": "assets/certificates/no image.jpg",
  },
  {
    "title": "BACHELOR IN SCIENCE IN BIOCHEMISTRY",
    "image": "assets/certificates/no image.jpg",
  },
  {
    "title": "AI/PYTHON DEVELOPMENT INTERNSHIP",
    "image": "assets/certificates/no image.jpg",
  },
];

// ===================================
//                CV
// ===================================

final Map<String, String> myCV = {
  "title": "Suryanarayanan's CV",
  "pdf":
      "https://drive.google.com/file/d/19TvlVEOhWsun-h0l-s9OzMrURkHifqId/view?usp=sharing",
  "preview": "assets/cv/CV_17112025.png",
};
