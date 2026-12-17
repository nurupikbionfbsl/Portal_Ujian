-- PERBAIKAN KOMPATIBILITAS TABEL BANK SOAL
-- Jalankan setelah tabel public.pegawai_exam_questions tersedia.
-- Aplikasi mengirim question_order dan is_active, serta memakai
-- package_id + question_order sebagai kunci unik saat upsert.

ALTER TABLE public.pegawai_exam_questions
  ADD COLUMN IF NOT EXISTS is_active boolean NOT NULL DEFAULT true;

CREATE UNIQUE INDEX IF NOT EXISTS
  pegawai_exam_questions_package_order_uidx
ON public.pegawai_exam_questions (package_id, question_order);

NOTIFY pgrst, 'reload schema';
