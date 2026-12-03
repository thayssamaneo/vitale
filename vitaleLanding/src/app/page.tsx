import Link from "next/link";
import {
  Accessibility,
  ArrowDown,
  ArrowRight,
  Check,
  Heart,
  ShieldCheck,
  Stethoscope,
  UsersRound,
} from "lucide-react";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { Button } from "@/components/ui/button";

const steps = [
  {
    number: "01",
    icon: Heart,
    title: "Conte como você se sente",
    description:
      "Registre sintomas e regiões do corpo em um caminho simples, no seu próprio ritmo.",
  },
  {
    number: "02",
    icon: Stethoscope,
    title: "Encontre orientações iniciais",
    description:
      "Consulte informações de bem-estar pensadas para ajudar você a decidir os próximos passos.",
  },
  {
    number: "03",
    icon: UsersRound,
    title: "Tenha apoio por perto",
    description:
      "Mantenha pessoas de confiança na conversa quando precisar de ajuda ou companhia.",
  },
];

const values = [
  {
    icon: Accessibility,
    title: "Feito para ser acessível",
    description:
      "Textos claros, passos objetivos e uma experiência pensada para diferentes ritmos.",
  },
  {
    icon: Heart,
    title: "Cuidado sem complicação",
    description:
      "Tecnologia que acolhe, sem substituir a escuta e a orientação de profissionais.",
  },
  {
    icon: ShieldCheck,
    title: "Você no centro",
    description:
      "Mais autonomia para registrar o que sente e conversar sobre sua saúde.",
  },
];

const questions = [
  {
    question: "O Vitale faz diagnóstico?",
    answer:
      "Não. O Vitale é uma ferramenta de apoio para registrar sintomas e consultar orientações iniciais. Ele não substitui uma avaliação feita por profissionais de saúde.",
  },
  {
    question: "Posso usar o Vitale com alguém da minha família?",
    answer:
      "Sim. A experiência foi pensada para ser simples de acompanhar, inclusive com o apoio de familiares e pessoas cuidadoras.",
  },
  {
    question: "O que faço em uma emergência?",
    answer:
      "Procure ajuda presencial imediatamente. No Brasil, em uma emergência médica, ligue para o SAMU pelo número 192.",
  },
];

