-- =====================================================
-- Task Management System - Complete Database Schema
-- =====================================================
-- This file contains all database tables in a single unified schema
-- Run this script in phpMyAdmin or MySQL command line to create the complete database
-- =====================================================

-- Create database
CREATE DATABASE IF NOT EXISTS task_management_db;
USE task_management_db;

-- =====================================================
-- Table: admins
-- Purpose: Store admin accounts for system administration
-- =====================================================
CREATE TABLE IF NOT EXISTS admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert default admin account
-- Email: admin@taskmgs.com
-- Password: admin123
-- Password hash generated using: password_hash('admin123', PASSWORD_DEFAULT)
INSERT INTO admins (name, email, password_hash) 
VALUES ('Admin', 'admin@taskmgs.com', '$2y$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lWq')
ON DUPLICATE KEY UPDATE name=name, password_hash=VALUES(password_hash);

-- =====================================================
-- Table: users
-- Purpose: Store regular user accounts
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(50),
    username VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    address TEXT,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_username (username),
    INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- Table: tasks
-- Purpose: Store user tasks with all task details
-- =====================================================
CREATE TABLE IF NOT EXISTS tasks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    task_date DATE NOT NULL,
    start_time VARCHAR(10) NOT NULL,
    end_time VARCHAR(10) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    is_completed TINYINT(1) DEFAULT 0,
    user_id INT NOT NULL,
    activity_type VARCHAR(100) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_task_date (task_date),
    INDEX idx_is_completed (is_completed),
    INDEX idx_category (category),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- Database Setup Complete
-- =====================================================
-- All tables have been created successfully.
-- Default admin account: admin@taskmgs.com / admin123
-- =====================================================
