import 'dart:async';
import 'package:flutter/material.dart';
import '../components/spec_components.dart';
import '../data/media_attachment_helper.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../theme/spec_theme.dart';

class ConsultationChatScreen extends StatefulWidget {
  final Consultation consultation;
  final String currentUserId;
  final List<ConsultationMessage> messages;
  final bool loading;
  final VoidCallback onBack;
  final void Function(String body, MessageType type) onSendMessage;
  final void Function(
    MessageType type,
    String fileName,
    String mimeType,
    int sizeBytes,
    String base64Data, {
    int? audioDurationSec,
  }) onSendAttachment;
  final VoidCallback onStartAudioCall;
  final VoidCallback onStartVideoCall;
  final VoidCallback onOpenPayment;
  final void Function(String) onNotify;

  const ConsultationChatScreen({
    super.key,
    required this.consultation,
    required this.currentUserId,
    required this.messages,
    required this.loading,
    required this.onBack,
    required this.onSendMessage,
    required this.onSendAttachment,
    required this.onStartAudioCall,
    required this.onStartVideoCall,
    required this.onOpenPayment,
    required this.onNotify,
  });

  @override
  State<ConsultationChatScreen> createState() => _ConsultationChatScreenState();
}

class _ConsultationChatScreenState extends State<ConsultationChatScreen> {
  final TextEditingController _draftCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final VoiceNoteRecorder _recorder = VoiceNoteRecorder();
  final VoiceNotePlayer _player = VoiceNotePlayer();

  MessageType _selectedType = MessageType.text;
  bool _isRecording = false;
  int _recordSec = 0;
  Timer? _recordTimer;
  String? _playingVoiceId;

