import assert from 'node:assert/strict';

export function validate(html, release, commit) {
  assert.match(commit, /^[0-9a-f]{40}$/, 'Expected full source SHA');
  assert.match(release.version, /^\d+\.\d+\.\d+$/);
  assert.match(html, /<!doctype html>/i, 'Missing doctype');
  assert.match(html, /<title>[^<]+<\/title>/i);
  assert.ok(html.includes('<h1>' + release.session + '<br>'), 'Session title mismatch');
  assert.ok(html.includes('<p>' + release.slogan + '</p>'), 'Description mismatch');
  assert.ok(html.includes('id="revision">v' + release.version + '</span>'), 'Version mismatch');
  assert.ok(html.includes('href="https://suchen2yy.github.io/ci-cd-demo/"'), 'Missing React entry');
  return {...release, commit};
}
