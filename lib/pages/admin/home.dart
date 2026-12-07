import 'package:fe/pages/admin/profile.dart';
import 'package:fe/pages/admin/tampilanTokoPen.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import '../../service/api.dart';

class HomeAdmin extends StatefulWidget {
  const HomeAdmin({super.key});

  @override
  State<HomeAdmin> createState() => _HomeAdminState();
}

class _HomeAdminState extends State<HomeAdmin> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color creamyOat = Color(0xFFF9E7C7);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);

  int selectedIndex = 0;
  bool isLoading = true;

  List<dynamic> users = [];
  List<dynamic> reports = [];
  Map<String, dynamic> adminProfile = {};

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Map<String, dynamic> _getDataMap(dynamic response) {
    if (response is Map && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data']);
    }
    return {};
  }

  List<dynamic> _getDataList(dynamic response) {
    if (response is Map && response['data'] is List) {
      return List<dynamic>.from(response['data']);
    }
    return [];
  }

  Future<void> _loadDashboard() async {
    if (mounted) setState(() => isLoading = true);

    await Future.wait([
      _loadUsers(),
      _loadReports(),
      _loadAdminProfile(),
    ]);

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _loadAdminProfile() async {
    try {
      final response = await ApiServices.get('/user/profile');
      final data = _getDataMap(response);

      if (!mounted) return;

      setState(() {
        adminProfile = data;
      });
    } catch (e) {
      debugPrint('Gagal mengambil profil admin: $e');
    }
  }

  Future<void> _loadUsers() async {
    try {
      final response = await ApiServices.get('/admin/users');
      users = _getDataList(response);
    } catch (e) {
      users = [];
      debugPrint('Gagal mengambil users: $e');
    }
  }

  Future<void> _loadReports() async {
    try {
      final response = await ApiServices.get('/reports');
      reports = _getDataList(response);
    } catch (e) {
      reports = [];
      debugPrint('Gagal mengambil reports: $e');
    }
  }

  int _countRole(String role) {
    return users.where((user) {
      return user is Map && user['role'] == role;
    }).length;
  }

  int get _countBlocked {
    return users.where((user) {
      return user is Map && user['status'] == 'Diblokir';
    }).length;
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';

    try {
      final parsed = DateTime.parse(date.toString());
      return '${parsed.day.toString().padLeft(2, '0')}/'
          '${parsed.month.toString().padLeft(2, '0')}/'
          '${parsed.year}';
    } catch (e) {
      return '-';
    }
  }

  String _translateStatus(dynamic status) {
    switch (status) {
      case 'Diblokir':
        return 'Blocked';
      case 'Aktif':
        return 'Active';
      case 'Menunggu':
        return 'Pending';
      case 'Selesai':
        return 'Resolved';
      default:
        return status?.toString() ?? '-';
    }
  }

  Future<void> _changeUserStatus(dynamic user) async {
    if (user is! Map) return;

    final isBlocked = user['status'] == 'Diblokir';
    final id = user['id'];

    try {
      if (isBlocked) {
        await ApiServices.patch('/admin/users/$id/activate', {});
      } else {
        await ApiServices.patch('/admin/users/$id/suspend', {});
      }

      await _loadUsers();

      if (!mounted) return;

      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBlocked
                ? 'Account successfully activated'
                : 'Account successfully blocked',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update account: $e')),
      );
    }
  }

  Widget _detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 85,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          const Text(': '),
          Expanded(child: Text(value?.toString() ?? '-')),
        ],
      ),
    );
  }

  Future<void> _showUserDetail(dynamic user) async {
    if (user is! Map) return;

    try {
      final response = await ApiServices.get(
        '/admin/users/${user['id']}',
      );

      final detail = _getDataMap(response);
      final account = detail['user'] is Map
          ? Map<String, dynamic>.from(detail['user'])
          : <String, dynamic>{};
      final products = detail['products'] is List
          ? List<dynamic>.from(detail['products'])
          : <dynamic>[];

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Account Details'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: winterMist,
                      backgroundImage: account['imageUrl'] != null &&
                              account['imageUrl'].toString().isNotEmpty
                          ? NetworkImage(account['imageUrl'].toString())
                          : null,
                      child: account['imageUrl'] == null ||
                              account['imageUrl'].toString().isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 40,
                              color: cocoaRose,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _detailRow('Username', account['username']),
                  _detailRow('Email', account['email']),
                  _detailRow('Phone', account['phone']),
                  _detailRow('Address', account['address']),
                  _detailRow('Role', account['role']),
                  _detailRow('Status', _translateStatus(account['status'])),
                  _detailRow('Joined', _formatDate(account['createdAt'])),
                  if (account['role'] == 'Penjual') ...[
                    const SizedBox(height: 15),
                    const Text(
                      'Seller Products',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (products.isEmpty)
                      const Text('No products yet')
                    else
                      ...products.map((product) {
                        if (product is! Map) return const SizedBox.shrink();

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(product['name']?.toString() ?? 'Product'),
                          subtitle: Text(product['status']?.toString() ?? '-'),
                        );
                      }),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: cocoaRose),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load account details: $e')),
      );
    }
  }

  void _showUsers() {
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          return AlertDialog(
            title: const Text('Manage Accounts'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: users.isEmpty
                  ? const Center(child: Text('No accounts found'))
                  : ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];

                        if (user is! Map) return const SizedBox.shrink();

                        final isBlocked = user['status'] == 'Diblokir';
                        final imageUrl = user['imageUrl']?.toString() ?? '';
                        final isPenjual = user['role'] == 'Penjual';

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: winterMist,
                            backgroundImage: imageUrl.isNotEmpty
                                ? NetworkImage(imageUrl)
                                : null,
                            child: imageUrl.isEmpty
                                ? const Icon(Icons.person, color: cocoaRose)
                                : null,
                          ),
                          title: Text(user['username']?.toString() ?? '-'),
                          subtitle: Text(
                            '${user['role']} • ${_translateStatus(user['status'])}',
                          ),
                          onTap: () {
                            Navigator.pop(dialogContext); 
                            
                            if (isPenjual) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TampilanToko(
                                    sellerId: int.tryParse(user['id'].toString()) ?? 0,
                                  ),
                                ),
                              );
                            } else {
                              _showUserDetail(user);
                            }
                          },
                          trailing: IconButton(
                            icon: Icon(
                              isBlocked ? Icons.check_circle_outline : Icons.block,
                              color: isBlocked ? Colors.green : Colors.red,
                            ),
                            onPressed: () async {
                              await _changeUserStatus(user);
                              refreshDialog(() {});
                            },
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Close',
                  style: TextStyle(color: cocoaRose),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _resolveReport(dynamic report) async {
    if (report is! Map) return;

    final noteController = TextEditingController();

    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Resolve Report'),
        content: TextField(
          controller: noteController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Admin note (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: cocoaRose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, noteController.text),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );

    noteController.dispose();

    if (note == null) return;

    try {
      await ApiServices.patch(
        '/reports/${report['id']}',
        {'adminNote': note},
      );

      await _loadReports();

      if (!mounted) return;

      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report successfully resolved')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to resolve report: $e')),
      );
    }
  }

  void _showAllReports() {
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) {
          return AlertDialog(
            title: const Text('All Reports'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: reports.isEmpty
                  ? const Center(child: Text('No reports found'))
                  : ListView.builder(
                      itemCount: reports.length,
                      itemBuilder: (context, index) {
                        final report = reports[index];

                        if (report is! Map) return const SizedBox.shrink();

                        final isWaiting = report['status'] == 'Menunggu';

                        return Card(
                          elevation: 0,
                          color: const Color(0xFFF8F6F4),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Reporter: ${report['reporterName'] ?? 'User'}",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Reported: ${report['reportedUsername'] ?? 'Unknown'}",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.redAccent),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(report['description']?.toString() ?? '-'),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _translateStatus(report['status']),
                                      style: TextStyle(
                                        color: isWaiting ? Colors.orange : Colors.green,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (isWaiting)
                                      TextButton(
                                        onPressed: () async {
                                          await _resolveReport(report);
                                          await _loadReports();
                                          refreshDialog(() {});
                                        },
                                        child: const Text(
                                          'Resolve',
                                          style: TextStyle(color: cocoaRose),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Close',
                  style: TextStyle(color: cocoaRose),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F5),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: cocoaRose),
              )
            : selectedIndex == 0
                ? _buildDashboard()
                : const ProfileAdmin(),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
          child: GNav(
            selectedIndex: selectedIndex,
            onTabChange: (index) async {
              setState(() => selectedIndex = index);

              if (index == 0) {
                await _loadAdminProfile();
              }
            },
            backgroundColor: Colors.white,
            color: silverveil,
            activeColor: cocoaRose,
            tabBackgroundColor: creamyOat,
            gap: 8,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            mainAxisAlignment: MainAxisAlignment.center,
            tabs: const [
              GButton(
                icon: Icons.dashboard_customize_outlined,
                text: 'Dashboard',
              ),
              GButton(
                icon: Icons.person_outline,
                text: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    final latestReports = reports.take(3).toList();
    final imageUrl = adminProfile['imageUrl']?.toString() ?? '';

    return RefreshIndicator(
      color: cocoaRose,
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: cocoaRose,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'WearLoop activity overview',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = 1);
                  },
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: winterMist,
                    backgroundImage: imageUrl.isNotEmpty
                        ? NetworkImage(imageUrl)
                        : null,
                    child: imageUrl.isEmpty
                        ? const Icon(Icons.person, color: cocoaRose)
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'Overview',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                _buildStatCard(
                  'Total Reports',
                  reports.length.toString(),
                  Icons.flag_outlined,
                  cocoaRose,
                ),
                _buildStatCard(
                  'Buyers',
                  _countRole('Pembeli').toString(),
                  Icons.shopping_bag_outlined,
                  const Color(0xFF779A9F),
                ),
                _buildStatCard(
                  'Sellers',
                  _countRole('Penjual').toString(),
                  Icons.storefront_outlined,
                  const Color(0xFFB18C64),
                ),
                _buildStatCard(
                  'Blocked Accounts',
                  _countBlocked.toString(),
                  Icons.block_outlined,
                  const Color(0xFFB66D68),
                ),
              ],
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Reports',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _showAllReports,
                  child: const Text(
                    'View All',
                    style: TextStyle(color: cocoaRose, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            if (latestReports.isEmpty)
              _buildEmptyCard('No reports yet')
            else
              ...latestReports.map(_buildReportCard),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Account Management',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _showUsers,
                  child: const Text(
                    'View All',
                    style: TextStyle(color: cocoaRose, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            _buildAccountSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 25),
          Text(
            value,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(dynamic report) {
    if (report is! Map) return const SizedBox.shrink();

    final isWaiting = report['status'] == 'Menunggu';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: winterMist,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.flag_outlined, color: cocoaRose),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Reporter: ${report['reporterName'] ?? 'User'}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  "Reported: ${report['reportedUsername'] ?? 'Unknown'}",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.redAccent),
                ),
                const SizedBox(height: 6),
                Text(
                  report['description']?.toString() ?? '-',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  _translateStatus(report['status']),
                  style: TextStyle(
                    color: isWaiting ? Colors.orange : Colors.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          _accountRow(Icons.shopping_bag_outlined, 'Buyers', _countRole('Pembeli')),
          const Divider(height: 22),
          _accountRow(Icons.storefront_outlined, 'Sellers', _countRole('Penjual')),
          const Divider(height: 22),
          _accountRow(Icons.block_outlined, 'Blocked Accounts', _countBlocked),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _showUsers,
              style: OutlinedButton.styleFrom(
                foregroundColor: cocoaRose,
                side: const BorderSide(color: cocoaRose),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Manage Accounts'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountRow(IconData icon, String title, int count) {
    return Row(
      children: [
        Icon(icon, color: cocoaRose, size: 21),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 13)),
        ),
        Text(
          count.toString(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: Text(message, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }
}