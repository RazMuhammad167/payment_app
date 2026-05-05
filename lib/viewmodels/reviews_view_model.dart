import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/models/product.dart';
import '../data/models/review.dart';
import '../data/services/catalog_service.dart';
import '../data/services/review_service.dart';

enum ReviewSortOption {
  recent,
  helpful,
  highRating,
  lowRating,
}

extension ReviewSortOptionX on ReviewSortOption {
  String get label {
    switch (this) {
      case ReviewSortOption.recent:
        return 'Recent';
      case ReviewSortOption.helpful:
        return 'Helpful';
      case ReviewSortOption.highRating:
        return 'High Rating';
      case ReviewSortOption.lowRating:
        return 'Low Rating';
    }
  }
}

class ReviewsViewModel extends ChangeNotifier {
  ReviewsViewModel({
    required CatalogService catalogService,
    required ReviewService reviewService,
  })  : _catalogService = catalogService,
        _reviewService = reviewService;

  final CatalogService _catalogService;
  final ReviewService _reviewService;
  final Uuid _uuid = const Uuid();

  final TextEditingController authorController =
      TextEditingController(text: 'Happy Shopper');
  final TextEditingController commentController = TextEditingController();

  List<Product> products = <Product>[];
  Product? selectedProduct;
  List<ReviewModel> _reviews = <ReviewModel>[];
  bool isLoading = false;
  bool isSubmitting = false;
  String? errorMessage;
  int draftRating = 5;
  int? ratingFilter;
  ReviewSortOption sortOption = ReviewSortOption.recent;

  double get averageRating {
    if (_reviews.isEmpty) {
      return 0;
    }
    final int total = _reviews.fold<int>(
      0,
      (int sum, ReviewModel review) => sum + review.rating,
    );
    return total / _reviews.length;
  }

  List<ReviewModel> get visibleReviews {
    List<ReviewModel> items = List<ReviewModel>.from(_reviews);
    if (ratingFilter != null) {
      items = items
          .where((ReviewModel review) => review.rating == ratingFilter)
          .toList();
    }

    switch (sortOption) {
      case ReviewSortOption.recent:
        items.sort(
          (ReviewModel a, ReviewModel b) => b.createdAt.compareTo(a.createdAt),
        );
        break;
      case ReviewSortOption.helpful:
        items.sort(
          (ReviewModel a, ReviewModel b) =>
              b.helpfulVotes.compareTo(a.helpfulVotes),
        );
        break;
      case ReviewSortOption.highRating:
        items.sort((ReviewModel a, ReviewModel b) => b.rating.compareTo(a.rating));
        break;
      case ReviewSortOption.lowRating:
        items.sort((ReviewModel a, ReviewModel b) => a.rating.compareTo(b.rating));
        break;
    }
    return items;
  }

  Future<void> load() async {
    isLoading = true;
    notifyListeners();

    products = await _catalogService.fetchProducts();
    if (products.isNotEmpty) {
      selectedProduct = products.first;
      await _loadReviewsForSelected();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> selectProduct(Product product) async {
    selectedProduct = product;
    isLoading = true;
    notifyListeners();
    await _loadReviewsForSelected();
    isLoading = false;
    notifyListeners();
  }

  void selectRating(int rating) {
    draftRating = rating;
    notifyListeners();
  }

  void setSortOption(ReviewSortOption option) {
    sortOption = option;
    notifyListeners();
  }

  void setRatingFilter(int? stars) {
    ratingFilter = stars;
    notifyListeners();
  }

  Future<bool> submitReview() async {
    if (selectedProduct == null) {
      errorMessage = 'Select a product first.';
      notifyListeners();
      return false;
    }
    if (authorController.text.trim().isEmpty || commentController.text.trim().isEmpty) {
      errorMessage = 'Name and comment are required.';
      notifyListeners();
      return false;
    }

    isSubmitting = true;
    errorMessage = null;
    notifyListeners();

    final ReviewModel review = ReviewModel(
      id: _uuid.v4(),
      productId: selectedProduct!.id,
      authorName: authorController.text.trim(),
      rating: draftRating,
      comment: commentController.text.trim(),
      helpfulVotes: 0,
      createdAt: DateTime.now(),
    );

    await _reviewService.submitReview(review);
    commentController.clear();
    draftRating = 5;
    await _loadReviewsForSelected();
    isSubmitting = false;
    notifyListeners();
    return true;
  }

  Future<void> markHelpful(String reviewId) async {
    if (selectedProduct == null) {
      return;
    }
    await _reviewService.markHelpful(
      productId: selectedProduct!.id,
      reviewId: reviewId,
    );
    await _loadReviewsForSelected();
    notifyListeners();
  }

  Future<void> _loadReviewsForSelected() async {
    if (selectedProduct == null) {
      _reviews = <ReviewModel>[];
      return;
    }
    _reviews = await _reviewService.fetchReviews(selectedProduct!.id);
  }

  @override
  void dispose() {
    authorController.dispose();
    commentController.dispose();
    super.dispose();
  }
}
