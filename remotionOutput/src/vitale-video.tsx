import type { CSSProperties, ReactNode } from "react";
import {
  AbsoluteFill,
  Easing,
  Interactive,
  Sequence,
  interpolate,
  spring,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";

const colors = {
  cream: "#FFF8F5",
  ink: "#1E1B19",
  teal: "#00685F",
  logoTeal: "#0D9488",
  tealLight: "#99EBE3",
  tealPale: "#E6F4F1",
  orange: "#EA580C",
  orangePale: "#FFF0E8",
  white: "#FFFFFF",
  muted: "#625D59",
  border: "#E5DDD8",
  soft: "#FAF2EE",
  gray: "#D8D4D1",
} as const;

type ScreenMode = "body" | "symptoms" | "guidance";

const moveOptions = {
  extrapolateLeft: "clamp" as const,
  extrapolateRight: "clamp" as const,
  easing: Easing.bezier(0.16, 1, 0.3, 1),
};

function SceneCanvas({
  children,
  duration,
  fadeIn = true,
}: {
  children: ReactNode;
  duration: number;
  fadeIn?: boolean;
}) {
  const frame = useCurrentFrame();

  return (
    <AbsoluteFill
      style={{
        overflow: "hidden",
        backgroundColor: colors.cream,
        opacity: fadeIn
          ? interpolate(frame, [0, 12, duration - 12, duration], [0, 1, 1, 0], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
            })
          : interpolate(frame, [duration - 12, duration], [1, 0], {
              extrapolateLeft: "clamp",
              extrapolateRight: "clamp",
            }),
      }}
    >
      {children}
    </AbsoluteFill>
  );
}

function BrandMark({ size = 56 }: { size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 48 48"
      fill="none"
      aria-hidden="true"
    >
      <rect width="48" height="48" rx="16" fill={colors.logoTeal} />
      <path
        d="M24 13v22M13 24h22"
        stroke={colors.tealLight}
        strokeWidth="4"
        strokeLinecap="round"
      />
      <circle cx="34" cy="14" r="3.5" fill={colors.orange} />
    </svg>
  );
}

function BrandLockup({
  left = 120,
  top = 96,
  scale = 1,
}: {
  left?: number;
  top?: number;
  scale?: number;
}) {
  return (
    <div
      style={{
        position: "absolute",
        left,
        top,
        display: "flex",
        alignItems: "center",
        gap: 16,
        scale,
        transformOrigin: "left top",
      }}
    >
      <BrandMark />
      <div>
        <div
          style={{
            color: colors.ink,
            fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
            fontWeight: 800,
            fontSize: 36,
            lineHeight: 1,
          }}
        >
          Vitale
        </div>
        <div
          style={{
            color: colors.muted,
            fontFamily: "Arial, sans-serif",
            fontWeight: 700,
            fontSize: 12,
            letterSpacing: 2,
            marginTop: 6,
          }}
        >
          SAÚDE COM MAIS VIDA
        </div>
      </div>
    </div>
  );
}

function Backdrop({ variant = 0 }: { variant?: number }) {
  return (
    <AbsoluteFill style={{ pointerEvents: "none", overflow: "hidden" }}>
      <div
        style={{
          position: "absolute",
          width: 520,
          height: 520,
          borderRadius: "50%",
          right: -180,
          top: variant % 2 === 0 ? -220 : 640,
          backgroundColor: colors.tealLight,
          opacity: 0.19,
        }}
      />
      <div
        style={{
          position: "absolute",
          width: 210,
          height: 210,
          borderRadius: "50%",
          left: variant % 2 === 0 ? 660 : 1510,
          bottom: -100,
          backgroundColor: colors.orange,
          opacity: 0.08,
        }}
      />
      <div
        style={{
          position: "absolute",
          width: 10,
          height: 10,
          borderRadius: "50%",
          left: 1780,
          top: 170,
          backgroundColor: colors.orange,
          opacity: 0.8,
        }}
      />
      <div
        style={{
          position: "absolute",
          width: 12,
          height: 12,
          borderRadius: "50%",
          right: 175,
          bottom: 185,
          backgroundColor: colors.teal,
          opacity: 0.35,
        }}
      />
    </AbsoluteFill>
  );
}

function DemoBadge({ compact = false }: { compact?: boolean }) {
  return (
    <div
      style={{
        display: "inline-flex",
        alignItems: "center",
        borderRadius: 999,
        padding: compact ? "7px 11px" : "10px 16px",
        color: colors.orange,
        backgroundColor: colors.orangePale,
        fontFamily: "Arial, sans-serif",
        fontSize: compact ? 12 : 15,
        fontWeight: 800,
        letterSpacing: 0.7,
        whiteSpace: "nowrap",
      }}
    >
      DEMO · DADOS FICTÍCIOS
    </div>
  );
}

