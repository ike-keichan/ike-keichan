import assert from 'node:assert/strict';
import { test } from 'node:test';

import { createInterpreter, evalToString, renderCardFiles, toLisp } from '../src/lisp.js';

const interpreter = createInterpreter();
const text = (source) => evalToString(interpreter, source);

// テストでは、テスト用のリポジトリを、README に置くものとして扱う。
interpreter.evalString('(setq *repository-cards* (list (list "first" :wide) (list "second" :half)))');
interpreter.evalString('(setq *recent-excluded-repositories* (list "second"))');

const profile = {
  commits: 3456,
  pullRequests: 78,
  issues: 9,
  followers: 0,
  accountMonths: 101,
  dailyCounts: [1, 2, 0, 3, 1, 4, 0],
  calendar: [
    { date: '2026-10-25', weekday: 0, count: 0 },
    { date: '2026-10-26', weekday: 1, count: 2 },
    { date: '2026-10-27', weekday: 2, count: 12 },
    { date: '2026-10-28', weekday: 3, count: 0 },
    { date: '2026-10-29', weekday: 4, count: 0 },
    { date: '2026-10-30', weekday: 5, count: 0 },
    { date: '2026-10-31', weekday: 6, count: 1 },
    { date: '2026-11-01', weekday: 0, count: 5 },
    { date: '2026-11-02', weekday: 1, count: 0 },
  ],
  repositories: [
    {
      name: 'first',
      description: 'A <first> repository',
      visibility: 'public',
      pushedOn: '2026-11-20',
      language: 'TypeScript',
      languageColor: '#3178c6',
      stars: 5,
      languages: [
        { name: 'TypeScript', color: '#3178c6', size: 600 },
        { name: 'HTML', color: '#e34c26', size: 5000 },
      ],
    },
    {
      name: 'second',
      description: '',
      visibility: 'public',
      pushedOn: '2026-11-10',
      language: '',
      languageColor: '#8b949e',
      stars: 7,
      languages: [
        { name: 'Python', color: '#3572A5', size: 200 },
        { name: 'TypeScript', color: '#3178c6', size: 200 },
      ],
    },
    {
      name: 'student-internship',
      description: 'secret description',
      visibility: 'private',
      pushedOn: '2026-11-01',
      language: 'Ruby',
      languageColor: '#701516',
      stars: 0,
      languages: [{ name: 'Ruby', color: '#701516', size: 90000 }],
    },
  ],
};

test('toLisp は、JavaScript の値を、Lisp のデータの書き方にする', () => {
  assert.equal(toLisp({ pullRequests: 3, name: 'a "b" \\c', items: [1, 'x'] }), '(:pull-requests 3 :name "a \\"b\\" \\\\c" :items (1 "x"))');
  assert.throws(() => toLisp(1.5), TypeError);
  assert.throws(() => toLisp(null), TypeError);
});

test('format-number は、3桁ごとにコンマで区切る', () => {
  assert.equal(text('(format-number 0)'), '0');
  assert.equal(text('(format-number 999)'), '999');
  assert.equal(text('(format-number 1000)'), '1,000');
  assert.equal(text('(format-number 1234567)'), '1,234,567');
  assert.equal(text('(format-number 1002003)'), '1,002,003');
});

test('format-fixed は、小数点以下の桁をそろえる', () => {
  assert.equal(text('(format-fixed 66.666 1)'), '66.7');
  assert.equal(text('(format-fixed 3.04 1)'), '3.0');
  assert.equal(text('(format-fixed 0.5 2)'), '0.50');
  assert.equal(text('(format-fixed 12.3 0)'), '12');
  assert.equal(text('(format-fixed 100.0 1)'), '100.0');
});

test('escape-xml は、SVG に入れられない文字を置き換える', () => {
  assert.equal(text(`(escape-xml ${toLisp(`<a href="x">'&'</a>`)})`), '&lt;a href=&quot;x&quot;&gt;&apos;&amp;&apos;&lt;/a&gt;');
  assert.equal(text('(escape-xml "")'), '');
});

test('render-svg は、リストで書いた要素を、SVG の文字にする', () => {
  assert.equal(text(`(render-svg '(rect (:x 1 :y 2.5 :fill "#fff")))`), '<rect x="1" y="2.50" fill="#fff"/>');
  assert.equal(text(`(render-svg '(g () (text (:font-size 12) "a<b" (tspan () 3))))`), '<g><text font-size="12">a&lt;b<tspan>3</tspan></text></g>');
});

