/* SHADOWKEY — auth layer
 * -------------------------------------------------
 *  Default credentials (CHANGE THESE before deploying):
 *    admin :  admin123
 *    user  :  user123
 *
 *  To change, replace the hash below with sha256(newPassword).
 *  Quick way in browser devtools:
 *    await (await crypto.subtle.digest('SHA-256', new TextEncoder().encode('yourpass')))
 *    Then convert to hex. Or just paste your pass into the helper:
 *        AuroraAuth.hash('yourpass').then(console.log)
 * ------------------------------------------------- */

const AUTH_CREDENTIALS = {
  admin: 'b9507aa70649690c8563371adbb6a19d540b2be0e4f88e21cc2797314f284f6f', // wassi7676
  user:  'e606e38b0d8c19b24cf0ee3808183162ea7cd63ff7912dbb22b5e803286b4446'  // user123
};

const SESSION_KEY = 'sk_role';
const LOGIN_PAGE  = 'login.html';
const HOME_PAGE   = 'index.html';

async function sha256Hex(text) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text));
  return Array.from(new Uint8Array(buf))
    .map(b => b.toString(16).padStart(2, '0')).join('');
}

async function tryLogin(password) {
  const h = await sha256Hex(password);
  for (const [role, hash] of Object.entries(AUTH_CREDENTIALS)) {
    if (hash === h) {
      sessionStorage.setItem(SESSION_KEY, role);
      return role;
    }
  }
  return null;
}

function currentRole() {
  return sessionStorage.getItem(SESSION_KEY);
}

function requireAuth() {
  const role = currentRole();
  if (!role) {
    location.replace(LOGIN_PAGE);
    return null;
  }
  document.documentElement.dataset.role = role;
  document.body && document.body.classList.add('role-' + role);
  return role;
}

function logout() {
  sessionStorage.removeItem(SESSION_KEY);
  location.replace(LOGIN_PAGE);
}

window.AuroraAuth = { tryLogin, requireAuth, logout, currentRole, hash: sha256Hex };