function BrowserWindow({
  mode,
  compact = false,
}: {
  mode: ScreenMode;
  compact?: boolean;
}) {
  return (
    <div
      style={{
        width: "100%",
        height: "100%",
        overflow: "hidden",
        borderRadius: 28,
        backgroundColor: colors.white,
        border: `2px solid ${colors.border}`,
        boxShadow: "0 30px 90px rgba(30, 27, 25, 0.14)",
        fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
      }}
    >
      <div
        style={{
          height: 44,
          padding: "0 18px",
          display: "flex",
          alignItems: "center",
          gap: 8,
          backgroundColor: "#F7F2EF",
          borderBottom: `1px solid ${colors.border}`,
        }}
      >
        <span style={dotStyle("#F28B82")} />
        <span style={dotStyle("#FDD663")} />
        <span style={dotStyle("#81C995")} />
        <div
          style={{
            marginLeft: 26,
            width: 300,
            padding: "6px 16px",
            borderRadius: 999,
            backgroundColor: colors.white,
            color: colors.muted,
            fontSize: 13,
          }}
        >
          Vitale · demonstração
        </div>
        <div style={{ marginLeft: "auto", color: colors.muted, fontSize: 13 }}>
          WEB
        </div>
      </div>
      <div
        style={{
          height: 62,
          padding: "0 28px",
          display: "flex",
          alignItems: "center",
          borderBottom: `1px solid ${colors.border}`,
          gap: 12,
        }}
      >
        <BrandMark size={36} />
        <strong style={{ color: colors.ink, fontSize: 22 }}>Vitale</strong>
        <div
          style={{
            marginLeft: "auto",
            display: "flex",
            gap: 24,
            color: colors.muted,
            fontSize: compact ? 13 : 15,
            fontWeight: 600,
          }}
        >
          <span>Triagem</span>
          <span>Orientações</span>
          <span>Meu perfil</span>
        </div>
      </div>
      <div
        style={{
          height: "calc(100% - 106px)",
          padding: compact ? "22px 24px" : "28px 34px",
          backgroundColor: "#FFFCFA",
        }}
      >
        {mode === "body" && <BrowserBody compact={compact} />}
        {mode === "symptoms" && <BrowserSymptoms compact={compact} />}
        {mode === "guidance" && <BrowserGuidance compact={compact} />}
      </div>
    </div>
  );
}

function dotStyle(color: string): CSSProperties {
  return {
    display: "block",
    width: 11,
    height: 11,
    borderRadius: "50%",
    backgroundColor: color,
  };
}

function BrowserBody({ compact }: { compact: boolean }) {
  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column" }}>
      <div
        style={{
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
          marginBottom: 16,
        }}
      >
        <div>
          <div style={stepLabelStyle}>PASSO 1 DE 2 · SINALIZAR SINTOMAS</div>
          <div
            style={{
              color: colors.ink,
              fontWeight: 800,
              fontSize: compact ? 24 : 30,
              marginTop: 7,
            }}
          >
            Onde você sente incômodo?
          </div>
        </div>
        <DemoBadge compact />
      </div>
      <div
        style={{
          flex: 1,
          minHeight: 0,
          display: "grid",
          gridTemplateColumns: "0.9fr 1.1fr",
          gap: 18,
        }}
      >
        <div style={screenCardStyle}>
          <div style={{ color: colors.ink, fontWeight: 700, fontSize: 19 }}>
            Toque no desenho
          </div>
          <BodyFigure scale={compact ? 0.72 : 0.88} />
          <div
            style={{ color: colors.muted, fontSize: 15, textAlign: "center" }}
          >
            Frente · exemplo
          </div>
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 10 }}>
          <div
            style={{
              color: colors.ink,
              fontWeight: 700,
              fontSize: 19,
              marginBottom: 2,
            }}
          >
            Ou escolha uma região
          </div>
          <RegionOption name="Cabeça" />
          <RegionOption name="Peito" />
          <RegionOption name="Braço · exemplo" selected />
          <RegionOption name="Barriga" />
        </div>
      </div>
    </div>
  );
}

function BrowserSymptoms({ compact }: { compact: boolean }) {
  return (
    <div
      style={{
        height: "100%",
        display: "grid",
        gridTemplateColumns: "1.1fr 0.9fr",
        gap: 24,
        alignItems: "center",
      }}
    >
      <div>
        <div style={stepLabelStyle}>PASSO 2 DE 2 · COMO VOCÊ SE SENTE?</div>
        <div
          style={{
            color: colors.ink,
            fontWeight: 800,
            fontSize: compact ? 26 : 34,
            marginTop: 12,
            lineHeight: 1.2,
          }}
        >
          Conte o que percebe
        </div>
        <div
          style={{
            color: colors.muted,
            fontSize: 18,
            lineHeight: 1.4,
            marginTop: 12,
          }}
        >
          Selecione os sintomas e escolha a intensidade.
        </div>
        <div
          style={{ display: "flex", gap: 10, marginTop: 22, flexWrap: "wrap" }}
        >
          <Chip label="Desconforto · exemplo" selected />
          <Chip label="Outro sintoma" />
        </div>
      </div>
      <div style={screenCardStyle}>
        <div style={{ color: colors.ink, fontWeight: 700, fontSize: 20 }}>
          Intensidade do incômodo
        </div>
        <div style={{ display: "flex", gap: 10, marginTop: 18 }}>
          <Severity label="Leve" selected />
          <Severity label="Moderada" />
          <Severity label="Forte" />
        </div>
        <div style={{ color: colors.muted, fontSize: 17, marginTop: 18 }}>
          Você pode acrescentar uma observação.
        </div>
        <div
          style={{
            marginTop: 12,
            minHeight: 48,
            borderRadius: 12,
            backgroundColor: "#F8F6F4",
            border: `1px solid ${colors.border}`,
            color: colors.muted,
            padding: 14,
            fontSize: 15,
          }}
        >
          Observação opcional · exemplo
        </div>
      </div>
    </div>
  );
}