  @override
  void dispose() {
    _draftCtrl.dispose();
    _scrollCtrl.dispose();
    _recordTimer?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ConsultationChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  Future<void> _startRecording() async {
    try {
      await _recorder.start();
      setState(() {
        _isRecording = true;
        _recordSec = 0;
      });
      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordSec++);
      });
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _stopAndSendRecording() async {
    _recordTimer?.cancel();
    setState(() => _isRecording = false);
    try {
      final vn = await _recorder.stopAndEncode();
      widget.onSendAttachment(
        MessageType.voiceNote,
        vn.fileName,
        vn.mimeType,
        vn.sizeBytes,
        vn.base64Data,
        audioDurationSec: vn.durationSec,
      );
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _cancelRecording() async {
    _recordTimer?.cancel();
    await _recorder.cancel();
    setState(() => _isRecording = false);
  }

  Future<void> _attachDocument() async {
    try {
      final att = await MediaAttachmentHelper.pickDocumentBase64();
      if (att != null) {
        widget.onSendAttachment(
          MessageType.document,
          att.fileName,
          att.mimeType,
          att.sizeBytes,
          att.base64Data,
        );
      }
    } catch (e) {
      widget.onNotify(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _send() {
    final txt = _draftCtrl.text.trim();
    if (txt.isEmpty) return;
    widget.onSendMessage(txt, _selectedType);
    _draftCtrl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDoctorSide = widget.consultation.doctorId == widget.currentUserId;
    final peerName = isDoctorSide
        ? widget.consultation.patientName
        : widget.consultation.doctorName;
    final peerRole = isDoctorSide
        ? CareRole.patient
        : CareRole.fromRaw(widget.consultation.doctorRole);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            SpecAvatarCircle(
              name: peerName.isEmpty ? 'Member' : peerName,
              role: peerRole,
              size: 38,
              showOnlineDot: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    peerName.isEmpty ? 'Consultation' : peerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    widget.consultation.specialty.isEmpty
                        ? '${peerRole.shortLabel} • E2E Encrypted'
                        : '${widget.consultation.specialty} • E2E Encrypted',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onStartAudioCall,
            icon: Icon(Icons.call_rounded, color: theme.colorScheme.primary),
          ),
          IconButton(
            onPressed: widget.onStartVideoCall,
            icon: Icon(Icons.videocam_rounded, color: theme.colorScheme.primary),
          ),
          IconButton(
            onPressed: widget.onOpenPayment,
            icon: const Icon(Icons.payments_rounded, color: SpecColors.success),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: widget.loading && widget.messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : widget.messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Send a message, voice note, or document to begin.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        itemCount: widget.messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final msg = widget.messages[idx];
                          final isMine = msg.senderId == widget.currentUserId;
                          final type = MessageType.fromRaw(msg.messageType);
                          return _ChatBubble(
                            msg: msg,
                            isMine: isMine,
                            type: type,
                            isPlaying: _playingVoiceId == msg.id,
                            onToggleVoice: () {
                              final b64 = msg.attachmentBase64;
                              if (b64 != null && b64.isNotEmpty) {
                                _player.toggle(msg.id, b64, (id) {
                                  if (mounted) {
                                    setState(() => _playingVoiceId = id);
                                  }
                                });
                              }
                            },
                            onOpenDocument: () async {
                              final b64 = msg.attachmentBase64;
                              if (b64 == null || b64.isEmpty) return;
                              try {
                                await MediaAttachmentHelper
                                    .openAttachmentInViewer(
                                  fileName: msg.attachmentName ?? 'document',
                                  mimeType: msg.attachmentMimeType ?? '*/*',
                                  base64Data: b64,
                                );
                              } catch (e) {
                                widget.onNotify('No app found to open this file.');
                              }
                            },
                          );
                        },
                      ),
          ),

          // Composer
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          MessageType.text,
                          MessageType.prescription,
                          MessageType.labNote,
                          MessageType.note,
                        ]
                            .map((t) => Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: FilterChip(
                                    selected: _selectedType == t,
                                    onSelected: (_) =>
                                        setState(() => _selectedType = t),
                                    label: Text(t.label,
                                        style: const TextStyle(fontSize: 11.5)),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_isRecording)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: SpecColors.emergency.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: SpecColors.emergency,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Recording ${formatDuration(_recordSec)}',
                                style: const TextStyle(
                                  fontFamily: specMonoFont,
                                  color: SpecColors.emergency,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _cancelRecording,
                              icon: const Icon(Icons.close_rounded),
                            ),
                            IconButton(
                              onPressed: _stopAndSendRecording,
                              icon: const Icon(
                                Icons.stop_rounded,
                                color: SpecColors.emergency,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Row(
                        children: [
                          IconButton(
                            onPressed: _attachDocument,
                            icon: const Icon(Icons.attach_file_rounded),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _draftCtrl,
                              maxLines: 4,
                              minLines: 1,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Message...',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          if (_draftCtrl.text.trim().isEmpty)
                            IconButton(
                              onPressed: _startRecording,
                              icon: Icon(
                                Icons.mic_rounded,
                                color: theme.colorScheme.primary,
                              ),
                            )
                          else
                            Material(
                              color: theme.colorScheme.primary,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _send,
                                child: const SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ConsultationMessage msg;
  final bool isMine;
  final MessageType type;
  final bool isPlaying;
  final VoidCallback onToggleVoice;
  final VoidCallback onOpenDocument;

  const _ChatBubble({
    required this.msg,
    required this.isMine,
    required this.type,
    required this.isPlaying,
    required this.onToggleVoice,
    required this.onOpenDocument,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = type == MessageType.paymentReceipt
        ? theme.colorScheme.tertiaryContainer
        : (isMine ? theme.colorScheme.primary : theme.colorScheme.surface);
    final fg = type == MessageType.paymentReceipt
        ? theme.colorScheme.onTertiaryContainer
        : (isMine ? Colors.white : theme.colorScheme.onSurface);

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          border: isMine || type == MessageType.paymentReceipt
              ? null
              : Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMine ? 16 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (type != MessageType.text &&
                type != MessageType.voiceNote &&
                type != MessageType.document) ...[
              Text(
                type.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isMine
                      ? Colors.white.withValues(alpha: 0.85)
                      : SpecColors.info,
                ),
              ),
              const SizedBox(height: 3),
            ],
            if (type == MessageType.voiceNote)
              InkWell(
                onTap: onToggleVoice,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isMine
                            ? Colors.white.withValues(alpha: 0.22)
                            : theme.colorScheme.primaryContainer,
                      ),
                      child: Icon(
                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: isMine ? Colors.white : theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPlaying ? 'Playing...' : 'Voice Note',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: fg,
                          ),
                        ),
                        Text(
                          formatDuration(msg.audioDurationSec ?? 0),
                          style: TextStyle(
                            fontFamily: specMonoFont,
                            fontSize: 11,
                            color: fg.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else if (type == MessageType.document)
              InkWell(
                onTap: onOpenDocument,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.description_rounded, color: fg, size: 22),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg.attachmentName ?? 'Document',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: fg,
                            ),
                          ),
                          Text(
                            formatFileSize(msg.attachmentSizeBytes ?? 0),
                            style: TextStyle(
                              fontSize: 11,
                              color: fg.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.open_in_new_rounded, color: fg, size: 16),
                  ],
                ),
              )
            else
              Text(msg.body, style: TextStyle(fontSize: 13.5, color: fg)),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                formatShortTime(msg.createdAtMs),
                style: TextStyle(
                  fontFamily: specMonoFont,
                  fontSize: 10,
                  color: fg.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
