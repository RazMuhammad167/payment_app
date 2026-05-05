import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/product.dart';
import '../../viewmodels/reviews_view_model.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/star_rating.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ReviewsViewModel viewModel = context.watch<ReviewsViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Reviews & Ratings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppPanel(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF581C87), Color(0xFFDB2777)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Review lab',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Choose a product, tap stars, write a review, sort by recent/helpful/high-low, and vote reviews up as helpful.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                          height: 1.6,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Products',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (viewModel.isLoading && viewModel.products.isEmpty)
              const Center(child: CircularProgressIndicator())
            else
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: viewModel.products.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Product product = viewModel.products[index];
                    final bool selected =
                        viewModel.selectedProduct?.id == product.id;
                    return InkWell(
                      onTap: () => context.read<ReviewsViewModel>().selectProduct(product),
                      borderRadius: BorderRadius.circular(24),
                      child: AppPanel(
                        color: selected ? const Color(0xFFF4EDFF) : Colors.white,
                        border: Border.all(
                          color: selected
                              ? const Color(0xFFBB86FC)
                              : const Color(0xFFDCE4EF),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: 190,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                product.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${product.category} • ${formatCurrency(product.price)}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 20),
            if (viewModel.selectedProduct != null)
              AppPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      viewModel.selectedProduct!.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    RatingBarIndicator(
                      rating: viewModel.averageRating,
                      itemBuilder: (BuildContext context, int index) => const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFF3C767),
                      ),
                      itemCount: 5,
                      itemSize: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${viewModel.averageRating.toStringAsFixed(1)} average from ${viewModel.visibleReviews.length} visible reviews',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Write a review',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: viewModel.authorController,
                    decoration: const InputDecoration(labelText: 'Your name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: viewModel.commentController,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Your comment'),
                  ),
                  const SizedBox(height: 14),
                  StarRating(
                    rating: viewModel.draftRating,
                    onRatingSelected: viewModel.selectRating,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: viewModel.isSubmitting
                        ? null
                        : () async {
                            final bool success =
                                await context.read<ReviewsViewModel>().submitReview();
                            if (!context.mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Review submitted successfully.'
                                      : context.read<ReviewsViewModel>().errorMessage ??
                                          'Unable to submit review.',
                                ),
                              ),
                            );
                          },
                    child: viewModel.isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Text('Submit Review'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: DropdownButtonFormField<ReviewSortOption>(
                          initialValue: viewModel.sortOption,
                          decoration: const InputDecoration(
                            labelText: 'Sort reviews',
                          ),
                          items: ReviewSortOption.values
                              .map(
                                (option) => DropdownMenuItem<ReviewSortOption>(
                                  value: option,
                                  child: Text(option.label),
                                ),
                              )
                              .toList(),
                          onChanged: (ReviewSortOption? value) {
                            if (value != null) {
                              context.read<ReviewsViewModel>().setSortOption(value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('All'),
                        selected: viewModel.ratingFilter == null,
                        onSelected: (_) =>
                            context.read<ReviewsViewModel>().setRatingFilter(null),
                      ),
                      ...List<Widget>.generate(
                        5,
                        (int index) {
                          final int stars = 5 - index;
                          return ChoiceChip(
                            label: Text('$stars stars'),
                            selected: viewModel.ratingFilter == stars,
                            onSelected: (_) => context
                                .read<ReviewsViewModel>()
                                .setRatingFilter(stars),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (viewModel.visibleReviews.isEmpty)
                    Text(
                      'No reviews yet for this selection.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: viewModel.visibleReviews.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const Divider(height: 24),
                      itemBuilder: (BuildContext context, int index) {
                        final review = viewModel.visibleReviews[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    review.authorName,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                Text(
                                  formatDateTime(review.createdAt),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            StarRating(rating: review.rating, size: 22),
                            const SizedBox(height: 8),
                            Text(
                              review.comment,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            TextButton.icon(
                              onPressed: () => context
                                  .read<ReviewsViewModel>()
                                  .markHelpful(review.id),
                              icon: const Icon(Icons.thumb_up_alt_outlined),
                              label: Text('Helpful (${review.helpfulVotes})'),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