function BrowserGuidance({ compact }: { compact: boolean }) {
  return (
    <div
      style={{
        height: "100%",
        display: "flex",
        flexDirection: "column",
        gap: 14,
      }}
    >
      <div
        style={{
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
        }}
      >
        <div>
          <div style={stepLabelStyle}>SEU PRÓXIMO PASSO</div>
          <div
            style={{
              color: colors.ink,
              fontWeight: 800,
              fontSize: compact ? 26 : 34,
              marginTop: 7,
            }}
          >
            Suas orientações
          </div>
        </div>
        <DemoBadge compact />
      </div>
      <div
        style={{
          display: "grid",
          gridTemplateColumns: "1fr 1fr",
          gap: 14,
          flex: 1,
        }}
      >
        <div style={{ ...screenCardStyle, backgroundColor: colors.tealPale }}>
          <div style={iconBubbleStyle}>♡</div>
          <div
            style={{
              color: colors.teal,
              fontWeight: 800,
              fontSize: 23,
              marginTop: 12,
            }}
          >
            Respiração guiada
          </div>
          <div
            style={{
              color: colors.ink,
              fontSize: 18,
              marginTop: 8,
              lineHeight: 1.35,
            }}
          >
            Um exercício simples, no seu ritmo.
          </div>
          <BreathingRings />
        </div>
        <div style={screenCardStyle}>
          <div style={{ color: colors.ink, fontWeight: 800, fontSize: 22 }}>
            Informação para conversar
          </div>
          <div
            style={{
              color: colors.muted,
              fontSize: 18,
              lineHeight: 1.4,
              marginTop: 12,
            }}
          >
            Veja orientações iniciais e converse com um profissional de saúde.
          </div>
          <div
            style={{
              marginTop: 18,
              borderRadius: 14,
              padding: "14px 16px",
              backgroundColor: colors.tealPale,
              color: colors.teal,
              fontSize: 17,
              fontWeight: 700,
            }}
          >
            Especialidades relacionadas à triagem
          </div>
        </div>
      </div>
    </div>
  );
}

function PhoneWindow({ mode }: { mode: ScreenMode }) {
  return (
    <div
      style={{
        width: "100%",
        height: "100%",
        padding: 10,
        borderRadius: 44,
        backgroundColor: colors.ink,
        boxShadow: "0 32px 90px rgba(30, 27, 25, 0.23)",
      }}
    >
      <div
        style={{
          position: "relative",
          width: "100%",
          height: "100%",
          overflow: "hidden",
          borderRadius: 36,
          backgroundColor: colors.cream,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
        }}
      >
        <div
          style={{
            height: 30,
            display: "flex",
            alignItems: "center",
            justifyContent: "space-between",
            padding: "0 20px",
            color: colors.ink,
            fontSize: 13,
            fontWeight: 700,
          }}
        >
          <span>9:41</span>
          <span>● ▰</span>
        </div>
        <div
          style={{
            position: "absolute",
            top: 8,
            left: "50%",
            width: 78,
            height: 16,
            borderRadius: 99,
            backgroundColor: colors.ink,
            translate: "-50% 0",
          }}
        />
        <div
          style={{
            height: 54,
            display: "flex",
            alignItems: "center",
            gap: 9,
            padding: "0 16px",
            borderBottom: `1px solid ${colors.border}`,
          }}
        >
          <BrandMark size={30} />
          <strong style={{ color: colors.ink, fontSize: 20 }}>Vitale</strong>
          <span
            style={{
              marginLeft: "auto",
              color: colors.muted,
              fontSize: 14,
              fontWeight: 700,
            }}
          >
            Meu perfil
          </span>
        </div>
        <div style={{ height: "calc(100% - 84px)", padding: "17px 16px" }}>
          {mode === "body" && <PhoneBody />}
          {mode === "symptoms" && <PhoneSymptoms />}
          {mode === "guidance" && <PhoneGuidance />}
        </div>
      </div>
    </div>
  );
}

