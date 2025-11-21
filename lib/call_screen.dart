import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class CallScreen extends StatefulWidget {
  final String callId;
  final bool isCaller;

  const CallScreen({super.key, required this.callId, required this.isCaller});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final _localRenderer = RTCVideoRenderer();
  final _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _peerConnection;
  StreamSubscription<DocumentSnapshot>? _callSubscription;
  bool _isMuted = false;
  bool _isCameraOff = false;
  bool _isRecording = false;
  MediaRecorder? _mediaRecorder;

  @override
  void initState() {
    super.initState();
    _initRenderers();
    _createPeerConnection();
    if (widget.isCaller) {
      _createOffer();
    } else {
      _listenForOffer();
    }
  }

  void _initRenderers() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
  }

  void _createPeerConnection() async {
    Map<String, dynamic> configuration = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ]
    };

    _peerConnection = await createPeerConnection(configuration, {});

    _peerConnection!.onIceCandidate = (candidate) {
      FirebaseFirestore.instance
          .collection('calls')
          .doc(widget.callId)
          .collection(widget.isCaller ? 'callerCandidates' : 'calleeCandidates')
          .add(candidate.toMap());
    };

    _peerConnection!.onTrack = (event) {
      _remoteRenderer.srcObject = event.streams[0];
    };

    // Get user media
    final mediaConstraints = {
      'audio': true,
      'video': {
        'facingMode': 'user',
      }
    };
    final stream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    _localRenderer.srcObject = stream;
    stream.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, stream);
    });
  }

  void _createOffer() async {
    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);
    await FirebaseFirestore.instance
        .collection('calls')
        .doc(widget.callId)
        .set({'offer': offer.toMap(), 'timestamp': FieldValue.serverTimestamp()}, SetOptions(merge: true));

    _callSubscription = FirebaseFirestore.instance
        .collection('calls')
        .doc(widget.callId)
        .snapshots()
        .listen((snapshot) async {
      if (snapshot.data()!.containsKey('answer')) {
        final answer = RTCSessionDescription(
          snapshot['answer']['sdp'],
          snapshot['answer']['type'],
        );
        await _peerConnection!.setRemoteDescription(answer);
        _listenForCalleeCandidates();
      }
    });
  }

  void _listenForOffer() {
    _callSubscription = FirebaseFirestore.instance
        .collection('calls')
        .doc(widget.callId)
        .snapshots()
        .listen((snapshot) async {
      if (snapshot.data()!.containsKey('offer')) {
        final offer = RTCSessionDescription(
          snapshot['offer']['sdp'],
          snapshot['offer']['type'],
        );
        await _peerConnection!.setRemoteDescription(offer);
        _createAnswer();
        _listenForCallerCandidates();
      }
    });
  }

  void _createAnswer() async {
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);
    await FirebaseFirestore.instance
        .collection('calls')
        .doc(widget.callId)
        .update({'answer': answer.toMap()});
  }

  void _listenForCallerCandidates() {
    FirebaseFirestore.instance
        .collection('calls')
        .doc(widget.callId)
        .collection('callerCandidates')
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final candidate = RTCIceCandidate(
            change.doc.data()!['candidate'],
            change.doc.data()!['sdpMid'],
            change.doc.data()!['sdpMLineIndex'],
          );
          _peerConnection!.addCandidate(candidate);
        }
      }
    });
  }

  void _listenForCalleeCandidates() {
    FirebaseFirestore.instance
        .collection('calls')
        .doc(widget.callId)
        .collection('calleeCandidates')
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final candidate = RTCIceCandidate(
            change.doc.data()!['candidate'],
            change.doc.data()!['sdpMid'],
            change.doc.data()!['sdpMLineIndex'],
          );
          _peerConnection!.addCandidate(candidate);
        }
      }
    });
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final result = await _mediaRecorder?.stop();
      if (result != null) {
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/${widget.callId}.webm';
        final file = File(filePath);
        await file.writeAsBytes(result.asUint8List());

        final storageRef = FirebaseStorage.instance.ref('recordings/${widget.callId}.webm');
        await storageRef.putFile(file);
        final downloadUrl = await storageRef.getDownloadURL();

        await FirebaseFirestore.instance.collection('calls').doc(widget.callId).update({
          'recordingUrl': downloadUrl,
        });
      }
    } else {
      _mediaRecorder = MediaRecorder();
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/${widget.callId}.webm';
      await _mediaRecorder?.start(filePath);
    }
    setState(() {
      _isRecording = !_isRecording;
    });
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    _peerConnection?.dispose();
    _callSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Remote video
          Positioned.fill(
            child: RTCVideoView(_remoteRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
          ),
          // Local video
          Positioned(
            bottom: 20,
            right: 20,
            child: SizedBox(
              width: 100,
              height: 150,
              child: RTCVideoView(_localRenderer, mirror: true, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover),
            ),
          ),
          // Controls
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isMuted = !_isMuted;
                    });
                    _peerConnection?.getSenders().then((senders) {
                      for (var sender in senders) {
                        if (sender.track?.kind == 'audio') {
                          sender.track?.enabled = !_isMuted;
                        }
                      }
                    });
                  },
                  icon: Icon(_isMuted ? Icons.mic_off : Icons.mic),
                  color: Colors.white,
                  iconSize: 30,
                ),
                IconButton(
                  onPressed: () {
                    // End call
                    FirebaseFirestore.instance.collection('calls').doc(widget.callId).update({'status': 'ended'});
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.call_end),
                  color: Colors.red,
                  iconSize: 30,
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isCameraOff = !_isCameraOff;
                    });
                    _peerConnection?.getSenders().then((senders) {
                      for (var sender in senders) {
                        if (sender.track?.kind == 'video') {
                          sender.track?.enabled = !_isCameraOff;
                        }
                      }
                    });
                  },
                  icon: Icon(_isCameraOff ? Icons.videocam_off : Icons.videocam),
                  color: Colors.white,
                  iconSize: 30,
                ),
                IconButton(
                  onPressed: _toggleRecording,
                  icon: Icon(_isRecording ? Icons.stop : Icons.fiber_manual_record),
                  color: _isRecording ? Colors.red : Colors.white,
                  iconSize: 30,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
