-- EduSphere PH Core Database Schema
-- PostgreSQL 16

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Global Enums
CREATE TYPE school_type AS ENUM ('DepEd', 'CHED', 'Both');
CREATE TYPE academic_level_code AS ENUM ('KINDER', 'PRIMARY', 'INTERMEDIATE', 'JHS', 'SHS', 'COLLEGE', 'POSTGRAD');
CREATE TYPE school_year_status AS ENUM ('Active', 'Inactive', 'Archived');
CREATE TYPE semester_type AS ENUM ('1st', '2nd', 'Summer', 'MidYear');
CREATE TYPE enrollment_status AS ENUM ('Pending', 'Approved', 'Enrolled', 'Dropped', 'Transferred', 'Graduated', 'Inactive');
CREATE TYPE day_of_week AS ENUM ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');
CREATE TYPE user_role AS ENUM ('Super Admin', 'School Admin', 'Principal', 'Registrar', 'Department Head', 'Educator', 'Student', 'Parent', 'IT Admin');

-- 7.2 Core Academic Schema
CREATE TABLE institutions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    type school_type NOT NULL,
    address JSONB,
    settings JSONB,
    subscription_tier VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Users Table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role user_role NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE academic_levels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    name VARCHAR(100) NOT NULL,
    code academic_level_code NOT NULL,
    order_sequence INTEGER NOT NULL,
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE school_years (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    name VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status school_year_status DEFAULT 'Inactive',
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE semesters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    school_year_id UUID REFERENCES school_years(id),
    name VARCHAR(50) NOT NULL,
    type semester_type NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status school_year_status DEFAULT 'Inactive',
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE grade_levels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    academic_level_id UUID REFERENCES academic_levels(id),
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) NOT NULL,
    order_sequence INTEGER NOT NULL,
    next_grade_level_id UUID REFERENCES grade_levels(id),
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE strands (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) NOT NULL,
    track VARCHAR(100),
    description TEXT,
    status VARCHAR(50) DEFAULT 'Active',
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) NOT NULL,
    head_user_id UUID REFERENCES users(id),
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE courses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    department_id UUID REFERENCES departments(id),
    code VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    duration_years INTEGER NOT NULL,
    total_units INTEGER,
    status VARCHAR(50) DEFAULT 'Active',
    ched_cmo_ref VARCHAR(100),
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE sections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    school_year_id UUID REFERENCES school_years(id),
    semester_id UUID REFERENCES semesters(id),
    grade_level_id UUID REFERENCES grade_levels(id),
    strand_id UUID REFERENCES strands(id),
    course_id UUID REFERENCES courses(id),
    name VARCHAR(100) NOT NULL,
    capacity INTEGER NOT NULL,
    adviser_id UUID REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'Active',
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE rooms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    building VARCHAR(100),
    floor VARCHAR(50),
    room_number VARCHAR(50) NOT NULL,
    room_name VARCHAR(100),
    capacity INTEGER NOT NULL,
    room_type VARCHAR(50),
    facilities JSONB,
    status VARCHAR(50) DEFAULT 'Available',
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE subjects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    code VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    units DECIMAL(4,1),
    lecture_hours INTEGER,
    lab_hours INTEGER,
    academic_level_id UUID REFERENCES academic_levels(id),
    grade_level_id UUID REFERENCES grade_levels(id),
    course_id UUID REFERENCES courses(id),
    strand_id UUID REFERENCES strands(id),
    semester semester_type,
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE subject_prerequisites (
    subject_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    prerequisite_id UUID REFERENCES subjects(id) ON DELETE CASCADE,
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    PRIMARY KEY (subject_id, prerequisite_id)
);

CREATE TABLE schedules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    subject_id UUID REFERENCES subjects(id),
    instructor_id UUID REFERENCES users(id),
    room_id UUID REFERENCES rooms(id),
    section_id UUID REFERENCES sections(id),
    school_year_id UUID REFERENCES school_years(id),
    semester_id UUID REFERENCES semesters(id),
    day_of_week day_of_week NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status VARCHAR(50) DEFAULT 'Active',
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CHECK (start_time < end_time)
);

