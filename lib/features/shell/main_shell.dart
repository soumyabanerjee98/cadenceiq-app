import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:cadenceiq/core/widgets/cadence_bottom_nav.dart';
import 'package:cadenceiq/features/whats_new/whats_new_controller.dart';
import 'package:cadenceiq/features/whats_new/whats_new_sheet.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  bool _whatsNewCheckStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowWhatsNew());
  }

  Future<void> _maybeShowWhatsNew() async {
    if (_whatsNewCheckStarted) return;
    _whatsNewCheckStarted = true;

    final WhatsNewController? controller = await WhatsNewController.loadUnseen();
    if (!mounted || controller == null) return;

    await showWhatsNewSheet(
      context,
      sections: controller.sections,
      onDismiss: controller.markSeen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CadenceScaffold(
      navigationShell: widget.navigationShell,
      child: widget.navigationShell,
    );
  }
}