// lib/screens/admin_dashboard.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _selectedPeriod = 'today'; // today, week, month
  int _selectedIndex = 0; // 0 = Statistika, 1 = Bemorlar, 2 = Xodimlar
  String? _selectedPatientFilter; // null = Barchasi, 'waiting', 'completed'

  void _showLanguageDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.translate('language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption('UZB', 'O\'zbekcha'),
            _buildLanguageOption('ENG', 'English'),
            _buildLanguageOption('RUS', 'Русский'),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String code, String name) {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    return ListTile(
      title: Text(name),
      trailing: lang.currentLanguage == code
          ? const Icon(Icons.check, color: Color(0xFF1E88E5))
          : null,
      onTap: () {
        lang.changeLanguage(code);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            elevation: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.admin_panel_settings, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('MEDLINE',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(lang.translate('admin_panel'),
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w300)),
                  ],
                ),
              ],
            ),
            backgroundColor: const Color(0xFF1E88E5),
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.language),
                onPressed: _showLanguageDialog,
                tooltip: lang.translate('language'),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: lang.translate('refresh'),
                onPressed: () => setState(() {}),
              ),
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                tooltip: lang.translate('logout'),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      title: Row(
                        children: [
                          const Icon(Icons.logout, color: Colors.orange),
                          const SizedBox(width: 12),
                          Text(lang.translate('logout')),
                        ],
                      ),
                      content: Text(lang.translate('logout_confirm')),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(lang.translate('cancel')),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(lang.translate('logout')),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await FirebaseAuth.instance.signOut();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                            (route) => false,
                      );
                    }
                  }
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: _buildBody(lang),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            selectedItemColor: const Color(0xFF1E88E5),
            unselectedItemColor: Colors.grey,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart),
                label: lang.translate('statistics'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.people),
                label: lang.translate('patients'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.badge),
                label: lang.translate('staff'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(LanguageProvider lang) {
    switch (_selectedIndex) {
      case 0:
        return _buildStatisticsPage(lang);
      case 1:
        return _buildPatientsPage(lang);
      case 2:
        return _buildStaffPage(lang);
      default:
        return _buildStatisticsPage(lang);
    }
  }

  // ======================= XODIMLAR SAHIFASI =======================
  Widget _buildStaffPage(LanguageProvider lang) {
    return Column(
      children: [
        // Yangi xodim qo'shish tugmasi
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () => _showAddStaffDialog(lang),
            icon: const Icon(Icons.person_add),
            label: Text(lang.translate('add_staff')),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Xodimlar ro'yxati
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', whereIn: ['doctor', 'receptionist', 'pharmacy', 'laborant'])
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        lang.translate('no_staff'),
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        lang.translate('add_staff_hint'),
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                );
              }

              final staff = snapshot.data!.docs;

              // Rol bo'yicha guruhlash
              final doctors = staff.where((s) =>
              (s.data() as Map<String, dynamic>)['role'] == 'doctor').toList();
              final receptionists = staff.where((s) =>
              (s.data() as Map<String, dynamic>)['role'] == 'receptionist').toList();
              final pharmacists = staff.where((s) =>
              (s.data() as Map<String, dynamic>)['role'] == 'pharmacy').toList();
              final laborants = staff.where((s) =>
              (s.data() as Map<String, dynamic>)['role'] == 'laborant').toList();

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Shifokorlar
                  if (doctors.isNotEmpty) ...[
                    _buildStaffSectionHeader(
                      lang.translate('doctors'),
                      Icons.medical_services,
                      Colors.green,
                      doctors.length,
                    ),
                    ...doctors.map((doc) => _buildStaffItem(
                      doc.id,
                      doc.data() as Map<String, dynamic>,
                      lang,
                    )),
                    const SizedBox(height: 16),
                  ],

                  // Resepsionistlar
                  if (receptionists.isNotEmpty) ...[
                    _buildStaffSectionHeader(
                      lang.translate('receptionists'),
                      Icons.support_agent,
                      Colors.blue,
                      receptionists.length,
                    ),
                    ...receptionists.map((doc) => _buildStaffItem(
                      doc.id,
                      doc.data() as Map<String, dynamic>,
                      lang,
                    )),
                    const SizedBox(height: 16),
                  ],

                  // Apteka xodimlari
                  if (pharmacists.isNotEmpty) ...[
                    _buildStaffSectionHeader(
                      lang.translate('pharmacists'),
                      Icons.local_pharmacy,
                      const Color(0xFF4CAF50),
                      pharmacists.length,
                    ),
                    ...pharmacists.map((doc) => _buildStaffItem(
                      doc.id,
                      doc.data() as Map<String, dynamic>,
                      lang,
                    )),
                    const SizedBox(height: 16),
                  ],

                  // Laborantlar
                  if (laborants.isNotEmpty) ...[
                    _buildStaffSectionHeader(
                      lang.translate('laborants'),
                      Icons.science,
                      const Color(0xFF9C27B0),
                      laborants.length,
                    ),
                    ...laborants.map((doc) => _buildStaffItem(
                      doc.id,
                      doc.data() as Map<String, dynamic>,
                      lang,
                    )),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStaffSectionHeader(String title, IconData icon, Color color, int count) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffItem(String id, Map<String, dynamic> data, LanguageProvider lang) {
    final name = data['name'] ?? 'Unknown';
    final email = data['email'] ?? '';
    final role = data['role'] ?? '';
    final createdAt = data['createdAt'] as Timestamp?;

    Color roleColor;
    IconData roleIcon;

    switch (role) {
      case 'doctor':
        roleColor = Colors.green;
        roleIcon = Icons.medical_services;
        break;
      case 'receptionist':
        roleColor = Colors.blue;
        roleIcon = Icons.support_agent;
        break;
      case 'pharmacy':
        roleColor = const Color(0xFF4CAF50);
        roleIcon = Icons.local_pharmacy;
        break;
      case 'laborant':
        roleColor = const Color(0xFF9C27B0);
        roleIcon = Icons.science;
        break;
      default:
        roleColor = Colors.grey;
        roleIcon = Icons.person;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: roleColor.withOpacity(0.1),
          child: Icon(roleIcon, color: roleColor),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(email, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            if (createdAt != null) ...[
              const SizedBox(height: 4),
              Text(
                '${lang.translate('created')}: ${_formatDate(createdAt.toDate())}',
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(Icons.edit, size: 20),
                  const SizedBox(width: 8),
                  Text(lang.translate('edit')),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, size: 20, color: Colors.red),
                  const SizedBox(width: 8),
                  Text(lang.translate('delete'),
                      style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              _showEditStaffDialog(id, data, lang);
            } else if (value == 'delete') {
              _showDeleteStaffDialog(id, name, lang);
            }
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  // Yangi xodim qo'shish dialogi
  void _showAddStaffDialog(LanguageProvider lang) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedRole = 'doctor';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.person_add, color: Color(0xFF1E88E5)),
              const SizedBox(width: 12),
              Text(lang.translate('add_staff')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: lang.translate('name'),
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: lang.translate('email'),
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: lang.translate('password'),
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    helperText: lang.translate('password_min_length'),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: lang.translate('role'),
                    prefixIcon: const Icon(Icons.badge),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'doctor',
                      child: Row(
                        children: [
                          const Icon(Icons.medical_services,
                              color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Text(lang.translate('doctor')),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'receptionist',
                      child: Row(
                        children: [
                          const Icon(Icons.support_agent,
                              color: Colors.blue, size: 20),
                          const SizedBox(width: 8),
                          Text(lang.translate('receptionist')),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'pharmacy',
                      child: Row(
                        children: [
                          const Icon(Icons.local_pharmacy,
                              color: Color(0xFF4CAF50), size: 20),
                          const SizedBox(width: 8),
                          Text(lang.translate('pharmacist')),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'laborant',
                      child: Row(
                        children: [
                          const Icon(Icons.science,
                              color: Color(0xFF9C27B0), size: 20),
                          const SizedBox(width: 8),
                          Text(lang.translate('laborant')),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (v) => setDialogState(() => selectedRole = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(lang.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                // Validatsiya
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(lang.translate('name_required'))),
                  );
                  return;
                }
                if (!emailController.text.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(lang.translate('invalid_email'))),
                  );
                  return;
                }
                if (passwordController.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(lang.translate('password_min_length'))),
                  );
                  return;
                }

                setDialogState(() => isLoading = true);

                try {
                  // Firebase Auth da user yaratish
                  UserCredential userCredential = await FirebaseAuth
                      .instance
                      .createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text,
                  );

                  // Firestore ga saqlash
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(userCredential.user!.uid)
                      .set({
                    'name': nameController.text.trim(),
                    'email': emailController.text.trim(),
                    'role': selectedRole,
                    'createdAt': FieldValue.serverTimestamp(),
                    'createdBy': FirebaseAuth.instance.currentUser?.uid,
                  });

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(lang.translate('staff_added_success')),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } on FirebaseAuthException catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.message ?? lang.translate('error')),
                      backgroundColor: Colors.red,
                    ),
                  );
                } finally {
                  setDialogState(() => isLoading = false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              child: isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Text(lang.translate('add')),
            ),
          ],
        ),
      ),
    );
  }

  // Xodimni tahrirlash dialogi
  void _showEditStaffDialog(String id, Map<String, dynamic> data, LanguageProvider lang) {
    final nameController = TextEditingController(text: data['name']);
    String selectedRole = data['role'] ?? 'doctor';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.edit, color: Color(0xFF1E88E5)),
              const SizedBox(width: 12),
              Text(lang.translate('edit_staff')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: lang.translate('name'),
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: InputDecoration(
                  labelText: lang.translate('role'),
                  prefixIcon: const Icon(Icons.badge),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'doctor',
                    child: Row(
                      children: [
                        const Icon(Icons.medical_services,
                            color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Text(lang.translate('doctor')),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'receptionist',
                    child: Row(
                      children: [
                        const Icon(Icons.support_agent,
                            color: Colors.blue, size: 20),
                        const SizedBox(width: 8),
                        Text(lang.translate('receptionist')),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'pharmacy',
                    child: Row(
                      children: [
                        const Icon(Icons.local_pharmacy,
                            color: Color(0xFF4CAF50), size: 20),
                        const SizedBox(width: 8),
                        Text(lang.translate('pharmacist')),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'laborant',
                    child: Row(
                      children: [
                        const Icon(Icons.science,
                            color: Color(0xFF9C27B0), size: 20),
                        const SizedBox(width: 8),
                        Text(lang.translate('laborant')),
                      ],
                    ),
                  ),
                ],
                onChanged: (v) => setDialogState(() => selectedRole = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(lang.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(lang.translate('name_required'))),
                  );
                  return;
                }

                setDialogState(() => isLoading = true);

                try {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(id)
                      .update({
                    'name': nameController.text.trim(),
                    'role': selectedRole,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(lang.translate('staff_updated_success')),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(lang.translate('error')),
                      backgroundColor: Colors.red,
                    ),
                  );
                } finally {
                  setDialogState(() => isLoading = false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              child: isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Text(lang.translate('save')),
            ),
          ],
        ),
      ),
    );
  }

  // Xodimni o'chirish dialogi
  void _showDeleteStaffDialog(String id, String name, LanguageProvider lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red),
            const SizedBox(width: 12),
            Text(lang.translate('delete_staff')),
          ],
        ),
        content: Text(
          '${lang.translate('delete_staff_confirm')} "$name"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(lang.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Faqat Firestore dan o'chirish
                // Firebase Auth dan o'chirish uchun admin SDK kerak
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(id)
                    .delete();

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(lang.translate('staff_deleted_success')),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(lang.translate('error')),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(lang.translate('delete')),
          ),
        ],
      ),
    );
  }

  // Shifokor batafsil statistikasi dialogi
  void _showDoctorDetailDialog(String doctorId, Map<String, dynamic> doctorData, LanguageProvider lang) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E88E5),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.medical_services, color: Color(0xFF1E88E5)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctorData['name'] ?? 'Doctor',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            doctorData['email'] ?? '',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Statistika content
              Flexible(
                child: FutureBuilder<Map<String, dynamic>>(
                  future: _getDetailedDoctorStats(doctorId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              '${lang.translate('error')}: ${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(lang.translate('no_data') ?? 'Ma\'lumot yo\'q'),
                      );
                    }

                    final stats = snapshot.data!;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Asosiy statistika kartlari
                          Row(
                            children: [
                              Expanded(
                                child: _buildMiniStatCard(
                                  lang.translate('total_patients'),
                                  stats['totalPatients'].toString(),
                                  Icons.people,
                                  Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMiniStatCard(
                                  lang.translate('total_revenue'),
                                  _formatMoney(stats['totalRevenue']),
                                  Icons.attach_money,
                                  Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildMiniStatCard(
                                  lang.translate('completed'),
                                  stats['completedPatients'].toString(),
                                  Icons.check_circle,
                                  Colors.teal,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMiniStatCard(
                                  lang.translate('waiting'),
                                  stats['waitingPatients'].toString(),
                                  Icons.hourglass_empty,
                                  Colors.orange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildMiniStatCard(
                                  lang.translate('paid'),
                                  stats['paidPatients'].toString(),
                                  Icons.payment,
                                  Colors.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildMiniStatCard(
                                  lang.translate('unpaid'),
                                  stats['unpaidPatients'].toString(),
                                  Icons.money_off,
                                  Colors.red,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 12),

                          // Davr bo'yicha statistika
                          Text(
                            lang.translate('period_statistics'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Bugun
                          _buildPeriodStatRow(
                            lang.translate('today'),
                            stats['todayPatients'] ?? 0,
                            stats['todayRevenue'] ?? 0.0,
                            Colors.blue,
                          ),
                          const SizedBox(height: 8),

                          // Bu hafta
                          _buildPeriodStatRow(
                            lang.translate('this_week'),
                            stats['weekPatients'] ?? 0,
                            stats['weekRevenue'] ?? 0.0,
                            Colors.purple,
                          ),
                          const SizedBox(height: 8),

                          // Bu oy
                          _buildPeriodStatRow(
                            lang.translate('this_month'),
                            stats['monthPatients'] ?? 0,
                            stats['monthRevenue'] ?? 0.0,
                            Colors.orange,
                          ),

                          const SizedBox(height: 20),

                          // So'nggi bemorlar
                          if ((stats['recentPatients'] as List).isNotEmpty) ...[
                            const Divider(),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(
                                  lang.translate('recent_patients'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...(stats['recentPatients'] as List).map((patient) {
                              return _buildPatientMiniItem(patient, lang);
                            }),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodStatRow(String period, int patients, double revenue, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  period,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '$patients bemor',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatMoney(revenue),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientMiniItem(Map<String, dynamic> patient, LanguageProvider lang) {
    final name = patient['name'] ?? 'Unknown';
    final surname = patient['surname'] ?? '';
    final fullName = surname.isNotEmpty ? '$name $surname' : name;
    final status = patient['status'] ?? 'waiting';
    final isPaid = patient['isPaid'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: status == 'completed'
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            child: Icon(
              status == 'completed' ? Icons.check : Icons.hourglass_empty,
              color: status == 'completed' ? Colors.green : Colors.orange,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fullName,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isPaid
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              isPaid ? lang.translate('paid') : lang.translate('unpaid'),
              style: TextStyle(
                fontSize: 10,
                color: isPaid ? Colors.green : Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Shifokor uchun batafsil statistika olish
  Future<Map<String, dynamic>> _getDetailedDoctorStats(String doctorId) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    // Barcha bemorlarni olish
    final allPatientsSnapshot = await FirebaseFirestore.instance
        .collection('patients')
        .where('doctorId', isEqualTo: doctorId)
        .get();

    int totalPatients = allPatientsSnapshot.size;
    double totalRevenue = 0.0;
    int completedPatients = 0;
    int waitingPatients = 0;
    int paidPatients = 0;
    int unpaidPatients = 0;

    int todayPatients = 0;
    double todayRevenue = 0.0;
    int weekPatients = 0;
    double weekRevenue = 0.0;
    int monthPatients = 0;
    double monthRevenue = 0.0;

    List<Map<String, dynamic>> recentPatients = [];

    // Bemorlarni vaqt bo'yicha saralash
    List<QueryDocumentSnapshot> sortedDocs = List.from(allPatientsSnapshot.docs);
    sortedDocs.sort((a, b) {
      final aTime = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
      final bTime = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });

    for (var doc in allPatientsSnapshot.docs) {
      final data = doc.data();
      final price = (data['price'] ?? 0.0) as num;
      final isPaid = data['isPaid'] ?? false;
      final status = data['status'] ?? 'waiting';
      final createdAt = data['createdAt'] as Timestamp?;

      // Status bo'yicha
      if (status == 'completed') {
        completedPatients++;
      } else {
        waitingPatients++;
      }

      // To'lov bo'yicha
      if (isPaid) {
        totalRevenue += price.toDouble();
        paidPatients++;
      } else {
        unpaidPatients++;
      }

      // Davr bo'yicha
      if (createdAt != null) {
        final date = createdAt.toDate();

        // Bugun
        if (date.isAfter(todayStart) || date.isAtSameMomentAs(todayStart)) {
          todayPatients++;
          if (isPaid) todayRevenue += price.toDouble();
        }

        // Bu hafta
        if (date.isAfter(DateTime(weekStart.year, weekStart.month, weekStart.day))) {
          weekPatients++;
          if (isPaid) weekRevenue += price.toDouble();
        }

        // Bu oy
        if (date.isAfter(monthStart) || date.isAtSameMomentAs(monthStart)) {
          monthPatients++;
          if (isPaid) monthRevenue += price.toDouble();
        }
      }
    }

    // So'nggi 5 ta bemor - saralangan ro'yxatdan olish
    recentPatients = sortedDocs
        .take(5)
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList();

    return {
      'totalPatients': totalPatients,
      'totalRevenue': totalRevenue,
      'completedPatients': completedPatients,
      'waitingPatients': waitingPatients,
      'paidPatients': paidPatients,
      'unpaidPatients': unpaidPatients,
      'todayPatients': todayPatients,
      'todayRevenue': todayRevenue,
      'weekPatients': weekPatients,
      'weekRevenue': weekRevenue,
      'monthPatients': monthPatients,
      'monthRevenue': monthRevenue,
      'recentPatients': recentPatients,
    };
  }

  // STATISTIKA SAHIFASI
  Widget _buildStatisticsPage(LanguageProvider lang) {
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodSelector(lang),
            const SizedBox(height: 24),
            _buildMainStats(lang),
            const SizedBox(height: 24),
            _buildDoctorStats(lang),
            const SizedBox(height: 24),
            _buildRecentPatients(lang),
          ],
        ),
      ),
    );
  }

  // BEMORLAR SAHIFASI
  Widget _buildPatientsPage(LanguageProvider lang) {
    return Column(
      children: [
        // Filter tabs
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildFilterTab(
                    lang.translate('all'), null, Icons.list, lang),
              ),
              Expanded(
                child: _buildFilterTab(lang.translate('waiting'), 'waiting',
                    Icons.hourglass_empty, lang),
              ),
              Expanded(
                child: _buildFilterTab(lang.translate('completed'), 'completed',
                    Icons.check_circle, lang),
              ),
            ],
          ),
        ),

        // Bemorlar ro'yxati
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _selectedPatientFilter == null
                ? FirebaseFirestore.instance.collection('patients').snapshots()
                : FirebaseFirestore.instance
                .collection('patients')
                .where('status', isEqualTo: _selectedPatientFilter)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        lang.translate('patients_not_found'),
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              final patients = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: patients.length,
                itemBuilder: (context, index) {
                  final patient = patients[index];
                  final data = patient.data() as Map<String, dynamic>;
                  return _buildPatientListItem(patient.id, data, lang);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTab(
      String title, String? filter, IconData icon, LanguageProvider lang) {
    final isSelected = _selectedPatientFilter == filter;
    return GestureDetector(
      onTap: () => setState(() => _selectedPatientFilter = filter),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E88E5) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.grey,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientListItem(
      String id, Map<String, dynamic> data, LanguageProvider lang) {
    final name = data['name'] ?? 'Unknown';
    final surname = data['surname'] ?? '';
    final fullName = surname.isNotEmpty ? '$name $surname' : name;
    final isPaid = data['isPaid'] ?? false;
    final price = data['price'] ?? 0.0;
    final status = data['status'] ?? 'waiting';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: status == 'completed'
              ? Colors.green.withOpacity(0.1)
              : Colors.orange.withOpacity(0.1),
          child: Icon(
            status == 'completed' ? Icons.check : Icons.hourglass_empty,
            color: status == 'completed' ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isPaid
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isPaid ? lang.translate('paid') : lang.translate('unpaid'),
                style: TextStyle(
                  fontSize: 11,
                  color: isPaid ? Colors.green : Colors.red,
                ),
              ),
            ),
          ],
        ),
        trailing: Text(
          _formatMoney(price),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isPaid ? Colors.green : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(LanguageProvider lang) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPeriodButton('today', lang.translate('today'), lang),
          ),
          Expanded(
            child: _buildPeriodButton('week', lang.translate('week'), lang),
          ),
          Expanded(
            child: _buildPeriodButton('month', lang.translate('month'), lang),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String period, String title, LanguageProvider lang) {
    final isSelected = _selectedPeriod == period;
    return GestureDetector(
      onTap: () => setState(() => _selectedPeriod = period),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E88E5) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildMainStats(LanguageProvider lang) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getStatistics(_selectedPeriod),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getPeriodTitle(_selectedPeriod, lang),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    lang.translate('total_patients'),
                    stats['totalPatients'].toString(),
                    Icons.people,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    lang.translate('total_revenue'),
                    _formatMoney(stats['totalRevenue']),
                    Icons.attach_money,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    lang.translate('paid'),
                    stats['paidPatients'].toString(),
                    Icons.check_circle,
                    Colors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    lang.translate('unpaid'),
                    stats['unpaidPatients'].toString(),
                    Icons.cancel,
                    Colors.red,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorStats(LanguageProvider lang) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'doctor')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox();
        }

        final doctors = snapshot.data!.docs;

        if (doctors.isEmpty) {
          return const SizedBox();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.translate('doctor_statistics'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...doctors.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return FutureBuilder<Map<String, dynamic>>(
                future: _getDoctorDetailedPreview(doc.id),
                builder: (context, statsSnapshot) {
                  final stats = statsSnapshot.data ?? {};
                  final totalPatients = stats['totalPatients'] ?? 0;
                  final waitingPatients = stats['waitingPatients'] ?? 0;
                  final completedPatients = stats['completedPatients'] ?? 0;
                  final revenue = stats['revenue'] ?? 0.0;

                  return GestureDetector(
                    onTap: () => _showDoctorDetailDialog(doc.id, data, lang),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.green.withOpacity(0.1),
                                child: const Icon(Icons.medical_services,
                                    color: Colors.green),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data['name'] ?? 'Doctor',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      '$totalPatients ${lang.translate('patients').toLowerCase()}',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _formatMoney(revenue),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.chevron_right, color: Colors.grey[400]),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Qo'shimcha statistika
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.hourglass_empty,
                                          size: 16, color: Colors.orange[700]),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$waitingPatients',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange[700],
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        lang.translate('waiting'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.orange[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle,
                                          size: 16, color: Colors.green[700]),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$completedPatients',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        lang.translate('completed'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildRecentPatients(LanguageProvider lang) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.translate('recent_patients'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('patients')
                .orderBy('createdAt', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      lang.translate('patients_not_found'),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                );
              }

              return Column(
                children: snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return _buildRecentPatientItem(data, lang);
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecentPatientItem(
      Map<String, dynamic> data, LanguageProvider lang) {
    final name = data['name'] ?? 'Unknown';
    final surname = data['surname'] ?? '';
    final fullName = surname.isNotEmpty ? '$name $surname' : name;
    final isPaid = data['isPaid'] ?? false;
    final price = data['price'] ?? 0.0;
    final status = data['status'] ?? 'waiting';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: status == 'completed'
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            child: Icon(
              status == 'completed' ? Icons.check : Icons.hourglass_empty,
              color: status == 'completed' ? Colors.green : Colors.orange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isPaid ? lang.translate('paid') : lang.translate('unpaid'),
                    style: TextStyle(
                      fontSize: 10,
                      color: isPaid ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatMoney(price),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isPaid ? Colors.green : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  String _getPeriodTitle(String period, LanguageProvider lang) {
    switch (period) {
      case 'today':
        return lang.translate('today_stats');
      case 'week':
        return lang.translate('week_stats');
      case 'month':
        return lang.translate('month_stats');
      default:
        return lang.translate('statistics');
    }
  }

  String _formatMoney(dynamic amount) {
    final number = amount is double ? amount : (amount as num).toDouble();
    final formatter = number.toStringAsFixed(0);
    final parts = <String>[];
    var str = formatter;

    while (str.length > 3) {
      parts.insert(0, str.substring(str.length - 3));
      str = str.substring(0, str.length - 3);
    }
    if (str.isNotEmpty) {
      parts.insert(0, str);
    }

    return '${parts.join(',')} so\'m';
  }

  Future<Map<String, dynamic>> _getStatistics(String period) async {
    Query query = FirebaseFirestore.instance.collection('patients');

    final now = DateTime.now();
    DateTime? startDate;

    switch (period) {
      case 'today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'week':
        final weekday = now.weekday;
        final start = now.subtract(Duration(days: weekday - 1));
        startDate = DateTime(start.year, start.month, start.day);
        break;
      case 'month':
        startDate = DateTime(now.year, now.month, 1);
        break;
    }

    if (startDate != null) {
      query = query.where('createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }

    final snapshot = await query.get();

    int totalPatients = snapshot.size;
    double totalRevenue = 0.0;
    int paidPatients = 0;
    int unpaidPatients = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final price = (data['price'] ?? 0.0) as num;
      final isPaid = data['isPaid'] ?? false;

      if (isPaid) {
        totalRevenue += price.toDouble();
        paidPatients++;
      } else {
        unpaidPatients++;
      }
    }

    return {
      'totalPatients': totalPatients,
      'totalRevenue': totalRevenue,
      'paidPatients': paidPatients,
      'unpaidPatients': unpaidPatients,
    };
  }

  Future<Map<String, dynamic>> _getDoctorStats(
      String doctorId, String period) async {
    Query query = FirebaseFirestore.instance
        .collection('patients')
        .where('doctorId', isEqualTo: doctorId);

    final now = DateTime.now();
    DateTime? startDate;

    switch (period) {
      case 'today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'week':
        final weekday = now.weekday;
        final start = now.subtract(Duration(days: weekday - 1));
        startDate = DateTime(start.year, start.month, start.day);
        break;
      case 'month':
        startDate = DateTime(now.year, now.month, 1);
        break;
    }

    if (startDate != null) {
      query = query.where('createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
    }

    final snapshot = await query.get();

    int patientCount = snapshot.size;
    double revenue = 0.0;

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final isPaid = data['isPaid'] ?? false;

      if (isPaid) {
        final price = (data['price'] ?? 0.0) as num;
        revenue += price.toDouble();
      }
    }

    return {
      'patientCount': patientCount,
      'revenue': revenue,
    };
  }

  // Shifokor uchun preview statistikasi (kartada ko'rsatish uchun)
  Future<Map<String, dynamic>> _getDoctorDetailedPreview(String doctorId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('patients')
        .where('doctorId', isEqualTo: doctorId)
        .get();

    int totalPatients = snapshot.size;
    int waitingPatients = 0;
    int completedPatients = 0;
    double revenue = 0.0;

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final status = data['status'] ?? 'waiting';
      final isPaid = data['isPaid'] ?? false;
      final price = (data['price'] ?? 0.0) as num;

      if (status == 'completed') {
        completedPatients++;
      } else {
        waitingPatients++;
      }

      if (isPaid) {
        revenue += price.toDouble();
      }
    }

    return {
      'totalPatients': totalPatients,
      'waitingPatients': waitingPatients,
      'completedPatients': completedPatients,
      'revenue': revenue,
    };
  }
}
