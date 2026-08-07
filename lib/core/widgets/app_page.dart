import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../constants/app_constants.dart';

/// Responsive page shell: adds safe area + horizontal padding, and centers
/// content on a max-width column on large screens.
///
/// Pass [appBar] to attach one; [scrollable] toggles a scroll view.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.appBar,
    this.child,
    this.children,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppConstants.pagePadding,
    ),
    this.scrollable = true,
    this.backgroundColor,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.maxWidth = AppConstants.pageMaxWidth,
  });

  final PreferredSizeWidget? appBar;
  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry padding;
  final bool scrollable;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final content =
        child ??
        (children != null
            ? Column(children: children!)
            : const SizedBox.shrink());

    final maxWidthBox = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: content),
      ),
    );

    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(MOBILE);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      body: SafeArea(
        child: scrollable
            ? SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: maxWidthBox,
              )
            : maxWidthBox,
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      extendBody: !isDesktop && bottomNavigationBar != null,
    );
  }
}
