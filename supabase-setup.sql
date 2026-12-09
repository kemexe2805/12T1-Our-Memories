create table if not exists public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    full_name text not null default 'Thành viên 12T1',
    status text not null default 'approved'
);

alter table public.profiles
    add column if not exists full_name text not null default 'Thành viên 12T1',
    add column if not exists status text not null default 'approved';

update public.profiles set status = 'approved' where status is distinct from 'approved';

-- Automatically confirm email for every newly registered account.
-- This removes the email-confirmation waiting step for the class website.
update auth.users
set email_confirmed_at = coalesce(email_confirmed_at, now()),
    updated_at = now()
where email_confirmed_at is null;

create or replace function public.auto_confirm_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    update auth.users
    set email_confirmed_at = coalesce(email_confirmed_at, now()),
        updated_at = now()
    where id = new.id;
    return new;
end;
$$;

drop trigger if exists auto_confirm_auth_user on auth.users;
create trigger auto_confirm_auth_user
    after insert on auth.users
    for each row
    execute function public.auto_confirm_auth_user();

alter table public.profiles enable row level security;
revoke all on table public.profiles from anon, authenticated;
grant select, insert on table public.profiles to authenticated;

drop policy if exists "Members can read their own profile record" on public.profiles;
create policy "Members can read their own profile record"
    on public.profiles
    for select
    to authenticated
    using (id = (select auth.uid()));

drop policy if exists "Members can create their own profile" on public.profiles;
create policy "Members can create their own profile"
    on public.profiles
    for insert
    to authenticated
    with check (
        id = (select auth.uid())
        and status = 'approved'
    );

create or replace function public.enforce_profile_insert()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    if auth.role() = 'authenticated' then
        new.id = auth.uid();
        new.status = 'approved';
    end if;
    return new;
end;
$$;

drop trigger if exists enforce_profile_insert on public.profiles;
create trigger enforce_profile_insert
    before insert on public.profiles
    for each row
    execute function public.enforce_profile_insert();

create table if not exists public.class_members (
    member_no smallint primary key check (member_no between 1 and 39),
    auth_user_id uuid unique references auth.users(id) on delete set null,
    display_name text not null check (char_length(btrim(display_name)) between 1 and 80),
    role text not null default 'Thành viên',
    bio text not null default '' check (char_length(bio) <= 240),
    avatar_path text,
    updated_at timestamptz not null default now()
);

alter table public.class_members
    drop constraint if exists class_members_member_no_check;
alter table public.class_members
    add constraint class_members_member_no_check
    check (member_no between 1 and 39);

insert into public.class_members (member_no, display_name, role) values
    (1, 'Lê Bảo Ngọc', 'Lớp trưởng'),
    (2, 'Phan Ngọc Chắt', 'Lớp phó'),
    (3, 'Nguyễn Khánh Duy', 'Bí thư'),
    (4, 'Đặng Tâm Như', 'Phó văn nghệ'),
    (5, 'Trần Phát', 'Thành viên'),
    (6, 'Võ Quốc Bảo', 'Thành viên'),
    (7, 'Phan Huỳnh Biên', 'Thủ quỹ'),
    (8, 'Trịnh Thị Kim Cương', 'Thành viên'),
    (9, 'Đoàn Quốc Đảm', 'Thành viên'),
    (10, 'Trương Văn Đồng', 'Thành viên'),
    (11, 'Lý Quốc Hội', 'Thành viên'),
    (12, 'Phan Bùi Đức Huy', 'Thành viên'),
    (13, 'Nguyễn Ngọc Huyền', 'Tổ trưởng tổ 2'),
    (14, 'Quách Nguyễn Hữu Lộc', 'Tổ trưởng tổ 1'),
    (15, 'Bùi Yến Nhi', 'Thành viên'),
    (16, 'Lâm Thoại Như', 'Thành viên'),
    (17, 'Lê Trần Ái Như', 'Thành viên'),
    (18, 'Lư Ý Như', 'Thành viên'),
    (19, 'Nguyễn Yến Như', 'Thành viên'),
    (20, 'Lê Minh Nhứt', 'Thành viên'),
    (21, 'Đặng Trường Phát', 'Thành viên'),
    (22, 'Dương Phong Phú', 'Thành viên'),
    (23, 'Huỳnh Minh Phú', 'Tổ trưởng tổ 3'),
    (24, 'Lê Thái Phú', 'Thành viên'),
    (25, 'Nguyễn Chúc Quỳnh', 'Thành viên'),
    (26, 'Phan Như Quỳnh', 'Thành viên'),
    (27, 'Phan Như Quỳnh', 'Thành viên'),
    (28, 'Nguyễn Trần Quốc Thịnh', 'Thành viên'),
    (29, 'Nguyễn Minh Thư', 'Thành viên'),
    (30, 'Nguyễn Thị Anh Thư', 'Thành viên'),
    (31, 'Trịnh Hoài Thương', 'Thành viên'),
    (32, 'Trịnh Thị Thùy Trân', 'Tổ trưởng tổ 4'),
    (33, 'Ngô Tú Trinh', 'Thành viên'),
    (34, 'Nguyễn Thanh Tuyền', 'Thành viên'),
    (35, 'Trần Thảo Uyên', 'Thành viên'),
    (36, 'Dương Bảo Vy', 'Thành viên'),
    (37, 'Lê Thảo Vy', 'Thành viên'),
    (38, 'Phạm Ngọc Yến', 'Thành viên'),
    (39, 'Lê Loan Anh', 'Giáo viên chủ nhiệm')
