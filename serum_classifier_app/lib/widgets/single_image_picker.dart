/// single_image_picker.dart – Bovine Organic full-card serum upload area with
/// viewfinder guides, automatic tube cropping, Demo Image selector (3 bundled
/// samples), manual Crop, Replace, and Remove actions.
library;

import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../services/inference_service.dart';
import '../theme/app_theme.dart';
import 'spatial_surface.dart';
import 'xfile_image.dart';

class SingleImagePicker extends StatefulWidget {
  final XFile? image;
  final void Function(XFile? original, XFile? cropped) onChanged;
  final ValueChanged<XFile?> onCroppedOnly;

  const SingleImagePicker({
    super.key,
    required this.image,
    required this.onChanged,
    required this.onCroppedOnly,
  });

  @override
  State<SingleImagePicker> createState() => _SingleImagePickerState();
}

class _SingleImagePickerState extends State<SingleImagePicker> {
  static const List<({String asset, String label, String note})> _demoSamples =
      [
    (
      asset: 'assets/images/demo_1.jpeg',
      label: 'Sample #01',
      note: 'Clear serum tube',
    ),
    (
      asset: 'assets/images/demo_2.jpeg',
      label: 'Sample #02',
      note: 'Golden meniscus',
    ),
    (
      asset: 'assets/images/demo_3.jpeg',
      label: 'Sample #03',
      note: 'Field capture',
    ),
  ];

  final _inferenceService = InferenceService();
  bool _isCropping = false;
  bool _manualCropped = false;

  Future<void> _pickAndAutoCrop(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 92);
    if (picked == null) return;

