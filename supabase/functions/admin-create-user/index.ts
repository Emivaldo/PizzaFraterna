import { createClient } from 'npm:@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
}

function response(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, 'Content-Type': 'application/json' } })
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })
  if (request.method !== 'POST') return response({ error: 'Método não permitido.' }, 405)

  const supabaseUrl = Deno.env.get('SUPABASE_URL')
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')
  if (!supabaseUrl || !serviceRoleKey) return response({ error: 'Configuração interna ausente.' }, 500)

  const authorization = request.headers.get('Authorization')
  if (!authorization) return response({ error: 'Sessão não informada.' }, 401)
  const callerClient = createClient(supabaseUrl, Deno.env.get('SUPABASE_ANON_KEY') || serviceRoleKey, { global: { headers: { Authorization: authorization } } })
  const { data: callerData, error: callerError } = await callerClient.auth.getUser()
  if (callerError || !callerData.user) return response({ error: 'Sessão inválida ou expirada.' }, 401)

  const admin = createClient(supabaseUrl, serviceRoleKey, { db: { schema: 'pizzafraterna' } })
  const { data: appUser } = await admin.from('usuarios').select('uid').eq('auth_uid', callerData.user.id).eq('ativo', 'S').eq('excluido', 'N').maybeSingle()
  if (!appUser) return response({ error: 'Usuário da aplicação não encontrado.' }, 403)
  const { data: callerLinks } = await admin.from('usuario_perfis').select('empresa_uid,perfil_uid').eq('usuario_uid', appUser.uid).eq('ativo', 'S').eq('excluido', 'N')
  const profileUids = (callerLinks || []).map((link) => link.perfil_uid)
  const { data: callerProfiles } = profileUids.length ? await admin.from('perfis').select('uid,nome').in('uid', profileUids) : { data: [] }
  const canManage = (callerProfiles || []).some((profile) => profile.nome === 'SYSDBA' || profile.nome === 'Administrador')
  if (!canManage) return response({ error: 'Somente administradores podem cadastrar usuários.' }, 403)

  let body: { nome?: string; email?: string; telefone?: string | null; senha?: string; perfil_uid?: string; empresa_uid?: string }
  try { body = await request.json() } catch { return response({ error: 'Dados inválidos.' }, 400) }
  if (!body.nome || !body.email || !body.senha || body.senha.length < 6 || !body.perfil_uid || !body.empresa_uid) return response({ error: 'Informe nome, e-mail, senha, perfil e empresa.' }, 400)
  const allowedCompany = (callerLinks || []).some((link) => link.empresa_uid === body.empresa_uid)
  if (!allowedCompany && !(callerProfiles || []).some((profile) => profile.nome === 'SYSDBA')) return response({ error: 'Você não possui acesso a esta empresa.' }, 403)

  const { data: targetProfile } = await admin.from('perfis').select('uid,nome,escopo').eq('uid', body.perfil_uid).eq('ativo', 'S').eq('excluido', 'N').maybeSingle()
  if (!targetProfile || targetProfile.nome === 'SYSDBA') return response({ error: 'Perfil inválido para este cadastro.' }, 400)

  const { data: authResult, error: authError } = await admin.auth.admin.createUser({ email: body.email, password: body.senha, email_confirm: true })
  if (authError || !authResult.user) return response({ error: authError?.message || 'Não foi possível criar o login.' }, 400)
  const authUid = authResult.user.id
  const { data: createdUser, error: userError } = await admin.from('usuarios').insert({ auth_uid: authUid, nome: body.nome, email: body.email, telefone: body.telefone || null }).select('uid,codigo,nome,email,telefone,ativo,excluido').single()
  if (userError || !createdUser) { await admin.auth.admin.deleteUser(authUid); return response({ error: userError?.message || 'Não foi possível criar o usuário.' }, 400) }
  const { error: linkError } = await admin.from('usuario_perfis').insert({ usuario_uid: createdUser.uid, perfil_uid: body.perfil_uid, empresa_uid: body.empresa_uid })
  if (linkError) { await admin.from('usuarios').delete().eq('uid', createdUser.uid); await admin.auth.admin.deleteUser(authUid); return response({ error: linkError.message }, 400) }
  return response({ user: createdUser })
})
