import 'dart:convert';

enum QualityTag {
  punctual,
  professional,
  tidy,
  explained,
  delayed,
  needsImprovement,
}

/// Only curated demo media/copy may be published without moderation.
const sampleWorkPhoto = 'assets/images/phase1b_work_5463584.jpg';
const safeReviewNotes = {
  'Careful work.',
  'सावधानी से काम किया।',
  'The service could be improved.',
  'सेवा में सुधार की ज़रूरत है।',
};

class ReviewDraft {
  ReviewDraft(
    this.stars, {
    String text = '',
    Iterable<QualityTag> tags = const [],
    Iterable<String> photos = const [],
  }) : text = text.trim(),
       tags = Set.unmodifiable(tags),
       photos = List.unmodifiable(photos);
  final int stars;
  final String text;
  final Set<QualityTag> tags;

  /// Bounded immutable image snapshots (base64), or the curated sample asset.
  final List<String> photos;
  void validate() {
    if (stars < 1 || stars > 5 || text.length > 1000 || photos.length > 3) {
      throw ArgumentError('Invalid review');
    }
    for (final p in photos) {
      if (p == sampleWorkPhoto) continue;
      if (p.isEmpty ||
          p.length > 350000 ||
          base64Decode(p).length > 256 * 1024) {
        throw ArgumentError('Invalid photo');
      }
    }
  }
}

/// Independent resources: neither replies nor visibility decisions can change the original.
class ReviewReply {
  const ReviewReply(this.reviewId, this.providerId, this.text, this.at);
  final String reviewId, providerId, text;
  final DateTime at;
}

enum ReviewDecision { publish, withhold, restore, legalErasure }

class ReviewModerationEvent {
  const ReviewModerationEvent(
    this.reviewId,
    this.actorId,
    this.decision,
    this.reason,
    this.at, {
    this.reportId,
  });
  final String reviewId, actorId, reason;
  final String? reportId;
  final ReviewDecision decision;
  final DateTime at;
}

class ReviewReport {
  const ReviewReport(this.reviewId, this.reporterId, this.reason, this.at);
  final String reviewId, reporterId, reason;
  final DateTime at;
}

/// Public allowlist: no buyer ID, job ID, job title, address or private attachments.
class PublishedServiceReview {
  const PublishedServiceReview({
    required this.stars,
    required this.date,
    required this.category,
    required this.text,
    required this.tags,
    required this.photos,
    this.reply,
  });
  final int stars;
  final DateTime date;
  final String category, text;
  final List<QualityTag> tags;
  final List<String> photos;
  final ReviewReply? reply;
}
