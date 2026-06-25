import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/event_model.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../cubit/event_cubit.dart';
import '../cubit/event_state.dart';

class CreateEventScreen extends StatefulWidget {
  final EventModel? existingEvent;
  const CreateEventScreen({super.key, this.existingEvent});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  File? _posterFile;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  List<DateTime> _blockedDates = [];

  @override
  void initState() {
    super.initState();
    _loadBlockedDates();
    if (widget.existingEvent != null) {
      final e = widget.existingEvent!;
      _titleController.text = e.title;
      _descController.text = e.description;
      _selectedDate = e.date;
      _dateController.text = DateFormat('dd/MM/yyyy').format(e.date);
      _timeController.text = e.time;
    }
  }

  Future<void> _loadBlockedDates() async {
    final dates = await context.read<EventCubit>().getBlockedDates();
    if (widget.existingEvent != null) {
      dates.removeWhere((d) =>
          d.year == widget.existingEvent!.date.year &&
          d.month == widget.existingEvent!.date.month &&
          d.day == widget.existingEvent!.date.day);
    }
    if (mounted) setState(() => _blockedDates = dates);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      selectableDayPredicate: (day) => !_blockedDates.any((b) =>
          b.year == day.year && b.month == day.month && b.day == day.day),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  Future<void> _pickImage() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) setState(() => _posterFile = File(image.path));
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      AppSnackbar.error(context, 'Please select an event date.');
      return;
    }

    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) return;

    if (widget.existingEvent != null) {
      context.read<EventCubit>().updateEvent(
        widget.existingEvent!.id,
        {
          'title': _titleController.text.trim(),
          'description': _descController.text.trim(),
          'time': _timeController.text.trim(),
        },
        _posterFile,
      );
    } else {
      context.read<EventCubit>().createEvent(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            date: _selectedDate!,
            time: _timeController.text.trim(),
            organizerId: authState.user.uid,
            posterFile: _posterFile,
          );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingEvent != null;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Event' : 'Create Event'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<EventCubit, EventState>(
        listener: (context, state) {
          if (state is EventCreated) {
            AppSnackbar.success(context, 'Event created successfully!');
            context.pushReplacement(
                '/organizer/events/${state.eventId}/tickets');
          } else if (state is EventUpdated) {
            AppSnackbar.success(context, 'Event updated!');
            context.pop();
          } else if (state is EventError) {
            AppSnackbar.error(context, state.message);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    label: 'Event Name',
                    hint: 'Enter event name',
                    controller: _titleController,
                    validator: Validators.required,
                    prefixIcon: Icons.event_outlined,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Description',
                    hint: 'Describe the event',
                    controller: _descController,
                    validator: Validators.required,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Date',
                    hint: 'Select event date',
                    controller: _dateController,
                    readOnly: true,
                    onTap: _pickDate,
                    validator: Validators.required,
                    prefixIcon: Icons.calendar_today,
                    suffixIcon:
                        const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Time',
                    hint: 'Select event time',
                    controller: _timeController,
                    readOnly: true,
                    onTap: _pickTime,
                    validator: Validators.required,
                    prefixIcon: Icons.access_time,
                    suffixIcon:
                        const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  Text('Event Poster (Optional)', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: _posterFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(_posterFile!, fit: BoxFit.cover))
                          : widget.existingEvent?.posterUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                      widget.existingEvent!.posterUrl!,
                                      fit: BoxFit.cover))
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.add_photo_alternate,
                                        size: 40,
                                        color: AppColors.textSecondary),
                                    const SizedBox(height: 8),
                                    Text('Tap to upload poster',
                                        style: AppTextStyles.bodySecondary),
                                  ],
                                ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: isEditing ? 'Save Changes' : 'Create Event',
                    isLoading: state is EventLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
