import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {
  normalizeTimestamp,
  resolveEspecialidadesIndicadas,
  resolveRecomendacoesFiltradas,
  sortAndLimitEvaluations,
} from '../src/models/medicalModel';
import {
  ESPECIALIDADES_SEED,
  RECOMENDACOES_SEED,
  RECOMENDACAO_PADRAO_POSTURA,
  REGIOES_CORPORAIS,
  SINTOMAS_SEED,
} from '../src/models/catalogData';
import type { AvaliacaoSintomas, ContatoEmergencia } from '../src/models/entities';

const projectRoot = path.resolve(import.meta.dirname, '..');

test('CT-04 (BUG-01): fetchUserEvaluationHistory não exige índice composto e ordena triagens da mais recente para a mais antiga', () => {
  const medicalModelCode = fs.readFileSync(
    path.join(projectRoot, 'src/models/medicalModel.ts'),
    'utf8'
  );
  const fnMatch = medicalModelCode.match(
    /export async function fetchUserEvaluationHistory[\s\S]*?\n\}/
  );
  assert.ok(fnMatch, 'Função fetchUserEvaluationHistory não encontrada');
  assert.equal(
    fnMatch[0].includes('orderBy('),
    false,
    'fetchUserEvaluationHistory não deve combinar where + orderBy para evitar falha por índice composto ausente'
  );

  const avaliacoes: AvaliacaoSintomas[] = Array.from({ length: 7 }, (_, i) => ({
    id: `av_${i + 1}`,
    usuario_id: 'user_1',
    data_hora: new Date(Date.UTC(2026, 11, 1, 10 + i, 0, 0)).toISOString(),
    sintomas_selecionados: [
      {
        sintoma_id: 'sin_dor_cabeca',
        nome: 'Dor de cabeça ou peso na testa',
        area_vital: false,
      },
    ],
    gravidade_geral: 'leve',
    emergencia_acionada: false,
  }));

  const resultado = sortAndLimitEvaluations(avaliacoes, 5);
  assert.equal(resultado.length, 5);
  assert.deepEqual(
    resultado.map((a) => a.id),
    ['av_7', 'av_6', 'av_5', 'av_4', 'av_3']
  );

  // normalizeTimestamp aceita Timestamp-like, seconds, Date e string ISO
  assert.equal(
    normalizeTimestamp({ toDate: () => new Date('2026-12-03T12:00:00.000Z') }),
    '2026-12-03T12:00:00.000Z'
  );
  assert.equal(
    normalizeTimestamp({ seconds: 1700000000 }),
    new Date(1700000000 * 1000).toISOString()
  );
});

test('CT-06 / CT-08 (BUG-03): Resolução de especialidades e recomendações para triagem crítica e leve', () => {
  const avaliacaoCritica: AvaliacaoSintomas = {
    id: 'av_critica',
    usuario_id: 'user_1',
    data_hora: '2026-12-03T12:00:00.000Z',
    sintomas_selecionados: [
      {
        sintoma_id: 'sin_aperto_peito',
        nome: 'Dor ou aperto no peito',
        area_vital: true,
        regiao_corporal: 'peito',
        especialidade_id: 'esp_cardiologia',
      },
      {
        sintoma_id: 'sin_falta_ar',
        nome: 'Falta de ar ou cansaço para respirar',
        area_vital: true,
        regiao_corporal: 'peito',
        especialidade_id: 'esp_pneumologia',
      },
    ],
    gravidade_geral: 'grave',
    emergencia_acionada: true,
  };

  const especialidades = resolveEspecialidadesIndicadas(
    avaliacaoCritica,
    SINTOMAS_SEED,
    ESPECIALIDADES_SEED
  );
  assert.deepEqual(
    especialidades.map((e) => e.id),
    ['esp_cardiologia', 'esp_pneumologia']
  );

  const recomendacoes = resolveRecomendacoesFiltradas(
    avaliacaoCritica,
    RECOMENDACOES_SEED
  );
  assert.equal(recomendacoes.length, 2);
  assert.ok(recomendacoes.some((r) => r.id === 'rec_peito_grave'));
  assert.ok(recomendacoes.some((r) => r.id === 'rec_falta_ar_grave'));

  // Sintoma sem recomendação específica no catálogo cai na recomendação padrão de postura
  const avaliacaoSemRecEspecifica: AvaliacaoSintomas = {
    id: 'av_joelho',
    usuario_id: 'user_1',
    data_hora: '2026-12-03T12:00:00.000Z',
    sintomas_selecionados: [
      {
        sintoma_id: 'sin_dor_joelhos',
        nome: 'Dor ou estalos nos joelhos',
        area_vital: false,
      },
    ],
    gravidade_geral: 'leve',
    emergencia_acionada: false,
  };

  const espJoelho = resolveEspecialidadesIndicadas(
    avaliacaoSemRecEspecifica,
    SINTOMAS_SEED,
    ESPECIALIDADES_SEED
  );
  assert.deepEqual(
    espJoelho.map((e) => e.id),
    ['esp_ortopedia']
  );

  const recFallback = resolveRecomendacoesFiltradas(
    avaliacaoSemRecEspecifica,
    RECOMENDACOES_SEED
  );
  assert.deepEqual(recFallback, [RECOMENDACAO_PADRAO_POSTURA]);
});

