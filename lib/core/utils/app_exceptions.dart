import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';

class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class ErrorMapper {
  ErrorMapper._();

  static String toUserMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
        case 'invalid-credential':
        case 'wrong-password':
          return 'Incorrect email or password. Please check your credentials and try again.';
        case 'email-already-in-use':
          return 'An account with this email already exists. Please sign in instead.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'weak-password':
          return 'Please choose a stronger password (at least 6 characters).';
        case 'user-disabled':
          return 'Your account has been disabled. Please contact Farhan Foods support.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a few minutes before trying again.';
        case 'network-request-failed':
          return 'No internet connection. Please check your network and try again.';
        default:
          return 'Authentication could not be completed. Please try again.';
      }
    }
    if (error is StateError) {
      return error.message;
    }
    if (error is SocketException) {
      return 'Unable to connect. Please check your internet connection.';
    }
    if (error is TimeoutException) {
      return 'The request took too long. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}
