import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;

const localDemo = kIsWeb && bool.fromEnvironment('CIRCUIT_LOCAL');
const localDebug = localDemo && kDebugMode;
const previewMode = kIsWeb && bool.fromEnvironment('CIRCUIT_PREVIEW');
const chromeDev =
    kIsWeb &&
    kDebugMode &&
    !localDemo &&
    !bool.fromEnvironment('CIRCUIT_DIRECT');
const storeHost = 'https://ecommerce.routemisr.com';

// Only a successful public catalog read can select the direct Route transport.
bool directRoute = false;

String coverUrl(String source) {
  if (chromeDev &&
      !directRoute &&
      source.startsWith('$storeHost/Route-Academy-products/')) {
    return source.substring(storeHost.length);
  }
  return source;
}
