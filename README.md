# CilokKu_UAS_Basis-Data

# CilokKu

## Overview
**CilokKu** adalah proyek basis data relasional pada **Oracle AI Database** *(sesuaikan versi/PDB/skema, misalnya `FREEPDB1`, skema `CILOKKU_DB`)* untuk mengelola operasional bisnis dan pencatatan data pada sistem **CilokKu**. Ruang lingkup implementasi mencakup perancangan model data ternormalisasi (3NF), definisi struktur tabel dan *constraint* integritas data, pengisian data awal (*seed data*), kueri analisis bisnis, pengendalian transaksi (`COMMIT`, `ROLLBACK`, `SAVEPOINT`), *view*, otomasi PL/SQL (*trigger*, *stored procedure*, *function*, atau *cursor*), optimasi kinerja kueri menggunakan *index*, audit keamanan/hak akses, serta pengujian dan dokumentasi sistem menyeluruh.

## Project Status
Seluruh komponen perancangan, implementasi skrip SQL, pengujian, dokumentasi teknis, dan bukti tangkapan layar disusun secara terstruktur:
- **Dokumentasi (`docs/`):** Memuat dokumen perancangan, analisis, skema DDL/DML, kueri, transaksi/view, optimasi/PL-SQL/keamanan, rencana/bukti pengujian, hingga laporan teknis *(sesuaikan dengan daftar file `docs/` milikmu)*.
- **Skrip Basis Data (`sql/`):** Memuat skrip reset/pembersihan objek secara idempoten, pembuatan skema DDL, pengisian data awal DML, kueri analisis bisnis, transaksi & view, serta objek optimasi/PL-SQL/keamanan yang dapat dijalankan berulang tanpa galat.
- **Pengujian (`tests/`):** Memuat skrip pengujian fungsional, *smoke test*, serta kasus pengujian positif/negatif dan pemulihan transaksi.
- **Aset Visual & Bukti Eksekusi (`assets/`):** Memuat sumber model dan ekspor diagram skema/ERD (`assets/diagrams/`), tangkapan layar struktur tabel (`DESCRIBE`), bukti *seeding* data, serta bukti hasil eksekusi kueri/pengujian (`assets/evidence/`).

## Environment & Dependencies
- **DBMS:** Oracle AI Database *(sesuaikan edisi/versi dan nama PDB/skema, misalnya `FREEPDB1`)*
- **SQL Client:** Oracle SQL Developer, Oracle SQL Developer Extension for VS Code, atau SQLcl yang mendukung eksekusi skrip Oracle SQL dan PL/SQL.
- **Alat Diagram:** DBML (`dbdiagram.io`) atau *diagramming tool* untuk pemodelan sumber (`assets/diagrams/schema_cilokku.dbml` / `schema_autorent.dbml`) dan ekspor diagram (`assets/diagrams/schema.png`).
- **Hak Akses:** Hak akses standar skema pengembangan untuk membuat tabel, *view*, *sequence*, *trigger*, *procedure*, *index*, serta memeriksa rencana eksekusi kueri.
- **Akun Eksekusi:** Gunakan akun skema pengembangan/latihan proyek, bukan akun administrator `SYS` atau `SYSTEM`.

**Catatan Keamanan:** Seluruh data uji pada proyek ini bersifat sintetis/simulasi. Jangan menyimpan kata sandi, *token*, data pribadi nyata, atau konfigurasi koneksi rahasia di dalam repositori.

## Repository Structure

```text
CilokKu_uas_basisdata/
├── .gitignore
├── README.md
├── assets/
│   ├── diagrams/
│   │   ├── schema.png
│   │   └── schema_cilokku.dbml
│   └── evidence/
│       ├── d03_describe_tables_1.png
│       ├── d03_describe_tables_2.png
│       ├── d04_seeding_*.png
│       └── d05_*.png
├── docs/                                
│   ├── 01_requirement_analysis.md
│   ├── 02_database_design.md
│   ├── 03_ddl_schema.md
│   ├── 04_dml_and_seed_data.md
│   ├── 05_portfolio_queries.md
│   ├── 06_transaction_and_views.md
│   ├── 07_optimization_plsql_security.md
│   ├── 08_test_plan_and_evidence.md
│   └── 09_technical_report.md
├── sql/                                
    ├── D03_SKEMA DDL ORACLE DATABASE
    ├── D04_SEED DATA DAN OPERASI DML
    ├── D05_PORTOFOLIO QUERY DQL DAN 6 PERTANYAAN BISNIS
    ├── D06_TRANSAKSI DAN IMPLEMENTASI VIEW
    ├── D07_OPTIMASI, SQL, DAN KEAMANAN
    └── run_all.sql
```
Contributors & Course Information
Mata Kuliah : INF209 — Basis Data
Institusi : Program Studi Informatika, Universitas Pembangunan Jaya
Nama                  : Rassya Pratama Ramadhan
NIM                   : 2025071021
Pembagian Tugas Utama : Perancangan basis data, implementasi DDL/DML/query/PL-SQL, dokumentasi, Desain D01-D09, DDL/DML, transaksi/view, pengujian, atau laporan teknis serta pengujian proyek CilokKu

Nama                  : Fatih Arsa Bayanaka
NIM                   : 2025071024
Pembagian Tugas Utama : Desain D01-D09, DDL/DML, transaksi/view, pengujian, atau laporan teknis