function PhoneBody() {
  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column" }}>
      <DemoBadge compact />
      <div
        style={{
          color: colors.teal,
          fontSize: 14,
          fontWeight: 800,
          marginTop: 13,
        }}
      >
        PASSO 1 DE 2
      </div>
      <div
        style={{
          color: colors.ink,
          fontSize: 24,
          fontWeight: 800,
          lineHeight: 1.18,
          marginTop: 7,
        }}
      >
        Onde sente incômodo?
      </div>
      <div style={{ display: "flex", gap: 8, marginTop: 12 }}>
        <span style={tabStyle(true)}>Frente</span>
        <span style={tabStyle(false)}>Costas</span>
      </div>
      <div style={{ ...screenCardStyle, flex: 1, marginTop: 12, padding: 12 }}>
        <div style={{ color: colors.ink, fontSize: 16, fontWeight: 700 }}>
          Toque no desenho
        </div>
        <BodyFigure scale={0.58} />
        <div style={{ color: colors.muted, fontSize: 15, textAlign: "center" }}>
          ou escolha pelo nome
        </div>
      </div>
      <div style={{ ...buttonStyle, marginTop: 12 }}>Próximo →</div>
    </div>
  );
}

function PhoneSymptoms() {
  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column" }}>
      <DemoBadge compact />
      <div
        style={{
          color: colors.teal,
          fontSize: 14,
          fontWeight: 800,
          marginTop: 13,
        }}
      >
        PASSO 2 DE 2
      </div>
      <div
        style={{
          color: colors.ink,
          fontSize: 24,
          fontWeight: 800,
          lineHeight: 1.18,
          marginTop: 7,
        }}
      >
        O que você percebe?
      </div>
      <div
        style={{
          color: colors.muted,
          fontSize: 17,
          lineHeight: 1.35,
          marginTop: 9,
        }}
      >
        Escolha uma opção de exemplo.
      </div>
      <div
        style={{
          display: "flex",
          flexDirection: "column",
          gap: 9,
          marginTop: 16,
        }}
      >
        <Chip label="Desconforto · exemplo" selected />
        <div
          style={{
            color: colors.ink,
            fontSize: 17,
            fontWeight: 800,
            marginTop: 6,
          }}
        >
          Intensidade
        </div>
        <Severity label="Leve · exemplo" selected />
        <Severity label="Moderada" />
        <Severity label="Forte" />
      </div>
      <div style={{ ...buttonStyle, marginTop: "auto" }}>Ver orientações →</div>
    </div>
  );
}

function PhoneGuidance() {
  return (
    <div style={{ height: "100%", display: "flex", flexDirection: "column" }}>
      <DemoBadge compact />
      <div
        style={{
          color: colors.teal,
          fontSize: 14,
          fontWeight: 800,
          marginTop: 12,
        }}
      >
        APOIO E INFORMAÇÃO
      </div>
      <div
        style={{
          color: colors.ink,
          fontSize: 25,
          fontWeight: 800,
          lineHeight: 1.15,
          marginTop: 7,
        }}
      >
        Suas orientações
      </div>
      <div
        style={{
          ...screenCardStyle,
          marginTop: 14,
          padding: 15,
          backgroundColor: colors.tealPale,
        }}
      >
        <div style={iconBubbleStyle}>♡</div>
        <div
          style={{
            color: colors.teal,
            fontSize: 20,
            fontWeight: 800,
            marginTop: 10,
          }}
        >
          Respiração guiada
        </div>
        <div style={{ color: colors.ink, fontSize: 16, marginTop: 6 }}>
          Inspire · expire · no seu tempo
        </div>
        <BreathingRings compact />
      </div>
      <div
        style={{
          ...screenCardStyle,
          marginTop: 12,
          padding: 14,
          color: colors.muted,
          fontSize: 16,
          lineHeight: 1.35,
        }}
      >
        O Vitale não substitui atendimento profissional.
      </div>
      <div
        style={{
          ...buttonStyle,
          marginTop: "auto",
          fontSize: 15,
        }}
      >
        Especialidades indicadas
      </div>
    </div>
  );
}

function BodyFigure({ scale = 1 }: { scale?: number }) {
  return (
    <div
      style={{
        width: 180 * scale,
        height: 230 * scale,
        position: "relative",
        margin: "8px auto",
      }}
    >
      <div
        style={{
          position: "absolute",
          top: 0,
          left: 0,
          width: 180,
          height: 230,
          scale,
          transformOrigin: "top left",
        }}
      >
        <div
          style={{
            position: "absolute",
            width: 42,
            height: 42,
            top: 2,
            left: 69,
            borderRadius: "50%",
            backgroundColor: "#D8D4D1",
          }}
        />
        <div
          style={{
            position: "absolute",
            width: 58,
            height: 98,
            top: 48,
            left: 61,
            borderRadius: "28px 28px 18px 18px",
            backgroundColor: "#C9C4C1",
          }}
        />
        <div
          style={{
            position: "absolute",
            width: 24,
            height: 92,
            top: 55,
            left: 35,
            borderRadius: 20,
            backgroundColor: "#D8D4D1",
            rotate: "10deg",
          }}
        />
        <div
          style={{
            position: "absolute",
            width: 24,
            height: 92,
            top: 55,
            right: 35,
            borderRadius: 20,
            backgroundColor: "#D8D4D1",
            rotate: "-10deg",
          }}
        />
        <div
          style={{
            position: "absolute",
            width: 26,
            height: 87,
            top: 138,
            left: 61,
            borderRadius: 20,
            backgroundColor: "#D8D4D1",
          }}
        />
        <div
          style={{
            position: "absolute",
            width: 26,
            height: 87,
            top: 138,
            right: 61,
            borderRadius: 20,
            backgroundColor: "#D8D4D1",
          }}
        />
        <div
          style={{
            position: "absolute",
            width: 25,
            height: 25,
            top: 79,
            left: 34,
            border: `5px solid ${colors.orange}`,
            borderRadius: "50%",
            backgroundColor: "rgba(255,255,255,0.65)",
            boxSizing: "border-box",
            boxShadow: "0 0 0 8px rgba(234, 88, 12, 0.14)",
          }}
        />
      </div>
    </div>
  );
}

