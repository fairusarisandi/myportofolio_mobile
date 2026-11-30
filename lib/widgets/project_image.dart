import 'package:material_ui/material_ui.dart';

class ProjectImage extends StatelessWidget {
  const ProjectImage({
    super.key,
    required this.url,
    required this.fit,
    this.errorLabel = 'Gambar proyek gagal dimuat',
  });

  final String url;
  final BoxFit fit;
  final String errorLabel;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(Icons.broken_image_outlined, semanticLabel: errorLabel),
        ),
      ),
    );
  }
}
