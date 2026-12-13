import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {validate} from '../ci/validate.mjs';

const page = readFileSync('dist/index.html', 'utf8');
const release = JSON.parse(readFileSync('release.json', 'utf8'));
const sha = 'a'.repeat(40);

test('the landing page matches the release description', () => {
  assert.deepEqual(validate(page, release, sha), {...release, commit:sha});
});
test('an outdated session or version blocks publishing', () => {
  assert.throws(() => validate(page, {...release, session:'旧场次'}, sha), /Session title/);
  assert.throws(() => validate(page, {...release, version:'0.0.0'}, sha), /Version mismatch/);
});
test('a bad commit or a broken React link is rejected', () => {
  assert.throws(() => validate(page, release, 'short'), /source SHA/);
  assert.throws(() => validate(page.replace('ci-cd-demo/', 'missing/'), release, sha), /React entry/);
});