-- 7.3 Student & Enrollment Schema
CREATE TABLE students (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    institution_id UUID REFERENCES institutions(id),
    lrn VARCHAR(12) UNIQUE CHECK (lrn ~ '^\d{12}$'),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    gender VARCHAR(20),
    birth_date DATE,
    address JSONB,
    contact JSONB,
    guardian JSONB,
    pwd_status BOOLEAN DEFAULT FALSE,
    indigenous_group VARCHAR(100),
    photo_url TEXT,
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE enrollments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    student_id UUID REFERENCES students(id),
    institution_id UUID REFERENCES institutions(id),
    school_year_id UUID REFERENCES school_years(id),
    semester_id UUID REFERENCES semesters(id),
    grade_level_id UUID REFERENCES grade_levels(id),
    strand_id UUID REFERENCES strands(id),
    course_id UUID REFERENCES courses(id),
    section_id UUID REFERENCES sections(id),
    status enrollment_status DEFAULT 'Pending',
    enrollment_type VARCHAR(50),
    enrolled_by UUID REFERENCES users(id),
    enrolled_at TIMESTAMP WITH TIME ZONE,
    tenant_id UUID NOT NULL REFERENCES institutions(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Audit Logs (Section 15)
CREATE TABLE audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tenant_id UUID REFERENCES institutions(id),
    actor_id UUID REFERENCES users(id),
    entity_type VARCHAR(100),
    entity_id UUID,
    action VARCHAR(50),
    previous_value JSONB,
    new_value JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    hash TEXT,
    previous_hash TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 7.5 Critical Database Constraints & Triggers

-- Trigger to prevent room conflict
CREATE OR REPLACE FUNCTION prevent_room_conflict()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM schedules
        WHERE room_id = NEW.room_id
        AND day_of_week = NEW.day_of_week
        AND status = 'Active'
        AND (NEW.start_time, NEW.end_time) OVERLAPS (start_time, end_time)
        AND id != NEW.id
    ) THEN
        RAISE EXCEPTION 'ROOM_CONFLICT: Room already booked at this time slot';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_room_conflict
BEFORE INSERT OR UPDATE ON schedules
FOR EACH ROW EXECUTE FUNCTION prevent_room_conflict();

-- Trigger to prevent instructor conflict
CREATE OR REPLACE FUNCTION prevent_instructor_conflict()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM schedules
        WHERE instructor_id = NEW.instructor_id
        AND day_of_week = NEW.day_of_week
        AND status = 'Active'
        AND (NEW.start_time, NEW.end_time) OVERLAPS (start_time, end_time)
        AND id != NEW.id
    ) THEN
        RAISE EXCEPTION 'INSTRUCTOR_CONFLICT: Instructor has another class at this time';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_instructor_conflict
BEFORE INSERT OR UPDATE ON schedules
FOR EACH ROW EXECUTE FUNCTION prevent_instructor_conflict();

-- Trigger to prevent section conflict
CREATE OR REPLACE FUNCTION prevent_section_conflict()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM schedules
        WHERE section_id = NEW.section_id
        AND day_of_week = NEW.day_of_week
        AND status = 'Active'
        AND (NEW.start_time, NEW.end_time) OVERLAPS (start_time, end_time)
        AND id != NEW.id
    ) THEN
        RAISE EXCEPTION 'SECTION_CONFLICT: Section already has a class at this time';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_prevent_section_conflict
BEFORE INSERT OR UPDATE ON schedules
FOR EACH ROW EXECUTE FUNCTION prevent_section_conflict();

-- Trigger to enforce only one active school year
CREATE OR REPLACE FUNCTION enforce_active_school_year()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'Active' THEN
        UPDATE school_years
        SET status = 'Inactive'
        WHERE status = 'Active'
        AND institution_id = NEW.institution_id
        AND id != NEW.id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_enforce_active_school_year
BEFORE INSERT OR UPDATE ON school_years
FOR EACH ROW EXECUTE FUNCTION enforce_active_school_year();

-- Multi-Tenancy Row-Level Security (RLS)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE school_years ENABLE ROW LEVEL SECURITY;
ALTER TABLE semesters ENABLE ROW LEVEL SECURITY;
ALTER TABLE grade_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE strands ENABLE ROW LEVEL SECURITY;
ALTER TABLE departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE sections ENABLE ROW LEVEL SECURITY;
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE subject_prerequisites ENABLE ROW LEVEL SECURITY;
ALTER TABLE schedules ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- Sample RLS Policy for Users
-- Allow reading user for login (without tenant_id set)
CREATE POLICY login_policy ON users
    FOR SELECT
    USING (true);

CREATE POLICY tenant_isolation_policy ON users
    FOR ALL
    USING (tenant_id = current_setting('app.tenant_id')::UUID);

-- Apply similar policies to other tables
DO $$
DECLARE
    t TEXT;
BEGIN
    FOR t IN
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'public'
        AND table_name != 'institutions'
        AND table_name != 'users'
    LOOP
        EXECUTE format('CREATE POLICY tenant_isolation_policy ON %I FOR ALL USING (tenant_id = current_setting(''app.tenant_id'')::UUID)', t);
    END LOOP;
END $$;
