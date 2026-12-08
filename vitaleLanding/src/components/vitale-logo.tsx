import Link from "next/link";

interface VitaleLogoProps {
  className?: string;
}

export function VitaleLogo({ className = "" }: VitaleLogoProps) {
  return (
    <Link
      href="/#inicio"
      className={`vitale-logo ${className}`}
      aria-label="Vitale — início"
    >
      <svg
        aria-hidden="true"
        className="vitale-logo-mark"
        viewBox="0 0 48 48"
        fill="none"
      >
        <rect width="48" height="48" rx="16" fill="currentColor" />
        <path
          d="M24 13v22M13 24h22"
          stroke="#99EBE3"
          strokeWidth="4"
          strokeLinecap="round"
        />
        <circle cx="34" cy="14" r="3.5" fill="#EA580C" />
      </svg>
      <span className="vitale-logo-wordmark">
        <strong>Vitale</strong>
        <small>SAÚDE COM MAIS VIDA</small>
      </span>
    </Link>
  );
}
