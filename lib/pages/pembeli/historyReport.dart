import 'package:flutter/material.dart';
import '../../service/api.dart';

class RiwayatReportPage extends StatefulWidget {
  const RiwayatReportPage({super.key});

  @override
  State<RiwayatReportPage> createState() => _RiwayatReportPageState();
}

class _RiwayatReportPageState extends State<RiwayatReportPage> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color creamyOat = Color(0xFFF9E7C7);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);

  List reports = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final response = await ApiServices.get("/reports/my-reports");

      if (!mounted) return;

      setState(() {
        reports = response['data'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return "-";

    try {
      final parsedDate = DateTime.parse(date.toString()).toLocal();

      return "${parsedDate.day.toString().padLeft(2, '0')}/"
          "${parsedDate.month.toString().padLeft(2, '0')}/"
          "${parsedDate.year}";
    } catch (e) {
      return "-";
    }
  }

  int _getReportNumber(dynamic report) {
    final sorted = List.from(reports)..sort((a, b) {
          final aDate = DateTime.tryParse(a['createdAt']?.toString() ?? '') ??
              DateTime(1970);
          final bDate = DateTime.tryParse(b['createdAt']?.toString() ?? '') ??
              DateTime(1970);
          return aDate.compareTo(bDate);
        });

    final idx = sorted.indexWhere((r) => r['id'] == report['id']);
    return idx >= 0 ? idx + 1 : 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F3),
      appBar: AppBar(
        backgroundColor: cocoaRose,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Report History",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: cocoaRose,
              ),
            )
          : reports.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  color: cocoaRose,
                  onRefresh: _loadReports,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        "Your Reports",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: cocoaRose,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Keep track of the reports you have submitted.",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...reports.map((report) {
                        return _buildReportCard(report);
                      }),
                    ],
                  ),
                ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: creamyOat,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 55,
                color: cocoaRose,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "No Reports Yet",
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: cocoaRose,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Your submitted reports will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(dynamic report) {
    final isDone = report['status'] == "Selesai";
    final adminNote = report['adminNote'];

    final reportNumber = _getReportNumber(report);

    final reportedUsername = report['reportedUser']?['username'] ??
        report['reportedUsername'] ??
        "Pengguna Tidak Diketahui";

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: winterMist.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.flag_outlined,
                  color: cocoaRose,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Report #$reportNumber",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: cocoaRose,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDone ? const Color(0xFFE1F1E5) : creamyOat,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  report['status'] ?? "Menunggu",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDone ? const Color(0xFF47845A) : cocoaRose,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(Icons.person_outline, size: 16, color: silverveil),
              const SizedBox(width: 6),
              const Text(
                "Reported User:",
                style: TextStyle(
                  fontSize: 12,
                  color: silverveil,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                reportedUsername,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: cocoaRose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          const Text(
            "Report Description",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            report['description'] ?? "-",
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF444444),
              height: 1.5,
            ),
          ),

          if (adminNote != null && adminNote.toString().isNotEmpty) ...[
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F8F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE1F1E5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.support_agent,
                          size: 18, color: Color(0xFF47845A)),
                      SizedBox(width: 6),
                      Text(
                        "Balasan Admin",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF47845A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    adminNote.toString(),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF444444),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 15),
          const Divider(color: Color(0xFFEEEEEE)),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey,
              ),
              const SizedBox(width: 7),
              Text(
                _formatDate(report['createdAt']),
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}