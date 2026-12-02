import 'package:flutter/cupertino.dart' show CupertinoPageTransition;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// A page that, on iPhone, can be swiped back from anywhere on the screen.
/// The page follows your finger and the screen underneath slides in, like
/// native iOS apps. Other platforms keep their normal transitions.
class SwipeBackPage<T> extends Page<T> {
  const SwipeBackPage({super.key, super.name, required this.child});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _SwipeBackRoute<T>(page: this);
}

class _SwipeBackRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  _SwipeBackRoute({required SwipeBackPage<T> page}) : super(settings: page);

  SwipeBackPage<T> get _page => settings as SwipeBackPage<T>;

  /// The route's own animation, driven by the swipe.
  AnimationController get swipeAnimation => controller!;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => true;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Theme.of(context).platform != TargetPlatform.iOS) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    return CupertinoPageTransition(
      primaryRouteAnimation: animation,
      secondaryRouteAnimation: secondaryAnimation,
      // Follow the finger exactly while it is down.
      linearTransition: popGestureInProgress,
      child: _SwipeBackDetector<T>(route: this, child: child),
    );
  }
}

/// Starts a back swipe from any point on the page (not just the edge).
class _SwipeBackDetector<T> extends StatefulWidget {
  const _SwipeBackDetector({required this.route, required this.child});

  final _SwipeBackRoute<T> route;
  final Widget child;

  @override
  State<_SwipeBackDetector<T>> createState() => _SwipeBackDetectorState<T>();
}

class _SwipeBackDetectorState<T> extends State<_SwipeBackDetector<T>> {
  // Matches native iOS: a quick flick goes back even from a short drag.
  static const _minFlingVelocity = 1.0; // Screen widths per second.
  static const _settleDuration = Duration(milliseconds: 350);

  late final HorizontalDragGestureRecognizer _recognizer =
      HorizontalDragGestureRecognizer(debugOwner: this)
        ..onStart = _start
        ..onUpdate = _update
        ..onEnd = _end
        ..onCancel = _cancel;
  bool _dragging = false;

  NavigatorState get _navigator => widget.route.navigator!;
  AnimationController get _animation => widget.route.swipeAnimation;

  @override
  void dispose() {
    _recognizer.dispose();
    if (_dragging) {
      final navigator = widget.route.navigator;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (navigator != null && navigator.mounted) {
          navigator.didStopUserGesture();
        }
      });
    }
    super.dispose();
  }

  void _pointerDown(PointerDownEvent event) {
    if (widget.route.popGestureEnabled) _recognizer.addPointer(event);
  }

  void _start(DragStartDetails details) {
    _dragging = true;
    _navigator.didStartUserGesture();
  }

  void _update(DragUpdateDetails details) {
    if (!_dragging) return;
    _animation.value -= details.primaryDelta! / context.size!.width;
  }

  void _end(DragEndDetails details) {
    if (!_dragging) return;
    _settle(details.velocity.pixelsPerSecond.dx / context.size!.width);
  }

  void _cancel() {
    if (_dragging) _settle(0);
  }

  /// Finishes the swipe: back if it went far or fast enough, else stay.
  void _settle(double velocity) {
    _dragging = false;
    const curve = Curves.fastEaseInToSlowEaseOut;
    final isCurrent = widget.route.isCurrent;
    final bool stay;
    if (!isCurrent) {
      stay = widget.route.isActive;
    } else if (velocity.abs() >= _minFlingVelocity) {
      stay = velocity <= 0;
    } else {
      stay = _animation.value > 0.5;
    }
    if (stay) {
      _animation.animateTo(1, duration: _settleDuration, curve: curve);
    } else {
      if (isCurrent) _navigator.pop();
      if (_animation.isAnimating) {
        _animation.animateBack(0, duration: _settleDuration, curve: curve);
      }
    }
    if (_animation.isAnimating) {
      late AnimationStatusListener done;
      done = (status) {
        _navigator.didStopUserGesture();
        _animation.removeStatusListener(done);
      };
      _animation.addStatusListener(done);
    } else {
      _navigator.didStopUserGesture();
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _pointerDown,
    behavior: HitTestBehavior.translucent,
    child: widget.child,
  );
}
