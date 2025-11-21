import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> createCall(RTCSessionDescription offer) async {
    final callDocRef = _firestore.collection('calls').doc();
    await callDocRef.set({
      'offer': offer.toMap(),
    });
    return callDocRef.id;
  }

  Future<void> answerCall(String callId, RTCSessionDescription answer) async {
    final callDocRef = _firestore.collection('calls').doc(callId);
    await callDocRef.update({'answer': answer.toMap()});
  }

  Future<void> addIceCandidate(String callId, RTCIceCandidate candidate) async {
    final callDocRef = _firestore.collection('calls').doc(callId);
    await callDocRef.collection('callerCandidates').add(candidate.toMap());
  }

  Future<void> addCalleeIceCandidate(String callId, RTCIceCandidate candidate) async {
    final callDocRef = _firestore.collection('calls').doc(callId);
    await callDocRef.collection('calleeCandidates').add(candidate.toMap());
  }

  Stream<DocumentSnapshot> listenToCall(String callId) {
    return _firestore.collection('calls').doc(callId).snapshots();
  }

  Stream<QuerySnapshot> listenToIceCandidates(String callId) {
    return _firestore.collection('calls').doc(callId).collection('callerCandidates').snapshots();
  }

  Stream<QuerySnapshot> listenToCalleeIceCandidates(String callId) {
    return _firestore.collection('calls').doc(callId).collection('calleeCandidates').snapshots();
  }
}
