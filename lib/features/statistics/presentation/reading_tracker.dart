import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// تُحتسب القراءة عند بلوغ نهاية الصفحة بعد مدة تناسب عدد آياتها.
class ReadingTracker extends StatefulWidget {
  const ReadingTracker({
    super.key,
    required this.ayahCount,
    required this.onRead,
    required this.child,
  });
  final int ayahCount;
  final VoidCallback onRead;
  final Widget child;
  @override
  State<ReadingTracker> createState() => _ReadingTrackerState();
}

class _ReadingTrackerState extends State<ReadingTracker> {
  late final Timer _timer;
  bool _waited = false, _atEnd = false, _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(seconds: math.max(5, widget.ayahCount * 2)), () {
      _waited = true;
      _check();
    });
  }

  bool _update(ScrollMetrics m) {
    _atEnd = m.extentAfter < 40;
    _check();
    return false;
  }

  void _check() {
    if (_done || !_waited || !_atEnd) return;
    _done = true;
    widget.onRead();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _update(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _update(n.metrics),
          child: widget.child,
        ),
      );
}