export default function Home() {
  return (
    <div id="inicio" className="landing-page">
      <SiteHeader />

      <main id="conteudo">
        <section className="hero-section section-shell" aria-labelledby="hero-title">
          <div className="hero-grid">
            <div className="hero-copy">
              <p className="eyebrow">
                <span className="eyebrow-dot" aria-hidden="true" />
                Cuidado que respeita o seu tempo
              </p>
              <h1 id="hero-title">
                Cuidar de você pode ser <span>mais simples.</span>
              </h1>
              <p className="hero-description">
                Vitale aproxima tecnologia e cuidado: um espaço acessível para
                registrar como você se sente, encontrar orientações iniciais e
                manter sua rede de apoio por perto.
              </p>

              <div className="hero-actions">
                <Button
                  render={<Link href="#como-funciona" />}
                  size="lg"
                  className="cta-button"
                >
                  Conheça o Vitale
                  <ArrowRight aria-hidden="true" />
                </Button>
                <Link className="text-link" href="#cuidado">
                  Nosso jeito de cuidar
                  <ArrowDown aria-hidden="true" />
                </Link>
              </div>

              <div className="hero-note">
                <span className="hero-note-icon">
                  <Heart aria-hidden="true" />
                </span>
                <p>Um passo de cada vez. Com informação e acolhimento.</p>
              </div>
            </div>

            <div className="hero-visual" aria-hidden="true">
              <div className="hero-orbit hero-orbit--outer" />
              <div className="hero-orbit hero-orbit--inner" />
              <div className="hero-sun" />

              <div className="phone-shell">
                <div className="phone-camera" />
                <div className="phone-screen">
                  <div className="phone-greeting">
                    <span className="phone-avatar">M</span>
                    <span>
                      Bom dia,
                      <strong>Maria</strong>
                    </span>
                    <span className="phone-heart">
                      <Heart aria-hidden="true" />
                    </span>
                  </div>

                  <div className="phone-progress-label">
                    <span>SEU CUIDADO, NO SEU RITMO</span>
                    <span>1 de 3</span>
                  </div>
                  <div className="phone-progress">
                    <span />
                  </div>

                  <h2>Como você está se sentindo hoje?</h2>
                  <p className="phone-prompt">
                    Escolha por onde prefere começar.
                  </p>

                  <div className="phone-option">
                    <span className="phone-option-icon phone-option-icon--teal">
                      <Heart aria-hidden="true" />
                    </span>
                    <span>
                      <strong>Quero contar o que sinto</strong>
                      <small>Vamos por partes</small>
                    </span>
                    <ArrowRight className="phone-option-arrow" />
                  </div>
                  <div className="phone-option">
                    <span className="phone-option-icon phone-option-icon--peach">
                      <UsersRound aria-hidden="true" />
                    </span>
                    <span>
                      <strong>Estou acompanhando alguém</strong>
                      <small>Também tem espaço para você</small>
                    </span>
                    <ArrowRight className="phone-option-arrow" />
                  </div>

                  <div className="phone-reminder">
                    <span className="phone-reminder-check">
                      <Check aria-hidden="true" />
                    </span>
                    <span>
                      <strong>Sem pressa.</strong>
                      <small>Você escolhe o próximo passo.</small>
                    </span>
                  </div>
                  <div className="phone-tabbar">
                    <span className="phone-tab phone-tab--active">
                      <Heart aria-hidden="true" />
                      Início
                    </span>
                    <span className="phone-tab">
                      <UsersRound aria-hidden="true" />
                      Apoio
                    </span>
                    <span className="phone-tab">
                      <ShieldCheck aria-hidden="true" />
                      Perfil
                    </span>
                  </div>
                </div>
              </div>

              <div className="floating-note floating-note--top">
                <span className="floating-note-icon floating-note-icon--heart">
                  <Heart aria-hidden="true" />
                </span>
                <span>
                  <strong>Você no centro</strong>
                  <small>do seu cuidado</small>
                </span>
              </div>
              <div className="floating-note floating-note--bottom">
                <span className="floating-note-icon floating-note-icon--check">
                  <ShieldCheck aria-hidden="true" />
                </span>
                <span>
                  <strong>Um espaço acolhedor</strong>
                  <small>para seguir com mais clareza</small>
                </span>
              </div>
              <span className="hero-spark hero-spark--one">✳</span>
              <span className="hero-spark hero-spark--two">✳</span>
            </div>
          </div>
          <a className="scroll-cue" href="#como-funciona">
            Descubra um jeito mais leve
            <ArrowDown aria-hidden="true" />
          </a>
        </section>

        <section
          id="como-funciona"
          className="steps-section section-shell"
          aria-labelledby="steps-title"
        >
          <div className="section-heading section-heading--center">
            <p className="eyebrow">Um caminho mais leve</p>
            <h2 id="steps-title">
              Três passos. <span>Mais tranquilidade.</span>
            </h2>
            <p>
              Um jeito simples de organizar o que você sente e encontrar apoio
              para conversar sobre sua saúde.
            </p>
          </div>

          <div className="steps-grid">
            {steps.map((step) => {
              const StepIcon = step.icon;

              return (
                <article className="step-card" key={step.number}>
                  <div className="step-card-top">
                    <span className="step-icon">
                      <StepIcon aria-hidden="true" />
                    </span>
                    <span className="step-number">{step.number}</span>
                  </div>
                  <h3>{step.title}</h3>
                  <p>{step.description}</p>
                  <span className="step-decoration" aria-hidden="true">
                    <ArrowRight />
                  </span>
                </article>
              );
            })}
          </div>
        </section>

        <section id="cuidado" className="care-section" aria-labelledby="care-title">
          <div className="care-grid section-shell">
            <div className="care-copy">
              <p className="eyebrow eyebrow--light">Cuidado em cada detalhe</p>
              <h2 id="care-title">
                Acessível por fora. <span>Humano em cada detalhe.</span>
              </h2>
              <p className="care-description">
                Quando a tecnologia fala a nossa língua, fica mais fácil
                participar do próprio cuidado. Por isso, cada etapa foi pensada
                para ser clara, acolhedora e simples de acompanhar.
              </p>

              <ul className="care-list">
                <li>
                  <span className="care-list-check">
                    <Check aria-hidden="true" />
                  </span>
                  Textos claros e confortáveis de ler
                </li>
                <li>
                  <span className="care-list-check">
                    <Check aria-hidden="true" />
                  </span>
                  Passos objetivos, sem pressa
                </li>
                <li>
                  <span className="care-list-check">
                    <Check aria-hidden="true" />
                  </span>
                  Apoio para você e para quem cuida
                </li>
              </ul>

              <Link className="care-link" href="#duvidas">
                Conheça o nosso compromisso
                <ArrowRight aria-hidden="true" />
              </Link>
            </div>

            <div className="care-art" aria-hidden="true">
              <div className="care-art-sun" />
              <div className="care-art-ring care-art-ring--one" />
              <div className="care-art-ring care-art-ring--two" />
              <div className="care-quote-card">
                <div className="care-quote-top">
                  <span className="care-quote-mark">“</span>
                  <span className="care-quote-label">Um lembrete gentil</span>
                </div>
                <p>Seu cuidado não precisa ser complicado.</p>
                <div className="care-quote-footer">
                  <span className="care-quote-heart">
                    <Heart />
                  </span>
                  <span>
                    <strong>Vitale</strong>
                    <small>Saúde com mais vida</small>
                  </span>
                </div>
              </div>
              <span className="care-art-flower care-art-flower--one">✳</span>
              <span className="care-art-flower care-art-flower--two">✳</span>
            </div>
          </div>
        </section>

        <section className="values-section section-shell" aria-labelledby="values-title">
          <div className="section-heading">
            <p className="eyebrow">Tecnologia com mais presença</p>
            <h2 id="values-title">
              Mais do que uma tela, <span>um jeito de acolher.</span>
            </h2>
            <p>
              Cuidado acessível é aquele que respeita a história, o tempo e as
              escolhas de cada pessoa.
            </p>
          </div>

          <div className="values-grid">
            {values.map((value) => {
              const ValueIcon = value.icon;

              return (
                <article className="value-card" key={value.title}>
                  <span className="value-icon">
                    <ValueIcon aria-hidden="true" />
                  </span>
                  <h3>{value.title}</h3>
                  <p>{value.description}</p>
                </article>
              );
            })}
          </div>

          <div className="responsibility-note">
            <ShieldCheck aria-hidden="true" />
            <p>
              O Vitale oferece apoio e informação inicial. Para diagnóstico e
              tratamento, procure sempre um profissional de saúde.
            </p>
          </div>
        </section>

        <section id="duvidas" className="faq-section" aria-labelledby="faq-title">
          <div className="faq-grid section-shell">
            <div className="faq-intro">
              <p className="eyebrow">Pode perguntar</p>
              <h2 id="faq-title">
                Cuidado também é <span>ter clareza.</span>
              </h2>
              <p>
                Algumas respostas importantes para você começar com
                tranquilidade.
              </p>
              <Link className="faq-contact" href="tel:192">
                <span className="faq-contact-icon">
                  <Stethoscope aria-hidden="true" />
                </span>
                <span>
                  <small>Emergência médica no Brasil</small>
                  <strong>Disque 192 · SAMU</strong>
                </span>
                <ArrowRight aria-hidden="true" />
              </Link>
            </div>

            <div className="faq-list">
              {questions.map((item) => (
                <details className="faq-item" key={item.question}>
                  <summary>{item.question}</summary>
                  <p>{item.answer}</p>
                </details>
              ))}
            </div>
          </div>
        </section>

        <section className="closing-section section-shell" aria-labelledby="closing-title">
          <div className="closing-card">
            <span className="closing-spark closing-spark--one" aria-hidden="true">
              ✳
            </span>
            <span className="closing-spark closing-spark--two" aria-hidden="true">
              ✳
            </span>
            <div className="closing-content">
              <p className="eyebrow eyebrow--light">No seu tempo. Do seu jeito.</p>
              <h2 id="closing-title">
                Seu cuidado começa com uma conversa.
              </h2>
              <p>
                Um espaço para escutar o que você sente e seguir com mais
                tranquilidade.
              </p>
              <Button
                render={<Link href="#como-funciona" />}
                size="lg"
                className="cta-button cta-button--light"
              >
                Descubra como funciona
                <ArrowRight aria-hidden="true" />
              </Button>
            </div>
            <div className="closing-flower" aria-hidden="true">
              <div className="closing-flower-core">
                <Heart />
              </div>
            </div>
          </div>
        </section>
      </main>

      <SiteFooter />
    </div>
  );
}
