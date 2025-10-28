import 'dart:io';
import 'package:flutter/material.dart';

class Image2 extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget? errorWidget;
  final Color? errorIconColor;
  final double? errorIconSize;
  final Widget? placeholderWidget;
  final IconData? placeholderIcon;
  final String? placeholderText;
  final AlignmentGeometry alignment;
  final ImageRepeat repeat;
  final bool isAntiAlias;

  const Image2({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit,
    this.errorWidget,
    this.errorIconColor,
    this.errorIconSize,
    this.placeholderWidget,
    this.placeholderIcon,
    this.placeholderText,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.isAntiAlias = false,
  });

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return _buildErrorWidget();
    }

    if (path.startsWith('assets/')) {
      return _buildAssetImage();
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return _buildNetworkImage();
    }

    return _buildFileImage();
  }

  Widget _buildAssetImage() {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      isAntiAlias: isAntiAlias,
      errorBuilder: (context, error, stackTrace) {
        return _buildErrorWidget();
      },
    );
  }

  Widget _buildNetworkImage() {
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildLoadingWidget(loadingProgress);
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildErrorWidget();
      },
    );
  }

  Widget _buildFileImage() {
    final file = File(path);
    if (!file.existsSync()) {
      return _buildErrorWidget();
    }

    return Image.file(
      file,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      isAntiAlias: isAntiAlias,
      errorBuilder: (context, error, stackTrace) {
        return _buildErrorWidget();
      },
    );
  }

  Widget _buildLoadingWidget(ImageChunkEvent loadingProgress) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: CircularProgressIndicator(
          value: loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!
              : null,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    if (errorWidget != null) {
      return SizedBox(width: width, height: height, child: errorWidget);
    }

    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Icon(
          Icons.broken_image,
          size: errorIconSize ?? 60,
          color: errorIconColor ?? const Color.fromARGB(179, 255, 255, 255),
        ),
      ),
    );
  }
}
