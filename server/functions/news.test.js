const test = require('node:test');
const assert = require('node:assert');
const { newsFor, concerns } = require('./news');

test('the words never come from the alert', () => {
  assert.deepEqual(newsFor('/f/booking/b1'), {
    route: '/f/booking/b1', kind: 'visit', body: 'There is news about a visit.',
  });
  for (const r of ['', undefined, 'https://bad.example', '//bad.example', '/f/../x?y=1', '/x/y', '/f/' + 'a'.repeat(200)]) {
    assert.deepEqual(newsFor(r), { route: '', kind: 'news', body: 'There is something new for you.' });
  }
});

test('team news goes only to the people who handle it', () => {
  const owner = {}, desk = { role: 'desk', areas: ['bookings', 'shop'] };
  const help = { role: 'support', areas: ['support'] };
  assert.ok(concerns(owner, '/o/ticket/1'));
  assert.ok(concerns(help, '/o/ticket/1'));
  assert.ok(!concerns(desk, '/o/ticket/1'));
  assert.ok(concerns(desk, '/o/bookings'));
  assert.ok(!concerns({ role: 'viewer', areas: ['support'] }, '/o/ticket/1'));
  assert.ok(!concerns({ ...help, active: false }, '/o/ticket/1'));
  assert.ok(!concerns(help, '/o/somewhere'));
});
