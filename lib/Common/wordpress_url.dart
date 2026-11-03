/// Normalizes WordPress media URLs that the REST API may return as HTTP.
/// The site redirects these images to HTTPS and serves them with CORS enabled.
String secureWordPressImageUrl(String? value) {
  final raw = value?.trim() ?? '';
  final uri = Uri.tryParse(raw);
  if (uri == null || uri.scheme.toLowerCase() != 'http') return raw;

  final host = uri.host.toLowerCase();
  if (host == 'hamarahathras.com' || host.endsWith('.hamarahathras.com')) {
    return uri.replace(scheme: 'https').toString();
  }
  return raw;
}
