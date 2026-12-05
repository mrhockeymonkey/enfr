import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Opens the browser's native share sheet with [text] (the Web Share API).
///
/// On Android this lists the Google Translate app, which receives the text
/// itself — something a plain translate.google.com link can't do. Returns
/// false when the browser has no share support (most desktop browsers) so the
/// caller can fall back to something else. A share the user cancels still
/// counts as handled.
///
/// Must be called straight from a tap handler: browsers refuse to share
/// without a user gesture.
Future<bool> shareText(String text) async {
  final navigator = web.window.navigator;
  if (!navigator.hasProperty('share'.toJS).toDart) return false;
  try {
    await navigator.share(web.ShareData(text: text)).toDart;
  } on Object {
    // AbortError when the user dismisses the sheet; nothing more to do.
  }
  return true;
}
