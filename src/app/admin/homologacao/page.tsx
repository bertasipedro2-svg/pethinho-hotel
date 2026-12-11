"use client";

import {useCallback,useEffect,useMemo,useRef,useState} from "react";
import {getSupabase} from "@/lib/supabase";

type IntegrityIssue={
  booking_id:string;
  status:string;
  starts_at:string;
  ends_at:string;
  service_name:string|null;
  service_active:boolean;
  accommodation_name:string|null;
  accommodation_active:boolean;
  issue_code:string;
};


type Service={id:string;name:string;active:boolean;price_cents:number|null;duration_minutes:number|null};

type BookingWriteReadiness={
  rls_enabled:boolean;
  authenticated_insert_policies:number;
  authenticated_update_policies:number;
  authenticated_delete_policies:number;
  anon_write_policies:number;
};

type Gate={
  readiness_issue_count:number;
  integrity_issue_count:number;
  historical_issue_count:number;
  capacity_issue_count:number;
  lifecycle_issue_count:number;
  checkin_checkout_issue_count:number;
  calendar_issue_count:number;
  finance_issue_count:number;
  active_accommodations:number;
  active_capacity:number;
  active_services:number;
  blocking_issue_count:number;
  operational_gate_passed:boolean;
  reservations_activation_allowed:boolean;
  manual_release_required:boolean;
  reservations_lock_reason:string;
};

function remediation(issue:IntegrityIssue){
  if(issue.issue_code==="inactive_service") return "Homologar o serviço associado ou substituir a referência histórica antes de liberar reservas reais.";
  if(issue.issue_code==="inactive_accommodation") return "Reativar a acomodação somente após revisão de capacidade e disponibilidade.";
  return "Revisar a referência operacional no cadastro antes de liberar reservas reais.";
}

function isHistorical(issue:IntegrityIssue){
  return ["completed","cancelled","rejected"].includes(issue.status);
}

