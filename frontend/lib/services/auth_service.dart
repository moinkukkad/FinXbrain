import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  Future<UserModel?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      if (user != null) {
        return await _firestoreService.getUser(user.uid);
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(_getFirebaseAuthErrorMessage(e));
    } catch (e) {
      throw Exception(e.toString());
    }
    return null;
  }

  Future<UserModel?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn(
        clientId: '644973511888-p5hk3tvehuemk92ig9n3c2ir52d0omje.apps.googleusercontent.com',
      ).signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;
      
      if (user != null) {
        UserModel? existingUser = await _firestoreService.getUser(user.uid);
        if (existingUser != null) {
          return existingUser;
        } else {
          UserModel newUser = UserModel(
            id: user.uid,
            name: user.displayName ?? 'User',
            email: user.email ?? '',
            phoneNumber: '',
            dob: '',
            gender: '',
            city: '',
            monthlyIncome: 0,
            fixedExpenses: 0,
            incomeSource: '',
            riskTolerance: 'Medium',
            investmentExperience: '',
            financialGoals: [],
            timeframe: '',
            investmentPreferences: [],
            monthlyInvestmentCapacity: 0,
            dependents: 0,
            existingEMI: 0,
            hasInsurance: false,
          );
          await _firestoreService.saveUser(newUser);
          return newUser;
        }
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(_getFirebaseAuthErrorMessage(e));
    } catch (e) {
      throw Exception(e.toString());
    }
    return null;
  }

  Future<UserModel?> signInWithApple() async {
    try {
      final AuthorizationCredentialAppleID appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final OAuthProvider oauthProvider = OAuthProvider('apple.com');
      final AuthCredential credential = oauthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;
      
      if (user != null) {
        UserModel? existingUser = await _firestoreService.getUser(user.uid);
        if (existingUser != null) {
          return existingUser;
        } else {
          UserModel newUser = UserModel(
            id: user.uid,
            name: user.displayName ?? 'User',
            email: user.email ?? '',
            phoneNumber: '',
            dob: '',
            gender: '',
            city: '',
            monthlyIncome: 0,
            fixedExpenses: 0,
            incomeSource: '',
            riskTolerance: 'Medium',
            investmentExperience: '',
            financialGoals: [],
            timeframe: '',
            investmentPreferences: [],
            monthlyInvestmentCapacity: 0,
            dependents: 0,
            existingEMI: 0,
            hasInsurance: false,
          );
          await _firestoreService.saveUser(newUser);
          return newUser;
        }
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(_getFirebaseAuthErrorMessage(e));
    } catch (e) {
      throw Exception(e.toString());
    }
    return null;
  }

  Future<UserModel?> signup(String name, String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = result.user;
      if (user != null) {
        UserModel newUser = UserModel(
          id: user.uid,
          name: name,
          email: email,
          phoneNumber: '',
          dob: '',
          gender: '',
          city: '',
          monthlyIncome: 0,
          fixedExpenses: 0,
          incomeSource: '',
          riskTolerance: 'Medium',
          investmentExperience: '',
          financialGoals: [],
          timeframe: '',
          investmentPreferences: [],
          monthlyInvestmentCapacity: 0,
          dependents: 0,
          existingEMI: 0,
          hasInsurance: false,
        );
        await _firestoreService.saveUser(newUser);
        return newUser;
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(_getFirebaseAuthErrorMessage(e));
    } catch (e) {
      throw Exception(e.toString());
    }
    return null;
  }

  String _getFirebaseAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Incorrect password provided.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'The email address is invalid.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Code: ${e.code}. Message: ${e.message ?? 'Unknown error'}';
    }
  }

  Future<void> sendEmailVerification() async {
    User? user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  bool get isEmailVerified {
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }

  ConfirmationResult? _confirmationResult;

  Future<void> sendPhoneOTP(String phoneNumber) async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        _confirmationResult = await user.linkWithPhoneNumber(phoneNumber);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'credential-already-in-use') {
          throw Exception('This phone number is already linked to another account.');
        } else if (e.code == 'invalid-verification-code') {
          throw Exception('The verification code is invalid.');
        } else if (e.code == 'invalid-phone-number') {
          throw Exception('The phone number format is invalid.');
        }
        throw Exception('Firebase Error: ${e.code} - ${e.message}');
      } catch (e) {
        throw Exception('Error sending OTP: $e');
      }
    } else {
      throw Exception('User must be logged in to link phone number.');
    }
  }

  Future<void> verifyPhoneOTP(String otp) async {
    if (_confirmationResult != null) {
      await _confirmationResult!.confirm(otp);
    } else {
      throw Exception('OTP was not sent or session expired.');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> deleteAccount() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        await _firestoreService.deleteUserAccount(user.uid);
        await user.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login') {
          throw Exception('Please log out and log back in to delete your account.');
        }
        throw Exception(_getFirebaseAuthErrorMessage(e));
      } catch (e) {
        throw Exception(e.toString());
      }
    } else {
      throw Exception('No user logged in.');
    }
  }

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
