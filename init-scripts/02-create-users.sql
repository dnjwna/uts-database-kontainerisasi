-- ============================================
-- MEMBUAT USERS DAN MENGATUR PRIVILEGES
-- ============================================

-- 1. USER: backend_dev
-- Role: CRUD semua table (SELECT, INSERT, UPDATE, DELETE)
CREATE USER backend_dev WITH PASSWORD 'backend123';

-- Grant connect ke database
GRANT CONNECT ON DATABASE uts_database TO backend_dev;

-- Grant usage pada schema
GRANT USAGE ON SCHEMA SALAM TO backend_dev;

-- Grant CRUD privileges (SELECT, INSERT, UPDATE, DELETE)
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA SALAM TO backend_dev;

-- Grant privileges untuk tabel yang akan dibuat di masa depan
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM 
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO backend_dev;

-- Grant usage dan select pada sequences (untuk AUTO INCREMENT)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA SALAM TO backend_dev;
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM 
GRANT USAGE, SELECT ON SEQUENCES TO backend_dev;


-- ============================================
-- 2. USER: bi_dev
-- Role: Hanya read/select semua table/view
CREATE USER bi_dev WITH PASSWORD 'bi123';

-- Grant connect ke database
GRANT CONNECT ON DATABASE uts_database TO bi_dev;

-- Grant usage pada schema
GRANT USAGE ON SCHEMA SALAM TO bi_dev;

-- Grant hanya SELECT (read-only)
GRANT SELECT ON ALL TABLES IN SCHEMA SALAM TO bi_dev;

-- Grant SELECT untuk tabel yang akan dibuat di masa depan
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM 
GRANT SELECT ON TABLES TO bi_dev;

-- Grant SELECT pada views
GRANT SELECT ON ALL SEQUENCES IN SCHEMA SALAM TO bi_dev;
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM 
GRANT SELECT ON SEQUENCES TO bi_dev;


-- ============================================
-- 3. USER: data_engineer
-- Role: CREATE, MODIFY, DROP semua objects, CRUD semua table
CREATE USER data_engineer WITH PASSWORD 'dataeng123';

-- Grant connect ke database
GRANT CONNECT ON DATABASE uts_database TO data_engineer;

-- Grant ALL privileges pada schema (termasuk CREATE, USAGE)
GRANT ALL PRIVILEGES ON SCHEMA SALAM TO data_engineer;

-- Grant ALL privileges pada semua tables
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA SALAM TO data_engineer;

-- Grant privileges untuk objects yang akan dibuat di masa depan
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM 
GRANT ALL PRIVILEGES ON TABLES TO data_engineer;

-- Grant ALL pada sequences
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA SALAM TO data_engineer;
ALTER DEFAULT PRIVILEGES IN SCHEMA SALAM 
GRANT ALL PRIVILEGES ON SEQUENCES TO data_engineer;

-- Grant CREATE pada database (agar bisa create objects)
-- Note: Uncomment jika ingin data_engineer bisa create schema baru
-- ALTER DATABASE uts_database OWNER TO data_engineer;


-- ============================================
-- VERIFIKASI USERS DAN PRIVILEGES
-- ============================================

-- Melihat semua users yang telah dibuat
SELECT usename AS user_name, 
       usecreatedb AS can_create_db, 
       usesuper AS is_superuser
FROM pg_user
WHERE usename IN ('backend_dev', 'bi_dev', 'data_engineer');

-- Melihat privileges untuk schema SALAM
SELECT grantee, privilege_type 
FROM information_schema.schema_privileges 
WHERE schema_name = 'SALAM';

-- Melihat privileges untuk table mahasiswas
SELECT grantee, privilege_type 
FROM information_schema.table_privileges 
WHERE table_schema = 'SALAM' AND table_name = 'mahasiswas';


-- ============================================
-- TESTING SCRIPTS (Uncomment untuk test)
-- ============================================

/*
-- Test backend_dev (HARUS BISA: SELECT, INSERT, UPDATE, DELETE)
-- SET ROLE backend_dev;
-- SELECT * FROM SALAM.mahasiswas;
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021010', 'backend@test.com', 'Backend Test', 'TI', 5, 3.5);
-- UPDATE SALAM.mahasiswas SET ipk = 3.6 WHERE nim = '2021010';
-- DELETE FROM SALAM.mahasiswas WHERE nim = '2021010';

-- Test backend_dev (HARUS GAGAL: DROP, CREATE)
-- DROP TABLE SALAM.mahasiswas; -- AKAN GAGAL
-- CREATE TABLE SALAM.test (id INT); -- AKAN GAGAL

-- Test bi_dev (HARUS BISA: SELECT)
-- SET ROLE bi_dev;
-- SELECT * FROM SALAM.mahasiswas;

-- Test bi_dev (HARUS GAGAL: INSERT, UPDATE, DELETE, DROP, CREATE)
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021011', 'bi@test.com', 'BI Test', 'TI', 5, 3.5); -- AKAN GAGAL
-- UPDATE SALAM.mahasiswas SET ipk = 3.7 WHERE nim = '2021001'; -- AKAN GAGAL
-- DELETE FROM SALAM.mahasiswas WHERE nim = '2021001'; -- AKAN GAGAL

-- Test data_engineer (HARUS BISA: SEMUA)
-- SET ROLE data_engineer;
-- SELECT * FROM SALAM.mahasiswas;
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021012', 'dataeng@test.com', 'DataEng Test', 'TI', 5, 3.5);
-- UPDATE SALAM.mahasiswas SET ipk = 3.8 WHERE nim = '2021012';
-- DELETE FROM SALAM.mahasiswas WHERE nim = '2021012';
-- CREATE TABLE SALAM.test_table (id SERIAL PRIMARY KEY, name VARCHAR(50));
-- DROP TABLE SALAM.test_table;

-- Reset role ke postgres
-- RESET ROLE;
*/
