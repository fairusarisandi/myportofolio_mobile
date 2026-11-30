import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_detail_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/portfolio_list.dart';
import 'package:provider/provider.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  late Future<List<Project>> _projectsFuture;

  @override
  void initState() {
    super.initState();
    _projectsFuture = context.read<ApiClient>().getProjects();
  }

  Future<void> _reload() async {
    if (!mounted) return;
    final future = context.read<ApiClient>().getProjects();
    setState(() {
      _projectsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the request error.
    }
  }

  Future<void> _addProject() async {
    if (await ProjectFormPage.openFromList(context) && mounted) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      drawer: LeftDrawer(onAddProject: _addProject),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProject,
        tooltip: 'Tambah proyek',
        child: const Icon(Icons.add),
      ),
      body: PortfolioList<Project>(
        future: _projectsFuture,
        onRefresh: _reload,
        emptyMessage: 'No projects found.',
        errorMessage: (error) => 'Failed to load projects: $error',
        buildItem: (project) => PortfolioListTile(
          title: project.title,
          subtitle: project.techStack,
          description: project.description,
          imageUrl: project.projectImageUrl,
          imageErrorLabel: 'Gambar proyek gagal dimuat',
          onTap: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ProjectDetailScreen(project: project),
            ),
          ),
        ),
      ),
    );
  }
}
