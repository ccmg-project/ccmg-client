// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'env.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// generated_from: ../.env
final class _Env {
  static const String apiBaseUrl =
      'https://app-ccmg-service.automationland.vn/backend';

  static const String aiUrl = 'https://app-ccmg-service.automationland.vn/ai';

  static const List<int> _enviedkeyfirebaseApiKey = <int>[
    2863033427,
    3910195225,
    910869672,
    1827361550,
    1376213331,
    1785798359,
    2271241943,
    3624003946,
    2972787588,
    2365381140,
    2493204096,
    4218362971,
    742480954,
    4145478202,
    2373665022,
    1423427524,
    946159136,
    3709026761,
    1541426876,
    2257962041,
    1800397692,
    3925085617,
    1149860037,
    97938767,
    3346091233,
    1944976101,
    2477338105,
    3415146010,
    3016835486,
    1090848707,
    2358203559,
    531950203,
    673279210,
    2948811614,
    3797749474,
    3643859987,
    4122136224,
    4069159019,
    2470736512,
  ];

  static const List<int> _envieddatafirebaseApiKey = <int>[
    2863033362,
    3910195280,
    910869714,
    1827361647,
    1376213248,
    1785798318,
    2271241876,
    3624003900,
    2972787710,
    2365381159,
    2493204174,
    4218362922,
    742480911,
    4145478231,
    2373664943,
    1423427491,
    946159226,
    3709026712,
    1541426894,
    2257962101,
    1800397604,
    3925085635,
    1149860021,
    97938807,
    3346091154,
    1944976058,
    2477337985,
    3415146030,
    3016835577,
    1090848688,
    2358203639,
    531950153,
    673279165,
    2948811576,
    3797749414,
    3643860001,
    4122136301,
    4069158943,
    2470736581,
  ];

  static final String firebaseApiKey = String.fromCharCodes(
    List<int>.generate(
      _envieddatafirebaseApiKey.length,
      (int i) => i,
      growable: false,
    ).map(
      (int i) => _envieddatafirebaseApiKey[i] ^ _enviedkeyfirebaseApiKey[i],
    ),
  );
}
