-- 쥐 키우기 · 비밀번호 바꾸기 (설정 > 계정 > 🔑 비밀번호 바꾸기)
-- Supabase 대시보드 > SQL Editor 에 붙여 넣고 Run 하면 돼요. 여러 번 실행해도 괜찮아요. (setup.sql 다음에)
-- 지금 비밀번호(해시)가 맞을 때만 새 비밀번호(해시)로 바꿔요. 맞으면 true, 틀리면 false.

create or replace function public.jwi_change_pw(p_key text, p_h text, p_new text)
returns boolean
language plpgsql
security definer
set search_path = public, extensions
as $$
begin
  if p_key !~ '^u[0-9a-f]{2,128}$'
     or char_length(p_h) not between 16 and 128
     or char_length(p_new) not between 16 and 128 then
    raise exception 'invalid_input';
  end if;
  update jwi_accounts
     set pw = crypt(p_new, gen_salt('bf'))
   where key = p_key and pw = crypt(p_h, pw);
  return found;
end;
$$;

revoke all on function public.jwi_change_pw(text, text, text) from public;
grant execute on function public.jwi_change_pw(text, text, text) to anon, authenticated;
