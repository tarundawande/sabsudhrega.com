import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/marketplace_store.dart';
import '../data/public_professional_repository.dart';
import '../domain/service_review.dart';
import '../domain/public_profile_models.dart';
import 'discovery_widgets.dart';
import 'marketplace_tracking.dart';
import 'public_profile_widgets.dart';

String tagText(BuildContext c, QualityTag tag) {
  final (en, hi) = switch (tag) {
    QualityTag.punctual => ('On time', 'समय पर'),
    QualityTag.professional => ('Professional', 'पेशेवर व्यवहार'),
    QualityTag.tidy => ('Clean work', 'साफ़ काम'),
    QualityTag.explained => ('Clear explanation', 'स्पष्ट जानकारी'),
    QualityTag.delayed => ('Arrived late', 'देर से पहुँचे'),
    QualityTag.needsImprovement => ('Needs improvement', 'सुधार की ज़रूरत'),
  };
  return marketText(c, en, hi);
}

class ReviewAction extends StatelessWidget {
  const ReviewAction(this.r, {super.key});
  final Requirement r;
  @override
  Widget build(BuildContext c) {
    if (!r.confirmedService) return const SizedBox.shrink();
    return TextButton.icon(
      onPressed: () => Navigator.push(
        c,
        MaterialPageRoute(builder: (_) => ServiceReviewScreen(r.id)),
      ),
      icon: Icon(r.pendingReview ? Icons.star_outline : Icons.lock_outline),
      label: Text(
        r.pendingReview
            ? marketText(c, 'Rate your service', 'सेवा की रेटिंग दें')
            : marketText(c, 'View your review', 'अपनी समीक्षा देखें'),
      ),
    );
  }
}

