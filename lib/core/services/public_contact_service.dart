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

final publicContactProvider = FutureProvider<PublicContact>((ref) async {
  final response = await ref
      .read(apiClientProvider)
      .get<Map<String, dynamic>>('/public/contact');
  final body = response.data ?? const <String, dynamic>{};
  final data = body['data'];
  return PublicContact.fromJson(data is Map<String, dynamic> ? data : body);
});
