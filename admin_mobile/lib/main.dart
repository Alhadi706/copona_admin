// CLEAN REBUILD OF FILE
// TODO: انقل المفاتيح إلى ملف آمن أو dotenv عند الإنتاج
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// كود الدعوة لإنشاء حساب مدير (قم بتغييره لاحقاً ووضعه في متغير بيئة)
const String adminInviteCode = 'ADMIN_INIT_123';

// جداول محتملة للتجار والعلامات (يمكن تعديلها لاحقاً أو أخذها من إعدادات خارجية)
const List<String> merchantTables = ['merchants'];
const List<String> brandTables = ['brands', 'brand_accounts', 'brand', 'brands_profiles'];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AdminMobileApp());
}

class AdminMobileApp extends StatelessWidget {
  const AdminMobileApp({super.key});

  static bool _initialized = false;
  static Future<void>? _initFuture;

  static Future<void> _initialize() async {
    if (_initialized) return; // منع إعادة التهيئة
    debugPrint('[INIT] Starting services initialization');
    try {
      try {
        await Firebase.initializeApp();
        debugPrint('[INIT] Firebase initialized');
      } catch (e) {
        debugPrint('[INIT][WARN] Firebase init failed: $e');
      }
      await Supabase.initialize(
        url: 'https://pedzvbkrlbhfguhkzznr.supabase.co',
        anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBlZHp2YmtybGJoZmd1aGt6em5yIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc0ODY5Njk2NywiZXhwIjoyMDY0MjcyOTY3fQ.m8pMU6X_Z4tgdnZADRatocXKsGGiPzkeVMD--7ZExVw',
      );
      debugPrint('[INIT] Supabase initialized');
      _initialized = true;
    } catch (e, st) {
      debugPrint('[INIT][ERROR] $e\n$st');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    _initFuture ??= _initialize();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Admin Mobile',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      home: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _Splash(message: 'جاري التهيئة ...');
          }
          if (snapshot.hasError) {
            return _ErrorScreen(error: snapshot.error.toString());
          }
          return const AuthGate();
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  final String message;
  const _Splash({required this.message});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String error;
  const _ErrorScreen({required this.error});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text('فشل التهيئة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  AdminMobileApp._initFuture = null; // إعادة المحاولة
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const AdminMobileApp()),
                  );
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
  return session == null ? const LoginPage() : const DashboardPage();
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> _login() async {
    setState(() { loading = true; error = null; });
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      if (response.user != null) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardPage()),
        );
      } else {
        setState(() { error = 'فشل تسجيل الدخول'; });
      }
    } catch (e) {
      setState(() { error = e.toString(); });
    } finally {
      if (mounted) setState(() { loading = false; });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('لوحة الإدارة', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                if (error != null) Text(error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: loading ? null : _login,
                  icon: loading ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)) : const Icon(Icons.login),
                  label: const Text('تسجيل الدخول'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SignupPage()),
                    );
                  },
                  child: const Text('إنشاء حساب (للمسؤول فقط)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final pass2Controller = TextEditingController();
  final codeController = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> _signup() async {
    setState(() { loading = true; error = null; });
    try {
      if (codeController.text.trim() != adminInviteCode) {
        throw Exception('كود الدعوة غير صحيح');
      }
      if (passController.text.length < 6) {
        throw Exception('كلمة المرور قصيرة (الحد الأدنى 6)');
      }
      if (passController.text != pass2Controller.text) {
        throw Exception('كلمتا المرور غير متطابقتين');
      }
      final authRes = await Supabase.instance.client.auth.signUp(
        email: emailController.text.trim(),
        password: passController.text,
      );
      if (authRes.user == null) {
        throw Exception('فشل إنشاء الحساب');
      }
      // إدخال سجل في جدول users (تأكد أن الجدول موجود)
      await Supabase.instance.client.from('users').upsert({
        'id': authRes.user!.id,
        'email': authRes.user!.email,
        'role': 'admin',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إنشاء الحساب بنجاح، يمكنك الآن تسجيل الدخول')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      setState(() { error = e.toString(); });
    } finally {
      if (mounted) setState(() { loading = false; });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    pass2Controller.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب مسؤول')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: pass2Controller,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: codeController,
                  decoration: const InputDecoration(labelText: 'كود الدعوة (للمسؤول)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),
                if (error != null) Text(error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: loading ? null : _signup,
                  icon: loading ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)) : const Icon(Icons.check),
                  label: const Text('إنشاء الحساب'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================= Dashboard with Tabs (All / Merchants / Brands) ================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _refreshKey = 0; // لتجديد FutureBuilder عند التحديث
  bool _syncing = false;
  int _lastMerchantUpserts = 0;
  int _lastBrandUpserts = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // محاولة مزامنة الأدوار مع جداول التجار والعلامات التجارية عند البدء
    _syncRoles();
  }

  Future<void> _syncRoles() async {
    if (_syncing) return;
    _syncing = true;
    final client = Supabase.instance.client;
    try {
    String? extractEmail(Map row) {
        for (final k in row.keys) {
          final lk = k.toString().toLowerCase();
            if (lk.contains('email')) {
            final v = row[k];
            if (v is String && v.contains('@')) return v;
          }
        }
        return null;
      }
      const userIdKeys = [
        'user_id','userid','userId','owner_id','ownerId','created_by','createdBy','auth_user_id'
      ];

    Future<int> syncTable({required String table, required String role}) async {
        try {
          final data = await client.from(table).select('*');
      if (data is! List) return 0;
          final upserts = <Map<String,dynamic>>[];
          var processed = 0;
          for (final row in data) {
            if (row is! Map) continue;
            String? uid;
            for (final key in userIdKeys) {
              if (row.containsKey(key)) {
                final val = row[key];
                if (val != null && val.toString().trim().isNotEmpty) { uid = val.toString(); break; }
              }
            }
            if (uid == null) continue;
            final email = extractEmail(row);
            upserts.add({'id': uid, if (email!=null) 'email': email, 'role': role});
            processed++;
          }
          if (upserts.isNotEmpty) {
            await client.from('users').upsert(upserts);
            debugPrint('[SYNC][$table][$role] upsert ${upserts.length} (processed $processed rows)');
            return upserts.length;
          }
          debugPrint('[SYNC][$table][$role] no rows with user id');
          return 0;
        } catch (e) {
          debugPrint('[SYNC][$table][ERROR] $e');
          return 0;
        }
      }

      int merchantTotal = 0;
      for (final t in merchantTables) {
        merchantTotal += await syncTable(table: t, role: 'merchant');
      }
      int brandTotal = 0;
      for (final t in brandTables) {
        brandTotal += await syncTable(table: t, role: 'brand');
      }
      _lastMerchantUpserts = merchantTotal;
      _lastBrandUpserts = brandTotal;
    } catch (e, st) {
      debugPrint('[SYNC][ERROR] $e\n$st');
    } finally {
      if (mounted) setState(() { _refreshKey++; });
      _syncing = false;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchUsers({String? role}) async {
    try {
      var query = Supabase.instance.client.from('users').select();
      if (role != null) {
        query = query.eq('role', role);
      }
      final data = await query;
      if (data is List) {
        return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('FETCH ERROR: $e');
      rethrow;
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _changeRoleDialog(Map<String, dynamic> user) async {
    final roles = ['admin','merchant','brand','customer'];
    String selected = (user['role'] ?? 'customer').toString();
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('تغيير الدور لـ ${user['email']}'),
        content: StatefulBuilder(
          builder: (context, setSt) => DropdownButton<String>(
            value: selected,
            items: roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
            onChanged: (v){ if(v!=null) setSt(()=> selected=v); },
          ),
        ),
        actions: [
          TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              try {
                await Supabase.instance.client.from('users').update({'role': selected}).eq('id', user['id']);
                if (mounted) {
                  setState(()=> _refreshKey++); // تحديث القوائم
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل التحديث: $e')));
                }
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Widget _buildList({String? role}) {
    // المفتاح لإجبار FutureBuilder على إعادة البناء عند _refreshKey
    return FutureBuilder<List<Map<String, dynamic>>>(
      key: ValueKey('${role ?? 'all'}-$_refreshKey'),
      future: _fetchUsers(role: role),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('خطأ: ${snapshot.error}'));
        }
        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('لا توجد بيانات'),
                const SizedBox(height: 12),
                if (role == 'merchant' || role == 'brand')
                  ElevatedButton.icon(
                    onPressed: _syncRoles,
                    icon: const Icon(Icons.sync),
                    label: const Text('مزامنة الأدوار الآن'),
                  ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async { setState(()=> _refreshKey++); },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: users.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final u = users[index];
        final rawEmail = u['email'];
        final email = rawEmail == null || (rawEmail is String && rawEmail.trim().isEmpty)
          ? 'البريد غير متوفر'
          : rawEmail.toString();
              final roleLabel = (u['role'] ?? '—').toString();
              return ListTile(
                leading: CircleAvatar(child: Text(email.isEmpty ? '?' : email[0].toUpperCase())),
                title: Text(email),
                subtitle: Text('الدور: $roleLabel'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => _changeRoleDialog(u),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الإدارة'),
        actions: [
          if (_syncing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)),
            ),
          Tooltip(
            message: 'مزامنة الأدوار (تجار/علامات)\nآخر: تجار=$_lastMerchantUpserts / علامات=$_lastBrandUpserts',
            child: IconButton(
              onPressed: _syncing ? null : () async { await _syncRoles(); },
              icon: const Icon(Icons.sync_alt),
            ),
          ),
          IconButton(onPressed: ()=> setState(()=> _refreshKey++), icon: const Icon(Icons.refresh)),
          IconButton(onPressed: _signOut, icon: const Icon(Icons.logout)),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'الكل'),
            Tab(text: 'التجار'),
            Tab(text: 'العلامات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(),
          _buildList(role: 'merchant'),
          _buildList(role: 'brand'),
        ],
      ),
    );
  }
}
