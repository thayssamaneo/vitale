'use client';

import { useEffect, useMemo, useState } from 'react';
import { useParams } from 'next/navigation';
import { useAuth } from '@/controllers/AuthController';
import {
  fetchEvaluationById,
  fetchMedicalCatalog,
  resolveEspecialidadesIndicadas,
  resolveRecomendacoesFiltradas,
} from '@/models/medicalModel';
import {
  ESPECIALIDADES_SEED,
  RECOMENDACOES_SEED,
  SINTOMAS_SEED,
} from '@/models/catalogData';
import type {
  AvaliacaoSintomas,
  Especialidade,
  Recomendacao,
  Sintoma,
} from '@/models/entities';

export function useRecomendacoesController() {
  const params = useParams<{ id: string }>();
  const avaliacaoId = typeof params?.id === 'string' ? params.id : '';
  const { firebaseUser, usuario } = useAuth();

  const [avaliacao, setAvaliacao] = useState<AvaliacaoSintomas | null>(null);
  const [especialidades, setEspecialidades] =
    useState<Especialidade[]>(ESPECIALIDADES_SEED);
  const [sintomasCatalogo, setSintomasCatalogo] =
    useState<Sintoma[]>(SINTOMAS_SEED);
  const [recomendacoesCatalogo, setRecomendacoesCatalogo] =
    useState<Recomendacao[]>(RECOMENDACOES_SEED);
  const [carregando, setCarregando] = useState(true);
  const [erroBusca, setErroBusca] = useState<string | null>(null);
  const [copiadoContato, setCopiadoContato] = useState(false);
  const [copiadoSamu, setCopiadoSamu] = useState(false);

  useEffect(() => {
    let ativo = true;

    async function carregar() {
      if (!firebaseUser || !avaliacaoId) return;
      setCarregando(true);
      setErroBusca(null);

      try {
        const [evalDoc, catalog] = await Promise.all([
          fetchEvaluationById(avaliacaoId, firebaseUser.uid),
          fetchMedicalCatalog(),
        ]);

        if (!ativo) return;

        setEspecialidades(catalog.especialidades);
        setSintomasCatalogo(catalog.sintomas);
        setRecomendacoesCatalogo(catalog.recomendacoes);

        if (!evalDoc) {
          setErroBusca(
            'Não encontramos esta triagem na sua conta. Você pode iniciar uma nova avaliação abaixo.'
          );
        } else {
          setAvaliacao(evalDoc);
        }
      } catch {
        if (ativo) {
          setErroBusca('Não foi possível carregar suas recomendações agora.');
        }
      } finally {
        if (ativo) {
          setCarregando(false);
        }
      }
    }

    carregar();
    return () => {
      ativo = false;
    };
  }, [firebaseUser, avaliacaoId]);

  const contatoPrincipal = useMemo(() => {
    const lista = usuario?.contatos_emergencia || [];
    return lista.find((c) => c.principal) || lista[0] || null;
  }, [usuario]);

  const especialidadesIndicadas = useMemo(
    () =>
      resolveEspecialidadesIndicadas(
        avaliacao,
        sintomasCatalogo,
        especialidades
      ),
    [avaliacao, sintomasCatalogo, especialidades]
  );

  const recomendacoesFiltradas = useMemo(
    () => resolveRecomendacoesFiltradas(avaliacao, recomendacoesCatalogo),
    [avaliacao, recomendacoesCatalogo]
  );

  async function copiarNumero(numero: string, tipo: 'contato' | 'samu') {
    try {
      await navigator.clipboard.writeText(numero);
      if (tipo === 'contato') {
        setCopiadoContato(true);
        setTimeout(() => setCopiadoContato(false), 3000);
      } else {
        setCopiadoSamu(true);
        setTimeout(() => setCopiadoSamu(false), 3000);
      }
    } catch {
      // Fallback silencioso caso o navegador bloqueie clipboard
    }
  }

  const ehCritico = Boolean(
    avaliacao &&
      (avaliacao.emergencia_acionada ||
        avaliacao.gravidade_geral === 'grave' ||
        avaliacao.sintomas_selecionados.some((s) => s.area_vital))
  );

  const dataFormatada = avaliacao
    ? new Date(avaliacao.data_hora).toLocaleString('pt-BR', {
        dateStyle: 'long',
        timeStyle: 'short',
      })
    : '';

  return {
    avaliacao,
    carregando,
    erroBusca,
    contatoPrincipal,
    especialidadesIndicadas,
    recomendacoesFiltradas,
    ehCritico,
    dataFormatada,
    copiadoContato,
    copiadoSamu,
    copiarNumero,
  };
}
