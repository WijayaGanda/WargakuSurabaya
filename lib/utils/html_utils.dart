class HtmlUtils {
  /// Remove HTML tags from string and return plain text
  static String stripHtmlTags(String htmlString) {
    // Remove HTML tags
    String cleanText = htmlString.replaceAll(RegExp(r'<[^>]*>'), '');

    // Decode HTML entities
    cleanText = cleanText
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('\\r\\n', '\n')
        .replaceAll('\\n', '\n');

    // Clean up extra whitespace
    cleanText = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();

    return cleanText;
  }

  /// Convert HTML to formatted text with basic formatting
  static String htmlToFormattedText(String htmlString) {
    String text = htmlString;

    // Convert list items to bullet points
    text = text.replaceAll(RegExp(r'<li[^>]*>'), '• ');
    text = text.replaceAll(RegExp(r'</li>'), '\n');

    // Convert paragraphs to line breaks
    text = text.replaceAll(RegExp(r'<p[^>]*>'), '');
    text = text.replaceAll(RegExp(r'</p>'), '\n\n');

    // Convert divs to line breaks
    text = text.replaceAll(RegExp(r'<div[^>]*>'), '');
    text = text.replaceAll(RegExp(r'</div>'), '\n');

    // Remove ordered list tags but keep structure
    text = text.replaceAll(RegExp(r'<ol[^>]*>'), '');
    text = text.replaceAll(RegExp(r'</ol>'), '\n');

    // Remove strong tags but keep text
    text = text.replaceAll(RegExp(r'<strong[^>]*>'), '');
    text = text.replaceAll(RegExp(r'</strong>'), '');

    // Remove any remaining HTML tags
    text = text.replaceAll(RegExp(r'<[^>]*>'), '');

    // Decode HTML entities
    text = text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('\\r\\n', '\n')
        .replaceAll('\\n', '\n');

    // Clean up extra whitespace and line breaks
    text = text.replaceAll(RegExp(r'\n\s*\n'), '\n\n');
    text = text.replaceAll(RegExp(r'^\s+', multiLine: true), '');
    text = text.trim();

    return text;
  }
}
