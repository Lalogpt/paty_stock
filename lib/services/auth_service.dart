import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        final uid = user.uid;
        final doc = await _db.collection('users').doc(uid).get();

        if (doc.exists && doc.data() != null) {
          final existingUser = UserModel.fromMap(doc.data()!, uid);
          final updatedRoles = Set<String>.from(existingUser.roles)..add(role);

          final updatedUser = existingUser.copyWith(
            roles: updatedRoles.toList(),
            activeRole: role,
          );
          await _db.collection('users').doc(uid).set(updatedUser.toMap(), SetOptions(merge: true));
          return updatedUser;
        }

        final newUser = UserModel(
          uid: uid,
          email: email,
          fullName: user.displayName ?? 'Usuario PartyStock',
          phone: user.phoneNumber ?? '+52 722 123 4567',
          roles: [role],
          activeRole: role,
        );
        await _db.collection('users').doc(uid).set(newUser.toMap(), SetOptions(merge: true));
        return newUser;
      }
    } catch (e) {
      debugPrint('Error al iniciar sesión: $e');
    }
    return null;
  }

  Future<UserModel?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
    String municipality = 'Metepec',
    String postalCode = '52140',
    List<String> preferredEventTypes = const [],
    String? businessName,
    String? warehouseAddress,
    List<String>? coverageZones,
    int? estimatedInventory,
  }) async {
    try {
      UserCredential? credential;
      try {
        credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } on FirebaseAuthException catch (authEx) {
        if (authEx.code == 'email-already-in-use') {
          // Dual role registration: account exists, attempt sign in & link second role!
          try {
            credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
          } catch (_) {
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      final authUser = credential.user;
      if (authUser != null) {
        final uid = authUser.uid;
        await authUser.updateDisplayName(fullName);

        final doc = await _db.collection('users').doc(uid).get();
        final Set<String> currentRolesSet = {role};

        if (doc.exists && doc.data() != null) {
          final existingData = doc.data()!;
          if (existingData['roles'] != null) {
            currentRolesSet.addAll(List<String>.from(existingData['roles']));
          } else if (existingData['role'] != null) {
            currentRolesSet.add(existingData['role'].toString());
          }
        }

        final userModel = UserModel(
          uid: uid,
          email: email,
          fullName: fullName,
          phone: phone,
          roles: currentRolesSet.toList(),
          activeRole: role,
          municipality: municipality,
          postalCode: postalCode,
          preferredEventTypes: preferredEventTypes,
          businessName: businessName,
          warehouseAddress: warehouseAddress,
          coverageZones: coverageZones,
          estimatedInventory: estimatedInventory,
          isVerifiedSupplier: role == 'supplier' || (doc.exists && (doc.data()?['isVerifiedSupplier'] ?? false)),
        );

        await _db.collection('users').doc(uid).set(userModel.toMap(), SetOptions(merge: true));
        return userModel;
      }
    } catch (e) {
      debugPrint('Error en registro dual/único: $e');
    }
    return null;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      debugPrint('Error en envío de correo de recuperación: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Error al cerrar sesión: $e');
    }
  }
}
