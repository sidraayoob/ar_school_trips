import 'package:flutter/foundation.dart';

// ─── Pure frontend mock data & models ────────────────────────────────────────
// No Firebase imports — swap these with real services later

// ══════════════════════════════════════════════════════════════════════════════
// MODELS
// ══════════════════════════════════════════════════════════════════════════════

enum UserRole { admin, user }
enum BadgeTier { bronze, silver, gold }
enum PuzzleType { mysteryObject, findItem }

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String username;
  final UserRole role;
  final int points;
  final int level;
  final List<String> badgeIds;
  final List<String> completedQuizIds;
  final List<String> completedPuzzleIds;
  final List<String> viewedPackageIds;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.username,
    this.role = UserRole.user,
    this.points = 0,
    this.level = 1,
    this.badgeIds = const [],
    this.completedQuizIds = const [],
    this.completedPuzzleIds = const [],
    this.viewedPackageIds = const [],
  });

  bool get isAdmin => role == UserRole.admin;

  UserModel copyWith({
    int? points, int? level, List<String>? badgeIds,
    List<String>? completedQuizIds, List<String>? completedPuzzleIds,
    List<String>? viewedPackageIds,
  }) => UserModel(
    uid: uid, email: email, displayName: displayName,
    username: username, role: role,
    points: points ?? this.points,
    level: level ?? this.level,
    badgeIds: badgeIds ?? this.badgeIds,
    completedQuizIds: completedQuizIds ?? this.completedQuizIds,
    completedPuzzleIds: completedPuzzleIds ?? this.completedPuzzleIds,
    viewedPackageIds: viewedPackageIds ?? this.viewedPackageIds,
  );
}

class ARPackage {
  final String id;
  final String title;
  final String description;
  final String subject;
  final int gradeLevel;
  final String thumbnailUrl;
  final String modelUrl;
  final String qrCode;
  final String siteLocation;
  final List<ARLabel> labels;
  final List<String> quizIds;
  final List<String> puzzleIds;
  final DateTime createdAt;

  const ARPackage({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.gradeLevel,
    this.thumbnailUrl = '',
    this.modelUrl = '',
    required this.qrCode,
    required this.siteLocation,
    this.labels = const [],
    this.quizIds = const [],
    this.puzzleIds = const [],
    required this.createdAt,
  });
}

class ARLabel {
  final String text;
  final String description;
  const ARLabel({required this.text, required this.description});
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final int points;
  const QuizQuestion({required this.question, required this.options, required this.correctIndex, this.points = 10});
}

class Quiz {
  final String id;
  final String packageId;
  final String title;
  final List<QuizQuestion> questions;
  final int totalPoints;
  const Quiz({required this.id, required this.packageId, required this.title, required this.questions, required this.totalPoints});
}

class PuzzleItem {
  final String id;
  final String name;
  final String imageUrl;
  final String clue;
  bool found;
  PuzzleItem({required this.id, required this.name, required this.imageUrl, required this.clue, this.found = false});
}

class Puzzle {
  final String id;
  final String packageId;
  final String title;
  final String description;
  final String instruction;
  final PuzzleType type;
  final List<PuzzleItem> items;
  final int pointsReward;
  final String? hintText;
  const Puzzle({
    required this.id, required this.packageId, required this.title,
    required this.description, required this.instruction, required this.type,
    required this.items, required this.pointsReward, this.hintText,
  });
}

class BadgeModel {
  final String id;
  final String name;
  final String description;
  final String icon;
  final BadgeTier tier;
  final int pointsRequired;
  const BadgeModel({
    required this.id, required this.name, required this.description,
    required this.icon, required this.tier, required this.pointsRequired,
  });
}

// ══════════════════════════════════════════════════════════════════════════════
// MOCK DATA
// ══════════════════════════════════════════════════════════════════════════════

class MockData {
  static const List<String> subjects = [
    'History', 'Science', 'Geography', 'Art', 'Mathematics', 'Biology', 'Technology',
  ];
  static const List<int> grades = [1,2,3,4,5,6,7,8,9,10,11,12];

