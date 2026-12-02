-- =====================================================================
-- Инициализация структуры и начальных данных БД Service Desk
-- =====================================================================

-- 1. Пользователи (пароль по умолчанию для всех: secret)
CREATE TABLE IF NOT EXISTS public.users (
    id SERIAL PRIMARY KEY,
    login VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(128) NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    role VARCHAR(20) NOT NULL CHECK (role IN ('администратор', 'мастер', 'сотрудник'))
);

-- 2. Оборудование
CREATE TABLE IF NOT EXISTS public.equipment (
    id SERIAL PRIMARY KEY,
    inventory_number VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    model VARCHAR(100),
    location VARCHAR(150),
    status VARCHAR(40) NOT NULL DEFAULT 'в работе'
        CHECK (status IN ('в работе', 'в ремонте', 'в простое', 'выведено из эксплуатации')),
    commissioning_date DATE NOT NULL,
    work_start_date DATE CHECK (work_start_date IS NULL OR work_start_date <= CURRENT_DATE),
    decommission_date DATE,
    CONSTRAINT equipment_check CHECK (work_start_date IS NULL OR work_start_date >= commissioning_date),
    CONSTRAINT equipment_check1 CHECK (decommission_date IS NULL OR decommission_date > commissioning_date)
);

-- 3. Заявки на обслуживание и ремонт
CREATE TABLE IF NOT EXISTS public.service_requests (
    id SERIAL PRIMARY KEY,
    request_number VARCHAR(20) NOT NULL UNIQUE,
    equipment_id INTEGER NOT NULL REFERENCES public.equipment(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    author_id INTEGER NOT NULL REFERENCES public.users(id),
    assignee_id INTEGER REFERENCES public.users(id),
    description TEXT NOT NULL,
    priority VARCHAR(15) NOT NULL DEFAULT 'средний'
        CHECK (priority IN ('низкий', 'средний', 'высокий', 'критический')),
    status VARCHAR(25) NOT NULL DEFAULT 'создана'
        CHECK (status IN ('создана', 'назначена', 'в работе', 'ожидает материалов', 'выполнена', 'закрыта', 'отменена')),
    created_date DATE NOT NULL DEFAULT CURRENT_DATE,
    planned_start DATE NOT NULL,
    planned_end DATE NOT NULL,
    actual_start DATE,
    actual_end DATE,
    CONSTRAINT service_requests_check CHECK (created_date <= planned_start AND planned_start < planned_end),
    CONSTRAINT service_requests_check1 CHECK (actual_start IS NULL OR actual_start >= created_date),
    CONSTRAINT service_requests_check2 CHECK (actual_end IS NULL OR (actual_start IS NOT NULL AND actual_start < actual_end))
);

CREATE INDEX IF NOT EXISTS ix_requests_equipment ON public.service_requests (equipment_id);
CREATE INDEX IF NOT EXISTS ix_requests_status ON public.service_requests (status);

-- 4. Материалы и запчасти
CREATE TABLE IF NOT EXISTS public.materials (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    unit VARCHAR(20) NOT NULL DEFAULT 'шт.',
    price NUMERIC(12, 2) NOT NULL CHECK (price >= 0),
    stock_qty NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (stock_qty >= 0)
);

-- 5. Расход материалов по заявкам
CREATE TABLE IF NOT EXISTS public.request_materials (
    id SERIAL PRIMARY KEY,
    request_id INTEGER NOT NULL REFERENCES public.service_requests(id) ON UPDATE CASCADE ON DELETE CASCADE,
    material_id INTEGER NOT NULL REFERENCES public.materials(id) ON DELETE RESTRICT,
    qty NUMERIC(10, 2) NOT NULL CHECK (qty > 0)
);

-- 6. График планового технического обслуживания (ТО)
CREATE TABLE IF NOT EXISTS public.maintenance_schedule (
    id SERIAL PRIMARY KEY,
    equipment_id INTEGER NOT NULL REFERENCES public.equipment(id) ON DELETE RESTRICT,
    planned_date DATE NOT NULL,
    description VARCHAR(300) NOT NULL,
    performed BOOLEAN NOT NULL DEFAULT FALSE,
    performed_date DATE,
    performer_id INTEGER REFERENCES public.users(id),
    CONSTRAINT maintenance_schedule_check CHECK (performed_date IS NULL OR performed_date >= planned_date)
);

CREATE INDEX IF NOT EXISTS ix_maintenance_equipment ON public.maintenance_schedule (equipment_id);

-- =====================================================================
-- Начальные данные
-- =====================================================================

INSERT INTO public.users (id, login, password_hash, full_name, email, phone, role) VALUES
    (1, 'admin', '73c184dc3870e9a5ef3d4dfd852cde6907aec36d8963a3e649926a04f950271e', 'Иванов Иван Иванович', 'admin@company.ru', '+79001112233', 'администратор'),
    (2, 'master', '73c184dc3870e9a5ef3d4dfd852cde6907aec36d8963a3e649926a04f950271e', 'Петров Пётр Петрович', 'master@company.ru', '+79002223344', 'мастер'),
    (3, 'user', '73c184dc3870e9a5ef3d4dfd852cde6907aec36d8963a3e649926a04f950271e', 'Сидорова Анна Сергеевна', 'user@company.ru', '+79003334455', 'сотрудник')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.equipment (id, inventory_number, name, model, location, status, commissioning_date, work_start_date, decommission_date) VALUES
    (1, 'INV-001', 'Токарный станок с ЧПУ', 'HAAS ST-10', 'Цех №1, участок А', 'в работе', '2022-03-15', '2022-03-20', NULL),
    (2, 'INV-002', 'Фрезерный обрабатывающий центр', 'DMG MORI CMX 600', 'Цех №1, участок Б', 'в ремонте', '2021-06-10', '2021-06-15', NULL),
    (3, 'INV-003', 'Компрессор винтовой', 'Atlas Copco GA15', 'Компрессорная №2', 'в простое', '2020-11-01', '2020-11-05', NULL),
    (4, 'INV-004', 'Сварочный полуавтомат', 'Kemppi FastMig M', 'Цех №2, пост 4', 'в работе', '2023-01-12', '2023-01-15', NULL),
    (5, 'INV-005', 'Сверлильный станок', '2Н135', 'Склад списания', 'выведено из эксплуатации', '2010-05-10', '2010-05-12', '2025-12-01')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.materials (id, name, unit, price, stock_qty) VALUES
    (1, 'Подшипник радиально-упорный 7208', 'шт.', 3200.00, 12.00),
    (2, 'Масло компрессорное VDL 46', 'л', 650.00, 50.00),
    (3, 'Фильтр воздушный GA15', 'шт.', 4800.00, 4.00),
    (4, 'Ролик подающий 1.0-1.2 мм', 'шт.', 1900.00, 6.00),
    (5, 'СОЖ концентрат Универсал', 'л', 420.00, 80.00)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.service_requests (id, request_number, equipment_id, author_id, assignee_id, description, priority, status, created_date, planned_start, planned_end, actual_start, actual_end) VALUES
    (1, 'REQ-2026-001', 2, 3, 2, 'Посторонний шум в шпинделе при высоких оборотах, замена подшипников', 'высокий', 'в работе', '2026-11-19', '2026-11-19', '2026-11-22', '2026-11-19', NULL),
    (2, 'REQ-2026-002', 3, 3, NULL, 'Падение давления на выходе ниже 6 бар, утечка в магистрали', 'критический', 'создана', '2026-11-19', '2026-11-20', '2026-11-21', NULL, NULL),
    (3, 'REQ-2026-003', 1, 2, 2, 'Плановая замена СОЖ и калибровка резцедержателя', 'низкий', 'назначена', '2026-11-19', '2026-11-21', '2026-11-23', NULL, NULL),
    (4, 'REQ-2026-004', 4, 3, 2, 'Замена подающего ролика проволоки', 'средний', 'ожидает материалов', '2026-11-19', '2026-11-20', '2026-11-24', NULL, NULL),
    (5, 'Z-2026-0005', 5, 1, NULL, 'Поменять слесарю сверла,срочно! Без них не хочет работать', 'критический', 'создана', '2026-11-20', '2026-11-20', '2026-11-22', NULL, NULL),
    (6, 'Z-2026-0006', 1, 1, NULL, 'TestCase1', 'низкий', 'создана', '2026-11-20', '2026-11-20', '2026-11-21', NULL, NULL),
    (7, 'Z-2026-0007', 5, 1, NULL, 'Сверлильный станок', 'высокий', 'создана', '2026-12-02', '2026-12-03', '2026-12-24', NULL, NULL),
    (8, 'Z-2026-0008', 4, 1, NULL, 'mobile_test_inv-004', 'критический', 'создана', '2026-12-02', '2026-12-22', '2026-12-30', NULL, NULL),
    (9, 'Z-2026-0009', 5, 1, NULL, 'test_mobile-005', 'средний', 'создана', '2026-12-02', '2026-12-10', '2026-12-17', NULL, NULL),
    (10, 'Z-2026-0010', 1, 1, NULL, 'test_mobile_001', 'средний', 'создана', '2026-12-02', '2026-12-02', '2026-12-03', NULL, NULL),
    (11, 'Z-2026-0011', 3, 1, NULL, 'test_web_003', 'высокий', 'создана', '2026-12-02', '2026-12-08', '2026-12-10', NULL, NULL),
    (12, 'Z-2026-0012', 2, 1, NULL, 'test_desktop_002', 'низкий', 'создана', '2026-12-02', '2027-01-02', '2027-01-04', NULL, NULL),
    (13, 'Z-2026-0013', 4, 1, NULL, 'test_web_004', 'низкий', 'создана', '2026-12-02', '2026-12-08', '2026-12-10', NULL, NULL),
    (14, 'Z-2026-0014', 5, 1, NULL, 'test_web_005', 'низкий', 'создана', '2026-12-02', '2026-12-08', '2026-12-10', NULL, NULL),
    (15, 'Z-2026-0015', 5, 1, NULL, 'tes_web_005', 'средний', 'создана', '2026-12-02', '2026-12-08', '2026-12-24', NULL, NULL),
    (16, 'Z-2026-0016', 1, 1, NULL, 'test_desktop_001', 'средний', 'создана', '2026-12-02', '2026-12-02', '2026-12-03', NULL, NULL)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.request_materials (id, request_id, material_id, qty) VALUES
    (1, 1, 1, 2.00),
    (2, 3, 5, 15.00),
    (3, 4, 4, 1.00)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.maintenance_schedule (id, equipment_id, planned_date, description, performed, performed_date, performer_id) VALUES
    (1, 1, '2026-11-29', 'Ежеквартальное ТО: проверка направляющих и уровня масла', TRUE, '2026-12-02', 1),
    (2, 2, '2026-11-04', 'Замена воздушных фильтров и проверка гидравлики', TRUE, '2026-11-05', 2),
    (3, 3, '2026-11-24', 'Замена масляного сепаратора и приводного ремня', TRUE, '2026-12-02', 1),
    (4, 4, '2026-12-09', 'Проверка изоляции кабелей и чистка блока охлаждения', FALSE, NULL, NULL)
ON CONFLICT (id) DO NOTHING;

-- Синхронизация счётчиков автоинкремента (SERIAL)
SELECT setval('public.users_id_seq', COALESCE((SELECT MAX(id) FROM public.users), 1));
SELECT setval('public.equipment_id_seq', COALESCE((SELECT MAX(id) FROM public.equipment), 1));
SELECT setval('public.materials_id_seq', COALESCE((SELECT MAX(id) FROM public.materials), 1));
SELECT setval('public.service_requests_id_seq', COALESCE((SELECT MAX(id) FROM public.service_requests), 1));
SELECT setval('public.request_materials_id_seq', COALESCE((SELECT MAX(id) FROM public.request_materials), 1));
SELECT setval('public.maintenance_schedule_id_seq', COALESCE((SELECT MAX(id) FROM public.maintenance_schedule), 1));