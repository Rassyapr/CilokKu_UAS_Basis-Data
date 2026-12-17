SELECT
    pj.nama_toko,
    p.kode_paket,
    p.nama_paket,
    p.harga_paket,
    p.stok_paket,
    CASE
        WHEN p.stok_paket = 0  THEN 'HABIS'
        WHEN p.stok_paket <= 5 THEN 'STOK MENIPIS'
        ELSE 'STOK TERSEDIA'
    END AS status_stok
FROM PAKET_CILOK p
JOIN PENJUAL pj ON p.id_penjual = pj.id_penjual
ORDER BY pj.nama_toko, p.stok_paket ASC;

SELECT
    p.id_paket,
    p.nama_paket,
    k.nama_kategori,
    SUM(o.jumlah_paket) AS total_terjual,
    SUM(o.total_bayar)  AS total_pendapatan
FROM PESANAN o
JOIN PAKET_CILOK p    ON o.id_paket = p.id_paket
JOIN KATEGORI_PAKET k ON p.id_kategori = k.id_kategori
GROUP BY p.id_paket, p.nama_paket, k.nama_kategori
ORDER BY total_terjual DESC, total_pendapatan DESC;

SELECT
    o.id_pesanan,
    pl.nama_lengkap AS nama_pelanggan,
    pj.nama_toko,
    p.nama_paket,
    o.jumlah_paket,
    o.total_bayar,
    o.status_kirim
FROM PESANAN o
JOIN PELANGGAN pl  ON o.id_pelanggan = pl.id_pelanggan
JOIN PAKET_CILOK p ON o.id_paket = p.id_paket
JOIN PENJUAL pj    ON p.id_penjual = pj.id_penjual
ORDER BY o.status_kirim ASC, o.id_pesanan ASC;

SELECT
    pl.id_pelanggan,
    pl.nama_lengkap,
    COUNT(o.id_pesanan) AS jumlah_pesanan,
    SUM(o.total_bayar)  AS total_belanja
FROM PELANGGAN pl
JOIN PESANAN o ON pl.id_pelanggan = o.id_pelanggan
GROUP BY pl.id_pelanggan, pl.nama_lengkap
HAVING SUM(o.total_bayar) > (
    SELECT AVG(total_per_plg)
    FROM (
        SELECT SUM(total_bayar) AS total_per_plg
        FROM PESANAN
        GROUP BY id_pelanggan
    )
)
ORDER BY total_belanja DESC;

SELECT
    pj.id_penjual,
    pj.nama_toko,
    COUNT(o.id_pesanan) AS jumlah_transaksi,
    SUM(o.total_bayar)  AS total_omzet
FROM PENJUAL pj
JOIN PAKET_CILOK p ON pj.id_penjual = p.id_penjual
JOIN PESANAN o     ON p.id_paket = o.id_paket
GROUP BY pj.id_penjual, pj.nama_toko
HAVING SUM(o.total_bayar) >= 200000
ORDER BY total_omzet DESC;

SELECT
    p.id_paket,
    pj.nama_toko,
    p.nama_paket,
    p.stok_paket,
    p.status_tersedia
FROM PAKET_CILOK p
JOIN PENJUAL pj      ON p.id_penjual = pj.id_penjual
LEFT JOIN PESANAN o  ON p.id_paket = o.id_paket
WHERE o.id_pesanan IS NULL
ORDER BY p.id_paket;