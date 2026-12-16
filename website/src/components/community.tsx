import { Icon } from '@dazzlabs/dazzui'
import {
  ArrowUpRight16Regular,
  BookOpen16Regular,
  Code16Regular,
} from '@fluentui/react-icons'
import { getMessages, type Locale } from '@/lib/i18n'
import { githubRepoUrl, specsUrl } from '@/lib/site'
import { ButtonLink } from './button-link'
import { SectionCard } from './section-card'

export function CommunitySection({ locale }: { locale: Locale }) {
  const copy = getMessages(locale).home
  const isZh = locale === 'zh'

  const cards = [
    {
      id: 'github',
      icon: Code16Regular,
      title: isZh ? 'GitHub Monorepo' : 'GitHub Monorepo',
      description: isZh
        ? '浏览 ds 生成器、全部 12 个平台包源码、Codegen 编译器与 Conformance 采集脚本。'
        : 'Browse the ds generator, all 12 platform packages, the story codegen compiler, and conformance collectors.',
      action: isZh ? '访问 GitHub 仓库' : 'View on GitHub',
      href: githubRepoUrl,
    },
    {
      id: 'specs',
      icon: BookOpen16Regular,
      title: isZh ? '设计系统 Specs' : 'Design Specifications',
      description: isZh
        ? '阅读 tokens.md、themes.md、components.md、playgrounds.md 与 conformance.md 五份核心规范。'
        : 'Read the canonical specs covering tokens, themes, component recipes, playgrounds, and conformance.',
      action: isZh ? '查阅完整 Specs' : 'Read specifications',
      href: specsUrl,
    },
  ]

  return (
    <div>
      <div className="mx-auto max-w-2xl text-center">
        <p className="text-sm font-semibold text-accent-text uppercase">
          {copy.communityEyebrow}
        </p>
        <h2 className="mt-3 text-3xl font-bold md:text-4xl">
          {copy.communityTitle}
        </h2>
        <p className="mt-4 text-lg text-fg-tertiary">
          {copy.communityDescription}
        </p>
      </div>
      <div className="mx-auto mt-8 grid max-w-3xl gap-5 md:mt-12 md:grid-cols-2">
        {cards.map(card => (
          <SectionCard
            key={card.id}
            title={card.title}
            description={card.description}
            variant="outlined"
            className="p-6"
          >
            <div className="order-first flex size-11 items-center justify-center rounded-box bg-accent/10 text-accent-text">
              <Icon icon={card.icon} size={20} />
            </div>
            <ButtonLink
              href={card.href}
              target="_blank"
              rel="noopener noreferrer"
              variant="outlined"
              tint="neutral"
              size="medium"
              fullWidth
              className="mt-auto"
            >
              {card.action}
              <Icon icon={ArrowUpRight16Regular} size={16} />
            </ButtonLink>
          </SectionCard>
        ))}
      </div>
    </div>
  )
}
