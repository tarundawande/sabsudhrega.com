import 'package:shared_preferences/shared_preferences.dart';

import '../domain/technician_marketplace_models.dart';

class TechnicianMembershipState {
  const TechnicianMembershipState({
    required this.membership,
    required this.startedAt,
    required this.expiresAt,
    this.suspended = false,
  });

  final TechnicianMembership membership;
  final DateTime startedAt;
  final DateTime expiresAt;
  final bool suspended;

  bool get active => !suspended && expiresAt.isAfter(DateTime.now());
}

class TechnicianMembershipRepository {
  const TechnicianMembershipRepository();

  Future<TechnicianMembershipState> load(String accountId) async {
    final preferences = await SharedPreferences.getInstance();
    final plan = preferences.getString('technician_plan:$accountId') ?? 'free';
    final now = DateTime.now().toUtc();
    final started =
        DateTime.tryParse(
          preferences.getString('technician_plan_started:$accountId') ?? '',
        ) ??
        now;
    final expiry =
        DateTime.tryParse(
          preferences.getString('technician_plan_expires:$accountId') ?? '',
        ) ??
        now.add(const Duration(days: 30));
    return TechnicianMembershipState(
      membership: plan == 'paid-demo'
          ? TechnicianMembership.paid
          : TechnicianMembership.free,
      startedAt: started,
      expiresAt: expiry,
      suspended:
          preferences.getBool('technician_plan_suspended:$accountId') ?? false,
    );
  }

  Future<void> save(String accountId, TechnicianMembership membership) async {
    final preferences = await SharedPreferences.getInstance();
    final now = DateTime.now().toUtc();
    await preferences.setString(
      'technician_plan:$accountId',
      membership == TechnicianMembership.paid ? 'paid-demo' : 'free',
    );
    await preferences.setString(
      'technician_plan_started:$accountId',
      now.toIso8601String(),
    );
    await preferences.setString(
      'technician_plan_expires:$accountId',
      now.add(const Duration(days: 30)).toIso8601String(),
    );
    await preferences.setBool('technician_plan_suspended:$accountId', false);
  }
}
