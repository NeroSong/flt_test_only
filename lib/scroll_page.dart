import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class ScrollPage extends StatefulWidget {
  const ScrollPage({super.key});

  @override
  State<ScrollPage> createState() => _ScrollPageState();
}

class _ScrollPageState extends State<ScrollPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolling = false;
  ScrollDirection _lastScrollDirection = ScrollDirection.idle;
  final double maxHeight = 200.0;
  final double minHeight = 80.0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CustomScroll'),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            _isScrolling = true;
          } else if (notification is ScrollUpdateNotification) {
            if (notification.scrollDelta != null) {
              _lastScrollDirection = notification.scrollDelta! < 0
                  ? ScrollDirection.forward
                  : ScrollDirection.reverse;
            }
          } else if (notification is ScrollEndNotification && _isScrolling) {
            _isScrolling = false;
            final double currentExtent = _scrollController.offset;
            final double maxExtent = maxHeight - minHeight;

            if (currentExtent <= maxExtent) {
              Future.delayed(const Duration(milliseconds: 10), () {
                final double expandedAmount = maxExtent - currentExtent;

                if (_lastScrollDirection == ScrollDirection.forward) {
                  // 向下滚动
                  if (expandedAmount > 20) {
                    // 展开超过20px
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                } else if (_lastScrollDirection == ScrollDirection.reverse) {
                  // 向上滚动
                  if (expandedAmount < maxExtent - 20) {
                    // 收缩超过20px
                    _scrollController.animateTo(
                      maxExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                }
              });
            }
          }
          return true;
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverHeaderDelegate(
                minHeight: minHeight,
                maxHeight: maxHeight,
                child: Container(
                  color: Colors.blue,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: InnerList(
                          maxHeight: maxHeight,
                          minHeight: minHeight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  return Container(
                    height: 80,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '列表项 ${index + 1}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  );
                },
                childCount: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _SliverHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox.expand(
          child: _ShrinkOffsetProvider(
            shrinkOffset: shrinkOffset,
            child: child,
          ),
        );
      },
    );
  }

  @override
  bool shouldRebuild(_SliverHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

class _ShrinkOffsetProvider extends InheritedWidget {
  final double shrinkOffset;

  const _ShrinkOffsetProvider({
    required this.shrinkOffset,
    required Widget child,
  }) : super(child: child);

  static _ShrinkOffsetProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShrinkOffsetProvider>();
  }

  @override
  bool updateShouldNotify(_ShrinkOffsetProvider oldWidget) {
    return shrinkOffset != oldWidget.shrinkOffset;
  }
}

class InnerList extends StatefulWidget {
  final double maxHeight;
  final double minHeight;

  const InnerList({
    Key? key,
    required this.maxHeight,
    required this.minHeight,
  }) : super(key: key);

  @override
  _InnerListState createState() => _InnerListState();
}

class _InnerListState extends State<InnerList> {
  int? selectedRow = 0; // 默认选中第一行

  final List<List<int>> numbers = [
    [1, 2, 3, 4],
    [5, 6, 7, 8],
    [9, 10, 11, 12],
    [13, 14, 15, 16],
  ];

  @override
  Widget build(BuildContext context) {
    final provider = _ShrinkOffsetProvider.of(context);
    final shrinkOffset = provider?.shrinkOffset ?? 0;
    final maxExtent = widget.maxHeight - widget.minHeight;
    final expandRatio = 1 - (shrinkOffset / maxExtent).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.all(8.0),
      child: SizedBox(
        height: widget.maxHeight - shrinkOffset,
        child: ClipRect(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Transform.translate(
              offset: Offset(0, -selectedRow! * 40 * (1 - expandRatio)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(height: 13), // 顶部间距
                  ...numbers.asMap().entries.map((entry) {
                    final rowIndex = entry.key;
                    final row = entry.value;
                    return AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: rowIndex == selectedRow ? 1.0 : expandRatio,
                      child: Container(
                        height: 40,
                        child: buildRow(row, rowIndex),
                      ),
                    );
                  }).toList(),
                  SizedBox(height: 20), // 底部间距
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildRow(List<int> numbers, int rowIndex) {
    return Container(
      decoration: BoxDecoration(
        color: selectedRow == rowIndex ? Colors.blue.withOpacity(0.1) : null,
      ),
      padding: EdgeInsets.symmetric(vertical: 10),
      child: InkWell(
        onTap: () {
          setState(() {
            selectedRow = rowIndex;
          });
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: numbers
              .map((number) => Text(
                    number.toString(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: selectedRow == rowIndex
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color:
                          selectedRow == rowIndex ? Colors.blue : Colors.black,
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}
