'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { usePathname, useRouter } from 'next/navigation';
import { useAuth } from '@/controllers/AuthController';
import {
  createSymptomEvaluation,
  fetchMedicalCatalog,
} from '@/models/medicalModel';
import { SINTOMAS_SEED } from '@/models/catalogData';
import { avaliacaoSintomasSchema } from '@/models/validation';
import type { Gravidade, RegiaoCorporalId, Sintoma } from '@/models/entities';

export function useSintomasController() {
  const { firebaseUser } = useAuth();
  const router = useRouter();
  const pathname = usePathname();
  const triagemConcluidaRef = useRef(false);

  const [modoVisao, setModoVisao] = useState<'frente' | 'costas'>('frente');
  const [catalogoSintomas, setCatalogoSintomas] = useState<Sintoma[]>(SINTOMAS_SEED);
  const [regioesSelecionadas, setRegioesSelecionadas] = useState<Set<RegiaoCorporalId>>(
    new Set()
  );
  const [sintomasSelecionadosIds, setSintomasSelecionadosIds] = useState<Set<string>>(
    new Set()
  );
  const [gravidade, setGravidade] = useState<Gravidade | null>(null);
  const [observacoes, setObservacoes] = useState('');
  const [erroValidacao, setErroValidacao] = useState<string | null>(null);
  const [enviando, setEnviando] = useState(false);

  useEffect(() => {
    if (pathname !== '/sintomas') return;
    const timer = setTimeout(() => {
      setEnviando(false);
      if (triagemConcluidaRef.current) {
        triagemConcluidaRef.current = false;
        setRegioesSelecionadas(new Set());
        setSintomasSelecionadosIds(new Set());
        setGravidade(null);
        setObservacoes('');
        setErroValidacao(null);
      }
    }, 0);
    return () => clearTimeout(timer);
  }, [pathname]);

  useEffect(() => {
    let ativo = true;
    fetchMedicalCatalog().then(({ sintomas }) => {
      if (ativo && sintomas.length > 0) {
        setCatalogoSintomas(sintomas);
      }
    });
    return () => {
      ativo = false;
    };
  }, []);

  // Alterna seleção de uma região corporal e limpa os sintomas dela se for desmarcada
  function toggleRegiao(regiao: RegiaoCorporalId) {
    setErroValidacao(null);
    setRegioesSelecionadas((prev) => {
      const proximo = new Set(prev);
      if (proximo.has(regiao)) {
        proximo.delete(regiao);
        setSintomasSelecionadosIds((prevSint) => {
          const nextSint = new Set(prevSint);
          catalogoSintomas
            .filter((s) => s.regiao_corporal === regiao)
            .forEach((s) => nextSint.delete(s.id));
          return nextSint;
        });
      } else {
        proximo.add(regiao);
      }
      return proximo;
    });
  }

  function toggleSintoma(sintomaId: string) {
    setErroValidacao(null);
    setSintomasSelecionadosIds((prev) => {
      const proximo = new Set(prev);
      if (proximo.has(sintomaId)) {
        proximo.delete(sintomaId);
      } else {
        proximo.add(sintomaId);
      }
      return proximo;
    });
  }

  function limparSelecoes() {
    setRegioesSelecionadas(new Set());
    setSintomasSelecionadosIds(new Set());
    setGravidade(null);
    setObservacoes('');
    setErroValidacao(null);
  }

  function selecionarGravidade(valor: Gravidade) {
    setGravidade(valor);
    setErroValidacao(null);
  }

  const sintomasDasRegioesSelecionadas = useMemo(() => {
    if (regioesSelecionadas.size === 0) return [];
    return catalogoSintomas.filter((s) =>
      regioesSelecionadas.has(s.regiao_corporal)
    );
  }, [catalogoSintomas, regioesSelecionadas]);

  const sintomasMarcados = useMemo(
    () => catalogoSintomas.filter((s) => sintomasSelecionadosIds.has(s.id)),
    [catalogoSintomas, sintomasSelecionadosIds]
  );

  const temAreaVital = sintomasMarcados.some((s) => s.area_vital);

  async function handleConcluirTriagem() {
    setErroValidacao(null);

    const parsed = avaliacaoSintomasSchema.safeParse({
      sintomasIds: Array.from(sintomasSelecionadosIds),
      gravidade: gravidade ?? undefined,
      observacoes,
    });

    if (!parsed.success) {
      const issues = parsed.error.issues;
      setErroValidacao(
        issues[0]?.message ||
          'Selecione ao menos um sintoma e informe a intensidade antes de continuar.'
      );
      return;
    }

    if (sintomasMarcados.length === 0) {
      setErroValidacao(
        'Não foi possível localizar os sintomas selecionados. Marque-os novamente para continuar.'
      );
      return;
    }

    if (!firebaseUser) {
      setErroValidacao('Sua sessão expirou. Entre novamente para concluir a triagem.');
      return;
    }

    setEnviando(true);
    try {
      const avaliacaoId = await createSymptomEvaluation({
        usuarioId: firebaseUser.uid,
        sintomas: sintomasMarcados,
        gravidade: parsed.data.gravidade,
        observacoes: parsed.data.observacoes,
      });
      triagemConcluidaRef.current = true;
      router.push(`/recomendacoes/${avaliacaoId}`);
    } catch (error) {
      setErroValidacao(
        error instanceof Error
          ? error.message
          : 'Não foi possível salvar sua triagem agora. Tente novamente em instantes.'
      );
    } finally {
      setEnviando(false);
    }
  }

  return {
    modoVisao,
    setModoVisao,
    regioesSelecionadas,
    sintomasSelecionadosIds,
    sintomasDasRegioesSelecionadas,
    sintomasMarcados,
    temAreaVital,
    gravidade,
    selecionarGravidade,
    observacoes,
    setObservacoes,
    erroValidacao,
    enviando,
    toggleRegiao,
    toggleSintoma,
    limparSelecoes,
    handleConcluirTriagem,
  };
}
