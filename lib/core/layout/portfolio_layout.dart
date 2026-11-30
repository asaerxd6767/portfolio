import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';

import '../../core/responsive/responsive_builder.dart';
import '../../core/layout/sidebar.dart';

class PortfolioNavScope extends InheritedWidget {
  const PortfolioNavScope({
    super.key,
    required this.scrollToLabel,
    required super.child,
  });

  final void Function(String label) scrollToLabel;

  static PortfolioNavScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PortfolioNavScope>();

  @override
  bool updateShouldNotify(PortfolioNavScope oldWidget) =>
      scrollToLabel != oldWidget.scrollToLabel;
}

class PortfolioLayout extends StatefulWidget {
  const PortfolioLayout({
    super.key,
    required this.sections,
    required this.sectionBuilders,
  });

  final List<SidebarSection> sections;
  final List<Widget Function(BuildContext, int)> sectionBuilders;

  @override
  State<PortfolioLayout> createState() => _PortfolioLayoutState();
}

class _PortfolioLayoutState extends State<PortfolioLayout> {
  late final ScrollController _scrollController;
  int _activeSection = 0;
  final List<GlobalKey> _sectionKeys = [];
  bool _isProgrammaticScroll = false;
  int _scrollRequestId = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _sectionKeys.addAll(
      List.generate(widget.sections.length, (_) => GlobalKey()),
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isProgrammaticScroll) return;

    final scrollOffset = _scrollController.offset;
    final viewportHeight = _scrollController.position.viewportDimension;
    // Probe point ~30% down the viewport: the last section whose top is above
    // this point is the active one.
    final probe = scrollOffset + viewportHeight * 0.3;

    int? activeIndex;
    for (int i = 0; i < _sectionKeys.length; i++) {
      final context = _sectionKeys[i].currentContext;
      if (context == null) continue;

      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;

      final viewport = RenderAbstractViewport.of(box);
      final top = viewport.getOffsetToReveal(box, 0).offset;
      if (top <= probe) activeIndex = i;
    }

    if (activeIndex != null && _activeSection != activeIndex) {
      setState(() => _activeSection = activeIndex!);
    }
  }

  void _scrollToSection(int index) {
    if (index < 0 || index >= _sectionKeys.length) return;

    final context = _sectionKeys[index].currentContext;
    if (context != null) {
      _performScroll(context, index);
      return;
    }

    // Section not laid out yet — retry after the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _sectionKeys[index].currentContext;
      if (ctx != null) _performScroll(ctx, index);
    });
  }

  void _performScroll(BuildContext context, int index) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;

    setState(() {
      _isProgrammaticScroll = true;
      _activeSection = index;
    });

    // Compute the exact scroll offset ourselves. This is more reliable than
    // Scrollable.ensureVisible when the section is wrapped in nested
    // scrollables/constraints.
    final viewport = RenderAbstractViewport.of(box);
    final target = viewport.getOffsetToReveal(box, 0.02).offset;

    if (!_scrollController.hasClients) {
      setState(() => _isProgrammaticScroll = false);
      return;
    }

    final position = _scrollController.position;
    final clampedTarget = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );

    // Ignore completion callbacks from superseded scroll animations.
    final requestId = ++_scrollRequestId;

    _scrollController
        .animateTo(
          clampedTarget,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        )
        .whenComplete(() {
      if (mounted && requestId == _scrollRequestId) {
        setState(() => _isProgrammaticScroll = false);
      }
    });
  }

  void _scrollToLabel(String label) {
    final index = widget.sections.indexWhere((s) => s.label == label);
    if (index >= 0) _scrollToSection(index);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildMobile(),
      tablet: _buildTablet(),
      desktop: _buildDesktop(),
    );
  }

  Widget _buildDesktop() {
    return Row(
      children: [
        Sidebar(
          sections: widget.sections,
          activeSection: _activeSection,
          onSectionTap: _scrollToSection,
        ),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildTablet() {
    return Column(
      children: [
        _buildMobileNav(),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildMobile() {
    return Column(
      children: [
        _buildMobileNav(),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildMobileNav() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111827) : Colors.white,
          border: Border(
            bottom: BorderSide(
              color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB),
            ),
          ),
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: widget.sections.length,
          itemBuilder: (context, index) {
            final section = widget.sections[index];
            final isActive = index == _activeSection;

            return GestureDetector(
              onTap: () => _scrollToSection(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      section.icon,
                      size: 20,
                      color: isActive
                          ? const Color(0xFF4F46E5)
                          : (isDark
                                ? const Color(0xFF9CA3AF)
                                : const Color(0xFF6B7280)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      section.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                        color: isActive
                            ? const Color(0xFF4F46E5)
                            : (isDark
                                  ? const Color(0xFF9CA3AF)
                                  : const Color(0xFF6B7280)),
                      ),
                    ),
                    if (isActive) ...[
                      const SizedBox(height: 2),
                      Container(
                        width: 20,
                        height: 2,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4F46E5),
                          borderRadius: BorderRadius.all(Radius.circular(1)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isDark ? const Color(0xFF030712) : const Color(0xFFF9FAFB),
      child: PortfolioNavScope(
        scrollToLabel: _scrollToLabel,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.mouse,
              PointerDeviceKind.touch,
              PointerDeviceKind.trackpad,
            },
          ),
          // Build every section eagerly so all navigation targets exist and
          // can be measured. A lazy ListView.builder only builds sections near
          // the viewport, which made nav taps / "View Projects" do nothing.
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
            child: Column(
              children: List.generate(widget.sectionBuilders.length, (index) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Breakpoints.maxContentWidth,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Container(
                        key: _sectionKeys[index],
                        child: Builder(
                          builder: (context) =>
                              widget.sectionBuilders[index](context, index),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
