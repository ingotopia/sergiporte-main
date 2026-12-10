import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/utils/date_format.dart';
import '../../../data/models/catalogue_models.dart';
import '../../../data/models/user_models.dart';
import '../../../data/services/device_services.dart';
import '../../viewmodels/experience_form_view_model.dart';
import '../../widgets/common.dart';
import '../../widgets/picker_sheet.dart';
import '../../widgets/sergiporte_loader.dart';
import 'reward_dialog.dart';

/// Record or edit an experience: dish and/or municipality, date and time,
/// optional photo, rating and note (master brief, section 6.9). The record
/// is private and stays on the device.
class ExperienceFormScreen extends StatelessWidget {
  const ExperienceFormScreen({super.key, this.experienceId, this.dishId, this.municipalityCode});

  final int? experienceId;
  final String? dishId;
  final int? municipalityCode;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ExperienceFormViewModel>(
      create: (BuildContext context) => ExperienceFormViewModel(
        context.services,
        experienceId: experienceId,
        dishId: dishId,
        municipalityCode: municipalityCode,
      ),
      child: const _ExperienceForm(),
    );
  }
}

class _ExperienceForm extends StatelessWidget {
  const _ExperienceForm();

  Future<void> _save(BuildContext context, ExperienceFormViewModel model) async {
    final NavigatorState navigator = Navigator.of(context);
    final SaveResult? result = await model.save();
    if (result == null || !context.mounted) {
      return;
    }
    if (result.hasRewards) {
      await showRewardDialog(context, result);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(model.isEditing ? 'Experiência atualizada.' : 'Experiência registrada.')),
      );
    }
    navigator.pop();
  }

  Future<void> _pickDish(BuildContext context, ExperienceFormViewModel model) async {
    final String? id = await showPickerSheet<String>(
      context: context,
      title: 'Qual prato?',
      searchHint: 'Buscar prato',
      options: <PickerOption<String>>[
        for (final DishListItem d in model.dishes) PickerOption<String>(value: d.id, label: d.name),
      ],
    );
    if (id != null) {
      model.setDish(id);
    }
  }

  Future<void> _pickMunicipality(BuildContext context, ExperienceFormViewModel model) async {
    final int? code = await showPickerSheet<int>(
      context: context,
      title: 'Em qual município?',
      searchHint: 'Buscar município',
      options: <PickerOption<int>>[
        for (final MunicipalityListItem m in model.municipalities)
          PickerOption<int>(value: m.municipality.ibgeCode, label: m.municipality.name),
      ],
    );
    if (code != null) {
      model.setMunicipality(code);
    }
  }

  Future<void> _pickDate(BuildContext context, ExperienceFormViewModel model) async {
    final DateTime now = DateTime.now();
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: model.occurredAt.isAfter(now) ? now : model.occurredAt,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: 'Quando foi?',
    );
    if (date != null) {
      model.setDate(date);
    }
  }

  Future<void> _pickTime(BuildContext context, ExperienceFormViewModel model) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(model.occurredAt),
      helpText: 'Que horas?',
    );
    if (time != null) {
      model.setTime(time.hour, time.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ExperienceFormViewModel model = context.watch<ExperienceFormViewModel>();
    final TextTheme theme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(model.isEditing ? 'Editar experiência' : 'Nova experiência')),
      body: model.loading
          ? const Center(child: SergiporteLoader(size: 56))
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const SectionHeader('O que e onde'),
                _ChoiceTile(
                  icon: Icons.restaurant,
                  label: 'Prato',
                  value: model.dishName,
                  placeholder: 'Escolher prato',
                  onTap: () => _pickDish(context, model),
                  onClear: model.dishId == null ? null : () => model.setDish(null),
                ),
                _ChoiceTile(
                  icon: Icons.place_outlined,
                  label: 'Município',
                  value: model.municipalityName,
                  placeholder: 'Escolher município',
                  onTap: () => _pickMunicipality(context, model),
                  onClear: model.municipalityCode == null ? null : () => model.setMunicipality(null),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                  child: Text(
                    'Escolha um prato, um município ou os dois.',
                    style: theme.bodySmall?.copyWith(color: AppColours.muted),
                  ),
                ),
                const SectionHeader('Quando'),
                _ChoiceTile(
                  icon: Icons.calendar_today_outlined,
                  label: 'Data',
                  value: DateFormatBr.long(model.occurredAt),
                  placeholder: '',
                  onTap: () => _pickDate(context, model),
                ),
                _ChoiceTile(
                  icon: Icons.schedule,
                  label: 'Hora',
                  value: DateFormatBr.time(model.occurredAt),
                  placeholder: '',
                  onTap: () => _pickTime(context, model),
                ),
                const SectionHeader('Foto (opcional)'),
                _PhotoField(model: model),
                const SectionHeader('Avaliação (opcional)'),
                _RatingField(rating: model.rating, onChanged: model.setRating),
                const SectionHeader('Anotação (opcional)'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextFormField(
                    initialValue: model.note,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Como foi? Quem preparou? O que chamou sua atenção?',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: model.setNote,
                  ),
                ),
                if (model.message != null)
                  NoticeBox(icon: Icons.error_outline, colour: AppColours.error, text: model.message!),
                const NoticeBox(
                  icon: Icons.lock_outline,
                  text: 'Este registro é privado e fica guardado só neste aparelho. Ele não comprova '
                      'que o alimento foi consumido: é a sua memória da experiência.',
                ),
              ],
            ),
      bottomNavigationBar: model.loading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: model.saving ? null : () => _save(context, model),
                  child: Text(model.saving ? 'Salvando...' : 'Salvar experiência'),
                ),
              ),
            ),
    );
  }
}

/// A form row that opens a picker.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColours.muted)),
      subtitle: Text(
        value ?? placeholder,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: value == null ? AppColours.darkRed : AppColours.ink,
            ),
      ),
      onTap: onTap,
      trailing: onClear == null
          ? const Icon(Icons.chevron_right)
          : IconButton(tooltip: 'Remover $label', icon: const Icon(Icons.close), onPressed: onClear),
    );
  }
}

class _PhotoField extends StatelessWidget {
  const _PhotoField({required this.model});

  final ExperienceFormViewModel model;

  @override
  Widget build(BuildContext context) {
    final String? path = model.photoPath;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (path != null) ...<Widget>[
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              child: Image.file(
                context.services.photos.fileFor(path),
                height: 220,
                fit: BoxFit.cover,
                semanticLabel: 'Foto da experiência',
                errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
                    const SizedBox(height: 80, child: Center(child: Text('Foto indisponível'))),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: model.removePhoto,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remover foto'),
              ),
            ),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => model.pickPhoto(PhotoSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Câmera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => model.pickPhoto(PhotoSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeria'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'A câmera e a galeria só abrem quando você toca nos botões. A foto é copiada para '
            'o armazenamento do aplicativo.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColours.muted),
          ),
        ],
      ),
    );
  }
}

/// One to five stars; tapping the current value clears it.
class _RatingField extends StatelessWidget {
  const _RatingField({required this.rating, required this.onChanged});

  final int? rating;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final int value = rating ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          for (int star = 1; star <= 5; star++)
            IconButton(
              tooltip: star == 1 ? '1 estrela' : '$star estrelas',
              iconSize: 32,
              color: AppColours.red,
              icon: Icon(star <= value ? Icons.star : Icons.star_border),
              onPressed: () => onChanged(star),
            ),
          const SizedBox(width: 8),
          Text(value == 0 ? 'Sem avaliação' : '$value de 5', style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}
