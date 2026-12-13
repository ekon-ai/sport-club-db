-- Включаем поддержку внешних ключей (рекомендуется для SQLite)
PRAGMA foreign_keys = ON;

-- ==========================================
-- 1. СОЗДАНИЕ ТАБЛИЦ (DDL)
-- ==========================================

-- Таблица участников
CREATE TABLE members (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    phone TEXT NOT NULL UNIQUE,
    -- ИСПРАВЛЕНО: статическая дата вместо date('now') для обхода ошибки недетерминированности.
    -- '2012-12-31' гарантирует, что участнику будет минимум 14 лет в 2026 году.
    birth_date DATE NOT NULL CHECK (birth_date <= '2012-12-31'),
    registration_date DATE NOT NULL DEFAULT (date('now'))
);

-- Таблица тренеров
CREATE TABLE trainers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    specialization TEXT NOT NULL,
    hire_date DATE NOT NULL DEFAULT (date('now'))
);

-- Таблица занятий (расписание)
CREATE TABLE classes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    trainer_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    max_capacity INTEGER NOT NULL CHECK (max_capacity > 0), -- Проверка: вместимость > 0
    class_date DATE NOT NULL,
    start_time TEXT NOT NULL, -- Формат 'HH:MM'
    end_time TEXT NOT NULL,   -- Формат 'HH:MM'
    FOREIGN KEY (trainer_id) REFERENCES trainers(id) ON DELETE RESTRICT
);

-- Таблица записей на занятия
CREATE TABLE bookings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,
    booking_date DATE NOT NULL DEFAULT (date('now')),
    status TEXT NOT NULL DEFAULT 'confirmed' CHECK (status IN ('confirmed', 'cancelled')),
    FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE,
    FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

-- Таблица оплат (абонементов)
CREATE TABLE payments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id INTEGER NOT NULL,
    subscription_type TEXT NOT NULL CHECK (subscription_type IN ('single', 'month', 'year')),
    amount REAL NOT NULL CHECK (amount > 0),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    payment_date DATE NOT NULL DEFAULT (date('now')),
    FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE CASCADE
);

-- Индексы для ускорения частых запросов
CREATE INDEX idx_bookings_member_id ON bookings(member_id);
CREATE INDEX idx_bookings_class_id ON bookings(class_id);
CREATE INDEX idx_classes_class_date ON classes(class_date);
CREATE INDEX idx_payments_end_date ON payments(end_date);