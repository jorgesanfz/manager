import 'package:flutter/material.dart';

enum DeviceFormFactor { phone, tablet, wideTablet }

class Breakpoints {
  static const double tablet = 640;
  static const double wideTablet = 1040;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  DeviceFormFactor get formFactor {
    final w = screenWidth;
    if (w >= Breakpoints.wideTablet) return DeviceFormFactor.wideTablet;
    if (w >= Breakpoints.tablet) return DeviceFormFactor.tablet;
    return DeviceFormFactor.phone;
  }

  bool get isPhone => screenWidth < Breakpoints.tablet;
  bool get isTablet => screenWidth >= Breakpoints.tablet;
  bool get isWideTablet => screenWidth >= Breakpoints.wideTablet;
}

/// Shows a full-height draggable bottom sheet on phones and a sleek centered
/// dialog on tablets (iPad / Android tablets).
Future<T?> showAdaptiveModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxDialogWidth = 560,
}) {
  if (context.isTablet) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(
            color: Theme.of(ctx).colorScheme.outline,
            width: 2,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxDialogWidth,
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
          ),
          child: builder(ctx),
        ),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
      side: BorderSide(
        color: Theme.of(context).colorScheme.outline,
        width: 2,
      ),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.90,
        ),
        child: builder(ctx),
      ),
    ),
  );
}
