import 'package:flutter/material.dart';
import 'package:medarkan/core/router/app_routes.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_back_button.dart';

class ScreenWrapper extends StatelessWidget {
  const ScreenWrapper({
    required this.child,
    super.key,
    this.appBar,
    this.bottomNavigationBar,
    this.paddedBottomBar = true,
    this.padding = const EdgeInsetsDirectional.all(AppSpacing.xl),
    this.maxWidth = 600.0,
    this.scrollable = true,
    this.backgroundColor,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool paddedBottomBar;
  final EdgeInsetsDirectional padding;
  final double maxWidth;
  final bool scrollable;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(padding: padding, child: child);

    if (scrollable) {
      content = SingleChildScrollView(child: content);
    }

    final resolvedAppBar = _resolveAppBar(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: resolvedAppBar,
      body: SafeArea(
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: content,
          ),
        ),
      ),
      bottomNavigationBar: bottomNavigationBar != null
          ? (paddedBottomBar
              ? SafeArea(
                  child: Align(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                        child: bottomNavigationBar,
                      ),
                    ),
                  ),
                )
              : bottomNavigationBar)
          : null,
    );
  }

  PreferredSizeWidget? _resolveAppBar(BuildContext context) {
    final bar = appBar;
    if (bar == null) return null;
    if (bar is! AppBar) return bar;
    if (bar.leading != null || !bar.automaticallyImplyLeading) return bar;

    if (!AppBackButton.shouldShowBackButton(context)) return bar;

    return AppBar(
      key: bar.key,
      leading: const AppBackButton(fallbackLocation: AppRoutes.home),
      automaticallyImplyLeading: false,
      actions: bar.actions,
      title: bar.title,
      flexibleSpace: bar.flexibleSpace,
      bottom: bar.bottom,
      elevation: bar.elevation,
      scrolledUnderElevation: bar.scrolledUnderElevation,
      shadowColor: bar.shadowColor,
      surfaceTintColor: bar.surfaceTintColor,
      shape: bar.shape,
      backgroundColor: bar.backgroundColor,
      foregroundColor: bar.foregroundColor,
      iconTheme: bar.iconTheme,
      actionsIconTheme: bar.actionsIconTheme,
      primary: bar.primary,
      centerTitle: bar.centerTitle,
      excludeHeaderSemantics: bar.excludeHeaderSemantics,
      titleSpacing: bar.titleSpacing,
      toolbarOpacity: bar.toolbarOpacity,
      bottomOpacity: bar.bottomOpacity,
      toolbarHeight: bar.toolbarHeight,
      leadingWidth: bar.leadingWidth,
      toolbarTextStyle: bar.toolbarTextStyle,
      titleTextStyle: bar.titleTextStyle,
      systemOverlayStyle: bar.systemOverlayStyle,
      forceMaterialTransparency: bar.forceMaterialTransparency,
      clipBehavior: bar.clipBehavior,
    );
  }
}

