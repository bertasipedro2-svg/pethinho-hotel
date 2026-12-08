"use client";
import {useEffect,useMemo,useRef,useState} from "react";
import {getSupabase} from "@/lib/supabase";

type Booking={booking_id:string;starts_at:string;ends_at:string;status:string;pet_name:string;accommodation_name:string|null};
type Availability={accommodation_id:string;accommodation_name:string;capacity:number;occupied_now:number;available_now:number;active:boolean};
type AccommodationCapacity={id:string;capacity:number};
type IntegrityIssue={booking_id:string;issue_code:string;service_name:string|null;service_active:boolean;accommodation_name:string|null;accommodation_active:boolean};
type CapacityAudit={accommodation_id:string;accommodation_name:string;capacity:number;occupied_now:number;available_now:number;audit_code:string};type LifecycleIssue={booking_id:string;issue_code:string;starts_at:string;ends_at:string;status:string};
const fmt=(date:string)=>{const parsed=new Date(date);return Number.isFinite(parsed.getTime())?parsed.toLocaleString("pt-BR",{dateStyle:"short",timeStyle:"short",timeZone:"America/Sao_Paulo"}):"Data indisponível"};
const csvCell=(value:unknown)=>{const raw=String(value??"");const formulaCandidate=raw.trimStart();const safe=/^[=+\-@]/.test(formulaCandidate)?String.fromCharCode(39)+raw:raw;return `"${safe.replaceAll(`"`,`""`)}"`;};
const downloadBookingsCsv=(items:Booking[])=>{if(!items.length||items.some(x=>{const start=new Date(x.starts_at).getTime();const end=new Date(x.ends_at).getTime();const status=typeof x.status==="string"?x.status.trim():"";const accommodationName=typeof x.accommodation_name==="string"?x.accommodation_name.trim():"";return !x.booking_id||!x.pet_name?.trim()||!accommodationName||!Number.isFinite(start)||!Number.isFinite(end)||start>=end||!allowedBookingStatuses.has(status)}))return;const header=["booking_id","pet_name","accommodation_name","starts_at","ends_at","status"];const body=items.map(x=>{const accommodationName=typeof x.accommodation_name==="string"?x.accommodation_name.trim():"";return [x.booking_id,x.pet_name,accommodationName,x.starts_at,x.ends_at,x.status].map(csvCell).join(",")}).join("\r\n");const csv="\uFEFF"+header.join(",")+"\r\n"+body;const blob=new Blob([csv],{type:"text/csv;charset=utf-8"});const url=URL.createObjectURL(blob);const link=document.createElement("a");link.href=url;link.download=`pethinho-bookings-${new Date().toISOString().slice(0,10)}.csv`;link.rel="noopener";document.body.appendChild(link);link.click();link.remove();URL.revokeObjectURL(url)};
const labels:Record<string,string>={pending:"Pendente",approved:"Aprovada",awaiting_payment:"Aguardando pagamento",confirmed:"Confirmada",checked_in:"Hospedado",checked_out:"Check-out",completed:"Concluída",cancelled:"Cancelada",no_show:"Não compareceu"};
const allowedBookingStatuses=new Set(Object.keys(labels));
export default function Admin(){
 const loadRequestRef=useRef(0); const[allowed,setAllowed]=useState(false),[rows,setRows]=useState<Booking[]>([]);
 const[loading,setLoading]=useState(true),[msg,setMsg]=useState("Verificando permissões...");
 const[refresh,setRefresh]=useState(0),[truncated,setTruncated]=useState(false);
 const[readiness,setReadiness]=useState<{accommodations:number;services:number}|null>(null),[lastUpdated,setLastUpdated]=useState<string|null>(null);
 const[availability,setAvailability]=useState<Availability[]>([]),[integrityIssues,setIntegrityIssues]=useState<IntegrityIssue[]>([]),[capacityAudit,setCapacityAudit]=useState<CapacityAudit[]>([]),[lifecycleIssues,setLifecycleIssues]=useState<LifecycleIssue[]>([]),[activeAccommodationIds,setActiveAccommodationIds]=useState<Set<string>>(new Set()),[activeAccommodationNames,setActiveAccommodationNames]=useState<Map<string,string>>(new Map()),[activeAccommodationCapacities,setActiveAccommodationCapacities]=useState<Map<string,number>>(new Map()),[statusFilter,setStatusFilter]=useState("all"),[windowFilter,setWindowFilter]=useState("all");
 const[now,setNow]=useState(()=>Date.now());
 useEffect(()=>{const timer=window.setInterval(()=>setNow(Date.now()),60_000);return()=>window.clearInterval(timer)},[]);
 useEffect(()=>{const timer=window.setInterval(()=>{if(document.visibilityState==="visible")setRefresh(n=>n+1)},5*60_000);return()=>window.clearInterval(timer)},[]);
 const lastUpdatedMs=lastUpdated?new Date(lastUpdated).getTime():NaN;
 const freshnessInvalid=!Number.isFinite(lastUpdatedMs)||lastUpdatedMs>now||now-lastUpdatedMs>5*60*1000;
 const staleData=freshnessInvalid;
 useEffect(()=>{
  const db=getSupabase();
  const {data:{subscription}}=db.auth.onAuthStateChange(event=>{
   if(event==="SIGNED_IN"||event==="SIGNED_OUT"||event==="USER_UPDATED"||event==="TOKEN_REFRESHED"){
    loadRequestRef.current+=1;
    setAllowed(false);setRows([]);setReadiness(null);setAvailability([]);setIntegrityIssues([]);setCapacityAudit([]);setLifecycleIssues([]);setActiveAccommodationIds(new Set());setActiveAccommodationNames(new Map());setActiveAccommodationCapacities(new Map());setLastUpdated(null);setTruncated(false);setLoading(true);setRefresh(n=>n+1);
   }
  });
  const revalidate=()=>{
   if(document.visibilityState!=="visible")return;
   setAllowed(false);setRows([]);setReadiness(null);setAvailability([]);setIntegrityIssues([]);setCapacityAudit([]);setLifecycleIssues([]);setActiveAccommodationIds(new Set());setActiveAccommodationNames(new Map());setActiveAccommodationCapacities(new Map());setLastUpdated(null);setTruncated(false);setLoading(true);setRefresh(n=>n+1);
  };
  document.addEventListener("visibilitychange",revalidate);
  return()=>{subscription.unsubscribe();document.removeEventListener("visibilitychange",revalidate)};
 },[]);
 useEffect(()=>{
  let active=true;
  async function load(){
   const requestId=++loadRequestRef.current;
   const isCurrent=()=>active&&requestId===loadRequestRef.current;
   if(isCurrent()){setLoading(true);setAllowed(false);setRows([]);setReadiness(null);setCapacityAudit([]);setActiveAccommodationIds(new Set());setActiveAccommodationNames(new Map());setActiveAccommodationCapacities(new Map());setLastUpdated(null);setTruncated(false);setMsg("Verificando permissões...");}
   try{
    const db=getSupabase();
    const{data:{user},error:authError}=await db.auth.getUser();
    if(authError)throw authError;
    if(!user){if(isCurrent())setMsg("Faça login para acessar o painel.");return}
    const{data:role,error:roleError}=await db.from("staff_roles").select("role").eq("user_id",user.id).maybeSingle();
    if(roleError)throw roleError;
    if(!role||!["admin","staff"].includes(role.role)){if(isCurrent())setMsg("Acesso restrito à equipe autorizada.");return}
    const [accommodationsResult,servicesResult,availabilityResult,integrityResult,capacityAuditResult,lifecycleIssuesResult]=await Promise.all([
     db.from("accommodations").select("id,name,capacity",{count:"exact"}).eq("active",true),
     db.from("services").select("id",{count:"exact",head:true}).eq("active",true),
     db.from("accommodation_availability").select("accommodation_id,accommodation_name,capacity,occupied_now,available_now,active").order("accommodation_name",{ascending:true}),
     db.from("admin_booking_integrity_issues").select("booking_id,issue_code,service_name,service_active,accommodation_name,accommodation_active").limit(100),
     db.from("admin_accommodation_capacity_audit").select("accommodation_id,accommodation_name,capacity,occupied_now,available_now,audit_code").order("accommodation_name",{ascending:true}),
     db.from("admin_booking_lifecycle_issues").select("booking_id,issue_code,starts_at,ends_at,status").limit(100),
    ]);
    if(accommodationsResult.error)throw accommodationsResult.error;
    if(servicesResult.error)throw servicesResult.error;
    if(availabilityResult.error)throw availabilityResult.error;
    if(integrityResult.error)throw integrityResult.error;
    if(capacityAuditResult.error)throw capacityAuditResult.error;if(lifecycleIssuesResult.error)throw lifecycleIssuesResult.error;
    const all:Booking[]=[]; const pageSize=500; let hasMore=true;
    while(hasMore&&all.length<10000){
     const{data,error}=await db.from("booking_calendar").select("booking_id,starts_at,ends_at,status,pet_name,accommodation_name").order("starts_at",{ascending:false}).order("booking_id",{ascending:false}).range(all.length,all.length+pageSize-1);
     if(error)throw error; all.push(...(data||[])); hasMore=(data||[]).length===pageSize;
    }
    if(!isCurrent())return;
    const {data:{user:currentUser},error:currentAuthError}=await db.auth.getUser();
    if(currentAuthError)throw currentAuthError;
    if(!currentUser||currentUser.id!==user.id)throw new Error("Sessão alterada. Atualize o painel.");
    const {data:currentRole,error:currentRoleError}=await db.from("staff_roles").select("role").eq("user_id",currentUser.id).maybeSingle();
    if(currentRoleError)throw currentRoleError;
    if(!currentRole||!["admin","staff"].includes(currentRole.role))throw new Error("Acesso administrativo revogado.");
    if(isCurrent()){setAllowed(true);setRows(all);setTruncated(hasMore);setReadiness({accommodations:accommodationsResult.count??0,services:servicesResult.count??0});setActiveAccommodationIds(new Set((accommodationsResult.data||[]).map(x=>typeof x.id==="string"?x.id.trim():"")));setActiveAccommodationNames(new Map((accommodationsResult.data||[]).flatMap(x=>{const id=typeof x.id==="string"?x.id.trim():"";const name=typeof x.name==="string"?x.name.trim():"";return id&&name?[[id,name] as [string,string]]:[]})));setActiveAccommodationCapacities(new Map((accommodationsResult.data||[]).flatMap(x=>{const id=typeof x.id==="string"?x.id.trim():"";const capacity=typeof x.capacity==="number"?x.capacity:NaN;return id&&Number.isFinite(capacity)?[[id,capacity] as [string,number]]:[]})));setAvailability((availabilityResult.data||[]) as Availability[]);setIntegrityIssues((integrityResult.data||[]) as IntegrityIssue[]);setCapacityAudit((capacityAuditResult.data||[]) as CapacityAudit[]);setLifecycleIssues((lifecycleIssuesResult.data||[]) as LifecycleIssue[]);setLastUpdated(new Date().toISOString());setMsg("");}
   }catch{if(isCurrent()){setAllowed(false);setRows([]);setReadiness(null);setAvailability([]);setIntegrityIssues([]);setCapacityAudit([]);setLifecycleIssues([]);setActiveAccommodationIds(new Set());setActiveAccommodationNames(new Map());setActiveAccommodationCapacities(new Map());setLastUpdated(null);setTruncated(false);setMsg("Não foi possível carregar o painel administrativo. Tente novamente.");}}
   finally{if(isCurrent())setLoading(false)}
  }
  void load(); return()=>{active=false};
 },[refresh]);
 const visibleRows=useMemo(()=>{const currentNow=now;const end=windowFilter==="7"?currentNow+7*86400000:windowFilter==="30"?currentNow+30*86400000:null;return rows.filter(row=>{const startsAt=new Date(row.starts_at).getTime();const normalizedStatus=typeof row.status==="string"?row.status.trim():"";return (statusFilter==="all"||normalizedStatus===statusFilter)&&(!end||(Number.isFinite(startsAt)&&startsAt>=currentNow&&startsAt<=end));});},[rows,statusFilter,windowFilter,now]);
 const availabilityInvalid=useMemo(()=>{const ids=new Set<string>();return availability.some(x=>{const accommodationId=typeof x.accommodation_id==="string"?x.accommodation_id.trim():"";const malformedIdentity=!accommodationId||typeof x.accommodation_name!=="string"||!x.accommodation_name.trim()||typeof x.active!=="boolean";const duplicate=!malformedIdentity&&ids.has(accommodationId);if(!malformedIdentity)ids.add(accommodationId);return malformedIdentity||duplicate||[x.capacity,x.occupied_now,x.available_now].some(value=>typeof value!=="number"||!Number.isFinite(value))||x.capacity<0||x.occupied_now<0||x.available_now<0||x.occupied_now+x.available_now!==x.capacity})},[availability]);
 const bookingInvalid=useMemo(()=>{const ids=new Set<string>();return rows.some(row=>{const bookingId=typeof row.booking_id==="string"?row.booking_id.trim():"";const normalizedStatus=typeof row.status==="string"?row.status.trim():"";const validStartText=typeof row.starts_at==="string"&&row.starts_at.trim().length>0;const validEndText=typeof row.ends_at==="string"&&row.ends_at.trim().length>0;const start=new Date(row.starts_at).getTime();const end=new Date(row.ends_at).getTime();const normalizedAccommodationName=typeof row.accommodation_name==="string"?row.accommodation_name.trim():"";const validAccommodationText=normalizedAccommodationName.length>0;const expectedAccommodationName=normalizedAccommodationName&&activeAccommodationNames.size>0?[...activeAccommodationNames.values()].find(name=>name===normalizedAccommodationName)||"":"";const accommodationNameMismatch=validAccommodationText&&activeAccommodationNames.size>0&&!expectedAccommodationName;const invalid=!bookingId||ids.has(bookingId)||!normalizedStatus||!allowedBookingStatuses.has(normalizedStatus)||typeof row.pet_name!=="string"||!row.pet_name.trim()||!validAccommodationText||accommodationNameMismatch||!validStartText||!validEndText||!Number.isFinite(start)||!Number.isFinite(end)||start>=end;if(bookingId)ids.add(bookingId);return invalid})},[rows,activeAccommodationNames]); const bookingOverlap=useMemo(()=>{const activeRows=rows.filter(row=>["pending","approved","awaiting_payment","confirmed","checked_in"].includes(typeof row.status==="string"?row.status.trim():""));const seen=new Set<string>();return activeRows.some(row=>{const accommodation=typeof row.accommodation_name==="string"?row.accommodation_name.trim():"";const start=new Date(row.starts_at).getTime();const end=new Date(row.ends_at).getTime();if(!accommodation||!Number.isFinite(start)||!Number.isFinite(end)||start>=end)return false;const key=`${accommodation}|${start}|${end}`;if(seen.has(key))return true;seen.add(key);return activeRows.some(other=>{if(other.booking_id===row.booking_id)return false;const otherAccommodation=typeof other.accommodation_name==="string"?other.accommodation_name.trim():"";const otherStart=new Date(other.starts_at).getTime();const otherEnd=new Date(other.ends_at).getTime();return otherAccommodation===accommodation&&Number.isFinite(otherStart)&&Number.isFinite(otherEnd)&&otherStart<end&&start<otherEnd;});});},[rows]);
 const bookingOverlapCount=useMemo(()=>{const activeRows=rows.filter(row=>["pending","approved","awaiting_payment","confirmed","checked_in"].includes(typeof row.status==="string"?row.status.trim():""));const pairs=new Set<string>();for(const row of activeRows){const accommodation=typeof row.accommodation_name==="string"?row.accommodation_name.trim():"";const start=new Date(row.starts_at).getTime();const end=new Date(row.ends_at).getTime();if(!accommodation||!Number.isFinite(start)||!Number.isFinite(end)||start>=end)continue;for(const other of activeRows){if(other.booking_id===row.booking_id)continue;const otherAccommodation=typeof other.accommodation_name==="string"?other.accommodation_name.trim():"";const otherStart=new Date(other.starts_at).getTime();const otherEnd=new Date(other.ends_at).getTime();if(otherAccommodation===accommodation&&Number.isFinite(otherStart)&&Number.isFinite(otherEnd)&&otherStart<end&&start<otherEnd){pairs.add([row.booking_id,other.booking_id].sort().join("|"));}}}return pairs.size;},[rows]);
 const availabilityReady=availability.some(x=>x.active);
 const activeAvailability=availability.filter(x=>x.active);
 const activeAvailabilityIds=new Set(activeAvailability.map(x=>typeof x.accommodation_id==="string"?x.accommodation_id.trim():""));
 const availabilityCoverageInvalid=!readiness||activeAvailability.length!==readiness.accommodations||activeAvailabilityIds.size!==activeAvailability.length||activeAvailabilityIds.has("")||activeAccommodationIds.size!==readiness.accommodations||[...activeAccommodationIds].some(id=>!activeAvailabilityIds.has(id))||[...activeAvailabilityIds].some(id=>!activeAccommodationIds.has(id));
 const availabilityNameMismatch=activeAvailability.some(x=>{const id=typeof x.accommodation_id==="string"?x.accommodation_id.trim():"";const name=typeof x.accommodation_name==="string"?x.accommodation_name.trim():"";return !!id&&!!name&&activeAccommodationNames.has(id)&&activeAccommodationNames.get(id)!==name;});
 const availabilityCapacityMismatch=activeAvailability.some(x=>{const id=typeof x.accommodation_id==="string"?x.accommodation_id.trim():"";return !!id&&activeAccommodationCapacities.has(id)&&activeAccommodationCapacities.get(id)!==x.capacity;});
 const availabilityOperationalInvalid=availabilityCoverageInvalid||availabilityNameMismatch||availabilityCapacityMismatch;
 const readinessInvalid=!readiness||readiness.accommodations===0||readiness.services===0||!availabilityReady||availabilityOperationalInvalid;
 const stats=useMemo(()=>{
  const counts:Record<string,number>={}; for(const row of visibleRows){const normalizedStatus=typeof row.status==="string"?row.status.trim():""; counts[normalizedStatus]=(counts[normalizedStatus]||0)+1;}
  const currentNow=now;
  const upcoming=visibleRows.filter(x=>{const normalizedStatus=typeof x.status==="string"?x.status.trim():"";return ["approved","confirmed"].includes(normalizedStatus)&&new Date(x.starts_at).getTime()>=currentNow&&new Date(x.starts_at).getTime()<currentNow+7*86400000}).sort((a,b)=>a.starts_at.localeCompare(b.starts_at));
  const staying=visibleRows.filter(x=>(typeof x.status==="string"?x.status.trim():"")==="checked_in");
  const invalidStatusCount=visibleRows.filter(x=>{const normalizedStatus=typeof x.status==="string"?x.status.trim():"";return !allowedBookingStatuses.has(normalizedStatus);}).length; return {counts,upcoming,staying,invalidStatusCount};
 },[visibleRows,now]);
 return <main>
  <h1>Painel administrativo</h1>
  {loading?<p role="status">Carregando dados e permissões...</p>:
  !allowed?<p role="alert">{msg}</p>:
  <>
   {readiness&&<section className="card" aria-labelledby="readiness"><h2 id="readiness">Prontidão operacional</h2><p>Acomodações ativas: {readiness.accommodations}. Serviços ativos: {readiness.services}.</p>{(readiness.accommodations===0||readiness.services===0||availability.length===0||availabilityOperationalInvalid||!availabilityReady)&&<p role="alert">Homologação pendente: não há {readiness.accommodations===0?"acomodações ativas":availabilityNameMismatch?"identidade nominal consistente entre acomodações e disponibilidade":availabilityCapacityMismatch?"capacidade do cadastro consistente com a disponibilidade":availabilityCoverageInvalid?"cobertura completa da disponibilidade":!availabilityReady?"disponibilidade ativa retornada":"capacidade validada"}{readiness.services===0?" e serviços ativos":""}. Não liberar reservas comerciais.</p>}<p>Estes indicadores não comprovam capacidade disponível nem autorização para operar; validar conflitos e permissões antes da liberação.</p></section>}
   <p role="status">Resumo de {visibleRows.length} reservas exibidas de {rows.length} acessíveis à equipe. Dados sujeitos às permissões do Supabase; não é um relatório financeiro.</p>{lastUpdated?<p role="status">Última atualização: {fmt(lastUpdated)}{staleData?" — dados possivelmente desatualizados; atualize antes de exportar.":""}</p>:freshnessInvalid?<p role="alert">A consulta ainda não possui um timestamp válido. Atualize os dados antes de exportar.</p>:null}
   {staleData&&<p role="alert">A exportação CSV foi bloqueada porque a consulta está inválida, futura ou tem mais de 5 minutos. Atualize os dados para gerar um relatório recente.</p>}
   {truncated&&<p role="alert">Limite de 10.000 reservas atingido. O exportador CSV foi desativado para evitar gerar um relatório incompleto; refine o filtro ou implemente paginação antes de exportar.</p>}
   {availabilityInvalid&&<p role="alert">A disponibilidade retornada contém valores inconsistentes. A exportação CSV foi bloqueada até a equipe validar a capacidade no banco.</p>}
   {capacityAudit.some(x=>x.audit_code!=="ok")&&<p role="alert">A auditoria de capacidade detectou {capacityAudit.filter(x=>x.audit_code!=="ok").length} acomodação(ões) com inconsistência operacional. A exportação CSV foi bloqueada até a revisão da capacidade no banco.</p>}{integrityIssues.length>0&&<p role="alert">A camada de integridade detectou {integrityIssues.length} ocorrência(s) histórica(s) que exigem revisão antes da homologação: {integrityIssues.map(x=>`${x.issue_code} (${x.booking_id.slice(0,8)})`).join(", ")}.</p>}{bookingInvalid&&<p role="alert">A consulta de reservas contém identificadores duplicados, acomodação não reconhecida, campos obrigatórios ausentes ou intervalos de datas inválidos. A exportação CSV foi bloqueada até a equipe revisar a origem dos dados.</p>}{bookingOverlap&&<p role="alert">Foram detectados {bookingOverlapCount} conflito(s) de horário entre reservas ativas na mesma acomodação. A exportação CSV foi bloqueada até a equipe validar a agenda.</p>}{stats.invalidStatusCount>0&&<p role="alert">Existem {stats.invalidStatusCount} reserva(s) com status fora do catálogo operacional. A exportação CSV permanece bloqueada até a equipe revisar os dados retornados.</p>}
   <div><label htmlFor="status-filter">Filtrar reservas: </label><select id="status-filter" value={statusFilter} onChange={e=>setStatusFilter(e.target.value)}><option value="all">Todas</option>{Object.entries(labels).map(([key,label])=><option key={key} value={key}>{label}</option>)}</select> <label htmlFor="window-filter"> Janela: </label><select id="window-filter" value={windowFilter} onChange={e=>setWindowFilter(e.target.value)}><option value="all">Todas as datas</option><option value="7">Próximos 7 dias</option><option value="30">Próximos 30 dias</option></select></div>
   <div><button type="button" onClick={()=>{setNow(Date.now());setLoading(true);setRefresh(n=>n+1)}} disabled={loading} aria-label="Atualizar dados e permissões">Atualizar dados</button> <button type="button" onClick={()=>downloadBookingsCsv(visibleRows)} disabled={!allowed||loading||visibleRows.length===0||truncated||freshnessInvalid||availabilityInvalid||bookingInvalid||bookingOverlap||stats.invalidStatusCount>0||readinessInvalid} aria-label={truncated?"Exportação desativada porque a consulta está incompleta":freshnessInvalid?"Exportação desativada porque os dados estão inválidos ou desatualizados":stats.invalidStatusCount>0?"Exportação desativada porque há status inválidos":availabilityInvalid?"Exportação desativada porque a disponibilidade está inconsistente":bookingInvalid?"Exportação desativada porque as reservas estão inconsistentes":readinessInvalid?"Exportação desativada porque a homologação operacional está incompleta":"Exportar CSV do filtro"}>{!allowed||loading||truncated||freshnessInvalid||availabilityInvalid||bookingInvalid||bookingOverlap||stats.invalidStatusCount>0||readinessInvalid?"Exportação indisponível":"Exportar CSV do filtro"}</button></div>
   <section className="card" aria-labelledby="availability"><h2 id="availability">Disponibilidade atual</h2>{availability.length===0?<p>Nenhuma acomodação retornada pela consulta segura.</p>:<ul>{availability.map(x=>{const invalid=typeof x.accommodation_id!=="string"||!x.accommodation_id.trim()||typeof x.accommodation_name!=="string"||!x.accommodation_name.trim()||typeof x.active!=="boolean"||[x.capacity,x.occupied_now,x.available_now].some(value=>typeof value!=="number"||!Number.isFinite(value))||x.capacity<0||x.occupied_now<0||x.available_now<0||x.occupied_now+x.available_now!==x.capacity;return <li key={x.accommodation_id}>{invalid?"Dados de disponibilidade inconsistentes — validar no banco":`${x.accommodation_name}: ${x.available_now} vaga(s) disponível(is) de ${x.capacity} — ocupadas agora: ${x.occupied_now}${!x.active?" (inativa)":""}`}</li>})}</ul>}</section>
   <section className="card" aria-labelledby="summary"><h2 id="summary">Resumo por situação</h2><ul>{Object.entries(labels).map(([key,label])=><li key={key}>{label}: {stats.counts[key]||0}</li>)}</ul></section>
   <section className="card" aria-labelledby="staying"><h2 id="staying">Hospedagens em andamento ({stats.staying.length})</h2>{stats.staying.length===0?<p>Nenhum check-in em andamento nesta consulta.</p>:<ul>{stats.staying.map(x=><li key={x.booking_id}>{x.pet_name} — {x.accommodation_name||"Acomodação não atribuída"} — Entrada {fmt(x.starts_at)} — saída prevista {fmt(x.ends_at)}</li>)}</ul>}</section>
   <section className="card" aria-labelledby="upcoming"><h2 id="upcoming">Próximas entradas — 7 dias ({stats.upcoming.length})</h2>{stats.upcoming.length===0?<p>Nenhuma entrada confirmada ou aprovada nesta consulta.</p>:<ul>{stats.upcoming.map(x=><li key={x.booking_id}>{x.pet_name} — {x.accommodation_name||"Acomodação não atribuída"} — {fmt(x.starts_at)} — {labels[typeof x.status==="string"?x.status.trim():""]||"Status indisponível"}</li>)}</ul>}</section>
   <p>Este painel é somente de consulta. Aprovações e transições devem ser executadas pelas funções protegidas do banco após homologação.</p>
  </>}
 </main>;
}
