import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/images/photo_compressor.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/feedback_views.dart';
import '../../../shared/widgets/shop_image.dart';
import '../../../shared/widgets/skeleton.dart';
import '../application/shops_controller.dart';
import '../domain/shop.dart';
import 'widgets/onboarding_steps.dart';

/// First, cheap pass by the picker (native, keeps memory low for big camera photos). The real shrinking is
/// [PhotoCompressor] (1280 px, JPEG): its output is what's previewed and uploaded.
const _pickMaxSide = 1600.0;
const _pickQuality = 90;
const _maxBytes = 4 * 1024 * 1024;

/// Picks images. Swapped out in tests.
final imagePickerProvider = Provider<ImagePicker>((_) => ImagePicker());

/// Manage a shop's photos: add (gallery or camera), drag to reorder (first =
/// cover), view full screen, make cover, delete. With [onboarding] it is step 2
/// of adding a shop and shows a "Next" button.
class PhotosScreen extends ConsumerWidget {
  const PhotosScreen({super.key, required this.shopId, this.onboarding = false});

  final String shopId;
  final bool onboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopByIdProvider(shopId));
    final l = context.l10n;
    return switch (shop) {
      AsyncValue(:final value?) => _Photos(shop: value, onboarding: onboarding),
      AsyncValue(hasValue: true) => Scaffold(
        appBar: AppBar(title: Text(l.photos)),
        body: EmptyState(icon: Icons.search_off_rounded, title: l.shopNotFound, message: l.shopNotInAccount),
      ),
      AsyncValue(:final error?) => Scaffold(
        appBar: AppBar(title: Text(l.photos)),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(myShopsProvider)),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(l.photos)),
        body: GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: List.generate(6, (_) => const Skeleton(radius: 14)),
        ),
      ),
    };
  }
}

/// A photo picked on the device and being (or failed to be) uploaded.
class _Pending {
  _Pending(this.key, this.bytes, this.filename, this.contentType);

  /// The compressed photo: what the tile previews and what is uploaded.
  final int key;
  final Uint8List bytes;
  final String filename;
  final String contentType;
  double progress = 0;
  ApiException? error;
}

class _Photos extends ConsumerStatefulWidget {
  const _Photos({required this.shop, required this.onboarding});

  final Shop shop;
  final bool onboarding;

  @override
  ConsumerState<_Photos> createState() => _PhotosState();
}

class _PhotosState extends ConsumerState<_Photos> {
  final List<_Pending> _pending = [];
  bool _uploading = false;
  bool _preparing = false;
  int _nextKey = 0;

  Shop get shop => widget.shop;
  int get _remaining => Shop.maxPhotos - shop.photos.length - _pending.length;

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  // --- Adding -----------------------------------------------------------------