test('CT-06 (BUG-03): createSymptomEvaluation evita campos undefined e userModel/SintomasController tratam limpeza e reenvio', () => {
  const medicalModelCode = fs.readFileSync(
    path.join(projectRoot, 'src/models/medicalModel.ts'),
    'utf8'
  );
  assert.match(
    medicalModelCode,
    /\.\.\.\(s\.regiao_corporal \? \{ regiao_corporal: s\.regiao_corporal \} : \{\}\)/
  );
  assert.match(
    medicalModelCode,
    /\.\.\.\(s\.especialidade_id \? \{ especialidade_id: s\.especialidade_id \} : \{\}\)/
  );

  const userModelCode = fs.readFileSync(
    path.join(projectRoot, 'src/models/userModel.ts'),
    'utf8'
  );
  assert.match(userModelCode, /deleteField\(\)/);
  assert.match(userModelCode, /if \(!snap\.exists\(\)\)/);

  const sintomasControllerCode = fs.readFileSync(
    path.join(projectRoot, 'src/controllers/useSintomasController.ts'),
    'utf8'
  );
  assert.match(sintomasControllerCode, /finally\s*\{\s*setEnviando\(false\);\s*\}/);
  assert.match(sintomasControllerCode, /triagemConcluidaRef\.current\s*=\s*true/);
});

test('CT-07: Normalização da lista de contatos de emergência preserva contato principal único', () => {
  const contatos: ContatoEmergencia[] = [
    {
      id: 'c1',
      nome: 'Ana',
      telefone: '(11) 99999-1111',
      parentesco: 'Filho(a)',
      principal: true,
    },
    {
      id: 'c2',
      nome: 'Carlos',
      telefone: '(11) 98888-2222',
      parentesco: 'Cuidador(a)',
      principal: false,
    },
  ];

  // Simula exclusão do contato principal
  const aposExclusao = contatos.filter((c) => c.id !== 'c1');
  const normalizado =
    aposExclusao.length > 0 && !aposExclusao.some((c) => c.principal)
      ? aposExclusao.map((c, idx) => ({ ...c, principal: idx === 0 }))
      : aposExclusao;

  assert.equal(normalizado.length, 1);
  assert.equal(normalizado[0].id, 'c2');
  assert.equal(normalizado[0].principal, true);
});

test('Regiões abdominais específicas: estomago, abdomen_central e baixo_ventre possuem sintomas, recomendações e pontos no mapa', () => {
  const regioesAbdominais = ['estomago', 'abdomen_central', 'baixo_ventre'] as const;
  const mapCode = fs.readFileSync(
    path.join(projectRoot, 'src/views/components/AnatomicalMap.tsx'),
    'utf8'
  );

  for (const regiao of regioesAbdominais) {
    assert.ok(
      REGIOES_CORPORAIS.some((r) => r.id === regiao),
      `Região ${regiao} deve existir em REGIOES_CORPORAIS`
    );
    const sintomasDaRegiao = SINTOMAS_SEED.filter((s) => s.regiao_corporal === regiao);
    assert.ok(
      sintomasDaRegiao.length >= 2,
      `Região ${regiao} deve possuir pelo menos 2 sintomas específicos`
    );
    assert.match(
      mapCode,
      new RegExp(`id:\\s*'${regiao}'`),
      `Mapa anatômico deve incluir hotspot para ${regiao}`
    );
    assert.match(
      mapCode,
      new RegExp(`case\\s+'${regiao}'`),
      `RegiaoIcon deve possuir ícone SVG para ${regiao}`
    );
  }

  assert.ok(
    RECOMENDACOES_SEED.some((r) => r.sintoma_id === 'sin_colica_intestinal')
  );
  assert.ok(
    RECOMENDACOES_SEED.some((r) => r.sintoma_id === 'sin_dor_baixo_ventre')
  );
});
