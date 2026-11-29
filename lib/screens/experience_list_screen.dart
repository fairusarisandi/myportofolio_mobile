import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_list.dart';
import 'package:provider/provider.dart';

class ExperienceListScreen extends StatefulWidget {
  const ExperienceListScreen({super.key});

  @override
  State<ExperienceListScreen> createState() => _ExperienceListScreenState();
}

class _ExperienceListScreenState extends State<ExperienceListScreen> {
  late Future<List<Experience>> _experiences;

  @override
  void initState() {
    super.initState();
    _experiences = context.read<ApiClient>().getExperiences();
  }

  Future<void> _reload() async {
    if (!mounted) return;
    final future = context.read<ApiClient>().getExperiences();
    setState(() {
      _experiences = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the request error.
    }
  }

  Future<void> _addExperience() async {
    if (await ExperienceFormPage.open(context) && mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengalaman')),
      drawer: LeftDrawer(onAddExperience: _addExperience),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExperience,
        tooltip: 'Tambah pengalaman',
        child: const Icon(Icons.add),
      ),
      body: PortfolioList<Experience>(
        future: _experiences,
        onRefresh: _reload,
        emptyMessage: 'Belum ada pengalaman.',
        errorMessage: (_) => 'Gagal memuat pengalaman.',
        buildItem: (experience) => PortfolioListTile(
          title: experience.title,
          subtitle: experience.categoryDisplay.isEmpty
              ? experience.category
              : experience.categoryDisplay,
          description: experience.description,
          imageUrl: experience.thumbnail,
          imageErrorLabel: 'Thumbnail pengalaman gagal dimuat',
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ExperienceDetailScreen(experience: experience),
            ),
          ),
        ),
      ),
    );
  }
}
