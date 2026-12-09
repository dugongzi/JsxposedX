import 'dart:async';

import 'package:JsxposedX/common/pages/toast.dart';
import 'package:JsxposedX/common/widgets/custom_dialog.dart';
import 'package:JsxposedX/core/extensions/context_extensions.dart';
import 'package:JsxposedX/core/network/api_exception.dart';
import 'package:JsxposedX/features/ai/domain/constants/builtin_ai_config.dart';
import 'package:JsxposedX/features/ai/domain/models/builtin/ai_builtin_wallet.dart';
import 'package:JsxposedX/features/ai/presentation/pages/ai_builtin_login_page.dart';
import 'package:JsxposedX/features/ai/presentation/providers/builtin/ai_builtin_action_provider.dart';
import 'package:JsxposedX/features/ai/presentation/providers/builtin/ai_builtin_query_provider.dart';
import 'package:JsxposedX/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// 内置配置的账户额度卡片。
///
/// 展示面板账户的当前额度，低于阈值时标红并提示充值；
/// 右侧「获取额度」跳到沐雪官网（[builtinAiSiteUrl]），「兑换码兑换」直接在这里兑换并刷新额度。
class AiBuiltinWalletCard extends HookConsumerWidget {
  const AiBuiltinWalletCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<AiBuiltinWallet> wallet = ref.watch(builtinWalletProvider);
    final ValueNotifier<bool> redeeming = useState<bool>(false);

    /// 打开沐雪官网，用户在站内完成充值或购买额度。
    Future<void> openCreditDoc() async {
      await launchUrl(
        Uri.parse(builtinAiSiteUrl),
        mode: LaunchMode.externalApplication,
      );
    }

    /// 打开渠道状态看板，排查「余额够但请求失败」时先看渠道是否在线。
    Future<void> openChannelStatus() async {
      await launchUrl(
        Uri.parse(builtinAiStatusUrl),
        mode: LaunchMode.externalApplication,
      );
    }

    /// 令牌失效时回内置登录页重新走一遍，返回后刷新额度。
    Future<void> openLogin() async {
      await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (BuildContext context) => const AiBuiltinLoginPage(),
        ),
      );
      if (!context.mounted) return;
      ref.invalidate(builtinWalletProvider);
    }

    /// 弹框输入兑换码，兑换成功后由写侧失效额度查询，卡片自动重拉。
    Future<void> handleRedeem() async {
      if (redeeming.value) return;
      final String? code = await _promptRedeemCode(context);
      if (code == null || code.trim().isEmpty || !context.mounted) return;

      redeeming.value = true;
      try {
        await ref.read(aiBuiltinActionsProvider).redeemCode(code);
        if (!context.mounted) return;
        ToastMessage.show(l10n.aiBuiltinWalletRedeemSuccess);
      } on ApiException catch (error) {
        if (!context.mounted) return;
        ToastMessage.show(error.message);
      } catch (error) {
        if (!context.mounted) return;
        ToastMessage.show(l10n.aiBuiltinWalletRedeemFailed('$error'));
      } finally {
        redeeming.value = false;
      }
    }

    return _SectionCard(
      title: l10n.aiBuiltinWalletTitle,
      icon: Icons.account_balance_wallet_outlined,
      children: <Widget>[
        wallet.when(
          loading: () => SizedBox(
            height: 46.h,
            child: Center(
              child: SizedBox(
                width: 16.w,
                height: 16.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.colorScheme.primary,
                ),
              ),
            ),
          ),
          error: (Object error, StackTrace stackTrace) => _WalletFailed(
            message: error is ApiException
                ? error.message
                : l10n.aiBuiltinWalletFailed,
            onLogin: () => unawaited(openLogin()),
          ),
          data: (AiBuiltinWallet value) => _WalletBalance(
            balance: value.balance,
            onGetCredit: () => unawaited(openCreditDoc()),
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: redeeming.value
                  ? null
                  : () => unawaited(handleRedeem()),
              icon: redeeming.value
                  ? SizedBox(
                      width: 14.w,
                      height: 14.w,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.card_giftcard_rounded, size: 16.sp),
              label: Text(l10n.aiBuiltinWalletRedeem),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                textStyle: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Spacer(),
            // 渠道状态看板：余额之外，用户最常看的就是各分组渠道是否在线。
            TextButton.icon(
              onPressed: () => unawaited(openChannelStatus()),
              icon: Icon(Icons.monitor_heart_outlined, size: 15.sp),
              label: Text(context.isZh ? '渠道状态' : 'Status'),
              style: TextButton.styleFrom(
                foregroundColor: context.colorScheme.tertiary,
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.zero,
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                textStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            IconButton(
              onPressed: () => ref.invalidate(builtinWalletProvider),
              icon: Icon(
                Icons.refresh_rounded,
                size: 18.sp,
                color: context.colorScheme.onSurfaceVariant,
              ),
              tooltip: l10n.aiBuiltinWalletRefresh,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tightFor(width: 34.w, height: 34.w),
            ),
          ],
        ),
      ],
    );
  }
}

