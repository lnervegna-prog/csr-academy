-- ============================================================================
-- Outbound Academy: allow day slots 21-30
--
-- Run ONCE in Supabase: SQL Editor -> New query -> paste all of this -> Run.
--
-- Why: progress, drill_attempts and signoffs only accepted days 1-20.
--   Days 1-13  = CSR book
--   Days 17-20 = Happy Check track
--   Days 21-25 = Outbound Academy (Days 1-4 + Scenario Lab)
--   Days 26-30 = spare for a future track
--
-- What it does: swaps the "day between 1 and 20" rule for "day between 1 and 30"
-- on those three tables. It does not touch, move or delete any existing rows.
-- Safe to run twice.
-- ============================================================================

do $$
declare r record;
begin
  for r in
    select c.conrelid::regclass as tbl, c.conname
      from pg_constraint c
     where c.contype = 'c'
       and c.conrelid in ('public.progress'::regclass,
                          'public.drill_attempts'::regclass,
                          'public.signoffs'::regclass)
       and pg_get_constraintdef(c.oid) ~ 'day\s*>=\s*1'
       and pg_get_constraintdef(c.oid) ~ 'day\s*<=\s*(20|30)'
  loop
    execute format('alter table %s drop constraint %I', r.tbl, r.conname);
  end loop;
end $$;

alter table public.progress       add constraint progress_day_check       check (day between 1 and 30);
alter table public.drill_attempts add constraint drill_attempts_day_check check (day between 1 and 30);
alter table public.signoffs       add constraint signoffs_day_check       check (day between 1 and 30);

-- Check it worked: you should see three rows, each ending in "<= 30".
select conrelid::regclass as table_name, pg_get_constraintdef(oid) as rule
  from pg_constraint
 where contype = 'c'
   and conrelid in ('public.progress'::regclass,
                    'public.drill_attempts'::regclass,
                    'public.signoffs'::regclass)
   and pg_get_constraintdef(oid) ~ 'day\s*>=';
