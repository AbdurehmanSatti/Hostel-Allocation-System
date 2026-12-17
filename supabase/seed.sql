-- =====================================================================
-- Hostel Allocation System (HAS) - test + sample data
-- Run in the Supabase SQL Editor AFTER schema.sql.
-- Run it again any time to reset everything before a test cycle.
--
--   Student passwords: Test@1234
--   Admin:             admin01 / Admin@1234
--
-- TEST PLAN DATA (do not change):
--   S1 01-135232-101  Zeeshan Aslam   no application
--   S2 01-135232-102  Sadia Rehman    Pending (Hostel B)
--   S3 01-135232-103  Faisal Mustafa  Allocated - Hostel A, A-101, bed 1
--   S4 01-135232-104  Rimsha Nazir    Rejected ("Eligibility documents not verified")
--   S5 01-135232-105  Asad Shaukat    Approved, no bed yet
--   S6 01-135232-106  Haris Riaz      Allocated - Hostel A, A-102, bed 1
--   S7 01-135232-107  Nouman Tariq    Allocated - Hostel A, A-102, bed 2   (A-102 full)
--   Rooms: A-101 (cap 3), A-102 (cap 2), B-201 (cap 4)
--
-- SAMPLE DATA (only in Hostel C (Boys) and Hostel D (Girls)):
--   01-135232-108 .. 01-135232-136 (29 students)
--   8 Pending, 4 Approved, 4 Rejected, 9 Allocated,
--   2 Cancellation Requested, 2 Cancelled
--
-- Report:  Hostel A  5 capacity / 3 occupied /  2 vacant
--          Hostel B  4 capacity / 0 occupied /  4 vacant
--          Hostel C 20 capacity / 6 occupied / 14 vacant
--          Hostel D 20 capacity / 5 occupied / 15 vacant
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. RESET: delete all HAS data and test users
-- ---------------------------------------------------------------------

truncate table public.allocations, public.applications, public.rooms, public.hostels
  restart identity cascade;

-- Deleting the auth users also deletes their identities and profiles.
delete from auth.users where email like '%@has.test';

-- ---------------------------------------------------------------------
-- 2. Hostels and rooms
-- ---------------------------------------------------------------------

insert into public.hostels (name, gender) values
  ('Hostel A', null),
  ('Hostel B', null),
  ('Hostel C', 'Boys'),
  ('Hostel D', 'Girls');

insert into public.rooms (hostel_id, room_no, capacity)
select h.id, r.room_no, r.capacity
from (values
  -- Test plan rooms (unchanged)
  ('Hostel A', 'A-101', 3),
  ('Hostel A', 'A-102', 2),
  ('Hostel B', 'B-201', 4),
  -- Hostel C (Boys)
  ('Hostel C', 'C-101', 2),
  ('Hostel C', 'C-102', 3),
  ('Hostel C', 'C-103', 4),
  ('Hostel C', 'C-104', 2),
  ('Hostel C', 'C-201', 3),
  ('Hostel C', 'C-202', 4),
  ('Hostel C', 'C-203', 2),
  -- Hostel D (Girls)
  ('Hostel D', 'D-101', 2),
  ('Hostel D', 'D-102', 3),
  ('Hostel D', 'D-103', 4),
  ('Hostel D', 'D-104', 2),
  ('Hostel D', 'D-201', 3),
  ('Hostel D', 'D-202', 4),
  ('Hostel D', 'D-203', 2)
) as r (hostel, room_no, capacity)
join public.hostels h on h.name = r.hostel;

-- ---------------------------------------------------------------------
-- 3. All students in one table. Each row becomes an auth user, a profile,
--    and (if status is set) an application and allocation.
--    reg no = 01-135232-<n>, guardian = father.
-- ---------------------------------------------------------------------

drop table if exists pg_temp.seed_students;

create temp table seed_students (
  n                 int primary key,
  full_name         text,
  father_name       text,
  gender            text,
  cnic              text,
  department        text,
  semester          int,
  cgpa              numeric(3, 2),
  guardian_contact  text,
  home_city         text,
  permanent_address text,
  status            text,  -- null = no application
  hostel_preference text,
  room_type         text,
  expected_stay     int,
  contact           text,
  days_ago          int,   -- how long ago the application was submitted
  rejection_reason  text,
  medical_needs     text,
  room_no           text,  -- bed (active if Allocated / Cancellation Requested)
  bed_no            int
);

