import '../models/review.dart';
import 'local_storage_service.dart';

class ReviewService {
  ReviewService({
    required LocalStorageService storage,
  }) : _storage = storage;

  final LocalStorageService _storage;

  Future<List<ReviewModel>> fetchReviews(String productId) {
    return _storage.loadReviews(productId);
  }

  Future<void> submitReview(ReviewModel review) {
    return _storage.saveReview(review);
  }

  Future<void> markHelpful({
    required String productId,
    required String reviewId,
  }) {
    return _storage.incrementHelpfulVote(
      productId: productId,
      reviewId: reviewId,
    );
  }
}
