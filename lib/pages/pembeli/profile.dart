import 'package:fe/pages/pembeli/historyReport.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/api.dart';
import '../auth/login.dart';

class ProfilePembeli extends StatefulWidget {
  final Future<void> Function()? onProfileUpdated;

  const ProfilePembeli({
    super.key,
    this.onProfileUpdated,
  });

  @override
  State<ProfilePembeli> createState() => _ProfilePembeliState();
}

class _ProfilePembeliState extends State<ProfilePembeli> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color creamyOat = Color(0xFFF9E7C7);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color backgroundColor = Color(0xFFF7F6F5);

  Map<String, dynamic> userData = {};
  bool isLoading = true;
  bool isChangingPhoto = false;
  bool isSaving = false;

  @override 
  void initState() {
    super.initState();
    _loadUserData();
  }

  String _getText(List<String> keys, {String fallback = '-'}) {
    for (final key in keys) {
      final value = userData[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return fallback;
  }

  Future<Map<String, dynamic>> _fetchProfile() async {
    final response = await ApiServices.get('/user/profile');
    final data = response['data'];

    if (data is Map) {
      return Map<String, dynamic>.from(
        data['user'] is Map ? data['user'] : data,
      );
    }

    return {};
  }

  Future<void> _loadUserData() async {
    try {
      final data = await _fetchProfile();

      if (!mounted) return;

      setState(() {
        userData = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage('Failed to load profile: $e', false);
    }
  }

  Future<void> _refreshProfile() async {
    try {
      final data = await _fetchProfile();

      if (!mounted) return;

      setState(() {
        userData = data;
      });

      if (widget.onProfileUpdated != null) {
        await widget.onProfileUpdated!();
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Failed to refresh profile: $e', false);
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
      await _refreshProfile();

      if (!mounted) return;
      _showMessage('Profile photo updated successfully', true);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Failed to update photo: $e', false);
    } finally {
      if (mounted) {
        setState(() => isChangingPhoto = false);
      }
    }
  }

  void _showEditDialog() {
    final usernameController = TextEditingController(
      text: _getText(['username'], fallback: ''),
    );
    final emailController = TextEditingController(
      text: _getText(['email'], fallback: ''),
    );
    final phoneController = TextEditingController(
      text: _getText(['phone', 'phoneNumber'], fallback: ''),
    );
    final addressController = TextEditingController(
      text: _getText(['address', 'shippingAddress'], fallback: ''),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Edit Account Information',
                style: TextStyle(
                  color: cocoaRose,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildEditField(usernameController, 'Username'),
                    const SizedBox(height: 12),
                    _buildEditField(
                      emailController,
                      'Email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _buildEditField(
                      phoneController,
                      'Phone',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildEditField(
                      addressController,
                      'Address',
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cocoaRose,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDialogState(() => isSaving = true);

                          try {
                            await ApiServices.updateProfile(
                              username: usernameController.text.trim(),
                              email: emailController.text.trim(),
                              phone: phoneController.text.trim(),
                              address: addressController.text.trim(),
                            );

                            if (!mounted) return;

                            setState(() {
                              userData = {
                                ...userData,
                                'username': usernameController.text.trim(),
                                'email': emailController.text.trim(),
                                'phone': phoneController.text.trim(),
                                'address': addressController.text.trim(),
                              };
                            });

                            Navigator.pop(dialogContext);

                            await _refreshProfile();

                            if (!mounted) return;
                            _showMessage(
                              'Profile updated successfully',
                              true,
                            );
                          } catch (e) {
                            setDialogState(() => isSaving = false);

                            if (!mounted) return;
                            _showMessage(
                              'Failed to update profile: $e',
                              false,
                            );
                          } finally {
                            usernameController.dispose();
                            emailController.dispose();
                            phoneController.dispose();
                            addressController.dispose();
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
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
    String label, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: cocoaRose),
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: cocoaRose,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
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

  void _showMessage(String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: cocoaRose),
      );
    }

    final username = _getText(['username'], fallback: 'Buyer');
    final email = _getText(['email']);
    final role = _getText(['role'], fallback: 'Pembeli');
    final phone = _getText(['phone', 'phoneNumber']);
    final address = _getText(['address', 'shippingAddress']);
    final imageUrl = _getText(
      ['imageUrl', 'profileImage', 'image'],
      fallback: '',
    );

    return Container(
      color: backgroundColor,
      child: RefreshIndicator(
        color: cocoaRose,
        onRefresh: _refreshProfile,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 30),
          children: [
            _buildHeader(username, email, imageUrl),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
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
                  const SizedBox(height: 15),
                  _buildAccountCard(
                    username,
                    email,
                    role,
                    phone,
                    address,
                  ),
                  const SizedBox(height: 22),
                  _buildReportButton(),
                  const SizedBox(height: 12),
                  _buildLogoutButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    String username,
    String email,
    String imageUrl,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 32),
      decoration: const BoxDecoration(
        color: cocoaRose,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                key: ValueKey(imageUrl),
                radius: 55,
                backgroundColor: creamyOat,
                backgroundImage:
                    imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                child: imageUrl.isEmpty
                    ? const Icon(
                        Icons.person,
                        size: 60,
                        color: cocoaRose,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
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
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: cocoaRose,
                            ),
                          )
                        : const Icon(
                            Icons.edit,
                            size: 18,
                            color: cocoaRose,
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Text(
            username,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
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

  Widget _buildAccountCard(
    String username,
    String email,
    String role,
    String phone,
    String address,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: cocoaRose.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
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
              IconButton(
                onPressed: _showEditDialog,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: cocoaRose,
                  size: 20,
                ),
              ),
            ],
          ),
          _buildInfoRow(Icons.person_outline, 'Username', username),
          _buildDivider(),
          _buildInfoRow(Icons.mail_outline, 'Email', email),
          _buildDivider(),
          _buildInfoRow(Icons.badge_outlined, 'Role', role),
          _buildDivider(),
          _buildInfoRow(Icons.phone_outlined, 'Phone', phone),
          _buildDivider(),
          _buildInfoRow(Icons.location_on_outlined, 'Address', address),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Icon(icon, size: 21, color: cocoaRose),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: cocoaRose.withOpacity(0.12),
    );
  }

  Widget _buildReportButton() {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RiwayatReportPage(),
            ),
          );
        },
        icon: const Icon(Icons.assignment_outlined, size: 19),
        label: const Text(
          'Report History',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: cocoaRose,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(Icons.logout, size: 19),
        label: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: cocoaRose,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }
}
