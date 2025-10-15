-- Membuat schema SALAM
CREATE SCHEMA IF NOT EXISTS SALAM;

-- Set search path ke schema SALAM
SET search_path TO SALAM;

-- Membuat tabel mahasiswas dengan constraints
CREATE TABLE SALAM.mahasiswas (
    -- Primary Key
    nim VARCHAR(20) PRIMARY KEY,
    
    -- Unique Constraint
    email VARCHAR(100) UNIQUE NOT NULL,
    
    -- Kolom lainnya
    nama VARCHAR(100) NOT NULL,
    jurusan VARCHAR(50) NOT NULL,
    semester INTEGER NOT NULL,
    ipk NUMERIC(3,2),
    tanggal_lahir DATE,
    status VARCHAR(20) DEFAULT 'Aktif',
    
    -- Check Constraints
    CONSTRAINT chk_semester CHECK (semester >= 1 AND semester <= 14),
    CONSTRAINT chk_ipk CHECK (ipk >= 0.00 AND ipk <= 4.00),
    CONSTRAINT chk_status CHECK (status IN ('Aktif', 'Cuti', 'Alumni', 'DO'))
);

-- Menambahkan beberapa data sample untuk testing
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk, tanggal_lahir, status)
VALUES 
    ('2021001', 'mahasiswa1@example.com', 'Ahmad Rizki', 'Teknik Informatika', 6, 3.75, '2003-05-15', 'Aktif'),
    ('2021002', 'mahasiswa2@example.com', 'Siti Nurhaliza', 'Sistem Informasi', 5, 3.85, '2003-08-20', 'Aktif'),
    ('2021003', 'mahasiswa3@example.com', 'Budi Santoso', 'Teknik Komputer', 7, 3.50, '2002-12-10', 'Aktif');

-- Test Constraints
COMMENT ON TABLE SALAM.mahasiswas IS 'Tabel mahasiswa dengan constraints: PK (nim), UNIQUE (email), CHECK (semester 1-14, ipk 0-4, status enum)';

-- Contoh test constraint yang AKAN GAGAL (uncomment untuk test):
-- Test 1: Duplicate Primary Key
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021001', 'test@example.com', 'Test', 'TI', 5, 3.5);

-- Test 2: Duplicate Email (UNIQUE constraint)
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021004', 'mahasiswa1@example.com', 'Test', 'TI', 5, 3.5);

-- Test 3: Semester di luar range (CHECK constraint)
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021005', 'mahasiswa5@example.com', 'Test', 'TI', 15, 3.5);

-- Test 4: IPK di luar range (CHECK constraint)
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
-- VALUES ('2021006', 'mahasiswa6@example.com', 'Test', 'TI', 5, 4.5);

-- Test 5: Status tidak valid (CHECK constraint)
-- INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk, status) 
-- VALUES ('2021007', 'mahasiswa7@example.com', 'Test', 'TI', 5, 3.5, 'Invalid');
