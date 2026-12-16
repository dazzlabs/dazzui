import { Accordion, AccordionItem, Code } from '@dazzlabs/dazzui'
import { Fragment } from 'react'
import { getMessages, type Locale } from '@/lib/i18n'

function renderInlineCode(text: string) {
  const parts = text.split(/(`[^`]+`)/g)
  return parts.map((part, index) => {
    if (part.startsWith('`') && part.endsWith('`')) {
      return <Code key={index}>{part.slice(1, -1)}</Code>
    }
    return <Fragment key={index}>{part}</Fragment>
  })
}

export function FaqList({ locale }: { locale: Locale }) {
  return (
    <Accordion divided keepMounted className="site-faq mt-8 md:mt-12">
      {getMessages(locale).home.faqs.map(item => (
        <AccordionItem key={item.question} title={item.question}>
          <p className="text-fg-tertiary">{renderInlineCode(item.answer)}</p>
        </AccordionItem>
      ))}
    </Accordion>
  )
}
