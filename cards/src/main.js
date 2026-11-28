/** GitHub から数字を取ってきて Lisp に渡し、返ってきた画像をファイルに書き出す。 */

import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

import { fetchProfile } from './github.js';
import { createInterpreter, evalToString, renderCardFiles } from './lisp.js';

const token = process.env.GH_TOKEN;

if (token === undefined || token === '') {
  throw new Error('環境変数 GH_TOKEN に、GitHub のトークンを設定する');
}

const interpreter = createInterpreter();
const login = evalToString(interpreter, '*login*');
const profile = await fetchProfile(token, login);
const files = renderCardFiles(interpreter, profile);
const directory = fileURLToPath(new URL('../dist/', import.meta.url));

await mkdir(directory, { recursive: true });

for (const file of files) {
  await writeFile(`${directory}${file.name}`, `${file.content}\n`);
}

console.log(`${files.length} 個の画像を、${directory} に書き出した`);
