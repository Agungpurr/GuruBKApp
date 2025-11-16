import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/mbti_model.dart';
import '../../models/riasec_model.dart';
import '../../models/counseling_model.dart';
import '../../services/api_service.dart';
import 'siswa_dashboard.dart';

class TestResultPage extends StatefulWidget {
  final UserModel user;
  final String mbtiResult;
  final String riasecResult;
  final List<String> counselingProblems;

  const TestResultPage({
    super.key,
    required this.user,
    required this.mbtiResult,
    required this.riasecResult,
    required this.counselingProblems,
  });

  @override
  State<TestResultPage> createState() => _TestResultPageState();
}

class _TestResultPageState extends State<TestResultPage> {
  final _apiService = ApiService();

  MBTIModel? mbti;
  RIASECModel? riasec;
  Map<String, CounselingModel> counselingData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResultData();
  }

  Future<void> _loadResultData() async {
    try {
      // Load MBTI data
      final mbtiList = await _apiService.getMBTIData();
      mbti = mbtiList.firstWhere(
        (m) => m.code == widget.mbtiResult,
        orElse: () => MBTIModel(
          id: 0,
          code: widget.mbtiResult,
          name: 'Unknown',
          description: 'Data not found',
          advice: '',
          careers: [],
          majors: [],
        ),
      );

      // Load RIASEC data - FIXED: Proper null handling
      final riasecList = await _apiService.getRIASECData();
      riasec = riasecList.firstWhere(
        (r) {
          if (r == null) return false;
          return r.code == widget.riasecResult;
        },
        orElse: () => RIASECModel(
          id: 0,
          code: widget.riasecResult,
          name: 'Unknown',
          advice: '',
          careers: [],
          majors: [],
        ),
      );

      // Alternative solution if the above still causes issues:
      // riasec = riasecList.where((r) => r != null).firstWhere(
      //   (r) => r!.code == widget.riasecResult,
      //   orElse: () => RIASECModel(
      //     id: 0,
      //     code: widget.riasecResult,
      //     name: 'Unknown',
      //     advice: '',
      //     careers: [],
      //     majors: [],
      //   ),
      // );

      // Load Counseling data
      if (widget.counselingProblems.isNotEmpty) {
        final counselingList = await _apiService.getCounselingData();
        for (var problem in widget.counselingProblems) {
          final counseling = counselingList.firstWhere(
            (c) => c.code == problem,
            orElse: () => CounselingModel(
              id: 0,
              code: problem,
              name: 'Unknown',
              recommendation: '',
              involvedParties: '',
            ),
          );
          counselingData[problem] = counseling;
        }
      }

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error loading result data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF6366F1),
          title: const Text('Hasil Tes'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF6366F1),
        title: const Text('Hasil Tes'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.emoji_events, size: 80, color: Color(0xFF6366F1)),
            const SizedBox(height: 20),
            const Text(
              'Hasil Tes Lengkap',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // MBTI Result
            if (mbti != null)
              _buildResultCard(
                'Kepribadian MBTI',
                mbti!.code,
                mbti!.name,
                mbti!.description,
                Colors.blue,
                [
                  if (mbti!.advice.isNotEmpty) 'Saran: ${mbti!.advice}',
                  if (mbti!.careers.isNotEmpty)
                    'Karir: ${mbti!.careers.take(3).join(", ")}',
                  if (mbti!.majors.isNotEmpty)
                    'Jurusan: ${mbti!.majors.take(3).join(", ")}',
                ],
              ),

            const SizedBox(height: 20),

            // RIASEC Result
            if (riasec != null)
              _buildResultCard(
                'Minat Karir RIASEC',
                riasec!.code,
                riasec!.name,
                'Tipe minat karir yang cocok untuk Anda',
                Colors.green,
                [
                  if (riasec!.advice.isNotEmpty) 'Saran: ${riasec!.advice}',
                  if (riasec!.careers.isNotEmpty)
                    'Karir: ${riasec!.careers.take(3).join(", ")}',
                  if (riasec!.majors.isNotEmpty)
                    'Jurusan: ${riasec!.majors.take(3).join(", ")}',
                ],
              ),

            const SizedBox(height: 20),

            // Counseling Result
            _buildCounselingResult(widget.counselingProblems),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SiswaDashboard(user: widget.user),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Kembali ke Beranda',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(
    String title,
    String code,
    String name,
    String description,
    Color color,
    List<String> details,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star, color: color),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  code,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Text(
            description,
            style: TextStyle(color: Colors.grey[700]),
          ),
          const SizedBox(height: 15),
          ...details.map((detail) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, size: 16, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        detail,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildCounselingResult(List<String> problems) {
    if (problems.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.green[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green[700], size: 40),
            const SizedBox(width: 15),
            const Expanded(
              child: Text(
                'Tidak ada masalah konseling yang terdeteksi. Pertahankan!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning, color: Colors.orange[700]),
              const SizedBox(width: 10),
              const Text(
                'Hasil Konseling',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Terdeteksi ${problems.length} area yang perlu perhatian',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange[900],
              ),
            ),
          ),
          const SizedBox(height: 15),
          ...problems.map((code) {
            final problem = counselingData[code];
            if (problem == null) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ${problem.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (problem.recommendation.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Rekomendasi: ${problem.recommendation}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
