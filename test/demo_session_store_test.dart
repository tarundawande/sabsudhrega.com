import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/data/demo_account_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';

void main() {
  test(
    'debug demo session survives storage reload and can be cleared',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final account = DemoAccountRepository.accounts.last;

      await DemoSessionStore.save(account);
      expect((await DemoSessionStore.load())?.id, account.id);

      await DemoSessionStore.clear();
      expect(await DemoSessionStore.load(), isNull);
    },
  );
}
