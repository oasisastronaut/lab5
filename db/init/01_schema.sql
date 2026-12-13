SET NAMES utf8mb4;
USE demo;

CREATE TABLE trainers (
    id_trainer     INT AUTO_INCREMENT PRIMARY KEY,
    last_name      VARCHAR(50)  NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    phone          VARCHAR(20)  NOT NULL UNIQUE,
    specialization VARCHAR(100),
    hire_date      DATE         NOT NULL,
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE halls (
    id_hall     INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE,
    capacity    INT         NOT NULL,
    floor       INT         NOT NULL DEFAULT 1,
    description TEXT,
    CONSTRAINT chk_halls_capacity CHECK (capacity > 0)
);

CREATE TABLE clients (
    id_client         INT AUTO_INCREMENT PRIMARY KEY,
    last_name         VARCHAR(50)  NOT NULL,
    first_name        VARCHAR(50)  NOT NULL,
    phone             VARCHAR(20)  NOT NULL UNIQUE,
    email             VARCHAR(100) UNIQUE,
    date_of_birth     DATE,
    registration_date DATE         NOT NULL DEFAULT (CURRENT_DATE),
    status            VARCHAR(20)  NOT NULL DEFAULT 'активний',
    CONSTRAINT chk_clients_status CHECK (status IN ('активний', 'заблокований'))
);

CREATE TABLE membership_types (
    id_type       INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(50)    NOT NULL UNIQUE,
    duration_days INT            NOT NULL,
    price         DECIMAL(10,2)  NOT NULL,
    description   TEXT,
    is_active     BOOLEAN        NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_types_duration CHECK (duration_days > 0),
    CONSTRAINT chk_types_price    CHECK (price > 0)
);

CREATE TABLE memberships (
    id_membership INT AUTO_INCREMENT PRIMARY KEY,
    id_client     INT         NOT NULL,
    id_type       INT         NOT NULL,
    start_date    DATE        NOT NULL,
    end_date      DATE        NOT NULL,
    status        VARCHAR(20) NOT NULL DEFAULT 'активний',
    CONSTRAINT fk_memberships_client FOREIGN KEY (id_client) REFERENCES clients(id_client),
    CONSTRAINT fk_memberships_type   FOREIGN KEY (id_type)   REFERENCES membership_types(id_type),
    CONSTRAINT chk_memberships_dates  CHECK (end_date >= start_date),
    CONSTRAINT chk_memberships_status CHECK (status IN ('активний', 'завершений', 'заморожений'))
);

CREATE TABLE classes (
    id_class         INT AUTO_INCREMENT PRIMARY KEY,
    id_trainer       INT          NOT NULL,
    id_hall          INT          NOT NULL,
    name             VARCHAR(100) NOT NULL,
    start_time       DATETIME     NOT NULL,
    duration_minutes INT          NOT NULL,
    max_participants INT          NOT NULL,
    status           VARCHAR(20)  NOT NULL DEFAULT 'заплановано',
    CONSTRAINT fk_classes_trainer FOREIGN KEY (id_trainer) REFERENCES trainers(id_trainer),
    CONSTRAINT fk_classes_hall    FOREIGN KEY (id_hall)    REFERENCES halls(id_hall),
    CONSTRAINT chk_classes_duration CHECK (duration_minutes > 0),
    CONSTRAINT chk_classes_max      CHECK (max_participants > 0),
    CONSTRAINT chk_classes_status   CHECK (status IN ('заплановано', 'проведено', 'скасовано'))
);

CREATE TABLE enrollments (
    id_enrollment   INT AUTO_INCREMENT PRIMARY KEY,
    id_client       INT         NOT NULL,
    id_class        INT         NOT NULL,
    enrollment_date DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status          VARCHAR(20) NOT NULL DEFAULT 'записаний',
    CONSTRAINT fk_enrollments_client FOREIGN KEY (id_client) REFERENCES clients(id_client),
    CONSTRAINT fk_enrollments_class  FOREIGN KEY (id_class)  REFERENCES classes(id_class),
    CONSTRAINT uq_enrollments_client_class UNIQUE (id_client, id_class),
    CONSTRAINT chk_enrollments_status CHECK (status IN ('записаний', 'відвідав', 'не прийшов', 'скасовано'))
);

CREATE TABLE visits (
    id_visit    INT AUTO_INCREMENT PRIMARY KEY,
    id_client   INT         NOT NULL,
    id_class    INT         NULL,
    visit_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    entry_type  VARCHAR(20) NOT NULL,
    CONSTRAINT fk_visits_client FOREIGN KEY (id_client) REFERENCES clients(id_client),
    CONSTRAINT fk_visits_class  FOREIGN KEY (id_class)  REFERENCES classes(id_class),
    CONSTRAINT chk_visits_entry CHECK (
        (entry_type = 'заняття'     AND id_class IS NOT NULL) OR
        (entry_type = 'самостійний' AND id_class IS NULL)
    )
);

CREATE TABLE payments (
    id_payment     INT AUTO_INCREMENT PRIMARY KEY,
    id_client      INT           NOT NULL,
    id_membership  INT           NULL,
    amount         DECIMAL(10,2) NOT NULL,
    payment_date   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(30)   NOT NULL,
    status         VARCHAR(20)   NOT NULL DEFAULT 'оплачено',
    CONSTRAINT fk_payments_client     FOREIGN KEY (id_client)     REFERENCES clients(id_client),
    CONSTRAINT fk_payments_membership FOREIGN KEY (id_membership) REFERENCES memberships(id_membership),
    CONSTRAINT chk_payments_amount CHECK (amount > 0),
    CONSTRAINT chk_payments_method CHECK (payment_method IN ('готівка', 'карта', 'онлайн')),
    CONSTRAINT chk_payments_status CHECK (status IN ('оплачено', 'очікує', 'повернено'))
);

CREATE INDEX idx_memberships_client ON memberships(id_client);
CREATE INDEX idx_classes_start      ON classes(start_time);
CREATE INDEX idx_visits_client      ON visits(id_client);
CREATE INDEX idx_payments_client    ON payments(id_client);
