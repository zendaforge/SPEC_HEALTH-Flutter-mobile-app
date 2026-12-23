import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../data/spec_models.dart';

enum LiveCallStatus {
  initializing('Preparing media…'),
  calling('Calling…'),
  ringing('Ringing…'),
  connecting('Connecting…'),
  connected('Connected'),
  error('Connection error'),
  ended('Call ended');

  final String label;
  const LiveCallStatus(this.label);
}

class CallSignalEvent {
  final String type;
  final String callType;
  final String payloadJson;

  const CallSignalEvent({
    required this.type,
    required this.callType,
    required this.payloadJson,
  });
}

/// Cross-platform WebRTC engine (Android + iOS) matching the SPEC_HEALTH
/// peer-to-peer `call_signals` protocol.
class WebRtcCallManager extends ChangeNotifier {
  final void Function(CallSignalEvent event) onLocalSignal;

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  CallMode _callMode = CallMode.video;
  bool _disposed = false;
  bool _renderersReady = false;
  bool _hasRemoteDescription = false;
  final List<RTCIceCandidate> _pendingRemoteIce = [];

  LiveCallStatus status = LiveCallStatus.initializing;
  bool isMuted = false;
  bool isVideoEnabled = true;
  bool isSpeakerOn = true;
  bool hasRemoteVideo = false;
  bool hasLocalVideo = false;
  String? errorText;

  bool get renderersReady => _renderersReady;

  WebRtcCallManager({required this.onLocalSignal});

  Future<void> initRenderers() async {
    if (_renderersReady) return;
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    _renderersReady = true;
    notifyListeners();
  }

