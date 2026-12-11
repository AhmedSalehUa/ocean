import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors/api_exception.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../core/utils/app_log.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/capture_source_sheet.dart';
import '../../core/widgets/eyebrow.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/top_bar.dart';
import '../../data/models/master_po.dart';
import '../../data/models/master_step.dart';
import '../../data/models/workflow_step.dart';
import '../../data/repositories/delivery_repository.dart';
import '../../l10n/app_l10n.dart';
import '../../routing/routes.dart';
import '../../services/camera_service.dart';
import '../../services/location_service.dart';
import '../../services/pdf_service.dart';
import '../auth/auth_provider.dart';
import '../dashboard/master_pos_provider.dart';
import 'assign_assistant_sheet.dart';

/// Options offered when an LPO step is tapped.
enum _LpoAction { capture, assign }

/// First page after tapping a master PO: the master's workflow steps
/// (spec §5 `steps` array) in a modern list. Choosing a step drills into the
/// vendors for that step, captures (LPO), or assigns an assistant.
class MasterStepsScreen extends StatefulWidget {
  const MasterStepsScreen({super.key, required this.masterId});
  final String masterId;

  @override
  State<MasterStepsScreen> createState() => _MasterStepsScreenState();
}

class _MasterStepsScreenState extends State<MasterStepsScreen> {
  // When the master-pos list response carries no `steps` (e.g. the assistant
  // payload), derive them from the master's vendor POs.
  List<MasterStep>? _fallbackSteps;
  bool _loadingFallback = false;

  MasterPo? _master(BuildContext context) {
    for (final m in context.read<MasterPosProvider>().items) {
      if (m.id == widget.masterId) return m;
    }
    return null;
  }