function RegionOption({
  name,
  selected = false,
}: {
  name: string;
  selected?: boolean;
}) {
  return (
    <div
      style={{
        minHeight: 46,
        display: "flex",
        alignItems: "center",
        padding: "0 14px",
        gap: 12,
        borderRadius: 13,
        border: `1px solid ${selected ? colors.teal : colors.border}`,
        backgroundColor: selected ? colors.tealPale : colors.white,
        color: selected ? colors.teal : colors.ink,
        fontSize: 17,
        fontWeight: selected ? 800 : 600,
      }}
    >
      <span
        style={{
          width: 22,
          height: 22,
          borderRadius: 7,
          display: "grid",
          placeItems: "center",
          color: colors.white,
          backgroundColor: selected ? colors.teal : "#F4ECE8",
          fontSize: 15,
        }}
      >
        {selected ? "✓" : ""}
      </span>
      {name}
    </div>
  );
}

function Chip({
  label,
  selected = false,
}: {
  label: string;
  selected?: boolean;
}) {
  return (
    <div
      style={{
        display: "inline-flex",
        alignItems: "center",
        minHeight: 38,
        padding: "7px 13px",
        borderRadius: 999,
        border: `1px solid ${selected ? colors.teal : colors.border}`,
        backgroundColor: selected ? colors.tealPale : colors.white,
        color: selected ? colors.teal : colors.ink,
        fontSize: 15,
        fontWeight: 700,
      }}
    >
      {label}
    </div>
  );
}

function Severity({
  label,
  selected = false,
}: {
  label: string;
  selected?: boolean;
}) {
  return (
    <div
      style={{
        flex: 1,
        minHeight: 52,
        display: "flex",
        justifyContent: "center",
        alignItems: "center",
        padding: "8px 10px",
        borderRadius: 14,
        border: `2px solid ${selected ? colors.teal : colors.border}`,
        backgroundColor: selected ? colors.tealPale : colors.white,
        color: selected ? colors.teal : colors.ink,
        fontSize: 16,
        fontWeight: 800,
        textAlign: "center",
      }}
    >
      {label}
    </div>
  );
}

function BreathingRings({ compact = false }: { compact?: boolean }) {
  const size = compact ? 88 : 118;
  return (
    <div
      style={{
        width: size,
        height: size,
        margin: compact ? "12px auto 0" : "16px auto 0",
        display: "grid",
        placeItems: "center",
        borderRadius: "50%",
        border: `2px solid ${colors.tealLight}`,
        boxShadow: `0 0 0 ${compact ? 9 : 12}px rgba(153, 235, 227, 0.22)`,
        color: colors.teal,
        fontSize: compact ? 13 : 16,
        fontWeight: 800,
      }}
    >
      Inspire
    </div>
  );
}

const stepLabelStyle: CSSProperties = {
  color: colors.teal,
  fontSize: 14,
  fontWeight: 800,
  letterSpacing: 1.1,
};

const screenCardStyle: CSSProperties = {
  minWidth: 0,
  padding: 18,
  borderRadius: 18,
  border: `1px solid ${colors.border}`,
  backgroundColor: colors.white,
};

const iconBubbleStyle: CSSProperties = {
  width: 42,
  height: 42,
  display: "grid",
  placeItems: "center",
  borderRadius: 14,
  backgroundColor: colors.white,
  color: colors.teal,
  fontSize: 25,
  fontWeight: 800,
};

const buttonStyle: CSSProperties = {
  minHeight: 52,
  display: "flex",
  alignItems: "center",
  justifyContent: "center",
  borderRadius: 15,
  backgroundColor: colors.teal,
  color: colors.white,
  fontSize: 18,
  fontWeight: 800,
};

function tabStyle(active: boolean): CSSProperties {
  return {
    flex: 1,
    minHeight: 38,
    display: "grid",
    placeItems: "center",
    borderRadius: 12,
    backgroundColor: active ? colors.teal : colors.white,
    color: active ? colors.white : colors.muted,
    border: `1px solid ${active ? colors.teal : colors.border}`,
    fontSize: 15,
    fontWeight: 700,
  };
}

