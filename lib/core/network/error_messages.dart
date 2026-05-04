/// Maps server-side error codes to localized user-facing messages.
///
/// Extend the [_codeToKey] map as your API grows. Keys reference
/// strings declared in `lib/l10n/intl_*.arb`.
String translateErrorMessage(String fallback, {String? code}) {
  if (code == null) return fallback;
  return _codeToKey[code] ?? fallback;
}

const Map<String, String> _codeToKey = {
  // Add server error code → user-facing message mappings here.
  // Example: 'INVALID_CREDENTIALS': 'Login or password is incorrect.',
};