  /// Open the master PO's soft copy (e.g. the LPO PDF) in the device's
  /// browser / viewer.
  Future<void> _openSoftCopy(BuildContext context, MasterPo master) async {
    final t = AppL10n.of(context);
    final repo = context.read<DeliveryRepository>();
    final uri = Uri.tryParse(repo.fileUrl(master.softCopyUrl!));
    var ok = false;
    if (uri != null) {
      try {
        ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (e, st) {
        AppLog.error('MasterStepsScreen._openSoftCopy', e, st);
        ok = false;
      }
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.softCopyUnavailable)));
    }
  }

  Future<void> _loadFallbackSteps() async {
    if (_loadingFallback) return;
    _loadingFallback = true;
    setState(() {});
    final repo = context.read<DeliveryRepository>();
    try {
      final vendors = (await repo.listVendors(widget.masterId)).vendors;
      // Aggregate each workflow step across the vendors into a master step.
      final byId = <String, MasterStep>{};
      final acc = <String, ({int target, int done})>{};
      for (final v in vendors) {
        final steps = await repo.steps(v.id);
        for (final w in steps) {
          final isItem = w.stepLevel == StepLevel.item ||
              (w.requiresItemPhoto && !w.requiresShipmentPhoto);
          final target = isItem ? (w.totalItems > 0 ? w.totalItems : 1) : 1;
          final done = isItem
              ? w.itemCompletedCount
              : (w.shipmentCompleted ? 1 : 0);
          final prev = acc[w.id] ?? (target: 0, done: 0);
          acc[w.id] = (target: prev.target + target, done: prev.done + done);
          byId[w.id] = MasterStep(
            id: w.id,
            nameEn: w.nameEn,
            nameAr: w.nameAr,
            stepLevel: w.stepLevel,
            sortOrder: w.sortOrder,
            isRequired: w.isRequired,
            isFinalStep: w.isFinalStep,
          );
        }
      }
      final out = <MasterStep>[];
      for (final e in byId.entries) {
        final a = acc[e.key]!;
        final status = a.target == 0
            ? MasterStepStatus.notApplicable
            : a.done >= a.target
                ? MasterStepStatus.completed
                : a.done > 0
                    ? MasterStepStatus.inProgress
                    : MasterStepStatus.pending;
        final s = e.value;
        out.add(MasterStep(
          id: s.id,
          nameEn: s.nameEn,
          nameAr: s.nameAr,
          stepLevel: s.stepLevel,
          sortOrder: s.sortOrder,
          isRequired: s.isRequired,
          isFinalStep: s.isFinalStep,
          status: status,
          isCompleted: status == MasterStepStatus.completed,
          targetCount: a.target,
          completedCount: a.done,
        ));
      }
      out.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      if (!mounted) return;
      setState(() {
        _fallbackSteps = out;
        _loadingFallback = false;
      });
    } catch (e, st) {
      AppLog.error('MasterStepsScreen._loadFallbackSteps', e, st);
      if (!mounted) return;
      setState(() {
        _fallbackSteps = const [];
        _loadingFallback = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final locale = t.locale.languageCode;
    // Subscribe so the list reflects status changes (e.g. after an LPO
    // capture refreshes the masters).
    context.watch<MasterPosProvider>();
    final master = _master(context);
    final listSteps = master?.steps ?? const <MasterStep>[];
    // Fall back to vendor-derived steps whenever the master carries none —
    // even if the master isn't in the dashboard list (e.g. the backend
    // dropped it for the assistant after completion). Uses widget.masterId.
    if (listSteps.isEmpty && _fallbackSteps == null && !_loadingFallback) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadFallbackSteps());
    }
    final steps = listSteps.isNotEmpty ? listSteps : (_fallbackSteps ?? const <MasterStep>[]);
    final applicable = steps.where((s) => s.status.isApplicable).toList();
    // The order can be finished once every REQUIRED step is complete;
    // optional steps never block it. (If no step is marked required, fall
    // back to requiring all applicable steps.)
    final required = applicable.where((s) => s.isRequired).toList();
    final mustBeDone = required.isNotEmpty ? required : applicable;
    final allStepsDone = mustBeDone.isNotEmpty && mustBeDone.every((s) => s.status.isCompleted);

    // The steps page can be reached by push (from the dashboard) or by `go`
    // (returning here after completing a step, which replaces the stack).
    // Either way "back" must land on the dashboard, never exit the app.
    final canPop = context.canPop();
    void goBack() => canPop ? context.pop() : context.go(Routes.dashboard);

    return PopScope(
      canPop: canPop,
      onPopInvoked: (didPop) {
        if (!didPop) context.go(Routes.dashboard);
      },
      child: Scaffold(
      appBar: TrailTopBar(
        leading: RoundIconBtn(
          icon: Icons.chevron_left_rounded,
          onPressed: goBack,
        ),
        title: master?.masterPoNumber ?? t.masterStepsTitle,
        trailing: RoundIconBtn(icon: Icons.more_horiz_rounded, onPressed: () {}),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            if (master != null && master.hasSoftCopy) ...[
              AppButton(
                label: t.downloadSoftCopy,
                variant: AppBtnVariant.soft,
                leading: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: () => _openSoftCopy(context, master),
              ),
              const SizedBox(height: 16),
            ],
            if (steps.isEmpty)
              _loadingFallback
                  ? const Padding(
                      padding: EdgeInsets.only(top: 80),
                      child: Center(child: CircularProgressIndicator(color: AppColors.accentInk)),
                    )
                  : _EmptyState(message: t.noStepsYet)
            else ...[
              Eyebrow('${t.masterStepsEyebrow} · ${steps.length}'),
              const SizedBox(height: 4),
              Text(t.chooseStepSubtitle, style: AppType.bodyMuted),
              const SizedBox(height: 16),
              for (var i = 0; i < steps.length; i++) ...[
                _StepCard(
                  step: steps[i],
                  localeCode: locale,
                  onTap: () => _openStep(context, steps[i]),
                ),
                const SizedBox(height: 12),
              ],
              // Once every required step is done, the order can be finalized
              // here (optional steps don't block) — for the assistant too.
              if (allStepsDone) ...[
                const SizedBox(height: 8),
                AppButton(
                  label: t.confirmFinalDelivery,
                  trailing: const Icon(Icons.flag_rounded),
                  onPressed: () => _finishMaster(context),
                ),
              ],
            ],
          ],
        ),
      ),
      ),
    );
  }

  void _openStep(BuildContext context, MasterStep step) {
    // A not-applicable step has no targets under this master → nothing to do.
    if (!step.status.isApplicable) return;
    // LPO is a Master-PO-level step (no per-vendor breakdown): offer capturing
    // its photo or assigning it to an assistant.
    if (step.stepLevel == StepLevel.lpo) {
      _openLpoOptions(context, step);
      return;
    }
    context.push(Routes.stepVendorsPath(widget.masterId, step.id));
  }

  Future<void> _openLpoOptions(BuildContext context, MasterStep step) async {
    final t = AppL10n.of(context);
    final locale = t.locale.languageCode;
    // Only the representative may assign a step to an assistant.
    final isRep = context.read<AuthProvider>().user?.isRepresentative ?? false;
    final action = await showModalBottomSheet<_LpoAction>(
      context: context,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.nameFor(locale),
                  style: AppType.bodyLg.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_camera_rounded, color: AppColors.accentInk),
                title: Text(t.captureImage, style: AppType.body),
                onTap: () => Navigator.of(context).pop(_LpoAction.capture),
              ),
              if (isRep)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_add_alt_1_outlined, color: AppColors.ink2),
                  title: Text(t.assignAssistant, style: AppType.body),
                  onTap: () => Navigator.of(context).pop(_LpoAction.assign),
                ),
            ],
          ),
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    if (action == _LpoAction.capture) {
      await _captureLpo(context, step);
    } else {
      await pickAndAssignStep(context, masterId: widget.masterId, stepId: step.id);
    }
  }

  /// LPO capture: take (primary) or pick from the gallery one or more photos
  /// (combined into a single PDF when more than one), attach GPS, and post it
  /// to the master-scoped lpo-steps endpoint.
  Future<void> _captureLpo(BuildContext context, MasterStep step) async {
    final t = AppL10n.of(context);
    final repo = context.read<DeliveryRepository>();
    final location = context.read<LocationService>();
    final camera = context.read<CameraService>();
    final masters = context.read<MasterPosProvider>();
    final messenger = ScaffoldMessenger.of(context);

    // Capture loop: each photo comes from the camera (primary) or the
    // gallery; after each one, offer to add another.
    final shots = <File>[];
    while (true) {
      final source = await showCaptureSourceSheet(context, allowDocument: false);
      if (source == null) break;
      final file = source == CaptureSource.gallery
          ? await camera.pickFromGallery()
          : await camera.takePhoto();
      if (file == null) break;
      shots.add(file);
      if (!context.mounted) return;
      final more = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(t.photosCaptured(shots.length)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.done)),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true), child: Text(t.addAnotherPhoto)),
          ],
        ),
      );
      if (more != true) break;
      if (!context.mounted) return;
    }
    if (shots.isEmpty || !context.mounted) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      duration: const Duration(minutes: 1),
      content: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(t.uploadingLpoProof)),
        ],
      ),
    ));
    try {
      final fix = await location.currentFix();
      final file = shots.length == 1
          ? shots.first
          : await const PdfService().imagesToPdf(shots, baseName: 'lpo-${step.id}');
      await repo.lpoPhoto(
        masterPoId: widget.masterId,
        stepId: step.id,
        file: file,
        lat: fix?.lat,
        lng: fix?.lng,
        accuracyMeters: fix?.accuracyMeters,
      );
      messenger.hideCurrentSnackBar();
      await masters.refresh();
      if (!context.mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(t.lpoProofUploaded)));
    } on ApiException catch (e, st) {
      messenger.hideCurrentSnackBar();
      AppLog.error('MasterStepsScreen._captureLpo', e, st);
      messenger.showSnackBar(SnackBar(content: Text('${t.lpoProofUploadFailed} (${e.message})')));
    } catch (e, st) {
      messenger.hideCurrentSnackBar();
      AppLog.error('MasterStepsScreen._captureLpo', e, st);
      messenger.showSnackBar(SnackBar(content: Text('${t.lpoProofUploadFailed} ($e)')));
    }
  }

  /// Finish the order: POST /master-pos/:id/finalize to end the whole PO
  /// (all its vendor POs), for both the representative and the assistant.
  Future<void> _finishMaster(BuildContext context) async {
    final t = AppL10n.of(context);
    final repo = context.read<DeliveryRepository>();
    final masters = context.read<MasterPosProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.finalizeTitle),
        content: Text(t.finishOrderBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.confirmFinalDelivery)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      duration: const Duration(minutes: 1),
      content: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(t.finalize)),
        ],
      ),
    ));
    try {
      await repo.finalizeMaster(widget.masterId);
      messenger.hideCurrentSnackBar();
      await masters.refresh();
      if (!context.mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(t.poFinished)));
      context.go(Routes.dashboard);
    } catch (e, st) {
      messenger.hideCurrentSnackBar();
      AppLog.error('MasterStepsScreen._finishMaster', e, st);
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}

