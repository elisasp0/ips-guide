
const fs = require('node:fs');
const path = require('node:path');
const { test, before, after, beforeEach } = require('node:test');

const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

const {
  doc,
  collection,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
  deleteDoc,
  query,
  where,
  Timestamp,
  serverTimestamp,
} = require('firebase/firestore');

let env;

const PROJECT_ID = 'ips-guide-2301550010';

function warga(uid = 'warga-a') {
  return env.authenticatedContext(uid, {
    email: `${uid}@example.com`,
  }).firestore();
}

function admin() {
  return env.authenticatedContext('admin-uji').firestore();
}

function pengajuan(id, uid = 'warga-a') {
  return {
    id: id,
    pemilikUid: uid,
    namaPemohon: 'Warga Pengujian',
    serviceId: 'ktp',
    serviceNama: 'Pembuatan KTP',
    pesan: 'Pengajuan untuk pengujian keamanan.',
    dibuatPada: Timestamp.now(),
    status: 'Menunggu',
    diubahPada: null,
  };
}

function keputusan(status, catatan) {
  return {
    status: status,
    catatanAdmin: catatan,
    diprosesPada: serverTimestamp(),
    diprosesOleh: 'admin-uji',
  };
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules: fs.readFileSync(
        path.join(__dirname, '..', 'firestore.rules'),
        'utf8'
      ),
    },
  });
});

beforeEach(async () => {
  await env.clearFirestore();

  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();

    for (const uid of ['warga-a', 'warga-b', 'admin-uji']) {
      await setDoc(doc(db, 'users', uid), {
        uid: uid,
        email: `${uid}@example.com`,
        nama: uid,
        role: uid === 'admin-uji' ? 'admin' : 'warga',
      });
    }

    await setDoc(
      doc(db, 'kebutuhan_warga', 'uji-a'),
      pengajuan('uji-a')
    );

    await setDoc(
      doc(db, 'kebutuhan_warga', 'uji-b'),
      pengajuan('uji-b', 'warga-b')
    );

    await setDoc(doc(db, 'services', 'ktp'), {
      nama: 'Pembuatan KTP',
      aktif: true,
    });
  });
});

after(async () => {
  if (env) await env.cleanup();
});

test('01 - Tanpa login tidak dapat membaca layanan', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(db, 'services', 'ktp')));
});

test('02 - Warga dapat membaca layanan', async () => {
  await assertSucceeds(getDoc(doc(warga(), 'services', 'ktp')));
});

test('03 - Warga dapat membaca pengajuan sendiri', async () => {
  await assertSucceeds(
    getDoc(doc(warga(), 'kebutuhan_warga', 'uji-a'))
  );
});

test('04 - Warga tidak dapat membaca pengajuan orang lain', async () => {
  await assertFails(
    getDoc(doc(warga(), 'kebutuhan_warga', 'uji-b'))
  );
});

test('05 - Warga dapat melihat daftar pengajuan sendiri', async () => {
  await assertSucceeds(
    getDocs(query(
      collection(warga(), 'kebutuhan_warga'),
      where('pemilikUid', '==', 'warga-a')
    ))
  );
});

test('06 - Warga tidak dapat membaca seluruh pengajuan', async () => {
  await assertFails(
    getDocs(collection(warga(), 'kebutuhan_warga'))
  );
});

test('07 - Warga dapat membuat pengajuan sendiri', async () => {
  await assertSucceeds(
    setDoc(
      doc(warga(), 'kebutuhan_warga', 'uji-baru'),
      pengajuan('uji-baru')
    )
  );
});

test('08 - Warga tidak dapat membuat pengajuan atas UID lain', async () => {
  await assertFails(
    setDoc(
      doc(warga(), 'kebutuhan_warga', 'uji-baru'),
      pengajuan('uji-baru', 'warga-b')
    )
  );
});

test('09 - Warga dapat mengedit pengajuan Menunggu', async () => {
  await assertSucceeds(
    updateDoc(doc(warga(), 'kebutuhan_warga', 'uji-a'), {
      pesan: 'Pesan pengajuan telah diperbarui.',
      diubahPada: serverTimestamp(),
    })
  );
});

test('10 - Warga tidak dapat menyetujui pengajuan sendiri', async () => {
  await assertFails(
    updateDoc(doc(warga(), 'kebutuhan_warga', 'uji-a'), {
      status: 'Disetujui',
    })
  );
});

test('11 - Warga tidak dapat mengubah role menjadi admin', async () => {
  await assertFails(
    updateDoc(doc(warga(), 'users', 'warga-a'), {
      role: 'admin',
    })
  );
});

test('12 - Warga tidak dapat mengubah data layanan', async () => {
  await assertFails(
    updateDoc(doc(warga(), 'services', 'ktp'), {
      nama: 'Layanan diubah',
    })
  );
});

test('13 - Admin dapat membaca seluruh pengajuan', async () => {
  await assertSucceeds(
    getDocs(collection(admin(), 'kebutuhan_warga'))
  );
});

test('14 - Admin dapat menyetujui pengajuan', async () => {
  await assertSucceeds(
    updateDoc(
      doc(admin(), 'kebutuhan_warga', 'uji-a'),
      keputusan('Disetujui', 'Pengajuan diterima.')
    )
  );
});

test('15 - Admin dapat menolak dengan alasan valid', async () => {
  await assertSucceeds(
    updateDoc(
      doc(admin(), 'kebutuhan_warga', 'uji-a'),
      keputusan('Ditolak', 'Persyaratan belum lengkap.')
    )
  );
});

test('16 - Admin tidak dapat menolak dengan alasan pendek', async () => {
  await assertFails(
    updateDoc(
      doc(admin(), 'kebutuhan_warga', 'uji-a'),
      keputusan('Ditolak', 'abc')
    )
  );
});

test('17 - Pengajuan selesai tidak dapat diedit warga', async () => {
  await assertSucceeds(
    updateDoc(
      doc(admin(), 'kebutuhan_warga', 'uji-a'),
      keputusan('Disetujui', 'Diterima.')
    )
  );

  await assertFails(
    updateDoc(doc(warga(), 'kebutuhan_warga', 'uji-a'), {
      pesan: 'Mencoba mengubah pengajuan selesai.',
      diubahPada: serverTimestamp(),
    })
  );
});

test('18 - Pengajuan selesai tidak dapat dihapus warga', async () => {
  await assertSucceeds(
    updateDoc(
      doc(admin(), 'kebutuhan_warga', 'uji-a'),
      keputusan('Disetujui', 'Diterima.')
    )
  );

  await assertFails(
    deleteDoc(doc(warga(), 'kebutuhan_warga', 'uji-a'))
  );
});

test('19 - Admin tidak dapat memproses pengajuan dua kali', async () => {
  const ref = doc(admin(), 'kebutuhan_warga', 'uji-a');

  await assertSucceeds(
    updateDoc(ref, keputusan('Disetujui', 'Diterima.'))
  );

  await assertFails(
    updateDoc(ref, keputusan('Ditolak', 'Keputusan diubah.'))
  );
});

test('20 - Admin dapat mengelola data layanan', async () => {
  await assertSucceeds(
    updateDoc(doc(admin(), 'services', 'ktp'), {
      nama: 'Layanan KTP Terbaru',
    })
  );
});
