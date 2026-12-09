import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the create/edit dialog for a custom .bat profile and returns the
/// saved profile, or null when the user cancelled. The Helper validates the
/// pasted command at save time, so a profile that saves is a profile the
/// launch path can build.
Future<HelperZapretCustomProfile?> showZapretCustomProfileEditor(
  BuildContext context, {
  HelperZapretCustomProfile? existing,
  String initialBat = '',
}) {
  return showDialog<HelperZapretCustomProfile>(
    context: context,
    builder: (_) => _ZapretCustomProfileEditor(
      existing: existing,
      initialBat: initialBat,
    ),
  );
}

class _ZapretCustomProfileEditor extends StatefulWidget {
  const _ZapretCustomProfileEditor({this.existing, this.initialBat = ''});

  final HelperZapretCustomProfile? existing;
  final String initialBat;

  @override
  State<_ZapretCustomProfileEditor> createState() =>
      _ZapretCustomProfileEditorState();
}

class _ZapretCustomProfileEditorState
    extends State<_ZapretCustomProfileEditor> {
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _description =
      TextEditingController(text: widget.existing?.description ?? '');
  late final TextEditingController _bat =
      TextEditingController(text: widget.initialBat);
  bool _loading = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null && widget.initialBat.isEmpty) {
      _loading = true;
      unawaited(_loadExisting(existing));
    }
  }

  Future<void> _loadExisting(HelperZapretCustomProfile existing) async {
    try {
      final content = await helperClient.readZapretCustomProfile(existing.id);
      if (!mounted) return;
      setState(() {
        _name.text = content.name;
        _description.text = content.description;
        _bat.text = content.bat;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  /// Reads a .bat/.txt file the user picked and offers its content for the
  /// editor. The file is data: it is never executed, and a binary or an
  /// oversized file fails the save validation instead of reaching the
  /// engine.
  Future<void> _importBat() async {
    final l = AppLocalizations.of(context);
    try {
      final file = await FilePicker.pickFile(
        allowedExtensions: ['bat', 'txt'],
        initialDirectory: await appPath.downloadDirPath,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 64 * 1024) {
        setState(() => _error = l.forkCustomProfileBatTooLarge);
        return;
      }
      setState(() {
        _bat.text = String.fromCharCodes(bytes);
        _error = null;
        if (_name.text.trim().isEmpty) {
          final stem = file.name.contains('.')
              ? file.name.substring(0, file.name.lastIndexOf('.'))
              : file.name;
          _name.text = stem;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final name = _name.text.trim();
    final bat = _bat.text.trim();
    if (name.isEmpty || bat.isEmpty) {
      setState(() => _error = l.forkCustomProfileIncomplete);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await helperClient.saveZapretCustomProfile(
        id: widget.existing?.id ?? '',
        name: name,
        description: _description.text.trim(),
        bat: bat,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _bat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l.forkAddCustomProfile
            : l.forkEditCustomProfile,
      ),
      content: SizedBox(
        width: 650,
        child: _loading
            ? const SizedBox.square(
                dimension: 80,
                child: Center(child: CommonCircleLoading(size: 24)),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: l.forkCustomProfileName,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _description,
                      decoration: InputDecoration(
                        labelText: l.forkCustomProfileDescription,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _bat,
                      minLines: 6,
                      maxLines: 14,
                      decoration: InputDecoration(
                        labelText: l.forkCustomProfileBat,
                        helperText: l.forkCustomProfileBatHint,
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : _importBat,
          child: Text(l.forkImportBat),
        ),
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _saving || _loading ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 16,
                  child: CommonCircleLoading(size: 16),
                )
              : Text(l.save),
        ),
      ],
    );
  }
}
