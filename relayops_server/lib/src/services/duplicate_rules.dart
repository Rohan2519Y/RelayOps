/// Words too common to say that two reports are about the same thing.
const _stopWords = {
  'the', 'and', 'for', 'with', 'from', 'near', 'there', 'here', 'this', 'that',
  'has', 'have', 'been', 'being', 'was', 'are', 'not', 'our', 'please', 'help',
  'some', 'something', 'someone', 'is', 'it', 'in', 'on', 'of', 'at', 'to',
  'an', 'my', 'we', 'by', 'be', 'no', //
};

const similarityThreshold = 0.4;

Set<String> _words(String text) => RegExp(r'[a-z0-9]+')
    .allMatches(text.toLowerCase())
    .map((match) => match.group(0)!)
    .where((word) => word.length > 1 && !_stopWords.contains(word))
    .toSet();

/// Shared words over all words (Jaccard), from 0 to 1.
double textSimilarity(String a, String b) {
  final first = _words(a);
  final second = _words(b);
  if (first.isEmpty || second.isEmpty) return 0;
  final shared = first.intersection(second).length;
  return shared / (first.length + second.length - shared);
}

/// Whether two reports, already known to share zone and category, describe the
/// same problem: similar words, or the same required skills. Reports that need
/// no skill (general) must be similar in words.
bool looksSame({
  required String text,
  required List<String> skills,
  required String otherText,
  required List<String> otherSkills,
}) {
  if (textSimilarity(text, otherText) >= similarityThreshold) return true;
  return skills.isNotEmpty &&
      skills.length == otherSkills.length &&
      skills.toSet().containsAll(otherSkills);
}