insert into seed_students values
  -- ---------------- Test plan students S1-S7 ----------------
  (101, 'Zeeshan Aslam',  'Muhammad Aslam', 'Male',   '61101-1234501-1', 'BSIT',          4, 3.20, '03111234501', 'Islamabad',  'House 5, Street 10, G-10/3, Islamabad',          null,                     null,       null,     null, null,          0, null, null, null, null),
  (102, 'Sadia Rehman',   'Abdul Rehman',   'Female', '35202-1234502-2', 'BSCS',          3, 3.45, '03111234502', 'Lahore',     'House 18, Block B, Gulberg III, Lahore',         'Pending',                'Hostel B', 'Shared', 2,    '03001234502', 0, null, null, null, null),
  (103, 'Faisal Mustafa', 'Ghulam Mustafa', 'Male',   '17301-1234503-3', 'BSSE',          5, 3.10, '03111234503', 'Peshawar',   'House 27, Street 4, Hayatabad Phase 3, Peshawar', 'Allocated',              'Hostel A', 'Shared', 2,    '03001234503', 0, null, null, 'A-101', 1),
  (104, 'Rimsha Nazir',   'Nazir Ahmed',    'Female', '36302-1234504-4', 'BBA',           2, 2.85, '03111234504', 'Multan',     'House 11, Shalimar Colony, Multan',              'Rejected',               'Hostel A', 'Shared', 2,    '03001234504', 0, 'Eligibility documents not verified', null, null, null),
  (105, 'Asad Shaukat',   'Shaukat Ali',    'Male',   '54400-1234505-5', 'BS Psychology', 6, 3.60, '03111234505', 'Quetta',     'House 8, Satellite Town, Quetta',                'Approved',               'Hostel A', 'Shared', 2,    '03001234505', 0, null, null, null, null),
  (106, 'Haris Riaz',     'Riaz Hussain',   'Male',   '37405-1234506-7', 'BSCS',          7, 3.75, '03111234506', 'Rawalpindi', 'House 40, Street 2, Chaklala Scheme 3, Rawalpindi', 'Allocated',           'Hostel A', 'Shared', 2,    '03001234506', 0, null, null, 'A-102', 1),
  (107, 'Nouman Tariq',   'Tariq Mehmood',  'Male',   '71501-1234507-9', 'BSIT',          5, 3.05, '03111234507', 'Gilgit',     'Near Jutial Chowk, Gilgit',                      'Allocated',              'Hostel A', 'Shared', 2,    '03001234507', 0, null, null, 'A-102', 2),

  -- ---------------- Sample data: Pending (8) ----------------
  (108, 'Ahmed Raza',      'Raza Ali',        'Male',   '61101-4521873-1', 'BSCS',          3, 3.42, '03215550108', 'Islamabad',  'House 23, Street 14, I-8/2, Islamabad',           'Pending', 'Hostel C', 'Shared', 4, '03335550108', 2, null, null, null, null),
  (109, 'Ayesha Siddiqui', 'Kamran Siddiqui', 'Female', '35202-7834512-4', 'BSIT',          2, 3.67, '03004440109', 'Lahore',     'House 7, Block C, Johar Town, Lahore',            'Pending', 'Hostel D', 'Shared', 6, '03214440109', 3, null, null, null, null),
  (110, 'Hamza Tariq',     'Tariq Mahmood',   'Male',   '17301-6612984-3', 'BSSE',          1, 3.10, '03139990110', 'Peshawar',   'House 41, Street 3, Hayatabad Phase 2, Peshawar', 'Pending', 'Hostel C', 'Shared', 8, '03459990110', 4, null, null, null, null),
  (111, 'Fatima Noor',     'Noor Muhammad',   'Female', '36302-2287461-6', 'BS Psychology', 4, 3.81, '03066660111', 'Multan',     'House 9, Gulgasht Colony, Multan',                'Pending', 'Hostel D', 'Single', 4, '03016660111', 5, null, 'Mild asthma, prefers a well-ventilated room', null, null),
  (112, 'Bilal Khan',      'Sher Khan',       'Male',   '54400-9134527-5', 'BBA',           2, 2.95, '03337770112', 'Quetta',     'House 15, Jinnah Town, Quetta',                   'Pending', 'Hostel C', 'Shared', 6, '03127770112', 6, null, null, null, null),
  (113, 'Zainab Hussain',  'Ghulam Hussain',  'Female', '71501-3348721-2', 'BSCS',          5, 3.55, '03558880113', 'Gilgit',     'Near Aga Khan School, Jutial, Gilgit',            'Pending', 'Hostel D', 'Shared', 4, '03468880113', 7, null, null, null, null),
  (114, 'Usman Ali',       'Liaqat Ali',      'Male',   '37405-5521938-7', 'BSIT',          3, 3.05, '03015550114', 'Rawalpindi', 'House 88, Street 6, Satellite Town, Rawalpindi',  'Pending', 'Hostel C', 'Shared', 2, '03325550114', 8, null, null, null, null),
  (115, 'Mahnoor Iqbal',   'Javed Iqbal',     'Female', '33100-6672315-8', 'BSSE',          2, 3.72, '03227770115', 'Faisalabad', 'House 30, Peoples Colony No. 1, Faisalabad',      'Pending', 'Hostel D', 'Single', 6, '03007770115', 9, null, null, null, null),

  -- ---------------- Approved, no bed yet (4) ----------------
  (116, 'Hassan Javed', 'Javed Akhtar',   'Male',   '35201-8812734-9', 'BSCS', 4, 3.38, '03014440116', 'Lahore',     'House 112, Model Town Extension, Lahore',          'Approved', 'Hostel C', 'Shared', 4, '03234440116', 12, null, null, null, null),
  (117, 'Hira Shahid',  'Shahid Mehmood', 'Female', '13101-2234817-4', 'BBA',  3, 3.21, '03355550117', 'Abbottabad', 'House 4, Jinnahabad, Abbottabad',                  'Approved', 'Hostel D', 'Shared', 4, '03125550117', 13, null, null, null, null),
  (118, 'Saad Mehmood', 'Khalid Mehmood', 'Male',   '34603-7745128-1', 'BSSE', 6, 3.64, '03006660118', 'Sialkot',    'House 19, Cantt Area, Sialkot',                    'Approved', 'Hostel C', 'Single', 2, '03316660118', 14, null, null, null, null),
  (119, 'Amna Farooq',  'Umar Farooq',    'Female', '42101-3387125-6', 'BSIT', 1, 3.90, '03218880119', 'Karachi',    'Flat 12, Block 13-D, Gulshan-e-Iqbal, Karachi',    'Approved', 'Hostel D', 'Shared', 8, '03018880119', 15, null, 'Lactose intolerant, needs a mess diet note', null, null),

  -- ---------------- Rejected (4) ----------------
  (120, 'Talha Qureshi', 'Imran Qureshi',   'Male',   '37405-9912846-3', 'BSCS',          7, 2.40, '03335550120', 'Rawalpindi', 'House 7, Street 21, Bahria Town Phase 4, Rawalpindi', 'Rejected', 'Hostel C', 'Shared', 2, '03005550120', 18, 'Applicant lives within Islamabad/Rawalpindi city limits', null, null, null),
  (121, 'Sana Malik',    'Asif Malik',      'Female', '61101-5567234-8', 'BS Psychology', 2, 3.15, '03014440121', 'Islamabad',  'House 66, Street 32, F-11/1, Islamabad',               'Rejected', 'Hostel D', 'Single', 6, '03224440121', 19, 'Single rooms are reserved for final-year students', null, null, null),
  (122, 'Fahad Abbasi',  'Naveed Abbasi',   'Male',   '37402-6634189-5', 'BBA',           5, 2.75, '03125550122', 'Murree',     'Mohallah Kashmiri Bazar, Murree',                      'Rejected', 'Hostel C', 'Shared', 4, '03355550122', 20, 'Outstanding hostel dues from previous semester', null, null, null),
  (123, 'Iqra Batool',   'Muhammad Saleem', 'Female', '36302-4419827-0', 'BSIT',          3, 3.30, '03066660123', 'Multan',     'House 51, Shah Rukn-e-Alam Colony, Multan',            'Rejected', 'Hostel D', 'Shared', 6, '03026660123', 21, 'Guardian consent form not submitted', null, null, null),

  -- ---------------- Allocated (9) ----------------
  (124, 'Ali Haider',       'Haider Abbas',  'Male',   '17301-2278419-1', 'BSCS',          6, 3.48, '03139990124', 'Peshawar', 'House 18, University Town, Peshawar',   'Allocated', 'Hostel C', 'Shared', 4, '03449990124', 28, null, null, 'C-101', 1),
  (125, 'Umer Daraz',       'Daraz Khan',    'Male',   '16101-8823417-5', 'BSSE',          4, 3.12, '03149990125', 'Mardan',   'Village Rustam Road, Mardan',           'Allocated', 'Hostel C', 'Shared', 4, '03469990125', 27, null, null, 'C-101', 2),
  (126, 'Shahzaib Akhtar',  'Naeem Akhtar',  'Male',   '35202-3391274-7', 'BSIT',          5, 3.26, '03004440126', 'Lahore',   'House 210, Block E, Wapda Town, Lahore', 'Allocated', 'Hostel C', 'Shared', 4, '03244440126', 26, null, null, 'C-102', 1),
  (127, 'Waleed Ahmed',     'Mushtaq Ahmed', 'Male',   '54400-7712648-3', 'BBA',           3, 2.98, '03337770127', 'Quetta',   'House 3, Samungli Road, Quetta',        'Allocated', 'Hostel C', 'Shared', 6, '03137770127', 25, null, null, 'C-104', 1),
  (128, 'Danish Iqbal',     'Zafar Iqbal',   'Male',   '71501-6643218-9', 'BSCS',          2, 3.70, '03558880128', 'Gilgit',   'Near Konodas Bridge, Gilgit',           'Allocated', 'Hostel C', 'Single', 8, '03478880128', 24, null, null, 'C-201', 1),
  (129, 'Maryam Aslam',     'Aslam Pervaiz', 'Female', '35202-5528714-2', 'BSCS',          6, 3.85, '03004440129', 'Lahore',   'House 45, DHA Phase 5, Lahore',         'Allocated', 'Hostel D', 'Shared', 4, '03214440129', 28, null, null, 'D-101', 1),
  (130, 'Khadija Rehman',   'Fazal Rehman',  'Female', '17301-9934127-4', 'BS Psychology', 4, 3.44, '03139990130', 'Peshawar', 'House 9, Gulbahar No. 2, Peshawar',     'Allocated', 'Hostel D', 'Shared', 4, '03429990130', 27, null, null, 'D-101', 2),
  (131, 'Rabia Nawaz',      'Shah Nawaz',    'Female', '36302-8812459-6', 'BSSE',          3, 3.58, '03066660131', 'Multan',   'House 77, New Multan Colony, Multan',   'Allocated', 'Hostel D', 'Shared', 6, '03036660131', 26, null, 'Type 1 diabetes, needs fridge access for insulin', 'D-102', 1),
  (132, 'Mehwish Kanwal',   'Bashir Ahmed',  'Female', '71601-2245871-8', 'BBA',           5, 3.02, '03558880132', 'Skardu',   'Near Yadgar Chowk, Skardu',             'Allocated', 'Hostel D', 'Shared', 4, '03488880132', 25, null, null, 'D-201', 1),

  -- ---------------- Cancellation Requested (2) - bed still held ----------------
  (133, 'Junaid Shah',  'Akbar Shah',    'Male',   '15602-6627194-1', 'BSIT', 7, 3.18, '03469990133', 'Swat',      'Mohallah Rahimabad, Mingora, Swat',        'Cancellation Requested', 'Hostel C', 'Shared', 2, '03409990133', 30, null, null, 'C-104', 2),
  (134, 'Areeba Zafar', 'Zafar Hussain', 'Female', '41303-5512783-0', 'BSCS', 5, 3.66, '03227770134', 'Hyderabad', 'House 21, Latifabad Unit 7, Hyderabad',    'Cancellation Requested', 'Hostel D', 'Shared', 4, '03017770134', 29, null, null, 'D-102', 2),

  -- ---------------- Cancelled (2) - bed already released ----------------
  (135, 'Kamran Yousaf', 'Muhammad Yousaf', 'Male',   '12101-4478213-5', 'BSSE', 8, 3.35, '03139990135', 'Dera Ismail Khan', 'House 6, Circular Road, Dera Ismail Khan', 'Cancelled', 'Hostel C', 'Shared', 1, '03449990135', 35, null, null, 'C-103', 1),
  (136, 'Nimra Saleem',  'Saleem Akhtar',   'Female', '31202-7723184-2', 'BBA',  6, 3.08, '03068880136', 'Bahawalpur',       'House 14, Model Town A, Bahawalpur',       'Cancelled', 'Hostel D', 'Shared', 2, '03008880136', 33, null, null, 'D-103', 1);

