import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/widgets/project_image.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail?.trim() ?? '';
    final endedAt = experience.endedAt;
    final id = experience.id;
    final category = experience.categoryDisplay.isEmpty
        ? experience.category
        : '${experience.categoryDisplay} (${experience.category})';

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (thumbnail.isNotEmpty) ...[
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ProjectImage(
                url: thumbnail,
                fit: BoxFit.contain,
                errorLabel: 'Thumbnail pengalaman gagal dimuat',
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(experience.description),
          const SizedBox(height: 16),
          Text(category),
          const SizedBox(height: 16),
          const Text('Tanggal Mulai'),
          Text(formatApiDate(experience.startedAt)),
          const SizedBox(height: 8),
          const Text('Tanggal Selesai'),
          Text(endedAt == null ? '—' : formatApiDate(endedAt)),
          Text(experience.isOngoing ? 'Masih berlangsung' : 'Selesai'),
          if (thumbnail.isNotEmpty) ...[
            const SizedBox(height: 16),
            SelectableText(thumbnail),
          ],
          if (id != null) ...[
            const SizedBox(height: 16),
            const Text('ID Pengalaman'),
            SelectableText(id),
          ],
        ],
      ),
    );
  }
}
