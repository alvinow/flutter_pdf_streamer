import 'package:flutter/material.dart';

/// Responsive layout widget that adapts UI based on screen size
///
/// Provides different layouts for mobile, tablet, and desktop breakpoints
/// to ensure optimal user experience across all device types.
class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < BreakPoints.mobile) {
          return mobile;
        } else if (constraints.maxWidth < BreakPoints.tablet) {
          return tablet ?? mobile;
        } else {
          return desktop;
        }
      },
    );
  }
}

/// Screen size breakpoints for responsive design
class BreakPoints {
  static const double mobile = 768.0;
  static const double tablet = 1024.0;
  static const double desktop = 1200.0;
}

/// Responsive helper widget for conditional rendering
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, ScreenType screenType) builder;

  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        ScreenType screenType;

        if (constraints.maxWidth < BreakPoints.mobile) {
          screenType = ScreenType.mobile;
        } else if (constraints.maxWidth < BreakPoints.tablet) {
          screenType = ScreenType.tablet;
        } else {
          screenType = ScreenType.desktop;
        }

        return builder(context, screenType);
      },
    );
  }
}

/// Screen type enumeration
enum ScreenType {
  mobile,
  tablet,
  desktop,
}

/// Extension to get responsive values
extension ResponsiveExtension on BuildContext {
  /// Get the current screen type
  ScreenType get screenType {
    final width = MediaQuery.of(this).size.width;

    if (width < BreakPoints.mobile) {
      return ScreenType.mobile;
    } else if (width < BreakPoints.tablet) {
      return ScreenType.tablet;
    } else {
      return ScreenType.desktop;
    }
  }

  /// Check if current screen is mobile
  bool get isMobile => screenType == ScreenType.mobile;

  /// Check if current screen is tablet
  bool get isTablet => screenType == ScreenType.tablet;

  /// Check if current screen is desktop
  bool get isDesktop => screenType == ScreenType.desktop;

  /// Get responsive value based on screen type
  T responsive<T>({
    required T mobile,
    T? tablet,
    required T desktop,
  }) {
    switch (screenType) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet ?? mobile;
      case ScreenType.desktop:
        return desktop;
    }
  }
}

/// Responsive padding widget
class ResponsivePadding extends StatelessWidget {
  final Widget child;
  final EdgeInsets? mobile;
  final EdgeInsets? tablet;
  final EdgeInsets? desktop;

  const ResponsivePadding({
    super.key,
    required this.child,
    this.mobile,
    this.tablet,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: context.responsive(
        mobile: mobile ?? const EdgeInsets.all(8.0),
        tablet: tablet ?? const EdgeInsets.all(16.0),
        desktop: desktop ?? const EdgeInsets.all(24.0),
      ),
      child: child,
    );
  }
}

/// Responsive spacing widget
class ResponsiveSpacing extends StatelessWidget {
  final double? mobile;
  final double? tablet;
  final double? desktop;
  final Axis direction;

  const ResponsiveSpacing({
    super.key,
    this.mobile,
    this.tablet,
    this.desktop,
    this.direction = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    final size = context.responsive(
      mobile: mobile ?? 8.0,
      tablet: tablet ?? 12.0,
      desktop: desktop ?? 16.0,
    );

    return SizedBox(
      width: direction == Axis.horizontal ? size : null,
      height: direction == Axis.vertical ? size : null,
    );
  }
}