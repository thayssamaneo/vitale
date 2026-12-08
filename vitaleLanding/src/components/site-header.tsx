"use client";

import { useState } from "react";
import Link from "next/link";
import { ArrowRight, Menu, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { VitaleLogo } from "@/components/vitale-logo";

const links = [
  { href: "/#como-funciona", label: "Como funciona" },
  { href: "/#cuidado", label: "Nosso cuidado" },
  { href: "/#duvidas", label: "Dúvidas" },
];

export function SiteHeader() {
  const [menuOpen, setMenuOpen] = useState(false);

  function closeMenu() {
    setMenuOpen(false);
  }

  return (
    <>
      <a className="skip-link" href="#conteudo">
        Pular para o conteúdo
      </a>
      <header className="site-header">
        <div className="site-header-inner section-shell">
          <VitaleLogo />

          <nav className="desktop-nav" aria-label="Navegação principal">
            {links.map((link) => (
              <Link href={link.href} key={link.href}>
                {link.label}
              </Link>
            ))}
          </nav>

          <Button
            render={<Link href="/#como-funciona" />}
            size="lg"
            className="cta-button header-cta"
          >
            Conheça o Vitale
            <ArrowRight aria-hidden="true" />
          </Button>

          <button
            aria-controls="mobile-navigation"
            aria-expanded={menuOpen}
            aria-label={menuOpen ? "Fechar menu" : "Abrir menu"}
            className="mobile-menu-toggle"
            onClick={() => setMenuOpen((open) => !open)}
            type="button"
          >
            {menuOpen ? (
              <X aria-hidden="true" />
            ) : (
              <Menu aria-hidden="true" />
            )}
          </button>
        </div>

        <nav
          id="mobile-navigation"
          className={`mobile-nav${menuOpen ? " mobile-nav--open" : ""}`}
          aria-label="Navegação para dispositivos móveis"
          aria-hidden={!menuOpen}
        >
          {links.map((link) => (
            <Link href={link.href} key={link.href} onClick={closeMenu}>
              {link.label}
            </Link>
          ))}
          <Link
            className="mobile-nav-cta"
            href="/#como-funciona"
            onClick={closeMenu}
          >
            Conheça o Vitale
            <ArrowRight aria-hidden="true" />
          </Link>
        </nav>
      </header>
    </>
  );
}
