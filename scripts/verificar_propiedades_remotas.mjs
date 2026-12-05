// Crea dos fichas sintéticas identificables; no borra ni modifica datos ajenos.
// Ejecutar desde la raíz con las cuentas privadas ya preparadas.
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
const project = 'inmoconecta-714c1';
const config = JSON.parse(readFileSync('android/app/google-services.json'));
assert.equal(config.project_info.project_id, project);
const key = config.client[0].api_key[0].current_key;
const cuentas = JSON.parse(readFileSync('.env.cuentas-prueba.json'));
const base = `https://firestore.googleapis.com/v1/projects/${project}/databases/(default)/documents`;
async function request(url, options = {}) {
  const r = await fetch(url, {...options, signal: AbortSignal.timeout(20000)});
  return {status: r.status, body: await r.json()};
}
const tokens = {};
try {
  for (const c of cuentas) {
    const login = await request(`https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${key}`, {
      method:'POST', headers:{'Content-Type':'application/json'},
      body:JSON.stringify({email:c.email,password:c.password,returnSecureToken:true}),
    });
    assert.equal(login.status,200, `Ingreso ${c.rol}`);
    tokens[c.rol] = login.body.idToken;
  }
  function fields(c, extra={}) {
    return {titulo:{stringValue:`Prueba persistencia ${c.rol}`},ciudad:{stringValue:'Envigado'},
      sector:{stringValue:'Ficha sintética de prueba'},tipo:{stringValue:'Casa'},
      precioPesos:{integerValue:'400000000'},habitaciones:{integerValue:'3'},banos:{integerValue:'2'},
      area:{integerValue:'95'},descripcion:{stringValue:'Inmueble ficticio para validar persistencia; no es una oferta real.'},
      responsable:{stringValue:`Cuenta de prueba ${c.rol}`},creadoPor:{stringValue:c.uid},...extra};
  }
  function write(id, c, data, create=true) {
    return request(`${base}/propiedades/${id}${create?'?currentDocument.exists=false':''}`, {
      method:'PATCH',headers:{Authorization:`Bearer ${tokens[c.rol]}`,'Content-Type':'application/json'},
      body:JSON.stringify({fields:data}),
    });
  }
  for (const c of cuentas.filter(c=>c.rol!=='Comprador')) {
    const id=`prueba-persistencia-${c.rol.toLowerCase()}`;
    const headers={Authorization:`Bearer ${tokens[c.rol]}`};
    const existente=await request(`${base}/propiedades/${id}`,{headers});
    if(existente.status===404) assert.equal((await write(id,c,fields(c))).status,200,'Crear ficha');
    else {assert.equal(existente.status,200);assert.equal(existente.body.fields.creadoPor.stringValue,c.uid);}
    assert.equal((await write(`intento-ajeno-${c.rol}`,c,fields(c,{creadoPor:{stringValue:'otro-uid'}}))).status,403,'UID falso');
    assert.equal((await write(`intento-precio-${c.rol}`,c,fields(c,{precioPesos:{integerValue:'-1'}}))).status,403,'Precio inválido');
    assert.equal((await write(`intento-campos-${c.rol}`,c,fields(c,{admin:{booleanValue:true}}))).status,403,'Campo extra');
    assert.equal((await write(id,c,fields(c),false)).status,403,'Actualizar denegado');
    console.log(`${c.rol}: creación persistente OK; UID falso, precio inválido, campo extra y actualización rechazados.`);
  }
  const comprador=cuentas.find(c=>c.rol==='Comprador');
  assert.equal((await write('intento-comprador',comprador,fields(comprador))).status,403,'Comprador no publica');
  for(const c of cuentas) {
    const lectura=await request(`${base}/propiedades/prueba-persistencia-propietario`,{headers:{Authorization:`Bearer ${tokens[c.rol]}`}});
    assert.equal(lectura.status,200,`Lectura compartida ${c.rol}`);
    const lista=await request(`${base}/propiedades`,{headers:{Authorization:`Bearer ${tokens[c.rol]}`}});
    assert.equal(lista.status,200,`Catálogo ${c.rol}`);
    assert.ok(lista.body.documents.length>=2);
  }
  assert.equal((await request(`${base}/propiedades`)).status,403,'Lectura anónima');
  console.log('Tres roles consultan catálogo; Comprador no publica; acceso anónimo rechazado.');
} catch(e) {console.error(e.message);process.exitCode=1;}
