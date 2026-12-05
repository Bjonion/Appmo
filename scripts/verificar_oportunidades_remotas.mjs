// Ejecutar desde la raíz. Crea una oportunidad sintética identificable.
import {readFileSync} from 'node:fs';
import assert from 'node:assert/strict';
const project='inmoconecta-714c1';
const config=JSON.parse(readFileSync('android/app/google-services.json'));
assert.equal(config.project_info.project_id,project);
const key=config.client[0].api_key[0].current_key;
const cuentas=JSON.parse(readFileSync('.env.cuentas-prueba.json'));
const otro=JSON.parse(readFileSync('.env.agente2-prueba.json'));
const agente=cuentas.find(c=>c.rol==='Agente');
const base=`https://firestore.googleapis.com/v1/projects/${project}/databases/(default)/documents`;
async function req(url,options={}) {const r=await fetch(url,{...options,signal:AbortSignal.timeout(20000)});return {status:r.status,body:await r.json()};}
const tokens=new Map();
try {
 for(const c of [...cuentas,otro]) {
  const r=await req(`https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=${key}`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email:c.email,password:c.password,returnSecureToken:true})});
  assert.equal(r.status,200,'Ingreso');tokens.set(c.uid,r.body.idToken);
 }
 const id='prueba-persistencia-oportunidad';
 function fields(extra={}) {return {propiedadId:{stringValue:'prueba-persistencia-agente'},captador:{stringValue:'Andrés Gómez'},colocador:{stringValue:'Julián López'},precioVenta:{integerValue:'400000000'},comisionTotal:{integerValue:'12000000'},captadorBp:{integerValue:'5000'},colocadorBp:{integerValue:'5000'},estado:{stringValue:'Registrada'},creadoPor:{stringValue:agente.uid},...extra};}
 const headers=c=>({Authorization:`Bearer ${tokens.get(c.uid)}`,'Content-Type':'application/json'});
 const write=(doc,c,data)=>req(`${base}/oportunidades/${doc}`,{method:'PATCH',headers:headers(c),body:JSON.stringify({fields:data})});
 let r=await req(`${base}/oportunidades/${id}`,{headers:headers(agente)});
 if(r.status===404) assert.equal((await write(id,agente,fields())).status,200,'Crear oportunidad');
 else {assert.equal(r.status,200);assert.equal(r.body.fields.creadoPor.stringValue,agente.uid);}
 // Actualización inocua del caso de prueba; conserva los valores de demostración.
 assert.equal((await write(id,agente,fields())).status,200,'Editar oportunidad propia');
 for(const c of [...cuentas.filter(c=>c.uid!==agente.uid),otro]) {
  assert.equal((await req(`${base}/oportunidades/${id}`,{headers:headers(c)})).status,403,'Leer oportunidad ajena');
  assert.equal((await write(id,c,fields({creadoPor:{stringValue:c.uid}}))).status,403,'Apropiarse de oportunidad');
 }
 for(const c of cuentas.filter(c=>c.rol!=='Agente')) assert.equal((await write(`intento-${c.rol}`,c,fields({creadoPor:{stringValue:c.uid}}))).status,403,'Rol no autorizado');
 assert.equal((await write('intento-reparto',agente,fields({captadorBp:{integerValue:'6000'}}))).status,403,'Reparto inválido');
 assert.equal((await write('intento-comision',agente,fields({comisionTotal:{integerValue:'500000000'}}))).status,403,'Comisión supera venta');
 assert.equal((await write('intento-inmueble',agente,fields({propiedadId:{stringValue:'inexistente-prueba'}}))).status,403,'Inmueble inexistente');
 assert.equal((await write('intento-uid',agente,fields({creadoPor:{stringValue:otro.uid}}))).status,403,'UID falso');
 const query={structuredQuery:{from:[{collectionId:'oportunidades'}],where:{fieldFilter:{field:{fieldPath:'creadoPor'},op:'EQUAL',value:{stringValue:agente.uid}}}}};
 assert.equal((await req(`${base}:runQuery`,{method:'POST',headers:headers(agente),body:JSON.stringify(query)})).status,200,'Consultar oportunidades propias');
 assert.equal((await req(`${base}/oportunidades/${id}`)).status,403,'Acceso anónimo');
 console.log('Oportunidad propia creada/editada/consultada. Segundo agente, otros roles y acceso anónimo bloqueados. Repartos, comisión, inmueble y UID inválidos rechazados.');
} catch(e) {console.error(e.message);process.exitCode=1;}
