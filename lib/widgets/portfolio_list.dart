import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/project_image.dart';

class PortfolioList<T> extends StatelessWidget {
  const PortfolioList({
    super.key,
    required this.future,
    required this.onRefresh,
    required this.emptyMessage,
    required this.errorMessage,
    required this.buildItem,
  });

  final Future<List<T>> future;
  final Future<void> Function() onRefresh;
  final String emptyMessage;
  final String Function(Object error) errorMessage;
  final Widget Function(T item) buildItem;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: FutureBuilder<List<T>>(
        future: future,
        builder: (context, snapshot) {
          final items = snapshot.data;
          if (items != null && items.isNotEmpty) {
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              itemCount: items.length,
              itemBuilder: (context, index) => buildItem(items[index]),
            );
          }

          final error = snapshot.error;
          final Widget content;
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            content = const CircularProgressIndicator();
          } else if (error != null) {
            content = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(errorMessage(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            );
          } else {
            content = Text(emptyMessage);
          }
          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: content,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class PortfolioListTile extends StatelessWidget {
  const PortfolioListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onTap,
    required this.imageErrorLabel,
    this.imageUrl,
  });

  final String title;
  final String subtitle;
  final String description;
  final VoidCallback onTap;
  final String imageErrorLabel;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final thumbnail = imageUrl?.trim() ?? '';
    return Card(
      child: ListTile(
        leading: thumbnail.isEmpty
            ? null
            : SizedBox.square(
                dimension: 48,
                child: ProjectImage(
                  url: thumbnail,
                  fit: BoxFit.cover,
                  errorLabel: imageErrorLabel,
                ),
              ),
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle),
            Text(description, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
