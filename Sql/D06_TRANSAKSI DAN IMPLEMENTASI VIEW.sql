SELECT id_paket, nama_paket, stok_paket
FROM PAKET_CILOK
WHERE id_paket IN ('PKT-001', 'PKT-002')
ORDER BY id_paket;

UPDATE PAKET_CILOK
SET stok_paket = stok_paket - 2
WHERE id_paket = 'PKT-001';

SAVEPOINT sp_setelah_jumbo;

UPDATE PAKET_CILOK
SET stok_paket = stok_paket - 3
WHERE id_paket = 'PKT-002';

SELECT id_paket, nama_paket, stok_paket
FROM PAKET_CILOK
WHERE id_paket IN ('PKT-001', 'PKT-002')
ORDER BY id_paket;

ROLLBACK TO sp_setelah_jumbo;

SELECT id_paket, nama_paket, stok_paket
FROM PAKET_CILOK
WHERE id_paket IN ('PKT-001', 'PKT-002')
ORDER BY id_paket;

ROLLBACK;

SELECT id_paket, nama_paket, stok_paket
FROM PAKET_CILOK
WHERE id_paket IN ('PKT-001', 'PKT-002')
ORDER BY id_paket;

UPDATE PAKET_CILOK SET stok_paket = stok_paket + 2 WHERE id_paket = 'PKT-002';
COMMIT;
SELECT id_paket, nama_paket, stok_paket AS stok_setelah_commit FROM PAKET_CILOK WHERE id_paket = 'PKT-002';

UPDATE PAKET_CILOK SET stok_paket = 8 WHERE id_paket = 'PKT-002';
COMMIT;


CREATE OR REPLACE VIEW V_STOK_PAKET_ADA AS
SELECT id_paket, id_penjual, kode_paket, nama_paket, harga_paket, stok_paket, status_tersedia
FROM PAKET_CILOK
WHERE status_tersedia = 'TERSEDIA' AND stok_paket > 0;

SELECT * FROM V_STOK_PAKET_ADA ORDER BY id_paket;

CREATE OR REPLACE VIEW V_STATUS_PESANAN AS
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
JOIN PENJUAL pj    ON p.id_penjual = pj.id_penjual;

SELECT * FROM V_STATUS_PESANAN ORDER BY id_pesanan;

CREATE OR REPLACE VIEW V_OMZET_PENJUAL AS
SELECT
    pj.id_penjual,
    pj.nama_toko,
    COUNT(o.id_pesanan) AS total_pesanan,
    SUM(o.jumlah_paket) AS total_paket_terjual,
    SUM(o.total_bayar)  AS total_omzet
FROM PENJUAL pj
JOIN PAKET_CILOK p ON pj.id_penjual = p.id_penjual
JOIN PESANAN o     ON p.id_paket = o.id_paket
GROUP BY pj.id_penjual, pj.nama_toko;

SELECT * FROM V_OMZET_PENJUAL;

CREATE OR REPLACE VIEW V_PAKET_STOK_AMAN AS
SELECT id_paket, nama_paket, harga_paket, stok_paket
FROM PAKET_CILOK
WHERE stok_paket >= 5
WITH CHECK OPTION CONSTRAINT chk_v_stok_aman;

UPDATE V_PAKET_STOK_AMAN SET stok_paket = 9 WHERE id_paket = 'PKT-001';
ROLLBACK;

BEGIN
    UPDATE V_PAKET_STOK_AMAN SET stok_paket = 2 WHERE id_paket = 'PKT-001';
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Expected Error WITH CHECK OPTION: ' || SQLERRM);
END;
/

CREATE OR REPLACE VIEW V_LAPORAN_PESANAN_RO AS
SELECT id_pesanan, id_pelanggan, id_paket, jumlah_paket, total_bayar, status_kirim
FROM PESANAN
WITH READ ONLY CONSTRAINT ro_v_pesanan;

SELECT * FROM V_LAPORAN_PESANAN_RO ORDER BY id_pesanan;

BEGIN
    UPDATE V_LAPORAN_PESANAN_RO SET status_kirim = 'SUDAH_DIKIRIM' WHERE id_pesanan = 'ORD-006';
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Expected Error WITH READ ONLY: ' || SQLERRM);
END;
/

CREATE OR REPLACE VIEW V_TEMP_DEMO AS
SELECT id_paket, nama_paket, stok_paket FROM PAKET_CILOK;

SELECT * FROM V_TEMP_DEMO FETCH FIRST 3 ROWS ONLY;

DROP VIEW V_TEMP_DEMO;