import { useEffect, useState } from 'react'
import { supabase, supabaseConfigured } from './lib/supabase'
import { AdminAccountsPage, AdminCalendarYearPage, AdminCompanyPage, AdminCouriersPage, AdminFlavorsPage, AdminLogsPage, AdminPeoplePage, AdminPricesPage, AdminRoutesPage, AdminUsersPage } from './adminPages'
import {
  ArrowDownToLine, ArrowRight, BarChart3, Bell, Building2, CalendarDays, Check, ChevronDown, ChevronRight,
  CircleDollarSign, ClipboardList, Clock3, Download, Eye, EyeOff, FileSpreadsheet,
  FileText, Filter, HandCoins, Landmark, LayoutDashboard, LogOut, MapPin, Menu,
  Lock, MessageCircle, MoreHorizontal, Pencil, Pizza, Plus, Receipt, RefreshCw, Search,
  Settings, ShieldCheck, Smartphone, SlidersHorizontal, Trash2, Truck, Upload, Printer, Minus,
  UserPlus, Users, WalletCards, X,
} from 'lucide-react'

const navGroups = [
  { id: 'overview', title: 'Visão geral', collapsible: false, icon: LayoutDashboard, items: [{ id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard }] },
  { id: 'administrative', title: 'Administrativo', collapsible: true, icon: Building2, items: [
    { id: 'company', label: 'Empresa', icon: Building2 }, { id: 'prices', label: 'Preço vigente', icon: CircleDollarSign },
    { id: 'calendar', label: 'Calendário', icon: CalendarDays }, { id: 'couriers', label: 'Entregadores de rotas', icon: Truck }, { id: 'routes', label: 'Rotas', icon: MapPin },
    { id: 'flavors', label: 'Sabores de pizza', icon: Pizza }, { id: 'people', label: 'Pessoas', icon: Users },
    { id: 'accounts', label: 'Contas bancárias', icon: Landmark }, { id: 'users', label: 'Usuários', icon: UserPlus },
    { id: 'logs', label: 'Logs', icon: FileText },
  ] },
  { id: 'deliveries', title: 'Entregas', collapsible: true, icon: Truck, items: [
    { id: 'deliveryList', label: 'Lista de entregas', icon: ClipboardList }, { id: 'deliveryLaunch', label: 'Lançamento de entrega', icon: Truck },
  ] },
  { id: 'finance', title: 'Financeiro', collapsible: true, icon: WalletCards, items: [
    { id: 'manualSettlement', label: 'Baixa financeira manual', icon: WalletCards }, { id: 'statementSettlement', label: 'Baixa por extrato', icon: FileSpreadsheet },
    { id: 'collections', label: 'Cobrança e WhatsApp', icon: MessageCircle },
  ] },
  { id: 'reports', title: 'Relatórios', collapsible: true, icon: BarChart3, items: [
    { id: 'reportRouteDeliveries', label: 'Entrega por rota', icon: Truck }, { id: 'reportRoutePayments', label: 'Pagamento por rota', icon: CircleDollarSign },
    { id: 'reportDeliveryDate', label: 'Entrega por data', icon: CalendarDays }, { id: 'reportPaymentsDate', label: 'Pagamento por entrega', icon: Receipt },
    { id: 'reportCustomer', label: 'Extrato por cliente', icon: FileText }, { id: 'reportCourier', label: 'Desempenho entregador', icon: BarChart3 },
  ] },
]

const routes = [
  { code: 204, number: '04', name: 'Rota 04', courier: 'Marcus', clients: 10, pizzas: 12, tone: 'orange' },
  { code: 203, number: '03', name: 'Rota 03', courier: 'Takeshi', clients: 12, pizzas: 16, tone: 'blue' },
  { code: 202, number: '02', name: 'Rota 02', courier: 'Adilson', clients: 12, pizzas: 13, tone: 'green' },
  { code: 201, number: '01', name: 'Rota 01', courier: 'Emivaldo Jr.', clients: 26, pizzas: 29, tone: 'orange' },
]
const latestDeliveries = [
  { name: 'Lindoysa Mesquita Gonçalves', date: '16/08/2026', pizzas: '1 pizza', value: 'R$ 60,00', status: 'Entregue' },
  { name: 'Wellington Dias Borges Jr.', date: '16/08/2026', pizzas: '1 pizza', value: 'R$ 60,00', status: 'Entregue' },
  { name: 'Alessandro Chiogna', date: '16/08/2026', pizzas: '1 pizza', value: 'R$ 0,00', status: 'Não entregue' },
  { name: 'Maria Helena e Emivaldo', date: '16/08/2026', pizzas: '3 pizzas', value: 'R$ 180,00', status: 'Entregue' },
]
const people = [
  { code: 3, name: 'WELIA', type: 'Cliente', phone: '64 9248-6334', route: 'Rota 01', status: 'Ativo' },
  { code: 40, name: 'LINDALVA E OLICIO JUNIOR', type: 'Cliente', phone: '9336-9159', route: 'Rota 01', status: 'Ativo' },
  { code: 46, name: 'CASSIO BRUNO E MARAIZA', type: 'Cliente', phone: '64 9609-1212', route: 'Rota 01', status: 'Ativo' },
  { code: 4, name: 'ARCILENE FREITAS', type: 'Cliente', phone: '3621-4288', route: 'Rota 01', status: 'Ativo' },
  { code: 101, name: 'FORNECEDOR DE PIZZAS FRATERNA', type: 'Fornecedor', phone: '64 3000-0000', route: '—', status: 'Ativo' },
]
const deliveryRows = [
  { code: '003', client: 'WELIA', route: 'Rota 01', date: '16/08/2026', qty: '1 / 1', flavor: 'Sabor do Dia', status: 'Entregue', balance: 'R$ 60,00' },
  { code: '040', client: 'LINDALVA E OLICIO JUNIOR', route: 'Rota 01', date: '16/08/2026', qty: '1 / 1', flavor: 'Sabor do Dia', status: 'Entregue', balance: 'R$ 0,00' },
  { code: '046', client: 'CASSIO BRUNO E MARAIZA', route: 'Rota 01', date: '16/08/2026', qty: '0 / 1', flavor: 'Sabor do Dia', status: 'Não entregue', balance: 'R$ 0,00' },
  { code: '053', client: 'CECILIA SOUSA', route: 'Rota 03', date: '16/08/2026', qty: '1 / 2', flavor: 'Vegetariana', status: 'Não entregue', balance: 'R$ 60,00' },
  { code: '055', client: 'SELMA ZEFERINO', route: 'Rota 04', date: '16/08/2026', qty: '2 / 2', flavor: 'S/ Frango', status: 'Entregue', balance: 'R$ 120,00' },
]
const reportRows = [['16/08/2026', 'Rota 01', 'Emivaldo Jr.', '22', '29', 'R$ 1.740,00'], ['16/08/2026', 'Rota 02', 'Adilson', '12', '13', 'R$ 780,00'], ['16/08/2026', 'Rota 03', 'Takeshi', '12', '16', 'R$ 960,00'], ['16/08/2026', 'Rota 04', 'Marcus', '10', '12', 'R$ 720,00']]

function Brand() { return <div className="brand"><div className="brand-mark"><Pizza size={24} strokeWidth={2.3} /></div><div className="brand-copy"><strong>Pizza Fraterna</strong><span>Centro Espírita</span></div></div> }

function Login({ onLogin }) {
  const [showPassword, setShowPassword] = useState(false)
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [supabaseStatus, setSupabaseStatus] = useState('checking')
  const [errorMessage, setErrorMessage] = useState('')
  const [submitting, setSubmitting] = useState(false)

  useEffect(() => {
    if (!supabaseConfigured || !supabase) {
      setSupabaseStatus('not-configured')
      return
    }
    supabase.auth.getSession()
      .then(({ error }) => setSupabaseStatus(error ? 'error' : 'connected'))
      .catch(() => setSupabaseStatus('error'))
  }, [])

  async function handleSubmit(event) {
    event.preventDefault()
    setErrorMessage('')
    if (!supabaseConfigured || !supabase) {
      setErrorMessage('A conexão com o Supabase não está configurada.')
      return
    }
    setSubmitting(true)
    const { data, error } = await supabase.auth.signInWithPassword({ email, password })
    setSubmitting(false)
    if (error) {
      setErrorMessage('E-mail ou senha inválidos. Verifique os dados e tente novamente.')
      return
    }
    onLogin(data.session)
  }

  async function handlePasswordReset() {
    setErrorMessage('')
    if (!email) {
      setErrorMessage('Informe seu e-mail para receber o link de redefinição.')
      return
    }
    const { error } = await supabase.auth.resetPasswordForEmail(email, { redirectTo: window.location.origin })
    setErrorMessage(error ? 'Não foi possível enviar o link de redefinição.' : 'Confira seu e-mail para redefinir a senha.')
  }

  const connectionMessage = supabaseStatus === 'connected'
    ? 'Acesso protegido pelo Supabase Auth.'
    : supabaseStatus === 'error'
      ? 'Supabase configurado, mas não foi possível verificar a conexão.'
      : supabaseStatus === 'not-configured'
        ? 'Configure as credenciais do Supabase para entrar.'
        : 'Conectando ao Supabase...'

  return <main className="login-shell"><section className="login-visual"><div className="login-visual-top"><Brand /><div className="institution-lockup"><div className="institution-logo"><img src="/logo-centro.png" alt="Centro Espírita Céu União" /></div><div><span>Instituição responsável</span><strong>Centro Espírita Céu União</strong></div></div></div><div className="login-visual-content"><div className="login-badge"><Pizza size={17} /> Gestão simples, fraterna e organizada</div><h1>Cuide das entregas.<br /><span>Fortaleça a obra.</span></h1><p>Uma visão clara para organizar clientes, rotas, entregas e contribuições da Pizza Fraterna.</p><div className="login-route-preview"><div className="preview-icon"><Truck size={20} /></div><div><strong>Rotas de hoje</strong><span>4 rotas prontas para entrega</span></div><Check size={19} className="preview-check" /></div></div><div className="login-visual-footer">Pizza Fraterna · Gestão 2026</div></section><section className="login-form-side"><div className="login-card"><div className="mobile-brand"><Brand /></div><div className="login-heading"><span className="eyebrow">Acesso ao sistema</span><h2>Bem-vindo de volta</h2><p>Entre para continuar acompanhando a Pizza Fraterna.</p></div><form onSubmit={handleSubmit}><label className="field-label" htmlFor="email">E-mail</label><input id="email" className="text-input" type="email" placeholder="seu@email.com" value={email} onChange={(event) => setEmail(event.target.value)} required /><div className="password-label-row"><label className="field-label" htmlFor="password">Senha</label><button type="button" className="link-button" onClick={handlePasswordReset}>Esqueci minha senha</button></div><div className="password-input-wrap"><input id="password" className="text-input" type={showPassword ? 'text' : 'password'} placeholder="Digite sua senha" value={password} onChange={(event) => setPassword(event.target.value)} required /><button type="button" className="password-toggle" onClick={() => setShowPassword((current) => !current)} aria-label="Mostrar ou ocultar senha">{showPassword ? <EyeOff size={18} /> : <Eye size={18} />}</button></div><label className="remember-row"><input type="checkbox" /> <span>Manter-me conectado</span></label><button className="primary-button login-button" type="submit" disabled={submitting}>{submitting ? 'Entrando...' : 'Entrar'} {!submitting && <ArrowRight size={18} />}</button></form>{errorMessage && <p className="login-error" role="alert">{errorMessage}</p>}<p className="demo-note">{connectionMessage}</p></div></section></main>
}

