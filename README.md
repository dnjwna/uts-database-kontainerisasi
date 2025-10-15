# UTS Database - PostgreSQL & PgAdmin4 dengan Docker

Project ini adalah implementasi kontainerisasi PostgreSQL dan PgAdmin4 menggunakan Docker Compose untuk keperluan UTS Database.

## 📋 Daftar Isi
- [Requirement](#requirement)
- [Struktur Project](#struktur-project)
- [Instalasi](#instalasi)
- [Konfigurasi](#konfigurasi)
- [Menjalankan Container](#menjalankan-container)
- [Testing](#testing)
- [Dokumentasi](#dokumentasi)

## 🔧 Requirement

- Docker Desktop atau Docker Engine (versi 20.10+)
- Docker Compose (versi 1.29+)
- DBeaver atau Database Client lainnya (untuk testing eksternal)
- Git

## 📁 Struktur Project

```
uts-database/
├── docker-compose.yml          # Konfigurasi Docker Compose
├── .env                        # Environment variables (JANGAN di-commit)
├── .gitignore                  # File yang diabaikan Git
├── init-scripts/               # SQL initialization scripts
│   ├── 01-create-schema-table.sql
│   └── 02-create-users.sql
└── README.md                   # Dokumentasi
```

## 🚀 Instalasi

### 1. Clone Repository

```bash
git clone <repository-url>
cd uts-database
```

### 2. Edit File .env

Buka file `.env` dan **GANTI XXX** dengan 3 digit terakhir NIM Anda:

```env
# Contoh: Jika NIM Anda 123456789, maka:
POSTGRES_PORT=22789
PGADMIN_PORT=44789
```

### 3. Edit docker-compose.yml

Ganti **NAMA** dengan nama Anda pada:
- `postgres_NAMA` → `postgres_john` (contoh)
- `pgadmin_NAMA` → `pgadmin_john` (contoh)

## ⚙️ Konfigurasi

### Kredensial Default

**PostgreSQL:**
- Host: localhost
- Port: 22XXX (sesuai NIM)
- Database: uts_database
- Username: postgres
- Password: ifunggul

**PgAdmin4:**
- URL: http://localhost:44XXX (sesuai NIM)
- Email: admin@admin.com
- Password: admin123

**Users yang Dibuat:**
1. **backend_dev** (password: backend123)
   - Role: CRUD semua table
   
2. **bi_dev** (password: bi123)
   - Role: Read-only (SELECT)
   
3. **data_engineer** (password: dataeng123)
   - Role: Full privileges (CREATE, MODIFY, DROP, CRUD)

## 🏃 Menjalankan Container

### Start Containers

```bash
# Jalankan di foreground
docker-compose up

# Atau jalankan di background
docker-compose up -d
```

### Check Status

```bash
docker-compose ps
```

### Stop Containers

```bash
docker-compose down
```

### Stop dan Hapus Volumes

```bash
docker-compose down -v
```

### Lihat Logs

```bash
# Semua services
docker-compose logs

# PostgreSQL saja
docker-compose logs postgres_NAMA

# PgAdmin saja
docker-compose logs pgadmin_NAMA

# Follow logs
docker-compose logs -f
```

## 🧪 Testing

### 1. Testing Akses Internal (PgAdmin4)

1. Buka browser: `http://localhost:44XXX`
2. Login dengan kredensial PgAdmin
3. Add New Server:
   - Name: PostgreSQL UTS
   - Host: postgres_NAMA (nama container)
   - Port: 5432 (port internal)
   - Username: postgres
   - Password: ifunggul

### 2. Testing Akses Eksternal (DBeaver)

1. Buka DBeaver
2. Create New Connection → PostgreSQL
3. Konfigurasi:
   - Host: localhost
   - Port: 22XXX (sesuai NIM)
   - Database: uts_database
   - Username: postgres
   - Password: ifunggul
4. Test Connection

### 3. Testing Constraints

```sql
-- Test Primary Key (GAGAL - Duplicate)
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021001', 'test@example.com', 'Test', 'TI', 5, 3.5);

-- Test Unique Constraint (GAGAL - Duplicate Email)
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021004', 'mahasiswa1@example.com', 'Test', 'TI', 5, 3.5);

-- Test Check Constraint - Semester (GAGAL - Semester > 14)
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021005', 'mahasiswa5@example.com', 'Test', 'TI', 15, 3.5);

-- Test Check Constraint - IPK (GAGAL - IPK > 4.00)
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021006', 'mahasiswa6@example.com', 'Test', 'TI', 5, 4.5);

-- Test Check Constraint - Status (GAGAL - Status Invalid)
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk, status) 
VALUES ('2021007', 'mahasiswa7@example.com', 'Test', 'TI', 5, 3.5, 'Invalid');

-- Test yang BERHASIL
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021008', 'mahasiswa8@example.com', 'Valid Test', 'TI', 5, 3.5);
```

### 4. Testing User Privileges

#### Test backend_dev (CRUD)

```sql
-- Gunakan user backend_dev
SET ROLE backend_dev;

-- BERHASIL: SELECT
SELECT * FROM SALAM.mahasiswas;

-- BERHASIL: INSERT
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021010', 'backend@test.com', 'Backend Test', 'TI', 5, 3.5);

-- BERHASIL: UPDATE
UPDATE SALAM.mahasiswas SET ipk = 3.6 WHERE nim = '2021010';

-- BERHASIL: DELETE
DELETE FROM SALAM.mahasiswas WHERE nim = '2021010';

-- GAGAL: DROP
DROP TABLE SALAM.mahasiswas;

-- GAGAL: CREATE
CREATE TABLE SALAM.test (id INT);
```

#### Test bi_dev (Read-Only)

```sql
-- Gunakan user bi_dev
SET ROLE bi_dev;

-- BERHASIL: SELECT
SELECT * FROM SALAM.mahasiswas;

-- GAGAL: INSERT
INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021011', 'bi@test.com', 'BI Test', 'TI', 5, 3.5);

-- GAGAL: UPDATE
UPDATE SALAM.mahasiswas SET ipk = 3.7 WHERE nim = '2021001';

-- GAGAL: DELETE
DELETE FROM SALAM.mahasiswas WHERE nim = '2021001';
```

#### Test data_engineer (Full Access)

```sql
-- Gunakan user data_engineer
SET ROLE data_engineer;

-- BERHASIL: SELECT, INSERT, UPDATE, DELETE
SELECT * FROM SALAM.mahasiswas;

INSERT INTO SALAM.mahasiswas (nim, email, nama, jurusan, semester, ipk) 
VALUES ('2021012', 'dataeng@test.com', 'DataEng Test', 'TI', 5, 3.5);

UPDATE SALAM.mahasiswas SET ipk = 3.8 WHERE nim = '2021012';

DELETE FROM SALAM.mahasiswas WHERE nim = '2021012';

-- BERHASIL: CREATE TABLE
CREATE TABLE SALAM.test_table (
    id SERIAL PRIMARY KEY, 
    name VARCHAR(50)
);

-- BERHASIL: DROP TABLE
DROP TABLE SALAM.test_table;

-- Reset ke postgres user
RESET ROLE;
```

## 📊 Dokumentasi

### Schema SALAM

Schema `SALAM` berisi tabel-tabel untuk sistem akademik.

### Tabel mahasiswas

| Kolom | Tipe Data | Constraint | Deskripsi |
|-------|-----------|------------|-----------|
| nim | VARCHAR(20) | PRIMARY KEY | Nomor Induk Mahasiswa |
| email | VARCHAR(100) | UNIQUE, NOT NULL | Email mahasiswa |
| nama | VARCHAR(100) | NOT NULL | Nama lengkap |
| jurusan | VARCHAR(50) | NOT NULL | Program studi |
| semester | INTEGER | NOT NULL, CHECK (1-14) | Semester aktif |
| ipk | NUMERIC(3,2) | CHECK (0.00-4.00) | Indeks Prestasi Kumulatif |
| tanggal_lahir | DATE | - | Tanggal lahir |
| status | VARCHAR(20) | CHECK (Aktif/Cuti/Alumni/DO) | Status mahasiswa |

### Constraints

1. **Primary Key**: `nim` - Memastikan setiap mahasiswa unik
2. **Unique Constraint**: `email` - Tidak ada email duplikat
3. **Check Constraints**:
   - `semester` harus antara 1-14
   - `ipk` harus antara 0.00-4.00
   - `status` hanya boleh: 'Aktif', 'Cuti', 'Alumni', atau 'DO'

## 🔍 Troubleshooting

### Port Sudah Digunakan

```bash
# Cek proses yang menggunakan port
# Windows
netstat -ano | findstr :22XXX

# Linux/Mac
lsof -i :22XXX

# Kill process atau ganti port di .env
```

### Container Tidak Bisa Start

```bash
# Lihat logs untuk error
docker-compose logs

# Rebuild container
docker-compose down
docker-compose up --build
```

### Tidak Bisa Connect ke PostgreSQL

1. Pastikan container sudah running: `docker-compose ps`
2. Check logs: `docker-compose logs postgres_NAMA`
3. Pastikan port di .env sudah benar
4. Coba restart: `docker-compose restart`

### PgAdmin Tidak Bisa Login

1. Clear browser cache
2. Gunakan Incognito/Private mode
3. Check logs: `docker-compose logs pgadmin_NAMA`
4. Recreate container: `docker-compose down -v && docker-compose up -d`

## 📝 Catatan Penting

1. **File .env tidak boleh di-commit** ke repository karena berisi kredensial
2. Ganti **XXX** dengan 3 digit terakhir NIM
3. Ganti **NAMA** dengan nama Anda di docker-compose.yml
4. Backup data sebelum menjalankan `docker-compose down -v`
5. Init scripts hanya berjalan saat container pertama kali dibuat

## 📚 Referensi

- [Docker Documentation](https://docs.docker.com/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [PgAdmin Documentation](https://www.pgadmin.org/docs/)

## 👤 Author

**Nama**: Danu Trisna Juwana  
**NIM**: 1237050046  
**Kelas**: Kelas A

## 📄 License

Project ini dibuat untuk keperluan UTS Database.
