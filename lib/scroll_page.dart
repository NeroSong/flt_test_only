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
            // 获取本次滑动的方向，这个属性不存在
            if (notification.scrollDelta != null) {
              _lastScrollDirection = notification.scrollDelta! < 0
                  ? ScrollDirection.forward
                  : ScrollDirection.reverse;
            }
          } else if (notification is ScrollEndNotification && _isScrolling) {
            _isScrolling = false;
            // 只在滚动结束时检查是否在顶部卡片区域
            final double currentExtent = _scrollController.offset;
            final double maxExtent = maxHeight - minHeight;

            // 只在顶部卡片区域内触发自动展开或收缩
            if (currentExtent <= maxExtent) {
              Future.delayed(const Duration(milliseconds: 10), () {
                final double expandedAmount = maxExtent - currentExtent;

                if (_lastScrollDirection == ScrollDirection.forward) {
                  // 向下滚动
                  print('scroll down');
                  if (expandedAmount > 30) {
                    // 展开超过30px
                    print('auto expand');
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                } else if (_lastScrollDirection == ScrollDirection.reverse) {
                  // 向上滚动
                  print('scroll up');
                  if (expandedAmount < maxExtent - 30) {
                    // 收缩超过30px
                    print('auto collapse');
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
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverHeaderDelegate(
                minHeight: minHeight,
                maxHeight: maxHeight,
                child: Container(
                  color: Colors.blue,
                  child: Stack(
                    children: [
                      const Center(
                        child: Text(
                          '可拉伸的顶部卡片',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 8,
                        child: GestureDetector(
                          onTap: () {
                            print('click');
                            _scrollController.animateTo(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          },
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                size: 18,
                              ),
                            ),
                          ),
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
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
