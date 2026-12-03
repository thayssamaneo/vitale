import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {
  avaliacaoSintomasSchema,
  cadastroSchema,
  contatoEmergenciaSchema,
  formatCEP,
  formatCPF,
  formatTelefone,
  isValidCPF,
  loginSchema,
  perfilDadosSchema,
  sanitizeText,
} from '../src/lib/validation';

const projectRoot = path.resolve(import.meta.dirname, '..');

function readProjectFile(relativePath: string): string {
  return fs.readFileSync(path.join(projectRoot, relativePath), 'utf8');
}

function collectSourceFiles(dir: string): string[] {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files: string[] = [];
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...collectSourceFiles(fullPath));
    } else if (entry.name.endsWith('.ts') || entry.name.endsWith('.tsx')) {
      files.push(fullPath);
    }
  }
  return files;
}

test('CT-01 / CT-02: loginSchema valida credenciais válidas e rejeita formatos inválidos', () => {
  const ok = loginSchema.safeParse({
    email: 'maria.silva@email.com',
    senha: 'SenhaSegura123',
  });
  assert.equal(ok.success, true);

  const emailInvalido = loginSchema.safeParse({
    email: 'email-sem-arroba',
    senha: 'SenhaSegura123',
  });
  assert.equal(emailInvalido.success, false);

  const senhaCurta = loginSchema.safeParse({
    email: 'maria.silva@email.com',
    senha: '123',
  });
  assert.equal(senhaCurta.success, false);
});

test('CT-03 / SEC-02: cadastroSchema e máscaras validam dados obrigatórios, CPF real, CEP e contato principal', () => {
  assert.equal(formatTelefone('11987654321'), '(11) 98765-4321');
  assert.equal(formatCPF('52998224725'), '529.982.247-25');
  assert.equal(formatCEP('01001000'), '01001-000');

  assert.equal(isValidCPF('529.982.247-25'), true);
  assert.equal(isValidCPF('000.000.000-00'), false);
  assert.equal(isValidCPF('111.111.111-11'), false);
  assert.equal(isValidCPF('529.982.247-26'), false);

  const valido = cadastroSchema.safeParse({
    nome: 'Maria das Graças',
    email: 'maria@vitale.org',
    idade: '68',
    cpf: '529.982.247-25',
    cep: '01001-000',
    senha: 'segura123',
    contatoNome: 'João Silva',
    contatoTelefone: '(11) 98765-4321',
    contatoParentesco: 'Filho(a)',
  });
  assert.equal(valido.success, true);

  const cpfInvalido = cadastroSchema.safeParse({
    nome: 'Maria das Graças',
    email: 'maria@vitale.org',
    cpf: '000.000.000-00',
    senha: 'segura123',
    contatoNome: 'João Silva',
    contatoTelefone: '(11) 98765-4321',
    contatoParentesco: 'Filho(a)',
  });
  assert.equal(cpfInvalido.success, false);

  const semContato = cadastroSchema.safeParse({
    nome: 'Maria das Graças',
    email: 'maria@vitale.org',
    senha: 'segura123',
    contatoNome: '',
    contatoTelefone: '123',
    contatoParentesco: '',
  });
  assert.equal(semContato.success, false);
});

test('CT-05: perfilDadosSchema aceita edição com e sem idade/CEP opcionais', () => {
  const comDados = perfilDadosSchema.safeParse({
    nome: 'Maria Silva Atualizada',
    idade: '72',
    cep: '04567-890',
  });
  assert.equal(comDados.success, true);

  const semIdade = perfilDadosSchema.safeParse({
    nome: 'Maria Silva Atualizada',
    idade: '',
    cep: '',
  });
  assert.equal(semIdade.success, true);

  const idadeInvalida = perfilDadosSchema.safeParse({
    nome: 'Maria Silva',
    idade: '150',
    cep: '04567-890',
  });
  assert.equal(idadeInvalida.success, false);
});

test('CT-09: avaliacaoSintomasSchema bloqueia triagem sem sintomas ou sem gravidade', () => {
  const semSintomas = avaliacaoSintomasSchema.safeParse({
    sintomasIds: [],
    gravidade: 'leve',
    observacoes: '',
  });
  assert.equal(semSintomas.success, false);

  const semGravidade = avaliacaoSintomasSchema.safeParse({
    sintomasIds: ['sin_dor_cabeca'],
    gravidade: undefined,
    observacoes: '',
  });
  assert.equal(semGravidade.success, false);

  const valido = avaliacaoSintomasSchema.safeParse({
    sintomasIds: ['sin_aperto_peito'],
    gravidade: 'grave',
    observacoes: 'Começou há 20 minutos.',
  });
  assert.equal(valido.success, true);
});