/// One workflow step row: level tile, name, status, and a rolled-up progress
/// bar across the whole master PO.
class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.localeCode,
    required this.onTap,
  });

  final MasterStep step;
  final String localeCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final applicable = step.status.isApplicable;
    final level = _levelStyle(t);
    final status = _statusStyle(t);

    return Opacity(
      opacity: applicable ? 1 : 0.55,
      child: AppCard(
        onTap: applicable ? onTap : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Level tile with the step's ordinal.
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: step.status.isCompleted ? AppColors.accentSoft : AppColors.bgDeep,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    level.icon,
                    size: 20,
                    color: step.status.isCompleted ? AppColors.accentInk : AppColors.ink2,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              step.nameFor(localeCode),
                              style: AppType.bodyLg.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppChip(label: status.label, tone: status.tone),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(level.label, style: AppType.mono10.copyWith(color: AppColors.muted)),
                          const _Dot(),
                          Text(
                            step.isRequired ? t.stepRequired : t.stepOptional,
                            style: AppType.mono10.copyWith(color: AppColors.muted),
                          ),
                          if (step.isFinalStep) ...[
                            const _Dot(),
                            Text(t.stepFinal,
                                style: AppType.mono10.copyWith(color: AppColors.muted)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (applicable) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                ],
              ],
            ),
            if (applicable && step.targetCount > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SimpleProgressBar(
                      value: step.progress,
                      color: step.status.isCompleted ? AppColors.accent : AppColors.accentInk,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    t.stepTargetsProgress(step.completedCount, step.targetCount),
                    style: AppType.mono10.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  ({String label, IconData icon}) _levelStyle(AppL10n t) {
    return switch (step.stepLevel) {
      StepLevel.lpo => (label: t.stepLevelLpo, icon: Icons.description_outlined),
      StepLevel.item => (label: t.stepLevelItem, icon: Icons.inventory_2_outlined),
      StepLevel.vendor ||
      StepLevel.unknown =>
        (label: t.stepLevelVendor, icon: Icons.local_shipping_outlined),
    };
  }

  ({String label, ChipTone tone}) _statusStyle(AppL10n t) {
    return switch (step.status) {
      MasterStepStatus.completed => (label: t.stepStatusCompleted, tone: ChipTone.green),
      MasterStepStatus.inProgress => (label: t.stepStatusInProgress, tone: ChipTone.warn),
      MasterStepStatus.pending => (label: t.stepStatusPending, tone: ChipTone.neutral),
      MasterStepStatus.notApplicable ||
      MasterStepStatus.unknown =>
        (label: t.stepStatusNotApplicable, tone: ChipTone.soft),
    };
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) => Text(
        '·',
        style: AppType.mono10.copyWith(color: AppColors.muted),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.timeline_outlined, size: 40, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(message, style: AppType.bodyMuted, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