  Future<void> _add() async {
    final l = context.l10n;
    if (_remaining <= 0) {
      _toast(l.photoLimit(Shop.maxPhotos));
      return;
    }
    final source = kIsWeb ? ImageSource.gallery : await _chooseSource();
    if (source == null) return;

    final picker = ref.read(imagePickerProvider);
    final List<XFile> files;
    try {
      if (source == ImageSource.camera) {
        final f = await picker.pickImage(
          source: ImageSource.camera,
          maxWidth: _pickMaxSide,
          maxHeight: _pickMaxSide,
          imageQuality: _pickQuality,
        );
        files = [?f];
      } else {
        files = await picker.pickMultiImage(
          maxWidth: _pickMaxSide,
          maxHeight: _pickMaxSide,
          imageQuality: _pickQuality,
          limit: _remaining > 1 ? _remaining : null,
        );
      }
    } on PlatformException catch (e) {
      _toast(e.code.contains('denied') ? l.photoAccessDenied : l.photoOpenFailed);
      return;
    }
    if (files.isEmpty || !mounted) return;

    final accepted = files.take(_remaining).toList();
    if (accepted.length < files.length) _toast(l.photosPartlyAdded(accepted.length, Shop.maxPhotos));

    final compressor = ref.read(photoCompressorProvider);
    var before = 0, after = 0;
    setState(() => _preparing = true);
    try {
      for (final f in accepted) {
        final CompressedPhoto photo;
        try {
          photo = await compressor.compress(await f.readAsBytes());
        } catch (_) {
          _toast(l.photoBadType(f.name)); // e.g. HEIC/GIF the device can't decode
          continue;
        }
        if (photo.bytes.length > _maxBytes) {
          _toast(l.photoTooLarge(f.name));
          continue;
        }
        before += photo.originalSize;
        after += photo.bytes.length;
        if (!mounted) return;
        // Each photo appears (as its compressed version) as soon as it's ready.
        setState(() => _pending.add(_Pending(_nextKey++, photo.bytes, _jpegName(f.name), CompressedPhoto.contentType)));
        _drain();
      }
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
    if (mounted && after > 0 && after < before) _toast(l.photosCompressed(formatBytes(before), formatBytes(after)));
  }

  /// "IMG_2041.HEIC" → "IMG_2041.jpg"; a blank name (some web pickers) gets one.
  static String _jpegName(String original) {
    final name = original.trim();
    if (name.isEmpty) return 'photo-${DateTime.now().millisecondsSinceEpoch}.jpg';
    final dot = name.lastIndexOf('.');
    return '${dot > 0 ? name.substring(0, dot) : name}.jpg';
  }

  Future<ImageSource?> _chooseSource() => showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(context.l10n.takePhoto),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(context.l10n.chooseFromGallery),
            subtitle: Text(context.l10n.selectSeveral),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  /// Uploads waiting photos one at a time (gentle on slow connections).
  Future<void> _drain() async {
    if (_uploading) return;
    _uploading = true;
    final controller = ref.read(myShopsProvider.notifier);
    try {
      while (mounted) {
        final next = _pending.where((p) => p.error == null).firstOrNull;
        if (next == null) break;
        try {
          await controller.uploadPhoto(
            shop.id,
            bytes: next.bytes,
            filename: next.filename,
            contentType: next.contentType,
            onProgress: (v) {
              if (mounted) setState(() => next.progress = v);
            },
          );
          if (mounted) setState(() => _pending.remove(next));
        } on ApiException catch (e) {
          if (mounted) setState(() => next.error = e);
        }
      }
    } finally {
      _uploading = false;
    }
  }

  void _retry(_Pending p) {
    setState(() {
      p
        ..error = null
        ..progress = 0;
    });
    _drain();
  }

  // --- Existing photos -----------------------------------------------------------

  Future<void> _reorder(List<String> ids) async {
    HapticFeedback.selectionClick();
    try {
      await ref.read(myShopsProvider.notifier).reorderPhotos(shop.id, ids);
    } on ApiException catch (e) {
      if (mounted) _toast(context.l10n.apiError(e));
    }
  }

  Future<void> _makeCover(ShopPhoto photo) async {
    await _reorder([photo.id, ...shop.photos.map((p) => p.id).where((id) => id != photo.id)]);
    if (mounted) _toast(context.l10n.coverUpdated);
  }

  Future<void> _delete(ShopPhoto photo) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deletePhotoTitle),
        content: Text(l.deletePhotoBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(myShopsProvider.notifier).deletePhoto(shop.id, photo.id);
      if (mounted) _toast(l.photoDeleted);
    } on ApiException catch (e) {
      if (mounted) _toast(l.apiError(e));
    }
  }

  void _openActions(int index) {
    final photo = shop.photos[index];
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.fullscreen_rounded),
              title: Text(l.view),
              onTap: () {
                Navigator.pop(sheet);
                _view(index);
              },
            ),
            if (index != 0)
              ListTile(
                leading: const Icon(Icons.star_outline_rounded),
                title: Text(l.makeCover),
                subtitle: Text(l.makeCoverHint),
                onTap: () {
                  Navigator.pop(sheet);
                  _makeCover(photo);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              title: Text(l.delete, style: const TextStyle(color: AppColors.danger)),
              onTap: () {
                Navigator.pop(sheet);
                _delete(photo);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _view(int index) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _PhotoViewer(photos: shop.photos, initial: index),
    ),
  );

  void _next() => context.go('/shop/${shop.id}/location?onboarding=1');

  // --- UI -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photos = shop.photos;
    final busy = _pending.any((p) => p.error == null);
    final total = photos.length + _pending.length;
    final l = context.l10n;

    final grid = SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      delegate: SliverChildListDelegate([
        for (var i = 0; i < photos.length; i++)
          _DraggablePhoto(
            key: ValueKey(photos[i].id),
            photo: photos[i],
            isCover: i == 0,
            onTap: () => _openActions(i),
            onDrop: (draggedId) {
              // The dropped photo takes the target's place (moving forward or back).
              final ids = photos.map((p) => p.id).toList();
              final from = ids.indexOf(draggedId);
              if (from < 0 || from == i) return;
              ids
                ..removeAt(from)
                ..insert(i, draggedId);
              _reorder(ids);
            },
          ),
        for (final p in _pending)
          _PendingTile(
            key: ValueKey('pending-${p.key}'),
            pending: p,
            onRetry: () => _retry(p),
            onRemove: () => setState(() => _pending.remove(p)),
          ),
        if (_remaining > 0) _AddTile(onTap: _add, busy: _preparing),
      ]),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onboarding ? l.addPhotos : l.photos),
        actions: [
          if (!widget.onboarding && _remaining > 0)
            IconButton(tooltip: l.addPhotos, onPressed: _add, icon: const Icon(Icons.add_a_photo_outlined)),
        ],
      ),
      bottomNavigationBar: widget.onboarding
          ? OnboardingBar(
              primaryLabel: photos.isEmpty ? l.skipForNow : l.nextMapLocation,
              primaryKey: const Key('photos-next'),
              outlinedPrimary: photos.isEmpty,
              onPrimary: busy ? null : _next,
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverList.list(
              children: [
                if (widget.onboarding) ...[const OnboardingSteps(current: 1), const SizedBox(height: 16)],
                Text(
                  photos.isEmpty && _pending.isEmpty ? l.photosIntroEmpty : l.photosIntro,
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  l.photosCount(total, Shop.maxPhotos),
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          if (photos.isEmpty && _pending.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: _EmptyPhotos(onAdd: _add)),
            )
          else
            SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 16), sliver: grid),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _EmptyPhotos extends StatelessWidget {
  const _EmptyPhotos({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEF2FF),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const Key('photos-add-empty'),
        borderRadius: BorderRadius.circular(20),
        onTap: onAdd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.add_a_photo_outlined, size: 32, color: AppColors.brand),
              ),
              const SizedBox(height: 14),
              Text(context.l10n.addPhotos, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                kIsWeb ? context.l10n.choosePhotosComputer : context.l10n.takeOrChoose,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A photo tile you can long-press and drop onto another tile to move it there.
class _DraggablePhoto extends StatelessWidget {
  const _DraggablePhoto({
    super.key,
    required this.photo,
    required this.isCover,
    required this.onTap,
    required this.onDrop,
  });

  final ShopPhoto photo;
  final bool isCover;
  final VoidCallback onTap;
  final void Function(String draggedId) onDrop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final tile = _PhotoTile(photo: photo, isCover: isCover, onTap: onTap);
        return DragTarget<String>(
          onWillAcceptWithDetails: (d) => d.data != photo.id,
          onAcceptWithDetails: (d) => onDrop(d.data),
          builder: (context, candidates, _) {
            final hovering = candidates.isNotEmpty;
            return LongPressDraggable<String>(
              data: photo.id,
              hapticFeedbackOnStart: true,
              feedback: SizedBox(
                width: size.width * 1.08,
                height: size.height * 1.08,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(14),
                  child: ShopImage(url: photo.url, radius: 14),
                ),
              ),
              childWhenDragging: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 2),
                  color: AppColors.neutralBg,
                ),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                // Drawn on top, so the tile keeps its size while highlighted.
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: hovering ? AppColors.brand : Colors.transparent, width: 3),
                ),
                child: tile,
              ),
            );
          },
        );
      },
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo, required this.isCover, required this.onTap});

  final ShopPhoto photo;
  final bool isCover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ShopImage(url: photo.url, radius: 14),
        if (isCover)
          Positioned(
            left: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded, size: 12, color: AppColors.accent),
                  const SizedBox(width: 3),
                  Text(
                    context.l10n.cover,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        Material(
          type: MaterialType.transparency,
          child: InkWell(borderRadius: BorderRadius.circular(14), onTap: onTap),
        ),
      ],
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({super.key, required this.pending, required this.onRetry, required this.onRemove});

  final _Pending pending;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final failed = pending.error != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(pending.bytes, fit: BoxFit.cover, gaplessPlayback: true),
          ColoredBox(color: Colors.black.withValues(alpha: failed ? 0.6 : 0.4)),
          if (!failed)
            Positioned(
              left: 6,
              bottom: 6,
              child: Text(
                formatBytes(pending.bytes.length),
                key: ValueKey('pending-size-${pending.key}'),
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          if (failed)
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.apiError(pending.error!),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: context.l10n.retry,
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                      ),
                      IconButton(
                        tooltip: context.l10n.remove,
                        onPressed: onRemove,
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Center(
              child: SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  value: pending.progress > 0 && pending.progress < 1 ? pending.progress : null,
                  strokeWidth: 4,
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap, this.busy = false});
  final VoidCallback onTap;

  /// Photos are being made smaller.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEEF2FF),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const Key('photos-add-tile'),
        borderRadius: BorderRadius.circular(14),
        onTap: busy ? null : onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3))
            else
              const Icon(Icons.add_rounded, color: AppColors.brand, size: 30),
            const SizedBox(height: 4),
            Text(
              context.l10n.add,
              style: const TextStyle(color: AppColors.brand, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initial});

  final List<ShopPhoto> photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _page = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} / ${widget.photos.length}', style: const TextStyle(color: Colors.white)),
      ),
      body: PageView.builder(
        controller: _page,
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => InteractiveViewer(
          maxScale: 4,
          child: Center(child: Image.network(widget.photos[i].url, fit: BoxFit.contain)),
        ),
      ),
    );
  }
}
