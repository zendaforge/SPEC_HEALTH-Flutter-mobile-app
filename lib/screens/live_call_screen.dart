import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../call/webrtc_call_manager.dart';
import '../data/spec_models.dart';
import '../theme/spec_colors.dart';
import '../viewmodel/spec_view_model.dart';

class LiveCallScreen extends StatefulWidget {
  final ActiveCallSession session;
  final Stream<CallSignal> callSignals;
  final void Function(String type, String callType, String payloadJson)
      onPublishSignal;
  final void Function(int durationSec, String outcome) onEndCall;

  const LiveCallScreen({
    super.key,
    required this.session,
    required this.callSignals,
    required this.onPublishSignal,
    required this.onEndCall,
  });

  @override
  State<LiveCallScreen> createState() => _LiveCallScreenState();
}

class _LiveCallScreenState extends State<LiveCallScreen> {
  late final WebRtcCallManager _callManager;
  StreamSubscription<CallSignal>? _signalSub;
  Timer? _durationTimer;
  Timer? _timeoutTimer;
  int _elapsedSec = 0;
  bool _ended = false;
  bool _hasAudioPerm = false;
  bool _hasCameraPerm = false;

  @override
  void initState() {
    super.initState();
    _callManager = WebRtcCallManager(
      onLocalSignal: (e) =>
          widget.onPublishSignal(e.type, e.callType, e.payloadJson),
    )..addListener(_onManagerChange);

    _signalSub = widget.callSignals.listen((sig) {
      if (sig.consultationId != widget.session.consultation.id) return;
      switch (sig.type) {
        case 'call:ringing':
          _callManager.markRinging();
          break;
        case 'call:answer':
          if (sig.payloadJson.isNotEmpty) {
            _callManager.handleRemoteAnswer(sig.payloadJson);
          }
          break;
        case 'call:ice-candidate':
          if (sig.payloadJson.isNotEmpty) {
            _callManager.handleRemoteIceCandidate(sig.payloadJson);
          }
          break;
        case 'call:reject':
          _finishCall('DECLINED');
          break;
        case 'call:hangup':
        case 'call:end':
          _finishCall(_elapsedSec > 0 ? 'COMPLETED' : 'MISSED');
          break;
      }
    });

    _requestPermissionsAndStart();

    if (widget.session.isCaller) {
      _timeoutTimer = Timer(const Duration(seconds: 45), () {
        if (!_ended &&
            (_callManager.status == LiveCallStatus.calling ||
                _callManager.status == LiveCallStatus.ringing)) {
          _finishCall('MISSED');
        }
      });
    }
  }

