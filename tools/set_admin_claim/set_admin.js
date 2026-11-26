const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });

async function main() {
  const email = process.argv[2];
  const aksi = process.argv[3] || 'tambah'; // 'tambah' atau 'cabut'

  if (!email) {
    console.error('Pemakaian: node set_admin.js EMAIL [tambah|cabut]');
    process.exit(1);
  }

  const auth = getAuth();
  const user = await auth.getUserByEmail(email);
  const claims = aksi === 'cabut' ? { admin: false } : { admin: true };
  await auth.setCustomUserClaims(user.uid, claims);

  const hasil = await auth.getUser(user.uid);
  console.log('Berhasil untuk', email, '-> claims:', hasil.customClaims);
}

main().catch((e) => {
  console.error('Gagal:', e.message);
  process.exit(1);
});