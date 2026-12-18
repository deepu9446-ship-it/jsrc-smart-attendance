import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'firebase_options.dart';

const centerName = 'जय श्री राम कंप्यूटर सेंटर';
const adminEmail = 'deepu9446@gmail.com';
const saffron = Color(0xFFE58A19);
const navy = Color(0xFF102A43);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const JsrcApp());
}

class JsrcApp extends StatelessWidget {
  const JsrcApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'JSRC Smart Attendance',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: saffron),
      scaffoldBackgroundColor: const Color(0xFFF6F7F9),
      appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
      useMaterial3: true,
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (_, s) {
      if (s.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return s.data == null ? const LoginPage() : const DashboardPage();
    },
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(text: adminEmail);
  final password = TextEditingController();
  bool busy = false, hide = true;
  String? error;
  Future<void> login() async {
    if (email.text.trim().toLowerCase() != adminEmail) {
      setState(() => error = 'यह ऐप केवल सेंटर एडमिन के लिए है।');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(), password: password.text);
    } on FirebaseAuthException catch (e) {
      setState(() => error = e.message ?? e.code);
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24), child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420), child: Column(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(22),
              child: Image.asset('assets/jsrc_logo.jpg', height: 190, fit: BoxFit.contain)),
            const SizedBox(height: 18),
            const Text('JSRC SMART ATTENDANCE', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: navy)),
            const Text('Only for Jay Shree Ram Computer Center', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            TextField(controller: email, keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Admin Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 12),
            TextField(controller: password, obscureText: hide,
              decoration: InputDecoration(labelText: 'Password', border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(icon: Icon(hide ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => hide = !hide)))),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: busy ? null : login,
              child: busy ? const CircularProgressIndicator() : const Text('ADMIN LOGIN'))),
            const SizedBox(height: 8),
            const Text('Admin account must be created in Firebase Authentication.', style: TextStyle(fontSize: 12, color: Colors.black54), textAlign: TextAlign.center),
          ],
        ),
      ),
    ))),
  );
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const HomeTab(), const StudentsTab(), const AttendanceTab(), const FaceTab()];
    return Scaffold(
      appBar: AppBar(title: const Text('JSRC SMART ATTENDANCE'), actions: [
        IconButton(tooltip: 'Logout', onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout))
      ]),
      body: Column(children: [
        Container(width: double.infinity, color: const Color(0xFFFFF1DD), padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
          child: const Text('$centerName • Chhindwara (M.P.)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, color: navy))),
        Expanded(child: pages[tab]),
      ]),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Students'),
          NavigationDestination(icon: Icon(Icons.fact_check), label: 'Attendance'),
          NavigationDestination(icon: Icon(Icons.face), label: 'Face Scan'),
        ]),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});
  @override
  Widget build(BuildContext context) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
      stream: FirebaseFirestore.instance.collection('students').where('active', isEqualTo: true).snapshots(),
      builder: (_, s) {
        final students = s.data?.docs.length ?? 0;
        return StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
          stream: FirebaseFirestore.instance.collection('attendance').where('date', isEqualTo: today).snapshots(),
          builder: (_, a) {
            final records = a.data?.docs ?? [];
            final ins = records.where((d) => d.data()['inTime'] != null).length;
            return ListView(padding: const EdgeInsets.all(16), children: [
              ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/jsrc_logo.jpg', height: 150, fit: BoxFit.contain)),
              const SizedBox(height: 14),
              const Text('आज का डैशबोर्ड', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _stat('कुल विद्यार्थी', '$students', Icons.groups)),
                const SizedBox(width: 10),
                Expanded(child: _stat('आज IN', '$ins', Icons.login)),
              ]),
              const SizedBox(height: 10),
              _stat('आज के Attendance Records', '${records.length}', Icons.fact_check),
              const SizedBox(height: 18),
              const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('Manual attendance उपलब्ध है। Face scan स्क्रीन अभी चेहरा detect करती है; वास्तविक व्यक्ति की पहचान के लिए MobileFaceNet/TFLite model जोड़ना आवश्यक है.', style: TextStyle(height: 1.4)))),
            ]);
          },
        );
      },
    );
  }
  Widget _stat(String label, String value, IconData icon) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: saffron), const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      Text(label)
    ])),
  );
}

