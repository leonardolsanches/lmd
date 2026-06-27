CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

--------------------------------------------------------
-- PAÍSES
--------------------------------------------------------

CREATE TABLE country
(
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(120) NOT NULL,
    iso2            CHAR(2),
    iso3            CHAR(3)
);

--------------------------------------------------------
-- CONSULADOS
--------------------------------------------------------

CREATE TABLE consulate
(
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    country_id      INTEGER REFERENCES country(id),

    name            VARCHAR(200),

    city            VARCHAR(120),

    state           VARCHAR(80),

    email           VARCHAR(250),

    phone           VARCHAR(50),

    website         TEXT,

    observations    TEXT
);

--------------------------------------------------------
-- FAMÍLIAS
--------------------------------------------------------

CREATE TABLE family
(
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    surname         VARCHAR(200),

    notes           TEXT,

    created_at      TIMESTAMP DEFAULT now()
);

--------------------------------------------------------
-- PESSOAS
--------------------------------------------------------

CREATE TABLE person
(
    id                      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    family_id               UUID REFERENCES family(id),

    first_name              VARCHAR(150),

    middle_name             VARCHAR(150),

    last_name1              VARCHAR(150),

    last_name2              VARCHAR(150),

    gender                  VARCHAR(10),

    birth_date              DATE,

    death_date              DATE,

    birth_country           INTEGER REFERENCES country(id),

    birth_state             VARCHAR(100),

    birth_city              VARCHAR(150),

    birth_parish            VARCHAR(150),

    nationality_origin      VARCHAR(100),

    current_nationality     VARCHAR(100),

    observations            TEXT,

    created_at              TIMESTAMP DEFAULT now()
);

--------------------------------------------------------
-- RELACIONAMENTOS
--------------------------------------------------------

CREATE TABLE person_relationship
(
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    person_id       UUID REFERENCES person(id),

    related_id      UUID REFERENCES person(id),

    relation        VARCHAR(50)
);

--------------------------------------------------------
-- TIPOS DE DOCUMENTO
--------------------------------------------------------

CREATE TABLE document_type
(
    id              SERIAL PRIMARY KEY,

    description     VARCHAR(200),

    mandatory       BOOLEAN DEFAULT FALSE
);

--------------------------------------------------------
-- DOCUMENTOS
--------------------------------------------------------

CREATE TABLE document
(
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    person_id           UUID REFERENCES person(id),

    type_id             INTEGER REFERENCES document_type(id),

    title               VARCHAR(300),

    description         TEXT,

    language            VARCHAR(50),

    issue_date          DATE,

    issuing_authority   VARCHAR(300),

    pages               INTEGER,

    original_file       TEXT,

    sha256              TEXT,

    ocr                 TEXT,

    translated_text     TEXT,

    ai_summary          TEXT,

    needs_translation   BOOLEAN DEFAULT FALSE,

    translated          BOOLEAN DEFAULT FALSE,

    apostille_required  BOOLEAN DEFAULT FALSE,

    apostilled          BOOLEAN DEFAULT FALSE,

    legalized           BOOLEAN DEFAULT FALSE,

    uploaded_at         TIMESTAMP DEFAULT now()
);

--------------------------------------------------------
-- CONSULADOS X DOCUMENTOS
--------------------------------------------------------

CREATE TABLE document_consulate
(
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    document_id     UUID REFERENCES document(id),

    consulate_id    UUID REFERENCES consulate(id),

    mandatory       BOOLEAN,

    observations    TEXT
);

--------------------------------------------------------
-- PROCESSOS
--------------------------------------------------------

CREATE TABLE process
(
    id                      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    person_id               UUID REFERENCES person(id),

    consulate_id            UUID REFERENCES consulate(id),

    annex                   VARCHAR(20),

    protocol                VARCHAR(200),

    protocol_date           DATE,

    status                  VARCHAR(80),

    notes                   TEXT
);

--------------------------------------------------------
-- PENDÊNCIAS
--------------------------------------------------------

CREATE TABLE pending_item
(
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    process_id          UUID REFERENCES process(id),

    description         TEXT,

    priority            INTEGER,

    due_date            DATE,

    completed           BOOLEAN DEFAULT FALSE
);

--------------------------------------------------------
-- CUSTOS
--------------------------------------------------------

CREATE TABLE cost
(
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    process_id          UUID REFERENCES process(id),

    description         VARCHAR(300),

    estimated_value     NUMERIC(12,2),

    paid_value          NUMERIC(12,2),

    currency            VARCHAR(10),

    payment_date        DATE
);

--------------------------------------------------------
-- HISTÓRICO
--------------------------------------------------------

CREATE TABLE history
(
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    person_id           UUID REFERENCES person(id),

    event_date          DATE,

    event_type          VARCHAR(120),

    description         TEXT
);

--------------------------------------------------------
-- LOCAIS HISTÓRICOS
--------------------------------------------------------

CREATE TABLE historical_place
(
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),

    name                VARCHAR(250),

    parish              VARCHAR(250),

    municipality        VARCHAR(250),

    province            VARCHAR(250),

    latitude            NUMERIC,

    longitude           NUMERIC,

    observations        TEXT
);

--------------------------------------------------------
-- DOCUMENTO X LOCAL
--------------------------------------------------------

CREATE TABLE document_place
(
    document_id         UUID REFERENCES document(id),

    place_id            UUID REFERENCES historical_place(id),

    PRIMARY KEY(document_id,place_id)
);

--------------------------------------------------------
-- OCR INDEX
--------------------------------------------------------

CREATE INDEX idx_document_ocr
ON document
USING GIN(to_tsvector('simple',ocr));

--------------------------------------------------------
-- IA
--------------------------------------------------------

CREATE TABLE embedding
(
    document_id UUID PRIMARY KEY REFERENCES document(id),

    embedding vector(768)
);
