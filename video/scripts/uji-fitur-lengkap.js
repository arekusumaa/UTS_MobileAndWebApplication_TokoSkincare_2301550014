// Uji fitur lengkap peran pelanggan & admin lewat Flutter Web semantics.
const path = require("path");
const { chromium } = require("playwright-core");
const F = require("./lib/flutter");

const URL = "http://127.0.0.1:8137/";
const OUT = path.join(__dirname, "..", "..", "docs", "minggu-10", "bukti");
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const HASIL = [];

function catat(no, kasus, diharapkan, nyata, ok) {
  HASIL.push({ no, kasus, diharapkan, nyata, status: ok ? "SESUI" : "TIDAK SESUI" });
  console.log(`#${no} ${kasus}: ${ok ? "SESUI" : "TIDAK SESUI"}\n    ${nyata}`);
}

async function isi(page, index, nilai) {
  const inputs = await page.evaluate(() =>
    Array.from(document.querySelectorAll("input,textarea")).map((e) => {
      const r = e.getBoundingClientRect();
      return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
    })
  );
  const b = inputs[index];
  if (!b) throw new Error(`input ke-${index} tidak ada`);
  await page.mouse.click(b.x, b.y);
  await sleep(250);
  await page.keyboard.press("Control+A");
  await page.keyboard.press("Backspace");
  await sleep(100);
  await page.keyboard.type(nilai, { delay: 25 });
  await sleep(200);
}

async function klik(page, teks) {
  const n =
    (await F.findNodeContains(page, teks, "button")) ||
    (await F.findNodeContains(page, teks, ""));
  if (!n) throw new Error(`tombol "${teks}" tidak ditemukan`);
  await page.mouse.click(n.x, n.y);
  await sleep(400);
}

async function ke(page, hash) {
  await page.evaluate((h) => { window.location.hash = h; }, hash);
  await sleep(3800);
}

async function ada(page, teks) {
  return !!(await F.findNodeContains(page, teks, ""));
}

(async () => {
  const browser = await chromium.launch({ headless: true, executablePath: F.CHROME });
  const ctx = await browser.newContext({
    viewport: { width: 1600, height: 900 },
    serviceWorkers: "block",
  });
  const page = await ctx.newPage();
  page.setDefaultTimeout(45000);
  const consoleErrors = [];
  page.on("console", (m) => {
    if (m.type() === "error") consoleErrors.push(m.text());
  });

  await page.goto(URL, { waitUntil: "domcontentloaded", timeout: 60000 });
  await F.enableSemantics(page);
  await sleep(2500);

  // ---- Pelanggan ---------------------------------------------------------
  await isi(page, 0, "rina@mail.com");
  await isi(page, 1, "123456");
  await klik(page, "Masuk");
  await sleep(11000);

  await ke(page, "#/admin/produk");
  const ditolak = await ada(page, "Halaman ini khusus admin");
  catat(1, "Pelanggan membuka URL admin langsung", "halaman akses ditolak",
    ditolak ? "pesan Akses Ditolak tampil" : "pesan tidak tampil", ditolak);

  await ke(page, "#/ubah-profil");
  // Label field Flutter Web tidak masuk innerText semantics, jadi cek DOM
  // lewat aria-label (sumber yang sama dipakai Flutter untuk aksesibilitas).
  const formAda = await page.locator('input[aria-label="Nama lengkap"]').count();
  catat(2, "Form Ubah Profil terbuka", "field nama tersedia",
    formAda ? "form tampil" : "form tidak tampil", formAda > 0);

  if (formAda) {
    await isi(page, 0, "Rina Pelanggan");
    await isi(page, 1, "081234567890");
    await isi(page, 2, "Jl. Uji No. 45 Bandung");
    await klik(page, "Simpan Profil");
    await sleep(3500);
    const tersimpan = await ada(page, "Profil berhasil disimpan");
    catat(3, "Pelanggan menyimpan profil", "SnackBar sukses",
      tersimpan ? "profil tersimpan" : "snackbar tidak tampil", tersimpan);
  } else {
    catat(3, "Pelanggan menyimpan profil", "SnackBar sukses", "form tidak ada", false);
  }

  await ke(page, "#/riwayat");
  const nodeOrder = await F.findNodeContains(page, "ORD-", "");
  let detailOk = false;
  let keterangan = "tidak ada pesanan untuk dibuka";
  if (nodeOrder) {
    const id = (nodeOrder.text.match(/ORD-[\w-]+/) || [""])[0];
    await page.mouse.click(nodeOrder.x, nodeOrder.y);
    await sleep(1200);
    await klik(page, "Lihat Detail & Status");
    await sleep(2500);
    detailOk = (await ada(page, "Status Pengiriman")) && (await ada(page, id));
    keterangan = detailOk
      ? `detail ${id} menampilkan status tracker`
      : `detail ${id} gagal tampil`;
  }
  catat(4, "Pelanggan melihat detail pesanan", "detail + status realtime",
    keterangan, detailOk);
  await page.screenshot({ path: path.join(OUT, "25-detail-pesanan-pelanggan.png") });

  // ---- Admin -------------------------------------------------------------
  await page.evaluate(() => { window.location.hash = "#/akun"; });
  await sleep(2500);
  // Logout lewat tombol di AppBar bila tersedia, lalu login sebagai admin.
  await klik(page, "Keluar");
  await sleep(6000);
  await F.enableSemantics(page).catch(() => {});
  await sleep(1200);
  await isi(page, 0, "admin@skincare.id");
  await isi(page, 1, "123456");
  await klik(page, "Masuk");
  await sleep(11000);

  await ke(page, "#/admin/pesanan");
  const konsol = await ada(page, "Semua Pesanan");
  const filter = await page
    .locator('input[aria-label^="Cari nomor"], input[placeholder^="Cari nomor"]')
    .count();
  catat(5, "Admin membuka konsol pesanan", "statistik + pencarian + filter",
    konsol && filter
      ? "panel statistik dan field pencarian tampil"
      : `statistik=${konsol}, pencarian=${filter}`,
    konsol && filter);
  await page.screenshot({ path: path.join(OUT, "26-konsol-pesanan-admin.png") });

  await browser.close();

  console.log(`\nRINGKASAN: ${HASIL.filter((h) => h.status === "SESUI").length}/${HASIL.length} SESUI; console error: ${consoleErrors.length}`);
  const fs = require("fs");
  fs.writeFileSync(
    path.join(OUT, "hasil-uji-fitur-lengkap.json"),
    JSON.stringify({ hasil: HASIL, consoleErrors }, null, 2)
  );
  if (HASIL.some((h) => h.status !== "SESUI") || consoleErrors.length) process.exit(1);
})().catch((e) => { console.error("GAGAL:", e.message); process.exit(1); });
