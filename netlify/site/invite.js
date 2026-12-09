// The invite page (/i/CODE): reads the code from the address and shows it with how to join.
// With Wahj installed, iOS opens the link in the app instead (Universal Link), so this page is
// only the fallback. Nothing is sent anywhere: no requests, no tracking, no cookies.

// /i/CODE → the code (the same 20-character alphabet the app uses), or null for anything else.
function inviteCode(pathname) {
  var match = pathname.match(/^\/i\/([0-9A-Za-z]{20})\/?$/);
  var code = match ? match[1].toUpperCase() : null;
  return code && /^[0-9ABCDEFGHJKMNPQRSTVWXYZ]{20}$/.test(code) ? code : null;
}

// Groups of five, as the app shows it: XXXXX-XXXXX-XXXXX-XXXXX.
function formattedCode(code) {
  return code.match(/.{1,5}/g).join('-');
}

if (typeof document !== 'undefined') {
  var code = inviteCode(location.pathname);
  if (code) {
    var formatted = formattedCode(code);
    document.getElementById('invite').classList.remove('hidden');
    document.getElementById('code').textContent = formatted;
    document.getElementById('open').href = 'wahj://invite/' + code;
    document.getElementById('copy').addEventListener('click', function () {
      var button = this;
      navigator.clipboard.writeText(formatted).then(function () {
        button.textContent = 'تم النسخ';
      });
    });
  } else {
    document.getElementById('missing').classList.remove('hidden');
  }
}
