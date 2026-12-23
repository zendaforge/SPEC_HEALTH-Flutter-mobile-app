import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spec_health/data/local_spec_repository.dart';
import 'package:spec_health/data/spec_crypto.dart';
import 'package:spec_health/data/spec_models.dart';
import 'package:spec_health/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SpecCrypto AES-256-GCM', () {
    test('round-trips message encryption with room-scoped key', () async {
      const plaintext = 'Patient BP is 125/80 mmHg. Continue meds.';
      final cipher = await SpecCrypto.encrypt(
        plaintext: plaintext,
        consultationId: 'cns_100',
        patientId: 'pat_1',
        doctorId: 'doc_1',
      );
      expect(cipher.startsWith(SpecCrypto.prefix), isTrue);
      expect(cipher, isNot(equals(plaintext)));

      final decrypted = await SpecCrypto.decryptIfNeeded(
        raw: cipher,
        consultationId: 'cns_100',
        patientId: 'doc_1', // sorted order must match
        doctorId: 'pat_1',
      );
      expect(decrypted, equals(plaintext));
    });

    test('leaves unencrypted plain text intact', () async {
      const plain = 'Plain legacy message';
      final result = await SpecCrypto.decryptIfNeeded(
        raw: plain,
        consultationId: 'cns_100',
        patientId: 'pat_1',
        doctorId: 'doc_1',
      );
      expect(result, equals(plain));
    });
  });

  group('SpecModels helpers', () {
    test('calculates haversine distance accurately', () {
      final km = haversineKm(6.4281, 3.4219, 6.6018, 3.3515);
      expect(km, isNotNull);
      expect(km!, greaterThan(18.0));
      expect(km, lessThan(23.0));
    });

    test('formats currency, durations, and file sizes', () {
      expect(formatNgn(10000), '₦10,000');
      expect(formatNgn(0), 'Free / Quote');
      expect(formatNgn(0, zeroAsFree: false), '₦0');
      expect(formatDuration(125), '02:05');
      expect(formatFileSize(2048), '2.0 KB');
    });
  });

  group('LocalSpecRepository end-to-end', () {
    test('persists consultation, encrypted messages, payments, and wallet', () async {
      final repo = LocalSpecRepository();
      const user = SpecAuthUser(
        uid: 'pat_test',
        displayName: 'Test Patient',
        email: 'pat@test.app',
        isDemo: true,
      );
      await repo.seedSessionUserIfMissing(user, CareRole.patient);

      final room = await repo.getOrCreateConsultation(
        myUid: 'pat_test',
        myName: 'Test Patient',
        peerUid: 'doc_adaeze',
        peerName: 'Dr. Adaeze Okonkwo',
        peerRole: CareRole.specialist,
        specialty: 'Cardiology',
        feeNgn: 20000,
      );

      await repo.sendMessage(
        consultation: room,
        senderId: 'pat_test',
        senderName: 'Test Patient',
        senderRole: CareRole.patient,
        body: 'Hello doctor, chest feels tight.',
        messageType: MessageType.text,
      );

      final msgs = await repo.observeMessages('pat_test', room).first;
      expect(msgs.any((m) => m.body == 'Hello doctor, chest feels tight.'), isTrue);

      final receipt = await repo.recordPayment(
        payerId: 'pat_test',
        payerName: 'Test Patient',
        providerId: 'doc_adaeze',
        providerName: 'Dr. Adaeze Okonkwo',
        consultation: room,
        serviceType: 'TREATMENT_SERVICE',
        serviceName: 'Cardiology Consult',
        amountNgn: 20000,
        paymentMethod: PaymentMethod.paystack,
        insuranceRef: 'SPH-PSK-TEST',
        note: 'Sandbox',
      );
      expect(receipt.status, 'PAID');

      final wallet = await repo.observeWallet('doc_adaeze').first;
      expect(wallet?.balanceNgn, 20000);
    });
  });

  testWidgets('Auth screen renders SPEC_HEALTH brand and actions', (tester) async {
    await tester.pumpWidget(const SpecHealthApp(firebaseReady: false));
    await tester.pumpAndSettle();

    expect(find.text('SPEC_HEALTH'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Patient'), findsOneWidget);
    expect(find.text('Doctor'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.byType(FilledButton), findsWidgets);
  });
}
