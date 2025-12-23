import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/feedback_model.dart';

class FeedbackService {
  static const String _feedbackKey = 'feedbacks';

  Future<List<FeedbackModel>> getAllFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    final String? feedbackJson = prefs.getString(_feedbackKey);
    
    if (feedbackJson == null) return [];
    
    final List<dynamic> decoded = json.decode(feedbackJson);
    return decoded.map((item) => FeedbackModel.fromJson(item)).toList();
  }

  Future<List<FeedbackModel>> getUserFeedback(String userId) async {
    final allFeedback = await getAllFeedback();
    return allFeedback.where((f) => f.userId == userId).toList();
  }

  Future<bool> submitFeedback(FeedbackModel feedback) async {
    try {
      final allFeedback = await getAllFeedback();
      allFeedback.add(feedback);
      
      final prefs = await SharedPreferences.getInstance();
      final String encoded = json.encode(allFeedback.map((f) => f.toJson()).toList());
      await prefs.setString(_feedbackKey, encoded);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  String? validateFeedback(String name, String comment) {
    if (name.trim().isEmpty) {
      return 'Name is required';
    }
    if (comment.trim().isEmpty) {
      return 'Comment is required';
    }
    if (comment.trim().length < 10) {
      return 'Comment must be at least 10 characters';
    }
    if (comment.trim().length > 500) {
      return 'Comment must not exceed 500 characters';
    }
    return null;
  }
}