  static final List<ARPackage> packages = [
    ARPackage(
      id: 'p1', title: 'Erbil Citadel History', description: 'Explore 6000 years of history at one of the oldest continuously inhabited sites in the world. Scan QR codes to reveal 3D reconstructions of ancient structures.',
      subject: 'History', gradeLevel: 7,
      qrCode: 'geshtar_p1', siteLocation: 'Erbil Citadel, Kurdistan',
      labels: const [ARLabel(text: 'Ancient Gate', description: 'The main entrance built in the 2nd millennium BC'), ARLabel(text: 'Ottoman Tower', description: 'Watchtower constructed during Ottoman rule')],
      quizIds: const ['q1'], puzzleIds: const ['pz1'],
      createdAt: DateTime(2025, 1, 10),
    ),
    ARPackage(
      id: 'p2', title: 'Mesopotamian Artifacts', description: 'Discover ancient Mesopotamian civilizations through interactive 3D artifacts. Perfect for history and archaeology enthusiasts.',
      subject: 'History', gradeLevel: 8,
      qrCode: 'geshtar_p2', siteLocation: 'Erbil Museum, Kurdistan',
      labels: const [ARLabel(text: 'Clay Tablet', description: 'Ancient writing on clay'), ARLabel(text: 'Bronze Axe', description: 'Weapon from 2000 BC')],
      quizIds: const ['q2'], puzzleIds: const ['pz2'],
      createdAt: DateTime(2025, 1, 15),
    ),
    ARPackage(
      id: 'p3', title: 'Plant Cell Biology', description: 'Explore the inner workings of a plant cell in stunning 3D. Zoom in on organelles and learn their functions through interactive labels.',
      subject: 'Biology', gradeLevel: 6,
      qrCode: 'geshtar_p3', siteLocation: 'Classroom / Lab',
      labels: const [ARLabel(text: 'Chloroplast', description: 'Site of photosynthesis'), ARLabel(text: 'Cell Wall', description: 'Provides structural support')],
      quizIds: const ['q3'], puzzleIds: const [],
      createdAt: DateTime(2025, 1, 20),
    ),
    ARPackage(
      id: 'p4', title: 'Solar System Explorer', description: 'Take a journey through our solar system. Interact with 3D planets, learn about their moons, and discover fascinating facts.',
      subject: 'Science', gradeLevel: 5,
      qrCode: 'geshtar_p4', siteLocation: 'Classroom',
      labels: const [ARLabel(text: 'Jupiter', description: 'Largest planet in solar system'), ARLabel(text: 'Saturn Rings', description: 'Made of ice and rock particles')],
      quizIds: const ['q4'], puzzleIds: const ['pz3'],
      createdAt: DateTime(2025, 2, 1),
    ),
    ARPackage(
      id: 'p5', title: 'Kurdistan Geography', description: 'Discover the diverse landscapes of Kurdistan — from mountains to valleys. Interactive topographic maps and 3D terrain models.',
      subject: 'Geography', gradeLevel: 4,
      qrCode: 'geshtar_p5', siteLocation: 'Various sites, Kurdistan',
      labels: const [ARLabel(text: 'Zagros Mountains', description: 'Mountain range spanning 1500 km'), ARLabel(text: 'Great Zab River', description: 'Major river of Kurdistan')],
      quizIds: const [], puzzleIds: const ['pz4'],
      createdAt: DateTime(2025, 2, 10),
    ),
    ARPackage(
      id: 'p6', title: 'Islamic Architecture', description: 'Explore the beauty and geometry of Islamic architecture. See mosque domes and minarets reconstructed in stunning AR.',
      subject: 'Art', gradeLevel: 9,
      qrCode: 'geshtar_p6', siteLocation: 'Jalil Khayat Mosque, Erbil',
      labels: const [ARLabel(text: 'Minaret', description: 'Tower from which call to prayer is made'), ARLabel(text: 'Muqarnas', description: 'Decorative corbelling system')],
      quizIds: const ['q5'], puzzleIds: const [],
      createdAt: DateTime(2025, 2, 18),
    ),
  ];