export default function AdminHomologacao(){
  const [gate,setGate]=useState<Gate|null>(null);
  const [integrityIssues,setIntegrityIssues]=useState<IntegrityIssue[]>([]);
  const [services,setServices]=useState<Service[]>([]);
  const [bookingWriteReadiness,setBookingWriteReadiness]=useState<BookingWriteReadiness|null>(null);
  const [message,setMessage]=useState("Verificando acesso...");
  const [loading,setLoading]=useState(true);
  const [refreshing,setRefreshing]=useState(false);
  const [lastCheckedAt,setLastCheckedAt]=useState<string|null>(null);
  const [now,setNow]=useState(()=>Date.now());
  const loadRequestRef=useRef(0);
  const invalidateAudit=useCallback(()=>{setGate(null);setIntegrityIssues([]);setServices([]);setBookingWriteReadiness(null);setLastCheckedAt(null);setNow(Date.now());},[]);

  const loadData=useCallback(async()=>{
    const requestId=++loadRequestRef.current;
    const db=getSupabase();
    const {data:{user},error:authError}=await db.auth.getUser();
    if(authError)throw authError;
    if(!user){setGate(null);setIntegrityIssues([]);setLastCheckedAt(null);setMessage("Faça login para acessar a homologação.");return;}
    const {data:role,error:roleError}=await db.from("staff_roles").select("role").eq("user_id",user.id).maybeSingle();
    if(roleError)throw roleError;
    if(!role||![ "admin","staff" ].includes(role.role)){setGate(null);setIntegrityIssues([]);setLastCheckedAt(null);setMessage("Acesso restrito à equipe autorizada.");return;}
    const [{data:gateData,error:gateError},{data:issueData,error:issueError},{data:serviceData,error:serviceError},{data:writeData,error:writeError}]=await Promise.all([
      db.from("admin_homologation_gate").select("*").maybeSingle(),
      db.from("admin_booking_integrity_issues").select("*").order("starts_at",{ascending:true}),
      db.from("services").select("id,name,active,price_cents,duration_minutes").order("name",{ascending:true}),
      db.from("admin_booking_write_readiness").select("*").maybeSingle(),
    ]);
    if(gateError)throw gateError;
    if(issueError)throw issueError;
    if(serviceError)throw serviceError;
    if(writeError)throw writeError;
    if(requestId!==loadRequestRef.current)return;
    setGate((gateData||null) as Gate|null);
    setIntegrityIssues((issueData||[]) as IntegrityIssue[]);
    setServices((serviceData||[]) as Service[]);
    setBookingWriteReadiness((writeData||null) as BookingWriteReadiness|null);
    setMessage("");
    const checkedAt = new Date().toISOString();
    setLastCheckedAt(checkedAt);
    setNow(Date.parse(checkedAt));
  },[invalidateAudit]);

  useEffect(()=>{
    const db=getSupabase();
    const {data}=db.auth.onAuthStateChange((event)=>{
      if(event==="SIGNED_OUT"){
        loadRequestRef.current+=1;
        invalidateAudit();
        setMessage("Sessão encerrada. Faça login novamente para acessar a homologação.");
      }
      if(event==="SIGNED_IN"||event==="TOKEN_REFRESHED"){
        void loadData().catch(()=>{
          invalidateAudit();
          setMessage("Não foi possível revalidar a auditoria após a alteração da sessão.");
        });
      }
    });
    return()=>{data.subscription.unsubscribe();loadRequestRef.current+=1;};
  },[invalidateAudit,loadData]);

  useEffect(()=>{
    const refreshClock=()=>setNow(Date.now());
    const refreshOnVisible=()=>{refreshClock();if(document.visibilityState==="visible"){void loadData().catch(()=>{invalidateAudit();setMessage("Não foi possível atualizar a auditoria ao retornar para a aba. A auditoria anterior foi invalidada.");});}};
    const timer=window.setInterval(refreshClock,30_000);
    document.addEventListener("visibilitychange",refreshOnVisible);
    return()=>{
      window.clearInterval(timer);
      document.removeEventListener("visibilitychange",refreshOnVisible);
    };
  },[loadData,invalidateAudit]);

  useEffect(()=>{
    let active=true;
    (async()=>{
      try{await loadData();}
      catch{if(active){setGate(null);setIntegrityIssues([]);setLastCheckedAt(null);setNow(Date.now());setMessage("Não foi possível carregar o bloqueio de homologação. A auditoria anterior foi invalidada.");}}
      finally{if(active)setLoading(false);}
    })();
    return()=>{active=false;loadRequestRef.current+=1;};
  },[loadData]);

  const refresh=async()=>{
    setRefreshing(true);
    try{await loadData();}
    catch{invalidateAudit();setMessage("Não foi possível atualizar a auditoria agora. A auditoria anterior foi invalidada.");}
    finally{setRefreshing(false);}
  };

  const currentIssues=useMemo(()=>integrityIssues.filter(issue=>!isHistorical(issue)),[integrityIssues]);
  const historicalIssues=useMemo(()=>integrityIssues.filter(isHistorical),[integrityIssues]);
  const auditIsFresh=useMemo(()=>lastCheckedAt?now-new Date(lastCheckedAt).getTime()<5*60*1000:false,[lastCheckedAt,now]);
  const catalogIssues=useMemo(()=>{
    const invalid=services.filter(s=>s.active&&(s.price_cents===null||s.price_cents<0||s.duration_minutes===null||s.duration_minutes<=0||!s.name.trim()));
    const groups=new Map<string,Service[]>();
    for(const service of services){const key=service.name.trim().toLocaleLowerCase("pt-BR");const list=groups.get(key)||[];list.push(service);groups.set(key,list);}
    const duplicates=[...groups.values()].filter(list=>list.length>1);
    return {invalid,duplicates,issueCount:invalid.length+duplicates.length};
  },[services]);
  const effectiveReservationsAllowed=Boolean(gate?.reservations_activation_allowed&&catalogIssues.issueCount===0&&auditIsFresh);

  if(loading)return <main><h1>Homologação operacional</h1><p>Carregando...</p></main>;
  if(!gate)return <main><h1>Homologação operacional</h1><p>{message}</p></main>;

  return <main>
    <h1>Homologação operacional</h1>
    <p>{gate.operational_gate_passed?"Gate operacional sem inconsistências detectadas.":"Gate operacional bloqueado até a correção das pendências."}</p>
    <p><strong>Reservas reais:</strong> {effectiveReservationsAllowed?"permitidas":"bloqueadas"}</p>
    {catalogIssues.issueCount>0&&<p role="alert"><strong>Catálogo bloqueante:</strong> {catalogIssues.issueCount} pendência(s) impedem qualquer liberação manual até a correção.</p>}
    {bookingWriteReadiness&&<p role="alert"><strong>Escrita de reservas:</strong> {bookingWriteReadiness.anon_write_policies===0&&bookingWriteReadiness.authenticated_insert_policies===0&&bookingWriteReadiness.authenticated_update_policies===0?"bloqueada por padrão até homologação do fluxo autenticado":"requer revisão das policies antes da liberação"}.</p>}
    {!auditIsFresh&&<p role="alert"><strong>Auditoria expirada:</strong> atualize a verificação antes de qualquer decisão administrativa.</p>}
    <p><strong>Liberação manual obrigatória:</strong> {gate.manual_release_required?"sim":"não"}</p>
    <p><strong>Motivo do bloqueio:</strong> {gate.reservations_lock_reason}</p>
    <p>{lastCheckedAt?<><span>Última verificação: </span><time dateTime={lastCheckedAt}>{new Date(lastCheckedAt).toLocaleString("pt-BR")}</time></>:""}</p>
    <p aria-live="polite"><strong>Auditoria válida para decisão:</strong> {auditIsFresh?"sim":"não — atualize antes de qualquer decisão manual"}</p>
    {!auditIsFresh&&<p role="alert">A auditoria tem mais de 5 minutos ou ainda não foi concluída. Reservas reais continuam bloqueadas até uma nova verificação.</p>}
    <button type="button" onClick={refresh} disabled={refreshing} aria-busy={refreshing}>{refreshing?"Atualizando...":"Atualizar auditoria"}</button>
    <ul>
      <li>Bloqueios totais: {gate.blocking_issue_count}</li>
      <li>Acomodações ativas: {gate.active_accommodations}</li>
      <li>Capacidade ativa: {gate.active_capacity}</li>
      <li>Serviços ativos: {gate.active_services}</li>
      <li>Pendências do catálogo: {catalogIssues.issueCount}</li>
      <li>Policies de escrita autenticada: INSERT {bookingWriteReadiness?.authenticated_insert_policies??0} / UPDATE {bookingWriteReadiness?.authenticated_update_policies??0}</li>
      <li>Policies de escrita anon: {bookingWriteReadiness?.anon_write_policies??0}</li>
      <li>Prontidão: {gate.readiness_issue_count}</li>
      <li>Integridade de reservas atuais: {gate.integrity_issue_count}</li>
      <li>Inconsistências históricas: {gate.historical_issue_count}</li>
      <li>Capacidade: {gate.capacity_issue_count}</li>
      <li>Ciclo check-in/check-out: {gate.checkin_checkout_issue_count}</li>
      <li>Calendário: {gate.calendar_issue_count}</li>
      <li>Financeiro: {gate.finance_issue_count}</li>
    </ul>
    {(catalogIssues.invalid.length>0||catalogIssues.duplicates.length>0)&&<section>
      <h2>Catálogo de serviços</h2>
      <p role="alert">O catálogo ainda não está pronto para reservas reais. Corrija os itens abaixo no cadastro administrativo.</p>
      {catalogIssues.invalid.length>0&&<ul>{catalogIssues.invalid.map(service=><li key={service.id}><strong>{service.name||"Sem nome"}</strong>: {service.price_cents===null||service.price_cents<0?"preço inválido; ":""}{service.duration_minutes===null||service.duration_minutes<=0?"duração inválida; ":""}{service.active?"ativo":"inativo"}.</li>)}</ul>}
      {catalogIssues.duplicates.length>0&&<ul>{catalogIssues.duplicates.map(group=><li key={group[0].id}>Nome duplicado: {group.map(service=>service.name).join(" / ")}.</li>)}</ul>}
    </section>}
    {currentIssues.length===0&&<p role="status"><strong>Nenhum bloqueio atual de reservas.</strong> A operação segue sem inconsistências detectadas, mas a liberação manual continua obrigatória.</p>}
    {currentIssues.length>0&&<section>
      <h2>Bloqueios atuais de reservas</h2>
      <p>Corrija estas referências antes de liberar reservas reais.</p>
      <ul>
        {currentIssues.map(issue=><li key={issue.booking_id}>
          <p>Reserva <code>{issue.booking_id}</code>: {issue.issue_code}; serviço {issue.service_name||"sem nome"} ({issue.service_active?"ativo":"inativo"}); status {issue.status}; período {new Date(issue.starts_at).toLocaleString("pt-BR")} até {new Date(issue.ends_at).toLocaleString("pt-BR")}.</p>
          <p><strong>Próxima ação segura:</strong> {remediation(issue)}</p>
        </li>)}
      </ul>
    </section>}
    {historicalIssues.length>0&&<section>
      <h2>Auditoria histórica (não bloqueante)</h2>
      <p>Registros concluídos, cancelados ou rejeitados ficam visíveis para rastreabilidade, mas não bloqueiam a operação atual.</p>
      <ul>
        {historicalIssues.map(issue=><li key={issue.booking_id}>
          Reserva <code>{issue.booking_id}</code>: {issue.issue_code}; status {issue.status}; serviço {issue.service_name||"sem nome"} ({issue.service_active?"ativo":"inativo"}).
        </li>)}
      </ul>
    </section>}
  </main>;
}