  void _onManagerChange() {
    if (!mounted) return;
    if (_callManager.status == LiveCallStatus.connected &&
        _durationTimer == null) {
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsedSec++);
      });
    }
    setState(() {});
  }

  Future<void> _requestPermissionsAndStart() async {
    final mic = await Permission.microphone.request();
    _hasAudioPerm = mic.isGranted;
    if (widget.session.mode == CallMode.video) {
      final cam = await Permission.camera.request();
      _hasCameraPerm = cam.isGranted;
    }
    if (!mounted) return;
    setState(() {});
    await _callManager.start(
      mode: widget.session.mode,
      hasCameraPermission: _hasCameraPerm,
      hasAudioPermission: _hasAudioPerm,
      isCaller: widget.session.isCaller,
      remoteOfferJson: widget.session.remoteOfferJson,
    );
  }

  void _finishCall(String outcome) {
    if (_ended) return;
    _ended = true;
    _durationTimer?.cancel();
    _timeoutTimer?.cancel();
    widget.onEndCall(_elapsedSec, outcome);
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _timeoutTimer?.cancel();
    _signalSub?.cancel();
    _callManager.removeListener(_onManagerChange);
    _callManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.session.mode;
    final needsPerm =
        !_hasAudioPerm || (mode == CallMode.video && !_hasCameraPerm);
    final specialty = widget.session.consultation.specialty.isEmpty
        ? 'SPEC_HEALTH Telemedicine'
        : widget.session.consultation.specialty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finishCall(_elapsedSec > 0 ? 'COMPLETED' : 'MISSED');
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                SpecColors.navyDeep,
                SpecColors.navy,
                SpecColors.navyElevated,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                if (mode == CallMode.video &&
                    _callManager.hasRemoteVideo &&
                    _callManager.renderersReady)
                  Positioned.fill(
                    child: RTCVideoView(_callManager.remoteRenderer,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
                  ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top peer header
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${mode.label}  •  ${_callManager.status.label}',
                              style: const TextStyle(
                                color: SpecColors.tealBright,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.session.peerName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _callManager.status == LiveCallStatus.connected
                                ? formatDuration(_elapsedSec)
                                : specialty,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      // Video preview / Audio avatar
                      if (mode == CallMode.video &&
                          _hasCameraPerm &&
                          _callManager.isVideoEnabled &&
                          _callManager.renderersReady)
                        _callManager.hasRemoteVideo
                            ? Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: 120,
                                  height: 168,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.35),
                                      width: 2,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: RTCVideoView(
                                    _callManager.localRenderer,
                                    mirror: true,
                                    objectFit: RTCVideoViewObjectFit
                                        .RTCVideoViewObjectFitCover,
                                  ),
                                ),
                              )
                            : Container(
                                width: double.infinity,
                                height: 320,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: SpecColors.tealBright
                                        .withValues(alpha: 0.35),
                                    width: 2,
                                  ),
                                  color: SpecColors.navyDeep,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: RTCVideoView(
                                  _callManager.localRenderer,
                                  mirror: true,
                                  objectFit: RTCVideoViewObjectFit
                                      .RTCVideoViewObjectFitCover,
                                ),
                              )
                      else
                        Column(
                          children: [
                            Container(
                              width: 136,
                              height: 136,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    SpecColors.tealBright.withValues(alpha: 0.16),
                              ),
                              child: Center(
                                child: Container(
                                  width: 104,
                                  height: 104,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.12),
                                  ),
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: SpecColors.tealBright,
                                    size: 52,
                                  ),
                                ),
                              ),
                            ),
                            if (needsPerm) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      mode == CallMode.video
                                          ? 'Grant camera and microphone access to start video.'
                                          : 'Grant microphone access to start audio call.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    FilledButton(
                                      onPressed: _requestPermissionsAndStart,
                                      child: const Text('Grant Access'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),

                      if (_callManager.errorText != null)
                        Text(
                          _callManager.errorText!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontSize: 12.5,
                          ),
                        ),

                      // Bottom call controls
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _CallBtn(
                              icon: _callManager.isMuted
                                  ? Icons.mic_off_rounded
                                  : Icons.mic_rounded,
                              label: _callManager.isMuted ? 'Unmute' : 'Mute',
                              active: _callManager.isMuted,
                              onTap: _callManager.toggleMute,
                            ),
                            if (mode == CallMode.video) ...[
                              _CallBtn(
                                icon: _callManager.isVideoEnabled
                                    ? Icons.videocam_rounded
                                    : Icons.videocam_off_rounded,
                                label: _callManager.isVideoEnabled ? 'Cam' : 'Off',
                                active: !_callManager.isVideoEnabled,
                                onTap: _callManager.toggleVideo,
                              ),
                              _CallBtn(
                                icon: Icons.cameraswitch_rounded,
                                label: 'Flip',
                                active: false,
                                onTap: _callManager.switchCamera,
                              ),
                            ],
                            _CallBtn(
                              icon: Icons.volume_up_rounded,
                              label: _callManager.isSpeakerOn ? 'Speaker' : 'Ear',
                              active: _callManager.isSpeakerOn,
                              onTap: _callManager.toggleSpeaker,
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Material(
                                  color: SpecColors.emergency,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () => _finishCall(
                                      _elapsedSec > 0 ? 'COMPLETED' : 'MISSED',
                                    ),
                                    child: const SizedBox(
                                      width: 56,
                                      height: 56,
                                      child: Icon(
                                        Icons.call_end_rounded,
                                        color: Colors.white,
                                        size: 26,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'End',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CallBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _CallBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: active ? Colors.white : Colors.white.withValues(alpha: 0.16),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 50,
              height: 50,
              child: Icon(
                icon,
                color: active ? SpecColors.navy : Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class IncomingCallOverlay extends StatelessWidget {
  final IncomingCall incoming;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const IncomingCallOverlay({
    super.key,
    required this.incoming,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final isVideo = incoming.callType.toUpperCase() == 'VIDEO';
    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: SpecColors.navy,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: SpecColors.tealBright.withValues(alpha: 0.45),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: SpecColors.tealPrimary.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                isVideo ? 'Incoming Video Call' : 'Incoming Audio Call',
                style: const TextStyle(
                  color: SpecColors.tealBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SpecColors.tealBright.withValues(alpha: 0.18),
              ),
              child: Icon(
                isVideo ? Icons.video_call_rounded : Icons.call_rounded,
                color: SpecColors.tealBright,
                size: 40,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              incoming.callerName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'SPEC_HEALTH Encrypted Consultation',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: SpecColors.emergency,
                    ),
                    onPressed: onDecline,
                    icon: const Icon(Icons.call_end_rounded),
                    label: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: SpecColors.success,
                    ),
                    onPressed: onAccept,
                    icon: Icon(
                      isVideo ? Icons.video_call_rounded : Icons.call_rounded,
                    ),
                    label: const Text('Answer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
