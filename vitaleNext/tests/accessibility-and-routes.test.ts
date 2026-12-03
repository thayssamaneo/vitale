import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const projectRoot = path.resolve(import.meta.dirname, '..');

function read(relPath: string): string {
  return fs.readFileSync(path.join(projectRoot, relPath), 'utf8');
}

test('SEC-01: Todas as rotas clínicas exigem ProtectedRoute com redirecionamento para /login', () => {
  const protectedRouteCode = read('src/components/ProtectedRoute.tsx');
  assert.match(protectedRouteCode, /router\.replace\('\/login'\)/);

  const rotasProtegidas = [
    'src/app/sintomas/page.tsx',
    'src/app/perfil/page.tsx',
    'src/app/recomendacoes/[id]/page.tsx',
  ];

  for (const rota of rotasProtegidas) {
    const content = read(rota);
    assert.match(
      content,
      /<ProtectedRoute>/,
      `${rota} deve estar protegida por <ProtectedRoute>`
    );
  }
});

test('UI-03: Todos os links internos apontam para rotas existentes da aplicação', () => {
  const existingRoutes = new Set(['/', '/login', '/cadastro', '/sintomas', '/perfil']);
  const files = [
    'src/app/page.tsx',
    'src/app/login/page.tsx',
    'src/app/cadastro/page.tsx',
    'src/app/sintomas/page.tsx',
    'src/app/perfil/page.tsx',
    'src/app/recomendacoes/[id]/page.tsx',
    'src/components/VitaleHeader.tsx',
  ];

  for (const file of files) {
    const content = read(file);
    const matches = [...content.matchAll(/href=(?:\{"|'|")(\/[a-z0-9_/${}-]*)/gi)];
    for (const m of matches) {
      const target = m[1];
      const isDynamicRec = target.startsWith('/recomendacoes/');
      assert.ok(
        existingRoutes.has(target) || isDynamicRec,
        `Link potencialmente quebrado (${target}) encontrado em ${file}`
      );
    }
  }
});

test('UI-05 (RNF-01): Diretrizes de acessibilidade sênior presentes em CSS, páginas e componentes', () => {
  const css = read('src/app/globals.css');
  assert.match(css, /font-size:\s*18px/);
  assert.match(css, /:focus-visible\s*\{[\s\S]*?outline:\s*3px solid/);
  assert.match(css, /@media\s*\(prefers-reduced-motion:\s*reduce\)/);

  const modal = read('src/components/AccessibleModal.tsx');
  assert.match(modal, /role="dialog"/);
  assert.match(modal, /aria-modal="true"/);
  assert.match(modal, /event\.key === 'Escape'/);

  const sintomas = read('src/app/sintomas/page.tsx');
  assert.match(sintomas, /role="checkbox"/);
  assert.match(sintomas, /role="radiogroup"/);
  assert.match(sintomas, /role="alert"/);
  assert.match(sintomas, /min-h-\[48px\]|min-h-\[60px\]/);

  const breathing = read('src/components/BreathingExerciseCard.tsx');
  assert.match(breathing, /aria-live="polite"/);
  assert.match(breathing, /min-h-\[48px\]/);

  const recomendacoes = read('src/app/recomendacoes/[id]/page.tsx');
  assert.match(recomendacoes, /tel:192/);
  assert.match(recomendacoes, /role="alert"/);
});