test('render-svg は、書けない値があると、エラーにする', () => {
  assert.throws(() => text(`(render-svg '(rect (:x oops)))`));
});

test('sum-languages は、リポジトリをまたいで言語ごとに足し、多い順に並べる', () => {
  interpreter.evalString(`(setq *test-profile* (quote ${toLisp(profile)}))`);

  assert.equal(
    text('(join-strings (mapcar (lambda (language) (concatenate (getf language :name) "=" (to-string (getf language :size)) " ")) (sum-languages (getf *test-profile* :repositories))))'),
    'Ruby=90000 HTML=5000 TypeScript=800 Python=200 ',
  );
});

test('profile-languages は、設定のリポジトリと言語を除き、残りの合計を 100% とする', () => {
  assert.equal(
    text('(join-strings (mapcar (lambda (language) (concatenate (getf language :name) "=" (format-fixed (getf language :percentage) 1) " ")) (profile-languages *test-profile*)))'),
    'TypeScript=80.0 Python=20.0 ',
  );
});

test('select-languages は、言語がないとき、空のリストを返す', () => {
  assert.equal(text('(to-string (select-languages nil nil 6))'), 'nil');
});

test('card-files は、配色ごとに、すべての画像のファイルを返す', () => {
  const files = renderCardFiles(interpreter, profile);

  assert.deepEqual(
    files.map((file) => file.name),
    [
      'spacer.svg',
      'status-dark.svg',
      'stats-dark.svg',
      'languages-dark.svg',
      'trophies-dark.svg',
      'streaks-dark.svg',
      'monthly-dark.svg',
      'contributions-dark.svg',
      'recent-dark.svg',
      'about-dark.svg',
      'header-dark.svg',
      'repo-first-dark.svg',
      'repo-second-dark.svg',
      'status-light.svg',
      'stats-light.svg',
      'languages-light.svg',
      'trophies-light.svg',
      'streaks-light.svg',
      'monthly-light.svg',
      'contributions-light.svg',
      'recent-light.svg',
      'about-light.svg',
      'header-light.svg',
      'repo-first-light.svg',
      'repo-second-light.svg',
    ],
  );

  for (const file of files) {
    assert.match(file.content, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" /);
    assert.match(file.content, /<\/svg>$/);
  }
});

test('統計のカードは、合計したスターと、リポジトリの数と、区切りを付けた数を描く', () => {
  const stats = renderCardFiles(interpreter, profile).find((file) => file.name === 'stats-dark.svg');

  for (const expected of ['>Stars<', '>12<', '>Commits<', '>3,456<', '>Pull requests<', '>78<', '>Issues<', '>9<', '>Repositories<', '>3<']) {
    assert.ok(stats.content.includes(expected), `${expected} がない`);
  }

  assert.ok(stats.content.includes('fill="#1a1b27"'));
});

test('言語のカードは、言語の名前と割合を描き、非公開のリポジトリの名前を出さない', () => {
  const languages = renderCardFiles(interpreter, profile).find((file) => file.name === 'languages-dark.svg');

  assert.ok(languages.content.includes('TypeScript <tspan fill="#38bdae" font-weight="600">80.0%</tspan>'));
  assert.ok(languages.content.includes('Python <tspan fill="#38bdae" font-weight="600">20.0%</tspan>'));
  assert.ok(!languages.content.includes('Ruby'));
  assert.ok(!languages.content.includes('HTML'));
  assert.ok(!languages.content.includes('student-internship'));
  assert.ok(!languages.content.includes('first'));
});

test('trophy-rank-index は、数が届いている、いちばん上のランクの位置を返す', () => {
  const thresholds = '(list 4000 2000 1000 500 200 100 10 1)';

  assert.equal(text(`(to-string (trophy-rank-index 4000 ${thresholds} 0))`), '0');
  assert.equal(text(`(to-string (trophy-rank-index 3999 ${thresholds} 0))`), '1');
  assert.equal(text(`(to-string (trophy-rank-index 1 ${thresholds} 0))`), '7');
  assert.equal(text(`(to-string (trophy-rank-index 0 ${thresholds} 0))`), 'nil');
  assert.equal(text('(trophy-rank-name 1)'), 'SS');
  assert.equal(text('(trophy-rank-name nil)'), '-');
});

test('trophy-progress は、次のランクまでの進み具合を返す', () => {
  const thresholds = '(list 4000 2000 1000 500 200 100 10 1)';

  assert.equal(text(`(format-fixed (trophy-progress 3000 ${thresholds} 1) 2)`), '0.50');
  assert.equal(text(`(format-fixed (trophy-progress 2000 ${thresholds} 1) 2)`), '0.00');
  assert.equal(text(`(format-fixed (trophy-progress 9999 ${thresholds} 0) 2)`), '1.00');
  assert.equal(text(`(format-fixed (trophy-progress 0 ${thresholds} nil) 2)`), '0.00');
});

test('format-years は、月数を、年数の文字にする', () => {
  assert.equal(text('(format-years 101)'), '8 years');
  assert.equal(text('(format-years 12)'), '1 year');
  assert.equal(text('(format-years 5)'), '0 years');
});

test('トロフィーは、項目ごとに、ランクと数を描く', () => {
  const trophies = renderCardFiles(interpreter, profile).find((file) => file.name === 'trophies-dark.svg');

  for (const expected of ['>Commits<', '>SS<', '>3,456<', '>Pull Requests<', '>Followers<', '>-<', '>Experience<', '>AAA<', '>8 years<', '>Languages<']) {
    assert.ok(trophies.content.includes(expected), `${expected} がない`);
  }

  assert.ok(!trophies.content.includes('student-internship'));
});

test('連続記録は、活動した日の数、いまの連続日数、最長の連続日数を返す', () => {
  assert.equal(text('(to-string (count-active-days (list 1 2 0 3 1 4 0)))'), '5');
  assert.equal(text('(to-string (longest-streak (list 1 2 0 3 1 4 0)))'), '3');
  assert.equal(text('(to-string (longest-streak nil))'), '0');
});

test('current-streak は、今日にまだ活動がないとき、昨日までの連続日数を返す', () => {
  assert.equal(text('(to-string (current-streak (list 1 2 0 3 1 4)))'), '3');
  assert.equal(text('(to-string (current-streak (list 1 2 0 3 1 4 0)))'), '3');
  assert.equal(text('(to-string (current-streak (list 1 2 0 3 1 0 0)))'), '0');
  assert.equal(text('(to-string (current-streak nil))'), '0');
});

test('長いリストでも、連続記録を計算できる', () => {
  const counts = Array.from({ length: 5000 }, (_, index) => (index % 10 === 0 ? 0 : 1));

  interpreter.evalString(`(setq *long-counts* (quote ${toLisp(counts)}))`);
  assert.equal(text('(to-string (count-active-days *long-counts*))'), '4500');
  assert.equal(text('(to-string (longest-streak *long-counts*))'), '9');
});

test('grass-level は、活動の数から、色の段階を返す', () => {
  assert.equal(text('(to-string (mapcar (lambda (count) (grass-level count)) (list 0 1 2 3 5 6 9 10 200)))'), '(0 1 1 2 2 3 3 4 4)');
});

test('map-indexed は、番号を付けて関数を呼び、nil でない結果を集める', () => {
  assert.equal(text('(to-string (map-indexed (lambda (index item) (if (= index 1) nil (+ index item))) (list 10 20 30)))'), '(10 32)');
});

test('monthly-counts は、月ごとに合計し、古い順に並べる', () => {
  assert.equal(
    text('(join-strings (mapcar (lambda (month) (concatenate (getf month :month) "=" (to-string (getf month :count)) " ")) (monthly-counts (getf *test-profile* :calendar) 12)))'),
    '2026-10=15 2026-11=5 ',
  );
  assert.equal(
    text('(join-strings (mapcar (lambda (month) (getf month :month)) (monthly-counts (getf *test-profile* :calendar) 1)))'),
    '2026-11',
  );
});

test('活動のカードは、連続記録、月の名前、マス目を描く', () => {
  const files = renderCardFiles(interpreter, profile);
  const find = (name) => files.find((file) => file.name === name).content;

  for (const expected of ['>Active days<', '>5<', '>Current streak<', '>3<', '>Longest streak<']) {
    assert.ok(find('streaks-dark.svg').includes(expected), `${expected} がない`);
  }

  assert.ok(find('monthly-dark.svg').includes('>Oct<'));
  assert.ok(find('monthly-dark.svg').includes('>Nov<'));
  assert.ok(find('contributions-dark.svg').includes('>20 in the last year<'));
  assert.ok(find('contributions-dark.svg').includes('>Nov<'));
  assert.equal(find('contributions-dark.svg').match(/<rect /g).length, 10);
});

test('place は、要素の属性に、位置を足す', () => {
  assert.equal(text(`(render-svg (place '(svg (:width 10) (rect ())) 5 7))`), '<svg x="5" y="7" width="10"><rect/></svg>');
});

test('status の画像は、5つのカードを、すきまをそろえて並べる', () => {
  const status = renderCardFiles(interpreter, profile).find((file) => file.name === 'status-dark.svg').content;

  assert.match(status, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="640" height="534" /);

  for (const expected of [
    '<svg x="0" y="0" xmlns="http://www.w3.org/2000/svg" width="314" height="170"',
    '<svg x="326" y="0" xmlns="http://www.w3.org/2000/svg" width="314" height="170"',
    '<svg x="0" y="182" xmlns="http://www.w3.org/2000/svg" width="314" height="170"',
    '<svg x="326" y="182" xmlns="http://www.w3.org/2000/svg" width="314" height="170"',
    '<svg x="0" y="364" xmlns="http://www.w3.org/2000/svg" width="640" height="170"',
  ]) {
    assert.ok(status.includes(expected), `${expected} がない`);
  }
});

test('トロフィーの画像の幅は、カード2つ分の幅と同じである', () => {
  const trophies = renderCardFiles(interpreter, profile).find((file) => file.name === 'trophies-dark.svg').content;

  assert.match(trophies, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="640" /);
  assert.equal(text('(to-string (+ (* *trophy-width* 2) *trophy-gap*))'), '314');
});

test('wrap-text は、英数字のかたまりの途中では折り返さず、句読点を行の先頭に置かない', () => {
  const lines = (source) => text(`(join-strings (mapcar (lambda (line) (concatenate line "|")) ${source}))`);

  assert.equal(lines('(wrap-text "hello wonderful world" 8)'), 'hello wonderful|world|');
  assert.equal(lines('(wrap-text "あいうえお、かきくけこ" 5)'), 'あいうえお、|かきくけこ|');
  assert.equal(lines('(wrap-text "あいうえおかきくけこ" 5)'), 'あいうえお|かきくけこ|');
  assert.equal(lines('(wrap-text "" 5)'), '');
});

test('clamp-lines は、入りきらないとき、最後の行の末尾を「…」にする', () => {
  const lines = (source) => text(`(join-strings (mapcar (lambda (line) (concatenate line "|")) ${source}))`);

  assert.equal(lines('(clamp-lines (list "abc" "def" "ghi") 2)'), 'abc|de…|');
  assert.equal(lines('(clamp-lines (list "abc" "def") 2)'), 'abc|def|');
});

test('リポジトリのカードは、名前、説明、言語、スターを描き、置き方に応じて余白を付ける', () => {
  const files = renderCardFiles(interpreter, profile);
  const first = files.find((file) => file.name === 'repo-first-dark.svg').content;
  const second = files.find((file) => file.name === 'repo-second-dark.svg').content;

  assert.match(first, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="640" height="128" /);
  assert.ok(first.includes('<svg x="0" y="0" width="640" height="120"'));

  for (const expected of ['>first<', '>A &lt;first&gt; repository<', '>TypeScript<', '>★ 5<']) {
    assert.ok(first.includes(expected), `${expected} がない`);
  }

  assert.match(second, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="326" height="128" /);
  assert.ok(second.includes('<svg x="6" y="0" width="314" height="120"'));
  assert.ok(second.includes('>★ 7<'));
});

test('非公開のリポジトリは、カードにできない', () => {
  assert.throws(() => text('(to-string (find-public-repository (getf *test-profile* :repositories) "student-internship"))'));
});

test('最近の活動は、公開のリポジトリだけを、設定のものを除いて載せる', () => {
  const recent = renderCardFiles(interpreter, profile).find((file) => file.name === 'recent-dark.svg').content;

  assert.ok(recent.includes('>first<'));
  assert.ok(recent.includes('>2026-11-20<'));
  assert.ok(!recent.includes('>second<'));
  assert.ok(!recent.includes('student-internship'));
  assert.ok(!recent.includes('secret description'));
});

test('code-spans は、かっこ、文字列、キーワード、注釈に、別々の色を付ける', () => {
  const svg = text(`(render-svg (cons 'text (cons nil (code-spans "(f :key \\"s\\") ; note" *dark-theme*))))`);

  assert.equal(
    svg,
    '<text><tspan fill="#565f89">(</tspan><tspan fill="#a9b1d6">f</tspan><tspan fill="#a9b1d6"> </tspan><tspan fill="#70a5fd">:key</tspan><tspan fill="#a9b1d6"> </tspan><tspan fill="#38bdae">&quot;s&quot;</tspan><tspan fill="#565f89">)</tspan><tspan fill="#a9b1d6"> </tspan><tspan fill="#565f89">; note</tspan></text>',
  );
});

test('自己紹介のカードは、Lisp の書き方の文を、行ごとに描く', () => {
  const about = renderCardFiles(interpreter, profile).find((file) => file.name === 'about-dark.svg').content;

  assert.match(about, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="640" /);

  for (const expected of ['>About me<', '>defun<', '>introduce<', '>role<', '>&quot;maybe software engineer&quot;<', '>:dual-life<', '>cons<', '>loves<', '>mapcar<', '>&quot;Keisuke Ikeda&quot;<']) {
    assert.ok(about.includes(expected), `${expected} がない`);
  }
});

test('動きを付ける設定のとき、帯やマス目に、動きの要素が付く', () => {
  const files = renderCardFiles(interpreter, profile);
  const find = (name) => files.find((file) => file.name === name).content;

  assert.equal(text('(to-string *animate*)'), 't');
  assert.ok(find('languages-dark.svg').includes('<animate attributeName="width" from="0"'));
  assert.ok(find('monthly-dark.svg').includes('<animate attributeName="height" from="0"'));
  assert.ok(find('contributions-dark.svg').includes('<animate attributeName="opacity" from="0" to="1"'));
  assert.ok(find('trophies-dark.svg').includes('<animate attributeName="width" from="0"'));
  assert.ok(find('status-dark.svg').includes('<animate '));
});

test('動きを付けない設定のとき、動きの要素は付かない', () => {
  interpreter.evalString('(setq *animate* nil)');

  try {
    const files = renderCardFiles(interpreter, profile);

    for (const file of files) {
      assert.ok(!file.content.includes('<animate'), `${file.name} に動きがある`);
      assert.ok(!file.content.includes('opacity="0"'), `${file.name} に、見えない要素がある`);
    }
  } finally {
    interpreter.evalString('(setq *animate* t)');
  }
});

test('fractal-tree は、深さごとに枝を2つに分け、枝の線を返す', () => {
  assert.equal(text('(to-string (length (fractal-tree 0 0 10 90 1 "#000")))'), '1');
  assert.equal(text('(to-string (length (fractal-tree 0 0 10 90 3 "#000")))'), '7');
  assert.equal(text('(to-string (length (fractal-tree 0 0 10 90 7 "#000")))'), '127');
});

test('sierpinski は、深さごとに三角形を3つに分ける', () => {
  assert.equal(text('(to-string (length (sierpinski 0 100 64 0 "#000")))'), '1');
  assert.equal(text('(to-string (length (sierpinski 0 100 64 4 "#000")))'), '81');
});

test('見出しの帯は、名前をかっこで囲み、アカウントの名前を添え、木と三角形を左右に描く', () => {
  const header = renderCardFiles(interpreter, profile).find((file) => file.name === 'header-dark.svg').content;

  assert.match(header, /^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="640" height="140" /);
  assert.ok(header.includes('>(</tspan><tspan fill="#70a5fd">Keisuke Ikeda</tspan><tspan fill="#38bdae">)</tspan>'));
  assert.ok(header.includes('>ike-keichan<'));
  assert.equal(header.match(/<line /g).length, 254);
  assert.equal(header.match(/<polygon /g).length, 162);
  assert.ok(header.includes('<animate attributeName="opacity"'));
});
