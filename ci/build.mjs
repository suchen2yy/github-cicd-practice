import {readFileSync, mkdirSync, writeFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import assert from 'node:assert/strict';
import {validate} from './validate.mjs';

const head = execFileSync('git', ['rev-parse','HEAD'], {encoding:'utf8'}).trim();
if (process.env.GITHUB_SHA) assert.equal(process.env.GITHUB_SHA, head);
const page = readFileSync('dist/index.html', 'utf8');
const release = JSON.parse(readFileSync('release.json', 'utf8'));
const edition = validate(page, release, head);
mkdirSync('site', {recursive:true});
writeFileSync('site/index.html', page);
writeFileSync('site/version.json', JSON.stringify(edition) + '\n');
writeFileSync('site/.nojekyll', '');
console.log('PASS dist/index.html', edition.session, edition.version, head);
