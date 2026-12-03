import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/domain/service_catalog.dart';
import 'package:sabsudhrega_frontend/features/customer/data/customer_discovery_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';

import '../domain/discovery_search.dart';
import 'hero_video_session.dart';

import 'customer_explore_screen.dart';
import 'discovery_home_body.dart';
import 'location_options.dart';

import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

const _videos = <String>[
  'assets/videos/home_services.mp4',
  'assets/videos/cooling_care.mp4',
  'assets/videos/clean_home.mp4',
];
const _fallbacks = <String>[
  'assets/images/categories/ac.jpg',
  'assets/images/categories/electrical.jpg',
  'assets/images/categories/cleaning.png',
];
const _titles = <String>[
  'Reliable home services, right when you need them',
  'Comfort starts with a well-cared-for home',
  'A fresher home is only one tap away',
];

String _label(BuildContext c, String en, String hi) =>
    Localizations.localeOf(c).languageCode == 'hi' ? hi : en;

class CustomerMarketplaceHome extends StatefulWidget {
  const CustomerMarketplaceHome({
    super.key,
    required this.categories,
    required this.account,
    required this.location,
    required this.authenticate,
    required this.active,
    this.professionals,
    this.workShowcase,
    this.isGuest = false,
    this.onAddressChanged,
    this.onRequests,
  });
  final Future<List<ServiceCategory>> categories;
  final DemoAccount? account;
  final String? location;
  final Future<bool> Function(BuildContext) authenticate;
  final bool active;
  final bool isGuest;
  final ValueChanged<String?>? onAddressChanged;
  final VoidCallback? onRequests;
  final Future<List<CustomerProfessional>>? professionals;
  final Future<List<WorkShowcaseItem>>? workShowcase;
  @override
  State<CustomerMarketplaceHome> createState() =>
      _CustomerMarketplaceHomeState();
}

