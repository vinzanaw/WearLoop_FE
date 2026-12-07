import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/api.dart';
import '../auth/login.dart';

class ProfileAdmin extends StatefulWidget {
  const ProfileAdmin({super.key});

  @override
  State<ProfileAdmin> createState() => _ProfileAdminState();
}

class _ProfileAdminState extends State<ProfileAdmin> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color bgColor = Color(0xFFF8F9FA);

  Map<String, dynamic>? adminData;
  bool isLoading = true;
  bool isChangingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiServices.get('/user/profile');
      if (!mounted) return;
      setState(() {
        adminData = Map<String, dynamic>.from(response['data'] ?? {});
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil profil: $e')),
      );
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final parsedDate = DateTime.parse(date.toString());
      return '${parsedDate.day.toString().padLeft(2, '0')}-'
          '${parsedDate.month.toString().padLeft(2, '0')}-'
          '${parsedDate.year}';
    } catch (e) {
      return '-';
    }
  }

  Future<void> _changePhoto() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      setState(() => isChangingPhoto = true);
      await ApiServices.updateProfile(imageFile: pickedFile);
      await _loadProfile();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diganti')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengganti foto: $e')),
      );
    } finally {
      if (mounted) setState(() => isChangingPhoto = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal', style: TextStyle(color: cocoaRose)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: cocoaRose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ApiServices.logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: CircularProgressIndicator(color: cocoaRose),
        ),
      );
    }

    final profile = adminData ?? {};
    final imageUrl = profile['imageUrl']?.toString() ?? '';

    return Scaffold(
      backgroundColor: bgColor,
      body: RefreshIndicator(
        color: cocoaRose,
        onRefresh: _loadProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(profile, imageUrl),
              const SizedBox(height: 25),
              
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Informasi Akun',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _profileRow(Icons.person_outline, 'Username', profile['username']),
                    const Divider(height: 25),
                    _profileRow(Icons.email_outlined, 'Email', profile['email']),
                    const Divider(height: 25),
                    _profileRow(Icons.admin_panel_settings_outlined, 'Role', profile['role']),
                    const Divider(height: 25),
                    _profileRow(Icons.calendar_today_outlined, 'Bergabung', _formatDate(profile['createdAt'])),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cocoaRose,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> profile, String imageUrl) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: cocoaRose,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.only(top: 50, bottom: 30),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: winterMist,
                backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                child: imageUrl.isEmpty
                    ? const Icon(Icons.person, size: 60, color: cocoaRose)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: isChangingPhoto ? null : _changePhoto,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: isChangingPhoto
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cocoaRose,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_outlined,
                            size: 18,
                            color: cocoaRose,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            profile['username']?.toString() ?? 'Admin',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile['email']?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }


  Widget _profileRow(IconData icon, String title, dynamic value) {
    return Row(
      children: [
        Icon(icon, color: cocoaRose, size: 21),
        const SizedBox(width: 12),
        
        SizedBox(
          width: 85, 
          child: Text(
            title, 
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        
        Expanded(
          child: Text(
            value?.toString() ?? '-',
            textAlign: TextAlign.end,
            maxLines: 1, 
            overflow: TextOverflow.ellipsis, 
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}