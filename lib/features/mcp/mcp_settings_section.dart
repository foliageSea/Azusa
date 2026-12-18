import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../shared/icon_action.dart';
import '../../shared/loading_button.dart';
import '../../shared/localization.dart';
import '../../shared/responsive_button.dart';
import '../../shared/secret_text_field.dart';
import '../../shared/status_badge.dart';
import '../../shared/widgets.dart';
import 'mcp_service.dart';
import 'mcp_settings.dart';

class McpSettingsSection extends ConsumerStatefulWidget {
  const McpSettingsSection({this.locked = false, super.key});

  final bool locked;

  @override
  ConsumerState<McpSettingsSection> createState() => _McpSettingsSectionState();
}

class _McpSettingsSectionState extends ConsumerState<McpSettingsSection> {
  final _portController = TextEditingController();
  final _tokenController = TextEditingController();
  bool _loaded = false;
  bool _enabled = false;
  bool _allowWrites = false;
  bool _tokenVisible = false;
  bool _saving = false;

  @override
  void dispose() {
    _portController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  void _syncFromSettings(McpSettings value) {
    _enabled = value.enabled;
    _allowWrites = value.allowWrites;
    _portController.text = value.port.toString();
    _tokenController.text = value.authToken;
    _loaded = true;
  }

  Future<void> _save() async {
    final l = context.l10n;
    final parsedPort = int.tryParse(_portController.text.trim());
    if (parsedPort == null ||
        parsedPort < McpSettings.minPort ||
        parsedPort > McpSettings.maxPort) {
      notifyUser(context, l.mcpPortInvalid, type: NoticeType.error);
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(mcpSettingsProvider.notifier)
          .save(
            McpSettings(
              enabled: _enabled,
              port: parsedPort,
              allowWrites: _allowWrites,
              authToken: _tokenController.text.trim(),
            ),
          );
      if (mounted) {
        notifyUser(context, l.configurationSaved, type: NoticeType.success);
      }
    } catch (error) {
      if (mounted) {
        notifyUser(context, l.saveFailed(error.toString()), type: NoticeType.error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _generateToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    final token = base64UrlEncode(bytes).replaceAll('=', '');
    setState(() {
      _tokenController.text = token;
      _tokenVisible = true;
    });
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      notifyUser(context, context.l10n.mcpCopied, type: NoticeType.success);
    }
  }

  String _clientConfigJson(McpSettings settings) {
    final headers = settings.authToken.trim().isEmpty
        ? null
        : {'Authorization': 'Bearer ${settings.authToken.trim()}'};
    final config = {
      'mcpServers': {
        'azusa': {
          'url': settings.streamableHttpUrl,
          'headers': ?headers,
        },
      },
    };
    return const JsonEncoder.withIndent('  ').convert(config);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final supported = ref.watch(mcpSupportedProvider);
    if (!supported) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Surface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.mcpServer,
                style: context.theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.mcpDesktopOnly,
                style: context.theme.typography.body.sm.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final settingsAsync = ref.watch(mcpSettingsProvider);
    final serverState = ref.watch(mcpServerProvider);
    final disabled = widget.locked || _saving;

    return settingsAsync.when(
      loading: () => const Center(child: FCircularProgress()),
      error: (error, _) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Surface(child: Text(l.configurationLoadFailed(error.toString()))),
      ),
      data: (saved) {
        if (!_loaded) _syncFromSettings(saved);
        final effectivePort =
            serverState.port ??
            int.tryParse(_portController.text.trim()) ??
            saved.port;
        final previewSettings = McpSettings(
          enabled: _enabled,
          port: effectivePort.clamp(McpSettings.minPort, McpSettings.maxPort),
          allowWrites: _allowWrites,
          authToken: _tokenController.text.trim(),
        );
        final (tone, statusLabel) = switch (serverState.status) {
          McpServerStatus.running => (
            StatusTone.success,
            l.mcpStatusRunning(serverState.port ?? saved.port),
          ),
          McpServerStatus.starting => (StatusTone.info, l.mcpStatusStarting),
          McpServerStatus.stopped => (StatusTone.warning, l.mcpStatusStopped),
          McpServerStatus.error => (
            StatusTone.error,
            l.mcpStatusError(serverState.error ?? ''),
          ),
        };

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.mcpServer,
                      style: context.theme.typography.body.lg.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    StatusBadge(
                      tone: tone,
                      child: Text(statusLabel),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FCheckbox(
                  key: const ValueKey('mcp-enabled-checkbox'),
                  label: Text(l.mcpEnabled),
                  value: _enabled,
                  enabled: !disabled,
                  onChange: (value) => setState(() => _enabled = value),
                ),
                const SizedBox(height: 14),
                FCheckbox(
                  key: const ValueKey('mcp-allow-writes-checkbox'),
                  label: Text(l.mcpAllowWrites),
                  description: Text(l.mcpAllowWritesHint),
                  value: _allowWrites,
                  enabled: !disabled,
                  onChange: (value) => setState(() => _allowWrites = value),
                ),
                const SizedBox(height: 18),
                FTextField(
                  key: const ValueKey('mcp-port-field'),
                  label: Text(l.mcpPort),
                  enabled: !disabled,
                  keyboardType: TextInputType.number,
                  control: .managed(controller: _portController),
                ),
                const SizedBox(height: 16),
                SecretTextField(
                  fieldKey: const ValueKey('mcp-token-field'),
                  toggleKey: const ValueKey('mcp-token-toggle'),
                  controller: _tokenController,
                  label: l.mcpAuthToken,
                  visible: _tokenVisible,
                  enabled: !disabled,
                  showLabel: l.showApiKey,
                  hideLabel: l.hideApiKey,
                  onVisibilityChange: (visible) =>
                      setState(() => _tokenVisible = visible),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    LoadingButton(
                      key: const ValueKey('mcp-save-button'),
                      label: l.save,
                      loading: _saving,
                      onPress: disabled ? null : _save,
                    ),
                    FButton(
                      variant: .outline,
                      builder: responsiveButtonContent,
                      onPress: disabled ? null : _generateToken,
                      child: Text(l.mcpGenerateToken),
                    ),
                    if (saved.enabled)
                      FButton(
                        variant: .outline,
                        builder: responsiveButtonContent,
                        onPress: disabled
                            ? null
                            : () => ref.read(mcpServerProvider.notifier).restart(),
                        child: Text(l.mcpRestart),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const FDivider(),
                const SizedBox(height: 16),
                Text(
                  l.mcpEndpoints,
                  style: context.theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                _EndpointRow(
                  label: l.mcpStreamableEndpoint,
                  url: previewSettings.streamableHttpUrl,
                  copyLabel: l.mcpCopyUrl,
                  onCopy: () => _copyText(previewSettings.streamableHttpUrl),
                ),
                const SizedBox(height: 8),
                _EndpointRow(
                  label: l.mcpSseEndpoint,
                  url: previewSettings.sseUrl,
                  copyLabel: l.mcpCopyUrl,
                  onCopy: () => _copyText(previewSettings.sseUrl),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FButton(
                    variant: .outline,
                    builder: responsiveButtonContent,
                    prefix: const Icon(FLucideIcons.copy),
                    onPress: () => _copyText(_clientConfigJson(previewSettings)),
                    child: Text(l.mcpCopyClientConfig),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EndpointRow extends StatelessWidget {
  const _EndpointRow({
    required this.label,
    required this.url,
    required this.copyLabel,
    required this.onCopy,
  });

  final String label;
  final String url;
  final String copyLabel;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label:',
          style: context.theme.typography.body.sm.copyWith(
            color: context.theme.colors.mutedForeground,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            url,
            overflow: TextOverflow.ellipsis,
            style: context.theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 4),
        IconAction(
          label: copyLabel,
          icon: FLucideIcons.copy,
          iconSize: 16,
          onPress: onCopy,
        ),
      ],
    );
  }
}
