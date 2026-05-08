-- Ledger Database Schema
--
-- This schema defines the structure for the Ledger application, a job application tracking system.
-- It leverages PostgreSQL's Row Level Security (RLS) to ensure strict data isolation between users.
--
-- Core Principles:
-- 1. Data Isolation: Users can ONLY access their own data. Enforced by RLS policies.
-- 2. Data Integrity: Constraints on status values ensure application logic consistency.
-- 3. Minimalist Design: Only essential fields are stored to reduce complexity and maintenance.

-- -----------------------------------------------------------------------------
-- Table: applications
-- Description: The primary entity representing a single job or internship application.
-- -----------------------------------------------------------------------------
create table applications (
  -- Unique identifier for the application record.
  id uuid default gen_random_uuid() primary key,

  -- Foreign Key to auth.users.
  -- CRITICAL: This links the data to the specific Supabase user.
  -- 'not null' ensures every application must be owned by a registered user.
  user_id uuid references auth.users(id) not null,

  -- The name of the organization being applied to.
  company_name text not null,

  -- The specific position or role title.
  role text not null,

  -- Current state of the application.
  -- Enforced via CHECK constraint to prevent invalid states in the generic domain logic.
  status text not null check (status in ('applied', 'interview', 'offer', 'rejected')),

  -- The date the application was submitted.
  -- stored as timestamptz to handle timezones correctly from different client devices.
  applied_date timestamptz not null,

  -- Optional free-text notes for the user (e.g., "Follow up next week").
  notes text,

  -- Audit timestamp for record creation.
  created_at timestamptz default now() not null
);

-- -----------------------------------------------------------------------------
-- Row Level Security (RLS) Setup
-- -----------------------------------------------------------------------------
-- Enable RLS on the table.
-- Without this, strict isolation is not guaranteed at the database engine level.
alter table applications enable row level security;

-- -----------------------------------------------------------------------------
-- Policies
-- -----------------------------------------------------------------------------
-- These policies act as the security firewall. They act invisibly to the application code.
-- The application simply requests "select * from applications", and the DB returns
-- only rows where user_id matches the authenticated user's ID.

-- Policy: SELECT
-- Users are permitted to view rows where the 'user_id' matches their own auth.uid().
create policy "Users can view own applications"
  on applications for select
  using (auth.uid() = user_id);

-- Policy: INSERT
-- Users are permitted to insert rows.
-- The 'with check' clause ensures they cannot insert a row belonging to someone else.
create policy "Users can insert own applications"
  on applications for insert
  with check (auth.uid() = user_id);

-- Policy: UPDATE
-- Users are permitted to update rows they own.
create policy "Users can update own applications"
  on applications for update
  using (auth.uid() = user_id);

-- Policy: DELETE
-- Users are permitted to delete rows they own.
create policy "Users can delete own applications"
  on applications for delete
  using (auth.uid() = user_id);
