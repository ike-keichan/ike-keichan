/** kei-lisp の処理系を用意し、JavaScript の値を Lisp に渡す。 */

import { fileURLToPath } from 'node:url';

import { LispInterpreter } from 'kei-lisp';

/** 読み込む Lisp のファイル。上から順に読み込む。 */
const LISP_FILES = [
  'config.lisp',
  'text.lisp',
  'svg.lisp',
  'theme.lisp',
  'card.lisp',
  'stats-card.lisp',
  'languages-card.lisp',
  'trophies.lisp',
  'activity.lisp',
  'status.lisp',
  'repositories.lisp',
  'code.lisp',
  'about.lisp',
  'header.lisp',
  'main.lisp',
];

/** 文字を、Lisp の文字列の書き方にする。 */
const toLispString = (text) => `"${text.replaceAll('\\', '\\\\').replaceAll('"', '\\"')}"`;

/** キーの名前（pullRequests）を、Lisp のキーワード（:pull-requests）にする。 */
const toKeyword = (key) => `:${key.replaceAll(/[A-Z]/g, (letter) => `-${letter.toLowerCase()}`)}`;

/**
 * JavaScript の値を、Lisp のデータの書き方にする。
 *
 * 文字は文字列に、整数は整数に、配列はリストに、オブジェクトは (:キー 値 ...) の形のリストにする。
 */
export const toLisp = (value) => {
  if (typeof value === 'string') {
    return toLispString(value);
  }

  if (typeof value === 'number') {
    if (!Number.isSafeInteger(value)) {
      throw new TypeError(`Lisp に渡せるのは整数だけ: ${value}`);
    }

    return String(value);
  }

  if (Array.isArray(value)) {
    return `(${value.map((item) => toLisp(item)).join(' ')})`;
  }

  if (typeof value === 'object' && value !== null) {
    return `(${Object.entries(value)
      .map(([key, item]) => `${toKeyword(key)} ${toLisp(item)}`)
      .join(' ')})`;
  }

  throw new TypeError(`Lisp に渡せない値: ${String(value)}`);
};

/** Lisp のファイルを読み込んだ処理系を返す。 */
export const createInterpreter = () => {
  const interpreter = new LispInterpreter();

  for (const file of LISP_FILES) {
    const path = fileURLToPath(new URL(`../lisp/${file}`, import.meta.url));
    interpreter.evalString(`(load ${toLispString(path)})`);
  }

  return interpreter;
};

/** Lisp の式を評価して、文字を受け取る。文字でなければ、エラーにする。 */
export const evalToString = (interpreter, source) => {
  const result = interpreter.evalString(source);

  if (typeof result !== 'string') {
    throw new TypeError(`文字を返すはずの式が、別の値を返した: ${source}`);
  }

  return result;
};

/** Lisp の式を評価して、整数を受け取る。整数でなければ、エラーにする。 */
export const evalToInteger = (interpreter, source) => {
  const result = interpreter.evalString(source);

  if (typeof result !== 'bigint') {
    throw new TypeError(`整数を返すはずの式が、別の値を返した: ${source}`);
  }

  return Number(result);
};

/**
 * アカウントの数字を Lisp に渡し、書き出すファイル（名前と中身）のリストを受け取る。
 */
export const renderCardFiles = (interpreter, profile) => {
  interpreter.evalString(`(setq *card-files* (card-files (quote ${toLisp(profile)})))`);

  const count = evalToInteger(interpreter, '(length *card-files*)');

  return Array.from({ length: count }, (_, index) => ({
    name: evalToString(interpreter, `(car (elt *card-files* ${index}))`),
    content: evalToString(interpreter, `(car (cdr (elt *card-files* ${index})))`),
  }));
};
