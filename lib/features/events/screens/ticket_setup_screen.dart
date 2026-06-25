import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/ticket_type_model.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/ticket_type_chip.dart';
import '../cubit/event_cubit.dart';
import '../cubit/event_state.dart';

class TicketSetupScreen extends StatefulWidget {
  final String eventId;
  const TicketSetupScreen({super.key, required this.eventId});

  @override
  State<TicketSetupScreen> createState() => _TicketSetupScreenState();
}

class _TicketSetupScreenState extends State<TicketSetupScreen> {
  List<TicketTypeModel> _ticketTypes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTicketTypes();
  }

  Future<void> _loadTicketTypes() async {
    setState(() => _loading = true);
    try {
      final types =
          await context.read<FirestoreService>().getTicketTypes(widget.eventId);
      if (mounted) setState(() { _ticketTypes = types; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showAddEditDialog([TicketTypeModel? existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<EventCubit>(),
        child: _TicketTypeForm(
          eventId: widget.eventId,
          existing: existing,
          onSaved: _loadTicketTypes,
        ),
      ),
    );
  }

  Future<void> _deleteTicketType(TicketTypeModel t) async {
    await context.read<FirestoreService>().deleteTicketType(t.id);
    _loadTicketTypes();
    if (mounted) AppSnackbar.success(context, 'Ticket type removed.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ticket Setup'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Ticket Type'),
      ),
      body: _loading
          ? const AppLoader.inline()
          : _ticketTypes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.confirmation_number_outlined,
                          size: 64, color: AppColors.border),
                      const SizedBox(height: 16),
                      Text('No ticket types yet',
                          style: AppTextStyles.bodySecondary),
                      const SizedBox(height: 8),
                      Text('Tap + to add ticket categories',
                          style: AppTextStyles.caption),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: _ticketTypes.length,
                  itemBuilder: (_, i) {
                    final t = _ticketTypes[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                TicketTypeChip(category: t.category),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  onPressed: () => _showAddEditDialog(t),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      size: 20, color: AppColors.error),
                                  onPressed: () => _deleteTicketType(t),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _InfoItem(
                                    label: 'Price',
                                    value: 'RM ${t.priceInRinggit.toStringAsFixed(2)}'),
                                _InfoItem(
                                    label: 'Total Seats',
                                    value: '${t.totalSeats}'),
                                _InfoItem(
                                    label: 'Available',
                                    value: '${t.availableSeats}'),
                                _InfoItem(label: 'Section', value: t.section),
                              ],
                            ),
                            if (t.promoCode != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                  'Promo: ${t.promoCode} — ${t.discountPercent}% off',
                                  style: AppTextStyles.caption
                                      .copyWith(color: AppColors.success)),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
      bottomNavigationBar: _ticketTypes.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: AppButton(
                  label: 'Done — Go to Events',
                  onPressed: () => context.go('/organizer'),
                ),
              ),
            )
          : null,
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  const _InfoItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          Text(value,
              style: AppTextStyles.label,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _TicketTypeForm extends StatefulWidget {
  final String eventId;
  final TicketTypeModel? existing;
  final VoidCallback onSaved;

  const _TicketTypeForm({
    required this.eventId,
    this.existing,
    required this.onSaved,
  });

  @override
  State<_TicketTypeForm> createState() => _TicketTypeFormState();
}

class _TicketTypeFormState extends State<_TicketTypeForm> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _seatsController = TextEditingController();
  final _promoCodeController = TextEditingController();
  final _discountController = TextEditingController();
  String _category = 'general';
  String _section = 'lower_foyer';
  bool _hasPromo = false;
  DateTime? _promoExpiry;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final e = widget.existing!;
      _category = e.category;
      _section = e.section;
      _priceController.text = e.priceInRinggit.toStringAsFixed(2);
      _seatsController.text = e.totalSeats.toString();
      if (e.promoCode != null) {
        _hasPromo = true;
        _promoCodeController.text = e.promoCode!;
        _discountController.text = e.discountPercent.toString();
        _promoExpiry = e.promoExpiry;
      }
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _seatsController.dispose();
    _promoCodeController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final priceInCents =
        (double.parse(_priceController.text) * 100).round();
    final seats = int.parse(_seatsController.text);

    context.read<EventCubit>().saveTicketType(
          existingId: widget.existing?.id,
          eventId: widget.eventId,
          category: _category,
          priceInCents: priceInCents,
          totalSeats: seats,
          section: _section,
          promoCode: _hasPromo ? _promoCodeController.text.trim() : null,
          discountPercent: _hasPromo
              ? int.tryParse(_discountController.text)
              : null,
          promoExpiry: _hasPromo ? _promoExpiry : null,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EventCubit, EventState>(
      listener: (context, state) {
        if (state is TicketTypeSaved) {
          Navigator.pop(context);
          widget.onSaved();
          AppSnackbar.success(context, 'Ticket type saved!');
        } else if (state is EventError) {
          AppSnackbar.error(context, state.message);
        }
      },
      builder: (context, state) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                      widget.existing == null
                          ? 'Add Ticket Type'
                          : 'Edit Ticket Type',
                      style: AppTextStyles.heading3),
                  const SizedBox(height: 16),
                  Text('Category', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['general', 'vip', 'senior', 'child']
                        .map((c) => TicketTypeChip(
                              category: c,
                              isSelected: _category == c,
                              onTap: () => setState(() => _category = c),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _section,
                    decoration: InputDecoration(
                      labelText: 'Section',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'lower_foyer', child: Text('Lower Foyer')),
                      DropdownMenuItem(
                          value: 'balcony', child: Text('Balcony')),
                    ],
                    onChanged: (v) => setState(() => _section = v!),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Price (RM)',
                          hint: '0.00',
                          controller: _priceController,
                          validator: Validators.positiveNumber,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Total Seats',
                          hint: '50',
                          controller: _seatsController,
                          validator: Validators.positiveNumber,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Switch(
                        value: _hasPromo,
                        onChanged: (v) => setState(() => _hasPromo = v),
                        activeColor: AppColors.primary,
                      ),
                      Text('Enable Promo Code', style: AppTextStyles.label),
                    ],
                  ),
                  if (_hasPromo) ...[
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Promo Code',
                      hint: 'e.g. SAVE20',
                      controller: _promoCodeController,
                      validator: _hasPromo ? Validators.required : null,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Discount %',
                      hint: '10',
                      controller: _discountController,
                      validator:
                          _hasPromo ? Validators.positiveNumber : null,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate:
                              DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => _promoExpiry = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(_promoExpiry != null
                          ? 'Expires: ${DateFormat('dd/MM/yyyy').format(_promoExpiry!)}'
                          : 'Set Promo Expiry'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Save Ticket Type',
                    isLoading: state is EventLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
