import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/domain/demo_account.dart';
import '../../auth/domain/service_catalog_repository.dart';
import '../../auth/presentation/signup_view.dart';
import '../../../l10n/app_localizations.dart';
import 'customer_activity.dart';
import 'customer_explore_screen.dart';
import 'customer_marketplace_home.dart';
import 'customer_requests_screen.dart';
import 'individual_customer_profile_screen.dart';

class IndividualCustomerDashboard extends StatefulWidget {
  const IndividualCustomerDashboard({
    super.key,
    this.account,
    this.customerName,
    this.serviceLocation,
    this.isGuest = false,
  });
  final DemoAccount? account;
  final String? customerName, serviceLocation;
  final bool isGuest;
  @override
  State<IndividualCustomerDashboard> createState() => _DashboardState();
}

class _DashboardState extends State<IndividualCustomerDashboard> {
  int index = 0;
  late String? address = widget.serviceLocation;
  late final categories = const LocalDemoServiceCatalogRepository()
      .loadCategories();
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  Future<bool> authenticate(BuildContext c) async {
    if (!widget.isGuest) return true;
    final l = AppLocalizations.of(c)!;
    final yes = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(l.loginRequiredTitle),
        content: Text(l.loginRequiredMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(l.loginButton),
          ),
        ],
      ),
    );
    if (yes == true && c.mounted) {
      await Navigator.push(
        c,
        MaterialPageRoute(builder: (_) => const SignupView()),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              child: CustomerMarketplaceHome(
                account: widget.account,
                location: widget.serviceLocation,
                isGuest: widget.isGuest,
                active: index == 0,
                categories: categories,
                authenticate: authenticate,
                onAddressChanged: (a) {
                  if (a != address) setState(() => address = a);
                },
                onRequests: () async {
                  if (await authenticate(context) && mounted) {
                    setState(() => index = 2);
                  }
                },
              ),
            ),
          ),
          CustomerExploreScreen(
            account: widget.account,
            isGuest: widget.isGuest,
            location: address,
          ),
          const CustomerRequestsScreen(),
          const CustomerActivity(ActivityView.inbox),
          IndividualCustomerProfileScreen(account: widget.account),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) async {
          FocusManager.instance.primaryFocus?.unfocus();
          if (i >= 2 && !await authenticate(context)) return;
          if (mounted) setState(() => index = i);
        },
        items: [
          for (final e in [
            (Icons.home_outlined, Icons.home, l.navHome),
            (Icons.explore_outlined, Icons.explore, l.navExplore),
            (
              Icons.assignment_outlined,
              Icons.assignment,
              MediaQuery.sizeOf(context).width < 360
                  ? l.navRequestsShort
                  : l.navMyRequests,
            ),
            (Icons.chat_bubble_outline, Icons.chat_bubble, l.navChat),
            (Icons.person_outline, Icons.person, l.navProfile),
          ])
            BottomNavigationBarItem(
              icon: Icon(e.$1),
              activeIcon: Icon(e.$2),
              label: e.$3,
            ),
        ],
      ),
    );
  }
}
