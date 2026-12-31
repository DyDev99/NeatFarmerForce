/// Languages a person can choose.
enum AppLanguage {
  khmer('ខ្មែរ', 'Khmer'),
  english('English', 'English'),
  chinese('中文', 'Chinese');

  const AppLanguage(this.nativeName, this.englishName);

  final String nativeName;
  final String englishName;
}
