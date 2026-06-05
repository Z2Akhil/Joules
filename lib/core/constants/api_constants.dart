class ApiConstants {
  // ── Jamendo — primary (full CC-licensed songs, 320kbps, no restrictions) ─
  // Register free at: https://devportal.jamendo.com/signup
  // Paste your client_id below after registering
  static const String jamendoClientId = '3e777ade';
  static const String jamendoBase = 'https://api.jamendo.com/v3.0';

  // ── Audius — fallback (full songs, decentralised, no auth needed) ─────────
  static const List<String> audiusNodes = [
    'https://discoveryprovider2.audius.co', // confirmed working
    'https://discoveryprovider3.audius.co',
    'https://discoveryprovider.audius.co',
    'https://dn1.monophonic.digital',
  ];
  static const String audiusApp = 'SoundWave';

  // ── Apple RSS — album art fallback ────────────────────────────────────────
  static const String rssBase = 'https://rss.applemarketingtools.com';
  static const String topAlbumsRss =
      '/api/v2/us/music/most-played/25/albums.json';

  static const int connectTimeout = 20000;
  static const int receiveTimeout = 20000;
}