class StudentsTab extends StatelessWidget {
  const StudentsTab({super.key});
  Future<void> addStudent(BuildContext context) async {
    final name = TextEditingController(), father = TextEditingController(), mobile = TextEditingController(), course = TextEditingController();
    final form = GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('नया विद्यार्थी जोड़ें'),
      content: SizedBox(width: 420, child: Form(key: form, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        _field(name, 'Student Name'), _field(father, 'Father Name'), _field(course, 'Course'), _field(mobile, 'Mobile Number', type: TextInputType.phone),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(context, true); }, child: const Text('Save'))],
    ));
    if (ok != true) return;
    final db = FirebaseFirestore.instance;
    await db.runTransaction((tx) async {
      final counter = db.collection('settings').doc('studentCounter');
      final snap = await tx.get(counter);
      final next = (snap.data()?['nextId'] as int?) ?? 214001;
      final id = next.toString();
      final ref = db.collection('students').doc(id);
      tx.set(ref, {'studentId': id, 'name': name.text.trim(), 'fatherName': father.text.trim(),
        'course': course.text.trim(), 'mobile': mobile.text.trim(), 'active': true,
        'createdAt': FieldValue.serverTimestamp()});
      tx.set(counter, {'nextId': next + 1}, SetOptions(merge: true));
    });
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('विद्यार्थी सेव हो गया।')));
  }
  static Widget _field(TextEditingController c, String label, {TextInputType type = TextInputType.text}) => Padding(
    padding: const EdgeInsets.only(bottom: 10), child: TextFormField(controller: c, keyboardType: type,
      validator: (v) => (v == null || v.trim().isEmpty) ? 'यह जानकारी भरें' : null,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder())));
  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(onPressed: () => addStudent(context), icon: const Icon(Icons.person_add), label: const Text('Add Student')),
    body: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
      stream: FirebaseFirestore.instance.collection('students').orderBy('studentId').snapshots(),
      builder: (_, s) {
        if (s.hasError) return Center(child: Text('Error: ${s.error}'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        if (s.data!.docs.isEmpty) return const Center(child: Text('अभी कोई विद्यार्थी नहीं है।'));
        return ListView.builder(padding: const EdgeInsets.all(12), itemCount: s.data!.docs.length, itemBuilder: (_, i) {
          final d = s.data!.docs[i].data();
          return Card(child: ListTile(leading: CircleAvatar(child: Text('${d['studentId']}'.substring(0, 2))),
            title: Text('${d['name']}'), subtitle: Text('${d['studentId']} • ${d['course']} • ${d['mobile']}')));
        });
      },
    ),
  );
}

class AttendanceTab extends StatelessWidget {
  const AttendanceTab({super.key});
  Future<void> mark(BuildContext context, String studentId, Map<String,dynamic> student, String action) async {
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd').format(now);
    final ref = FirebaseFirestore.instance.collection('attendance').doc('${studentId}_$date');
    final snap = await ref.get();
    if (action == 'IN' && snap.data()?['inTime'] != null) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('आज IN पहले से दर्ज है।')));
      return;
    }
    if (action == 'OUT' && snap.data()?['inTime'] == null) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('पहले IN दर्ज करें।')));
      return;
    }
    if (action == 'OUT' && snap.data()?['outTime'] != null) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('आज OUT पहले से दर्ज है।')));
      return;
    }
    await ref.set({
      'studentId': studentId, 'studentName': student['name'], 'course': student['course'],
      'date': date, if (action == 'IN') 'inTime': Timestamp.fromDate(now),
      if (action == 'OUT') 'outTime': Timestamp.fromDate(now),
      'method': 'manual', 'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$action दर्ज हो गया: ${student['name']}')));
  }
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
    stream: FirebaseFirestore.instance.collection('students').where('active', isEqualTo: true).snapshots(),
    builder: (_, s) {
      if (!s.hasData) return const Center(child: CircularProgressIndicator());
      return ListView.builder(padding: const EdgeInsets.all(12), itemCount: s.data!.docs.length, itemBuilder: (_, i) {
        final doc = s.data!.docs[i], d = doc.data();
        return Card(child: ListTile(title: Text('${d['name']}'), subtitle: Text('ID ${d['studentId']} • ${d['course']}'),
          trailing: Wrap(spacing: 4, children: [
            FilledButton.tonal(onPressed: () => mark(context, doc.id, d, 'IN'), child: const Text('IN')),
            FilledButton(onPressed: () => mark(context, doc.id, d, 'OUT'), child: const Text('OUT')),
          ])));
      });
    },
  );
}

class FaceTab extends StatelessWidget {
  const FaceTab({super.key});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
    mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.face_retouching_natural, size: 72, color: saffron),
      const SizedBox(height: 12),
      const Text('Face Attendance', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Face camera/detection dependency project में शामिल है। लेकिन uploaded project में अभी MobileFaceNet recognition model नहीं है। केवल face detection से विद्यार्थी की पहचान प्रमाणित नहीं होती, इसलिए गलत attendance रोकने के लिए biometric auto-marking अभी बंद है।', textAlign: TextAlign.center),
      const SizedBox(height: 16),
      FilledButton.icon(onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text('Face Recognition setup'),
        content: const Text('अगले चरण में MobileFaceNet TFLite model, face enrollment और similarity threshold जोड़ना होगा। तब registered face का सुरक्षित मिलान करके IN/OUT mark होगा।'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      )), icon: const Icon(Icons.info_outline), label: const Text('Recognition setup status')),
    ],
  )));
}
