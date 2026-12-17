import 'package:sai_mate/core/ledger_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sai_mate/core/app_style.dart';
import 'package:sai_mate/core/app_error.dart';
import 'package:sai_mate/domain/shop_models.dart';
import 'package:sai_mate/presentation/shop_controller.dart';
import 'package:sai_mate/presentation/record_management_sheet.dart';
import 'package:sai_mate/presentation/press_feedback.dart';

class ProductRow extends StatelessWidget {
  const ProductRow(this.product, {super.key, this.divider = false});
  final Product product;
  final bool divider;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final critical = product.stock <= 5;
    final low = product.stock <= 10 && !critical;
    return GestureDetector(
      onLongPress: () => showProductManagement(context, product),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            ProductThumbnail(product: product),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${product.salePrice} ${context.currency}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${product.sku.isEmpty ? '' : '${product.sku} · '}${product.stock} ${context.tr('ခု ကျန်', 'left')}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: critical
                    ? const Color(0xFFFFE4DF)
                    : low
                    ? const Color(0xFFFFF0CF)
                    : (dark ? coral : ledgerRed).withValues(alpha: .14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                critical
                    ? context.tr('အရေးကြီး', 'Critical')
                    : low
                    ? context.tr('နည်းနေပြီ', 'Low')
                    : context.tr('အဆင်ပြေ', 'In stock'),
                style: TextStyle(
                  color: critical
                      ? const Color(0xFFB84E48)
                      : low
                      ? const Color(0xFF9A6A16)
                      : (dark ? coral : ledgerRed),
                  fontSize: 9,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductThumbnail extends ConsumerWidget {
  const ProductThumbnail({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
    onTap: withLightImpact(() async {
      final english = context.english;
      final messenger = ScaffoldMessenger.of(context);
      final photoUpdated = context.tr(
        'ပစ္စည်းပုံ ပြောင်းပြီးပါပြီ ✓',
        'Photo updated ✓',
      );
      try {
        final selection = await ProductImagePicker.pick(context);
        if (selection == null || !context.mounted) return;
        await ref
            .read(shopProvider.notifier)
            .updateProductImage(
              product: product,
              imageBytes: selection.bytes,
              imageExtension: selection.extension,
            );
        messenger.showSnackBar(
          SnackBar(content: Text(photoUpdated), backgroundColor: green),
        );
      } catch (error) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(AppErrorMessage.from(error, english: english)),
            backgroundColor: const Color(0xFF9F3A36),
          ),
        );
      }
    }),
    borderRadius: BorderRadius.circular(14),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 42,
          height: 42,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0E8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: product.imageUrl == null
              ? const ProductImageFallback()
              : Image.network(
                  product.imageUrl!,
                  fit: BoxFit.cover,
                  cacheWidth: 128,
                  cacheHeight: 128,
                  filterQuality: FilterQuality.low,
                  errorBuilder: (context, error, stackTrace) =>
                      const ProductImageFallback(),
                ),
        ),
        Positioned(
          right: -3,
          bottom: -3,
          child: Container(
            width: 17,
            height: 17,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: Colors.white,
              size: 9,
            ),
          ),
        ),
      ],
    ),
  );
}

class ProductImageFallback extends StatelessWidget {
  const ProductImageFallback({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: Color(0xfff9e5d8)),
    child: Center(
      child: Icon(
        Icons.inventory_2_rounded,
        color: Color(0xFFC87943),
        size: 25,
      ),
    ),
  );
}

class ProductImageSelection {
  const ProductImageSelection({required this.bytes, required this.extension});

  final Uint8List bytes;
  final String extension;
}

abstract final class ProductImagePicker {
  static Future<ProductImageSelection?> pick(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProductImageSourceSheet(),
    );
    if (source == null) return null;
    final image = await ImagePicker().pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.rear,
      imageQuality: 82,
      maxWidth: 1400,
      maxHeight: 1400,
    );
    if (image == null) return null;
    return ProductImageSelection(
      bytes: await image.readAsBytes(),
      extension: image.name.split('.').last.toLowerCase(),
    );
  }
}

class ProductImageSourceSheet extends StatelessWidget {
  const ProductImageSourceSheet({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: BoxDecoration(
        color: appSurface(context),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 17),
          Text(
            context.tr('ပစ္စည်းပုံ ရွေးချယ်ပါ', 'Select product photo'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ImageSourceOption(
                  icon: Icons.camera_alt_rounded,
                  title: context.tr('ဓာတ်ပုံရိုက်မည်', 'Camera'),
                  color: green,
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ImageSourceOption(
                  icon: Icons.photo_library_rounded,
                  title: context.tr('ဓာတ်ပုံများမှရွေးမည်', 'Gallery'),
                  color: orange,
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class ImageSourceOption extends StatelessWidget {
  const ImageSourceOption({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: withLightImpact(onTap),
    borderRadius: BorderRadius.circular(26),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: color.withValues(alpha: .2)),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 23),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class ProductImagePickerField extends StatelessWidget {
  const ProductImagePickerField({
    super.key,
    required this.selection,
    required this.onTap,
  });

  final ProductImageSelection? selection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: InkWell(
      onTap: withLightImpact(onTap),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 92,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: appCardColor(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: appLineColor(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F6E3),
                borderRadius: BorderRadius.circular(13),
              ),
              child: selection == null
                  ? const ProductImageFallback()
                  : Image.memory(selection!.bytes, fit: BoxFit.cover),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selection == null
                        ? context.tr('ပစ္စည်းပုံ ထည့်မည်', 'Add photo')
                        : context.tr('ပုံရွေးပြီးပါပြီ', 'Photo selected'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr(
                      'ဓာတ်ပုံများမှ ပုံရွေးရန် နှိပ်ပါ',
                      'Tap to select a photo',
                    ),
                    style: TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.add_photo_alternate_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    ),
  );
}
