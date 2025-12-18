import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

// --- MAIN FONKSİYONU ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YeniBenApp());
}

class YeniBenApp extends StatelessWidget {
  const YeniBenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YeniBen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        fontFamily: 'Roboto',
      ),
      home: const AuthCheck(),
    );
  }
}

// --- GİRİŞ KONTROLÜ ---
class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  bool _isLoggedIn = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() {
      _isLoggedIn = loggedIn;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return _isLoggedIn ? const HomePage() : const LoginScreen();
  }
}

// --- MODELLER ---
class Habit {
  final String id;
  final String title;
  final String category;
  final String frequency;
  final int points;
  Map<String, bool> history;

  Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.frequency,
    this.points = 1,
    Map<String, bool>? history,
  }) : history = history ?? {};

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'frequency': frequency,
        'points': points,
        'history': history,
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'],
        title: json['title'],
        category: json['category'] ?? 'Genel',
        frequency: json['frequency'] ?? 'Günlük',
        points: json['points'],
        history: Map<String, bool>.from(json['history']),
      );
}

class BadgeItem {
  final String id;
  final String title;
  final String description;
  final String icon;

  BadgeItem({required this.id, required this.title, required this.description, required this.icon});
}

// --- 15 ROZETLİK LİSTE ---
final List<BadgeItem> appBadges = [
  // XP Rozetleri
  BadgeItem(id: 'xp_1', title: 'Acemi Kaşif', description: 'Yolculuğun ilk adımı!', icon: '🎒'),
  BadgeItem(id: 'xp_30', title: 'Çırak', description: '30 XP: İşler ciddileşiyor.', icon: '🔨'),
  BadgeItem(id: 'xp_100', title: 'Usta', description: '100 XP: Artık ne yaptığını biliyorsun.', icon: '🎓'),
  BadgeItem(id: 'xp_250', title: 'Bilge', description: '250 XP: Tecrübe konuşuyor.', icon: '📜'),
  BadgeItem(id: 'xp_500', title: 'Görkemli', description: '500 XP: Parlamaya başladın.', icon: '💎'),
  BadgeItem(id: 'xp_1000', title: 'Efsane', description: '1000 XP: Adın tarihe yazıldı.', icon: '🏆'),
  BadgeItem(id: 'xp_2000', title: 'Mitolojik', description: '2000 XP: Sen gerçek misin?', icon: '🐉'),
  BadgeItem(id: 'xp_5000', title: 'YENİ BEN', description: 'Zirve noktası. Dönüşüm tamamlandı.', icon: '🦄'),

  // Streak Rozetleri
  BadgeItem(id: 'streak_3', title: 'Isınma Turu', description: '3 Gün üst üste!', icon: '👟'),
  BadgeItem(id: 'streak_7', title: 'Alev Topu', description: '1 Hafta: Alev aldın!', icon: '🔥'),
  BadgeItem(id: 'streak_14', title: 'Zincir Kıran', description: '2 Hafta: Durdurulamazsın.', icon: '⛓️‍💥'),
  BadgeItem(id: 'streak_21', title: 'Alışkanlık Mimarı', description: '21 Gün: Alışkanlık oturdu.', icon: '🏗️'),
  BadgeItem(id: 'streak_30', title: 'Ayın Yıldızı', description: '1 Ay: Pes etmek yok.', icon: '🌟'),
  BadgeItem(id: 'streak_60', title: 'İrade Çeliği', description: '2 Ay: Çelik gibi irade.', icon: '🛡️'),
  BadgeItem(id: 'streak_90', title: 'Mevsimlik Kahraman', description: '3 Ay: Bir mevsim devirdin.', icon: '🍂'),
];