test('SEC-03: Proteção XSS neutraliza scripts/handlers e não há sinks inseguros no código-fonte', () => {
  const xssPayloads = [
    '<script>alert(1)</script>',
    '<img src=x onerror=alert(1)>',
    'javascript:alert(document.cookie)',
    'vbscript:msgbox(1)',
    'data:text/html,<script>alert(1)</script>',
  ];

  for (const payload of xssPayloads) {
    const cleaned = sanitizeText(payload);
    assert.equal(cleaned.includes('<'), false);
    assert.equal(cleaned.includes('>'), false);
    assert.equal(/javascript:/i.test(cleaned), false);
    assert.equal(/vbscript:/i.test(cleaned), false);
    assert.equal(/data:/i.test(cleaned), false);
    assert.equal(/onerror=/i.test(cleaned), false);
  }

  const obsResult = avaliacaoSintomasSchema.safeParse({
    sintomasIds: ['sin_dor_cabeca'],
    gravidade: 'leve',
    observacoes: 'Dor leve <script>alert(1)</script>',
  });
  assert.equal(obsResult.success, true);
  if (obsResult.success) {
    assert.equal(obsResult.data.observacoes, 'Dor leve scriptalert(1)/script');
  }

  const srcFiles = collectSourceFiles(path.join(projectRoot, 'src'));
  for (const filePath of srcFiles) {
    const content = fs.readFileSync(filePath, 'utf8');
    assert.equal(
      content.includes('dangerouslySetInnerHTML'),
      false,
      `Uso inseguro de dangerouslySetInnerHTML em ${filePath}`
    );
    assert.equal(
      /\beval\s*\(/.test(content),
      false,
      `Uso inseguro de eval() em ${filePath}`
    );
  }
});

test('SEC-04: Payloads de injeção SQL/NoSQL são rejeitados ou tratados como texto literal sem driver SQL', () => {
  const sqlPayloads = ["' OR '1'='1", "admin'--", "'; DROP TABLE users;--"];

  for (const payload of sqlPayloads) {
    const loginAttempt = loginSchema.safeParse({
      email: payload,
      senha: 'password123',
    });
    assert.equal(loginAttempt.success, false);

    const cadastroAttempt = cadastroSchema.safeParse({
      nome: 'Teste',
      email: payload,
      senha: 'password123',
      contatoNome: 'Contato',
      contatoTelefone: '(11) 98765-4321',
      contatoParentesco: 'Filho(a)',
    });
    assert.equal(cadastroAttempt.success, false);
  }

  // Campos de texto livre aceitam strings literais sem interpretar comandos SQL
  const contatoLiteral = contatoEmergenciaSchema.safeParse({
    nome: "Maria ' OR '1'='1",
    telefone: '(11) 99999-0000',
    parentesco: 'Outro',
    principal: true,
  });
  assert.equal(contatoLiteral.success, true);

  const srcFiles = collectSourceFiles(path.join(projectRoot, 'src'));
  for (const filePath of srcFiles) {
    const content = fs.readFileSync(filePath, 'utf8');
    assert.equal(
      /\b(mysql|pg|sqlite3|prisma|PDO)\b/i.test(content),
      false,
      `Driver SQL inesperado encontrado em ${filePath}`
    );
  }
});

test('SEC-05 / SEC-06: Ausência de rotas API/cookies CSRF e conformidade LGPD nas regras do Firestore', () => {
  // Não há rotas /api ou Server Actions baseadas em cookies de sessão
  const apiDir = path.join(projectRoot, 'src', 'app', 'api');
  assert.equal(fs.existsSync(apiDir), false);

  const srcFiles = collectSourceFiles(path.join(projectRoot, 'src'));
  for (const filePath of srcFiles) {
    const content = fs.readFileSync(filePath, 'utf8');
    assert.equal(
      /['"]use server['"]/.test(content),
      false,
      `Server Action encontrada sem proteção CSRF explícita em ${filePath}`
    );
  }

  // Senha não é gravada no documento `users/{uid}` do Firestore
  const authContextCode = readProjectFile('src/contexts/AuthContext.tsx');
  const docBlockMatch = authContextCode.match(
    /const novoDocumento[\s\S]*?setDoc\(doc\(db, 'users'/
  );
  assert.ok(docBlockMatch, 'Bloco novoDocumento não encontrado em AuthContext.tsx');
  assert.equal(docBlockMatch[0].includes('senha'), false);

  // Verificação das regras LGPD em firestore.rules
  const rules = readProjectFile('firestore.rules');
  assert.match(rules, /match \/users\/\{userId\}[\s\S]*?allow read: if isOwner\(userId\)/);
  assert.match(rules, /match \/users\/\{userId\}[\s\S]*?allow delete: if false/);
  assert.match(
    rules,
    /match \/avaliacoes_sintomas\/\{avaliacaoId\}[\s\S]*?resource\.data\.usuario_id == request\.auth\.uid/
  );
  assert.match(rules, /match \/especialidades\/\{especialidadeId\}[\s\S]*?allow write: if false/);
  assert.match(rules, /match \/sintomas\/\{sintomaId\}[\s\S]*?allow write: if false/);
  assert.match(rules, /match \/recomendacoes\/\{recomendacaoId\}[\s\S]*?allow write: if false/);
  assert.match(rules, /match \/\{document=\*\*\}[\s\S]*?allow read, write: if false/);
});
