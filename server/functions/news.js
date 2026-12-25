// What a push says, and who gets it. No server here, so it is easy to test.

// A phone shows this on its lock screen, where anyone may read it. So the
// words are fixed: never a name, a reason or anything typed by a person. That
// also means nobody can use Bridgr to push their own words to a stranger.
const words = [
  [/^\/[fp]\/booking\//, 'visit', 'There is news about a visit.'],
  [/^\/[fp]\/chat\//, 'message', 'You have a new message.'],
  [/^\/[fp]\/order\//, 'order', 'There is news about an order.'],
  [/^\/[fp]\/support/, 'answer', 'Bridgr has replied to you.'],
  [/^\/p\/(bill|earnings)/, 'bill', 'There is news about your bill.'],
  [/^\/o\/(booking|bookings)\b/, 'visit', 'A visit needs a look.'],
  [/^\/o\/(ticket)\//, 'question', 'Someone has a question.'],
  [/^\/o\/(provider|verify|lead)\b/, 'check', 'A provider is waiting.'],
  [/^\/o\/(report|safety)\b/, 'report', 'Something was reported.'],
  [/^\/o\/(bill|money)\b/, 'bill', 'There is news about a payment.'],
  [/^\/o\/task\//, 'task', 'Something was given to you.'],
];

/** The page to open, its kind, and the only words that leave the server. */
function newsFor(route) {
  const safe = /^\/[fpo]\/[A-Za-z0-9_\-/]{1,100}$/.test(route || '');
  const hit = safe && words.find(([r]) => r.test(route));
  return {
    route: safe ? route : '',
    kind: hit ? hit[1] : 'news',
    body: hit ? hit[2] : 'There is something new for you.',
  };
}

const area = [
  [/^\/o\/(booking|bookings)\b/, ['bookings']],
  [/^\/o\/ticket\//, ['support']],
  [/^\/o\/(provider|verify|lead)\b/, ['onboard']],
  [/^\/o\/(report|safety)\b/, ['safety', 'money']],
  [/^\/o\/(bill|money|rates)\b/, ['money']],
];

/** Whether news for the whole team is this colleague's business. */
function concerns(staff, route) {
  if (staff.active === false) return false;
  const role = staff.role || 'owner';
  if (role === 'owner') return true;
  if (role === 'viewer') return false;
  const hit = area.find(([r]) => r.test(route || ''));
  return !!hit && hit[1].some((a) => (staff.areas || []).includes(a));
}

module.exports = { newsFor, concerns };
