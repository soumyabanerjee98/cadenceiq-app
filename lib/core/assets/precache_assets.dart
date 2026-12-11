import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:cadenceiq/core/assets/assets.dart';

/// Preloads raster and SVG assets so they do not decode on first paint.
Future<void> precacheAssetPaths(
  BuildContext context,
  List<String> paths,
) async {
  for (final String path in paths) {
    if (path.endsWith('.svg')) {
      final SvgAssetLoader loader = SvgAssetLoader(path);
      await svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    } else {
      await precacheImage(AssetImage(path), context);
    }
  }
}

/// Assets shown on splash, dashboard app bar, Strava connect, or onboarding.
Future<void> precacheCriticalAppImages(BuildContext context) {
  return precacheAssetPaths(context, AppImages.criticalPrecachePaths);
}