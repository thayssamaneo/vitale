import type { Metadata } from "next";
import Link from "next/link";
import { ArrowLeft, ArrowRight, Heart } from "lucide-react";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { Button } from "@/components/ui/button";

export const metadata: Metadata = {
  title: "Página não encontrada",
  description:
    "Esta página não está por aqui. Volte ao início e continue descobrindo o Vitale.",
};

export default function NotFound() {
  return (
    <div className="landing-page">
      <SiteHeader />
      <main className="not-found-page" id="conteudo">
        <div className="not-found-card">
          <div className="not-found-art" aria-hidden="true">
            <span className="not-found-orbit not-found-orbit--one" />
            <span className="not-found-orbit not-found-orbit--two" />
            <span className="not-found-code">404</span>
            <span className="not-found-heart">
              <Heart />
            </span>
            <span className="not-found-dot not-found-dot--one" />
            <span className="not-found-dot not-found-dot--two" />
            <span className="not-found-dot not-found-dot--three" />
          </div>

          <div className="not-found-copy">
            <p className="eyebrow">Ops, saímos um pouquinho da rota</p>
            <h1>Esta página não está por aqui.</h1>
            <p>
              Às vezes a gente pega o caminho errado. Vamos voltar para um lugar
              conhecido?
            </p>
            <div className="not-found-actions">
              <Button
                render={<Link href="/" />}
                size="lg"
                className="cta-button"
              >
                <ArrowLeft aria-hidden="true" />
                Voltar ao início
              </Button>
              <Link className="text-link" href="/#como-funciona">
                Ver como funciona
                <ArrowRight aria-hidden="true" />
              </Link>
            </div>
          </div>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