  static final List<Quiz> quizzes = [
    const Quiz(
      id: 'q1', packageId: 'p1', title: 'Erbil Citadel Quiz', totalPoints: 30,
      questions: [
        QuizQuestion(question: 'How old is Erbil Citadel approximately?', options: ['2000 years', '4000 years', '6000 years', '1000 years'], correctIndex: 2, points: 10),
        QuizQuestion(question: 'What is Erbil Citadel listed as?', options: ['National Heritage', 'UNESCO World Heritage Site', 'World Wonder', 'Historical Museum'], correctIndex: 1, points: 10),
        QuizQuestion(question: 'What civilization first built the citadel?', options: ['Ottoman', 'Abbasid', 'Sumerian', 'Assyrian'], correctIndex: 3, points: 10),
      ],
    ),
    const Quiz(
      id: 'q3', packageId: 'p3', title: 'Plant Cell Quiz', totalPoints: 20,
      questions: [
        QuizQuestion(question: 'Where does photosynthesis take place?', options: ['Mitochondria', 'Chloroplast', 'Cell Wall', 'Nucleus'], correctIndex: 1, points: 10),
        QuizQuestion(question: 'What gives the plant cell its rigid shape?', options: ['Cell membrane', 'Vacuole', 'Cell wall', 'Cytoplasm'], correctIndex: 2, points: 10),
      ],
    ),
  ];

  static final List<Puzzle> puzzles = [
    Puzzle(
      id: 'pz1', packageId: 'p1', title: 'Ancient Erbil Mystery Hunt',
      description: 'Find hidden AR objects scattered around the Citadel',
      instruction: 'Scan QR markers around the Citadel to find all hidden objects. Each object reveals a clue about ancient life in Erbil.',
      type: PuzzleType.findItem,
      pointsReward: 50,
      hintText: 'Look near the ancient walls and gateways',
      items: [
        PuzzleItem(id: 'i1', name: 'Ancient Pot', imageUrl: '', clue: 'Found near the eastern gate'),
        PuzzleItem(id: 'i2', name: 'Bronze Coin', imageUrl: '', clue: 'Hidden by the old well'),
        PuzzleItem(id: 'i3', name: 'Clay Tablet', imageUrl: '', clue: 'Beside the main tower'),
      ],
    ),
    Puzzle(
      id: 'pz3', packageId: 'p4', title: 'Mystery Planet',
      description: 'Identify the mystery planet from its clues',
      instruction: 'Use the clues to identify which planet is hidden in AR. Scan each marker to collect hints.',
      type: PuzzleType.mysteryObject,
      pointsReward: 30,
      hintText: 'This planet has beautiful rings',
      items: [PuzzleItem(id: 'i4', name: 'Saturn', imageUrl: '', clue: 'I have rings made of ice and rock')],
    ),
  ];

  static const List<BadgeModel> badges = [
    BadgeModel(id: 'b1', name: 'First Step', description: 'Complete your first activity', icon: '🌱', tier: BadgeTier.bronze, pointsRequired: 10),
    BadgeModel(id: 'b2', name: 'Explorer', description: 'Earn 50 points', icon: '🧭', tier: BadgeTier.bronze, pointsRequired: 50),
    BadgeModel(id: 'b3', name: 'Learner', description: 'Earn 100 points', icon: '📚', tier: BadgeTier.silver, pointsRequired: 100),
    BadgeModel(id: 'b4', name: 'Scholar', description: 'Earn 200 points', icon: '🎓', tier: BadgeTier.silver, pointsRequired: 200),
    BadgeModel(id: 'b5', name: 'Champion', description: 'Earn 350 points', icon: '🏆', tier: BadgeTier.gold, pointsRequired: 350),
    BadgeModel(id: 'b6', name: 'AR Master', description: 'Earn 500 points', icon: '⭐', tier: BadgeTier.gold, pointsRequired: 500),
  ];