on conflict (member_no) do nothing;

update public.class_members
set display_name = 'Phan Huỳnh Biên',
    role = 'Thủ quỹ'
where member_no = 7;
update public.class_members
set display_name = 'Quách Nguyễn Hữu Lộc',
    role = 'Tổ trưởng tổ 1'
where member_no = 14;
update public.class_members
set display_name = 'Lê Loan Anh',
    role = 'Giáo viên chủ nhiệm'
where member_no = 39;

alter table public.class_members enable row level security;
revoke all on table public.class_members from anon, authenticated;
grant select on table public.class_members to authenticated;
grant update (display_name, bio, avatar_path)
    on table public.class_members to authenticated;

drop policy if exists "Members can read their own profile" on public.class_members;
create policy "Members can read their own profile"
    on public.class_members
    for select
    to authenticated
    using (auth_user_id = (select auth.uid()));

drop policy if exists "Members can update their own profile" on public.class_members;
create policy "Members can update their own profile"
    on public.class_members
    for update
    to authenticated
    using (auth_user_id = (select auth.uid()))
    with check (
        auth_user_id = (select auth.uid())
        and (
            avatar_path is null
            or split_part(avatar_path, '/', 1) = (select auth.uid())::text
        )
    );

create or replace function public.set_class_member_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

drop trigger if exists set_class_member_updated_at on public.class_members;
create trigger set_class_member_updated_at
    before update on public.class_members
    for each row
    execute function public.set_class_member_updated_at();

create or replace function public.claim_class_member(p_member_no smallint)
returns public.class_members
language plpgsql
security definer
set search_path = ''
as $$
declare
    linked_member public.class_members;
    selected_member public.class_members;
begin
    if auth.uid() is null then
        raise exception 'Bạn phải đăng nhập.';
    end if;

    select *
    into linked_member
    from public.class_members
    where auth_user_id = auth.uid();

    if found then
        insert into public.profiles (id, full_name, status)
        values (auth.uid(), linked_member.display_name, 'approved')
        on conflict (id) do update
        set full_name = excluded.full_name,
            status = 'approved';
        return linked_member;
    end if;

    select *
    into selected_member
    from public.class_members
    where member_no = p_member_no
    for update;

    if not found then
        raise exception 'Tên thành viên không hợp lệ.';
    end if;

    if selected_member.auth_user_id is not null
       and selected_member.auth_user_id <> auth.uid() then
        raise exception 'Tên thành viên này đã được tài khoản khác sử dụng.';
    end if;

    update public.class_members
    set auth_user_id = auth.uid(),
        updated_at = now()
    where member_no = p_member_no
    returning * into linked_member;

    insert into public.profiles (id, full_name, status)
    values (auth.uid(), linked_member.display_name, 'approved')
    on conflict (id) do update
    set full_name = excluded.full_name,
        status = 'approved';

    return linked_member;
end;
$$;

revoke all on function public.claim_class_member(smallint) from public;
grant execute on function public.claim_class_member(smallint) to authenticated;

create or replace view public.class_directory
with (security_invoker = false)
as
select member_no, display_name, role, bio, avatar_path
from public.class_members;

