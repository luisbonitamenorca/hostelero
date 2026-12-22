-- Presupuesto v3 (22-12-2026): la pauta distingue qué servicios abre cada día.
--   cerrado · mediodia (1 servicio) · noche (1 servicio) · mediodia_noche (2 servicios)
-- `abierto` se conserva por compatibilidad (Ratios/recalculo) y se mantiene en sincronía por trigger:
--   - si llega `servicio`, abierto := servicio <> 'cerrado'
--   - si solo llega `abierto` (código antiguo, carga inicial), servicio se deriva: abierto→mediodia, cerrado→cerrado
-- Base futura para ratios por servicio.
alter table pre_pauta add column if not exists servicio text
  check (servicio in ('cerrado','mediodia','noche','mediodia_noche'));
comment on column pre_pauta.servicio is 'Servicios abiertos ese día: cerrado · mediodia · noche · mediodia_noche. abierto se mantiene en sincronía por trigger.';

-- Relleno de lo existente: cerrado si no abre; 2 servicios si el horario cargado cierra a las 21:00 o más tarde; si no, mediodía.
update pre_pauta set servicio = case when not abierto then 'cerrado'
                                     when hora_cierre is not null and hora_cierre >= time '21:00' then 'mediodia_noche'
                                     else 'mediodia' end
 where servicio is null;
alter table pre_pauta alter column servicio set not null;

create or replace function pre_pauta_sync_servicio() returns trigger language plpgsql as $$
begin
  if tg_op = 'INSERT' then
    if new.servicio is null then new.servicio := case when new.abierto then 'mediodia' else 'cerrado' end;
    else new.abierto := new.servicio <> 'cerrado'; end if;
  else
    if new.servicio is distinct from old.servicio then new.abierto := new.servicio <> 'cerrado';
    elsif new.abierto is distinct from old.abierto then
      new.servicio := case when not new.abierto then 'cerrado' when old.servicio = 'cerrado' then 'mediodia' else old.servicio end;
    end if;
  end if;
  return new;
end $$;
drop trigger if exists trg_pre_pauta_sync_servicio on pre_pauta;
create trigger trg_pre_pauta_sync_servicio before insert or update on pre_pauta
  for each row execute function pre_pauta_sync_servicio();
