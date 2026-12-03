import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sabsudhrega_frontend/core/widgets/demo_ui_widgets.dart';

void main() {
  testWidgets('shared demo widgets render and search clears', (tester) async {
    final controller = TextEditingController(text: 'AC');
    addTearDown(controller.dispose);
    var changed = '';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const DemoModeBanner(),
              const AppSectionHeader(title: 'Services'),
              AppSearchField(
                controller: controller,
                hintText: 'Search services',
                onChanged: (value) => changed = value,
              ),
              const AppStatusChip(label: 'Submitted', tone: AppStatusTone.info),
              const AppFormSection(
                title: 'Details',
                child: Text('Demo details'),
              ),
              AppPrimaryButton(label: 'Save', onPressed: () {}),
              AppSecondaryButton(label: 'Cancel', onPressed: () {}),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Demo mode'), findsOneWidget);
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(changed, isEmpty);
  });
}
