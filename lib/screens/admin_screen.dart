import 'package:flutter/material.dart';
import '../models/feedback_model.dart';
import '../services/feedback_service.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _feedbackService = FeedbackService();
  List<FeedbackModel> _allFeedback = [];
  bool _isLoading = false;
  String _sortBy = 'recent';

  @override
  void initState() {
    super.initState();
    _loadAllFeedback();
  }

  Future<void> _loadAllFeedback() async {
    setState(() => _isLoading = true);
    final feedback = await _feedbackService.getAllFeedback();
    setState(() {
      _allFeedback = feedback;
      _sortFeedback();
      _isLoading = false;
    });
  }

  void _sortFeedback() {
    if (_sortBy == 'recent') {
      _allFeedback.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } else if (_sortBy == 'rating_high') {
      _allFeedback.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_sortBy == 'rating_low') {
      _allFeedback.sort((a, b) => a.rating.compareTo(b.rating));
    }
  }

  double get _averageRating {
    if (_allFeedback.isEmpty) return 0;
    return _allFeedback.map((f) => f.rating).reduce((a, b) => a + b) / _allFeedback.length;
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: Colors.blue.shade50,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(Icons.feedback, size: 32, color: Colors.blue),
                                const SizedBox(height: 8),
                                Text(
                                  '${_allFeedback.length}',
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                                const Text('Total Feedback'),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(Icons.star, size: 32, color: Colors.amber),
                                const SizedBox(height: 8),
                                Text(
                                  _averageRating.toStringAsFixed(1),
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                                const Text('Avg Rating'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Text('Sort by: ', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          value: _sortBy,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'recent', child: Text('Most Recent')),
                            DropdownMenuItem(value: 'rating_high', child: Text('Highest Rating')),
                            DropdownMenuItem(value: 'rating_low', child: Text('Lowest Rating')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _sortBy = value!;
                              _sortFeedback();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _allFeedback.isEmpty
                      ? const Center(
                          child: Text('No feedback submitted yet', style: TextStyle(fontSize: 16)),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _allFeedback.length,
                          itemBuilder: (context, index) {
                            final feedback = _allFeedback[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: Colors.blue,
                                          child: Text(
                                            feedback.userName[0].toUpperCase(),
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                feedback.userName,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              ),
                                              Text(
                                                '${feedback.timestamp.day}/${feedback.timestamp.month}/${feedback.timestamp.year} ${feedback.timestamp.hour}:${feedback.timestamp.minute.toString().padLeft(2, '0')}',
                                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: feedback.rating >= 4
                                                ? Colors.green
                                                : feedback.rating >= 3
                                                    ? Colors.orange
                                                    : Colors.red,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.star, color: Colors.white, size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                feedback.rating.toString(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 24),
                                    Text(
                                      feedback.comment,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
