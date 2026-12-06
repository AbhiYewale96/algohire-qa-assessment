-- ==========================================
-- PART 5: SQL DATA VERIFICATION (PostgreSQL)
-- DB Fiddle Link: https://dbfiddle.uk/rKtf3-jC
-- ==========================================

-- SETUP: Creates the booking schema (rooms, guests, bookings, payments, messages) and inserts the provided sample data.
CREATE TABLE rooms (id INT PRIMARY KEY, room_number TEXT, room_type TEXT, beds INT, price_per_night INT, accessible BOOLEAN);
CREATE TABLE guests (id INT PRIMARY KEY, firstname TEXT, lastname TEXT, email TEXT, phone TEXT, created_at DATE);
CREATE TABLE bookings (id INT PRIMARY KEY, room_id INT, guest_id INT, checkin DATE, checkout DATE, totalprice INT, depositpaid BOOLEAN, status TEXT, created_at TIMESTAMP);
CREATE TABLE payments (id INT PRIMARY KEY, booking_id INT, amount INT, kind TEXT, status TEXT, paid_at TIMESTAMP);
CREATE TABLE messages (id INT PRIMARY KEY, guest_id INT, subject TEXT, created_at TIMESTAMP, is_read BOOLEAN);

INSERT INTO rooms VALUES
(1, '101', 'Single', 1, 2500, FALSE),
(2, '102', 'Double', 2, 4000, TRUE),
(3, '103', 'Twin', 2, 3800, FALSE),
(4, '201', 'Family', 4, 6500, TRUE),
(5, '202', 'Suite', 2, NULL, FALSE),
(6, '101', 'Double', 2, 4000, FALSE),
(7, '203', 'Single', 1, 0, FALSE);

INSERT INTO guests VALUES
(1, 'Rahul', 'Verma', 'rahul.verma@example.com', '9800000001', '2026-01-04'),
(2, 'Meera', 'Nair', 'meera.nair@example.com', '9800000002', '2026-01-09'),
(3, 'Arjun', 'Mehta', 'arjun.mehta@example.com', NULL, '2026-01-15'),
(4, 'Rahul', 'Verma', 'Rahul.Verma@example.com', '9800000001', '2026-01-20'),
(5, 'Fatima', 'Khan', 'fatima.khanexample.com', '9800000005', '2026-02-01'),
(6, 'Daniel', 'Joseph', 'daniel.joseph@example.com', '9800000006', '2026-02-11'),
(7, 'Priya', 'Iyer', 'priya.iyer@example.com', '9800000007', '2026-02-14'),
(8, 'Sameer', 'Ali', 'sameer.ali@example.com', '9800000008', '2026-02-25');

INSERT INTO bookings VALUES
(1, 1, 1, '2026-03-10', '2026-03-14', 10000, TRUE, 'confirmed', '2026-02-01 10:00'),
(2, 1, 2, '2026-03-12', '2026-03-15', 7500, TRUE, 'confirmed', '2026-02-03 11:30'),
(3, 2, 3, '2026-03-05', '2026-03-03', 8000, FALSE, 'confirmed', '2026-02-04 09:15'),
(4, 3, 4, '2026-03-20', '2026-03-20', 3800, FALSE, 'confirmed', '2026-02-06 16:00'),
(5, 4, 6, '2026-02-10', '2026-02-13', 19500, TRUE, 'confirmed', '2026-02-20 12:00'),
(6, 9, 7, '2026-03-08', '2026-03-09', 2500, TRUE, 'confirmed', '2026-02-15 08:45'),
(7, 2, 42, '2026-03-18', '2026-03-21', 12000, TRUE, 'confirmed', '2026-02-16 14:20'),
(8, 4, 2, '2026-03-25', '2026-03-28', 21000, TRUE, 'Confirmed', '2026-02-18 19:05'),
(9, 3, 8, '2026-03-12', '2026-03-14', 7600, TRUE, 'cancelled', '2026-02-22 07:40'),
(10, 2, 1, '2026-04-02', '2026-04-04', 8000, FALSE, 'confirmed', '2026-02-26 21:10'),
(11, 6, 6, '2026-03-12', '2026-03-13', 4000, TRUE, 'confirmed', '2026-02-27 10:00');

INSERT INTO payments VALUES
(1, 1, 10000, 'charge', 'captured', '2026-02-01 10:02'),
(2, 2, 7500, 'charge', 'captured', '2026-02-03 11:31'),
(3, 2, 7500, 'charge', 'captured', '2026-02-03 11:31'),
(4, 5, 19500, 'charge', 'captured', '2026-02-20 12:01'),
(5, 8, 25000, 'charge', 'captured', '2026-02-18 19:06'),
(6, 9, 7600, 'charge', 'captured', '2026-02-22 07:41'),
(7, 15, 4000, 'charge', 'captured', '2026-02-24 13:00'),
(8, 11, 4000, 'charge', 'failed', '2026-02-27 10:01'),
(9, 6, 2500, 'charge', 'captured', '2026-02-15 08:40');

INSERT INTO messages VALUES
(1, 2, 'Late check-in', '2026-02-03 12:00', TRUE),
(2, 1, 'Parking', '2026-02-02 09:00', FALSE),
(3, 99, 'Refund request', '2026-02-23 18:30', FALSE),
(4, 8, 'Cancellation', '2026-02-22 07:45', TRUE);

-- ==========================================
-- 1. REQUIRED QUERIES
-- ==========================================

