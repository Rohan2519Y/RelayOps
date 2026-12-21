import 'dart:math';

const inviteCodeLength = 8;

// 0, O, 1 and I are left out because people misread them when typing a code.
const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

final _random = Random.secure();

String generateInviteCode() => List.generate(
  inviteCodeLength,
  (_) => _alphabet[_random.nextInt(_alphabet.length)],
).join();

String normalizeInviteCode(String input) =>
    input.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