-- ---------------------------------------------------------------------
-- 4. Auth users (auth.users + auth.identities)
-- ---------------------------------------------------------------------

create or replace function public.seed_create_user(p_id uuid, p_email text, p_password text)
returns void
language plpgsql
as $$
begin
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at,
    confirmation_token, email_change, email_change_token_new, recovery_token
  ) values (
    '00000000-0000-0000-0000-000000000000', p_id, 'authenticated', 'authenticated',
    p_email, extensions.crypt(p_password, extensions.gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}', '{}',
    now(), now(),
    '', '', '', ''
  );

  insert into auth.identities (
    id, user_id, provider_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) values (
    gen_random_uuid(), p_id, p_id::text,
    jsonb_build_object('sub', p_id::text, 'email', p_email, 'email_verified', true),
    'email', now(), now(), now()
  );
end;
$$;

-- Student n gets the id 00000000-0000-0000-0000-000000000<n>
create or replace function pg_temp.student_uuid(n int) returns uuid
language sql immutable
as $$ select ('00000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid $$;

select public.seed_create_user('00000000-0000-0000-0000-000000000001', 'admin01@has.test', 'Admin@1234');

select public.seed_create_user(pg_temp.student_uuid(n), '01-135232-' || n || '@has.test', 'Test@1234')
from seed_students
order by n;

drop function public.seed_create_user(uuid, text, text);

-- ---------------------------------------------------------------------
-- 5. Profiles
-- ---------------------------------------------------------------------

insert into public.profiles (id, role, username, full_name) values
  ('00000000-0000-0000-0000-000000000001', 'admin', 'admin01', 'Hostel Admin');

insert into public.profiles (
  id, role, reg_no, full_name, father_name, gender, cnic, department, semester, cgpa,
  guardian_name, guardian_contact, home_city, permanent_address
)
select
  pg_temp.student_uuid(n), 'student', '01-135232-' || n, full_name, father_name, gender,
  cnic, department, semester, cgpa,
  father_name, guardian_contact, home_city, permanent_address
from seed_students
order by n;

-- ---------------------------------------------------------------------
-- 6. Applications (students with a status)
-- ---------------------------------------------------------------------

insert into public.applications (
  student_id, full_name, father_name, gender, cnic, department, semester, cgpa,
  hostel_preference, room_type, expected_stay,
  contact, guardian_name, guardian_contact, home_city, permanent_address,
  medical_needs, status, rejection_reason, created_at, cancellation_requested_at
)
select
  pg_temp.student_uuid(n), full_name, father_name, gender, cnic, department, semester, cgpa,
  hostel_preference, room_type, expected_stay,
  contact, father_name, guardian_contact, home_city, permanent_address,
  medical_needs, status, rejection_reason,
  -- spread over the last few weeks (S1-S7 keep "now")
  case when days_ago = 0 then now()
       else now() - make_interval(days => days_ago, hours => n % 9) end,
  case when status in ('Cancellation Requested', 'Cancelled')
       then now() - make_interval(days => days_ago - 25) end
from seed_students
where status is not null
order by n;

-- ---------------------------------------------------------------------
-- 7. Allocations. Active for Allocated / Cancellation Requested,
--    inactive (history) for Cancelled.
-- ---------------------------------------------------------------------

insert into public.allocations (application_id, student_id, room_id, bed_no, active, created_at)
select
  a.id, a.student_id, r.id, s.bed_no,
  s.status in ('Allocated', 'Cancellation Requested'),
  case when s.days_ago = 0 then now()
       else now() - make_interval(days => s.days_ago - 3) end
from seed_students s
join public.applications a on a.student_id = pg_temp.student_uuid(s.n)
join public.rooms r on r.room_no = s.room_no
where s.room_no is not null
order by s.n;

drop table seed_students;

-- ---------------------------------------------------------------------
-- 8. Occupancy report for all 4 hostels. Expected:
--    Hostel A 5/3/2, Hostel B 4/0/4, Hostel C 20/6/14, Hostel D 20/5/15
-- ---------------------------------------------------------------------

select hostel_name,
       sum(capacity)            as total_capacity,
       sum(occupied)            as occupied,
       sum(capacity - occupied) as vacant
from public.room_status
group by hostel_name
order by hostel_name;
