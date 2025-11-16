import 'package:flutter/material.dart';
import '../../models/question_model.dart';
import '../../services/api_service.dart';

class QuestionManagementPage extends StatefulWidget {
  const QuestionManagementPage({Key? key}) : super(key: key);

  @override
  State<QuestionManagementPage> createState() => _QuestionManagementPageState();
}

class _QuestionManagementPageState extends State<QuestionManagementPage> {
  final _apiService = ApiService();
  List<QuestionModel> _questions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _isLoading = true);
    try {
      // Ambil semua soal tanpa filter
      final questions = await _apiService.getQuestions();
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Error loading questions: $e');
    }
  }

  Future<void> _addQuestion() async {
    // Dialog untuk pilih tipe soal dulu
    final selectedType = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Tipe Soal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CircleAvatar(
                  backgroundColor: Colors.purple,
                  child:
                      const Text('M', style: TextStyle(color: Colors.white))),
              title: const Text('MBTI'),
              onTap: () => Navigator.pop(context, 'mbti'),
            ),
            ListTile(
              leading: CircleAvatar(
                  backgroundColor: Colors.green,
                  child:
                      const Text('R', style: TextStyle(color: Colors.white))),
              title: const Text('RIASEC'),
              onTap: () => Navigator.pop(context, 'riasec'),
            ),
            ListTile(
              leading: CircleAvatar(
                  backgroundColor: Colors.red,
                  child:
                      const Text('C', style: TextStyle(color: Colors.white))),
              title: const Text('Konseling'),
              onTap: () => Navigator.pop(context, 'counseling'),
            ),
          ],
        ),
      ),
    );

    if (selectedType == null) return;

    final result = await showDialog<QuestionModel>(
      context: context,
      builder: (context) => QuestionFormDialog(type: selectedType),
    );

    if (result != null) {
      setState(() => _isLoading = true);
      final success = await _apiService.addQuestion(result);
      setState(() => _isLoading = false);

      if (success) {
        _showSnackBar('Soal berhasil ditambahkan');
        _loadQuestions();
      } else {
        _showSnackBar('Gagal menambahkan soal');
      }
    }
  }

  Future<void> _editQuestion(QuestionModel question) async {
    final result = await showDialog<QuestionModel>(
      context: context,
      builder: (context) =>
          QuestionFormDialog(type: question.type, question: question),
    );

    if (result != null) {
      setState(() => _isLoading = true);
      final success = await _apiService.updateQuestion(question.id, result);
      setState(() => _isLoading = false);

      if (success) {
        _showSnackBar('Soal berhasil diperbarui');
        _loadQuestions();
      } else {
        _showSnackBar('Gagal memperbarui soal');
      }
    }
  }

  Future<void> _deleteQuestion(QuestionModel question) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Soal'),
        content: const Text('Yakin ingin menghapus soal ini?'),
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
      final success = await _apiService.deleteQuestion(question.id);
      setState(() => _isLoading = false);

      if (success) {
        _showSnackBar('Soal berhasil dihapus');
        _loadQuestions();
      } else {
        _showSnackBar('Gagal menghapus soal');
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Hitung jumlah soal per tipe
  int _getTypeCount(String type) {
    return _questions
        .where((q) => q.type.toLowerCase() == type.toLowerCase())
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text('Kelola Soal'),
      ),
      body: Column(
        children: [
          // Summary Cards
          Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'MBTI',
                    _getTypeCount('mbti'),
                    Colors.purple,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                    'RIASEC',
                    _getTypeCount('riasec'),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                    'Konseling',
                    _getTypeCount('counseling'),
                    Colors.red,
                  ),
                ),
              ],
            ),
          ),

          // Question Count & Add Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${_questions.length} soal',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _addQuestion,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Questions List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _questions.isEmpty
                    ? const Center(child: Text('Belum ada soal'))
                    : RefreshIndicator(
                        onRefresh: _loadQuestions,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _questions.length,
                          itemBuilder: (context, index) {
                            final question = _questions[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getTypeColor(question.type),
                                  child: Text(
                                    question.code,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  question.question,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getTypeColor(question.type)
                                          .withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _getTypeLabel(question.type),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: _getTypeColor(question.type),
                                      ),
                                    ),
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () => _editQuestion(question),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () =>
                                          _deleteQuestion(question),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'mbti':
        return Colors.purple;
      case 'riasec':
        return Colors.green;
      case 'counseling':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'mbti':
        return 'MBTI';
      case 'riasec':
        return 'RIASEC';
      case 'counseling':
        return 'Konseling';
      default:
        return type.toUpperCase();
    }
  }
}

// ==================== QUESTION FORM DIALOG ====================
class QuestionFormDialog extends StatefulWidget {
  final String type;
  final QuestionModel? question;

  const QuestionFormDialog({
    Key? key,
    required this.type,
    this.question,
  }) : super(key: key);

  @override
  State<QuestionFormDialog> createState() => _QuestionFormDialogState();
}

class _QuestionFormDialogState extends State<QuestionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _questionController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.question?.code ?? '');
    _questionController =
        TextEditingController(text: widget.question?.question ?? '');
  }

  @override
  void dispose() {
    _codeController.dispose();
    _questionController.dispose();
    super.dispose();
  }

  Color _getTypeColor() {
    switch (widget.type.toLowerCase()) {
      case 'mbti':
        return Colors.purple;
      case 'riasec':
        return Colors.green;
      case 'counseling':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getTypeLabel() {
    switch (widget.type.toLowerCase()) {
      case 'mbti':
        return 'MBTI';
      case 'riasec':
        return 'RIASEC';
      case 'counseling':
        return 'Konseling';
      default:
        return widget.type.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.question != null;

    return AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getTypeColor(),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _getTypeLabel(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            isEdit ? 'Edit Soal' : 'Tambah Soal',
            style: const TextStyle(fontSize: 18),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: 'Kode Soal',
                  hintText: widget.type == 'mbti'
                      ? 'M1, M2, ...'
                      : widget.type == 'riasec'
                          ? 'R1, R2, ...'
                          : 'C1, C2, ...',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.tag, color: _getTypeColor()),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kode harus diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _questionController,
                decoration: InputDecoration(
                  labelText: 'Pertanyaan',
                  hintText: 'Masukkan pertanyaan',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.quiz, color: _getTypeColor()),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Pertanyaan harus diisi';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final question = QuestionModel(
                id: widget.question?.id ?? 0,
                type: widget.type,
                code: _codeController.text.trim(),
                question: _questionController.text.trim(),
              );
              Navigator.pop(context, question);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _getTypeColor(),
            foregroundColor: Colors.white,
          ),
          child: Text(isEdit ? 'Perbarui' : 'Simpan'),
        ),
      ],
    );
  }
}
