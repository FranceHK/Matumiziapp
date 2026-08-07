package com.magicdesign.smartspend

import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * Must extend FlutterFragmentActivity (not FlutterActivity): the local_auth
 * plugin shows AndroidX BiometricPrompt, which requires a FragmentActivity.
 * With a plain FlutterActivity every fingerprint attempt fails immediately
 * with a `no_fragment_activity` PlatformException.
 */
class MainActivity : FlutterFragmentActivity()
