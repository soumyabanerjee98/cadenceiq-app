/// Bundled release notes keyed by [version] (semver, no build suffix).
const Map<String, List<String>> kReleaseNotesByVersion = {
  '1.1.0': [
    'Smoother scrolling and safe-area handling across activities and settings.',
    'Settings shows your installed app version.',
    'Clearer error screen when something goes wrong.',
    'Navigation, forms, and lists polished for daily use.',
  ],
};

/// A version label with its bullet list for the what's-new UI.
class ReleaseNoteSection {
  const ReleaseNoteSection({
    required this.version,
    required this.bullets,
  });

  final String version;
  final List<String> bullets;
}

int compareAppVersions(String a, String b) {
  final List<int> pa = _parseVersionParts(a);
  final List<int> pb = _parseVersionParts(b);
  final int length = pa.length > pb.length ? pa.length : pb.length;

  for (int i = 0; i < length; i++) {
    final int av = i < pa.length ? pa[i] : 0;
    final int bv = i < pb.length ? pb[i] : 0;
    if (av != bv) return av.compareTo(bv);
  }
  return 0;
}

List<int> _parseVersionParts(String version) {
  final String core = version.split('+').first.trim();
  return core.split('.').map((part) => int.tryParse(part) ?? 0).toList();
}

/// Release notes for versions after [lastSeen] up to and including [current].
List<ReleaseNoteSection> unseenReleaseNotes({
  required String lastSeen,
  required String current,
}) {
  final List<ReleaseNoteSection> sections = [];

  for (final MapEntry<String, List<String>> entry in kReleaseNotesByVersion.entries) {
    final String version = entry.key;
    if (compareAppVersions(version, lastSeen) <= 0) continue;
    if (compareAppVersions(version, current) > 0) continue;

    final List<String> bullets = entry.value.where((b) => b.trim().isNotEmpty).toList();
    if (bullets.isEmpty) continue;

    sections.add(ReleaseNoteSection(version: version, bullets: bullets));
  }

  sections.sort(
    (ReleaseNoteSection a, ReleaseNoteSection b) =>
        compareAppVersions(b.version, a.version),
  );

  return sections;
}