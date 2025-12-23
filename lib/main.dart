import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const FeedbackPortalApp());
}

class FeedbackPortalApp extends StatelessWidget {
  const FeedbackPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feedback Portal',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ============================================
// FILE: lib/models/feedback_model.dart
// ============================================
class FeedbackModel {
  final String id;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime timestamp;

  FeedbackModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'rating': rating,
        'comment': comment,
        'timestamp': timestamp.toIso8601String(),
      };

  factory FeedbackModel.fromJson(Map<String, dynamic> json) => FeedbackModel(
        id: json['id'],
        userId: json['userId'],
        userName: json['userName'],
        rating: json['rating'],
        comment: json['comment'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}