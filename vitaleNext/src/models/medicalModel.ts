import {
  addDoc,
  collection,
  doc,
  getDoc,
  getDocs,
  limit,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  where,
} from 'firebase/firestore';
import { getFirebaseDb } from '@/models/firebase';
import {
  ESPECIALIDADES_SEED,
  RECOMENDACOES_SEED,
  RECOMENDACAO_PADRAO_POSTURA,
  SINTOMAS_SEED,
} from '@/models/catalogData';
import type {
  AvaliacaoSintomas,
  Especialidade,
  Gravidade,
  Recomendacao,
  Sintoma,
  SintomaSelecionadoResumo,
} from '@/models/entities';

// Converte Timestamp do Firestore, objeto serializado ou string para ISO string legível
export function normalizeTimestamp(value: unknown): string {
  if (value instanceof Timestamp) {
    return value.toDate().toISOString();
  }
  if (value instanceof Date) {
    return value.toISOString();
  }
  if (typeof value === 'object' && value !== null) {
    const maybeTs = value as { toDate?: () => Date; seconds?: number };
    if (typeof maybeTs.toDate === 'function') {
      return maybeTs.toDate().toISOString();
    }
    if (typeof maybeTs.seconds === 'number') {
      return new Date(maybeTs.seconds * 1000).toISOString();
    }
  }
  if (typeof value === 'string') {
    return value;
  }
  return new Date().toISOString();
}

/**
 * Tenta popular o catálogo inicial caso o banco esteja vazio e as regras permitam.
 * Se as regras de segurança bloquearem escrita pelo cliente (produção LGPD), falha silenciosamente
 * e a aplicação utiliza o catálogo inicial em memória como contingência.
 */
export async function seedMedicalCollectionsIfEmpty(): Promise<boolean> {
  const db = getFirebaseDb();
  if (!db) return false;

  try {
    const sintomasSnap = await getDocs(query(collection(db, 'sintomas'), limit(1)));
    if (!sintomasSnap.empty) {
      return false;
    }

    await Promise.all([
      ...ESPECIALIDADES_SEED.map((esp) =>
        setDoc(doc(db, 'especialidades', esp.id), esp)
      ),
      ...SINTOMAS_SEED.map((sin) => setDoc(doc(db, 'sintomas', sin.id), sin)),
      ...RECOMENDACOES_SEED.map((rec) =>
        setDoc(doc(db, 'recomendacoes', rec.id), rec)
      ),
    ]);
    return true;
  } catch {
    // Em produção, `firestore.rules` mantém coleções de catálogo como somente leitura.
    return false;
  }
}

// Busca o catálogo de sintomas e especialidades no Firestore (com fallback seguro)
export async function fetchMedicalCatalog(): Promise<{
  especialidades: Especialidade[];
  sintomas: Sintoma[];
  recomendacoes: Recomendacao[];
}> {
  const db = getFirebaseDb();
  if (!db) {
    return {
      especialidades: ESPECIALIDADES_SEED,
      sintomas: SINTOMAS_SEED,
      recomendacoes: RECOMENDACOES_SEED,
    };
  }

  try {
    const [espSnap, sinSnap, recSnap] = await Promise.all([
      getDocs(collection(db, 'especialidades')),
      getDocs(collection(db, 'sintomas')),
      getDocs(collection(db, 'recomendacoes')),
    ]);

    if (sinSnap.empty || espSnap.empty) {
      await seedMedicalCollectionsIfEmpty();
      return {
        especialidades: ESPECIALIDADES_SEED,
        sintomas: SINTOMAS_SEED,
        recomendacoes: RECOMENDACOES_SEED,
      };
    }

    const especialidades = espSnap.docs.map((d) => ({
      ...(d.data() as Omit<Especialidade, 'id'>),
      id: d.id,
    }));

    const sintomas = sinSnap.docs.map((d) => ({
      ...(d.data() as Omit<Sintoma, 'id'>),
      id: d.id,
    }));

    const recomendacoes = recSnap.empty
      ? RECOMENDACOES_SEED
      : recSnap.docs.map((d) => ({
        ...(d.data() as Omit<Recomendacao, 'id'>),
        id: d.id,
      }));

    return { especialidades, sintomas, recomendacoes };
  } catch {
    return {
      especialidades: ESPECIALIDADES_SEED,
      sintomas: SINTOMAS_SEED,
      recomendacoes: RECOMENDACOES_SEED,
    };
  }
}

// Ordena avaliações por data/hora decrescente e limita a quantidade exibida
export function sortAndLimitEvaluations(
  avaliacoes: AvaliacaoSintomas[],
  maxItems = 5
): AvaliacaoSintomas[] {
  return [...avaliacoes]
    .sort((a, b) => {
      const timeA = Date.parse(a.data_hora) || 0;
      const timeB = Date.parse(b.data_hora) || 0;
      return timeB - timeA;
    })
    .slice(0, maxItems);
}