// --- SERVİSLER ---
class AuthService {
  static const _keyUser = 'auth_user'; 
  
  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUser);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUser) != null;
  }

  // KAYIT: E-posta, Şifre, Güvenlik Sorusu ve Cevabını kaydeder
  static Future<bool> register(String email, String password, String securityQuestion, String securityAnswer) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('user_pass_$email')) {
      return false; 
    }
    await prefs.setString('user_pass_$email', password);
    await prefs.setString('user_sec_q_$email', securityQuestion);
    // Cevabı küçük harfe çevirerek kaydet (büyük/küçük harf duyarlılığını kaldırmak için)
    await prefs.setString('user_sec_a_$email', securityAnswer.toLowerCase().trim());
    return true; 
  }

  static Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedPassword = prefs.getString('user_pass_$email');

    if (storedPassword != null && storedPassword == password) {
      await prefs.setString(_keyUser, email);
      return true; 
    }
    return false; 
  }

  // --- ŞİFRE SIFIRLAMA YARDIMCILARI ---
  
  // 1. E-posta kayıtlı mı kontrol et
  static Future<bool> checkEmailExists(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('user_pass_$email');
  }

  // 2. Kayıtlı güvenlik sorusunu getir
  static Future<String?> getSecurityQuestion(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_sec_q_$email');
  }

  // 3. Güvenlik cevabını doğrula (Büyük/Küçük harf duyarsız)
  static Future<bool> verifySecurityAnswer(String email, String answer) async {
    final prefs = await SharedPreferences.getInstance();
    final storedAnswer = prefs.getString('user_sec_a_$email');
    return storedAnswer == answer.toLowerCase().trim();
  }

  // 4. Şifreyi güncelle
  static Future<void> resetPassword(String email, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_pass_$email', newPassword);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
  }
}

class HabitService {
  static const _keyHabits = 'user_habits_v2';

  static Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await AuthService.getCurrentUser();
    if (user == null) return [];

    final key = 'user_habits_$user'; 
    final str = prefs.getString(key);
    if (str == null) return [];
    final List<dynamic> decoded = json.decode(str);
    return decoded.map((e) => Habit.fromJson(e)).toList();
  }

  static Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final user = await AuthService.getCurrentUser();
    if (user == null) return;

    final key = 'user_habits_$user';
    final encoded = json.encode(habits.map((h) => h.toJson()).toList());
    await prefs.setString(key, encoded);
  }
}

class XPManager {
  static const _keyXP = 'user_xp_v2';
  static const _keyBadges = 'user_badges_v2';

  static Future<int> loadXP() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await AuthService.getCurrentUser();
    if (user == null) return 0;

    final key = 'user_xp_$user';
    return prefs.getInt(key) ?? 0;
  }

  static Future<void> saveXP(int xp) async {
    final prefs = await SharedPreferences.getInstance();
    final user = await AuthService.getCurrentUser();
    if (user == null) return;

    final key = 'user_xp_$user';
    await prefs.setInt(key, xp);
  }

  static Future<List<String>> loadBadges() async {
    final prefs = await SharedPreferences.getInstance();
    final user = await AuthService.getCurrentUser();
    if (user == null) return [];

    final key = 'user_badges_$user';
    return prefs.getStringList(key) ?? [];
  }

  static Future<void> saveBadges(List<String> badges) async {
    final prefs = await SharedPreferences.getInstance();
    final user = await AuthService.getCurrentUser();
    if (user == null) return;

    final key = 'user_badges_$user';
    await prefs.setStringList(key, badges);
  }

  static int xpToLevel(int xp) => (xp ~/ 10) + 1; 
  static int xpForNextLevel(int currentXP) => (xpToLevel(currentXP)) * 10;

  static List<String> checkBadges(int xp, List<String> currentBadges, int streak) {
    final newUnlocked = <String>[];
    // XP
    if (xp >= 1 && !currentBadges.contains('xp_1')) newUnlocked.add('xp_1');
    if (xp >= 30 && !currentBadges.contains('xp_30')) newUnlocked.add('xp_30');
    if (xp >= 100 && !currentBadges.contains('xp_100')) newUnlocked.add('xp_100');
    if (xp >= 250 && !currentBadges.contains('xp_250')) newUnlocked.add('xp_250');
    if (xp >= 500 && !currentBadges.contains('xp_500')) newUnlocked.add('xp_500');
    if (xp >= 1000 && !currentBadges.contains('xp_1000')) newUnlocked.add('xp_1000');
    if (xp >= 2000 && !currentBadges.contains('xp_2000')) newUnlocked.add('xp_2000');
    if (xp >= 5000 && !currentBadges.contains('xp_5000')) newUnlocked.add('xp_5000');
    // STREAK
    if (streak >= 3 && !currentBadges.contains('streak_3')) newUnlocked.add('streak_3');
    if (streak >= 7 && !currentBadges.contains('streak_7')) newUnlocked.add('streak_7');
    if (streak >= 14 && !currentBadges.contains('streak_14')) newUnlocked.add('streak_14');
    if (streak >= 21 && !currentBadges.contains('streak_21')) newUnlocked.add('streak_21');
    if (streak >= 30 && !currentBadges.contains('streak_30')) newUnlocked.add('streak_30');
    if (streak >= 60 && !currentBadges.contains('streak_60')) newUnlocked.add('streak_60');
    if (streak >= 90 && !currentBadges.contains('streak_90')) newUnlocked.add('streak_90');
    return newUnlocked;
  }
}

