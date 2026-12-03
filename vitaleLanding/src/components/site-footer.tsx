import Link from "next/link";
import { ArrowUpRight, Heart } from "lucide-react";
import { VitaleLogo } from "@/components/vitale-logo";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="footer-main section-shell">
        <div className="footer-brand">
          <VitaleLogo />
          <p>
            Tecnologia e cuidado, juntos por uma saúde mais acessível e
            acolhedora.
          </p>
        </div>

        <nav className="footer-nav" aria-label="Links do rodapé">
          <Link href="/#como-funciona">Como funciona</Link>
          <Link href="/#cuidado">Nosso cuidado</Link>
          <Link href="/#duvidas">Dúvidas</Link>
          <Link href="tel:192">
            Emergência · 192 <ArrowUpRight aria-hidden="true" />
          </Link>
        </nav>
      </div>

      <div className="footer-bottom section-shell">
        <p>Vitale Saúde. Cuidado para todos os momentos.</p>
        <p className="footer-made-with">
          Feito com <Heart aria-hidden="true" /> carinho e cuidado.
        </p>
      </div>
    </footer>
  );
}