-- Q1: Lists every room with its confirmed booking count and total booked value, showing 0 for rooms with none.
SELECT 
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_bookings,
    COALESCE(SUM(b.totalprice), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b 
    ON r.id = b.room_id AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q2: Finds guests with more than one booking using GROUP BY and HAVING.
SELECT 
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    g.email,
    COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON g.id = b.guest_id
GROUP BY g.id, g.firstname, g.lastname, g.email
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC;

-- Q3: Finds rooms free for every night from 2026-03-12 to the morning of 2026-03-14, allowing same-day checkout.
SELECT r.id, r.room_number, r.room_type, r.price_per_night
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Q4: Calculates valid nights booked per room in March 2026, clamping dates to March and excluding invalid checkout <= checkin rows.
SELECT 
    r.id AS room_id,
    r.room_number,
    r.room_type,
    COALESCE(SUM(
        CASE 
            WHEN b.checkout > b.checkin 
                 AND b.checkin < DATE '2026-04-01' 
                 AND b.checkout > DATE '2026-03-01'
            THEN LEAST(b.checkout, DATE '2026-04-01') - GREATEST(b.checkin, DATE '2026-03-01')
            ELSE 0 
        END
    ), 0) AS march_nights_booked
FROM rooms r
LEFT JOIN bookings b 
    ON r.id = b.room_id AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- ==========================================
-- 2. DATA AUDIT QUERIES
-- ==========================================

-- AUDIT 1: Detects duplicate room numbers and invalid room prices (NULL or <= 0).
SELECT * FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0
   OR room_number IN (SELECT room_number FROM rooms GROUP BY room_number HAVING COUNT(*) > 1);

-- AUDIT 2: Detects duplicate guests by case-insensitive email, malformed email formats, and missing phone numbers.
SELECT * FROM guests
WHERE LOWER(email) IN (SELECT LOWER(email) FROM guests GROUP BY LOWER(email) HAVING COUNT(*) > 1)
   OR email NOT LIKE '%@%.%'
   OR phone IS NULL;

-- AUDIT 3: Detects overlapping (double-booked) confirmed bookings on the same room.
SELECT b1.id AS booking_1, b2.id AS booking_2, b1.room_id,
       b1.checkin AS b1_in, b1.checkout AS b1_out,
       b2.checkin AS b2_in, b2.checkout AS b2_out
FROM bookings b1
JOIN bookings b2 ON b1.room_id = b2.room_id AND b1.id < b2.id
WHERE LOWER(b1.status) = 'confirmed' AND LOWER(b2.status) = 'confirmed'
  AND b1.checkin < b2.checkout AND b2.checkin < b1.checkout;

-- AUDIT 4: Detects invalid booking dates where checkout <= checkin or booking was created after checkin.
SELECT id, room_id, checkin, checkout, created_at
FROM bookings
WHERE checkout <= checkin OR created_at::date > checkin;

-- AUDIT 5: Detects orphan records with broken foreign key references across bookings, payments, and messages.
SELECT 'booking_orphan_room' AS issue, id AS record_id, room_id AS invalid_ref
FROM bookings WHERE room_id NOT IN (SELECT id FROM rooms)
UNION ALL
SELECT 'booking_orphan_guest', id, guest_id
FROM bookings WHERE guest_id NOT IN (SELECT id FROM guests)
UNION ALL
SELECT 'payment_orphan_booking', id, booking_id
FROM payments WHERE booking_id NOT IN (SELECT id FROM bookings)
UNION ALL
SELECT 'message_orphan_guest', id, guest_id
FROM messages WHERE guest_id NOT IN (SELECT id FROM guests);

-- AUDIT 6: Detects inconsistent status casing and totalprice mismatches against room rate multiplied by nights.
SELECT b.id, b.status, b.totalprice,
       (b.checkout - b.checkin) * r.price_per_night AS expected_price
FROM bookings b
JOIN rooms r ON b.room_id = r.id
WHERE b.status <> LOWER(b.status)
   OR (b.checkout > b.checkin AND b.totalprice <> (b.checkout - b.checkin) * r.price_per_night);

-- AUDIT 7: Detects payment anomalies including duplicate charges, overpayments, failed deposits, unrefunded cancellations, and payments timestamped before booking creation.
SELECT 'duplicate_charge' AS issue, booking_id, COUNT(*) AS details
FROM payments WHERE status = 'captured' GROUP BY booking_id, amount, paid_at HAVING COUNT(*) > 1
UNION ALL
SELECT 'overpayment', p.booking_id, p.amount - b.totalprice
FROM payments p JOIN bookings b ON p.booking_id = b.id
WHERE p.status = 'captured' AND p.amount > b.totalprice
UNION ALL
SELECT 'failed_payment_but_deposit_true', b.id, p.amount
FROM bookings b JOIN payments p ON b.id = p.booking_id
WHERE b.depositpaid = TRUE AND p.status = 'failed'
UNION ALL
SELECT 'cancelled_booking_captured_no_refund', b.id, p.amount
FROM bookings b JOIN payments p ON b.id = p.booking_id
WHERE LOWER(b.status) = 'cancelled' AND p.status = 'captured'
UNION ALL
SELECT 'paid_before_booking_created', b.id, EXTRACT(EPOCH FROM (b.created_at - p.paid_at))::INT
FROM bookings b JOIN payments p ON b.id = p.booking_id
WHERE p.paid_at < b.created_at;