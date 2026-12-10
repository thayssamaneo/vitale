import type { Metadata } from 'next';
import Link from 'next/link';
import { VitaleFooter } from '@/views/components/VitaleFooter';
import { VitaleHeader } from '@/views/components/VitaleHeader';

export const metadata: Metadata = {
  title: 'Página não encontrada',
  description:
    'Esta página não está por aqui. Volte ao início e continue usando o Vitale.',
};

export default function NotFound() {
  return (
    <div className="flex min-h-screen flex-col bg-surface">
      <VitaleHeader variant="public" />

      <main
        id="conteudo"
        className="mx-auto flex w-full flex-1 items-center justify-center px-4 py-10 md:px-8 md:py-16"
      >
        <div className="grid w-full max-w-5xl items-center gap-8 rounded-[32px] border border-outline-variant/50 bg-surface-container-lowest p-6 shadow-[0_24px_70px_rgba(28,25,23,0.08)] md:grid-cols-[0.9fr_1.1fr] md:gap-12 md:p-12">
          <div
            aria-hidden="true"
            className="relative mx-auto grid aspect-square w-full max-w-[280px] place-items-center rounded-full bg-surface-container-low md:max-w-[340px]"
          >
            <span className="absolute inset-[8%] rounded-full border border-dashed border-outline-variant/70" />
            <span className="absolute inset-[19%] rounded-full border border-primary-fixed" />
            <span className="font-bold text-[104px] leading-none tracking-[-0.08em] text-primary/15 md:text-[128px]">
              404
            </span>
            <span className="absolute grid h-16 w-16 place-items-center rounded-2xl bg-primary text-on-primary shadow-lg">
              <span className="material-symbols-outlined text-[34px]">
                favorite
              </span>
            </span>
            <span className="absolute left-[17%] top-[24%] h-3 w-3 rounded-full bg-secondary-container" />
            <span className="absolute bottom-[20%] right-[17%] h-4 w-4 rounded-full bg-primary-fixed-dim" />
          </div>

          <div className="text-center md:text-left">
            <p className="text-[15px] font-bold uppercase tracking-[0.14em] text-primary">
              Ops, saímos um pouquinho da rota
            </p>
            <h1 className="mt-4 text-4xl font-bold leading-tight tracking-tight text-on-surface md:text-5xl">
              Esta página não está por aqui.
            </h1>
            <p className="mx-auto mt-5 max-w-xl text-[18px] leading-8 text-on-surface-variant md:mx-0">
              Às vezes a gente pega o caminho errado. Vamos voltar para um lugar
              conhecido?
            </p>

            <div className="mt-8 flex flex-col justify-center gap-3 sm:flex-row md:justify-start">
              <Link
                href="/"
                className="inline-flex min-h-[56px] items-center justify-center gap-2 rounded-xl bg-primary px-6 text-[17px] font-bold text-on-primary transition-colors hover:bg-primary-container"
              >
                <span
                  className="material-symbols-outlined text-[22px]"
                  aria-hidden="true"
                >
                  arrow_back
                </span>
                Voltar ao início
              </Link>
              <Link
                href="/login"
                className="inline-flex min-h-[56px] items-center justify-center rounded-xl border-2 border-primary px-6 text-[17px] font-bold text-primary transition-colors hover:bg-primary-fixed/30"
              >
                Entrar na conta
              </Link>
            </div>
          </div>
        </div>
      </main>

      <VitaleFooter />
    </div>
  );
}
