import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'public_contact_service.dart';

class SupportContactService {
  const SupportContactService._();

  static Future<bool> launchTarget(Uri target) async {
    try {
      final opened = await launchUrl(
        target,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) debugPrint('Unable to open support contact: $target');
      return opened;
    } on PlatformException catch (error) {
      debugPrint('Support launch failed for $target: ${error.message}');
      return false;
    } catch (error) {
      debugPrint('Support launch failed for $target: $error');
      return false;
    }
  }

  static Future<bool> openEmail({
    required String email,
    String? subject,
    String? body,
  }) async {
    final target = Uri(
      scheme: 'mailto',
      path: email.trim(),
      queryParameters: {
        if (subject != null && subject.isNotEmpty) 'subject': subject,
        if (body != null && body.isNotEmpty) 'body': body,
      },
    );
    return launchTarget(target);
  }

  static Future<bool> openPhone(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) return false;
    return launchTarget(Uri(scheme: 'tel', path: cleaned));
  }

  static Future<bool> openWhatsApp(String phone, {String? text}) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return false;
    final uri = Uri.https('wa.me', '/$digits', {
      if (text != null && text.isNotEmpty) 'text': text,
    });
    return launchTarget(uri);
  }

  static Future<bool> openWebsite(String website) async {
    final trimmed = website.trim();
    if (trimmed.isEmpty) return false;
    final parsed = Uri.tryParse(
      trimmed.contains('://') ? trimmed : 'https://$trimmed',
    );
    if (parsed == null || !parsed.hasScheme) return false;
    return launchTarget(parsed);
  }

  /// Presents real support details inside the app and lets the parent launch
  /// email, phone, WhatsApp, or website directly. Always reports truthfully
  /// when no compatible external app is installed.
  static Future<void> present({
    required BuildContext context,
    PublicContact? contact,
    String? subject,
    String? errorMessage,
  }) async {
    final email = contact?.supportEmail?.trim();
    final phone = contact?.callNumber?.trim();
    final whatsapp = contact?.whatsappNumber?.trim();
    final website = contact?.website?.trim();
    final address = contact?.address?.trim();
    final hasAny =
        (email != null && email.isNotEmpty) ||
        (phone != null && phone.isNotEmpty) ||
        (whatsapp != null && whatsapp.isNotEmpty) ||
        (website != null && website.isNotEmpty) ||
        (address != null && address.isNotEmpty);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        Future<void> tryLaunch(
          Future<bool> Function() action,
          String failureMessage,
        ) async {
          final opened = await action();
          if (!opened && dialogContext.mounted) {
            ScaffoldMessenger.of(dialogContext).showSnackBar(
              SnackBar(content: Text(failureMessage)),
            );
          }
        }

        return AlertDialog(
          title: const Text('Contact Support'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (email != null && email.isNotEmpty)
                  _ContactRow(
                    icon: Icons.email_outlined,
                    label: 'Support email',
                    value: email,
                    onTap: () => tryLaunch(
                      () => openEmail(email: email, subject: subject),
                      'No email app is available on this device.',
                    ),
                  ),
                if (phone != null && phone.isNotEmpty)
                  _ContactRow(
                    icon: Icons.phone_outlined,
                    label: 'Call',
                    value: phone,
                    onTap: () => tryLaunch(
                      () => openPhone(phone),
                      'No phone app is available on this device.',
                    ),
                  ),
                if (whatsapp != null && whatsapp.isNotEmpty)
                  _ContactRow(
                    icon: Icons.chat_outlined,
                    label: 'WhatsApp',
                    value: whatsapp,
                    onTap: () => tryLaunch(
                      () => openWhatsApp(whatsapp, text: subject),
                      'WhatsApp or a browser is not available on this device.',
                    ),
                  ),
                if (website != null && website.isNotEmpty)
                  _ContactRow(
                    icon: Icons.language_outlined,
                    label: 'Website',
                    value: website,
                    onTap: () => tryLaunch(
                      () => openWebsite(website),
                      'No browser is available on this device.',
                    ),
                  ),
                if (address != null && address.isNotEmpty)
                  _ContactRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: address,
                  ),
                if (!hasAny)
                  Text(
                    errorMessage?.isNotEmpty == true
                        ? errorMessage!
                        : 'Support contact details are temporarily unavailable.',
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            if (email != null && email.isNotEmpty)
              FilledButton(
                onPressed: () => tryLaunch(
                  () => openEmail(email: email, subject: subject),
                  'No email app is available on this device.',
                ),
                child: const Text('Email Support'),
              ),
          ],
        );
      },
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.open_in_new_rounded, size: 16),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: row,
    );
  }
}
