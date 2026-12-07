import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/program_details_entity.dart';

/// Fetches the authoritative program details for a given child ID.
///
/// Source: GET /api/parent/children/{childStudentId}/program
final programDetailsProvider =
    FutureProvider.family<ProgramDetailsEntity?, String>((
      ref,
      childStudentId,
    ) async {
      if (childStudentId.isEmpty) return null;
      final apiClient = ref.watch(apiClientProvider);
      try {
        final response = await apiClient.get<Map<String, dynamic>>(
          '/parent/children/$childStudentId/program',
        );
        final body = response.data;
        if (body == null) return null;
        final data = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;
        return ProgramDetailsEntity.fromJson(data);
      } catch (_) {
        // Some production accounts currently receive HTTP 500 from the
        // aggregate /program endpoint even though the canonical academics and
        // progress endpoints are healthy. Keep Topic Detail functional by
        // composing the fields that those endpoints expose.
        try {
          final academicsResponse = await apiClient.get<Map<String, dynamic>>(
            '/parent/children/$childStudentId/academics',
          );
          final academicsBody = academicsResponse.data;
          final academicsData = academicsBody?['data'];
          final courses = academicsData is Map<String, dynamic>
              ? academicsData['courses']
              : null;
          final course = courses is List && courses.isNotEmpty
              ? courses.first
              : null;

          if (course is! Map<String, dynamic>) return null;

          double? progress;
          try {
            final progressResponse =
                await apiClient.get<Map<String, dynamic>>(
                  '/parent/children/$childStudentId/progress',
                );
            final progressData = progressResponse.data?['data'];
            final rawProgress = progressData is Map<String, dynamic>
                ? progressData['overallCompletion']
                : null;
            progress = rawProgress is num
                ? rawProgress.toDouble()
                : double.tryParse(rawProgress?.toString() ?? '');
          } catch (_) {
            // Course details remain useful when only the progress request fails.
          }

          return ProgramDetailsEntity(
            programId: course['id']?.toString(),
            courseId: course['id']?.toString(),
            courseName: course['name']?.toString(),
            courseCode: course['code']?.toString(),
            level: course['difficulty']?.toString(),
            duration: course['duration']?.toString(),
            progress: progress,
          );
        } catch (_) {
          return null;
        }
      }
    });