class ServiceReviewScreen extends StatefulWidget {
  const ServiceReviewScreen(this.id, {super.key});
  final String id;
  @override
  State<ServiceReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends State<ServiceReviewScreen> {
  final note = TextEditingController();
  final tags = <QualityTag>{};
  final photos = <String>[];
  int stars = 0;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  String t(String en, String hi) => marketText(context, en, hi);
  Future<void> pick() async {
    setState(() => busy = true);
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 65,
      );
      if (f == null) return;
      if (await f.length() > 256 * 1024) throw ArgumentError();
      final encoded = base64Encode(await f.readAsBytes());
      if (mounted) setState(() => photos.add(encoded));
    } catch (_) {
      if (mounted) {
        setState(
          () => error = t(
            'Choose an image under 256 KB.',
            '256 KB से छोटी फ़ोटो चुनें।',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit(MarketplaceStore s) async {
    if (busy || stars == 0) return;
    setState(() => busy = true);
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          scrollable: true,
          title: Text(
            t('Permanently submit review?', 'समीक्षा स्थायी रूप से जमा करें?'),
          ),
          content: Text(
            t(
              'Your rating, written review, tags and photos cannot be changed or deleted after submission.',
              'जमा करने के बाद आपकी रेटिंग, टिप्पणी, टैग और फ़ोटो बदले या हटाए नहीं जा सकते।',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: Text(t('Back to edit', 'सुधार करें')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: Text(t('Submit permanently', 'स्थायी रूप से जमा करें')),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      await s.submitReview(
        widget.id,
        ReviewDraft(stars, text: note.text, tags: tags, photos: photos),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t('Review saved and locked.', 'समीक्षा सहेजी और लॉक की गई।'),
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = t(
            'Could not submit this review.',
            'समीक्षा जमा नहीं हुई।',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text(t('Service review', 'सेवा समीक्षा'))),
    body: MarketRecords(
      builder: (c, s, rows) {
        final r = rows
            .where((r) => r.id == widget.id && r.confirmedService)
            .firstOrNull;
        if (r == null || s == null) {
          return Center(
            child: Text(t('No eligible service', 'पात्र सेवा उपलब्ध नहीं')),
          );
        }
        final saved = r.latest(JobAction.review);
        final locked = saved != null;
        final score = saved?['stars'] ?? stars;
        final images = locked
            ? List<String>.from(saved['photos'] ?? [])
            : photos;
        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: FutureBuilder<PublicProfessionalProfile?>(
                      future: const DemoPublicProfessionalRepository().find(
                        r.matchedId!,
                      ),
                      builder: (c, p) => p.data == null
                          ? const CircleAvatar(
                              child: Icon(Icons.person_outline),
                            )
                          : ProviderPortrait(p.data!.identity, size: 48),
                    ),
                    title: Text(s.candidate(r.matchedId)?.name ?? r.matchedId!),
                    subtitle: Text(
                      '${r.input.title} · ${publicText(c, publicTrade(r.input.category))}\n${stateText(c, r.state)} · ${profileDate(c, DateTime.parse(r.latest(JobAction.completeWork)!['at']))}',
                    ),
                  ),
                  const Divider(),
                  Text(
                    locked
                        ? t('Your review · locked', 'आपकी समीक्षा · लॉक')
                        : t('How was your service?', 'सेवा कैसी रही?'),
                    style: Theme.of(c).textTheme.titleLarge,
                  ),
                  Wrap(
                    children: [
                      for (int i = 1; i <= 5; i++)
                        IconButton(
                          tooltip: '$i / 5',
                          onPressed: locked || busy
                              ? null
                              : () => setState(() => stars = i),
                          icon: Icon(
                            i <= score ? Icons.star : Icons.star_border,
                            color: Theme.of(c).colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final tag in QualityTag.values)
                        if (!locked || (saved['tags'] ?? []).contains(tag.name))
                          FilterChip(
                            label: Text(tagText(c, tag)),
                            selected: locked || tags.contains(tag),
                            onSelected: locked || busy
                                ? null
                                : (v) => setState(
                                    () => v ? tags.add(tag) : tags.remove(tag),
                                  ),
                          ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (locked)
                    Text(saved['text'] ?? '')
                  else ...[
                    TextField(
                      controller: note,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 1000,
                      decoration: InputDecoration(
                        labelText: t(
                          'Written review (optional)',
                          'टिप्पणी (वैकल्पिक)',
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final v in safeReviewNotes.where(
                          (v) =>
                              RegExp('[A-Za-z]').hasMatch(v) ==
                              (Localizations.localeOf(c).languageCode != 'hi'),
                        ))
                          ActionChip(
                            label: Text(v),
                            onPressed: busy ? null : () => note.text = v,
                          ),
                      ],
                    ),
                  ],
                  if (images.isNotEmpty)
                    Wrap(
                      children: [
                        for (int i = 0; i < images.length; i++)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 80,
                                height: 80,
                                child: images[i] == sampleWorkPhoto
                                    ? Image.asset(
                                        sampleWorkPhoto,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.memory(
                                        base64Decode(images[i]),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                      ),
                              ),
                              if (!locked)
                                IconButton(
                                  tooltip: t('Remove photo', 'फ़ोटो हटाएँ'),
                                  onPressed: busy
                                      ? null
                                      : () =>
                                            setState(() => photos.removeAt(i)),
                                  icon: const Icon(Icons.close),
                                ),
                            ],
                          ),
                      ],
                    ),
                  if (!locked) ...[
                    Wrap(
                      children: [
                        TextButton.icon(
                          onPressed: busy || photos.length >= 3 ? null : pick,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: Text(
                            t('Add work photo', 'काम की फ़ोटो जोड़ें'),
                          ),
                        ),
                        TextButton(
                          onPressed:
                              busy ||
                                  photos.contains(sampleWorkPhoto) ||
                                  photos.length >= 3
                              ? null
                              : () =>
                                    setState(() => photos.add(sampleWorkPhoto)),
                          child: Text(t('Use demo photo', 'डेमो फ़ोटो चुनें')),
                        ),
                      ],
                    ),
                    Text(
                      t(
                        'Your stars, tags, suggested comments and demo photo can appear on the public demo profile. Custom text and gallery photos stay private pending moderation. Submission is permanent.',
                        'सितारे, टैग, सुझाई गई टिप्पणियाँ और डेमो फ़ोटो सार्वजनिक डेमो प्रोफ़ाइल पर दिख सकते हैं। निजी टिप्पणी और गैलरी फ़ोटो जाँच तक निजी रहेंगे। जमा करना स्थायी है।',
                      ),
                    ),
                    if (error != null) Text(error!),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: busy || stars == 0 ? null : () => submit(s),
                      child: Text(t('Review and submit', 'जाँचें और जमा करें')),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class VerifiedRatings extends StatefulWidget {
  const VerifiedRatings(
    this.provider, {
    super.key,
    this.details = false,
    this.stars,
    this.sort = PublicReviewSort.newest,
  });
  final String provider;
  final bool details;
  final int? stars;
  final PublicReviewSort sort;
  @override
  State<VerifiedRatings> createState() => _RatingsState();
}

class _RatingsState extends State<VerifiedRatings> {
  late Future<List<PublishedServiceReview>> future;
  void reload() =>
      setState(() => future = MarketplaceStore.publishedFor(widget.provider));
  @override
  void initState() {
    super.initState();
    future = MarketplaceStore.publishedFor(widget.provider);
    MarketplaceStore.reviewChanges.addListener(reload);
  }

  @override
  void didUpdateWidget(VerifiedRatings old) {
    super.didUpdateWidget(old);
    if (old.provider != widget.provider) {
      future = MarketplaceStore.publishedFor(widget.provider);
    }
  }

  @override
  void dispose() {
    MarketplaceStore.reviewChanges.removeListener(reload);
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => FutureBuilder<List<PublishedServiceReview>>(
    future: future,
    builder: (c, s) {
      String t(String en, String hi) => marketText(c, en, hi);
      if (s.hasError) {
        return TextButton(
          onPressed: reload,
          child: Text(t('Retry verified ratings', 'सत्यापित रेटिंग फिर देखें')),
        );
      }
      final all = s.data;
      if (all == null) return const SizedBox.shrink();
      final summary = ReviewSummary(all.map((r) => r.stars));
      final filtered =
          all
              .where((r) => widget.stars == null || widget.stars == r.stars)
              .toList()
            ..sort((a, b) {
              final order = switch (widget.sort) {
                PublicReviewSort.newest => 0,
                PublicReviewSort.highest => b.stars.compareTo(a.stars),
                PublicReviewSort.lowest => a.stars.compareTo(b.stars),
              };
              return order != 0 ? order : b.date.compareTo(a.date);
            });
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${summary.average?.toStringAsFixed(1) ?? '—'} ★ · ${summary.total} ${t('verified service reviews (local demo)', 'सत्यापित सेवा समीक्षाएँ (स्थानीय डेमो)')}',
            style: Theme.of(c).textTheme.titleMedium,
          ),
          if (widget.details && all.isNotEmpty) ...[
            Wrap(
              spacing: 10,
              children: [
                for (int i = 5; i >= 1; i--)
                  Text('$i ★: ${summary.counts[i - 1]}'),
              ],
            ),
            for (final r in filtered)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${t('Verified Service', 'सत्यापित सेवा')} · ${r.stars} ★',
                      ),
                      Text(
                        '${publicText(c, publicTrade(r.category))} · ${profileDate(c, r.date)}',
                      ),
                      if (r.text.isNotEmpty) Text(r.text),
                      Text(r.tags.map((v) => tagText(c, v)).join(' · ')),
                      for (final image in r.photos)
                        Image.asset(
                          image,
                          height: 100,
                          semanticLabel: t(
                            'Illustrative work photo',
                            'सांकेतिक कार्य फ़ोटो',
                          ),
                        ),
                      if (r.reply != null) Text(r.reply!.text),
                    ],
                  ),
                ),
              ),
          ],
        ],
      );
    },
  );
}
