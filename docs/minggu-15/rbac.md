# RBAC Tiga Lapis — Minggu 15

Satu basis kode, dua antarmuka, tiga lapis pemeriksaan peran. Menyembunyikan
tombol di UI saja tidak cukup.

| Lapis | Implementasi | Yang dicegah |
|---|---|---|
| 1. UI / rute | `lib/widgets/common/admin_guard.dart` membungkus 4 halaman `/admin/*`; sidebar & tombol admin hanya tampil bila `auth.isAdmin` | Pelanggan melihat/mengklik menu admin, termasuk dengan mengetik URL langsung |
| 2. Layanan | `AuthProvider` memakai `tentukanRole()`; peran berasal dari dokumen `users/{uid}`, fallback email hanya saat profil belum termuat; `LayananToko` tidak pernah menulis `role`/`uid`/`email` | Role admin "hilang" sejenak setelah login; klien mengirim field sensitif |
| 3. Firestore Rules | `isAdmin()` membaca `users/{uid}.role` dari server. `create` pengguna memaksa `role == 'pelanggan'`; `update` milik sendiri hanya boleh mengubah `nama`, `telepon`, `alamat`, `updatedAt` | Privilege escalation: pengguna mengangkat diri jadi admin lewat SDK |

Aturan penting di `firestore.rules`:

```rules
allow create: if milikSendiri(userId)
  && request.resource.data.role == 'pelanggan';

function profilMilikSendiriValid() {
  return milikSendiri(userId)
    && request.resource.data.role == resource.data.role
    && request.resource.data.diff(resource.data).affectedKeys()
        .hasOnly(['nama', 'telepon', 'alamat', 'updatedAt']);
}
```

Promosi admin dilakukan **sadar** dari luar klien:

```bash
python scripts/promote_admin.py
```

atau langsung mengubah field `role` menjadi `admin` di Firebase Console.

## Alur keputusan dua aktor

1. Pelanggan checkout → dokumen `orders/{id}` dengan `status: 'menunggu'`.
2. Admin membuka Kelola Pesanan → pilih status baru → **wajib** mengisi
   catatan minimal 5 karakter → `Simpan Keputusan`.
3. Rules hanya mengizinkan admin mengubah `status`, `catatanAdmin`,
   `updatedAt`; `uid`, `items`, `total` terkunci.
4. Pelanggan membuka Riwayat → Detail: status tracker diperbarui realtime dan
   catatan admin tampil pada kartu "Catatan dari Admin".

Bukti: `uji-fitur-lengkap.js` 5/5 SESUI dan
`docs/minggu-10/bukti/25-detail-pesanan-pelanggan.png`,
`26-konsol-pesanan-admin.png`.
