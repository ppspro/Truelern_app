import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

class PublicContact {
  const PublicContact({
    this.supportEmail,
    this.callNumber,
    this.whatsappNumber,
    this.demoWhatsappNumber,
    this.website,
    this.address,
  });

  final String? supportEmail;
  final String? callNumber;
  final String? whatsappNumber;
  final String? demoWhatsappNumber;
  final String? website;
  final String? address;

  factory PublicContact.fromJson(Map<String, dynamic> json) {
    String? value(List<String> keys) {
      for (final key in keys) {
        final candidate = json[key]?.toString().trim();
        if (candidate != null && candidate.isNotEmpty) return candidate;
      }
      return null;
    }

    return PublicContact(
      supportEmail: value(['supportEmail', 'email', 'contactEmail']),
      callNumber: value([
        'callPhone',
        'supportPhone',
        'contactPhone',
        'footerPhone',
        'callNumber',
        'phone',
        'contactNumber',
      ]),
      whatsappNumber: value([
        'whatsappPhone',
        'whatsappNumber',
        'whatsapp',
      ]),
      demoWhatsappNumber: value([
        'demoWhatsAppPhone',
        'demoWhatsappNumber',
        'demoWhatsApp',
      ]),
      website: value(['website', 'websiteUrl']),
      address: value(['address']),
    );
  }
}

/// Fetches dynamic support contact details from `/api/public/contact`.
/// Falls back to `/api/v1/public/portal-config` (`branding.supportEmail` /
/// `branding.supportPhone`) when the newer `/public/contact` endpoint has not
/// yet been deployed to the target server.
final publicContactProvider = FutureProvider<PublicContact>((ref) async {
  final api = ref.read(apiClientProvider);

  try {
    final response = await api.get<Map<String, dynamic>>('/public/contact');
    final body = response.data ?? const <String, dynamic>{};
    final data = body['data'];
    final contact = PublicContact.fromJson(
      data is Map<String, dynamic> ? data : body,
    );
    if (contact.supportEmail != null ||
        contact.callNumber != null ||
        contact.whatsappNumber != null ||
        contact.website != null ||
        contact.address != null) {
      return contact;
    }
  } catch (_) {
    // Fall through to portal-config so live servers without /public/contact
    // still surface real branding contact data instead of failing completely.
  }

  final fallback = await api.get<Map<String, dynamic>>(
    '/v1/public/portal-config',
  );
  final body = fallback.data ?? const <String, dynamic>{};
  final branding = body['branding'];
  if (branding is Map<String, dynamic>) {
    return PublicContact.fromJson(branding);
  }
  return PublicContact.fromJson(body);
});
