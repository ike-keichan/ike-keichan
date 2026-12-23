# cards

プロフィールの README に表示する画像（カード）を、[kei-lisp](https://github.com/ike-keichan/kei-lisp) で描く道具。

## 概要

GitHub から自分のアカウントの数字を取ってきて、SVG の画像を作る。GitHub Actions が毎日動かし、作った画像を `output` ブランチに置く。プロフィールの README は、そのブランチの画像を表示する。

外の配信サービスを使わないので、サービスが止まって画像が表示されなくなることがない。

| カード | ファイル | 内容 |
| --- | --- | --- |
| 見出しの帯 | `header-dark.svg`、`header-light.svg` | 名前と、再帰で描いた図形（木、シェルピンスキーの三角形） |
| status | `status-dark.svg`、`status-light.svg` | 下の、統計、言語、連続記録、月ごとの活動、草の5つを、1つの画像に並べたもの。プロフィールの README は、これを表示する |
| 統計 | `stats-dark.svg`、`stats-light.svg` | スター、コミット、プルリクエスト、Issue、リポジトリの数 |
| 言語 | `languages-dark.svg`、`languages-light.svg` | 使っている言語の割合（コードの量の多い順に6つ） |
| トロフィー | `trophies-dark.svg`、`trophies-light.svg` | 8つの項目の数と、数に応じたランク（SSS〜C） |
| 連続記録 | `streaks-dark.svg`、`streaks-light.svg` | 活動した日の合計、いまの連続日数、最長の連続日数 |
| 月ごとの活動 | `monthly-dark.svg`、`monthly-light.svg` | 直近12か月の、月ごとの活動の数 |
| 草 | `contributions-dark.svg`、`contributions-light.svg` | 直近53週の、日ごとの活動の数を、マス目の色で表したもの |
| リポジトリ | `repo-<名前>-dark.svg`、`repo-<名前>-light.svg` | リポジトリ1つ分のカード。名前、説明、いちばん多い言語、スターの数。README では、1枚ずつリンクにする |
| 最近の活動 | `recent-dark.svg`、`recent-light.svg` | 最後に更新した日の新しい順に、公開のリポジトリを5つ |
| 自己紹介 | `about-dark.svg`、`about-light.svg` | Lisp のプログラムの書き方をした、自己紹介の文 |

それぞれ、暗い画面用（`dark`）と、明るい画面用（`light`）の2つを作る。

### Lisp で描く

SVG は、入れ子になった、かっこの構造である。Lisp のリストも同じ構造なので、SVG を、そのままリストとして書ける。

```lisp
(render-svg '(text (:x 20 :y 32 :fill "#70a5fd") "GitHub Stats"))
;; => "<text x=\"20\" y=\"32\" fill=\"#70a5fd\">GitHub Stats</text>"
```

カードは、このリストを組み立てる関数として書いてある。数の集計、言語の割合の計算、カードの組み立て、SVG の文字への変換は、すべて Lisp で行う。JavaScript が受け持つのは、kei-lisp にない、GitHub との通信と、ファイルの書き出しだけである。

## ディレクトリ構成

| ディレクトリ・ファイル | 内容 |
| --- | --- |
| `lisp/config.lisp` | 設定。アカウント、言語のカードに載せない言語、言語の集計に入れないリポジトリなど |
| `lisp/text.lisp` | 数や文字を、SVG に書ける文字にする（3桁の区切り、小数の桁、文字の置き換え） |
| `lisp/svg.lisp` | リストで書いた SVG を、文字にする |
| `lisp/theme.lisp` | 配色 |
| `lisp/card.lisp` | カードに共通する、枠と題 |
| `lisp/stats-card.lisp` | 統計のカード |
| `lisp/languages-card.lisp` | 言語のカード。言語ごとの集計と、割合の計算も行う |
| `lisp/trophies.lisp` | トロフィー。ランクの境目の数、ランクの判定、トロフィーの絵 |
| `lisp/activity.lisp` | 連続記録、月ごとの活動、草。連続日数の計算と、月ごとの集計も行う |
| `lisp/status.lisp` | 5つのカードを、1つの画像に並べる |
| `lisp/repositories.lisp` | リポジトリのカードと、最近の活動。説明の文の折り返しも行う |
| `lisp/code.lisp` | Lisp の式を、色を付けて見せるための部品 |
| `lisp/about.lisp` | 自己紹介のカード。自己紹介の文も、ここに書く |
| `lisp/header.lisp` | 見出しの帯。木と三角形を、再帰の関数で描く |
| `lisp/main.lisp` | 起点。書き出すファイル（名前と中身）のリストを作る |
| `src/main.js` | 起点。下の2つをつなぎ、画像をファイルに書き出す |
| `src/github.js` | GitHub の GraphQL API から、数字を取ってくる |
| `src/lisp.js` | kei-lisp の処理系を用意し、JavaScript の値を Lisp に渡す |
| `test/lisp.test.js` | Lisp の関数のテスト |
| `test/github.test.js` | JavaScript の関数のテスト |
| `dist/` | 画像の出力先。Git の管理には入れない |
| `../.github/workflows/generate-cards.yml` | GitHub Actions の定義 |

## 実行環境

| ソフトウェア | バージョン | 用途 | 補足 |
| --- | --- | --- | --- |
| Node.js | 24.22.1 | プログラムの実行 | `.node-version` に記録 |
| kei-lisp | 4.0.0 | Lisp の処理系 | `package.json` に記録。ほかのパッケージには頼っていない |

## セットアップ

1. [Node.js](https://nodejs.org/) の 24 系をインストールする。`node --version` でバージョンが表示されれば、使える。
2. このディレクトリで、kei-lisp をインストールする。

   ```sh
   npm ci
   ```

3. GitHub のトークンを用意する。[GitHub CLI](https://cli.github.com/) にログインしていれば、`gh auth token` で取り出せる。

GitHub Actions で、非公開のリポジトリも数に入れるには、次の設定をする。

1. GitHub の「Settings → Developer settings → Personal access tokens → Tokens (classic)」で、`repo` と `read:user` の権限を付けたトークンを作る。
2. このリポジトリの「Settings → Secrets and variables → Actions」で、`STATS_TOKEN` という名前のシークレットに、そのトークンを登録する。

`STATS_TOKEN` がないときは、公開のリポジトリだけで集計する。

## 実行方法

このディレクトリで、画像を作る。`dist/` に、35個の SVG が書き出される。

```sh
GH_TOKEN="$(gh auth token)" npm run generate
```

テストを実行する。

```sh
npm test
```

GitHub Actions は、次のときに動く。

| きっかけ | 内容 |
| --- | --- |
| 毎日 06:00（日本時間） | 数字を取り直して、画像を作り直す |
| `main` の `cards/` か、ワークフローの定義が変わったとき | 変更を反映した画像を作る |
| 手動 | リポジトリの「Actions → Generate cards → Run workflow」 |
| `cards/` か、ワークフローの定義を変えるプルリクエスト | テストだけを実行する。画像は作らない |

どのきっかけでも、先にテストを実行する。テストが通らなければ、画像は作らず、前の画像がそのまま残る。

## 備考

- カードの幅は、トロフィー2つ分（314px）にそろえてある。草と、status の画像と、トロフィーの画像は、トロフィー4つ分（640px）である。カードどうしのすきまは、すべて 12px である。大きさは `lisp/card.lisp` で決めている。
- 見出しの帯の木と三角形は、「自分と同じ形を、小さくして、自分の中に描く」という、再帰の関数で描いている。木は、枝を2本に分けることを7回、三角形は、3つに分けることを4回くり返す。
- 見出しの帯に表示する名前は、`lisp/config.lisp` の `*display-name*` で決める。
- 画像には、開いたときに一度だけ再生される動きが付いている（言語の帯と、月ごとの棒と、トロフィーの帯が伸びる。草が左から順に現れる。見出しの帯の木と三角形が、下から上へ育つ）。`lisp/card.lisp` の `*animate*` を `nil` にすると、動きは付かない。
- 自己紹介のカードの文は、Lisp の書き方をした文であり、実行するプログラムではない。`lisp/about.lisp` の `*about-lines*` に、1行ずつ書いてある。
- コミットの数は、アカウントを作ってからの合計である。非公開のリポジトリでの活動も含む。
- スターの数、リポジトリの数、言語の割合は、自分が所有するリポジトリ（フォークを除く）で数える。
- 言語の割合は、GitHub が判定した、言語ごとのコードの量（バイト数）で決まる。`lisp/config.lisp` の `*language-excluded-repositories*` に書いたリポジトリは、集計に入れない。
- トロフィーのランクの境目の数は、[github-profile-trophy](https://github.com/ryo-ma/github-profile-trophy) のものに合わせている。Languages の境目だけは、独自に決めた。境目は `lisp/trophies.lisp` の `*trophy-thresholds*` で変えられる。
- トロフィーの Experience は、アカウントを作ってからの年数である。
- 活動の数は、GitHub のプロフィールの草と同じもの（コミット、プルリクエスト、Issue、レビューなど）で、非公開のリポジトリでの活動も含む。日付の区切りは、協定世界時（UTC）である。
- いまの連続日数は、今日にまだ活動がないときは、昨日までの連続日数である。
- 日ごとの活動の数は、数千個になる。深い再帰は処理系のスタックを使い切るので、長いリストは `reduce` と `mapcar` でたどっている。
- リポジトリのカードにするリポジトリと、その置き方は、`lisp/config.lisp` の `*repository-cards*` で決める。公開のリポジトリだけを指定できる。
- リポジトリのカードは、押すとリポジトリが開くように、1枚ずつ別の画像にしている。左右に並べる2枚は、左右に 6px ずつの余白を付けた、幅 326px の画像である。README では、2枚のあいだに空白を入れずに並べるので、あいだのすきまは 12px になり、カードの両端は、幅 640px の画像と揃う。余白が左右で同じなので、狭い画面で縦に並んでも、ずれない。カードの数が奇数のときは、最後の段の右に、同じ幅で高さ 1px の、何も描かれていない画像（`spacer.svg`）を置く。README は中央にそろえているので、これがないと、最後の1枚が中央に来るためである。
- 説明の文は、文字の幅を見積もって折り返す。半角の英数字と記号は、全角の文字の 0.52 倍の幅として数える。
- リポジトリのカードと、最近の活動に出るのは、公開のリポジトリだけである。そのほかの画像には、非公開のリポジトリの名前は出ない。出るのは、合計の数と、言語の割合だけである。
- `output` ブランチは、動くたびに、1つのコミットで上書きされる。
- kei-lisp の引数リストは、省略できる引数（`&optional`）に対応していないので、使わずに書いてある。`append` は、引数を2つしか受け取らないので、重ねて呼んでいる。
