import '../../core/utils/parsers.dart';

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.productId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.helpfulVotes,
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String authorName;
  final int rating;
  final String comment;
  final int helpfulVotes;
  final DateTime createdAt;

  ReviewModel copyWith({
    int? helpfulVotes,
  }) {
    return ReviewModel(
      id: id,
      productId: productId,
      authorName: authorName,
      rating: rating,
      comment: comment,
      helpfulVotes: helpfulVotes ?? this.helpfulVotes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'productId': productId,
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'helpfulVotes': helpfulVotes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id']?.toString() ?? '',
      productId: map['productId']?.toString() ?? '',
      authorName: map['authorName']?.toString() ?? '',
      rating: parseInt(map['rating']),
      comment: map['comment']?.toString() ?? '',
      helpfulVotes: parseInt(map['helpfulVotes']),
      createdAt: parseDate(map['createdAt']),
    );
  }
}
