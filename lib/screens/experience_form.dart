import 'package:http/http.dart' show ClientException;
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  static Future<bool> open(BuildContext context) async {
    if (!await ensureLoggedIn(context) || !context.mounted) return false;
    return await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const ExperienceFormPage()),
        ) ??
        false;
  }

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _experienceName = "";
  String _description = "";
  String _category = 'full-time';
  String? _thumbnail;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isOngoing = false;
  bool _isSubmitting = false;
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  static const _categories = {
    'full-time': 'Full-Time',
    'part-time': 'Part-Time',
    'internship': 'Internship',
    'volunteer': 'Volunteer',
    'research': 'Research',
    'freelance': 'Freelance',
  };

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _pickDate({required bool isStart}) async {
    FocusScope.of(context).unfocus();
    final date = await showDatePicker(
      context: context,
      initialDate:
          (isStart ? _startDate : _endDate) ?? _startDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (!mounted || date == null) return;
    setState(() {
      if (isStart) {
        _startDate = date;
        _startDateController.text = _formatDate(date);
      } else {
        _endDate = date;
        _endDateController.text = _formatDate(date);
      }
    });
  }

  Future<void> _save() async {
    final form = _formKey.currentState!;
    if (_isSubmitting || !form.validate()) return;
    form.save();
    final experience = Experience(
      title: _experienceName,
      description: _description,
      category: _category,
      thumbnail: _thumbnail,
      startedAt: _startDate!,
      endedAt: _isOngoing ? null : _endDate,
    );
    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    String? token;
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      token = auth.token;
      if (token == null) return;

      final created = await api.createExperience(experience, token: token);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      _showMessage('Pengalaman "${created.title}" berhasil ditambahkan.');
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (error.statusCode == 401 && token != null) {
        auth.clearSession(token);
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
        _showMessage(
          'Sesi berakhir. Login kembali untuk menyimpan pengalaman.',
        );
        if (await ensureLoggedIn(context) && mounted) {
          ScaffoldMessenger.of(context).removeCurrentSnackBar();
        }
      } else if (error.statusCode == 403) {
        _showMessage(
          'Hanya pemilik portofolio yang dapat menambah pengalaman.',
        );
      } else {
        _showMessage('Gagal menyimpan pengalaman (${error.statusCode}).');
      }
    } on ClientException {
      _showMessage('Gagal terhubung ke server. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), showCloseIcon: true));
  }

  String? _validateThumbnail(String? value) {
    final url = value?.trim() ?? '';
    if (url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        RegExp(r'\s').hasMatch(url)) {
      return 'Masukkan URL HTTP atau HTTPS yang valid.';
    }
    return null;
  }

  void _saveThumbnail(String? value) {
    final url = value?.trim() ?? '';
    _thumbnail = url.isEmpty ? null : url;
  }

  void _changeOngoing(bool? value) {
    setState(() {
      _isOngoing = value ?? false;
      if (_isOngoing) {
        _endDate = null;
        _endDateController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tambah Pengalaman'),
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    enabled: !_isSubmitting,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengalaman',
                      hintText: 'Contoh: Software Engineer di Mana',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 255,
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (name.isEmpty) return 'Nama pengalaman wajib diisi.';
                      if (name.length > 255) {
                        return 'Nama pengalaman maksimal 255 karakter.';
                      }
                      return null;
                    },
                    onSaved: (value) => _experienceName = value!.trim(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !_isSubmitting,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      hintText: 'Ceritakan detail pengalamanmu',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.multiline,
                    maxLines: 4,
                    maxLength: 1000,
                    validator: (value) {
                      final description = value?.trim() ?? '';
                      if (description.isEmpty) return 'Deskripsi wajib diisi.';
                      if (description.length > 1000) {
                        return 'Deskripsi maksimal 1000 karakter.';
                      }
                      return null;
                    },
                    onSaved: (value) => _description = value!.trim(),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories.entries
                        .map(
                          (category) => DropdownMenuItem(
                            value: category.key,
                            child: Text(category.value),
                          ),
                        )
                        .toList(),
                    onChanged: _isSubmitting
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                    validator: (value) => _categories.containsKey(value)
                        ? null
                        : 'Pilih kategori pengalaman yang valid.',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !_isSubmitting,
                    controller: _startDateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Mulai',
                      hintText: 'Pilih tanggal mulai',
                      suffixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    onTap: () => _pickDate(isStart: true),
                    validator: (_) => _startDate == null
                        ? 'Tanggal mulai wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Masih berlangsung (Ongoing)'),
                    value: _isOngoing,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: _isSubmitting ? null : _changeOngoing,
                  ),
                  if (!_isOngoing)
                    TextFormField(
                      enabled: !_isSubmitting,
                      controller: _endDateController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Selesai',
                        hintText: 'Pilih tanggal selesai',
                        suffixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                      onTap: () => _pickDate(isStart: false),
                      validator: (_) {
                        if (_endDate == null) {
                          return 'Tanggal selesai wajib diisi.';
                        }
                        if (_startDate != null &&
                            _endDate!.isBefore(_startDate!)) {
                          return 'Tanggal selesai tidak boleh sebelum tanggal mulai.';
                        }
                        return null;
                      },
                    ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !_isSubmitting,
                    decoration: const InputDecoration(
                      labelText: 'URL Thumbnail (Opsional)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.url,
                    maxLength: 200,
                    validator: _validateThumbnail,
                    onSaved: _saveThumbnail,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                    ),
                    onPressed: _isSubmitting ? null : _save,
                    child: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
