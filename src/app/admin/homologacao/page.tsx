"use client";

import {useEffect,useState} from "react";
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

type Gate={
  readiness_issue_count:number;
  integrity_issue_count:number;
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
};

export default function AdminHomologacao(){
  const [gate,setGate]=useState<Gate|null>(null);
  const [integrityIssues,setIntegrityIssues]=useState<IntegrityIssue[]>([]);
  const [message,setMessage]=useState("Verificando acesso...");
  const [loading,setLoading]=useState(true);

  useEffect(()=>{
    let active=true;
    (async()=>{
      try{
        const db=getSupabase();
        const {data:{user},error:authError}=await db.auth.getUser();
        if(authError)throw authError;
        if(!user){if(active)setMessage("Faça login para acessar a homologação.");return;}
        const {data:role,error:roleError}=await db.from("staff_roles").select("role").eq("user_id",user.id).maybeSingle();
        if(roleError)throw roleError;
        if(!role||!["admin","staff"].includes(role.role)){if(active)setMessage("Acesso restrito à equipe autorizada.");return;}
        const [{data:gateData,error:gateError},{data:issueData,error:issueError}]=await Promise.all([
          db.from("admin_homologation_gate").select("*").maybeSingle(),
          db.from("admin_booking_integrity_issues").select("*").limit(20),
        ]);
        if(gateError)throw gateError;
        if(issueError)throw issueError;
        if(active){setGate((gateData||null) as Gate|null);setIntegrityIssues((issueData||[]) as IntegrityIssue[]);setMessage("");}
      }catch{if(active){setGate(null);setMessage("Não foi possível carregar o bloqueio de homologação.");}}
      finally{if(active)setLoading(false);}
    })();
    return()=>{active=false};
  },[]);

  if(loading)return <main><h1>Homologação operacional</h1><p>Carregando...</p></main>;
  if(!gate)return <main><h1>Homologação operacional</h1><p>{message}</p></main>;

  return <main>
    <h1>Homologação operacional</h1>
    <p>{gate.operational_gate_passed?"Gate operacional sem inconsistências detectadas.":"Gate operacional bloqueado até a correção das pendências."}</p>
    <p><strong>Reservas reais:</strong> {gate.reservations_activation_allowed?"permitidas":"bloqueadas"}</p>
    <ul>
      <li>Bloqueios totais: {gate.blocking_issue_count}</li>
      <li>Cadastros de acomodações ativas: {gate.active_accommodations}</li>
      <li>Capacidade ativa: {gate.active_capacity}</li>
      <li>Serviços ativos: {gate.active_services}</li>
      <li>Prontidão: {gate.readiness_issue_count}</li>
      <li>Integridade de reservas: {gate.integrity_issue_count}</li>
      <li>Capacidade: {gate.capacity_issue_count}</li>
      <li>Ciclo check-in/check-out: {gate.checkin_checkout_issue_count}</li>
      <li>Calendário: {gate.calendar_issue_count}</li>
      <li>Financeiro: {gate.finance_issue_count}</li>
    </ul>
    {integrityIssues.length>0&&<section>
      <h2>Inconsistências de reservas</h2>
      <p>Corrija as referências operacionais antes de liberar reservas reais.</p>
      <ul>
        {integrityIssues.map(issue=><li key={issue.booking_id}>
          Reserva <code>{issue.booking_id}</code>: {issue.issue_code}; serviço {issue.service_name||"sem nome"} ({issue.service_active?"ativo":"inativo"}); status {issue.status}; período {new Date(issue.starts_at).toLocaleString("pt-BR")} até {new Date(issue.ends_at).toLocaleString("pt-BR")}.
        </li>)}
      </ul>
    </section>}
  </main>;
}