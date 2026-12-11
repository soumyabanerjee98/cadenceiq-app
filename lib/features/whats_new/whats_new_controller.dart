import 'package:cadenceiq/core/constants/release_notes.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Loads unseen release notes and persists [lastSeenVersion] after dismiss.
class WhatsNewController {
  WhatsNewController({
    required this.currentVersion,
    required this.sections,
  });

  final String currentVersion;
  final List<ReleaseNoteSection> sections;

  /// Returns payload when the what's-new UI should be shown; otherwise `null`.
  static Future<WhatsNewController?> loadUnseen() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    final String current = info.version;

    final String? lastSeen = await LocalStorage.getLastSeenVersion();

    if (lastSeen == null) {
      await LocalStorage.setLastSeenVersion(current);
      return null;
    }

    if (lastSeen == current) {
      return null;
    }

    final List<ReleaseNoteSection> sections = unseenReleaseNotes(
      lastSeen: lastSeen,
      current: current,
    );

    if (sections.isEmpty) {
      await LocalStorage.setLastSeenVersion(current);
      return null;
    }

    return WhatsNewController(
      currentVersion: current,
      sections: sections,
    );
  }

  Future<void> markSeen() async {
    await LocalStorage.setLastSeenVersion(currentVersion);
  }
}