// --- EKRANLAR ---

// 1. GİRİŞ EKRANI (LoginScreen)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  void _login() async {
    if (_emailCtrl.text.isNotEmpty && _passCtrl.text.isNotEmpty) {
      bool success = await AuthService.login(_emailCtrl.text, _passCtrl.text);
      if (success) {
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthCheck()));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hatalı E-posta veya Şifre!'), backgroundColor: Colors.red));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen e-posta ve şifre girin')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.yellow.shade100,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🐧', style: TextStyle(fontSize: 50)),
                    SizedBox(width: 10),
                    Text('🦆', style: TextStyle(fontSize: 50)),
                    SizedBox(width: 10),
                    Text('🪿', style: TextStyle(fontSize: 50)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('YeniBen', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.teal)),
                const SizedBox(height: 10),
                const Text('Kişisel Gelişim Yolculuğuna Başla', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 40),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'E-posta', 
                    border: OutlineInputBorder(), 
                    prefixIcon: Icon(Icons.email),
                    filled: true,
                    fillColor: Colors.white70
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Şifre', 
                    border: OutlineInputBorder(), 
                    prefixIcon: Icon(Icons.lock),
                    filled: true,
                    fillColor: Colors.white70
                  ),
                ),
                const SizedBox(height: 12),
                
                // ŞİFREMİ UNUTTUM BUTONU
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                    },
                    child: const Text('Şifremi Unuttum?', style: TextStyle(color: Colors.teal)),
                  ),
                ),

                const SizedBox(height: 12),
                
                // GİRİŞ YAP BUTONU
                ElevatedButton(
                  onPressed: _login,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Giriş Yap', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                
                const SizedBox(height: 16),

                // KAYIT OL EKRANINA GİTME BUTONU
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                  },
                  child: const Text('Hesabın yok mu? Kayıt Ol', style: TextStyle(color: Colors.teal)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 2. KAYIT EKRANI (RegisterScreen) - GÜVENLİK SORUSU EKLENDİ
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _securityAnswerCtrl = TextEditingController();
  
  // Sabit Güvenlik Soruları Listesi
  final List<String> securityQuestions = [
    'İlk evcil hayvanınızın adı nedir?',
    'Doğduğunuz şehir neresi?',
    'İlkokul öğretmeninizin adı nedir?',
    'En sevdiğiniz renk nedir?',
    'Babanızın göbek adı nedir?'
  ];
  String selectedQuestion = 'İlk evcil hayvanınızın adı nedir?';

  void _register() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirmPass = _confirmPassCtrl.text;
    final answer = _securityAnswerCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty || confirmPass.isEmpty || answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen tüm alanları doldurun.')));
      return;
    }

    if (pass != confirmPass) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Şifreler eşleşmiyor!'), backgroundColor: Colors.red));
      return;
    }

    bool success = await AuthService.register(email, pass, selectedQuestion, answer);
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kayıt Başarılı! Giriş yapabilirsiniz.'), backgroundColor: Colors.green));
        Navigator.pop(context); // Giriş ekranına dön
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu e-posta zaten kayıtlı!'), backgroundColor: Colors.orange));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(title: const Text('Kayıt Ol'), backgroundColor: Colors.teal.shade100),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_add, size: 80, color: Colors.teal),
                const SizedBox(height: 20),
                const Text('Aramıza Katıl!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
                const SizedBox(height: 40),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'E-posta', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email), filled: true, fillColor: Colors.white),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Şifre', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock), filled: true, fillColor: Colors.white),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmPassCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Şifreyi Doğrula', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock_outline), filled: true, fillColor: Colors.white),
                ),
                const SizedBox(height: 24),
                
                // GÜVENLİK SORUSU ALANI
                const Align(alignment: Alignment.centerLeft, child: Text("Güvenlik Sorusu (Şifre kurtarma için)", style: TextStyle(fontWeight: FontWeight.bold))),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedQuestion,
                  isExpanded: true,
                  decoration: const InputDecoration(border: OutlineInputBorder(), filled: true, fillColor: Colors.white),
                  items: securityQuestions.map((q) => DropdownMenuItem(value: q, child: Text(q, style: const TextStyle(fontSize: 14)))).toList(),
                  onChanged: (v) => setState(() => selectedQuestion = v!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _securityAnswerCtrl,
                  decoration: const InputDecoration(labelText: 'Cevabınız', border: OutlineInputBorder(), prefixIcon: Icon(Icons.question_answer), filled: true, fillColor: Colors.white),
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _register,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Kayıt Ol', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 3. ŞİFREMİ UNUTTUM EKRANI (YENİ)
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmNewPassCtrl = TextEditingController();

  int _step = 1; // 1: E-posta sor, 2: Güvenlik sorusu sor, 3: Yeni şifre sor
  String? _userQuestion;

  void _checkEmail() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) return;

    bool exists = await AuthService.checkEmailExists(email);
    if (exists) {
      String? question = await AuthService.getSecurityQuestion(email);
      if (question != null) {
        setState(() {
          _userQuestion = question;
          _step = 2;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu hesap için güvenlik sorusu ayarlanmamış.'), backgroundColor: Colors.red));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu e-posta adresi kayıtlı değil.'), backgroundColor: Colors.orange));
    }
  }

  void _checkAnswer() async {
    final email = _emailCtrl.text.trim();
    final answer = _answerCtrl.text.trim();
    
    bool isCorrect = await AuthService.verifySecurityAnswer(email, answer);
    if (isCorrect) {
      setState(() {
        _step = 3;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cevap yanlış!'), backgroundColor: Colors.red));
    }
  }

  void _resetPassword() async {
    final newPass = _newPassCtrl.text;
    final confirmPass = _confirmNewPassCtrl.text;

    if (newPass.isEmpty || confirmPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen şifre alanlarını doldurun.')));
      return;
    }

    if (newPass != confirmPass) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Şifreler eşleşmiyor!'), backgroundColor: Colors.red));
      return;
    }

    final email = _emailCtrl.text.trim();
    await AuthService.resetPassword(email, newPass);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Şifreniz başarıyla değiştirildi. Giriş yapabilirsiniz.'), backgroundColor: Colors.green));
      Navigator.pop(context); // Giriş ekranına dön
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(title: const Text('Şifre Sıfırlama'), backgroundColor: Colors.teal.shade100),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_reset, size: 80, color: Colors.teal),
                const SizedBox(height: 20),
                
                // ADIM 1: E-POSTA GİRİŞİ
                if (_step == 1) ...[
                  const Text('Hesabınızın E-posta adresini girin', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'E-posta', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email), filled: true, fillColor: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _checkEmail,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.teal, foregroundColor: Colors.white),
                    child: const Text('Devam Et'),
                  ),
                ],

                // ADIM 2: GÜVENLİK SORUSU CEVAPLAMA
                if (_step == 2) ...[
                  const Text('Güvenlik Sorusu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(_userQuestion ?? '', style: const TextStyle(fontSize: 18, color: Colors.teal), textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _answerCtrl,
                    decoration: const InputDecoration(labelText: 'Cevabınız', border: OutlineInputBorder(), prefixIcon: Icon(Icons.question_answer), filled: true, fillColor: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _checkAnswer,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.teal, foregroundColor: Colors.white),
                    child: const Text('Doğrula'),
                  ),
                ],

                // ADIM 3: YENİ ŞİFRE BELİRLEME
                if (_step == 3) ...[
                  const Text('Yeni Şifrenizi Belirleyin', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _newPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Yeni Şifre', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock), filled: true, fillColor: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _confirmNewPassCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Yeni Şifre (Tekrar)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock_outline), filled: true, fillColor: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _resetPassword,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: const Text('Şifreyi Değiştir'),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// 4. ANA SAYFA (HomePage)
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Habit> habits = [];
  int xp = 0;
  List<String> myBadges = [];
  DateTime selectedDate = DateTime.now();
  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer(); 

  // --- MASKOT VE DİYALOG AYARLARI ---
  final List<String> mascots = ['🐧', '🦆', '🪿']; 
  
  // 1. PENGUEN REPLİKLERİ
  final List<String> penguinDialogs = [
    "Harikasın! Biraz dinlenmeyi ve kendine vakit ayırmayı unutma 💙",
    "Bugün çok tatlısın, hedeflerini tamamlayınca daha da tatlı olacaksın!",
    "Kendine bir kahve ya da sıcak çikolata ısmarla, bunu hak ettin ☕",
    "Adım adım ilerlemen ne kadar güzel, seninle gurur duyuyorum!",
    "Dışarısı soğuk olabilir ama senin kalbin ve azmin sıcacık 🔥",
    "Senin potansiyelin okyanuslardan bile daha derin 🌊",
    "Küçük adımlar büyük mutluluklar getirir, acele etmene gerek yok.",
    "Bugün kendine nazik davran, sen çok değerlisin ✨",
    "Kocaman sarılalım mı? Enerjin bana bile iyi geliyor! 🤗",
    "Her şey yoluna girecek, ben buradayım ve sana inanıyorum.",
    "Yorulduğunda mola vermekten korkma, bu bir yarış değil, bir yolculuk.",
    "Gülümsemek sana çok yakışıyor, hadi görevini yap ve gülümse!",
    "Seninle aynı takımda olduğum için çok şanslıyım ❄️",
    "Bugün kendin için harika bir şey yap, mesela o görevi tamamla!",
    "Yıldızlar kadar parlıyorsun, kimsenin ışığını söndürmesine izin verme."
  ];

  // 2. ÖRDEK REPLİKLERİ
  final List<String> duckDialogs = [
    "Vak vak! Hadi şampiyon, bugün rekor kırıyoruz! 🏆",
    "Kanatlarını aç ve potansiyeline uç! Beklemek yok! 🚀",
    "Su akar yolunu bulur, sen de hedefini bulacaksın. Akışta kal!",
    "Bırakmak yok! Bitiş çizgisi göründü, son bir gayret! 💪",
    "Sana güveniyorum, bu işi en iyi sen yaparsın!",
    "Bir adım daha, sadece bir adım daha! Yapabilirsin.",
    "Takım kaptanın konuşuyor: Sahaya çık ve kazan! 🦆",
    "Zorluklar seni güçlendirir, pes etmek bizim kitabımızda yazmaz!",
    "Bugün senin günün, sahne senin! Göster onlara gününü!",
    "Harika bir tempo yakaladın, sakın bozma! Tam gaz ileri!",
    "Hedefine kilitlen! Gözünü ödülden ayırma! 🎯",
    "Düşersen kalk ve tüylerini düzelt. Daha güçlü devam ediyoruz!",
    "Bugün tembellik günü değil, bugün zafer günü!",
    "Sen bir efsanesin, sadece henüz herkes bilmiyor. Çalışmaya devam!",
    "Enerjine hayranım! Bu enerjiyi hedeflerine kanalize et!"
  ];

  // 3. KAZ REPLİKLERİ
  final List<String> gooseDialogs = [
    "Hala duruyor musun? O görevler kendi kendine bitmez! 📢",
    "Gagalarım bak! Tembellik yok, derhal iş başına! 😤",
    "Bana bahane üretme, bana sonuç üret!",
    "Oraya gelirsem fena olur, hemen başla! 🪿",
    "İnat ettim, bugün o hedefleri bitireceksin! Başka yolu yok.",
    "Sızlanmak yok! Kazlar sızlanmaz, sadece başarır.",
    "Benim sabrımı sınama, kalk ve yap şunu.",
    "Gözüm üzerinde... Kaytarma sakın! Seni izliyorum... 👀",
    "Zor mu geldi? Hayat zor, sen daha zorlusun. Yap şunu!",
    "Honk! Honk! Duyamadım? 'Başardım' demeni bekliyorum!",
    "Yarına bırakma, yanına bırakmam! Şimdi yapacaksın.",
    "Telefonu bırak, işine odaklan. Beni oraya getirtme!",
    "Disiplin, canın istemese bile yapmaktır. Hadi göreyim seni.",
    "Bir kaz kadar inatçı ol ve o görevi bitirmeden kalkma!",
    "Benimle pazarlık yapma. O hedefler bitecek, nokta."
  ];

  String get dailyMascot {
    final dayNum = selectedDate.day; 
    return mascots[dayNum % mascots.length];
  }

  String get dailyMessage {
    final dayNum = selectedDate.day; 
    final mascot = dailyMascot;
    
    if (mascot == '🐧') {
      return penguinDialogs[dayNum % penguinDialogs.length];
    } else if (mascot == '🦆') {
      return duckDialogs[dayNum % duckDialogs.length];
    } else {
      return gooseDialogs[dayNum % gooseDialogs.length];
    }
  }

  Color get activePrimaryColor {
    if (dailyMascot == '🐧') return Colors.blue.shade600; 
    if (dailyMascot == '🦆') return Colors.green.shade600; 
    return Colors.blueGrey.shade700; 
  }

  Color get activeBackgroundColor {
    if (dailyMascot == '🐧') return Colors.blue.shade50; 
    if (dailyMascot == '🦆') return Colors.green.shade50; 
    return Colors.white; 
  }

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    _loadData();
  }
  
  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    habits = await HabitService.loadHabits();
    xp = await XPManager.loadXP();
    myBadges = await XPManager.loadBadges();
    setState(() {});
  }

  String _dateKey(DateTime d) => "${d.year}-${d.month}-${d.day}";

  DateTime? _getWeeklyCompletionDate(Habit habit, DateTime currentDate) {
    DateTime monday = currentDate.subtract(Duration(days: currentDate.weekday - 1));
    for (int i = 0; i < 7; i++) {
      DateTime checkDay = monday.add(Duration(days: i));
      if (habit.history[_dateKey(checkDay)] == true) {
        return checkDay;
      }
    }
    return null;
  }

  void _editHabit(Habit habit) {
    final titleCtrl = TextEditingController(text: habit.title);
    String category = habit.category;
    String frequency = habit.frequency;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hedefi Düzenle', style: TextStyle(color: activePrimaryColor)),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Hedef Adı')),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: category,
                  isExpanded: true,
                  items: ['Kişisel Gelişim', 'Sağlık', 'Ders', 'Spor'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialogState(() => category = v!),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: frequency,
                  isExpanded: true,
                  items: ['Günlük', 'Haftalık'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialogState(() => frequency = v!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (confirmCtx) => AlertDialog(
                  title: const Text("Emin misin?"),
                  content: const Text("Bu hedefi ve tüm geçmişini silmek istediğine emin misin?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(confirmCtx), child: const Text("Hayır")),
                    TextButton(
                      onPressed: () {
                         setState(() {
                           habits.removeWhere((h) => h.id == habit.id);
                           HabitService.saveHabits(habits);
                         });
                         Navigator.pop(confirmCtx);
                         Navigator.pop(ctx);
                      }, 
                      child: const Text("Evet, Sil", style: TextStyle(color: Colors.red))
                    ),
                  ],
                )
              );
            },
            child: const Text('Sil', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
          
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: activePrimaryColor, foregroundColor: Colors.white),
            onPressed: () {
              final cleanTitle = titleCtrl.text.trim();
              if (cleanTitle.isNotEmpty) {
                bool isDuplicate = habits.any((h) => h.title.toLowerCase() == cleanTitle.toLowerCase() && h.id != habit.id);
                if (isDuplicate) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu isimde başka bir hedef zaten var!'), backgroundColor: Colors.red));
                } else {
                  setState(() {
                    final index = habits.indexWhere((h) => h.id == habit.id);
                    if (index != -1) {
                      habits[index] = Habit(
                        id: habit.id, 
                        title: cleanTitle,
                        category: category,
                        frequency: frequency,
                        points: habit.points, 
                        history: habit.history
                      );
                      HabitService.saveHabits(habits);
                    }
                  });
                  Navigator.pop(ctx);
                }
              }
            },
            child: const Text('Kaydet'),
          )
        ],
        actionsAlignment: MainAxisAlignment.spaceBetween,
      ),
    );
  }

  void _addNewHabit() {
    final titleCtrl = TextEditingController();
    String category = 'Kişisel Gelişim';
    String frequency = 'Günlük';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Yeni Hedef Ekle', style: TextStyle(color: activePrimaryColor)),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Örn: Kitap Oku', labelText: 'Hedef Adı')),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: category,
                  isExpanded: true,
                  items: ['Kişisel Gelişim', 'Sağlık', 'Ders', 'Spor'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialogState(() => category = v!),
                ),
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: frequency,
                  isExpanded: true,
                  items: ['Günlük', 'Haftalık'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setDialogState(() => frequency = v!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: activePrimaryColor, foregroundColor: Colors.white),
            onPressed: () {
              final cleanTitle = titleCtrl.text.trim();
              if (cleanTitle.isNotEmpty) {
                bool isDuplicate = habits.any((h) => h.title.toLowerCase() == cleanTitle.toLowerCase());
                if (isDuplicate) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu hedef zaten listenizde mevcut!'), backgroundColor: Colors.red));
                } else {
                  final newHabit = Habit(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: cleanTitle,
                    category: category,
                    frequency: frequency,
                  );
                  setState(() => habits.add(newHabit));
                  HabitService.saveHabits(habits);
                  Navigator.pop(ctx);
                }
              }
            },
            child: const Text('Ekle'),
          )
        ],
      ),
    );
  }

  int _calculateStreak() {
    int streak = 0;
    DateTime checkDate = selectedDate; 
    while (true) {
      final key = _dateKey(checkDate);
      bool anyHabitDone = habits.any((h) => h.history[key] == true);
      if (anyHabitDone) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        if (_dateKey(checkDate) == _dateKey(selectedDate)) {
           checkDate = checkDate.subtract(const Duration(days: 1));
           continue; 
        }
        break;
      }
    }
    return streak;
  }

  void _showLevelUpDialog(int newLevel) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("TEBRİKLER! 🎉", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Harika bir iş çıkardın!", textAlign: TextAlign.center, style: TextStyle(color: Colors.black)),
            const SizedBox(height: 20),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("🐧", style: TextStyle(fontSize: 40)),
                SizedBox(width: 10),
                Text("🦆", style: TextStyle(fontSize: 40)),
                SizedBox(width: 10),
                Text("🪿", style: TextStyle(fontSize: 40)),
              ],
            ),
            const SizedBox(height: 20),
            Text("YENİ SEVİYE: $newLevel", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal)),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
              child: const Text("DEVAM ET"),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _toggleHabit(Habit habit) async {
    final key = _dateKey(selectedDate);
    final isDone = habit.history[key] == true;

    setState(() {
      habit.history[key] = !isDone;
    });

    if (!isDone) {
      final oldLevel = XPManager.xpToLevel(xp);
      xp += 1; 
      final newLevel = XPManager.xpToLevel(xp);

      if (newLevel > oldLevel) {
        _confettiController.play();
        _showLevelUpDialog(newLevel);
        try {
          await _audioPlayer.play(AssetSource('levelup.mp3'));
        } catch (e) {
          debugPrint("Ses çalma hatası: $e");
        }
      }
      
      int currentStreak = _calculateStreak();
      final newUnlocked = XPManager.checkBadges(xp, myBadges, currentStreak);
      
      if (newUnlocked.isNotEmpty) {
        myBadges.addAll(newUnlocked);
        await XPManager.saveBadges(myBadges);
        _showBadgeAlert(newUnlocked.first);
        _confettiController.play();
      }
      await XPManager.saveXP(xp);
    } 
    await HabitService.saveHabits(habits);
  }

  void _showBadgeAlert(String badgeId) {
    final badge = appBadges.firstWhere((b) => b.id == badgeId);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('YENİ ROZET! '),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(badge.icon, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 10),
            Text(badge.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 5),
            Text(badge.description, textAlign: TextAlign.center),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Harika'))],
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'Kişisel Gelişim': return '📚';
      case 'Sağlık': return '❤️';
      case 'Spor': return '🏃';
      case 'Ders': return '🎓';
      default: return '📝';
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = XPManager.xpToLevel(xp);
    final nextLevelXP = XPManager.xpForNextLevel(xp);
    final currentLevelBaseXP = (level - 1) * 10;
    final progress = (xp - currentLevelBaseXP) / 10.0;

    final visibleHabits = habits.where((h) {
      if (h.frequency == 'Haftalık') {
        DateTime? completedDate = _getWeeklyCompletionDate(h, selectedDate);
        if (completedDate == null) {
          return true; 
        } else {
          if (_dateKey(completedDate) == _dateKey(selectedDate)) {
             return true; 
          } else {
             return false; 
          }
        }
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: activeBackgroundColor,
      
      appBar: AppBar(
        title: const Text('YeniBen', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: activePrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: () async {
              await AuthService.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthCheck()));
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewHabit,
        label: const Text('Yeni Hedef'),
        icon: const Icon(Icons.add),
        backgroundColor: activePrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // MASKOT ALANI
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.black.withOpacity(0.05),
                child: Row(
                  children: [
                    Text(dailyMascot, style: const TextStyle(fontSize: 45)), 
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: activePrimaryColor.withOpacity(0.5)),
                          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]
                        ),
                        child: Text(
                          dailyMessage, 
                          style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // XP ve İlerleme Çubuğu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Seviye $level", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: activePrimaryColor)),
                        Text("$xp / $nextLevelXP XP", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0), 
                        minHeight: 12, 
                        color: Colors.orange,
                        backgroundColor: Colors.white
                      ),
                    ),
                  ],
                ),
              ),

              // Tarih Seçici
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(icon: const Icon(Icons.arrow_back_ios, size: 16), onPressed: () => setState(() => selectedDate = selectedDate.subtract(const Duration(days: 1)))),
                    GestureDetector(
                      onTap: () async {
                        final d = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime(2023), lastDate: DateTime(2030));
                        if (d != null) setState(() => selectedDate = d);
                      },
                      child: Row(children: [
                        Icon(Icons.calendar_today, size: 18, color: activePrimaryColor),
                        const SizedBox(width: 8),
                        Text("${selectedDate.day}.${selectedDate.month}.${selectedDate.year}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                      ]),
                    ),
                    IconButton(icon: const Icon(Icons.arrow_forward_ios, size: 16), onPressed: () => setState(() => selectedDate = selectedDate.add(const Duration(days: 1)))),
                  ],
                ),
              ),

              const Divider(),

              // Alışkanlık Listesi (FİLTRELENMİŞ)
              Expanded(
                child: visibleHabits.isEmpty 
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.list_alt, size: 60, color: Colors.grey.withOpacity(0.5)),
                          const SizedBox(height: 10),
                          const Text("Henüz hedefin yok (veya haftalık görevleri tamamladın!).\n+ butonuna basarak ekle!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: visibleHabits.length,
                      itemBuilder: (ctx, index) {
                        final h = visibleHabits[index];
                        final isDone = h.history[_dateKey(selectedDate)] == true;
                        return Dismissible(
                          key: Key(h.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red, 
                            alignment: Alignment.centerRight, 
                            padding: const EdgeInsets.only(right: 20), 
                            child: const Icon(Icons.delete, color: Colors.white)
                          ),
                          onDismissed: (_) {
                            setState(() => habits.removeWhere((element) => element.id == h.id));
                            HabitService.saveHabits(habits);
                          },
                          child: Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            color: Colors.white,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isDone ? Colors.green.withOpacity(0.8) : activePrimaryColor.withOpacity(0.1),
                                child: Text(
                                  _getCategoryIcon(h.category),
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                              title: Text(
                                h.title, 
                                style: TextStyle(
                                  decoration: isDone ? TextDecoration.lineThrough : null,
                                  color: isDone ? Colors.grey : Colors.black
                                )
                              ),
                              subtitle: Text(
                                "${h.category} • ${h.frequency}", 
                                style: const TextStyle(fontSize: 12, color: Colors.black54)
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.grey),
                                    onPressed: () => _editHabit(h),
                                  ),
                                  Checkbox(
                                    activeColor: activePrimaryColor,
                                    value: isDone,
                                    onChanged: (_) => _toggleHabit(h),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
          
          Align(
            alignment: Alignment.topCenter, 
            child: ConfettiWidget(
              confettiController: _confettiController, 
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              gravity: 0.1,
            )
          ),

          // --- ROZETLER (SOL ALT BUTON) ---
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: FloatingActionButton(
                heroTag: "badges_btn", 
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BadgesScreen(unlockedIds: myBadges))),
                backgroundColor: Colors.orange,
                child: const Icon(Icons.emoji_events, color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class BadgesScreen extends StatelessWidget {
  final List<String> unlockedIds;
  const BadgesScreen({super.key, required this.unlockedIds});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Başarılarım'), backgroundColor: Colors.teal.shade100),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6, 
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: 0.8
        ),
        itemCount: appBadges.length,
        itemBuilder: (ctx, index) {
          final badge = appBadges[index];
          final isUnlocked = unlockedIds.contains(badge.id);
          return Card(
            elevation: isUnlocked ? 2 : 1,
            color: isUnlocked ? Colors.amber.shade50 : Colors.grey.shade200,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: isUnlocked ? [BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 3)] : []
                    ),
                    child: Text(
                      isUnlocked ? badge.icon : '🔒',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    badge.title, 
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 10,
                      color: isUnlocked ? Colors.black : Colors.grey
                    )
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: Center(
                      child: Text(
                        badge.description, 
                        textAlign: TextAlign.center, 
                        maxLines: 3, 
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9, 
                          color: isUnlocked ? Colors.black87 : Colors.grey
                        ),
                      ),
                    ),
                  ),
                  if (isUnlocked)
                    const Text("KAZANILDI", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 8))
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}