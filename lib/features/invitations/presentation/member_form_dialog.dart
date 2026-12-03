import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marriageplanner/core/errors/app_failure.dart';
import 'package:marriageplanner/core/utils/validators.dart';
import 'package:marriageplanner/core/widgets/wide_dialog.dart';
import 'package:marriageplanner/database/app_database.dart';
import 'package:marriageplanner/database/daos/invitations_dao.dart';
import 'package:marriageplanner/features/invitations/application/invitations_providers.dart';

/// Opens the Add/Edit Invitation Member modal dialog.
Future<void> showMemberFormDialog(
  BuildContext context, {
  InvitationMember? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => MemberFormDialog(existing: existing),
  );
}

class MemberFormDialog extends ConsumerStatefulWidget {
  const MemberFormDialog({super.key, this.existing});

  final InvitationMember? existing;

  @override
  ConsumerState<MemberFormDialog> createState() => _MemberFormDialogState();
}

class _MemberFormDialogState extends ConsumerState<MemberFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _mobileController;
  late final TextEditingController _districtController;
  late final TextEditingController _talukController;
  late String _status;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _addressController = TextEditingController(
      text: widget.existing?.address ?? '',
    );
    _mobileController = TextEditingController(
      text: widget.existing?.mobileNumber ?? '',
    );
    _districtController = TextEditingController(
      text: widget.existing?.district ?? '',
    );
    _talukController = TextEditingController(
      text: widget.existing?.taluk ?? '',
    );
    _status =
        widget.existing?.invitationStatus ?? InvitationStatusValues.notGiven;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _mobileController.dispose();
    _districtController.dispose();
    _talukController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(invitationRepositoryProvider);
      if (_isEditing) {
        await repo.updateMember(
          id: widget.existing!.id,
          name: _nameController.text,
          address: _addressController.text,
          mobileNumber: _mobileController.text,
          district: _districtController.text,
          taluk: _talukController.text,
          invitationStatus: _status,
        );
      } else {
        await repo.addMember(
          name: _nameController.text,
          address: _addressController.text,
          mobileNumber: _mobileController.text,
          district: _districtController.text,
          taluk: _talukController.text,
          invitationStatus: _status,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _errorText = failure.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: WideDialogContent.defaultInsetPadding,
      title: Text(_isEditing ? 'Edit Member' : 'Add Member'),
      content: WideDialogContent(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    hintText: 'Enter member name',
                  ),
                  validator: (v) =>
                      Validators.requiredText(v, 'Name', maxLength: 120),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    hintText: '10-digit mobile number (optional)',
                    counterText: '',
                  ),
                  validator: Validators.optionalMobileNumber,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _districtController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'District',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _talukController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Taluk',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Invitation Status',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: InvitationStatusValues.given,
                      label: Text('Given'),
                    ),
                    ButtonSegment(
                      value: InvitationStatusValues.notGiven,
                      label: Text('Not Given'),
                    ),
                  ],
                  selected: {_status},
                  onSelectionChanged: (selection) {
                    setState(() => _status = selection.first);
                  },
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorText!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
