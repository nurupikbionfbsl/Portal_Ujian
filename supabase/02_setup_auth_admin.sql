
-- SETUP AUTHENTIKASI ADMIN & AKSES DATA PORTAL UJIAN PEGAWAI
-- Jalankan di Supabase SQL Editor pada project yang sama.
-- Tidak mengubah tabel aplikasi ujian siswa.

create table if not exists public.pegawai_user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','hrd')),
  created_at timestamptz not null default now()
);

alter table public.pegawai_user_roles enable row level security;

create or replace function public.pegawai_is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.pegawai_user_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','hrd')
  );
$$;

revoke all on function public.pegawai_is_admin() from public;
grant execute on function public.pegawai_is_admin() to authenticated;

-- Role tidak boleh dibaca/ditulis oleh pengguna anonim.
drop policy if exists pegawai_roles_select_self on public.pegawai_user_roles;
create policy pegawai_roles_select_self
on public.pegawai_user_roles for select
to authenticated
using (user_id = auth.uid());

-- Akses master hanya untuk akun yang sudah dimasukkan ke pegawai_user_roles.
do $$
declare t text;
begin
  foreach t in array array[
    'pegawai_departments',
    'pegawai_employees',
    'pegawai_exam_packages',
    'pegawai_exam_questions'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I on public.%I', t || '_admin_all', t);
    execute format(
      'create policy %I on public.%I for all to authenticated using (public.pegawai_is_admin()) with check (public.pegawai_is_admin())',
      t || '_admin_all', t
    );
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
  end loop;
end $$;

-- Admin dapat membaca data hasil ujian dan log. INSERT hasil ujian dari peserta
-- tetap mengikuti policy publik yang sebelumnya sudah dibuat.
do $$
declare t text;
begin
  foreach t in array array[
    'pegawai_submissions',
    'pegawai_exam_results',
    'pegawai_exam_answers',
    'pegawai_activity_logs',
    'pegawai_anti_cheat_logs',
    'pegawai_employee_import_batches',
    'pegawai_employee_import_errors',
    'pegawai_app_settings',
    'pegawai_anti_cheat_settings'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists %I on public.%I', t || '_admin_select', t);
    execute format(
      'create policy %I on public.%I for select to authenticated using (public.pegawai_is_admin())',
      t || '_admin_select', t
    );
    execute format('grant select on public.%I to authenticated', t);
  end loop;
end $$;

-- Penting:
-- 1) Buat akun admin terlebih dahulu melalui Authentication > Users > Add user.
-- 2) Setelah akun dibuat, jalankan query penetapan role di bawah dengan email akun tersebut.
--    Ganti alamat email contoh dengan email akun admin yang benar.
--
-- insert into public.pegawai_user_roles(user_id, role)
-- select id, 'admin' from auth.users where email = 'admin@domainanda.com'
-- on conflict (user_id) do update set role = excluded.role;
