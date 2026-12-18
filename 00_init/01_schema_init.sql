-- ============================================================================
-- CerebraCare (CP-RMS)
-- File: 00_init/01_schema_init.sql
-- Description: Initialize dedicated schema and search path.
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS cerebracare;
SET search_path TO cerebracare, public;
