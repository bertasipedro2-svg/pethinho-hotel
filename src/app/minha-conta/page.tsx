"use client";
import {useEffect,useRef,useState} from "react";
import type {FormEvent} from "react";
import {getSupabase} from "@/lib/supabase";
import type {User} from "@supabase/supabase-js";
type Pet={id:string;name:string;species:string;breed:string|null};
type Service={id:string;name:string};
type Booking={id:string;starts_at:string;ends_at:string;status:string;service_id:string;pet_id:string};
function formatBookingDate(value:string){const date=new Date(value);return Number.isFinite(date.getTime())?date.toLocaleString("pt-BR"):"Data indisponível"}
const bookingStatusLabels:Record<string,string>={pending:"Pendente",approved:"Aprovada",awaiting_payment:"Aguardando pagamento",confirmed:"Confirmada",checked_in:"Check-in realizado",checked_out:"Check-out realizado",completed:"Concluída",cancelled:"Cancelada",no_show:"Não compareceu"};
function formatBookingStatus(value:string){return bookingStatusLabels[value]||"Status indisponível"}
const speciesLabels:Record<string,string>={dog:"Cão",cat:"Gato",other:"Outro"};
function MinhaConta(){
 const[user,setUser]=useState<User|null>(null);
 const[pets,setPets]=useState<Pet[]>([]);const[services,setServices]=useState<Service[]>([]);const[bookings,setBookings]=useState<Booking[]>([]);
 const[petName,setPetName]=useState("");const[species,setSpecies]=useState("dog");const[breed,setBreed]=useState("");
 const[petId,setPetId]=useState("");const[serviceId,setServiceId]=useState("");
 const[start,setStart]=useState("");const[end,setEnd]=useState("");
 const[msg,setMsg]=useState("");const[loading,setLoading]=useState(true);const[busy,setBusy]=useState(false);const[now,setNow]=useState(()=>Date.now());const refreshSeq=useRef(0);
 async function refresh(){
  const seq=++refreshSeq.current;
  setLoading(true);setMsg("");setUser(null);setPets([]);setServices([]);setBookings([]);
  setPetId("");setServiceId("");setStart("");setEnd("");
  const db=getSupabase();const {data:{user:u},error:authError}=await db.auth.getUser();
  if(authError)throw authError;
  if(seq!==refreshSeq.current)return;
  setUser(u);
  if(u){
   const[p,s,b]=await Promise.all([
    db.from("pets").select("id,name,species,breed").eq("owner_id",u.id).order("name"),
    db.from("services").select("id,name").eq("active",true),
    db.from("bookings").select("id,starts_at,ends_at,status,service_id,pet_id").eq("owner_id",u.id).order("starts_at",{ascending:false})
   ]);
   if(p.error||s.error||b.error)throw p.error||s.error||b.error;
   if(seq!==refreshSeq.current)return;
   setPets(p.data||[]);setServices(s.data||[]);setBookings(b.data||[]);
  }else{setPets([]);setServices([]);setBookings([])}
  if(seq===refreshSeq.current)setLoading(false);
 }
 useEffect(()=>{let active=true;const db=getSupabase();const {data:{subscription}}=db.auth.onAuthStateChange((event)=>{if(!active)return;if(event==="SIGNED_IN"||event==="SIGNED_OUT"||event==="USER_UPDATED"||event==="TOKEN_REFRESHED"){void refresh().catch(e=>{if(active){setUser(null);setPets([]);setServices([]);setBookings([]);setPetId("");setServiceId("");setStart("");setEnd("");setMsg("Não foi possível carregar os dados da conta.");setLoading(false)}})}});void refresh().catch(e=>{if(active){setUser(null);setPets([]);setServices([]);setPetId("");setServiceId("");setStart("");setEnd("");setMsg("Não foi possível carregar os dados da conta.");setLoading(false)}});return()=>{active=false;subscription.unsubscribe()};},[]);
 useEffect(()=>{const id=window.setInterval(()=>setNow(Date.now()),60_000);return()=>window.clearInterval(id)},[]);
 const minDateTime=new Date(now+60_000).toISOString().slice(0,16);
 async function addPet(e:FormEvent){
  e.preventDefault();if(busy||!user)return;
  const name=petName.trim();if(!name){setMsg("Informe o nome do pet.");return}const validSpecies=new Set(["dog","cat","other"]);if(!validSpecies.has(species)){setMsg("Selecione uma espécie válida.");return}
  setBusy(true);setMsg("");
  try{
   const{error}=await getSupabase().from("pets").insert({owner_id:user.id,name,species,breed:breed.trim()||null});
   if(error)throw error;setPetName("");setSpecies("dog");setBreed("");await refresh();setMsg("Pet cadastrado.");
  }catch(e){setMsg("Não foi possível cadastrar o pet.")}finally{setBusy(false)}
 }
 async function book(e:FormEvent){
  e.preventDefault();if(busy||!user)return;
  if(!pets.some(p=>p.id===petId)||!services.some(s=>s.id===serviceId)){setMsg("Selecione um pet e um serviço disponíveis.");return}
  const startsAt=new Date(start),endsAt=new Date(end);
  if(!Number.isFinite(startsAt.getTime())||!Number.isFinite(endsAt.getTime())){setMsg("Informe datas válidas.");return}
  if(startsAt.getTime()<=now){setMsg("A entrada precisa ser no futuro.");return}
  if(endsAt.getTime()<=now){setMsg("A saída precisa permanecer no futuro.");return}
  if(endsAt.getTime()<=startsAt.getTime()){setMsg("A saída deve ser posterior à entrada.");return}
  setBusy(true);setMsg("");
  const requestSeq=refreshSeq.current;
  try{
   const{error}=await getSupabase().rpc("request_booking",{p_pet_id:petId,p_service_id:serviceId,p_starts_at:startsAt.toISOString(),p_ends_at:endsAt.toISOString(),p_notes:null});
   if(error)throw error;
   if(requestSeq!==refreshSeq.current){setBusy(false);return;}
   let refreshed=true;
   try{await refresh()}catch{refreshed=false}
   if(requestSeq!==refreshSeq.current){setBusy(false);return;}
   setStart("");setEnd("");
   setMsg(refreshed?"Solicitação enviada. Aguarde a confirmação do hotel.":"Solicitação enviada, mas não foi possível atualizar a lista agora.");
  }catch(e){setMsg("Não foi possível solicitar a reserva. Aguarde e tente novamente.")}finally{setBusy(false)}
 }
 async function signOut(){
  if(busy)return;
  setBusy(true);setMsg("");
  try{
   const{error}=await getSupabase().auth.signOut();
   if(error)throw error;
   window.location.href="/entrar";
  }catch(e){
   setUser(null);setPets([]);setServices([]);setBookings([]);setPetId("");setServiceId("");setStart("");setEnd("");setBusy(false);setMsg("Não foi possível encerrar a sessão com segurança.");
  }
 }
 if(loading)return <main><p role="status">Carregando...</p></main>;
 if(!user)return <main><h1>Área do tutor</h1><a href="/entrar">Faça login para continuar</a><p role="alert">{msg}</p></main>;
 return <main><h1>Minha conta</h1><p>{user.email}</p>
 <button disabled={busy} onClick={signOut}>Sair</button>
 <section className="card"><h2>Meus pets</h2>{pets.length===0&&<p>Nenhum pet cadastrado.</p>}
 {pets.map(p=><p key={p.id}>🐾 {p.name} — {speciesLabels[p.species]||"Espécie não reconhecida"} {p.breed?"— "+p.breed:""}</p>)}
 <form onSubmit={addPet}><label>Nome do pet<input required maxLength={100} value={petName} onChange={e=>setPetName(e.target.value)}/></label>
 <label>Espécie<select required value={species} onChange={e=>setSpecies(e.target.value)}><option value="dog">Cão</option><option value="cat">Gato</option><option value="other">Outro</option></select></label>
 <label>Raça (opcional)<input maxLength={100} value={breed} onChange={e=>setBreed(e.target.value)}/></label>
 <button disabled={busy}>{busy?"Aguarde...":"Cadastrar pet"}</button></form></section>
 <section className="card"><h2>Minhas reservas</h2>{bookings.length===0?<p>Nenhuma reserva encontrada.</p>:<ul>{bookings.map(b=><li key={b.id}>{formatBookingDate(b.starts_at)} até {formatBookingDate(b.ends_at)} — {services.find(s=>s.id===b.service_id)?.name||"Serviço"} — {pets.find(p=>p.id===b.pet_id)?.name||"Pet"} — <strong>{formatBookingStatus(b.status)}</strong></li>)}</ul>}</section>
 <section className="card"><h2>Solicitar agendamento</h2>
 {services.length===0?<p>Os agendamentos ainda não foram liberados pelo hotel.</p>:
 <form onSubmit={book}><label>Pet<select required value={petId} onChange={e=>setPetId(e.target.value)}><option value="">Selecione</option>{pets.map(p=><option key={p.id} value={p.id}>{p.name}</option>)}</select></label>
 <label>Serviço<select required value={serviceId} onChange={e=>setServiceId(e.target.value)}><option value="">Selecione</option>{services.map(s=><option key={s.id} value={s.id}>{s.name}</option>)}</select></label>
 <label>Entrada<input type="datetime-local" required min={minDateTime} value={start} onChange={e=>{const next=e.target.value;setStart(next);if(end&&new Date(end).getTime()<=new Date(next).getTime())setEnd("")}}/></label>
 <label>Saída<input type="datetime-local" required min={start||minDateTime} value={end} onChange={e=>setEnd(e.target.value)}/></label>
 <button disabled={busy||pets.length===0}>{busy?"Enviando...":"Enviar solicitação"}</button></form>}</section>
 <p role="status" aria-live="polite">{msg}</p></main>
}


export default MinhaConta;
