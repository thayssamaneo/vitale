import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: {
    default: "Vitale | Cuidado que respeita o seu tempo",
    template: "%s | Vitale",
  },
  description:
    "Um espaço acessível para registrar como você se sente, encontrar orientações iniciais e manter sua rede de apoio por perto.",
  applicationName: "Vitale",
  keywords: [
    "Vitale",
    "saúde acessível",
    "cuidado humanizado",
    "bem-estar",
    "apoio à saúde",
  ],
  openGraph: {
    title: "Vitale | Cuidado que respeita o seu tempo",
    description:
      "Tecnologia e cuidado juntos por uma saúde mais simples, acessível e acolhedora.",
    locale: "pt_BR",
    type: "website",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="pt-BR" className="h-full antialiased">
      <body className="min-h-full flex flex-col">{children}</body>
    </html>
  );
}