function Sidebar({ activeItem, onSelect, onLogout, mobileOpen, onClose, collapsed, onToggleCollapsed, company, profile }) {
  const [expandedGroups, setExpandedGroups] = useState({ administrative: false, deliveries: false, finance: false, reports: false })
  function toggleGroup(groupId) { setExpandedGroups((current) => ({ ...current, [groupId]: !current[groupId] })) }
  const displayName = profile?.nome_exibicao || 'Administrador'
  const displayEmail = profile?.email || ''
  const companyName = company?.nome_exibicao || 'Pizza Fraterna'
  const companyLegalName = company?.razao_social || 'Centro Espírita'
  return <>
    <button className={`mobile-overlay ${mobileOpen ? 'show' : ''}`} aria-label="Fechar menu" onClick={onClose} />
    <aside className={`sidebar ${mobileOpen ? 'sidebar-open' : ''} ${collapsed ? 'sidebar-collapsed' : ''}`}>
      <div className="sidebar-header">
        <div className="sidebar-brand-row"><Brand /><div className="sidebar-header-actions"><button className="notification-button" aria-label="Notificações"><Bell size={17} /><span>2</span></button><button className="sidebar-collapse-button" onClick={onToggleCollapsed} aria-label={collapsed ? 'Expandir menu' : 'Retrair menu'} title={collapsed ? 'Expandir menu' : 'Retrair menu'}><Menu size={18} /></button></div></div>
        <div className="organization-switcher"><div><strong>{companyName}</strong><span>{companyLegalName}</span></div><ChevronDown size={15} /></div>
        <div className="sidebar-search"><Search size={15} /><input placeholder="Pesquisar menus..." /></div>
        <button className="mobile-close" onClick={onClose} aria-label="Fechar menu"><X size={20} /></button>
      </div>
      <nav className="sidebar-nav">
        {navGroups.map((group) => {
          const GroupIcon = group.icon
          const hasActiveChild = group.items.some((item) => item.id === activeItem)
          if (!group.collapsible) return <button key={group.id} className={`nav-item nav-dashboard ${hasActiveChild ? 'active' : ''}`} onClick={() => { onSelect('dashboard'); onClose() }}><GroupIcon size={18} strokeWidth={1.9} /><span>{group.title === 'Visão geral' ? 'Dashboard' : group.title}</span></button>
          return <div className="nav-module" key={group.id}>
            <button className={`nav-module-button ${hasActiveChild ? 'has-active-child' : ''}`} onClick={() => collapsed ? onToggleCollapsed() : toggleGroup(group.id)} aria-expanded={expandedGroups[group.id]} title={collapsed ? group.title : undefined}>
              <span><GroupIcon size={18} strokeWidth={1.9} /><strong>{group.title}</strong></span>
              {expandedGroups[group.id] ? <ChevronDown size={15} /> : <ChevronRight size={15} />}
            </button>
            {expandedGroups[group.id] && <div className="nav-submenu">{group.items.map(({ id, label, icon: Icon }) => <button key={id} className={`nav-subitem ${activeItem === id ? 'active' : ''}`} onClick={() => { onSelect(id); onClose() }}><Icon size={15} strokeWidth={1.9} /><span>{label}</span></button>)}</div>}
          </div>
        })}
      </nav>
      <div className="sidebar-bottom"><div className="user-chip"><div className="avatar">{displayName.slice(0, 1).toUpperCase()}</div><div><strong>{displayName}</strong><span>{displayEmail}</span></div></div><button className="logout-button" onClick={onLogout}><LogOut size={16} /> Sair do sistema</button></div>
    </aside>
  </>
}
function PageHeader({ eyebrow, title, subtitle, actions }) { return <div className="page-heading-row page-header"><div><span className="eyebrow">{eyebrow}</span><h1>{title}</h1><p>{subtitle}</p></div><div className="page-actions">{actions}</div></div> }
function Toast({ message }) { return message ? <div className="toast"><Check size={16} /> {message}</div> : null }
function Button({ children, secondary = false, onClick, icon: Icon = Plus }) { return <button className={secondary ? 'secondary-button' : 'primary-button small-button'} onClick={onClick}>{Icon && <Icon size={16} />}{children}</button> }
function StatusPill({ children, tone = 'active' }) { return <span className={`status-pill ${tone}`}>{children}</span> }
function SearchBar({ placeholder = 'Buscar...' }) { return <div className="search-bar"><Search size={17} /><input placeholder={placeholder} /></div> }
function Modal({ title, onClose, children, onSave, saveLabel = 'Salvar', wide = false }) { return <div className="modal-backdrop"><div className={`modal-card ${wide ? 'modal-card-wide' : ''}`}><div className="modal-header"><h2>{title}</h2><button onClick={onClose} className="icon-button"><X size={18} /></button></div><div className="modal-body">{children}</div><div className="modal-footer"><button className="secondary-button" onClick={onClose}>Cancelar</button><button className="primary-button small-button" onClick={() => { onSave?.(); onClose() }}><Check size={16} /> {saveLabel}</button></div></div></div> }
function Field({ label, placeholder, value, type = 'text' }) { return <label className="form-field"><span>{label}</span><input type={type} placeholder={placeholder} defaultValue={value} /></label> }
function CodeField({ label = 'Código', placeholder, value }) { const displayValue = String(value ?? placeholder ?? '0').replace(/\D/g, '') || '0'; return <label className="form-field"><span>{label} (automático)</span><input className="code-input" type="text" inputMode="numeric" pattern="[0-9]*" value={displayValue} readOnly aria-readonly="true" title="Gerado automaticamente e não pode ser alterado" /></label> }
function SelectField({ label, value = 'Selecione uma opção', options = [] }) { const selected = options.includes(value) ? value : ''; return <label className="form-field"><span>{label}</span><select defaultValue={selected}><option value="" disabled>{selected ? 'Selecione uma opção' : value}</option>{options.map((option) => <option key={option}>{option}</option>)}</select></label> }
function TextAreaField({ label, placeholder, value }) { return <label className="form-field"><span>{label}</span><textarea placeholder={placeholder} defaultValue={value} /></label> }
function StatCard({ label, value, detail, icon: Icon, tone }) { return <article className={`stat-card ${tone}`}><div className="stat-copy"><span>{label}</span><strong>{value}</strong><small>{detail}</small></div><div className="stat-icon"><Icon size={21} strokeWidth={2} /></div></article> }

function Dashboard({ go, notify }) { return <><PageHeader eyebrow="Resumo operacional" title="Olá, Administrador" subtitle="Acompanhe o movimento da Pizza Fraterna hoje." actions={<div className="current-price"><Pizza size={18} /><span>Preço vigente</span><strong>R$ 60,00</strong></div>} /><div className="demo-banner"><span className="banner-dot" /><div><strong>Dados demonstrativos</strong><span>Os números desta tela são provisórios para validação visual.</span></div><button onClick={() => notify('O Supabase será conectado após a aprovação das telas.')}>Saiba mais <ChevronRight size={16} /></button></div><section className="stats-grid"><StatCard label="Clientes ativos" value="57" detail="68 cadastrados" icon={Users} tone="blue" /><StatCard label="Rotas cadastradas" value="4" detail="Todas ativas" icon={MapPin} tone="green" /><StatCard label="Pizzas previstas" value="70" detail="Para este mês" icon={Pizza} tone="orange" /><StatCard label="Arrecadado no mês" value="R$ 0,00" detail="Saldo devedor: R$ 1.850,00" icon={CircleDollarSign} tone="teal" /></section><section className="dashboard-columns"><article className="panel routes-panel"><div className="panel-heading"><div><span className="panel-kicker"><Truck size={16} /> Operação</span><h2>Rotas e entregadores</h2></div><button className="text-action" onClick={() => go('routes')}>Ver rotas <ChevronRight size={16} /></button></div><div className="route-list">{routes.map((route) => <div className="route-row" key={route.number}><span className={`route-number ${route.tone}`}>{route.number}</span><div className="route-name"><strong>{route.name}</strong><span>{route.courier}</span></div><div className="route-metrics"><strong>{route.clients}</strong><span>clientes</span><strong>{route.pizzas}</strong><span>pizzas</span></div></div>)}</div></article><article className="panel deliveries-panel"><div className="panel-heading"><div><span className="panel-kicker"><Check size={16} /> Acompanhamento</span><h2>Últimas entregas</h2></div><button className="text-action" onClick={() => go('deliveryList')}>Ver lista <ChevronRight size={16} /></button></div><div className="delivery-list">{latestDeliveries.map((delivery) => <div className="delivery-row" key={delivery.name}><div className={`delivery-status ${delivery.status === 'Entregue' ? 'delivered' : 'pending'}`}>{delivery.status === 'Entregue' ? <Check size={15} /> : <span />}</div><div className="delivery-info"><strong>{delivery.name}</strong><span>{delivery.date} · {delivery.pizzas}</span></div><div className="delivery-value"><strong>{delivery.value}</strong><span className={delivery.status === 'Entregue' ? 'status-delivered' : 'status-pending'}>{delivery.status}</span></div></div>)}</div></article></section></> }

function DashboardLive({ go, company, profile }) {
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [data, setData] = useState({ clients: 0, routes: [], pizzas: 0, payments: 0, openBalance: 0, price: null, deliveries: [] })

  useEffect(() => {
    let active = true
    async function loadDashboard() {
      if (!company?.uid || !supabase) return
      setLoading(true)
      setError('')
      const now = new Date()
      const today = now.toISOString().slice(0, 10)
      const monthStart = new Date(now.getFullYear(), now.getMonth(), 1).toISOString().slice(0, 10)
      const nextMonth = new Date(now.getFullYear(), now.getMonth() + 1, 1).toISOString().slice(0, 10)
      const [peopleResult, routesResult, deliveriesResult, latestResult, paymentsResult, itemsResult, priceResult] = await Promise.all([
        supabase.from('pessoas').select('uid,rota_uid').eq('empresa_uid', company.uid).eq('tipo', 'Cliente').eq('ativo', 'S').eq('excluido', 'N'),
        supabase.from('rotas').select('uid,codigo,nome,entregador_uid').eq('empresa_uid', company.uid).eq('ativo', 'S').eq('excluido', 'N').order('codigo'),
        supabase.from('entregas').select('rota_uid,quantidade_solicitada').eq('empresa_uid', company.uid).gte('data_entrega', monthStart).lt('data_entrega', nextMonth).eq('excluido', 'N'),
        supabase.from('entregas').select('uid,codigo,cliente_uid,data_entrega,quantidade_solicitada,quantidade_entregue,status').eq('empresa_uid', company.uid).eq('excluido', 'N').order('data_entrega', { ascending: false }).limit(4),
        supabase.from('pagamentos').select('valor').eq('empresa_uid', company.uid).gte('data_pagamento', monthStart).lt('data_pagamento', nextMonth).eq('excluido', 'N'),
        supabase.from('entrega_itens').select('quantidade_solicitada,quantidade_entregue,preco_unitario').eq('empresa_uid', company.uid).eq('excluido', 'N'),
        supabase.from('precos_vigentes').select('valor,inicio_vigencia,fim_vigencia').eq('empresa_uid', company.uid).eq('ativo', 'S').eq('excluido', 'N').lte('inicio_vigencia', today).or(`fim_vigencia.is.null,fim_vigencia.gte.${today}`).order('inicio_vigencia', { ascending: false }).limit(1),
      ])
      const firstError = [peopleResult, routesResult, deliveriesResult, latestResult, paymentsResult, itemsResult, priceResult].find((result) => result.error)?.error
      if (firstError) {
        if (active) { setError('Não foi possível carregar os dados do Dashboard.'); setLoading(false) }
        return
      }

      const peopleRows = peopleResult.data || []
      const routeRows = routesResult.data || []
      const deliveryRowsForMonth = deliveriesResult.data || []
      const latestRows = latestResult.data || []
      const paymentRows = paymentsResult.data || []
      const itemRows = itemsResult.data || []
      const courierUids = routeRows.map((route) => route.entregador_uid).filter(Boolean)
      const clientUids = latestRows.map((delivery) => delivery.cliente_uid).filter(Boolean)
      const [couriersResult, latestClientsResult] = await Promise.all([
        courierUids.length ? supabase.from('entregadores_rotas').select('uid,nome').eq('empresa_uid', company.uid).in('uid', courierUids) : Promise.resolve({ data: [], error: null }),
        clientUids.length ? supabase.from('pessoas').select('uid,nome_principal').eq('empresa_uid', company.uid).in('uid', clientUids) : Promise.resolve({ data: [], error: null }),
      ])
      if (couriersResult.error || latestClientsResult.error) {
        if (active) { setError('Não foi possível carregar os detalhes do Dashboard.'); setLoading(false) }
        return
      }
      const couriers = Object.fromEntries((couriersResult.data || []).map((courier) => [courier.uid, courier.nome]))
      const clients = Object.fromEntries((latestClientsResult.data || []).map((client) => [client.uid, client.nome_principal]))
      const clientsByRoute = peopleRows.reduce((result, person) => { if (person.rota_uid) result[person.rota_uid] = (result[person.rota_uid] || 0) + 1; return result }, {})
      const pizzasByRoute = deliveryRowsForMonth.reduce((result, delivery) => { if (delivery.rota_uid) result[delivery.rota_uid] = (result[delivery.rota_uid] || 0) + Number(delivery.quantidade_solicitada || 0); return result }, {})
      const routeData = routeRows.map((route, index) => ({
        code: route.codigo,
        number: String(index + 1).padStart(2, '0'),
        name: route.nome,
        courier: route.entregador_uid ? (couriers[route.entregador_uid] || 'Entregador não definido') : 'Entregador não definido',
        clients: clientsByRoute[route.uid] || 0,
        pizzas: pizzasByRoute[route.uid] || 0,
        tone: ['orange', 'blue', 'green', 'orange'][index % 4],
      }))
      const latestDeliveries = latestRows.map((delivery) => ({
        name: clients[delivery.cliente_uid] || `Cliente ${delivery.codigo}`,
        date: new Date(`${delivery.data_entrega}T00:00:00`).toLocaleDateString('pt-BR'),
        pizzas: `${delivery.quantidade_entregue}/${delivery.quantidade_solicitada} pizzas`,
        value: '—',
        status: delivery.status,
      }))
      const openBalance = itemRows.reduce((total, item) => total + Math.max(Number(item.quantidade_solicitada || 0) - Number(item.quantidade_entregue || 0), 0) * Number(item.preco_unitario || 0), 0)
      if (active) {
        setData({ clients: peopleRows.length, routes: routeData, pizzas: deliveryRowsForMonth.reduce((total, row) => total + Number(row.quantidade_solicitada || 0), 0), payments: paymentRows.reduce((total, row) => total + Number(row.valor || 0), 0), openBalance, price: priceResult.data?.[0]?.valor || null, deliveries: latestDeliveries })
        setLoading(false)
      }
    }
    loadDashboard()
    return () => { active = false }
  }, [company?.uid])

  const money = (value) => Number(value || 0).toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' })
  const greeting = profile?.nome_exibicao || 'Administrador'
  if (loading) return <div className="panel data-loading"><RefreshCw size={18} /> Carregando dados reais do Dashboard...</div>
  if (error) return <div className="panel data-error"><ShieldCheck size={18} /><div><strong>Não foi possível carregar o Dashboard</strong><span>{error}</span></div></div>
  return <><PageHeader eyebrow="Resumo operacional" title={`Olá, ${greeting}`} subtitle={`Acompanhe o movimento da ${company?.nome_exibicao || 'Pizza Fraterna'} hoje.`} actions={<div className="current-price"><Pizza size={18} /><span>Preço vigente</span><strong>{data.price === null ? '—' : money(data.price)}</strong></div>} /><div className="demo-banner"><span className="banner-dot" /><div><strong>Dados reais do Supabase</strong><span>As informações abaixo já estão vinculadas à empresa selecionada.</span></div></div><section className="stats-grid"><StatCard label="Clientes ativos" value={data.clients} detail="Clientes cadastrados" icon={Users} tone="blue" /><StatCard label="Rotas cadastradas" value={data.routes.length} detail="Rotas ativas" icon={MapPin} tone="green" /><StatCard label="Pizzas previstas" value={data.pizzas} detail="No mês atual" icon={Pizza} tone="orange" /><StatCard label="Arrecadado no mês" value={money(data.payments)} detail={`Em aberto: ${money(data.openBalance)}`} icon={CircleDollarSign} tone="teal" /></section><section className="dashboard-columns"><article className="panel routes-panel"><div className="panel-heading"><div><span className="panel-kicker"><Truck size={16} /> Operação</span><h2>Rotas e entregadores</h2></div><button className="text-action" onClick={() => go('routes')}>Ver rotas <ChevronRight size={16} /></button></div><div className="route-list">{data.routes.length ? data.routes.map((route) => <div className="route-row" key={route.code}><span className={`route-number ${route.tone}`}>{route.number}</span><div className="route-name"><strong>{route.name}</strong><span>{route.courier}</span></div><div className="route-metrics"><strong>{route.clients}</strong><span>clientes</span><strong>{route.pizzas}</strong><span>pizzas</span></div></div>) : <div className="data-empty">Nenhuma rota cadastrada para esta empresa.</div>}</div></article><article className="panel deliveries-panel"><div className="panel-heading"><div><span className="panel-kicker"><Check size={16} /> Acompanhamento</span><h2>Últimas entregas</h2></div><button className="text-action" onClick={() => go('deliveryList')}>Ver lista <ChevronRight size={16} /></button></div><div className="delivery-list">{data.deliveries.length ? data.deliveries.map((delivery) => <div className="delivery-row" key={`${delivery.name}-${delivery.date}`}><div className={`delivery-status ${delivery.status === 'Entregue' ? 'delivered' : 'pending'}`}>{delivery.status === 'Entregue' ? <Check size={15} /> : <span />}</div><div className="delivery-info"><strong>{delivery.name}</strong><span>{delivery.date} · {delivery.pizzas}</span></div><div className="delivery-value"><strong>{delivery.value}</strong><span className={delivery.status === 'Entregue' ? 'status-delivered' : 'status-pending'}>{delivery.status}</span></div></div>) : <div className="data-empty">Nenhuma entrega cadastrada para esta empresa.</div>}</div></article></section></>
}

