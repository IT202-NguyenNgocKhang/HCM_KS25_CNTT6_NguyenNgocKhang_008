CREATE DATABASE HCM_KS25_CNTT6_NguyenNgocKhang_008;
USE HCM_KS25_CNTT6_NguyenNgocKhang_008;

/* Phần 1 */
-- Tạo bảng 
CREATE TABLE Guests (
	guest_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE RoomTypes (
	type_id VARCHAR(5) PRIMARY KEY NOT NULL,
    type_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Rooms (
	room_id VARCHAR(5) PRIMARY KEY NOT NULL,
    room_name VARCHAR(100) NOT NULL UNIQUE,
    type_id VARCHAR(5) NOT NULL,
    price_per_night DECIMAL(10,2) NOT NULL,
    capacity INT NOT NULL,
    CONSTRAINT fk_type_id FOREIGN KEY (type_id) REFERENCES RoomTypes(type_id)
);

CREATE TABLE Reservations (
	reservation_id INT PRIMARY KEY NOT NULL,
    guest_id VARCHAR(5) NOT NULL,
    room_id VARCHAR(5) NOT NULL,
    `status` VARCHAR(20) NOT NULL,
    check_in_date DATE NOT NULL,
    CONSTRAINT fk_guest_id FOREIGN KEY (guest_id) REFERENCES Guests(guest_id),
    CONSTRAINT fk_room_id FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

-- Thêm dữ liệu 
INSERT INTO Guests VALUES
('G01', 'Lê Văn Tám', 'tam.lv@gamil.com', '0901111111'),
('G02', 'Bùi Thị Lan', 'lan.bt@gamil.com', '0902222222'),
('G03', 'Đỗ Hữu Trọng', 'trong.dh@gamil.com', '0903333333'),
('G04', 'Lý Thanh Hà', 'ha.lt@gamil.com', '0904444444'),
('G05', 'Trương Vĩnh Ký', 'ky.tv@gamil.com', '0905555555');

INSERT INTO RoomTypes VALUES
('T01', 'Standard'),
('T02', 'Superior'),
('T03', 'Deluxe'),
('T04', 'Suite');

INSERT INTO Rooms VALUES
('R01', 'Phòng 101', 'T01', 500000, 2),
('R02', 'Phòng 102', 'T01', 500000, 2),
('R03', 'Phòng 201', 'T02', 800000, 2),
('R04', 'Phòng 301', 'T03', 1200000, 3),
('R05', 'Phòng 401', 'T04', 2500000, 4);

INSERT INTO Reservations VALUES
(1, 'G01', 'R01', 'Booked', '2025-10-01'),
(2, 'G02', 'R03', 'Checked_in', '2025-10-02'),
(3, 'G01', 'R02', 'Checked_in', '2025-10-03'),
(4, 'G04', 'R05', 'Cancelled', '2025-10-04'),
(5, 'G05', 'R01', 'Booked', '2025-10-05');

-- Cập nhật 
SET SQL_SAFE_UPDATES = 0;
UPDATE Rooms
SET capacity = capacity + 2
WHERE room_id = 'R05';

UPDATE Rooms
SET price_per_night = price_per_night * 1.05
WHERE room_id = 'R05';

UPDATE Guests
SET phone = '09999999999'
WHERE guest_id = 'G03';

-- Xóa dữ liệu (không xóa cấu trúc) 
DELETE FROM Reservations 
WHERE `status` = 'Cancelled' AND DATE(check_in_date) < '2025-10-03';

/* Phần 2 */
-- Truy vấn cơ bản  
SELECT room_id, room_name, price_per_night
FROM Rooms
WHERE price_per_night BETWEEN 800000 AND 2000000 AND capacity > 2;

SELECT full_name, email
FROM Guests
WHERE full_name LIKE 'Lê%';

SELECT reservation_id, guest_id, check_in_date
FROM Reservations
ORDER BY check_in_date DESC;

SELECT *
FROM Rooms
ORDER BY price_per_night DESC
LIMIT 3;

SELECT room_name, capacity
FROM Rooms
LIMIT 2
OFFSET 2;

/* Phần 3 */
-- Truy vấn nâng cao 
SELECT rs.reservation_id, g.full_name, r.room_name, rs.check_in_date
FROM Reservations rs, Guests g, Rooms r
WHERE (g.guest_id = rs.guest_id AND r.room_id = rs.room_id) AND rs.`status` = 'Booked';

SELECT type_name, room_name
FROM Roomtypes rt
INNER JOIN Rooms r ON rt.type_id = r.type_id;

SELECT rs.`status`, COUNT(r.room_id) AS Total_Reservations
FROM Reservations rs
INNER JOIN Rooms r ON rs.room_id = r.room_id
GROUP BY rs.`status`;

SELECT g.full_name, COUNT(rs.guest_id) AS count
FROM Guests g
INNER JOIN Reservations rs ON rs.guest_id = g.guest_id
GROUP BY g.full_name
HAVING COUNT(rs.guest_id) >= 2;

SELECT r.room_id, r.room_name, r.price_per_night
FROM Rooms r
WHERE r.price_per_night < (SELECT AVG(price_per_night) FROM Rooms);

SELECT g.full_name, g.phone
FROM Guests g
WHERE g.guest_id IN (
	SELECT rs.guest_id
    FROM Reservations rs
    WHERE rs.room_id IN (
		SELECT r.room_id
        FROM Rooms r
        WHERE room_name = 'Phòng 101'
    )
);