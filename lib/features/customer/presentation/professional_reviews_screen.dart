import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/public_profile_models.dart';
import '../data/public_professional_repository.dart';
import 'public_profile_widgets.dart';
import 'professional_portfolio_screens.dart' show PublicImageViewer;
import 'discovery_widgets.dart';
import 'service_review_screen.dart';
import 'marketplace_tracking.dart';

class ProfessionalReviewsScreen extends StatefulWidget {
  const ProfessionalReviewsScreen({
    super.key,
    required this.providerId,
    this.repository = const DemoPublicProfessionalRepository(),
  });
  final String providerId;
  final PublicProfessionalRepository repository;
  @override
  State<ProfessionalReviewsScreen> createState() => _ReviewsState();
}

class _ReviewsState extends State<ProfessionalReviewsScreen> {
  int? stars;
  PublicReviewSort sort = PublicReviewSort.newest;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return ProfileRecordPage(
      providerId: widget.providerId,
      repository: widget.repository,
      title: l.p1bReviews,
      content: (c, p) {
        final summary = p.reviewSummary;
        final reviews = p.filteredReviews(stars: stars, sort: sort);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(p.identity.name, style: Theme.of(c).textTheme.titleLarge),
            Text(l.p1bDemo, style: Theme.of(c).textTheme.bodySmall),
            VerifiedRatings(
              p.identity.id,
              details: true,
              stars: stars,
              sort: sort,
            ),
            Text(
              marketText(
                c,
                'Fictional sample reviews',
                'काल्पनिक नमूना समीक्षाएँ',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '★ ${summary.average?.toStringAsFixed(1) ?? '—'} · ${summary.total} ${l.discoverReviews}',
              key: const ValueKey('review-overall'),
              style: Theme.of(c).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (var rating = 5; rating >= 1; rating--)
              Semantics(
                label: '$rating: ${summary.counts[rating - 1]}',
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text('$rating ★'),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: summary.total == 0
                              ? 0
                              : summary.counts[rating - 1] / summary.total,
                          backgroundColor: AppColors.subtle,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${summary.counts[rating - 1]}'),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final rating in <int?>[null, 5, 4, 3, 2, 1])
                  ChoiceChip(
                    key: ValueKey('review-filter-$rating'),
                    label: Text(rating == null ? l.p1bAllRatings : '$rating ★'),
                    selected: stars == rating,
                    onSelected: (_) => setState(() => stars = rating),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final option in PublicReviewSort.values)
                  ChoiceChip(
                    key: ValueKey('review-sort-${option.name}'),
                    label: Text(switch (option) {
                      PublicReviewSort.newest => l.p1bNewest,
                      PublicReviewSort.highest => l.p1bHighest,
                      PublicReviewSort.lowest => l.p1bLowest,
                    }),
                    selected: sort == option,
                    onSelected: (_) => setState(() => sort = option),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (reviews.isEmpty)
              DiscoveryMessage(
                summary.total == 0 ? l.p1bNoReviews : l.p1bNoReviewHint,
                action: stars == null ? null : l.discoverClear,
                onAction: () => setState(() => stars = null),
              ),
            for (final review in reviews)
              PublicReviewCard(review: review, profile: p),
          ],
        );
      },
    );
  }
}

class PublicReviewCard extends StatelessWidget {
  const PublicReviewCard({
    super.key,
    required this.review,
    required this.profile,
  });
  final PublicReview review;
  final PublicProfessionalProfile profile;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    final service = profile.service(review.serviceId);
    return Padding(
      key: ValueKey('review-${review.id}'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(review.author, style: Theme.of(c).textTheme.labelLarge),
              Text(
                '★ ${review.stars} · ${profileDate(c, review.date)}',
                style: Theme.of(c).textTheme.bodySmall,
              ),
            ],
          ),
          if (service != null)
            Text(
              publicText(c, service.title),
              style: Theme.of(c).textTheme.bodySmall,
            ),
          const SizedBox(height: 6),
          Text(publicText(c, review.comment)),
          if (review.photos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < review.photos.length; i++)
                    SizedBox(
                      width: 80,
                      child: PublicPhoto(
                        review.photos[i],
                        aspect: 1,
                        onTap: () => profilePush(
                          c,
                          PublicImageViewer(
                            images: review.photos,
                            title: l.p1bFeedback,
                            initialIndex: i,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (review.response != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.p1bResponse, style: Theme.of(c).textTheme.labelLarge),
                  Text(publicText(c, review.response!)),
                ],
              ),
            ),
          const SizedBox(height: 12),
          const Divider(),
        ],
      ),
    );
  }
}
