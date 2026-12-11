import 'package:cadenceiq/core/constants/release_notes.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/spring_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showWhatsNewSheet(
  BuildContext context, {
  required List<ReleaseNoteSection> sections,
  required Future<void> Function() onDismiss,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();

  try {
    await showSpringBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return _WhatsNewSheetBody(sections: sections);
      },
    );
  } finally {
    await onDismiss();
  }
}

class _WhatsNewSheetBody extends StatefulWidget {
  const _WhatsNewSheetBody({required this.sections});

  final List<ReleaseNoteSection> sections;

  @override
  State<_WhatsNewSheetBody> createState() => _WhatsNewSheetBodyState();
}

class _WhatsNewSheetBodyState extends State<_WhatsNewSheetBody> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "What's new",
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Updates since your last visit',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight - 160),
            child: Scrollbar(
              controller: _scrollController,
              child: ListView.builder(
                controller: _scrollController,
                shrinkWrap: true,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: widget.sections.length,
                itemBuilder: (BuildContext context, int index) {
                  final ReleaseNoteSection section = widget.sections[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < widget.sections.length - 1 ? 20 : 0,
                    ),
                    child: _ReleaseNoteSectionView(section: section),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Continue',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const BottomPadding(),
        ],
      ),
    );
  }
}

class _ReleaseNoteSectionView extends StatelessWidget {
  const _ReleaseNoteSectionView({required this.section});

  final ReleaseNoteSection section;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Version ${section.version}',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ...section.bullets.map(
          (String bullet) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: textTheme.bodyMedium,
                ),
                Expanded(
                  child: Text(
                    bullet,
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}