function IntroScene() {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  return (
    <SceneCanvas duration={4 * fps + 12} fadeIn={false}>
      <Backdrop />
      <BrandLockup />
      <Interactive.Div
        name="Abertura · promessa Vitale"
        style={{
          position: "absolute",
          left: 120,
          top: 318,
          width: 610,
          color: colors.ink,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
          fontSize: 82,
          fontWeight: 800,
          lineHeight: 1.09,
          letterSpacing: -3,
          opacity: 1,
        }}
      >
        Cuidar de você pode ser{" "}
        <span style={{ color: colors.teal }}>mais simples.</span>
      </Interactive.Div>
      <Interactive.Div
        name="Abertura · apoio em duas telas"
        style={{
          position: "absolute",
          left: 126,
          top: 610,
          width: 570,
          color: colors.muted,
          fontFamily: "Arial, sans-serif",
          fontSize: 30,
          lineHeight: 1.35,
          opacity: interpolate(frame, [9, 25], [0, 1], moveOptions),
        }}
      >
        Um espaço acolhedor para organizar o que você sente — na web ou no
        celular.
      </Interactive.Div>
      <Interactive.Div
        name="Mockup WEB · abertura"
        style={{
          position: "absolute",
          left: 730,
          top: 338,
          width: 1040,
          height: 570,
          scale: interpolate(frame, [0, 24], [0.98, 1], moveOptions),
        }}
      >
        <BrowserWindow mode="body" />
      </Interactive.Div>
      <Interactive.Div
        name="Mockup MOBILE · abertura"
        style={{
          position: "absolute",
          left: 1430,
          top: 195,
          width: 340,
          height: 700,
          zIndex: 2,
          scale: interpolate(frame, [0, 27], [0.98, 1], moveOptions),
        }}
      >
        <PhoneWindow mode="body" />
      </Interactive.Div>
      <div
        style={{
          position: "absolute",
          left: 800,
          bottom: 86,
          display: "flex",
          alignItems: "center",
          gap: 12,
          color: colors.teal,
          fontSize: 18,
          fontWeight: 800,
          letterSpacing: 1.5,
        }}
      >
        <span style={{ width: 40, height: 2, backgroundColor: colors.teal }} />
        WEB
        <span style={{ color: colors.orange, fontSize: 25 }}>·</span>
        MOBILE
      </div>
    </SceneCanvas>
  );
}

