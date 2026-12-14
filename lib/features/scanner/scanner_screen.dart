import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/config/app_theme.dart';
import '../../core/ui/state_views.dart';
import '../../core/ui/pill_chip.dart';
import '../../core/config/app_router.dart';
import '../../core/services/capture_service.dart';
import '../../core/services/providers.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scanLineAnimation;

  bool _isAnalyzing = true;
  bool _flashOn = false;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scanLineAnimation = Tween<double>(begin: 0.15, end: 0.75).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Stop primary "Analyzing..." pulsing text after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _addManualItem() {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
          ),
          title: const Text('Add Ingredient'),
          content: TextField(
            controller: textController,
            decoration: const InputDecoration(
              hintText: 'Enter ingredient name (e.g. Onion)',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: context.appColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final name = textController.text.trim();
                if (name.isNotEmpty) {
                  ref
                      .read(detectedIngredientsProvider.notifier)
                      .addIngredient(name);
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(80, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _capture(CaptureSource source) async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);
    final result = await ref.read(captureServiceProvider).capture(source);
    if (!mounted) return;
    setState(() {
      _isCapturing = false;
      _isAnalyzing = false;
    });

    switch (result.status) {
      case CaptureStatus.success:
        ref
            .read(capturedScanProvider.notifier)
            .set(
              CapturedScan(
                bytes: result.bytes!,
                label: result.label ?? 'captured.jpg',
                source: source,
              ),
            );
        context.push(AppRouter.scanResult);
      case CaptureStatus.cancelled:
        _showMessage('No photo selected.');
      case CaptureStatus.permissionDenied:
        await _showCaptureProblem(
          title: 'Camera or photo access is off',
          message:
              'Turn on camera and photo access for ScanDish in your device settings, then try again.',
          retry: () => _capture(source),
        );
      case CaptureStatus.unavailable:
        await _showCaptureProblem(
          title: 'Capture is not available',
          message:
              result.message ??
              'This device cannot open the camera or gallery.',
          retryLabel: source == CaptureSource.camera
              ? 'Use gallery'
              : 'Try again',
          retry: () => _capture(
            source == CaptureSource.camera ? CaptureSource.gallery : source,
          ),
        );
      case CaptureStatus.failed:
        _showMessage(
          result.message ?? 'The photo could not be taken. Please try again.',
          onRetry: () => _capture(source),
        );
    }
  }

  void _showMessage(String message, {VoidCallback? onRetry}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: onRetry == null
            ? null
            : SnackBarAction(label: 'Retry', onPressed: onRetry),
      ),
    );
  }

  Future<void> _showCaptureProblem({
    required String title,
    required String message,
    String retryLabel = 'Try again',
    VoidCallback? retry,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
          ),
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            if (retry != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  retry();
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(96, 48),
                ),
                child: Text(retryLabel),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final detected = ref.watch(detectedIngredientsProvider);
    final capture = ref.watch(capturedScanProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Simulated camera feed background
          Positioned.fill(
            child: Opacity(
              opacity: 0.8,
              // Shows the latest capture, or a bundled stand-in before the first
              // photo so the screen is never empty.
              child: capture == null
                  ? AppImage(
                      url: 'assets/images/scanner/fridge-ingredients.jpg',
                      fit: BoxFit.cover,
                    )
                  : Image.memory(
                      capture.bytes,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
            ),
          ),

          // 2. Overlay Gradients for readability
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black54, Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 280,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black54, Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
          ),

          // 3. Focused Brackets
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.7,
              height: MediaQuery.of(context).size.height * 0.45,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.transparent),
              ),
              child: CustomPaint(painter: ScannerFocusBracketPainter()),
            ),
          ),

          // 4. Moving Scanner Line
          AnimatedBuilder(
            animation: _scanLineAnimation,
            builder: (context, child) {
              return Positioned(
                top:
                    MediaQuery.of(context).size.height *
                    _scanLineAnimation.value,
                left: MediaQuery.of(context).size.width * 0.15,
                right: MediaQuery.of(context).size.width * 0.15,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.primaryTealContainer,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        context.appColors.primaryTealContainer,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // 5. TOP Action Bar: Arrow Back, "Scanner" Title, Help Button
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.black26,
                    child: IconButton(
                      tooltip: 'Go back',
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                  ),
                  // White on the top scrim: teal over food photos did not keep
                  // enough contrast.
                  Text(
                    'Scanner',
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.black26,
                    child: IconButton(
                      tooltip: 'How scanning works',
                      icon: const Icon(Icons.help_outline, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 6. Analyzing Text Indicator
          if (_isAnalyzing)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.22,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.radar,
                        color: context.appColors.primaryTealContainer,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ANALYZING INGREDIENTS...',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 7. Detected Item Overlays (Floating Labels on the screen matching exact tomatoes/basil overlay)
          Positioned(
            top: MediaQuery.of(context).size.height * 0.42,
            left: MediaQuery.of(context).size.width * 0.32,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: context.appColors.primaryTealContainer,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.primaryTealContainer,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Roma Tomato',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.58,
            right: MediaQuery.of(context).size.width * 0.24,
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: context.appColors.primaryTealContainer,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: context.appColors.primaryTealContainer,
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Fresh Basil',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 8. Camera Controls Overlay (Flash, Shutter, Gallery)
          Positioned(
            bottom: 220,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Flash Toggle
                  Semantics(
                    button: true,
                    label: _flashOn ? 'Turn flash off' : 'Turn flash on',
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _flashOn = !_flashOn;
                        });
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Icon(
                          _flashOn ? Icons.flash_on : Icons.flash_off,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // Shutter Button
                  Semantics(
                    button: true,
                    label: 'Take photo of ingredients',
                    child: GestureDetector(
                      onTap: () => _capture(CaptureSource.camera),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: const Center(
                          child: CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Gallery Library
                  Semantics(
                    button: true,
                    label: 'Choose photo from gallery',
                    child: GestureDetector(
                      onTap: () => _capture(CaptureSource.gallery),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.photo_library,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 9. Detected Items Drawer (Bottom Sheet Card)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Center drag indicator
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: context.appColors.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Detected (${detected.length})',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          ref
                              .read(detectedIngredientsProvider.notifier)
                              .clear();
                        },
                        child: Text(
                          'Clear All',
                          style: TextStyle(
                            color: context.appColors.primaryTeal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Horizontal Scroll Chips
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ...detected.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 10.0),
                            child: PillChip(
                              label: item,
                              isSelected: true,
                              leading: Icon(
                                Icons.check_circle,
                                color: context.appColors.primaryTeal,
                                size: 16,
                              ),
                            ),
                          );
                        }),

                        // Add Manual Item Button Chip
                        GestureDetector(
                          onTap: _addManualItem,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: context.appColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: context.appColors.outlineVariant,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.add,
                                  color: context.appColors.textPrimary,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Add Item',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Action Button "Find Recipes"
                  ElevatedButton.icon(
                    onPressed: () {
                      context.push(AppRouter.scanResult);
                    },
                    icon: const Icon(
                      Icons.restaurant_menu,
                      color: Colors.white,
                    ),
                    label: const Text('Find Recipes'),
                  ),
                ],
              ),
            ),
          ),
          if (_isCapturing)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      const Text(
                        'Opening capture...',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Custom Painter for scanner brackets
class ScannerFocusBracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    const len = 30.0;

    // Top-Left corner
    canvas.drawLine(const Offset(0, 0), const Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, len), paint);

    // Top-Right corner
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);

    // Bottom-Left corner
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(0, size.height - len),
      paint,
    );

    // Bottom-Right corner
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
