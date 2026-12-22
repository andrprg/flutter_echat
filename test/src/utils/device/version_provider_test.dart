import 'package:flutter_echat/src/utils/device/version_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('читает marketing version из PackageInfo', () async {
    PackageInfo.setMockInitialValues(
      appName: 'E-Chat',
      packageName: 'flutter_echat',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );

    final container = ProviderContainer.test();
    final sub = container.listen(versionProvider, (_, _) {});
    addTearDown(sub.close);

    expect(await container.read(versionProvider.future), '1.2.3');
  });
}
