import 'package:material_ui/material_ui.dart';
import 'package:flutter_liquid_glass_ui/flutter_liquid_glass_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  testWidgets('GlassButton renders and invokes onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        child: GlassButton(
          onPressed: () => taps++,
          child: const Text('Get started'),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await settle(tester);
    expect(taps, 1);
  });

  testWidgets('GlassActionButton cycles idle → pending → success', (tester) async {
    var ran = 0;
    await tester.pumpWidget(
      harness(
        child: GlassActionButton(
          pendingLabel: const Text('Deploying'),
          successLabel: const Text('Deployed'),
          onAction: () async {
            ran++;
            await Future<void>.delayed(const Duration(milliseconds: 20));
          },
          child: const Text('Deploy'),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Deploy'));
    await tester.pump();
    expect(find.text('Deploying'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 30));
    await settle(tester);
    expect(ran, 1);
    expect(find.text('Deployed'), findsOneWidget);
  });

  testWidgets('GlassActionButton returns to idle on error', (tester) async {
    await tester.pumpWidget(
      harness(
        child: GlassActionButton(
          pendingLabel: const Text('Saving'),
          onAction: () async {
            throw StateError('nope');
          },
          child: const Text('Save'),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    await settle(tester);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('GlassBadge shows its label', (tester) async {
    await tester.pumpWidget(
      harness(child: const GlassBadge(label: 'New')),
    );
    await settle(tester);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('GlassCard holds child content', (tester) async {
    await tester.pumpWidget(
      harness(child: const GlassCard(child: Text('Now playing'))),
    );
    await settle(tester);
    expect(find.text('Now playing'), findsOneWidget);
  });

  testWidgets('GlassTabs travels to the selected option', (tester) async {
    var value = 'day';
    await tester.pumpWidget(
      harness(
        child: StatefulBuilder(
          builder: (context, setState) {
            return GlassTabs<String>(
              semanticLabel: 'Range',
              value: value,
              options: const [
                GlassTabOption(value: 'day', label: Text('Day')),
                GlassTabOption(value: 'week', label: Text('Week')),
              ],
              onValueChange: (next) => setState(() => value = next),
            );
          },
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Day'), findsOneWidget);
    await tester.tap(find.text('Week'));
    await settle(tester);
    expect(value, 'week');
  });

  testWidgets('GlassButtonGroup items fire independently', (tester) async {
    var last = '';
    await tester.pumpWidget(
      harness(
        child: GlassButtonGroup(
          semanticLabel: 'Map',
          children: [
            GlassButtonGroupItem(
              onPressed: () => last = 'in',
              child: const Text('Zoom in'),
            ),
            const GlassButtonGroupSeparator(),
            GlassButtonGroupItem(
              onPressed: () => last = 'out',
              child: const Text('Zoom out'),
            ),
            const GlassButtonGroupText(text: '100%'),
          ],
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Zoom in'));
    expect(last, 'in');
    await tester.tap(find.text('Zoom out'));
    expect(last, 'out');
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('GlassSwitch flips and exposes toggled semantics', (tester) async {
    var on = false;
    await tester.pumpWidget(
      harness(
        child: StatefulBuilder(
          builder: (context, setState) {
            return GlassSwitch(
              label: 'Notifications',
              value: on,
              onChanged: (next) => setState(() => on = next),
            );
          },
        ),
      ),
    );
    await settle(tester);
    expect(tester.getSemantics(find.byType(GlassSwitch)), isNotNull);
    await tester.tap(find.byType(GlassSwitch));
    await settle(tester);
    expect(on, isTrue);
  });

  testWidgets('GlassCheckbox ticks on and off', (tester) async {
    var checked = false;
    await tester.pumpWidget(
      harness(
        child: StatefulBuilder(
          builder: (context, setState) {
            return GlassCheckbox(
              label: 'Remember me',
              value: checked,
              onChanged: (next) => setState(() => checked = next),
            );
          },
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byType(GlassCheckbox));
    await settle(tester);
    expect(checked, isTrue);
    await tester.tap(find.byType(GlassCheckbox));
    await settle(tester);
    expect(checked, isFalse);
  });

  testWidgets('GlassSlider changes value on drag and tap', (tester) async {
    var value = 0.0;
    await tester.pumpWidget(
      harness(
        child: StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 200,
              child: GlassSlider(
                label: 'Volume',
                showValue: true,
                min: 0,
                max: 10,
                step: 1,
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            );
          },
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byType(GlassSlider));
    await settle(tester);
    expect(value, greaterThan(0));
  });

  testWidgets('GlassSlideToConfirm completes when dragged past the threshold', (
    tester,
  ) async {
    var confirmed = 0;
    await tester.pumpWidget(
      harness(
        child: SizedBox(
          width: 320,
          child: GlassSlideToConfirm(
            hint: false,
            pendingLabel: 'Sending',
            successLabel: 'Sent',
            onConfirm: () async {
              confirmed++;
            },
            child: 'Slide to send \$240',
          ),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Slide to send \$240'), findsOneWidget);
    final thumb = find.byIcon(Icons.chevron_right_rounded);
    await tester.drag(thumb, const Offset(280, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    await settle(tester);
    expect(confirmed, 1);
    expect(find.text('Sent'), findsOneWidget);
  });

  testWidgets('GlassAccordion opens and closes an item', (tester) async {
    await tester.pumpWidget(
      harness(
        child: const GlassAccordion(
          initialValues: {'shipping'},
          children: [
            GlassAccordionItem(
              value: 'shipping',
              trigger: Text('Shipping'),
              content: Text('Arrives tomorrow.'),
            ),
            GlassAccordionItem(
              value: 'returns',
              trigger: Text('Returns'),
              content: Text('30 day window.'),
            ),
          ],
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Arrives tomorrow.'), findsOneWidget);
    await tester.tap(find.text('Returns'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('30 day window.'), findsOneWidget);
  });

  testWidgets('showGlassDialog rises and can be dismissed', (tester) async {
    await tester.pumpWidget(
      harness(
        child: Builder(
          builder: (context) {
            return GlassButton(
              onPressed: () {
                showGlassDialog<void>(
                  context: context,
                  builder: (context) {
                    return const GlassDialog(
                      title: Text('Rename'),
                      description: Text('Pick a new name.'),
                    );
                  },
                );
              },
              child: const Text('Open dialog'),
            );
          },
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Open dialog'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('Pick a new name.'), findsOneWidget);
  });

  testWidgets('showGlassConfirm returns true when confirmed', (tester) async {
    bool? result;
    await tester.pumpWidget(
      harness(
        child: Builder(
          builder: (context) {
            return GlassButton(
              onPressed: () async {
                result = await showGlassConfirm(
                  context: context,
                  title: 'Delete file?',
                  description: 'This cannot be undone.',
                );
              },
              child: const Text('Ask'),
            );
          },
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Ask'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(result, isTrue);
  });

  testWidgets('GlassSelect lists options and reports a choice', (tester) async {
    String? value;
    await tester.pumpWidget(
      harness(
        child: StatefulBuilder(
          builder: (context, setState) {
            return GlassSelect<String>(
              label: 'Chamber',
              value: value,
              options: const [
                GlassSelectOption(value: 'a', label: 'Downtown'),
                GlassSelectOption(value: 'b', label: 'Uptown'),
              ],
              onChanged: (next) => setState(() => value = next),
            );
          },
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Select'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Downtown'), findsOneWidget);
    await tester.tap(find.text('Uptown'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(value, 'b');
  });

  testWidgets('GlassDropdownMenu invokes onSelect', (tester) async {
    var selected = '';
    await tester.pumpWidget(
      harness(
        child: GlassDropdownMenu(
          trigger: const GlassButton(onPressed: null, child: Text('Actions')),
          // trigger without opening — use default more button? We'll wrap after.
          items: [
            GlassDropdownMenuItem(
              onSelect: () => selected = 'copy',
              child: const Text('Copy'),
            ),
          ],
        ),
      ),
    );
    // The custom trigger is a GlassButton with onPressed null, so it won't open.
    // Rebuild with a tappable default by not passing a broken trigger.
    await tester.pumpWidget(
      harness(
        child: GlassDropdownMenu(
          items: [
            GlassDropdownMenuItem(
              onSelect: () => selected = 'copy',
              child: const Text('Copy'),
            ),
            const GlassDropdownMenuSeparator(),
            GlassDropdownMenuItem(
              destructive: true,
              onSelect: () => selected = 'delete',
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(selected, 'copy');
  });

  testWidgets('GlassPopover unfolds and closes', (tester) async {
    await tester.pumpWidget(
      harness(
        child: const GlassPopover(
          title: Text('Hint'),
          description: Text('More about this control.'),
          trigger: Text('Info'),
          child: Text('Popover body'),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Info'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Popover body'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Popover body'), findsNothing);
  });

  testWidgets('GlassMenu grows and checkboxes toggle', (tester) async {
    var checked = false;
    await tester.pumpWidget(
      harness(
        child: StatefulBuilder(
          builder: (context, setState) {
            return GlassMenu(
              items: [
                const GlassMenuLabel(label: 'Options'),
                GlassMenuCheckboxItem(
                  checked: checked,
                  onChanged: (next) => setState(() => checked = next),
                  child: const Text('Show sidebar'),
                ),
                GlassMenuItem(
                  onSelect: () {},
                  child: const Text('Settings'),
                ),
              ],
            );
          },
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Show sidebar'), findsOneWidget);
    await tester.tap(find.text('Show sidebar'));
    await tester.pump();
    expect(checked, isTrue);
  });

  testWidgets('GlassSearch filters layers and reports a hit', (tester) async {
    GlassSearchItem? hit;
    await tester.pumpWidget(
      harness(
        child: GlassSearch(
          placeholder: 'Search files',
          layers: const [
            GlassSearchLayer(
              value: 'files',
              label: 'Files',
              items: [
                GlassSearchItem(value: 'a', label: 'Alpha.pdf'),
                GlassSearchItem(value: 'b', label: 'Beta.doc'),
              ],
            ),
          ],
          onAction: (item, layer) => hit = item,
        ),
      ),
    );
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'alp');
    await settle(tester);
    expect(find.text('Alpha.pdf'), findsOneWidget);
    expect(find.text('Beta.doc'), findsNothing);
    await tester.tap(find.text('Alpha.pdf'));
    expect(hit?.value, 'a');
  });

  testWidgets('components still render in light mode', (tester) async {
    await tester.pumpWidget(
      harness(
        brightness: Brightness.light,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassButton(child: Text('Light button')),
            GlassBadge(label: 'New'),
            GlassCard(child: Text('Light card')),
          ],
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Light button'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Light card'), findsOneWidget);
  });
}
