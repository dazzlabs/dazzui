import type { SVGProps } from 'react'

/** DazzUI geometric mark representing unified tokens across surfaces and controls. */
export function Logo({ className, ...props }: SVGProps<SVGSVGElement>) {
  return (
    <svg
      viewBox="0 0 32 32"
      fill="none"
      aria-hidden="true"
      className={className}
      {...props}
    >
      <rect width="32" height="32" rx="8" fill="var(--accent)" />
      <rect x="6" y="7" width="9" height="9" rx="3" fill="var(--on-accent)" />
      <rect
        x="17"
        y="7"
        width="9"
        height="9"
        rx="4.5"
        fill="var(--on-accent)"
        fillOpacity="0.82"
      />
      <rect
        x="6"
        y="18"
        width="20"
        height="7"
        rx="3.5"
        fill="var(--on-accent)"
        fillOpacity="0.18"
        stroke="var(--on-accent)"
        strokeWidth="1.5"
      />
    </svg>
  )
}
