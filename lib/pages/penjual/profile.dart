import 'package:fe/pages/penjual/historyReport.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/api.dart';
import '../auth/login.dart';

class ProfilePenjual extends StatefulWidget {
  const ProfilePenjual({super.key});

  @override
  State<ProfilePenjual> createState() => _ProfilePenjualState();
}

class _ProfilePenjualState extends State<ProfilePenjual> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color lightBlue = Color(0xFFD6E9ED);
  static const Color softBg = Color(0xFFFAF9F8);
  static const Color textGrey = Color(0xFF9E9E9E);

  Map<String, dynamic>? userData;
  bool isLoading = true;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final response = await ApiServices.get('/user/profile');

      if (mounted) {
        setState(() {
          userData = response['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      final localData = await ApiServices.getUserData();

      if (mounted) {
        setState(() {
          userData = localData;
          isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshProfile() async {
    try {
      final response = await ApiServices.get('/user/profile');

      if (mounted) {
        setState(() {
          userData = response['data'];
        });
      }
    } catch (e) {
      await _loadUserData();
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

      setState(() => isUpdating = true);

      await ApiServices.updateProfile(
        imageFile: pickedFile,
      );

      await _refreshProfile();

      if (!mounted) return;

      setState(() => isUpdating = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo updated successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isUpdating = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update photo: $e'),
        ),
      );
    }
  }

  void _showEditDialog() {
    final usernameController = TextEditingController(
      text: userData?['username']?.toString() ?? '',
    );

    final emailController = TextEditingController(
      text: userData?['email']?.toString() ?? '',
    );

    final phoneController = TextEditingController(
      text: userData?['phone']?.toString() ?? '',
    );

    final addressController = TextEditingController(
      text: userData?['address']?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Edit Profile',
                style: TextStyle(
                  color: cocoaRose,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildEditField(
                      usernameController,
                      'Username',
                      Icons.person_outline,
                    ),
                    const SizedBox(height: 15),
                    _buildEditField(
                      emailController,
                      'Email',
                      Icons.email_outlined,
                    ),
                    const SizedBox(height: 15),
                    _buildEditField(
                      phoneController,
                      'Phone',
                      Icons.phone_outlined,
                    ),
                    const SizedBox(height: 15),
                    _buildEditField(
                      addressController,
                      'Address',
                      Icons.location_on_outlined,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isUpdating
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: textGrey),
                  ),
                ),
                ElevatedButton(
                  onPressed: isUpdating
                      ? null
                      : () async {
                          if (usernameController.text.trim().isEmpty ||
                              emailController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Username and email cannot be empty',
                                ),
                              ),
                            );
                            return;
                          }

                          setState(() => isUpdating = true);
                          setDialogState(() {});

                          try {
                            await ApiServices.updateProfile(
                              username: usernameController.text.trim(),
                              email: emailController.text.trim(),
                              phone: phoneController.text.trim(),
                              address: addressController.text.trim(),
                            );

                            await _refreshProfile();

                            if (!mounted) return;

                            setState(() => isUpdating = false);

                            Navigator.pop(dialogContext);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Profile updated successfully',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;

                            setState(() => isUpdating = false);
                            setDialogState(() {});

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to update profile: $e',
                                ),
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cocoaRose,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isUpdating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildEditField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: cocoaRose),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cocoaRose),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: textGrey.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: cocoaRose,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Batal',
              style: TextStyle(color: textGrey),
            ),
          ),
          TextButton(
            onPressed: () async {
              await ApiServices.logout();

              if (!mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPage(),
                ),
                (route) => false,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: softBg,
        body: Center(
          child: CircularProgressIndicator(
            color: cocoaRose,
          ),
        ),
      );
    }

    final username = userData?['username']?.toString() ?? 'Penjual';
    final email = userData?['email']?.toString() ?? '-';
    final phone = userData?['phone']?.toString() ?? '-';
    final address = userData?['address']?.toString() ?? '-';
    final role = userData?['role']?.toString() ?? 'Penjual';
    final imageUrl = userData?['imageUrl']?.toString() ?? '';

    return Scaffold(
      backgroundColor: softBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(
                username,
                email,
                imageUrl,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 30, 25, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Account Information',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: cocoaRose,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildAccountInfoCard(
                      username,
                      email,
                      role,
                      phone,
                      address,
                    ),
                    const SizedBox(height: 24),
                    _buildActionButton(
                      icon: Icons.shopping_bag_outlined,
                      title: 'My Orders',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('My Orders belum dibuat.'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.assignment_outlined,
                      title: 'Report History',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RiwayatReportPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      icon: Icons.logout,
                      title: 'Logout',
                      onTap: _handleLogout,
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    String username,
    String email,
    String imageUrl,
  ) {
    return Container(
      width: double.infinity,
      // PERUBAHAN ADA DI SINI: 
      // Padding atas diubah dari 5 menjadi 35 agar tidak terlalu mepet ke atas
      padding: const EdgeInsets.fromLTRB(20, 35, 20, 32),
      decoration: const BoxDecoration(
        color: cocoaRose,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: isUpdating ? null : _changePhoto,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 43,
                  backgroundColor: lightBlue,
                  backgroundImage: imageUrl.isNotEmpty
                      ? NetworkImage(imageUrl)
                      : null,
                  child: imageUrl.isEmpty
                      ? const Icon(
                          Icons.person,
                          size: 48,
                          color: cocoaRose,
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: cocoaRose,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            username,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            email,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountInfoCard(
    String username,
    String email,
    String role,
    String phone,
    String address,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Personal Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: cocoaRose,
                ),
              ),
              GestureDetector(
                onTap: isUpdating ? null : _showEditDialog,
                child: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: cocoaRose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildInfoRow(
            Icons.person_outline,
            'Username',
            username,
          ),
          _buildInfoDivider(),
          _buildInfoRow(
            Icons.email_outlined,
            'Email',
            email,
          ),
          _buildInfoDivider(),
          _buildInfoRow(
            Icons.badge_outlined,
            'Role',
            role,
          ),
          _buildInfoDivider(),
          _buildInfoRow(
            Icons.phone_outlined,
            'Phone',
            phone,
          ),
          _buildInfoDivider(),
          _buildInfoRow(
            Icons.location_on_outlined,
            'Address',
            address,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 13),
      child: Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFEEEEEE),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 20,
          color: cocoaRose,
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: textGrey,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: cocoaRose,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}