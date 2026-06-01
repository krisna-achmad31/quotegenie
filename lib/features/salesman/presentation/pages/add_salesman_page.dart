import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/auth_scaffold.dart';
import '../../../auth/presentation/widgets/primary_button.dart';
import '../bloc/add_salesman_bloc.dart';

/// Add Salesman — sesuai Image 2 screen #7-8.
/// Setelah submit sukses → tampilkan invitation sent dialog.
class AddSalesmanPage extends StatelessWidget {
  const AddSalesmanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final user = (authState is AuthAuthenticated) ? authState.user : null;
    final dealershipId = user?.dealershipProfile?.id ?? '';
    final dialCode = user?.dialCode ?? '+91';
    final countryCode = user?.countryCode ?? 'IN';

    return BlocProvider(
      create: (_) => sl<AddSalesmanBloc>()
        ..add(AddSalesmanInitialized(
          dealershipId: dealershipId,
          dialCode: dialCode,
          countryCode: countryCode,
        )),
      child: const _AddSalesmanView(),
    );
  }
}

class _AddSalesmanView extends StatelessWidget {
  const _AddSalesmanView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddSalesmanBloc, AddSalesmanState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == AddSalesmanStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
        if (state.status == AddSalesmanStatus.success &&
            state.createdSalesman != null) {
          _showInvitationSentDialog(context, state);
        }
      },
      child: AuthScaffold(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Center(
                child: Text('Add Salesman', style: AppTypography.h2),
              ),
              const SizedBox(height: AppDimens.space24),
              const _AvatarPlaceholder(),
              const SizedBox(height: AppDimens.space24),
              const _NameField(),
              const SizedBox(height: AppDimens.space16),
              const _PhoneField(),
              const SizedBox(height: AppDimens.space16),
              const _EmailField(),
              const SizedBox(height: AppDimens.space16),
              const _CountryCodeLockedNote(),
              const SizedBox(height: AppDimens.space32),
              const _SubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  void _showInvitationSentDialog(BuildContext context, AddSalesmanState state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_outlined,
                    color: AppColors.success, size: 40),
              ),
              const SizedBox(height: AppDimens.space16),
              Text('Invitation Sent!', style: AppTypography.h3),
              const SizedBox(height: AppDimens.space8),
              Text(
                'An OTP has been sent to',
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                state.createdSalesman!.phoneNumber,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppDimens.space12),
              Text(
                'Share the OTP with ${state.createdSalesman!.fullName}\nto verify and activate their account.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppDimens.space24),
              PrimaryButton(
                label: 'OK, Got It',
                onPressed: () {
                  Navigator.pop(dialogCtx);
                  context.pop(); // kembali ke Manage Salesmen
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: const Icon(Icons.person_outline,
              size: 56, color: AppColors.textDisabled),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 2),
            ),
            child: const Icon(Icons.camera_alt_outlined,
                color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddSalesmanBloc, AddSalesmanState>(
      buildWhen: (p, c) => p.nameError != c.nameError,
      builder: (context, state) {
        return _LabeledField(
          label: 'Full Name',
          required: true,
          child: TextField(
            onChanged: (v) =>
                context.read<AddSalesmanBloc>().add(AddSalesmanNameChanged(v)),
            decoration: InputDecoration(
              hintText: 'Enter full name',
              errorText: state.nameError,
            ),
          ),
        );
      },
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddSalesmanBloc, AddSalesmanState>(
      buildWhen: (p, c) =>
          p.phoneError != c.phoneError || p.dialCode != c.dialCode,
      builder: (context, state) {
        return _LabeledField(
          label: 'Mobile Number',
          required: true,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
              border: Border.all(
                color: state.phoneError != null
                    ? AppColors.error
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.space12,
                    vertical: AppDimens.space16,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                        right: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Text(state.dialCode,
                          style: AppTypography.bodyLarge
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 4),
                      const Icon(Icons.lock_outline,
                          size: 14, color: AppColors.textSecondary),
                    ],
                  ),
                ),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    onChanged: (v) => context
                        .read<AddSalesmanBloc>()
                        .add(AddSalesmanPhoneChanged(v)),
                    style: AppTypography.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'Enter mobile number',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppDimens.space12,
                        vertical: AppDimens.space16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          errorText: state.phoneError,
        );
      },
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddSalesmanBloc, AddSalesmanState>(
      buildWhen: (p, c) => p.emailError != c.emailError,
      builder: (context, state) {
        return _LabeledField(
          label: 'Email (Optional)',
          child: TextField(
            keyboardType: TextInputType.emailAddress,
            onChanged: (v) =>
                context.read<AddSalesmanBloc>().add(AddSalesmanEmailChanged(v)),
            decoration: InputDecoration(
              hintText: 'Enter email address',
              errorText: state.emailError,
            ),
          ),
        );
      },
    );
  }
}

class _CountryCodeLockedNote extends StatelessWidget {
  const _CountryCodeLockedNote();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline,
              size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppDimens.space8),
          Expanded(
            child: Text(
              'Country code is locked to your dealership country.',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddSalesmanBloc, AddSalesmanState>(
      builder: (context, state) {
        return PrimaryButton(
          label: 'Send Invitation',
          isLoading: state.isSubmitting,
          onPressed: state.isValid
              ? () =>
                  context.read<AddSalesmanBloc>().add(const AddSalesmanSubmitted())
              : null,
        );
      },
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final bool required;
  final Widget child;
  final String? errorText;

  const _LabeledField({
    required this.label,
    required this.child,
    this.required = false,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: label,
                style: AppTypography.label.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (required)
                TextSpan(
                  text: ' *',
                  style:
                      AppTypography.label.copyWith(color: AppColors.error),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.space8),
        child,
        if (errorText != null) ...[
          const SizedBox(height: AppDimens.space4),
          Text(errorText!,
              style: AppTypography.caption.copyWith(color: AppColors.error)),
        ],
      ],
    );
  }
}
