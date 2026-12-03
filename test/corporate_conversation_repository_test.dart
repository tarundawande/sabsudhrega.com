import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_conversation_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_conversation_models.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'corporate conversation history is job and organization scoped',
    () async {
      final repo = CorporateConversationRepository(organizationId: 'org-a');
      final conversation = await repo.ensureConversation(
        jobId: 'job-1',
        providerLabel: 'Provider A',
      );
      await repo.send(conversation.id, 'Please confirm the service window.');
      final other = CorporateConversationRepository(organizationId: 'org-b');

      expect(
        (await repo.load()).single.messages.single.outboxStatus,
        CorporateOutboxStatus.pending,
      );
      expect(await other.load(), isEmpty);
      expect(
        (await repo.ensureConversation(
          jobId: 'job-1',
          providerLabel: 'Changed',
        )).providerLabel,
        'Provider A',
      );
    },
  );

  test(
    'failed local outbox messages can be retried without external delivery',
    () async {
      final repo = CorporateConversationRepository(organizationId: 'org-a');
      final conversation = await repo.ensureConversation(
        jobId: 'job-2',
        providerLabel: 'Provider B',
      );
      final updated = await repo.send(
        conversation.id,
        'Local draft',
        failed: true,
      );
      final retried = await repo.retry(updated.id, updated.messages.single.id);

      expect(
        retried.messages.single.outboxStatus,
        CorporateOutboxStatus.pending,
      );
      expect(retried.messages.single.attempts, 1);
    },
  );
}
