import 'package:extended_image/extended_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_fade/image_fade.dart';

class BetterNetworkImage extends StatelessWidget {
  const BetterNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    ImageProvider image = ExtendedNetworkImageProvider(
      url,
      cache: true,
    );

    if (width != null) {
      final double dpr = MediaQuery.devicePixelRatioOf(context);

      image = ResizeImage(
        image,
        width: (width! * dpr).round(),
      );
    }

    return ImageFade(
      image: image,
      width: width,
      height: height,
      fit: fit,
      placeholder: Container(
        color: Colors.grey.shade100,
      ),
      errorBuilder: (context, exception) {
        return Container(
          color: Colors.grey.shade100,
          child: Icon(
            Icons.broken_image_outlined,
            size: 20,
            color: Colors.grey.shade400,
          ),
        );
      },
    );
  }
}