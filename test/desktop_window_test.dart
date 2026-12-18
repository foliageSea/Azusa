import 'package:azusa/core/window/desktop_window.dart';
import 'package:azusa/shared/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Linux debug mode defaults to a narrow window size', () {
    final size = resolveInitialDesktopWindowSize(
      isLinux: true,
      debugMode: true,
    );
    expect(size, linuxDebugWindowSize);
    expect(size.width, lessThan(mobileBreakpoint));
    expect(size.width, greaterThanOrEqualTo(desktopMinimumWindowSize.width));
    expect(size.height, greaterThanOrEqualTo(desktopMinimumWindowSize.height));
  });

  test('Non-debug or non-Linux builds keep the default desktop size', () {
    expect(
      resolveInitialDesktopWindowSize(isLinux: true, debugMode: false),
      desktopDefaultWindowSize,
    );
    expect(
      resolveInitialDesktopWindowSize(isLinux: false, debugMode: true),
      desktopDefaultWindowSize,
    );
    expect(
      resolveInitialDesktopWindowSize(isLinux: false, debugMode: false),
      desktopDefaultWindowSize,
    );
  });
}
