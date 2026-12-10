import {
  createUserWithEmailAndPassword,
  signInWithEmailAndPassword,
  signOut as firebaseSignOut,
  updateProfile,
  type User,
} from 'firebase/auth';
import {
  deleteField,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';
import { getFirebaseAuth, getFirebaseDb } from '@/models/firebase';
import type { ContatoEmergencia, UsuarioVitale } from '@/models/entities';

export interface DadosCadastroInput {
  nome: string;
  email: string;
  idade?: number;
  cpf?: string;
  cep?: string;
  senha: string;
  contatoEmergencia: {
    nome: string;
    telefone: string;
    parentesco: string;
  };
}

export interface DadosAtualizacaoPerfil {
  nome: string;
  idade?: number;
  cep?: string;
}

// Traduz códigos de erro do Firebase Auth/Firestore para mensagens acolhedoras e claras em Português
export function traduzirErroFirebase(error: unknown): string {
  const code =
    typeof error === 'object' && error !== null && 'code' in error
      ? String((error as { code: unknown }).code)
      : '';

  switch (code) {
    case 'auth/invalid-credential':
    case 'auth/wrong-password':
    case 'auth/user-not-found':
      return 'E-mail ou senha não conferem. Confira os dados digitados e tente novamente.';
    case 'auth/invalid-email':
      return 'O formato do e-mail parece incorreto. Verifique se digitou corretamente.';
    case 'auth/email-already-in-use':
      return 'Este e-mail já possui uma conta na Vitale. Você pode entrar diretamente na tela de Login.';
    case 'auth/weak-password':
      return 'A senha precisa ter pelo menos 6 caracteres para sua segurança.';
    case 'auth/too-many-requests':
      return 'Muitas tentativas seguidas. Aguarde alguns minutos antes de tentar novamente.';
    case 'auth/network-request-failed':
      return 'Sem conexão com a internet no momento. Verifique sua rede e tente outra vez.';
    case 'permission-denied':
      return 'Você não tem permissão para acessar ou salvar estes dados. Entre novamente na sua conta.';
    case 'not-found':
      return 'Cadastro não encontrado no banco de dados. Tente sair e entrar novamente.';
    case 'unavailable':
      return 'O serviço está temporariamente indisponível. Aguarde alguns instantes e tente de novo.';
    case 'failed-precondition':
      return 'Não foi possível concluir a consulta no banco de dados no momento.';
    default:
      return error instanceof Error && error.message
        ? error.message
        : 'Não foi possível concluir sua solicitação agora. Tente novamente em instantes.';
  }
}

function normalizeDateField(value: unknown): string {
  if (value instanceof Timestamp) {
    return value.toDate().toISOString();
  }
  if (typeof value === 'string') {
    return value;
  }
  return new Date().toISOString();
}

export async function loadUserDocument(user: User): Promise<UsuarioVitale> {
  const db = getFirebaseDb();
  const fallbackProfile: UsuarioVitale = {
    uid: user.uid,
    nome: user.displayName || 'Usuário Vitale',
    email: user.email || '',
    data_cadastro: new Date().toISOString(),
    contatos_emergencia: [],
  };

  if (!db) return fallbackProfile;

  try {
    const snap = await getDoc(doc(db, 'users', user.uid));
    if (!snap.exists()) {
      return fallbackProfile;
    }

    const data = snap.data();
    return {
      uid: user.uid,
      nome: (data.nome as string) || fallbackProfile.nome,
      email: (data.email as string) || fallbackProfile.email,
      idade: typeof data.idade === 'number' ? data.idade : undefined,
      cpf: typeof data.cpf === 'string' ? data.cpf : undefined,
      cep: typeof data.cep === 'string' ? data.cep : undefined,
      data_cadastro: normalizeDateField(data.data_cadastro),
      ultima_atualizacao: data.ultima_atualizacao
        ? normalizeDateField(data.ultima_atualizacao)
        : undefined,
      contatos_emergencia: Array.isArray(data.contatos_emergencia)
        ? (data.contatos_emergencia as ContatoEmergencia[])
        : [],
    };
  } catch {
    return fallbackProfile;
  }
}

export async function signInUser(
  email: string,
  senha: string
): Promise<{ user: User; profile: UsuarioVitale }> {
  const auth = getFirebaseAuth();
  if (!auth) {
    throw new Error(
      'O Firebase ainda não foi configurado neste ambiente (.env.local).'
    );
  }
  try {
    const cred = await signInWithEmailAndPassword(auth, email.trim(), senha);
    const profile = await loadUserDocument(cred.user);
    return { user: cred.user, profile };
  } catch (error) {
    throw new Error(traduzirErroFirebase(error));
  }
}

export async function signUpUser(
  dados: DadosCadastroInput
): Promise<{ user: User; profile: UsuarioVitale }> {
  const auth = getFirebaseAuth();
  const db = getFirebaseDb();
  if (!auth || !db) {
    throw new Error(
      'O Firebase ainda não foi configurado neste ambiente (.env.local).'
    );
  }

  try {
    const cred = await createUserWithEmailAndPassword(
      auth,
      dados.email.trim(),
      dados.senha
    );

    await updateProfile(cred.user, { displayName: dados.nome.trim() });

    const contatoPrincipal: ContatoEmergencia = {
      id: `contato_${Date.now()}`,
      nome: dados.contatoEmergencia.nome.trim(),
      telefone: dados.contatoEmergencia.telefone.trim(),
      parentesco: dados.contatoEmergencia.parentesco.trim(),
      principal: true,
    };

    const novoDocumento: Record<string, unknown> = {
      nome: dados.nome.trim(),
      email: dados.email.trim(),
      data_cadastro: serverTimestamp(),
      ultima_atualizacao: serverTimestamp(),
      contatos_emergencia: [contatoPrincipal],
    };

    if (typeof dados.idade === 'number' && !Number.isNaN(dados.idade)) {
      novoDocumento.idade = dados.idade;
    }
    if (dados.cpf) {
      novoDocumento.cpf = dados.cpf;
    }
    if (dados.cep) {
      novoDocumento.cep = dados.cep;
    }

    await setDoc(doc(db, 'users', cred.user.uid), novoDocumento);

    const agora = new Date().toISOString();
    return {
      user: cred.user,
      profile: {
        uid: cred.user.uid,
        nome: dados.nome.trim(),
        email: dados.email.trim(),
        idade: dados.idade,
        cpf: dados.cpf,
        cep: dados.cep,
        data_cadastro: agora,
        ultima_atualizacao: agora,
        contatos_emergencia: [contatoPrincipal],
      },
    };
  } catch (error) {
    throw new Error(traduzirErroFirebase(error));
  }
}

export async function signOutUser(): Promise<void> {
  const auth = getFirebaseAuth();
  if (!auth) return;
  await firebaseSignOut(auth);
}

export async function updateUserProfile(
  firebaseUser: User,
  usuario: UsuarioVitale | null,
  dados: DadosAtualizacaoPerfil
): Promise<void> {
  const db = getFirebaseDb();
  if (!db) {
    throw new Error('Sessão inválida. Entre novamente para atualizar seus dados.');
  }

  try {
    const userRef = doc(db, 'users', firebaseUser.uid);
    const snap = await getDoc(userRef);
    const nomeLimpo = dados.nome.trim();
    const temIdade = typeof dados.idade === 'number' && !Number.isNaN(dados.idade);

    if (!snap.exists()) {
      const novoDoc: Record<string, unknown> = {
        nome: nomeLimpo,
        email: firebaseUser.email || usuario?.email || '',
        contatos_emergencia: usuario?.contatos_emergencia || [],
        data_cadastro: serverTimestamp(),
        ultima_atualizacao: serverTimestamp(),
      };
      if (temIdade) {
        novoDoc.idade = dados.idade;
      }
      if (dados.cep !== undefined) {
        novoDoc.cep = dados.cep;
      }
      await setDoc(userRef, novoDoc);
    } else {
      const existing = snap.data();
      const payload: Record<string, unknown> = {
        nome: nomeLimpo,
        ultima_atualizacao: serverTimestamp(),
        idade: temIdade ? dados.idade : deleteField(),
      };

      if (dados.cep !== undefined) {
        payload.cep = dados.cep;
      }
      if (!Array.isArray(existing.contatos_emergencia)) {
        payload.contatos_emergencia = usuario?.contatos_emergencia || [];
      }

      await updateDoc(userRef, payload);
    }

    await updateProfile(firebaseUser, { displayName: nomeLimpo });
  } catch (error) {
    throw new Error(traduzirErroFirebase(error));
  }
}

export function normalizeEmergencyContacts(
  contatos: ContatoEmergencia[]
): ContatoEmergencia[] {
  return contatos.length > 0 && !contatos.some((c) => c.principal)
    ? contatos.map((c, index) => ({ ...c, principal: index === 0 }))
    : contatos;
}

export async function saveUserEmergencyContacts(
  firebaseUser: User,
  usuario: UsuarioVitale | null,
  contatos: ContatoEmergencia[]
): Promise<ContatoEmergencia[]> {
  const db = getFirebaseDb();
  if (!db) {
    throw new Error('Sessão inválida. Entre novamente para salvar contatos.');
  }

  const listaNormalizada = normalizeEmergencyContacts(contatos);

  try {
    const userRef = doc(db, 'users', firebaseUser.uid);
    const snap = await getDoc(userRef);

    if (!snap.exists()) {
      await setDoc(userRef, {
        nome: usuario?.nome || firebaseUser.displayName || 'Usuário Vitale',
        email: firebaseUser.email || usuario?.email || '',
        contatos_emergencia: listaNormalizada,
        data_cadastro: serverTimestamp(),
        ultima_atualizacao: serverTimestamp(),
      });
    } else {
      await updateDoc(userRef, {
        contatos_emergencia: listaNormalizada,
        ultima_atualizacao: serverTimestamp(),
      });
    }

    return listaNormalizada;
  } catch (error) {
    throw new Error(traduzirErroFirebase(error));
  }
}
