import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/request_quote_bloc.dart';
import '../widgets/category_card.dart';
import '../widgets/selection_tile.dart';
import '../../../auth/presentation/widgets/primary_button.dart';

class RequestQuotePage extends StatefulWidget {
  const RequestQuotePage({super.key});

  @override
  State<RequestQuotePage> createState() => _RequestQuotePageState();
}

class _RequestQuotePageState extends State<RequestQuotePage> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RequestQuoteBloc(quoteRepository: sl()),
      child: BlocListener<RequestQuoteBloc, RequestQuoteState>(
        listenWhen: (p, c) => p.step != c.step,
        listener: (context, state) {
          _pageController.animateToPage(
            state.step.index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            leading: BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
              builder: (context, state) {
                if (state.step == RequestQuoteStep.requestSubmitted) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  onPressed: () {
                    if (state.step.index > 0) {
                      context.read<RequestQuoteBloc>().add(RequestQuotePreviousStep());
                    } else {
                      context.pop();
                    }
                  },
                );
              },
            ),
            title: Text(
              'Request a Quote',
              style: AppTypography.h4.copyWith(color: AppColors.textPrimary),
            ),
            centerTitle: true,
          ),
          body: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _CategorySelectionStep(),
              _VehicleUsageStep(),
              _MakeModelStep(),
              _AdditionalDetailsStep(),
              _LocationCoverageStep(),
              _ShareDetailsStep(),
              _ReviewSubmitStep(),
              _RequestSubmittedStep(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepPlaceholder(String title) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: AppTypography.h3),
              const SizedBox(height: 20),
              if (state.step != RequestQuoteStep.requestSubmitted)
                ElevatedButton(
                  onPressed: () => context.read<RequestQuoteBloc>().add(RequestQuoteNextStep()),
                  child: const Text('Next'),
                ),
              if (state.step == RequestQuoteStep.requestSubmitted)
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Go to My Requests'),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CategorySelectionStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What would you like a quote for?',
            style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppDimens.space24),
          CategoryCard(
            title: 'Vehicles',
            subtitle: 'Cars, Bikes, Trucks & more',
            icon: Icons.directions_car_outlined,
            onTap: () {
              context.read<RequestQuoteBloc>().add(const RequestQuoteCategorySelected('Vehicles'));
            },
          ),
          const SizedBox(height: AppDimens.space16),
          CategoryCard(
            title: 'Electronics',
            subtitle: 'Mobiles, Laptops, TVs & more',
            icon: Icons.devices_other_outlined,
            isEnabled: false,
            onTap: () {},
          ),
          const SizedBox(height: AppDimens.space16),
          CategoryCard(
            title: 'Other Products',
            subtitle: 'Home, Furniture & more',
            icon: Icons.shopping_cart_outlined,
            isEnabled: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _VehicleUsageStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select Vehicle Type', style: AppTypography.h4),
                    const SizedBox(height: AppDimens.space16),
                    SelectionTile(
                      label: 'Car',
                      icon: Icons.directions_car_outlined,
                      isSelected: state.vehicleType == 'Car',
                      onTap: () => context.read<RequestQuoteBloc>().add(
                            RequestQuoteVehicleDetailsChanged(vehicleType: 'Car', usageType: state.usageType),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SelectionTile(
                      label: 'Bike',
                      icon: Icons.directions_bike_outlined,
                      isSelected: state.vehicleType == 'Bike',
                      onTap: () => context.read<RequestQuoteBloc>().add(
                            RequestQuoteVehicleDetailsChanged(vehicleType: 'Bike', usageType: state.usageType),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SelectionTile(
                      label: 'Truck',
                      icon: Icons.local_shipping_outlined,
                      isSelected: state.vehicleType == 'Truck',
                      onTap: () => context.read<RequestQuoteBloc>().add(
                            RequestQuoteVehicleDetailsChanged(vehicleType: 'Truck', usageType: state.usageType),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space32),
                    Text('Select Usage Type', style: AppTypography.h4),
                    const SizedBox(height: AppDimens.space16),
                    SelectionTile(
                      label: 'New',
                      icon: Icons.fiber_new_outlined,
                      isSelected: state.usageType == 'New',
                      onTap: () => context.read<RequestQuoteBloc>().add(
                            RequestQuoteVehicleDetailsChanged(vehicleType: state.vehicleType, usageType: 'New'),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SelectionTile(
                      label: 'Used',
                      icon: Icons.history_outlined,
                      isSelected: state.usageType == 'Used',
                      onTap: () => context.read<RequestQuoteBloc>().add(
                            RequestQuoteVehicleDetailsChanged(vehicleType: state.vehicleType, usageType: 'Used'),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    SelectionTile(
                      label: 'Demo',
                      icon: Icons.verified_outlined,
                      isSelected: state.usageType == 'Demo',
                      onTap: () => context.read<RequestQuoteBloc>().add(
                            RequestQuoteVehicleDetailsChanged(vehicleType: state.vehicleType, usageType: 'Demo'),
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: PrimaryButton(
                label: 'Continue',
                onPressed: (state.vehicleType != null && state.usageType != null)
                    ? () => context.read<RequestQuoteBloc>().add(RequestQuoteNextStep())
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MakeModelStep extends StatelessWidget {
  final Map<String, List<String>> _mockData = {
    'Toyota': ['Fortuner', 'Innova Crysta', 'Innova Hycross', 'Glanza', 'Other'],
    'Hyundai': ['Creta', 'Venue', 'Verna', 'i20', 'Other'],
    'Kia': ['Seltos', 'Sonet', 'Carens', 'EV6', 'Other'],
    'Maruti Suzuki': ['Swift', 'Baleno', 'Brezza', 'Ertiga', 'Other'],
    'Honda': ['City', 'Amaze', 'Elevate', 'Other'],
    'Tata': ['Nexon', 'Punch', 'Harrier', 'Safari', 'Other'],
    'Other': ['Other'],
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        final makes = _mockData.keys.toList();
        final models = state.make != null ? _mockData[state.make] ?? <String>['Other'] : <String>[];

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Choose Make', style: AppTypography.h4),
                    const SizedBox(height: AppDimens.space16),
                    ...makes.map((make) => Padding(
                          padding: const EdgeInsets.only(bottom: AppDimens.space12),
                          child: SelectionTile(
                            label: make,
                            icon: Icons.business_outlined,
                            isSelected: state.make == make,
                            onTap: () => context.read<RequestQuoteBloc>().add(
                                  RequestQuoteMakeModelChanged(make: make, model: null),
                                ),
                          ),
                        )),
                    if (state.make != null) ...[
                      const SizedBox(height: AppDimens.space32),
                      Text('Choose Model', style: AppTypography.h4),
                      const SizedBox(height: AppDimens.space16),
                      ...models.map((model) => Padding(
                            padding: const EdgeInsets.only(bottom: AppDimens.space12),
                            child: SelectionTile(
                              label: model,
                              icon: Icons.directions_car_filled_outlined,
                              isSelected: state.model == model,
                              onTap: () => context.read<RequestQuoteBloc>().add(
                                    RequestQuoteMakeModelChanged(make: state.make, model: model),
                                  ),
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: PrimaryButton(
                label: 'Continue',
                onPressed: (state.make != null && state.model != null)
                    ? () => context.read<RequestQuoteBloc>().add(RequestQuoteNextStep())
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AdditionalDetailsStep extends StatefulWidget {
  @override
  State<_AdditionalDetailsStep> createState() => _AdditionalDetailsStepState();
}

class _AdditionalDetailsStepState extends State<_AdditionalDetailsStep> {
  final _minPriceCtrl = TextEditingController();
  final _maxPriceCtrl = TextEditingController();
  final _reqsCtrl = TextEditingController();

  @override
  void dispose() {
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    _reqsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDropdown(
                      label: 'Variant (Optional)',
                      hint: 'Select variant',
                      value: state.variant,
                      items: ['Base', 'Mid', 'Top', 'Luxury', 'Sport', 'Other'],
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteAdditionalDetailsChanged(
                              variant: v,
                              fuelType: state.fuelType,
                              transmission: state.transmission,
                              minPrice: state.minPrice,
                              maxPrice: state.maxPrice,
                              additionalRequirements: state.additionalRequirements,
                            ),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space16),
                    _buildDropdown(
                      label: 'Fuel Type (Optional)',
                      hint: 'Select fuel type',
                      value: state.fuelType,
                      items: ['Petrol', 'Diesel', 'Electric', 'CNG', 'Hybrid'],
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteAdditionalDetailsChanged(
                              variant: state.variant,
                              fuelType: v,
                              transmission: state.transmission,
                              minPrice: state.minPrice,
                              maxPrice: state.maxPrice,
                              additionalRequirements: state.additionalRequirements,
                            ),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space16),
                    _buildDropdown(
                      label: 'Transmission (Optional)',
                      hint: 'Select transmission',
                      value: state.transmission,
                      items: ['Manual', 'Automatic', 'IMT', 'AMT'],
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteAdditionalDetailsChanged(
                              variant: state.variant,
                              fuelType: state.fuelType,
                              transmission: v,
                              minPrice: state.minPrice,
                              maxPrice: state.maxPrice,
                              additionalRequirements: state.additionalRequirements,
                            ),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    Text('Expected Price Range (Optional)', style: AppTypography.label),
                    const SizedBox(height: AppDimens.space8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _minPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Min Price',
                              prefixText: '₹ ',
                            ),
                            onChanged: (v) => context.read<RequestQuoteBloc>().add(
                                  RequestQuoteAdditionalDetailsChanged(
                                    variant: state.variant,
                                    fuelType: state.fuelType,
                                    transmission: state.transmission,
                                    minPrice: v,
                                    maxPrice: state.maxPrice,
                                    additionalRequirements: state.additionalRequirements,
                                  ),
                                ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppDimens.space12),
                          child: Text('—'),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _maxPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Max Price',
                              prefixText: '₹ ',
                            ),
                            onChanged: (v) => context.read<RequestQuoteBloc>().add(
                                  RequestQuoteAdditionalDetailsChanged(
                                    variant: state.variant,
                                    fuelType: state.fuelType,
                                    transmission: state.transmission,
                                    minPrice: state.minPrice,
                                    maxPrice: v,
                                    additionalRequirements: state.additionalRequirements,
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.space24),
                    Text('Additional Requirements (Optional)', style: AppTypography.label),
                    const SizedBox(height: AppDimens.space8),
                    TextField(
                      controller: _reqsCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Sunroof, 7 Seater, ACC, etc.',
                      ),
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteAdditionalDetailsChanged(
                              variant: state.variant,
                              fuelType: state.fuelType,
                              transmission: state.transmission,
                              minPrice: state.minPrice,
                              maxPrice: state.maxPrice,
                              additionalRequirements: v,
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: PrimaryButton(
                label: 'Continue',
                onPressed: () => context.read<RequestQuoteBloc>().add(RequestQuoteNextStep()),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: AppDimens.space8),
        DropdownButtonFormField<String>(
          value: value,
          hint: Text(hint),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}

class _LocationCoverageStep extends StatelessWidget {
  final Map<String, List<String>> _mockLocations = {
    'Karnataka': ['Bangalore', 'Mysore', 'Hubli', 'Mangalore'],
    'Maharashtra': ['Mumbai', 'Pune', 'Nagpur', 'Nashik'],
    'Delhi': ['New Delhi', 'Old Delhi'],
    'Tamil Nadu': ['Chennai', 'Coimbatore', 'Madurai'],
    'Gujarat': ['Ahmedabad', 'Surat', 'Vadodara'],
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        final states = _mockLocations.keys.toList();
        final cities = state.state != null ? _mockLocations[state.state] ?? <String>[] : <String>[];

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Only salesmen from selected locations will receive this request.',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    _buildDropdown(
                      label: 'Country',
                      hint: 'Select country',
                      value: state.country,
                      items: ['India'],
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteLocationChanged(
                              country: v,
                              state: state.state,
                              city: state.city,
                            ),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space16),
                    _buildDropdown(
                      label: 'State',
                      hint: 'Select state',
                      value: state.state,
                      items: states,
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteLocationChanged(
                              country: state.country,
                              state: v,
                              city: null,
                            ),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space16),
                    _buildDropdown(
                      label: 'City',
                      hint: 'Select city',
                      value: state.city,
                      items: cities,
                      onChanged: (v) => context.read<RequestQuoteBloc>().add(
                            RequestQuoteLocationChanged(
                              country: state.country,
                              state: state.state,
                              city: v,
                            ),
                          ),
                    ),
                    const SizedBox(height: AppDimens.space32),
                    Container(
                      padding: const EdgeInsets.all(AppDimens.space16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                          const SizedBox(width: AppDimens.space12),
                          Expanded(
                            child: Text(
                              'Your request will be sent to salesmen in this selected area only.',
                              style: AppTypography.caption.copyWith(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: PrimaryButton(
                label: 'Continue',
                onPressed: (state.country != null && state.state != null && state.city != null)
                    ? () => context.read<RequestQuoteBloc>().add(RequestQuoteNextStep())
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: AppDimens.space8),
        DropdownButtonFormField<String>(
          value: value,
          hint: Text(hint),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}

class _ShareDetailsStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How would you like to share your contact details?',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    _ContactShareTile(
                      label: 'Share Phone Number',
                      value: '+91 98765 43210',
                      isSelected: state.shareOption == 'Phone',
                      onTap: () => context.read<RequestQuoteBloc>().add(const RequestQuoteShareOptionChanged('Phone')),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    _ContactShareTile(
                      label: 'Share Email Address',
                      value: 'john.doe@email.com',
                      isSelected: state.shareOption == 'Email',
                      onTap: () => context.read<RequestQuoteBloc>().add(const RequestQuoteShareOptionChanged('Email')),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    _ContactShareTile(
                      label: 'Share Both',
                      value: 'Phone & Email',
                      isSelected: state.shareOption == 'Both',
                      onTap: () => context.read<RequestQuoteBloc>().add(const RequestQuoteShareOptionChanged('Both')),
                    ),
                    const SizedBox(height: AppDimens.space12),
                    _ContactShareTile(
                      label: 'Share None',
                      value: 'Keep my details private',
                      isSelected: state.shareOption == 'None',
                      onTap: () => context.read<RequestQuoteBloc>().add(const RequestQuoteShareOptionChanged('None')),
                    ),
                    const SizedBox(height: AppDimens.space32),
                    Center(
                      child: Text(
                        'You can change this later.',
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: PrimaryButton(
                label: 'Continue',
                onPressed: state.shareOption != null
                    ? () => context.read<RequestQuoteBloc>().add(RequestQuoteNextStep())
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReviewSubmitStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimens.space24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Review Your Request', style: AppTypography.h4),
                    const SizedBox(height: AppDimens.space16),
                    Container(
                      padding: const EdgeInsets.all(AppDimens.space20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _SummaryRow(label: 'Category', value: '${state.category} - ${state.vehicleType}'),
                          _SummaryRow(label: 'Usage Type', value: state.usageType ?? '-'),
                          _SummaryRow(label: 'Make', value: state.make ?? '-'),
                          _SummaryRow(label: 'Model', value: state.model ?? '-'),
                          if (state.variant != null) _SummaryRow(label: 'Variant', value: state.variant!),
                          if (state.fuelType != null) _SummaryRow(label: 'Fuel Type', value: state.fuelType!),
                          _SummaryRow(label: 'Location', value: '${state.city}, ${state.state}'),
                          if (state.minPrice != null || state.maxPrice != null)
                            _SummaryRow(label: 'Budget', value: '₹ ${state.minPrice ?? '0'} - ${state.maxPrice ?? 'Any'}'),
                          _SummaryRow(label: 'Request Validity', value: '24 Hours'),
                          _SummaryRow(label: 'Request Priority', value: 'High'),
                          const Divider(height: 32),
                          Row(
                            children: [
                              Text('Buyer Score', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                              const Spacer(),
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const Icon(Icons.star_border, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text('Good', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.success)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.space16),
                    Center(
                      child: TextButton(
                        onPressed: () => context.read<RequestQuoteBloc>().add(RequestQuotePreviousStep()),
                        child: Text(
                          'Edit Details',
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.space24),
              child: PrimaryButton(
                label: 'Submit Request',
                isLoading: state.isSubmitting,
                onPressed: () => context.read<RequestQuoteBloc>().add(RequestQuoteSubmitted()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RequestSubmittedStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestQuoteBloc, RequestQuoteState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(AppDimens.space24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 80,
                ),
              ),
              const SizedBox(height: AppDimens.space32),
              Text(
                'Your request has been\nsubmitted!',
                textAlign: TextAlign.center,
                style: AppTypography.h2,
              ),
              const SizedBox(height: AppDimens.space12),
              Text(
                'Only salesmen from your\nselected location will\nreceive this request.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimens.space16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'Request ID',
                      style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.requestId ?? 'QR-2024-XXXXXX',
                      style: AppTypography.h4.copyWith(letterSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Go to My Requests',
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: AppDimens.space12),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.space12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactShareTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const _ContactShareTile({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.space16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