function TwoScreensScene() {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  return (
    <SceneCanvas duration={5 * fps + 12}>
      <Backdrop variant={1} />
      <BrandLockup />
      <Interactive.Div
        name="Duas telas · título"
        style={{
          position: "absolute",
          left: 120,
          top: 330,
          width: 570,
          color: colors.ink,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
          fontSize: 75,
          fontWeight: 800,
          lineHeight: 1.12,
          letterSpacing: -2.5,
          opacity: interpolate(frame, [0, 18], [0, 1], moveOptions),
          translate: interpolate(
            frame,
            [0, 22],
            ["0px 32px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        Uma jornada.
        <br />
        <span style={{ color: colors.teal }}>Duas telas.</span>
      </Interactive.Div>
      <Interactive.Div
        name="Duas telas · apoio"
        style={{
          position: "absolute",
          left: 126,
          top: 535,
          width: 540,
          color: colors.muted,
          fontFamily: "Arial, sans-serif",
          fontSize: 29,
          lineHeight: 1.35,
          opacity: interpolate(frame, [8, 24], [0, 1], moveOptions),
        }}
      >
        Na web ou no celular, um passo de cada vez.
      </Interactive.Div>
      <div
        style={{
          position: "absolute",
          left: 125,
          top: 680,
          display: "flex",
          gap: 14,
          opacity: interpolate(frame, [15, 30], [0, 1], moveOptions),
        }}
      >
        <PlatformPill label="WEB" />
        <PlatformPill label="MOBILE" />
      </div>
      <Interactive.Div
        name="Mockup WEB · duas telas"
        style={{
          position: "absolute",
          left: 690,
          top: 298,
          width: 1030,
          height: 570,
          scale: spring({ frame, fps, delay: 4, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 24],
            ["0px 40px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <BrowserWindow mode="body" />
      </Interactive.Div>
      <Interactive.Div
        name="Mockup MOBILE · duas telas"
        style={{
          position: "absolute",
          left: 1420,
          top: 220,
          width: 320,
          height: 650,
          zIndex: 2,
          scale: spring({ frame, fps, delay: 12, config: { damping: 200 } }),
        }}
      >
        <PhoneWindow mode="body" />
      </Interactive.Div>
    </SceneCanvas>
  );
}

function PlatformPill({ label }: { label: string }) {
  return (
    <div
      style={{
        padding: "12px 19px",
        border: `1px solid ${colors.teal}`,
        borderRadius: 999,
        color: colors.teal,
        backgroundColor: "rgba(255,255,255,0.72)",
        fontSize: 16,
        fontWeight: 800,
        letterSpacing: 1.2,
      }}
    >
      {label}
    </div>
  );
}

function RegionScene() {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  return (
    <SceneCanvas duration={6 * fps + 12}>
      <Backdrop />
      <BrandLockup scale={0.82} />
      <Interactive.Div
        name="Triagem · escolher região"
        style={{
          position: "absolute",
          left: 122,
          top: 144,
          width: 1450,
          color: colors.ink,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
          fontSize: 66,
          fontWeight: 800,
          lineHeight: 1.12,
          letterSpacing: -2,
          opacity: interpolate(frame, [0, 16], [0, 1], moveOptions),
          translate: interpolate(
            frame,
            [0, 20],
            ["0px 26px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        Primeiro, escolha uma região.
      </Interactive.Div>
      <Interactive.Div
        name="Triagem · instrução"
        style={{
          position: "absolute",
          left: 128,
          top: 228,
          color: colors.muted,
          fontFamily: "Arial, sans-serif",
          fontSize: 27,
          opacity: interpolate(frame, [8, 23], [0, 1], moveOptions),
        }}
      >
        Mapa corporal e lista acessível, na web e no app.
      </Interactive.Div>
      <Interactive.Div
        name="WEB · selecionar região"
        style={{
          position: "absolute",
          left: 148,
          top: 328,
          width: 1100,
          height: 600,
          scale: spring({ frame, fps, delay: 3, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 22],
            ["0px 35px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <BrowserWindow mode="body" />
      </Interactive.Div>
      <Interactive.Div
        name="MOBILE · selecionar região"
        style={{
          position: "absolute",
          left: 1360,
          top: 310,
          width: 330,
          height: 650,
          zIndex: 2,
          scale: spring({ frame, fps, delay: 10, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 24],
            ["0px 42px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <PhoneWindow mode="body" />
      </Interactive.Div>
      <div
        style={{
          position: "absolute",
          right: 185,
          top: 245,
          padding: "11px 17px",
          borderRadius: 999,
          color: colors.orange,
          backgroundColor: colors.orangePale,
          fontSize: 16,
          fontWeight: 800,
        }}
      >
        TOQUE · SELEÇÃO DE EXEMPLO
      </div>
    </SceneCanvas>
  );
}

function SymptomsScene() {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  return (
    <SceneCanvas duration={5 * fps + 12}>
      <Backdrop variant={1} />
      <BrandLockup scale={0.82} />
      <Interactive.Div
        name="Triagem · registrar sintomas"
        style={{
          position: "absolute",
          left: 122,
          top: 144,
          width: 1450,
          color: colors.ink,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
          fontSize: 66,
          fontWeight: 800,
          lineHeight: 1.12,
          letterSpacing: -2,
          opacity: interpolate(frame, [0, 16], [0, 1], moveOptions),
          translate: interpolate(
            frame,
            [0, 20],
            ["0px 26px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        Depois, conte como se sente.
      </Interactive.Div>
      <Interactive.Div
        name="Triagem · intensidade"
        style={{
          position: "absolute",
          left: 128,
          top: 228,
          color: colors.muted,
          fontFamily: "Arial, sans-serif",
          fontSize: 27,
          opacity: interpolate(frame, [8, 23], [0, 1], moveOptions),
        }}
      >
        Sintomas e intensidade, com passos simples e claros.
      </Interactive.Div>
      <Interactive.Div
        name="WEB · registrar sintomas"
        style={{
          position: "absolute",
          left: 148,
          top: 328,
          width: 1100,
          height: 600,
          scale: spring({ frame, fps, delay: 3, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 22],
            ["0px 35px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <BrowserWindow mode="symptoms" />
      </Interactive.Div>
      <Interactive.Div
        name="MOBILE · registrar sintomas"
        style={{
          position: "absolute",
          left: 1360,
          top: 310,
          width: 330,
          height: 650,
          zIndex: 2,
          scale: spring({ frame, fps, delay: 10, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 24],
            ["0px 42px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <PhoneWindow mode="symptoms" />
      </Interactive.Div>
    </SceneCanvas>
  );
}

function GuidanceScene() {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  return (
    <SceneCanvas duration={5 * fps + 12}>
      <Backdrop />
      <BrandLockup scale={0.82} />
      <Interactive.Div
        name="Orientações · título"
        style={{
          position: "absolute",
          left: 122,
          top: 144,
          width: 1450,
          color: colors.ink,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
          fontSize: 66,
          fontWeight: 800,
          lineHeight: 1.12,
          letterSpacing: -2,
          opacity: interpolate(frame, [0, 16], [0, 1], moveOptions),
          translate: interpolate(
            frame,
            [0, 20],
            ["0px 26px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        Apoio para seguir com clareza.
      </Interactive.Div>
      <Interactive.Div
        name="Orientações · mensagem"
        style={{
          position: "absolute",
          left: 128,
          top: 228,
          color: colors.muted,
          fontFamily: "Arial, sans-serif",
          fontSize: 27,
          opacity: interpolate(frame, [8, 23], [0, 1], moveOptions),
        }}
      >
        Informação inicial, no seu ritmo.
      </Interactive.Div>
      <Interactive.Div
        name="WEB · orientações iniciais"
        style={{
          position: "absolute",
          left: 148,
          top: 328,
          width: 1100,
          height: 600,
          scale: spring({ frame, fps, delay: 3, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 22],
            ["0px 35px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <BrowserWindow mode="guidance" />
      </Interactive.Div>
      <Interactive.Div
        name="MOBILE · orientação e apoio"
        style={{
          position: "absolute",
          left: 1360,
          top: 310,
          width: 330,
          height: 650,
          zIndex: 2,
          scale: spring({ frame, fps, delay: 10, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 24],
            ["0px 42px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        <PhoneWindow mode="guidance" />
      </Interactive.Div>
    </SceneCanvas>
  );
}

function ClosingScene() {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  return (
    <SceneCanvas duration={5 * fps + 12}>
      <Backdrop variant={1} />
      <BrandLockup left={785} top={100} scale={1.08} />
      <Interactive.Div
        name="Fechamento · conversa"
        style={{
          position: "absolute",
          left: 290,
          top: 250,
          width: 1340,
          textAlign: "center",
          color: colors.ink,
          fontFamily: '"Plus Jakarta Sans", Arial, sans-serif',
          fontSize: 72,
          fontWeight: 800,
          lineHeight: 1.12,
          letterSpacing: -2.5,
          opacity: interpolate(frame, [0, 20], [0, 1], moveOptions),
          translate: interpolate(
            frame,
            [0, 24],
            ["0px 32px", "0px 0px"],
            moveOptions,
          ),
        }}
      >
        Seu cuidado começa com{" "}
        <span style={{ color: colors.teal }}>uma conversa.</span>
      </Interactive.Div>
      <Interactive.Div
        name="Fechamento · interfaces web e mobile"
        style={{
          position: "absolute",
          left: 320,
          top: 430,
          width: 1280,
          textAlign: "center",
          color: colors.muted,
          fontFamily: "Arial, sans-serif",
          fontSize: 29,
          lineHeight: 1.35,
          opacity: interpolate(frame, [10, 28], [0, 1], moveOptions),
        }}
      >
        Uma experiência acolhedora na web e no celular.
      </Interactive.Div>
      <Interactive.Div
        name="Mockup WEB · fechamento"
        style={{
          position: "absolute",
          left: 280,
          top: 575,
          width: 850,
          height: 300,
          scale: spring({ frame, fps, delay: 8, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 22],
            ["0px 30px", "0px 0px"],
            moveOptions,
          ),
          overflow: "hidden",
        }}
      >
        <div
          style={{
            width: 1133,
            height: 400,
            scale: 0.75,
            transformOrigin: "top left",
          }}
        >
          <BrowserWindow mode="symptoms" compact />
        </div>
      </Interactive.Div>
      <Interactive.Div
        name="Mockup MOBILE · fechamento"
        style={{
          position: "absolute",
          left: 1190,
          top: 510,
          width: 210,
          height: 420,
          zIndex: 2,
          scale: spring({ frame, fps, delay: 15, config: { damping: 200 } }),
          translate: interpolate(
            frame,
            [0, 25],
            ["0px 38px", "0px 0px"],
            moveOptions,
          ),
          overflow: "hidden",
        }}
      >
        <div
          style={{
            width: 350,
            height: 700,
            scale: 0.6,
            transformOrigin: "top left",
          }}
        >
          <PhoneWindow mode="guidance" />
        </div>
      </Interactive.Div>
      <Interactive.Div
        name="Ressalva de saúde"
        style={{
          position: "absolute",
          left: 170,
          right: 170,
          bottom: 80,
          color: colors.ink,
          textAlign: "center",
          fontFamily: "Arial, sans-serif",
          fontSize: 27,
          fontWeight: 600,
          lineHeight: 1.35,
          opacity: interpolate(frame, [22, 38], [0, 1], moveOptions),
        }}
      >
        O Vitale oferece apoio e informação inicial. Não substitui avaliação ou
        tratamento por profissionais de saúde.
      </Interactive.Div>
    </SceneCanvas>
  );
}

export const VitaleVideo = () => {
  const { fps } = useVideoConfig();

  return (
    <AbsoluteFill style={{ backgroundColor: colors.cream }}>
      <Sequence durationInFrames={4 * fps + 12}>
        <IntroScene />
      </Sequence>
      <Sequence from={4 * fps - 12} durationInFrames={5 * fps + 24}>
        <TwoScreensScene />
      </Sequence>
      <Sequence from={9 * fps - 12} durationInFrames={6 * fps + 24}>
        <RegionScene />
      </Sequence>
      <Sequence from={15 * fps - 12} durationInFrames={5 * fps + 24}>
        <SymptomsScene />
      </Sequence>
      <Sequence from={20 * fps - 12} durationInFrames={5 * fps + 24}>
        <GuidanceScene />
      </Sequence>
      <Sequence from={25 * fps - 12} durationInFrames={5 * fps + 12}>
        <ClosingScene />
      </Sequence>
    </AbsoluteFill>
  );
};
