-- ============================================
-- ПРОВЕРОЧНЫЕ ЗАПРОСЫ ДЛЯ БД "СПОРТИВНЫЙ КЛУБ"
-- Текущая дата: 13 декабря 2026
-- ============================================

-- 1. Кто сейчас имеет активный абонемент (на 13 декабря 2026)
SELECT m.first_name, m.last_name, p.subscription_type, p.end_date
FROM members m
JOIN payments p ON m.id = p.member_id
WHERE p.end_date >= '2026-12-13'
ORDER BY p.end_date ASC;

-- 2. Сколько людей записано на занятия по датам
SELECT c.class_date, COUNT(b.id) AS total_bookings
FROM classes c
LEFT JOIN bookings b ON c.id = b.class_id AND b.status = 'confirmed'
GROUP BY c.class_date
ORDER BY c.class_date;

-- 3. Список тренеров и какие у них классы
SELECT t.first_name || ' ' || t.last_name AS trainer_name, 
       t.specialization, 
       c.name AS class_name, 
       c.class_date, 
       c.start_time
FROM trainers t
JOIN classes c ON t.id = c.trainer_id
ORDER BY c.class_date, c.start_time;

-- 4. Участники, которые давно не посещали клуб (нет записей за последние 30 дней)
SELECT m.first_name, m.last_name, m.email
FROM members m
WHERE m.id NOT IN (
    SELECT member_id 
    FROM bookings 
    WHERE booking_date >= date('2026-12-13', '-30 days') AND status = 'confirmed'
)
AND m.id IN (SELECT member_id FROM payments);

-- 5. Топ-3 самых популярных занятий (по количеству подтвержденных записей)
SELECT c.name AS class_name, COUNT(b.id) AS visits_count
FROM classes c
JOIN bookings b ON c.id = b.class_id
WHERE b.status = 'confirmed'
GROUP BY c.id
ORDER BY visits_count DESC
LIMIT 3;

-- 6. Сколько клуб заработал по видам абонементов
SELECT subscription_type, 
       COUNT(id) AS tickets_sold, 
       SUM(amount) AS total_revenue
FROM payments
GROUP BY subscription_type
ORDER BY total_revenue DESC;

-- 7. Конфликты в расписании (пересечение занятий у одного человека)
SELECT 
    m.first_name || ' ' || m.last_name AS member_name,
    c1.name AS class_1, c1.start_time || ' - ' || c1.end_time AS time_1,
    c2.name AS class_2, c2.start_time || ' - ' || c2.end_time AS time_2,
    c1.class_date
FROM bookings b1
JOIN bookings b2 ON b1.member_id = b2.member_id AND b1.id < b2.id
JOIN classes c1 ON b1.class_id = c1.id
JOIN classes c2 ON b2.class_id = c2.id
JOIN members m ON b1.member_id = m.id
WHERE c1.class_date = c2.class_date 
  AND b1.status = 'confirmed' AND b2.status = 'confirmed'
  AND c1.start_time < c2.end_time 
  AND c2.start_time < c1.end_time;

-- 8. Дополнительный запрос: Загрузка тренеров и средний чек на их занятиях
SELECT 
    t.first_name || ' ' || t.last_name AS trainer,
    COUNT(DISTINCT c.id) AS total_classes,
    COUNT(DISTINCT b.id) AS total_students,
    ROUND(CAST(COUNT(DISTINCT b.id) AS REAL) / COUNT(DISTINCT c.id), 2) AS avg_students_per_class
FROM trainers t
LEFT JOIN classes c ON t.id = c.trainer_id
LEFT JOIN bookings b ON c.id = b.class_id AND b.status = 'confirmed'
GROUP BY t.id
ORDER BY total_students DESC;