/// 分组卡片：图标 + 标题 + 内容。
///
/// 与设置页分组视觉保持一致：`surface` 底色、细描边、轻阴影。
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: scheme.outline.withValues(alpha: isDark ? 0.30 : 0.14),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: isDark ? 0.20 : 0.035),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18.sp, color: scheme.primary),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: context.textTheme.titleMedium?.color,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...children,
        ],
      ),
    );
  }
}

/// 额度正常态：金额 + 低额度提示 + 「获取额度」文字按钮。
class _WalletBalance extends StatelessWidget {
  const _WalletBalance({required this.balance, required this.onGetCredit});

  final double balance;
  final VoidCallback onGetCredit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool low = balance < builtinAiLowBalanceThreshold;
    final Color amountColor = low ? scheme.error : scheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              l10n.aiBuiltinWalletBalance,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: onGetCredit,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size.zero,
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              ),
              child: Text(
                l10n.aiBuiltinWalletGetCredit,
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          '\$${balance.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 26.sp,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: amountColor,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        if (low) ...<Widget>[
          SizedBox(height: 6.h),
          Row(
            children: <Widget>[
              Icon(
                Icons.error_outline_rounded,
                size: 14.sp,
                color: scheme.error,
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: Text(
                  l10n.aiBuiltinWalletLow,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    height: 1.35,
                    color: scheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 额度读取失败：说明原因并给出重新登录入口。
class _WalletFailed extends StatelessWidget {
  const _WalletFailed({required this.message, required this.onLogin});

  final String message;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;

    return Row(
      children: <Widget>[
        Icon(Icons.error_outline_rounded, size: 15.sp, color: scheme.error),
        SizedBox(width: 7.w),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5.sp,
              height: 1.35,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(width: 6.w),
        TextButton(
          onPressed: onLogin,
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: Size.zero,
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          ),
          child: Text(
            l10n.aiBuiltinWalletRelogin,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// 兑换码输入弹框；确认后返回兑换码，取消返回 null。
///
/// 用项目统一的 [CustomDialog]（SmartDialog 承载）而不是 [AlertDialog]，
/// 与设置页其他弹框保持同一套圆角、底色与按钮排布。
Future<String?> _promptRedeemCode(BuildContext context) async {
  final AppLocalizations l10n = context.l10n;
  final TextEditingController controller = TextEditingController();
  final ValueNotifier<bool> canSubmit = ValueNotifier<bool>(false);

  /// 提交当前输入框里的兑换码并关闭弹框。
  void submit() {
    final String code = controller.text.trim();
    if (code.isEmpty) return;
    SmartDialog.dismiss(result: code);
  }

  try {
    return await CustomDialog.show<String>(
      title: Text(l10n.aiBuiltinWalletRedeemTitle),
      child: TextField(
        controller: controller,
        autofocus: true,
        onChanged: (String text) => canSubmit.value = text.trim().isNotEmpty,
        onSubmitted: (String _) => submit(),
        style: TextStyle(fontSize: 14.sp),
        decoration: InputDecoration(
          hintText: l10n.aiBuiltinWalletRedeemHint,
          hintStyle: TextStyle(fontSize: 13.sp),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
      actionButtons: <Widget>[
        TextButton(
          onPressed: () => SmartDialog.dismiss(),
          child: Text(l10n.aiCancel),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: canSubmit,
          builder: (BuildContext context, bool enabled, Widget? child) {
            return FilledButton(
              onPressed: enabled ? submit : null,
              child: Text(l10n.aiBuiltinWalletRedeemConfirm),
            );
          },
        ),
      ],
    );
  } finally {
    controller.dispose();
    canSubmit.dispose();
  }
}
