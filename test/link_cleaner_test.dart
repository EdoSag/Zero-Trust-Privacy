import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/tools/link_cleaner.dart';

void main() {
  test('takes out utm parts and click ids, keeps what the page needs', () {
    final link = cleanLink(
      'https://shop.example.com/item?id=42&utm_source=news&utm_medium=email&fbclid=AbC&color=red',
    );
    expect(link.cleaned, 'https://shop.example.com/item?id=42&color=red');
    expect(link.removed, ['utm_source=news', 'utm_medium=email', 'fbclid=AbC']);
    expect(link.changed, isTrue);
  });

  test('a clean link comes back exactly as it was', () {
    const plain = 'https://example.com/a%20b?q=x%2Fy&page=2#part';
    final link = cleanLink(plain);
    expect(link.cleaned, plain);
    expect(link.removed, isEmpty);
    expect(link.changed, isFalse);
  });

  test('YouTube and Spotify share ids go, the video time stays', () {
    expect(
      cleanLink('https://youtu.be/dQw4w9WgXcQ?si=Ab12Cd&t=42').cleaned,
      'https://youtu.be/dQw4w9WgXcQ?t=42',
    );
    expect(
      cleanLink('https://www.youtube.com/watch?v=abc&si=xyz&pp=yg').cleaned,
      'https://www.youtube.com/watch?v=abc',
    );
    expect(
      cleanLink('https://open.spotify.com/track/123?si=9f8e').cleaned,
      'https://open.spotify.com/track/123',
    );
  });

  test('a name that tracks on one site is kept on another', () {
    // "si" and "s" are only taken out on the sites that use them to track.
    const elsewhere = 'https://example.org/search?s=privacy&si=2';
    expect(cleanLink(elsewhere).cleaned, elsewhere);
    expect(
      cleanLink('https://x.com/someone/status/1?s=20&t=abc').cleaned,
      'https://x.com/someone/status/1',
    );
  });

  test('Amazon tracking in the path and in the query goes', () {
    final link = cleanLink(
      'https://www.amazon.co.uk/dp/B000123/ref=sr_1_1?crid=2X&keywords=lamp&qid=1&sr=8-1',
    );
    expect(link.cleaned, 'https://www.amazon.co.uk/dp/B000123?keywords=lamp');
    expect(link.removed.first, 'ref=sr_1_1');
  });

  test('a link wrapped to count the click is taken out and cleaned', () {
    final link = cleanLink(
      'https://www.google.com/url?sa=t&url=https%3A%2F%2Fnews.example.com%2Fstory%3Futm_source%3Dgoogle&ved=2a',
    );
    expect(link.cleaned, 'https://news.example.com/story');
    expect(link.unwrappedFrom, 'www.google.com');
    expect(link.removed, ['utm_source=google']);

    final facebook = cleanLink(
      'https://l.facebook.com/l.php?u=https%3A%2F%2Fexample.com%2F%3Ffbclid%3D1&h=AT0',
    );
    expect(facebook.cleaned, 'https://example.com/');
    expect(facebook.unwrappedFrom, 'l.facebook.com');
  });

  test('another site with a known name in it is not that site', () {
    const notGoogle = 'https://google.example.org/search?source=manual&ved=1';
    expect(cleanLink(notGoogle).cleaned, notGoogle);
    const notAmazon = 'https://amazon.example.org/dp/1/ref=x?qid=1';
    expect(cleanLink(notAmazon).cleaned, notAmazon);
    const notWrapper = 'https://google.example.org/url?q=https://a.b';
    expect(cleanLink(notWrapper).unwrappedFrom, isNull);
    // Short labels after the name are not enough either.
    const shortLabels = 'https://google.foo.com/search?source=manual';
    expect(cleanLink(shortLabels).cleaned, shortLabels);
    const shortWrapper = 'https://google.foo.com/url?q=https%3A%2F%2Fa.b';
    expect(cleanLink(shortWrapper).unwrappedFrom, isNull);
    // Country endings still count.
    expect(
      cleanLink('https://www.google.com.au/search?q=x&ved=1').cleaned,
      'https://www.google.com.au/search?q=x',
    );
  });

  test('a gift link keeps its access, only the share tracking goes', () {
    final link = cleanLink(
      'https://www.nytimes.com/2026/12/01/a.html?unlocked_article_code=1.x&smid=url-share',
    );
    expect(
      link.cleaned,
      'https://www.nytimes.com/2026/12/01/a.html?unlocked_article_code=1.x',
    );
    expect(link.removed, ['smid=url-share']);
  });

  test('an ordinary Google search page is not taken for a wrapper', () {
    final link = cleanLink('https://www.google.com/search?q=https://a.b&ved=1');
    expect(link.cleaned, 'https://www.google.com/search?q=https://a.b');
    expect(link.unwrappedFrom, isNull);
  });

  test('finds the link inside shared words and leaves the full stop out', () {
    final link = cleanLinkIn(
      'Look at this: https://example.com/page?utm_campaign=x. Nice, right?',
    )!;
    expect(link.original, 'https://example.com/page?utm_campaign=x');
    expect(link.cleaned, 'https://example.com/page');
  });

  test('a bracket that belongs to the link stays', () {
    final link = cleanLinkIn(
      'See (https://en.wikipedia.org/wiki/Mercury_(planet))',
    )!;
    expect(link.cleaned, 'https://en.wikipedia.org/wiki/Mercury_(planet)');
  });

  test('text with no link has nothing to clean', () {
    expect(cleanLinkIn('no link here'), isNull);
    expect(cleanLinkIn('ftp://old.example.com/file'), isNull);
  });

  test('a Hebrew path stays readable', () {
    const hebrew =
        'https://he.wikipedia.org/wiki/%D7%A4%D7%A8%D7%98%D7%99%D7%95%D7%AA';
    expect(cleanLink('$hebrew?utm_source=x').cleaned, hebrew);
  });

  test('escapes that are not UTF-8 do not break it', () {
    final result = cleanLink('https://example.com/a?id=%FF&utm_source=%FF');
    expect(result.cleaned, 'https://example.com/a?id=%FF');
    expect(result.removed, ['utm_source=%FF']);
    final wrapped = cleanLink('https://www.google.com/url?q=%FF&sa=D');
    expect(wrapped.unwrappedFrom, isNull);
    expect(cleanLink('https://href.li/?%FF').cleaned, 'https://href.li/?%FF');
  });
}
