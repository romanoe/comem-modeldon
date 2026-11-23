import { defineAppSetup } from '@slidev/types'

// Tout lien http(s) s'ouvre dans un nouvel onglet : liens Markdown, cartes,
// references du frontmatter (rendues en v-html). Les liens internes de Slidev
// (navigation entre slides) ne commencent pas par http et restent inchanges.
function openInNewTab(root: ParentNode) {
  root.querySelectorAll<HTMLAnchorElement>('a[href^="http"]').forEach((a) => {
    a.target = '_blank'
    a.rel = 'noopener noreferrer'
  })
}

export default defineAppSetup(() => {
  if (typeof window === 'undefined')
    return
  const start = () => {
    openInNewTab(document)
    new MutationObserver(() => openInNewTab(document)).observe(document.body, {
      childList: true,
      subtree: true,
    })
  }
  if (document.readyState === 'loading')
    document.addEventListener('DOMContentLoaded', start)
  else
    start()
})
