# 1v1 Calling App Blueprint

## Overview

This document outlines the architecture and features of a 1v1 video calling application built with Flutter and Firebase.

## Features

*   **User Authentication:** Users can sign in with their Google accounts.
*   **Real-time User Presence:** Users can see who is online and available to call.
*   **1v1 Video Calling:** Users can make and receive 1v1 video calls.
*   **Call Signaling:** The app uses Firestore to exchange signaling messages (offer, answer, and ICE candidates) between the caller and callee.
*   **WebRTC:** The app uses the `flutter_webrtc` package to establish a peer-to-peer connection for video and audio streaming.
*   **Theming:** The app has a modern and consistent theme with support for light and dark modes.
*   **Redesigned UI/UX:** The app has a redesigned user interface that is both visually appealing and user-friendly.
*   **Ringing Sound:** The app plays a ringing sound when a user receives an incoming call.
*   **Real-time Chat:** Users can send and receive text messages in real-time.

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── profile_screen.dart
├── call_screen.dart
├── chat_screen.dart
├── presence_service.dart
├── theme.dart
└── widgets/
    └── user_card.dart
```

## Current Plan

*   **Done:** Add a ringing sound for incoming calls.
*   **Done:** Implement a real-time chat feature.
