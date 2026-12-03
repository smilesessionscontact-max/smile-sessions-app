/// A Smile Sessions profile. Addresses come from the website's social page.
class SocialLink {
  const SocialLink({
    required this.platform,
    required this.url,
    required this.keyName,
  });

  final String platform;
  final String url;

  /// Used for the button's key in tests, for example `social-instagram`.
  final String keyName;
}

const List<SocialLink> socialLinks = [
  SocialLink(
    platform: 'Instagram',
    url: 'https://www.instagram.com/smilesessions_/',
    keyName: 'social-instagram',
  ),
  SocialLink(
    platform: 'Spotify',
    url: 'https://open.spotify.com/user/31wrzriqke3miyyn7vfdsmvzh7wi?si=06ce93ee57344489',
    keyName: 'social-spotify',
  ),
  SocialLink(
    platform: 'SoundCloud',
    url: 'https://soundcloud.com/smilesessions',
    keyName: 'social-soundcloud',
  ),
  SocialLink(
    platform: 'YouTube',
    url: 'https://www.youtube.com/@Smile_Sessions',
    keyName: 'social-youtube',
  ),
];
