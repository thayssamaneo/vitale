import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

const projectRoot = path.resolve(import.meta.dirname, '..');

function read(relPath: string): string {
  return fs.readFileSync(path.join(projectRoot, relPath), 'utf8');
}

function collectFiles(dir: string): string[] {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files: string[] = [];
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...collectFiles(fullPath));
    } else if (entry.name.endsWith('.ts') || entry.name.endsWith('.tsx')) {
      files.push(fullPath);
    }
  }
  return files;
}

test('SEC-01: Todas as rotas clínicas exigem ProtectedRoute com redirecionamento para /login', () => {
  const protectedRouteCode = read('src/views/components/ProtectedRoute.tsx');
  assert.match(protectedRouteCode, /router\.replace\('\/login'\)/);

  const viewsProtegidas = [
    'src/views/SintomasView.tsx',
    'src/views/PerfilView.tsx',
    'src/views/RecomendacoesView.tsx',
  ];

  for (const view of viewsProtegidas) {
    const content = read(view);
    assert.match(
      content,
      /<ProtectedRoute>/,
      `${view} deve estar protegida por <ProtectedRoute>`
    );
  }
});

test('UI-03: Todos os links internos apontam para rotas existentes da aplicação', () => {
  const existingRoutes = new Set(['/', '/login', '/cadastro', '/sintomas', '/perfil']);
  const files = [
    'src/app/page.tsx',
    'src/app/not-found.tsx',
    'src/views/LoginView.tsx',
    'src/views/CadastroView.tsx',
    'src/views/SintomasView.tsx',
    'src/views/PerfilView.tsx',
    'src/views/RecomendacoesView.tsx',
    'src/views/components/VitaleHeader.tsx',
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

test('UI-05 (RNF-01): Diretrizes de acessibilidade sênior presentes em CSS, views e componentes', () => {
  const css = read('src/app/globals.css');
  assert.match(css, /font-size:\s*18px/);
  assert.match(css, /:focus-visible\s*\{[\s\S]*?outline:\s*3px solid/);
  assert.match(css, /@media\s*\(prefers-reduced-motion:\s*reduce\)/);

  const modal = read('src/views/components/AccessibleModal.tsx');
  assert.match(modal, /role="dialog"/);
  assert.match(modal, /aria-modal="true"/);
  assert.match(modal, /event\.key === 'Escape'/);

  const sintomas = read('src/views/SintomasView.tsx');
  assert.match(sintomas, /role="checkbox"/);
  assert.match(sintomas, /role="radiogroup"/);
  assert.match(sintomas, /role="alert"/);
  assert.match(sintomas, /min-h-\[48px\]|min-h-\[60px\]/);

  const breathing = read('src/views/components/BreathingExerciseCard.tsx');
  assert.match(breathing, /aria-live="polite"/);
  assert.match(breathing, /min-h-\[48px\]/);

  const recomendacoes = read('src/views/RecomendacoesView.tsx');
  assert.match(recomendacoes, /tel:192/);
  assert.match(recomendacoes, /role="alert"/);
});

test('MVC-01: Separação de camadas MVC (Views sem acesso direto ao Firebase e Models isolados de UI/Controllers)', () => {
  const viewFiles = collectFiles(path.join(projectRoot, 'src', 'views'));
  for (const filePath of viewFiles) {
    const content = fs.readFileSync(filePath, 'utf8');
    assert.equal(
      /from ['"]firebase\//.test(content),
      false,
      `View não deve importar Firebase diretamente (${filePath})`
    );
    assert.equal(
      content.includes('@/models/firebase'),
      false,
      `View não deve acessar instância do Firebase (${filePath})`
    );
  }

  const modelFiles = collectFiles(path.join(projectRoot, 'src', 'models'));
  for (const filePath of modelFiles) {
    const content = fs.readFileSync(filePath, 'utf8');
    assert.equal(
      content.includes('@/views/'),
      false,
      `Model não deve depender de Views (${filePath})`
    );
    assert.equal(
      content.includes('@/controllers/'),
      false,
      `Model não deve depender de Controllers (${filePath})`
    );
  }
});
