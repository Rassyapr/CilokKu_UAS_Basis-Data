SET SERVEROUTPUT ON;


EXPLAIN PLAN SET STATEMENT_ID = 'BEFORE_IDX' FOR
SELECT id_pesanan, id_pelanggan, id_paket, jumlah_paket, total_bayar, status_kirim
FROM PESANAN
WHERE status_kirim = 'BELUM_DIKIRIM'
  AND id_paket = 'PKT-001';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(statement_id => 'BEFORE_IDX'));

CREATE INDEX idx_pesanan_status_paket
    ON PESANAN (status_kirim, id_paket);

CREATE INDEX idx_paket_penjual_stok
    ON PAKET_CILOK (id_penjual, stok_paket);

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'PESANAN');
    DBMS_STATS.GATHER_TABLE_STATS(USER, 'PAKET_CILOK');
END;
/

EXPLAIN PLAN SET STATEMENT_ID = 'AFTER_IDX' FOR
SELECT
       id_pesanan, id_pelanggan, id_paket, jumlah_paket, total_bayar, status_kirim
FROM PESANAN
WHERE status_kirim = 'BELUM_DIKIRIM'
  AND id_paket = 'PKT-001';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(statement_id => 'AFTER_IDX'));


CREATE OR REPLACE TRIGGER TRG_PROSES_PESANAN
BEFORE INSERT ON PESANAN
FOR EACH ROW
DECLARE
    v_stok   PAKET_CILOK.stok_paket%TYPE;
    v_harga  PAKET_CILOK.harga_paket%TYPE;
    v_nama   PAKET_CILOK.nama_paket%TYPE;
BEGIN
    SELECT stok_paket, harga_paket, nama_paket
    INTO v_stok, v_harga, v_nama
    FROM PAKET_CILOK
    WHERE id_paket = :NEW.id_paket
    FOR UPDATE;

    IF v_stok < :NEW.jumlah_paket THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Stok tidak cukup untuk ' || v_nama ||
            '. Tersedia: ' || v_stok || ', Diminta: ' || :NEW.jumlah_paket
        );
    END IF;

    :NEW.total_bayar := :NEW.jumlah_paket * v_harga;

    UPDATE PAKET_CILOK
    SET stok_paket = stok_paket - :NEW.jumlah_paket,
        status_tersedia = CASE WHEN (stok_paket - :NEW.jumlah_paket) = 0 THEN 'HABIS' ELSE 'TERSEDIA' END
    WHERE id_paket = :NEW.id_paket;
END;
/

CREATE OR REPLACE TRIGGER TRG_AUDIT_STOK_PAKET
AFTER UPDATE OF stok_paket ON PAKET_CILOK
FOR EACH ROW
DECLARE
    v_jenis LOG_STOK_PAKET.jenis_perubahan%TYPE;
BEGIN
    IF :NEW.stok_paket <> :OLD.stok_paket THEN
        IF :NEW.stok_paket < :OLD.stok_paket THEN
            v_jenis := 'PENJUALAN';
        ELSE
            v_jenis := 'RESTOK';
        END IF;

        INSERT INTO LOG_STOK_PAKET (id_paket, stok_lama, stok_baru, selisih, jenis_perubahan)
        VALUES (:NEW.id_paket, :OLD.stok_paket, :NEW.stok_paket, :NEW.stok_paket - :OLD.stok_paket, v_jenis);
    END IF;
END;
/

DECLARE
    CURSOR c_stok_toko IS
        SELECT pj.nama_toko, p.kode_paket, p.nama_paket, p.stok_paket
        FROM PAKET_CILOK p
        JOIN PENJUAL pj ON p.id_penjual = pj.id_penjual
        WHERE p.stok_paket > 0
        ORDER BY p.stok_paket ASC;

    v_rec c_stok_toko%ROWTYPE;
    v_cnt NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== LAPORAN CURSOR: STOK PAKET TERSEDIA DI TOKO ===');
    OPEN c_stok_toko;
    LOOP
        FETCH c_stok_toko INTO v_rec;
        EXIT WHEN c_stok_toko%NOTFOUND;
        v_cnt := v_cnt + 1;
        DBMS_OUTPUT.PUT_LINE(
            v_cnt || '. [' || v_rec.kode_paket || '] ' || v_rec.nama_paket ||
            ' | ' || v_rec.nama_toko || ' | Sisa: ' || v_rec.stok_paket || ' paket'
        );
    END LOOP;
    CLOSE c_stok_toko;
    DBMS_OUTPUT.PUT_LINE('Total varian tersedia: ' || v_cnt);
END;
/

CREATE OR REPLACE PROCEDURE PRC_BUAT_PESANAN (
    p_id_pesanan   IN PESANAN.id_pesanan%TYPE,
    p_id_pelanggan IN PELANGGAN.id_pelanggan%TYPE,
    p_id_paket     IN PAKET_CILOK.id_paket%TYPE,
    p_jumlah       IN NUMBER
) AS
    e_jumlah_invalid EXCEPTION;
BEGIN
    IF p_jumlah <= 0 THEN
        RAISE e_jumlah_invalid;
    END IF;

    INSERT INTO PESANAN (id_pesanan, id_pelanggan, id_paket, jumlah_paket, total_bayar, status_kirim)
    VALUES (p_id_pesanan, p_id_pelanggan, p_id_paket, p_jumlah, 1, 'BELUM_DIKIRIM');

    DBMS_OUTPUT.PUT_LINE('SUKSES: Pesanan ' || p_id_pesanan || ' dibuat (' || p_jumlah || ' paket ' || p_id_paket || ').');
EXCEPTION
    WHEN e_jumlah_invalid THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Jumlah paket harus lebih dari 0.');
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: ID Paket tidak ditemukan.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR PL/SQL: ' || SQLERRM);
END;
/

DECLARE
    v_awal  NUMBER;
    v_akhir NUMBER;
BEGIN
    SELECT stok_paket INTO v_awal FROM PAKET_CILOK WHERE id_paket = 'PKT-001';
    DBMS_OUTPUT.PUT_LINE('--- UJI VALID: Beli 2 Paket Cilok Jumbo ---');
    PRC_BUAT_PESANAN('ORD-UJI-1', 'PLG-001', 'PKT-001', 2);
    SELECT stok_paket INTO v_akhir FROM PAKET_CILOK WHERE id_paket = 'PKT-001';
    DBMS_OUTPUT.PUT_LINE('Stok PKT-001 berubah: ' || v_awal || ' -> ' || v_akhir);

    DBMS_OUTPUT.PUT_LINE('--- UJI TIDAK VALID 1: Melebihi stok (minta 50 Jumbo) ---');
    PRC_BUAT_PESANAN('ORD-UJI-2', 'PLG-001', 'PKT-001', 50);

    DBMS_OUTPUT.PUT_LINE('--- UJI TIDAK VALID 2: Jumlah negatif (-1) ---');
    PRC_BUAT_PESANAN('ORD-UJI-3', 'PLG-001', 'PKT-002', -1);

    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('--- Rollback selesai: data seed tetap bersih ---');
END;


SELECT constraint_name, constraint_type, table_name, status
FROM user_constraints
WHERE table_name IN ('PENJUAL','KATEGORI_PAKET','PAKET_CILOK','PELANGGAN','PESANAN','LOG_STOK_PAKET')
  AND constraint_type IN ('P','R','U','C')
ORDER BY table_name, constraint_type;

SELECT trigger_name, table_name, trigger_type, status
FROM user_triggers
ORDER BY table_name, trigger_name;