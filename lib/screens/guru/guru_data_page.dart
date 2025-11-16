import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/test_result_model.dart';
import '../../services/api_service.dart';

class GuruDataPage extends StatefulWidget {
  final UserModel user;
  const GuruDataPage({Key? key, required this.user}) : super(key: key);

  @override
  State<GuruDataPage> createState() => _GuruDataPageState();
}

class _GuruDataPageState extends State<GuruDataPage> {
  final _apiService = ApiService();
  List<TestResultModel> _results = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    setState(() => _isLoading = true);
    try {
      final results = await _apiService.getAllTestResults();
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading results: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteResult(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: const Text('Yakin ingin menghapus hasil tes ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final success = await _apiService.deleteTestResult(id);

      if (success) {
        _showSnackBar('Data berhasil dihapus');
        _loadResults();
      } else {
        setState(() => _isLoading = false);
        _showSnackBar('Gagal menghapus data');
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF6366F1),
        title: const Text('Data Hasil Tes'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _results.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Belum ada hasil tes',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadResults,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF6366F1),
                            child: Text(
                              result.studentName.isNotEmpty
                                  ? result.studentName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            result.studentName.isNotEmpty
                                ? result.studentName
                                : 'Unknown',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'MBTI: ${result.mbtiResult} | RIASEC: ${result.riasecResult}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              if (result.counselingProblems.isNotEmpty)
                                Text(
                                  'Masalah: ${result.counselingProblems.length} terdeteksi',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange,
                                  ),
                                ),
                              Text(
                                '${result.testDate.day}/${result.testDate.month}/${result.testDate.year}',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteResult(result.id),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
