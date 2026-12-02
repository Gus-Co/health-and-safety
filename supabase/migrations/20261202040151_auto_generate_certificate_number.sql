/*
# Auto-generate unique certificate numbers

1. Purpose
   Issuing a certificate was failing with "Failed to issue certificate". The app
   generated the certificate number by counting rows (count + 1), but deleted
   certificates made the count fall behind the highest number already used, so
   it produced numbers that already existed. The unique constraint on
   `certificate_number` then rejected the insert.

2. Changes
   - New sequence `certificate_number_seq` starting above the highest existing
     number (CV-2026-0162), so no number is ever reused.
   - `certificates.certificate_number` now has a default that combines the
     current year with the sequence: CV-<year>-<0001>. nextval() inside a
     column default is atomic, so concurrent issuers can never collide.
   - Note: the sequence keeps counting across years (it does not reset on 1
     January). Numbers stay unique, which is what matters for verification.

3. Security
   - No RLS changes. Sequence usage in a column default runs with table-owner
     privileges, so no extra grants are needed.
*/

CREATE SEQUENCE IF NOT EXISTS certificate_number_seq
  START 163
  NO CYCLE;

ALTER TABLE certificates
  ALTER COLUMN certificate_number SET DEFAULT
  'CV-' || to_char(now(), 'YYYY') || '-' || lpad(nextval('certificate_number_seq')::text, 4, '0');
