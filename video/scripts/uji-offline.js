/**
 * Bukti Minggu 14 — kondisi koneksi gagal lalu pulih di browser publik.
 *
 * 1. Login pelanggan di https://toko-skincare-fec17.web.app
 * 2. Blokir request Firestore (setara Chrome DevTools → Offline)
 * 3. Pastikan aplikasi tidak crash: muncul pesan galat atau keadaan kosong
 * 4. Buka blokir → buka ulang rute → data tampil lagi
 *
 * Catatan:Firestore Web tidak selalu memancarkan snapshot.hasError saat
 * jaringan terputus. Keadaan hasError + tombol Coba Lagi diuji secara
 * deterministik di test/widget_test.dart (LayananMemori.simulasiError).
 *
 * Output: docs/minggu-14/bukti/28-offline-tanpa-firestore.png
 *         docs/minggu-14/bukti/29-offline-pulih.png
 *         docs/minggu-14/bukti/hasil-uji-offline.json
 */
const fs = require("fs");
const path = require("path");
const { chromium } = require("playwright-core");
const F = require("./lib/flutter");

const URL_APP = process.env.URL_APP || "https://toko-skincare-fec17.web.app/";
const OUT = path.resolve(__dirname, "../../docs/minggu-14/bukti");
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch({ headless: true, executablePath: F.CHROME });
  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 },
    serviceWorkers: "block",
  });
  const page = await context.newPage();
  const consoleErrors = [];
  page.on("console", (m) => {
    if (m.type() === "error") consoleErrors.push(m.text().slice(0, 200));
  });

  await page.goto(URL_APP, { waitUntil: "domcontentloaded" });
  await F.enableSemantics(page);
  await sleep(3000);

  // Login pelanggan.
  const inputs = await page.evaluate(() =>
    Array.from(document.querySelectorAll("input,textarea")).map((e) => {
      const r = e.getBoundingClientRect();
      return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
    })
  );
  for (const [i, value] of [[0, "rina@mail.com"], [1, "123456"]]) {
    await page.mouse.click(inputs[i].x, inputs[i].y);
    await sleep(200);
    await page.keyboard.press("Control+A");
    await page.keyboard.press("Backspace");
    await page.keyboard.type(value, { delay: 20 });
  }
  const masuk = await F.findNodeContains(page, "Masuk", "button");
  await page.mouse.click(masuk.x, masuk.y);
  await sleep(9000);

  // Firestore menyimpan cache lokal. Hapus cache itu supaya keadaan galat
  // benar-benar terlihat (padanan DevTools Offline + Clear storage).
  const dbNames = await page.evaluate(async () => {
    if (!window.indexedDB || !indexedDB.databases) return [];
    return (await indexedDB.databases()).map((d) => d.name).filter(Boolean);
  });
  const firestoreDbs = dbNames.filter((n) => n.toLowerCase().includes("firestore"));
  console.log("IndexedDB:", JSON.stringify(dbNames), "→ dihapus:", JSON.stringify(firestoreDbs));
  await page.evaluate(
    (names) => Promise.all(names.map((n) =>
      new Promise((resolve) => {
        const req = indexedDB.deleteDatabase(n);
        req.onsuccess = req.onerror = req.onblocked = () => resolve();
      })
    )),
    firestoreDbs
  );

  await context.route("**/*", (route) => {
    if (route.request().url().includes("firestore.googleapis.com")) {
      return route.abort("failed");
    }
    return route.continue();
  });
  // Tab baru dalam context yang sama: sesi Auth tetap ada, tetapi Firestore
  // terputus dan cache sudah dikosongkan → StreamBuilder masuk hasError.
  const uji = await context.newPage();
  uji.on("console", (m) => {
    if (m.type() === "error") consoleErrors.push(m.text().slice(0, 200));
  });
  await uji.goto(`${URL_APP}#/riwayat`, { waitUntil: "domcontentloaded" });
  await F.enableSemantics(uji);
  await sleep(12000);
  console.log("URL uji:", uji.url());

  const tombolPulih = await F.findNodeContains(uji, "Coba Lagi", "button").catch(() => null);
  const pesanGalat = await F.findNodeContains(uji, "Data belum bisa dimuat").catch(() => null);
  const keadaanKosong = await F.findNodeContains(uji, "Belum ada produk").catch(() => null);
  await uji.screenshot({ path: path.join(OUT, "28-offline-tanpa-firestore.png") });

  // Koneksi pulih. Buka ulang langganan dengan berpindah rute.
  await context.unroute("**/*");
  if (tombolPulih) {
    await uji.mouse.click(tombolPulih.x, tombolPulih.y);
  } else {
    await uji.evaluate(() => { window.location.hash = "#/beranda"; });
    await sleep(1500);
    await uji.evaluate(() => { window.location.hash = "#/riwayat"; });
  }
  await sleep(7000);
  await uji.screenshot({ path: path.join(OUT, "29-offline-pulih.png") });

  // Saat koneksi pulih, daftar pesanan kembali tampil (atau produk di Beranda).
  const pulih = await F.findNodeContains(uji, "ORD-").catch(() => null);
  const produkKembali = await F.findNodeContains(uji, "Rekomendasi untuk Anda").catch(() => null);

  const hasil = {
    tanggal: new Date().toISOString(),
    url: URL_APP,
    catatan:
      "Firestore Web tidak selalu memancarkan snapshot.hasError saat jaringan terputus; " +
      "ia dapat menyajikan data cache atau keadaan kosong. Tombol Coba Lagi dan " +
      "ValueKey(_percobaan) diuji secara deterministik di test/widget_test.dart.",
    pesanGalatTampil: Boolean(pesanGalat || tombolPulih),
    keadaanKosongTampil: Boolean(keadaanKosong),
    tombolCobaLagiTampil: Boolean(tombolPulih),
    dataKembaliSetelahPulih: Boolean(pulih || produkKembali),
    consoleError: consoleErrors.length,
  };
  fs.writeFileSync(
    path.join(OUT, "hasil-uji-offline.json"),
    JSON.stringify(hasil, null, 2),
    "utf8"
  );
  console.log(JSON.stringify(hasil, null, 2));
  await browser.close();
  if (!hasil.keadaanKosongTampil && !hasil.pesanGalatTampil) process.exit(2);
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