  static const List<UserModel> allUsers = [
    UserModel(uid: 'u2', email: 'student1@school.com', displayName: 'Ahmad Karimi', username: 'ahmad_k', points: 120, level: 2, badgeIds: ['b1', 'b2']),
    UserModel(uid: 'u3', email: 'teacher1@school.com', displayName: 'Sara Hassan', username: 'sara_h', points: 340, level: 4, badgeIds: ['b1', 'b2', 'b3']),
    UserModel(uid: 'u4', email: 'student2@school.com', displayName: 'Layla Ahmed', username: 'layla_a', points: 80, level: 1, badgeIds: ['b1']),
    UserModel(uid: 'u5', email: 'teacher2@school.com', displayName: 'Omar Mustafa', username: 'omar_m', points: 210, level: 3, badgeIds: ['b1', 'b2', 'b3']),
    UserModel(uid: 'u6', email: 'student3@school.com', displayName: 'Nadia Saleh', username: 'nadia_s', points: 45, level: 1, badgeIds: []),
  ];
}

// ══════════════════════════════════════════════════════════════════════════════
// APP PROVIDER — state management (pure Flutter, no Firebase)
// ══════════════════════════════════════════════════════════════════════════════

class AppProvider extends ChangeNotifier {
  UserModel? _currentUser;
  int _currentNavIndex = 0;

  // Demo accounts
  static const _demoUser = UserModel(
    uid: 'u1', email: 'student@geshtar.com', displayName: 'Sidra Ayoob',
    username: 'sidra_a', role: UserRole.user, points: 145, level: 2,
    badgeIds: ['b1', 'b2'], completedQuizIds: ['q3'], completedPuzzleIds: [],
  );
  static const _demoAdmin = UserModel(
    uid: 'admin1', email: 'admin@geshtar.com', displayName: 'Admin User',
    username: 'admin', role: UserRole.admin, points: 500, level: 5,
    badgeIds: ['b1', 'b2', 'b3', 'b4', 'b5'],
  );

  UserModel? get currentUser     => _currentUser;
  bool       get isLoggedIn      => _currentUser != null;
  bool       get isAdmin         => _currentUser?.isAdmin ?? false;
  int        get currentNavIndex => _currentNavIndex;

  void setNavIndex(int i) { _currentNavIndex = i; notifyListeners(); }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800)); // simulate network
    if (email == 'admin@geshtar.com' && password == 'admin123') {
      _currentUser = _demoAdmin; notifyListeners(); return true;
    }
    if (password.length >= 6) {
      _currentUser = _demoUser; notifyListeners(); return true;
    }
    return false;
  }

  Future<bool> register(String email, String password, String name, String username) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _currentUser = UserModel(
      uid: 'new_${DateTime.now().millisecondsSinceEpoch}',
      email: email, displayName: name, username: username,
      role: UserRole.user,
    );
    notifyListeners();
    return true;
  }

  void logout() { _currentUser = null; _currentNavIndex = 0; notifyListeners(); }

  void addPoints(int pts) {
    if (_currentUser == null) return;
    final newPts = _currentUser!.points + pts;
    final newLevel = (newPts / 100).floor() + 1;
    const allBadges = MockData.badges;
    final earnedIds = allBadges.where((b) => newPts >= b.pointsRequired).map((b) => b.id).toList();
    _currentUser = _currentUser!.copyWith(points: newPts, level: newLevel, badgeIds: earnedIds);
    notifyListeners();
  }

  void completeQuiz(String quizId, int pts) {
    if (_currentUser == null) return;
    final ids = List<String>.from(_currentUser!.completedQuizIds)..add(quizId);
    _currentUser = _currentUser!.copyWith(completedQuizIds: ids);
    addPoints(pts);
  }

  void completePuzzle(String puzzleId, int pts) {
    if (_currentUser == null) return;
    final ids = List<String>.from(_currentUser!.completedPuzzleIds)..add(puzzleId);
    _currentUser = _currentUser!.copyWith(completedPuzzleIds: ids);
    addPoints(pts);
  }

  List<BadgeModel> get earnedBadges =>
      MockData.badges.where((b) => _currentUser?.badgeIds.contains(b.id) ?? false).toList();

  List<BadgeModel> get allBadges => MockData.badges;
}
