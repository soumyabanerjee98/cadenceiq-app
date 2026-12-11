import 'dart:io';

import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/spring_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class MediaPicker {
  MediaPicker._();

  static final ImagePicker _picker = ImagePicker();

  static Future<File?> pickImageFromGallery() async {
    try {
      final status = await Permission.photos.status;
      if (status == PermissionStatus.permanentlyDenied) {
        openAppSettings();
        return null;
      }
      if (status == PermissionStatus.denied) {
        final newStatus = await Permission.photos.request();
        if (newStatus == PermissionStatus.denied ||
            newStatus == PermissionStatus.permanentlyDenied) {
          return null;
        }
      }
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 2048,
      );

      if (image == null) return null;

      return File(image.path);
    } catch (e) {
      return null;
    }
  }

  static Future<File?> pickImageFromCamera() async {
    try {
      final status = await Permission.camera.status;
      if (status == PermissionStatus.permanentlyDenied) {
        openAppSettings();
        return null;
      }
      if (status == PermissionStatus.denied) {
        final newStatus = await Permission.camera.request();
        if (newStatus == PermissionStatus.denied ||
            newStatus == PermissionStatus.permanentlyDenied) {
          return null;
        }
      }
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 2048,
      );

      if (image == null) return null;

      return File(image.path);
    } catch (e) {
      return null;
    }
  }

  static Future<File?> pickVideo() async {
    try {
      final status = await Permission.videos.status;
      if (status == PermissionStatus.permanentlyDenied) {
        openAppSettings();
        return null;
      }
      if (status == PermissionStatus.denied) {
        final newStatus = await Permission.videos.request();
        if (newStatus == PermissionStatus.denied ||
            newStatus == PermissionStatus.permanentlyDenied) {
          return null;
        }
      }
      final video = await _picker.pickVideo(source: ImageSource.gallery);

      if (video == null) return null;

      return File(video.path);
    } catch (e) {
      return null;
    }
  }

  static Future<File?> showImagePicker(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    return await showSpringBottomSheet<File>(
      context: context,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Camera'),
              onTap: () async {
                final file = await pickImageFromCamera();
                if (ctx.mounted) Navigator.pop(ctx, file);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_outlined,
                color: AppColors.primary,
              ),
              title: const Text('Gallery'),
              onTap: () async {
                final file = await pickImageFromGallery();
                if (ctx.mounted) Navigator.pop(ctx, file);
              },
            ),
            const BottomPadding(),
          ],
        );
      },
    );
  }
}