function TablePage({ title, eyebrow, subtitle, actions, children, toolbar = true }) { return <><PageHeader eyebrow={eyebrow} title={title} subtitle={subtitle} actions={actions} />{toolbar && <div className="filter-toolbar"><SearchBar placeholder="Buscar por nome, código ou descrição..." /><button className="filter-button"><Filter size={16} /> Filtros <span>2</span></button><button className="icon-button"><RefreshCw size={16} /></button></div>}{children}</> }
function CompanyPage({ notify, recordLog }) {
  const [modal, setModal] = useState(false)
  return <><TablePage eyebrow="Administrativo" title="Empresa / Centro Espírita" subtitle="Cadastro das instituições que utilizam o sistema." actions={<Button onClick={() => setModal(true)} icon={Plus}>Nova empresa</Button>}>
    <div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Empresa / instituição</th><th>CNPJ</th><th>Telefone</th><th>Estado</th><th>Status</th><th>Ações</th></tr></thead><tbody><tr><td className="code-cell">1</td><td><strong>Centro Espírita Céu União</strong><small className="table-subline">Nome exibido: Pizza Fraterna</small></td><td>00.000.000/0001-00</td><td>(64) 3000-0000</td><td>GO</td><td><StatusPill>Ativa</StatusPill></td><td><div className="row-actions"><button onClick={() => setModal(true)}><Pencil size={15} /></button><button onClick={() => notify('A exclusão da empresa será lógica e ficará registrada no log.')}><Trash2 size={15} /></button></div></td></tr></tbody></table></div><div className="table-footer"><span>1 empresa cadastrada</span><span className="green-text"><Check size={15} /> Empresa ativa</span></div></div>
  </TablePage>{modal && <Modal title="Cadastro da empresa / centro espírita" onClose={() => setModal(false)} onSave={() => { recordDemoLog(recordLog, 'empresas', 'edit', 1, 'Nome exibido, razão social, CNPJ e contatos'); notify('Empresa salva e alteração registrada no log.') }}><div className="form-grid two"><CodeField label="Código da empresa" value="1" /><Field label="Nome exibido no sistema" value="Pizza Fraterna" /><Field label="Razão social / nome oficial" value="Centro Espírita Céu União" /><Field label="CNPJ" placeholder="00.000.000/0000-00" /><Field label="Telefone" placeholder="(64) 0000-0000" /><Field label="E-mail" placeholder="contato@instituicao.org" /><Field label="Cidade" value="Goiânia" /><Field label="Estado" value="GO" /></div><Field label="Endereço completo" value="Rua Principal, 100 - Centro" /><Field label="Logo da empresa" placeholder="Selecionar arquivo de imagem" /><div className="info-note"><ShieldCheck size={18} /><div><strong>Controle de auditoria</strong><span>O cadastro e todas as alterações serão registrados com usuário, data e hora.</span></div></div></Modal>}</>
}