  Future<void> start({
    required CallMode mode,
    required bool hasCameraPermission,
    required bool hasAudioPermission,
    required bool isCaller,
    String? remoteOfferJson,
  }) async {
    if (_disposed || _peerConnection != null) return;
    _callMode = mode;
    isVideoEnabled = mode == CallMode.video && hasCameraPermission;
    isSpeakerOn = mode == CallMode.video;
    status = isCaller ? LiveCallStatus.calling : LiveCallStatus.connecting;
    errorText = null;
    notifyListeners();

    try {
      await initRenderers();

      final mediaConstraints = <String, dynamic>{
        'audio': hasAudioPermission
            ? {
                'echoCancellation': true,
                'autoGainControl': true,
                'noiseSuppression': true,
              }
            : false,
        'video': mode == CallMode.video && hasCameraPermission
            ? {
                'facingMode': 'user',
                'width': {'ideal': 640},
                'height': {'ideal': 480},
                'frameRate': {'ideal': 24},
              }
            : false,
      };

      if (hasAudioPermission || (mode == CallMode.video && hasCameraPermission)) {
        _localStream =
            await navigator.mediaDevices.getUserMedia(mediaConstraints);
        if (mode == CallMode.video && hasCameraPermission) {
          localRenderer.srcObject = _localStream;
          hasLocalVideo = _localStream!.getVideoTracks().isNotEmpty;
        }
      }

      final config = <String, dynamic>{
        'sdpSemantics': 'unified-plan',
        'iceCandidatePoolSize': 10,
        'iceServers': [
          {'urls': 'stun:stun.l.google.com:19302'},
          {'urls': 'stun:stun1.l.google.com:19302'},
          {'urls': 'stun:stun2.l.google.com:19302'},
          {'urls': 'stun:stun.cloudflare.com:3478'},
          {'urls': 'stun:global.stun.twilio.com:3478'},
        ],
      };

      _peerConnection = await createPeerConnection(config);

      _peerConnection!.onIceConnectionState = (state) {
        if (_disposed) return;
        switch (state) {
          case RTCIceConnectionState.RTCIceConnectionStateConnected:
          case RTCIceConnectionState.RTCIceConnectionStateCompleted:
            status = LiveCallStatus.connected;
            notifyListeners();
            break;
          case RTCIceConnectionState.RTCIceConnectionStateChecking:
            status = LiveCallStatus.connecting;
            notifyListeners();
            break;
          case RTCIceConnectionState.RTCIceConnectionStateFailed:
            status = LiveCallStatus.error;
            errorText = 'ICE connection failed. Check network and retry.';
            notifyListeners();
            break;
          case RTCIceConnectionState.RTCIceConnectionStateDisconnected:
          case RTCIceConnectionState.RTCIceConnectionStateClosed:
            if (status == LiveCallStatus.connected) {
              status = LiveCallStatus.ended;
              notifyListeners();
            }
            break;
          default:
            break;
        }
      };

      _peerConnection!.onIceCandidate = (candidate) {
        if (_disposed || candidate.candidate == null) return;
        onLocalSignal(CallSignalEvent(
          type: 'call:ice-candidate',
          callType: _callMode.wireValue,
          payloadJson: jsonEncode({
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid ?? '',
            'sdpMLineIndex': candidate.sdpMLineIndex ?? 0,
          }),
        ));
      };

      _peerConnection!.onTrack = (event) {
        if (_disposed) return;
        if (event.streams.isNotEmpty) {
          remoteRenderer.srcObject = event.streams.first;
        }
        if (event.track.kind == 'video') {
          hasRemoteVideo = true;
          notifyListeners();
        }
      };

      final stream = _localStream;
      if (stream != null) {
        for (final track in stream.getTracks()) {
          await _peerConnection!.addTrack(track, stream);
        }
      }

      if (hasAudioPermission) {
        try {
          await Helper.setSpeakerphoneOn(isSpeakerOn);
        } catch (_) {}
      }

      if (isCaller) {
        final offer = await _peerConnection!.createOffer({
          'offerToReceiveAudio': true,
          'offerToReceiveVideo': mode == CallMode.video,
        });
        await _peerConnection!.setLocalDescription(offer);
        onLocalSignal(CallSignalEvent(
          type: 'call:offer',
          callType: _callMode.wireValue,
          payloadJson: jsonEncode({'type': offer.type, 'sdp': offer.sdp}),
        ));
      } else if (remoteOfferJson != null && remoteOfferJson.isNotEmpty) {
        await _handleRemoteOfferAndAnswer(remoteOfferJson);
      }

      notifyListeners();
    } catch (e) {
      status = LiveCallStatus.error;
      errorText = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  void markRinging() {
    if (status == LiveCallStatus.calling) {
      status = LiveCallStatus.ringing;
      notifyListeners();
    }
  }

  Future<void> handleRemoteAnswer(String answerJson) async {
    final pc = _peerConnection;
    if (pc == null) return;
    try {
      final obj = jsonDecode(answerJson) as Map<String, dynamic>;
      final sdp = obj['sdp'] as String?;
      if (sdp == null || sdp.isEmpty) return;
      await pc.setRemoteDescription(RTCSessionDescription(sdp, 'answer'));
      _hasRemoteDescription = true;
      await _flushPendingIce();
      status = LiveCallStatus.connecting;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> handleRemoteIceCandidate(String candidateJson) async {
    try {
      final obj = jsonDecode(candidateJson) as Map<String, dynamic>;
      final sdp = obj['candidate'] as String?;
      if (sdp == null || sdp.isEmpty) return;
      final candidate = RTCIceCandidate(
        sdp,
        obj['sdpMid'] as String?,
        (obj['sdpMLineIndex'] as num?)?.toInt() ?? 0,
      );
      if (_peerConnection != null && _hasRemoteDescription) {
        await _peerConnection!.addCandidate(candidate);
      } else if (_pendingRemoteIce.length < 120) {
        _pendingRemoteIce.add(candidate);
      }
    } catch (_) {}
  }

  Future<void> _handleRemoteOfferAndAnswer(String offerJson) async {
    final pc = _peerConnection;
    if (pc == null) return;
    final obj = jsonDecode(offerJson) as Map<String, dynamic>;
    final sdp = obj['sdp'] as String?;
    if (sdp == null || sdp.isEmpty) return;
    await pc.setRemoteDescription(RTCSessionDescription(sdp, 'offer'));
    _hasRemoteDescription = true;
    await _flushPendingIce();
    final answer = await pc.createAnswer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': _callMode == CallMode.video,
    });
    await pc.setLocalDescription(answer);
    onLocalSignal(CallSignalEvent(
      type: 'call:answer',
      callType: _callMode.wireValue,
      payloadJson: jsonEncode({'type': answer.type, 'sdp': answer.sdp}),
    ));
  }

  Future<void> _flushPendingIce() async {
    final pc = _peerConnection;
    if (pc == null) return;
    final list = List<RTCIceCandidate>.from(_pendingRemoteIce);
    _pendingRemoteIce.clear();
    for (final c in list) {
      try {
        await pc.addCandidate(c);
      } catch (_) {}
    }
  }

  void toggleMute() {
    isMuted = !isMuted;
    for (final t in _localStream?.getAudioTracks() ?? const []) {
      t.enabled = !isMuted;
    }
    notifyListeners();
  }

  void toggleVideo() {
    isVideoEnabled = !isVideoEnabled;
    for (final t in _localStream?.getVideoTracks() ?? const []) {
      t.enabled = isVideoEnabled;
    }
    notifyListeners();
  }

  Future<void> toggleSpeaker() async {
    isSpeakerOn = !isSpeakerOn;
    try {
      await Helper.setSpeakerphoneOn(isSpeakerOn);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> switchCamera() async {
    final tracks = _localStream?.getVideoTracks() ?? const [];
    if (tracks.isNotEmpty) {
      try {
        await Helper.switchCamera(tracks.first);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _localStream?.getTracks().forEach((t) => t.stop());
    _localStream?.dispose();
    _peerConnection?.close();
    _peerConnection?.dispose();
    if (_renderersReady) {
      localRenderer.srcObject = null;
      remoteRenderer.srcObject = null;
      localRenderer.dispose();
      remoteRenderer.dispose();
    }
    super.dispose();
  }
}
