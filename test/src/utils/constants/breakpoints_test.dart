import 'package:flutter_echat/src/utils/constants/breakpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appBreakpointFromWidth', () {
    test('phone ниже tablet-порога', () {
      expect(appBreakpointFromWidth(0), AppBreakpoint.phone);
      expect(appBreakpointFromWidth(599.9), AppBreakpoint.phone);
    });

    test('tablet от TBreakpoints.tablet до desktop', () {
      expect(appBreakpointFromWidth(TBreakpoints.tablet), AppBreakpoint.tablet);
      expect(appBreakpointFromWidth(1023.9), AppBreakpoint.tablet);
    });

    test('desktop от TBreakpoints.desktop', () {
      expect(
        appBreakpointFromWidth(TBreakpoints.desktop),
        AppBreakpoint.desktop,
      );
      expect(appBreakpointFromWidth(1920), AppBreakpoint.desktop);
    });
  });
}