    setState(() {
      _isCropping = true;
      _manualCropped = false;
    });
    try {
      final autoCropped = await _inferenceService.autoCropSerum(picked);
      widget.onChanged(picked, autoCropped);
    } finally {
      if (mounted) {
        setState(() => _isCropping = false);
      }
    }
  }

  Future<void> _loadDemoAsset(String assetPath) async {
    setState(() {
      _isCropping = true;
      _manualCropped = false;
    });
    try {
      final byteData = await rootBundle.load(assetPath);
      final bytes = byteData.buffer.asUint8List();
      XFile rawFile;
      if (kIsWeb) {
        rawFile = XFile.fromData(bytes, name: assetPath.split('/').last);
      } else {
        final dir = await getTemporaryDirectory();
        final fileName =
            'demo_${DateTime.now().millisecondsSinceEpoch}_${assetPath.split('/').last}';
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes, flush: true);
        rawFile = XFile(file.path);
      }
      final autoCropped = await _inferenceService.autoCropSerum(rawFile);
      widget.onChanged(rawFile, autoCropped);
    } finally {
      if (mounted) {
        setState(() => _isCropping = false);
      }
    }
  }

  Future<void> _openDemoPicker() async {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    int selectedIndex = 0;

    final chosenIndex = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Select Demo Serum Tube',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose one of the 3 bundled cattle serum samples, then tap Use Image.',
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: List.generate(_demoSamples.length, (i) {
                    final item = _demoSamples[i];
                    final isSelected = selectedIndex == i;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i < _demoSamples.length - 1 ? 10 : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => setSheetState(() => selectedIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryTeal
                                      .withValues(alpha: isDark ? 0.18 : 0.08)
                                  : (isDark
                                      ? AppColors.darkSurfaceSubtle
                                      : AppColors.surfaceSubtle),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryTeal
                                    : (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.border),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: AspectRatio(
                                        aspectRatio: 0.82,
                                        child: Image.asset(
                                          item.asset,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      Positioned(
                                        top: 6,
                                        right: 6,
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryTeal,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? (isDark
                                            ? AppColors.darkSuccessText
                                            : AppColors.primaryTealDark)
                                        : primaryText,
                                  ),
                                ),
                                Text(
                                  item.note,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(sheetCtx, selectedIndex),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text(
                    'Use Selected Sample',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (chosenIndex != null && mounted) {
      await _loadDemoAsset(_demoSamples[chosenIndex].asset);
    }
  }

  void _showSourceSheet() {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Replace Serum Photo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading: const Icon(Icons.photo_library_rounded,
                    color: AppColors.primaryTeal),
                title: Text('Choose from Gallery',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: primaryText)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndAutoCrop(ImageSource.gallery);
                },
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading: const Icon(Icons.camera_alt_rounded,
                    color: AppColors.primaryTeal),
                title: Text('Take Photo with Camera',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: primaryText)),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAndAutoCrop(ImageSource.camera);
                },
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading: const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.primaryTeal),
                title: Text('Load Demo Image (3 Samples)',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: primaryText)),
                onTap: () {
                  Navigator.pop(ctx);
                  _openDemoPicker();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _manualCrop() async {
    if (widget.image == null) return;
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: widget.image!.path,
      uiSettings: [
        WebUiSettings(context: context),
        AndroidUiSettings(
          toolbarTitle: 'Crop Serum Tube',
          toolbarColor: AppColors.textPrimary,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.primaryTeal,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
        ),
        IOSUiSettings(
          title: 'Crop Serum Tube',
        ),
      ],
    );
    if (croppedFile != null) {
      final croppedImage = kIsWeb
          ? XFile.fromData(
              await croppedFile.readAsBytes(),
              name: widget.image!.name,
            )
          : XFile(croppedFile.path);
      if (mounted) {
        setState(() => _manualCropped = true);
      }
      widget.onCroppedOnly(croppedImage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_isCropping) {
      content = _buildLoadingState();
    } else if (widget.image == null) {
      content = _buildEmptyState();
    } else {
      content = _buildPreviewState();
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: content,
      ),
    );
  }

  Widget _buildCardHeader({required bool loaded}) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Serum Tube',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 2),
            ],
          ),
        ),
        if (loaded)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.emeraldLight.withValues(alpha: 0.18)
                  : AppColors.emeraldSoft,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isDark
                    ? AppColors.emeraldLight.withValues(alpha: 0.35)
                    : AppColors.emeraldMint,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_rounded,
                  size: 13,
                  color: isDark
                      ? AppColors.darkSuccessText
                      : AppColors.primaryTealDark,
                ),
                const SizedBox(width: 4),
                Text(
                  'Loaded',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkSuccessText
                        : AppColors.primaryTealDark,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLoadingState() {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return SpatialCard(
      key: const ValueKey('loading'),
      borderRadius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCardHeader(loaded: false),
          const SizedBox(height: 16),
          Container(
            height: 240,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceSubtle
                  : AppColors.surfaceDropzone,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primaryTeal.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  color: AppColors.primaryTeal,
                  strokeWidth: 2.8,
                ),
                const SizedBox(height: 14),
                Text(
                  'Auto-cropping serum tube...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Framing tube walls & golden meniscus',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return SpatialCard(
      key: const ValueKey('empty'),
      borderRadius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(loaded: false),
          const SizedBox(height: 12),
          // Interactive Optical Dropzone
          GestureDetector(
            onTap: () => _pickAndAutoCrop(ImageSource.gallery),
            child: CustomPaint(
              painter: _DashedRoundedPainter(
                color: isDark
                    ? AppColors.emeraldLight.withValues(alpha: 0.45)
                    : AppColors.emeraldLight.withValues(alpha: 0.65),
                radius: 20,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceSubtle
                      : AppColors.surfaceDropzone,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    // 4 Viewfinder Corner Guides
                    const Positioned.fill(
                      child: _ViewfinderCorners(
                        color: AppColors.primaryTeal,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.emeraldLight.withValues(alpha: 0.15)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.emeraldLight
                                      .withValues(alpha: 0.25)
                                  : AppColors.emeraldMint,
                            ),
                            boxShadow: AppShadows.subtle(context),
                          ),
                          child: Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 28,
                            color: isDark
                                ? AppColors.darkSuccessText
                                : AppColors.primaryTeal,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Tap to Upload Serum Photo',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ensure the golden serum meniscus is clearly visible without flash glare.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Load Demo Image pill button
                        Material(
                          color: isDark
                              ? AppColors.emeraldLight.withValues(alpha: 0.18)
                              : AppColors.primaryTeal.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: _openDemoPicker,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
                                    color: isDark
                                        ? AppColors.darkSuccessText
                                        : AppColors.primaryTealDark,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Load Demo Image',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? AppColors.darkSuccessText
                                          : AppColors.primaryTealDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Gallery & Camera Dual Trigger
          Row(
            children: [
              Expanded(
                child: _SourceButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: () => _pickAndAutoCrop(ImageSource.gallery),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SourceButton(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  onTap: () => _pickAndAutoCrop(ImageSource.camera),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewState() {
    final isDark = AppColors.isDark(context);

    return SpatialCard(
      key: const ValueKey('preview'),
      borderRadius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(loaded: true),
          const SizedBox(height: 12),
          Container(
            height: 230,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF090C10) : const Color(0xFFF5F5F4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? const Color(0xFF27272A) : AppColors.border,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: XFileImage(
                      file: widget.image!,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(10),
                      child: _ViewfinderCorners(
                        color: AppColors.emeraldLight,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTeal,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: AppShadows.subtle(context),
                      ),
                      child: Text(
                        _manualCropped ? 'Tight Crop' : 'Auto-Cropped',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.crop_rounded,
                  label: 'Crop',
                  active: _manualCropped,
                  onTap: _manualCrop,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionButton(
                  icon: Icons.refresh_rounded,
                  label: 'Replace',
                  iconColor: AppColors.primaryTeal,
                  onTap: _showSourceSheet,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() => _manualCropped = false);
                  widget.onChanged(null, null);
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceSubtle
                        : AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          isDark ? const Color(0xFF27272A) : AppColors.border,
                    ),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.hbRose,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Material(
      color: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? const Color(0xFF27272A) : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: AppColors.primaryTeal),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? iconColor;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Material(
      color: active
          ? AppColors.primaryTeal
          : (isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? AppColors.primaryTeal
                  : (isDark ? const Color(0xFF27272A) : AppColors.border),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : (iconColor ?? primaryText),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewfinderCorners extends StatelessWidget {
  final Color color;
  const _ViewfinderCorners({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CornersPainter(color: color),
    );
  }
}

class _CornersPainter extends CustomPainter {
  final Color color;
  _CornersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 14.0;
    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, 0)
        ..lineTo(len, 0),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, len),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - len)
        ..lineTo(0, size.height)
        ..lineTo(len, size.height),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornersPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DashedRoundedPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedRoundedPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 6.0;
    const dashSpace = 5.0;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
