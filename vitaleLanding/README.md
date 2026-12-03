# Vitale Landing

Landing page institucional do ecossistema Vitale, criada em um projeto separado
para manter a aplicacao web e o app mobile existentes intactos.

## Tecnologias

- Next.js com App Router e TypeScript
- Tailwind CSS v4
- shadcn/ui (base-nova)
- Lucide React

## Executar localmente

Na pasta `vitaleLanding/`:

```bash
npm install
npm run dev
```

Abra [http://localhost:3000](http://localhost:3000). Para validar a aplicacao:

```bash
npm run lint
npm run build
```

## Estrutura

- `src/app/page.tsx`: landing page e conteudo institucional.
- `src/app/not-found.tsx`: pagina 404 personalizada.
- `src/components/`: identidade visual, navegacao e componentes shadcn/ui.
- `src/app/globals.css`: tokens de marca, estilos responsivos e acessibilidade.

O Vitale oferece apoio e informacao inicial; nao substitui avaliacao ou
tratamento por profissionais de saude.