grant select on public.class_directory to anon, authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
    'class-avatars',
    'class-avatars',
    true,
    20971520,
    array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can view class avatars" on storage.objects;
create policy "Public can view class avatars"
    on storage.objects
    for select
    to public
    using (bucket_id = 'class-avatars');

drop policy if exists "Members can upload their own class avatar" on storage.objects;
create policy "Members can upload their own class avatar"
    on storage.objects
    for insert
    to authenticated
    with check (
        bucket_id = 'class-avatars'
        and (storage.foldername(name))[1] = (select auth.uid())::text
    );

drop policy if exists "Members can replace their own class avatar" on storage.objects;
create policy "Members can replace their own class avatar"
    on storage.objects
    for update
    to authenticated
    using (
        bucket_id = 'class-avatars'
        and (storage.foldername(name))[1] = (select auth.uid())::text
    )
    with check (
        bucket_id = 'class-avatars'
        and (storage.foldername(name))[1] = (select auth.uid())::text
    );

drop policy if exists "Members can delete their own class avatar" on storage.objects;
create policy "Members can delete their own class avatar"
    on storage.objects
    for delete
    to authenticated
    using (
        bucket_id = 'class-avatars'
        and (storage.foldername(name))[1] = (select auth.uid())::text
    );

-- Accounts choose their class member by member_no through claim_class_member().
-- Public class memories. Signed-in members may upload.
create table if not exists public.class_memories (
    id uuid primary key default gen_random_uuid(),
    owner_id uuid not null references auth.users(id) on delete cascade,
    title text not null check (char_length(btrim(title)) between 1 and 150),
    caption text not null default '' check (char_length(caption) <= 500),
    media_path text not null unique,
    media_type text not null check (media_type in ('image', 'video')),
    created_at timestamptz not null default now()
);

alter table public.class_memories
    drop constraint if exists class_memories_title_check,
    drop constraint if exists class_memories_caption_check;
alter table public.class_memories
    add constraint class_memories_title_check
        check (char_length(btrim(title)) between 1 and 150),
    add constraint class_memories_caption_check
        check (char_length(caption) <= 500);

alter table public.class_memories enable row level security;
revoke all on table public.class_memories from anon, authenticated;
grant select (id, owner_id, title, caption, media_path, media_type, created_at)
    on table public.class_memories to anon, authenticated;
grant insert (owner_id, title, caption, media_path, media_type)
    on table public.class_memories to authenticated;
grant delete on table public.class_memories to authenticated;

drop policy if exists "Anyone can view class memories" on public.class_memories;
create policy "Anyone can view class memories"
    on public.class_memories
    for select
    to public
    using (true);

drop policy if exists "Approved members can add class memories" on public.class_memories;
create policy "Approved members can add class memories"
    on public.class_memories
    for insert
    to authenticated
    with check (
        owner_id = (select auth.uid())
        and split_part(media_path, '/', 1) = (select auth.uid())::text
    );

drop policy if exists "Members can delete their own class memories" on public.class_memories;
create policy "Members can delete their own class memories"
    on public.class_memories
    for delete
    to authenticated
    using (owner_id = (select auth.uid()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
    'class-memories',
    'class-memories',
    true,
    209715200,
    array['image/jpeg', 'image/png', 'image/webp', 'video/mp4', 'video/webm', 'video/quicktime']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can view class memory files" on storage.objects;
create policy "Public can view class memory files"
    on storage.objects
    for select
    to public
    using (bucket_id = 'class-memories');

drop policy if exists "Approved members can upload class memory files" on storage.objects;
create policy "Approved members can upload class memory files"
    on storage.objects
    for insert
    to authenticated
    with check (
        bucket_id = 'class-memories'
        and (storage.foldername(name))[1] = (select auth.uid())::text
    );

drop policy if exists "Members can remove unlinked class memory files" on storage.objects;
drop policy if exists "Members can delete their own class memory files" on storage.objects;
create policy "Members can delete their own class memory files"
    on storage.objects
    for delete
    to authenticated
    using (
        bucket_id = 'class-memories'
        and (storage.foldername(name))[1] = (select auth.uid())::text
    );
create policy "Members can remove unlinked class memory files"
    on storage.objects
    for delete
    to authenticated
    using (
        bucket_id = 'class-memories'
        and (storage.foldername(name))[1] = (select auth.uid())::text
        and not exists (
            select 1
            from public.class_memories
            where media_path = storage.objects.name
        )
    );