function CalendarPage({ notify }) {
  const months = ['Janeiro','Fevereiro','Março','Abril','Maio','Junho','Julho','Agosto','Setembro','Outubro','Novembro','Dezembro']
  const flavors = ['Sabor do Dia','Calabresa','Frango','Presunto','Vegetariana','Lombinho canadense','Especial']
  function makeCalendar(targetYear) { return months.map((month, index) => ({ code: Number(`${targetYear}${String(index + 1).padStart(2, '0')}`), month, date: targetYear === 2026 && index === 7 ? '2026-08-16' : '', flavor: targetYear === 2026 && index === 7 ? 'Sabor do Dia' : '', price: targetYear === 2026 && index === 7 ? '60.00' : '' })) }
  const [year, setYear] = useState(2026)
  const [calendarByYear, setCalendarByYear] = useState({ 2026: makeCalendar(2026) })
  const calendar = calendarByYear[year] || makeCalendar(year)
  function changeYear(delta) { const nextYear = year + delta; setCalendarByYear((current) => current[nextYear] ? current : { ...current, [nextYear]: makeCalendar(nextYear) }); setYear(nextYear) }
  function updateMonth(index, field, value) { setCalendarByYear((current) => ({ ...current, [year]: calendar.map((item, itemIndex) => itemIndex === index ? { ...item, [field]: value } : item) })) }
  function saveCalendar() { const complete = calendar.filter((item) => item.date && item.flavor && item.price).length; notify(`Calendário de ${year} salvo: ${complete} de ${months.length} meses preenchidos.`) }
  function generateLists() { const missing = calendar.filter((item) => !item.date || !item.flavor || !item.price).length; if (missing) notify(`Preencha data, sabor e preço de ${missing} mês(es) antes de gerar as listas.`); else notify(`Listas de entregas de ${year} preparadas na demonstração.`) }
  const completeCount = calendar.filter((item) => item.date && item.flavor && item.price).length
  return <><PageHeader eyebrow="Administrativo" title="Calendário" subtitle="Lance todas as datas, sabores e preços do ano para gerar as listas de entrega." actions={<><Button secondary onClick={generateLists} icon={ClipboardList}>Gerar listas</Button><Button onClick={saveCalendar} icon={Check}>Salvar calendário</Button></>} /><div className="calendar-year-toolbar panel"><div><span>Calendário anual</span><strong>{year}</strong></div><div className="calendar-progress"><span>{completeCount} de 12 meses preenchidos</span><div><i style={{ width: `${(completeCount / 12) * 100}%` }} /></div></div><div className="calendar-controls-inline"><button className="year-arrow" onClick={() => changeYear(-1)}>‹</button><button className="year-arrow" onClick={() => changeYear(1)}>›</button></div></div><div className="panel table-panel calendar-table-panel"><div className="table-scroll"><table className="calendar-table"><thead><tr><th>Código</th><th>Mês</th><th>Data da pizza</th><th>Sabor da pizza</th><th>Preço vigente</th><th>Status</th></tr></thead><tbody>{calendar.map((item, index) => <tr key={item.code}><td className="code-cell">{item.code}</td><td><strong>{item.month}</strong></td><td><input className="calendar-inline-input" type="date" value={item.date} onChange={(event) => updateMonth(index, 'date', event.target.value)} /></td><td><select className="calendar-inline-select" value={item.flavor} onChange={(event) => updateMonth(index, 'flavor', event.target.value)}><option value="">Selecione o sabor</option>{flavors.map((flavor) => <option key={flavor}>{flavor}</option>)}</select></td><td><div className="price-input"><span>R$</span><input className="calendar-inline-input" type="number" min="0" step="0.01" placeholder="0,00" value={item.price} onChange={(event) => updateMonth(index, 'price', event.target.value)} /></div></td><td>{item.date && item.flavor && item.price ? <StatusPill tone="blue">Preenchido</StatusPill> : <StatusPill tone="pending">Pendente</StatusPill>}</td></tr>)}</tbody></table></div></div></>
}
function PeoplePage({ notify }) { const [modal, setModal] = useState(false); return <><TablePage eyebrow="Administrativo" title="Pessoas" subtitle="Cadastro único de clientes e fornecedores." actions={<Button onClick={() => setModal(true)} icon={UserPlus}>Nova pessoa</Button>}><div className="mini-tabs"><button className="active">Todas <span>68</span></button><button>Clientes <span>57</span></button><button>Fornecedores <span>11</span></button></div><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Nome</th><th>Tipo</th><th>Telefone</th><th>Rota</th><th>Status</th><th>Ações</th></tr></thead><tbody>{people.map((person) => <tr key={person.code}><td className="code-cell">{person.code}</td><td><strong>{person.name}</strong></td><td><span className={`type-label ${person.type === 'Cliente' ? 'client' : 'supplier'}`}>{person.type}</span></td><td>{person.phone}</td><td>{person.route}</td><td><StatusPill>{person.status}</StatusPill></td><td><div className="row-actions"><button onClick={() => notify(`Editando ${person.name}.`)}><Pencil size={15} /></button><button onClick={() => notify('A exclusão será lógica, mantendo o registro no log.')}><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div><div className="table-footer"><span>Mostrando 1 a 5 de 68 pessoas</span><div className="pagination"><button>‹</button><strong>1</strong><button>›</button></div></div></div></TablePage>{modal && <Modal title="Nova pessoa" onClose={() => setModal(false)}><div className="form-grid two"><CodeField label="Código" placeholder="69" /><SelectField label="Tipo" options={['Cliente','Fornecedor']} /><Field label="Nome / Razão social" placeholder="Nome completo" /><Field label="Telefone / WhatsApp" placeholder="(64) 99999-9999" /><Field label="E-mail" placeholder="email@exemplo.com" /><SelectField label="Rota" options={['Rota 01','Rota 02','Rota 03','Rota 04']} /></div><Field label="Endereço" placeholder="Rua, número, bairro e complemento" /></Modal>}</> }
function AccountsPage({ notify }) { const [modal, setModal] = useState(false); const accounts=[{code:401,bank:'Banco do Brasil',agency:'0001',account:'2050-8',type:'Conta corrente',pix:'PIX.CC 2050-8',main:true},{code:402,bank:'Caixa Econômica Federal',agency:'1234',account:'00000-0',type:'Conta poupança',pix:'Chave Pix cadastrada',main:false}]; return <><TablePage eyebrow="Administrativo" title="Contas bancárias" subtitle="Contas usadas para recebimentos e conciliação de Pix." actions={<Button onClick={() => setModal(true)} icon={Plus}>Nova conta</Button>}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Banco</th><th>Tipo</th><th>Agência</th><th>Conta</th><th>Chave / identificação Pix</th><th>Status</th><th>Ações</th></tr></thead><tbody>{accounts.map((account) => <tr key={account.code}><td className="code-cell">{account.code}</td><td><strong>{account.bank}</strong></td><td>{account.type}</td><td>{account.agency}</td><td>{account.account}</td><td>{account.pix}</td><td>{account.main ? <StatusPill tone="blue">Principal</StatusPill> : <StatusPill>Ativa</StatusPill>}</td><td><div className="row-actions"><button onClick={() => notify('Conta selecionada para edição.')}><Pencil size={15} /></button><button onClick={() => notify('A conta será inativada sem apagar o histórico.')}><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{modal && <Modal title="Nova conta bancária" onClose={() => setModal(false)}><div className="form-grid two"><CodeField label="Código da conta" placeholder="403" /><SelectField label="Banco" options={['Banco do Brasil','Caixa Econômica Federal','Outro banco']} /><SelectField label="Tipo de conta" options={['Conta corrente','Conta poupança']} /><Field label="Agência" placeholder="0001" /><Field label="Número da conta" placeholder="00000-0" /><Field label="Titular" value="Centro Espírita Céu União" /><Field label="Chave Pix" placeholder="Chave ou identificação" /></div></Modal>}</> }
function FlavorsPage({ notify }) { const [modal, setModal] = useState(false); const items=['Sabor do Dia (SD)','Calabresa','Frango','Presunto','Vegetariana','Lombinho canadense','SD S/CEB','SD S/PIM','SD S/CEB S/ORE','Queijo zero lactose']; return <><TablePage eyebrow="Administrativo" title="Sabores de pizza" subtitle="Cadastre os sabores tradicionais e especiais." actions={<Button onClick={() => setModal(true)} icon={Plus}>Novo sabor</Button>}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Sabor</th><th>Categoria</th><th>Descrição</th><th>Status</th><th>Ações</th></tr></thead><tbody>{items.map((item,index)=><tr key={item}><td className="code-cell">{301 + index}</td><td><div className="pizza-label"><Pizza size={16} /> <strong>{item}</strong></div></td><td>{index < 6 ? 'Tradicional' : 'Especial'}</td><td>{index === 0 ? 'Pizza do dia' : index < 6 ? 'Sabor de preferência do cliente' : 'Adaptação de ingredientes'}</td><td><StatusPill>Ativo</StatusPill></td><td><div className="row-actions"><button onClick={() => notify(`Editando o sabor ${item}.`)}><Pencil size={15} /></button><button onClick={() => notify('O sabor será inativado sem apagar o histórico.')}><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{modal && <Modal title="Novo sabor" onClose={() => setModal(false)}><CodeField label="Código do sabor" placeholder="311" /><Field label="Nome do sabor" placeholder="Ex.: Calabresa" /><SelectField label="Categoria" options={['Tradicional','Especial','Adaptação']} /><label className="form-field"><span>Descrição / ingredientes</span><textarea placeholder="Descreva os ingredientes e observações..." /></label></Modal>}</> }
function PricesPage({ notify }) { return <><PageHeader eyebrow="Administrativo" title="Preço vigente" subtitle="Mantenha o histórico de preços sem alterar entregas anteriores." actions={<Button onClick={() => notify('Novo preço registrado na demonstração.')} icon={Check}>Registrar novo preço</Button>} /><div className="price-highlight panel"><div className="price-highlight-icon"><Pizza size={26} /></div><div><span>Preço atualmente vigente</span><strong>R$ 60,00</strong><small>Desde 23/12/2025 · válido até novo reajuste</small></div><StatusPill tone="blue">Vigente</StatusPill></div><div className="panel table-panel"><div className="panel-heading"><div><span className="panel-kicker"><Clock3 size={16} /> Histórico</span><h2>Alterações de preço</h2></div></div><div className="table-scroll"><table><thead><tr><th>Código</th><th>Valor</th><th>Início da vigência</th><th>Fim da vigência</th><th>Registrado por</th><th>Status</th></tr></thead><tbody><tr><td className="code-cell">1002</td><td><strong>R$ 60,00</strong></td><td>23/12/2025</td><td>Atual</td><td>Administrador</td><td><StatusPill tone="blue">Vigente</StatusPill></td></tr><tr><td className="code-cell">1001</td><td><strong>R$ 50,00</strong></td><td>01/01/2024</td><td>22/12/2025</td><td>Administrador</td><td><StatusPill tone="muted">Histórico</StatusPill></td></tr></tbody></table></div></div></> }
function RoutesPage({ notify }) { const [modal, setModal] = useState(false); return <><TablePage eyebrow="Administrativo" title="Rotas de entrega" subtitle="Organize os clientes e entregadores de cada rota." actions={<Button onClick={() => setModal(true)} icon={Plus}>Nova rota</Button>}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Rota</th><th>Entregador</th><th>Clientes</th><th>Pizzas</th><th>Status</th><th>Ações</th></tr></thead><tbody>{routes.map((route) => <tr key={route.code}><td className="code-cell">{route.code}</td><td><strong>{route.name}</strong></td><td>{route.courier}</td><td>{route.clients}</td><td>{route.pizzas}</td><td><StatusPill>Ativa</StatusPill></td><td><div className="row-actions"><button onClick={() => notify(`Editando ${route.name}.`)}><Pencil size={15} /></button><button onClick={() => notify('A rota será inativada sem apagar as entregas anteriores.')}><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{modal && <Modal title="Nova rota" onClose={() => setModal(false)}><div className="form-grid two"><CodeField label="Código da rota" placeholder="205" /><Field label="Nome da rota" placeholder="Rota Centro" /><SelectField label="Entregador responsável" options={['Emivaldo Jr.','Adilson','Takeshi','Marcus']} /><Field label="Posição inicial" placeholder="1" /></div><label className="form-field"><span>Bairros que compõem a rota</span><textarea placeholder="Centro, Jardim América, Vila Nova..." /></label></Modal>}</> }
function UsersLogsPage({ notify }) { return <><TablePage eyebrow="Administrativo" title="Usuários e logs" subtitle="Acompanhe acessos e alterações realizadas no sistema." actions={<Button onClick={() => notify('Novo usuário preparado para cadastro.')} icon={UserPlus}>Novo usuário</Button>}><div className="security-cards"><div className="security-card"><ShieldCheck size={20} /><div><strong>Auditoria ativa</strong><span>Todos os registros possuem usuário, data e hora.</span></div></div><div className="security-card blue"><ShieldCheck size={20} /><div><strong>Exclusão lógica</strong><span>Nenhum dado histórico é apagado fisicamente.</span></div></div></div><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Data e hora</th><th>Usuário</th><th>Ação</th><th>Módulo</th><th>Registro</th></tr></thead><tbody>{[[9001,'16/08/2026 16:41','Administrador','Atualizou entrega','Entregas','Cliente 003'],[9002,'16/08/2026 15:22','Marcus','Confirmou entrega','Entregas','Cliente 040'],[9003,'15/08/2026 19:10','Administrador','Registrou pagamento','Financeiro','Cliente 055'],[9004,'15/08/2026 14:03','Administrador','Alterou preço vigente','Preços','R$ 60,00']].map((row) => <tr key={row.join('-')}><td className="code-cell">{row[0]}</td>{row.slice(1).map((value,index)=><td key={value}>{index === 0 ? <span className="date-label"><Clock3 size={14} />{value}</span> : index === 1 ? <strong>{value}</strong> : value}</td>)}</tr>)}</tbody></table></div></div></TablePage></> }

function recordDemoLog(recordLog, table, action, code, data) {
  recordLog?.({ table, action, code, data })
}

function EditablePricesPage({ notify, recordLog }) {
  const prices = [{ code: 1002, value: '60.00', start: '2025-12-23', end: '', status: 'Vigente' }, { code: 1001, value: '50.00', start: '2024-01-01', end: '2025-12-22', status: 'Histórico' }]
  const [editing, setEditing] = useState(null)
  function close() { setEditing(null) }
  function open(price = null) { setEditing(price || {}) }
  return <><PageHeader eyebrow="Administrativo" title="Preço vigente" subtitle="Mantenha o histórico de preços sem alterar entregas anteriores." actions={<Button onClick={() => open()} icon={Plus}>Novo preço</Button>} /><div className="price-highlight panel"><div className="price-highlight-icon"><Pizza size={26} /></div><div><span>Preço atualmente vigente</span><strong>R$ 60,00</strong><small>Desde 23/12/2025 · válido até novo reajuste</small></div><StatusPill tone="blue">Vigente</StatusPill></div><div className="panel table-panel"><div className="panel-heading"><div><span className="panel-kicker"><Clock3 size={16} /> Histórico</span><h2>Alterações de preço</h2></div></div><div className="table-scroll"><table><thead><tr><th>Código</th><th>Valor</th><th>Início da vigência</th><th>Fim da vigência</th><th>Status</th><th>Ações</th></tr></thead><tbody>{prices.map((price) => <tr key={price.code}><td className="code-cell">{price.code}</td><td><strong>R$ {price.value.replace('.', ',')}</strong></td><td>{price.start.split('-').reverse().join('/')}</td><td>{price.end ? price.end.split('-').reverse().join('/') : 'Atual'}</td><td><StatusPill tone={price.status === 'Vigente' ? 'blue' : 'muted'}>{price.status}</StatusPill></td><td><div className="row-actions"><button onClick={() => open(price)} aria-label="Editar preço"><Pencil size={15} /></button></div></td></tr>)}</tbody></table></div></div>{editing && <Modal title={editing.code ? 'Editar preço vigente' : 'Novo preço vigente'} onClose={close} onSave={() => { const code = editing.code || 1003; recordDemoLog(recordLog, 'precos', editing.code ? 'edit' : 'insert', code, 'Valor e período de vigência'); notify(`Preço ${code} salvo e alteração registrada no log.`) }}><div className="form-grid two"><CodeField label="Código do preço" value={editing.code || 1003} /><Field label="Valor da pizza" type="number" value={editing.value || ''} placeholder="60.00" /><Field label="Início da vigência" type="date" value={editing.start || ''} /><Field label="Fim da vigência" type="date" value={editing.end || ''} /></div><div className="info-note"><Clock3 size={18} /><div><strong>Histórico preservado</strong><span>O código é gerado automaticamente e o preço fica vinculado às entregas realizadas durante sua vigência.</span></div></div></Modal>}</>
}

function EditableRoutesPage({ notify, recordLog }) {
  const [editing, setEditing] = useState(null)
  function close() { setEditing(null) }
  return <><TablePage eyebrow="Administrativo" title="Rotas de entrega" subtitle="Organize os clientes e entregadores de cada rota." actions={<Button onClick={() => setEditing({})} icon={Plus}>Nova rota</Button>}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Rota</th><th>Entregador</th><th>Clientes</th><th>Pizzas</th><th>Status</th><th>Ações</th></tr></thead><tbody>{routes.map((route) => <tr key={route.code}><td className="code-cell">{route.code}</td><td><strong>{route.name}</strong></td><td>{route.courier}</td><td>{route.clients}</td><td>{route.pizzas}</td><td><StatusPill>Ativa</StatusPill></td><td><div className="row-actions"><button onClick={() => setEditing(route)} aria-label="Editar rota"><Pencil size={15} /></button><button onClick={() => notify('A rota será inativada sem apagar as entregas anteriores.')} aria-label="Inativar rota"><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{editing && <Modal title={editing.code ? 'Editar rota' : 'Nova rota'} onClose={close} onSave={() => { const code = editing.code || 205; recordDemoLog(recordLog, 'rotas', editing.code ? 'edit' : 'insert', code, 'Nome, entregador e composição da rota'); notify(`Rota ${code} salva e alteração registrada no log.`) }}><div className="form-grid two"><CodeField label="Código da rota" value={editing.code || 205} /><Field label="Nome da rota" value={editing.name || ''} placeholder="Rota Centro" /><SelectField label="Entregador responsável" value={editing.courier || ''} options={['Emivaldo Jr.','Adilson','Takeshi','Marcus']} /><Field label="Posição inicial" placeholder="1" /></div><TextAreaField label="Bairros que compõem a rota" value="Centro, Jardim América, Vila Nova..." /></Modal>}</>
}

function EditableFlavorsPage({ notify, recordLog }) {
  const items = ['Sabor do Dia (SD)','Calabresa','Frango','Presunto','Vegetariana','Lombinho canadense','SD S/CEB','SD S/PIM','SD S/CEB S/ORE','Queijo zero lactose'].map((name, index) => ({ code: 301 + index, name, category: index < 6 ? 'Tradicional' : 'Especial', description: index === 0 ? 'Pizza do dia' : index < 6 ? 'Sabor de preferência do cliente' : 'Adaptação de ingredientes' }))
  const [editing, setEditing] = useState(null)
  function close() { setEditing(null) }
  return <><TablePage eyebrow="Administrativo" title="Sabores de pizza" subtitle="Cadastre os sabores tradicionais e especiais." actions={<Button onClick={() => setEditing({})} icon={Plus}>Novo sabor</Button>}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Sabor</th><th>Categoria</th><th>Descrição</th><th>Status</th><th>Ações</th></tr></thead><tbody>{items.map((item) => <tr key={item.code}><td className="code-cell">{item.code}</td><td><div className="pizza-label"><Pizza size={16} /> <strong>{item.name}</strong></div></td><td>{item.category}</td><td>{item.description}</td><td><StatusPill>Ativo</StatusPill></td><td><div className="row-actions"><button onClick={() => setEditing(item)} aria-label="Editar sabor"><Pencil size={15} /></button><button onClick={() => notify('O sabor será inativado sem apagar o histórico.')} aria-label="Inativar sabor"><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{editing && <Modal title={editing.code ? 'Editar sabor' : 'Novo sabor'} onClose={close} onSave={() => { const code = editing.code || 311; recordDemoLog(recordLog, 'sabores', editing.code ? 'edit' : 'insert', code, 'Nome, categoria e descrição do sabor'); notify(`Sabor ${code} salvo e alteração registrada no log.`) }}><div className="form-grid two"><CodeField label="Código do sabor" value={editing.code || 311} /><Field label="Nome do sabor" value={editing.name || ''} placeholder="Ex.: Calabresa" /><SelectField label="Categoria" value={editing.category || ''} options={['Tradicional','Especial','Adaptação']} /></div><TextAreaField label="Descrição / ingredientes" value={editing.description || ''} placeholder="Descreva os ingredientes e observações..." /></Modal>}</>
}

function EditablePeoplePage({ notify, recordLog }) {
  const flavorOptions = ['Sabor do Dia (SD)', 'Calabresa', 'Frango', 'Presunto', 'Vegetariana', 'Lombinho canadense', 'SD S/CEB', 'SD S/PIM', 'SD S/CEB S/ORE', 'Queijo zero lactose']
  const relationOptions = ['Titular financeiro', 'Esposa', 'Esposo', 'Filho', 'Filha', 'Outro']
  const [editing, setEditing] = useState(null)
  const [contacts, setContacts] = useState([])
  const [preferences, setPreferences] = useState([])
  function open(person = {}) {
    setEditing(person)
    setContacts(person.code === 3 ? [{ name: 'JOÃO', relation: 'Titular financeiro', phone: '64 99999-9999', receives: false, pays: true }, { name: 'MARIA', relation: 'Esposa', phone: '64 98888-8888', receives: true, pays: false }] : [])
    setPreferences(person.code === 3 ? [{ flavor: 'Vegetariana', quantity: 1 }, { flavor: 'Sabor do Dia (SD)', quantity: 1 }] : [])
  }
  function close() { setEditing(null); setContacts([]); setPreferences([]) }
  function updateContact(index, field, value) { setContacts((current) => current.map((item, itemIndex) => itemIndex === index ? { ...item, [field]: value } : item)) }
  function updatePreference(index, field, value) { setPreferences((current) => current.map((item, itemIndex) => itemIndex === index ? { ...item, [field]: value } : item)) }
  return <><TablePage eyebrow="Administrativo" title="Pessoas" subtitle="Cadastro único de clientes e fornecedores, com contatos e preferências de pizza." actions={<Button onClick={() => open()} icon={UserPlus}>Nova pessoa</Button>}><div className="mini-tabs"><button className="active">Todas <span>68</span></button><button>Clientes <span>57</span></button><button>Fornecedores <span>11</span></button></div><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Nome</th><th>Tipo</th><th>Contatos</th><th>Sabores</th><th>Rota</th><th>Status</th><th>Ações</th></tr></thead><tbody>{people.map((person) => <tr key={person.code}><td className="code-cell">{person.code}</td><td><strong>{person.name}</strong></td><td><span className={`type-label ${person.type === 'Cliente' ? 'client' : 'supplier'}`}>{person.type}</span></td><td>{person.code === 3 ? '2 contatos' : '—'}</td><td>{person.code === 3 ? '2 sabores' : '—'}</td><td>{person.route}</td><td><StatusPill>{person.status}</StatusPill></td><td><div className="row-actions"><button onClick={() => open(person)} aria-label="Editar pessoa"><Pencil size={15} /></button><button onClick={() => { recordDemoLog(recordLog, 'pessoas', 'delete', person.code, 'Exclusão lógica solicitada'); notify('A exclusão será lógica e ficará registrada no log.') }} aria-label="Excluir pessoa"><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div><div className="table-footer"><span>Mostrando 1 a 5 de 68 pessoas</span><div className="pagination"><button>‹</button><strong>1</strong><button>›</button></div></div></div></TablePage>{editing && <Modal wide title={editing.code ? 'Editar pessoa' : 'Nova pessoa'} onClose={close} onSave={() => { const code = editing.code || 102; recordDemoLog(recordLog, 'pessoas', editing.code ? 'edit' : 'insert', code, `Dados principais, ${contacts.length} contato(s) e ${preferences.length} preferência(s) de pizza`); notify(`Pessoa ${code} salva com contatos e preferências registrados.`) }}><section className="master-detail-section"><div className="detail-section-heading"><div><span>Cadastro principal</span><strong>Identificação do cliente</strong></div><StatusPill tone="blue">Mestre</StatusPill></div><div className="form-grid two"><CodeField label="Código" value={editing.code || 102} /><SelectField label="Tipo" value={editing.type || ''} options={['Cliente','Fornecedor']} /><Field label="Nome principal / identificação" value={editing.name || ''} placeholder="Nome do cliente" /><Field label="Titular financeiro" value={editing.code === 3 ? 'JOÃO' : ''} placeholder="Nome de quem paga" /><SelectField label="Rota" value={editing.route || ''} options={['Rota 01','Rota 02','Rota 03','Rota 04','—']} /><Field label="E-mail geral" placeholder="email@exemplo.com" /></div><TextAreaField label="Endereço de entrega" value="Rua, número, bairro e complemento" /></section><section className="master-detail-section"><div className="detail-section-heading"><div><span>Contatos vinculados</span><strong>Quem recebe, paga ou pode ser contatado</strong></div><button type="button" className="secondary-button" onClick={() => setContacts((current) => [...current, { name: '', relation: 'Outro', phone: '', receives: false, pays: false }])}><Plus size={15} /> Adicionar contato</button></div>{contacts.length === 0 ? <div className="detail-empty">Nenhum contato cadastrado. Adicione esposa, esposo, filho, filha ou outro responsável.</div> : <><div className="detail-grid-header contact-grid"><span>Nome</span><span>Parentesco / função</span><span>Celular / WhatsApp</span><span>Recebe</span><span>Paga</span><span /></div>{contacts.map((contact, index) => <div className="detail-row contact-grid" key={`contact-${index}`}><input aria-label="Nome do contato" value={contact.name} onChange={(event) => updateContact(index, 'name', event.target.value)} placeholder="Nome" /><select aria-label="Parentesco ou função" value={contact.relation} onChange={(event) => updateContact(index, 'relation', event.target.value)}>{relationOptions.map((option) => <option key={option}>{option}</option>)}</select><input aria-label="Celular ou WhatsApp" value={contact.phone} onChange={(event) => updateContact(index, 'phone', event.target.value)} placeholder="(64) 99999-9999" /><label className="check-field"><input type="checkbox" checked={contact.receives} onChange={(event) => updateContact(index, 'receives', event.target.checked)} /><span>Sim</span></label><label className="check-field"><input type="checkbox" checked={contact.pays} onChange={(event) => updateContact(index, 'pays', event.target.checked)} /><span>Sim</span></label><button type="button" className="icon-button detail-remove" onClick={() => setContacts((current) => current.filter((_, itemIndex) => itemIndex !== index))} aria-label="Remover contato"><Trash2 size={15} /></button></div>)}</>}</section><section className="master-detail-section"><div className="detail-section-heading"><div><span>Preferências de pizza</span><strong>Sabores e quantidades do cliente</strong></div><button type="button" className="secondary-button" onClick={() => setPreferences((current) => [...current, { flavor: '', quantity: 1 }])}><Plus size={15} /> Adicionar sabor</button></div>{preferences.length === 0 ? <div className="detail-empty">Nenhuma preferência cadastrada. Adicione os sabores que compõem o pedido habitual.</div> : <><div className="detail-grid-header preference-grid"><span>Sabor cadastrado</span><span>Quantidade</span><span /></div>{preferences.map((preference, index) => <div className="detail-row preference-grid" key={`preference-${index}`}><select aria-label="Sabor cadastrado" value={preference.flavor} onChange={(event) => updatePreference(index, 'flavor', event.target.value)}><option value="">Selecione um sabor</option>{flavorOptions.map((flavor) => <option key={flavor}>{flavor}</option>)}</select><input aria-label="Quantidade de pizzas" type="number" min="1" step="1" value={preference.quantity} onChange={(event) => updatePreference(index, 'quantity', event.target.value)} /><button type="button" className="icon-button detail-remove" onClick={() => setPreferences((current) => current.filter((_, itemIndex) => itemIndex !== index))} aria-label="Remover sabor"><Trash2 size={15} /></button></div>)}</>}</section></Modal>}</>
}

function EditableAccountsPage({ notify, recordLog }) {
  const accounts = [{ code: 401, bank: 'Banco do Brasil', agency: '0001', account: '2050-8', type: 'Conta corrente', pix: 'PIX.CC 2050-8', main: true }, { code: 402, bank: 'Caixa Econômica Federal', agency: '1234', account: '00000-0', type: 'Conta poupança', pix: 'Chave Pix cadastrada', main: false }]
  const [editing, setEditing] = useState(null)
  function close() { setEditing(null) }
  return <><TablePage eyebrow="Administrativo" title="Contas bancárias" subtitle="Contas usadas para recebimentos e conciliação de Pix." actions={<Button onClick={() => setEditing({})} icon={Plus}>Nova conta</Button>}><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Banco</th><th>Tipo</th><th>Agência</th><th>Conta</th><th>Chave / identificação Pix</th><th>Status</th><th>Ações</th></tr></thead><tbody>{accounts.map((account) => <tr key={account.code}><td className="code-cell">{account.code}</td><td><strong>{account.bank}</strong></td><td>{account.type}</td><td>{account.agency}</td><td>{account.account}</td><td>{account.pix}</td><td>{account.main ? <StatusPill tone="blue">Principal</StatusPill> : <StatusPill>Ativa</StatusPill>}</td><td><div className="row-actions"><button onClick={() => setEditing(account)} aria-label="Editar conta"><Pencil size={15} /></button><button onClick={() => { recordDemoLog(recordLog, 'contas_bancarias', 'delete', account.code, 'Exclusão lógica solicitada'); notify('A conta será inativada sem apagar o histórico.') }} aria-label="Inativar conta"><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{editing && <Modal title={editing.code ? 'Editar conta bancária' : 'Nova conta bancária'} onClose={close} onSave={() => { const code = editing.code || 403; recordDemoLog(recordLog, 'contas_bancarias', editing.code ? 'edit' : 'insert', code, 'Banco, agência, conta, tipo e chave Pix'); notify(`Conta ${code} salva e alteração registrada no log.`) }}><div className="form-grid two"><CodeField label="Código da conta" value={editing.code || 403} /><SelectField label="Banco" value={editing.bank || ''} options={['Banco do Brasil','Caixa Econômica Federal','Outro banco']} /><SelectField label="Tipo de conta" value={editing.type || ''} options={['Conta corrente','Conta poupança']} /><Field label="Agência" value={editing.agency || ''} placeholder="0001" /><Field label="Número da conta" value={editing.account || ''} placeholder="00000-0" /><Field label="Titular" value="Centro Espírita Céu União" /><Field label="Chave Pix" value={editing.pix || ''} placeholder="Chave ou identificação" /></div></Modal>}</>
}

function UsersPage({ notify, recordLog }) {
  const users = [{ code: 5001, name: 'Administrador', email: 'admin@pizzafraterna.org', role: 'Administrador', status: 'Ativo' }, { code: 5002, name: 'Marcus', email: 'marcus@pizzafraterna.org', role: 'Entregador', status: 'Ativo' }, { code: 5003, name: 'Takeshi', email: 'takeshi@pizzafraterna.org', role: 'Entregador', status: 'Ativo' }]
  const [editing, setEditing] = useState(null)
  function close() { setEditing(null) }
  return <><TablePage eyebrow="Administrativo" title="Usuários" subtitle="Gerencie os acessos e os responsáveis pelos registros do sistema." actions={<Button onClick={() => setEditing({})} icon={UserPlus}>Novo usuário</Button>}><div className="security-cards"><div className="security-card"><ShieldCheck size={20} /><div><strong>Auditoria ativa</strong><span>Cada usuário fica identificado nos logs.</span></div></div><div className="security-card blue"><Users size={20} /><div><strong>Senha individual</strong><span>Cada pessoa poderá alterar sua própria senha.</span></div></div></div><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Usuário</th><th>E-mail</th><th>Perfil</th><th>Status</th><th>Ações</th></tr></thead><tbody>{users.map((user) => <tr key={user.code}><td className="code-cell">{user.code}</td><td><strong>{user.name}</strong></td><td>{user.email}</td><td>{user.role}</td><td><StatusPill>{user.status}</StatusPill></td><td><div className="row-actions"><button onClick={() => setEditing(user)} aria-label="Editar usuário"><Pencil size={15} /></button><button onClick={() => { recordDemoLog(recordLog, 'usuarios', 'delete', user.code, 'Inativação lógica solicitada'); notify('O usuário será inativado sem apagar os logs.') }} aria-label="Inativar usuário"><Trash2 size={15} /></button></div></td></tr>)}</tbody></table></div></div></TablePage>{editing && <Modal title={editing.code ? 'Editar usuário' : 'Novo usuário'} onClose={close} onSave={() => { const code = editing.code || 5004; recordDemoLog(recordLog, 'usuarios', editing.code ? 'edit' : 'insert', code, 'Nome, e-mail, perfil e status de acesso'); notify(`Usuário ${code} salvo e alteração registrada no log.`) }}><div className="form-grid two"><CodeField label="Código do usuário" value={editing.code || 5004} /><Field label="Nome" value={editing.name || ''} placeholder="Nome do usuário" /><Field label="E-mail" type="email" value={editing.email || ''} placeholder="usuario@pizzafraterna.org" /><SelectField label="Perfil" value={editing.role || ''} options={['Administrador','Entregador','Financeiro','Consulta']} /><SelectField label="Status" value={editing.status || ''} options={['Ativo','Inativo']} /><Field label="Telefone" placeholder="(64) 99999-9999" /></div><div className="info-note"><ShieldCheck size={18} /><div><strong>Acesso seguro</strong><span>O código é gerado automaticamente. A senha será criada no primeiro acesso ou redefinida pelo próprio usuário.</span></div></div></Modal>}</>
}

function LogsPage({ entries, notify }) {
  return <><TablePage eyebrow="Administrativo" title="Logs do sistema" subtitle="Consulte tudo que foi feito, por quem, onde e quais dados foram alterados." actions={<Button secondary onClick={() => notify('Relatório de logs preparado na demonstração.')} icon={Download}>Exportar logs</Button>}><div className="security-cards"><div className="security-card"><ShieldCheck size={20} /><div><strong>Auditoria completa</strong><span>Usuário, tabela, ação, data, hora e dados registrados.</span></div></div><div className="security-card blue"><FileText size={20} /><div><strong>Histórico protegido</strong><span>Logs não podem ser editados ou excluídos.</span></div></div></div><div className="panel table-panel"><div className="table-scroll"><table><thead><tr><th>Código</th><th>Data e hora</th><th>Usuário</th><th>Tabela</th><th>Ação</th><th>Registro</th><th>Dados</th></tr></thead><tbody>{entries.map((entry) => <tr key={entry.code}><td className="code-cell">{entry.code}</td><td><span className="date-label"><Clock3 size={14} />{entry.date}</span></td><td><strong>{entry.user}</strong></td><td>{entry.table}</td><td><StatusPill tone={entry.action === 'delete' ? 'pending' : entry.action === 'insert' ? 'active' : 'blue'}>{entry.action}</StatusPill></td><td>{entry.codeRef}</td><td>{entry.data}</td></tr>)}</tbody></table></div><div className="table-footer"><span>{entries.length} registros de auditoria</span><span className="green-text"><ShieldCheck size={15} /> Registro protegido</span></div></div></TablePage></>
}

function DeliveryListPage({ notify, company }) {
  const [date, setDate] = useState('')
  const [calendarDates, setCalendarDates] = useState([])
  const [routeUid, setRouteUid] = useState('all')
  const [routes, setRoutes] = useState([])
  const [rows, setRows] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  async function load() {
    setLoading(true)
    setError('')
    const calendarResult = await supabase.from('calendario_pizzas').select('uid,data_pizza,preco_vigente_uid').eq('empresa_uid', company.uid).gte('data_pizza', '2026-01-01').lte('data_pizza', '2026-12-31').eq('sem_pizza', false).eq('excluido', 'N').order('data_pizza')
    if (calendarResult.error) { setError(calendarResult.error.message); setLoading(false); return }
    const nextCalendarDates = calendarResult.data || []
    setCalendarDates(nextCalendarDates)
    const selectedDate = date && nextCalendarDates.some((calendar) => calendar.data_pizza === date) ? date : nextCalendarDates[nextCalendarDates.length - 1]?.data_pizza || ''
    if (selectedDate !== date) setDate(selectedDate)
    if (!selectedDate) { setRoutes([]); setRows([]); setLoading(false); return }
    const [routeResult, deliveryResult] = await Promise.all([
      supabase.from('rotas').select('uid,codigo,nome,entregador_uid').eq('empresa_uid', company.uid).eq('ativo', 'S').eq('excluido', 'N').order('codigo'),
      supabase.from('entregas').select('uid,codigo,cliente_uid,rota_uid,data_entrega,quantidade_solicitada,quantidade_entregue,status,reagendada_para,fechada_em').eq('empresa_uid', company.uid).eq('data_entrega', selectedDate).eq('excluido', 'N').order('rota_uid').order('codigo'),
    ])
    const firstError = routeResult.error || deliveryResult.error
    if (firstError) { setError(firstError.message); setLoading(false); return }
    const deliveries = deliveryResult.data || []
    const clientUids = [...new Set(deliveries.map((row) => row.cliente_uid).filter(Boolean))]
    const deliveryUids = deliveries.map((row) => row.uid)
    const [peopleResult, itemResult, contactResult] = await Promise.all([
      clientUids.length ? supabase.from('pessoas').select('uid,controle,nome_principal,rota_uid,ordem_rota,endereco,bairro').eq('empresa_uid', company.uid).in('uid', clientUids) : Promise.resolve({ data: [], error: null }),
      deliveryUids.length ? supabase.from('entrega_itens').select('entrega_uid,sabor_uid,quantidade_solicitada,quantidade_entregue,preco_unitario').eq('empresa_uid', company.uid).in('entrega_uid', deliveryUids).eq('excluido', 'N').order('codigo') : Promise.resolve({ data: [], error: null }),
      clientUids.length ? supabase.from('pessoa_contatos').select('pessoa_uid,nome,telefone_whatsapp,principal').eq('empresa_uid', company.uid).in('pessoa_uid', clientUids).eq('ativo', 'S').eq('excluido', 'N').order('principal', { ascending: false }).order('codigo') : Promise.resolve({ data: [], error: null }),
    ])
    if (peopleResult.error || itemResult.error || contactResult.error) { setError((peopleResult.error || itemResult.error || contactResult.error).message); setLoading(false); return }
    const people = Object.fromEntries((peopleResult.data || []).map((person) => [person.uid, person]))
    const contacts = {}
    ;(contactResult.data || []).forEach((contact) => { if (!contacts[contact.pessoa_uid] || contact.principal) contacts[contact.pessoa_uid] = contact })
    const flavorUids = [...new Set((itemResult.data || []).map((item) => item.sabor_uid).filter(Boolean))]
    const flavorResult = flavorUids.length ? await supabase.from('sabores').select('uid,nome,sigla').eq('empresa_uid', company.uid).in('uid', flavorUids) : { data: [], error: null }
    if (flavorResult.error) { setError(flavorResult.error.message); setLoading(false); return }
    const flavors = Object.fromEntries((flavorResult.data || []).map((flavor) => [flavor.uid, flavor]))
    const itemsByDelivery = {}
    ;(itemResult.data || []).forEach((item) => { itemsByDelivery[item.entrega_uid] = [...(itemsByDelivery[item.entrega_uid] || []), item] })
    const nextRoutes = routeResult.data || []
    const courierUids = [...new Set(nextRoutes.map((route) => route.entregador_uid).filter(Boolean))]
    const courierResult = courierUids.length ? await supabase.from('entregadores_rotas').select('uid,nome').eq('empresa_uid', company.uid).in('uid', courierUids) : { data: [], error: null }
    if (courierResult.error) { setError(courierResult.error.message); setLoading(false); return }
    const couriers = Object.fromEntries((courierResult.data || []).map((courier) => [courier.uid, courier.nome]))
    const routesWithCourier = nextRoutes.map((route) => ({ ...route, courierName: couriers[route.entregador_uid] || 'Não definido' }))
    setRoutes(routesWithCourier)
    if (routeUid === 'all' && routesWithCourier.length) {
      const defaultRoute = routesWithCourier.find((route) => /rota\s*0?1/i.test(route.nome)) || routesWithCourier[0]
      setRouteUid(defaultRoute.uid)
    }
    setRows(deliveries.map((delivery) => ({
      ...delivery,
      person: { ...people[delivery.cliente_uid], telefone_whatsapp: contacts[delivery.cliente_uid]?.telefone_whatsapp, contato_nome: contacts[delivery.cliente_uid]?.nome },
      route: routesWithCourier.find((route) => route.uid === delivery.rota_uid),
      items: (itemsByDelivery[delivery.uid] || []).map((item) => ({ ...item, flavor: flavors[item.sabor_uid] })),
    })))
    setLoading(false)
  }

  useEffect(() => { load() }, [company.uid, date])

  const routeMap = Object.fromEntries(routes.map((route) => [route.uid, route]))
  const filtered = rows.filter((row) => routeUid === 'all' || row.rota_uid === routeUid).sort((a, b) => (Number(a.person?.ordem_rota || 999999) - Number(b.person?.ordem_rota || 999999)) || (Number(a.person?.controle || 0) - Number(b.person?.controle || 0)))
  const selectedRoute = routeUid === 'all' ? null : routeMap[routeUid]
  const flavorSummary = Object.values(filtered.flatMap((row) => row.items).reduce((summary, item) => {
    const key = item.flavor?.uid || item.sabor_uid || item.flavor?.sigla || item.flavor?.nome || 'sem-sabor'
    if (!summary[key]) summary[key] = { sigla: item.flavor?.sigla || '—', nome: item.flavor?.nome || 'Sabor não informado', quantidade: 0 }
    summary[key].quantidade += Number(item.quantidade_solicitada || 0)
    return summary
  }, {}))
  const totalPizzas = filtered.reduce((total, row) => total + Number(row.quantidade_solicitada || 0), 0)

  return <div className="delivery-print-page"><PageHeader eyebrow="Entregas" title="Lista de entregas" subtitle="Lista para impressão organizada pela posição da rota." actions={<><button className="secondary-button" onClick={load}><RefreshCw size={16} />Atualizar</button><button className="secondary-button" onClick={() => window.print()}><Printer size={16} />Imprimir</button></>} /><div className="selection-bar panel"><label className="form-field"><span>Data da entrega</span><select value={date} onChange={(event) => setDate(event.target.value)} disabled={loading && !calendarDates.length}><option value="">Selecione uma data</option>{calendarDates.map((calendar) => <option key={calendar.uid} value={calendar.data_pizza}>{new Date(`${calendar.data_pizza}T12:00:00`).toLocaleDateString('pt-BR')}</option>)}</select></label><label className="form-field"><span>Rota</span><select value={routeUid} onChange={(event) => setRouteUid(event.target.value)}><option value="all">Todas as rotas</option>{routes.map((route) => <option key={route.uid} value={route.uid}>{route.nome}</option>)}</select></label><div className="selection-info"><span>Clientes na lista</span><strong>{filtered.length}</strong></div></div>{loading ? <div className="panel data-loading"><RefreshCw size={18} /> Carregando lista...</div> : error ? <div className="panel data-error"><ShieldCheck size={18} /><span>{error}</span></div> : !filtered.length ? <div className="panel data-empty">Nenhuma entrega encontrada para esta seleção. A data do calendário precisa estar confirmada.</div> : <section className="print-sheet panel"><header className="print-sheet-header"><div className="print-brand"><div className="print-brand-mark"><Pizza size={22} /></div><div><strong>{company?.nome_exibicao || 'Pizza Fraterna'}</strong><span>Lista de entregas</span></div></div><div className="print-meta"><div><span>Data da entrega</span><strong>{date ? new Date(`${date}T12:00:00`).toLocaleDateString('pt-BR') : '—'}</strong></div><div><span>Rota</span><strong>{selectedRoute?.nome || 'Todas as rotas'}</strong></div><div><span>Entregador</span><strong>{selectedRoute?.courierName || 'Não definido'}</strong></div></div></header><div className="print-summary"><div className="print-summary-total"><span>Total de pizzas</span><strong>{totalPizzas}</strong><small>{filtered.length} cliente(s)</small></div><div className="print-flavor-summary">{flavorSummary.map((item) => <div key={`${item.sigla}-${item.nome}`}><strong>{item.quantidade} - {item.sigla}</strong></div>)}</div></div><div className="print-list-heading"><strong>Clientes da rota</strong><span>Ordem de entrega pela posição cadastrada</span></div><div className="print-client-list">{filtered.map((row) => <article className="print-client-row" key={row.uid}><div className="print-client-main"><div className="print-client-data"><div className="print-client-name-row"><strong>{row.person?.ordem_rota || row.person?.controle || '—'} · {row.person?.nome_principal || 'Cliente não encontrado'}</strong><span className="print-client-phone">{row.person?.telefone_whatsapp || row.person?.celular || 'Contato não informado'}</span></div><span className="print-address">{row.person?.endereco || 'Endereço não informado'}{row.person?.bairro ? ` · ${row.person.bairro}` : ''}</span><div className="print-client-order-row"><span className="print-client-order">{row.items.map((item) => `${item.quantidade_solicitada}x ${item.flavor?.sigla || item.flavor?.nome || 'Sabor'}`).join(' · ') || `${row.quantidade_solicitada} pizza(s)`}</span><div className="print-client-fields"><span>Entregue:</span><i /><span>Recebido:</span><i /><span>Saldo:</span><i /></div></div></div></div></article>)}</div><footer className="print-sheet-footer"><span>Pizza Fraterna · documento de conferência da entrega</span><span>Impresso em {new Date().toLocaleString('pt-BR')}</span></footer></section>}</div>
}
function DeliveryLaunchPage({ notify, company, profile }) {
  const [date, setDate] = useState('')
  const [calendarDates, setCalendarDates] = useState([])
  const [routeUid, setRouteUid] = useState('all')
  const [listStatusFilter, setListStatusFilter] = useState('all')
  const [routes, setRoutes] = useState([])
  const [rows, setRows] = useState([])
  const [draftQuantities, setDraftQuantities] = useState({})
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [savingUid, setSavingUid] = useState('')
  const [noteRow, setNoteRow] = useState(null)
  const [noteText, setNoteText] = useState('')

  async function load() {
    setLoading(true)
    setError('')
    const calendarResult = await supabase.from('calendario_pizzas').select('uid,data_pizza').eq('empresa_uid', company.uid).gte('data_pizza', '2026-01-01').lte('data_pizza', '2026-12-31').eq('sem_pizza', false).eq('excluido', 'N').order('data_pizza')
    if (calendarResult.error) { setError(calendarResult.error.message); setLoading(false); return }
    const nextCalendarDates = calendarResult.data || []
    setCalendarDates(nextCalendarDates)
    const selectedDate = date && nextCalendarDates.some((calendar) => calendar.data_pizza === date) ? date : nextCalendarDates[nextCalendarDates.length - 1]?.data_pizza || ''
    if (selectedDate !== date) setDate(selectedDate)
    if (!selectedDate) { setRows([]); setLoading(false); return }
    const [routeResult, deliveryResult] = await Promise.all([
      supabase.from('rotas').select('uid,codigo,nome').eq('empresa_uid', company.uid).eq('ativo', 'S').eq('excluido', 'N').order('codigo'),
      supabase.from('entregas').select('uid,codigo,cliente_uid,rota_uid,data_entrega,quantidade_solicitada,quantidade_entregue,status,ausente,observacoes,fechada_em').eq('empresa_uid', company.uid).eq('data_entrega', selectedDate).eq('excluido', 'N').order('codigo'),
    ])
    const firstError = routeResult.error || deliveryResult.error
    if (firstError) { setError(firstError.message); setLoading(false); return }
    const nextRoutes = routeResult.data || []
    setRoutes(nextRoutes)
    if (routeUid === 'all' && nextRoutes.length) {
      const defaultRoute = nextRoutes.find((route) => /rota\s*0?1/i.test(route.nome)) || nextRoutes[0]
      setRouteUid(defaultRoute.uid)
    }
    const deliveries = deliveryResult.data || []
    const clientUids = [...new Set(deliveries.map((row) => row.cliente_uid).filter(Boolean))]
    const deliveryUids = deliveries.map((row) => row.uid)
    const [peopleResult, itemResult] = await Promise.all([
      clientUids.length ? supabase.from('pessoas').select('uid,controle,nome_principal,rota_uid,ordem_rota,endereco,bairro').eq('empresa_uid', company.uid).in('uid', clientUids) : Promise.resolve({ data: [], error: null }),
      deliveryUids.length ? supabase.from('entrega_itens').select('uid,entrega_uid,sabor_uid,quantidade_solicitada,quantidade_entregue').eq('empresa_uid', company.uid).in('entrega_uid', deliveryUids).eq('excluido', 'N').order('codigo') : Promise.resolve({ data: [], error: null }),
    ])
    if (peopleResult.error || itemResult.error) { setError((peopleResult.error || itemResult.error).message); setLoading(false); return }
    const flavorUids = [...new Set((itemResult.data || []).map((item) => item.sabor_uid).filter(Boolean))]
    const flavorResult = flavorUids.length ? await supabase.from('sabores').select('uid,nome,sigla').eq('empresa_uid', company.uid).in('uid', flavorUids) : { data: [], error: null }
    if (flavorResult.error) { setError(flavorResult.error.message); setLoading(false); return }
    const people = Object.fromEntries((peopleResult.data || []).map((person) => [person.uid, person]))
    const flavors = Object.fromEntries((flavorResult.data || []).map((flavor) => [flavor.uid, flavor]))
    const itemsByDelivery = {}
    ;(itemResult.data || []).forEach((item) => { itemsByDelivery[item.entrega_uid] = [...(itemsByDelivery[item.entrega_uid] || []), { ...item, flavor: flavors[item.sabor_uid] }] })
    const nextRows = deliveries.map((delivery) => ({ ...delivery, person: people[delivery.cliente_uid], route: nextRoutes.find((route) => route.uid === delivery.rota_uid), items: itemsByDelivery[delivery.uid] || [] })).sort((a, b) => (Number(a.status === 'Entregue' || a.ausente === 'S') - Number(b.status === 'Entregue' || b.ausente === 'S')) || (Number(a.person?.ordem_rota || 999999) - Number(b.person?.ordem_rota || 999999)) || (Number(a.person?.controle || 0) - Number(b.person?.controle || 0)))
    setRows(nextRows)
    setDraftQuantities(Object.fromEntries(nextRows.map((row) => [row.uid, Number(row.quantidade_entregue || row.quantidade_solicitada || 0)])))
    setLoading(false)
  }

  useEffect(() => { load() }, [company.uid, date, routeUid])

  const routeMap = Object.fromEntries(routes.map((route) => [route.uid, route]))
  const filtered = rows.filter((row) => routeUid === 'all' || row.rota_uid === routeUid)
  const listHasRows = filtered.length > 0
  const listOpen = routeUid !== 'all' && listHasRows && filtered.every((row) => !row.fechada_em)
  const listClosed = routeUid !== 'all' && listHasRows && !listOpen
  const canManageList = routeUid !== 'all' && listHasRows
  const listStatus = routeUid === 'all' ? 'Selecione uma rota' : listClosed ? 'Fechada' : listOpen ? 'Aberta' : 'Sem lista'
  const statusFilterMatches = listStatusFilter === 'all' || (listStatusFilter === 'closed' ? listClosed : listOpen)
  const visibleRows = statusFilterMatches ? filtered : []

  function changeQuantity(row, amount) {
    if (!listOpen) return
    setDraftQuantities((current) => ({ ...current, [row.uid]: Math.max(0, Math.min(Number(row.quantidade_solicitada || 0), Number(current[row.uid] || 0) + amount)) }))
  }

  async function confirmDelivery(row, checked, isAbsent = false) {
    if (!listOpen) { notify('Esta lista não está aberta para alterações.'); return }
    const requested = Number(row.quantidade_solicitada || 0)
    const delivered = isAbsent ? 0 : checked ? Math.min(Number(draftQuantities[row.uid] || 0), requested) : 0
    setSavingUid(row.uid)
    const values = [...row.items].sort((a, b) => Number(a.codigo || 0) - Number(b.codigo || 0))
    let remaining = delivered
    const itemResults = await Promise.all(values.map((item) => {
      const quantity = Math.min(Number(item.quantidade_solicitada || 0), remaining)
      remaining -= quantity
      return supabase.from('entrega_itens').update({ quantidade_entregue: quantity }).eq('uid', item.uid)
    }))
    const itemError = itemResults.find((result) => result.error)
    if (itemError) { notify(itemError.error.message); setSavingUid(''); return }
    const statusValues = { ausente: isAbsent ? 'S' : 'N' }
    if (!values.length) {
      const result = await supabase.from('entregas').update({ quantidade_entregue: delivered, status: delivered === requested && requested > 0 ? 'Entregue' : 'Não entregue', ...statusValues }).eq('uid', row.uid).is('fechada_em', null)
      if (result.error) { notify(result.error.message); setSavingUid(''); return }
    } else {
      const result = await supabase.from('entregas').update(statusValues).eq('uid', row.uid).is('fechada_em', null)
      if (result.error) { notify(result.error.message); setSavingUid(''); return }
    }
    notify(isAbsent && checked ? `Ausência de ${row.person?.nome_principal || 'cliente'} registrada.` : checked ? `Entrega de ${row.person?.nome_principal || 'cliente'} confirmada.` : `Entrega de ${row.person?.nome_principal || 'cliente'} desmarcada.`)
    setSavingUid('')
    load()
  }

  async function handleDeliveryStatus(row, type, checked) {
    if (type === 'absent' && checked) setDraftQuantities((current) => ({ ...current, [row.uid]: 0 }))
    await confirmDelivery(row, checked, type === 'absent' && checked)
  }

  async function saveObservation() {
    if (!noteRow || !listOpen) { notify('A lista está fechada e não permite alterar observações.'); return }
    const result = await supabase.from('entregas').update({ observacoes: noteText.trim() || null }).eq('uid', noteRow.uid).eq('empresa_uid', company.uid).is('fechada_em', null)
    if (result.error) { notify(result.error.message); return }
    notify('Observação da entrega salva.')
    setNoteRow(null)
    load()
  }

  async function closeList() {
    if (!canManageList || !listOpen) return
    if (!profile?.uid) { notify('Não foi possível identificar o usuário que está fechando a lista.'); return }
    const selectedRoute = routeMap[routeUid]?.nome || 'rota selecionada'
    const deliveryDate = date ? new Date(`${date}T12:00:00`).toLocaleDateString('pt-BR') : 'data selecionada'
    const confirmed = window.confirm(`Confirma o fechamento da lista da ${selectedRoute}, em ${deliveryDate}?\n\nDepois do fechamento, as quantidades e confirmações não poderão mais ser alteradas.`)
    if (!confirmed) return
    const result = await supabase.from('entregas').update({ fechada_em: new Date().toISOString(), fechada_por_uid: profile.uid }).eq('empresa_uid', company.uid).eq('data_entrega', date).eq('rota_uid', routeUid).eq('excluido', 'N').is('fechada_em', null)
    if (result.error) { notify(result.error.message); return }
    notify(`Lista da ${selectedRoute} fechada com sucesso.`)
    load()
  }

  const totalPizzas = filtered.reduce((total, row) => total + Number(row.quantidade_solicitada || 0), 0)
  const deliveredPizzas = filtered.reduce((total, row) => total + Number(row.quantidade_entregue || 0), 0)
  const pendingPizzas = Math.max(0, totalPizzas - deliveredPizzas)

  return <div className="delivery-launch-page"><PageHeader eyebrow="Entregas" title="Lançamento de entrega" subtitle="Confirme pelo celular a quantidade entregue para cada cliente." actions={<><button className="secondary-button" onClick={load}><RefreshCw size={16} />Atualizar</button>{canManageList && listOpen ? <button className="primary-button small-button" onClick={closeList}><Lock size={16} />Fechar lista</button> : null}</>} /><div className="selection-bar panel delivery-launch-selection"><label className="form-field"><span>Data da entrega</span><select value={date} onChange={(event) => setDate(event.target.value)} disabled={loading && !calendarDates.length}><option value="">Selecione uma data</option>{calendarDates.map((calendar) => <option key={calendar.uid} value={calendar.data_pizza}>{new Date(`${calendar.data_pizza}T12:00:00`).toLocaleDateString('pt-BR')}</option>)}</select></label><label className="form-field"><span>Rota</span><select value={routeUid} onChange={(event) => setRouteUid(event.target.value)}><option value="all">Todas as rotas</option>{routes.map((route) => <option key={route.uid} value={route.uid}>{route.nome}</option>)}</select></label><label className="form-field"><span>Filtrar listas por status</span><select value={listStatusFilter} onChange={(event) => setListStatusFilter(event.target.value)}><option value="all">Todas</option><option value="open">Abertas</option><option value="closed">Fechadas</option></select></label><div className={`selection-info delivery-list-status ${listClosed ? 'closed' : listOpen ? 'open' : ''}`}><span>Status da lista selecionada</span><strong>{listStatus}</strong></div></div><section className="delivery-launch-summary panel"><div><span>Total de pizzas</span><strong>{totalPizzas}</strong></div><div><span>Pizzas entregues</span><strong className="summary-delivered">{deliveredPizzas}</strong></div><div><span>Pizzas não entregues</span><strong className="summary-pending">{pendingPizzas}</strong></div><div><span>Clientes na rota</span><strong>{filtered.length}</strong></div></section><div className="delivery-mobile-tip"><Smartphone size={18} /><span>{listClosed ? 'Lista fechada: somente consulta. Não é possível alterar quantidades ou confirmações.' : routeUid === 'all' ? 'Selecione uma rota para lançar as entregas.' : 'Use + ou − para ajustar a quantidade e marque o check somente após entregar.'}</span></div>{loading ? <div className="panel data-loading"><RefreshCw size={18} /> Carregando lançamentos...</div> : error ? <div className="panel data-error"><ShieldCheck size={18} /><span>{error}</span></div> : !filtered.length ? <div className="panel data-empty">Nenhuma entrega encontrada para esta data e rota. Gere a lista primeiro.</div> : !visibleRows.length ? <div className="panel data-empty">A lista da rota selecionada não corresponde ao filtro de status escolhido.</div> : <div className="delivery-card-list">{visibleRows.map((row) => { const quantity = Number(draftQuantities[row.uid] || 0); const confirmed = row.status === 'Entregue'; const absent = row.ausente === 'S'; return <article className={`delivery-card ${confirmed ? 'confirmed' : ''} ${absent ? 'absent' : ''}`} key={row.uid}><div className="delivery-card-header"><span className="delivery-position">#{row.person?.ordem_rota || '—'}</span><div><strong>{row.person?.nome_principal || 'Cliente não encontrado'}</strong><small>{row.person?.bairro || row.person?.endereco || 'Endereço não informado'} · Controle {row.person?.controle ?? '—'}</small></div><span className="delivery-card-route">{row.route?.nome || '—'}</span></div><div className="delivery-card-order"><span>Pedido</span><strong>{row.items.map((item) => `${item.quantidade_solicitada}x ${item.flavor?.sigla || item.flavor?.nome || 'Sabor'}`).join(' · ') || `${row.quantidade_solicitada} pizza(s)`}</strong></div><div className="delivery-card-actions">{listOpen ? <div className="quantity-stepper"><button type="button" onClick={() => changeQuantity(row, 1)} aria-label="Adicionar uma pizza"><Plus size={22} /></button><output aria-label="Quantidade entregue">{quantity}</output><button type="button" onClick={() => changeQuantity(row, -1)} aria-label="Retirar uma pizza"><Minus size={22} /></button></div> : null}<div className="delivery-card-checks"><label className="delivery-confirm"><input type="checkbox" checked={confirmed} disabled={savingUid === row.uid || !listOpen} onChange={(event) => handleDeliveryStatus(row, 'delivered', event.target.checked)} /><span className="confirm-check"><Check size={18} /></span><span>Entregue</span></label><label className="delivery-confirm delivery-absent"><input type="checkbox" checked={absent} disabled={savingUid === row.uid || !listOpen} onChange={(event) => handleDeliveryStatus(row, 'absent', event.target.checked)} /><span className="confirm-check absent-check"><X size={17} /></span><span>Ausente / Não entregue</span></label>{listOpen ? <button type="button" className="delivery-note-button" onClick={() => { setNoteRow(row); setNoteText(row.observacoes || '') }}><MessageCircle size={15} />Observação</button> : null}</div></div></article> })}</div>}{noteRow && <Modal title="Observação da entrega" onClose={() => setNoteRow(null)} onSave={saveObservation} saveLabel="Salvar observação"><label className="form-field"><span>Observação</span><textarea value={noteText} onChange={(event) => setNoteText(event.target.value)} placeholder="Ex.: entregar mais tarde, depois das 18h; cliente mudou de endereço..." /></label></Modal>}</div>
}
function ManualSettlementPage({ notify }) { return <><PageHeader eyebrow="Financeiro" title="Baixa financeira manual" subtitle="Registre o pagamento e associe às entregas abertas do cliente." actions={<Button onClick={() => notify('Pagamento registrado na demonstração.')} icon={Check}>Registrar pagamento</Button>} /><div className="form-layout settlement-layout"><section className="panel form-panel"><div className="panel-heading"><div><span className="panel-kicker"><HandCoins size={16} /> Novo pagamento</span><h2>Dados do recebimento</h2></div></div><div className="form-grid two"><Field label="Código do cliente" placeholder="Ex.: 003" /><Field label="Data do pagamento" value="2026-08-16" type="date" /><Field label="Valor recebido" placeholder="R$ 0,00" /><SelectField label="Conta bancária" options={['Banco do Brasil · 2050-8','Caixa Econômica · 00000-0']} /><SelectField label="Forma de pagamento" options={['Pix','Transferência','Dinheiro']} /><Field label="Identificação / referência Pix" placeholder="PIX.CC 2050-8" /></div><label className="form-field"><span>Observação</span><textarea placeholder="Informações adicionais sobre o recebimento..." /></label></section><aside className="panel open-balance-panel"><div className="panel-heading"><div><span className="panel-kicker"><CircleDollarSign size={16} /> Cliente 003</span><h2>WELIA</h2></div><StatusPill tone="pending">Devedor</StatusPill></div><div className="balance-large">R$ 180,00<small>saldo em aberto</small></div><div className="open-delivery-list">{['07/08/2026 · 1x Sabor do Dia','16/08/2026 · 1x Sabor do Dia','23/08/2026 · 1x Sabor do Dia'].map((item,index)=><label key={item}><input type="checkbox" defaultChecked={index === 0} /><span>{item}</span><strong>R$ 60,00</strong></label>)}</div></aside></div></> }
function StatementSettlementPage({ notify }) { return <><PageHeader eyebrow="Financeiro" title="Baixa por extrato" subtitle="Importe o extrato bancário e concilie os recebimentos Pix." actions={<Button secondary onClick={() => notify('Modelo de extrato baixado.')} icon={Download}>Baixar modelo</Button>} /><div className="upload-box panel"><div className="upload-icon"><Upload size={25} /></div><div><h2>Importar extrato bancário</h2><p>Arraste um arquivo CSV ou OFX para começar a conciliação.</p><span>Os arquivos serão processados somente após sua confirmação.</span></div><Button onClick={() => notify('Seletor de arquivo aberto na demonstração.')} icon={Upload}>Selecionar arquivo</Button></div><div className="panel table-panel"><div className="panel-heading"><div><span className="panel-kicker"><FileSpreadsheet size={16} /> Extrato demonstrativo</span><h2>Transações para conciliação</h2></div><StatusPill tone="blue">3 pendentes</StatusPill></div><div className="table-scroll"><table><thead><tr><th>Data</th><th>Descrição bancária</th><th>Valor</th><th>Cliente sugerido</th><th>Status</th><th>Ação</th></tr></thead><tbody>{[['16/08/2026','PIX RECEBIDO - WELIA','R$ 60,00','003 · WELIA','Pendente'],['15/08/2026','PIX RECEBIDO - MARIA HELENA','R$ 180,00','010 · MARIA HELENA','Conciliado'],['15/08/2026','PIX RECEBIDO - CLIENTE 055','R$ 120,00','055 · SELMA ZEFERINO','Pendente']].map((row,index)=><tr key={row[0]+row[1]}>{row.slice(0,4).map((value)=><td key={value}>{value}</td>)}<td><StatusPill tone={row[4] === 'Conciliado' ? 'active' : 'pending'}>{row[4]}</StatusPill></td><td>{index === 1 ? <span className="green-text"><Check size={15} /> OK</span> : <button className="table-link" onClick={() => notify('Transação vinculada ao cliente na demonstração.')}>Conciliar</button>}</td></tr>)}</tbody></table></div></div></> }
function CollectionsPage({ notify }) { return <><PageHeader eyebrow="Financeiro" title="Cobrança e WhatsApp" subtitle="Monte um resumo das entregas pagas e em aberto para o cliente." actions={<Button onClick={() => notify('Mensagem pronta para abrir no WhatsApp.')} icon={MessageCircle}>Abrir WhatsApp</Button>} /><div className="collection-search panel"><Search size={18} /><input placeholder="Digite o código ou nome do cliente" defaultValue="003 · WELIA" /><button className="primary-button small-button" onClick={() => notify('Cliente localizado.')}>Consultar</button></div><div className="collection-grid"><section className="panel customer-summary"><div className="customer-heading"><div className="big-avatar">W</div><div><span>Código 003</span><h2>WELIA</h2><p>Rota 01 · 64 9248-6334</p></div><StatusPill tone="pending">Saldo devedor</StatusPill></div><div className="collection-balance"><span>Saldo do período selecionado</span><strong>R$ 180,00</strong><small>1º semestre de 2026</small></div><div className="semester-switch"><button className="active">1º semestre</button><button>2º semestre</button></div></section><section className="panel customer-history"><div className="panel-heading"><div><span className="panel-kicker"><FileText size={16} /> Resumo para cobrança</span><h2>Entregas do semestre</h2></div><button className="text-action" onClick={() => notify('Resumo copiado para a mensagem.')}>Copiar resumo</button></div><div className="history-row paid"><Check size={16} /><div><strong>07/08/2026 · 1x Sabor do Dia</strong><span>Pagamento identificado em 08/08/2026</span></div><b>R$ 60,00</b></div><div className="history-row open"><Clock3 size={16} /><div><strong>16/08/2026 · 1x Sabor do Dia</strong><span>Entrega realizada · pagamento em aberto</span></div><b>R$ 60,00</b></div><div className="history-row open"><Clock3 size={16} /><div><strong>23/08/2026 · 1x Sabor do Dia</strong><span>Entrega prevista</span></div><b>R$ 60,00</b></div><div className="message-preview"><MessageCircle size={17} /><span>Olá, WELIA! Segue o resumo das suas entregas da Pizza Fraterna...</span></div></section></div></> }
function ReportPage({ type, notify }) { const configs={reportRouteDeliveries:['Entrega por rota','Acompanhe quantidade planejada e entregue por rota.','Rotas'],reportRoutePayments:['Pagamento por rota','Compare os recebimentos de cada rota.','Rotas'],reportDeliveryDate:['Entrega por data','Consulte as entregas realizadas em um período.','Datas'],reportPaymentsDate:['Pagamento por entrega','Veja os pagamentos associados às entregas.','Financeiro'],reportCustomer:['Extrato por cliente','Consulte o histórico completo de um cliente.','Clientes'],reportCourier:['Desempenho por entregador','Acompanhe entregas concluídas e pendências.','Entregadores']}; const [title,subtitle,kicker]=configs[type]; return <><PageHeader eyebrow="Relatórios" title={title} subtitle={subtitle} actions={<><Button secondary onClick={() => notify('Arquivo CSV preparado.')} icon={Download}>CSV</Button><Button onClick={() => notify('Relatório PDF preparado.')} icon={FileText}>PDF</Button></>} /><div className="report-filters panel"><div className="form-grid four"><SelectField label="Período" value="Este mês" options={['Este mês','1º semestre','2º semestre','Personalizado']} /><Field label="Data inicial" value="2026-08-01" type="date" /><Field label="Data final" value="2026-08-31" type="date" /><SelectField label={kicker} value="Todos" options={['Todos','Rota 01','Rota 02','Rota 03','Rota 04']} /></div><div className="report-filter-footer"><span><Filter size={15} /> Filtros aplicados: 4</span><button onClick={() => notify('Filtros limpos.')}>Limpar filtros</button></div></div><div className="stats-grid report-stats"><StatCard label="Pizzas entregues" value="70" detail="No período" icon={Pizza} tone="orange" /><StatCard label="Arrecadado" value="R$ 3.420" detail="Pagamentos identificados" icon={CircleDollarSign} tone="green" /><StatCard label="Valor em aberto" value="R$ 1.850" detail="Clientes devedores" icon={WalletCards} tone="blue" /><StatCard label="Registros" value="68" detail="Entregas no período" icon={ClipboardList} tone="teal" /></div><div className="panel table-panel report-table"><div className="panel-heading"><div><span className="panel-kicker"><BarChart3 size={16} /> Resultado</span><h2>Detalhamento do relatório</h2></div><button className="icon-button"><MoreHorizontal size={18} /></button></div><div className="table-scroll"><table><thead><tr><th>Data</th><th>Rota</th><th>Responsável</th><th>Clientes</th><th>Pizzas</th><th>Valor</th></tr></thead><tbody>{reportRows.map((row)=><tr key={row.join('-')}>{row.map((value,index)=><td key={value}>{index===5?<strong>{value}</strong>:value}</td>)}</tr>)}</tbody></table></div></div></> }

function AppShell({ onLogout, company, profile }) {
  const [screen, setScreen] = useState('dashboard'); const [mobileOpen, setMobileOpen] = useState(false); const [toast, setToast] = useState('')
  function notify(message) { setToast(message); window.setTimeout(() => setToast(''), 2800) }; function go(id) { setScreen(id); setToast('') }
  const [auditLog, setAuditLog] = useState([
    { code: 9001, date: '16/08/2026 16:41', user: 'Administrador', table: 'entregas', action: 'edit', codeRef: '003', data: 'Quantidade entregue: 0 → 1' },
    { code: 9002, date: '16/08/2026 15:22', user: 'Marcus', table: 'entregas', action: 'insert', codeRef: '040', data: 'Status: Entregue' },
    { code: 9003, date: '15/08/2026 19:10', user: 'Administrador', table: 'pagamentos', action: 'insert', codeRef: '055', data: 'Valor recebido: R$ 120,00' },
    { code: 9004, date: '15/08/2026 14:03', user: 'Administrador', table: 'precos', action: 'edit', codeRef: '1002', data: 'Valor vigente: R$ 60,00' },
  ])
  function recordLog(entry) { const now = new Date(); const date = `${now.toLocaleDateString('pt-BR')} ${now.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' })}`; setAuditLog((current) => [{ code: 9005 + current.length, date, user: 'Administrador', table: entry.table, action: entry.action, codeRef: String(entry.code), data: entry.data }, ...current]) }
  const screenMap={dashboard:<DashboardLive go={go} company={company} profile={profile} />,company:<AdminCompanyPage notify={notify} />,calendar:<AdminCalendarYearPage notify={notify} company={company} />,couriers:<AdminCouriersPage notify={notify} company={company} />,people:<AdminPeoplePage notify={notify} company={company} />,accounts:<AdminAccountsPage notify={notify} company={company} />,flavors:<AdminFlavorsPage notify={notify} company={company} />,prices:<AdminPricesPage notify={notify} company={company} />,routes:<AdminRoutesPage notify={notify} company={company} />,users:<AdminUsersPage notify={notify} company={company} profile={profile} />,logs:<AdminLogsPage notify={notify} company={company} />,deliveryList:<DeliveryListPage notify={notify} company={company} />,deliveryLaunch:<DeliveryLaunchPage notify={notify} company={company} profile={profile} />,manualSettlement:<ManualSettlementPage notify={notify} />,statementSettlement:<StatementSettlementPage notify={notify} />,collections:<CollectionsPage notify={notify} />,reportRouteDeliveries:<ReportPage type="reportRouteDeliveries" notify={notify} />,reportRoutePayments:<ReportPage type="reportRoutePayments" notify={notify} />,reportDeliveryDate:<ReportPage type="reportDeliveryDate" notify={notify} />,reportPaymentsDate:<ReportPage type="reportPaymentsDate" notify={notify} />,reportCustomer:<ReportPage type="reportCustomer" notify={notify} />,reportCourier:<ReportPage type="reportCourier" notify={notify} />}
  const [sidebarCollapsed, setSidebarCollapsed] = useState(false)
  return <div className="app-shell"><Sidebar activeItem={screen} onSelect={go} onLogout={onLogout} mobileOpen={mobileOpen} onClose={() => setMobileOpen(false)} collapsed={sidebarCollapsed} onToggleCollapsed={() => setSidebarCollapsed((current) => !current)} company={company} profile={profile} /><main className={`main-content ${sidebarCollapsed ? 'content-collapsed' : ''}`}><header className="topbar"><button className="menu-trigger" onClick={() => setMobileOpen(true)} aria-label="Abrir menu"><Menu size={22} /></button><div className="topbar-context"><span>{company?.nome_exibicao || 'Pizza Fraterna'}</span><strong>{profile?.nome_exibicao || 'Administrador'}</strong></div><div className="topbar-actions"><span className="demo-pill">Supabase conectado</span><div className="top-avatar">{(profile?.nome_exibicao || 'A').slice(0, 1).toUpperCase()}</div></div></header><div className="page-content">{screenMap[screen]}<footer className="page-footer"><span>{company?.nome_exibicao || 'Pizza Fraterna'}</span><span>Dados reais · Supabase</span></footer></div></main><Toast message={toast} /></div>
}

function LoadingScreen({ message = 'Verificando sua sessão...' }) {
  return <main className="auth-loading"><div className="panel"><RefreshCw size={19} /> <span>{message}</span></div></main>
}

function AuthenticatedApp({ session, onLogout }) {
  const [context, setContext] = useState({ loading: true, company: null, profile: null, error: '' })

  useEffect(() => {
    let active = true
    async function loadContext() {
      const { data: contexts, error: contextError } = await supabase.rpc('obter_contexto_aplicacao_v2')
      const row = contexts?.[0] || null
      if (contextError || !row) {
        if (active) setContext({ loading: false, company: null, profile: null, error: contextError ? 'Não foi possível consultar o perfil do usuário.' : 'Seu usuário ainda não possui um perfil vinculado a uma empresa.' })
        return
      }
      const profile = {
        uid: row.perfil_uid,
        codigo: row.perfil_codigo,
        empresa_uid: row.empresa_uid,
        usuario_uid: row.usuario_uid,
        nome_exibicao: row.usuario_nome,
        email: row.usuario_email,
        perfil: row.perfil_nome,
      }
      const company = {
        uid: row.empresa_uid,
        codigo: row.empresa_codigo,
        nome_exibicao: row.empresa_nome,
        razao_social: row.empresa_razao_social,
        logo_url: row.empresa_logo_url,
      }
      if (active) setContext({ loading: false, company, profile, error: '' })
    }
    loadContext()
    return () => { active = false }
  }, [session.user.id])

  if (context.loading) return <LoadingScreen message="Carregando empresa e perfil..." />
  if (context.error || !context.company || !context.profile) return <main className="auth-loading"><div className="panel data-error"><ShieldCheck size={19} /><div><strong>Acesso sem empresa vinculada</strong><span>{context.error || 'Não foi possível identificar o contexto do usuário.'}</span><button className="primary-button small-button" onClick={onLogout}>Voltar ao login</button></div></div></main>
  return <AppShell onLogout={onLogout} company={context.company} profile={context.profile} />
}

export default function App() {
  const [session, setSession] = useState(null)
  const [authReady, setAuthReady] = useState(false)

  useEffect(() => {
    if (!supabaseConfigured || !supabase) {
      setAuthReady(true)
      return undefined
    }
    let active = true
    supabase.auth.getSession().then(({ data }) => {
      if (active) { setSession(data.session); setAuthReady(true) }
    }).catch(() => { if (active) setAuthReady(true) })
    const { data: authListener } = supabase.auth.onAuthStateChange((_event, nextSession) => setSession(nextSession))
    return () => { active = false; authListener.subscription.unsubscribe() }
  }, [])

  if (!authReady) return <LoadingScreen />
  if (!session) return <Login onLogin={setSession} />
  return <AuthenticatedApp session={session} onLogout={async () => { await supabase.auth.signOut(); setSession(null) }} />
}