// Resolve especialidades médicas únicas a partir dos sintomas selecionados
export function resolveEspecialidadesIndicadas(
  avaliacao: AvaliacaoSintomas | null,
  sintomasCatalogo: Sintoma[],
  especialidades: Especialidade[]
): Especialidade[] {
  if (!avaliacao) return [];
  const espIds = new Set<string>();

  for (const item of avaliacao.sintomas_selecionados) {
    if (item.especialidade_id) {
      espIds.add(item.especialidade_id);
    } else {
      const sin = sintomasCatalogo.find((s) => s.id === item.sintoma_id);
      if (sin) espIds.add(sin.especialidade_id);
    }
  }

  const encontradas = especialidades.filter((e) => espIds.has(e.id));
  if (encontradas.length === 0) {
    return especialidades.slice(0, 1);
  }
  return encontradas;
}

// Filtra recomendações pelos sintomas escolhidos e gravidade relatada
export function resolveRecomendacoesFiltradas(
  avaliacao: AvaliacaoSintomas | null,
  recomendacoesCatalogo: Recomendacao[]
): Recomendacao[] {
  if (!avaliacao) return [];
  const idsSelecionados = new Set(
    avaliacao.sintomas_selecionados.map((s) => s.sintoma_id)
  );

  const exatas = recomendacoesCatalogo.filter(
    (rec) =>
      idsSelecionados.has(rec.sintoma_id) &&
      rec.gravidade_alvo === avaliacao.gravidade_geral
  );

  const porSintoma =
    exatas.length > 0
      ? exatas
      : recomendacoesCatalogo.filter((rec) =>
        idsSelecionados.has(rec.sintoma_id)
      );

  if (porSintoma.length === 0) {
    return [RECOMENDACAO_PADRAO_POSTURA];
  }
  return porSintoma;
}

// Cria um registro de avaliação de sintomas na coleção `avaliacoes_sintomas`
export async function createSymptomEvaluation(params: {
  usuarioId: string;
  sintomas: Sintoma[];
  gravidade: Gravidade;
  observacoes?: string;
}): Promise<string> {
  const db = getFirebaseDb();
  if (!db) {
    throw new Error(
      'Serviço do banco de dados indisponível. Verifique as variáveis de ambiente do Firebase.'
    );
  }

  if (!params.sintomas || params.sintomas.length === 0) {
    throw new Error(
      'Selecione pelo menos um sintoma antes de concluir a triagem.'
    );
  }

  // Evita valores `undefined` que são rejeitados pelo `addDoc` do Cloud Firestore
  const sintomasSelecionados: SintomaSelecionadoResumo[] = params.sintomas.map(
    (s) => ({
      sintoma_id: s.id,
      nome: s.nome,
      area_vital: Boolean(s.area_vital),
      ...(s.regiao_corporal ? { regiao_corporal: s.regiao_corporal } : {}),
      ...(s.especialidade_id ? { especialidade_id: s.especialidade_id } : {}),
    })
  );

  const emergenciaAcionada =
    params.gravidade === 'grave' ||
    sintomasSelecionados.some((s) => s.area_vital);

  const docRef = await addDoc(collection(db, 'avaliacoes_sintomas'), {
    usuario_id: params.usuarioId,
    data_hora: serverTimestamp(),
    sintomas_selecionados: sintomasSelecionados,
    gravidade_geral: params.gravidade,
    emergencia_acionada: emergenciaAcionada,
    observacoes: params.observacoes?.trim() || '',
  });

  return docRef.id;
}

// Busca uma avaliação específica validando se pertence ao usuário autenticado
export async function fetchEvaluationById(
  avaliacaoId: string,
  usuarioId: string
): Promise<AvaliacaoSintomas | null> {
  const db = getFirebaseDb();
  if (!db) return null;

  const snap = await getDoc(doc(db, 'avaliacoes_sintomas', avaliacaoId));
  if (!snap.exists()) return null;

  const data = snap.data();
  if (data.usuario_id !== usuarioId) {
    return null;
  }

  return {
    id: snap.id,
    usuario_id: data.usuario_id as string,
    data_hora: normalizeTimestamp(data.data_hora),
    sintomas_selecionados:
      (data.sintomas_selecionados as SintomaSelecionadoResumo[]) || [],
    gravidade_geral: (data.gravidade_geral as Gravidade) || 'leve',
    emergencia_acionada: Boolean(data.emergencia_acionada),
    observacoes: (data.observacoes as string) || '',
  };
}

// Lista histórico recente de avaliações do usuário usando índice simples (sem exigir índice composto)
export async function fetchUserEvaluationHistory(
  usuarioId: string
): Promise<AvaliacaoSintomas[]> {
  const db = getFirebaseDb();
  if (!db) return [];

  const q = query(
    collection(db, 'avaliacoes_sintomas'),
    where('usuario_id', '==', usuarioId)
  );
  const snap = await getDocs(q);

  const lista = snap.docs.map((d) => {
    const data = d.data();
    return {
      id: d.id,
      usuario_id: data.usuario_id as string,
      data_hora: normalizeTimestamp(data.data_hora),
      sintomas_selecionados:
        (data.sintomas_selecionados as SintomaSelecionadoResumo[]) || [],
      gravidade_geral: (data.gravidade_geral as Gravidade) || 'leve',
      emergencia_acionada: Boolean(data.emergencia_acionada),
      observacoes: (data.observacoes as string) || '',
    };
  });

  return sortAndLimitEvaluations(lista, 5);
}
