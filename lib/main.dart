```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:math';

// ===== main.dart =====
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
  runApp(
    ChangeNotifierProvider.value(
      value: state,
      child: const FindVoraApp(),
    ),
  );
}

class FindVoraApp extends StatelessWidget {
  const FindVoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'FindVora',
      debugShowCheckedModeBanner: false,
      themeMode: state.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const HomeShell(),
    );
  }
}

// ===== models/app_config.dart =====
class SavedScanItem {
  final String id;
  final String title;
  final String content;
  final String type; // 'qr', 'link', 'document', 'writing', 'dots'
  final String colorTheme;
  final DateTime createdAt;

  SavedScanItem({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
    required this.colorTheme,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'type': type,
        'colorTheme': colorTheme,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedScanItem.fromJson(Map<String, dynamic> json) => SavedScanItem(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        type: json['type'] as String,
        colorTheme: (json['colorTheme'] as String?) ?? 'Sunset',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        isUser: json['isUser'] as bool,
        text: json['text'] as String,
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );
}

class AdminConfig {
  final String adminPassword;
  final String ownerName;
  final String ownerLocation;
  final String ownerBio;
  final int dailyScanLimit;
  final int dailyWritingLimit;
  final int dailyDotsLimit;
  final int maxChatMessages;
  final int proPriceInr;
  final bool proUnlocked;
  final bool noticeEnabled;
  final String noticeText;
  final bool maintenanceMode;
  final String maintenanceMessage;
  final bool miniGamesEnabled;
  final String geminiApiKey;

  const AdminConfig({
    this.adminPassword = 'admin1234',
    this.ownerName = 'Divyanshu Gautam',
    this.ownerLocation = 'Nadwakhas, Mau, Uttar Pradesh',
    this.ownerBio =
        'Founder & Creator of FindVora — Universal Search, Smart Scanner & AI Companion.',
    this.dailyScanLimit = 20,
    this.dailyWritingLimit = 3,
    this.dailyDotsLimit = 2,
    this.maxChatMessages = 40,
    this.proPriceInr = 99,
    this.proUnlocked = false,
    this.noticeEnabled = false,
    this.noticeText = 'Welcome to FindVora! Smart Search + Scanner in one app.',
    this.maintenanceMode = false,
    this.maintenanceMessage =
        'FindVora is currently under quick maintenance. Please check back soon!',
    this.miniGamesEnabled = true,
    this.geminiApiKey = '',
  });

  AdminConfig copyWith({
    String? adminPassword,
    String? ownerName,
    String? ownerLocation,
    String? ownerBio,
    int? dailyScanLimit,
    int? dailyWritingLimit,
    int? dailyDotsLimit,
    int? maxChatMessages,
    int? proPriceInr,
    bool? proUnlocked,
    bool? noticeEnabled,
    String? noticeText,
    bool? maintenanceMode,
    String? maintenanceMessage,
    bool? miniGamesEnabled,
    String? geminiApiKey,
  }) {
    return AdminConfig(
      adminPassword: adminPassword ?? this.adminPassword,
      ownerName: ownerName ?? this.ownerName,
      ownerLocation: ownerLocation ?? this.ownerLocation,
      ownerBio: ownerBio ?? this.ownerBio,
      dailyScanLimit: dailyScanLimit ?? this.dailyScanLimit,
      dailyWritingLimit: dailyWritingLimit ?? this.dailyWritingLimit,
      dailyDotsLimit: dailyDotsLimit ?? this.dailyDotsLimit,
      maxChatMessages: maxChatMessages ?? this.maxChatMessages,
      proPriceInr: proPriceInr ?? this.proPriceInr,
      proUnlocked: proUnlocked ?? this.proUnlocked,
      noticeEnabled: noticeEnabled ?? this.noticeEnabled,
      noticeText: noticeText ?? this.noticeText,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      maintenanceMessage: maintenanceMessage ?? this.maintenanceMessage,
      miniGamesEnabled: miniGamesEnabled ?? this.miniGamesEnabled,
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'adminPassword': adminPassword,
        'ownerName': ownerName,
        'ownerLocation': ownerLocation,
        'ownerBio': ownerBio,
        'dailyScanLimit': dailyScanLimit,
        'dailyWritingLimit': dailyWritingLimit,
        'dailyDotsLimit': dailyDotsLimit,
        'maxChatMessages': maxChatMessages,
        'proPriceInr': proPriceInr,
        'proUnlocked': proUnlocked,
        'noticeEnabled': noticeEnabled,
        'noticeText': noticeText,
        'maintenanceMode': maintenanceMode,
        'maintenanceMessage': maintenanceMessage,
        'miniGamesEnabled': miniGamesEnabled,
        'geminiApiKey': geminiApiKey,
      };

  factory AdminConfig.fromJson(Map<String, dynamic> json) => AdminConfig(
        adminPassword: (json['adminPassword'] as String?) ?? 'admin1234',
        ownerName: (json['ownerName'] as String?) ?? 'Divyanshu Gautam',
        ownerLocation: (json['ownerLocation'] as String?) ??
            'Nadwakhas, Mau, Uttar Pradesh',
        ownerBio: (json['ownerBio'] as String?) ??
            'Founder & Creator of FindVora — Universal Search, Smart Scanner & AI Companion.',
        dailyScanLimit: (json['dailyScanLimit'] as int?) ?? 20,
        dailyWritingLimit: (json['dailyWritingLimit'] as int?) ?? 3,
        dailyDotsLimit: (json['dailyDotsLimit'] as int?) ?? 2,
        maxChatMessages: (json['maxChatMessages'] as int?) ?? 40,
        proPriceInr: (json['proPriceInr'] as int?) ?? 99,
        proUnlocked: (json['proUnlocked'] as bool?) ?? false,
        noticeEnabled: (json['noticeEnabled'] as bool?) ?? false,
        noticeText: (json['noticeText'] as String?) ??
            'Welcome to FindVora! Smart Search + Scanner in one app.',
        maintenanceMode: (json['maintenanceMode'] as bool?) ?? false,
        maintenanceMessage: (json['maintenanceMessage'] as String?) ??
            'FindVora is currently under quick maintenance. Please check back soon!',
        miniGamesEnabled: (json['miniGamesEnabled'] as bool?) ?? true,
        geminiApiKey: (json['geminiApiKey'] as String?) ?? '',
      );

  static String encode(AdminConfig config) => jsonEncode(config.toJson());
  static AdminConfig decode(String raw) =>
      AdminConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

// ===== theme/app_theme.dart =====
class AppTheme {
  static const Color brandPrimary = Color(0xFF5B5CE6);
  static const Color brandSecondary = Color(0xFF00B4D8);
  static const Color brandAccent = Color(0xFFFF6B6B);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: brandPrimary,
      brightness: Brightness.light,
      secondary: brandSecondary,
    ),
    scaffoldBackgroundColor: const Color(0xFFF6F7FB),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: Color(0xFFF6F7FB),
      foregroundColor: Color(0xFF171923),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: brandPrimary, width: 1.6),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: brandPrimary,
      brightness: Brightness.dark,
      secondary: brandSecondary,
    ),
    scaffoldBackgroundColor: const Color(0xFF0F1117),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF181B24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: Color(0xFF0F1117),
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF181B24),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF2B3040)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF2B3040)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: brandSecondary, width: 1.6),
      ),
    ),
  );
}

class WritingPalette {
  final String name;
  final List<Color> gradient;
  final Color textColor;

  const WritingPalette({
    required this.name,
    required this.gradient,
    required this.textColor,
  });

  static const List<WritingPalette> presets = [
    WritingPalette(
      name: 'Sunset',
      gradient: [Color(0xFFFFF3E0), Color(0xFFFFE0B2), Color(0xFFFFCCBC)],
      textColor: Color(0xFF4A1D1F),
    ),
    WritingPalette(
      name: 'Ocean',
      gradient: [Color(0xFFE0F7FA), Color(0xFFB2EBF2), Color(0xFFE1F5FE)],
      textColor: Color(0xFF0B3C49),
    ),
    WritingPalette(
      name: 'Royal',
      gradient: [Color(0xFFF3E5F5), Color(0xFFE1BEE7), Color(0xFFEDE7F6)],
      textColor: Color(0xFF311B92),
    ),
    WritingPalette(
      name: 'Forest',
      gradient: [Color(0xFFE8F5E9), Color(0xFFC8E6C9), Color(0xFFF1F8E9)],
      textColor: Color(0xFF1B4332),
    ),
    WritingPalette(
      name: 'Midnight',
      gradient: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF0F172A)],
      textColor: Color(0xFFFDE68A),
    ),
  ];

  static WritingPalette byName(String name) {
    return presets.firstWhere(
      (p) => p.name == name,
      orElse: () => presets.first,
    );
  }
}

// ===== services/app_state.dart =====
class AppState extends ChangeNotifier {
  static const _kAdminConfig = 'fv_admin_config';
  static const _kThemeMode = 'fv_theme_mode';
  static const _kAiStyle = 'fv_ai_style';
  static const _kScanPreview = 'fv_scan_preview_enabled';
  static const _kDefaultPalette = 'fv_default_palette';
  static const _kSavedScans = 'fv_saved_scans';
  static const _kUsageDate = 'fv_usage_date';
  static const _kScansToday = 'fv_scans_today';
  static const _kWritingToday = 'fv_writing_today';
  static const _kDotsToday = 'fv_dots_today';
  static const _kGamesPlayed = 'fv_games_played';
  static const _kTotalChats = 'fv_total_chats';

  late SharedPreferences _prefs;
  bool _initialized = false;

  AdminConfig adminConfig = const AdminConfig();
  ThemeMode themeMode = ThemeMode.system;
  String aiStyle = 'Hinglish Friendly'; // Hinglish Friendly | English Pro | Concise Hindi
  bool scanLinkPreviewEnabled = true;
  String defaultPalette = 'Sunset';

  List<SavedScanItem> savedScans = [];
  int scansToday = 0;
  int writingToday = 0;
  int dotsToday = 0;
  int gamesPlayed = 0;
  int totalAiMessages = 0;

  bool get initialized => _initialized;

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    final rawConfig = _prefs.getString(_kAdminConfig);
    if (rawConfig != null && rawConfig.isNotEmpty) {
      try {
        adminConfig = AdminConfig.decode(rawConfig);
      } catch (_) {
        adminConfig = const AdminConfig();
      }
    }

    final savedTheme = _prefs.getString(_kThemeMode) ?? 'system';
    themeMode = _parseThemeMode(savedTheme);
    aiStyle = _prefs.getString(_kAiStyle) ?? 'Hinglish Friendly';
    scanLinkPreviewEnabled = _prefs.getBool(_kScanPreview) ?? true;
    defaultPalette = _prefs.getString(_kDefaultPalette) ?? 'Sunset';
    gamesPlayed = _prefs.getInt(_kGamesPlayed) ?? 0;
    totalAiMessages = _prefs.getInt(_kTotalChats) ?? 0;

    final rawScans = _prefs.getString(_kSavedScans);
    if (rawScans != null && rawScans.isNotEmpty) {
      try {
        final list = jsonDecode(rawScans) as List<dynamic>;
        savedScans = list
            .map((e) => SavedScanItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        savedScans = [];
      }
    }

    final lastDate = _prefs.getString(_kUsageDate) ?? '';
    final today = _todayKey();
    if (lastDate != today) {
      scansToday = 0;
      writingToday = 0;
      dotsToday = 0;
      await _prefs.setString(_kUsageDate, today);
      await _prefs.setInt(_kScansToday, 0);
      await _prefs.setInt(_kWritingToday, 0);
      await _prefs.setInt(_kDotsToday, 0);
    } else {
      scansToday = _prefs.getInt(_kScansToday) ?? 0;
      writingToday = _prefs.getInt(_kWritingToday) ?? 0;
      dotsToday = _prefs.getInt(_kDotsToday) ?? 0;
    }

    _initialized = true;
    notifyListeners();
  }

  ThemeMode _parseThemeMode(String raw) {
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.light:
        return 'light';
      default:
        return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _prefs.setString(_kThemeMode, _themeModeToString(mode));
    notifyListeners();
  }

  Future<void> setAiStyle(String style) async {
    aiStyle = style;
    await _prefs.setString(_kAiStyle, style);
    notifyListeners();
  }

  Future<void> setScanLinkPreview(bool enabled) async {
    scanLinkPreviewEnabled = enabled;
    await _prefs.setBool(_kScanPreview, enabled);
    notifyListeners();
  }

  Future<void> setDefaultPalette(String palette) async {
    defaultPalette = palette;
    await _prefs.setString(_kDefaultPalette, palette);
    notifyListeners();
  }

  Future<void> updateAdminConfig(AdminConfig updated) async {
    adminConfig = updated;
    await _prefs.setString(_kAdminConfig, AdminConfig.encode(updated));
    notifyListeners();
  }

  Future<void> resetUserDefaults() async {
    await setThemeMode(ThemeMode.system);
    await setAiStyle('Hinglish Friendly');
    await setScanLinkPreview(true);
    await setDefaultPalette('Sunset');
  }

  bool canUseScan() =>
      adminConfig.proUnlocked || scansToday < adminConfig.dailyScanLimit;

  bool canUseWriting() =>
      adminConfig.proUnlocked || writingToday < adminConfig.dailyWritingLimit;

  bool canUseDots() =>
      adminConfig.proUnlocked || dotsToday < adminConfig.dailyDotsLimit;

  Future<void> recordScan() async {
    scansToday += 1;
    await _prefs.setInt(_kScansToday, scansToday);
    notifyListeners();
  }

  Future<void> recordWriting() async {
    writingToday += 1;
    await _prefs.setInt(_kWritingToday, writingToday);
    notifyListeners();
  }

  Future<void> recordDots() async {
    dotsToday += 1;
    await _prefs.setInt(_kDotsToday, dotsToday);
    notifyListeners();
  }

  Future<void> recordGamePlay() async {
    gamesPlayed += 1;
    await _prefs.setInt(_kGamesPlayed, gamesPlayed);
    notifyListeners();
  }

  Future<void> recordAiMessage() async {
    totalAiMessages += 1;
    await _prefs.setInt(_kTotalChats, totalAiMessages);
    notifyListeners();
  }

  Future<void> addSavedScan(SavedScanItem item) async {
    savedScans.insert(0, item);
    if (savedScans.length > 100) {
      savedScans = savedScans.sublist(0, 100);
    }
    await _prefs.setString(
      _kSavedScans,
      jsonEncode(savedScans.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> deleteSavedScan(String id) async {
    savedScans.removeWhere((e) => e.id == id);
    await _prefs.setString(
      _kSavedScans,
      jsonEncode(savedScans.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> resetDailyUsage() async {
    scansToday = 0;
    writingToday = 0;
    dotsToday = 0;
    await _prefs.setInt(_kScansToday, 0);
    await _prefs.setInt(_kWritingToday, 0);
    await _prefs.setInt(_kDotsToday, 0);
    notifyListeners();
  }
}

// ===== services/ai_service.dart =====
class AiService {
  /// Returns live Gemini response if [apiKey] is provided in Admin Panel,
  /// otherwise falls back to a smart intent-aware offline assistant so the
  /// app works 100% free with zero setup.
  static Future<String> reply({
    required String prompt,
    required String style,
    required String apiKey,
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isNotEmpty) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$trimmedKey',
        );
        final systemHint =
            'You are FindVora AI inside the FindVora mobile app (Universal Search, Smart Scanner, Colorful Writing, Mini Games). Respond in style: $style. Be clear, accurate, concise, and helpful. Never generate images.';
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': '$systemHint\n\nUser: $prompt'}
                    ]
                  }
                ]
              }),
            )
            .timeout(const Duration(seconds: 20));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>?;
          if (candidates != null && candidates.isNotEmpty) {
            final content = candidates.first['content'] as Map<String, dynamic>?;
            final parts = content?['parts'] as List<dynamic>?;
            final text = parts?.first['text'] as String?;
            if (text != null && text.trim().isNotEmpty) {
              return text.trim();
            }
          }
        }
      } catch (_) {
        // Gracefully fall back to offline smart assistant below.
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));
    return _offlineSmartReply(prompt, style);
  }

  static String _offlineSmartReply(String input, String style) {
    final q = input.toLowerCase().trim();
    final isEnglish = style == 'English Pro';
    final isHindi = style == 'Concise Hindi';

    if (q.contains('scan') || q.contains('qr') || q.contains('link') || q.contains('ocr')) {
      if (isEnglish) {
        return 'Open the Scanner tab to scan QR codes/links with a full domain preview before opening, or capture any document to extract text and convert it into Colorful Beautiful Writing or Dots Code.';
      }
      if (isHindi) {
        return 'स्कैनर टैब से QR/लिंक स्कैन करें (खोलने से पहले पूरा लिंक दिखेगा) या डॉक्यूमेंट स्कैन करके सुंदर रंगीन लिखावट और डॉट्स कोड बनाएं।';
      }
      return 'Scanner tab me jaake aap QR/link scan kar sakte ho — kholne se pehle poora domain aur safety preview dikhega! Document scan karke aap usko Colorful Writing ya Dots Code me badal ke edit aur copy bhi kar sakte ho.';
    }

    if (q.contains('search') || q.contains('khoj') || q.contains('video') || q.contains('youtube')) {
      if (isEnglish) {
        return 'Use the Search tab to query across Web (Google, DuckDuckGo, Wikipedia), YouTube, News/Reddit, and your Saved Notes from one bar.';
      }
      if (isHindi) {
        return 'खोज (Search) टैब से एक ही बार में वेब, यूट्यूब, रेडिट और अपने सेव किए गए नोट्स में सर्च करें।';
      }
      return 'Universal Search tab me ek hi bar se Google, DuckDuckGo, Wikipedia, YouTube, Reddit aur apne Saved Scans ek saath search kar sakte ho. Bas topic likho aur source chip choose karo!';
    }

    if (q.contains('writing') || q.contains('dots') || q.contains('font') || q.contains('handwriting')) {
      if (isEnglish) {
        return 'In Scanner -> Writing Studio, choose a colorful gradient theme (Sunset, Ocean, Royal, Forest, Midnight), edit any OCR mistakes, copy the result, or convert text into Writing Dots Code.';
      }
      if (isHindi) {
        return 'Writing Studio में अपना टेक्स्ट पेस्ट या स्कैन करें, रंगीन थीम चुनें, गलती सुधारें और कॉपी या डॉट्स कोड में बदलें।';
      }
      return 'Scanner tab ke Writing Studio me text scan ya type karo, apni pasand ka color theme (Sunset, Ocean, Royal, Forest, Midnight) chuno, koi galti ho to seedha edit karke fix karo, aur copy ya Dots Code me badlo!';
    }

    if (q.contains('pro') || q.contains('plan') || q.contains('limit') || q.contains('price')) {
      if (isEnglish) {
        return 'Free users get daily limits on Beautiful Writing and Dots Code plus up to 40 AI messages per chat. Pro Plan removes limits and adds extra themes & priority AI.';
      }
      if (isHindi) {
        return 'फ्री प्लान में दैनिक लिमिट और 40 मैसेज प्रति चैट मिलते हैं। प्रो प्लान में अनलिमिटेड राइटिंग और एक्स्ट्रा फीचर्स अनलॉक होते हैं।';
      }
      return 'Free users ko Beautiful Writing aur Dots Code par daily limit milti hai aur har AI chat me default 40 messages. Pro Plan me unlimited writing, extra styles, aur ad-free experience milta hai (Admin Panel se limits & price customize ho sakti hain).';
    }

    if (q.contains('game') || q.contains('bore') || q.contains('play')) {
      if (isEnglish) {
        return 'Check out the Games tab! You have 3 offline games: Tic-Tac-Toe vs AI, Memory Card Match, and Quick Math Challenge.';
      }
      if (isHindi) {
        return 'गेम्स टैब खोलें! वहां 3 ऑफ़लाइन गेम हैं: टिक-टैक-टो, मेमोरी मैच और क्विक मैथ चैलेंज।';
      }
      return 'Bore ho rahe ho? Games tab me jaake 3 mast offline games khel sakte ho — Tic-Tac-Toe (AI ke saath), Memory Match, aur Quick Math Challenge!';
    }

    if (q.contains('hi') || q.contains('hello') || q.contains('hey') || q.contains('namaste')) {
      if (isEnglish) {
        return 'Hello! I am FindVora AI. Ask me how to scan documents, search across platforms, convert text to Dots Code, or explore any topic.';
      }
      if (isHindi) {
        return 'नमस्ते! मैं FindVora AI हूँ। स्कैनिंग, यूनिवर्सल सर्च, डॉट्स कोड या किसी भी विषय पर पूछिए।';
      }
      return 'Namaste! Main FindVora AI hoon. Aap mujhse document scanning, colorful writing, universal search, ya kisi bhi topic ke baare me pooch sakte ho — main samajhkar seedha aur clear jawab dunga.';
    }

    if (isEnglish) {
      return 'I understood your query about "$input". Right now FindVora AI is running in free offline mode. For live web-scale answers, the app owner can add a free Gemini API key inside Settings (hidden Admin Panel). Meanwhile, try tapping the Search tab to explore "$input" across Web, YouTube & Reddit!';
    }
    if (isHindi) {
      return 'मैंने आपका सवाल "$input" समझा। अभी FindVora AI फ्री ऑफ़लाइन मोड में चल रहा है। तुरंत लाइव जवाब के लिए Search टैब में "$input" खोजें, या Admin Panel में फ्री Gemini API key जोड़ें।';
    }
    return 'Maine aapka sawaal "$input" achhe se samjha! Abhi FindVora AI free offline smart mode me chal raha hai. Live AI answers ke liye owner Admin Panel me free Gemini API key paste kar sakte hain — aur abhi turant "$input" ke best videos aur web links dekhne ke liye Search tab use karein!';
  }
}

// ===== services/dots_converter.dart =====
class DotsConverter {
  static const Map<String, String> _brailleMap = {
    'a': '⠁', 'b': '⠃', 'c': '⠉', 'd': '⠙', 'e': '⠑',
    'f': '⠋', 'g': '⠛', 'h': '⠓', 'i': '⠊', 'j': '⠚',
    'k': '⠅', 'l': '⠇', 'm': '⠍', 'n': '⠝', 'o': '⠕',
    'p': '⠏', 'q': '⠟', 'r': '⠗', 's': '⠎', 't': '⠞',
    'u': '⠥', 'v': '⠧', 'w': '⠺', 'x': '⠭', 'y': '⠽',
    'z': '⠵',
    '1': '⠼⠁', '2': '⠼⠃', '3': '⠼⠉', '4': '⠼⠙', '5': '⠼⠑',
    '6': '⠼⠋', '7': '⠼⠛', '8': '⠼⠓', '9': '⠼⠊', '0': '⠼⠚',
    ' ': '   ',
    '.': '⠲', ',': '⠂', '!': '⠖', '?': '⠦', '-': '⠤',
  };

  /// Converts regular text into stylish dot-pattern / Braille-inspired Dots Code.
  static String toDotsCode(String input) {
    final buffer = StringBuffer();
    for (final rune in input.toLowerCase().runes) {
      final ch = String.fromCharCode(rune);
      if (ch == '\n') {
        buffer.writeln();
      } else {
        buffer.write(_brailleMap[ch] ?? ch);
      }
    }
    return buffer.toString();
  }

  /// Wraps text with clean bullet/dot calligraphy spacing.
  static String toSpacedDots(String input) {
    final words = input.trim().split(RegExp(r'\s+'));
    return words.map((w) => w.split('').join('•')).join('   ');
  }

  /// Extracts domain safely from a scanned URL or returns plain text label.
  static String extractDomain(String raw) {
    final trimmed = raw.trim();
    final withScheme =
        (trimmed.startsWith('http://') || trimmed.startsWith('https://'))
            ? trimmed
            : 'https://$trimmed';
    final uri = Uri.tryParse(withScheme);
    if (uri == null || uri.host.isEmpty || !uri.host.contains('.')) {
      return 'Plain Text / Non-URL';
    }
    return uri.host;
  }

  static bool looksLikeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return true;
    }
    return RegExp(r'^[a-zA-Z0-9-]+\.[a-zA-Z]{2,}(/.*)?$').hasMatch(trimmed);
  }
}

// ===== services/qa_pdf_service.dart =====
class QaPdfService {
  /// Builds a clean Question & Answer sheet using live Gemini (if key is added in
  /// Admin Panel) or a structured offline Q&A formatter when running 100% free.
  static Future<String> buildQaText({
    required String scannedText,
    required String style,
    required String apiKey,
  }) async {
    final cleaned = scannedText.trim();
    if (cleaned.isEmpty) return '';

    if (apiKey.trim().isNotEmpty) {
      final prompt =
          'Read the following scanned exam paper/questions and write clear, numbered Question & Answer pairs in $style language. Format strictly as "Q1: ..." followed by "Ans: ...".\n\n$cleaned';
      return AiService.reply(prompt: prompt, style: style, apiKey: apiKey);
    }

    // Free offline structured Q&A formatter (like a clean OKen Scanner sheet)
    final lines = cleaned
        .split(RegExp(r'\r?\n+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final buf = StringBuffer();
    int qNum = 1;
    for (final line in lines) {
      final isQuestion = line.endsWith('?') ||
          RegExp(r'^(q\.?\s*\d+|\d+[\.\)])', caseSensitive: false)
              .hasMatch(line);
      if (isQuestion) {
        final stripped = line
            .replaceFirst(RegExp(r'^(q\.?\s*\d+[\.\):]?\s*|\d+[\.\)]\s*)', caseSensitive: false), '')
            .trim();
        buf.writeln('Q$qNum: ${stripped.isEmpty ? line : stripped}');
        buf.writeln('Ans: [Add answer here or add free Gemini API key in Admin Panel for auto-answers]');
        buf.writeln();
        qNum += 1;
      } else {
        buf.writeln(line);
      }
    }
    return buf.toString().trim();
  }

  /// Generates an OKen Scanner-style clean PDF with title, date, and formatted Q&A text.
  static Future<Uint8List> generatePdfBytes({
    required String title,
    required String bodyText,
    required String ownerName,
  }) async {
    final doc = pw.Document();
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.indigo900,
                  ),
                ),
                pw.Text(
                  'FindVora • $dateStr',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 6),
            pw.Divider(color: PdfColors.indigo300, thickness: 1),
            pw.SizedBox(height: 10),
          ],
        ),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Generated by FindVora ($ownerName) • Page ${ctx.pageNumber}/${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (ctx) {
          final blocks = bodyText.split('\n');
          return blocks.map((line) {
            final trimmed = line.trim();
            final isQ = RegExp(r'^Q\d+:', caseSensitive: false).hasMatch(trimmed);
            final isA = trimmed.toLowerCase().startsWith('ans:');
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 5),
              child: pw.Text(
                trimmed.isEmpty ? ' ' : trimmed,
                style: pw.TextStyle(
                  fontSize: isQ ? 12.5 : 11.5,
                  fontWeight:
                      (isQ || isA) ? pw.FontWeight.bold : pw.FontWeight.normal,
                  color: isQ
                      ? PdfColors.indigo900
                      : (isA ? PdfColors.teal900 : PdfColors.black),
                  lineSpacing: 3,
                ),
              ),
            );
          }).toList();
        },
      ),
    );

    return doc.save();
  }

  /// Opens the Android share/save PDF dialog directly on the phone.
  static Future<void> sharePdf({
    required String fileName,
    required String title,
    required String bodyText,
    required String ownerName,
  }) async {
    final bytes = await generatePdfBytes(
      title: title,
      bodyText: bodyText,
      ownerName: ownerName,
    );
    await Printing.sharePdf(bytes: bytes, filename: '$fileName.pdf');
  }
}

// ===== screens/home_shell.dart =====
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final config = state.adminConfig;

    if (config.maintenanceMode) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.build_circle_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'FindVora Maintenance',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    config.maintenanceMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings_outlined),
                    label: const Text('Settings'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final screens = <Widget>[
      const SearchScreen(),
      const ScannerScreen(),
      const AiChatScreen(),
      if (config.miniGamesEnabled) const GamesScreen(),
      const SettingsScreen(),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.travel_explore_outlined),
        selectedIcon: Icon(Icons.travel_explore),
        label: 'Search',
      ),
      const NavigationDestination(
        icon: Icon(Icons.qr_code_scanner_outlined),
        selectedIcon: Icon(Icons.qr_code_scanner),
        label: 'Scan',
      ),
      const NavigationDestination(
        icon: Icon(Icons.auto_awesome_outlined),
        selectedIcon: Icon(Icons.auto_awesome),
        label: 'AI Chat',
      ),
      if (config.miniGamesEnabled)
        const NavigationDestination(
          icon: Icon(Icons.sports_esports_outlined),
          selectedIcon: Icon(Icons.sports_esports),
          label: 'Games',
        ),
      const NavigationDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings),
        label: 'Settings',
      ),
    ];

    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      body: Column(
        children: [
          if (config.noticeEnabled && config.noticeText.trim().isNotEmpty)
            MaterialBanner(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              backgroundColor:
                  Theme.of(context).colorScheme.primaryContainer.withOpacity(0.9),
              leading: Icon(
                Icons.campaign_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              content: Text(
                config.noticeText,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
              actions: const [SizedBox.shrink()],
            ),
          Expanded(child: IndexedStack(index: _selectedIndex, children: screens)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: destinations,
      ),
    );
  }
}

// ===== screens/search_screen.dart =====
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _selectedEngine = 'All Sources';

  static const _engines = [
    'All Sources',
    'Web',
    'YouTube',
    'Reddit',
    'Wikipedia',
    'Saved Notes',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link on this device.')),
      );
    }
  }

  List<_SearchTarget> _buildTargets(String query) {
    final q = Uri.encodeComponent(query.trim());
    final all = <_SearchTarget>[
      _SearchTarget(
        category: 'Web',
        title: 'DuckDuckGo Deep Search',
        subtitle: 'Private results & pages beyond standard feeds',
        icon: Icons.public,
        color: const Color(0xFFDE5833),
        url: 'https://duckduckgo.com/?q=$q',
      ),
      _SearchTarget(
        category: 'Web',
        title: 'Google Web Search',
        subtitle: 'Fast global web & answer results',
        icon: Icons.search,
        color: const Color(0xFF4285F4),
        url: 'https://www.google.com/search?q=$q',
      ),
      _SearchTarget(
        category: 'YouTube',
        title: 'YouTube Videos & Shorts',
        subtitle: 'Tutorials, explanations & audience favorites',
        icon: Icons.play_circle_fill,
        color: const Color(0xFFE53935),
        url: 'https://www.youtube.com/results?search_query=$q',
      ),
      _SearchTarget(
        category: 'Reddit',
        title: 'Reddit Community Discussions',
        subtitle: 'Real user reviews, hidden tips & solutions',
        icon: Icons.forum_rounded,
        color: const Color(0xFFFF4500),
        url: 'https://www.reddit.com/search/?q=$q',
      ),
      _SearchTarget(
        category: 'Wikipedia',
        title: 'Wikipedia Encyclopedia',
        subtitle: 'Verified overview, history & facts',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF334155),
        url: 'https://en.wikipedia.org/wiki/Special:Search?search=$q',
      ),
      _SearchTarget(
        category: 'Web',
        title: 'Brave Privacy Search',
        subtitle: 'Independent index — shows alternate web sources',
        icon: Icons.shield_outlined,
        color: const Color(0xFFFB542B),
        url: 'https://search.brave.com/search?q=$q',
      ),
    ];

    if (_selectedEngine == 'All Sources') return all;
    if (_selectedEngine == 'Saved Notes') return [];
    return all.where((e) => e.category == _selectedEngine).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _controller.text.trim();
    final targets = query.isEmpty ? <_SearchTarget>[] : _buildTargets(query);
    final savedMatches = state.savedScans.where((item) {
      if (query.isEmpty) return _selectedEngine == 'Saved Notes';
      final lower = query.toLowerCase();
      return item.title.toLowerCase().contains(lower) ||
          item.content.toLowerCase().contains(lower);
    }).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5B5CE6), Color(0xFF00B4D8)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.travel_explore,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FindVora',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Universal Search & Smart Tools',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (state.adminConfig.proUnlocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'PRO',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search web, videos, Reddit, saved notes...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _engines.map((engine) {
                        final selected = _selectedEngine == engine;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(engine),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _selectedEngine = engine),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (query.isEmpty && _selectedEngine != 'Saved Notes')
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Universal Picks',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'Flutter tips',
                        'Best study tricks',
                        'AI tools free',
                        'Tech news India',
                        'Coding roadmap',
                      ].map((chip) {
                        return ActionChip(
                          avatar: const Icon(Icons.trending_up, size: 16),
                          label: Text(chip),
                          onPressed: () {
                            _controller.text = chip;
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Why FindVora Search?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Search beyond a single engine — jump straight into DuckDuckGo, Brave, YouTube, Reddit, Wikipedia and your own saved scans from one bar.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (targets.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final target = targets[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: target.color.withOpacity(0.14),
                            child: Icon(target.icon, color: target.color),
                          ),
                          title: Text(
                            target.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(target.subtitle),
                          trailing: const Icon(Icons.open_in_new_rounded),
                          onTap: () => _openExternal(target.url),
                        ),
                      ),
                    );
                  },
                  childCount: targets.length,
                ),
              ),
            ),
          if (savedMatches.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Saved Scans & Notes (${savedMatches.length})',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      );
                    }
                    final item = savedMatches[index - 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.bookmark_rounded),
                          title: Text(item.title),
                          subtitle: Text(
                            item.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => state.deleteSavedScan(item.id),
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: savedMatches.length + 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchTarget {
  final String category;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String url;

  const _SearchTarget({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.url,
  });
}

// ===== screens/scanner_screen.dart =====
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // QR / Link Scanner
  bool _scannerActive = false;
  String? _lastScannedValue;

  // Writing Studio / OCR / Q&A PDF
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _pdfTitleController =
      TextEditingController(text: 'FindVora Q&A Sheet');
  final ImagePicker _picker = ImagePicker();
  bool _ocrBusy = false;
  bool _pdfBusy = false;
  String _selectedPalette = 'Sunset';
  String _outputMode = 'Colorful Writing'; // Colorful Writing | Dots Code | Spaced Dots | Q&A PDF
  String _styledOutput = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _selectedPalette = context.read<AppState>().defaultPalette;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    _pdfTitleController.dispose();
    super.dispose();
  }

  Future<void> _handleLinkPreview(String raw) async {
    final state = context.read<AppState>();
    if (!state.canUseScan()) {
      _showLimitDialog(
        'Daily Scan Limit Reached',
        'Aapki aaj ki scan limit (${state.adminConfig.dailyScanLimit}) poori ho gayi. Pro Plan se unlimited scan karein.',
      );
      return;
    }

    await state.recordScan();
    setState(() {
      _scannerActive = false;
      _lastScannedValue = raw;
    });

    final isUrl = DotsConverter.looksLikeUrl(raw);
    final domain = DotsConverter.extractDomain(raw);

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isUrl ? Icons.link_rounded : Icons.text_snippet_outlined,
                    color: Theme.of(ctx).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isUrl ? 'Safe Link Preview' : 'Scanned Text Preview',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (isUrl)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Domain: $domain',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.green,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              SelectableText(raw),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: raw));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied!')),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      state.addSavedScan(SavedScanItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: isUrl ? domain : 'Scanned Note',
                        content: raw,
                        type: isUrl ? 'link' : 'qr',
                        colorTheme: _selectedPalette,
                        createdAt: DateTime.now(),
                      ));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved to Notes!')),
                      );
                    },
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Save'),
                  ),
                  if (isUrl)
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        final formatted = (raw.startsWith('http://') ||
                                raw.startsWith('https://'))
                            ? raw
                            : 'https://$raw';
                        await launchUrl(Uri.parse(formatted),
                            mode: LaunchMode.externalApplication);
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open Link'),
                    ),
                  TextButton.icon(
                    onPressed: () {
                      _textController.text = raw;
                      _tabController.animateTo(1);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text('Style Text'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _scanDocumentImage(ImageSource source) async {
    final state = context.read<AppState>();
    if (!state.canUseScan()) {
      _showLimitDialog(
        'Daily Scan Limit Reached',
        'Aaj ki scan limit poori ho gayi hai.',
      );
      return;
    }

    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;
      setState(() => _ocrBusy = true);

      final inputImage = InputImage.fromFilePath(picked.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final result = await recognizer.processImage(inputImage);
      await recognizer.close();
      await state.recordScan();

      if (mounted) {
        setState(() {
          _textController.text = result.text.trim();
          _ocrBusy = false;
        });
        if (result.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('No text detected. Try a clearer photo or type text.'),
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _ocrBusy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('OCR unavailable on this device. You can paste/type text.'),
          ),
        );
      }
    }
  }

  Future<void> _convertText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle paper/text scan ya type karein.')),
      );
      return;
    }

    final state = context.read<AppState>();

    if (_outputMode == 'Q&A PDF') {
      setState(() => _pdfBusy = true);
      final qaText = await QaPdfService.buildQaText(
        scannedText: text,
        style: state.aiStyle,
        apiKey: state.adminConfig.geminiApiKey,
      );
      if (!mounted) return;
      setState(() {
        _pdfBusy = false;
        _styledOutput = qaText;
      });
      return;
    }

    if (_outputMode == 'Colorful Writing') {
      if (!state.canUseWriting()) {
        _showLimitDialog(
          'Daily Writing Limit Reached',
          'Free users roz ${state.adminConfig.dailyWritingLimit} baar Beautiful Writing bana sakte hain. Pro Plan se unlimited use karein!',
        );
        return;
      }
      await state.recordWriting();
      setState(() => _styledOutput = text);
    } else {
      if (!state.canUseDots()) {
        _showLimitDialog(
          'Daily Dots Code Limit Reached',
          'Free users roz ${state.adminConfig.dailyDotsLimit} baar Writing Dots Code bana sakte hain. Pro Plan se unlimited use karein!',
        );
        return;
      }
      await state.recordDots();
      setState(() {
        _styledOutput = _outputMode == 'Dots Code'
            ? DotsConverter.toDotsCode(text)
            : DotsConverter.toSpacedDots(text);
      });
    }
  }

  Future<void> _exportPdf() async {
    final content = _styledOutput.trim().isNotEmpty
        ? _styledOutput.trim()
        : _textController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF banane ke liye pehle text scan/convert karein.')),
      );
      return;
    }

    final state = context.read<AppState>();
    setState(() => _pdfBusy = true);
    try {
      final rawTitle = _pdfTitleController.text.trim();
      final title = rawTitle.isEmpty ? 'FindVora Q&A Sheet' : rawTitle;
      final safeName = title.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      await QaPdfService.sharePdf(
        fileName: safeName,
        title: title,
        bodyText: content,
        ownerName: state.adminConfig.ownerName,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF export failed. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  void _showLimitDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final config = state.adminConfig;
    final palette = WritingPalette.byName(_selectedPalette);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Text(
                  'Smart Scanner',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    config.proUnlocked
                        ? 'Unlimited'
                        : 'W: ${state.writingToday}/${config.dailyWritingLimit} • D: ${state.dotsToday}/${config.dailyDotsLimit}',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.qr_code_scanner), text: 'QR & Link'),
              Tab(icon: Icon(Icons.picture_as_pdf_outlined), text: 'Paper & Writing'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildQrTab(),
                _buildWritingTab(state, palette),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrTab() {
    final linkInput = TextEditingController();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (_scannerActive)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 290,
              child: MobileScanner(
                onDetect: (capture) {
                  final raw = capture.barcodes.firstOrNull?.rawValue;
                  if (raw != null && raw.isNotEmpty) {
                    _handleLinkPreview(raw);
                  }
                },
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Scan before you open',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'FindVora shows the full domain & link preview before opening any scanned QR or link.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => setState(() => _scannerActive = !_scannerActive),
          icon: Icon(_scannerActive ? Icons.stop : Icons.camera_alt_outlined),
          label: Text(_scannerActive ? 'Stop Camera' : 'Start QR / Link Scanner'),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: linkInput,
          decoration: InputDecoration(
            labelText: 'Or paste a link / QR text to preview',
            suffixIcon: IconButton(
              icon: const Icon(Icons.preview_rounded),
              onPressed: () {
                if (linkInput.text.trim().isNotEmpty) {
                  _handleLinkPreview(linkInput.text.trim());
                }
              },
            ),
          ),
          onSubmitted: (val) {
            if (val.trim().isNotEmpty) _handleLinkPreview(val.trim());
          },
        ),
        if (_lastScannedValue != null) ...[
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Last Scan'),
              subtitle: Text(
                _lastScannedValue!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _handleLinkPreview(_lastScannedValue!),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWritingTab(AppState state, WritingPalette palette) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _ocrBusy
                    ? null
                    : () => _scanDocumentImage(ImageSource.camera),
                icon: const Icon(Icons.document_scanner_outlined),
                label: const Text('Scan Paper'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _ocrBusy
                    ? null
                    : () => _scanDocumentImage(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('From Gallery'),
              ),
            ),
          ],
        ),
        if (_ocrBusy || _pdfBusy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: _textController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Scanned Paper / Editable Text',
            hintText: 'Scan question paper or paste/edit text here...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              'Colorful Writing',
              'Q&A PDF',
              'Dots Code',
              'Spaced Dots',
            ]
                .map((mode) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(mode),
                        selected: _outputMode == mode,
                        onSelected: (_) => setState(() => _outputMode = mode),
                      ),
                    ))
                .toList(),
          ),
        ),
        if (_outputMode == 'Q&A PDF') ...[
          const SizedBox(height: 12),
          TextField(
            controller: _pdfTitleController,
            decoration: const InputDecoration(
              labelText: 'PDF Title (e.g. Class 10 Science Paper)',
              prefixIcon: Icon(Icons.title),
            ),
          ),
        ] else ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: WritingPalette.presets.map((p) {
                final selected = _selectedPalette == p.name;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPalette = p.name),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: p.gradient),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        p.name,
                        style: TextStyle(
                          color: p.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _pdfBusy ? null : _convertText,
          icon: Icon(_outputMode == 'Q&A PDF'
              ? Icons.quiz_outlined
              : Icons.auto_awesome),
          label: Text(_outputMode == 'Q&A PDF'
              ? 'Format Question & Answer'
              : 'Convert to $_outputMode'),
        ),
        if (_styledOutput.isNotEmpty) ...[
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: _outputMode == 'Q&A PDF'
                  ? null
                  : LinearGradient(
                      colors: palette.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              color: _outputMode == 'Q&A PDF'
                  ? Theme.of(context).cardTheme.color
                  : null,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SelectableText(
              _styledOutput,
              style: _outputMode == 'Colorful Writing'
                  ? GoogleFonts.dancingScript(
                      color: palette.textColor,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    )
                  : _outputMode == 'Q&A PDF'
                      ? Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(height: 1.55)
                      : TextStyle(
                          color: palette.textColor,
                          fontSize: 22,
                          letterSpacing: 1.4,
                          height: 1.6,
                        ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _styledOutput));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Copied!')),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy'),
              ),
              FilledButton.icon(
                onPressed: _pdfBusy ? null : _exportPdf,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Export PDF'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  state.addSavedScan(SavedScanItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: _outputMode == 'Q&A PDF'
                        ? _pdfTitleController.text.trim()
                        : _outputMode,
                    content: _styledOutput,
                    type: _outputMode == 'Colorful Writing'
                        ? 'writing'
                        : (_outputMode == 'Q&A PDF' ? 'pdf' : 'dots'),
                    colorTheme: _selectedPalette,
                    createdAt: DateTime.now(),
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Saved to Notes!')),
                  );
                },
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Save'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ===== screens/ai_chat_screen.dart =====
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _sending = false;

  int get _userMessageCount => _messages.where((m) => m.isUser).length;

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(
        id: 'welcome',
        isUser: false,
        text:
            'Namaste! Main FindVora AI hoon. Poochiye kuch bhi — scan, search, writing ya study help. (Image generation free mode me off hai.)',
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    final state = context.read<AppState>();
    final maxMsgs = state.adminConfig.maxChatMessages;

    if (!state.adminConfig.proUnlocked && _userMessageCount >= maxMsgs) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Chat limit ($maxMsgs messages) poori ho gayi. Nayi chat shuru karein!',
          ),
        ),
      );
      return;
    }

    _controller.clear();
    setState(() {
      _sending = true;
      _messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          isUser: true,
          text: text,
          timestamp: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();
    await state.recordAiMessage();

    final replyText = await AiService.reply(
      prompt: text,
      style: state.aiStyle,
      apiKey: state.adminConfig.geminiApiKey,
    );

    if (!mounted) return;
    setState(() {
      _sending = false;
      _messages.add(
        ChatMessage(
          id: '${DateTime.now().millisecondsSinceEpoch}_ai',
          isUser: false,
          text: replyText,
          timestamp: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _newChat() {
    setState(() {
      _messages
        ..clear()
        ..add(
          ChatMessage(
            id: 'welcome_new',
            isUser: false,
            text: 'Nayi chat shuru ho gayi! Bataiye kis cheez me help chahiye?',
            timestamp: DateTime.now(),
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final maxMsgs = state.adminConfig.maxChatMessages;
    final hasLiveKey = state.adminConfig.geminiApiKey.trim().isNotEmpty;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FindVora AI',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${hasLiveKey ? 'Live Gemini' : 'Free Smart Mode'} • ${state.aiStyle}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    state.adminConfig.proUnlocked
                        ? '∞'
                        : '$_userMessageCount/$maxMsgs',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'New Chat',
                  onPressed: _newChat,
                  icon: const Icon(Icons.add_comment_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: GestureDetector(
                    onLongPress: () {
                      Clipboard.setData(ClipboardData(text: msg.text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Message copied!')),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      decoration: BoxDecoration(
                        color: msg.isUser
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          color: msg.isUser
                              ? Colors.white
                              : Theme.of(context).textTheme.bodyLarge?.color,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_sending) const LinearProgressIndicator(minHeight: 2),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Message FindVora AI...',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===== screens/games_screen.dart =====
class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Mini Games',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '100% offline playable games — kabhi bore mat ho!',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          _GameCard(
            title: 'Tic-Tac-Toe vs AI',
            subtitle: 'Smart offline bot ke saath classic game',
            icon: Icons.grid_3x3_rounded,
            color: const Color(0xFF5B5CE6),
            onPlay: () {
              state.recordGamePlay();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const _TicTacToeGame()),
              );
            },
          ),
          const SizedBox(height: 12),
          _GameCard(
            title: 'Memory Card Match',
            subtitle: 'Saare matching emoji pairs kam moves me dhoondo',
            icon: Icons.style_rounded,
            color: const Color(0xFF00B4D8),
            onPlay: () {
              state.recordGamePlay();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const _MemoryMatchGame()),
              );
            },
          ),
          const SizedBox(height: 12),
          _GameCard(
            title: 'Quick Math Challenge',
            subtitle: 'Tez calculation aur high score banao',
            icon: Icons.calculate_rounded,
            color: const Color(0xFFFF6B6B),
            onPlay: () {
              state.recordGamePlay();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const _QuickMathGame()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onPlay;

  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: FilledButton(onPressed: onPlay, child: const Text('Play')),
      ),
    );
  }
}

class _TicTacToeGame extends StatefulWidget {
  const _TicTacToeGame();

  @override
  State<_TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<_TicTacToeGame> {
  List<String> _board = List.filled(9, '');
  String _status = 'Your turn (X)';
  bool _gameOver = false;

  void _tap(int idx) {
    if (_board[idx].isNotEmpty || _gameOver) return;
    setState(() => _board[idx] = 'X');
    if (_checkWin('X')) {
      setState(() {
        _status = 'You Won! 🎉';
        _gameOver = true;
      });
      return;
    }
    if (!_board.contains('')) {
      setState(() {
        _status = 'Draw!';
        _gameOver = true;
      });
      return;
    }
    final empty = <int>[];
    for (var i = 0; i < 9; i++) {
      if (_board[i].isEmpty) empty.add(i);
    }
    final aiMove = empty[Random().nextInt(empty.length)];
    setState(() => _board[aiMove] = 'O');
    if (_checkWin('O')) {
      setState(() {
        _status = 'AI Won! Try again.';
        _gameOver = true;
      });
    } else if (!_board.contains('')) {
      setState(() {
        _status = 'Draw!';
        _gameOver = true;
      });
    }
  }

  bool _checkWin(String p) {
    const wins = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6],
    ];
    return wins.any((w) => _board[w[0]] == p && _board[w[1]] == p && _board[w[2]] == p);
  }

  void _reset() => setState(() {
        _board = List.filled(9, '');
        _status = 'Your turn (X)';
        _gameOver = false;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tic-Tac-Toe')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_status, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            GridView.builder(
              shrinkWrap: true,
              itemCount: 9,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _tap(i),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      _board[i],
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: _board[i] == 'X'
                            ? Theme.of(context).colorScheme.primary
                            : Colors.orange,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
              label: const Text('Restart'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryMatchGame extends StatefulWidget {
  const _MemoryMatchGame();

  @override
  State<_MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<_MemoryMatchGame> {
  static const _icons = ['🚀', '🎨', '🔍', '⭐', '🔥', '🎮'];
  late List<String> _cards;
  final Set<int> _revealed = {};
  final Set<int> _matched = {};
  int? _firstIndex;
  int _moves = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _cards = [..._icons, ..._icons]..shuffle(Random());
    _revealed.clear();
    _matched.clear();
    _firstIndex = null;
    _moves = 0;
    setState(() {});
  }

  Future<void> _tapCard(int index) async {
    if (_matched.contains(index) || _revealed.contains(index)) return;
    setState(() => _revealed.add(index));
    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }
    _moves += 1;
    final prev = _firstIndex!;
    _firstIndex = null;
    if (_cards[prev] == _cards[index]) {
      setState(() => _matched.addAll([prev, index]));
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      setState(() {
        _revealed.remove(prev);
        _revealed.remove(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final won = _matched.length == _cards.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Memory Match')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              won ? 'Cleared in $_moves moves! 🎉' : 'Moves: $_moves',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: _cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (_, i) {
                  final show = _revealed.contains(i) || _matched.contains(i);
                  return GestureDetector(
                    onTap: () => _tapCard(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: show
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: Text(
                          show ? _cards[i] : '?',
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            FilledButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh),
              label: const Text('New Game'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickMathGame extends StatefulWidget {
  const _QuickMathGame();

  @override
  State<_QuickMathGame> createState() => _QuickMathGameState();
}

class _QuickMathGameState extends State<_QuickMathGame> {
  final Random _rng = Random();
  int _a = 0;
  int _b = 0;
  int _answer = 0;
  List<int> _options = [];
  int _score = 0;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    _a = _rng.nextInt(18) + 2;
    _b = _rng.nextInt(18) + 2;
    _answer = _a + _b;
    final set = <int>{_answer};
    while (set.length < 4) {
      set.add(_answer + _rng.nextInt(9) - 4);
    }
    _options = set.toList()..shuffle(_rng);
    setState(() {});
  }

  void _pick(int value) {
    if (value == _answer) {
      _score += 10;
      _streak += 1;
    } else {
      _streak = 0;
    }
    _next();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Math')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Score: $_score  •  Streak: $_streak',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            Text(
              '$_a + $_b = ?',
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: _options
                  .map(
                    (o) => FilledButton.tonal(
                      onPressed: () => _pick(o),
                      child: Text(
                        '$o',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ===== screens/settings_screen.dart =====
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _versionTapCount = 0;

  void _onVersionTap() {
    _versionTapCount += 1;
    if (_versionTapCount >= 5) {
      _versionTapCount = 0;
      _openAdminLoginDialog();
    }
  }

  void _openAdminLoginDialog() {
    final pwdController = TextEditingController();
    final state = context.read<AppState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings_outlined),
            SizedBox(width: 8),
            Text('Admin Access'),
          ],
        ),
        content: TextField(
          controller: pwdController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Enter Admin Password',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (pwdController.text == state.adminConfig.adminPassword) {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Galat password!')),
                );
              }
            },
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
  }

  void _showProSheet(AppState state) {
    final config = state.adminConfig;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.workspace_premium, color: Colors.amber, size: 30),
                const SizedBox(width: 8),
                Text(
                  'FindVora Pro — ₹${config.proPriceInr}/month',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const _PerkRow('Unlimited Colorful Beautiful Writing'),
            const _PerkRow('Unlimited Writing Dots Code'),
            const _PerkRow('Unlimited Scans & AI Chat messages'),
            const _PerkRow('All Premium Color Palettes & Ad-Free Mode'),
            const _PerkRow('Priority Fast AI Responses'),
            const SizedBox(height: 16),
            Text(
              config.proUnlocked
                  ? 'Status: PRO Active on this device.'
                  : 'Play Store billing launch par connect hoga. Owner Admin Panel se test unlock kar sakte hain.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final config = state.adminConfig;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Settings',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.workspace_premium, color: Colors.amber),
              title: Text(
                config.proUnlocked ? 'FindVora Pro (Active)' : 'Upgrade to Pro',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('₹${config.proPriceInr}/month • View extra perks'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showProSheet(state),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Appearance',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Dark'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest_outlined),
                    label: Text('System'),
                  ),
                ],
                selected: {state.themeMode},
                onSelectionChanged: (selection) =>
                    state.setThemeMode(selection.first),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'AI & Preferences',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            chicken