class _CustomerMarketplaceHomeState extends State<CustomerMarketplaceHome>
    with WidgetsBindingObserver {
  final _query = TextEditingController();
  final _focus = FocusNode();
  final _pages = PageController();
  Timer? _messageTimer;
  Timer? _videoTimer;
  late final _playback = HeroVideoSession(
    (i) => VideoPlayerController.asset(_videos[i]),
  );
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  bool _routeVisible = true;
  List<ServiceCategory> _all = const [];
  String? _address;
  int _message = 0;
  int _videoIndex = 0;
  late final Future<List<CustomerProfessional>> _professionals =
      widget.professionals ??
      const DemoCustomerDiscoveryRepository().loadRecommendedProfessionals();
  late final Future<List<WorkShowcaseItem>> _workShowcase =
      widget.workShowcase ??
      const DemoCustomerDiscoveryRepository().loadWorkShowcase();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.categories.then(
      (value) {
        if (mounted) setState(() => _all = value);
      },
      onError: (Object e) {
        if (mounted) setState(() => _all = []);
      },
    );
    _query.addListener(_refresh);
    _focus.addListener(_refresh);
    _restoreAddress();
    _playback.addListener(_refresh);
    _playback.select(0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeVisible = ModalRoute.isCurrentOf(context) ?? true;
    _schedule();
  }

  @override
  void didUpdateWidget(CustomerMarketplaceHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    _schedule();
  }

  void _schedule() {
    _messageTimer?.cancel();
    _videoTimer?.cancel();
    final visible =
        widget.active &&
        _routeVisible &&
        _lifecycle == AppLifecycleState.resumed;
    _playback.setActive(visible);
    if (!visible ||
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _messageTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && !_focus.hasFocus) {
        setState(() => _message = (_message + 1) % 4);
      }
    });
    _videoTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted && !_focus.hasFocus) {
        _selectVideo((_videoIndex + 1) % _videos.length);
      }
    });
  }

  void _selectVideo(int index) {
    if (index == _videoIndex) return;
    setState(() => _videoIndex = index);
    if (_pages.hasClients) {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
      );
    }
    _playback.select(index);
  }

  String get _addressKey =>
      'customer_home_address_${widget.account?.id ?? 'guest'}';

  Future<void> _restoreAddress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(
      () => _address =
          prefs.getString(_addressKey) ??
          widget.location ??
          (widget.account == null
              ? null
              : DemoProfileStore.details(widget.account!)
                    .addresses
                    .firstOrNull),
    );
    widget.onAddressChanged?.call(_address);
  }

  Future<void> _chooseAddress() async {
    final accountAddresses = widget.account == null
        ? const <String>[]
        : DemoProfileStore.details(widget.account!).addresses;
    final choices = <String>{
      ...?(_address == null ? null : <String>[_address!]),
      if (widget.location != null) widget.location!,
      ...accountAddresses,
      'Kothrud, Pune',
      'Baner, Pune',
    };
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                _label(c, 'Choose service location', 'सेवा स्थान चुनें'),
              ),
            ),
            for (final choice in choices)
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(choice),
                trailing: choice == _address
                    ? const Icon(Icons.check, color: AppColors.brand)
                    : null,
                onTap: () => Navigator.pop(c, choice),
              ),
            const LocationOptions(),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_addressKey, selected);
    if (!mounted) return;
    setState(() => _address = selected);
    widget.onAddressChanged?.call(selected);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageTimer?.cancel();
    _videoTimer?.cancel();
    _playback.removeListener(_refresh);
    _playback.dispose();
    _pages.dispose();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _discover({
    ServiceCategory? category,
    ServiceSubcategory? service,
    String query = '',
  }) {
    _focus.unfocus();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerExploreScreen(
          categoryId: category?.id,
          serviceId: service?.id,
          initialQuery: query.isNotEmpty ? query : _query.text.trim(),
          resultsOnly: service != null || query.isNotEmpty,
          isGuest: widget.isGuest,
          account: widget.account,
          location: _address,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = serviceSuggestions(_all, _query.text);
    return PopScope(
      canPop: !_focus.hasFocus,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _focus.unfocus();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroSlider(
            pages: _pages,
            controller: _playback.index == _videoIndex
                ? _playback.controller
                : null,
            index: _videoIndex,
            message: _message,
            name: widget.account?.displayName ?? 'Customer',
            address: _address,
            query: _query,
            focus: _focus,
            onLocation: _chooseAddress,
            onPage: _selectVideo,
            onSearch: (q) => _discover(query: q.trim()),
          ),
          if (_focus.hasFocus && _query.text.trim().isNotEmpty)
            TextFieldTapRegion(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Material(
                  key: const ValueKey('hero-search-surface'),
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight:
                          (MediaQuery.sizeOf(context).height -
                                  MediaQuery.viewInsetsOf(context).bottom -
                                  (MediaQuery.sizeOf(context).height * .30)
                                      .clamp(220.0, 300.0) -
                                  90)
                              .clamp(56.0, 220.0),
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final r in results)
                          ListTile(
                            key: ValueKey(
                              'hero-suggestion-${r.service?.id ?? r.category.id}',
                            ),
                            title: Text(
                              r.service?.localized(
                                    Localizations.localeOf(context)
                                        .languageCode,
                                  ) ??
                                  r.category.localized(
                                    Localizations.localeOf(context)
                                        .languageCode,
                                  ),
                            ),
                            subtitle: r.service == null
                                ? null
                                : Text(
                                    r.category.localized(
                                      Localizations.localeOf(context)
                                          .languageCode,
                                    ),
                                  ),
                            onTap: () => _discover(
                              category: r.category,
                              service: r.service,
                            ),
                          ),
                        ListTile(
                          title: Text(
                            AppLocalizations.of(context)!.discoverSearchAll,
                          ),
                          trailing: const Icon(Icons.arrow_forward),
                          onTap: () => _discover(query: _query.text.trim()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          DiscoveryHomeBody(
            categories: widget.categories,
            professionals: _professionals,
            work: _workShowcase,
            isGuest: widget.isGuest,
            location: _address,
            account: widget.account,
            onRequests: widget.onRequests,
            changeLocation: _chooseAddress,
          ),
        ],
      ),
    );
  }
}

class _HeroSlider extends StatelessWidget {
  const _HeroSlider({
    required this.pages,
    required this.controller,
    required this.index,
    required this.message,
    required this.name,
    required this.address,
    required this.query,
    required this.focus,
    required this.onLocation,
    required this.onPage,
    required this.onSearch,
  });
  final PageController pages;
  final VideoPlayerController? controller;
  final int index;
  final int message;
  final String name;
  final String? address;
  final TextEditingController query;
  final FocusNode focus;
  final VoidCallback onLocation;
  final ValueChanged<int> onPage;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final greeting = switch (message) {
      0 => _label(context, 'Hello, $name', 'नमस्ते, $name'),
      1 => _label(
        context,
        'Welcome to SabSudhrega',
        'सबसुधरेगा में आपका स्वागत है',
      ),
      2 => _label(
        context,
        'Ghar ki har service, ek jagah',
        'घर की हर सेवा, एक जगह',
      ),
      _ => _label(
        context,
        'Aapki seva, hamari zimmedari',
        'आपकी सेवा, हमारी ज़िम्मेदारी',
      ),
    };
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(26),
        bottomRight: Radius.circular(26),
      ),
      child: SizedBox(
        key: const ValueKey('approved-hero'),
        height: (MediaQuery.sizeOf(context).height * .30).clamp(220.0, 300.0),
        child: Stack(
          children: [
            PageView.builder(
              controller: pages,
              itemCount: _videos.length,
              onPageChanged: onPage,
              itemBuilder: (_, i) => _VideoBackground(
                index: i,
                active: i == index,
                controller: i == index ? controller : null,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xB3111827),
                    Color(0x33111827),
                    Color(0xF0111827),
                  ],
                ),
              ),
              child: SizedBox.expand(),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              left: 20,
              right: 20,
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        greeting,
                        key: ValueKey(greeting),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onLocation,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 17,
                          ),
                          const SizedBox(width: 3),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 90),
                            child: Text(
                              address ??
                                  _label(
                                    context,
                                    'Set location',
                                    'स्थान चुनें',
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: 17,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 58,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _label(
                      context,
                      _titles[index],
                      [
                        'भरोसेमंद घरेलू सेवाएँ, आपकी ज़रूरत पर',
                        'आराम शुरू होता है अच्छे घर से',
                        'एक टैप में साफ़-सुथरा घर',
                      ][index],
                    ),
                    maxLines: 2,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TextField(
                      key: const ValueKey('hero-search'),
                      scrollPadding: EdgeInsets.zero,
                      onTapOutside: (_) => focus.unfocus(),
                      controller: query,
                      focusNode: focus,
                      onSubmitted: onSearch,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.brand,
                        ),
                        hintText: _label(
                          context,
                          'What service do you need today?',
                          'आज आपको कौन सी सेवा चाहिए?',
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                        ),
                        suffixIcon: query.text.isNotEmpty
                            ? IconButton(
                                onPressed: query.clear,
                                icon: const Icon(Icons.close),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _videos.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == index ? 24 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: i == index ? 1 : .5,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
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

class _VideoBackground extends StatelessWidget {
  const _VideoBackground({
    required this.index,
    required this.active,
    required this.controller,
  });
  final int index;
  final bool active;
  final VideoPlayerController? controller;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(_fallbacks[index], fit: BoxFit.cover),
      if (active && controller?.value.isInitialized == true)
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller!.value.size.width,
            height: controller!.value.size.height,
            child: VideoPlayer(controller!),
          ),
        ),
    ],
  );
}
