-- Baby Shower Database Schema for SQL Azure
-- Database: babyshower_db
-- Based on detailed requirements document

-- Create database (run this first)
-- CREATE DATABASE babyshower_db;

USE babyshower_db;

-- Users table for authentication (Parents and Admin)
CREATE TABLE users (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    username NVARCHAR(50) UNIQUE NOT NULL,
    email NVARCHAR(100) UNIQUE NOT NULL,
    password NVARCHAR(255) NOT NULL,
    first_name NVARCHAR(50) NOT NULL,
    last_name NVARCHAR(50) NOT NULL,
    phone NVARCHAR(20),
    role NVARCHAR(20) NOT NULL CHECK (role IN ('PARENT', 'ADMIN')), -- Role-based access
    is_active BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);

-- Baby Shower Events table
CREATE TABLE events (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    title NVARCHAR(150) NOT NULL,
    description NVARCHAR(1000),
    event_date DATETIME2 NOT NULL,
    location NVARCHAR(200) NOT NULL,
    host_user_id UNIQUEIDENTIFIER NOT NULL,
    baby_gender NVARCHAR(10) CHECK (baby_gender IN ('MALE', 'FEMALE', 'UNKNOWN')),
    baby_name NVARCHAR(100),
    due_date DATE,
    status NVARCHAR(20) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'PUBLISHED', 'CLOSED')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (host_user_id) REFERENCES users(id)
);

-- Parents-Events relationship (N:M for multiple parents per event)
CREATE TABLE parents_events (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    parent_id UNIQUEIDENTIFIER NOT NULL,
    event_id UNIQUEIDENTIFIER NOT NULL,
    role NVARCHAR(20) NOT NULL CHECK (role IN ('MAMA', 'PAPA', 'BOTH')),
    created_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (parent_id) REFERENCES users(id),
    FOREIGN KEY (event_id) REFERENCES events(id),
    UNIQUE(parent_id, event_id)
);

-- Guests table with unique invitation tokens
CREATE TABLE guests (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    event_id UNIQUEIDENTIFIER NOT NULL,
    name NVARCHAR(120) NOT NULL,
    email NVARCHAR(180) NOT NULL,
    phone NVARCHAR(20),
    origin NVARCHAR(10) NOT NULL CHECK (origin IN ('MAMA', 'PAPA')), -- Which parent's side
    relation NVARCHAR(60), -- family, friend, work, etc.
    rsvp_status NVARCHAR(15) NOT NULL DEFAULT 'PENDING' CHECK (rsvp_status IN ('PENDING', 'CONFIRMED', 'DECLINED')),
    number_of_guests INT DEFAULT 1,
    dietary_restrictions NVARCHAR(500),
    invitation_token NVARCHAR(64) NOT NULL UNIQUE, -- Unique token for QR/link access
    token_created_at DATETIME2 DEFAULT GETDATE(),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (event_id) REFERENCES events(id),
    CONSTRAINT uq_guest_event_email UNIQUE (event_id, email)
);

-- Gifts table with reservation system
CREATE TABLE gifts (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    event_id UNIQUEIDENTIFIER NOT NULL,
    name NVARCHAR(150) NOT NULL,
    description NVARCHAR(500),
    category NVARCHAR(50) CHECK (category IN ('CLOTHING', 'TOYS', 'FURNITURE', 'BOOKS', 'OTHER')),
    price DECIMAL(10,2),
    store_name NVARCHAR(100),
    store_url NVARCHAR(500),
    qty_total INT NOT NULL CHECK (qty_total >= 0),
    qty_reserved INT NOT NULL DEFAULT 0 CHECK (qty_reserved >= 0),
    priority INT DEFAULT 1 CHECK (priority >= 1 AND priority <= 5), -- 1=low, 5=high
    is_active BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (event_id) REFERENCES events(id),
    CONSTRAINT chk_qty_reserved_total CHECK (qty_reserved <= qty_total)
);

-- Gift reservations table
CREATE TABLE gift_reservations (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    gift_id UNIQUEIDENTIFIER NOT NULL,
    guest_id UNIQUEIDENTIFIER NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    reserved_at DATETIME2 DEFAULT GETDATE(),
    is_confirmed BIT DEFAULT 1,
    notes NVARCHAR(500),
    FOREIGN KEY (gift_id) REFERENCES gifts(id),
    FOREIGN KEY (guest_id) REFERENCES guests(id),
    UNIQUE(gift_id, guest_id) -- One reservation per guest per gift
);

-- Messages/Wishes for the baby
CREATE TABLE messages (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    event_id UNIQUEIDENTIFIER NOT NULL,
    guest_id UNIQUEIDENTIFIER,
    guest_name NVARCHAR(100), -- For anonymous messages
    message_text NVARCHAR(1000) NOT NULL,
    is_anonymous BIT DEFAULT 0,
    created_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (event_id) REFERENCES events(id),
    FOREIGN KEY (guest_id) REFERENCES guests(id)
);

-- Refresh tokens for JWT authentication
CREATE TABLE refresh_tokens (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    user_id UNIQUEIDENTIFIER NOT NULL,
    token NVARCHAR(255) NOT NULL UNIQUE,
    expires_at DATETIME2 NOT NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Invitation tracking table
CREATE TABLE invitation_logs (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    guest_id UNIQUEIDENTIFIER NOT NULL,
    action NVARCHAR(50) NOT NULL, -- 'SENT', 'OPENED', 'RSVP_CONFIRMED', 'RSVP_DECLINED', 'GIFT_RESERVED'
    ip_address NVARCHAR(45),
    user_agent NVARCHAR(500),
    created_at DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (guest_id) REFERENCES guests(id)
);

-- Create indexes for better performance
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_events_host ON events(host_user_id);
CREATE INDEX idx_events_date ON events(event_date);
CREATE INDEX idx_events_status ON events(status);
CREATE INDEX idx_guests_event ON guests(event_id);
CREATE INDEX idx_guests_token ON guests(invitation_token);
CREATE INDEX idx_guests_rsvp ON guests(rsvp_status);
CREATE INDEX idx_gifts_event ON gifts(event_id);
CREATE INDEX idx_gift_reservations_gift ON gift_reservations(gift_id);
CREATE INDEX idx_gift_reservations_guest ON gift_reservations(guest_id);
CREATE INDEX idx_messages_event ON messages(event_id);
CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token ON refresh_tokens(token);
CREATE INDEX idx_invitation_logs_guest ON invitation_logs(guest_id);

-- Insert default admin user (password: admin123 - should be changed in production)
INSERT INTO users (username, email, password, first_name, last_name, role) 
VALUES ('admin', 'admin@babyshower.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', 'Admin', 'User', 'ADMIN');
