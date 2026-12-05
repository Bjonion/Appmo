// Ejecutar desde la raíz: node scripts/verificar_acceso_remoto.mjs
// Usa cuentas sintéticas existentes. No imprime contraseñas ni tokens.
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';

const project = 'inmoconecta-714c1';
const config = JSON.parse(readFileSync('android/app/google-services.json'));
assert.equal(config.project_info.project_id, project);
const key = config.client[0].api_key[0].current_key;
const cuentas = JSON.parse(readFileSync('.env.cuentas-prueba.json'));
assert.equal(cuentas.length, 3);
assert.equal(new Set(cuentas.map(c => c.uid)).size, 3);
const base = `https://firestore.googleapis.com/v1/projects/${project}/databases/(default)/documents`;

async function request(url, options = {}) {
  const response = await fetch(url, { ...options, signal: AbortSignal.timeout(20000) });
  const body = await response.json();
  return { status: response.status, body };
}

async function ingresar(cuenta, password = cuenta.password) {
  return request(`https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${key}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: cuenta.email, password, returnSecureToken: true }),
  });
}

try {
  for (const [index, cuenta] of cuentas.entries()) {
    const login = await ingresar(cuenta);
    assert.equal(login.status, 200, `Ingreso fallido: ${cuenta.rol}`);
    assert.equal(login.body.localId, cuenta.uid);
    const headers = { Authorization: `Bearer ${login.body.idToken}` };
    const propio = await request(`${base}/usuarios/${cuenta.uid}`, { headers });
    assert.equal(propio.status, 200, 'Perfil propio debe ser legible');
    assert.equal(propio.body.fields.rol.stringValue, cuenta.rol);
    const ajeno = await request(`${base}/usuarios/${cuentas[(index + 1) % cuentas.length].uid}`, { headers });
    assert.equal(ajeno.status, 403, 'Perfil ajeno debe ser denegado');
    const lista = await request(`${base}/usuarios`, { headers });
    assert.equal(lista.status, 403, 'Listado de usuarios debe ser denegado');
    // Intenta escribir el mismo rol: incluso una escritura sin cambios debe
    // denegarse. No se intenta conceder permisos adicionales.
    const escritura = await request(`${base}/usuarios/${cuenta.uid}?updateMask.fieldPaths=rol`, {
      method: 'PATCH', headers: { ...headers, 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: { rol: { stringValue: cuenta.rol } } }),
    });
    assert.equal(escritura.status, 403, 'Escritura del perfil debe ser denegada');
    const renovacion = await request(`https://securetoken.googleapis.com/v1/token?key=${key}`, {
      method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ grant_type: 'refresh_token', refresh_token: login.body.refreshToken }),
    });
    assert.equal(renovacion.status, 200, 'La sesión debe poder renovar su token');
    assert.equal(renovacion.body.user_id, cuenta.uid);
    console.log(`${cuenta.rol}: ingreso, perfil, renovación y restricciones OK`);
  }
  const invalido = await ingresar(cuentas[0], 'ContrasenaIncorrectaSoloPrueba!');
  assert.equal(invalido.status, 400, 'Contraseña incorrecta debe ser rechazada');
  assert.equal(invalido.body.idToken, undefined);
  const anonimo = await request(`${base}/usuarios/${cuentas[0].uid}`);
  assert.equal(anonimo.status, 403, 'Acceso anónimo debe ser denegado');
  console.log('Contraseña incorrecta y lectura anónima: rechazadas.');
} catch (error) {
  // Nunca volcar respuestas completas: pueden contener tokens.
  console.error(`Verificación fallida: ${error.message}`);
  process.exitCode = 1;
}
